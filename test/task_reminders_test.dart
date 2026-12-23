import 'dart:async';

import 'package:evortak_mobile/app/task_reminder_workspace.dart';
import 'package:evortak_mobile/app/personal_workspace.dart';
import 'package:evortak_mobile/app/evortak_app.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';

import 'support/memory_repository.dart';
import 'support/fake_auth.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/reminders/domain/task_reminder_plan.dart';
import 'package:evortak_mobile/features/reminders/domain/reminder_repository.dart';
import 'package:evortak_mobile/features/reminders/application/task_reminder_view_model.dart';
import 'package:evortak_mobile/features/reminders/data/native_reminder_repository.dart';
import 'package:evortak_mobile/features/reminders/presentation/task_reminder_settings.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';

final now = DateTime(2030, 1, 1);
HomeTask task(
  String id, {
  String? assignee,
  String? claim,
  bool done = false,
  int? minutes = 1,
}) => HomeTask(
  id: id,
  title: id,
  done: done,
  assignedTo: assignee,
  claimedBy: claim,
  timing: minutes == null
      ? null
      : TaskTiming(now.add(Duration(minutes: minutes)), null),
);
List<TaskReminder> plan(
  List<HomeTask> personal, [
  List<HomeTask> shared = const [],
  String? uid = 'ali',
]) => planTaskReminders(
  personal: personal,
  shared: shared,
  userId: uid,
  now: now,
);

class FakeReminders implements ReminderRepository {
  String scope = '';
  String preference = '';
  String permission = 'allowed';
  final preferences = <String, bool>{};
  final writes = <String, List<TaskReminder>>{};
  int requests = 0;
  int replacements = 0;
  bool fail = false;
  Completer<ReminderState>? delayed;
  Completer<ReminderState>? configureDelay;
  Completer<int>? replaceDelay;
  ReminderState get state => ReminderState(
    enabled: preferences[preference] ?? false,
    permission: permission,
  );
  @override
  Future<ReminderState> activate(String scope, String preferenceKey) async {
    this.scope = scope;
    preference = preferenceKey;
    writes.clear();
    return delayed?.future ?? state;
  }

  @override
  Future<ReminderState> configure(String scope, bool enabled) async {
    requests++;
    if (scope != this.scope) throw StateError('stale');
    preferences[preference] = enabled && permission == 'allowed';
    return configureDelay?.future ?? state;
  }

  @override
  Future<int> replace(String scope, List<TaskReminder> plan) async {
    replacements++;
    if (fail || scope != this.scope) throw StateError('failed');
    writes[scope] = plan;
    return replaceDelay?.future ?? plan.length;
  }

  @override
  Future<void> openSettings() async {
    if (fail) throw StateError('failed');
  }
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump();
}

