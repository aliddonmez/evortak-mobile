import 'package:cloud_firestore/cloud_firestore.dart';

import '../../notifications/domain/notification_plan.dart';
import '../../notifications/data/firestore_notification_repository.dart';

import '../../household/data/firestore_household_context.dart';
import '../../household/data/firestore_record_repository.dart';
import '../domain/home_task.dart';
import '../domain/task_completion.dart';
import '../domain/task_history_repository.dart';
import '../../../core/data/request_deadline.dart';
import '../domain/shared_task_rules.dart';

// P-EV-18.2/3: server completion time and truthful actor for a standalone task.
class FirestoreTaskRepository extends FirestoreRecordRepository<HomeTask>
    implements TaskHistoryRepository {
  FirestoreTaskRepository(
    FirestoreHouseholdContext context,
    String homeId, {
    this.activeMembers,
  }) : super(context, homeId, 'tasks', SharedTaskCodec());
  final Set<String> Function()? activeMembers;
  CollectionReference<Map<String, dynamic>> get _history =>
      context.home(homeId).collection('taskCompletions');
  @override
  Map<String, dynamic> stateWrite(
    int revision,
    Map<String, HomeTask> before,
    Map<String, HomeTask> after,
  ) {
    final markers = after.values.where((task) {
      final old = before[task.id];
      return old != null &&
          old.done != task.done &&
          (task.done || old.completionId != null);
    }).toList();
    if (markers.length > 1) {
      throw const FormatException(
        'Tamamlama ve geri alma işlemlerini tek görev olarak yap.',
      );
    }
    return {
      ...super.stateWrite(revision, before, after),
      if (markers.isNotEmpty) 'historyTaskId': markers.single.id,
    };
  }

  @override
  Map<String, dynamic> recordWrite(
    HomeTask record,
    HomeTask? previous,
    int revision,
  ) => {
    ...super.recordWrite(record, previous, revision),
    if (record.done && previous?.done == false)
      'completionId': TaskCompletion.eventId(record.id, revision),
  };
  @override
  void relatedWrites(
    WriteBatch batch,
    Map<String, HomeTask> before,
    Map<String, HomeTask> after,
    int revision,
  ) {
    // P-EV-36.2: direct recipient events commit with the verified task change.
    for (final event in taskNotifications(
      homeId,
      context.userId,
      before,
      after,
      revision,
    )) {
      if (activeMembers == null || activeMembers!().contains(event.recipient)) {
        addNotification((ref, data) => batch.set(ref, data), context, event);
      }
    }
    for (final task in after.values) {
      final old = before[task.id];
      if (old == null) continue;
      if (!old.done && task.done) {
        final data = TaskCompletion.creation(old, task, revision);
        batch.set(_history.doc(data['id'] as String), {
          ...data,
          'dueAt': old.timing == null
              ? null
              : Timestamp.fromDate(old.timing!.dueDate),
          'completedAt': FieldValue.serverTimestamp(),
        });
      } else if (old.done && !task.done && old.completionId != null) {
        batch.update(_history.doc(old.completionId), {
          'undoneAt': FieldValue.serverTimestamp(),
          'undoneBy': context.userId,
          'revision': revision,
        });
      }
    }
  }

  Query<Map<String, dynamic>> _query(String? id) => id == null
      ? _history.orderBy('completedAt', descending: true).limit(100)
      : _history.where('taskId', isEqualTo: id);
  TaskHistoryFeed _historyFeed(QuerySnapshot<Map<String, dynamic>> snapshot) {
    context.checkIdentity();
    final events = snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      if (data['id'] != doc.id) {
        throw const FormatException('Görev geçmişi kimliği okunamadı.');
      }
      for (final key in ['dueAt', 'completedAt', 'undoneAt']) {
        final value = data[key];
        if (value != null && value is! Timestamp) {
          throw const FormatException('Görev geçmişi tarihi okunamadı.');
        }
        data[key] = (value as Timestamp?)?.toDate();
      }
      return TaskCompletion(data, pending: snapshot.metadata.hasPendingWrites);
    }).toList();
    return TaskHistoryFeed(
      events,
      fromCache: snapshot.metadata.isFromCache,
      pending: snapshot.metadata.hasPendingWrites,
    );
  }

  @override
  Stream<TaskHistoryFeed> watchHistory({String? taskId}) =>
      _query(taskId).snapshots(includeMetadataChanges: true).map(_historyFeed);
  @override
  Future<TaskHistoryFeed> loadHistory({String? taskId}) async {
    await context.verify();
    return _historyFeed(
      await requestWithDeadline(
        () => _query(taskId).get(const GetOptions(source: Source.server)),
      ),
    );
  }
}

