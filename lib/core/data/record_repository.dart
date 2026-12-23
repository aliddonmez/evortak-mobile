abstract interface class RecordRepository<T> {
  Future<List<T>> load();
  Future<void> save(List<T> records);
}

// P-EV-17.3: metadata belongs to the repository port, never to a widget SDK.
class RecordFeed<T> {
  RecordFeed(List<T> records, {this.fromCache = false, this.pending = false})
    : records = List.unmodifiable(records);
  final List<T> records;
  final bool fromCache;
  final bool pending;
}

abstract interface class LiveRecordRepository<T>
    implements RecordRepository<T> {
  Stream<RecordFeed<T>> watch();
  void close();
}

// P-EV-20.2: reconnect the existing queue, never resubmit a transformation.
abstract interface class RecoverableRecordRepository<T>
    implements LiveRecordRepository<T> {
  Future<void> reconnect();
}
