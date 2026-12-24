import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:evortak_mobile/app/session_app.dart';
import 'package:evortak_mobile/app/swift_style.dart';
import 'package:evortak_mobile/features/account/presentation/account_page.dart';
import 'package:evortak_mobile/features/household/presentation/invitation_list.dart';
import 'package:evortak_mobile/features/household/presentation/household_section_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'expenses_tab_test.dart' as fixtures;
import 'notification_entry_test.dart' as entry;
import 'notification_test.dart' as notice;
import 'support/fake_household.dart';

// P-EV-43.1/2/3: subsection routes preserve the existing model and scope.
fixtures.Fixture fixture() {
  final f = fixtures.Fixture(user: fixtures.ali);
  f.repository.value = sampleHouse(
    owner: 'ali',
    members: ['ali', 'saner', 'mert'],
  );
  f.repository.displayNames.addAll({
    'ali': 'Ali',
    'saner': 'Saner',
    'mert': 'Mert',
  });
  return f;
}

Future<void> openHome(WidgetTester t, fixtures.Fixture f) async {
  await f.open(t);
  await t.tap(find.text('Evim').last);
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'AC-43.1/4 overview is concise; settings field updates validity and back never saves',
    (t) async {
      final f = fixture();
      await openHome(t, f);
      addTearDown(() => f.dispose(t));
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(InvitationList), findsNothing);
      expect(find.text('Evi sil'), findsNothing);
      expect(find.text('Saner'), findsOneWidget);
      await t.tap(find.text('Ev ayarları'));
      await t.pumpAndSettle();
      expect(find.byType(HouseholdSectionPage), findsOneWidget);
      expect(
        t
            .widget<CupertinoButton>(
              find.widgetWithText(CupertinoButton, 'Görünen adımı kaydet'),
            )
            .onPressed,
        isNull,
      );
      await t.enterText(find.byType(TextField), 'Ali Ev Adı');
      await t.pumpAndSettle();
      expect(
        t
            .widget<CupertinoButton>(
              find.widgetWithText(CupertinoButton, 'Görünen adımı kaydet'),
            )
            .onPressed,
        isNotNull,
      );
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      expect(f.repository.nameWrites, 0);
      expect(find.byType(TextField), findsNothing);
    },
  );

  testWidgets(
    'AC-43.2/4 losing owner role hides invitation actions and closes subsection',
    (t) async {
      final f = fixture();
      await openHome(t, f);
      addTearDown(() => f.dispose(t));
      await t.tap(find.text('Ev davetleri'));
      await t.pumpAndSettle();
      expect(find.byType(InvitationList), findsOneWidget);
      f.repository.value = sampleHouse(
        owner: 'saner',
        members: ['ali', 'saner', 'mert'],
      );
      f.repository.events.add(f.repository.value);
      await t.pumpAndSettle();
      expect(find.byType(InvitationList), findsNothing);
      expect(find.byType(HouseholdSectionPage), findsNothing);
      expect(find.text('Rolün: Üye'), findsOneWidget);
      expect(find.text('Ev davetleri'), findsNothing);
    },
  );

  testWidgets(
    'AC-43.4 membership loss clears open settings and shows no stale mutation',
    (t) async {
      final f = fixture();
      await openHome(t, f);
      addTearDown(() => f.dispose(t));
      await t.tap(find.text('Ev ayarları'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Kaydedilmemiş ad');
      f.repository.value = null;
      f.repository.events.add(null);
      await t.pumpAndSettle();
      expect(find.byType(HouseholdSectionPage), findsNothing);
      expect(find.text('Kaydedilmemiş ad'), findsNothing);
      expect(find.text('Yeni ev'), findsOneWidget);
      expect(f.repository.nameWrites, 0);
    },
  );

  testWidgets(
    'AC-43.4 account change discards the open settings route and its field',
    (t) async {
      final f = fixture();
      await openHome(t, f);
      addTearDown(() => f.dispose(t));
      await t.tap(find.text('Ev ayarları'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Ali kaydetmedi');
      f.auth.emit(null);
      await t.pumpAndSettle();
      expect(find.byType(HouseholdSectionPage), findsNothing);
      expect(find.text('Ali kaydetmedi'), findsNothing);
      expect(find.text('Evine bağlan'), findsOneWidget);
      expect(f.repository.nameWrites, 0);
    },
  );

  testWidgets(
    'AC-43.3 account separates profile and preferences with sign-out last',
    (t) async {
      final f = fixture();
      await f.open(t);
      addTearDown(() => f.dispose(t));
      final vm = await notice.started(notice.FakeNotifications());
      final workspace = entry.EntryWorkspace(vm);
      await t.pumpWidget(
        MaterialApp(
          home: AccountPage(
            model: f.account,
            visible: true,
            households: f.households,
            inbox: f.inbox,
            notifications: workspace,
          ),
        ),
      );
      await t.pumpAndSettle();
      final profile = t.widget<GroupedSection>(
        find
            .ancestor(
              of: find.text('Profil'),
              matching: find.byType(GroupedSection),
            )
            .first,
      );
      expect(profile.title, 'Profil');
      expect(
        t.getTopLeft(find.text('Profil')).dy,
        lessThan(t.getTopLeft(find.text('Tercihler')).dy),
      );
      expect(
        t.getTopLeft(find.text('Tercihler')).dy,
        lessThan(t.getTopLeft(find.text('Ev ve geçmiş')).dy),
      );
      await t.scrollUntilVisible(find.text('Çıkış yap'), 200);
      await t.ensureVisible(find.text('Çıkış yap'));
      await t.pumpAndSettle();
      expect(
        t.getTopLeft(find.text('Çıkış yap')).dy,
        greaterThan(
          t
              .getTopLeft(find.textContaining('Bu hesaba ait kişisel listeler'))
              .dy,
        ),
      );
      await t.pumpWidget(const SizedBox());
      vm.dispose();
      workspace.dispose();
    },
  );

  for (final dark in [false, true]) {
    testWidgets('AC-43.5 overview/settings/invitations 320px 2x dark=$dark', (
      t,
    ) async {
      t.view.physicalSize = const Size(320, 950);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      t.platformDispatcher.platformBrightnessTestValue = dark
          ? Brightness.dark
          : Brightness.light;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      final f = fixture();
      await openHome(t, f);
      addTearDown(() => f.dispose(t));
      for (final label in ['Ev ayarları', 'Ev davetleri']) {
        await t.drag(find.byType(ListView).first, const Offset(0, 4000));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text(label),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.ensureVisible(find.text(label));
        await t.pumpAndSettle();
        await t.tap(find.text(label));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: label);
        await t.tap(find.byType(BackButton));
        await t.pumpAndSettle();
      }
      expect(f.repository.deletions, 0);
      expect(f.repository.nameWrites, 0);
    });
  }

  testWidgets(
    'AC-43.6 optional fixture captures of separated home and account',
    (t) async {
      if (Platform.environment['EVORTAK_HOME_CAPTURE'] != '1') return;
      final data = ByteData.sublistView(
        File('/System/Library/Fonts/SFNS.ttf').readAsBytesSync(),
      );
      for (final family in [
        '.SF Pro Text',
        '.SF Pro Display',
        'CupertinoSystemText',
        'CupertinoSystemDisplay',
      ]) {
        await (FontLoader(family)..addFont(Future.value(data))).load();
      }
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final font in manifest) {
        final loader = FontLoader(font['family'] as String);
        for (final asset in font['fonts'] as List) {
          loader.addFont(rootBundle.load(asset['asset'] as String));
        }
        await loader.load();
      }
      t.view.physicalSize = const Size(390, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final f = fixture(), key = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: SessionApp(
            account: f.account,
            workspace: f.personal,
            households: f.households,
            inbox: f.inbox,
          ),
        ),
      );
      await t.pumpAndSettle();
      addTearDown(() => f.dispose(t));
      Future<void> capture(String name) async {
        final target = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
        await t.runAsync(() async {
          final image = await target.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('/private/tmp/evortak-dev045-$name.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      await t.tap(find.text('Evim').last);
      await t.pumpAndSettle();
      await capture('evim');
      for (final label in ['Ev ayarları', 'Ev davetleri']) {
        await t.tap(find.text(label));
        await t.pumpAndSettle();
        await capture(label);
        await t.tap(find.byType(BackButton));
        await t.pumpAndSettle();
      }
      await t.tap(find.text('Hesabım').last);
      await t.pumpAndSettle();
      await capture('hesabim');
      expect(t.takeException(), isNull);
    },
  );
}
