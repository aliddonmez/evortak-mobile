"""P-EV-15.6 / AC-EV-15.3..6: LOCAL DEMO EMULATOR ONLY.

Uses emulator-supported identity fixtures. No real account, OAuth credential,
project configuration, production endpoint or user data is used.
Run via Firebase emulators:exec --project demo-evortak --config firebase.rules.json.
"""
import base64
import concurrent.futures
import datetime
import json
import time
import urllib.error
import urllib.request
from pathlib import Path

PROJECT = "demo-evortak"
ORIGIN = "http://127.0.0.1:8790"
assert PROJECT.startswith("demo-") and ORIGIN == "http://127.0.0.1:8790"
BASE = f"{ORIGIN}/v1/projects/{PROJECT}/databases/(default)/documents"
PREFIX = f"projects/{PROJECT}/databases/(default)/documents/"
PASSED = []


def identity(uid, verified=True):
    def encode(value):
        return base64.urlsafe_b64encode(json.dumps(value).encode()).decode().rstrip("=")
    # This is an emulator fixture, deliberately unusable as a production token.
    return encode({"alg": "none", "typ": "JWT"}) + "." + encode({
        "sub": uid, "user_id": uid, "aud": PROJECT,
        "iss": f"https://securetoken.google.com/{PROJECT}",
        "iat": int(time.time()), "exp": int(time.time()) + 3600,
        "email_verified": verified,
        "firebase": {"sign_in_provider": "password"},
    }) + "."


