// P-EV-47.1..4 / AC-47.1..8: domain, picker validation, scope and touch viewer.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:file_selector/file_selector.dart';
import 'package:evortak_mobile/features/receipts/domain/expense_receipt.dart';
import 'package:evortak_mobile/features/receipts/data/gallery_receipt_picker.dart';
import 'package:evortak_mobile/features/receipts/application/receipt_view_model.dart';
import 'package:evortak_mobile/features/receipts/presentation/receipt_panel.dart';
import 'package:evortak_mobile/features/receipts/presentation/document_viewer_page.dart';

import 'receipt_module_test.dart' as r;
import 'support/document_fixtures.dart';
import 'receipt_visibility_test.dart' as v;
import 'finance_module_test.dart' as f;

import 'package:evortak_mobile/features/expenses/application/finance_view_model.dart';
import 'package:evortak_mobile/features/expenses/presentation/finance_panel.dart';

ExpenseReceipt pdfReceipt() => ExpenseReceipt(
  homeID: 'home',
  expenseID: 'expense',
  creatorUID: 'ali',
  uploadID: r.upload,
  path: ExpenseReceipt.objectPath('home', 'expense', r.upload),
  contentType: 'application/pdf',
  size: documentPDF().length,
  status: ReceiptStatus.ready,
);

class PDFRepo extends r.FakeReceipt {
  PDFRepo() {
    value = pdfReceipt();
  }
  @override
  Future<Uint8List> download(ExpenseReceipt receipt) async {
    downloads++;
    return documentPDF();
  }
}

