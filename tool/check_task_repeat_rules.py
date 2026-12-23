"""P-EV-21.4: reciprocal repeat batches. Loopback demo only; no production data."""
import concurrent.futures,datetime,json
from pathlib import Path
import check_task_participation_rules as participation
import check_household_rules as h

def run():
    participation.run()
    check,commit,api=h.check,h.commit,h.api
    home='repeat-home';prefix=f'households/{home}/tasks/';state=prefix+'_state'
    date=datetime.datetime(2026,12,22,9,tzinfo=datetime.timezone.utc)
    def rev(n):return h.update(state,{'schemaVersion':1,'revision':n})
    def delete(id):return {'delete':h.PREFIX+prefix+id}
    def data(id,n,**changes):
        d=dict(id=id,title='Tekrarlı iş',dueAt=date,done=False,completedAt=None,completedBy=None,completedByName=None,assignedTo='ra',claimedBy=None,repetition='daily',nextTaskId=None,previousTaskId=None,_revision=n)
        d.update(changes);return d
    def write(d,stamp=False):
        w={'update':{'name':h.PREFIX+prefix+d['id'],'fields':{k:({'nullValue':None} if v is None else h.value(v)) for k,v in d.items()}}}
        if stamp:w['updateTransforms']=[{'fieldPath':'completedAt','setToServerValue':'REQUEST_TIME'}]
        return w
    def stored(id,n,**patch):
        result=api('GET','/'+prefix+id,uid='ra');assert result[0]==200
        f=result[1]['fields'];f['_revision']=h.value(n)
        for k,v in patch.items():f[k]={'nullValue':None} if v is None else h.value(v)
        return {'update':{'name':h.PREFIX+prefix+id,'fields':f}}
    def pair(n,parent,child,**changes):
        d=data(parent,n,done=True,completedBy='ra',nextTaskId=child,**changes)
        next=data(child,n,dueAt=d['dueAt']+datetime.timedelta(days=1 if d['repetition']=='daily' else 7),previousTaskId=parent,repetition=d['repetition'],title=d['title'])
        return [rev(n),write(d,True),write(next)]
    check('repeat home fixture',commit('ra',h.home_writes('ra',home)))
    token='c'*64
    check('repeat invitation fixture',commit('ra',[h.invite(token,uid='ra',home=home)]))
    check('repeat second member fixture',commit('rb',h.accept('rb',token,home=home)))
    for label,patch in [('without date',dict(dueAt=None)),('unknown interval',dict(repetition='monthly')),('rotation not released',dict(rotationIndex=0))]:
        check('repeat '+label+' denied',commit('ra',[rev(1),write(data('parent',1,**patch))]),403)
    check('repeat daily create',commit('ra',[rev(1),write(data('parent',1))]))
    p=pair(2,'parent','child')
    check('repeat parent without child denied',commit('ra',p[:2]),403)
    check('repeat child without completing parent denied',commit('ra',[rev(2),p[2]]),403)
    check('repeat outsider full packet denied',commit('outsider',p),403)
    bad=pair(2,'parent','child');bad[2]=write(data('child',2,previousTaskId='other',dueAt=date+datetime.timedelta(days=1)))
    check('repeat wrong backlink denied',commit('ra',bad),403)
    bad=pair(2,'parent','child');bad[2]=write(data('child',2,previousTaskId='parent',dueAt=date))
    check('repeat non-advancing date denied',commit('ra',bad),403)
    check('repeat extra sibling denied',commit('ra',p+[write(data('sibling',2,previousTaskId='parent',dueAt=date+datetime.timedelta(days=1)))]),403)
    check('repeat valid atomic completion and child',commit('ra',p))
    check('repeat second member reads successor',api('GET','/'+prefix+'child',uid='rb'))
    check('repeat stale duplicate packet denied',commit('ra',p),403)
    check('repeat undo without removing child denied',commit('ra',[rev(3),write(data('parent',3))]),403)
    check('repeat child explicit edit weekly/date/title',commit('rb',[rev(3),write(data('child',3,title='Değişti',dueAt=date+datetime.timedelta(days=4),repetition='weekly',previousTaskId='parent'))]))
    check('repeat undo discarding child edits denied',commit('ra',[rev(4),write(data('parent',4)),delete('child')]),403)
    check('repeat undo preserves explicit edits',commit('ra',[rev(4),write(data('parent',4,title='Değişti',dueAt=date+datetime.timedelta(days=4),repetition='weekly')),delete('child')]))
    check('repeat weekly atomic successor',commit('ra',pair(5,'parent','child2',title='Değişti',dueAt=date+datetime.timedelta(days=4),repetition='weekly')))
    child=stored('child2',6,done=True,completedBy='rb',nextTaskId='grandchild')
    child['updateTransforms']=[{'fieldPath':'completedAt','setToServerValue':'REQUEST_TIME'}]
    grandchild=write(data('grandchild',6,title='Değişti',dueAt=date+datetime.timedelta(days=18),repetition='weekly',previousTaskId='child2'))
    check('repeat next occurrence completed by another member',commit('rb',[rev(6),child,grandchild]))
    check('repeat completed child blocks older undo',commit('ra',[rev(7),write(data('parent',7,title='Değişti',dueAt=date+datetime.timedelta(days=4),repetition='weekly')),delete('child2')]),403)
    check('repeat parent delete without detach denied',commit('ra',[rev(7),delete('parent')]),403)
    check('repeat child delete without detach denied',commit('ra',[rev(7),delete('grandchild')]),403)
    check('repeat child deletion cleans completed predecessor',commit('ra',[rev(7),stored('child2',7,nextTaskId=None,repetition=None),delete('grandchild')]))
    check('repeat parent deletion detaches completed child',commit('ra',[rev(8),delete('parent'),stored('child2',8,previousTaskId=None)]))
    check('repeat detached completed child may undo',commit('rb',[rev(9),write(data('child2',9,title='Değişti',dueAt=date+datetime.timedelta(days=11),repetition=None))]))
    check('repeat race fixture',commit('ra',[rev(10),write(data('race',10))]))
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        results=list(pool.map(lambda id:commit('ra',pair(11,'race',id)),['race-a','race-b']))
    assert sorted(result[0] for result in results)==[200,403],results
    check('repeat concurrent completion exactly one winner',(200,{}))
    successes=sum(api('GET','/'+prefix+id,uid='ra')[0]==200 for id in ['race-a','race-b'])
    assert successes==1
    check('repeat concurrent completion exactly one successor',(200,{}))
    Path('/private/tmp/evortak-repeat-rule-results.json').write_text(json.dumps({'project':h.PROJECT,'passed':h.PASSED},indent=2))
    print(f'ALL {len(h.PASSED)} LOCAL DEMO CHECKS PASSED',flush=True)
if __name__=='__main__':run()