void main() {
  // P-EV-28.1 / AC-EV-28.1/2
  test('excludes completed, undated, due-now and past tasks', () {
    expect(
      plan([
        task('future'),
        task('done', done: true),
        task('undated', minutes: null),
        task('past', minutes: -1),
        task('now', minutes: 0),
      ]).map((e) => e.key),
      ['personal:future'],
    );
  });
  test('shared recipients include current assignee or claimant only', () {
    expect(
      plan([], [
        task('assigned', assignee: 'ali'),
        task('claimed', claim: 'ali'),
        task('other', assignee: 'saner'),
        task('free'),
      ]).map((e) => e.key),
      ['shared:assigned', 'shared:claimed'],
    );
    expect(plan([], [task('guest')], null), isEmpty);
  });
  test(
    'chronological deterministic cap and cross-area identifier separation',
    () {
      final result = plan(
        [
          task('same'),
          for (var i = 70; i > 0; i--) task('p$i', minutes: i + 1),
        ],
        [task('same', assignee: 'ali')],
      );
      expect(result.length, 60);
      expect(result.take(2).map((e) => e.key), [
        'personal:same',
        'shared:same',
      ]);
      expect(result.last.at, now.add(const Duration(minutes: 59)));
    },
  );
  test(
    'completion removes occurrence and future successor is planned once',
    () {
      expect(
        plan([task('old', done: true), task('next', minutes: 1441)]).single.key,
        'personal:next',
      );
    },
  );
  // P-EV-28.2 / AC-EV-28.3/4
  testWidgets(
    'default off never requests OS permission; explicit enable schedules',
    (tester) async {
      final repo = FakeReminders();
      final vm = TaskReminderViewModel(repo);
      addTearDown(vm.dispose);
      vm.update('ali|home', 'ali', plan([task('one')]));
      await settle(tester);
      expect(repo.requests, 0);
      expect(vm.enabled, false);
      expect(vm.scheduled, 0);
      await vm.setEnabled(true);
      await settle(tester);
      expect(repo.requests, 1);
      expect(vm.scheduled, 1);
    },
  );
  testWidgets('permission denied is honest and independent from task data', (
    tester,
  ) async {
    final repo = FakeReminders()..permission = 'denied';
    final vm = TaskReminderViewModel(repo);
    addTearDown(vm.dispose);
    final tasks = [task('one')];
    vm.update('ali', 'ali', plan(tasks));
    await settle(tester);
    await vm.setEnabled(true);
    await settle(tester);
    expect(vm.permission, 'denied');
    expect(vm.enabled, false);
    expect(vm.scheduled, 0);
    expect(tasks.single.title, 'one');
  });
  testWidgets(
    'disable clears plan; per-account preference survives reopening',
    (tester) async {
      final repo = FakeReminders();
      final vm = TaskReminderViewModel(repo);
      addTearDown(vm.dispose);
      vm.update('ali', 'ali', plan([task('one')]));
      await settle(tester);
      await vm.setEnabled(true);
      await settle(tester);
      vm.update('saner', 'saner', plan([task('two')]));
      await settle(tester);
      expect(vm.enabled, false);
      expect(vm.scheduled, 0);
      vm.update('ali', 'ali', plan([task('one')]));
      await settle(tester);
      expect(vm.enabled, true);
      expect(vm.scheduled, 1);
      await vm.setEnabled(false);
      await settle(tester);
      expect(repo.writes['ali'], isEmpty);
    },
  );
  testWidgets(
    'task title/date edits, completion and deletion replace pending plan',
    (tester) async {
      final repo = FakeReminders()..preferences['ali'] = true;
      final vm = TaskReminderViewModel(repo);
      addTearDown(vm.dispose);
      vm.update('ali', 'ali', plan([task('one')]));
      await settle(tester);
      vm.update('ali', 'ali', [
        TaskReminder(
          'personal:one',
          'changed',
          now.add(const Duration(hours: 2)),
        ),
      ]);
      await settle(tester);
      expect(repo.writes['ali']!.single.title, 'changed');
      vm.update('ali', 'ali', []);
      await settle(tester);
      expect(vm.scheduled, 0);
      expect(repo.writes['ali'], isEmpty);
    },
  );
  testWidgets('unchanged plan avoids redundant native calls; resume rechecks', (
    tester,
  ) async {
    final repo = FakeReminders()..preferences['ali'] = true;
    final vm = TaskReminderViewModel(repo);
    addTearDown(vm.dispose);
    vm.update('ali', 'ali', plan([task('one')]));
    await settle(tester);
    final count = repo.replacements;
    vm.update('ali', 'ali', plan([task('one')]));
    await settle(tester);
    expect(repo.replacements, count);
    repo.permission = 'denied';
    await vm.refresh();
    await settle(tester);
    expect(vm.permission, 'denied');
    expect(vm.scheduled, 0);
  });
  testWidgets(
    'delayed old account activation cannot expose or schedule old state',
    (tester) async {
      final repo = FakeReminders()..delayed = Completer<ReminderState>();
      final vm = TaskReminderViewModel(repo);
      addTearDown(vm.dispose);
      final old = repo.delayed!;
      vm.update('ali|old-home', 'ali', plan([task('old')]));
      repo.delayed = null;
      vm.update('saner|new-home', 'saner', plan([task('new')]));
      await settle(tester);
      old.complete(const ReminderState(enabled: true, permission: 'allowed'));
      await settle(tester);
      expect(vm.enabled, false);
      expect(vm.scheduled, 0);
      expect(repo.writes.keys, ['saner|new-home']);
    },
  );
  testWidgets('home switch and logout clear prior requests before new source', (
    tester,
  ) async {
    final repo = FakeReminders()..preferences['ali'] = true;
    final vm = TaskReminderViewModel(repo);
    addTearDown(vm.dispose);
    vm.update('ali|old-home', 'ali', plan([], [task('old', assignee: 'ali')]));
    await settle(tester);
    vm.update('ali|-', 'ali', []);
    expect(vm.scheduled, 0);
    await settle(tester);
    expect(repo.writes.values.expand((e) => e), isEmpty);
    vm.update('guest|-', 'guest', []);
    await settle(tester);
    expect(vm.enabled, false);
  });
  testWidgets('native failure reports no success and refresh retries', (
    tester,
  ) async {
    final repo = FakeReminders()
      ..preferences['ali'] = true
      ..fail = true;
    final vm = TaskReminderViewModel(repo);
    addTearDown(vm.dispose);
    vm.update('ali', 'ali', plan([task('one')]));
    await settle(tester);
    expect(vm.error, isNotNull);
    expect(vm.scheduled, 0);
    repo.fail = false;
    await vm.refresh();
    await settle(tester);
    expect(vm.error, isNull);
    expect(vm.scheduled, 1);
    repo.fail = true;
    vm.update('ali', 'ali', plan([task('changed')]));
    await settle(tester);
    expect(vm.scheduled, 0);
    repo.fail = false;
    vm.update('ali', 'ali', plan([task('one')]));
    await settle(tester);
    expect(vm.error, isNull);
    expect(vm.scheduled, 1);
  });
  testWidgets('settings denial and controls fit 320 width with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeReminders()..permission = 'denied';
    final vm = TaskReminderViewModel(repo);
    addTearDown(vm.dispose);
    vm.update('ali', 'ali', []);
    await settle(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: TaskReminderSettings(model: vm),
        ),
      ),
    );
    expect(find.textContaining('iOS bildirim izni kapalı'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('iOS bildirim ayarlarını aç'),
      220,
    );
    await tester.pumpAndSettle();
    expect(find.text('iOS bildirim ayarlarını aç'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('permission prompt resume cannot cancel explicit enable', (
    tester,
  ) async {
    final repo = FakeReminders()..configureDelay = Completer<ReminderState>();
    final vm = TaskReminderViewModel(repo);
    addTearDown(vm.dispose);
    vm.update('ali', 'ali', plan([task('one')]));
    await settle(tester);
    final enabling = vm.setEnabled(true);
    await vm.refresh(); // lifecycle resumes after OS permission dialog
    expect(vm.busy, true);
    repo.configureDelay!.complete(
      const ReminderState(enabled: true, permission: 'allowed'),
    );
    await enabling;
    await settle(tester);
    expect(vm.scheduled, 1);
  });
  testWidgets(
    'late enable and replace callbacks cannot mark next account enabled',
    (tester) async {
      final repo = FakeReminders()..configureDelay = Completer<ReminderState>();
      final vm = TaskReminderViewModel(repo);
      addTearDown(vm.dispose);
      vm.update('ali', 'ali', plan([task('one')]));
      await settle(tester);
      final enabling = vm.setEnabled(true);
      vm.update('saner', 'saner', []);
      await settle(tester);
      repo.configureDelay!.complete(
        const ReminderState(enabled: true, permission: 'allowed'),
      );
      await enabling;
      await settle(tester);
      expect(vm.enabled, false);
      repo.configureDelay = null;
      await vm.setEnabled(true);
      await settle(tester);
      repo.replaceDelay = Completer<int>();
      vm.update('saner', 'saner', plan([task('two')]));
      await settle(tester);
      vm.update('guest', 'guest', []);
      await tester.pump();
      repo.replaceDelay!.complete(1);
      repo.replaceDelay = null;
      await settle(tester);
      expect(vm.enabled, false);
      expect(vm.scheduled, 0);
    },
  );
  testWidgets('workspace observes real model save, completion and logout', (
    tester,
  ) async {
    final auth = FakeAuth();
    final account = AccountViewModel(auth);
    final personal = PersonalWorkspace(
      account,
      (_) => PersonalModels(
        tasks: TaskViewModel(MemoryRepository<HomeTask>()),
        shopping: ShoppingViewModel(MemoryRepository<ShoppingItem>()),
      ),
    );
    final repo = FakeReminders()..preferences['guest'] = true;
    final vm = TaskReminderViewModel(repo);
    final workspace = TaskReminderWorkspace(account, personal, null, vm);
    addTearDown(() {
      workspace.dispose();
      personal.dispose();
      account.dispose();
      auth.events.close();
    });
    await settle(tester);
    await personal.models!.load();
    await personal.models!.tasks.saveTask(
      title: 'Deneme',
      timing: TaskTiming(DateTime.now().add(const Duration(days: 1)), null),
    );
    await settle(tester);
    expect(vm.scheduled, 1);
    await personal.models!.tasks.toggle(
      personal.models!.tasks.records.single.id,
    );
    await settle(tester);
    expect(vm.scheduled, 0);
    auth.emit(
      const Account(id: 'ali', email: 'ali@example.com', verified: true),
    );
    await settle(tester);
    expect(vm.enabled, false);
    expect(vm.scheduled, 0);
    auth.emit(null);
    await settle(tester);
    expect(vm.enabled, true);
  });
  testWidgets('existing task bell opens setting and user toggles permission', (
    tester,
  ) async {
    final tasks = TaskViewModel(MemoryRepository<HomeTask>());
    final shopping = ShoppingViewModel(MemoryRepository<ShoppingItem>());
    final repo = FakeReminders();
    final vm = TaskReminderViewModel(repo);
    addTearDown(tasks.dispose);
    addTearDown(shopping.dispose);
    addTearDown(vm.dispose);
    await tasks.load();
    await shopping.load();
    vm.update('ali', 'ali', []);
    await settle(tester);
    await tester.pumpWidget(
      EvOrtakApp(tasks: tasks, shopping: shopping, reminders: vm),
    );
    await tester.tap(find.byTooltip('Hatırlatma ayarları'));
    await tester.pumpAndSettle();
    expect(find.text('Görev hatırlatmaları'), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(repo.requests, 1);
    expect(vm.enabled, true);
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();
    expect(find.byType(TaskReminderSettings), findsNothing);
  });
  testWidgets(
    'native repository maps scope, preference, epoch milliseconds and errors',
    (tester) async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NativeReminderRepository.channel, (
            call,
          ) async {
            calls.add(call);
            if (call.method == 'replace') return 1;
            if (call.method == 'settings') {
              throw PlatformException(code: 'failed');
            }
            return {'enabled': true, 'permission': 'allowed'};
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(NativeReminderRepository.channel, null),
      );
      final repo = NativeReminderRepository();
      expect((await repo.activate('scope', 'ali')).enabled, true);
      await repo.configure('scope', true);
      expect(await repo.replace('scope', plan([task('one')])), 1);
      expect(calls.first.arguments, {'scope': 'scope', 'preference': 'ali'});
      expect((calls.last.arguments as Map)['plan'], [
        plan([task('one')]).single.toMap(),
      ]);
      await expectLater(repo.openSettings(), throwsA(isA<PlatformException>()));
    },
  );
}
