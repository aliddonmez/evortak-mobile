// P-EV-49.1 / AC49.1–3: production task adapter + VM, controlled SDK event order.
// ignore_for_file: subtype_of_sealed_class
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evortak_mobile/core/application/record_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/tasks/data/firestore_task_repository.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'task_history_repository_test.dart' as sdk;

class RaceContext extends sdk.MetadataContext {
  final snapshots =
      StreamController<QuerySnapshot<Map<String, dynamic>>>.broadcast(
        sync: true,
      );
  final commit = Completer<void>();
  int subscriptions = 0;
  int writes = 0;
  @override
  FirebaseFirestore get database => RaceDatabase(this);
  @override
  DocumentReference<Map<String, dynamic>> home(String id) =>
      RaceDocument('households/$id', this);
  @override
  HouseholdFailure failure(Object error) =>
      const HouseholdFailure('Erişim reddedildi.');
}

class RaceDatabase extends sdk.TestFirestore {
  RaceDatabase(this.race) : super(race);
  final RaceContext race;
  @override
  WriteBatch batch() => RaceBatch(race);
}

class RaceBatch extends sdk.RecordingBatch {
  RaceBatch(this.race);
  final RaceContext race;
  @override
  Future<void> commit() {
    race.writes++;
    return race.commit.future;
  }
}

class RaceDocument extends sdk.TestDocument {
  RaceDocument(String path, this.race) : super(path, race);
  final RaceContext race;
  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      RaceCollection('$path/$collectionPath', race);
}

class RaceCollection extends sdk.TestCollection {
  RaceCollection(String path, this.race) : super(path, race);
  final RaceContext race;
  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    race.subscriptions++;
    return race.snapshots.stream;
  }
}

class RaceSnapshot extends sdk.TestSnapshot {
  RaceSnapshot(super.records, {this.pending = false});
  final bool pending;
  @override
  SnapshotMetadata get metadata => RaceMetadata(pending);
}

class RaceMetadata extends sdk.TestMetadata {
  RaceMetadata(this.pending);
  final bool pending;
  @override
  bool get hasPendingWrites => pending;
  @override
  bool get isFromCache => pending;
}

final due = DateTime.utc(2026, 12, 25, 9);
HomeTask parent({String? child}) => HomeTask(
  id: 'parent',
  title: 'İki cihaz testi',
  personal: false,
  timing: TaskTiming(due, TaskRepeat.daily),
  done: child != null,
  nextTaskId: child,
  completedAt: child == null ? null : due,
  completedBy: child == null ? null : 'ali',
  completionId: child == null ? null : 'parent_2',
);
HomeTask child(String id) => HomeTask(
  id: id,
  title: 'İki cihaz testi',
  personal: false,
  timing: TaskTiming(due.add(const Duration(days: 1)), TaskRepeat.daily),
  previousTaskId: 'parent',
);
Map<String, Map<String, dynamic>> wire(List<HomeTask> records, int revision) =>
    {
      '_state': {'schemaVersion': 1, 'revision': revision},
      for (final r in records)
        r.id: {...SharedTaskCodec().encode(r), '_revision': revision},
    };
Future<void> flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('AC49.1/2 recurring race rollback restores feed after invalid local overlay without resaving', () async {
    final c = RaceContext()..documents = wire([parent()], 1);
    final vm = RecordViewModel(FirestoreTaskRepository(c, 'home'));
    await vm.load();
    final saving = vm.change(
      (_) => [parent(child: 'saner-child'), child('saner-child')],
    );
    await flush();
    c.snapshots.add(
      RaceSnapshot(
        wire([parent(child: 'saner-child'), child('saner-child')], 2),
        pending: true,
      ),
    );
    expect(vm.pendingWrites, true);
    // The remote winner's child coexists with the still-local losing parent/child.
    c.snapshots.add(
      RaceSnapshot(
        wire([
          parent(child: 'saner-child'),
          child('saner-child'),
          child('ali-child'),
        ], 2),
        pending: true,
      ),
    );
    await flush();
    expect(vm.loaded, false); // Invalid linked graph must never be displayed.
    c.commit.completeError(
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    );
    expect(await saving, false);
    c.documents = wire([parent(child: 'ali-child'), child('ali-child')], 2);
    c.snapshots.add(RaceSnapshot(c.documents));
    await flush();
    expect(vm.loaded, true);
    expect(vm.pendingWrites, false);
    expect(vm.awaitingServer, false);
    expect(
      vm.records.map((r) => r.id),
      unorderedEquals(['parent', 'ali-child']),
    );
    expect(
      vm.records.singleWhere((r) => r.id == 'parent').nextTaskId,
      'ali-child',
    );
    expect(vm.error, contains('kabul edilmedi'));
    expect(c.writes, 1);
    vm.dispose();
  });

  test('AC49.3 SDK listen failure restarts on explicit refresh and clears read error only after valid feed', () async {
    final c = RaceContext()..documents = wire([parent()], 1);
    final vm = RecordViewModel(FirestoreTaskRepository(c, 'home'));
    await vm.load();
    expect(c.subscriptions, 1);
    c.snapshots.addError(
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    );
    await flush();
    expect(vm.loaded, false);
    await vm.load();
    expect(c.subscriptions, 2);
    expect(vm.loaded, true);
    expect(vm.error, null);
    vm.dispose();
  });
  test('AC49.3 corrupt server feed stays hidden and blocks writes until valid recovery', () async {
    final c = RaceContext()..documents = wire([parent()], 1);
    final vm = RecordViewModel(FirestoreTaskRepository(c, 'home'));
    await vm.load();
    c.snapshots.add(RaceSnapshot(wire([child('orphan')], 2)));
    await flush();
    expect(vm.loaded, false);
    expect(vm.error, contains('güvenle okunamadı'));
    expect(await vm.change((_) => []), false);
    expect(c.writes, 0);
    c.snapshots.add(RaceSnapshot(wire([parent()], 1)));
    await flush();
    expect(vm.loaded, true);
    expect(vm.error, null);
    vm.dispose();
  });

  test('AC49.3 closed account feed cannot update disposed model', () async {
    final c = RaceContext()..documents = wire([parent()], 1);
    final vm = RecordViewModel(FirestoreTaskRepository(c, 'home'));
    await vm.load();
    c.snapshots.add(RaceSnapshot(wire([child('orphan')], 2)));
    await flush();
    var notifications = 0;
    vm.addListener(() => notifications++);
    vm.dispose();
    c.snapshots.add(
      RaceSnapshot(wire([parent(child: 'ali-child'), child('ali-child')], 2)),
    );
    await flush();
    expect(notifications, 0);
    expect(vm.loaded, false);
    expect(vm.records.single.id, 'parent');
    expect(c.writes, 0);
  });
}
