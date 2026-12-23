"""P-EV-36.2/5: raw source+inbox requests, fixed loopback demo only."""
import copy,json,datetime,concurrent.futures
from pathlib import Path
import check_household_rules as h
from task_history_fixtures import enrich
base_value=h.value
def value(v):
 if v is None:return {'nullValue':None}
 if isinstance(v,dict):return {'mapValue':{'fields':{k:value(x) for k,x in v.items()}}}
 if isinstance(v,list):return {'arrayValue':{'values':[value(x) for x in v]}}
 return base_value(v)
h.value=value
HOME='notice-home';P='households/'+HOME+'/';T=P+'tasks/'
def key(type,source,rev,home=HOME):return f'{type}:{len(home)}:{home}:{source}:{rev}'
def notification(type='taskClaimed',source='task',rev=2,actor='mert',to='saner',home=HOME):
 id=key(type,source,rev,home)
 return h.update('users/'+to+'/notifications/'+id,dict(id=id,recipientUID=to,homeID=home,type=type,sourceID=source,sourceRevision=rev,actorUID=actor,readAt=None,hiddenAt=None),stamps=['createdAt'])
def check(label,writes,actor='mert',status=200,verified=True):
 result=h.raw_commit(actor,writes,verified)
 if result[0]!=status:print(label,result,flush=True)
 h.check(label,result,status)
def task(n,**patch):
 d=dict(id='task',title='Mutfak',done=False,dueAt=None,completedAt=None,completedBy=None,completedByName=None,assignedTo='saner',claimedBy=None,repetition=None,nextTaskId=None,previousTaskId=None,rotationMemberIds=None,rotationIndex=None,completionId=None,_revision=n);d.update(patch)
 return h.update(T+'task',d,stamps=['completedAt'] if d['done'] else [])
def rev(n):return h.update(T+'_state',dict(schemaVersion=1,revision=n))
def read(to,id,actor):return h.api('GET','/users/'+to+'/notifications/'+id,uid=actor)
def run():
 check('notification home',h.home_writes('ali',HOME),'ali')
 for uid,token in [('saner','a'*64),('mert','b'*64)]:
  check('notification invite '+uid,[h.invite(token,uid='ali',home=HOME)],'ali')
  join=h.accept(uid,token,home=HOME)
  event=notification('invitationAccepted',token,1,uid,'ali')
  check('fake join without source '+uid,[event],uid,403)
  check('join with real private recipient event '+uid,join+[event],uid)
  check('join duplicate '+uid,[event],uid,403)
 check('assigned task routes saner',[rev(1),task(1),notification('taskAssigned','task',1,'ali')],'ali')
 claim=[rev(2),task(2,claimedBy='mert'),notification()]
 for label,field,v in [('wrong actor','actorUID','ali'),('wrong type','type','taskCompleted'),('wrong recipient','recipientUID','ali'),('free text','text','Uydurma')]:
  bad=copy.deepcopy(claim);bad[-1]['update']['fields'][field]=value(v);check(label,bad,status=403)
 check('event without source mutation',[notification()],status=403)
 check('wrong recipient path',claim[:-1]+[notification(to='ali')],status=403)
 check('unverified notification',claim,status=403,verified=False)
 check('outsider notification',claim,actor='outsider',status=403)
 check('valid claim and direct notification',claim)
 id=key('taskClaimed','task',2);path='users/saner/notifications/'+id
 for actor in ['ali','mert','outsider',None]:h.check('inbox private '+str(actor),read('saner',id,actor),403)
 h.check('recipient can read inbox',read('saner',id,'saner'))
 check('sender cannot rewrite event',[h.update(path,{'readAt':None},mask=['readAt'])],status=403)
 check('recipient cannot change content',[h.update(path,{'actorUID':'ali'},mask=['actorUID'])],'saner',403)
 check('recipient cannot delete',[{'delete':h.PREFIX+path}],'saner',403)
 check('recipient marks read',[h.update(path,{},mask=['readAt'],stamps=['readAt'])],'saner')
 check('recipient cannot reset read',[h.update(path,{'readAt':None},mask=['readAt'])],'saner',403)
 check('recipient hides',[h.update(path,{},mask=['hiddenAt'],stamps=['hiddenAt'])],'saner')
 check('recipient restores',[h.update(path,{'hiddenAt':None},mask=['hiddenAt'])],'saner')
 check('old event replay immutable',claim,status=403)
 check('self notification disallowed',[notification(to='mert')],status=403)
 check('release claim creates no notification',[rev(3),task(3)],'mert')
 check('new claim new revision once',[rev(4),task(4,claimedBy='mert'),notification(rev=4)])
 # Different device repeats same source revision: one commit, never two facts.
 race=[rev(5),task(5)]
 check('race release',race,'mert')
 raced=[rev(6),task(6,claimedBy='mert'),notification(rev=6)]
 with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:replies=list(pool.map(lambda _:h.raw_commit('mert',raced),range(2)))
 assert sorted(r[0] for r in replies)==[200,403],replies
 h.check('duplicate race yields one fact',(200,{}))
 # Completion history and inbox in the same genuine transition.
 complete=enrich(h,'mert',[rev(7),task(7,done=True,completedBy='mert',completionId='task_7')])+[notification('taskCompleted','task',7)]
 check('completion history plus direct event atomic',complete)
 prefs='users/saner/notificationPreferences/current'
 def pref(n,**patch):
  d=dict(uid='saner',schemaVersion=1,revision=n,inAppEnabled=True,taskChanges=False,payments=True,invitations=True);d.update(patch);return h.update(prefs,d,stamps=['updatedAt'])
 check('private preference create',[pref(1)],'saner')
 h.check('other cannot read preference',h.api('GET','/'+prefs,uid='mert'),403)
 check('other cannot change preference',[pref(2)],'mert',403)
 check('preference OS injection',[pref(2,deviceAlarm=True)],'saner',403)
 check('preference invalid bool',[pref(2,payments='yes')],'saner',403)
 check('preference stale revision',[pref(1)],'saner',403)
 check('preference persists updated revision',[pref(2,inAppEnabled=False)],'saner')
 h.check('preference actual read',h.api('GET','/'+prefs,uid='saner'))
 # Source removal cannot be bypassed by clicking the preserved recipient fact.
 check('member departure',[h.update('households/'+HOME,{'memberIDs':['ali','mert']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+P+'members/saner'}],'saner')
 h.check('former recipient still owns notification metadata',read('saner',id,'saner'))
 h.check('former recipient cannot open source',h.api('GET','/'+T+'task',uid='saner'),403)
 check('former recipient cannot produce source event',[notification(rev=8,actor='saner',to='mert')],'saner',403)
 # Cross-home cannot turn a notification into a source proof.
 check('wrong home source',[notification(rev=8,home='other-home')],status=403)
 Path('/private/tmp/evortak-dev038-notification-results.json').write_text(json.dumps({'passed':h.PASSED},indent=2))
 print('ALL NOTIFICATION RULE CHECKS',len(h.PASSED),flush=True)
if __name__=='__main__':run()
