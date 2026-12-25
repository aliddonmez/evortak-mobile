// P-EV-46.1/AC-46.2 — deterministic UI review fixture; no real account/file.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/expenses/application/finance_view_model.dart';
import 'package:evortak_mobile/features/expenses/presentation/expense_detail_page.dart';

import '../test/finance_module_test.dart' as f;
import '../test/receipt_module_test.dart' as r;
import '../test/receipt_visibility_test.dart' as v;

void main() {
  testWidgets('fiş ayrıntısı görsel inceleme', (t) async {
    final previousShadows = debugDisableShadows;
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = previousShadows);
    await t.runAsync(() async {
      final font = FontLoader('ReviewSF')
        ..addFont(
          File('/System/Library/Fonts/SFNS.ttf')
              .readAsBytes()
              .then((b) => ByteData.sublistView(b)),
        );
      await font.load();
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final entry in manifest) {
        final loader = FontLoader(entry['family']);
        for (final asset in entry['fonts']) {
          loader.addFont(rootBundle.load(asset['asset']));
        }
        await loader.load();
      }
    });
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final home = await f.home(),
        record = f.create(),
        repo = v.ReceiptFinance(initial: [record]);
    repo.files[record.id] = r.FakeReceipt()..value = r.receipt();
    final model = FinanceViewModel(repo, 'ali')..start();
    final key = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: 'ReviewSF',
            useMaterial3: false,
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
              backgroundColor: Color(0xfff5f7fb),
              titleTextStyle: TextStyle(
                fontFamily: 'ReviewSF',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            scaffoldBackgroundColor: const Color(0xfff5f7fb),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xff315cce),
            ).copyWith(primary: const Color(0xff315cce)),
          ),
          home: ExpenseDetailPage(model: model, home: home, id: record.id),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    // P-EV-48.1 / AC-48.5: inspect the actual open menu without real files.
    const captureMenu = bool.fromEnvironment('CAPTURE_DOCUMENT_MENU');
    if (captureMenu) {
      await t.tap(find.byTooltip('Belge seçenekleri'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await t.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        captureMenu
            ? '/private/tmp/evortak-dev050-menu-ui.png'
            : '/private/tmp/evortak-dev048-receipt-ui.png',
      ).writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    });
    await t.pumpWidget(const SizedBox());
    model.dispose();
    home.dispose();
  });
}
