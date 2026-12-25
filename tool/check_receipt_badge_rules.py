"""P-EV-46.3 / AC-46.5/6: bounded, ready-only home query; demo loopback only."""
import json,urllib.request
from pathlib import Path
import check_household_rules as h
HOME='receipt-badge-home';P='households/'+HOME+'/'
def check(label,result,expected=200):
 if result[0]!=expected:print('FAIL',label,result,flush=True)
 h.check(label,result,expected)
def query(uid='ali',limit=500,status='ready',home=HOME,verified=True):
 q={'from':[{'collectionId':'expenseReceipts'}]}
 if limit is not None:q['limit']=limit
 if status is not None:q['where']={'fieldFilter':{'field':{'fieldPath':'status'},'op':'EQUAL','value':h.value(status)}}
 return h.api('POST','/households/'+home+':runQuery',{'structuredQuery':q},uid=uid,verified=verified)
def seed(w):check('demo fixture',h.api('POST',':commit',{'writes':w},admin=True))
def run():
 req=urllib.request.Request(h.ORIGIN+'/emulator/v1/projects/demo-evortak/databases/(default)/documents',method='DELETE',headers={'Authorization':'Bearer owner'})
 with urllib.request.urlopen(req) as r:assert r.status==200
 check('home',h.raw_commit('ali',h.home_writes('ali',HOME)))
 for uid,t in [('saner','a'*64),('mert','b'*64)]:
  check('invite '+uid,h.raw_commit('ali',[h.invite(t,uid='ali',home=HOME)]));check('join '+uid,h.raw_commit(uid,h.accept(uid,t,home=HOME)))
 seed([h.update(P+'expenseReceipts/'+i,{'status':s}) for i,s in [('one','ready'),('two','ready'),('pending','pending'),('deleting','deleting')]])
 for uid in ['ali','saner','mert']:
  result=query(uid);check('member bounded ready list '+uid,result)
  docs=[r['document'] for r in result[1] if 'document' in r];assert {d['name'].split('/')[-1] for d in docs}=={'one','two'}
 for name,kwargs in [('no auth',{'uid':None}),('outsider',{'uid':'other'}),('unverified',{'verified':False}),('missing bound',{'limit':None}),('over bound',{'limit':501}),('missing ready filter',{'status':None}),('pending filter',{'status':'pending'}),('deleting filter',{'status':'deleting'}),('other home',{'home':'other-home'})]:
  check(name+' rejected',query(**kwargs),403)
 result=query(limit=1);check('limit1 works',result);assert len([r for r in result[1] if 'document' in r])==1
 # Largest allowed read proves cached member()/home lookups do not exhaust rules access.
 seed([h.update(P+'expenseReceipts/boundary'+str(i),{'status':'ready'}) for i in range(498)])
 result=query();check('500 ready documents remain within rules evaluation budget',result);assert len([r for r in result[1] if 'document' in r])==500
 check('single pending get still allowed',h.api('GET','/'+P+'expenseReceipts/pending',uid='saner'))
 check('member direct write still rejected',h.raw_commit('saner',[h.update(P+'expenseReceipts/one',{'status':'deleting'},mask=['status'],stamps=['updatedAt'])]),403)
 # Remove current members then establish a real close+archive transaction.
 seed([h.update('households/'+HOME,{'memberIDs':['ali']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+'users/mert/membership/current'}])
 check('departed member query denied',query('saner'),403)
 home=h.api('GET','/households/'+HOME,uid='ali')[1]
 grant=h.update('householdArchives/'+HOME,{'homeID':HOME,'name':'Bizim Ev','archivedBy':'ali','authorizedReaderUID':'ali','reason':'lastMember','schemaVersion':1},stamps=['archivedAt']);grant['update']['fields']['createdAt']=home['fields']['createdAt']
 check('archive closing unchanged',h.raw_commit('ali',[h.update('households/'+HOME,{},mask=['deletedAt'],stamps=['deletedAt']),{'delete':h.PREFIX+'users/ali/membership/current'},grant]))
 check('archive ready listing not expanded',query(),403)
 check('archive single ready get stays available',h.api('GET','/'+P+'expenseReceipts/one',uid='ali'))
 Path('docs/dogrulama/DEV-048-sorgu-sonuclar.json').write_text(json.dumps({'project':h.PROJECT,'checks':len(h.PASSED),'passed':h.PASSED,'live':False},ensure_ascii=False,indent=2)+'\n')
 print('ALL',len(h.PASSED),'RECEIPT QUERY CHECKS PASSED',flush=True)
if __name__=='__main__':run()
