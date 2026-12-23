import 'package:uuid/uuid.dart';

import '../../../core/application/record_view_model.dart';
import '../domain/home_task.dart';
import '../domain/task_rules.dart';
import '../domain/shared_task_rules.dart';
import '../domain/departed_task_repair.dart';

class TaskRepairPreview {
  TaskRepairPreview._(this._source, this.plan, Set<String> members)
    : members = Set.unmodifiable(members);
  final Object _source;
  final TaskRepairPlan plan;
  final Set<String> members;
}

class TaskViewModel extends RecordViewModel<HomeTask> {
  TaskViewModel(
    super.repository, {
    DateTime Function()? now,
    String Function()? makeId,
    this.actorId,
    this.actorName,
    this.memberNames,
  }) : now = now ?? DateTime.now,
       makeId = makeId ?? const Uuid().v4;

  // P-EV-18.1: shared actor comes from composition, never from form input.
  final String? actorId;
  final String? Function()? actorName;
  // P-EV-19.1: UI receives names; membership is re-evaluated at each mutation.
  final Map<String, String> Function()? memberNames;
  Map<String, String> get members => Map.unmodifiable(
    memberNames?.call() ??
        (actorId == null ? <String, String>{} : {actorId!: 'Ev üyesi'}),
  );
  Set<String> get activeMembers => members.keys.toSet();
  String memberLabel(String? id) =>
      id == null ? 'Sorumlu yok' : members[id] ?? 'Eski ev üyesi';
  // P-EV-24.1/2: an actionable notice precedes a blocked future turn.
  String? unavailableMemberNotice(HomeTask task) {
    if (!isShared) return null;
    final status = TaskRules.membershipStatus(task, activeMembers);
    if (status.orderMissing) {
      return status.assigneeMissing
          ? 'Sorumlu kişi artık bu evde değil. Beklemeden sırayı güncel üyelerle düzenleyebilirsin.'
          : 'Bu sırada artık evde olmayan bir üye var. Sıra ona gelmeden güncel üyelerle düzenleyebilirsin.';
    }
    return status.assigneeMissing
        ? 'Sorumlu kişi artık bu evde değil. Başka bir sorumlu seçebilirsin; görevi güncel ev üyeleri de tamamlayabilir.'
        : null;
  }

  String unavailableMemberAction(HomeTask task) =>
      TaskRules.membershipStatus(task, activeMembers).orderMissing
      ? 'Sırayı düzenle'
      : 'Sorumluyu değiştir';

  bool get isShared => actorId != null;
  final DateTime Function() now;
  final String Function() makeId;

  List<HomeTask> get pending =>
      records.where((task) => !task.done).toList()..sort((a, b) {
        final left = a.timing?.dueDate;
        final right = b.timing?.dueDate;
        if (left == null) return right == null ? 0 : 1;
        if (right == null) return -1;
        return left.compareTo(right);
      });
  List<HomeTask> get completed =>
      records.where((task) => task.done).toList()..sort(
        (a, b) => (b.completedAt ?? DateTime(1970)).compareTo(
          a.completedAt ?? DateTime(1970),
        ),
      );

  // P-EV-27.2: previews belong to one VM/UID/home scope and current membership.
  final Object _repairSource = Object();
  int get departedTaskCount {
    if (!isShared) return 0;
    final members = activeMembers;
    return records
        .where((task) => DepartedTaskRepair.affected(task, members))
        .length;
  }

  TaskRepairPreview previewDepartedTasks(String replacementId) {
    if (!isShared ||
        !loaded ||
        busy ||
        pendingWrites ||
        !activeMembers.contains(actorId)) {
      throw const FormatException(
        'Önce güncel ev görevlerini yükle ve bekleyen işlemin sonuçlanmasını bekle.',
      );
    }
    final members = activeMembers;
    return TaskRepairPreview._(
      _repairSource,
      DepartedTaskRepair.prepare(records, members, replacementId),
      members,
    );
  }

  bool repairPreviewCurrent(TaskRepairPreview preview) {
    final members = activeMembers;
    if (!identical(preview._source, _repairSource) ||
        !isShared ||
        !loaded ||
        !members.contains(actorId) ||
        members.length != preview.members.length ||
        !members.containsAll(preview.members)) {
      return false;
    }
    try {
      return DepartedTaskRepair.matches(preview.plan, records, members);
    } on FormatException {
      return false;
    }
  }

  Future<bool> applyDepartedTaskRepair(TaskRepairPreview preview) => change((
    tasks,
  ) {
    if (!repairPreviewCurrent(preview)) {
      throw const FormatException(
        'Görevler veya ev üyeleri değişti. Önizlemeyi yenileyip yeniden uygula.',
      );
    }
    if (preview.plan.changes.isEmpty) {
      throw const FormatException('Toplu düzenlenecek görev kalmadı.');
    }
    final replacements = {
      for (final change in preview.plan.changes) change.after.id: change.after,
    };
    final updated = [for (final task in tasks) replacements[task.id] ?? task];
    SharedTaskRules.validate(updated);
    return updated;
  });

