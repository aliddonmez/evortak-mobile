import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/data/firestore_task_repository.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/domain/shared_task_rules.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_repository.dart';

TaskViewModel recurring({TaskRepeat repeat = TaskRepeat.daily}) {
  var id = 0;
  return TaskViewModel(
    MemoryRepository<HomeTask>([
      HomeTask(
        id: 'parent',
        title: 'Çöp',
        personal: false,
        assignedTo: 'A',
        timing: TaskTiming(DateTime(2026, 12, 1, 9), repeat),
      ),
    ]),
    actorId: 'B',
    actorName: () => 'Ali',
    memberNames: () => {'A': 'A', 'B': 'Ali'},
    now: () => DateTime(2026, 12, 22, 12),
    makeId: () => 'next-${++id}',
  );
}

void main() {
  // P-EV-21.4: reciprocal links, real actor, and exactly one successor.
  test('AC-EV-21.1/2 delayed shared daily completion creates one future child and preserves assignment', () async {
    final vm = recurring();
    await vm.load();
    expect(await vm.toggle('parent'), true);
    expect(vm.records.length, 2);
    final parent = vm.completed.single, child = vm.pending.single;
    expect(parent.completedBy, 'B');
    expect(parent.assignedTo, 'A');
    expect(parent.nextTaskId, child.id);
    expect(child.previousTaskId, parent.id);
    expect(child.assignedTo, 'A');
    expect(child.timing!.dueDate, DateTime(2026, 12, 23, 9));
    expect(child.timing!.repetition, TaskRepeat.daily);
    vm.dispose();
  });
  test('AC-EV-21.1 weekly skips missed periods and keeps one child', () async {
    final vm = recurring(repeat: TaskRepeat.weekly);
    await vm.load();
    expect(await vm.toggle('parent'), true);
    expect(vm.pending.single.timing!.dueDate, DateTime(2026, 12, 29, 9));
    vm.dispose();
  });
  test(
    'AC-EV-21.3 undo keeps explicit child edits and removes only open child',
    () async {
      final vm = recurring();
      await vm.load();
      await vm.toggle('parent');
      final child = vm.pending.single;
      expect(
        await vm.saveTask(
          id: child.id,
          title: 'Yeni çöp',
          timing: null,
          expected: child,
        ),
        true,
      );
      expect(await vm.toggle('parent'), true);
      expect(vm.records.length, 1);
      expect(vm.pending.single.title, 'Yeni çöp');
      expect(vm.pending.single.timing, null);
      expect(vm.pending.single.assignedTo, 'A');
      vm.dispose();
    },
  );
  test(
    'AC-EV-21.3 completed child blocks undo until newest completion is undone',
    () async {
      final vm = recurring();
      await vm.load();
      await vm.toggle('parent');
      final child = vm.pending.single;
      await vm.toggle(child.id);
      expect(await vm.toggle('parent'), false);
      expect(vm.records.length, 3);
      expect(await vm.toggle(child.id), true);
      expect(await vm.toggle('parent'), true);
      expect(vm.records.single.id, 'parent');
      vm.dispose();
    },
  );
  for (final deleteParent in [true, false]) {
    test(
      'AC-EV-21.3 delete ${deleteParent ? 'parent' : 'child'} detaches survivor without chain deletion',
      () async {
        final vm = recurring();
        await vm.load();
        await vm.toggle('parent');
        final child = vm.pending.single;
        expect(await vm.delete(deleteParent ? 'parent' : child.id), true);
        final survivor = vm.records.single;
        expect(survivor.previousTaskId, null);
        expect(survivor.nextTaskId, null);
        expect(
          survivor.timing!.repetition,
          deleteParent ? TaskRepeat.daily : null,
        );
        SharedTaskRules.validate(vm.records);
        vm.dispose();
      },
    );
  }
  test('AC-EV-21.5 codec retains old records, roundtrips links and rejects repetition without date', () {
    final codec = SharedTaskCodec();
    final old = <String, dynamic>{
      'id': 'old',
      'title': 'Eski',
      'dueAt': null,
      'done': false,
      'completedAt': null,
      'completedBy': null,
      'completedByName': null,
      '_revision': 1,
    };
    expect(codec.acceptsKeys(old.keys), true);
    expect(codec.decode(old, pending: false).timing, null);
    final sample = HomeTask(
      id: 'next',
      title: 'İş',
      personal: false,
      previousTaskId: 'parent',
      timing: TaskTiming(DateTime.utc(2026, 12, 25, 9), TaskRepeat.weekly),
    );
    final decoded = codec.decode(codec.encode(sample), pending: false);
    expect(decoded.previousTaskId, 'parent');
    expect(decoded.timing!.repetition, TaskRepeat.weekly);
    expect(
      codec.encode(decoded)['dueAt'],
      Timestamp.fromDate(sample.timing!.dueDate),
    );
    expect(
      () => codec.decode({...old, 'repetition': 'daily'}, pending: false),
      throwsFormatException,
    );
  });
  test(
    'AC-EV-21.3 claim and postpone preserve links and create no successor',
    () async {
      final vm = recurring();
      await vm.load();
      expect(await vm.claim('parent'), true);
      expect(vm.records.length, 1);
      final old = vm.records.single;
      expect(
        await vm.saveTask(
          id: 'parent',
          title: old.title,
          timing: TaskTiming(DateTime(2026, 12, 30, 9), TaskRepeat.daily),
          expected: old,
        ),
        true,
      );
      expect(vm.records.length, 1);
      expect(vm.records.single.claimedBy, 'B');
      expect(vm.records.single.assignedTo, 'A');
      vm.dispose();
    },
  );
  testWidgets(
    'AC-EV-21.6 shared repetition picker cancellation preserves selected daily repeat',
    (tester) async {
      final vm = recurring();
      await vm.load();
      await tester.pumpWidget(
        MaterialApp(
          home: TaskEditor(model: vm, task: vm.records.single),
        ),
      );
      expect(find.text('Her gün'), findsOneWidget);
      await tester.tap(find.text('Tekrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç').last);
      await tester.pumpAndSettle();
      expect(find.text('Her gün'), findsOneWidget);
      expect(find.byType(CupertinoActionSheet), findsNothing);
      expect(vm.records.length, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
}
