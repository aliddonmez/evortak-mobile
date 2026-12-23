"""EV-39 real V1/V2 migration, lifecycle and adversarial checks. Demo loopback only."""
import copy,json,concurrent.futures
from pathlib import Path
import check_finance_rules as f
h=f.h
HOME='finance-v2-home';P='households/'+HOME+'/';f.HOME=HOME;f.P=P;f.STATE=P+'finance/state'
M=lambda id:P+'financeMigrations/'+id
E=lambda id:P+'expenses/'+id
A=lambda id,rev:P+'financeLegacy/'+id+'/versions/'+str(rev)
PAY=lambda exp,id:E(exp)+'/financePayments/'+id
COR=lambda exp,id:E(exp)+'/paymentCorrections/'+id

def check(label,writes,actor='ali',status=200):
    r=h.raw_commit(actor,writes)
    if r[0]!=status:print('V2 FAILURE',label,r,flush=True)
    h.check(label,r,status)
    return r

def read(path):
    status,doc=h.api('GET','/'+path,uid='ali');assert status==200,(status,doc)
    return doc

def decode(v):
    if 'mapValue'in v:return {k:decode(x) for k,x in v['mapValue'].get('fields',{}).items()}
    if 'arrayValue'in v:return [decode(x) for x in v['arrayValue'].get('values',[])]
    if 'integerValue'in v:return int(v['integerValue'])
    return next(iter(v.values()))
def fields(doc):return {k:decode(v) for k,v in doc['fields'].items()}
def raw(path,fieldmap):return {'update':{'name':h.PREFIX+path,'fields':copy.deepcopy(fieldmap)}}
def marker(source):return {'version':2,'phase':'copying','sourceRevision':source['revision'],'paymentIDs':list(source['payments']),'cursor':0,'lastRequests':{}}
def env(source,pay,pointer=''):return {'homeID':HOME,'expenseID':source['id'],'payment':source['payments'][pay],'correctionID':pointer,'sourceRevision':source['revision']}
def correction(source,event):
    p=source['payments'][event['paymentId']];actor=event['actor']
    return {'id':event['op'],'homeID':HOME,'expenseID':source['id'],'paymentID':event['paymentId'],'requester':actor,'counterparty':p['creditor'] if actor==p['debtor'] else p['debtor'],'status':'pending','revision':1,'createdAt':event['at'],'decidedAt':None,'decisionOp':None,'sourceRevision':source['revision'],'legacy':True}
def init(source,label='migration init'):
    id=source['id'];doc=read(E(id));m=marker(source)
    if label=='migration init':
        for key in ['version','cursor','sourceRevision']:
            bad=h.update(M(id),m);bad['update']['fields'][key]={'doubleValue':float(m[key])}
            check('migration '+key+' must be int',[raw(A(id,source['revision']),doc['fields']),bad],status=403)
    check(label,[raw(A(id,source['revision']),doc['fields']),h.update(M(id),m)])
    return m,doc

def step(source,m):
    id=source['id'];n=copy.deepcopy(m);n['cursor']+=1;writes=[]
    if m['cursor']<len(m['paymentIDs']):
        pay=m['paymentIDs'][m['cursor']];writes.append(h.update(PAY(id,pay),env(source,pay)))
    else:
        event=source['history'][m['cursor']-len(m['paymentIDs'])];kind=event['kind'];pay=event['paymentId']
        if kind=='requestReversal':
            n['lastRequests'][pay]=event['op'];writes+=[h.update(COR(id,event['op']),correction(source,event)),h.update(PAY(id,pay),env(source,pay,event['op']))]
        elif kind in ['acceptReversal','rejectReversal']:
            cid=m['lastRequests'][pay];d=fields(read(COR(id,cid)));d.update(status='accepted' if kind=='acceptReversal' else 'rejected',revision=2,decidedAt=event['at'],decisionOp=event['op'])
            writes.append(h.update(COR(id,cid),d))
    writes.append(h.update(M(id),n));return writes,n

def activate(source,m,doc):
    wire=copy.deepcopy(doc['fields']);wire['payments']=h.value({});wire['paymentIDs']=h.value(m['paymentIDs']);wire['schemaVersion']=h.value(2)
    return [raw(E(source['id']),wire),h.update(M(source['id']),{**m,'phase':'active'})]

