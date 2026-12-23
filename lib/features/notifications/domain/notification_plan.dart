import '../../tasks/domain/home_task.dart';
import '../../expenses/domain/finance_record.dart';
import 'notification_models.dart';

// P-EV-36.1/2: bounded direct recipients; no broadcasts or arbitrary message text.
List<NotificationIntent> taskNotifications(
  String home,
  String actor,
  Map<String, HomeTask> before,
  Map<String, HomeTask> after,
  int revision,
) {
  final result = <NotificationIntent>[];
  for (final t in after.values) {
    final old = before[t.id];
    void emit(String type, String? recipient) {
      if (recipient != null && recipient != actor) {
        result.add(
          NotificationIntent(
            homeId: home,
            sourceId: t.id,
            revision: revision,
            type: type,
            actor: actor,
            recipient: recipient,
          ),
        );
      }
    }

    if (!t.done && t.assignedTo != old?.assignedTo) {
      emit('taskAssigned', t.assignedTo);
    }
    if (old != null &&
        !old.done &&
        !t.done &&
        old.claimedBy == null &&
        t.claimedBy == actor) {
      emit('taskClaimed', old.assignedTo);
    }
    if (old != null && !old.done && t.done) {
      emit('taskCompleted', old.assignedTo);
    }
  }
  // P-EV-36.2 v1.1: bulk repair changes all tasks but one event per kind/recipient
  // is sufficient; avoid multiplying private writes with the task count.
  final direct = <String, NotificationIntent>{};
  for (final event in result) {
    direct.putIfAbsent('${event.type}:${event.recipient}', () => event);
  }
  return direct.values.toList();
}

NotificationIntent? paymentNotification(
  String home,
  String actor,
  FinanceRecord next,
) {
  final e = next.history.last;
  final kind = e['kind'] as String;
  if (!InboxNotification.types.contains('payment_$kind')) return null;
  final payment = (next.data['payments'] as Map)[e['paymentId']] as Map;
  final debtor = payment['debtor'] as String,
      creditor = payment['creditor'] as String;
  final other = actor == debtor ? creditor : debtor;
  return NotificationIntent(
    homeId: home,
    sourceId: next.id,
    revision: next.revision,
    type: 'payment_$kind',
    actor: actor,
    recipient: other,
  );
}
