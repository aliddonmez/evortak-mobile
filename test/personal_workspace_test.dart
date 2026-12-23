import 'dart:async';
import 'dart:io';

import 'package:evortak_mobile/app/personal_workspace.dart';
import 'package:evortak_mobile/core/data/record_repository.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/memory_repository.dart';

class DelayedTasks implements RecordRepository<HomeTask> {
  final loaded = Completer<List<HomeTask>>();
  int writes = 0;
  @override
  Future<List<HomeTask>> load() => loaded.future;
  @override
  Future<void> save(List<HomeTask> records) async {
    writes++;
  }
}

void main() {
  test('gerçek dosyalarda guest, A ve B kaynakları ayrı kalır; çıkış guest verisini geri açar', () async {
    final root = await Directory.systemTemp.createTemp('evortak-scope-test-');
    final repository = FakeAuth();
    final account = AccountViewModel(repository);
    final workspace = PersonalWorkspace(
      account,
      LocalPersonalModels(root).call,
    );
    try {
      await flushAuth();
      await workspace.models!.load();
      await workspace.models!.tasks.saveTask(
        title: 'Misafir kaydı',
        timing: null,
      );
      final guest = File('${root.path}/guest/tasks-v1.json');
      final original = await guest.readAsString();
      repository.emit(
        const Account(id: 'A', email: 'a@example.com', verified: false),
      );
      await flushAuth();
      await workspace.models!.load();
      expect(workspace.models!.tasks.records, isEmpty);
      await workspace.models!.tasks.saveTask(title: 'A özel', timing: null);
      final old = workspace.models!;
      repository.emit(
        const Account(id: 'B', email: 'b@example.com', verified: false),
      );
      expect(workspace.models, isNot(same(old)));
      expect(
        await old.tasks.saveTask(title: 'Eski form yazısı', timing: null),
        false,
      );
      await flushAuth();
      await workspace.models!.load();
      expect(workspace.models!.tasks.records, isEmpty);
      repository.emit(
        const Account(id: 'A', email: 'a@example.com', verified: false),
      );
      await flushAuth();
      await workspace.models!.load();
      expect(workspace.models!.tasks.records.single.title, 'A özel');
      repository.emit(null);
      await flushAuth();
      await workspace.models!.load();
      expect(workspace.models!.tasks.records.single.title, 'Misafir kaydı');
      expect(await guest.readAsString(), original);
    } finally {
      workspace.dispose();
      account.dispose();
      await repository.close();
      await root.delete(recursive: true);
    }
  });

  test(
    'geç gelen A okuması B verisini veya kaynak seçimini geri döndürmez',
    () async {
      final repository = FakeAuth();
      final account = AccountViewModel(repository);
      final delayed = DelayedTasks();
      final workspace = PersonalWorkspace(
        account,
        (id) => PersonalModels(
          tasks: TaskViewModel(
            id == 'A'
                ? delayed
                : MemoryRepository<HomeTask>([
                    HomeTask(id: id ?? 'g', title: id ?? 'Guest'),
                  ]),
          ),
          shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
        ),
      );
      await flushAuth();
      repository.emit(
        const Account(id: 'A', email: 'a@example.com', verified: true),
      );
      final aModels = workspace.models;
      repository.emit(
        const Account(id: 'B', email: 'b@example.com', verified: true),
      );
      await flushAuth();
      delayed.loaded.complete([HomeTask(id: 'a-task', title: 'A geç sonuç')]);
      await flushAuth();
      expect(workspace.scopeKey, 'account:B');
      expect(workspace.models!.tasks.records.single.title, 'B');
      expect(workspace.models, isNot(same(aModels)));
      repository.events.addError(
        const AccountFailure('auth state unavailable'),
      );
      expect(workspace.models, isNull);
      workspace.dispose();
      account.dispose();
      await repository.close();
    },
  );
}
