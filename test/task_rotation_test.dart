import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/data/firestore_task_repository.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/domain/task_rules.dart';
import 'package:evortak_mobile/features/tasks/domain/shared_task_rules.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_rotation_picker.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_editor.dart';

import 'support/memory_repository.dart';

TaskViewModel rotationVm({
  Map<String, String> Function()? members,
  bool personal = false,
}) {
  var id = 0;
  return TaskViewModel(
    MemoryRepository<HomeTask>(),
    actorId: personal ? null : 'B',
    memberNames: members ?? () => {'A': 'Ali', 'B': 'Ayşe', 'C': 'Can'},
    now: () => DateTime(2026, 12, 22, 12),
    makeId: () => 't-${++id}',
  );
}

Future<bool> createRotation(
  TaskViewModel vm, {
  List<String>? order = const ['A', 'B'],
  int? index = 0,
  String? assignee = 'A',
  TaskTiming? timing,
}) => vm.saveTask(
  title: 'Çöp',
  timing: timing ?? TaskTiming(DateTime(2026, 12, 21, 9), TaskRepeat.daily),
  assignedTo: assignee,
  rotationMemberIds: order,
  rotationIndex: index,
);

void main() {
  // P-EV-23.4: planned order is independent of the person who completes a task.
  test('AC-EV-23.1 other member completes planned A and successor is B, then wraps to A', () async {
    final vm = rotationVm();
    await vm.load();
    expect(await createRotation(vm), true);
    final parent = vm.records.single;
    expect(await vm.toggle(parent.id), true);
    expect(vm.completed.single.assignedTo, 'A');
    expect(vm.completed.single.completedBy, 'B');
    final child = vm.pending.single;
    expect(child.assignedTo, 'B');
    expect(child.rotationIndex, 1);
    expect(await vm.toggle(child.id), true);
    expect(vm.pending.single.assignedTo, 'A');
    expect(vm.pending.single.rotationIndex, 0);
    expect(vm.records.length, 3);
    vm.dispose();
  });
  test('AC-EV-23.1 invalid one/duplicate/foreign/over-limit/index/assignee/no-repeat/personal rejected', () async {
    final vm = rotationVm();
    await vm.load();
    for (final order in [
      ['A'],
      ['A', 'A'],
      ['A', 'outsider'],
      List.filled(51, 'A'),
    ]) {
      expect(await createRotation(vm, order: order), false);
    }
    expect(await createRotation(vm, index: 2), false);
    expect(await createRotation(vm, assignee: 'C'), false);
    expect(
      await createRotation(
        vm,
        timing: TaskTiming(DateTime(2026, 12, 22), null),
      ),
      false,
    );
    expect(
      await vm.saveTask(
        title: 'İş',
        timing: null,
        assignedTo: 'A',
        rotationMemberIds: ['A', 'B'],
        rotationIndex: 0,
      ),
      false,
    );
    final personal = rotationVm(personal: true);
    await personal.load();
    expect(await createRotation(personal), false);
    expect(vm.records, isEmpty);
    personal.dispose();
    vm.dispose();
  });
  test('AC-EV-23.3 undo original turn preserves explicit title/time, removes child', () async {
    final vm = rotationVm();
    await vm.load();
    await createRotation(vm);
    final parent = vm.records.single;
    await vm.toggle(parent.id);
    final child = vm.pending.single;
    final timing = TaskTiming(DateTime(2026, 12, 30, 10), TaskRepeat.weekly);
    expect(
      await vm.saveTask(
        id: child.id,
        title: 'Yeni çöp',
        timing: timing,
        expected: child,
      ),
      true,
    );
    expect(await vm.toggle(parent.id), true);
    final restored = vm.records.single;
    expect(restored.assignedTo, 'A');
    expect(restored.rotationIndex, 0);
    expect(restored.title, 'Yeni çöp');
    expect(restored.timing!.dueDate, timing.dueDate);
    expect(restored.timing!.repetition, TaskRepeat.weekly);
    vm.dispose();
  });
  test(
    'AC-EV-23.3 turning repeat off in child then undo clears obsolete rotation',
    () async {
      final vm = rotationVm();
      await vm.load();
      await createRotation(vm);
      final parent = vm.records.single;
      await vm.toggle(parent.id);
      final child = vm.pending.single;
      expect(
        await vm.saveTask(
          id: child.id,
          title: child.title,
          timing: null,
          rotationMemberIds: null,
          rotationIndex: null,
          updateRotation: true,
        ),
        true,
      );
      expect(await vm.toggle(parent.id), true);
      expect(vm.records.single.rotationMemberIds, null);
      expect(vm.records.single.timing, null);
      vm.dispose();
    },
  );
  test('AC-EV-23.3 delete child clears predecessor repeat/rotation; delete parent preserves child rotation', () async {
    for (final parentDeleted in [true, false]) {
      final vm = rotationVm();
      await vm.load();
      await createRotation(vm);
      final parent = vm.records.single;
      await vm.toggle(parent.id);
      final child = vm.pending.single;
      expect(await vm.delete(parentDeleted ? parent.id : child.id), true);
      final survivor = vm.records.single;
      expect(survivor.rotationMemberIds, parentDeleted ? ['A', 'B'] : null);
      expect(survivor.rotationIndex, parentDeleted ? 1 : null);
      SharedTaskRules.validate(vm.records);
      vm.dispose();
    }
  });
  test('AC-EV-23.4 claim and postpone retain turn; changed order invalidates old editor', () async {
    final vm = rotationVm();
    await vm.load();
    await createRotation(vm);
    final original = vm.records.single;
    expect(await vm.claim(original.id), true);
    expect(vm.records.single.rotationIndex, 0);
    final task = vm.records.single;
    expect(
      await vm.saveTask(
        id: task.id,
        title: task.title,
        timing: TaskTiming(DateTime(2026, 12, 30), TaskRepeat.daily),
        expected: task,
      ),
      true,
    );
    expect(vm.records.single.rotationIndex, 0);
    expect(vm.records.length, 1);
    final old = vm.records.single;
    expect(
      await vm.saveTask(
        id: old.id,
        title: old.title,
        timing: old.timing,
        assignedTo: 'A',
        updateAssignee: true,
        rotationMemberIds: ['A', 'C'],
        rotationIndex: 0,
        updateRotation: true,
      ),
      true,
    );
    expect(
      await vm.saveTask(
        id: old.id,
        title: 'Eski',
        timing: old.timing,
        expected: old,
      ),
      false,
    );
    expect(TaskRules.matchesEditor(vm.records.single, old), false);
    vm.dispose();
  });
  test('AC-EV-23.4 departed member blocks next turn until explicit active order repair', () async {
    var members = {'A': 'Ali', 'B': 'Ayşe', 'C': 'Can'};
    final vm = rotationVm(members: () => members);
    await vm.load();
    await createRotation(vm);
    final parent = vm.records.single;
    members = {'B': 'Ayşe', 'C': 'Can'};
    expect(await vm.toggle(parent.id), false);
    expect(vm.records.single.done, false);
    expect(
      await vm.saveTask(
        id: parent.id,
        title: parent.title,
        timing: parent.timing,
        assignedTo: 'B',
        updateAssignee: true,
        rotationMemberIds: ['B', 'C'],
        rotationIndex: 0,
        updateRotation: true,
      ),
      true,
    );
    expect(await vm.toggle(parent.id), true);
    expect(vm.pending.single.assignedTo, 'C');
    vm.dispose();
  });
  test(
    'AC-EV-23.5 old wire and rotation codec roundtrip do not require migration',
    () {
      final codec = SharedTaskCodec();
      final task = HomeTask(
        id: 'x',
        title: 'İş',
        personal: false,
        assignedTo: 'A',
        timing: TaskTiming(DateTime.utc(2026, 12, 22), TaskRepeat.daily),
        rotationMemberIds: ['A', 'B'],
        rotationIndex: 0,
      );
      final wire = {...codec.encode(task), '_revision': 1};
      expect(codec.acceptsKeys(wire.keys), true);
      final decoded = codec.decode(wire, pending: false);
      expect(decoded.rotationMemberIds, ['A', 'B']);
      expect(decoded.rotationIndex, 0);
      final legacy = {...wire}
        ..remove('rotationMemberIds')
        ..remove('rotationIndex');
      expect(codec.acceptsKeys(legacy.keys), true);
      expect(codec.decode(legacy, pending: false).rotationMemberIds, null);
    },
  );
  testWidgets(
    'AC-EV-23.6 picker selection reorder/cancel leaves editor untouched and single member cannot apply',
    (tester) async {
      List<String>? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await pickTaskRotation(context, {
                  'A': 'Ali',
                  'B': 'Ayşe',
                }, null);
              },
              child: const Text('Aç'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ali — sıraya ekle'));
      await tester.pump();
      expect(
        tester
            .widget<CupertinoButton>(
              find.widgetWithText(CupertinoButton, 'Tamam'),
            )
            .onPressed,
        null,
      );
      await tester.tap(find.text('Ayşe — sıraya ekle'));
      await tester.pump();
      await tester.tap(find.byTooltip('Yukarı taşı 2'));
      await tester.pump();
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(result, ['B', 'A']);
      result = null;
      await tester.tap(find.text('Aç'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(result, null);
    },
  );
  testWidgets(
    'AC-EV-23.6 shared rotating editor exposes picker, 320 wide 2x text stays usable',
    (tester) async {
      tester.view.physicalSize = const Size(320, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final vm = rotationVm();
      await vm.load();
      await createRotation(vm);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: TaskEditor(model: vm, task: vm.records.single),
        ),
      );
      await tester.ensureVisible(find.text('Dönüşümlü sıra'));
      await tester.tap(find.text('Dönüşümlü sıra'));
      await tester.pumpAndSettle();
      expect(find.text('1. Ali'), findsOneWidget);
      expect(tester.takeException(), null);
      await tester.tap(find.text('Vazgeç').last);
      await tester.pumpAndSettle();
      expect(vm.records.single.rotationIndex, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
}