class DocumentFinance extends v.ReceiptFinance implements DocumentPickerSource {
  final sources = <DocumentSelectionSource>[];
  @override
  Future<ExpenseDocument?> pickDocument(DocumentSelectionSource source) async {
    sources.add(source);
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'PDF type is additive and does not change legacy image identity/metadata',
    () {
      expect(ExpenseDocument(documentPDF()).contentType, 'application/pdf');
      expect(ReceiptImage(r.png).contentType, 'image/png');
      final data = <String, dynamic>{
        'schemaVersion': 1,
        'homeID': 'home',
        'expenseID': 'expense',
        'creatorUID': 'ali',
        'uploadID': r.upload,
        'path': pdfReceipt().path,
        'contentType': 'application/pdf',
        'size': documentPDF().length,
        'status': 'ready',
        'createdAt': DateTime(2026),
        'updatedAt': DateTime(2026),
      };
      expect(
        ExpenseReceipt.decode(data, 'home', 'expense').path,
        pdfReceipt().path,
      );
      expect(
        () => ExpenseDocument(Uint8List.fromList('PK zip'.codeUnits)),
        throwsA(isA<ReceiptFailure>()),
      );
    },
  );
  test('selected PDF is parsed locally despite misleading filename; size rejects before parser', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    int calls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(GalleryReceiptPicker.pdfChannel, (
          call,
        ) async {
          expect(call.method, 'inspectPDF');
          expect(call.arguments, isA<Uint8List>());
          calls++;
          return {'pages': 1};
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(GalleryReceiptPicker.pdfChannel, null),
    );
    final selected = await GalleryReceiptPicker().validate(
      XFile.fromData(documentPDF(), name: 'invoice.jpg'),
    );
    expect(selected.contentType, 'application/pdf');
    expect(calls, 1);
    await expectLater(
      GalleryReceiptPicker().validate(
        XFile.fromData(
          Uint8List(ExpenseDocument.maxBytes + 1),
          name: 'large.pdf',
        ),
      ),
      throwsA(isA<ReceiptFailure>()),
    );
    expect(calls, 1);
  });
  test(
    'invalid/locked/over-page PDF channel errors become explicit rejection',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        GalleryReceiptPicker.pdfChannel,
        (_) async => throw PlatformException(code: 'invalid-pdf'),
      );
      await expectLater(
        GalleryReceiptPicker().validate(
          XFile.fromData(documentPDF(), name: 'bad.pdf'),
        ),
        throwsA(isA<ReceiptFailure>()),
      );
      messenger.setMockMethodCallHandler(
        GalleryReceiptPicker.pdfChannel,
        (_) async => {'pages': 21},
      );
      await expectLater(
        GalleryReceiptPicker().validate(
          XFile.fromData(documentPDF(), name: 'many.pdf'),
        ),
        throwsA(isA<ReceiptFailure>()),
      );
      messenger.setMockMethodCallHandler(GalleryReceiptPicker.pdfChannel, null);
    },
  );
  test('new PDF support is not claimed for an unsupported platform', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await expectLater(
      GalleryReceiptPicker().validate(XFile.fromData(documentPDF())),
      throwsA(isA<ReceiptFailure>()),
    );
  });
  testWidgets(
    'document source cancellation and Files selection do not write until valid bytes',
    (t) async {
      final repo = r.FakeReceipt();
      final choices = <DocumentSelectionSource>[];
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReceiptPanel(
              repository: repo,
              creatorUID: 'ali',
              documentPicker: (source) async {
                choices.add(source);
                return null;
              },
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Belge ekle'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 350));
      await t.tap(find.text('Vazgeç'));
      await t.pumpAndSettle();
      expect(choices, isEmpty);
      expect(repo.attached, 0);
      await t.tap(find.text('Belge ekle'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 350));
      await t.tap(find.text('Dosyalardan seç'));
      await t.pumpAndSettle();
      expect(choices, [DocumentSelectionSource.files]);
      expect(repo.attached, 0);
    },
  );
  testWidgets('late document picker after access loss never uploads', (
    t,
  ) async {
    final repo = r.FakeReceipt(), selection = Completer<ExpenseDocument?>();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReceiptPanel(
            repository: repo,
            creatorUID: 'ali',
            documentPicker: (_) => selection.future,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Belge ekle'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    await t.tap(find.text('Dosyalardan seç'));
    await t.pump();
    repo.access.add(false);
    selection.complete(ExpenseDocument(documentPDF()));
    await t.pumpAndSettle();
    expect(repo.attached, 0);
    expect(find.text('Belge ekle'), findsNothing);
  });
  testWidgets(
    'tap opens full screen; double tap, pinch and reset adjust actual transform',
    (t) async {
      final repo = r.FakeReceipt()..value = r.receipt();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReceiptPanel(repository: repo, creatorUID: 'ali'),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(repo.downloads, 0);
      await t.tap(find.text('Belgeyi görüntüle'));
      await t.pumpAndSettle();
      expect(find.byType(DocumentViewerPage), findsOneWidget);
      expect(repo.downloads, 1);
      final finder = find.byKey(const ValueKey('document-image-zoom'));
      final view = t.widget<InteractiveViewer>(finder),
          controller = view.transformationController!;
      final point = t.getCenter(finder);
      await t.tapAt(point);
      await t.pump(const Duration(milliseconds: 80));
      await t.tapAt(point);
      await t.pumpAndSettle();
      expect(controller.value.getMaxScaleOnAxis(), 3);
      await t.tap(find.byTooltip('Görseli sığdır'));
      await t.pump();
      expect(controller.value.getMaxScaleOnAxis(), 1);
      final first = await t.startGesture(
        point - const Offset(40, 0),
        pointer: 1,
      );
      final second = await t.startGesture(
        point + const Offset(40, 0),
        pointer: 2,
      );
      await t.pump();
      await first.moveTo(point - const Offset(80, 0));
      await second.moveTo(point + const Offset(80, 0));
      await t.pump();
      expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));
      await first.up();
      await second.up();
      await t.pumpAndSettle();
      repo.access.add(false);
      await t.pumpAndSettle();
      expect(find.byType(Image), findsNothing);
      expect(
        find.text('Belge erişimi değişti. Bu görünümü kapat.'),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'native PDF view receives bytes and is removed after scope loss',
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
        call,
      ) async {
        calls.add(call);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          SystemChannels.platform_views,
          null,
        ),
      );
      final repo = PDFRepo(),
          model = ReceiptViewModel(repo, pick: () async => null);
      await model.load();
      await model.open();
      await t.pumpWidget(MaterialApp(home: DocumentViewerPage(model: model)));
      await t.pumpAndSettle();
      expect(find.byType(UiKitView), findsOneWidget);
      final view = t.widget<UiKitView>(find.byType(UiKitView));
      expect(view.viewType, 'evortak/pdf-document');
      expect(view.creationParams, documentPDF());
      expect(calls.any((c) => c.method == 'create'), isTrue);
      repo.access.add(false);
      await t.pumpAndSettle();
      expect(find.byType(UiKitView), findsNothing);
      await t.pumpWidget(const SizedBox());
      model.dispose();
      debugDefaultTargetPlatformOverride = null;
    },
  );
  testWidgets(
    'document chooser and full-screen image remain usable at320px 2x',
    (t) async {
      t.view.physicalSize = const Size(320, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = r.FakeReceipt()..value = r.receipt();
      await t.pumpWidget(
        MaterialApp(
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ReceiptPanel(repository: repo, creatorUID: 'ali'),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Belgeyi görüntüle'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byType(DocumentViewerPage), findsOneWidget);
    },
  );
  testWidgets('new saved expense opens document source choice only after ACK', (
    t,
  ) async {
    final h = await f.home(),
        repo = DocumentFinance(),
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
    await v.fill(t);
    await f.reveal(t, find.text('Kaydettikten sonra belge ekle'));
    await t.tap(find.text('Kaydettikten sonra belge ekle'));
    await f.reveal(t, find.text('Gideri kaydet'));
    await t.tap(find.text('Gideri kaydet'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    expect(repo.records.length, 1);
    expect(repo.sources, isEmpty);
    expect(find.text('Dosyalardan seç'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 400));
    await t.ensureVisible(find.text('Dosyalardan seç'));
    await t.tap(find.text('Dosyalardan seç'));
    await t.pumpAndSettle();
    expect(repo.sources, [DocumentSelectionSource.files]);
    expect(repo.records.length, 1);
    expect(repo.files.values.single.attached, 0);
    await t.pumpWidget(const SizedBox());
    m.dispose();
    h.dispose();
  });
  testWidgets('source choice scrolls at320px 2x without overflow', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final repo = r.FakeReceipt();
    await t.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReceiptPanel(
              repository: repo,
              creatorUID: 'ali',
              documentPicker: (_) async => null,
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Belge ekle'));
    await t.pumpAndSettle();
    await t.tap(find.text('Belge ekle'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    expect(t.takeException(), isNull);
    await t.ensureVisible(find.text('Dosyalardan seç'));
    await t.tap(find.text('Dosyalardan seç'));
    await t.pumpAndSettle();
    expect(repo.attached, 0);
    expect(t.takeException(), isNull);
  });
}
