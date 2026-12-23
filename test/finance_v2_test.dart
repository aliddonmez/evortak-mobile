import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_lifecycle.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_engine.dart';
import 'package:evortak_mobile/features/expenses/application/finance_view_model.dart';
import 'package:evortak_mobile/features/expenses/presentation/finance_lifecycle_panel.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';

import 'finance_module_test.dart' as old;
import 'support/fake_household.dart';

class LifecycleFake extends old.FakeFinance
    implements FinanceLifecycleRepository {
  LifecycleFake() : super('ali');
  BillTemplate template = BillTemplate.fromExpense(monthly(), 'template-op');
  final progress = StreamController<String?>.broadcast(sync: true);
  Completer<FinanceLifecycleFeed>? holdFeed;
  String? party, status;
  int saves = 0;
  bool failSaving = false;
  Completer<void>? migrating;
  bool aborted = false;
  @override
  Stream<String?> get migrationProgress => progress.stream;
  @override
  Future<FinanceLifecycleFeed> loadLifecycle({
    String party = 'all',
    String status = 'all',
  }) async {
    this.party = party;
    this.status = status;
    if (holdFeed != null) return holdFeed!.future;
    return FinanceLifecycleFeed(templates: [template]);
  }

  @override
  Future<BillTemplate> ensureTemplate(FinanceRecord r) async => template;
  @override
  Future<void> updateTemplate(
    BillTemplate t,
    Map<String, dynamic> changes,
    String op,
  ) async {
    if (failSaving) throw StateError('offline');
    saves++;
    template = BillTemplate({
      ...t.data,
      ...changes,
      'revision': t.revision + 1,
      'lastOp': op,
    });
  }

  @override
  Future<void> migrateExpense(String id, {bool abort = false}) async {
    progress.add(abort ? null : 'Hazırlanıyor');
    if (abort) {
      aborted = true;
      return;
    }
    if (migrating != null) await migrating!.future;
  }
}

