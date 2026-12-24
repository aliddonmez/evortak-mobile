"""EV-35: loopback-only bridge; never enriches the Dart-generated request."""
import json,sys
import check_household_rules as h
q=json.load(sys.stdin)
if q['op']=='seed':
    home='wire-home'
    assert h.raw_commit('ali',h.home_writes('ali',home))[0]==200
    for uid,token in [('saner','c'*64),('mert','d'*64)]:
        assert h.raw_commit('ali',[h.invite(token,uid='ali',home=home)])[0]==200
        assert h.raw_commit(uid,h.accept(uid,token,home=home))[0]==200
    for uid,name in [('ali','Ali'),('saner','Saner'),('mert','Mert')]:
        assert h.raw_commit(uid,[h.update('households/'+home+'/members/'+uid,{'displayName':name})])[0]==200
    result={}
elif q['op']=='archive_members_leave':
    # Test setup only: normal authorized departures, no enrichment of archive writes.
    for uid in ['saner','mert']:
        code,doc=h.api('GET','/households/wire-home',uid='ali');assert code==200
        members=[v['stringValue'] for v in doc['fields']['memberIDs']['arrayValue']['values']]
        writes=[h.update('households/wire-home',{'memberIDs':[x for x in members if x!=uid]},mask=['memberIDs']),{'delete':h.PREFIX+'users/'+uid+'/membership/current'},{'delete':h.PREFIX+'households/wire-home/members/'+uid}]
        code,result=h.raw_commit(uid,writes);assert code==200,(code,result)
    result={}
elif q['op']=='get':
    status,doc=h.api('GET','/'+q['path'],uid=q.get('actor','mert'));assert status in [200,404],(status,doc)
    result={'exists':status==200,'document':doc}
elif q['op']=='query':
    if q.get('group') or q.get('filters'):
        query={'from':[{'collectionId':q['path'].split('/')[-1],'allDescendants':bool(q.get('group'))}]}
        filters=[{'fieldFilter':{'field':{'fieldPath':f['field']},'op':'EQUAL','value':f['value']}} for f in q.get('filters',[])]
        if filters:query['where']=filters[0] if len(filters)==1 else {'compositeFilter':{'op':'AND','filters':filters}}
        parent='' if q.get('group') or '/' not in q['path'] else '/'+q['path'].rsplit('/',1)[0]
        status,rows=h.api('POST',parent+':runQuery',{'structuredQuery':query},uid=q['actor']);assert status==200,(status,rows)
        result={'documents':[r['document'] for r in rows if 'document' in r]}
    else:
        status,result=h.api('GET','/'+q['path'],uid=q['actor']);assert status==200,(status,result)
elif q['op']=='expand':
    ids=['ali','saner','mert']+['extra'+str(i) for i in range(9)]
    status,result=h.api('POST',':commit',{'writes':[h.update('households/wire-home',{'memberIDs':ids},mask=['memberIDs'])]},admin=True);assert status==200
elif q['op']=='inbox':
    status,result=h.api('GET','/users/'+q['actor']+'/notifications',uid=q['actor']);assert status==200
elif q['op']=='read':
    status,result=h.api('GET','/households/wire-home/tasks',uid='mert');assert status==200
    status,history=h.api('GET','/households/wire-home/taskCompletions',uid='mert');assert status==200
    result['history']=history.get('documents',[])
elif q['op']=='commit':
    status,result=h.raw_commit(q['actor'],q['writes']);result={'status':status,'result':result}
else:raise ValueError('Unknown operation')
print(json.dumps(result))
