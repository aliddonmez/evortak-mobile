// P-EV-45.1..4 / AC-45.1..10: focused domain/VM/UI; backend rules tested separately.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/receipts/domain/expense_receipt.dart';
import 'package:evortak_mobile/features/receipts/application/receipt_view_model.dart';
import 'package:evortak_mobile/features/receipts/presentation/receipt_panel.dart';

final png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+j9XcAAAAASUVORK5CYII=',
);
const upload = '00000000-0000-4000-8000-000000000001';
ExpenseReceipt receipt({
  ReceiptStatus status = ReceiptStatus.ready,
  String id = upload,
}) => ExpenseReceipt(
  homeID: 'home',
  expenseID: 'expense',
  creatorUID: 'ali',
  uploadID: id,
  path: ExpenseReceipt.objectPath('home', 'expense', id),
  contentType: 'image/png',
  size: png.length,
  status: status,
);

class FakeReceipt implements ReceiptRepository {
  FakeReceipt({this.readOnly = false, this.userID = 'ali'});
  @override
  final bool readOnly;
  @override
  final String userID;
  final access = StreamController<bool>.broadcast(sync: true);
  @override
  Stream<bool> get accessChanges => access.stream;
  ExpenseReceipt? value;
  Object? failure;
  Completer<Uint8List>? pendingDownload;
  int attached = 0, removed = 0, recovered = 0, downloads = 0, closed = 0;
  void check() {
    if (failure != null) throw failure!;
  }

  @override
  Future<ExpenseReceipt?> load() async {
    check();
    return value;
  }

  @override
  Future<void> attach(ReceiptImage image) async {
    check();
    attached++;
    value = receipt();
  }

  @override
  Future<void> remove(ExpenseReceipt r) async {
    check();
    removed++;
    value = null;
  }

  @override
  Future<void> recover(ExpenseReceipt r) async {
    check();
    recovered++;
    value = receipt();
  }

  @override
  Future<Uint8List> download(ExpenseReceipt r) async {
    check();
    downloads++;
    return pendingDownload == null ? png : await pendingDownload!.future;
  }

  @override
  void close() {
    closed++;
  }
}

