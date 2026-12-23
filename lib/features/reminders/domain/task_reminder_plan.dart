import '../../tasks/domain/home_task.dart';

// P-EV-28.1: recipient/date rules are independent of UI and native APIs.
class TaskReminder {
  const TaskReminder(
    this.key,
    this.title,
    this.at, [
    this.heading = 'Görev zamanı',
  ]);
  final String key;
  final String title;
  final String heading;
  final DateTime at;
  Map<String, Object> toMap() => {
    'key': key,
    'title': title,
    'heading': heading,
    'at': at.millisecondsSinceEpoch,
  };
}

List<TaskReminder> planTaskReminders({
  required Iterable<HomeTask> personal,
  required Iterable<HomeTask> shared,
  required String? userId,
  required DateTime now,
}) {
  final result = <TaskReminder>[];
  void add(HomeTask task, String area) {
    final due = task.timing?.dueDate;
    if (!task.done && due != null && due.isAfter(now)) {
      result.add(TaskReminder('$area:${task.id}', task.title, due));
    }
  }

  for (final task in personal) {
    add(task, 'personal');
  }
  for (final task in shared) {
    if (userId != null &&
        (task.assignedTo == userId || task.claimedBy == userId)) {
      add(task, 'shared');
    }
  }
  result.sort((a, b) {
    final date = a.at.compareTo(b.at);
    return date == 0 ? a.key.compareTo(b.key) : date;
  });
  return result.take(60).toList(growable: false);
}
