// P-EV-46.1..4 / AC-46.1..8 — UI flow and sparse metadata subscription.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/receipts/domain/expense_receipt.dart';
import 'package:evortak_mobile/features/receipts/presentation/receipt_panel.dart';
import 'package:evortak_mobile/features/expenses/application/finance_view_model.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';
import 'package:evortak_mobile/features/expenses/presentation/expense_detail_page.dart';
import 'package:evortak_mobile/features/expenses/presentation/expense_editor.dart';
import 'package:evortak_mobile/features/expenses/presentation/finance_panel.dart';

import 'finance_module_test.dart' as f;
import 'receipt_module_test.dart' as r;

class ReceiptFinance extends f.FakeFinance
    implements ReceiptSource, ReceiptBadgeSource {
  ReceiptFinance({super.initial}) : super('ali') {
    badges = StreamController<Set<String>>.broadcast(
      sync: true,
      onListen: () => listeners++,
      onCancel: () => cancels++,
    );
  }
  late final StreamController<Set<String>> badges;
  final files = <String, r.FakeReceipt>{};
  int queries = 0, listeners = 0, cancels = 0, picks = 0;
  @override
  Stream<Set<String>> watchReceiptExpenseIDs() {
    queries++;
    return badges.stream;
  }

  @override
  ReceiptRepository receiptRepository(String id) =>
      files.putIfAbsent(id, () => r.FakeReceipt());
  @override
  Future<ReceiptImage?> pickReceipt() async {
    picks++;
    return null;
  }

  @override
  void close() {
    badges.close();
    super.close();
  }
}

