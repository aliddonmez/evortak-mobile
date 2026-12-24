"""P-EV-17.5 / AC-EV-17.2/4. Fixed loopback demo fixtures only."""
import concurrent.futures
import check_household_rules as h


def run():
    h.run()
    check, commit, update, api = h.check, h.commit, h.update, h.api
    prefix = 'households/shop-home/shopping/'
    def delete(path): return {'delete': h.PREFIX + path}
    state = prefix + '_state'
    item = prefix + 'milk'
    def revision(n): return update(state, {'schemaVersion': 1, 'revision': n})
    def record(n, **extra):
        return update(item, dict(id='milk', name='Süt', quantity='2 litre', purchased=False, _revision=n, **extra))
    check('shopping owner creates fixture home', commit('shop-owner', h.home_writes('shop-owner', 'shop-home')))
    token = '8' * 64
    check('shopping owner creates invitation', commit('shop-owner', [h.invite(token, uid='shop-owner', home='shop-home')]))
    check('shopping second member joins', commit('shop-member', h.accept('shop-member', token, home='shop-home')))
    first = [revision(1), record(1)]
    check('shopping guest denied', commit(None, first), 403)
    check('shopping outsider denied', commit('outsider', first), 403)
    check('shopping unverified denied', commit('shop-owner', first, verified=False), 403)
    check('shopping record without state denied', commit('shop-owner', [record(1)]), 403)
    check('shopping initial non-one revision denied', commit('shop-owner', [revision(2), record(2)]), 403)
    check('shopping future item revision denied', commit('shop-owner', [revision(1), record(2)]), 403)
    check('shopping unknown item field denied', commit('shop-owner', [revision(1), record(1, email='private')]), 403)
    check('shopping unknown state field denied', commit('shop-owner', [update(state, {'schemaVersion':1,'revision':1,'extra':True}), record(1)]),403)
    check('shopping wrong state schema denied', commit('shop-owner', [update(state, {'schemaVersion':2,'revision':1}), record(1)]),403)
    check('shopping invalid batch leaves state absent',api('GET','/'+state,uid='shop-owner'),404)
    check('shopping invalid batch leaves item absent',api('GET','/'+item,uid='shop-owner'),404)
    check('shopping valid first atomic create', commit('shop-owner', first))
    check('shopping member reads item', api('GET', '/' + item, uid='shop-member'))
    check('shopping outsider cannot read item', api('GET', '/' + item, uid='outsider'), 403)
    check('shopping list member allowed', api('GET', '/'+prefix.rstrip('/'), uid='shop-member'))
    check('shopping state alone cannot authorize item write', commit('shop-member', [record(1)]), 403)
    check('shopping stale revision rejected', commit('shop-member', first), 403)
    check('shopping skipped revision denied', commit('shop-member', [revision(3), record(3)]), 403)
    check('shopping state delete denied', commit('shop-owner', [delete(state)]), 403)
    for field, val in [('id','different'), ('name',' '), ('quantity',''), ('name','x'*501), ('quantity','x'*201), ('purchased',1)]:
        fields = dict(id='milk',name='Süt',quantity='2 litre',purchased=False,_revision=2)
        fields[field] = val
        check('shopping invalid '+field+' '+str(len(str(val))), commit('shop-member', [revision(2), update(item,fields)]), 403)
    check('shopping delete without revision denied', commit('shop-member',[delete(item)]),403)
    # Two requests deliberately use the identical observed revision.
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        results = list(pool.map(lambda uid: commit(uid,[revision(2),record(2)]), ['shop-owner','shop-member']))
    assert sorted(x[0] for x in results) == [200,403], [x[0] for x in results]
    check('shopping same-revision race exactly one winner',(200,{}))
    for purchased, rev in [(True,3),(False,4)]:
        fields=dict(id='milk',name='Süt',quantity='2 litre',purchased=purchased,_revision=rev)
        check('shopping member purchase toggle '+str(purchased), commit('shop-member',[revision(rev),update(item,fields)]))
    check('shopping stale deletion package denied', commit('shop-owner',[revision(4),delete(item)]),403)
    check('shopping member atomic deletion',commit('shop-member',[revision(5),delete(item)]))
    check('shopping deleted item absent',api('GET','/'+item,uid='shop-member'),404)
    # Removing the member immediately revokes all shared shopping operations.
    departure=[update('households/shop-home',{'memberIDs':['shop-owner']},mask=['memberIDs']),delete('users/shop-member/membership/current'),delete('households/shop-home/members/shop-member')]
    check('shopping fixture member leaves',commit('shop-member',departure))
    check('shopping departed read denied',api('GET','/'+state,uid='shop-member'),403)
    check('shopping departed write denied',commit('shop-member',[revision(6),record(6)]),403)
    closing=[update('households/shop-home',{},mask=['deletedAt'],stamps=['deletedAt']),delete('users/shop-owner/membership/current')]
    # EV-41: last-member closure now requires its immutable archive grant.
    status,home=api('GET','/households/shop-home',uid='shop-owner');assert status==200
    grant=update('householdArchives/shop-home',{'homeID':'shop-home','name':home['fields']['name']['stringValue'],'archivedBy':'shop-owner','authorizedReaderUID':'shop-owner','reason':'lastMember','schemaVersion':1},stamps=['archivedAt'])
    grant['update']['fields']['createdAt']=home['fields']['createdAt'];closing.append(grant)
    check('shopping fixture owner archives last-member home',commit('shop-owner',closing))
    check('shopping archive owner reads preserved snapshot',api('GET','/'+state,uid='shop-owner'))
    check('shopping closed-home write denied',commit('shop-owner',[revision(6),record(6)]),403)
    check('shopping private user data remains denied',api('GET','/users/shop-owner/shopping/private',uid='shop-member'),403)
    import json
    from pathlib import Path
    Path('/private/tmp/evortak-shopping-rule-results.json').write_text(json.dumps({'project':h.PROJECT,'passed':h.PASSED},indent=2))
    print(f'ALL {len(h.PASSED)} LOCAL DEMO CHECKS PASSED',flush=True)

if __name__=='__main__': run()
