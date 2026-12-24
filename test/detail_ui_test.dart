import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:evortak_mobile/core/presentation/detail_widgets.dart';
import 'package:evortak_mobile/core/presentation/sheet_choice_field.dart';
import 'package:evortak_mobile/features/expenses/application/finance_view_model.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_lifecycle.dart';
import 'package:evortak_mobile/features/expenses/domain/expense_split.dart';
import 'package:evortak_mobile/features/expenses/presentation/finance_lifecycle_panel.dart';
import 'package:evortak_mobile/features/expenses/presentation/expense_detail_page.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'finance_module_test.dart' as money;
import 'finance_v2_test.dart' as lifecycle;
import 'task_history_detail_test.dart' as history;
import 'support/fake_household.dart';

class CountingLifecycle extends lifecycle.LifecycleFake {
  int queries = 0;
  @override
  Future<FinanceLifecycleFeed> loadLifecycle({
    String party = 'all',
    String status = 'all',
  }) {
    queries++;
    return super.loadLifecycle(party: party, status: status);
  }
}

Future<void> reveal(WidgetTester t, String text) async {
  await t.scrollUntilVisible(
    find.text(text),
    220,
    scrollable: find.byType(Scrollable).last,
    maxScrolls: 40,
  );
  await t.pumpAndSettle();
  await t.ensureVisible(find.text(text).first);
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'AC-44.1 all sheet choices keep actual party/status query parameters',
    (t) async {
      t.view.physicalSize = const Size(320, 950);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final repo = CountingLifecycle();
      final model = FinanceViewModel(repo, 'ali'), home = await money.home();
      await model.refreshLifecycle();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: Listenable.merge([model, home]),
              builder: (c, _) => ListView(
                children: [FinanceLifecyclePanel(model: model, home: home)],
              ),
            ),
          ),
        ),
      );
      for (final choice in {
        'debtor': 'Borçlu olduğum',
        'creditor': 'Alacaklı olduğum',
        'requester': 'İstediğim düzeltmeler',
        'counterparty': 'Karar vereceğim düzeltmeler',
        'all': 'Herkes',
      }.entries) {
        final field = find.byWidgetPredicate(
          (w) => w is SheetChoiceField && w.label == 'Kişi',
        );
        await t.ensureVisible(field);
        await t.pumpAndSettle();
        await t.tap(field);
        await t.pumpAndSettle();
        await reveal(t, choice.value);
        await t.tap(find.text(choice.value).last);
        await t.pumpAndSettle();
        expect(repo.party, choice.key);
      }
      for (final choice in {
        'pending': 'Bekleyen',
        'approved': 'Onaylı',
        'rejected': 'Reddedilen',
        'withdrawn': 'Geri çekilen',
        'accepted': 'Düzeltmesi kabul edilen',
        'all': 'Tüm durumlar',
      }.entries) {
        final field = find.byWidgetPredicate(
          (w) => w is SheetChoiceField && w.label == 'Durum',
        );
        await t.ensureVisible(field);
        await t.pumpAndSettle();
        await t.tap(field);
        await t.pumpAndSettle();
        await reveal(t, choice.value);
        await t.tap(find.text(choice.value).last);
        await t.pumpAndSettle();
        expect(repo.status, choice.key);
      }
      expect(repo.calls, isEmpty);
      await t.pumpWidget(const SizedBox());
      model.dispose();
      home.dispose();
    },
  );

  testWidgets(
    'AC-44.1/2 cancel never queries; loading disables filter interaction',
    (t) async {
      final repo = CountingLifecycle(), home = await money.home();
      final model = FinanceViewModel(repo, 'ali');
      await model.refreshLifecycle();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: model,
              builder: (c, _) => ListView(
                children: [FinanceLifecyclePanel(model: model, home: home)],
              ),
            ),
          ),
        ),
      );
      final field = find.byWidgetPredicate(
        (w) => w is SheetChoiceField && w.label == 'Kişi',
      );
      await t.ensureVisible(field);
      await t.pumpAndSettle();
      await t.tap(field);
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Vazgeç'));
      await t.pumpAndSettle();
      expect(repo.queries, 1);
      repo.holdFeed = Completer<FinanceLifecycleFeed>();
      final pending = model.refreshLifecycle();
      await t.pump();
      expect(t.widget<SheetChoiceField>(field).enabled, isFalse);
      repo.holdFeed!.complete(const FinanceLifecycleFeed());
      await pending;
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
      model.dispose();
      home.dispose();
    },
  );

  testWidgets('AC-44.2 open selector hides choices after house scope loss', (
    t,
  ) async {
    final repo = CountingLifecycle(), home = await money.home();
    final model = FinanceViewModel(repo, 'ali');
    await home.start();
    await model.refreshLifecycle();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: Listenable.merge([model, home]),
            builder: (c, _) => ListView(
              children: [FinanceLifecyclePanel(model: model, home: home)],
            ),
          ),
        ),
      ),
    );
    final field = find.byWidgetPredicate(
      (w) => w is SheetChoiceField && w.label == 'Kişi',
    );
    await t.ensureVisible(field);
    await t.pumpAndSettle();
    await t.tap(field);
    await t.pumpAndSettle();
    (home.repository as FakeHousehold).value = null;
    (home.repository as FakeHousehold).events.add(null);
    await t.pumpAndSettle();
    expect(find.text('Borçlu olduğum'), findsNothing);
    expect(find.textContaining('Bu alan değişti'), findsOneWidget);
    await t.tap(find.byTooltip('Vazgeç'));
    await t.pumpAndSettle();
    expect(repo.queries, 1);
    await t.pumpWidget(const SizedBox());
    model.dispose();
    home.dispose();
  });

  testWidgets(
    'AC-44.3/4 task header, real parties and primary action are explicit',
    (t) async {
      final source = history.HistoryMemory([history.openTask()]);
      final model = history.model(source);
      await model.load();
      await t.pumpWidget(
        MaterialApp(
          home: TaskDetailPage(
            tasks: model,
            taskId: 'task',
            isCurrent: () => true,
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.widget<DetailHeader>(find.byType(DetailHeader)).title, 'Mutfak');
      expect(
        find.byWidgetPredicate(
          (w) => w is DetailFact && w.label == 'Sorumlu' && w.value == 'Saner',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is DetailFact && w.label == 'Üstlenen' && w.value == 'Mert',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is DetailAction && w.label == 'Görevi tamamla' && w.primary,
        ),
        findsOneWidget,
      );
      expect(source.writes, 0);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'AC-44.5/6 finance detail keeps exact shares and creditor action authority',
    (t) async {
      final r = money.apply(
        'report',
        'saner',
        old: money.create(),
        payload: {'paymentId': 'p', 'amount': '10'},
      );
      final home = await money.home(),
          repo = money.FakeFinance('ali', initial: [r]);
      final model = FinanceViewModel(repo, 'ali');
      model.start();
      await t.pump();
      await t.pumpWidget(
        MaterialApp(
          home: ExpenseDetailPage(model: model, home: home, id: r.id),
        ),
      );
      await t.pumpAndSettle();
      expect(
        t.widget<DetailHeader>(find.byType(DetailHeader)).value,
        TryMoney.fromMinor(r.total).label,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is DetailFact &&
              w.label == 'Ödeyen / ödeyecek kişi' &&
              w.value == 'Ali',
        ),
        findsOneWidget,
      );
      await reveal(
        t,
        'Ali — ${TryMoney.fromMinor(r.amounts('shares')['ali']!).label}',
      );
      expect(find.text('Ali — 33,34 TL'), findsOneWidget);
      await reveal(t, 'Ödemeyi onayla');
      expect(
        find.byWidgetPredicate(
          (w) => w is DetailAction && w.label == 'Ödemeyi onayla' && w.primary,
        ),
        findsOneWidget,
      );
      await t.tap(find.text('Ödemeyi onayla'));
      await t.pumpAndSettle();
      await t.tap(find.text('Vazgeç'));
      await t.pumpAndSettle();
      expect(repo.calls, isEmpty);
      await t.pumpWidget(const SizedBox());
      model.dispose();
      home.dispose();
    },
  );

  for (final dark in [false, true]) {
    testWidgets('AC-44.7 task and expense details wrap at 320/2x dark=$dark', (
      t,
    ) async {
      t.view.physicalSize = const Size(320, 950);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final source = history.HistoryMemory([history.finished()])
        ..saved = [history.fact()];
      final tasks = history.model(source);
      await tasks.load();
      final home = await money.home(), r = money.create();
      final model = FinanceViewModel(
        money.FakeFinance('ali', initial: [r]),
        'ali',
      );
      model.start();
      await t.pump();
      Widget app(Widget page) => MaterialApp(
        theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: page,
      );
      await t.pumpWidget(
        app(
          TaskDetailPage(tasks: tasks, taskId: 'task', isCurrent: () => true),
        ),
      );
      await t.pumpAndSettle();
      await reveal(t, 'Görevi sil');
      expect(t.takeException(), isNull);
      await t.pumpWidget(
        app(ExpenseDetailPage(model: model, home: home, id: r.id)),
      );
      await t.pumpAndSettle();
      await reveal(t, 'İşlem geçmişi');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      model.dispose();
      home.dispose();
    });
  }

  testWidgets(
    'AC-44.7 optional fixture visual evidence for details and sheet filters',
    (t) async {
      if (Platform.environment['EVORTAK_DETAIL_CAPTURE'] != '1') return;
      final font = ByteData.sublistView(
        File('/System/Library/Fonts/SFNS.ttf').readAsBytesSync(),
      );
      for (final family in [
        '.SF Pro Text',
        '.SF Pro Display',
        'CupertinoSystemText',
        'CupertinoSystemDisplay',
      ]) {
        await (FontLoader(family)..addFont(Future.value(font))).load();
      }
      for (final f in jsonDecode(
        await rootBundle.loadString('FontManifest.json'),
      ) as List) {
        final l = FontLoader(f['family']);
        for (final a in f['fonts']) {
          l.addFont(rootBundle.load(a['asset']));
        }
        await l.load();
      }
      t.view.physicalSize = const Size(390, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final key = GlobalKey(), home = await money.home(), r = money.create();
      final repo = CountingLifecycle(), finance = FinanceViewModel(repo, 'ali');
      repo.records[r.id] = r;
      finance.start();
      await finance.refreshLifecycle();
      await t.pump();
      final source = history.HistoryMemory([history.openTask()]);
      final task = history.model(source);
      await task.load();
      Widget app(Widget page) => RepaintBoundary(
        key: key,
        child: MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: const [Locale('tr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: ThemeData(
            fontFamily: '.SF Pro Text',
            scaffoldBackgroundColor: const Color(0xfff5f7fb),
          ),
          home: page,
        ),
      );
      Future<void> capture(String name) async {
        final b = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
        await t.runAsync(() async {
          final i = await b.toImage();
          final d = await i.toByteData(format: ui.ImageByteFormat.png);
          await File('/private/tmp/evortak-dev046-$name.png')
              .writeAsBytes(d!.buffer.asUint8List());
          i.dispose();
        });
      }

      await t.pumpWidget(
        app(TaskDetailPage(tasks: task, taskId: 'task', isCurrent: () => true)),
      );
      await t.pumpAndSettle();
      await capture('gorev');
      await t.pumpWidget(
        app(ExpenseDetailPage(model: finance, home: home, id: r.id)),
      );
      await t.pumpAndSettle();
      await capture('masraf');
      await t.pumpWidget(
        app(
          Scaffold(
            body: ListView(
              children: [FinanceLifecyclePanel(model: finance, home: home)],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await reveal(t, 'Herkes');
      await t.tap(find.text('Herkes'));
      await t.pumpAndSettle();
      await capture('filtre');
      await t.pumpWidget(const SizedBox());
      finance.dispose();
      home.dispose();
    },
  );
}