def api(method, suffix, body=None, uid=None, verified=True, admin=False):
    # suffix is always appended to the fixed loopback base above.
    url = BASE + suffix
    headers = {"Content-Type": "application/json"}
    if admin:
        headers["Authorization"] = "Bearer owner"  # emulator administrative seed
    elif uid:
        headers["Authorization"] = "Bearer " + identity(uid, verified)
    request = urllib.request.Request(
        url, data=None if body is None else json.dumps(body).encode(),
        headers=headers, method=method,
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return response.status, json.load(response)
    except urllib.error.HTTPError as error:
        return error.code, json.load(error)


def value(item):
    if isinstance(item, bool): return {"booleanValue": item}
    if isinstance(item, str): return {"stringValue": item}
    if isinstance(item, list): return {"arrayValue": {"values": [value(v) for v in item]}}
    if isinstance(item, datetime.datetime): return {"timestampValue": item.isoformat()}
    return {"integerValue": str(item)}


def update(path, fields, mask=None, stamps=()):
    result = {"update": {"name": PREFIX + path, "fields": {k: value(v) for k, v in fields.items()}}}
    if mask is not None: result["updateMask"] = {"fieldPaths": mask}
    if stamps:
        result["updateTransforms"] = [{"fieldPath": name, "setToServerValue": "REQUEST_TIME"} for name in stamps]
    return result


def raw_commit(uid, writes, verified=True):
    return api("POST", ":commit", {"writes": writes}, uid, verified)


def commit(uid, writes, verified=True):
    # EV-34: old behavior suites now send the current atomic task/history wire.
    from task_history_fixtures import enrich
    return raw_commit(uid, enrich(__import__(__name__),uid,writes), verified)


def check(label, result, expected=200):
    if result[0] != expected:
        raise AssertionError(f"{label}: HTTP {result[0]}, expected {expected}")
    PASSED.append(label)
    print("PASS:", label, flush=True)


def home_writes(uid, home, name="Bizim Ev"):
    return [
        update(f"households/{home}", {"name": name, "ownerID": uid, "memberIDs": [uid]}, stamps=["createdAt"]),
        update(f"users/{uid}/membership/current", {"householdID": home}),
    ]


def invite(token, uid="owner", home="home", days=7):
    return update(f"invitations/{token}", {
        "householdID": home, "householdName": "Bizim Ev", "createdBy": uid,
        "status": "active",
        "expiresAt": datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(days=days, seconds=-60),
    }, stamps=["createdAt"])


def accept(uid, token, home="home"):
    return [
        {"transform": {"document": PREFIX + f"households/{home}", "fieldTransforms": [
            {"fieldPath": "memberIDs", "appendMissingElements": {"values": [value(uid)]}},
        ]}},
        update(f"users/{uid}/membership/current", {"householdID": home, "inviteID": token}),
        update(f"invitations/{token}", {"status": "accepted", "usedBy": uid},
               mask=["status", "usedBy"], stamps=["usedAt"]),
    ]


def run():
    reset = urllib.request.Request(
        f"{ORIGIN}/emulator/v1/projects/{PROJECT}/databases/(default)/documents", method="DELETE",
    )
    with urllib.request.urlopen(reset, timeout=30): pass
    check("verified creator creates home and own membership together", commit("owner", home_writes("owner", "home")))
    check("second active home is denied", commit("owner", home_writes("owner", "second")), 403)
    check("unverified creator is denied", commit("unverified", home_writes("unverified", "unverified-home"), False), 403)
    check("unauthenticated home read is denied", api("GET", "/households/home"), 403)
    check("other identity home read is denied", api("GET", "/households/home", uid="outsider"), 403)
    check("own current membership can be read", api("GET", "/users/owner/membership/current", uid="owner"))
    check("other identity membership cannot be read", api("GET", "/users/owner/membership/current", uid="outsider"), 403)
    check("home without membership is denied", commit("half", home_writes("half", "half")[:1]), 403)
    check("membership without home is denied", commit("half", home_writes("half", "half")[1:]), 403)
    check("whitespace household name is denied", commit("blank", home_writes("blank", "blank", "  ")), 403)
    check("overlong household name is denied", commit("long", home_writes("long", "long", "x" * 61)), 403)
    check("forged owner is denied", commit("outsider", [
        update("households/forged", {"name": "Bizim Ev", "ownerID": "owner", "memberIDs": ["outsider"]}, stamps=["createdAt"]),
        update("users/outsider/membership/current", {"householdID": "forged"}),
    ]), 403)
    token = "a" * 64
    check("owner creates bounded single-use invitation", commit("owner", [invite(token)]))
    check("non-owner invitation create is denied", commit("outsider", [invite("b" * 64, uid="outsider")]), 403)
    check("expiry beyond seven days is denied", commit("owner", [invite("c" * 64, days=8)]), 403)
    check("unauthenticated invitation read is denied", api("GET", "/invitations/" + token), 403)
    check("unverified invitation read is denied", api("GET", "/invitations/" + token, uid="unverified", verified=False), 403)
    check("verified recipient can preview", api("GET", "/invitations/" + token, uid="member"))
    preview = api("GET", "/invitations/" + token, uid="another")
    check("preview does not consume invitation", preview)
    assert preview[1]["fields"]["status"]["stringValue"] == "active"
    writes = accept("member", token)
    check("membership alone cannot forge acceptance", commit("member", [writes[1]]), 403)
    check("invitation alone cannot forge acceptance", commit("member", [writes[2]]), 403)
    check("house member list alone cannot forge acceptance", commit("member", [writes[0]]), 403)
    check("recipient atomically accepts three documents", commit("member", writes))
    check("new member can read home", api("GET", "/households/home", uid="member"))
    check("used invitation cannot be accepted by another recipient", commit("another", accept("another", token)), 403)
    check("member cannot promote self by changing owner", commit("member", [update("households/home", {"ownerID": "member"}, mask=["ownerID"])]), 403)
    check("membership cannot be replaced", commit("member", [update("users/member/membership/current", {"householdID": "elsewhere"})]), 403)
    check("membership deletion is denied", commit("member", [{"delete": PREFIX + "users/member/membership/current"}]), 403)
    check("household deletion is denied", commit("owner", [{"delete": PREFIX + "households/home"}]), 403)
    check("member writes own display name", commit("member", [update("households/home/members/member", {"displayName": "Üye"})]))
    check("member aliases can be read by household", api("GET", "/households/home/members/member", uid="owner"))
    check("member cannot change another alias", commit("member", [update("households/home/members/owner", {"displayName": "Yanlış"})]), 403)
    check("alias cannot contain private email field", commit("member", [update("households/home/members/member", {"displayName": "Üye", "email": "fixture@example.com"})]), 403)
    check("blank alias is denied", commit("member", [update("households/home/members/member", {"displayName": " "})]), 403)
    check("overlong alias is denied", commit("member", [update("households/home/members/member", {"displayName": "x" * 41})]), 403)
    check("outsider cannot read alias", api("GET", "/households/home/members/member", uid="outsider"), 403)
    second = "d" * 64
    check("owner creates revocable invitation", commit("owner", [invite(second)]))
    check("ordinary member cannot create invitation", commit("member", [invite("b" * 64, uid="member")]), 403)
    check("ordinary member cannot revoke invitation", commit("member", [update("invitations/" + second, {"status": "revoked"}, mask=["status"])]), 403)
    check("owner revokes active invitation", commit("owner", [update("invitations/" + second, {"status": "revoked"}, mask=["status"])]))
    check("revoked invitation cannot be accepted", commit("outsider", accept("outsider", second)), 403)
    expired = invite("e" * 64, days=-1)
    check("expired fixture seeded only through emulator admin", api("POST", ":commit", {"writes": [expired]}, admin=True))
    check("expired invitation cannot be accepted", commit("outsider", accept("outsider", "e" * 64)), 403)
    race = "f" * 64
    check("owner creates race invitation", commit("owner", [invite(race)]))
    with concurrent.futures.ThreadPoolExecutor() as executor:
        results = list(executor.map(lambda uid: commit(uid, accept(uid, race)), ["race-a", "race-b"]))
    assert sum(result[0] == 200 for result in results) == 1
    assert all(result[0] in [200, 403, 409] for result in results)
    PASSED.append("concurrent acceptance produces exactly one winner")
    print("PASS:", PASSED[-1], flush=True)
    for uid, result in zip(["race-a", "race-b"], results):
        check("only winner has membership: " + uid,
              api("GET", f"/users/{uid}/membership/current", uid=uid), 200 if result[0] == 200 else 404)
    query = {"structuredQuery": {"from": [{"collectionId": "invitations"}], "where": {"compositeFilter": {"op": "AND", "filters": [
        {"fieldFilter": {"field": {"fieldPath": "createdBy"}, "op": "EQUAL", "value": value("owner")}},
        {"fieldFilter": {"field": {"fieldPath": "householdID"}, "op": "EQUAL", "value": value("home")}},
    ]}}}}
    check("owner may query own household invitations", api("POST", ":runQuery", query, uid="owner"))
    check("member cannot query another creator invitations", api("POST", ":runQuery", query, uid="member"), 403)
    check("owner cannot alter expiry or household name", commit("owner", [update("invitations/" + race, {"householdName": "Sahte"}, mask=["householdName"])]), 403)
    check("unimplemented private tasks path remains denied", commit("owner", [update("users/owner/tasks/fixture", {"title": "Private"})]), 403)
    check("unimplemented shared tasks path remains denied", commit("owner", [update("households/home/tasks/fixture", {"title": "Shared"})]), 403)
    # P-EV-16.2/3: owner lifecycle, atomic removal and closed-home isolation.
    delete = lambda path: {"delete": PREFIX + path}
    active_history = "4" * 64
    check("owner creates active history test fixture", commit("owner", [invite(active_history)]))
    check("active invitation cannot be deleted as history", commit("owner", [delete("invitations/" + active_history)]), 403)
    check("ordinary member cannot delete invitation history", commit("member", [delete("invitations/" + second)]), 403)
    check("owner removes revoked history", commit("owner", [delete("invitations/" + second)]))
    check("removed history token cannot be accepted", commit("outsider", accept("outsider", second)), 403)
    check("owner removes accepted history without removing membership", commit("owner", [delete("invitations/" + token)]))
    check("accepted member remains after history removal", api("GET", "/users/member/membership/current", uid="member"))

    check("kick fixture owner creates separate household", commit("kick-owner", home_writes("kick-owner", "kick-home")))
    kicktoken = "1" * 64
    check("kick fixture invitation created", commit("kick-owner", [invite(kicktoken, uid="kick-owner", home="kick-home")]))
    check("kick fixture member joins", commit("kick-member", accept("kick-member", kicktoken, home="kick-home")))
    profile = "households/kick-home/members/kick-member"
    current = "users/kick-member/membership/current"
    check("kick fixture member alias exists", commit("kick-member", [update(profile, {"displayName": "Member"})]))
    check("owner may inspect target membership for atomic removal", api("GET", "/" + current, uid="kick-owner"))
    removed = update("households/kick-home", {"memberIDs": ["kick-owner"]}, mask=["memberIDs"])
    check("removing member list alone is denied", commit("kick-owner", [removed]), 403)
    check("deleting active target membership alone is denied", commit("kick-owner", [delete(current)]), 403)
    check("deleting target alias alone is denied", commit("kick-owner", [delete(profile)]), 403)
    check("ordinary member cannot remove owner", commit("kick-member", [update("households/kick-home", {"memberIDs": ["kick-member"]}, mask=["memberIDs"]), delete("users/kick-owner/membership/current")]), 403)
    check("owner cannot remove themselves", commit("kick-owner", [update("households/kick-home", {"memberIDs": ["kick-member"]}, mask=["memberIDs"]), delete("users/kick-owner/membership/current")]), 403)
    check("owner atomically removes member membership and alias", commit("kick-owner", [removed, delete(current), delete(profile)]))
    check("removed member current pointer is absent", api("GET", "/" + current, uid="kick-member"), 404)
    check("removed member cannot read household", api("GET", "/households/kick-home", uid="kick-member"), 403)
    check("removed member cannot reuse accepted invite", commit("kick-member", accept("kick-member", kicktoken, home="kick-home")), 403)
    check("removed member can create a new own household", commit("kick-member", home_writes("kick-member", "new-after-kick")))

    check("close fixture owner creates household", commit("closer", home_writes("closer", "closed-home")))
    closetoken = "2" * 64
    closedunused = "3" * 64
    check("close fixture member invitation", commit("closer", [invite(closetoken, uid="closer", home="closed-home")]))
    check("close fixture member joins", commit("closed-member", accept("closed-member", closetoken, home="closed-home")))
    check("close fixture unused invitation", commit("closer", [invite(closedunused, uid="closer", home="closed-home")]))
    closing = update("households/closed-home", {}, mask=["deletedAt"], stamps=["deletedAt"])
    check("member cannot close household", commit("closed-member", [closing]), 403)
    check("owner closing without own membership removal denied", commit("closer", [closing]), 403)
    check("owner atomically closes home and frees own membership", commit("closer", [closing, delete("users/closer/membership/current")]))
    check("remaining member can read closing marker", api("GET", "/households/closed-home", uid="closed-member"))
    check("closed home no longer grants alias access", api("GET", "/households/closed-home/members/closed-member", uid="closed-member"), 403)
    check("closed household rejects old unused invitation acceptance", commit("outsider", accept("outsider", closedunused, home="closed-home")), 403)
    check("closed household invitation cannot be previewed by recipient", api("GET", "/invitations/" + closedunused, uid="outsider"), 403)
    check("closed member cannot create alias", commit("closed-member", [update("households/closed-home/members/closed-member", {"displayName": "No"})]), 403)
    check("remaining member may clean own closed pointer", commit("closed-member", [delete("users/closed-member/membership/current")]))
    check("closed member can start a new household", commit("closed-member", home_writes("closed-member", "new-after-close")))
    check("former owner can start a new household", commit("closer", home_writes("closer", "owner-after-close")))
    # P-EV-16.5: a non-owner may leave only through the complete transition.
    check("leave fixture owner creates household", commit("leave-owner", home_writes("leave-owner", "leave-home")))
    leavetoken = "5" * 64
    othertoken = "6" * 64
    check("leave fixture first invitation", commit("leave-owner", [invite(leavetoken, uid="leave-owner", home="leave-home")]))
    check("leave fixture member joins", commit("leave-member", accept("leave-member", leavetoken, home="leave-home")))
    check("leave fixture second invitation", commit("leave-owner", [invite(othertoken, uid="leave-owner", home="leave-home")]))
    check("leave fixture other member joins", commit("leave-other", accept("leave-other", othertoken, home="leave-home")))
    lp = "households/leave-home/members/leave-member"
    lm = "users/leave-member/membership/current"
    check("leave fixture own alias exists", commit("leave-member", [update(lp, {"displayName": "Leaving"})]))
    leaving_list = update("households/leave-home", {"memberIDs": ["leave-owner", "leave-other"]}, mask=["memberIDs"])
    departure = [leaving_list, delete(lm), delete(lp)]
    check("self leave member-list only denied", commit("leave-member", [leaving_list]), 403)
    check("self leave membership only denied", commit("leave-member", [delete(lm)]), 403)
    check("self leave alias only denied", commit("leave-member", [delete(lp)]), 403)
    check("self leave without alias removal denied", commit("leave-member", departure[:2]), 403)
    check("self leave without list removal denied", commit("leave-member", departure[1:]), 403)
    check("self leave without membership removal denied", commit("leave-member", [leaving_list, delete(lp)]), 403)
    check("ordinary other member cannot force departure", commit("leave-other", departure), 403)
    check("outsider cannot submit departure", commit("outsider", departure), 403)
    owner_departure = [update("households/leave-home", {"memberIDs": ["leave-member", "leave-other"]}, mask=["memberIDs"]), delete("users/leave-owner/membership/current"), delete("households/leave-home/members/leave-owner")]
    check("owner cannot leave an ownerless household", commit("leave-owner", owner_departure), 403)
    check("unverified self departure denied", commit("leave-member", departure, verified=False), 403)
    check("verified member atomically leaves own household", commit("leave-member", departure))
    check("departed member current is absent", api("GET", "/" + lm, uid="leave-member"), 404)
    check("departed member loses household access", api("GET", "/households/leave-home", uid="leave-member"), 403)
    remaining = api("GET", "/households/leave-home", uid="leave-owner")
    check("owner retains household after member departure", remaining)
    assert remaining[1]["fields"]["memberIDs"]["arrayValue"]["values"] == [value("leave-owner"), value("leave-other")]
    check("departed member cannot reuse accepted old invite", commit("leave-member", accept("leave-member", leavetoken, home="leave-home")), 403)
    rejoin_token = "7" * 64
    check("owner creates fresh invitation after departure", commit("leave-owner", [invite(rejoin_token, uid="leave-owner", home="leave-home")]))
    check("departed member can rejoin with fresh invitation", commit("leave-member", accept("leave-member", rejoin_token, home="leave-home")))
    check("self leave works without an existing alias", commit("leave-member", departure))
    check("departed member can create own new household", commit("leave-member", home_writes("leave-member", "new-after-leave")))
    Path("/private/tmp/evortak-household-rule-results.json").write_text(json.dumps({"project": PROJECT, "passed": PASSED}, indent=2))
    print(f"ALL {len(PASSED)} LOCAL DEMO RULE CHECKS PASSED", flush=True)


if __name__ == "__main__": run()
