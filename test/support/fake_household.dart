import 'dart:async';

import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/household/domain/household_repository.dart';

Household sampleHouse({String owner = 'A', List<String>? members}) => Household(
  id: 'home',
  name: 'Bizim Ev',
  ownerId: owner,
  memberIds: members ?? [owner],
);

HouseholdInvitation sampleInvitation({String? token}) => HouseholdInvitation(
  id: token ?? 'a' * 64,
  householdId: 'home',
  householdName: 'Bizim Ev',
  createdBy: 'A',
  expiresAt: DateTime(2030, 1, 1),
  status: 'active',
);

class FakeHousehold implements HouseholdRepository {
  Household? value;
  Object? failure;
  Completer<Household?>? delayedLoad;
  Completer<Household>? delayedCreate;
  Completer<List<HouseholdMember>>? delayedMembers;
  final events = StreamController<Household?>.broadcast(sync: true);
  int reads = 0;
  int creates = 0;
  int watches = 0;
  int nameWrites = 0;
  int deletions = 0;
  int removals = 0;
  int departures = 0;
  Completer<void>? delayedLeave;
  String? savedName;
  Map<String, String> displayNames = {};
  @override
  Stream<Household?> watch() {
    watches++;
    return events.stream;
  }

  void _check() {
    if (failure != null) throw failure!;
  }

  @override
  Future<Household?> load() async {
    reads++;
    _check();
    return delayedLoad?.future ?? value;
  }

  @override
  Future<Household> create(String name) async {
    creates++;
    _check();
    if (delayedCreate != null) return delayedCreate!.future;
    return value = Household(
      id: 'home',
      name: name,
      ownerId: 'A',
      memberIds: ['A'],
    );
  }

  @override
  Future<List<HouseholdMember>> members(Household household) async {
    _check();
    return delayedMembers?.future ??
        [
          for (final uid in household.memberIds)
            HouseholdMember(
              uid,
              displayNames[uid] ??
                  (uid == 'A' ? (savedName ?? 'Ev üyesi 1') : 'Ev üyesi 2'),
            ),
        ];
  }

  @override
  Future<void> saveName(String homeId, String name) async {
    _check();
    nameWrites++;
    savedName = name;
  }

  @override
  Future<void> removeMember(String homeId, String memberId) async {
    _check();
    removals++;
    if (value != null) {
      value = Household(
        id: value!.id,
        name: value!.name,
        ownerId: value!.ownerId,
        memberIds: value!.memberIds.where((id) => id != memberId).toList(),
      );
    }
  }

  @override
  Future<void> leaveHome(String homeId) async {
    _check();
    departures++;
    await delayedLeave?.future;
    value = null;
  }

  @override
  Future<void> deleteHome(String homeId) async {
    _check();
    deletions++;
    value = null;
  }
}

class FakeInvitations implements InvitationRepository {
  Object? failure;
  Completer<HouseholdInvitation>? delayedPreview;
  Completer<void>? delayedAccept;
  Completer<List<HouseholdInvitation>>? delayedList;
  List<HouseholdInvitation> values = [];
  int previews = 0;
  int accepts = 0;
  int creates = 0;
  int revokes = 0;
  int lists = 0;
  int historyRemovals = 0;
  void _check() {
    if (failure != null) throw failure!;
  }

  @override
  Future<List<HouseholdInvitation>> list(String homeId) async {
    _check();
    lists++;
    return delayedList?.future ?? List.of(values);
  }

  @override
  Future<HouseholdInvitation> create(String homeId) async {
    _check();
    creates++;
    final value = sampleInvitation(
      token: creates.toRadixString(16).padLeft(64, '0'),
    );
    values.insert(0, value);
    return value;
  }

  @override
  Future<HouseholdInvitation> preview(String token) async {
    previews++;
    _check();
    return delayedPreview?.future ?? sampleInvitation(token: token);
  }

  @override
  Future<void> accept(String token) async {
    accepts++;
    _check();
    await delayedAccept?.future;
  }

  @override
  Future<void> revoke(String token) async {
    _check();
    revokes++;
    values.removeWhere((value) => value.id == token);
  }

  @override
  Future<void> removeHistory(String token) async {
    _check();
    historyRemovals++;
    values.removeWhere((value) => value.id == token);
  }
}

class FakeInvitationActions implements InvitationActions {
  int copies = 0;
  int shares = 0;
  @override
  Future<void> copy(String link) async {
    copies++;
  }

  @override
  Future<void> share(String link, ShareAnchor anchor) async {
    shares++;
  }
}
