"""EV-34: upgrade legacy demo client fixtures to current atomic history wire.

Not an authorization bypass. All resulting writes use the same non-admin actor.
New negative history tests use raw_commit to prove missing writes are denied.
"""
import copy

def enrich(h, uid, writes):
    result=copy.deepcopy(writes);extra=[]
    for write in result:
        doc=write.get('update',{});name=doc.get('name','');fields=doc.get('fields',{})
        parts=name.removeprefix(h.PREFIX).split('/')
        if len(parts)!=4 or parts[0]!='households' or parts[2]!='tasks' or parts[3]=='_state' or 'done' not in fields:continue
        code,old=h.api('GET','/'+ '/'.join(parts),admin=True)
        if code!=200:continue
        before=old['fields'];was=before.get('done',{}).get('booleanValue');done=fields['done'].get('booleanValue');rev=int(fields['_revision']['integerValue'])
        event=before.get('completionId',{}).get('stringValue')
        if not was and done:
            event=parts[3]+'_'+str(rev)
            fields.setdefault('completionId',h.value(event))
            data={'id':h.value(event),'taskId':h.value(parts[3]),'createdRevision':h.value(rev),'revision':h.value(rev),'completedAt':{'nullValue':None},'undoneAt':{'nullValue':None},'undoneBy':{'nullValue':None}}
            for key in ['title','dueAt','assignedTo','claimedBy','repetition','rotationMemberIds','rotationIndex']:data[key]=before.get(key,{'nullValue':None})
            for key in ['completedBy','completedByName']:data[key]=fields[key]
            extra.append({'update':{'name':h.PREFIX+f'households/{parts[1]}/taskCompletions/{event}','fields':data},'updateTransforms':[{'fieldPath':'completedAt','setToServerValue':'REQUEST_TIME'}]})
        elif was and not done:
            fields.setdefault('completionId',{'nullValue':None})
            if event:
                extra.append(h.update(f'households/{parts[1]}/taskCompletions/{event}',{'undoneBy':uid,'revision':rev},mask=['undoneBy','undoneAt','revision'],stamps=['undoneAt']))
        elif was and done and event:
            fields.setdefault('completionId',h.value(event))
    for event in extra:
        name=event['update']['name'];home=name.removeprefix(h.PREFIX).split('/')[1]
        task=event['update']['fields'].get('taskId')
        if task is None:
            code,doc=h.api('GET','/'+name.removeprefix(h.PREFIX),admin=True)
            task=doc.get('fields',{}).get('taskId') if code==200 else None
        for state in result:
            if state.get('update',{}).get('name')==h.PREFIX+f'households/{home}/tasks/_state' and task is not None:
                state['update']['fields']['historyTaskId']=task
    return result+extra
