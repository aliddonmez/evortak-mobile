import 'home_task.dart';

class TaskRules {
  // P-EV-24.1: membership IDs, not profile labels, define unavailability.
  static ({bool assigneeMissing, bool orderMissing}) membershipStatus(
    HomeTask task,
    Set<String> activeMembers,
  ) {
    if (task.personal || task.done) {
      return (assigneeMissing: false, orderMissing: false);
    }
    return (
      assigneeMissing:
          task.assignedTo != null && !activeMembers.contains(task.assignedTo),
      orderMissing:
          task.rotationMemberIds?.any((id) => !activeMembers.contains(id)) ??
          false,
    );
  }

  // P-EV-19.1: stale form data cannot overwrite a later change to this task.
  static bool matchesEditor(HomeTask current, HomeTask original) =>
      current.id == original.id &&
      current.title == original.title &&
      current.done == original.done &&
      current.assignedTo == original.assignedTo &&
      current.claimedBy == original.claimedBy &&
      current.rotationIndex == original.rotationIndex &&
      sameOrder(current.rotationMemberIds, original.rotationMemberIds) &&
      current.timing?.repetition == original.timing?.repetition &&
      (current.timing?.dueDate == null
          ? original.timing?.dueDate == null
          : original.timing?.dueDate != null &&
                current.timing!.dueDate.isAtSameMomentAs(
                  original.timing!.dueDate,
                ));

