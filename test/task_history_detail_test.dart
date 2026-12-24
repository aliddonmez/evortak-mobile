import 'package:evortak_mobile/core/presentation/detail_widgets.dart';

import 'dart:async';

import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/application/task_detail_view_model.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/tasks/domain/task_completion.dart';
import 'package:evortak_mobile/features/tasks/domain/task_history_repository.dart';
import 'package:evortak_mobile/features/tasks/domain/task_rules.dart';
import 'package:evortak_mobile/features/tasks/domain/shared_task_rules.dart';
import 'package:evortak_mobile/features/tasks/data/firestore_task_repository.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_detail_page.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_repository.dart';

final moment = DateTime.utc(2026, 12, 23, 7);
final names = {'ali': 'Ali', 'saner': 'Saner', 'mert': 'Mert'};
HomeTask openTask() => HomeTask(
  id: 'task',
  title: 'Mutfak',
  personal: false,
  assignedTo: 'saner',
  claimedBy: 'mert',
);
HomeTask finished({String? event = 'task_3'}) => HomeTask(
  id: 'task',
  title: 'Mutfak',
  personal: false,
  done: true,
  assignedTo: 'saner',
  completedBy: 'ali',
  completedByName: 'Ali',
  completedAt: moment,
  completionId: event,
);
TaskCompletion fact({int revision = 3}) =>
    TaskCompletion(TaskCompletion.creation(openTask(), finished(), revision));

class HistoryMemory extends MemoryRepository<HomeTask>
    implements TaskHistoryRepository {
  HistoryMemory(super.initial);
  final controller = StreamController<TaskHistoryFeed>.broadcast(sync: true);
  List<TaskCompletion> saved = [];
  Completer<TaskHistoryFeed>? delayed;
  TaskHistoryFeed view(String? id) =>
      TaskHistoryFeed(saved.where((e) => id == null || e.taskId == id));
  @override
  Stream<TaskHistoryFeed> watchHistory({String? taskId}) {
    scheduleMicrotask(() {
      if (!controller.isClosed) controller.add(view(taskId));
    });
    return controller.stream.map(
      (f) => TaskHistoryFeed(
        f.events.where((e) => taskId == null || e.taskId == taskId),
        fromCache: f.fromCache,
        pending: f.pending,
      ),
    );
  }

  @override
  Future<TaskHistoryFeed> loadHistory({String? taskId}) async =>
      delayed?.future ?? view(taskId);
}

TaskViewModel model(HistoryMemory source) {
  final vm = TaskViewModel(
    source,
    actorId: 'ali',
    actorName: () => 'Ali',
    memberNames: () => names,
    now: () => moment,
    makeId: () => 'next',
  );
  addTearDown(() async {
    vm.dispose();
    await source.controller.close();
  });
  return vm;
}

