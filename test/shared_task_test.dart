import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/app/shared_task_workspace.dart';
import 'package:evortak_mobile/core/data/record_repository.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/data/firestore_task_repository.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/domain/shared_task_rules.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_editor.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_household.dart';
import 'support/memory_repository.dart';

class LiveTasks implements LiveRecordRepository<HomeTask> {
  List<HomeTask> items = [];
  final events = StreamController<RecordFeed<HomeTask>>.broadcast(sync: true);
  Completer<void>? hold;
  bool closed = false;
  int writes = 0;
  @override
  Stream<RecordFeed<HomeTask>> watch() => events.stream;
  @override
  Future<List<HomeTask>> load() async {
    events.add(RecordFeed(items));
    return items;
  }

  @override
  Future<void> save(List<HomeTask> records) async {
    writes++;
    final old = items;
    items = List.of(records);
    events.add(RecordFeed(items, pending: true, fromCache: true));
    try {
      await hold?.future;
      events.add(RecordFeed(items));
    } catch (_) {
      items = old;
      events.add(RecordFeed(items));
      rethrow;
    }
  }

  @override
  void close() {
    closed = true;
  }
}

void main() {
  test('AC-EV-18.1/2 shared task CRUD completion undo keeps actor and personal source separate', () async {
    final repo = MemoryRepository<HomeTask>();
    final vm = TaskViewModel(
      repo,
      actorId: 'B',
      actorName: () => 'İkinci üye',
      makeId: () => 'task',
      now: () => DateTime(2026, 12, 21),
    );
    await vm.load();
    expect(await vm.saveTask(title: ' Ortak görev ', timing: null), true);
    expect(vm.records.single.personal, false);
    expect(
      await vm.saveTask(id: 'task', title: 'Düzenlendi', timing: null),
      true,
    );
    expect(await vm.toggle('task'), true);
    expect(vm.completed.single.completedBy, 'B');
    expect(vm.completed.single.completedByName, 'İkinci üye');
    expect(
      await vm.saveTask(id: 'task', title: 'Yasak değişim', timing: null),
      false,
    );
    expect(await vm.toggle('task'), true);
    expect(vm.pending.single.completedBy, isNull);
    expect(vm.pending.single.completedAt, isNull);
    expect(await vm.delete('task'), true);
    expect(vm.records, isEmpty);
    vm.dispose();
  });
  test('AC-EV-21.5 shared and personal repeats both remain isolated', () async {
    final shared = TaskViewModel(MemoryRepository<HomeTask>(), actorId: 'A');
    final personal = TaskViewModel(
      MemoryRepository<HomeTask>(),
      makeId: () => 'private',
    );
    await shared.load();
    await personal.load();
    final timing = TaskTiming(DateTime(2026, 12, 22), TaskRepeat.daily);
    expect(await shared.saveTask(title: 'Repeat', timing: timing), true);
    expect(shared.records.single.personal, false);
    expect(await personal.saveTask(title: 'Repeat', timing: timing), true);
    expect(personal.records.single.personal, true);
    shared.dispose();
    personal.dispose();
  });
  test('AC-EV-18.1 invalid shared advanced fields, reserved and duplicate IDs rejected', () {
    final task = HomeTask(id: 'a', title: 'Ortak', personal: false);
    for (final records in [
      [task, task],
      [HomeTask(id: '_state', title: 'x', personal: false)],
      [HomeTask(id: 'x', title: 'x')],
      [
        HomeTask(
          id: 'x',
          title: 'x',
          personal: false,
          assignedTo: 'invalid/id',
        ),
      ],
      [HomeTask(id: 'x', title: 'x', personal: false, done: true)],
      [HomeTask(id: 'x', title: 'x', personal: false, completedBy: 'A')],
    ]) {
      expect(() => SharedTaskRules.validate(records), throwsFormatException);
    }
  });
  test('AC-EV-18.2 wire server completion and pending unknown timestamp are distinct', () {
    final codec = SharedTaskCodec();
    final task = HomeTask(
      id: 'x',
      title: 'Ortak',
      personal: false,
      done: true,
      completedBy: 'A',
      completedAt: DateTime(2026),
    );
    final data = codec.encode(task);
    expect(
      codec.write(
        task,
        HomeTask(id: 'x', title: 'Ortak', personal: false),
      )['completedAt'],
      isA<FieldValue>(),
    );
    expect(codec.decode(data, pending: false).completedAt, task.completedAt);
    data['completedAt'] = null;
    expect(codec.decode(data, pending: true).completedAt, isNull);
    expect(() => codec.decode(data, pending: false), throwsFormatException);
    data['dueAt'] = 'wrong date';
    expect(() => codec.decode(data, pending: true), throwsFormatException);
  });
  test('AC-EV-18.3/4 queued task locks second write; rejected operation restores last record', () async {
    final repo = LiveTasks()..hold = Completer<void>();
    final vm = TaskViewModel(repo, actorId: 'A', makeId: () => 'x');
    await vm.load();
    final pending = vm.saveTask(title: 'Queued', timing: null);
    await flushAuth();
    expect(vm.pendingWrites, true);
    expect(await vm.saveTask(title: 'Duplicate', timing: null), false);
    repo.hold!.completeError(StateError('revision conflict'));
    expect(await pending, false);
    expect(vm.records, isEmpty);
    expect(repo.writes, 1);
    expect(vm.error, contains('kabul edilmedi'));
    vm.dispose();
    await repo.events.close();
  });
  test(
    'AC-EV-18.4 task home switch discards old model and late write',
    () async {
      final auth = FakeAuth()
        ..current = const Account(
          id: 'A',
          email: 'a@example.com',
          verified: true,
        );
      final account = AccountViewModel(auth);
      final homeRepo = FakeHousehold()..value = sampleHouse();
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
      final repos = <LiveTasks>[];
      final shared = SharedTaskWorkspace(account, homes, (uid, home) {
        final repo = LiveTasks();
        repos.add(repo);
        return TaskViewModel(repo, actorId: uid);
      });
      await flushAuth();
      final old = shared.model!;
      repos.first.hold = Completer<void>();
      final pending = old.saveTask(title: 'Old scope', timing: null);
      await flushAuth();
      homeRepo.events.add(null);
      expect(shared.model, isNull);
      expect(repos.first.closed, true);
      repos.first.hold!.complete();
      expect(await pending, false);
      expect(await old.delete('x'), false);
      shared.dispose();
      homes.dispose();
      account.dispose();
      await auth.close();
      await homeRepo.events.close();
      for (final repo in repos) {
        await repo.events.close();
      }
    },
  );
  testWidgets('AC-EV-21.6 shared editor labels scope and exposes repetition', (
    tester,
  ) async {
    final vm = TaskViewModel(MemoryRepository<HomeTask>(), actorId: 'A');
    await vm.load();
    await tester.pumpWidget(MaterialApp(home: TaskEditor(model: vm)));
    expect(find.text('Evimiz'), findsOneWidget);
    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pumpAndSettle();
    expect(find.text('Ne zaman?'), findsOneWidget);
    expect(find.text('Tekrar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    vm.dispose();
  });
  testWidgets('AC-EV-18.6 guest shared task gate never shows private records', (
    tester,
  ) async {
    final vm = TaskViewModel(
      MemoryRepository<HomeTask>([
        HomeTask(id: 'private', title: 'Kişisel görev'),
      ]),
    );
    await vm.load();
    await tester.pumpWidget(MaterialApp(home: TaskPage(model: vm)));
    await tester.tap(find.text('Evimiz'));
    await tester.pumpAndSettle();
    expect(find.text('Kişisel görev'), findsNothing);
    expect(find.text('Yeni görev'), findsNothing);
    await tester.ensureVisible(find.text('Kişisel alanıma dön'));
    await tester.tap(find.text('Kişisel alanıma dön'));
    await tester.pumpAndSettle();
    expect(find.text('Kişisel görev'), findsOneWidget);
    vm.dispose();
  });
  testWidgets(
    'AC-EV-18.6 shared task screen completes and undoes with truthful actor',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final auth = FakeAuth()
        ..current = const Account(
          id: 'A',
          email: 'a@example.com',
          verified: true,
        );
      final account = AccountViewModel(auth);
      final homeRepo = FakeHousehold()..value = sampleHouse();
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
      final live = LiveTasks()
        ..items = [
          HomeTask(id: 'shared', title: 'Ortak görev', personal: false),
        ];
      final shared = SharedTaskWorkspace(
        account,
        homes,
        (_, _) => TaskViewModel(live, actorId: 'A', actorName: () => 'Ali'),
      );
      final personal = TaskViewModel(
        MemoryRepository<HomeTask>([
          HomeTask(id: 'private', title: 'Kişisel iş'),
        ]),
      );
      await personal.load();
      await tester.pumpWidget(
        MaterialApp(
          home: TaskPage(model: personal, shared: shared),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Evimiz'));
      await tester.pumpAndSettle();
      expect(find.text('Kişisel iş'), findsNothing);
      expect(find.text('Ortak görev'), findsOneWidget);
      await tester.tap(find.text('Ortak görev'));
      await tester.pumpAndSettle();
      expect(find.text('Yapan: Ali'), findsOneWidget);
      await tester.tap(find.text('Ortak görev'));
      await tester.pumpAndSettle();
      expect(shared.model!.pending.single.completedBy, isNull);
      expect(personal.records.single.title, 'Kişisel iş');
      await tester.pumpWidget(const SizedBox());
      shared.dispose();
      homes.dispose();
      account.dispose();
      personal.dispose();
      await live.events.close();
      await homeRepo.events.close();
      await auth.close();
    },
  );
  test('AC-EV-18.2 placeholder member name is not recorded as a real profile alias', () async {
    const member = HouseholdMember('A', 'Ev üyesi 1', hasProfileName: false);
    final vm = TaskViewModel(
      MemoryRepository<HomeTask>(),
      actorId: 'A',
      actorName: () => member.recordedName,
      makeId: () => 'x',
    );
    await vm.load();
    await vm.saveTask(title: 'Adsız üye işi', timing: null);
    await vm.toggle('x');
    expect(vm.completed.single.completedBy, 'A');
    expect(vm.completed.single.completedByName, isNull);
    vm.dispose();
  });
}
