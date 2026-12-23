// Actual new repository transactions are sent raw to the fixed demo backend.
// ignore_for_file: subtype_of_sealed_class
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/admin_transfers/data/firestore_admin_transfer_repository.dart';
import 'package:evortak_mobile/features/admin_transfers/domain/admin_transfer.dart';
import 'package:evortak_mobile/features/expenses/data/firestore_finance_repository.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';
import 'package:evortak_mobile/features/household/data/firestore_invitation_repository.dart';
import 'package:evortak_mobile/features/household/data/firestore_household_repository.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';

import 'finance_notification_wire_test.dart' as finance;
import 'task_wire_backend_test.dart' as wire;

class AdminContext extends finance.FinanceContext {
  @override
  DocumentReference<Map<String, dynamic>> home(String id) =>
      ServerDocument('households/$id', this);
  @override
  DocumentReference<Map<String, dynamic>> invitation(String token) =>
      ServerDocument('invitations/$token', this);
  @override
  HouseholdInvitation decodeInvitation(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return HouseholdInvitation(
      id: doc.id,
      householdId: d['householdID'],
      householdName: d['householdName'],
      createdBy: d['createdBy'],
      expiresAt: (d['expiresAt'] as Timestamp).toDate(),
      status: d['status'],
    );
  }
}

class ServerDocument extends finance.FinanceDocument {
  ServerDocument(String path, this.adminContext) : super(path, adminContext);
  final AdminContext adminContext;
  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    final r = await wire.bridge({
      'op': 'get',
      'path': path,
      'actor': adminContext.actor,
    });
    final d = r['exists'] == true
        ? <String, dynamic>{
            for (final e in (r['document']['fields'] as Map).entries)
              e.key as String: wire.decodeValue(e.value),
          }
        : null;
    return finance.WireDoc<Map<String, dynamic>>(this, d);
  }
}

void main() {
  test('AC-EV-38.3/5/7/8/11 actual transfer transaction, cancellation/rejection/acceptance with 12-person finances and idempotent retries', () async {
    await wire.bridge({'op': 'seed'});
    await wire.bridge({'op': 'expand'});
    final c = AdminContext();
    final names = {
      for (final id in [
        'ali',
        'saner',
        'mert',
        ...List.generate(9, (i) => 'extra$i'),
      ])
        id: id,
    };
    final money = FirestoreFinanceRepository(c, 'wire-home', () => names);
    await money.execute(
      FinanceCommand(
        expenseId: 'expense',
        operationId: 'create',
        kind: 'create',
        expectedRevision: 0,
        payload: {
          'title': 'Korunan masraf',
          'category': 'Market',
          'payer': 'ali',
          'participants': names.keys.toList(),
          'amount': '120',
          'split': 'equal',
          'custom': {},
          'year': 0,
          'month': 0,
          'day': 0,
          'monthly': false,
          'paid': true,
        },
      ),
    );
    Future<Map<String, dynamic>> get(String path) =>
        wire.bridge({'op': 'get', 'path': path, 'actor': c.actor});
    Future<AdminTransfer> request(String id) async {
      final r = await get('households/wire-home/adminTransfers/$id');
      final d = <String, dynamic>{
        for (final e in (r['document']['fields'] as Map).entries)
          e.key as String: wire.decodeValue(e.value),
      };
      for (final k in ['createdAt', 'decidedAt']) {
        if (d[k] is Timestamp) d[k] = (d[k] as Timestamp).toDate();
      }
      return AdminTransfer.decode(d);
    }

    final expenseBefore = await get('households/wire-home/expenses/expense'),
        stateBefore = await get('households/wire-home/finance/state');
    final oldInvite = await FirestoreInvitationRepository(c)
        .create('wire-home');
    final repo = FirestoreAdminTransferRepository(c, 'wire-home');
    await repo.offer('cancel', 'saner');
    final cancel = await request('cancel');
    expect(cancel.pending, true);
    await repo.decide(cancel, 'cancelled');
    await repo.decide(cancel, 'cancelled');
    await repo.offer('reject', 'saner');
    final reject = await request('reject');
    c.actor = 'saner';
    await repo.decide(reject, 'rejected');
    c.actor = 'ali';
    await repo.offer('accept', 'saner');
    final accept = await request('accept');
    c.actor = 'saner';
    await repo.decide(accept, 'accepted');
    await repo.decide(accept, 'accepted');
    c.actor = 'ali';
    await repo.offer('accept', 'saner');
    final house = await get('households/wire-home');
    final hd = house['document']['fields'];
    expect(wire.decodeValue(hd['ownerID']), 'saner');
    expect((wire.decodeValue(hd['memberIDs']) as List).length, 12);
    expect(wire.decodeValue(hd['adminEpoch']), 'accept');
    expect(
      (await get(
        'households/wire-home/expenses/expense',
      ))['document']['fields'],
      expenseBefore['document']['fields'],
    );
    expect(
      (await get('households/wire-home/finance/state'))['document']['fields'],
      stateBefore['document']['fields'],
    );
    await expectLater(
      FirestoreHouseholdRepository(c).leaveHome('wire-home'),
      throwsA(isA<HouseholdFailure>()),
    );
    await expectLater(
      FirestoreInvitationRepository(c).create('wire-home'),
      throwsA(isA<HouseholdFailure>()),
    );
    c.actor = 'saner';
    final invite = await FirestoreInvitationRepository(c).create('wire-home');
    final data = await get('invitations/${invite.id}');
    expect(
      wire.decodeValue(data['document']['fields']['ownerEpoch']),
      'accept',
    );
    expect(invite.id, isNot(oldInvite.id));
    final ali = await wire.bridge({'op': 'inbox', 'actor': 'ali'}),
        saner = await wire.bridge({'op': 'inbox', 'actor': 'saner'});
    expect(
      (ali['documents'] as List).length + (saner['documents'] as List).length,
      6,
    );
    repo.close();
    money.close();
  }, skip: !const bool.fromEnvironment('TASK_WIRE_BACKEND'));
}