class SharedTaskCodec extends FirestoreRecordCodec<HomeTask> {
  @override
  Set<String> get fields => {
    'id',
    'title',
    'dueAt',
    'done',
    'completedAt',
    'completedBy',
    'completedByName',
    'completionId',
    'assignedTo',
    'claimedBy',
    'repetition',
    'nextTaskId',
    'previousTaskId',
    'rotationMemberIds',
    'rotationIndex',
  };
  // P-EV-19.2: old EV-18 records remain readable without a bulk migration.
  @override
  Set<String> get requiredFields => fields.difference({
    'assignedTo',
    'claimedBy',
    'repetition',
    'nextTaskId',
    'previousTaskId',
    'rotationMemberIds',
    'rotationIndex',
    'completionId',
  });
  @override
  String id(HomeTask record) => record.id;
  @override
  HomeTask decode(Map<String, dynamic> data, {required bool pending}) {
    final due = data['dueAt'];
    final completed = data['completedAt'];
    final repetition = data['repetition'];
    if (repetition != null &&
        (due == null || !['daily', 'weekly'].contains(repetition))) {
      throw const FormatException('Ortak tekrar okunamadı.');
    }
    if ((due != null && due is! Timestamp) ||
        (completed != null && completed is! Timestamp) ||
        (data['done'] == true && completed == null && !pending)) {
      throw const FormatException('Ortak görev tarihi okunamadı.');
    }
    return HomeTask(
      id: data['id'] as String,
      title: data['title'] as String,
      personal: false,
      timing: due == null
          ? null
          : TaskTiming(
              (due as Timestamp).toDate(),
              repetition == null
                  ? null
                  : TaskRepeat.values.byName(repetition as String),
            ),
      done: data['done'] as bool,
      nextTaskId: data['nextTaskId'] as String?,
      previousTaskId: data['previousTaskId'] as String?,
      rotationMemberIds: (data['rotationMemberIds'] as List?)?.cast<String>(),
      rotationIndex: data['rotationIndex'] as int?,
      completedAt: (completed as Timestamp?)?.toDate(),
      assignedTo: data['assignedTo'] as String?,
      claimedBy: data['claimedBy'] as String?,
      completedBy: data['completedBy'] as String?,
      completedByName: data['completedByName'] as String?,
      completionId: data['completionId'] as String?,
    );
  }

  @override
  Map<String, dynamic> encode(HomeTask record) => {
    'id': record.id,
    'title': record.title,
    'dueAt': record.timing == null
        ? null
        : Timestamp.fromDate(record.timing!.dueDate),
    'done': record.done,
    'completedAt': record.completedAt == null
        ? null
        : Timestamp.fromDate(record.completedAt!),
    'completedBy': record.completedBy,
    'completedByName': record.completedByName,
    'completionId': record.completionId,
    'assignedTo': record.assignedTo,
    'claimedBy': record.claimedBy,
    'repetition': record.timing?.repetition?.name,
    'nextTaskId': record.nextTaskId,
    'previousTaskId': record.previousTaskId,
    'rotationMemberIds': record.rotationMemberIds,
    'rotationIndex': record.rotationIndex,
  };
  @override
  Map<String, dynamic> write(HomeTask record, HomeTask? previous) => {
    ...encode(record),
    if (record.done && previous?.done != true)
      'completedAt': FieldValue.serverTimestamp(),
  };
  @override
  void validate(List<HomeTask> records) => SharedTaskRules.validate(records);
}
