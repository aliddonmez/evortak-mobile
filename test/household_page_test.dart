import 'dart:async';

import 'package:evortak_mobile/app/invitation_inbox.dart';
import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/app/personal_workspace.dart';
import 'package:evortak_mobile/app/session_app.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/household/presentation/household_page.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_household.dart';
import 'support/fake_auth.dart';
import 'support/memory_repository.dart';

void main() {
  late FakeHousehold repository;
  late FakeInvitations invites;
  late FakeInvitationActions actions;
  late HouseholdViewModel home;
  late InvitationViewModel invitations;
  late InvitationInbox inbox;
  setUp(() {
    repository = FakeHousehold();
    invites = FakeInvitations();
    actions = FakeInvitationActions();
    home = HouseholdViewModel(
      userId: 'A',
      repository: repository,
      verified: () => true,
    );
    invitations = InvitationViewModel(
      repository: invites,
      verified: () => true,
      actions: actions,
      now: () => DateTime(2026),
    );
    inbox = InvitationInbox();
  });
  tearDown(() async {
    home.dispose();
    invitations.dispose();
    inbox.dispose();
    await repository.events.close();
  });
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HouseholdPage(home: home, invitations: invitations, inbox: inbox),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester, String text) async {
    final invitationAction = [
      'Bağlantıyı kopyala',
      'Bağlantıyı paylaş',
      'Daveti iptal et',
      'Geçmişten kaldır',
    ].contains(text);
    final settingsAction = ['Evi sil', 'Görünen adımı kaydet'].contains(text);
    if ((invitationAction || settingsAction) &&
        find.text(text).evaluate().isEmpty) {
      final entry = find.text(
        invitationAction ? 'Ev davetleri' : 'Ev ayarları',
      );
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
    }
    await tester.scrollUntilVisible(
      find.text(text).first,
      230,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('AC-EV-15.8 320 pikselde evsiz oluşturma ve owner bilgileri', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await open(tester);
    expect(find.text('Yeni ev'), findsOneWidget);
    expect(
      tester
          .widget<CupertinoButton>(
            find.widgetWithText(CupertinoButton, 'Ev oluştur'),
          )
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField).first, ' Bizim Ev ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ev oluştur'));
    await tester.pumpAndSettle();
    expect(repository.creates, 1);
    expect(find.text('Rolün: Yönetici'), findsOneWidget);
    expect(find.text('Üye sayısı: 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('AC-EV-15.2/8 önizleme ve katılım iptali hiçbir kabul yazmaz', (
    tester,
  ) async {
    await open(tester);
    final input = find.byWidgetPredicate(
      (w) =>
          w is TextField &&
          w.decoration?.hintText == 'Davet bağlantısını yapıştır',
    );
    await tester.enterText(input, InvitationLink.forToken('a' * 64));
    await tester.pumpAndSettle();
    await reveal(tester, 'Daveti görüntüle');
    await tester.tap(find.text('Daveti görüntüle'));
    await tester.pumpAndSettle();
    expect(invites.previews, 1);
    expect(invites.accepts, 0);
    await reveal(tester, 'Bu eve katıl');
    await tester.tap(find.text('Bu eve katıl'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(invites.accepts, 0);
    expect(invitations.preview, isNotNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('AC-EV-15.8/9 owner kopyala paylaş ve iptal onayı ayrı çalışır', (
    tester,
  ) async {
    repository.value = sampleHouse();
    invites.values = [sampleInvitation()];
    await open(tester);
    await reveal(tester, 'Bağlantıyı kopyala');
    await tester.tap(find.text('Bağlantıyı kopyala'));
    await tester.pumpAndSettle();
    expect(actions.copies, 1);
    await reveal(tester, 'Bağlantıyı paylaş');
    await tester.tap(find.text('Bağlantıyı paylaş'));
    await tester.pumpAndSettle();
    expect(actions.shares, 1);
    await reveal(tester, 'Daveti iptal et');
    await tester.tap(find.text('Daveti iptal et'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(invites.revokes, 0);
    await tester.tap(find.text('Daveti iptal et'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CupertinoActionSheetAction, 'Daveti iptal et'),
    );
    await tester.pumpAndSettle();
    expect(invites.revokes, 1);
    expect(invitations.invitations, isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('AC-EV-15.8 sıradan üyeye owner davet menüsü açılmaz', (
    tester,
  ) async {
    repository.value = sampleHouse(owner: 'B', members: ['B', 'A']);
    await open(tester);
    expect(find.text('Rolün: Üye'), findsOneWidget);
    expect(find.text('Yeni davet oluştur'), findsNothing);
    expect(invites.lists, 0);
    await tester.tap(find.text('Ev ayarları'));
    await tester.pumpAndSettle();
    final input = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == 'Evde görünen adın',
    );
    await tester.enterText(input, ' Üye A ');
    await tester.pumpAndSettle();
    await reveal(tester, 'Görünen adımı kaydet');
    await tester.tap(find.text('Görünen adımı kaydet'));
    await tester.pumpAndSettle();
    expect(repository.savedName, 'Üye A');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'AC-EV-15.8 okuma hatası evsiz başarı sayılmaz ve retry çalışır',
    (tester) async {
      repository.failure = const HouseholdFailure('Bağlantı yok');
      await open(tester);
      expect(find.text('Bağlantı yok'), findsOneWidget);
      expect(find.text('Ev oluştur'), findsNothing);
      repository.failure = null;
      await tester.tap(find.text('Yenile'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni ev'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'AC-EV-15.9 bekleyen native link preview açar ama otomatik kabul etmez',
    (tester) async {
      inbox.receive(Uri.parse(InvitationLink.forToken('a' * 64)));
      await open(tester);
      expect(invites.previews, 1);
      expect(invitations.preview, isNotNull);
      expect(invites.accepts, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'AC-EV-15.7/9 native davet Hesabım açar, doğrulama bekler ve UID değişimi eski ev route kapatır',
    (tester) async {
      final auth = FakeAuth();
      final account = AccountViewModel(auth);
      final personal = PersonalWorkspace(
        account,
        (_) => PersonalModels(
          tasks: TaskViewModel(MemoryRepository<HomeTask>()),
          shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
        ),
      );
      final repositories = <FakeHousehold>[];
      final scoped = HouseholdWorkspace(account, (uid) {
        final repository = FakeHousehold();
        repositories.add(repository);
        bool verified() =>
            account.account?.id == uid && account.account?.verified == true;
        return HouseholdModels(
          HouseholdViewModel(
            userId: uid,
            repository: repository,
            verified: verified,
          ),
          InvitationViewModel(
            repository: FakeInvitations(),
            verified: verified,
            now: () => DateTime(2026),
          ),
        );
      });
      await tester.pumpWidget(
        SessionApp(
          account: account,
          workspace: personal,
          households: scoped,
          inbox: inbox,
        ),
      );
      await tester.pumpAndSettle();
      inbox.receive(Uri.parse(InvitationLink.forToken('a' * 64)));
      await tester.pumpAndSettle();
      expect(find.text('Bekleyen ev daveti'), findsOneWidget);
      expect(find.text('Bekleyen daveti görüntüle'), findsNothing);
      auth.emit(
        const Account(id: 'A', email: 'a@example.com', verified: false),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bekleyen daveti görüntüle'), findsNothing);
      auth.emit(const Account(id: 'A', email: 'a@example.com', verified: true));
      await tester.pumpAndSettle();
      await reveal(tester, 'Bekleyen daveti görüntüle');
      await tester.tap(find.text('Bekleyen daveti görüntüle'));
      await tester.pumpAndSettle();
      expect(find.byType(HouseholdPage), findsOneWidget);
      expect(scoped.models!.invitations.preview, isNotNull);
      expect(scoped.models!.invitations.joined, false);
      auth.emit(const Account(id: 'B', email: 'b@example.com', verified: true));
      await tester.pumpAndSettle();
      expect(find.byType(HouseholdPage), findsNothing);
      expect(scoped.models!.home.userId, 'B');
      expect(scoped.models!.invitations.preview, isNull);
      expect(inbox.link, isNotNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      scoped.dispose();
      personal.dispose();
      account.dispose();
      await auth.close();
      for (final repository in repositories) {
        await repository.events.close();
      }
    },
  );
  testWidgets('AC-EV-16.6 ev silme ve üye çıkarma açık onaylı, Vazgeç yazmaz', (
    tester,
  ) async {
    repository.value = sampleHouse(members: ['A', 'B']);
    await open(tester);
    await reveal(tester, 'Evden çıkar');
    await tester.tap(find.text('Evden çıkar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(repository.removals, 0);
    await tester.tap(find.text('Evden çıkar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Üyeyi çıkar'));
    await tester.pumpAndSettle();
    expect(repository.removals, 1);
    await reveal(tester, 'Evi sil');
    await tester.tap(find.text('Evi sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(repository.deletions, 0);
    await tester.tap(find.text('Evi sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evi sil').last);
    await tester.pumpAndSettle();
    expect(repository.deletions, 1);
    expect(find.text('Yeni ev'), findsOneWidget);
  });
  testWidgets('AC-EV-16.6 bitmiş davet geçmişi kaldırma ayrı onaylıdır', (
    tester,
  ) async {
    repository.value = sampleHouse();
    invites.values = [
      HouseholdInvitation(
        id: 'b' * 64,
        householdId: 'home',
        householdName: 'Bizim Ev',
        createdBy: 'A',
        expiresAt: DateTime(2020),
        status: 'revoked',
      ),
    ];
    await open(tester);
    await reveal(tester, 'Geçmişten kaldır');
    await tester.tap(find.text('Geçmişten kaldır'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(invites.historyRemovals, 0);
    await tester.tap(find.text('Geçmişten kaldır'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Geçmişten kaldır').last);
    await tester.pumpAndSettle();
    expect(invites.historyRemovals, 1);
  });
  testWidgets(
    'AC-EV-16.1 kabul cevabından önce üyelik snapshotı gelirken davet temizlenir',
    (tester) async {
      invites.delayedAccept = Completer<void>();
      inbox.receive(Uri.parse(sampleInvitation().link));
      await open(tester);
      await reveal(tester, 'Bu eve katıl');
      await tester.tap(find.text('Bu eve katıl'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bu eve katıl').last);
      await tester.pump();
      repository.value = sampleHouse(owner: 'B', members: ['B', 'A']);
      repository.events.add(repository.value);
      await tester.pump();
      invites.delayedAccept!.complete();
      await tester.pumpAndSettle();
      expect(inbox.link, isNull);
      expect(invites.accepts, 1);
      await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      expect(find.text('Rolün: Üye'), findsOneWidget);
    },
  );
  testWidgets('AC-EV-16.8 kişi adı ve çıkar eylemi aynı satırda sağda', (
    tester,
  ) async {
    repository.value = sampleHouse(members: ['A', 'B']);
    await open(tester);
    await reveal(tester, 'Evden çıkar');
    final name = tester.getRect(find.text('Ev üyesi 2'));
    final action = tester.getRect(find.text('Evden çıkar'));
    expect(action.left, greaterThan(name.right));
    expect(action.center.dy, closeTo(name.center.dy, 1));
    expect(find.text('Evden ayrıl'), findsNothing);
  });
  testWidgets('AC-EV-16.8 320 genişlik uzun ad ve iki kat metin taşmaz', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    repository.value = sampleHouse(members: ['A', 'B']);
    repository.displayNames['B'] = 'Uzun isimli bir ev arkadaşının adı';
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: HouseholdPage(home: home, invitations: invitations, inbox: inbox),
      ),
    );
    await tester.pumpAndSettle();
    await reveal(tester, 'Evden çıkar');
    expect(find.text(repository.displayNames['B']!), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'AC-EV-16.10 üye ayrılma Vazgeç yazmaz ve açık onayla evsiz olur',
    (tester) async {
      repository.value = sampleHouse(owner: 'B', members: ['B', 'A']);
      await open(tester);
      await reveal(tester, 'Evden ayrıl');
      expect(find.text('Evden çıkar'), findsNothing);
      expect(find.text('Evi sil'), findsNothing);
      await tester.tap(find.text('Evden ayrıl'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(repository.departures, 0);
      await tester.tap(find.text('Evden ayrıl'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Evden ayrıl').last);
      await tester.pumpAndSettle();
      expect(repository.departures, 1);
      expect(find.text('Yeni ev'), findsOneWidget);
    },
  );
}
