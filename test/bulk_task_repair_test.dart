import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/app/swift_style.dart';
import 'package:evortak_mobile/app/shared_task_workspace.dart';
import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/domain/departed_task_repair.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_bulk_repair_editor.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_page.dart';

import 'support/memory_repository.dart';
import 'support/fake_auth.dart';
import 'support/fake_household.dart';
import 'shared_task_test.dart' show LiveTasks;

HomeTask task(
  String id, {
  String? assignee = 'saner',
  List<String>? order,
  int? index,
  bool done = false,
  bool personal = false,
}) => HomeTask(
  id: id,
  title: 'Görev $id',
  personal: personal,
  assignedTo: assignee,
  claimedBy: done ? null : 'ali',
  timing: order == null
      ? null
      : TaskTiming(DateTime(2026, 12, 23, 9), TaskRepeat.daily),
  rotationMemberIds: order,
  rotationIndex: index,
  done: done,
  completedBy: done ? 'ali' : null,
  completedByName: done ? 'Ali' : null,
  completedAt: done ? DateTime(2026, 12, 22) : null,
);
const active = {'ali', 'mert'};
TaskViewModel vmFor(
  MemoryRepository<HomeTask> repo, {
  Map<String, String> Function()? members,
}) => TaskViewModel(
  repo,
  actorId: 'ali',
  memberNames: members ?? () => {'ali': 'Ali', 'mert': 'Mert'},
);
Future<void> openEditor(
  WidgetTester tester,
  TaskViewModel vm, {
  Listenable? scope,
  bool Function()? current,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showRecordEditor<bool>(
            context,
            TaskBulkRepairEditor(
              model: vm,
              scope: scope,
              isCurrent: current ?? () => true,
            ),
          ),
          child: const Text('Aç'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Aç'));
  await tester.pumpAndSettle();
}

void main() {
  // P-EV-27.3: no production tasks/members are altered by these fixtures.
  test('AC-EV-27.1/2 plan changes only affected open shared tasks and preserves active turns/history', () {
    final plain = task('plain');
    final future = task(
      'future',
      assignee: 'ali',
      order: ['ali', 'saner', 'mert'],
      index: 0,
    );
    final current = task('current', order: ['ali', 'saner', 'mert'], index: 1);
    final small = task('small', order: ['saner', 'mert'], index: 0);
    final healthy = task('healthy', assignee: 'mert');
    final past = task('past', done: true);
    final private = task('private', personal: true);
    final plan = DepartedTaskRepair.prepare(
      [plain, future, current, small, healthy, past, private],
      active,
      'ali',
    );
    final after = {
      for (final change in plan.changes) change.before.id: change.after,
    };
    expect(after.keys.toSet(), {'plain', 'future', 'current', 'small'});
    expect(after['plain']!.assignedTo, 'ali');
    expect(after['current']!.assignedTo, 'mert');
    expect(after['future']!.assignedTo, 'ali');
    expect(after['future']!.rotationIndex, 0);
    expect(after['current']!.rotationIndex, 1);
    expect(after['current']!.rotationMemberIds, ['ali', 'mert']);
    expect(after['small']!.rotationMemberIds, null);
    expect(after['small']!.assignedTo, 'ali');
    expect(after['small']!.timing!.repetition, TaskRepeat.daily);
    expect(after['small']!.claimedBy, 'ali');
    expect(plain.assignedTo, 'saner');
    expect(after.values.every((t) => !t.done), true);
  });
  test('AC-EV-27.2 all missing users removed, wrap follows old order, small active assignee is retained', () {
    final wrap = task(
      'wrap',
      assignee: 'gone2',
      order: ['ali', 'saner', 'mert', 'gone2'],
      index: 3,
    );
    final one = task(
      'one',
      assignee: 'mert',
      order: ['saner', 'mert'],
      index: 1,
    );
    final zero = task('zero', order: ['saner', 'gone2'], index: 0);
    final plan = DepartedTaskRepair.prepare([wrap, one, zero], active, 'ali');
    final next = plan.changes.map((c) => c.after).toList();
    expect(next[0].assignedTo, 'ali');
    expect(next[0].rotationIndex, 0);
    expect(next[0].rotationMemberIds, ['ali', 'mert']);
    expect(next[1].assignedTo, 'mert');
    expect(next[1].rotationMemberIds, null);
    expect(next[2].assignedTo, 'ali');
  });
  test(
    'AC-EV-27.2/3 invalid replacement and oversized batch fail before any save',
    () async {
      final repo = MemoryRepository<HomeTask>([
        for (var i = 0; i < 101; i++) task('$i'),
      ]);
      final vm = vmFor(repo);
      await vm.load();
      expect(() => vm.previewDepartedTasks('saner'), throwsFormatException);
      expect(() => vm.previewDepartedTasks('ali'), throwsFormatException);
      expect(repo.writes, 0);
      expect(
        DepartedTaskRepair.prepare(
          repo.items.take(100).toList(),
          active,
          'ali',
        ).changes.length,
        100,
      );
      vm.dispose();
    },
  );
  test('AC-EV-27.3 preview never writes, apply saves all once and failure keeps every original', () async {
    for (final fails in [false, true]) {
      final old = [
        task('first'),
        task('second'),
        task('past', done: true),
        task('healthy', assignee: 'ali'),
      ];
      final repo = MemoryRepository<HomeTask>(old)..failWrite = fails;
      final vm = vmFor(repo);
      await vm.load();
      final preview = vm.previewDepartedTasks('mert');
      expect(repo.writes, 0);
      expect(await vm.applyDepartedTaskRepair(preview), !fails);
      if (fails) {
        expect(repo.items[0].assignedTo, 'saner');
        expect(vm.records[1].assignedTo, 'saner');
      } else {
        expect(repo.writes, 1);
        expect(vm.records[0].assignedTo, 'mert');
        expect(vm.records[1].assignedTo, 'mert');
      }
      expect(identical(vm.records[2], old[2]), true);
      expect(identical(vm.records[3], old[3]), true);
      vm.dispose();
    }
  });
  test(
    'AC-EV-27.4 changed/added/removed affected tasks invalidate old preview',
    () async {
      for (final change in ['edit', 'add', 'remove']) {
        final repo = MemoryRepository<HomeTask>([task('old')]);
        final vm = vmFor(repo);
        await vm.load();
        final preview = vm.previewDepartedTasks('ali');
        repo.items = change == 'edit'
            ? [task('old').edit(title: 'Yeni ad', timing: null)]
            : change == 'add'
            ? [task('old'), task('new')]
            : [];
        await vm.load();
        expect(vm.repairPreviewCurrent(preview), false);
        expect(await vm.applyDepartedTaskRepair(preview), false);
        expect(repo.writes, 0);
        vm.dispose();
      }
    },
  );
  test(
    'AC-EV-27.4 membership/target/scope/dispose invalidates pending preview',
    () async {
      var members = {'ali': 'Ali', 'mert': 'Mert'};
      final repo = MemoryRepository<HomeTask>([task('old')]);
      final vm = vmFor(repo, members: () => members);
      await vm.load();
      final preview = vm.previewDepartedTasks('mert');
      members = {'ali': 'Ali'};
      expect(vm.repairPreviewCurrent(preview), false);
      expect(await vm.applyDepartedTaskRepair(preview), false);
      final another = vmFor(MemoryRepository<HomeTask>([task('old')]));
      await another.load();
      expect(await another.applyDepartedTaskRepair(preview), false);
      vm.dispose();
      expect(await vm.applyDepartedTaskRepair(preview), false);
      expect(repo.writes, 0);
      another.dispose();
    },
  );
  test('AC-EV-27.1/3 child previous link and completed parent stay intact; no affected task is not success', () async {
    final parent = HomeTask(
      id: 'parent',
      title: 'Geçmiş',
      personal: false,
      done: true,
      completedBy: 'ali',
      nextTaskId: 'child',
      timing: TaskTiming(DateTime(2026, 12, 21), TaskRepeat.daily),
    );
    final child = HomeTask(
      id: 'child',
      title: 'Tekrar',
      personal: false,
      assignedTo: 'saner',
      previousTaskId: 'parent',
    );
    final repo = MemoryRepository<HomeTask>([parent, child]);
    final vm = vmFor(repo);
    await vm.load();
    expect(
      await vm.applyDepartedTaskRepair(vm.previewDepartedTasks('mert')),
      true,
    );
    expect(identical(vm.records.first, parent), true);
    expect(vm.records.last.previousTaskId, 'parent');
    final empty = vm.previewDepartedTasks('mert');
    expect(empty.plan.changes, isEmpty);
    expect(await vm.applyDepartedTaskRepair(empty), false);
    expect(repo.writes, 1);
    vm.dispose();
  });
  test('AC-EV-27.3 pending bulk cannot be submitted twice and rejection restores all records', () async {
    final repo = LiveTasks()
      ..items = [task('one'), task('two')]
      ..hold = Completer<void>();
    final vm = TaskViewModel(
      repo,
      actorId: 'ali',
      memberNames: () => {'ali': 'Ali', 'mert': 'Mert'},
    );
    await vm.load();
    final preview = vm.previewDepartedTasks('mert');
    final pending = vm.applyDepartedTaskRepair(preview);
    expect(vm.pendingWrites, true);
    expect(await vm.applyDepartedTaskRepair(preview), false);
    expect(repo.writes, 1);
    repo.hold!.completeError(StateError('rejected'));
    expect(await pending, false);
    expect(vm.records.every((t) => t.assignedTo == 'saner'), true);
    expect(repo.items.every((t) => t.assignedTo == 'saner'), true);
    vm.dispose();
  });
  testWidgets(
    'AC-EV-27.4 open assignee picker hides member names when scope changes',
    (tester) async {
      final repo = MemoryRepository<HomeTask>([task('one')]);
      final vm = vmFor(repo);
      await vm.load();
      final scope = ValueNotifier(0);
      var current = true;
      await openEditor(tester, vm, scope: scope, current: () => current);
      await tester.tap(find.text('Yeni sorumlu: Ali'));
      await tester.pumpAndSettle();
      expect(find.text('Mert'), findsOneWidget);
      current = false;
      scope.value++;
      await tester.pumpAndSettle();
      expect(find.text('Mert'), findsNothing);
      expect(find.text('Hesap veya ev değişti.'), findsOneWidget);
      expect(repo.writes, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      scope.dispose();
      vm.dispose();
    },
  );
  testWidgets(
    'AC-EV-27.4 stale task preview disables apply until explicitly refreshed',
    (tester) async {
      final repo = MemoryRepository<HomeTask>([task('one')]);
      final vm = vmFor(repo);
      await vm.load();
      await openEditor(tester, vm);
      repo.items = [task('one').edit(title: 'Değişti', timing: null)];
      await vm.load();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Uygula'))
            .onPressed,
        null,
      );
      await tester.tap(find.text('Önizlemeyi yenile'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Uygula'))
            .onPressed,
        isNotNull,
      );
      expect(repo.writes, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
  testWidgets(
    'AC-EV-27.3/5 preview cancel writes nothing; selected target apply saves once',
    (tester) async {
      final repo = MemoryRepository<HomeTask>([task('one'), task('two')]);
      final vm = vmFor(repo);
      await vm.load();
      await openEditor(tester, vm);
      expect(find.text('2 açık görev etkilenecek.'), findsOneWidget);
      expect(repo.writes, 0);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(repo.writes, 0);
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni sorumlu: Ali'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mert'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Uygula'));
      await tester.pumpAndSettle();
      expect(repo.writes, 1);
      expect(repo.items.every((t) => t.assignedTo == 'mert'), true);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
  testWidgets(
    'AC-EV-27.4/5 changed scope hides old preview and disables apply; narrow 2x preview fits',
    (tester) async {
      tester.view.physicalSize = const Size(320, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryRepository<HomeTask>([task('secret')]);
      final vm = vmFor(repo);
      await vm.load();
      final scope = ValueNotifier(0);
      var current = true;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showRecordEditor<bool>(
                context,
                TaskBulkRepairEditor(
                  model: vm,
                  scope: scope,
                  isCurrent: () => current,
                ),
              ),
              child: const Text('Aç'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), null);
      current = false;
      vm.dispose();
      scope.value++;
      await tester.pumpAndSettle();
      expect(find.text('Görev secret'), findsNothing);
      expect(find.textContaining('Hesap veya ev değişti'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Uygula'))
            .onPressed,
        null,
      );
      expect(repo.writes, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      scope.dispose();
    },
  );
  testWidgets(
    'AC-EV-27.5 only Evimiz with affected tasks offers the bulk action',
    (tester) async {
      final auth = FakeAuth()
        ..current = const Account(
          id: 'ali',
          email: 'ali@example.com',
          verified: true,
        );
      final account = AccountViewModel(auth);
      final homeRepo = FakeHousehold()
        ..value = Household(
          id: 'home',
          name: 'Deneme',
          ownerId: 'ali',
          memberIds: ['ali', 'mert'],
        );
      final homes = HouseholdWorkspace(
        account,
        (uid) => HouseholdModels(
          HouseholdViewModel(
            userId: uid,
            repository: homeRepo,
            verified: () => true,
          ),
          InvitationViewModel(
            repository: FakeInvitations(),
            verified: () => true,
          ),
        ),
      );
      final repo = MemoryRepository<HomeTask>([task('one')]);
      final shared = SharedTaskWorkspace(account, homes, (_, _) => vmFor(repo));
      final personal = TaskViewModel(MemoryRepository<HomeTask>());
      await personal.load();
      await tester.pumpWidget(
        MaterialApp(
          home: TaskPage(model: personal, shared: shared),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Ayrılan üyelerin görevlerini toplu düzenle'),
        findsNothing,
      );
      await tester.tap(find.text('Evimiz'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Ayrılan üyelerin görevlerini toplu düzenle'),
        200,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ayrılan üyelerin görevlerini toplu düzenle'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskBulkRepairEditor), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(repo.writes, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      shared.dispose();
      homes.dispose();
      account.dispose();
      personal.dispose();
      await auth.close();
    },
  );
}
