import 'package:evortak_mobile/app/evortak_app.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_repository.dart';

void main() {
  testWidgets('ürün formu klavyede genişler ve iptal kayıt oluşturmaz', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final tasks = TaskViewModel(MemoryRepository<HomeTask>());
    final shopping = ShoppingViewModel(MemoryRepository<ShoppingItem>());
    addTearDown(tasks.dispose);
    addTearDown(shopping.dispose);
    await tasks.load();
    await shopping.load();
    await tester.pumpWidget(EvOrtakApp(tasks: tasks, shopping: shopping));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alışveriş'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ürün ekle'));
    await tester.pumpAndSettle();
    final initialTop = tester.getTopLeft(find.text('Vazgeç')).dy;
    await tester.enterText(
      find.byType(TextFormField).first,
      'Kaydedilmeyecek ürün',
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Vazgeç')).dy, lessThan(initialTop));
    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomRight(find.byType(TextFormField).at(1)).dy,
      lessThanOrEqualTo(544),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(shopping.records, isEmpty);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets(
    '320 pikselde görev oluşturma, tamamlama ve alışveriş miktarı akışı',
    (tester) async {
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final tasks = TaskViewModel(MemoryRepository<HomeTask>());
      final shopping = ShoppingViewModel(MemoryRepository<ShoppingItem>());
      addTearDown(tasks.dispose);
      addTearDown(shopping.dispose);
      await tasks.load();
      await shopping.load();
      await tester.pumpWidget(EvOrtakApp(tasks: tasks, shopping: shopping));
      await tester.pumpAndSettle();
      expect(find.text('Bekleyen görevin yok.'), findsOneWidget);
      await tester.ensureVisible(find.text('Yeni görev'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni görev'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Ekle'))
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextFormField), 'Çamaşırları yıka');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(tasks.records.single.title, 'Çamaşırları yıka');
      await tester.ensureVisible(find.text('Çamaşırları yıka'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Çamaşırları yıka'));
      await tester.pumpAndSettle();
      expect(tasks.records.single.done, true);
      await tester.tap(find.text('Alışveriş'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Ürün ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Süt');
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(1), '2 litre');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Süt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Süt'));
      await tester.pumpAndSettle();
      expect(shopping.records.single.purchased, true);
      await tester.ensureVisible(find.text('Yine lazım / İşareti geri al'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yine lazım / İşareti geri al'));
      await tester.pumpAndSettle();
      expect(shopping.records.single.purchased, false);
      expect(shopping.records.single.quantity, '2 litre');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'okuma hatasında yeniden deneme listeyi açar; yazma hatası formu kapatmaz',
    (tester) async {
      final repository = MemoryRepository<HomeTask>()..failRead = true;
      final tasks = TaskViewModel(repository);
      final shopping = ShoppingViewModel(MemoryRepository<ShoppingItem>());
      addTearDown(tasks.dispose);
      addTearDown(shopping.dispose);
      await tasks.load();
      await shopping.load();
      await tester.pumpWidget(EvOrtakApp(tasks: tasks, shopping: shopping));
      await tester.pumpAndSettle();
      expect(find.text('Yeniden dene'), findsOneWidget);
      repository.failRead = false;
      await tester.tap(find.text('Yeniden dene'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Yeni görev'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni görev'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'İş');
      await tester.pumpAndSettle();
      repository.failWrite = true;
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsOneWidget);
      expect(tasks.records, isEmpty);
      repository.failWrite = false;
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(tasks.records.single.title, 'İş');
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Evimiz seçimi kişisel veriyi paylaşılmış gibi göstermez ve yazmayı açmaz',
    (tester) async {
      final taskRepository = MemoryRepository<HomeTask>([
        HomeTask(id: 't', title: 'Özel görev'),
      ]);
      final shoppingRepository = MemoryRepository<ShoppingItem>([
        const ShoppingItem(id: 's', name: 'Özel ürün', quantity: '2 adet'),
      ]);
      final tasks = TaskViewModel(taskRepository);
      final shopping = ShoppingViewModel(shoppingRepository);
      addTearDown(tasks.dispose);
      addTearDown(shopping.dispose);
      await tasks.load();
      await shopping.load();
      await tester.pumpWidget(EvOrtakApp(tasks: tasks, shopping: shopping));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Evimiz'));
      await tester.pumpAndSettle();
      expect(find.text('Özel görev'), findsNothing);
      expect(find.text('Yeni görev'), findsNothing);
      await tester.ensureVisible(find.text('Kişisel alanıma dön'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kişisel alanıma dön'));
      await tester.pumpAndSettle();
      expect(tasks.records.single.title, 'Özel görev');
      await tester.tap(find.text('Alışveriş'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Evimiz'));
      await tester.pumpAndSettle();
      expect(find.text('Özel ürün'), findsNothing);
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is IconButton && widget.tooltip == 'Ürün ekle',
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.ensureVisible(find.text('Kişisel alanıma dön'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kişisel alanıma dön'));
      await tester.pumpAndSettle();
      expect(shopping.records.single.quantity, '2 adet');
      expect(taskRepository.writes, 0);
      expect(shoppingRepository.writes, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'geri alma reddi ana ekranda hemen görünür ve yeni forma taşınmaz',
    (tester) async {
      final due = DateTime(2026, 12, 17, 9);
      final repository = MemoryRepository<HomeTask>([
        HomeTask(
          id: 'first',
          title: 'Önceki hafta',
          done: true,
          completedAt: due,
          timing: TaskTiming(due, TaskRepeat.weekly),
          nextTaskId: 'second',
        ),
        HomeTask(
          id: 'second',
          title: 'Sonraki hafta',
          done: true,
          completedAt: due.add(const Duration(days: 7)),
          timing: TaskTiming(
            due.add(const Duration(days: 7)),
            TaskRepeat.weekly,
          ),
        ),
      ]);
      final tasks = TaskViewModel(repository);
      final shopping = ShoppingViewModel(MemoryRepository<ShoppingItem>());
      addTearDown(tasks.dispose);
      addTearDown(shopping.dispose);
      await tasks.load();
      await shopping.load();
      await tester.pumpWidget(EvOrtakApp(tasks: tasks, shopping: shopping));
      await tester.pumpAndSettle();
      for (var attempt = 0; attempt < 2; attempt++) {
        await tester.ensureVisible(find.text('Önceki hafta'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Önceki hafta'));
        await tester.pumpAndSettle();
        expect(find.text('İşlem tamamlanamadı'), findsOneWidget);
        expect(
          find.text('Sonraki tekrar tamamlanmış. Önce onu geri almalısın.'),
          findsOneWidget,
        );
        expect(tasks.error, isNull);
        expect(tasks.records.every((task) => task.done), true);
        expect(repository.writes, 0);
        await tester.tap(find.text('Tamam'));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(find.text('Yeni görev'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni görev'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsOneWidget);
      expect(
        find.text('Sonraki tekrar tamamlanmış. Önce onu geri almalısın.'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