  static bool sameOrder(List<String>? a, List<String>? b) {
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static HomeTask claim(HomeTask task, String actor, Set<String> members) {
    if (task.personal || task.done || !members.contains(actor)) {
      throw const FormatException('Görev üstlenilemez.');
    }
    if (task.claimedBy != null && task.claimedBy != actor) {
      throw const FormatException('Bu görevi başka bir üye üstlenmiş.');
    }
    return task.withClaim(actor);
  }

  static HomeTask release(HomeTask task, String actor) {
    if (task.personal || task.done || task.claimedBy != actor) {
      throw const FormatException('Yalnız kendi üstlenmeni geri alabilirsin.');
    }
    return task.withClaim(null);
  }

  static String validateTitle(String title) {
    final clean = title.trim();
    if (clean.isEmpty || clean.length > 500) {
      throw const FormatException('Görev adı 1–500 karakter olmalı.');
    }
    return clean;
  }

  static ({String memberId, int index}) nextTurn({
    required List<String> order,
    required int index,
    required String? assignedTo,
    required Set<String> activeMembers,
  }) {
    if (order.length < 2 ||
        order.length > 50 ||
        order.toSet().length != order.length ||
        !order.every(activeMembers.contains) ||
        index < 0 ||
        index >= order.length ||
        assignedTo != order[index]) {
      throw const FormatException(
        'Sıra güncel ve farklı ev üyelerinden oluşmalı.',
      );
    }
    final next = (index + 1) % order.length;
    return (memberId: order[next], index: next);
  }

  static DateTime nextDate(TaskTiming timing, DateTime completedAt) {
    final scheduled = timing.dueDate;
    final step = timing.repetition == TaskRepeat.daily ? 1 : 7;
    var dayOffset = step;
    DateTime advance() => scheduled.isUtc
        ? DateTime.utc(
            scheduled.year,
            scheduled.month,
            scheduled.day + dayOffset,
            scheduled.hour,
            scheduled.minute,
            scheduled.second,
            scheduled.millisecond,
            scheduled.microsecond,
          )
        : DateTime(
            scheduled.year,
            scheduled.month,
            scheduled.day + dayOffset,
            scheduled.hour,
            scheduled.minute,
            scheduled.second,
            scheduled.millisecond,
            scheduled.microsecond,
          );
    var next = advance();
    while (!next.isAfter(completedAt)) {
      dayOffset += step;
      next = advance();
    }
    return next;
  }

  static List<HomeTask> toggle(
    List<HomeTask> tasks,
    String id, {
    required DateTime now,
    required String Function() makeId,
    String? actor,
    String? actorName,
    Set<String> activeMembers = const {},
  }) {
    final task = tasks.where((task) => task.id == id).firstOrNull;
    if (task == null) throw const FormatException('Görev artık mevcut değil.');
    if (!task.personal && (actor == null || !activeMembers.contains(actor))) {
      throw const FormatException('Bu işlem için güncel ev üyeliği gerekiyor.');
    }
    if (task.done) {
      final next = tasks
          .where((item) => item.id == task.nextTaskId)
          .firstOrNull;
      if (next?.done == true) {
        throw const FormatException(
          'Sonraki tekrar tamamlanmış. Önce onu geri almalısın.',
        );
      }
      return [
        for (final item in tasks)
          if (item.id != task.nextTaskId)
            if (item.id == id)
              HomeTask(
                id: item.id,
                title: next?.title ?? item.title,
                personal: item.personal,
                timing: _restoredTiming(item, next),
                previousTaskId: item.previousTaskId,
                assignedTo: item.assignedTo,
                rotationMemberIds:
                    _restoredTiming(item, next)?.repetition == null
                    ? null
                    : item.rotationMemberIds,
                rotationIndex: _restoredTiming(item, next)?.repetition == null
                    ? null
                    : item.rotationIndex,
              )
            else
              item,
      ];
    }
    HomeTask? successor;
    final timing = task.timing;
    if (timing?.repetition != null) {
      var assignee = task.assignedTo;
      var index = task.rotationIndex;
      if (task.rotationMemberIds case final order?) {
        if (task.personal || index == null) {
          throw const FormatException('Geçersiz dönüşümlü görev.');
        }
        final turn = nextTurn(
          order: order,
          index: index,
          assignedTo: assignee,
          activeMembers: activeMembers,
        );
        assignee = turn.memberId;
        index = turn.index;
      }
      successor = HomeTask(
        id: makeId(),
        previousTaskId: task.personal ? null : task.id,
        title: task.title,
        personal: task.personal,
        timing: TaskTiming(nextDate(timing!, now), timing.repetition),
        assignedTo: assignee,
        rotationMemberIds: task.rotationMemberIds,
        rotationIndex: index,
      );
    }
    final completed = HomeTask(
      id: task.id,
      title: task.title,
      personal: task.personal,
      timing: task.timing,
      done: true,
      completedAt: now,
      nextTaskId: successor?.id,
      previousTaskId: task.previousTaskId,
      assignedTo: task.assignedTo,
      completedBy: task.personal ? null : actor,
      completedByName: task.personal ? null : actorName,
      rotationMemberIds: task.rotationMemberIds,
      rotationIndex: task.rotationIndex,
    );
    return [
      for (final item in tasks) item.id == id ? completed : item,
      ?successor,
    ];
  }

  // Undo completion, while retaining explicit edits to the open occurrence.
  // An untouched automatically advanced date returns to the original date.
  static TaskTiming? _restoredTiming(HomeTask original, HomeTask? next) {
    if (next == null) return original.timing;
    final current = next.timing;
    if (current == null) return null;
    final previous = original.timing;
    final completedAt = original.completedAt;
    if (previous == null ||
        previous.repetition == null ||
        completedAt == null) {
      return current;
    }
    final generatedDate = nextDate(previous, completedAt);
    final dueDate = current.dueDate.isAtSameMomentAs(generatedDate)
        ? previous.dueDate
        : current.dueDate;
    return TaskTiming(dueDate, current.repetition);
  }

  static List<HomeTask> delete(List<HomeTask> tasks, String id) => [
    for (final task in tasks)
      if (task.id != id)
        if (task.nextTaskId == id || task.previousTaskId == id)
          HomeTask(
            id: task.id,
            title: task.title,
            personal: task.personal,
            timing: task.timing == null
                ? null
                : TaskTiming(
                    task.timing!.dueDate,
                    task.nextTaskId == id ? null : task.timing!.repetition,
                  ),
            nextTaskId: task.nextTaskId == id ? null : task.nextTaskId,
            previousTaskId: task.previousTaskId == id
                ? null
                : task.previousTaskId,
            done: task.done,
            completedAt: task.completedAt,
            assignedTo: task.assignedTo,
            claimedBy: task.claimedBy,
            completedBy: task.completedBy,
            completedByName: task.completedByName,
            completionId: task.completionId,
            rotationMemberIds: task.nextTaskId == id
                ? null
                : task.rotationMemberIds,
            rotationIndex: task.nextTaskId == id ? null : task.rotationIndex,
          )
        else
          task,
  ];
}
