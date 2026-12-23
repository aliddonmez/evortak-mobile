"""EV-31 direct financial authorization/atomicity on demo emulator only."""
import copy,json,concurrent.futures
from pathlib import Path
import check_household_rules as h
old_value=h.value

def nested_value(value):
    if isinstance(value,dict):return {'mapValue':{'fields':{k:nested_value(v) for k,v in value.items()}}}
    if value is None:return {'nullValue':None}
    if isinstance(value,list):return {'arrayValue':{'values':[nested_value(v) for v in value]}}
    return old_value(value)
h.value=nested_value
HOME='finance-home';P='households/'+HOME+'/';STATE=P+'finance/state'
fixtures=json.loads(Path('/private/tmp/evortak-finance-fixtures.json').read_text())
revision=0;counts={};records={}
def writes(record, state_override=None, n=None):
    next_counts=dict(counts);old=records.get(record['id'],{'locks':[]})
    for uid in set(old['locks']+record['locks']):next_counts[uid]=counts.get(uid,0)+(uid in record['locks'])-(uid in old['locks'])
    state={'revision':revision+1 if n is None else n,'expenseId':record['id'],'lastOp':record['lastOp'],'counts':next_counts}
    if state_override is not None:state.update(state_override)
    result=[h.update(P+'expenses/'+record['id'],record,stamps=['updatedAt']),h.update(STATE,state)]
    if record['history'][-1]['kind'] in ['create','edit','cancel','billPaid']:
        for i in range(max(len(record['participants']),len(old.get('participants',[])))):
            result.append(h.update(P+'financeChecks/'+record['id']+'_'+str(i),{'expenseId':record['id'],'operation':record['lastOp'],'index':i}))
    elif record['history'][-1]['kind']!='prepare':
        result.append(h.update(P+'financeChecks/'+record['id']+'_-1',{'expenseId':record['id'],'operation':record['lastOp'],'index':-1}))
    result.append(h.update(P+'financeChecks/'+record['id']+'_-2',{'expenseId':record['id'],'operation':record['lastOp'],'index':-2}))
    return result
def accept(label,actor,record):
    global revision,counts
    batch=writes(record);result=h.commit(actor,batch);
    if result[0]!=200:print('FINANCE FAILURE',label,result,flush=True)
    h.check(label,result);revision+=1;counts=batch[1]['update']['fields']['counts']['mapValue']['fields'];counts={k:int(v['integerValue']) for k,v in counts.items()};records[record['id']]=copy.deepcopy(record)
