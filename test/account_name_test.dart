import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/presentation/account_page.dart';
import 'package:evortak_mobile/features/account/presentation/account_name_editor.dart';
import 'package:evortak_mobile/app/personal_workspace.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';

import 'support/fake_auth.dart';
import 'support/memory_repository.dart';

FakeAuth ali({String? name}) => FakeAuth()
  ..current = Account(
    id: 'ali',
    email: 'ali@example.com',
    verified: true,
    displayName: name,
  );

class LateProfile extends FakeAuth {
  final completion = Completer<void>();
  @override
  Future<void> updateName(String name) => completion.future;
}

Future<void> editName(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.byTooltip('Ad soyadı düzenle'), 200);
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Ad soyadı düzenle'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'AC-EV-37.1/2 inline edit and long account name fit 320 at 2x without duplicate heading',
    (tester) async {
      final repo = ali(name: 'Ali ${'Uzun Soyadı ' * 6}');
      final vm = AccountViewModel(repo);
      tester.view.physicalSize = const Size(320, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: AccountPage(model: vm, visible: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hesabın'), findsNothing);
      expect(find.text('Ad soyadı düzenle'), findsNothing);
      expect(find.text('Düzenle'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final name = tester.getRect(find.text(repo.current!.displayName!)),
          edit = tester.getRect(find.byTooltip('Ad soyadı düzenle'));
      expect(name.right, lessThanOrEqualTo(edit.left));
      expect(edit.height, greaterThanOrEqualTo(44));
      await editName(tester);
      expect(find.byType(AccountNameEditor), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(repo.current!.displayName, startsWith('Ali '));
      await tester.pumpWidget(const SizedBox());
      vm.dispose();
      await repo.events.close();
    },
  );

  // P-EV-25.3: no real Firebase account is modified by these fake/widget tests.
  test('AC-EV-25.1 full name trims, allows Unicode, rejects empty/long/control characters', () {
    expect(AccountRules.fullName('  Ali Test  '), 'Ali Test');
    expect(AccountRules.fullName('Çağrı Öztürk'), 'Çağrı Öztürk');
    expect(AccountRules.fullName('👨‍👩‍👦' * 80), '👨‍👩‍👦' * 80);
    for (final value in ['   ', 'a' * 81, 'Ali\nTest', 'Ali\u0000Test']) {
      expect(
        () => AccountRules.fullName(value),
        throwsA(isA<AccountFailure>()),
      );
    }
    expect(
      const Account(
        id: 'old',
        email: 'old@example.com',
        verified: true,
      ).displayName,
      null,
    );
  });
  test('AC-EV-25.2 saving trimmed name persists in current profile and does not replace UID workspace', () async {
    final repo = ali();
    final vm = AccountViewModel(repo);
    await flushAuth();
    final workspace = PersonalWorkspace(
      vm,
      (_) => PersonalModels(
        tasks: TaskViewModel(MemoryRepository<HomeTask>()),
        shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
      ),
    );
    final initial = workspace.models;
    expect(await vm.saveName('  Ali Test  '), true);
    expect(repo.current!.displayName, 'Ali Test');
    expect(vm.account!.displayName, 'Ali Test');
    expect(identical(workspace.models, initial), true);
    workspace.dispose();
    vm.dispose();
    final reopened = AccountViewModel(repo);
    await flushAuth();
    expect(reopened.account!.displayName, 'Ali Test');
    reopened.dispose();
    await repo.close();
  });
  test(
    'AC-EV-25.1/3 invalid and failed profile saves preserve previous name',
    () async {
      final repo = ali(name: 'Ali Önceki');
      final vm = AccountViewModel(repo);
      await flushAuth();
      expect(await vm.saveName(' '), false);
      expect(repo.calls, 0);
      repo.failure = const AccountFailure('Bağlantı yok');
      expect(await vm.saveName('Ali Yeni'), false);
      expect(vm.account!.displayName, 'Ali Önceki');
      expect(vm.message, 'Bağlantı yok');
      vm.dispose();
      await repo.close();
    },
  );
  test('AC-EV-25.3 busy duplicate save is rejected', () async {
    final repo = ali()..hold = Completer<void>();
    final vm = AccountViewModel(repo);
    await flushAuth();
    final pending = vm.saveName('Ali Test');
    expect(await vm.saveName('Başka'), false);
    expect(repo.calls, 1);
    repo.hold!.complete();
    expect(await pending, true);
    expect(repo.current!.displayName, 'Ali Test');
    vm.dispose();
    await repo.close();
  });
  test('AC-EV-25.3 late successful operation cannot be accepted for Saner after UID switch', () async {
    final repo = LateProfile()
      ..current = const Account(
        id: 'ali',
        email: 'ali@example.com',
        verified: true,
      );
    final vm = AccountViewModel(repo);
    await flushAuth();
    final pending = vm.saveName('Ali Test');
    repo.emit(
      const Account(
        id: 'saner',
        email: 'saner@example.com',
        verified: true,
        displayName: 'Saner Test',
      ),
    );
    repo.completion.complete();
    expect(await pending, false);
    expect(vm.account!.displayName, 'Saner Test');
    expect(vm.message, null);
    vm.dispose();
    await repo.close();
  });
  test('AC-EV-25.3 timeout is unknown result and late profile change remains observable', () async {
    final repo = ali(name: 'Ali Önceki')..hold = Completer<void>();
    final vm = AccountViewModel(repo);
    await flushAuth();
    expect(
      await vm.saveName('Ali Yeni', limit: const Duration(milliseconds: 5)),
      false,
    );
    expect(vm.message, contains('sonucu doğrulanamadı'));
    expect(vm.account!.displayName, 'Ali Önceki');
    repo.hold!.complete();
    await flushAuth();
    expect(vm.account!.displayName, 'Ali Yeni');
    vm.dispose();
    await repo.close();
  });
  test('AC-EV-25.3 dispose ignores late successful save result', () async {
    final repo = LateProfile()
      ..current = const Account(
        id: 'ali',
        email: 'ali@example.com',
        verified: true,
      );
    final vm = AccountViewModel(repo);
    await flushAuth();
    final pending = vm.saveName('Ali Test');
    vm.dispose();
    repo.completion.complete();
    expect(await pending, false);
    await repo.close();
  });
  testWidgets(
    'AC-EV-25.4 account name save and cancellation use existing form and show correct owner',
    (tester) async {
      final repo = ali();
      final vm = AccountViewModel(repo);
      await tester.pumpWidget(
        MaterialApp(home: AccountPage(model: vm, visible: true)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ad soyad ekle'), findsOneWidget);
      await editName(tester);
      await tester.enterText(
        find.byKey(const ValueKey('account-full-name')),
        'Ali Test',
      );
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(repo.current!.displayName, 'Ali Test');
      expect(find.byType(AccountNameEditor), findsNothing);
      if (find.text('Tamam').evaluate().isNotEmpty) {
        await tester.tap(find.text('Tamam'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Ali Test'), findsOneWidget);
      await editName(tester);
      await tester.enterText(
        find.byKey(const ValueKey('account-full-name')),
        'Kaydedilmesin',
      );
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(repo.current!.displayName, 'Ali Test');
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      await repo.close();
    },
  );
  testWidgets(
    'AC-EV-25.4 invalid name and offline failure remain in editor without duplicate account dialog',
    (tester) async {
      final repo = ali(name: 'Ali Test');
      final vm = AccountViewModel(repo);
      await tester.pumpWidget(
        MaterialApp(home: AccountPage(model: vm, visible: true)),
      );
      await tester.pumpAndSettle();
      await editName(tester);
      await tester.enterText(
        find.byKey(const ValueKey('account-full-name')),
        ' ',
      );
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text('Ad soyadını 1–80 karakter olarak gir.'),
        findsOneWidget,
      );
      expect(repo.calls, 0);
      repo.failure = const AccountFailure('Bağlantı yok');
      await tester.enterText(
        find.byKey(const ValueKey('account-full-name')),
        'Ali Yeni',
      );
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Bağlantı yok'), findsOneWidget);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      expect(repo.current!.displayName, 'Ali Test');
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      await repo.close();
    },
  );
  testWidgets(
    'AC-EV-25.3/4 switched account hides previous draft and disables save at narrow width',
    (tester) async {
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = ali(name: 'Ali Test');
      final vm = AccountViewModel(repo);
      await tester.pumpWidget(
        MaterialApp(home: AccountPage(model: vm, visible: true)),
      );
      await tester.pumpAndSettle();
      await editName(tester);
      await tester.enterText(
        find.byKey(const ValueKey('account-full-name')),
        'Ali Taslak',
      );
      repo.emit(
        const Account(
          id: 'mert',
          email: 'mert@example.com',
          verified: true,
          displayName: 'Mert Test',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('account-full-name')), findsNothing);
      expect(find.text('Ali Taslak'), findsNothing);
      expect(find.textContaining('Oturum değişti'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Kaydet'))
            .onPressed,
        null,
      );
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
      await repo.close();
    },
  );
}
