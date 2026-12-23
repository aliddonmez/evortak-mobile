import 'package:evortak_mobile/app/personal_workspace.dart';
import 'package:evortak_mobile/app/session_app.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/memory_repository.dart';

void main() {
  testWidgets(
    '320 pikselde Hesabım kayıt validasyonu; mod ve sekme değişimi şifreyi siler',
    (tester) async {
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = FakeAuth();
      final account = AccountViewModel(repository);
      final workspace = PersonalWorkspace(
        account,
        (_) => PersonalModels(
          tasks: TaskViewModel(MemoryRepository<HomeTask>()),
          shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
        ),
      );
      await tester.pumpWidget(
        SessionApp(account: account, workspace: workspace),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hesabım').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).at(0),
        'person@example.com',
      );
      await tester.enterText(find.byType(TextField).at(1), ' AbC123 ');
      await tester.tap(find.byTooltip('Şifreyi göster'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
        false,
      );
      await tester.tap(find.text('Kayıt ol'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
        '',
      );
      await tester.enterText(find.byType(TextField).at(1), 'Abc123');
      await tester.enterText(find.byType(TextField).at(2), 'different');
      await tester.ensureVisible(
        find.widgetWithText(CupertinoButton, 'Hesap oluştur'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CupertinoButton, 'Hesap oluştur'));
      await tester.pumpAndSettle();
      expect(find.text('Şifreler eşleşmiyor.'), findsOneWidget);
      expect(repository.calls, 0);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bugün').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hesabım').last);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
        '',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      workspace.dispose();
      account.dispose();
      await repository.close();
    },
  );

  testWidgets(
    'kayıt sonrası hesap sekmesi korunur ve doğrulama mesajı kaybolmaz',
    (tester) async {
      final repository = FakeAuth();
      final account = AccountViewModel(repository);
      final workspace = PersonalWorkspace(
        account,
        (_) => PersonalModels(
          tasks: TaskViewModel(MemoryRepository<HomeTask>()),
          shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
        ),
      );
      await tester.pumpWidget(
        SessionApp(account: account, workspace: workspace),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hesabım').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kayıt ol'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'new@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'Abc123');
      await tester.enterText(find.byType(TextField).at(2), 'Abc123');
      await tester.ensureVisible(
        find.widgetWithText(CupertinoButton, 'Hesap oluştur'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CupertinoButton, 'Hesap oluştur'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Hesabın oluşturuldu. E-postandaki doğrulama bağlantısını aç.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.text('new@example.com'), findsOneWidget);
      expect(find.text('E-posta doğrulanmadı'), findsOneWidget);
      expect(repository.verificationCalls, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      workspace.dispose();
      account.dispose();
      await repository.close();
    },
  );

  testWidgets(
    'hesap değişince açık görev editörü ve önceki hesap listesi kapanır',
    (tester) async {
      final repository = FakeAuth();
      final account = AccountViewModel(repository);
      final workspace = PersonalWorkspace(
        account,
        (id) => PersonalModels(
          tasks: TaskViewModel(
            MemoryRepository<HomeTask>([
              HomeTask(id: id ?? 'guest', title: id ?? 'Misafir'),
            ]),
          ),
          shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
        ),
      );
      await tester.pumpWidget(
        SessionApp(account: account, workspace: workspace),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Yeni görev'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni görev'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'Kaydedilmeyen eski taslak',
      );
      repository.emit(
        const Account(id: 'B listesi', email: 'b@example.com', verified: true),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kaydedilmeyen eski taslak'), findsNothing);
      expect(find.byType(TextFormField), findsNothing);
      expect(workspace.models!.tasks.records.single.title, 'B listesi');
      expect(find.text('Misafir'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      workspace.dispose();
      account.dispose();
      await repository.close();
    },
  );

  testWidgets('doğrulama ve çıkış onayı; iptal oturumu korur', (tester) async {
    final repository = FakeAuth()
      ..current = const Account(
        id: 'A',
        email: 'a@example.com',
        verified: false,
      );
    final account = AccountViewModel(repository);
    final workspace = PersonalWorkspace(
      account,
      (_) => PersonalModels(
        tasks: TaskViewModel(MemoryRepository<HomeTask>()),
        shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
      ),
    );
    await tester.pumpWidget(SessionApp(account: account, workspace: workspace));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hesabım').last);
    await tester.pumpAndSettle();
    expect(find.text('E-posta doğrulanmadı'), findsOneWidget);
    repository.verifiedOnRefresh = true;
    await tester.tap(find.text('Doğruladım, kontrol et'));
    await tester.pumpAndSettle();
    expect(find.text('E-posta doğrulandı'), findsOneWidget);
    await tester.ensureVisible(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(account.account?.id, 'A');
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CupertinoActionSheetAction, 'Çıkış yap'),
    );
    await tester.pumpAndSettle();
    expect(account.account, isNull);
    expect(workspace.scopeKey, 'guest');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    workspace.dispose();
    account.dispose();
    await repository.close();
  });
}