def deny(label,actor,record,**kw):h.check(label,h.commit(actor,writes(record,**kw)),403)
def read(id,uid='ali'):return h.api('GET','/'+P+'expenses/'+id,uid=uid)
def run():
    global P,STATE,HOME,revision,counts,records
    h.check('finance household',h.commit('ali',h.home_writes('ali',HOME)))
    for uid,token in [('saner','8'*64),('mert','9'*64)]:
        h.check('finance invitation '+uid,h.commit('ali',[h.invite(token,uid='ali',home=HOME)]))
        h.check('finance join '+uid,h.commit(uid,h.accept(uid,token,home=HOME)))
    initial=fixtures['initial']
    for actor in [None,'outsider'] :deny('finance create denied '+str(actor),actor,initial)
    h.check('unverified finance create denied',h.commit('ali',writes(initial),verified=False),403)
    bad=copy.deepcopy(initial);bad['shares']['saner']+=1
    deny('wrong allocation total denied atomically','ali',bad)
    deny('missing debt guard denied','ali',initial,state_override={'counts':{}})
    h.check('failed creation left no expense',read('expense'),404)
    h.check('expense without guard denied',h.commit('ali',writes(initial)[:1]),403)
    # Every proof is linked to this exact expense revision and operation.
    for index,label in [(-1,'missing lifecycle proof'),(2,'missing first share proof'),(3,'missing intermediate share proof')]:
        batch=writes(initial);batch.pop(index);h.check(label,h.commit('ali',batch),403)
    bad=copy.deepcopy(initial);bad['names']['saner']=123;deny('numeric alias rejected','ali',bad)
    bad=copy.deepcopy(initial);bad['day']=32;deny('invalid calendar date rejected','ali',bad)
    bad=copy.deepcopy(initial);bad['names']['saner']='';deny('empty alias rejected','ali',bad)
    bad=copy.deepcopy(initial);bad['shares']['ali']=3333;bad['shares']['mert']=3334;bad['cumulative']=[3333,6666,10000];deny('equal extra cent out of displayed order rejected','ali',bad)
    bad=copy.deepcopy(initial);bad['shares']['saner']=-1;bad['shares']['mert']=6667;bad['cumulative']=[3334,3333,10000];bad['split']='custom';deny('negative custom share rejected','ali',bad)
    deny('unrelated guard counter tampering rejected','ali',initial,state_override={'counts':{'ali':1,'saner':1,'mert':1,'outsider':1}})
    accept('paid expense allocation and guards atomic','ali',initial)
    for actor in [None,'outsider']:h.check('financial read denied '+str(actor),read('expense',actor),403)
    h.check('member can read expense',read('expense','mert'))
    leave=[h.update('households/'+HOME,{'memberIDs':['ali','mert']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+P+'members/saner'}]
    h.check('debtor cannot leave',h.commit('saner',leave),403)
    h.check('owner cannot remove debtor',h.commit('ali',leave),403)
    close=[h.update('households/'+HOME,{},stamps=['deletedAt'],mask=['deletedAt']),{'delete':h.PREFIX+'users/ali/membership/current'}]
    h.check('creditor cannot close household with debts',h.commit('ali',close),403)
    report=fixtures['steps'][1]['record']
    deny('creditor cannot report debtor payment','ali',report)
    accept('debtor reports partial payment','saner',report)
    approved=fixtures['steps'][2]['record']
    deny('debtor cannot approve own payment','saner',approved)
    deny('unrelated member cannot approve','mert',approved)
    forged=copy.deepcopy(approved);forged['approved']['saner']=3000
    deny('forged approved amount denied','ali',forged)
    bad=copy.deepcopy(report);bad['revision']+=1;bad['lastOp']='forgedEdit';bad['opIds'].append('forgedEdit');bad['history'].append({**bad['history'][-1],'op':'forgedEdit','actor':'ali','kind':'edit'});deny('pending payment prevents creator edit','ali',bad)
    accept('creditor approves exactly once','ali',approved)
    deny('direct duplicate approval replay denied','ali',approved)
    request=fixtures['steps'][3]['record'];accept('debtor requests reversal','saner',request)
    reversal=fixtures['steps'][4]['record'];deny('self reversal acceptance denied','saner',reversal)
    accept('counterparty reverses approved payment','ali',reversal)
    accept('creator edits after reversal','ali',fixtures['steps'][5]['record'])
    deny('noncreator cannot cancel','mert',fixtures['steps'][6]['record'])
    accept('creator cancellation retains history','ali',fixtures['steps'][6]['record'])
    accept('unpaid bill has no debt locks','ali',fixtures['steps'][7]['record'])
    deny('nonpayer cannot mark bill paid','saner',fixtures['steps'][8]['record'])
    accept('payer marks bill paid and opens shares','ali',fixtures['steps'][8]['record'])
    accept('monthly next period has blank amount and clamped date','ali',fixtures['steps'][9]['record'])
    draft=read('bill_2027_2')[1]['fields'];assert draft['total']['integerValue']=='0' and draft['day']['integerValue']=='28'
    h.check('monthly blank amount verified',(200,{}))
    deny('duplicate next period direct replay denied','ali',fixtures['steps'][9]['record'])
    # Fresh expense proposals compete for the exact same expected revision.
    seed=copy.deepcopy(initial);seed['id']='race';seed['series']='race'
    accept('race expense seed','ali',seed)
    proposals=[]
    for data in fixtures['race']:
        r=copy.deepcopy(data);r['id']='race';r['series']='race';proposals.append(writes(r))
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        results=list(pool.map(lambda batch:h.commit('saner',batch),proposals))
    assert sorted(v[0] for v in results)==[200,403],[(v[0],v[1]) for v in results]
    h.check('competing reservations accept only one',(200,{}))
    live=read('race')[1]['fields'];assert len(live['payments']['mapValue']['fields'])==1
    h.check('race left one reservation, no overcommit',(200,{}))
    guard=h.api('GET','/'+STATE,uid='ali')[1]['fields'];revision=int(guard['revision']['integerValue']);counts={u:int(v['integerValue']) for u,v in guard['counts']['mapValue']['fields'].items()}
    # Twelve valid participants exercise document access limits as well as sums.
    ids=['ali','saner','mert']+['extra'+str(i) for i in range(10)]
    h.check('demo-only large home fixture',h.api('POST',':commit',{'writes':[h.update('households/'+HOME,{'memberIDs':ids},mask=['memberIDs'])]},admin=True))
    large=copy.deepcopy(initial);large['id']='large';large['series']='large';large['participants']=ids[:12];large['names']={u:u for u in ids[:12]};large['shares']={u:834 if i<4 else 833 for i,u in enumerate(ids[:12])};large['cumulative']=[]
    total=0
    for u in large['participants']:total+=large['shares'][u];large['cumulative'].append(total)
    large['locks']=ids[:12]
    too=copy.deepcopy(large);too['participants']=ids;too['names']={u:u for u in ids};too['shares']={u:770 if i<3 else 769 for i,u in enumerate(ids)};too['cumulative']=[];total=0
    for u in ids:total+=too['shares'][u];too['cumulative'].append(total)
    too['locks']=ids
    deny('thirteen participants rejected explicitly','ali',too)
    accept('twelve participants and all linked proofs accepted','ali',large)
    extended=ids+['new'+str(i) for i in range(12)]
    h.check('demo-only disjoint membership fixture',h.api('POST',':commit',{'writes':[h.update('households/'+HOME,{'memberIDs':extended},mask=['memberIDs'])]},admin=True))
    changed=copy.deepcopy(large);changed.update({'participants':extended[-12:],'shares':{u:10000 if i==0 else 0 for i,u in enumerate(extended[-12:])},'cumulative':[10000]*12,'split':'custom','locks':['ali',extended[-12]],'revision':2,'lastOp':'largeEdit'})
    changed['names'].update({u:u for u in extended[-12:]});changed['opIds'].append('largeEdit');changed['history'].append({**large['history'][-1],'op':'largeEdit','kind':'edit'})
    accept('twelve old to twelve different participants atomically updates all guards','ali',changed)
    largeCancel=copy.deepcopy(changed);largeCancel.update({'cancelled':True,'locks':[],'revision':3,'lastOp':'largeCancel'});largeCancel['opIds'].append('largeCancel');largeCancel['history'].append({**large['history'][-1],'op':'largeCancel','kind':'cancel'})
    accept('twelve-person cancellation releases every guard','ali',largeCancel)
    # A separate demo home isolates positive guard release and membership departure.
    HOME='finance-settlement';P='households/'+HOME+'/';STATE=P+'finance/state';revision=0;counts={};records={}
    seed=[h.update('households/'+HOME,{'name':'Finans test evi','ownerID':'ali','memberIDs':['ali','saner','mert']},stamps=['createdAt'])]
    for u in ['ali','saner','mert']:seed.extend([h.update('users/'+u+'/membership/current',{'householdID':HOME}),h.update(P+'members/'+u,{'displayName':u})])
    h.check('demo-only isolated settlement home',h.api('POST',':commit',{'writes':seed},admin=True))
    for i,step in enumerate(fixtures['settlement']):
        if i==6:
            leave=[h.update('households/'+HOME,{'memberIDs':['ali','mert']},mask=['memberIDs']),{'delete':h.PREFIX+'users/saner/membership/current'},{'delete':h.PREFIX+P+'members/saner'}]
            h.check('fully paid debtor cannot leave while reversal pending',h.commit('saner',leave),403)
        accept('settlement '+str(i)+' '+step['kind'],step['actor'],step['record'])
        if i==4:assert all(v==0 for v in counts.values());h.check('full approval releases all debt guards',(200,{}))
    assert all(v==0 for v in counts.values())
    h.check('settled member can leave after reversal rejection',h.commit('saner',leave))
    h.check('departed member cannot read finance',read('settlement','saner'),403)
    Path('/private/tmp/evortak-finance-rule-results.json').write_text(json.dumps({'passed':h.PASSED},indent=2))
    print('ALL',len(h.PASSED),'FINANCE DEMO CHECKS PASSED',flush=True)
if __name__=='__main__':
    try:run()
    finally:
        import urllib.request
        try:
            with urllib.request.urlopen(h.ORIGIN+'/emulator/v1/projects/'+h.PROJECT+':ruleCoverage') as response:Path('/private/tmp/evortak-finance-coverage.json').write_bytes(response.read())
        except Exception:pass