FinanceRecord monthly() => old.apply(
  'create',
  'ali',
  payload: old.details(monthly: true, year: 2027, month: 1, day: 31),
  id: 'bill',
);
void main() {
  test('AC-EV-39.1/2 V1 and canonical V2 round trip preserves identities and money', () {
    var r = old.create();
    r = old.apply(
      'report',
      'saner',
      old: r,
      payload: {'paymentId': 'same-id', 'amount': '10'},
    );
    r = old.apply(
      'approve',
      'ali',
      old: r,
      payload: {'paymentId': 'same-id', 'paymentRevision': 0},
    );
    final wire = FinanceV2Codec.wire(r);
    expect(wire['payments'], isEmpty);
    expect(wire['paymentIDs'], ['same-id']);
    final hydrated = FinanceV2Codec.hydrate(wire, {
      'same-id': r.data['payments']['same-id'],
    });
    expect(hydrated.data, r.data);
    expect(hydrated.ledger('saner').remainingMinor, 2333);
    expect(FinanceV2Codec.hydrate(r.data, {}).data, r.data);
  });
  test(
    'AC-EV-39.1/2 corrupt or incomplete V2 cannot become an empty ledger',
    () {
      final r = old.apply(
        'report',
        'saner',
        old: old.create(),
        payload: {'paymentId': 'pay', 'amount': '10'},
      );
      expect(
        () => FinanceV2Codec.hydrate(FinanceV2Codec.wire(r), {}),
        old.failure,
      );
      expect(
        () => FinanceV2Codec.hydrate({
          ...FinanceV2Codec.wire(r),
          'payments': r.data['payments'],
        }, {}),
        old.failure,
      );
      expect(
        () => FinanceV2Codec.hydrate({
          ...FinanceV2Codec.wire(r),
          'schemaVersion': 3,
        }, {}),
        old.failure,
      );
    },
  );
  test('AC-EV-39.3 separate correction uses original request identity and opposite party', () {
    var r = old.apply(
      'report',
      'saner',
      old: old.create(),
      payload: {'paymentId': 'pay', 'amount': '10'},
    );
    r = old.apply(
      'approve',
      'ali',
      old: r,
      payload: {'paymentId': 'pay', 'paymentRevision': 0},
    );
    r = old.apply(
      'requestReversal',
      'saner',
      old: r,
      payload: {'paymentId': 'pay', 'paymentRevision': 1},
      op: 'request-original',
    );
    final c = PaymentCorrection(
      FinanceV2Codec.correction('home', r, r.history.last, legacy: true),
    );
    expect(c.id, 'request-original');
    expect(c.data['counterparty'], 'ali');
    expect(c.data['createdAt'], r.history.last['at']);
    expect(c.data['legacy'], isTrue);
    expect(c.data['status'], 'pending');
  });
  test('AC-EV-39.9 correction terminal requires a decision and preserves original request', () {
    var r = old.apply(
      'report',
      'saner',
      old: old.create(),
      payload: {'paymentId': 'pay', 'amount': '10'},
    );
    r = old.apply(
      'approve',
      'ali',
      old: r,
      payload: {'paymentId': 'pay', 'paymentRevision': 0},
    );
    r = old.apply(
      'requestReversal',
      'ali',
      old: r,
      payload: {'paymentId': 'pay', 'paymentRevision': 1},
    );
    final raw = FinanceV2Codec.correction(
      'home',
      r,
      r.history.last,
      legacy: false,
    );
    expect(
      () => PaymentCorrection({...raw, 'status': 'accepted'}),
      old.failure,
    );
    expect(
      () => PaymentCorrection({...raw, 'counterparty': 'ali'}),
      old.failure,
    );
    final c = PaymentCorrection({
      ...raw,
      'status': 'accepted',
      'revision': 2,
      'decidedAt': 44,
      'decisionOp': 'accept',
    });
    expect(c.data['requester'], 'ali');
    expect(c.data['counterparty'], 'saner');
  });
  test(
    'AC-EV-39.11 template edits and stopping do not mutate its source expense',
    () {
      final r = monthly();
      final original = r.data;
      final t = BillTemplate.fromExpense(r, 'op');
      final edited = BillTemplate({
        ...t.data,
        'title': 'Elektrik yeni',
        'payer': 'mert',
        'anchor': 30,
        'active': false,
        'revision': 2,
        'lastOp': 'edit',
      });
      expect(r.data, original);
      expect(edited.active, isFalse);
      expect(t.anchor, 31);
    },
  );
  for (final day in [0, 32]) {
    test('AC-EV-39.11 invalid anchor $day rejected', () {
      expect(
        () => BillTemplate({
          ...BillTemplate.fromExpense(monthly(), 'op').data,
          'anchor': day,
        }),
        old.failure,
      );
    });
  }
  test('AC-EV-39.12 template drives new blank period and preserves anchor after February', () {
    final r = monthly();
    final t = BillTemplate.fromExpense(r, 'op');
    final next = FinanceEngine.apply(
      command: FinanceCommand(
        expenseId: t.nextID,
        operationId: 'next',
        kind: 'prepare',
        expectedRevision: 0,
        payload: {'parentRevision': r.revision},
      ),
      previous: null,
      parent: r,
      template: t,
      actor: 'ali',
      members: old.names.keys.toSet(),
      names: old.names,
    );
    expect(next.id, 'bill_2027_2');
    expect(next.data['day'], 28);
    expect(next.data['anchor'], 31);
    expect(next.total, 0);
    expect(next.draft, isTrue);
    expect(next.paid, isFalse);
    expect(next.locked, isEmpty);
    final march = BillTemplate({
      ...t.data,
      'lastMonth': 2,
      'revision': 2,
      'lastOp': 'next',
    });
    final m = FinanceEngine.apply(
      command: FinanceCommand(
        expenseId: march.nextID,
        operationId: 'next2',
        kind: 'prepare',
        expectedRevision: 0,
        payload: {'parentRevision': r.revision},
      ),
      previous: null,
      parent: r,
      template: march,
      actor: 'ali',
      members: old.names.keys.toSet(),
      names: old.names,
    );
    expect(m.data['day'], 31);
    expect(m.total, 0);
  });
  test('AC-EV-39.12 stopped template and departed payer cannot prepare', () {
    final r = monthly();
    final t = BillTemplate.fromExpense(r, 'op');
    for (final changes in [
      {'active': false},
      {'payer': 'departed'},
    ]) {
      final changed = BillTemplate({...t.data, ...changes});
      expect(
        () => FinanceEngine.apply(
          command: FinanceCommand(
            expenseId: changed.nextID,
            operationId: 'next',
            kind: 'prepare',
            expectedRevision: 0,
            payload: {'parentRevision': r.revision},
          ),
          previous: null,
          parent: r,
          template: changed,
          actor: 'ali',
          members: old.names.keys.toSet(),
          names: old.names,
        ),
        old.failure,
      );
    }
  });
  test('AC-EV-39.13 lifecycle passes real server filter selection and discards late UID scope result', () async {
    final f = LifecycleFake();
    final vm = FinanceViewModel(f, 'ali');
    await vm.refreshLifecycle(party: 'creditor', status: 'pending');
    expect(f.party, 'creditor');
    expect(f.status, 'pending');
    f.holdFeed = Completer();
    final future = vm.refreshLifecycle();
    vm.dispose();
    f.holdFeed!.complete(const FinanceLifecycleFeed());
    await future;
    expect(vm.active, isFalse);
  });
  test(
    'AC-EV-39.11/13 saving error preserves template and retry commits once',
    () async {
      final f = LifecycleFake();
      final vm = FinanceViewModel(f, 'ali');
      final original = f.template;
      f.failSaving = true;
      expect(await vm.saveTemplate(original, {'active': false}), isFalse);
      expect(f.template.active, isTrue);
      expect(vm.error, isNotNull);
      f.failSaving = false;
      expect(await vm.saveTemplate(original, {'active': false}), isTrue);
      expect(f.template.active, isFalse);
      expect(f.saves, 1);
      vm.dispose();
    },
  );
  test('AC-EV-39.5/6 abort does not unlock another concurrent financial action before migration finishes', () async {
    final f = LifecycleFake()..migrating = Completer<void>();
    final vm = FinanceViewModel(f, 'ali');
    final running = vm.migrate(old.create());
    expect(vm.busy, isTrue);
    await vm.migrate(old.create(), abort: true);
    expect(f.aborted, isTrue);
    expect(vm.busy, isTrue);
    f.migrating!.complete();
    await running;
    expect(vm.busy, isFalse);
    vm.dispose();
  });
  testWidgets(
    'AC-EV-39.14 320/2x template form and filters are reachable, cancel writes nothing',
    (t) async {
      await t.binding.setSurfaceSize(const Size(320, 850));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final f = LifecycleFake();
      final vm = FinanceViewModel(f, 'ali');
      await vm.refreshLifecycle();
      final house = FakeHousehold();
      final home = HouseholdViewModel(
        repository: house,
        userId: 'ali',
        verified: () => true,
      );
      home.household = Household(
        id: 'home',
        name: 'Ev',
        ownerId: 'ali',
        memberIds: ['ali', 'saner', 'mert'],
      );
      home.members = [
        const HouseholdMember('ali', 'Ali'),
        const HouseholdMember('saner', 'Saner'),
        const HouseholdMember('mert', 'Mert'),
      ];
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: ListView(
                children: [FinanceLifecyclePanel(model: vm, home: home)],
              ),
            ),
          ),
        ),
      );
      await t.ensureVisible(find.text('Şablonu düzenle / durdur'));
      await t.tap(find.text('Şablonu düzenle / durdur'));
      await t.pumpAndSettle();
      expect(find.text('Aylık fatura şablonu'), findsOneWidget);
      await t.ensureVisible(find.text('Vazgeç'));
      await t.tap(find.text('Vazgeç'));
      await t.pumpAndSettle();
      expect(f.saves, 0);
      expect(t.takeException(), isNull);
      vm.dispose();
      home.dispose();
    },
  );
}
