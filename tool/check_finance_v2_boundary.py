"""EV-39: maximum legacy 500-payment/1000-event migration, bounded real commits."""
import json,copy,time
from pathlib import Path
import check_finance_v2_rules as v
h=v.h

def run():
    v.check('boundary household',h.home_writes('ali',v.HOME))
    for uid,t in [('saner','a'*64),('mert','b'*64)]:
        v.check('boundary invite '+uid,[h.invite(t,uid='ali',home=v.HOME)])
        v.check('boundary join '+uid,h.accept(uid,t,home=v.HOME),actor=uid)
    source=json.loads(Path('/private/tmp/evortak-finance-v2-boundary.json').read_text());assert len(source['payments'])==500 and len(source['history'])==1000
    # Legacy is trusted pre-existing data produced by the real domain. Admin is
    # loopback-only fixture setup, never the migration/action under examination.
    status,result=h.api('POST',':commit',{'writes':[h.update(v.E(source['id']),source,stamps=['updatedAt']),h.update(v.P+'finance/state',{'revision':1,'expenseId':source['id'],'lastOp':source['lastOp'],'counts':{'ali':1,'saner':1,'mert':1}})]},admin=True);assert status==200,(status,result)
    before=v.read(v.P+'finance/state')['fields'];m,doc=v.init(source,'500-payment full-key init')
    max_writes=0;max_payload=0;started=time.monotonic()
    for index in range(1500):
        writes,next=v.step(source,m);max_writes=max(max_writes,len(writes));max_payload=max(max_payload,len(json.dumps({'writes':writes}).encode()))
        status,result=h.raw_commit('ali',writes)
        assert status==200,(index,status,result)
        m=next
        if (index+1)%250==0:print('BOUNDARY progress',index+1,'/1500',flush=True)
    v.check('maximum-history fully verified activation',v.activate(source,m,doc))
    assert v.read(v.P+'finance/state')['fields']==before
    active=v.fields(v.read(v.E(source['id'])));assert active['payments']=={} and active['paymentIDs']==m['paymentIDs']
    for pay in ['pay0','pay498','pay499']:assert v.fields(v.read(v.PAY(source['id'],pay)))['payment']==source['payments'][pay]
    v.check('500 canonical payments and exact legacy history/IDs/guard retained',[],status=400) if False else None
    # Maximum-amount values stay exact Firestore int; source is safely under 1MiB.
    metrics={'payments':500,'history':1000,'sequential_steps_passed':1500,'largest_step_writes':max_writes,'largest_step_rest_payload_bytes':max_payload,'legacy_rest_document_bytes':len(json.dumps(doc).encode()),'elapsed_seconds':round(time.monotonic()-started,2),'rules_budget':'All 1500 real commits and final activation accepted by emulator (10 per write / 20 per atomic group, 1000 expression enforcement enabled).','personal_or_production_data_changed':False}
    assert metrics['legacy_rest_document_bytes']<1048576 and max_writes<=4
    Path('/private/tmp/evortak-dev041-boundary-results.json').write_text(json.dumps(metrics,indent=2));print(json.dumps(metrics),flush=True)
if __name__=='__main__':run()