Future<void> show(
  WidgetTester tester,
  TaskViewModel tasks, {
  String? id = 'task',
  bool Function()? current,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: TaskDetailPage(
        tasks: tasks,
        taskId: id,
        isCurrent: current ?? () => true,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, String label) async {
  for (
    var i = 0;
    i < 30 && find.text(label).hitTestable().evaluate().isEmpty;
    i++
  ) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text(label).hitTestable().first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'AC-EV-34.8 task card opens the separate detail without completing it',
    (tester) async {
      final repo = MemoryRepository<HomeTask>([
        HomeTask(id: 'local', title: 'Yerel görev'),
      ]);
      final tasks = TaskViewModel(repo);
      addTearDown(tasks.dispose);
      await tasks.load();
      await tester.pumpWidget(MaterialApp(home: TaskPage(model: tasks)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ayrıntılar'));
      await tester.pumpAndSettle();
      expect(find.text('Görev ayrıntısı'), findsOneWidget);
      expect(tasks.records.single.done, isFalse);
      expect(repo.writes, 0);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TaskPage), findsOneWidget);
    },
  );

  test('AC-EV-34.1 immutable historical title, planned, claimed and actual actor are distinct', () {
    final data = TaskCompletion.creation(openTask(), finished(), 3);
    final event = TaskCompletion(data);
    data['title'] = 'Sonradan değişti';
    expect(event.title, 'Mutfak');
    expect(event.data['assignedTo'], 'saner');
    expect(event.data['claimedBy'], 'mert');
    expect(event.completedBy, 'ali');
    expect(() => event.data['title'] = 'x', throwsUnsupportedError);
    expect(TaskCompletion.eventId('task', 4), isNot(event.id));
  });
  test(
    'AC-EV-34.1/6 malformed history cannot become an empty successful record',
    () {
      final base = fact().data;
      for (final patch in <Map<String, dynamic>>[
        {'completedBy': ''},
        {'title': ' '},
        {'createdRevision': -1},
        {'revision': 4},
        {'completedAt': null},
        {
          'rotationMemberIds': [1, 2],
        },
        {
          'undoneAt': moment.subtract(const Duration(days: 1)),
          'undoneBy': 'saner',
          'revision': 4,
        },
      ]) {
        expect(
          () => TaskCompletion({...base, ...patch}),
          throwsFormatException,
        );
      }
      expect(
        () => TaskCompletion({...base}..remove('title')),
        throwsFormatException,
      );
      expect(
        () => TaskCompletion({...base, 'extra': true}),
        throwsFormatException,
      );
      expect(
        TaskCompletion({
          ...base,
          'completedAt': null,
        }, pending: true).completedAt,
        isNull,
      );
      final undone = TaskCompletion({
        ...base,
        'revision': 4,
        'undoneBy': 'saner',
        'undoneAt': moment.add(const Duration(minutes: 1)),
      });
      expect(undone.undone, isTrue);
    },
  );
  test('AC-EV-34.2 legacy codec and personal JSON remain compatible', () {
    final codec = SharedTaskCodec();
    final legacy = {...codec.encode(finished(event: null)), '_revision': 1}
      ..remove('completionId');
    expect(codec.acceptsKeys(legacy.keys), isTrue);
    expect(codec.decode(legacy, pending: false).completionId, isNull);
    final fresh = {...legacy, 'completionId': 'task_3'};
    expect(codec.decode(fresh, pending: false).completionId, 'task_3');
    expect(finished().toJson().containsKey('completionId'), isFalse);
    final personal = HomeTask(id: 'local', title: 'Yerel').toJson();
    expect(HomeTask.fromJson(personal).id, 'local');
    expect(
      () => SharedTaskRules.validate([
        HomeTask(
          id: 'bad',
          title: 'Açık',
          personal: false,
          completionId: 'bad_1',
        ),
      ]),
      throwsFormatException,
    );
    expect(
      codec.decode({...fresh, 'completedAt': null}, pending: true).completedAt,
      isNull,
    );
    expect(
      () => codec.decode({...fresh, 'completedAt': 'bad'}, pending: false),
      throwsFormatException,
    );
  });
  test('AC-EV-34.4/5 deleting a successor preserves completed parent event pointer', () {
    final parent = HomeTask(
      id: 'parent',
      title: 'Çöp',
      personal: false,
      done: true,
      completedAt: moment,
      completedBy: 'ali',
      completionId: 'parent_2',
      nextTaskId: 'child',
      timing: TaskTiming(moment, TaskRepeat.daily),
    );
    final child = HomeTask(
      id: 'child',
      title: 'Çöp',
      personal: false,
      previousTaskId: 'parent',
    );
    final retained = TaskRules.delete([parent, child], 'child').single;
    expect(retained.completionId, 'parent_2');
    expect(retained.nextTaskId, isNull);
    SharedTaskRules.validate([retained]);
  });
  test(
    'AC-EV-34.7 stale detail toggle/delete refuses a later completion',
    () async {
      final source = HistoryMemory([openTask()]);
      final vm = model(source);
      await vm.load();
      final expected = vm.records.single;
      expect(await vm.toggle('task', expected: expected), isTrue);
      expect(await vm.toggle('task', expected: expected), isFalse);
      expect(await vm.delete('task', expected: expected), isFalse);
      expect(vm.records.single.done, isTrue);
      expect(source.writes, 1);
    },
  );
  test(
    'AC-EV-34.6/7 live history wins over late refresh; scope loss hides events',
    () async {
      final source = HistoryMemory([finished()])..saved = [fact()];
      final tasks = model(source);
      await tasks.load();
      var current = true;
      final detail = TaskDetailViewModel(
        tasks,
        taskId: 'task',
        isCurrent: () => current,
      );
      addTearDown(detail.dispose);
      detail.start();
      await Future<void>.delayed(Duration.zero);
      source.delayed = Completer<TaskHistoryFeed>();
      final refresh = detail.refresh();
      source.controller.add(
        TaskHistoryFeed([fact(revision: 5)], pending: true, fromCache: true),
      );
      source.delayed!.complete(TaskHistoryFeed([fact()]));
      await refresh;
      expect(detail.events.single.id, 'task_5');
      expect(detail.pending, isTrue);
      expect(detail.fromCache, isTrue);
      current = false;
      detail.scopeChanged();
      expect(detail.events, isEmpty);
      expect(detail.task, isNull);
    },
  );
  test(
    'AC-EV-34.6 stream errors fail closed and refresh can recover',
    () async {
      final source = HistoryMemory([finished()])..saved = [fact()];
      final tasks = model(source);
      await tasks.load();
      final detail = TaskDetailViewModel(
        tasks,
        taskId: 'task',
        isCurrent: () => true,
      );
      addTearDown(detail.dispose);
      detail.start();
      await Future<void>.delayed(Duration.zero);
      source.controller.addError(const FormatException('Bozuk geçmiş'));
      expect(detail.loaded, isFalse);
      expect(detail.error, 'Bozuk geçmiş');
      expect(detail.events, isEmpty);
      await detail.refresh();
      expect(detail.loaded, isTrue);
      expect(detail.events.single.id, 'task_3');
    },
  );
  testWidgets(
    'AC-EV-34.8 detail shows correct parties and truthful legacy metadata',
    (tester) async {
      final source = HistoryMemory([finished(event: null)]);
      final vm = model(source);
      await vm.load();
      await show(tester, vm);
      expect(
        find.byWidgetPredicate(
          (w) => w is DetailFact && w.label == 'Sorumlu' && w.value == 'Saner',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is DetailFact && w.label == 'Yapan' && w.value == 'Ali',
        ),
        findsOneWidget,
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'Bu eski tamamlamanın ayrı geçmiş kaydı tutulmamış',
        ),
        findsOneWidget,
      );
      expect(source.writes, 0);
    },
  );
  testWidgets(
    'AC-EV-34.5/8 deleted task can be opened from preserved history',
    (tester) async {
      final source = HistoryMemory([])..saved = [fact()];
      final vm = model(source);
      await vm.load();
      await show(tester, vm, id: null);
      await tapVisible(tester, 'Görev ayrıntısını aç');
      expect(find.text('Görev ayrıntısı'), findsOneWidget);
      expect(find.text('Görev listede yok'), findsOneWidget);
      expect(find.text('Yapan: Ali'), findsOneWidget);
    },
  );
  testWidgets(
    'AC-EV-34.8/9 task deletion cancel writes nothing, confirm retains history',
    (tester) async {
      final source = HistoryMemory([finished()])..saved = [fact()];
      final vm = model(source);
      await vm.load();
      await show(tester, vm);
      await tapVisible(tester, 'Görevi sil');
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(source.writes, 0);
      await tapVisible(tester, 'Görevi sil');
      await tester.tap(find.text('Sil').last);
      await tester.pumpAndSettle();
      expect(vm.records, isEmpty);
      expect(source.saved.single.id, 'task_3');
      expect(find.text('Görev listede yok'), findsOneWidget);
    },
  );
  testWidgets('AC-EV-34.9 detail and history wrap at 320 with 2x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final source = HistoryMemory([finished()])..saved = [fact()];
    final vm = model(source);
    await vm.load();
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: TaskDetailPage(tasks: vm, taskId: 'task', isCurrent: () => true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('AC-EV-34.7/9 scope loss hides existing task and history', (
    tester,
  ) async {
    final source = HistoryMemory([finished()])..saved = [fact()];
    final vm = model(source);
    await vm.load();
    var current = true;
    await show(tester, vm, current: () => current);
    current = false;
    source.controller.add(TaskHistoryFeed([fact()]));
    await tester.pumpAndSettle();
    // Feed rejects the new event; source scope also notifies the route in production.
    await vm.load();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Bu görev alanı artık açık değil'),
      findsOneWidget,
    );
    expect(find.text('Yapan: Ali'), findsNothing);
    expect(
      find.byWidgetPredicate((w) => w is DetailFact && w.label == 'Yapan'),
      findsNothing,
    );
  });
}
