import 'dart:async';

import 'package:evortak_mobile/app/firebase_startup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const lists = MaterialApp(home: Scaffold(body: Text('Kişisel listeler')));

void main() {
  testWidgets('SDK hazırlanırken listeler açılmaz, başarıda devam eder', (
    tester,
  ) async {
    final completion = Completer<void>();
    await tester.pumpWidget(
      FirebaseStartup(initialize: () => completion.future, child: lists),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Kişisel listeler'), findsNothing);
    completion.complete();
    await tester.pumpAndSettle();
    expect(find.text('Kişisel listeler'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Firebase hatası yeniden denenir; yerel veri hatası olarak sunulmaz',
    (tester) async {
      var attempts = 0;
      await tester.pumpWidget(
        FirebaseStartup(
          initialize: () async {
            if (++attempts == 1) throw StateError('SDK unavailable');
          },
          child: lists,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hesap hizmeti başlatılamadı.'), findsOneWidget);
      expect(
        find.text('Kayıt alanı açılamadı. Verilerin silinmedi.'),
        findsNothing,
      );
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('Kişisel listeler'), findsOneWidget);
    },
  );

  testWidgets(
    'küçük ekranda SDK hatasına rağmen kişisel listelere devam edilir',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var attempts = 0;
      await tester.pumpWidget(
        FirebaseStartup(
          initialize: () async {
            attempts++;
            throw StateError('Wrong project');
          },
          child: lists,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kişisel listelerle devam et'));
      await tester.pumpAndSettle();
      expect(find.text('Kişisel listeler'), findsOneWidget);
      expect(attempts, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
