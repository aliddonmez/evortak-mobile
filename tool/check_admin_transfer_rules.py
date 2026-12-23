"""EV-38 raw authorization/atomicity/races; fixed demo emulator only."""
import copy,json,datetime,concurrent.futures,urllib.request
from pathlib import Path
import check_household_rules as h
base_value=h.value
def value(v):
 if v is None:return {'nullValue':None}
 if isinstance(v,dict):return {'mapValue':{'fields':{k:value(x) for k,x in v.items()}}}
 if isinstance(v,list):return {'arrayValue':{'values':[value(x) for x in v]}}
 return base_value(v)
h.value=value
HOME='admin-home';P='households/'+HOME+'/';R=P+'adminTransfers/'
def check(label,writes,actor='ali',expected=200,verified=True):
 r=h.raw_commit(actor,writes,verified)
 if r[0]!=expected:print(label,r,flush=True)
 h.check(label,r,expected)
def get(path,actor='ali',admin=False):return h.api('GET','/'+path,uid=actor,admin=admin)
def read(path):
 code,d=get(path,admin=True);assert code==200,(path,code);return d['fields']
def key(uid):return read('users/'+uid+'/membership/current').get('inviteID',{}).get('stringValue','')
def note(id,status,actor,to):
 rev=1 if status=='pending' else 2;kind='adminTransfer_'+status;nid=f'{kind}:{len(HOME)}:{HOME}:{id}:{rev}'
 return h.update('users/'+to+'/notifications/'+nid,dict(id=nid,recipientUID=to,homeID=HOME,type=kind,sourceID=id,sourceRevision=rev,actorUID=actor,readAt=None,hiddenAt=None),stamps=['createdAt'])
def offer(id,to='saner',sender='ali',notice=False):
 d=dict(id=id,homeID=HOME,fromUID=sender,toUID=to,targetMembershipKey=key(to) if to in ['ali','saner','mert'] else '',status='pending',revision=1,decidedAt=None,decidedBy=None)
 result=[h.update(R+id,d,stamps=['createdAt']),h.update('households/'+HOME,{'adminTransferId':id},mask=['adminTransferId'])]
 if notice:result.append(note(id,'pending',sender,to))
 return result
def decision(id,status='accepted',actor='saner',notice=False):
 old=read(R+id);target=old['toUID']['stringValue'];sender=old['fromUID']['stringValue']
 home={'adminTransferId':None}
 if status=='accepted':home.update(ownerID=target,adminEpoch=id)
 result=[h.update(R+id,{'status':status,'revision':2,'decidedBy':actor},mask=['status','revision','decidedAt','decidedBy'],stamps=['decidedAt']),h.update('households/'+HOME,home,mask=list(home))]
 if notice:result.append(note(id,status,actor,target if status=='cancelled' else sender))
 return result
def invitation(token,actor='ali',epoch=None):
 w=h.invite(token,uid=actor,home=HOME)
 if epoch is not None:w['update']['fields']['ownerEpoch']=value(epoch)
 return w
def setup():
 check('transfer home fixture',h.home_writes('ali',HOME))
 for uid,token in [('saner','c'*64),('mert','d'*64)]:
  check('transfer invite '+uid,[invitation(token)])
  check('transfer member '+uid,h.accept(uid,token,home=HOME),uid)
def reset():
 req=urllib.request.Request('http://127.0.0.1:8790/emulator/v1/projects/demo-evortak/databases/(default)/documents',method='DELETE',headers={'Authorization':'Bearer owner'})
 with urllib.request.urlopen(req,timeout=30) as response:assert response.status==200

