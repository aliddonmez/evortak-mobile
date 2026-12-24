"""P-EV-18.5 / AC-EV-18.2/3/5. Fixed loopback demo only; no production data."""
import datetime,json,concurrent.futures
from pathlib import Path
import check_shopping_rules as shopping
import check_household_rules as h

def run():
    shopping.run()
    check,commit,api=h.check,h.commit,h.api
    home='task-home';prefix=f'households/{home}/tasks/';state=prefix+'_state';path=prefix+'task'
    def delete(p): return {'delete':h.PREFIX+p}
    def rev(n):return h.update(state,{'schemaVersion':1,'revision':n})
    def fields(n,**extra):return dict(id='task',title='Ortak görev',dueAt=None,done=False,completedAt=None,completedBy=None,completedByName=None,_revision=n,**extra)
    def write(data,stamp=False):
        w={'update':{'name':h.PREFIX+path,'fields':{k:({'nullValue':None} if v is None else h.value(v)) for k,v in data.items()}}}
        if stamp:w['updateTransforms']=[{'fieldPath':'completedAt','setToServerValue':'REQUEST_TIME'}]
        return w
    def package(n,**changes):
        data=fields(n);data.update(changes);return [rev(n),write(data)]
    check('task fixture home',commit('task-owner',h.home_writes('task-owner',home)))
    token='9'*64
    check('task fixture invite',commit('task-owner',[h.invite(token,uid='task-owner',home=home)]))
    check('task fixture second member',commit('task-member',h.accept('task-member',token,home=home)))
    check('task actor real alias',commit('task-member',[h.update(f'households/{home}/members/task-member',{'displayName':'Üye B'})]))
    for uid,verified,label in [(None,True,'guest'),('outsider',True,'outsider'),('task-owner',False,'unverified')]:
        check('task '+label+' write denied',commit(uid,package(1),verified=verified),403)
    check('task without state denied',commit('task-owner',[write(fields(1))]),403)
    check('task initial completion denied',commit('task-owner',package(1,done=True,completedBy='task-owner')),403)
    check('task outsider assignment denied',commit('task-owner',package(1,assignedTo='outsider')),403)
    check('task repetition field denied',commit('task-owner',package(1,repetition='daily')),403)
    check('task invalid title denied',commit('task-owner',package(1,title=' ')),403)
    check('task invalid due date denied',commit('task-owner',package(1,dueAt='not timestamp')),403)
    check('task extra null actor on open denied',commit('task-owner',package(1,completedBy='task-owner')),403)
    check('task invalid batch leaves state absent',api('GET','/'+state,uid='task-owner'),404)
    check('task valid shared create',commit('task-owner',package(1)))
    check('task second member reads',api('GET','/'+path,uid='task-member'))
    check('task outsider read denied',api('GET','/'+path,uid='outsider'),403)
    check('task member query allowed',api('GET','/'+prefix.rstrip('/'),uid='task-member'))
    check('task state deletion denied',commit('task-owner',[delete(state)]),403)
    check('task stale revision denied',commit('task-member',package(1)),403)
    check('task atomic title date edit',commit('task-member',package(2,title='Yeni görev',dueAt=datetime.datetime(2026,12,25,tzinfo=datetime.timezone.utc))))
    # Restore a simple title/date baseline before actor transition checks.
    check('task edit restore baseline',commit('task-member',package(3)))
    completion=fields(4);completion.update(done=True,completedBy='task-member',completedByName='Üye B')
    wrong=dict(completion);wrong['completedBy']='task-owner'
    check('task forged actor denied',commit('task-member',[rev(4),write(wrong,True)]),403)
    wrong=dict(completion);wrong['completedByName']='Sahte ad'
    check('task forged actor alias denied',commit('task-member',[rev(4),write(wrong,True)]),403)
    wrong=dict(completion);wrong['completedAt']=datetime.datetime(2000,1,1,tzinfo=datetime.timezone.utc)
    check('task forged completion time denied',commit('task-member',[rev(4),write(wrong)]),403)
    wrong=dict(completion);wrong['title']='Tamamlarken gizli düzenleme'
    check('task completing with title edit denied',commit('task-member',[rev(4),write(wrong,True)]),403)
    check('task real actor server timestamp accepted',commit('task-member',[rev(4),write(completion,True)]))
    result=api('GET','/'+path,uid='task-owner');check('task real completion readable',result)
    assert result[1]['fields']['completedBy']['stringValue']=='task-member'
    assert 'timestampValue' in result[1]['fields']['completedAt']
    saved={k:v for k,v in result[1]['fields'].items()}
    forged={'update':{'name':h.PREFIX+path,'fields':dict(saved,_revision=h.value(5),completedBy=h.value('task-owner'))}}
    check('task completed history rewrite denied',commit('task-owner',[rev(5),forged]),403)
    changed_title={'update':{'name':h.PREFIX+path,'fields':dict(saved,_revision=h.value(5),title=h.value('Gizli'))}}
    check('task completed title edit denied',commit('task-owner',[rev(5),changed_title]),403)
    check('task valid undo clears actor and time',commit('task-owner',package(5)))
    result=api('GET','/'+path,uid='task-member');assert result[1]['fields']['completedBy']=={'nullValue':None}
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        def finish(uid):
            data=fields(6);data.update(done=True,completedBy=uid)
            return commit(uid,[rev(6),write(data,True)])
        results=list(pool.map(finish,['task-owner','task-member']))
    assert sorted(x[0] for x in results)==[200,403]
    check('task same revision completion exactly one winner',(200,{}))
    check('task delete without revision denied',commit('task-member',[delete(path)]),403)
    check('task valid atomic deletion',commit('task-member',[rev(7),delete(path)]))
    check('task deleted is absent',api('GET','/'+path,uid='task-owner'),404)
    departure=[h.update('households/'+home,{'memberIDs':['task-owner']},mask=['memberIDs']),delete('users/task-member/membership/current'),delete(f'households/{home}/members/task-member')]
    check('task fixture member leaves',commit('task-member',departure))
    check('task departed read denied',api('GET','/'+state,uid='task-member'),403)
    check('task departed write denied',commit('task-member',package(8)),403)
    closing=[h.update('households/'+home,{},mask=['deletedAt'],stamps=['deletedAt']),delete('users/task-owner/membership/current')]
    # EV-41: explicit archive accompanies this last-member closure.
    code,source=api('GET','/households/'+home,uid='task-owner');assert code==200
    grant=h.update('householdArchives/'+home,{'homeID':home,'name':source['fields']['name']['stringValue'],'archivedBy':'task-owner','authorizedReaderUID':'task-owner','reason':'lastMember','schemaVersion':1},stamps=['archivedAt'])
    grant['update']['fields']['createdAt']=source['fields']['createdAt'];closing.append(grant)
    check('task fixture home archived',commit('task-owner',closing))
    check('task archive owner reads preserved snapshot',api('GET','/'+state,uid='task-owner'))
    check('task closed home write denied',commit('task-owner',package(8)),403)
    Path('/private/tmp/evortak-task-rule-results.json').write_text(json.dumps({'project':h.PROJECT,'passed':h.PASSED},indent=2))
    print(f'ALL {len(h.PASSED)} LOCAL DEMO CHECKS PASSED',flush=True)
if __name__=='__main__':run()
