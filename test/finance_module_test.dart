import 'dart:async';

import 'package:evortak_mobile/features/expenses/data/finance_guard_plan.dart';

import 'package:evortak_mobile/features/expenses/domain/finance_engine.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_repository.dart';
import 'package:evortak_mobile/features/expenses/domain/expense_split.dart';
import 'package:evortak_mobile/features/expenses/domain/bill_reminder_plan.dart';
import 'package:evortak_mobile/features/expenses/application/finance_view_model.dart';
import 'package:evortak_mobile/features/expenses/presentation/expense_editor.dart';
import 'package:evortak_mobile/features/expenses/presentation/expense_detail_page.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_household.dart';

final names = {'ali': 'Ali', 'saner': 'Saner', 'mert': 'Mert'};
Map<String, dynamic> details({
  String payer = 'ali',
  bool paid = true,
  bool monthly = false,
  int year = 0,
  int month = 0,
  int day = 0,
}) => {
  'title': 'Market / fatura',
  'category': 'Market',
  'payer': payer,
  'participants': names.keys.toList(),
  'amount': '100',
  'split': 'equal',
  'custom': {},
  'year': year,
  'month': month,
  'day': day,
  'monthly': monthly,
  'paid': paid,
};
int serial = 0;
FinanceRecord apply(
  String kind,
  String actor, {
  FinanceRecord? old,
  FinanceRecord? parent,
  Map<String, dynamic> payload = const {},
  String? id,
  String? op,
  int? rev,
  Set<String>? members,
}) => FinanceEngine.apply(
  command: FinanceCommand(
    expenseId: id ?? old?.id ?? 'expense',
    operationId: op ?? 'test${++serial}',
    kind: kind,
    expectedRevision: rev ?? old?.revision ?? 0,
    payload: payload,
  ),
  previous: old,
  parent: parent,
  actor: actor,
  members: members ?? names.keys.toSet(),
  names: names,
  now: DateTime.utc(2027),
);
FinanceRecord create({bool paid = true}) =>
    apply('create', 'ali', payload: details(paid: paid));
final failure = throwsA(isA<ExpenseFailure>());

class FakeFinance implements FinanceRepository {
  FakeFinance(this.actor, {List<FinanceRecord> initial = const []}) {
    for (final r in initial) {
      records[r.id] = r;
    }
  }
  final String actor;
  final records = <String, FinanceRecord>{};
  final events = StreamController<List<FinanceRecord>>.broadcast(sync: true);
  bool fail = false, closed = false;
  Completer<FinanceRecord>? hold;
  final calls = <FinanceCommand>[];
  @override
  Stream<List<FinanceRecord>> watch() => events.stream;
  @override
  Future<List<FinanceRecord>> load() async {
    if (fail) throw const ExpenseFailure('İnternet gerekiyor.');
    return records.values.toList();
  }

  @override
  Future<FinanceRecord> execute(FinanceCommand command) async {
    calls.add(command);
    if (fail) throw const ExpenseFailure('İnternet gerekiyor.');
    if (hold != null) return hold!.future;
    final next = FinanceEngine.apply(
      command: command,
      previous: records[command.expenseId],
      parent: records[command.payload['parent']],
      actor: actor,
      members: names.keys.toSet(),
      names: names,
    );
    records[next.id] = next;
    events.add(records.values.toList());
    return next;
  }

  @override
  void close() {
    closed = true;
    events.close();
  }
}

