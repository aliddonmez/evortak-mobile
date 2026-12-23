enum TaskRepeat { daily, weekly }

class TaskTiming {
  const TaskTiming(this.dueDate, this.repetition);
  final DateTime dueDate;
  final TaskRepeat? repetition;
}

class HomeTask {
  HomeTask({
    required this.id,
    required this.title,
    this.personal = true,
    this.timing,
    this.done = false,
    this.completedAt,
    this.nextTaskId,
    this.previousTaskId,
    this.assignedTo,
    this.claimedBy,
    this.completedBy,
    this.completedByName,
    this.completionId,
    List<String>? rotationMemberIds,
    this.rotationIndex,
  }) : rotationMemberIds = rotationMemberIds == null
           ? null
           : List.unmodifiable(rotationMemberIds);

  final String id;
  final String title;
  final bool personal;
  final TaskTiming? timing;
  final bool done;
  final DateTime? completedAt;
  final String? nextTaskId;
  // P-EV-21.1: reciprocal link only in shared wire; personal JSON unchanged.
  final String? previousTaskId;
  final String? assignedTo;
  final String? claimedBy;
  final String? completedBy;
  final String? completedByName;
  // P-EV-34.1: shared-only pointer; personal JSON format is unchanged.
  final String? completionId;
  final List<String>? rotationMemberIds;
  final int? rotationIndex;

  HomeTask withClaim(String? claimant) => HomeTask(
    id: id,
    title: title,
    personal: personal,
    timing: timing,
    done: done,
    completedAt: completedAt,
    nextTaskId: nextTaskId,
    previousTaskId: previousTaskId,
    assignedTo: assignedTo,
    claimedBy: claimant,
    completedBy: completedBy,
    completedByName: completedByName,
    completionId: completionId,
    rotationMemberIds: rotationMemberIds,
    rotationIndex: rotationIndex,
  );

  // P-EV-19.1: explicit clear is different from retaining the existing assignee.
  HomeTask edit({
    required String title,
    required TaskTiming? timing,
    String? assignee,
    bool updateAssignee = false,
    List<String>? rotation,
    int? index,
    bool updateRotation = false,
  }) => HomeTask(
    id: id,
    title: title,
    personal: personal,
    timing: timing,
    previousTaskId: previousTaskId,
    assignedTo: updateAssignee ? assignee : assignedTo,
    claimedBy: claimedBy,
    rotationMemberIds: updateRotation ? rotation : rotationMemberIds,
    rotationIndex: updateRotation ? index : rotationIndex,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'personal': personal,
    'dueDate': timing?.dueDate.toIso8601String(),
    'repetition': timing?.repetition?.name,
    'done': done,
    'completedAt': completedAt?.toIso8601String(),
    'nextTaskId': nextTaskId,
    'assignedTo': assignedTo,
    'claimedBy': claimedBy,
    'completedBy': completedBy,
    'completedByName': completedByName,
    'rotationMemberIds': rotationMemberIds,
    'rotationIndex': rotationIndex,
  };

  factory HomeTask.fromJson(Map<String, dynamic> json) {
    final due = json['dueDate'] as String?;
    return HomeTask(
      id: json['id'] as String,
      title: json['title'] as String,
      personal: json['personal'] as bool,
      timing: due == null
          ? null
          : TaskTiming(
              DateTime.parse(due),
              json['repetition'] == null
                  ? null
                  : TaskRepeat.values.byName(json['repetition'] as String),
            ),
      done: json['done'] as bool,
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      nextTaskId: json['nextTaskId'] as String?,
      assignedTo: json['assignedTo'] as String?,
      claimedBy: json['claimedBy'] as String?,
      completedBy: json['completedBy'] as String?,
      completedByName: json['completedByName'] as String?,
      rotationMemberIds: (json['rotationMemberIds'] as List?)?.cast<String>(),
      rotationIndex: json['rotationIndex'] as int?,
    );
  }
}