def migrate(source,attacks=False):
    m,doc=init(source);id=source['id']
    if attacks:
        check('no unauthenticated migration read-proof write',[h.update(M(id),m)],actor='outsider',status=403)
        forged={**m,'cursor':2};check('cannot skip payment/history cursor',[h.update(M(id),forged)],status=403)
        check('cannot activate incomplete copies',activate(source,{**m,'cursor':len(m['paymentIDs'])+len(source['history'])},doc),status=403)
        # A legal V1 next operation is blocked during copying.
        following=copy.deepcopy(f.fixtures['steps'][5]['record']);check('old client cannot write while copying',f.writes(following),status=403)
        check('safe copying abort',[h.update(M(id),{**m,'phase':'aborted'})])
        assert read(E(id))['fields']==doc['fields']
        # Restart reuses immutable archive; no source deletion/rewrite.
        check('restart aborted migration',[h.update(M(id),m)])
    for _ in range(len(m['paymentIDs'])+len(source['history'])):
        w,n=step(source,m)
        if attacks and m['cursor']==0:
            bad=copy.deepcopy(w);bad[0]['update']['fields']['payment']['mapValue']['fields']['amount']=h.value(1)
            check('stage copy must exactly preserve original amount',bad,status=403)
            check('payment without cursor receipt denied',w[:-1],status=403)
        check('migration cursor '+str(m['cursor']),w);m=n
    check('fully validated activation',activate(source,m,doc))
    activated=fields(read(E(id)));original=fields(doc)
    assert {k:v for k,v in activated.items() if k not in ['schemaVersion','paymentIDs','payments']}=={k:v for k,v in original.items() if k!='payments'}
    h.check('activation preserves original expense fields/identities/guard',(200,{}))
    if attacks:
        check('active old snapshot rollback denied',[raw(E(id),doc['fields'])],status=403)
        check('active marker cannot be aborted',[h.update(M(id),{**m,'phase':'aborted'})],status=403)
        check('frozen archive cannot be rewritten',[raw(A(id,source['revision']),doc['fields'])],status=403)
    return m

def v2write(record,previous,pointer='',correction_data=None):
    batch=f.writes(record)
    d=copy.deepcopy(record);d['schemaVersion']=2;d['paymentIDs']=list(d['payments']);d['payments']={}
    batch[0]=h.update(E(d['id']),d,stamps=['updatedAt'])
    event=record['history'][-1];pay=event['paymentId']
    if pay:
        batch.append(h.update(PAY(record['id'],pay),env(record,pay,pointer)))
        if correction_data is not None:batch.append(h.update(COR(record['id'],correction_data['id']),correction_data))
    return batch

