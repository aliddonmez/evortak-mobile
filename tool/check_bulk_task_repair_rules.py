"""P-EV-27.3: task bulk repair atomicity using existing rules, loopback demo only."""
import json
from pathlib import Path
import check_household_rules as h

def run():
    home='bulk-repair-home';prefix=f'households/{home}/tasks/';state=prefix+'_state';size=100
    check,commit,api=h.check,h.commit,h.api
    def rev(n):return h.update(state,{'schemaVersion':1,'revision':n})
    def item(id,n,assignee):
        d=dict(id=id,title='Görev '+id,dueAt=None,done=False,completedAt=None,completedBy=None,completedByName=None,assignedTo=assignee,claimedBy=None,repetition=None,nextTaskId=None,previousTaskId=None,rotationMemberIds=None,rotationIndex=None,_revision=n)
        return {'update':{'name':h.PREFIX+prefix+id,'fields':{k:({'nullValue':None} if v is None else h.value(v)) for k,v in d.items()}}}
    def stored(id):
        code,doc=api('GET','/'+prefix+id,uid='ali');assert code==200;return doc['fields']
    check('bulk home fixture',commit('ali',h.home_writes('ali',home)))
    for uid,token in [('saner','6'*64),('mert','7'*64)]:
        check('bulk invite '+uid,commit('ali',[h.invite(token,uid='ali',home=home)]))
        check('bulk join '+uid,commit(uid,h.accept(uid,token,home=home)))
    check('bulk seed 100 open assigned tasks',commit('ali',[rev(1)]+[item(str(i),1,'saner') for i in range(size)]))
    departure=[h.update('households/'+home,{'memberIDs':['ali','mert']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+f'households/{home}/members/saner'}]
    check('bulk departure fixture',commit('saner',departure))
    good=[rev(2)]+[item(str(i),2,'mert') for i in range(size)]
    check('bulk guest denied',commit(None,good),403)
    check('bulk outsider denied',commit('outsider',good),403)
    check('bulk departed actor denied',commit('saner',good),403)
    bad=[rev(2)]+[item(str(i),2,'outsider' if i==size-1 else 'mert') for i in range(size)]
    check('bulk invalid target in last item denies whole packet',commit('ali',bad),403)
    assert stored('0')['assignedTo']['stringValue']=='saner' and stored('99')['_revision']['integerValue']=='1'
    check('bulk failed packet left first and last unchanged',(200,{}))
    check('bulk existing member repairs 100 atomically',commit('ali',good))
    assert stored('0')['assignedTo']['stringValue']=='mert' and stored('99')['_revision']['integerValue']=='2'
    check('bulk first and last share accepted revision',(200,{}))
    check('bulk stale revision denied',commit('mert',[rev(2)]+[item(str(i),2,'ali') for i in range(size)]),403)
    assert stored('0')['assignedTo']['stringValue']=='mert'
    check('bulk stale packet did not overwrite accepted repair',(200,{}))
    check('bulk missing revision denied',commit('ali',[item('0',3,'ali')]),403)
    assert stored('0')['assignedTo']['stringValue']=='mert' and stored('0')['_revision']['integerValue']=='2'
    check('bulk missing state did not overwrite record',(200,{}))
    Path('/private/tmp/evortak-bulk-task-repair-rule-results.json').write_text(json.dumps({'project':h.PROJECT,'passed':h.PASSED},indent=2))
    print(f'ALL {len(h.PASSED)} TARGETED BULK TASK DEMO CHECKS PASSED',flush=True)
if __name__=='__main__':run()
