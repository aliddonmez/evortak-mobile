"""P-EV-45 / AC-45.1..6: real Firestore + Storage emulator, fixed demo only.
No production auth, files or endpoints. Storage multipart protocol + actual bytes.
"""
import base64,concurrent.futures,copy,json,sys,urllib.request,urllib.parse,urllib.error,uuid
from pathlib import Path
import check_household_rules as h
HOME='receipt-home';P='households/'+HOME+'/';Q='receiptQuota/global'
BUCKET='demo-evortak.firebasestorage.app';STORAGE='http://127.0.0.1:9199/v0/b/'+BUCKET+'/o'
PNG=base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+j9XcAAAAASUVORK5CYII=')
count=0;allocated=0

def seed(writes):h.check('demo-only fixture',h.api('POST',':commit',{'writes':writes},admin=True))
def check(label,result,expected=200):
 if result[0]!=expected:print('FAILED',label,result[0],str(result[1])[:900],flush=True)
 h.check(label,result,expected)
def reserve(expense,uid='ali',size=len(PNG),content='image/png',home=HOME,upload=None,quota=True):
 u=upload or str(uuid.uuid4());path=f'receipts/{home}/{expense}/{u}/image';d={'schemaVersion':1,'homeID':home,'expenseID':expense,'creatorUID':uid,'uploadID':u,'path':path,'contentType':content,'size':size,'status':'pending'}
 writes=[h.update(f'households/{home}/expenseReceipts/{expense}',d,stamps=['createdAt','updatedAt'])]
 if quota:writes.append(h.update(Q,{'uploads':count+1,'bytes':allocated+size,'lastHome':home,'lastExpense':expense,'lastUpload':u},stamps=['updatedAt']))
 return u,path,writes

def accepted(label,expense,uid='ali',size=len(PNG)):
 global count,allocated
 r=reserve(expense,uid,size);check(label,h.raw_commit(uid,r[2]));count+=1;allocated+=size;return r

def storage(method,path=None,uid='ali',data=None,extra=None,verified=True,query=''):
 url=STORAGE+(('/'+urllib.parse.quote(path,safe='')) if path else '')+query
 headers={}
 if uid:headers['Authorization']='Firebase '+h.identity(uid,verified)
 if extra:headers.update(extra)
 req=urllib.request.Request(url,data=data,headers=headers,method=method)
 try:
  with urllib.request.urlopen(req,timeout=25) as r:
   b=r.read();return r.status,b
 except urllib.error.HTTPError as e:return e.code,e.read()

def put(path,upload,uid='ali',data=PNG,content='image/png',custom=None,verified=True):
 metadata={'contentType':content,'cacheControl':'private, no-store','metadata':custom or {'uploadID':upload,'creatorUID':uid}}
 boundary='receipt-test-boundary';body=(f'--{boundary}\r\nContent-Type: application/json; charset=utf-8\r\n\r\n'+json.dumps(metadata)+f'\r\n--{boundary}\r\nContent-Type: {content}\r\n\r\n').encode()+data+f'\r\n--{boundary}--\r\n'.encode()
 return storage('POST',uid=uid,data=body,extra={'Content-Type':'multipart/related; boundary='+boundary,'X-Goog-Upload-Protocol':'multipart'},verified=verified,query='?name='+urllib.parse.quote(path,safe=''))

def state(expense,value,uid='ali',home=HOME):return h.raw_commit(uid,[h.update(f'households/{home}/expenseReceipts/{expense}',{'status':value},mask=['status','updatedAt'],stamps=['updatedAt'])])
def getmeta(expense,uid='ali',home=HOME):return h.api('GET',f'/households/{home}/expenseReceipts/{expense}',uid=uid)
def delete(expense,uid='ali',home=HOME):return h.raw_commit(uid,[{'delete':h.PREFIX+f'households/{home}/expenseReceipts/{expense}'}])

