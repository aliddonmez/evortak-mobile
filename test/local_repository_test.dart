import 'dart:io';

import 'package:evortak_mobile/core/data/json_file_repository.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;
  JsonFileRepository<HomeTask> repository() => JsonFileRepository(
    file: file,
    decode: HomeTask.fromJson,
    encode: (task) => task.toJson(),
  );
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('evortak-test-');
    file = File('${directory.path}/guest/tasks.json');
  });
  tearDown(() async => directory.delete(recursive: true));

  test(
    'yeni uygulama oturumu yazılmış görevi aynı kimlik ve tarihle okur',
    () async {
      final first = TaskViewModel(repository(), makeId: () => 'saved');
      await first.load();
      await first.saveTask(
        title: '  Temizlik  ',
        timing: TaskTiming(DateTime(2026, 12, 17, 8), TaskRepeat.weekly),
      );
      first.dispose();
      final reopened = TaskViewModel(repository());
      await reopened.load();
      expect(reopened.records.single.id, 'saved');
      expect(reopened.records.single.title, 'Temizlik');
      expect(reopened.records.single.timing?.repetition, TaskRepeat.weekly);
      reopened.dispose();
    },
  );

  test(
    'bozuk arşiv boş sayılmaz, yazma kapalı kalır ve dosya korunur',
    () async {
      await file.parent.create(recursive: true);
      await file.writeAsString('broken-content');
      final model = TaskViewModel(repository());
      await model.load();
      expect(model.loaded, false);
      expect(model.error, isNotNull);
      expect(await model.saveTask(title: 'Yeni', timing: null), false);
      expect(await file.readAsString(), 'broken-content');
      model.dispose();
    },
  );

  test('desteklenmeyen şema sürümü sessizce açılmaz', () async {
    await file.parent.create(recursive: true);
    await file.writeAsString('{"version":99,"records":[]}');
    expect(repository().load(), throwsFormatException);
  });

  test(
    'yarım kalan atomik yazıda ana dosya yoksa önceki yedek okunur',
    () async {
      await repository().save([HomeTask(id: 't', title: 'Korunacak')]);
      await file.rename('${file.path}.bak');
      final loaded = await repository().load();
      expect(loaded.single.title, 'Korunacak');
      await repository().save(loaded);
      expect((await repository().load()).single.id, 't');
    },
  );
  test('tarihsiz yapılan tekrar geri alındıktan sonra yeniden açıldığında tarihsiz kalır', () async {
    final due = DateTime(2026, 12, 17, 9);
    final first = TaskViewModel(
      repository(),
      now: () => due,
      makeId: () => 'first',
    );
    await first.load();
    await first.saveTask(
      title: 'Haftalık',
      timing: TaskTiming(due, TaskRepeat.weekly),
    );
    first.dispose();
    final second = TaskViewModel(
      repository(),
      now: () => due,
      makeId: () => 'next',
    );
    await second.load();
    await second.toggle('first');
    await second.saveTask(id: 'next', title: 'Haftalık', timing: null);
    await second.toggle('first');
    second.dispose();
    final reopened = TaskViewModel(repository());
    await reopened.load();
    expect(reopened.records.single.id, 'first');
    expect(reopened.records.single.timing, isNull);
    expect(reopened.records.single.done, false);
    reopened.dispose();
  });
}
