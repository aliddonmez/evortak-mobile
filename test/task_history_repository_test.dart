// Test-only SDK boundary doubles; production uses the official concrete adapters.
// ignore_for_file: subtype_of_sealed_class
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evortak_mobile/features/household/data/firestore_household_context.dart';
import 'package:evortak_mobile/features/tasks/data/firestore_task_repository.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:flutter_test/flutter_test.dart';

class MetadataContext implements FirestoreHouseholdContext {
  @override
  FirebaseFirestore get database => TestFirestore(this);
  @override
  String get userId => 'ali';
  Map<String, Map<String, dynamic>> documents = {};
  @override
  DocumentReference<Map<String, dynamic>> home(String id) =>
      TestDocument('households/$id', this);
  @override
  Future<void> verify() async {}
  @override
  void checkIdentity() {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestFirestore implements FirebaseFirestore {
  TestFirestore(this.context);
  final MetadataContext context;
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      TestCollection(path, context);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestDocument implements DocumentReference<Map<String, dynamic>> {
  TestDocument(this.path, this.context);
  @override
  final String path;
  final MetadataContext context;
  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      TestCollection('$path/$collectionPath', context);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestCollection implements CollectionReference<Map<String, dynamic>> {
  TestCollection(this.path, this.context);
  @override
  final String path;
  final MetadataContext context;
  @override
  DocumentReference<Map<String, dynamic>> doc([String? documentPath]) =>
      TestDocument('$path/$documentPath', context);
  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => TestSnapshot(context.documents);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestSnapshot implements QuerySnapshot<Map<String, dynamic>> {
  TestSnapshot(this.records);
  final Map<String, Map<String, dynamic>> records;
  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs =>
      records.entries.map((e) => TestQueryDoc(e.key, e.value)).toList();
  @override
  SnapshotMetadata get metadata => TestMetadata();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestMetadata implements SnapshotMetadata {
  @override
  bool get hasPendingWrites => false;
  @override
  bool get isFromCache => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestQueryDoc implements QueryDocumentSnapshot<Map<String, dynamic>> {
  TestQueryDoc(this.id, this.values);
  @override
  final String id;
  final Map<String, dynamic> values;
  @override
  Map<String, dynamic> data() => values;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class RecordingBatch implements WriteBatch {
  final creates = <String, Map<String, dynamic>>{};
  final updates = <String, Map<String, dynamic>>{};
  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    creates[document.path] = Map<String, dynamic>.from(data as Map);
  }

  @override
  void update<T>(DocumentReference<T> document, T data) {
    updates[document.path] = Map<String, dynamic>.from(data as Map);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

HomeTask pending() => HomeTask(
  id: 'task',
  title: 'Mutfak',
  personal: false,
  assignedTo: 'saner',
  claimedBy: 'mert',
);
HomeTask done({String? pointer = 'task_3'}) => HomeTask(
  id: 'task',
  title: 'Mutfak',
  personal: false,
  assignedTo: 'saner',
  done: true,
  completionId: pointer,
  completedAt: DateTime.utc(2026, 12, 23),
  completedBy: 'ali',
  completedByName: 'Ali',
);
void main() {
  test('AC-EV-34.3 actual adapter writes task pointer, state marker and truthful event payload', () {
    final repo = FirestoreTaskRepository(MetadataContext(), 'home');
    final old = pending(), next = done(pointer: null);
    final batch = RecordingBatch();
    expect(repo.stateWrite(3, {'task': old}, {'task': next}), {
      'schemaVersion': 1,
      'revision': 3,
      'historyTaskId': 'task',
    });
    final taskWire = repo.recordWrite(next, old, 3);
    expect(taskWire['completionId'], 'task_3');
    expect(taskWire['completedAt'], isA<FieldValue>());
    repo.relatedWrites(batch, {'task': old}, {'task': next}, 3);
    final event = batch.creates['households/home/taskCompletions/task_3']!;
    expect(event['assignedTo'], 'saner');
    expect(event['claimedBy'], 'mert');
    expect(event['completedBy'], 'ali');
    expect(event['completedAt'], isA<FieldValue>());
    expect(batch.updates, isEmpty);
  });
  test('AC-EV-34.4 undo updates exactly the existing event; deleting task never deletes history', () {
    final repo = FirestoreTaskRepository(MetadataContext(), 'home');
    final old = done(), next = pending();
    final batch = RecordingBatch();
    repo.relatedWrites(batch, {'task': old}, {'task': next}, 4);
    expect(batch.creates, isEmpty);
    final mark = batch.updates['households/home/taskCompletions/task_3']!;
    expect(mark.keys.toSet(), {'undoneAt', 'undoneBy', 'revision'});
    expect(mark['undoneBy'], 'ali');
    expect(mark['undoneAt'], isA<FieldValue>());
    expect(
      repo.stateWrite(4, {'task': old}, {'task': next})['historyTaskId'],
      'task',
    );
    final deletion = RecordingBatch();
    repo.relatedWrites(deletion, {'task': old}, {}, 5);
    expect(deletion.creates, isEmpty);
    expect(deletion.updates, isEmpty);
  });
  test('AC-EV-34.2 legacy undo does not invent history, and maintenance retains pointer', () {
    final repo = FirestoreTaskRepository(MetadataContext(), 'home');
    final old = done(pointer: null);
    final batch = RecordingBatch();
    repo.relatedWrites(batch, {'task': old}, {'task': pending()}, 4);
    expect(batch.creates, isEmpty);
    expect(batch.updates, isEmpty);
    expect(repo.stateWrite(4, {'task': old}, {'task': pending()}), {
      'schemaVersion': 1,
      'revision': 4,
    });
    expect(repo.recordWrite(done(), done(), 4)['completionId'], 'task_3');
  });
  test(
    'AC-EV-34.3 adapter rejects multiple completion transitions in one batch',
    () {
      final repo = FirestoreTaskRepository(MetadataContext(), 'home');
      final another = HomeTask(id: 'other', title: 'Diğer', personal: false);
      final completed = HomeTask(
        id: 'other',
        title: 'Diğer',
        personal: false,
        done: true,
        completedBy: 'ali',
        completedAt: DateTime.utc(2026),
      );
      expect(
        () => repo.stateWrite(
          3,
          {'task': pending(), 'other': another},
          {'task': done(), 'other': completed},
        ),
        throwsFormatException,
      );
    },
  );
  for (final marker in [false, true]) {
    test(
      'AC-EV-34.2 actual repository reads ${marker ? 'marker' : 'legacy'} state without migration',
      () async {
        final context = MetadataContext();
        final repo = FirestoreTaskRepository(context, 'home');
        context.documents = {
          '_state': {
            'schemaVersion': 1,
            'revision': 3,
            if (marker) 'historyTaskId': 'task',
          },
          'task': {...SharedTaskCodec().encode(done()), '_revision': 3},
        };
        expect((await repo.load()).single.completionId, 'task_3');
        repo.close();
      },
    );
  }
  test('AC-EV-34.6 unknown or malformed state fails closed instead of blank overwrite', () async {
    final context = MetadataContext()
      ..documents = {
        '_state': {'schemaVersion': 1, 'revision': 3, 'historyTaskId': 23},
      };
    final repo = FirestoreTaskRepository(context, 'home');
    await expectLater(repo.load(), throwsFormatException);
    repo.close();
  });
}