def run():
 global count,allocated
 # Only demo state reset. Storage names use fresh upload UUIDs.
 req=urllib.request.Request(h.ORIGIN+'/emulator/v1/projects/demo-evortak/databases/(default)/documents',method='DELETE',headers={'Authorization':'Bearer owner'})
 with urllib.request.urlopen(req) as r:assert r.status==200
 check('create demo home',h.raw_commit('ali',h.home_writes('ali',HOME)))
 for uid,t in [('saner','a'*64),('mert','b'*64)]:
  check('invite '+uid,h.raw_commit('ali',[h.invite(t,uid='ali',home=HOME)]));check('accept '+uid,h.raw_commit(uid,h.accept(uid,t,home=HOME)))
 seed([h.update(P+'expenses/'+e,{'id':e,'creator':'ali','title':'Gerçek test gideri'}) for e in ['one','two','large','race','failed','budget','last']])
 original=h.api('GET','/'+P+'expenses/one',uid='ali')[1]
 for uid,verified in [('mert',True),('other',True),('ali',False),(None,True)]:
  r=reserve('one',uid=uid or 'ali');check('forged creator/outsider/verification '+str(uid)+str(verified),h.raw_commit(uid,r[2],verified),403)
 check('missing expense denied',h.raw_commit('ali',reserve('missing')[2]),403)
 check('reservation without quota denied',h.raw_commit('ali',reserve('one',quota=False)[2]),403)
 for size in [0,1048577]:check('invalid metadata size '+str(size),h.raw_commit('ali',reserve('one',size=size)[2]),403)
 check('invalid MIME metadata denied',h.raw_commit('ali',reserve('one',content='application/zip')[2]),403)
 u,path,w=accepted('creator reserves atomically','one')
 check('member reads metadata',getmeta('one','mert'));check('outsider metadata denied',getmeta('one','other'),403)
 for uid,verified in [('saner',True),('other',True),(None,True),('ali',False)]:check('upload unauthorized '+str(uid)+str(verified),put(path,u,uid,verified=verified),403)
 check('unreserved object denied',put(path.replace(u,str(uuid.uuid4())),u),403)
 check('other home path denied',put(path.replace(HOME,'other-home'),u),403)
 check('other expense path denied',put(path.replace('/one/','/two/'),u),403)
 check('wrong MIME upload denied',put(path,u,content='image/jpeg'),403)
 check('mismatching bytes denied',put(path,u,data=PNG+b'x'),403)
 check('custom metadata injection denied',put(path,u,custom={'uploadID':u,'creatorUID':'ali','public':'true'}),403)
 check('actual creator upload ACK',put(path,u))
 check('overwrite denied',put(path,u),403)
 check('metadata patch denied',storage('PATCH',path,data=b'{"metadata":{"public":"true"}}',extra={'Content-Type':'application/json'}),403)
 check('storage listing denied',storage('GET',query='?prefix=receipts/'),403)
 for uid in ['ali','saner','mert']:
  r=storage('GET',path,uid,query='?alt=media');check('authenticated bytes '+uid,r);assert r[1]==PNG
 check('unauthenticated bytes denied',storage('GET',path,None,query='?alt=media'),403)
 check('outsider bytes denied',storage('GET',path,'other',query='?alt=media'),403)
 check('member cannot mark ready',state('one','ready','mert'),403)
 check('creator confirms ready',state('one','ready'))
 check('metadata cannot change upload identity',h.raw_commit('ali',[h.update(P+'expenseReceipts/one',{'uploadID':str(uuid.uuid4())},mask=['uploadID','updatedAt'],stamps=['updatedAt'])]),403)
 check('member cannot remove metadata',state('one','deleting','mert'),403)
 check('delete without confirmation marker denied',storage('DELETE',path),403)
 check('direct ready metadata deletion denied',delete('one'),403)
 check('metadata budget never decrements',h.raw_commit('ali',[h.update(Q,{'uploads':0,'bytes':0},mask=['uploads','bytes'])]),403)
 check('mark deleting',state('one','deleting'))
 check('noncreator cannot delete bytes',storage('DELETE',path,'mert'),403)
 check('actual delete ACK',storage('DELETE',path),204)
 check('metadata delete after file ACK',delete('one'))
 assert storage('GET',path,query='?alt=media')[0]==404
 h.check('actual bytes absent after deletion',(200,{}))
 u2,path2,_=accepted('replacement consumes new budget not overwritten original','one')
 check('replacement actual upload',put(path2,u2));check('replacement ready',state('one','ready'))
 check('stale old object upload denied',put(path,u),403)
 check('member cannot delete replacement',storage('DELETE',path2,'mert'),403)
 # Failed/partial upload remains truthful. Recovery is an app check; rules do not attest Storage existence.
 uf,pf,_=accepted('pending upload reservation','failed');check('pending metadata readable',getmeta('failed'))
 check('missing file remains 404',storage('GET',pf,query='?alt=media'),404)
 check('cancel partial mark',state('failed','deleting'));check('cancel partial missing file',storage('DELETE',pf),404);check('cancel partial removes only metadata',delete('failed'))
 # Two racing reservations on one expense: counter and metadata have one winner.
 a=reserve('race');b=reserve('race')
 with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:rs=list(pool.map(lambda w:h.raw_commit('ali',w),[a[2],b[2]]))
 assert sorted(x[0] for x in rs)==[200,403],rs
 count+=1;allocated+=len(PNG);h.check('parallel reserve has exactly one winner',(200,{}))
 # Upper-byte boundary real payload (signature-valid is not a claim of image decoding).
 ul,pl,_=accepted('one MiB metadata boundary','large',size=1048576)
 check('oversized actual bytes denied',put(pl,ul,data=PNG+bytes(1048577-len(PNG))),403)
 check('exact max actual bytes',put(pl,ul,data=PNG+bytes(1048576-len(PNG))))
 # Leave preserves source and revokes subsequent authenticated reads.
 seed([h.update('households/'+HOME,{'memberIDs':['ali']},mask=['memberIDs']),{'delete':h.PREFIX+'users/mert/membership/current'},{'delete':h.PREFIX+'users/saner/membership/current'}])
 check('departed member cannot read bytes',storage('GET',path2,'mert',query='?alt=media'),403)
 check('departed member cannot read metadata',getmeta('one','mert'),403)
 assert h.api('GET','/'+P+'expenses/one',uid='ali')[1]==original
 h.check('source expense byte-for-byte unchanged',(200,{}))
 # Budget exhaustion cannot be fixed by malicious decrement or metadata deletion.
 seed([h.update(Q,{'uploads':500,'bytes':524288000,'lastHome':HOME,'lastExpense':'large','lastUpload':ul},stamps=['updatedAt'])]);count=500;allocated=524288000
 check('upload budget cap rejects next reservation',h.raw_commit('ali',reserve('budget')[2]),403)
 # Immutable real archive grant identity/time used by both rule engines.
 r=h.api('GET','/households/'+HOME,uid='ali')[1]
 grant=h.update('householdArchives/'+HOME,{'homeID':HOME,'name':'Bizim Ev','archivedBy':'ali','authorizedReaderUID':'ali','reason':'lastMember','schemaVersion':1},stamps=['archivedAt']);grant['update']['fields']['createdAt']=r['fields']['createdAt']
 close=[h.update('households/'+HOME,{},mask=['deletedAt'],stamps=['deletedAt']),{'delete':h.PREFIX+'users/ali/membership/current'},grant]
 check('archive existing records atomically',h.raw_commit('ali',close))
 check('archive owner reads metadata',getmeta('one'));check('archive owner reads bytes',storage('GET',path2,query='?alt=media'))
 check('archive write mark denied',state('one','deleting'),403);check('archive upload denied',put(path2,u2),403);check('archive file delete denied',storage('DELETE',path2),403)
 check('former Saner denied archive bytes',storage('GET',path2,'saner',query='?alt=media'),403)
 check('archive cannot grant others through metadata',h.raw_commit('ali',[h.update('householdArchives/'+HOME,{'authorizedReaderUID':'mert'},mask=['authorizedReaderUID'])]),403)
 # Old closed houses without an explicit immutable archive grant never gain access.
 seed([{'delete':h.PREFIX+'householdArchives/'+HOME}]);check('legacy closed owner without grant denied',storage('GET',path2,query='?alt=media'),403)
 Path('docs/dogrulama/DEV-047-backend-sonuclar.json').write_text(json.dumps({'project':h.PROJECT,'emulators':['firestore','storage'],'checks':len(h.PASSED),'passed':h.PASSED,'live':False},ensure_ascii=False,indent=2)+'\n')
 print('ALL',len(h.PASSED),'RECEIPT BACKEND CHECKS PASSED',flush=True)
if __name__=='__main__':run()