def run():
 setup()
 check('pre-transfer invitation',[invitation('e'*64)])
 for to in ['ali','outsider']:check('invalid target '+to,offer('invalid-'+to,to),expected=403)
 check('nonmanager cannot offer',offer('nonmanager','saner','mert'),'mert',403)
 check('unverified offer',offer('unverified'),expected=403,verified=False)
 check('guest cannot offer',offer('guest'),actor=None,expected=403)
 check('request without household pointer',offer('orphan')[:1],expected=403)
 check('pointer without request',offer('orphan')[1:],expected=403)
 check('forged notification without offer',[note('orphan','pending','ali','saner')],expected=403)
 good=offer('first',notice=True)
 wrong=copy.deepcopy(good);wrong[0]['update']['fields']['revision']={'doubleValue':1.0};check('revision must be integer',wrong,expected=403)
 wrong=copy.deepcopy(good);wrong[0]['update']['fields']['targetMembershipKey']=value('f'*64);check('forged membership generation',wrong,expected=403)
 wrong=copy.deepcopy(good);wrong[-1]=note('first','pending','ali','mert');check('wrong offer notification recipient',wrong,expected=403)
 # Real financial snapshot fixture; admin only in the demo to isolate transfer invariants.
 record=json.loads(Path('/private/tmp/evortak-finance-fixtures.json').read_text())['initial']
 seed=[h.update(P+'expenses/expense',record,stamps=['updatedAt']),h.update(P+'finance/state',{'revision':1,'expenseId':'expense','lastOp':record['lastOp'],'counts':{'ali':1,'saner':1,'mert':1}})]
 h.check('demo existing debt fixture',h.api('POST',':commit',{'writes':seed},admin=True))
 financeBefore=[read(P+'expenses/expense'),read(P+'finance/state')]
 check('manager offers despite unchanged open debt',good)
 assert read('households/'+HOME)['ownerID']['stringValue']=='ali';h.check('offer leaves owner unchanged',(200,{}))
 for actor in ['ali','saner','mert']:h.check('active member reads transfer '+actor,get(R+'first',actor))
 h.check('outsider cannot read transfer',get(R+'first','outsider'),403)
 check('second pending cannot replace first',offer('second','mert'),expected=403)
 for actor in ['ali','mert','outsider',None]:check('only target accepts '+str(actor),decision('first',actor=actor),actor,403)
 check('request decision without owner change',decision('first')[:1],'saner',403)
 check('owner change without decision',decision('first')[1:],'saner',403)
 wrong=decision('first');wrong[1]['update']['fields']['memberIDs']=value(['saner','mert']);wrong[1]['updateMask']['fieldPaths'].append('memberIDs');check('accept cannot remove former owner',wrong,'saner',403)
 wrong=decision('first');wrong[1]['update']['fields'].pop('adminEpoch');wrong[1]['updateMask']['fieldPaths'].remove('adminEpoch');check('accept requires new administration epoch',wrong,'saner',403)
 wrong=decision('first')+[h.update(P+'finance/state',{'revision':2},mask=['revision'])];check('accept cannot edit finance state',wrong,'saner',403)
 check('target atomically accepts with sender event',decision('first',notice=True),'saner')
 house=read('households/'+HOME);assert house['ownerID']['stringValue']=='saner' and house['memberIDs']['arrayValue']['values']==[value('ali'),value('saner'),value('mert')]
 assert financeBefore==[read(P+'expenses/expense'),read(P+'finance/state')];h.check('members and full finance snapshots unchanged',(200,{}))
 check('terminal request replay rejected',decision('first'),'saner',403)
 check('terminal request cannot be deleted',[{'delete':h.PREFIX+R+'first'}],'saner',403)
 check('former manager cannot create invitation',[invitation('f'*64)],'ali',403)
 check('new manager missing epoch rejected',[invitation('f'*64,'saner')],'saner',403)
 check('new manager current-period invitation',[invitation('f'*64,'saner','first')],'saner')
 h.check('old invitation preview denied',get('invitations/'+'e'*64,'outsider'),403)
 check('old invitation acceptance denied',h.accept('outsider','e'*64,home=HOME),'outsider',403)
 leave=[h.update('households/'+HOME,{'memberIDs':['saner','mert']},mask=['memberIDs']),{'delete':h.PREFIX+'users/ali/membership/current'},{'delete':h.PREFIX+P+'members/ali'}]
 check('former owner debt still blocks leaving',leave,'ali',403)
 # Parallel offers from current owner reserve exactly one slot.
 offers=[offer('parallel1','ali','saner'),offer('parallel2','mert','saner')]
 with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:results=list(pool.map(lambda w:h.raw_commit('saner',w),offers))
 assert sorted(r[0] for r in results)==[200,403],results;h.check('parallel offers one pending',(200,{}))
 winner=read('households/'+HOME)['adminTransferId']['stringValue'];check('manager cancels pending',decision(winner,'cancelled','saner'),'saner')
 check('old cancelled cannot accept',decision(winner,actor=read(R+winner)['toUID']['stringValue']),read(R+winner)['toUID']['stringValue'],403)
 check('return offer to former owner',offer('return','ali','saner'),'saner')
 check('former owner accepts new request',decision('return',actor='ali'),'ali')
 check('old first acceptance cannot restore again',decision('first'),'saner',403)
 h.check('old owner return does not revive old link',get('invitations/'+'e'*64,'outsider'),403)
 check('old period link remains unusable',h.accept('outsider','e'*64,home=HOME),'outsider',403)
 check('fresh current owner invitation',[invitation('a'*64,'ali','return')])
 check('current-period invite accepts normally',h.accept('outsider','a'*64,home=HOME),'outsider')
 # Separate clean home fixture for rejection, departure/rejoin and closing.
 reset();setup()
 check('rejection offer',offer('reject'))
 check('other member cannot reject',decision('reject','rejected','mert'),'mert',403)
 check('target rejection clears slot',decision('reject','rejected','saner',notice=True),'saner')
 assert read('households/'+HOME)['ownerID']['stringValue']=='ali';h.check('reject leaves roles unchanged',(200,{}))
 check('departed target offer',offer('depart','mert'))
 leave=[h.update('households/'+HOME,{'memberIDs':['ali','saner']},mask=['memberIDs']),{'delete':h.PREFIX+'users/mert/membership/current'},{'delete':h.PREFIX+P+'members/mert'}]
 check('target leaves without fake history mutation',leave,'mert')
 check('departed target cannot accept',decision('depart',actor='mert'),'mert',403)
 check('rejoin invitation',[invitation('b'*64)])
 check('target rejoins new membership generation',h.accept('mert','b'*64,home=HOME),'mert')
 check('rejoined target old offer cannot accept',decision('depart',actor='mert'),'mert',403)
 check('rejoined target old offer cannot reject',decision('depart','rejected','mert'),'mert',403)
 check('manager clears stale offer',decision('depart','cancelled','ali'))
 check('fresh same target offer',offer('fresh','mert'))
 check('fresh same target acceptance',decision('fresh',actor='mert'),'mert')
 check('closing pending offer',offer('close','saner','mert'),'mert')
 close=[h.update('households/'+HOME,{},mask=['deletedAt'],stamps=['deletedAt']),{'delete':h.PREFIX+'users/mert/membership/current'}]
 check('manager closes clean house with pending',close,'mert')
 check('closed house target cannot accept',decision('close'),'saner',403)
 h.check('closed house hides transfer history',get(R+'close','saner'),403)
 # Fresh two-sided decision race: exactly one role outcome.
 reset();setup();check('decision race offer',offer('race'))
 requests=[('saner',decision('race')),('ali',decision('race','cancelled','ali'))]
 with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:results=list(pool.map(lambda pair:h.raw_commit(*pair),requests))
 assert sorted(r[0] for r in results)==[200,403],results
 final=read(R+'race')['status']['stringValue'];assert read('households/'+HOME)['ownerID']['stringValue']==('saner' if final=='accepted' else 'ali')
 h.check('accept versus cancel has one consistent outcome',(200,{}))
 Path('/private/tmp/evortak-dev040-admin-results.json').write_text(json.dumps({'passed':h.PASSED},indent=2));print('ALL ADMIN TRANSFER CHECKS',len(h.PASSED),flush=True)
if __name__=='__main__':run()
