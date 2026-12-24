import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evortak_mobile/features/expenses/data/finance_guard_plan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/archives/data/firestore_home_archive_repository.dart';
import 'package:evortak_mobile/features/archives/domain/home_archive.dart';
import 'package:evortak_mobile/features/expenses/data/firestore_finance_repository.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';

import 'finance_notification_wire_test.dart' as sdk;
import 'finance_module_test.dart' as domain;
import 'task_wire_backend_test.dart' as wire;

void main() {
  test('AC-EV-41 actual closure writer preserves canonical source and repeat/list/read work without membership', () async {
    await wire.bridge({'op': 'seed'});
    final c = sdk.FinanceContext();
    final finances = FirestoreFinanceRepository(
      c,
      'wire-home',
      () => domain.names,
    );
    final record = await finances.execute(
      FinanceCommand(
        expenseId: 'own-share',
        operationId: 'own-create',
        kind: 'create',
        expectedRevision: 0,
        payload: {
          ...domain.details(),
          'participants': ['ali'],
        },
      ),
    );
    final legacy = domain.apply(
      'create',
      'ali',
      id: 'legacy-expense',
      payload: {
        ...domain.details(),
        'participants': ['ali'],
        'title': 'Eski masraf',
      },
    );
    final plan = FinanceGuardPlan(
      next: legacy,
      previous: null,
      counts: {},
      revision: 1,
    );
    final seed = wire.WireBatch(c);
    seed.set(c.home('wire-home').collection('expenses').doc(legacy.id), {
      ...legacy.data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    seed.set(
      c.home('wire-home').collection('finance').doc('state'),
      plan.state,
    );
    for (final p in plan.proofs.entries) {
      seed.set(
        c.home('wire-home').collection('financeChecks').doc(p.key),
        p.value,
      );
    }
    await seed.commit();
    await wire.bridge({'op': 'archive_members_leave'});
    final archives = FirestoreHomeArchiveRepository(c);
    final archived = await archives.archive('wire-home');
    expect(archived.reader, 'ali');
    final again = await archives.archive('wire-home');
    expect(again.archivedAt, archived.archivedAt);
    expect((await archives.list()).single.homeID, 'wire-home');
    final entries = await archives.records(archived, ArchiveSection.expenses);
    expect(entries.map((e) => e.title).toSet(), {record.title, 'Eski masraf'});
    expect(
      entries
          .firstWhere((e) => e.title == record.title)
          .details
          .any((s) => s.contains('100,00')),
      isTrue,
    );
    final raw = await wire.bridge({
      'op': 'get',
      'path': 'households/wire-home/expenses/own-share',
      'actor': 'ali',
    });
    expect(wire.decodeValue(raw['document']['fields']['total']), record.total);
    final membership = await wire.bridge({
      'op': 'get',
      'path': 'users/ali/membership/current',
      'actor': 'ali',
    });
    expect(membership['exists'], isFalse);
    expect(await archives.records(archived, ArchiveSection.tasks), isEmpty);
    archives.close();
    finances.close();
  }, skip: !const bool.fromEnvironment('TASK_WIRE_BACKEND'));
}