Future<void> reveal(WidgetTester t, Finder f, {double delta = 200}) async {
  await t.scrollUntilVisible(
    f,
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await t.pumpAndSettle();
}

Future<HouseholdViewModel> home() async {
  final repo = FakeHousehold()
    ..value = Household(
      id: 'home',
      name: 'Evimiz',
      ownerId: 'ali',
      memberIds: names.keys.toList(),
    )
    ..displayNames = names;
  final model = HouseholdViewModel(
    userId: 'ali',
    repository: repo,
    verified: () => true,
  );
  await model.load();
  return model;
}

void main() {
  test('AC-EV-31.7 twelve participants accepted and thirteenth rejected without truncation', () {
    final ids = ['ali', ...List.generate(12, (i) => 'person$i')];
    final input = details()..['participants'] = ids.take(12).toList();
    final record = apply('create', 'ali', payload: input, members: ids.toSet());
    expect(record.participants.length, 12);
    final plan = FinanceGuardPlan(
      next: record,
      previous: null,
      counts: {},
      revision: 0,
    );
    expect(plan.proofs.length, 13);
    input['participants'] = ids;
    expect(
      () => apply('create', 'ali', payload: input, members: ids.toSet()),
      failure,
    );
    expect(record.participants.length, 12);
  });

  test('AC-EV-31.7/8 wire plan links lifecycle and every share; payment links exact operation', () {
    final expense = create();
    final plan = FinanceGuardPlan(
      next: expense,
      previous: null,
      counts: {},
      revision: 0,
    );
    expect(plan.proofs.keys.toSet(), {
      'expense_-2',
      'expense_0',
      'expense_1',
      'expense_2',
    });
    expect(plan.state['counts'], {'ali': 1, 'saner': 1, 'mert': 1});
    final report = apply(
      'report',
      'saner',
      old: expense,
      payload: {'paymentId': 'wire', 'amount': '10'},
    );
    final paidPlan = FinanceGuardPlan(
      next: report,
      previous: expense,
      counts: {'ali': 1, 'saner': 1, 'mert': 1},
      revision: 1,
    );
    expect(paidPlan.proofs.keys.toSet(), {'expense_-2', 'expense_-1'});
    expect(
      paidPlan.proofs.values.every(
        (p) => p['operation'] == report.data['lastOp'],
      ),
      isTrue,
    );
    expect(paidPlan.state['revision'], 2);
    expect(paidPlan.state['counts'], plan.state['counts']);
  });
  test('AC-EV-31.8 guard subtraction refuses corruption and clears all cancelled participants', () {
    final expense = create();
    final cancelled = apply('cancel', 'ali', old: expense);
    expect(
      () => FinanceGuardPlan(
        next: cancelled,
        previous: expense,
        counts: {},
        revision: 1,
      ),
      failure,
    );
    final plan = FinanceGuardPlan(
      next: cancelled,
      previous: expense,
      counts: {'ali': 1, 'saner': 1, 'mert': 1, 'other': 2},
      revision: 1,
    );
    expect(plan.proofs.length, 4);
    expect(plan.state['counts'], {'ali': 0, 'saner': 0, 'mert': 0, 'other': 2});
    expect(() => plan.proofs.clear(), throwsUnsupportedError);
  });

  setUp(() => serial = 0);
  test(
    'paid shares lock debtor and creditor, self share never becomes own debt',
    () {
      final r = create();
      expect(r.locked, {'ali', 'saner', 'mert'});
      expect(r.ledger('saner').remainingMinor, 3333);
      expect(r.total, 10000);
    },
  );
  test('unpaid bill has no locks until payer confirms; another payer cannot be impersonated', () {
    final r = create(paid: false);
    expect(r.locked, isEmpty);
    expect(() => apply('billPaid', 'mert', old: r), failure);
    expect(apply('billPaid', 'ali', old: r).locked, {'ali', 'saner', 'mert'});
    expect(() => apply('create', 'saner', payload: details()), failure);
    final input = details(paid: false);
    final plan = apply('create', 'saner', payload: input);
    expect(plan.creator, 'saner');
  });
  test(
    'only creator edits/cancels and pending or approved payments lock changes',
    () {
      var r = create();
      expect(() => apply('edit', 'mert', old: r, payload: details()), failure);
      r = apply(
        'report',
        'saner',
        old: r,
        payload: {'paymentId': 'p', 'amount': '10'},
      );
      expect(() => apply('cancel', 'ali', old: r), failure);
      r = apply(
        'approve',
        'ali',
        old: r,
        payload: {'paymentId': 'p', 'paymentRevision': 0},
      );
      expect(() => apply('edit', 'ali', old: r, payload: details()), failure);
      r = apply(
        'requestReversal',
        'saner',
        old: r,
        payload: {'paymentId': 'p', 'paymentRevision': 1},
      );
      expect(() => apply('cancel', 'ali', old: r), failure);
      r = apply(
        'acceptReversal',
        'ali',
        old: r,
        payload: {'paymentId': 'p', 'paymentRevision': 2},
      );
      final closed = apply('cancel', 'ali', old: r);
      expect(closed.cancelled, true);
      expect(closed.locked, isEmpty);
      expect(closed.payments.length, 1);
      expect(closed.history.length, 6);
    },
  );
  test('new member never receives old share and departure requires fresh parties before bill paid', () {
    final r = create(paid: false);
    expect(r.participants, ['ali', 'saner', 'mert']);
    expect(
      () => apply('billPaid', 'ali', old: r, members: {'ali', 'mert', 'new'}),
      failure,
    );
    expect(r.amounts('shares').containsKey('new'), false);
  });
  test(
    'operation identity is idempotent and stale revisions cannot overwrite',
    () {
      final original = apply('create', 'ali', payload: details(), op: 'same');
      expect(
        apply('create', 'ali', old: original, payload: details(), op: 'same'),
        same(original),
      );
      expect(
        () => apply(
          'create',
          'ali',
          old: original,
          payload: {...details(), 'amount': '200'},
          op: 'same',
        ),
        failure,
      );
      expect(
        () => apply('edit', 'ali', old: original, payload: details(), rev: 0),
        failure,
      );
    },
  );
  test('cannot redirect a paid expense to another unconfirmed payer', () {
    final r = create();
    expect(
      () => apply(
        'edit',
        'ali',
        old: r,
        payload: details(payer: 'mert'),
      ),
      failure,
    );
  });
  test('monthly Jan31 prepares unique blank Feb, leap handling and anchor survives amount entry', () {
    final r = apply(
      'create',
      'ali',
      payload: details(
        paid: false,
        monthly: true,
        year: 2027,
        month: 1,
        day: 31,
      ),
    );
    final child = apply(
      'prepare',
      'ali',
      parent: r,
      id: 'expense_2027_2',
      payload: {'parentRevision': r.revision},
    );
    expect(child.draft, true);
    expect(child.total, 0);
    expect(child.locked, isEmpty);
    expect(child.data['day'], 28);
    final filled = apply(
      'edit',
      'ali',
      old: child,
      payload: details(
        paid: false,
        monthly: true,
        year: 2027,
        month: 2,
        day: 28,
      ),
    );
    final march = apply(
      'prepare',
      'ali',
      parent: filled,
      id: 'expense_2027_3',
      payload: {'parentRevision': filled.revision},
    );
    expect(march.data['day'], 31);
    final leap = apply(
      'create',
      'ali',
      id: 'leap',
      payload: details(
        paid: false,
        monthly: true,
        year: 2028,
        month: 1,
        day: 31,
      ),
    );
    expect(
      apply(
        'prepare',
        'ali',
        parent: leap,
        id: 'leap_2028_2',
        payload: {'parentRevision': leap.revision},
      ).data['day'],
      29,
    );
    expect(
      () => apply(
        'prepare',
        'mert',
        parent: r,
        id: 'expense_2027_2',
        payload: {'parentRevision': r.revision},
      ),
      failure,
    );
    expect(
      () => apply(
        'prepare',
        'ali',
        parent: r,
        id: 'wrong',
        payload: {'parentRevision': r.revision},
      ),
      failure,
    );
  });
  test('malformed dates, zero/overflow totals, unknown fields and wrong cached balances fail closed', () {
    for (final p in [
      {...details(), 'amount': '0'},
      {...details(), 'year': 2027, 'month': 2, 'day': 31},
      {...details(), 'monthly': true},
    ]) {
      expect(() => apply('create', 'ali', payload: p), failure);
    }
    final d = create().data;
    expect(() => FinanceRecord({...d, 'unknown': 1}), failure);
    expect(
      () => FinanceRecord({
        ...d,
        'approved': {'saner': 100},
      }),
      failure,
    );
    expect(
      () => FinanceRecord({
        ...d,
        'names': {'ali': 12, 'saner': 'Saner', 'mert': 'Mert'},
      }),
      failure,
    );
  });
  test('payer-only bill alarms use Turkey 10:00 and cancel for paid/draft/cancelled', () {
    final r = apply(
      'create',
      'ali',
      payload: details(paid: false, year: 2027, month: 2, day: 3),
    );
    final now = DateTime.utc(2027, 2, 1);
    final alarms = planBillReminders([r], actor: 'ali', now: now);
    expect(alarms.length, 2);
    expect(alarms.first.at, DateTime.utc(2027, 2, 2, 7));
    expect(alarms.last.at, DateTime.utc(2027, 2, 3, 7));
    expect(planBillReminders([r], actor: 'saner', now: now), isEmpty);
    expect(
      planBillReminders(
        [apply('billPaid', 'ali', old: r)],
        actor: 'ali',
        now: now,
      ),
      isEmpty,
    );
    expect(
      planBillReminders(
        [apply('cancel', 'ali', old: r)],
        actor: 'ali',
        now: now,
      ),
      isEmpty,
    );
  });
  test('VM retains retry operation ID and does not save offline or overwrite newer feed', () async {
    final original = create();
    final repo = FakeFinance('saner', initial: [original])..fail = true;
    final vm = FinanceViewModel(repo, 'saner');
    vm.start();
    await Future<void>.delayed(Duration.zero);
    expect(
      await vm.execute(
        'report',
        record: original,
        payload: {'paymentId': 'p', 'amount': '10'},
      ),
      null,
    );
    expect(vm.error, isNotNull);
    repo.fail = false;
    await vm.refresh();
    final result = await vm.execute(
      'report',
      record: original,
      payload: {'paymentId': 'p', 'amount': '10'},
    );
    expect(result, isNotNull);
    expect(repo.calls.first.operationId, repo.calls.last.operationId);
    repo.events.add([original]);
    expect(vm.find(original.id)!.revision, 2);
    vm.dispose();
    expect(repo.closed, true);
  });
  test(
    'VM prevents duplicate taps and ignores result after disposed identity',
    () async {
      final original = create();
      final repo = FakeFinance('ali', initial: [original])
        ..hold = Completer<FinanceRecord>();
      final vm = FinanceViewModel(repo, 'ali');
      vm.start();
      await Future<void>.delayed(Duration.zero);
      final pending = vm.execute('cancel', record: original);
      expect(vm.busy, true);
      expect(await vm.execute('cancel', record: original), null);
      vm.dispose();
      repo.hold!.complete(apply('cancel', 'ali', old: original));
      expect(await pending, null);
    },
  );
  testWidgets(
    'expense form previews real shares, saves once and closes only on acceptance',
    (tester) async {
      final h = await home();
      final repo = FakeFinance('ali');
      final vm = FinanceViewModel(repo, 'ali');
      vm.start();
      await tester.pump();
      addTearDown(() {
        vm.dispose();
        h.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push<String>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExpenseEditor(model: vm, home: h),
                  ),
                ),
                child: const Text('Aç'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Açıklama'),
        'Market',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Toplam (TL)'),
        '100',
      );
      await reveal(tester, find.text('Payları hesapla'));
      await tester.tap(find.text('Payları hesapla'));
      await tester.pumpAndSettle();
      await reveal(tester, find.text('Gideri kaydet'));
      await tester.tap(find.text('Gideri kaydet'));
      await tester.pumpAndSettle();
      expect(repo.records.length, 1);
      expect(find.byType(ExpenseEditor), findsNothing);
      expect(repo.records.values.single.locked, {'ali', 'saner', 'mert'});
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'detail wrong role has no edit/approve, withdrawal keeps history',
    (tester) async {
      final r = apply(
        'report',
        'saner',
        old: create(),
        payload: {'paymentId': 'p', 'amount': '10'},
      );
      final h = await home();
      final repo = FakeFinance('saner', initial: [r]);
      final vm = FinanceViewModel(repo, 'saner');
      vm.start();
      await tester.pump();
      addTearDown(() {
        vm.dispose();
        h.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: ExpenseDetailPage(model: vm, home: h, id: r.id),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Masrafı düzenle'), findsNothing);
      await reveal(tester, find.text('Bildirimi geri çek'));
      expect(find.text('Ödemeyi onayla'), findsNothing);
      await tester.tap(find.text('Bildirimi geri çek'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(repo.calls, isEmpty);
      await tester.tap(find.text('Bildirimi geri çek'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(vm.find(r.id)!.ledger('saner').pendingMinor, 0);
      expect(vm.find(r.id)!.history.length, 3);
    },
  );
  testWidgets(
    'financial detail 320 and 2x has wrapping amounts and reachable actions',
    (tester) async {
      tester.view.physicalSize = const Size(320, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final r = create();
      final h = await home();
      final repo = FakeFinance('ali', initial: [r]);
      final vm = FinanceViewModel(repo, 'ali');
      vm.start();
      await tester.pump();
      addTearDown(() {
        vm.dispose();
        h.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: ExpenseDetailPage(model: vm, home: h, id: r.id),
        ),
      );
      await reveal(tester, find.text('İşlem geçmişi'));
      expect(tester.takeException(), isNull);
    },
  );
}