def run():
    check('v2 household',h.home_writes('ali',HOME))
    for uid,t in [('saner','a'*64),('mert','b'*64)]:
        check('v2 invite '+uid,[h.invite(t,uid='ali',home=HOME)])
        check('v2 join '+uid,h.accept(uid,t,home=HOME),actor=uid)
    for i in range(5):
        record=f.fixtures['steps'][i]['record'];f.accept('legacy realistic transition '+str(i),record['history'][-1]['actor'],record)
        if i==3:
            staged,staged_doc=init(record,'first generation migration before interruption')
            w,staged=step(record,staged);check('partial first generation copy',w)
            check('abort partial first generation',[h.update(M(record['id']),{**staged,'phase':'aborted'})])
            assert read(E(record['id']))['fields']==staged_doc['fields']

    source=f.records['expense'];guard=read(f.STATE)['fields'];m=migrate(source,attacks=True)
    assert fields(read(A('expense',source['revision']-1)))['revision']==source['revision']-1
    h.check('restart after V1 write uses new archive and retains old archive',(200,{}))
    assert read(f.STATE)['fields']==guard
    pay=next(iter(source['payments']));canonical=fields(read(PAY('expense',pay)));assert canonical['payment']==source['payments'][pay]
    assert fields(read(COR('expense',source['history'][3]['op'])))['status']=='accepted'
    h.check('canonical migration retains actual accepted reversal',(200,{}))
    query={'from':[{'collectionId':'financePayments','allDescendants':True}],'where':{'fieldFilter':{'field':{'fieldPath':'homeID'},'op':'EQUAL','value':h.value(HOME)}}}
    h.check('home-filtered canonical group query',h.api('POST',':runQuery',{'structuredQuery':query},uid='ali'))
    h.check('outsider cannot read canonical group',h.api('POST',':runQuery',{'structuredQuery':query},uid='outsider'),403)
    h.check('global unscoped canonical query denied',h.api('POST',':runQuery',{'structuredQuery':{'from':query['from']}},uid='ali'),403)

    # No orphan money/source mutation; completed history is immutable.
    check('canonical amount cannot change alone',[h.update(PAY('expense',pay),{**canonical,'payment':{**canonical['payment'],'amount':1}})],status=403)
    check('canonical delete forbidden',[{'delete':h.PREFIX+PAY('expense',pay)}],status=403)
    check('correction delete forbidden',[{'delete':h.PREFIX+COR('expense',source['history'][3]['op'])}],status=403)
    following=f.fixtures['steps'][5]['record'];batch=v2write(following,source)
    check('V2 creator edits after accepted reversal',batch)
    # Current finance state counters updated exactly once, never reset by migration.
    f.revision+=1;f.counts={k:int(v['integerValue']) for k,v in batch[1]['update']['fields']['counts']['mapValue']['fields'].items()};f.records[following['id']]=copy.deepcopy(following)
    check('duplicate V2 operation cannot run again',batch,status=403)
    # New V2 source / canonical transition adversarial checks.
    first=copy.deepcopy(f.fixtures['initial']);first['id']='fresh';first['series']='fresh'
    batch=v2write(first,None)
    bad=copy.deepcopy(batch);bad[0]['update']['fields']['paymentIDs']=h.value(['nonexistent'])
    check('new V2 cannot reference nonexistent canonical payments',bad,status=403)
    check('new V2 paid expense',batch)
    f.revision+=1;f.counts={k:int(v['integerValue']) for k,v in batch[1]['update']['fields']['counts']['mapValue']['fields'].items()};f.records['fresh']=first
    report=copy.deepcopy(f.fixtures['steps'][1]['record']);report['id']='fresh';report['series']='fresh'
    batch=v2write(report,first)
    check('V2 reserve cannot omit canonical write',batch[:-1],actor='saner',status=403)
    check('V2 debtor reports atomically',batch,actor='saner')
    f.revision+=1;f.counts={k:int(v['integerValue']) for k,v in batch[1]['update']['fields']['counts']['mapValue']['fields'].items()};f.records['fresh']=report
    approval=copy.deepcopy(f.fixtures['steps'][2]['record']);approval['id']='fresh';approval['series']='fresh';batch=v2write(approval,report)
    check('V2 cannot approve own payment',batch,actor='saner',status=403)
    check('V2 creditor approves atomic reserve',batch)
    # Direct forged guard/canonical changes are denied even alongside a valid proposal.
    bad=copy.deepcopy(batch);bad[-1]['update']['fields']['payment']['mapValue']['fields']['amount']=h.value(1)
    check('stale/forged canonical proposal denied',bad,status=403)
    def accept_v2(label,r,actor='ali'):
        batch=v2write(r,f.records.get(r['id']));check(label,batch,actor=actor)
        f.revision+=1;f.counts={k:int(v['integerValue']) for k,v in batch[1]['update']['fields']['counts']['mapValue']['fields'].items()};f.records[r['id']]=copy.deepcopy(r)
    current=fields(read(f.STATE));f.revision=current['revision'];f.counts=current['counts']
    f.records['fresh']=approval
    request=copy.deepcopy(f.fixtures['steps'][3]['record']);request.update(id='fresh',series='fresh')
    event=request['history'][-1];pending=correction(request,event);pending['legacy']=False
    proposal=v2write(request,approval,pointer=event['op'],correction_data=pending)
    bad=copy.deepcopy(proposal);bad[-1]['update']['fields']['revision']={'doubleValue':1.0}
    check('correction revision must be int on create',bad,actor='saner',status=403)
    check('new canonical correction request',proposal,actor='saner')
    current=fields(read(f.STATE));f.revision=current['revision'];f.counts=current['counts'];f.records['fresh']=request
    decision=copy.deepcopy(f.fixtures['steps'][4]['record']);decision.update(id='fresh',series='fresh')
    decided={**pending,'status':'accepted','revision':2,'decidedAt':decision['history'][-1]['at'],'decisionOp':decision['lastOp']}
    proposal=v2write(decision,request,pointer=event['op'],correction_data=decided)
    bad=copy.deepcopy(proposal);bad[-1]['update']['fields']['revision']={'doubleValue':2.0}
    check('correction decision revision must be int',bad,status=403)
    check('canonical correction cannot self-accept',proposal,actor='saner',status=403)
    check('canonical counterparty decision',proposal)
    current=fields(read(f.STATE));f.revision=current['revision'];f.counts=current['counts'];f.records['fresh']=decision
    # Exercise the real 20-access budget with disjoint participant sets in V2.
    ids=['ali','saner','mert']+['old'+str(i) for i in range(9)];newids=['new'+str(i) for i in range(12)]
    st,res=h.api('POST',':commit',{'writes':[h.update('households/'+HOME,{'memberIDs':ids+newids},mask=['memberIDs'])]},admin=True);assert st==200
    wide=copy.deepcopy(f.fixtures['initial']);wide.update(id='wide-v2',series='wide-v2',participants=ids,names={u:u for u in ids},shares={u:834 if i<4 else 833 for i,u in enumerate(ids)},cumulative=[],locks=ids)
    total=0
    for uid in ids:total+=wide['shares'][uid];wide['cumulative'].append(total)
    accept_v2('V2 twelve participant paid allocation',wide)
    changed=copy.deepcopy(wide);changed.update(participants=newids,shares={u:10000 if i==0 else 0 for i,u in enumerate(newids)},cumulative=[10000]*12,split='custom',locks=['ali',newids[0]],revision=2,lastOp='wide-v2-edit')
    changed['names'].update({u:u for u in newids});changed['opIds'].append('wide-v2-edit');changed['history'].append({**changed['history'][-1],'op':'wide-v2-edit','kind':'edit'})
    accept_v2('V2 twelve old to twelve different participants atomic guard',changed)
    race=copy.deepcopy(f.fixtures['initial']);race.update(id='race-v2',series='race-v2');accept_v2('V2 race fixture',race)
    proposals=[]
    for r in f.fixtures['race']:
        r=copy.deepcopy(r);r.update(id='race-v2',series='race-v2');proposals.append(v2write(r,race))
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        outcomes=list(pool.map(lambda w:h.raw_commit('saner',w),proposals))
    assert sorted(r[0] for r in outcomes)==[200,403],outcomes
    h.check('V2 concurrent reserves have exactly one winner',(200,{}))
    race_current=fields(read(E('race-v2')));assert sum(race_current['pending'].values())<=race_current['shares']['saner']
    h.check('V2 parallel result cannot overreserve',(200,{}))
    # An independent template supersedes the legacy monthly capability.
    current=fields(read(f.STATE));f.revision=current['revision'];f.counts=current['counts']
    bill=copy.deepcopy(f.fixtures['steps'][7]['record']);f.accept('legacy monthly source before independent template','ali',bill)
    template={'id':bill['series'],'creator':bill['creator'],'payer':bill['payer'],'title':bill['title'],'category':bill['category'],'anchor':bill['anchor'],'active':True,'revision':1,'lastOp':'template-start','lastYear':bill['year'],'lastMonth':bill['month'],'sourceID':bill['id']}
    check('independent template adopts legacy series',[h.update(P+'billTemplates/'+template['id'],template)])
    stopped={**template,'active':False,'revision':2,'lastOp':'template-stop'}
    check('template stop does not touch old expense',[h.update(P+'billTemplates/'+template['id'],stopped)])
    next_bill=copy.deepcopy(f.fixtures['steps'][9]['record'])
    check('old client cannot bypass stopped canonical template',f.writes(next_bill),status=403)
    resumed={**stopped,'active':True,'revision':3,'lastOp':'template-resume'}
    check('template resume is explicit creator action',[h.update(P+'billTemplates/'+template['id'],resumed)])
    check('old client cannot bypass edited canonical template even active',f.writes(next_bill),status=403)
    print('ALL',len(h.PASSED),'FINANCE V2 CHECKS PASSED',flush=True)
    Path('/private/tmp/evortak-dev041-v2-results.json').write_text(json.dumps({'passed':h.PASSED},indent=2))
if __name__=='__main__':run()
