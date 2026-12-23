import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/foundation.dart';

import '../../../core/data/record_repository.dart';
import '../../../core/data/request_deadline.dart';
import 'firestore_household_context.dart';
import 'firestore_connection_recovery.dart';

// P-EV-18.2: shared mechanics for two revision-protected home collections.
abstract class FirestoreRecordCodec<T> {
  Set<String> get fields;
  Set<String> get requiredFields => fields;
  // P-EV-19.2: old required fields remain strict; only declared optional keys may be added.
  bool acceptsKeys(Iterable<String> keys) {
    final present = keys.toSet();
    return present.containsAll({...requiredFields, '_revision'}) &&
        {...fields, '_revision'}.containsAll(present);
  }

  String id(T record);
  T decode(Map<String, dynamic> data, {required bool pending});
  Map<String, dynamic> encode(T record);
  void validate(List<T> records);
  Map<String, dynamic> write(T record, T? previous) => encode(record);
}

class FirestoreRecordRepository<T> implements RecoverableRecordRepository<T> {
  FirestoreRecordRepository(
    this.context,
    this.homeId,
    this.collectionName,
    this.codec,
  ) {
    if (!['shopping', 'tasks'].contains(collectionName)) {
      throw ArgumentError('Unsupported collection');
    }
  }
  final String collectionName;
  final FirestoreRecordCodec<T> codec;
  final FirestoreHouseholdContext context;
  final String homeId;
  final _events = StreamController<RecordFeed<T>>.broadcast(sync: true);
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  List<T>? _current;
  int _revision = 0;
  bool _pending = false;
  bool _closed = false;
  bool _writing = false;
  Future<void>? _inFlight;
  CollectionReference<Map<String, dynamic>> get _collection =>
      context.home(homeId).collection(collectionName);

  RecordFeed<T> _decode(QuerySnapshot<Map<String, dynamic>> snapshot) {
    context.checkIdentity();
    int revision = 0;
    final state = snapshot.docs.where((d) => d.id == '_state').firstOrNull;
    if (state != null) {
      final data = state.data();
      if (!data.keys.toSet().containsAll({'schemaVersion', 'revision'}) ||
          !(collectionName == 'tasks'
                  ? {'schemaVersion', 'revision', 'historyTaskId'}
                  : {'schemaVersion', 'revision'})
              .containsAll(data.keys) ||
          (data.containsKey('historyTaskId') &&
              data['historyTaskId'] is! String) ||
          data['schemaVersion'] != 1 ||
          data['revision'] is! int ||
          (data['revision'] as int) < 1) {
        throw const FormatException('Ortak liste sürümü okunamadı.');
      }
      revision = data['revision'] as int;
    }
    final items = <T>[];
    for (final document in snapshot.docs.where((d) => d.id != '_state')) {
      final data = document.data();
      if (state == null ||
          !codec.acceptsKeys(data.keys) ||
          data['id'] != document.id ||
          data['_revision'] is! int ||
          (data['_revision'] as int) < 1 ||
          (data['_revision'] as int) > revision) {
        throw const FormatException('Ortak liste kaydı okunamadı.');
      }
      items.add(
        codec.decode(data, pending: snapshot.metadata.hasPendingWrites),
      );
    }
    codec.validate(items);
    _current = List.unmodifiable(items);
    _revision = revision;
    _pending = snapshot.metadata.hasPendingWrites;
    return RecordFeed(
      items,
      fromCache: snapshot.metadata.isFromCache,
      pending: _pending,
    );
  }

  void _start() {
    if (_subscription != null || _closed) return;
    context.checkIdentity();
    _subscription = _collection
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) {
            if (_closed) return;
            try {
              _events.add(_decode(snapshot));
            } catch (_) {
              _current = null;
              _events.addError(
                const FormatException('Ortak liste güvenle okunamadı. Yenile.'),
              );
            }
          },
          onError: (Object error) {
            if (_closed) return;
            _current = null;
            _subscription?.cancel();
            _subscription = null;
            _events.addError(context.failure(error));
          },
        );
  }

  @override
  Stream<RecordFeed<T>> watch() {
    // Defer starting until the caller has attached its subscription.
    scheduleMicrotask(_start);
    return _events.stream;
  }

  @override
  Future<List<T>> load() async {
    await context.verify();
    if (_closed) throw StateError('Closed shopping scope');
    // Refresh is explicit server verification; the live cache remains visible.
    final snapshot = await requestWithDeadline(
      () => _collection.get(const GetOptions(source: Source.server)),
    );
    if (_closed) throw StateError('Closed shopping scope');
    // P-EV-17.3: an awaited refresh must not overwrite a newer live snapshot.
    if (_current == null) {
      final feed = _decode(snapshot);
      _events.add(feed);
    }
    return _current!;
  }

  // P-EV-34.2: task history joins the existing batch; shopping is a no-op.
  Map<String, dynamic> recordWrite(T record, T? previous, int revision) =>
      codec.write(record, previous);
  Map<String, dynamic> stateWrite(
    int revision,
    Map<String, T> before,
    Map<String, T> after,
  ) => {'schemaVersion': 1, 'revision': revision};
  void relatedWrites(
    WriteBatch batch,
    Map<String, T> before,
    Map<String, T> after,
    int revision,
  ) {}

  @override
  Future<void> save(List<T> records) async {
    // Pin the rendered revision before any await; never rebase a stale edit.
    final previous = _current;
    final revision = _revision;
    if (_closed || _writing || _pending || previous == null) {
      throw const FormatException(
        'Önce ortak listeyi yenile veya bekleyen onayı bekle.',
      );
    }
    codec.validate(records);
    final before = {for (final record in previous) codec.id(record): record};
    final after = {for (final record in records) codec.id(record): record};
    final changes = records
        .where(
          (record) =>
              before[codec.id(record)] == null ||
              !mapEquals(
                codec.encode(before[codec.id(record)] as T),
                codec.encode(record),
              ),
        )
        .toList();
    final removed = before.keys.where((id) => !after.containsKey(id)).toList();
    if (changes.isEmpty && removed.isEmpty) return;
    _writing = true;
    try {
      await context.verify();
      if (_closed) throw StateError('Closed record scope');
      final batch = context.database.batch();
      batch.set(
        _collection.doc('_state'),
        stateWrite(revision + 1, before, after),
      );
      for (final record in changes) {
        final id = codec.id(record);
        batch.set(_collection.doc(id), {
          ...recordWrite(record, before[id], revision + 1),
          '_revision': revision + 1,
        });
      }
      for (final id in removed) {
        batch.delete(_collection.doc(id));
      }
      relatedWrites(batch, before, after, revision + 1);
      // Queued is neither server success nor failure; the feed exposes metadata.
      _inFlight = batch.commit();
      await _inFlight;
      context.checkIdentity();
    } finally {
      _writing = false;
      _inFlight = null;
    }
  }

  // P-EV-20.2: keep the same pending batch and user; no new save or mutation.
  @override
  Future<void> reconnect() async {
    await context.verify();
    if (_closed) throw StateError('Closed record scope');
    final pending = _inFlight;
    await requestWithDeadline(
      () => FirestoreConnectionRecovery.restart(context.database),
    );
    context.checkIdentity();
    if (_closed) throw StateError('Closed record scope');
    await requestWithDeadline(
      () => pending ?? context.database.waitForPendingWrites(),
    );
    context.checkIdentity();
    if (_closed) throw StateError('Closed record scope');
    await load();
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _current = null;
    _subscription?.cancel();
    _events.close();
  }
}
