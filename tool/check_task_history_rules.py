"""EV-34 direct task/history security: fixed localhost demo, raw atomic requests."""
import copy,json,datetime,concurrent.futures
from pathlib import Path
import check_household_rules as h
from task_history_fixtures import enrich
HOME='history-home';P='households/'+HOME+'/';T=P+'tasks/';H=P+'taskCompletions/'
old_value=h.value
def value(v):
    if v is None:return {'nullValue':None}
    return old_value(v)
h.value=value

def rev(n):return h.update(T+'_state',{'schemaVersion':1,'revision':n})
def task(n,id='task',**patch):
    d=dict(id=id,title='Mutfak',dueAt=None,done=False,completedAt=None,completedBy=None,completedByName=None,assignedTo='saner',claimedBy=None,repetition=None,nextTaskId=None,previousTaskId=None,rotationMemberIds=None,rotationIndex=None,_revision=n)
    d.update(patch);return h.update(T+id,d,stamps=['completedAt'] if d['done'] else [])
def package(n,actor='ali',**patch):return enrich(h,actor,[rev(n),task(n,**patch)])
def check(label,writes,actor='ali',status=200,verified=True):h.check(label,h.raw_commit(actor,writes,verified),status)
def get(path,uid='ali'):return h.api('GET','/'+path,uid=uid)
def run():
    check('history home',h.home_writes('ali',HOME))
    for uid,token in [('saner','c'*64),('mert','d'*64)]:
        check('history invite '+uid,[h.invite(token,uid='ali',home=HOME)])
        check('history join '+uid,h.accept(uid,token,home=HOME),uid)
    check('history actor alias',[h.update(P+'members/ali',{'displayName':'Ali'})])
    check('history initial task',[rev(1),task(1)])
    check('history initial claimant',[rev(2),task(2,claimedBy='mert')],'mert')
    good=package(3,done=True,completedBy='ali',completedByName='Ali')
    missingMarker=copy.deepcopy(good);missingMarker[0]['update']['fields'].pop('historyTaskId')
    check('completion without state marker denied',missingMarker,status=403)
    check('completion without event denied',good[:-1],status=403)
    missingPointer=copy.deepcopy(good);missingPointer[1]['update']['fields'].pop('completionId')
    check('completion without pointer denied',missingPointer,status=403)
    bad=copy.deepcopy(good);bad[-1]['update']['fields']['title']=value('Uydurma')
    check('forged historical title denied',bad,status=403)
    bad=copy.deepcopy(good);bad[-1]['update']['fields']['completedBy']=value('saner')
    check('forged historical performer denied',bad,status=403)
    bad=copy.deepcopy(good);bad[-1]['update']['fields']['claimedBy']=value('ali')
    check('forged historical claimant denied',bad,status=403)
    bad=copy.deepcopy(good);bad[-1]['updateTransforms']=[];bad[-1]['update']['fields']['completedAt']=value(datetime.datetime(2020,1,1,tzinfo=datetime.timezone.utc))
    check('forged completion time denied',bad,status=403)
    for uid in [None,'outsider']:check('history actor denied '+str(uid),good,uid,403)
    check('unverified history denied',good,status=403,verified=False)
    check('valid completion and snapshot atomic',good)
    stored=get(H+'task_3')[1]['fields']
    assert stored['assignedTo']['stringValue']=='saner' and stored['claimedBy']['stringValue']=='mert' and stored['completedBy']['stringValue']=='ali'
    h.check('planned claimed and actual actor remain distinct',(200,{}))
    for uid in [None,'outsider']:h.check('history read denied '+str(uid),get(H+'task_3',uid),403)
    check('history cannot be deleted',[{'delete':h.PREFIX+H+'task_3'}],status=403)
    check('history title immutable',[h.update(H+'task_3',{'title':'Değiştirilmiş'},mask=['title'])],status=403)
    undo=package(4,actor='saner')
    check('undo without history mark denied',undo[:-1],'saner',403)
    check('history mark without task undo denied',undo[-1:],'saner',403)
    bad=copy.deepcopy(undo);bad[-1]['update']['fields']['undoneBy']=value('mert')
    check('forged undo actor denied',bad,'saner',403)
    check('undo task and historical mark atomic',undo,'saner')
    check('duplicate undo rejected',undo,'saner',403)
    check('recompletion creates new independent event',package(5,actor='mert',done=True,completedBy='mert'),'mert')
    assert get(H+'task_3')[1]['fields']['undoneBy']['stringValue']=='saner'
    assert get(H+'task_5')[1]['fields']['undoneBy'].get('nullValue') is None
    h.check('old undo and new completion coexist',(200,{}))
    check('task deletion allowed without deleting history',[rev(6),{'delete':h.PREFIX+T+'task'}])
    h.check('deleted task absent',get(T+'task'),404)
    h.check('deleted task history remains readable',get(H+'task_5'))
    # Genuine legacy snapshot; admin fixture only, no fabricated historical event.
    legacy=task(6,id='legacy',done=True,completedBy='ali')
    legacy.pop('updateTransforms');legacy['update']['fields']['completedAt']=value(datetime.datetime(2026,12,20,tzinfo=datetime.timezone.utc))
    h.check('demo legacy fixture',h.api('POST',':commit',{'writes':[legacy]},admin=True))
    check('legacy completion undo needs no invented event',enrich(h,'saner',[rev(7),task(7,id='legacy')]),'saner')
    h.check('legacy does not invent event',get(H+'legacy_6'),404)
    check('race seed',[rev(8),task(8,id='race')])
    requests=[package(9,actor=actor,id='race',done=True,completedBy=actor) for actor in ['saner','mert']]
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        replies=list(pool.map(lambda pair:h.raw_commit(*pair),zip(['saner','mert'],requests)))
    assert sorted(r[0] for r in replies)==[200,403],replies
    h.check('competing completion yields one event and task',(200,{}))
    h.check('race single event readable',get(H+'race_9'))
    check('old completion request cannot duplicate',requests[0],'saner',403)
    # A departed member cannot retain access to preserved history.
    check('history member departure',[h.update('households/'+HOME,{'memberIDs':['ali','mert']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+P+'members/saner'}],'saner')
    h.check('departed member history read denied',get(H+'task_3','saner'),403)
    check('departed member history write denied',[h.update(H+'task_3',{'undoneBy':'saner'},mask=['undoneBy'])],'saner',403)
    Path('/private/tmp/evortak-task-history-rule-results.json').write_text(json.dumps({'passed':h.PASSED},indent=2))
    print('ALL',len(h.PASSED),'TASK HISTORY CHECKS PASSED',flush=True)
if __name__=='__main__':run()
