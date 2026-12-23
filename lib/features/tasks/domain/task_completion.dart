import 'home_task.dart';

// P-EV-34.1: historical fact, independent of the task's current title or existence.
class TaskCompletion {
  TaskCompletion(Map<String, dynamic> data, {bool pending = false})
    : data = Map.unmodifiable({
        ...data,
        'rotationMemberIds': data['rotationMemberIds'] is List
            ? List.unmodifiable(data['rotationMemberIds'] as List)
            : data['rotationMemberIds'],
      }) {
    try {
      if (data.keys.toSet().difference(fields).isNotEmpty ||
          data.length != fields.length ||
          data['createdRevision'] is! int ||
          data['revision'] is! int ||
          (data['createdRevision'] as int) < 1 ||
          (data['revision'] as int) < data['createdRevision'] ||
          !validId(taskId) ||
          id != eventId(taskId, data['createdRevision']) ||
          title.trim() != title ||
          title.isEmpty ||
          title.length > 500 ||
          !validId(completedBy) ||
          (data['assignedTo'] != null && !validId(data['assignedTo'])) ||
          (data['claimedBy'] != null && !validId(data['claimedBy'])) ||
          (completedByName != null &&
              (completedByName!.trim() != completedByName ||
                  completedByName!.isEmpty ||
                  completedByName!.length > 40)) ||
          (completedAt == null && !pending) ||
          (undoneBy == null && data['revision'] != data['createdRevision']) ||
          (undoneBy != null && data['revision'] <= data['createdRevision']) ||
          (data['dueAt'] != null && data['dueAt'] is! DateTime) ||
          (data['repetition'] != null &&
              (!['daily', 'weekly'].contains(data['repetition']) ||
                  data['dueAt'] == null)) ||
          (undoneBy != null && !validId(undoneBy)) ||
          (undoneAt != null && undoneBy == null) ||
          (undoneBy != null && undoneAt == null && !pending) ||
          (undoneAt != null &&
              completedAt != null &&
              undoneAt!.isBefore(completedAt!))) {
        throw const FormatException('invalid history');
      }
      final order = data['rotationMemberIds'];
      final index = data['rotationIndex'];
      if (order == null
          ? index != null
          : order is! List ||
                order.length < 2 ||
                order.length > 50 ||
                order.toSet().length != order.length ||
                !order.every(validId) ||
                index is! int ||
                index < 0 ||
                index >= order.length ||
                data['assignedTo'] != order[index] ||
                data['repetition'] == null) {
        throw const FormatException('invalid rotation');
      }
    } catch (_) {
      throw const FormatException(
        'Görev geçmişi güvenle okunamadı. Mevcut kayıtlar korunuyor.',
      );
    }
  }
  static const fields = {
    'id',
    'taskId',
    'title',
    'assignedTo',
    'claimedBy',
    'completedBy',
    'completedByName',
    'dueAt',
    'repetition',
    'rotationMemberIds',
    'rotationIndex',
    'completedAt',
    'undoneAt',
    'undoneBy',
    'createdRevision',
    'revision',
  };
  static bool validId(dynamic id) =>
      id is String && id.isNotEmpty && id.length <= 1500 && !id.contains('/');
  static String eventId(String taskId, int revision) => '${taskId}_$revision';
  final Map<String, dynamic> data;
  String get id => data['id'] as String;
  String get taskId => data['taskId'] as String;
  String get title => data['title'] as String;
  String get completedBy => data['completedBy'] as String;
  String? get completedByName => data['completedByName'] as String?;
  DateTime? get completedAt => data['completedAt'] as DateTime?;
  DateTime? get undoneAt => data['undoneAt'] as DateTime?;
  String? get undoneBy => data['undoneBy'] as String?;
  bool get undone => undoneBy != null;

  static Map<String, dynamic> creation(
    HomeTask before,
    HomeTask after,
    int revision,
  ) => {
    'id': eventId(after.id, revision),
    'taskId': after.id,
    'title': before.title,
    'assignedTo': before.assignedTo,
    'claimedBy': before.claimedBy,
    'completedBy': after.completedBy,
    'completedByName': after.completedByName,
    'dueAt': before.timing?.dueDate,
    'repetition': before.timing?.repetition?.name,
    'rotationMemberIds': before.rotationMemberIds,
    'rotationIndex': before.rotationIndex,
    'completedAt': after.completedAt,
    'undoneAt': null,
    'undoneBy': null,
    'createdRevision': revision,
    'revision': revision,
  };
}
