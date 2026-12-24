"""EV-41 archive atomicity, privacy and read-only enforcement; fixed demo only."""
import copy,json,concurrent.futures
from pathlib import Path
import check_finance_rules as f
h=f.h
HOME='archive-home';P='households/'+HOME+'/'
def check(label,writes,uid='ali',expected=200):
 r=h.raw_commit(uid,writes)
 if r[0]!=expected:print('ARCHIVE FAILURE',label,r,flush=True)
 h.check(label,r,expected);return r

def grant(home=HOME,reader='ali'):
 code,source=h.api('GET','/households/'+home,uid='ali');assert code==200
 fields={k:h.value(v) for k,v in {'homeID':home,'name':source['fields']['name']['stringValue'],'archivedBy':'ali','authorizedReaderUID':reader,'schemaVersion':1,'reason':'lastMember'}.items()}
 fields['createdAt']=source['fields']['createdAt']
 return {'update':{'name':h.PREFIX+'householdArchives/'+home,'fields':fields},'updateTransforms':[{'fieldPath':'archivedAt','setToServerValue':'REQUEST_TIME'}]}
def closing(home=HOME):return [h.update('households/'+home,{},stamps=['deletedAt'],mask=['deletedAt']),{'delete':h.PREFIX+'users/ali/membership/current'},grant(home)]
def get(label,path,uid='ali',expected=200):h.check(label,h.api('GET','/'+path,uid=uid),expected)
def remove(uid):return [h.update('households/'+HOME,{'memberIDs':['ali']},mask=['memberIDs']),{'delete':h.PREFIX+'users/'+uid+'/membership/current'},{'delete':h.PREFIX+P+'members/'+uid}]
def run():
 check('archive home',h.home_writes('ali',HOME))
 for uid,t in [('saner','a'*64),('mert','b'*64)]:
  check('invite '+uid,[h.invite(t,uid='ali',home=HOME)]);check('join '+uid,h.accept(uid,t,home=HOME),uid)
 check('not last member cannot archive',closing(),expected=403)
 check('ordinary member cannot close/archive',closing(),'saner',403)
 # Normal members leave through the established atomic flow.
 check('Saner leaves before archive',[h.update('households/'+HOME,{'memberIDs':['ali','mert']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+P+'members/saner'}],'saner')
 check('Mert leaves before archive',remove('mert'),'mert')
 for counts in [{'ali':1},{'ali':0,'saner':1},{'ali':'broken'}]:
  h.check('demo guard fixture',h.api('POST',':commit',{'writes':[h.update(P+'finance/state',{'revision':1,'expenseId':'x','lastOp':'x','counts':counts})]},admin=True))
  check('any open or malformed guard blocks archive',closing(),expected=403)
 h.check('clear guard fixture',h.api('POST',':commit',{'writes':[h.update(P+'finance/state',{'revision':1,'expenseId':'x','lastOp':'x','counts':{'ali':0,'saner':0}})]},admin=True))
 batch=closing()
 check('missing archive rejects last-member closure',batch[:2],expected=403)
 check('missing membership deletion rejects archive',[batch[0],batch[2]],expected=403)
 check('missing close marker rejects archive',batch[1:],expected=403)
 bad=copy.deepcopy(batch);bad[2]=grant(reader='saner');check('cannot grant former member access',bad,expected=403)
 bad=copy.deepcopy(batch);bad[2]['update']['fields']['name']=h.value('Forged');check('archive name must match source',bad,expected=403)
 # Seed business snapshots only in demo; permission tests never mutate production.
 seeds={'tasks/task':{'id':'task','title':'Eski görev','done':False},'shopping/item':{'id':'item','name':'Süt','quantity':'1','purchased':True},'taskCompletions/event':{'title':'Silinmiş görev','completedByName':'Ali'},'members/ali':{'displayName':'Ali'}}
 for suffix in ['expenses/expense','expenses/expense/financePayments/pay','expenses/expense/paymentCorrections/correct','billTemplates/series','adminTransfers/transfer']:
  seeds[suffix]={'homeID':HOME,'expenseID':'expense','title':'Kaynak'}
 h.check('demo source fixtures',h.api('POST',':commit',{'writes':[h.update(P+path,d) for path,d in seeds.items()]},admin=True))
 code,before=h.api('GET','/'+P+'tasks/task',uid='ali');assert code==200
 check('archive triple commits together',batch)
 get('archive owner reads grant','householdArchives/'+HOME)
 get('former Saner denied grant','householdArchives/'+HOME,'saner',403)
 get('former Mert denied root','households/'+HOME,'mert',403)
 get('unrelated account denied grant','householdArchives/'+HOME,'other',403)
 for suffix in seeds:
  get('archive reader reads '+suffix,P+suffix)
  get('old member denied '+suffix,P+suffix,'saner',403)
  check('archive reader cannot update '+suffix,[h.update(P+suffix,{'forged':True},mask=['forged'])],expected=403)
  check('archive reader cannot delete '+suffix,[{'delete':h.PREFIX+P+suffix}],expected=403)
 get('technical finance guard stays private',P+'finance/state',expected=403)
 code,after=h.api('GET','/'+P+'tasks/task',uid='ali');assert code==200 and before==after
 h.check('source record unchanged',(200,{}))
 check('archive cannot be changed',[h.update('householdArchives/'+HOME,{'authorizedReaderUID':'saner'},mask=['authorizedReaderUID'])],expected=403)
 check('archive cannot be deleted',[{'delete':h.PREFIX+'householdArchives/'+HOME}],expected=403)
 query={'from':[{'collectionId':'householdArchives'}],'where':{'fieldFilter':{'field':{'fieldPath':'authorizedReaderUID'},'op':'EQUAL','value':h.value('ali')}}}
 h.check('owner filtered archive list',h.api('POST',':runQuery',{'structuredQuery':query},uid='ali'))
 h.check('unfiltered archive list rejected',h.api('POST',':runQuery',{'structuredQuery':{'from':query['from']}},uid='ali'),403)
 # New membership must not revoke our immutable old grant.
 check('owner may create next home',h.home_writes('ali','next-home'))
 get('own archive still readable after new home','householdArchives/'+HOME)
 # Missing guard: genuine old empty house may archive, repeat/parallel one winner.
 race=closing('next-home')
 with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:results=list(pool.map(lambda _:h.raw_commit('ali',race),range(2)))
 assert sorted(x[0] for x in results)==[200,403],results;h.check('parallel missing-guard archive has one winner',(200,{}))
 get('new archive owns second home','householdArchives/next-home')
 # No retroactive archive for a previously closed legacy house.
 h.check('old closed home fixture',h.api('POST',':commit',{'writes':[h.update('households/old-closed',{'name':'Eski ev','ownerID':'ali','memberIDs':['ali']},stamps=['createdAt','deletedAt'])]},admin=True))
 fake=copy.deepcopy(batch[2]);fake['update']['name']=h.PREFIX+'householdArchives/old-closed';fake['update']['fields']['homeID']=h.value('old-closed')
 check('previously closed house cannot acquire retroactive grant',[fake],expected=403)
 print('ALL',len(h.PASSED),'ARCHIVE CHECKS PASSED',flush=True)
 Path('/private/tmp/evortak-dev043-archive-results.json').write_text(json.dumps({'passed':h.PASSED},indent=2))
if __name__=='__main__':run()
