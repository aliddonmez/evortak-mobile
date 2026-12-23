import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../domain/reminder_repository.dart';
import '../domain/task_reminder_plan.dart';

// P-EV-28.2: scope invalidation interrupts native work; regular replans serialize.
class TaskReminderViewModel extends ChangeNotifier {
  TaskReminderViewModel(this.repository);
  final ReminderRepository repository;
  String? _scope;
  String? _preference;
  int _epoch = 0;
  bool _disposed = false;
  Timer? _timer;
  Future<void> _queue = Future.value();
  List<TaskReminder> _plan = [];
  String? _signature;
  bool enabled = false;
  String permission = 'notRequested';
  String? error;
  int scheduled = 0;
  bool busy = false;
  bool ready = false;

  void update(String scope, String preference, List<TaskReminder> plan) {
    _plan = plan;
    if (_scope != scope) {
      _scope = scope;
      _preference = preference;
      _activate();
    } else {
      _schedule();
    }
  }

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  bool _current(int epoch) => !_disposed && epoch == _epoch;
  Future<void> _activate() async {
    final epoch = ++_epoch;
    _timer?.cancel();
    _signature = null;
    ready = false;
    enabled = false;
    scheduled = 0;
    busy = false;
    error = null;
    _emit();
    try {
      final state = await repository.activate(_scope!, _preference!);
      if (!_current(epoch)) return;
      enabled = state.enabled;
      permission = state.permission;
      ready = true;
      _schedule();
    } catch (_) {
      if (_current(epoch)) {
        error = 'Hatırlatma hizmetine erişilemedi. Yeniden dene.';
      }
    }
    if (_current(epoch)) _emit();
  }

  void _schedule() {
    _timer?.cancel();
    if (!ready || busy) return;
    _timer = Timer(const Duration(milliseconds: 180), () {
      final epoch = _epoch;
      _queue = _queue.then((_) async {
        if (!_current(epoch) || !ready || busy) return;
        final plan = enabled && permission == 'allowed'
            ? _plan
            : <TaskReminder>[];
        final signature = jsonEncode(plan.map((e) => e.toMap()).toList());
        if (_signature == signature) return;
        try {
          final count = await repository.replace(_scope!, plan);
          if (!_current(epoch)) return;
          scheduled = count;
          _signature = signature;
          error = null;
        } catch (_) {
          if (!_current(epoch)) return;
          scheduled = 0;
          _signature = null;
          error =
              'Hatırlatmalar planlanamadı. Görevlerin korunuyor; yeniden dene.';
        }
        _emit();
      });
    });
  }

  Future<void> setEnabled(bool value) async {
    if (!ready || busy) return;
    final epoch = ++_epoch;
    busy = true;
    error = null;
    _emit();
    try {
      final state = await repository.configure(_scope!, value);
      if (!_current(epoch)) return;
      enabled = state.enabled;
      permission = state.permission;
      _signature = null;
    } catch (_) {
      if (_current(epoch)) {
        error = 'Hatırlatma tercihi kaydedilemedi. Yeniden dene.';
      }
    } finally {
      if (_current(epoch)) {
        busy = false;
        _schedule();
        _emit();
      }
    }
  }

  Future<void> refresh() async {
    if (!busy && _scope != null) await _activate();
  }

  Future<void> openSettings() async {
    try {
      await repository.openSettings();
    } catch (_) {
      error = 'iOS Ayarlar açılamadı.';
      _emit();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    _timer?.cancel();
    super.dispose();
  }
}