  Future<bool> saveTask({
    String? id,
    required String title,
    required TaskTiming? timing,
    String? assignedTo,
    bool updateAssignee = false,
    HomeTask? expected,
    List<String>? rotationMemberIds,
    int? rotationIndex,
    bool updateRotation = false,
  }) => change((tasks) {
    final clean = TaskRules.validateTitle(title);
    if (assignedTo != null &&
        (!isShared || !activeMembers.contains(assignedTo))) {
      throw const FormatException(
        'Sorumlu olarak yalnız güncel ev üyesini seçebilirsin.',
      );
    }
    final existing = tasks.where((task) => task.id == id).firstOrNull;
    final order = updateRotation
        ? rotationMemberIds
        : (rotationMemberIds ?? existing?.rotationMemberIds);
    final position = updateRotation
        ? rotationIndex
        : (rotationIndex ?? existing?.rotationIndex);
    final assignee = updateAssignee || id == null
        ? assignedTo
        : existing?.assignedTo;
    if (order != null) {
      if (!isShared || timing?.repetition == null || position == null) {
        throw const FormatException(
          'Dönüşümlü sıra yalnız tarihli ve tekrarlayan ortak görevlerde kullanılabilir.',
        );
      }
      TaskRules.nextTurn(
        order: order,
        index: position,
        assignedTo: assignee,
        activeMembers: activeMembers,
      );
    } else if (position != null) {
      throw const FormatException('Sıra bilgilerini yeniden seç.');
    }
    if (id == null) {
      final next = [
        ...tasks,
        HomeTask(
          id: makeId(),
          title: clean,
          timing: timing,
          personal: !isShared,
          assignedTo: assignedTo,
          rotationMemberIds: order,
          rotationIndex: position,
        ),
      ];
      if (isShared) SharedTaskRules.validate(next);
      return next;
    }
    final index = tasks.indexWhere((task) => task.id == id);
    if (index < 0) throw const FormatException('Görev artık mevcut değil.');
    if (expected != null && !TaskRules.matchesEditor(tasks[index], expected)) {
      throw const FormatException(
        'Görev sen düzenlerken değişti. Formu kapatıp güncel görevi yeniden aç.',
      );
    }
    if (tasks[index].done) {
      throw const FormatException('Düzenlemek için önce tamamlamayı geri al.');
    }
    tasks[index] = tasks[index].edit(
      title: clean,
      timing: timing,
      assignee: assignedTo,
      updateAssignee: updateAssignee,
      rotation: order,
      index: position,
      updateRotation: true,
    );
    if (isShared) SharedTaskRules.validate(tasks);
    return tasks;
  });

  void _checkExpected(List<HomeTask> tasks, String id, HomeTask? expected) {
    if (expected == null) return;
    final current = tasks.where((task) => task.id == id).firstOrNull;
    if (current == null ||
        !TaskRules.matchesEditor(current, expected) ||
        current.completionId != expected.completionId ||
        current.completedAt != expected.completedAt) {
      throw const FormatException(
        'Görev değişti. Güncel ayrıntıyı kontrol edip yeniden dene.',
      );
    }
  }

  Future<bool> toggle(String id, {HomeTask? expected}) => change((tasks) {
    _checkExpected(tasks, id, expected);
    final updated = TaskRules.toggle(
      tasks,
      id,
      now: now(),
      makeId: makeId,
      actor: actorId,
      actorName: actorName?.call(),
      activeMembers: activeMembers,
    );
    if (isShared) SharedTaskRules.validate(updated);
    return updated;
  });

  // P-EV-19.1: separate claim/release actions never toggle completion.
  Future<bool> claim(String id) => _participate(id, release: false);
  Future<bool> release(String id) => _participate(id, release: true);
  Future<bool> _participate(String id, {required bool release}) =>
      change((tasks) {
        if (!isShared || !activeMembers.contains(actorId)) {
          throw const FormatException(
            'Üstlenmek için güncel ev üyeliği gerekiyor.',
          );
        }
        final index = tasks.indexWhere((task) => task.id == id);
        if (index < 0) throw const FormatException('Görev artık mevcut değil.');
        tasks[index] = release
            ? TaskRules.release(tasks[index], actorId!)
            : TaskRules.claim(tasks[index], actorId!, activeMembers);
        SharedTaskRules.validate(tasks);
        return tasks;
      });

  Future<bool> delete(String id, {HomeTask? expected}) => change((tasks) {
    _checkExpected(tasks, id, expected);
    final updated = TaskRules.delete(tasks, id);
    if (isShared) SharedTaskRules.validate(updated);
    return updated;
  });
}
