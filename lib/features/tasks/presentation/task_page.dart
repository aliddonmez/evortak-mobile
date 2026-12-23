import '../../../app/notification_workspace.dart';
import '../../notifications/domain/notification_models.dart';
import '../../notifications/presentation/notification_entry.dart';
import '../../reminders/application/task_reminder_view_model.dart';
import '../../reminders/presentation/task_reminder_settings.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../../app/shared_task_workspace.dart';
import '../../../core/presentation/record_page.dart';
import '../application/task_view_model.dart';
import '../domain/home_task.dart';
import 'task_editor.dart';
import 'task_detail_page.dart';
import 'task_bulk_repair_editor.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({
    super.key,
    required this.model,
    this.signedIn = false,
    this.shared,
    this.reminders,
    this.notifications,
    this.onNotificationOpen,
  });
  final TaskReminderViewModel? reminders;
  final NotificationWorkspace? notifications;
  final Future<void> Function(BuildContext, InboxNotification)?
  onNotificationOpen;
  final bool signedIn;
  final TaskViewModel model;
  final SharedTaskWorkspace? shared;
  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  WorkArea _area = WorkArea.personal;
  TaskViewModel get model =>
      personal ? widget.model : widget.shared?.model ?? widget.model;
  bool get available => personal || widget.shared?.model != null;
  bool get personal => _area == WorkArea.personal;

  Future<void> _edit([HomeTask? task]) async {
    final target = model;
    target.clearError();
    await showRecordEditor<void>(
      context,
      TaskEditor(model: target, task: task),
    );
    if (mounted && identical(target, model)) target.clearError();
  }

  Future<void> _detail([HomeTask? task]) async {
    final target = model;
    final wasPersonal = personal;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetailPage(
          tasks: target,
          taskId: task?.id,
          scope: widget.shared,
          isCurrent: () =>
              mounted &&
              available &&
              personal == wasPersonal &&
              identical(target, model),
        ),
      ),
    );
  }

  Future<void> _bulkRepair() async {
    final target = model;
    target.clearError();
    await showRecordEditor<bool>(
      context,
      TaskBulkRepairEditor(
        model: target,
        scope: widget.shared,
        isCurrent: () =>
            mounted && !personal && available && identical(model, target),
      ),
    );
    if (mounted && identical(target, model)) target.clearError();
  }

  Future<void> _perform(Future<bool> Function() operation) async {
    final target = model;
    final success = await operation();
    if (success || !mounted || !identical(target, model)) return;
    final message = model.error;
    if (message == null) return;
    model.clearError();
    await showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('İşlem tamamlanamadı'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _reminders() {
    final reminders = widget.reminders;
    if (reminders == null) return;
    showRecordEditor<void>(context, TaskReminderSettings(model: reminders));
  }

  Widget _card(HomeTask task, SwiftPalette palette) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: palette.card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: palette.accent.withValues(alpha: 0.08)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: task.done
                    ? '${task.title} tamamlamayı geri al'
                    : '${task.title} tamamla',
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: (model.busy || model.pendingWrites)
                      ? null
                      : () => _perform(() => model.toggle(task.id)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          task.done
                              ? CupertinoIcons.check_mark_circled_solid
                              : CupertinoIcons.circle,
                          color: palette.accent,
                          size: 27,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  decoration: task.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              if (model.isShared) ...[
                                const SizedBox(height: 7),
                                Text(
                                  'Sorumlu: ${model.memberLabel(task.assignedTo)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.secondary,
                                  ),
                                ),
                                if (task.rotationMemberIds != null)
                                  Text(
                                    'Sıra: ${task.rotationMemberIds!.map(model.memberLabel).join(' → ')}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: palette.secondary,
                                    ),
                                  ),
                                if (task.claimedBy != null)
                                  Text(
                                    'Üstlenen: ${model.memberLabel(task.claimedBy)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: palette.secondary,
                                    ),
                                  ),
                              ],
                              const SizedBox(height: 7),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    task.done
                                        ? CupertinoIcons.check_mark
                                        : CupertinoIcons.calendar,
                                    size: 13,
                                    color: palette.secondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      task.done
                                          ? (task.completedByName == null
                                                ? 'Tamamlandı'
                                                : 'Yapan: ${task.completedByName}')
                                          : _schedule(task),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: palette.secondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.soft.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: RecordActions(
                label: '${task.title} işlemleri',
                canEdit: !task.done,
                enabled: !model.busy && !model.pendingWrites,
                icon: Icon(
                  CupertinoIcons.ellipsis,
                  size: 20,
                  color: palette.secondary,
                ),
                onSelected: (value) async {
                  if (value == 'edit') {
                    _edit(task);
                    return;
                  }
                  final target = model;
                  if (await confirmDelete(context, task.title) &&
                      mounted &&
                      identical(target, model)) {
                    await _perform(() => target.delete(task.id));
                  }
                },
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _detail(task),
            child: const Text('Ayrıntılar'),
          ),
        ),
        // P-EV-24.2: repair is outside the completion tap region.
        if (model.unavailableMemberNotice(task) case final notice?)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notice,
                    style: const TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemRed,
                    ),
                  ),
                  TextButton(
                    onPressed: model.busy || model.pendingWrites
                        ? null
                        : () => _edit(task),
                    child: Text(model.unavailableMemberAction(task)),
                  ),
                ],
              ),
            ),
          ),
        // P-EV-19.4: a separate action; tapping claim never toggles completion.
        if (model.isShared &&
            !task.done &&
            (task.claimedBy == null || task.claimedBy == model.actorId))
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: model.busy || model.pendingWrites
                  ? null
                  : () => _perform(
                      () => task.claimedBy == null
                          ? model.claim(task.id)
                          : model.release(task.id),
                    ),
              child: Text(
                task.claimedBy == null
                    ? 'Ben üstleniyorum'
                    : 'Üstlenmeyi bırak',
              ),
            ),
          ),
      ],
    ),
  );

  String _schedule(HomeTask task) {
    final timing = task.timing;
    if (timing == null) return 'Tarih belirtilmedi';
    final repeat = timing.repetition == null
        ? ''
        : timing.repetition == TaskRepeat.daily
        ? ' · Her gün'
        : ' · Her hafta';
    return '${taskDateLabel(context, timing.dueDate)}$repeat';
  }

  @override
  Widget build(BuildContext context) => widget.shared == null
      ? _build(context)
      : ListenableBuilder(
          listenable: widget.shared!,
          builder: (context, _) => _build(context),
        );

  Widget _build(BuildContext context) {
    final palette = SwiftPalette(context);
    return RecordPage<HomeTask>(
      model: model,
      recoveryAction: personal
          ? null
          : CupertinoButton(
              onPressed: () => setState(() => _area = WorkArea.personal),
              child: const Text('Kişisel alanıma dön'),
            ),
      content: () => [
        Row(
          children: [
            Icon(
              personal ? CupertinoIcons.lock : CupertinoIcons.house,
              size: 13,
              color: palette.accent,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                personal ? 'KİŞİSEL ALANIN' : 'EV İŞLERİN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: palette.accent,
                ),
              ),
            ),
            if (widget.notifications != null)
              NotificationEntry(
                workspace: widget.notifications!,
                compact: true,
                reminders: widget.reminders,
                onUnavailable: _reminders,
                onOpen: widget.onNotificationOpen ?? (_, _) async {},
              )
            else
              IconButton(
                onPressed: _reminders,
                tooltip: 'Hatırlatma ayarları',
                style: IconButton.styleFrom(
                  backgroundColor: palette.card,
                  shape: const CircleBorder(),
                ),
                icon: Icon(
                  CupertinoIcons.bell,
                  color: palette.accent,
                  size: 21,
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Merhaba',
          style: TextStyle(
            fontFamily: '.SF Pro Display',
            fontSize: 34,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Küçük işler, daha rahat bir ev.',
          style: TextStyle(fontSize: 17, color: palette.secondary),
        ),
        const SizedBox(height: 24),
        AreaPicker(
          value: _area,
          onChanged: (value) => setState(() => _area = value),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(CupertinoIcons.bell, size: 13, color: palette.secondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Bu cihazda hatırlatmalar etkin değil.',
                style: TextStyle(fontSize: 13, color: palette.secondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: palette.soft,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      personal
                          ? 'Kendine biraz alan aç.'
                          : 'Bugünü birlikte kolaylaştıralım.',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      !available
                          ? 'Ortak görevler için evine bağlan.'
                          : model.pending.isEmpty
                          ? 'Bekleyen iş kalmadı.'
                          : '${model.pending.length} iş seni bekliyor.',
                      style: TextStyle(fontSize: 15, color: palette.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(CupertinoIcons.sun_max, size: 24, color: palette.accent),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (!personal && available) ...[
          Text(
            (model.awaitingServer ? null : model.syncMessage) ??
                'Evindeki üyelerle ortak görevler.',
            style: TextStyle(fontSize: 13, color: palette.secondary),
          ),
          if (model.departedTaskCount > 0)
            TextButton(
              onPressed: model.busy || model.pendingWrites ? null : _bulkRepair,
              child: const Text('Ayrılan üyelerin görevlerini toplu düzenle'),
            ),
          const SizedBox(height: 16),
        ],
        if (available) ...[
          ListSection(
            title: 'Bekleyen',
            empty: 'Bekleyen görevin yok.',
            children: [for (final task in model.pending) _card(task, palette)],
          ),
          ListSection(
            title: 'Tamamlanan',
            empty: 'Henüz tamamlanan görev yok.',
            children: [
              for (final task in model.completed) _card(task, palette),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: palette.accent,
              borderRadius: BorderRadius.circular(16),
              padding: const EdgeInsets.all(16),
              onPressed: model.busy || model.pendingWrites
                  ? null
                  : () => _edit(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.plus, color: palette.onAccent, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Yeni görev',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: palette.onAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else
          GroupedSection(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.shared?.notice ??
                      'Ortak görevler için giriş yapıp bir eve katıl.',
                ),
              ),
              if (widget.shared != null)
                CupertinoButton(
                  onPressed: widget.shared!.retry,
                  child: const Text('Yenile'),
                ),
              CupertinoButton(
                onPressed: () => setState(() => _area = WorkArea.personal),
                child: const Text('Kişisel alanıma dön'),
              ),
            ],
          ),
        if (available && !personal)
          TextButton(
            onPressed: () => _detail(),
            child: const Text('Görev geçmişi'),
          ),
        const SizedBox(height: 24),
        Text(
          personal
              ? 'Görevler bu cihazda saklanır.'
              : 'Ortak görevler yalnız güncel ev üyelerine açıktır.',
          style: TextStyle(fontSize: 12, color: palette.secondary),
        ),
        const SizedBox(height: 24),
        Text(
          !personal
              ? 'Kişisel görevlerin bu alana otomatik aktarılmaz.'
              : widget.signedIn
              ? 'Bu hesabın kişisel görevleri bu cihazda ayrı saklanır. Bulut eşitleme henüz yok.'
              : 'Girişsiz görevler yalnız bu cihazda saklanır.',
          style: TextStyle(fontSize: 12, color: palette.secondary),
        ),
      ],
    );
  }
}
