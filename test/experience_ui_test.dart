import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:evortak_mobile/app/evortak_app.dart';
import 'package:evortak_mobile/app/session_app.dart';
import 'package:evortak_mobile/app/swift_style.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_page.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/reminders/application/task_reminder_view_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'expenses_tab_test.dart' as fixtures;
import 'task_reminders_test.dart' as alarms;
import 'support/fake_household.dart';
import 'support/memory_repository.dart';

// P-EV-42.2/3/5: no live data; actual page and session navigation boundaries.
void main() {
  for (final brightness in Brightness.values) {
    testWidgets('AC-42.1 readable shared text contrast $brightness', (t) async {
      late SwiftPalette p;
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: Builder(
            builder: (context) {
              p = SwiftPalette(context);
              return const SizedBox();
            },
          ),
        ),
      );
      double contrast(Color a, Color b) {
        final x = a.computeLuminance(), y = b.computeLuminance();
        return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
      }

      for (final surface in [p.background, p.card, p.soft]) {
        expect(contrast(p.secondary, surface), greaterThanOrEqualTo(4.5));
        expect(contrast(p.accent, surface), greaterThanOrEqualTo(4.5));
      }
      expect(contrast(p.onAccent, p.accent), greaterThanOrEqualTo(4.5));
    });
  }

  testWidgets(
    'AC-42.5 shopping counts follow purchase and undo without losing quantity',
    (t) async {
      final repo = MemoryRepository<ShoppingItem>([
        ShoppingItem(id: 'milk', name: 'Süt', quantity: '2 litre'),
      ]);
      final shopping = ShoppingViewModel(repo);
      final tasks = TaskViewModel(MemoryRepository<HomeTask>());
      await shopping.load();
      await tasks.load();
      await t.pumpWidget(EvOrtakApp(tasks: tasks, shopping: shopping));
      await t.tap(find.text('Alışveriş').last);
      await t.pumpAndSettle();
      expect(find.text('1 alınacak'), findsOneWidget);
      await t.tap(find.text('Süt'));
      await t.pumpAndSettle();
      expect(find.text('0 alınacak'), findsOneWidget);
      expect(find.text('1 alınan'), findsOneWidget);
      await t.ensureVisible(find.text('Yine lazım / İşareti geri al'));
      await t.pumpAndSettle();
      await t.tap(find.text('Yine lazım / İşareti geri al'));
      await t.pumpAndSettle();
      expect(shopping.needed.single.quantity, '2 litre');
      expect(repo.writes, 2);
      await t.pumpWidget(const SizedBox());
      shopping.dispose();
      tasks.dispose();
    },
  );
  testWidgets(
    'AC-42.3 guest home tab directs to account; incoming invitation still routes correctly',
    (t) async {
      final f = fixtures.Fixture();
      await f.open(t);
      addTearDown(() => f.dispose(t));
      await t.tap(find.text('Evim').last);
      await t.pumpAndSettle();
      expect(find.text('Evine bağlan'), findsOneWidget);
      await t.tap(find.text('Evine bağlan'));
      await t.pumpAndSettle();
      expect(
        t.widget<CupertinoTabBar>(find.byType(CupertinoTabBar)).currentIndex,
        AppTab.account.index,
      );
      expect(find.text('Giriş yap'), findsWidgets);
      expect(f.repository.creates, 0);
    },
  );

  testWidgets(
    'AC-42.3/4 home tab shows verified member home; session loss removes home data',
    (t) async {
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
      await f.open(t);
      addTearDown(() => f.dispose(t));
      await t.tap(find.text('Evim').last);
      await t.pumpAndSettle();
      expect(find.text('Bizim Ev'), findsOneWidget);
      expect(find.text('Rolün: Yönetici'), findsOneWidget);
      expect(find.text('Saner'), findsOneWidget);
      f.auth.emit(null);
      await t.pumpAndSettle();
      expect(find.text('Bizim Ev'), findsNothing);
      expect(find.text('Saner'), findsNothing);
      expect(f.repository.deletions, 0);
    },
  );

  testWidgets(
    'AC-42.5 real counts include future task, add precedes list and cancel never saves',
    (t) async {
      final repo = MemoryRepository<HomeTask>([
        HomeTask(id: 'one', title: 'Bulaşıkları yıka'),
        HomeTask(
          id: 'future',
          title: 'Gelecek haftanın işi',
          timing: TaskTiming(DateTime(2040), null),
        ),
        HomeTask(
          id: 'done',
          title: 'Çöpü çıkar',
          done: true,
          completedAt: DateTime(2026),
        ),
      ]);
      final tasks = TaskViewModel(repo);
      final shop = ShoppingViewModel(MemoryRepository<ShoppingItem>());
      await tasks.load();
      await shop.load();
      await t.pumpWidget(EvOrtakApp(tasks: tasks, shopping: shop));
      await t.pumpAndSettle();
      expect(find.text('2 bekleyen iş'), findsOneWidget);
      expect(find.text('1 tamamlanan'), findsOneWidget);
      expect(
        t.getTopLeft(find.text('Yeni görev')).dy,
        lessThan(t.getTopLeft(find.text('Bulaşıkları yıka')).dy),
      );
      await t.tap(find.text('Yeni görev'));
      await t.pumpAndSettle();
      await t.tap(find.text('Vazgeç'));
      await t.pumpAndSettle();
      expect(repo.writes, 0);
      await t.pumpWidget(const SizedBox());
      tasks.dispose();
      shop.dispose();
    },
  );

  testWidgets(
    'AC-42.6 reminder display follows preference and permission without asking OS permission',
    (t) async {
      final repo = alarms.FakeReminders();
      final reminders = TaskReminderViewModel(repo);
      final tasks = TaskViewModel(MemoryRepository<HomeTask>());
      await tasks.load();
      reminders.update('ali', 'ali', []);
      await t.pumpWidget(
        MaterialApp(
          home: TaskPage(model: tasks, reminders: reminders),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Bu cihazda hatırlatmalar kapalı.'), findsOneWidget);
      await reminders.setEnabled(true);
      await t.pumpAndSettle();
      expect(find.text('Bu cihazda hatırlatmalar açık.'), findsOneWidget);
      expect(find.text('Bu cihazda hatırlatmalar kapalı.'), findsNothing);
      expect(repo.requests, 1); // Only this test's explicit setEnabled call.
      repo.permission = 'denied';
      await reminders.refresh();
      await t.pumpAndSettle();
      expect(
        find.text('Hatırlatmalar için cihaz izni kapalı.'),
        findsOneWidget,
      );
      expect(repo.requests, 1);
      await t.pumpWidget(const SizedBox());
      reminders.dispose();
      tasks.dispose();
    },
  );

  for (final dark in [false, true]) {
    testWidgets('AC-42.1/7 five tabs at 320 and 2x; dark=$dark', (t) async {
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
      final f = fixtures.Fixture(user: fixtures.ali);
      f.repository.value = sampleHouse(
        owner: 'ali',
        members: ['ali', 'saner', 'mert'],
      );
      f.repository.displayNames.addAll({
        'ali': 'Ali',
        'saner': 'Saner Uzun Soyadlı Üye',
        'mert': 'Mert',
      });
      await f.open(t);
      await f.households.models!.home.start();
      await t.pumpAndSettle();
      addTearDown(() => f.dispose(t));
      for (final label in [
        'Alışveriş',
        'Masraflar',
        'Evim',
        'Hesabım',
        'Bugün',
      ]) {
        await t.tap(find.text(label).last);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: label);
        expect(find.byType(CupertinoTabBar), findsOneWidget);
      }
    });
  }

  testWidgets(
    'AC-42.9 optional review images use real widgets and fixture data only',
    (t) async {
      if (Platform.environment['EVORTAK_UI_CAPTURE'] != '1') return;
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
      final captureKey = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: captureKey,
          child: SessionApp(
            account: f.account,
            workspace: f.personal,
            households: f.households,
            inbox: f.inbox,
          ),
        ),
      );
      await t.pumpAndSettle();
      await f.households.models!.home.start();
      await f.personal.models!.tasks.saveTask(
        title: 'Bulaşıkları yıka',
        timing: null,
      );
      await f.personal.models!.shopping.saveItem(
        name: 'Süt',
        quantity: '2 litre',
      );
      await t.pumpAndSettle();
      addTearDown(() => f.dispose(t));
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      for (final dark in [false, true]) {
        t.platformDispatcher.platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light;
        await t.pumpAndSettle();
        for (final label in [
          'Bugün',
          'Alışveriş',
          'Masraflar',
          'Evim',
          'Hesabım',
        ]) {
          await t.tap(find.text(label).last);
          await t.pumpAndSettle();
          final target = t.renderObject<RenderRepaintBoundary>(
            find.byKey(captureKey),
          );
          await t.runAsync(() async {
            final image = await target.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await File(
              '/private/tmp/evortak-dev044-$label${dark ? '-dark' : ''}.png',
            ).writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
      }
      expect(t.takeException(), isNull);
      for (final label in [
        'Bugün',
        'Alışveriş',
        'Masraflar',
        'Evim',
        'Hesabım',
      ]) {
        expect(
          File('/private/tmp/evortak-dev044-$label.png').lengthSync(),
          greaterThan(1000),
        );
      }
    },
  );
}
