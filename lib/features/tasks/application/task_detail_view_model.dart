import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/home_task.dart';
import '../domain/task_completion.dart';
import '../domain/task_history_repository.dart';
import 'task_view_model.dart';

// P-EV-34.3: this route owns only its history subscription, never the task scope.
class TaskDetailViewModel extends ChangeNotifier {
  TaskDetailViewModel(
    this.tasks, {
    required this.taskId,
    required this.isCurrent,
  }) {
    tasks.addListener(scopeChanged);
    final source = tasks.repository;
    if (source is TaskHistoryRepository) {
      _history = source as TaskHistoryRepository;
    }
  }
  final TaskViewModel tasks;
  final String? taskId;
  final bool Function() isCurrent;
  TaskHistoryRepository? _history;
  StreamSubscription<TaskHistoryFeed>? _subscription;
  bool _disposed = false;
  int _epoch = 0;
  bool loaded = false, refreshing = false, fromCache = false, pending = false;
  String? error;
  List<TaskCompletion> _events = const [];
  bool get current => !_disposed && isCurrent();
  bool get available => current && tasks.loaded;
  bool get cloudHistory => _history != null;
  HomeTask? get task =>
      available ? tasks.records.where((t) => t.id == taskId).firstOrNull : null;
  List<TaskCompletion> get events =>
      available ? List.unmodifiable(_events) : const [];
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void scopeChanged() {
    if (!current) {
      _epoch++;
      _subscription?.cancel();
      _subscription = null;
      _events = const [];
      loaded = false;
    }
    _notify();
  }

  void _accept(TaskHistoryFeed feed) {
    if (!current) return;
    _epoch++;
    _events = feed.events.toList()
      ..sort(
        (a, b) => (b.completedAt ?? DateTime(2100)).compareTo(
          a.completedAt ?? DateTime(2100),
        ),
      );
    loaded = true;
    fromCache = feed.fromCache;
    pending = feed.pending;
    error = null;
    _notify();
  }

  void _failed(Object problem) {
    if (!current) return;
    error = problem is FormatException ? problem.message : 'Görev geçmişi okunamadı. Evini ve bağlantını kontrol edip yeniden dene.';
    // Do not render a stale history as an authoritative empty/successful result.
    loaded = false;
    _events = const [];
    _notify();
  }

  void start() {
    if (!current || _subscription != null) return;
    if (_history == null) {
      loaded = true;
      _notify();
      return;
    }
    _subscription = _history!
        .watchHistory(taskId: taskId)
        .listen(_accept, onError: _failed);
  }

  Future<void> refresh() async {
    if (!current || refreshing) return;
    start();
    if (_history == null) return;
    final ticket = _epoch;
    refreshing = true;
    _notify();
    try {
      final feed = await _history!.loadHistory(taskId: taskId);
      if (current && ticket == _epoch) _accept(feed);
    } catch (problem) {
      if (current && ticket == _epoch) _failed(problem);
    } finally {
      refreshing = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    tasks.removeListener(scopeChanged);
    _subscription?.cancel();
    super.dispose();
  }
}
