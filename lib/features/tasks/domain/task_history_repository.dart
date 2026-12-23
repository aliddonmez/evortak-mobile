import 'task_completion.dart';

// P-EV-34.3: optional capability; personal repositories never invent cloud history.
class TaskHistoryFeed {
  TaskHistoryFeed(
    Iterable<TaskCompletion> events, {
    this.fromCache = false,
    this.pending = false,
  }) : events = List.unmodifiable(events);
  final List<TaskCompletion> events;
  final bool fromCache;
  final bool pending;
}

abstract interface class TaskHistoryRepository {
  Stream<TaskHistoryFeed> watchHistory({String? taskId});
  Future<TaskHistoryFeed> loadHistory({String? taskId});
}
