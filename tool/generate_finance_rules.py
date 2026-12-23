"""P-EV-31.3: bounded financial validation, preserving existing non-financial rules."""
from pathlib import Path
p=Path('firebase/firestore.rules');s=p.read_text()
if '// BEGIN EV-39 FINANCE V2' in s:
    raise SystemExit('EV-39 canonical rules are maintained in firebase/firestore.rules; this historical V1 generator must not overwrite them.')
start='    // BEGIN EV-31 FINANCE\n';end='    // END EV-31 FINANCE\n'
if start in s:s=s[:s.index(start)]+s[s.index(end)+len(end):]
block=r'''    // BEGIN EV-31 FINANCE
    function financeMember(home) {
      return verified() && financeMembership(home);
    }
    function financeMembership(home) {
      let uid=request.auth.uid;
      let h=get(/databases/$(database)/documents/households/$(home)).data;
      let m=get(/databases/$(database)/documents/users/$(uid)/membership/current).data;
      return m.householdID==home && !h.keys().hasAny(['deletedAt']) && uid in h.memberIDs;
    }
    function financePath(home) { return /databases/$(database)/documents/households/$(home)/finance/state; }
    function financeClear(home, uid) {
      return !exists(financePath(home)) || get(financePath(home)).data.counts.get(uid,0) == 0;
    }
    function financeAllClear(home) {
      return !exists(financePath(home)) || get(financePath(home)).data.counts.values().toSet().hasOnly([0]);
    }
    function expensePath(home, id) { return /databases/$(database)/documents/households/$(home)/expenses/$(id); }
    function emptyMoney(m) { return m is map && m.values().toSet().hasOnly([0]); }
    function monthDays(y,m) { return m==2 ? ((y%400==0 || (y%4==0 && y%100!=0)) ? 29 : 28) : (m in [4,6,9,11] ? 30 : 31); }
    function fDate(d) {
      return d.year is int && d.month is int && d.day is int && d.anchor is int
        && ((d.year==0 && d.month==0 && d.day==0 && !d.monthly && d.anchor==0)
          || (d.year>=2000 && d.year<=2100 && d.month>=1 && d.month<=12 && d.day>=1 && d.day<=monthDays(d.year,d.month) && d.anchor>=1 && d.anchor<=31));
    }
    function fAllocationAt(d,i) {
      let uid=d.participants[i];let amount=d.shares[uid];let through=d.cumulative[i];
      let before=i==0?0:d.cumulative[i-1];let first=d.shares[d.participants[0]];
      let prior=i==0?amount:d.shares[d.participants[i-1]];
      return validName(d.names[uid],1,200) && amount is int && amount>=0 && through is int && through==before+amount
        && (d.split=='custom' || (amount in [first,first-1] && amount<=prior))
        && (uid==d.payer || ((uid in d.locks)==(d.paid && !d.cancelled && amount>0)));
    }
    function fAllocation(d) {
      return d.participants.size()>0 && d.total>0 && d.total<=9007199254740991
        && d.cumulative[d.cumulative.size()-1]==d.total
        && ((d.payer in d.locks)==(d.locks.removeAll([d.payer]).size()>0));
    }
    function fShape(d,id) {
      return d.size()==31
        && d.id==id && d.names is map && d.names.size()<=1000 && d.names.values().join('').size()<=40000
        && d.participants.size()<=12 && d.participants.toSet().size()==d.participants.size()
        && d.shares.keys().toSet()==d.participants.toSet() && d.cumulative.size()==d.participants.size()
        && d.split in ['equal','custom'] && d.total is int && d.monthly is bool
        && d.payments.size()<=500 && d.locks.size()<=13 && d.locks.toSet().size()==d.locks.size() && d.locks.hasOnly(d.participants.concat([d.payer]))
        && d.revision is int && validId(d.lastOp) && d.updatedAt==request.time
        && (!d.draft || (!d.paid && d.total==0 && d.participants.size()==0 && d.locks.size()==0));
    }
    function fDetails(d) {
      return validName(d.names[d.creator],1,200) && validName(d.names[d.payer],1,200) && validName(d.title,1,500) && d.category in ['Market','Aidat','Elektrik','Su','Doğalgaz','İnternet','Diğer']
        && d.names.keys().hasAll(d.participants.concat([d.creator,d.payer])) && !d.names.values().hasAny(['']) && fDate(d);
    }
    function fEvent(d,old) {
      let e=d.history[d.history.size()-1];
      return e.keys().hasOnly(['op','actor','kind','requestKey','paymentId','at']) && e.op==d.lastOp && e.actor==request.auth.uid
        && d.history.size()<=1000 && d.opIds.size()==d.history.size() && e.requestKey is string && e.requestKey.size()<=20000 && e.paymentId is string && e.at is int && e.at>=0
        && !(e.op in old.get('opIds',[])) && d.opIds==old.get('opIds',[]).concat([e.op])
        && d.history==old.get('history',[]).concat([e]) && d.revision==old.get('revision',0)+1;
    }
    function fProofPath(home,id,i) {return /databases/$(database)/documents/households/$(home)/financeChecks/$(id+'_'+string(i));}
    function fProofEnd(home,d,old) {
      let n=d.participants.size()>old.participants.size()?d.participants.size():old.participants.size();
      return n==0 ? true : getAfter(fProofPath(home,d.id,n-1)).data.operation==d.lastOp;
    }
    function fNextState(home,d,old) {
      let path=financePath(home);let after=getAfter(path).data;
      let previous=exists(path)?get(path).data:{'revision':0,'counts':{}};
      let kind=d.history[d.history.size()-1].kind;
      return after.lastOp==d.lastOp && after.expenseId==d.id && after.revision==previous.revision+1
        && fCounter(d.payer,previous.counts,after.counts,old.locks,d.locks)
        && (old.payer==d.payer || fCounter(old.payer,previous.counts,after.counts,old.locks,d.locks))
        && (kind in ['create','edit','cancel','billPaid','prepare'] ? fProofEnd(home,d,old) : getAfter(fProofPath(home,d.id,-1)).data.operation==d.lastOp);
    }
    function fParties(home,d) { return get(/databases/$(database)/documents/households/$(home)).data.memberIDs.hasAll(d.participants.concat([d.payer])); }
    function fNoPayments(d) { return emptyMoney(d.approved) && emptyMoney(d.pending) && emptyMoney(d.reversing); }
    function fNextBill(home,d,id) {
      let p=get(expensePath(home,d.base)).data;
      let m=p.month==12?1:p.month+1;
      let y=p.year+(p.month==12?1:0);
      return p.creator==request.auth.uid && p.monthly && !p.draft && !p.cancelled
        && d.series==p.series && d.title==p.title && d.category==p.category && d.payer==p.payer
        && d.year==y && d.month==m && d.anchor==p.anchor && d.day==(p.anchor<monthDays(y,m)?p.anchor:monthDays(y,m))
        && d.monthly && d.split=='equal' && id==p.series+'_'+string(y)+'_'+string(m) && d.draft && d.total==0 && !d.paid;
    }
    function fBalance(new,old,uid,field,delta) {
      return new[field].diff(old[field]).affectedKeys().hasOnly([uid]) && new[field].get(uid,0) is int
        && new[field].get(uid,0)>=0 && new[field].get(uid,0)==old[field].get(uid,0)+delta;
    }
    function fPayment(home,d,o) {
      let e=d.history[d.history.size()-1]; let id=e.paymentId;
      let p=d.payments[id]; let before=o.payments.get(id,{}); let kind=e.kind;
      let amount=p.amount; let uid=p.debtor;
      let approvedDelta=kind=='approve'?amount:(kind=='acceptReversal'?-amount:0);
      let pendingDelta=kind=='report'?amount:(kind in ['approve','reject','withdraw']?-amount:0);
      let reverseDelta=kind=='requestReversal'?1:(kind in ['acceptReversal','rejectReversal']?-1:0);
      return d.payments.diff(o.payments).affectedKeys().hasOnly([id]) && validId(id)
        && p.keys().hasOnly(['id','debtor','creditor','amount','status','reversal','requester','revision']) && p.id==id
        && p.debtor!=p.creditor && p.creditor==d.payer && p.debtor in d.participants
        && get(/databases/$(database)/documents/households/$(home)).data.memberIDs.hasAll([p.debtor,p.creditor])
        && amount is int && amount>0 && amount<=d.shares[uid] && p.revision is int
        && p.status in ['pending','approved','rejected','withdrawn','reversed'] && p.reversal in ['none','pending','rejected','accepted'] && p.requester is string
        && ((kind=='report' && !(id in o.payments) && p.debtor==request.auth.uid && p.status=='pending' && p.reversal=='none' && p.requester=='' && p.revision==0 && amount<=o.shares[uid]-o.approved.get(uid,0)-o.pending.get(uid,0))
          || (id in o.payments && p.id==before.id && p.debtor==before.debtor && p.creditor==before.creditor && amount==before.amount && p.revision==before.revision+1 && (
            (kind in ['approve','reject','withdraw'] && before.status=='pending' && p.reversal==before.reversal && p.requester==before.requester
              && ((kind=='approve' && request.auth.uid==p.creditor && p.status=='approved') || (kind=='reject' && request.auth.uid==p.creditor && p.status=='rejected') || (kind=='withdraw' && request.auth.uid==p.debtor && p.status=='withdrawn')))
            || (kind=='requestReversal' && before.status=='approved' && before.reversal!='pending' && request.auth.uid in [p.debtor,p.creditor] && p.status=='approved' && p.reversal=='pending' && p.requester==request.auth.uid)
            || (kind in ['acceptReversal','rejectReversal'] && before.status=='approved' && before.reversal=='pending' && request.auth.uid in [p.debtor,p.creditor] && request.auth.uid!=before.requester && p.requester==before.requester && ((kind=='acceptReversal' && p.status=='reversed' && p.reversal=='accepted') || (kind=='rejectReversal' && p.status=='approved' && p.reversal=='rejected')))
          )))
        && fBalance(d,o,uid,'approved',approvedDelta) && fBalance(d,o,uid,'pending',pendingDelta) && fBalance(d,o,uid,'reversing',reverseDelta)
        && d.approved.get(uid,0)+d.pending.get(uid,0)<=d.shares[uid]
        && d.locks.removeAll([uid,d.payer])==o.locks.removeAll([uid,d.payer])
        && ((uid in d.locks)==(d.approved.get(uid,0)<d.shares[uid] || d.reversing.get(uid,0)>0))
        && ((d.payer in d.locks)==(d.locks.removeAll([d.payer]).size()>0));
    }
    function fCreate(home,id,d) { return d.creator==request.auth.uid && d.names.keys().hasOnly(d.participants.concat([d.creator,d.payer])) && !d.cancelled
        && d.payments=={} && d.approved=={} && d.pending=={} && d.reversing=={}
        && fParties(home,d) && fDetails(d)
        && ((d.history[0].kind=='create' && !d.draft && d.base=='' && d.series==id && (!d.paid || d.payer==request.auth.uid) && fAllocation(d))
          || (d.history[0].kind=='prepare' && fNextBill(home,d,id))); }
    function fChange(home,id,d,o) { return !o.cancelled && (
          (d.history[d.history.size()-1].kind=='edit' && o.creator==request.auth.uid && fNoPayments(o)
            && d.diff(o).affectedKeys().hasOnly(['title','category','payer','names','participants','shares','cumulative','total','split','year','month','day','monthly','anchor','draft','approved','pending','reversing','locks','revision','history','opIds','lastOp','updatedAt'])
            && d.names.diff(o.names).affectedKeys().hasOnly(d.participants.concat([d.creator,d.payer])) && !d.draft && d.approved=={} && d.pending=={} && d.reversing=={}
            && (o.base=='' || (d.year==o.year && d.month==o.month))
            && fDetails(d) && (!o.paid || d.payer==o.payer || d.payer==request.auth.uid) && fParties(home,d) && fAllocation(d))
          || (d.history[d.history.size()-1].kind=='cancel' && o.creator==request.auth.uid && fNoPayments(o) && d.cancelled && d.locks.size()==0
            && d.diff(o).affectedKeys().hasOnly(['cancelled','locks','revision','history','opIds','lastOp','updatedAt']))
          || (d.history[d.history.size()-1].kind=='billPaid' && o.payer==request.auth.uid && !o.paid && !o.draft && d.paid
            && d.diff(o).affectedKeys().hasOnly(['paid','locks','revision','history','opIds','lastOp','updatedAt']) && fParties(home,d) && fAllocation(d))
          || (o.paid && !o.draft
            && d.diff(o).affectedKeys().hasOnly(['payments','approved','pending','reversing','locks','revision','history','opIds','lastOp','updatedAt'])
            && getAfter(fProofPath(home,id,-1)).data.operation==d.lastOp)
        ); }
    match /households/{home}/expenses/{id} {
      allow read: if financeMember(home);
      allow create: if financeMember(home) && fShape(request.resource.data,id) && fEvent(request.resource.data,{})
        && fNextState(home,request.resource.data,{'participants':[],'payer':request.resource.data.payer,'locks':[]})
        && getAfter(fProofPath(home,id,-2)).data.operation==request.resource.data.lastOp;
      allow update: if financeMember(home) && fShape(request.resource.data,id) && fEvent(request.resource.data,resource.data)
        && fNextState(home,request.resource.data,resource.data)
        && getAfter(fProofPath(home,id,-2)).data.operation==request.resource.data.lastOp;
      allow delete: if false;
    }
    function fCounter(uid,before,after,oldLocks,newLocks) {
      let n=after.get(uid,0);let previous=before.get(uid,0);
      return n is int && n>=0 && n==previous+(uid in newLocks?1:0)-(uid in oldLocks?1:0);
    }
    match /households/{home}/finance/{id} {
      allow read: if financeMember(home);
      function stateChange() {
        let d=request.resource.data;
        let path=expensePath(home,d.expenseId);
        let e=getAfter(path).data;
        let old=exists(path)?get(path).data:{'locks':[],'participants':[],'payer':e.payer,'revision':0,'lastOp':''};
        let previous=exists(financePath(home))?get(financePath(home)).data:{'counts':{},'revision':0};
        let oldCounts=previous.counts;
        return id=='state' && d.keys().hasOnly(['revision','expenseId','lastOp','counts']) && d.revision is int && d.revision==previous.revision+1
          && d.counts is map && validId(d.expenseId) && e.id==d.expenseId && e.lastOp==d.lastOp && e.revision==old.revision+1 && e.lastOp!=old.lastOp
          && (e.history[e.history.size()-1].kind in ['create','edit','cancel','billPaid','prepare']
            ? d.counts.diff(oldCounts).affectedKeys().hasOnly(old.participants.concat(e.participants).concat([old.payer,e.payer]))
            : d.counts.diff(oldCounts).affectedKeys().hasOnly([e.payer,e.payments[e.history[e.history.size()-1].paymentId].debtor]));
      }
      allow create, update: if financeMember(home) && stateChange();
      allow delete: if false;
    }
    match /households/{home}/financeChecks/{check} {
      function proof() {
        let p=request.resource.data;let path=expensePath(home,p.expenseId);let e=getAfter(path).data;
        let old=exists(path)?get(path).data:{'participants':[],'locks':[],'revision':0};
        let i=p.index;let n=e.participants.size()>old.participants.size()?e.participants.size():old.participants.size();
        let before=exists(financePath(home))?get(financePath(home)).data.counts:{};
        let after=getAfter(financePath(home)).data.counts;
        let kind=e.history[e.history.size()-1].kind;
        return p.size()==3 && p.index is int && i>=0 && i<n && i<12 && p.operation==e.lastOp && e.revision==old.revision+1
          && kind in ['create','edit','cancel','billPaid'] && check==p.expenseId+'_'+string(i)
          && (i==0?true:getAfter(fProofPath(home,p.expenseId,i-1)).data.operation==p.operation)
          && (i<e.participants.size() && kind!='cancel'?fAllocationAt(e,i):true)
          && (i<old.participants.size()?fCounter(old.participants[i],before,after,old.locks,e.locks):true)
          && (i<e.participants.size()?fCounter(e.participants[i],before,after,old.locks,e.locks):true);
      }
      function paymentProof() {
        let p=request.resource.data;let e=getAfter(expensePath(home,p.expenseId)).data;let old=get(expensePath(home,p.expenseId)).data;
        let before=get(financePath(home)).data.counts;let after=getAfter(financePath(home)).data.counts;
        let debtor=e.payments[e.history[e.history.size()-1].paymentId].debtor;
        return p.size()==3 && p.index==-1 && check==p.expenseId+'_-1' && p.operation==e.lastOp && e.revision==old.revision+1
          && fPayment(home,e,old) && fCounter(debtor,before,after,old.locks,e.locks) && fCounter(e.payer,before,after,old.locks,e.locks);
      }
      function lifecycleProof() {
        let p=request.resource.data;let path=expensePath(home,p.expenseId);let e=getAfter(path).data;
        return p.size()==3 && p.index==-2 && check==p.expenseId+'_-2' && p.operation==e.lastOp
          && (exists(path) ? (e.revision==get(path).data.revision+1 && fChange(home,p.expenseId,e,get(path).data)) : (e.revision==1 && fCreate(home,p.expenseId,e)));
      }
      allow create,update: if financeMember(home) && (request.resource.data.index==-2 ? lifecycleProof() : (request.resource.data.index==-1 ? paymentProof() : proof()));
      allow delete,read: if false;
    }
    // END EV-31 FINANCE
'''

s=s.replace('    match /users/{uid}/membership/current {',block+'    match /users/{uid}/membership/current {',1)
s=s.replace('return homeOwner(home) && uid != request.auth.uid','return homeOwner(home) && financeClear(home,uid) && uid != request.auth.uid')
s=s.replace('return owner(uid) && member(home)\n', 'return owner(uid) && member(home) && financeClear(home,uid)\n')
s=s.replace('&& removed.size() == 1 && removed[0] != request.auth.uid','&& removed.size() == 1 && removed[0] != request.auth.uid && financeClear(home,removed[0])')
s=s.replace('allow update: if homeOwner(home)\n        && request.resource.data.diff(resource.data).affectedKeys().hasOnly([\'deletedAt\'])', 'allow update: if homeOwner(home) && financeAllClear(home)\n        && request.resource.data.diff(resource.data).affectedKeys().hasOnly([\'deletedAt\'])')
s=s.replace(' && financeClear(home,removed[0]) && financeClear(home,removed[0])',' && financeClear(home,removed[0])')
while ' && financeClear(home,removed[0]) && financeClear(home,removed[0])' in s:s=s.replace(' && financeClear(home,removed[0]) && financeClear(home,removed[0])',' && financeClear(home,removed[0])')
p.write_text(s)
