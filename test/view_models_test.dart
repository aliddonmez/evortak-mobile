import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_repository.dart';

void main() {
  test('yazma hatasında görev ve tamamlanma durumu değişmez', () async {
    final repository = MemoryRepository<HomeTask>([
      HomeTask(id: 't', title: 'Eski'),
    ]);
    final model = TaskViewModel(repository);
    await model.load();
    repository.failWrite = true;
    expect(await model.toggle('t'), false);
    expect(model.records.single.done, false);
    expect(repository.items.single.done, false);
    expect(model.error, isNotNull);
    repository.failWrite = false;
    expect(await model.toggle('t'), true);
    model.dispose();
  });

  test('tamamlanan görev düzenlenemez; geri alınınca düzenlenebilir', () async {
    final repository = MemoryRepository<HomeTask>([
      HomeTask(id: 't', title: 'Eski'),
    ]);
    final model = TaskViewModel(repository);
    await model.load();
    await model.toggle('t');
    expect(await model.saveTask(id: 't', title: 'Yeni', timing: null), false);
    await model.toggle('t');
    expect(await model.saveTask(id: 't', title: 'Yeni', timing: null), true);
    model.dispose();
  });

  test('erteleme aynı kimliği korur ve tekrar üretmez', () async {
    final repository = MemoryRepository<HomeTask>([
      HomeTask(
        id: 't',
        title: 'İş',
        timing: TaskTiming(DateTime(2026, 12, 17), TaskRepeat.daily),
      ),
    ]);
    final model = TaskViewModel(repository);
    await model.load();
    await model.saveTask(
      id: 't',
      title: 'İş',
      timing: TaskTiming(DateTime(2026, 12, 18), TaskRepeat.daily),
    );
    expect(model.records.length, 1);
    expect(model.records.single.id, 't');
    expect(model.records.single.done, false);
    model.dispose();
  });

  test('boş başlık ve UTF-16 sınırını aşan değerler kaydedilmez', () async {
    final repository = MemoryRepository<HomeTask>();
    final model = TaskViewModel(repository);
    await model.load();
    expect(await model.saveTask(title: '   ', timing: null), false);
    expect(await model.saveTask(title: '😀' * 251, timing: null), false);
    expect(repository.writes, 0);
    model.dispose();
  });

  test('alışveriş alındı/yine lazım kimlik ve miktarı korur', () async {
    final repository = MemoryRepository<ShoppingItem>();
    final model = ShoppingViewModel(repository);
    await model.load();
    await model.saveItem(name: ' Süt ', quantity: ' 2 litre ');
    final id = model.records.single.id;
    await model.setPurchased(id, true);
    expect(model.needed, isEmpty);
    await model.setPurchased(id, false);
    expect(model.needed.single.id, id);
    expect(model.needed.single.quantity, '2 litre');
    model.dispose();
  });

  test(
    'alışveriş miktarı boş veya çok uzunsa yazılmaz; hata eski kaydı korur',
    () async {
      final repository = MemoryRepository<ShoppingItem>();
      final model = ShoppingViewModel(repository);
      await model.load();
      expect(await model.saveItem(name: 'Süt', quantity: '  '), false);
      expect(await model.saveItem(name: 'Süt', quantity: 'x' * 201), false);
      await model.saveItem(name: 'Süt', quantity: '1 litre');
      repository.failWrite = true;
      expect(await model.setPurchased(model.records.single.id, true), false);
      expect(model.records.single.purchased, false);
      model.dispose();
    },
  );
  test('açık haftalık tekrarda kapatılan tarih önceki tamamlama geri alınca dönmez', () async {
    final due = DateTime(2026, 12, 17, 9);
    final repository = MemoryRepository<HomeTask>([
      HomeTask(
        id: 'first',
        title: 'Haftalık',
        timing: TaskTiming(due, TaskRepeat.weekly),
      ),
    ]);
    final model = TaskViewModel(
      repository,
      now: () => due,
      makeId: () => 'next',
    );
    await model.load();
    await model.toggle('first');
    expect(model.records.length, 2);
    await model.saveTask(id: 'next', title: 'Haftalık', timing: null);
    expect(await model.toggle('first'), true);
    expect(model.records.single.id, 'first');
    expect(model.records.single.done, false);
    expect(model.records.single.timing, isNull);
    await model.toggle('first');
    expect(model.records.length, 1);
    expect(model.records.single.timing, isNull);
    model.dispose();
  });

  test(
    'açık tekrardaki yeni başlık tarih ve tekrar tercihi geri almada korunur',
    () async {
      final due = DateTime(2026, 12, 17, 9);
      final revised = DateTime(2026, 12, 28, 14);
      final repository = MemoryRepository<HomeTask>([
        HomeTask(
          id: 'first',
          title: 'Eski',
          timing: TaskTiming(due, TaskRepeat.weekly),
        ),
      ]);
      final model = TaskViewModel(
        repository,
        now: () => due,
        makeId: () => 'next',
      );
      await model.load();
      await model.toggle('first');
      await model.saveTask(
        id: 'next',
        title: 'Güncel',
        timing: TaskTiming(revised, TaskRepeat.daily),
      );
      await model.toggle('first');
      expect(model.records.single.title, 'Güncel');
      expect(model.records.single.timing?.dueDate, revised);
      expect(model.records.single.timing?.repetition, TaskRepeat.daily);
      model.dispose();
    },
  );

  test(
    'düzenlenmiş tekrarın geri alınması kaydedilemezse iki kayıt da korunur',
    () async {
      final due = DateTime(2026, 12, 17, 9);
      final repository = MemoryRepository<HomeTask>([
        HomeTask(
          id: 'first',
          title: 'Haftalık',
          timing: TaskTiming(due, TaskRepeat.weekly),
        ),
      ]);
      final model = TaskViewModel(
        repository,
        now: () => due,
        makeId: () => 'next',
      );
      await model.load();
      await model.toggle('first');
      await model.saveTask(id: 'next', title: 'Haftalık', timing: null);
      repository.failWrite = true;
      expect(await model.toggle('first'), false);
      expect(model.records.length, 2);
      expect(model.records.first.done, true);
      expect(model.records.last.timing, isNull);
      expect(repository.items.length, 2);
      repository.failWrite = false;
      expect(await model.toggle('first'), true);
      expect(model.records.single.timing, isNull);
      model.dispose();
    },
  );
}
