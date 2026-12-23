import 'package:evortak_mobile/features/expenses/domain/expense_split.dart';
import 'package:evortak_mobile/features/expenses/application/expense_planner_view_model.dart';
import 'package:evortak_mobile/features/expenses/presentation/expense_planner_page.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/presentation/household_page.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/app/invitation_inbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_household.dart';

const people = ['ali', 'saner', 'mert'];
TryMoney money(String value) => TryMoney.parse(value);
final failure = throwsA(isA<ExpenseFailure>());

class Fixture {
  Fixture() {
    repository.value = Household(
      id: 'home',
      name: 'Evimiz',
      ownerId: 'ali',
      memberIds: people,
    );
    repository.displayNames = {'ali': 'Ali', 'saner': 'Saner', 'mert': 'Mert'};
    home = HouseholdViewModel(
      userId: 'ali',
      repository: repository,
      verified: () => verified,
    );
  }
  bool verified = true;
  final repository = FakeHousehold();
  late final HouseholdViewModel home;
  Future<void> load() => home.load();
  Future<void> members(List<String> ids, {String homeId = 'home'}) async {
    repository.value = Household(
      id: homeId,
      name: 'Evimiz',
      ownerId: 'ali',
      memberIds: ids,
    );
    await home.load();
  }

  void dispose() {
    home.dispose();
    repository.events.close();
  }
}

Future<void> reveal(WidgetTester tester, Finder target, double delta) async {
  final page = find.byType(ExpensePlannerPage);
  final scrollable = page.evaluate().isNotEmpty
      ? find.descendant(of: page.last, matching: find.byType(Scrollable)).first
      : find.byType(Scrollable).first;
  await tester.scrollUntilVisible(target, delta, scrollable: scrollable);
  await tester.pumpAndSettle();
}

