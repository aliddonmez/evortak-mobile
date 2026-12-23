import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/domain/task_rules.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_page.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_editor.dart';

import 'support/memory_repository.dart';

HomeTask departed({
  bool rotation = false,
  bool assignedGone = true,
  bool done = false,
}) => HomeTask(
  id: 'task',
  title: 'Deneme',
  personal: false,
  assignedTo: assignedGone ? 'gone' : 'A',
  done: done,
  completedBy: done ? 'A' : null,
  timing: rotation
      ? TaskTiming(DateTime(2026, 12, 22, 9), TaskRepeat.daily)
      : null,
  rotationMemberIds: rotation
      ? (assignedGone ? ['gone', 'A'] : ['A', 'gone'])
      : null,
  rotationIndex: rotation ? 0 : null,
);
TaskViewModel memberVm(
  HomeTask task, {
  Map<String, String> Function()? members,
}) => TaskViewModel(
  MemoryRepository<HomeTask>([task]),
  actorId: 'A',
  memberNames: members ?? () => {'A': 'Ali', 'B': 'Ayşe'},
);

void main() {
  // P-EV-24.3: historical records stay intact, current membership drives the warning.
  test('AC-EV-24.1 inactive assignee and future inactive turn are detected before its turn', () {
    expect(
      TaskRules.membershipStatus(departed(), {'A', 'B'}).assigneeMissing,
      true,
    );
    final future = TaskRules.membershipStatus(
      departed(rotation: true, assignedGone: false),
      {'A', 'B'},
    );
    expect(future.assigneeMissing, false);
    expect(future.orderMissing, true);
  });
  test('AC-EV-24.4 active/private/completed history has no warning; live membership is re-evaluated', () async {
    expect(
      TaskRules.membershipStatus(departed(assignedGone: false), {
        'A',
        'B',
      }).assigneeMissing,
      false,
    );
    expect(
      TaskRules.membershipStatus(
        HomeTask(id: 'private', title: 'Özel', assignedTo: 'gone'),
        {'A'},
      ).assigneeMissing,
      false,
    );
    expect(
      TaskRules.membershipStatus(departed(done: true, rotation: true), {
        'A',
      }).orderMissing,
      false,
    );
    var members = {'A': 'Ali', 'gone': 'Eski ad'};
    final vm = memberVm(departed(), members: () => members);
    await vm.load();
    expect(vm.unavailableMemberNotice(vm.records.single), null);
    members = {'A': 'Ali'};
    expect(
      vm.unavailableMemberNotice(vm.records.single),
      contains('artık bu evde değil'),
    );
    expect(vm.records.single.assignedTo, 'gone');
    vm.dispose();
  });
  testWidgets(
    'AC-EV-24.2/3 assignee repair opens existing editor and saves current member without completing',
    (tester) async {
      final vm = memberVm(departed());
      await vm.load();
      await tester.pumpWidget(MaterialApp(home: TaskPage(model: vm)));
      expect(
        find.textContaining('Sorumlu kişi artık bu evde değil'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(find.text('Sorumluyu değiştir'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sorumluyu değiştir'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskEditor), findsOneWidget);
      expect(vm.records.single.done, false);
      await tester.ensureVisible(find.text('Sorumlu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sorumlu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ali'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(vm.records.single.assignedTo, 'A');
      expect(vm.records.single.done, false);
      expect(vm.unavailableMemberNotice(vm.records.single), null);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
  testWidgets(
    'AC-EV-24.2/4 order repair cancellation preserves departed reference and never completes',
    (tester) async {
      final vm = memberVm(departed(rotation: true, assignedGone: false));
      await vm.load();
      await tester.pumpWidget(MaterialApp(home: TaskPage(model: vm)));
      expect(find.textContaining('Sıra ona gelmeden'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Sırayı düzenle'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sırayı düzenle'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskEditor), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(vm.records.single.rotationMemberIds, ['A', 'gone']);
      expect(vm.records.single.done, false);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
  testWidgets(
    'AC-EV-24.3 only one active member can explicitly disable rotation and clear departed assignee',
    (tester) async {
      final vm = memberVm(
        departed(rotation: true),
        members: () => {'A': 'Ali'},
      );
      await vm.load();
      await tester.pumpWidget(MaterialApp(home: TaskPage(model: vm)));
      await tester.scrollUntilVisible(find.text('Sırayı düzenle'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sırayı düzenle'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Dönüşümlü sıra'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dönüşümlü sıra'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sıradan çıkar 1'));
      await tester.pump();
      await tester.tap(find.byTooltip('Sıradan çıkar 1'));
      await tester.pump();
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(
        vm.records.single.assignedTo,
        'gone',
      ); // Form changes are not saved yet.
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(vm.records.single.rotationMemberIds, null);
      expect(vm.records.single.assignedTo, null);
      expect(vm.records.single.timing!.repetition, TaskRepeat.daily);
      expect(vm.records.single.done, false);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
  testWidgets(
    'AC-EV-24.2 warning and repair action fit 320 width with double text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final vm = memberVm(departed(rotation: true));
      await vm.load();
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: TaskPage(model: vm),
        ),
      );
      await tester.scrollUntilVisible(find.text('Sırayı düzenle'), 200);
      await tester.pumpAndSettle();
      await tester.pump();
      expect(find.text('Sırayı düzenle'), findsOneWidget);
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
}
