import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/expenses/data/firestore_finance_repository.dart';
import 'package:evortak_mobile/features/expenses/data/finance_guard_plan.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';
import 'package:evortak_mobile/features/expenses/application/finance_view_model.dart';

import 'task_wire_backend_test.dart' as wire;
import 'finance_notification_wire_test.dart' as sdk;
import 'finance_module_test.dart' as domain;

// P-EV-39.2/4/6: execute real migrator, repository, queries and ViewModel against rules.
void main() {
  test('AC-EV-39 real legacy history migration and template lifecycle, filtered queries and repeated period', () async {
    await wire.bridge({'op': 'seed'});
    final c = sdk.FinanceContext();
    final repo = FirestoreFinanceRepository(c, 'wire-home', () => domain.names);
    FinanceRecord? old;
    var stateRevision = 0;
    var counts = <String, int>{};
    Future<void> legacy(
      String kind,
      String actor,
      Map<String, dynamic> payload,
    ) async {
      c.actor = actor;
      final r = domain.apply(kind, actor, old: old, payload: payload);
      final plan = FinanceGuardPlan(
        next: r,
        previous: old,
        counts: counts,
        revision: stateRevision,
      );
      final batch = wire.WireBatch(c);
      batch.set(c.home('wire-home').collection('expenses').doc(r.id), {
        ...r.data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(
        c.home('wire-home').collection('finance').doc('state'),
        plan.state,
      );
      for (final proof in plan.proofs.entries) {
        batch.set(
          c.home('wire-home').collection('financeChecks').doc(proof.key),
          proof.value,
        );
      }
      await batch.commit();
      old = r;
      counts = (plan.state['counts'] as Map).cast<String, int>();
      stateRevision++;
    }

    await legacy('create', 'ali', domain.details());
    await legacy('report', 'saner', {'paymentId': 'pay', 'amount': '10'});
    await legacy('approve', 'ali', {'paymentId': 'pay', 'paymentRevision': 0});
    await legacy('requestReversal', 'saner', {
      'paymentId': 'pay',
      'paymentRevision': 1,
    });
    await legacy('rejectReversal', 'ali', {
      'paymentId': 'pay',
      'paymentRevision': 2,
    });
    await legacy('requestReversal', 'saner', {
      'paymentId': 'pay',
      'paymentRevision': 3,
    });
    await legacy('acceptReversal', 'ali', {
      'paymentId': 'pay',
      'paymentRevision': 4,
    });
    final preserved = old!.data;
    final progress = <String?>[];
    final sub = repo.migrationProgress.listen(progress.add);
    await repo.migrateExpense(old!.id);
    final migrated = (await repo.load()).single;
    expect(migrated.data, preserved);
    expect(migrated.storageVersion, 2);
    expect(progress.whereType<String>(), isNotEmpty);
    await repo.migrateExpense(old!.id); // Idempotent completed migration.
    final feed = await repo.loadLifecycle();
    expect(feed.payments.length, 1);
    expect(feed.corrections.length, 2);
    expect(feed.corrections.map((c) => c.data['status']).toSet(), {
      'rejected',
      'accepted',
    });
    c.actor = 'saner';
    final mine = await repo.loadLifecycle(party: 'debtor', status: 'reversed');
    expect(mine.payments.length, 1);
    expect(mine.corrections, isEmpty);
    final requested = await repo.loadLifecycle(party: 'requester');
    expect(requested.payments, isEmpty);
    expect(requested.corrections.length, 2);
    c.actor = 'mert';
    final none = await repo.loadLifecycle(party: 'debtor');
    expect(none.payments, isEmpty);
    // Native ViewModel remains bound to Ali; aliases are never backend authority.
    c.actor = 'ali';
    final vm = FinanceViewModel(repo, 'ali');
    final created = await vm.execute(
      'create',
      expenseId: 'monthly',
      payload: domain.details(
        monthly: true,
        year: 2027,
        month: 1,
        day: 31,
        paid: false,
      ),
    );
    expect(created, isNotNull);
    final before = created!.data;
    final t = await repo.ensureTemplate(created);
    await repo.updateTemplate(t, {
      'title': 'Yeni şablon',
      'anchor': 30,
      'payer': 'mert',
      'active': false,
    }, 'stop');
    final frozen = (await repo.load()).firstWhere((r) => r.id == created.id);
    expect(frozen.data, before);
    final stopped = (await repo.loadLifecycle()).templates.single;
    expect(stopped.active, isFalse);
    await repo.updateTemplate(stopped, {'active': true}, 'resume');
    final resumed = (await repo.loadLifecycle()).templates.single;
    c.actor = 'saner';
    await expectLater(
      repo.updateTemplate(resumed, {'title': 'forged'}, 'forged'),
      throwsA(anything),
    );
    c.actor = 'ali';
    await vm.refresh();
    final feb = await vm.nextPeriod(vm.find('monthly')!);
    expect(feb, isNotNull, reason: vm.error);
    expect(feb!.id, 'monthly_2027_2');
    expect(feb.data['day'], 28);
    expect(feb.total, 0);
    expect(feb.draft, isTrue);
    expect(feb.payer, 'mert');
    expect(feb.title, 'Yeni şablon');
    final same = await vm.nextPeriod(vm.find('monthly')!);
    expect(same!.id, feb.id);
    final templates = (await repo.loadLifecycle()).templates;
    final march = await vm.prepareTemplate(templates.single);
    expect(march, isNotNull, reason: vm.error);
    expect(march!.id, 'monthly_2027_3');
    expect(march.data['day'], 30);
    expect(march.total, 0);
    expect((await repo.load()).where((r) => r.id == feb.id).length, 1);
    await sub.cancel();
    vm.dispose();
  }, skip: !const bool.fromEnvironment('TASK_WIRE_BACKEND'));
}