ReceiptViewModel vm(
  FakeReceipt repo, {
  Future<ReceiptImage?> Function()? pick,
}) => ReceiptViewModel(repo, pick: pick ?? () async => ReceiptImage(png));
void main() {
  test('JPEG PNG signatures, zero/over limit and unsupported files', () {
    expect(ReceiptImage(png).contentType, 'image/png');
    expect(
      ReceiptImage(Uint8List.fromList([255, 216, 255, 1])).contentType,
      'image/jpeg',
    );
    for (final bytes in [
      Uint8List(0),
      Uint8List(ReceiptImage.maxBytes + 1),
      Uint8List.fromList([1, 2, 3]),
    ]) {
      expect(() => ReceiptImage(bytes), throwsA(isA<ReceiptFailure>()));
    }
    final limit = Uint8List(ReceiptImage.maxBytes)..setRange(0, 8, png);
    expect(ReceiptImage(limit).bytes.length, ReceiptImage.maxBytes);
  });
  test(
    'strict metadata compatibility does not turn malformed record into empty',
    () {
      final d = <String, dynamic>{
        'schemaVersion': 1,
        'homeID': 'home',
        'expenseID': 'expense',
        'creatorUID': 'ali',
        'uploadID': upload,
        'path': ExpenseReceipt.objectPath('home', 'expense', upload),
        'contentType': 'image/png',
        'size': png.length,
        'status': 'ready',
        'createdAt': DateTime(2026),
        'updatedAt': DateTime(2026),
      };
      expect(
        ExpenseReceipt.decode(d, 'home', 'expense').status,
        ReceiptStatus.ready,
      );
      for (final change in [
        {'homeID': 'other'},
        {'path': 'public/x'},
        {'status': 'invented'},
        {'size': 0},
        {'schemaVersion': 2},
        {'extra': 1},
      ]) {
        expect(
          () => ExpenseReceipt.decode({...d, ...change}, 'home', 'expense'),
          throwsA(isA<ReceiptFailure>()),
        );
      }
    },
  );
  test('old expense empty; picker cancellation creates nothing', () async {
    final r = FakeReceipt(), m = vm(FakeReceipt());
    m.dispose();
    final v = vm(r, pick: () async => null);
    await v.load();
    await v.add();
    expect(r.attached, 0);
    expect(v.receipt, isNull);
    v.dispose();
  });
  test('attach refresh recover remove; failures remain visible', () async {
    final r = FakeReceipt(), m = vm(r);
    await m.load();
    await m.add();
    expect(r.attached, 1);
    expect(m.receipt, isNotNull);
    r.value = receipt(status: ReceiptStatus.pending);
    await m.load();
    await m.recover();
    expect(r.recovered, 1);
    r.failure = const ReceiptFailure('Offline');
    await m.remove();
    expect(m.error, 'Offline');
    expect(m.receipt, isNotNull);
    r.failure = null;
    await m.remove();
    expect(m.receipt, isNull);
    expect(r.removed, 1);
    m.dispose();
  });
  test(
    'cached image is re-authorized without repeated file download',
    () async {
      final r = FakeReceipt()..value = receipt(), m = vm(r);
      await m.load();
      await m.open();
      await m.open();
      expect(r.downloads, 1);
      r.failure = const ReceiptFailure('Yetki yok');
      await m.open();
      expect(m.error, 'Yetki yok');
      expect(m.image, isNull);
      m.dispose();
      expect(m.image, isNull);
    },
  );
  test(
    'late picker after account or home invalidation never attaches',
    () async {
      final picked = Completer<ReceiptImage?>(), r = FakeReceipt();
      final m = vm(r, pick: () => picked.future);
      await m.load();
      final op = m.add();
      r.access.add(false);
      picked.complete(ReceiptImage(png));
      await op;
      expect(r.attached, 0);
      expect(m.active, isFalse);
      expect(m.image, isNull);
      m.dispose();
    },
  );
  test('late download after scope loss is discarded', () async {
    final r = FakeReceipt()
          ..value = receipt()
          ..pendingDownload = Completer<Uint8List>(),
        m = vm(r);
    await m.load();
    final op = m.open();
    await Future<void>.delayed(Duration.zero);
    r.access.add(false);
    r.pendingDownload!.complete(png);
    await op;
    expect(m.image, isNull);
    m.dispose();
  });
  test(
    'remote replacement clears cached image and old loading result',
    () async {
      final r = FakeReceipt()..value = receipt(), m = vm(r);
      await m.load();
      await m.open();
      r.value = receipt(id: '00000000-0000-4000-8000-000000000002');
      await m.load();
      expect(m.image, isNull);
      m.dispose();
    },
  );
  testWidgets('creator empty/add; member and archive cannot mutate', (t) async {
    for (final r in [
      FakeReceipt(),
      FakeReceipt(userID: 'mert'),
      FakeReceipt(readOnly: true),
    ]) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReceiptPanel(
              key: UniqueKey(),
              repository: r,
              creatorUID: 'ali',
              picker: () async => ReceiptImage(png),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.text('Belge ekle'),
        r.userID == 'ali' && !r.readOnly ? findsOneWidget : findsNothing,
      );
      expect(find.text('Belgeyi kaldır'), findsNothing);
    }
  });
  testWidgets(
    'confirmation cancel preserves file; confirmed remove only attachment',
    (t) async {
      final r = FakeReceipt()..value = receipt();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReceiptPanel(repository: r, creatorUID: 'ali'),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Belge seçenekleri'));
      await t.pumpAndSettle();
      await t.tap(find.text('Belgeyi kaldır'));
      await t.pumpAndSettle();
      await t.tap(find.text('Vazgeç'));
      await t.pumpAndSettle();
      expect(r.removed, 0);
      await t.tap(find.byTooltip('Belge seçenekleri'));
      await t.pumpAndSettle();
      await t.tap(find.text('Belgeyi kaldır'));
      await t.pumpAndSettle();
      await t.tap(find.text('Belgeyi kaldır').last);
      await t.pumpAndSettle();
      expect(r.removed, 1);
      expect(find.text('Bu masrafa belge eklenmemiş.'), findsOneWidget);
    },
  );
  testWidgets('320px 2x long error and pending actions have no overflow', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final r = FakeReceipt()..value = receipt(status: ReceiptStatus.pending);
    await t.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReceiptPanel(repository: r, creatorUID: 'ali'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('İşlemi tamamla'), findsOneWidget);
  });
}
