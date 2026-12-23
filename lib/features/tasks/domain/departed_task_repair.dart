import 'home_task.dart';
import 'task_rules.dart';

// P-EV-27.1: an explicit preview, never an automatic membership side effect.
class TaskRepairChange {
  const TaskRepairChange(this.before, this.after);
  final HomeTask before;
  final HomeTask after;
}

class TaskRepairPlan {
  TaskRepairPlan(this.replacementId, Iterable<TaskRepairChange> changes)
    : changes = List.unmodifiable(changes);
  final String replacementId;
  final List<TaskRepairChange> changes;
}

class DepartedTaskRepair {
  static const limit = 100;
  static bool affected(HomeTask task, Set<String> members) {
    final state = TaskRules.membershipStatus(task, members);
    return state.assigneeMissing || state.orderMissing;
  }

  static TaskRepairPlan prepare(
    List<HomeTask> tasks,
    Set<String> members,
    String replacementId,
  ) {
    if (!members.contains(replacementId)) {
      throw const FormatException(
        'Yeni sorumlu olarak güncel bir ev üyesi seç.',
      );
    }
    final changes = <TaskRepairChange>[];
    for (final task in tasks.where((t) => affected(t, members))) {
      var assignee = task.assignedTo;
      List<String>? order;
      int? index;
      if (task.rotationMemberIds case final old?) {
        final remaining = old.where(members.contains).toList();
        if (remaining.length >= 2) {
          order = remaining;
          if (assignee == null || !members.contains(assignee)) {
            // Preserve the relative old order after the departed person's turn.
            final start = task.rotationIndex ?? 0;
            for (var step = 1; step <= old.length; step++) {
              final candidate = old[(start + step) % old.length];
              if (members.contains(candidate)) {
                assignee = candidate;
                break;
              }
            }
          }
          index = order.indexOf(assignee!);
          TaskRules.nextTurn(
            order: order,
            index: index,
            assignedTo: assignee,
            activeMembers: members,
          );
        }
      }
      if (assignee != null && !members.contains(assignee)) {
        assignee = replacementId;
      }
      final after = task.edit(
        title: task.title,
        timing: task.timing,
        assignee: assignee,
        updateAssignee: true,
        rotation: order,
        index: index,
        updateRotation: true,
      );
      changes.add(TaskRepairChange(task, after));
    }
    if (changes.length > limit) {
      throw const FormatException(
        'Tek seferde en çok 100 görev toplu düzenlenebilir. Mevcut görevlerin korunuyor.',
      );
    }
    return TaskRepairPlan(replacementId, changes);
  }

  static bool matches(
    TaskRepairPlan plan,
    List<HomeTask> current,
    Set<String> members,
  ) {
    final next = prepare(current, members, plan.replacementId);
    final originals = {
      for (final change in plan.changes) change.before.id: change.before,
    };
    if (next.changes.length != originals.length) return false;
    return next.changes.every((change) {
      final original = originals[change.before.id];
      return original != null &&
          TaskRules.matchesEditor(change.before, original) &&
          change.before.previousTaskId == original.previousTaskId &&
          change.before.nextTaskId == original.nextTaskId;
    });
  }
}
