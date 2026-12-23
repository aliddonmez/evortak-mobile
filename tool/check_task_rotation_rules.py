"""P-EV-23.4: targeted task-only backend verification, fixed loopback demo."""
import concurrent.futures,datetime,json
from pathlib import Path
import check_household_rules as h

def run():
    home='rotation-home';prefix=f'households/{home}/tasks/';date=datetime.datetime(2026,12,22,9,tzinfo=datetime.timezone.utc)
    check,commit,api=h.check,h.commit,h.api
    def rev(n):return h.update(prefix+'_state',{'schemaVersion':1,'revision':n})
    def data(id,n,**patch):
        d=dict(id=id,title='Çöp',dueAt=date,done=False,completedAt=None,completedBy=None,completedByName=None,assignedTo='ra',claimedBy=None,repetition='daily',nextTaskId=None,previousTaskId=None,rotationMemberIds=['ra','rb'],rotationIndex=0,_revision=n)
        d.update(patch);return d
    def write(d,stamp=False):
        w={'update':{'name':h.PREFIX+prefix+d['id'],'fields':{k:({'nullValue':None} if v is None else h.value(v)) for k,v in d.items()}}}
        if stamp:w['updateTransforms']=[{'fieldPath':'completedAt','setToServerValue':'REQUEST_TIME'}]
        return w
    def delete(id):return {'delete':h.PREFIX+prefix+id}
    def stored(id,n,**patch):
        code,doc=api('GET','/'+prefix+id,uid='ra');assert code==200
        fields=doc['fields'];fields['_revision']=h.value(n)
        for k,v in patch.items():fields[k]={'nullValue':None} if v is None else h.value(v)
        return {'update':{'name':h.PREFIX+prefix+id,'fields':fields}}
    def pair(n,parent,child,actor='rb',order=None,index=0,previous=None):
        order=order or ['ra','rb'];nextIndex=(index+1)%len(order)
        p=data(parent,n,assignedTo=order[index],rotationMemberIds=order,rotationIndex=index,previousTaskId=previous,done=True,completedBy=actor,nextTaskId=child)
        c=data(child,n,assignedTo=order[nextIndex],rotationMemberIds=order,rotationIndex=nextIndex,previousTaskId=parent,dueAt=date+datetime.timedelta(days=1))
        if previous:p['dueAt']=date+datetime.timedelta(days=1);c['dueAt']=date+datetime.timedelta(days=2)
        return [rev(n),write(p,True),write(c)]
    check('rotation home fixture',commit('ra',h.home_writes('ra',home)))
    for uid,token in [('rb','d'*64),('rc','e'*64)]:
        check('rotation invite '+uid,commit('ra',[h.invite(token,uid='ra',home=home)]))
        check('rotation join '+uid,commit(uid,h.accept(uid,token,home=home)))
    for label,patch in [('one',dict(rotationMemberIds=['ra'])),('duplicate',dict(rotationMemberIds=['ra','ra'])),('foreign',dict(rotationMemberIds=['ra','outsider'])),('over-limit',dict(rotationMemberIds=['ra']*51)),('bad-index',dict(rotationIndex=2)),('negative',dict(rotationIndex=-1)),('wrong-assignee',dict(assignedTo='rc')),('no-repeat',dict(repetition=None)),('no-date',dict(dueAt=None)),('missing-order',dict(rotationMemberIds=None))]:
        check('rotation invalid '+label,commit('ra',[rev(1),write(data('parent',1,**patch))]),403)
    check('rotation outsider write denied',commit('outsider',[rev(1),write(data('parent',1))]),403)
    check('rotation create',commit('ra',[rev(1),write(data('parent',1))]))
    packet=pair(2,'parent','child')
    bad=pair(2,'parent','child');bad[2]=write(data('child',2,previousTaskId='parent',dueAt=date+datetime.timedelta(days=1)))
    check('rotation successor may not keep previous actor/index',commit('rb',bad),403)
    bad=pair(2,'parent','child');bad[2]=write(data('child',2,assignedTo='rc',rotationMemberIds=['ra','rc'],rotationIndex=1,previousTaskId='parent',dueAt=date+datetime.timedelta(days=1)))
    check('rotation successor may not change order',commit('rb',bad),403)
    check('rotation completion missing child denied',commit('rb',packet[:2]),403)
    check('rotation B completes A and next is B',commit('rb',packet))
    _,doc=api('GET','/'+prefix+'child',uid='ra');assert doc['fields']['assignedTo']['stringValue']=='rb'
    check('rotation next wraps to A',commit('rb',pair(3,'child','grandchild',index=1,previous='parent')))
    check('rotation completed child blocks undo',commit('rb',[rev(4),write(data('parent',4)),delete('child')]),403)
    check('rotation undo latest restores B turn',commit('rb',[rev(4),write(data('child',4,assignedTo='rb',rotationIndex=1,previousTaskId='parent',dueAt=date+datetime.timedelta(days=1))),delete('grandchild')]))
    check('rotation undo parent restores A turn',commit('rb',[rev(5),write(data('parent',5)),delete('child')]))
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        results=list(pool.map(lambda id:commit('rb',pair(6,'parent',id)),['race-a','race-b']))
    assert sorted(r[0] for r in results)==[200,403],results
    winner=['race-a','race-b'][[r[0] for r in results].index(200)]
    check('rotation race one accepted completion',(200,{}))
    check('rotation stale completion denied',commit('rb',pair(6,'parent','stale')),403)
    check('rotation child delete requires rotation cleanup',commit('ra',[rev(7),stored('parent',7,nextTaskId=None,repetition=None),delete(winner)]),403)
    check('rotation child delete clears repeat and order',commit('ra',[rev(7),stored('parent',7,nextTaskId=None,repetition=None,rotationMemberIds=None,rotationIndex=None),delete(winner)]))
    check('rotation undo cleaned non-rotating parent',commit('rb',[rev(8),write(data('parent',8,repetition=None,rotationMemberIds=None,rotationIndex=None))]))
    legacy=data('legacy',9,dueAt=None,repetition=None,assignedTo=None,rotationMemberIds=None,rotationIndex=None)
    legacy.pop('rotationMemberIds');legacy.pop('rotationIndex')
    check('rotation legacy create without new fields',commit('ra',[rev(9),write(legacy)]))
    check('rotation legacy claim adds optional null fields',commit('rb',[rev(10),write(data('legacy',10,dueAt=None,repetition=None,assignedTo=None,claimedBy='rb',rotationMemberIds=None,rotationIndex=None))]))
    check('rotation another member cannot release claim',commit('ra',[rev(11),write(data('legacy',11,dueAt=None,repetition=None,assignedTo=None,rotationMemberIds=None,rotationIndex=None))]),403)
    check('rotation own release on migrated legacy',commit('rb',[rev(11),write(data('legacy',11,dueAt=None,repetition=None,assignedTo=None,rotationMemberIds=None,rotationIndex=None))]))
    check('rotation non-rotating completion preserved',commit('ra',[rev(12),write(data('legacy',12,dueAt=None,repetition=None,assignedTo=None,rotationMemberIds=None,rotationIndex=None,done=True,completedBy='ra'),True)]))
    check('rotation departure fixture task',commit('ra',[rev(13),write(data('left',13))]))
    departure=[h.update('households/'+home,{'memberIDs':['ra','rc']},mask=['memberIDs']),{'delete':h.PREFIX+'users/rb/membership/current'},{'delete':h.PREFIX+f'households/{home}/members/rb'}]
    check('rotation member departure',commit('rb',departure))
    check('rotation departed member read denied',api('GET','/'+prefix+'left',uid='rb'),403)
    check('rotation inactive order completion denied',commit('ra',pair(14,'left','not-created',actor='ra')),403)
    check('rotation explicitly repair active order',commit('ra',[rev(14),write(data('left',14,rotationMemberIds=['ra','rc']))]))
    check('rotation repaired order advances',commit('rc',pair(15,'left','repaired',actor='rc',order=['ra','rc'])))
    Path('/private/tmp/evortak-rotation-rule-results.json').write_text(json.dumps({'project':h.PROJECT,'passed':h.PASSED},indent=2))
    print(f'ALL {len(h.PASSED)} TARGETED TASK DEMO CHECKS PASSED',flush=True)
if __name__=='__main__':run()