void main() {
  // P-EV-29.1 / AC-EV-29.1-3
  test('decimal parsing is exact, normalized and accepts comma or dot', () {
    expect(money(' 00012,3 ').minor, 1230);
    expect(money('0.01').minor, 1);
    expect(money('900').text, '900,00');
    expect(money('900.5').label, '900,50 TL');
    expect(
      money(TryMoney.fromMinor(TryMoney.maxMinor).text).minor,
      TryMoney.maxMinor,
    );
  });
  test(
    'rejects ambiguous grouping, precision loss, signs, exponents and overflow',
    () {
      for (final value in [
        '',
        '1.234',
        '1,234.56',
        '1 000',
        '-1',
        '+1',
        '1e3',
        'NaN',
        'Infinity',
        '1,',
        '.5',
        '0.001',
        '90071992547409,92',
        '999999999999999999999999999999999',
      ]) {
        expect(() => money(value), failure, reason: value);
      }
      expect(() => TryMoney.fromMinor(-1), failure);
      expect(() => TryMoney.fromMinor(TryMoney.maxMinor + 1), failure);
    },
  );
  test('100 TL allocates extra cent to displayed first participant', () {
    final split = ExpenseSplit.equal(money('100'), people);
    expect(split.shares.map((s) => s.amount.text), ['33,34', '33,33', '33,33']);
    final reordered = ExpenseSplit.equal(money('100'), [
      'mert',
      'ali',
      'saner',
    ]);
    expect(reordered.shares.first.memberId, 'mert');
    expect(reordered.shares.first.amount.minor, 3334);
  });
  test('cent conservation across small remainders and participant counts', () {
    for (var count = 1; count <= 8; count++) {
      for (var cents = 1; cents <= 101; cents++) {
        final ids = List.generate(count, (i) => 'member$i');
        final split = ExpenseSplit.equal(TryMoney.fromMinor(cents), ids);
        final values = split.shares.map((s) => s.amount.minor).toList();
        expect(values.fold<int>(0, (a, b) => a + b), cents);
        expect(
          values.reduce((a, b) => a > b ? a : b) -
              values.reduce((a, b) => a < b ? a : b),
          lessThanOrEqualTo(1),
        );
        expect(split.shares.map((s) => s.memberId), ids);
      }
    }
  });
  test('empty duplicate invalid participants and zero total are rejected', () {
    for (final ids in <List<String>>[
      [],
      ['ali', 'ali'],
      [''],
      [' ali'],
    ]) {
      expect(() => ExpenseSplit.equal(money('1'), ids), failure);
    }
    expect(() => ExpenseSplit.equal(money('0'), people), failure);
  });
  test('custom 500 200 200 exactly matches 900 and zero share is valid', () {
    final result = ExpenseSplit.custom(money('900'), people, {
      'ali': money('500'),
      'saner': money('200'),
      'mert': money('200'),
    });
    expect(result.shares.map((s) => s.amount.minor), [50000, 20000, 20000]);
    expect(
      ExpenseSplit.custom(
        money('1'),
        ['ali', 'mert'],
        {'ali': money('1'), 'mert': money('0')},
      ).shares.last.amount.minor,
      0,
    );
  });
  test(
    'custom incomplete excess underallocated and unrelated shares are rejected',
    () {
      for (final shares in [
        {'ali': money('500'), 'saner': money('200')},
        {'ali': money('501'), 'saner': money('200'), 'mert': money('200')},
        {'ali': money('499'), 'saner': money('200'), 'mert': money('200')},
        {'ali': money('500'), 'saner': money('200'), 'outsider': money('200')},
      ]) {
        expect(
          () => ExpenseSplit.custom(money('900'), people, shares),
          failure,
        );
      }
      final max = TryMoney.fromMinor(TryMoney.maxMinor);
      expect(
        () => ExpenseSplit.custom(
          max,
          ['ali', 'mert'],
          {'ali': max, 'mert': max},
        ),
        failure,
      );
    },
  );
  test(
    'preview is immutable and input collections cannot alter calculated result',
    () {
      final ids = ['ali', 'saner'];
      final amounts = {'ali': money('1'), 'saner': money('1')};
      final result = ExpenseSplit.custom(money('2'), ids, amounts);
      ids.clear();
      amounts.clear();
      expect(result.shares.length, 2);
      expect(() => result.shares.clear(), throwsUnsupportedError);
    },
  );
  // P-EV-29.2 / AC-EV-29.4/5
  test(
    'VM uses displayed membership order and any draft edit invalidates preview',
    () async {
      final f = Fixture();
      await f.load();
      final vm = ExpensePlannerViewModel(f.home);
      addTearDown(() {
        vm.dispose();
        f.dispose();
      });
      vm.setAmount('100');
      expect(vm.calculate(), true);
      expect(vm.preview!.shares.first.memberId, 'ali');
      vm.select('ali', false);
      expect(vm.preview, isNull);
      vm.select('ali', true);
      expect(vm.selected, people);
      vm.setMode(ExpenseSplitMode.custom);
      expect(vm.preview, isNull);
      for (final id in people) {
        vm.setCustom(id, id == 'ali' ? '33,34' : '33,33');
      }
      expect(vm.calculate(), true);
      vm.setCustom('ali', '33,33');
      expect(vm.preview, isNull);
      expect(vm.calculate(), false);
      expect(vm.error, isNotNull);
      expect(vm.amount, '100');
      expect(vm.customAmount('saner'), '33,33');
    },
  );
  test('membership refresh retains choices, excludes departures and does not add newcomers', () async {
    final f = Fixture();
    await f.load();
    final vm = ExpensePlannerViewModel(f.home);
    addTearDown(() {
      vm.dispose();
      f.dispose();
    });
    vm.setAmount('100');
    vm.select('mert', false);
    expect(vm.calculate(), true);
    await f.load();
    expect(vm.preview, isNull);
    expect(vm.selected, ['ali', 'saner']);
    await f.members(['ali', 'mert', 'new']);
    expect(vm.selected, ['ali']);
    expect(vm.preview, isNull);
    vm.select('saner', true);
    expect(vm.selected, ['ali']);
    expect(vm.calculate(), true);
    expect(vm.preview!.shares.single.amount.minor, 10000);
  });
  test(
    'home change or membership loss hides identities and prevents old preview',
    () async {
      final f = Fixture();
      await f.load();
      final vm = ExpensePlannerViewModel(f.home);
      addTearDown(() {
        vm.dispose();
        f.dispose();
      });
      vm.setAmount('100');
      vm.calculate();
      await f.members(['ali', 'mert'], homeId: 'different');
      expect(vm.available, false);
      expect(vm.members, isEmpty);
      expect(vm.preview, isNull);
      expect(vm.calculate(), false);
      expect(
        f.repository.creates +
            f.repository.nameWrites +
            f.repository.deletions +
            f.repository.removals +
            f.repository.departures,
        0,
      );
    },
  );
  test(
    'verification is rechecked at calculation even before next stream event',
    () async {
      final f = Fixture();
      await f.load();
      final vm = ExpensePlannerViewModel(f.home);
      addTearDown(() {
        vm.dispose();
        f.dispose();
      });
      vm.setAmount('100');
      expect(vm.calculate(), true);
      f.verified = false;
      expect(vm.calculate(), false);
      expect(vm.preview, isNull);
      expect(vm.members, isEmpty);
    },
  );
  testWidgets(
    'page equal and custom preview, sum error and no persistent writes',
    (tester) async {
      final f = Fixture();
      await f.load();
      addTearDown(f.dispose);
      await tester.pumpWidget(
        MaterialApp(home: ExpensePlannerPage(home: f.home)),
      );
      await reveal(tester, find.byKey(const ValueKey('expense-total')), 150);
      await tester.enterText(
        find.byKey(const ValueKey('expense-total')),
        '100',
      );
      await reveal(tester, find.text('Paylaşımı hesapla'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paylaşımı hesapla'));
      await tester.pumpAndSettle();
      await reveal(tester, find.text('33,34 TL'), 200);
      await tester.pumpAndSettle();
      expect(find.text('33,34 TL'), findsOneWidget);
      expect(find.text('33,33 TL'), findsNWidgets(2));
      await reveal(tester, find.text('Özel pay'), -220);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Özel pay'));
      await tester.pumpAndSettle();
      for (final id in people) {
        final field = find.byKey(ValueKey('share:$id'));
        await reveal(tester, field, 180);
        await tester.pumpAndSettle();
        await tester.enterText(field, id == 'ali' ? '50' : '25');
      }
      await reveal(tester, find.text('Paylaşımı hesapla'), 180);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paylaşımı hesapla'));
      await tester.pumpAndSettle();
      await reveal(tester, find.text('50,00 TL'), 180);
      await tester.pumpAndSettle();
      expect(find.text('50,00 TL'), findsOneWidget);
      await reveal(tester, find.byKey(const ValueKey('share:mert')), -180);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('share:mert')), '24');
      await reveal(tester, find.text('Paylaşımı hesapla'), 180);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paylaşımı hesapla'));
      await tester.pumpAndSettle();
      expect(
        find.text('Payların toplamı masraf tutarına eşit olmalı.'),
        findsOneWidget,
      );
      expect(find.text('50,00 TL'), findsNothing);
      expect(f.repository.creates + f.repository.nameWrites, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    '320 width two times text fits and scope loss removes previous names',
    (tester) async {
      tester.view.physicalSize = const Size(320, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final f = Fixture();
      await f.load();
      addTearDown(f.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: ExpensePlannerPage(home: f.home),
        ),
      );
      await reveal(tester, find.byKey(const ValueKey('expense-total')), 150);
      await tester.enterText(
        find.byKey(const ValueKey('expense-total')),
        '100',
      );
      await reveal(tester, find.text('Paylaşımı hesapla'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paylaşımı hesapla'));
      await tester.pumpAndSettle();
      await reveal(tester, find.text('33,34 TL'), 180);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await f.members(['ali'], homeId: 'new-home');
      await tester.pumpAndSettle();
      expect(find.textContaining('Ev üyeliği değişti'), findsOneWidget);
      expect(find.text('33,34 TL'), findsNothing);
      expect(find.text('Saner'), findsNothing);
    },
  );
  testWidgets('Evim entry opens calculator and back discards unsaved draft', (
    tester,
  ) async {
    final f = Fixture();
    await f.load();
    final invites = InvitationViewModel(
      repository: FakeInvitations(),
      verified: () => true,
      actions: FakeInvitationActions(),
    );
    final inbox = InvitationInbox();
    addTearDown(() {
      f.dispose();
      invites.dispose();
      inbox.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        home: HouseholdPage(home: f.home, invitations: invites, inbox: inbox),
      ),
    );
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Masraf paylaşımını hesapla'), 150);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masraf paylaşımını hesapla'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('expense-total')), '900');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masraf paylaşımını hesapla'));
    await tester.pumpAndSettle();
    final field = tester.widget<TextFormField>(
      find.byKey(const ValueKey('expense-total')),
    );
    expect(field.initialValue, '');
    expect(f.repository.creates + f.repository.nameWrites, 0);
  });
}
