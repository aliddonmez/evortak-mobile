import 'package:evortak_mobile/core/data/record_repository.dart';

class MemoryRepository<T> implements RecordRepository<T> {
  MemoryRepository([List<T> initial = const []]) : items = List.of(initial);
  List<T> items;
  bool failRead = false;
  bool failWrite = false;
  int writes = 0;

  @override
  Future<List<T>> load() async {
    if (failRead) throw StateError('read failed');
    return List.of(items);
  }

  @override
  Future<void> save(List<T> records) async {
    if (failWrite) throw StateError('write failed');
    writes++;
    items = List.of(records);
  }
}
