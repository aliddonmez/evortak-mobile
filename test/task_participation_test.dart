import 'dart:async';

import 'package:evortak_mobile/core/data/record_repository.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/data/firestore_task_repository.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/app/shared_task_workspace.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_page.dart';

import 'support/fake_auth.dart';
import 'support/fake_household.dart';

import 'support/memory_repository.dart';

TaskViewModel participant(
  RecordRepository<HomeTask> repo,
  String uid, {
  Map<String, String> Function()? names,
}) => TaskViewModel(
  repo,
  actorId: uid,
  actorName: () => uid,
  memberNames: names ?? () => {'A': 'Ali', 'B': 'İkinci üye'},
  makeId: () => 'task',
);

class HeldTasks extends MemoryRepository<HomeTask> {
  HeldTasks(super.initial);
  final hold = Completer<void>();
  @override
  Future<void> save(List<HomeTask> records) async {
    await hold.future;
    await super.save(records);
  }
}

void main() {
  test('AC-EV-19.1/5 assign and explicitly unassign; personal and outsider assignments rejected', () async {
    final repo = MemoryRepository<HomeTask>();
    final vm = participant(repo, 'A');
    await vm.load();
    expect(
      await vm.saveTask(title: 'Atama', timing: null, assignedTo: 'B'),
      true,
    );
    expect(vm.records.single.assignedTo, 'B');
    expect(await vm.saveTask(id: 'task', title: 'Atama', timing: null), true);
    expect(vm.records.single.assignedTo, 'B');
    expect(
      await vm.saveTask(
        id: 'task',
        title: 'Atama',
        timing: null,
        updateAssignee: true,
      ),
      true,
    );
    expect(vm.records.single.assignedTo, isNull);
    final writes = repo.writes;
    expect(
      await vm.saveTask(title: 'Yabancı', timing: null, assignedTo: 'outsider'),
      false,
    );
    expect(repo.writes, writes);
    final personal = TaskViewModel(MemoryRepository<HomeTask>());
    await personal.load();
    expect(
      await personal.saveTask(title: 'Kişisel', timing: null, assignedTo: 'A'),
      false,
    );
    vm.dispose();
    personal.dispose();
  });
  test(
    'AC-EV-19.2/4 responsible claimant and actual performer remain distinct',
    () async {
      final repo = MemoryRepository<HomeTask>([
        HomeTask(id: 'task', title: 'İş', personal: false, assignedTo: 'A'),
      ]);
      final b = participant(repo, 'B');
      await b.load();
      expect(await b.claim('task'), true);
      expect(b.records.single.done, false);
      expect(b.records.single.assignedTo, 'A');
      expect(b.records.single.claimedBy, 'B');
      final a = participant(repo, 'A');
      await a.load();
      expect(await a.release('task'), false);
      expect(await a.claim('task'), false);
      expect(await a.toggle('task'), true);
      expect(a.records.single.completedBy, 'A');
      expect(a.records.single.assignedTo, 'A');
      expect(a.records.single.claimedBy, isNull);
      expect(await a.toggle('task'), true);
      expect(a.records.single.assignedTo, 'A');
      expect(a.records.single.completedBy, isNull);
      a.dispose();
      b.dispose();
    },
  );
  test(
    'AC-EV-19.2 own release preserves assignment and leaves task open',
    () async {
      final repo = MemoryRepository<HomeTask>([
        HomeTask(id: 'task', title: 'İş', personal: false, assignedTo: 'B'),
      ]);
      final vm = participant(repo, 'A');
      await vm.load();
      await vm.claim('task');
      expect(await vm.release('task'), true);
      expect(vm.records.single.claimedBy, isNull);
      expect(vm.records.single.assignedTo, 'B');
      expect(vm.records.single.done, false);
      vm.dispose();
    },
  );
  test(
    'AC-EV-19.6 stale editor cannot erase a later claim or assignment',
    () async {
      final repo = MemoryRepository<HomeTask>([
        HomeTask(id: 'task', title: 'İş', personal: false),
      ]);
      final vm = participant(repo, 'A');
      await vm.load();
      final original = vm.records.single;
      await vm.claim('task');
      final writes = repo.writes;
      expect(
        await vm.saveTask(
          id: 'task',
          title: 'Eski form',
          timing: null,
          expected: original,
          updateAssignee: true,
        ),
        false,
      );
      expect(repo.writes, writes);
      expect(vm.records.single.claimedBy, 'A');
      expect(vm.error, contains('sen düzenlerken'));
      vm.dispose();
    },
  );
  test('AC-EV-19.5 membership is re-evaluated at save instead of trusting an old picker', () async {
    var names = {'A': 'Ali', 'B': 'Üye B'};
    final repo = MemoryRepository<HomeTask>();
    final vm = participant(repo, 'A', names: () => names);
    await vm.load();
    names = {'A': 'Ali'};
    expect(
      await vm.saveTask(title: 'Eski seçim', timing: null, assignedTo: 'B'),
      false,
    );
    expect(repo.writes, 0);
    vm.dispose();
  });
  test('AC-EV-19.3 busy claim prevents duplicate requests and disposed model cannot write', () async {
    final repo = HeldTasks([
      HomeTask(id: 'task', title: 'İş', personal: false),
    ]);
    final vm = participant(repo, 'A');
    await vm.load();
    final first = vm.claim('task');
    expect(await vm.claim('task'), false);
    repo.hold.complete();
    expect(await first, true);
    expect(repo.writes, 1);
    vm.dispose();
    expect(await vm.release('task'), false);
  });
  test(
    'AC-EV-19.1 legacy and extended wire schemas accept only intended keys',
    () {
      final codec = SharedTaskCodec();
      final old = {
        'id': 'legacy',
        'title': 'Eski görev',
        'dueAt': null,
        'done': false,
        'completedAt': null,
        'completedBy': null,
        'completedByName': null,
        '_revision': 1,
      };
      expect(codec.acceptsKeys(old.keys), true);
      final decoded = codec.decode(old, pending: false);
      expect(decoded.assignedTo, isNull);
      expect(decoded.claimedBy, isNull);
      final modern = {...old, 'assignedTo': 'A', 'claimedBy': 'B'};
      expect(codec.acceptsKeys(modern.keys), true);
      expect(codec.decode(modern, pending: false).claimedBy, 'B');
      expect(codec.acceptsKeys({...modern, 'email': 'private'}.keys), false);
      expect(codec.acceptsKeys((Map.of(old)..remove('title')).keys), false);
    },
  );
  testWidgets(
    'AC-EV-19.6 picker cancel, assignment, claim and foreign claim UI stay separate',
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
      final homeRepo = FakeHousehold()
        ..value = sampleHouse(members: ['A', 'B']);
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
      final repo = MemoryRepository<HomeTask>();
      final shared = SharedTaskWorkspace(
        account,
        homes,
        (uid, _) =>
            participant(repo, uid, names: () => {'A': 'Ali', 'B': 'Bora'}),
      );
      final personal = TaskViewModel(MemoryRepository<HomeTask>());
      await personal.load();
      await tester.pumpWidget(
        MaterialApp(
          home: TaskPage(model: personal, shared: shared),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Evimiz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yeni görev'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Görev denemesi',
      );
      await tester.pump();
      await tester.tap(find.text('Sorumlu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç').last);
      await tester.pumpAndSettle();
      expect(find.text('Sorumlu yok'), findsOneWidget);
      await tester.tap(find.text('Sorumlu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bora'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(shared.model!.records.single.assignedTo, 'B');
      expect(find.text('Sorumlu: Bora'), findsOneWidget);
      await tester.tap(find.text('Ben üstleniyorum'));
      await tester.pumpAndSettle();
      expect(shared.model!.records.single.done, false);
      expect(shared.model!.records.single.claimedBy, 'A');
      expect(find.text('Üstlenen: Ali'), findsOneWidget);
      expect(find.text('Üstlenmeyi bırak'), findsOneWidget);
      await tester.tap(find.text('Üstlenmeyi bırak'));
      await tester.pumpAndSettle();
      expect(shared.model!.records.single.claimedBy, isNull);
      repo.items = [shared.model!.records.single.withClaim('B')];
      await shared.model!.load();
      await tester.pumpAndSettle();
      expect(find.text('Üstlenen: Bora'), findsOneWidget);
      expect(find.text('Ben üstleniyorum'), findsNothing);
      expect(find.text('Üstlenmeyi bırak'), findsNothing);
      await tester.tap(find.text('Görev denemesi'));
      await tester.pumpAndSettle();
      expect(find.text('Yapan: A'), findsOneWidget);
      expect(find.text('Sorumlu: Bora'), findsOneWidget);
      expect(shared.model!.records.single.claimedBy, isNull);
      await tester.pumpWidget(const SizedBox());
      shared.dispose();
      homes.dispose();
      account.dispose();
      personal.dispose();
      await auth.close();
      await homeRepo.events.close();
    },
  );
  testWidgets(
    'AC-EV-19.6 long actor names wrap on 320 width with double text size',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = MemoryRepository<HomeTask>([
        HomeTask(
          id: 'task',
          title: 'Uzun görev adı',
          personal: false,
          assignedTo: 'B',
          claimedBy: 'A',
        ),
      ]);
      final vm = participant(
        repo,
        'A',
        names: () => {
          'A': 'Uzun görünen üye adı birinci kişi',
          'B': 'Uzun görünen üye adı ikinci kişi',
        },
      );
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
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Üstlenmeyi bırak'), 200);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      vm.dispose();
    },
  );
}
