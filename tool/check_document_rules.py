"""P-EV-47.3: real PDF bytes + unchanged attachment protections; fixed demo only."""
import json,urllib.request
from pathlib import Path
import check_receipt_rules as r
h=r.h
PDF=Path('/private/tmp/evortak-dev049-valid.pdf').read_bytes()
assert PDF.startswith(b'%PDF-') and len(PDF)<=1048576

def run():
 req=urllib.request.Request(h.ORIGIN+'/emulator/v1/projects/demo-evortak/databases/(default)/documents',method='DELETE',headers={'Authorization':'Bearer owner'})
 with urllib.request.urlopen(req) as response:assert response.status==200
 r.check('document demo home',h.raw_commit('ali',h.home_writes('ali',r.HOME)))
 for uid,t in [('saner','a'*64),('mert','b'*64)]:
  r.check('invite '+uid,h.raw_commit('ali',[h.invite(t,uid='ali',home=r.HOME)]));r.check('join '+uid,h.raw_commit(uid,h.accept(uid,t,home=r.HOME)))
 r.seed([h.update(r.P+'expenses/pdf',{'id':'pdf','creator':'ali','title':'Synthetic PDF'})])
 before=h.api('GET','/'+r.P+'expenses/pdf',uid='ali')[1]
 for content in ['application/zip','text/plain','application/msword']:
  r.check('unsupported '+content,h.raw_commit('ali',r.reserve('pdf',content=content)[2]),403)
 u,path,writes=r.reserve('pdf',size=len(PDF),content='application/pdf')
 r.check('PDF reservation uses same atomic quota and creator',h.raw_commit('ali',writes))
 r.check('member cannot upload creator PDF',r.put(path,u,'saner',data=PDF,content='application/pdf'),403)
 r.check('wrong image MIME denied for PDF reservation',r.put(path,u,data=PDF,content='image/png'),403)
 r.check('mismatched PDF byte count denied',r.put(path,u,data=PDF+b'x',content='application/pdf'),403)
 r.check('actual PDF upload',r.put(path,u,data=PDF,content='application/pdf'))
 r.check('PDF overwrite denied',r.put(path,u,data=PDF,content='application/pdf'),403)
 r.check('creator marks PDF ready',r.state('pdf','ready'))
 for uid in ['ali','saner','mert']:
  result=r.storage('GET',path,uid,query='?alt=media');r.check('actual PDF bytes '+uid,result);assert result[1]==PDF
 r.check('outsider PDF denied',r.storage('GET',path,'other',query='?alt=media'),403)
 r.check('anonymous PDF denied',r.storage('GET',path,None,query='?alt=media'),403)
 r.check('PDF MIME cannot be edited in place',h.raw_commit('ali',[h.update(r.P+'expenseReceipts/pdf',{'contentType':'image/png'},mask=['contentType','updatedAt'],stamps=['updatedAt'])]),403)
 q={'from':[{'collectionId':'expenseReceipts'}],'where':{'fieldFilter':{'field':{'fieldPath':'status'},'op':'EQUAL','value':h.value('ready')}},'limit':500}
 result=h.api('POST','/households/'+r.HOME+':runQuery',{'structuredQuery':q},uid='saner');r.check('ready badge query includes PDF',result);assert len([x for x in result[1] if 'document' in x])==1
 r.check('member cannot remove PDF',r.state('pdf','deleting','mert'),403)
 r.check('PDF remove requires metadata marker',r.storage('DELETE',path),403)
 r.check('creator marker PDF delete',r.state('pdf','deleting'));r.check('actual PDF delete',r.storage('DELETE',path),204);r.check('PDF metadata removed after ACK',r.delete('pdf'))
 assert h.api('GET','/'+r.P+'expenses/pdf',uid='ali')[1]==before;h.check('expense content unchanged',(200,{}))
 result=h.api('GET','/'+r.Q,uid='ali');r.check('upload quota remains consumed',result);assert int(result[1]['fields']['uploads']['integerValue'])==1
 # Source and Storage keys are the same for PDF and old images; no version/backfill change.
 # Real PDF remains readable only to the last archive owner; no archived writes.
 r.count=1;r.allocated=len(PDF)
 r.seed([h.update(r.P+'expenses/pdfArchive',{'id':'pdfArchive','creator':'ali','title':'Synthetic archived PDF'})])
 u2,p2,w2=r.reserve('pdfArchive',size=len(PDF),content='application/pdf')
 r.check('second PDF reservation',h.raw_commit('ali',w2));r.check('second actual PDF upload',r.put(p2,u2,data=PDF,content='application/pdf'));r.check('second PDF ready',r.state('pdfArchive','ready'))
 r.seed([h.update('households/'+r.HOME,{'memberIDs':['ali']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+'users/mert/membership/current'}])
 source=h.api('GET','/households/'+r.HOME,uid='ali')[1]
 grant=h.update('householdArchives/'+r.HOME,{'homeID':r.HOME,'name':'Bizim Ev','archivedBy':'ali','authorizedReaderUID':'ali','reason':'lastMember','schemaVersion':1},stamps=['archivedAt']);grant['update']['fields']['createdAt']=source['fields']['createdAt']
 r.check('PDF archive closes atomically',h.raw_commit('ali',[h.update('households/'+r.HOME,{},mask=['deletedAt'],stamps=['deletedAt']),{'delete':h.PREFIX+'users/ali/membership/current'},grant]))
 result=r.storage('GET',p2,query='?alt=media');r.check('archive owner reads actual PDF',result);assert result[1]==PDF
 r.check('former member cannot read archived PDF',r.storage('GET',p2,'saner',query='?alt=media'),403)
 r.check('archive PDF delete denied',r.storage('DELETE',p2),403);r.check('archive PDF metadata write denied',r.state('pdfArchive','deleting'),403)
 Path('docs/dogrulama/DEV-049-pdf-backend-sonuclar.json').write_text(json.dumps({'project':h.PROJECT,'checks':len(h.PASSED),'passed':h.PASSED,'live':False,'pdfBytes':len(PDF)},ensure_ascii=False,indent=2)+'\n')
 print('ALL',len(h.PASSED),'PDF BACKEND CHECKS PASSED',flush=True)
if __name__=='__main__':run()
