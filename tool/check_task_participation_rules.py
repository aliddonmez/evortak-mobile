"""P-EV-19.5 / AC-EV-19.1..5. Loopback demo only."""
import concurrent.futures,json
from pathlib import Path
import check_task_rules as tasks
import check_household_rules as h

def run():
    tasks.run()
    check,commit,api=h.check,h.commit,h.api
    home='participation-home';path=f'households/{home}/tasks/task';state=f'households/{home}/tasks/_state'
    def rev(n):return h.update(state,{'schemaVersion':1,'revision':n})
    def data(n,**changes):
        value=dict(id='task',title='İş',dueAt=None,done=False,completedAt=None,completedBy=None,completedByName=None,assignedTo='pa',claimedBy=None,_revision=n)
        value.update(changes);return value
    def write(d,stamp=False):
        w={'update':{'name':h.PREFIX+path,'fields':{k:({'nullValue':None} if v is None else h.value(v)) for k,v in d.items()}}}
        if stamp:w['updateTransforms']=[{'fieldPath':'completedAt','setToServerValue':'REQUEST_TIME'}]
        return w
    def pack(n,**changes):return [rev(n),write(data(n,**changes))]
    check('participation fixture home',commit('pa',h.home_writes('pa',home)))
    token='b'*64
    check('participation fixture invite',commit('pa',[h.invite(token,uid='pa',home=home)]))
    check('participation fixture member',commit('pb',h.accept('pb',token,home=home)))
    check('participation assign active member',commit('pa',pack(1)))
    check('participation missing state change denied',commit('pa',[write(data(2,assignedTo='pb'))]),403)
    check('participation outsider new assignment denied',commit('pa',pack(2,assignedTo='outsider')),403)
    check('participation forged claim on behalf of another denied',commit('pa',pack(2,claimedBy='pb')),403)
    check('participation second member claims own UID',commit('pb',pack(2,claimedBy='pb')))
    result=api('GET','/'+path,uid='pa');check('participation claimed task readable',result)
    assert result[1]['fields']['assignedTo']['stringValue']=='pa' and result[1]['fields']['done']['booleanValue'] is False
    check('participation other member cannot release claim',commit('pa',pack(3)),403)
    check('participation other member cannot replace claimant',commit('pa',pack(3,claimedBy='pa')),403)
    check('participation claim cannot edit title in same transition',commit('pb',pack(3,title='Gizli')),403)
    check('participation editor preserves another claim',commit('pa',pack(3,title='Düzenlendi',claimedBy='pb')))
    check('participation own release',commit('pb',pack(4,title='Düzenlendi')))
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        results=list(pool.map(lambda uid:commit(uid,pack(5,title='Düzenlendi',claimedBy=uid)),['pa','pb']))
    assert sorted(x[0] for x in results)==[200,403]
    winner=['pa','pb'][[x[0] for x in results].index(200)]
    check('participation concurrent claim one winner',(200,{}))
    other='pb' if winner=='pa' else 'pa'
    check('participation stale release packet denied',commit(winner,pack(5,title='Düzenlendi')),403)
    completed=data(6,title='Düzenlendi',done=True,completedBy=other)
    wrong=dict(completed);wrong['claimedBy']=winner
    check('participation completion cannot retain claimant',commit(other,[rev(6),write(wrong,True)]),403)
    wrong=dict(completed);wrong['assignedTo']='pb'
    check('participation completion cannot reassign planned actor',commit(other,[rev(6),write(wrong,True)]),403)
    check('participation other member completes and clears claimant',commit(other,[rev(6),write(completed,True)]))
    result=api('GET','/'+path,uid='pa');fields=result[1]['fields']
    assert fields['assignedTo']['stringValue']=='pa' and fields['completedBy']['stringValue']==other and fields['claimedBy']=={'nullValue':None}
    check('participation complete retains planned and actual actor',(200,{}))
    check('participation completed cannot be claimed',commit('pa',pack(7,title='Düzenlendi',claimedBy='pa',done=True,completedBy=other)),403)
    check('participation undo preserves planned actor',commit('pb',pack(7,title='Düzenlendi')))
    check('participation assignment can be explicitly cleared',commit('pa',pack(8,title='Düzenlendi',assignedTo=None)))
    check('participation assign another current member',commit('pa',pack(9,title='Düzenlendi',assignedTo='pb')))
    check('participation guest write denied',commit(None,pack(10)),403)
    check('participation unverified claim denied',commit('pb',pack(10,title='Düzenlendi',assignedTo='pb',claimedBy='pb'),verified=False),403)
    # Membership loss never grants access through retained task actor fields.
    departure=[h.update('households/'+home,{'memberIDs':['pa']},mask=['memberIDs']),{'delete':h.PREFIX+'users/pb/membership/current'},{'delete':h.PREFIX+f'households/{home}/members/pb'}]
    check('participation fixture member leaves',commit('pb',departure))
    check('participation departed assigned member cannot read',api('GET','/'+path,uid='pb'),403)
    check('participation departed assigned member cannot claim',commit('pb',pack(10,title='Düzenlendi',assignedTo='pb',claimedBy='pb')),403)
    check('participation retained old assignee permits current completion',commit('pa',[rev(10),write(data(10,title='Düzenlendi',assignedTo='pb',done=True,completedBy='pa'),True)]))
    Path('/private/tmp/evortak-participation-rule-results.json').write_text(json.dumps({'project':h.PROJECT,'passed':h.PASSED},indent=2))
    print(f'ALL {len(h.PASSED)} LOCAL DEMO CHECKS PASSED',flush=True)
if __name__=='__main__':run()
