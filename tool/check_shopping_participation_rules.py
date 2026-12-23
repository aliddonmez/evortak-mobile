"""P-EV-26.3: shopping claim transitions only; fixed localhost demo project."""
import concurrent.futures,json
from pathlib import Path
import check_household_rules as h

def run():
    home='shop-claim-home';prefix=f'households/{home}/shopping/';path=prefix+'milk';state=prefix+'_state'
    check,commit,api=h.check,h.commit,h.api
    def rev(n):return h.update(state,{'schemaVersion':1,'revision':n})
    def item(n,**patch):
        data=dict(id='milk',name='Süt',quantity='2 litre',purchased=False,claimedBy=None,_revision=n);data.update(patch)
        return {'update':{'name':h.PREFIX+path,'fields':{k:({'nullValue':None} if v is None else h.value(v)) for k,v in data.items()}}}
    def pack(n,**patch):return [rev(n),item(n,**patch)]
    check('shopping claim home fixture',commit('ali',h.home_writes('ali',home)))
    for uid,token in [('saner','a'*64),('mert','b'*64)]:
        check('shopping claim invite '+uid,commit('ali',[h.invite(token,uid='ali',home=home)]))
        check('shopping claim join '+uid,commit(uid,h.accept(uid,token,home=home)))
    for uid,verified,label in [(None,True,'guest'),('outsider',True,'outsider'),('ali',False,'unverified')]:
        check('shopping claim '+label+' denied',commit(uid,pack(1),verified=verified),403)
    check('shopping claim create must be unclaimed',commit('ali',pack(1,claimedBy='ali')),403)
    legacy=item(1);legacy['update']['fields'].pop('claimedBy')
    check('shopping claim old wire create',commit('ali',[rev(1),legacy]))
    check('shopping claim missing state denied',commit('saner',[item(2,claimedBy='saner')]),403)
    check('shopping forged claimant denied',commit('ali',pack(2,claimedBy='saner')),403)
    check('shopping claim self',commit('saner',pack(2,claimedBy='saner')))
    check('shopping other member reads claim',api('GET','/'+path,uid='mert'))
    check('shopping foreign release denied',commit('ali',pack(3)),403)
    check('shopping foreign takeover denied',commit('ali',pack(3,claimedBy='ali')),403)
    check('shopping edit cannot clear other claim',commit('mert',pack(3,name='Başka')),403)
    check('shopping ordinary edit retains claim',commit('ali',pack(3,name='Yeni süt',claimedBy='saner')))
    check('shopping own release',commit('saner',pack(4,name='Yeni süt')))
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        results=list(pool.map(lambda uid:commit(uid,pack(5,name='Yeni süt',claimedBy=uid)),['ali','mert']))
    assert sorted(r[0] for r in results)==[200,403],results
    winner=['ali','mert'][[r[0] for r in results].index(200)]
    check('shopping concurrent claim one winner',(200,{}))
    check('shopping stale claim package denied',commit('saner',pack(5,name='Yeni süt',claimedBy='saner')),403)
    check('shopping purchased must clear claim',commit('saner',pack(6,name='Yeni süt',purchased=True,claimedBy=winner)),403)
    check('shopping purchase cannot edit details in same transition',commit('saner',pack(6,name='Gizli',purchased=True)),403)
    check('shopping another member purchases and clears claim',commit('saner',pack(6,name='Yeni süt',purchased=True)))
    check('shopping cannot claim purchased item',commit('mert',pack(7,name='Yeni süt',purchased=True,claimedBy='mert')),403)
    check('shopping reopen unclaimed with quantity intact',commit('ali',pack(7,name='Yeni süt')))
    check('shopping invalid claimant shape denied',commit('ali',pack(8,name='Yeni süt',claimedBy='bad/id')),403)
    check('shopping member claims before departure',commit('saner',pack(8,name='Yeni süt',claimedBy='saner')))
    departure=[h.update('households/'+home,{'memberIDs':['ali','mert']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+f'households/{home}/members/saner'}]
    check('shopping claim departure fixture',commit('saner',departure))
    check('shopping departed claimant read denied',api('GET','/'+path,uid='saner'),403)
    check('shopping departed claimant release denied',commit('saner',pack(9,name='Yeni süt')),403)
    check('shopping remaining member may finish departed claim',commit('ali',pack(9,name='Yeni süt',purchased=True)))
    check('shopping stale deletion denied',commit('ali',[rev(9),{'delete':h.PREFIX+path}]),403)
    check('shopping existing member delete preserved',commit('mert',[rev(10),{'delete':h.PREFIX+path}]))
    Path('/private/tmp/evortak-shopping-participation-rule-results.json').write_text(json.dumps({'project':h.PROJECT,'passed':h.PASSED},indent=2))
    print(f'ALL {len(h.PASSED)} TARGETED SHOPPING DEMO CHECKS PASSED',flush=True)
if __name__=='__main__':run()
