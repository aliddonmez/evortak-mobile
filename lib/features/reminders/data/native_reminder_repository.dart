import 'package:flutter/services.dart';

import '../domain/reminder_repository.dart';
import '../domain/task_reminder_plan.dart';

// P-EV-28.2: no new plugin, backend schema, or widget SDK dependency.
class NativeReminderRepository implements ReminderRepository {
  static const channel = MethodChannel('evortak/task-reminders');
  Future<ReminderState> _state(String method, Map<String, Object> args) async {
    final map = await channel.invokeMapMethod<String, dynamic>(method, args);
    if (map == null) throw StateError('Missing native reminder status');
    return ReminderState(
      enabled: map['enabled'] == true,
      permission: map['permission'] as String,
    );
  }

  @override
  Future<ReminderState> activate(String scope, String preferenceKey) =>
      _state('activate', {'scope': scope, 'preference': preferenceKey});
  @override
  Future<ReminderState> configure(String scope, bool enabled) =>
      _state('configure', {'scope': scope, 'enabled': enabled});
  @override
  Future<int> replace(String scope, List<TaskReminder> plan) async =>
      await channel.invokeMethod<int>('replace', {
        'scope': scope,
        'plan': plan.map((e) => e.toMap()).toList(),
      }) ??
      0;
  @override
  Future<void> openSettings() => channel.invokeMethod<void>('settings');
}