Future<void> fill(WidgetTester t) async {
  await t.enterText(
    find.widgetWithText(TextField, 'Açıklama'),
    'Deneme belgeyi',
  );
  await t.enterText(find.widgetWithText(TextField, 'Toplam (TL)'), '12');
  await f.reveal(t, find.text('Payları hesapla'));
  await t.tap(find.text('Payları hesapla'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'receipt is under header before information, no automatic download',
    (t) async {
      final h = await f.home(),
          record = f.create(),
          repo = ReceiptFinance(initial: [record]);
      repo.files[record.id] = r.FakeReceipt()..value = r.receipt();
      final m = FinanceViewModel(repo, 'ali')..start();
      await t.pumpWidget(
        MaterialApp(
          home: ExpenseDetailPage(model: m, home: h, id: record.id),
        ),
      );
      await t.pumpAndSettle();
      expect(
        t.getTopLeft(find.byKey(const ValueKey('receipt-card'))).dy,
        lessThan(t.getTopLeft(find.text('Masraf bilgileri')).dy),
      );
      expect(find.text('Belgeyi görüntüle'), findsOneWidget);
      expect(repo.files[record.id]!.downloads, 0);
      expect(repo.picks, 0);
      await t.pumpWidget(const SizedBox());
      m.dispose();
      h.dispose();
    },
  );
  testWidgets(
    'list ready badge uses exactly one subscription through refresh and cancels',
    (t) async {
      final h = await f.home(),
          record = f.create(),
          repo = ReceiptFinance(initial: [record]),
          m = FinanceViewModel(repo, 'ali')..start();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FinancePanel(model: m, home: h),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(repo.queries, 1);
      expect(repo.listeners, 1);
      expect(find.byTooltip('Belge eklendi'), findsNothing);
      repo.badges.add({record.id});
      await t.pump();
      expect(find.byTooltip('Belge eklendi'), findsOneWidget);
      await m.refresh();
      await t.pump();
      expect(repo.queries, 1);
      expect(repo.files, isEmpty);
      expect(repo.picks, 0);
      repo.badges.addError(StateError('scope gone'));
      await t.pump();
      expect(find.byTooltip('Belge eklendi'), findsNothing);
      await t.pumpWidget(const SizedBox());
      expect(repo.cancels, 1);
      m.dispose();
      h.dispose();
    },
  );
  testWidgets(
    'new form selected opens detail and gallery once after successful save',
    (t) async {
      final h = await f.home(),
          repo = ReceiptFinance(),
          m = FinanceViewModel(repo, 'ali')..start();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FinancePanel(model: m, home: h),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Masraf ekle'));
      await t.pumpAndSettle();
      await fill(t);
      await f.reveal(t, find.text('Kaydettikten sonra belge ekle'));
      await t.tap(find.text('Kaydettikten sonra belge ekle'));
      await t.pump();
      expect(repo.picks, 0);
      await f.reveal(t, find.text('Gideri kaydet'));
      await t.tap(find.text('Gideri kaydet'));
      await t.pumpAndSettle();
      expect(repo.records.length, 1);
      expect(repo.calls.length, 1);
      expect(repo.calls.single.payload.containsKey('addReceipt'), isFalse);
      expect(find.byType(ExpenseDetailPage), findsOneWidget);
      expect(repo.picks, 1);
      expect(repo.files.values.single.attached, 0);
      await m.refresh();
      await t.pumpAndSettle();
      expect(repo.picks, 1);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      expect(repo.records.length, 1);
      await t.pumpWidget(const SizedBox());
      m.dispose();
      h.dispose();
    },
  );
  testWidgets(
    'unchecked save retains String route result without opening gallery',
    (t) async {
      final h = await f.home(),
          repo = ReceiptFinance(),
          m = FinanceViewModel(repo, 'ali')..start();
      String? result;
      int requests = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpenseEditor(
                        model: m,
                        home: h,
                        onReceiptRequested: (_) => requests++,
                      ),
                    ),
                  );
                },
                child: const Text('Aç'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Aç'));
      await t.pumpAndSettle();
      await fill(t);
      await f.reveal(t, find.text('Gideri kaydet'));
      await t.tap(find.text('Gideri kaydet'));
      await t.pumpAndSettle();
      expect(result, repo.records.values.single.id);
      expect(requests, 0);
      expect(repo.picks, 0);
      await t.pumpWidget(const SizedBox());
      m.dispose();
      h.dispose();
    },
  );
  testWidgets('failed save does not request receipt and leaves form editable', (
    t,
  ) async {
    final h = await f.home(),
        repo = ReceiptFinance(),
        m = FinanceViewModel(repo, 'ali')..start();
    int requests = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push<String>(
                context,
                MaterialPageRoute(
                  builder: (_) => ExpenseEditor(
                    model: m,
                    home: h,
                    onReceiptRequested: (_) => requests++,
                  ),
                ),
              ),
              child: const Text('Aç'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Aç'));
    await t.pumpAndSettle();
    await fill(t);
    await f.reveal(t, find.text('Kaydettikten sonra belge ekle'));
    await t.tap(find.text('Kaydettikten sonra belge ekle'));
    repo.fail = true;
    await f.reveal(t, find.text('Gideri kaydet'));
    await t.tap(find.text('Gideri kaydet'));
    await t.pumpAndSettle();
    expect(requests, 0);
    expect(repo.records, isEmpty);
    expect(find.byType(ExpenseEditor), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    m.dispose();
    h.dispose();
  });
  testWidgets(
    'late successful save after scope disposal does not request picker',
    (t) async {
      final h = await f.home(),
          repo = ReceiptFinance(),
          m = FinanceViewModel(repo, 'ali')..start();
      int requests = 0;
      await t.pumpWidget(
        MaterialApp(
          home: ExpenseEditor(
            model: m,
            home: h,
            onReceiptRequested: (_) => requests++,
          ),
        ),
      );
      await t.pumpAndSettle();
      await fill(t);
      await f.reveal(t, find.text('Kaydettikten sonra belge ekle'));
      await t.tap(find.text('Kaydettikten sonra belge ekle'));
      repo.hold = Completer<FinanceRecord>();
      await f.reveal(t, find.text('Gideri kaydet'));
      await t.tap(find.text('Gideri kaydet'));
      await t.pump();
      expect(repo.calls.length, 1);
      expect(requests, 0);
      final command = repo.calls.single;
      await t.pumpWidget(const SizedBox());
      m.dispose();
      repo.hold!.complete(
        f.apply(
          'create',
          'ali',
          id: command.expenseId,
          payload: command.payload,
        ),
      );
      await t.pump();
      expect(requests, 0);
      h.dispose();
    },
  );
  testWidgets(
    'post-save picker suppressed for existing attachment or read-only scope',
    (t) async {
      for (final repo in [
        r.FakeReceipt()..value = r.receipt(),
        r.FakeReceipt(readOnly: true),
      ]) {
        int picks = 0;
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ReceiptPanel(
                key: UniqueKey(),
                repository: repo,
                creatorUID: 'ali',
                startPicker: true,
                picker: () async {
                  picks++;
                  return null;
                },
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(picks, 0);
      }
    },
  );
  testWidgets('ready card light/dark 320px 2x and menu remain accessible', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 1100);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final brightness in Brightness.values) {
      final repo = r.FakeReceipt()..value = r.receipt();
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ReceiptPanel(
                key: UniqueKey(),
                repository: repo,
                creatorUID: 'ali',
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.tap(find.byTooltip('Belge seçenekleri'));
      await t.pumpAndSettle();
      expect(find.text('Belgeyi kaldır'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.tapAt(const Offset(5, 1000));
      await t.pumpAndSettle();
    }
  });
}
