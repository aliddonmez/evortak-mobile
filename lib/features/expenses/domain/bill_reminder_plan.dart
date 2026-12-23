import '../../reminders/domain/task_reminder_plan.dart';
import 'finance_record.dart';

// P-EV-31.5: Turkey civil due date, 10:00 UTC+03; only the unpaid bill's payer.
List<TaskReminder> planBillReminders(
  Iterable<FinanceRecord> records, {
  required String? actor,
  required DateTime now,
}) {
  final result = <TaskReminder>[];
  for (final r in records) {
    if (actor == null ||
        r.payer != actor ||
        r.paid ||
        r.cancelled ||
        r.draft ||
        r.due == null) {
      continue;
    }
    for (final day in [1, 0]) {
      final at = r.due!.subtract(Duration(days: day));
      if (at.isAfter(now)) {
        result.add(
          TaskReminder(
            'bill:${r.id}:$day',
            r.title,
            at,
            day == 1 ? 'Faturanın vadesi yarın' : 'Faturanın vadesi bugün',
          ),
        );
      }
    }
  }
  result.sort((a, b) => a.at.compareTo(b.at));
  return result;
}
