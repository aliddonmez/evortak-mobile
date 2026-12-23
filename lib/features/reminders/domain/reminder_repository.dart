import 'task_reminder_plan.dart';

class ReminderState {
  const ReminderState({required this.enabled, required this.permission});
  final bool enabled;
  // allowed / denied / notRequested; unavailable is surfaced as an error.
  final String permission;
}

abstract interface class ReminderRepository {
  Future<ReminderState> activate(String scope, String preferenceKey);
  Future<ReminderState> configure(String scope, bool enabled);
  Future<int> replace(String scope, List<TaskReminder> plan);
  Future<void> openSettings();
}
