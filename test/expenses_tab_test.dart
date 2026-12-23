import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/app/invitation_inbox.dart';
import 'package:evortak_mobile/app/personal_workspace.dart';
import 'package:evortak_mobile/app/session_app.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/expenses/presentation/expense_planner_page.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_household.dart';
import 'support/memory_repository.dart';

// P-EV-30.2 / AC-EV-30.1-4: only changed navigation and account/home boundaries.
class Fixture {
  Fixture({Account? user}) {
    auth.current = user;
    account = AccountViewModel(auth);
    personal = PersonalWorkspace(
      account,
      (_) => PersonalModels(
        tasks: TaskViewModel(MemoryRepository<HomeTask>()),
        shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
      ),
    );
    households = HouseholdWorkspace(
      account,
      (uid) => HouseholdModels(
        HouseholdViewModel(
          userId: uid,
          repository: repository,
          verified: () =>
              account.account?.id == uid && account.account?.verified == true,
        ),
        InvitationViewModel(
          repository: FakeInvitations(),
          verified: () => account.account?.verified == true,
        ),
      ),
    );
  }
  final auth = FakeAuth();
  final repository = FakeHousehold();
  final inbox = InvitationInbox();
  late final AccountViewModel account;
  late final PersonalWorkspace personal;
  late final HouseholdWorkspace households;
  Future<void> open(WidgetTester tester, {bool scaled = false}) async {
    await tester.pumpWidget(
      scaled
          ? MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: SessionApp(
                account: account,
                workspace: personal,
                households: households,
                inbox: inbox,
              ),
            )
          : SessionApp(
              account: account,
              workspace: personal,
              households: households,
              inbox: inbox,
            ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    households.dispose();
    personal.dispose();
    account.dispose();
    inbox.dispose();
    await auth.close();
    await repository.events.close();
  }
}

const ali = Account(id: 'ali', email: 'ali@example.com', verified: true);
Future<void> selectExpenses(WidgetTester tester) async {
  await tester.tap(find.text('Masraflar').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'four tabs put expenses after shopping; guest action opens account',
    (tester) async {
      final f = Fixture();
      await f.open(tester);
      addTearDown(() => f.dispose(tester));
      final bar = tester.widget<CupertinoTabBar>(find.byType(CupertinoTabBar));
      expect(bar.items.map((i) => i.label), [
        'Bugün',
        'Alışveriş',
        'Masraflar',
        'Hesabım',
      ]);
      await selectExpenses(tester);
      expect(find.text('Ortak masraflar'), findsOneWidget);
      expect(
        find.text('Ortak masraflar için hesabına giriş yap.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Hesabıma git'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CupertinoTabBar>(find.byType(CupertinoTabBar))
            .currentIndex,
        3,
      );
      expect(find.text('Ortak masraflar'), findsNothing);
    },
  );
  testWidgets(
    'verified home launches existing calculator with real members; loss hides them',
    (tester) async {
      final f = Fixture(user: ali);
      f.repository.value = Household(
        id: 'home',
        name: 'Evimiz',
        ownerId: 'ali',
        memberIds: ['ali', 'saner', 'mert'],
      );
      f.repository.displayNames = {
        'ali': 'Ali',
        'saner': 'Saner',
        'mert': 'Mert',
      };
      await f.open(tester);
      addTearDown(() => f.dispose(tester));
      await f.households.models!.home.load();
      await tester.pumpAndSettle();
      await selectExpenses(tester);
      await tester.tap(find.text('Paylaşımı hesapla'));
      await tester.pumpAndSettle();
      expect(find.byType(ExpensePlannerPage), findsOneWidget);
      expect(find.text('Saner'), findsOneWidget);
      f.repository.value = null;
      await f.households.models!.home.load();
      await tester.pumpAndSettle();
      expect(find.text('Saner'), findsNothing);
      expect(find.textContaining('Ev üyeliği değişti'), findsOneWidget);
    },
  );
  testWidgets('unverified, loading, read error and no-home states are honest', (
    tester,
  ) async {
    final f = Fixture(
      user: const Account(id: 'ali', email: 'ali@example.com', verified: false),
    );
    await f.open(tester);
    addTearDown(() => f.dispose(tester));
    await selectExpenses(tester);
    expect(
      find.textContaining('önce e-posta adresini doğrula'),
      findsOneWidget,
    );
    f.auth.emit(ali);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Ev bilgileri yükleniyor.'), findsOneWidget);
    f.repository.failure = const HouseholdFailure('Bağlantı yok');
    await f.households.models!.home.load();
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı yok'), findsOneWidget);
    expect(find.text('Paylaşımı hesapla'), findsNothing);
    f.repository.failure = null;
    await f.households.models!.home.load();
    await tester.pumpAndSettle();
    expect(find.textContaining('önce bir ev oluştur'), findsOneWidget);
  });
  testWidgets(
    'incoming invitation while expenses selected still opens account index 3',
    (tester) async {
      final f = Fixture();
      await f.open(tester);
      addTearDown(() => f.dispose(tester));
      await selectExpenses(tester);
      f.inbox.receive(Uri.parse(InvitationLink.forToken('a' * 64)));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CupertinoTabBar>(find.byType(CupertinoTabBar))
            .currentIndex,
        3,
      );
      expect(find.text('Bekleyen ev daveti'), findsOneWidget);
    },
  );
  testWidgets(
    'UID change closes expense route and does not expose previous participants',
    (tester) async {
      final f = Fixture(user: ali);
      f.repository.value = Household(
        id: 'home',
        name: 'Evimiz',
        ownerId: 'ali',
        memberIds: ['ali', 'saner'],
      );
      f.repository.displayNames = {'ali': 'Ali', 'saner': 'Saner'};
      await f.open(tester);
      addTearDown(() => f.dispose(tester));
      await f.households.models!.home.load();
      await tester.pumpAndSettle();
      await selectExpenses(tester);
      await tester.tap(find.text('Paylaşımı hesapla'));
      await tester.pumpAndSettle();
      f.auth.emit(
        const Account(id: 'mert', email: 'mert@example.com', verified: true),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ExpensePlannerPage), findsNothing);
      expect(find.text('Saner'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    '320 width two-times text retains tab layout and reachable account action',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final f = Fixture();
      await f.open(tester, scaled: true);
      addTearDown(() => f.dispose(tester));
      await selectExpenses(tester);
      await tester.scrollUntilVisible(
        find.text('Hesabıma git'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hesabıma git'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
