import 'home_task.dart';
import 'task_rules.dart';

// P-EV-21.1: recurring shared occurrences have reciprocal links; rotation follows separately.
class SharedTaskRules {
  static bool _validActor(String? id) =>
      id == null || (id.isNotEmpty && id.length <= 1500 && !id.contains('/'));

  // P-EV-23.1: historical membership may be retained in reads; mutations check active members.
  static bool _validRotation(HomeTask task) {
    final order = task.rotationMemberIds;
    if (order == null) return task.rotationIndex == null;
    final index = task.rotationIndex;
    return task.timing?.repetition != null &&
        order.length >= 2 &&
        order.length <= 50 &&
        order.toSet().length == order.length &&
        order.every((id) => _validActor(id)) &&
        index != null &&
        index >= 0 &&
        index < order.length &&
        task.assignedTo == order[index];
  }

  static void validate(List<HomeTask> tasks) {
    final ids = <String>{};
    for (final task in tasks) {
      if (task.id.isEmpty ||
          task.id == '_state' ||
          task.id.length > 1500 ||
          task.id.contains('/') ||
          !ids.add(task.id) ||
          task.personal ||
          TaskRules.validateTitle(task.title) != task.title ||
          (!task.done && task.nextTaskId != null) ||
          !_validActor(task.nextTaskId) ||
          !_validActor(task.previousTaskId) ||
          task.nextTaskId == task.id ||
          task.previousTaskId == task.id ||
          !_validActor(task.completionId) ||
          (!task.done && task.completionId != null) ||
          !_validActor(task.assignedTo) ||
          !_validActor(task.claimedBy) ||
          (task.done && task.claimedBy != null) ||
          !_validRotation(task) ||
          (task.done &&
              (task.completedBy == null || task.completedBy!.isEmpty)) ||
          (!task.done &&
              (task.completedAt != null ||
                  task.completedBy != null ||
                  task.completedByName != null)) ||
          (task.completedByName != null &&
              (task.completedByName!.trim() != task.completedByName ||
                  task.completedByName!.isEmpty ||
                  task.completedByName!.length > 40))) {
        throw const FormatException(
          'Ortak görev bilgileri bu işlem için geçersiz.',
        );
      }
    }
    final byId = {for (final task in tasks) task.id: task};
    for (final task in tasks) {
      if (task.nextTaskId case final nextId?) {
        final next = byId[nextId];
        if (next == null ||
            next.previousTaskId != task.id ||
            task.timing?.repetition == null) {
          throw const FormatException('Tekrar bağlantısı okunamadı.');
        }
      }
      if (task.previousTaskId case final previousId?) {
        final previous = byId[previousId];
        if (previous == null ||
            !previous.done ||
            previous.nextTaskId != task.id) {
          throw const FormatException('Önceki tekrar bağlantısı okunamadı.');
        }
      }
    }
  }
}
