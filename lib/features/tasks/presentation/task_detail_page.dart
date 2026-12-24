import '../../../core/presentation/detail_widgets.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../../core/presentation/record_page.dart';
import '../application/task_view_model.dart';
import '../application/task_detail_view_model.dart';
import '../domain/home_task.dart';
import '../domain/task_completion.dart';
import 'task_editor.dart';

// P-EV-34.4: existing task actions plus independently preserved historical facts.
class TaskDetailPage extends StatefulWidget {
  const TaskDetailPage({
    super.key,
    required this.tasks,
    required this.taskId,
    required this.isCurrent,
    this.scope,
  });
  final TaskViewModel tasks;
  final String? taskId;
  final bool Function() isCurrent;
  final Listenable? scope;
  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  late final TaskDetailViewModel detail;
  TaskViewModel get tasks => widget.tasks;
  @override
  void initState() {
    super.initState();
    detail = TaskDetailViewModel(
      tasks,
      taskId: widget.taskId,
      isCurrent: widget.isCurrent,
    );
    widget.scope?.addListener(detail.scopeChanged);
    detail.start();
  }

  @override
  void dispose() {
    widget.scope?.removeListener(detail.scopeChanged);
    detail.dispose();
    super.dispose();
  }

  String date(DateTime? value) {
    if (value == null) return 'Sunucu onayı bekleniyor';
    final d = value.toLocal();
    return '${d.day}.${d.month}.${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  Future<void> act(Future<bool> Function() operation) async {
    if (!detail.available || tasks.busy || tasks.pendingWrites) return;
    final ok = await operation();
    if (!ok && mounted && detail.current && tasks.error != null) {
      await showCupertinoDialog<void>(
        context: context,
        builder: (c) => CupertinoAlertDialog(
          title: const Text('İşlem tamamlanamadı'),
          content: Text(tasks.error!),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(c),
              child: const Text('Tamam'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> edit(HomeTask task) async {
    if (!detail.available) return;
    await showRecordEditor<void>(context, TaskEditor(model: tasks, task: task));
  }

  Future<void> remove(HomeTask task) async {
    if (await confirmDelete(context, task.title) && mounted && detail.current) {
      await act(() => tasks.delete(task.id, expected: task));
    }
  }

  Widget button(
    String text,
    VoidCallback onTap, {
    bool destructive = false,
    bool primary = false,
  }) => DetailAction(
    label: text,
    primary: primary,
    destructive: destructive,
    onPressed: !detail.available || tasks.busy || tasks.pendingWrites
        ? null
        : onTap,
  );
  Widget section(String title, List<Widget> children) => DetailCard(
    title: title,
    children: [
      for (final child in children)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 16, height: 1.5),
            child: child,
          ),
        ),
    ],
  );
  Widget history(TaskCompletion event, {bool browse = false}) {
    final d = event.data;
    return section(event.title, [
      Text(
        'Yapan: ${event.completedByName ?? tasks.memberLabel(event.completedBy)}',
      ),
      if (event.completedByName == null)
        const Text('Tamamlamadaki ad ayrıca kaydedilmemiş.'),
      Text('Tamamlanma: ${date(event.completedAt)}'),
      Text(
        'O zamanki sorumlu: ${tasks.memberLabel(d['assignedTo'] as String?)}',
      ),
      Text(
        'O zamanki üstlenen: ${d['claimedBy'] == null ? 'Kimse' : tasks.memberLabel(d['claimedBy'] as String)}',
      ),
      if (d['repetition'] != null)
        Text('Tekrar: ${d['repetition'] == 'daily' ? 'Her gün' : 'Her hafta'}'),
      if (d['rotationMemberIds'] != null)
        Text(
          'O zamanki sıra: ${(d['rotationMemberIds'] as List).cast<String>().map(tasks.memberLabel).join(' → ')}',
        ),
      const Text(
        'Başlık ve yapan adı kayıttaki haliyle; diğer üye adları güncel evden gösterilir.',
      ),
      if (event.undone)
        Text(
          'Geri alındı: ${date(event.undoneAt)} · ${tasks.memberLabel(event.undoneBy)}',
        ),
      if (browse)
        TextButton(
          onPressed: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => TaskDetailPage(
                tasks: tasks,
                taskId: event.taskId,
                isCurrent: widget.isCurrent,
                scope: widget.scope,
              ),
            ),
          ),
          child: const Text('Görev ayrıntısını aç'),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: detail,
    builder: (context, _) {
      final palette = SwiftPalette(context);
      final task = detail.task;
      final browse = widget.taskId == null;
      return Scaffold(
        backgroundColor: palette.grouped,
        appBar: AppBar(
          title: Text(browse ? 'Görev geçmişi' : 'Görev ayrıntısı'),
        ),
        body: SafeArea(
          child: !detail.available
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          !detail.current
                              ? 'Bu görev alanı artık açık değil. Geri dönüp güncel hesabını ve evini seç.'
                              : tasks.error ?? 'Görevler yükleniyor veya erişim doğrulanıyor.',
                        ),
                        if (detail.current)
                          TextButton(
                            onPressed: tasks.load,
                            child: const Text('Görevleri yeniden dene'),
                          ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await tasks.load();
                    await detail.refresh();
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (tasks.showProgress || detail.refreshing)
                        const LinearProgressIndicator(),
                      RecordConnectionNotice(model: tasks),
                      if (!browse && task != null) ...[
                        DetailHeader(
                          title: task.title,
                          eyebrow: task.personal
                              ? 'Kişisel görev'
                              : 'Evimiz görevi',
                          status: task.done ? 'Tamamlandı' : 'Bekliyor',
                          icon: CupertinoIcons.check_mark_circled,
                        ),
                        button(
                          task.done ? 'Tamamlamayı geri al' : 'Görevi tamamla',
                          () =>
                              act(() => tasks.toggle(task.id, expected: task)),
                          primary: true,
                        ),
                        const SizedBox(height: 16),
                        DetailCard(
                          title: 'Sorumluluk',
                          children: [
                            DetailFact(
                              label: 'Sorumlu',
                              value: tasks.memberLabel(task.assignedTo),
                              icon: CupertinoIcons.person,
                            ),
                            DetailFact(
                              label: 'Üstlenen',
                              value: task.claimedBy == null
                                  ? 'Kimse'
                                  : tasks.memberLabel(task.claimedBy),
                              icon: CupertinoIcons.hand_raised,
                            ),
                            if (task.done)
                              DetailFact(
                                label: 'Yapan',
                                value: task.personal
                                    ? 'Sen'
                                    : task.completedByName ??
                                          tasks.memberLabel(task.completedBy),
                                icon: CupertinoIcons.check_mark_circled,
                              ),
                            if (task.done)
                              DetailFact(
                                label: 'Tamamlanma',
                                value: task.personal && task.completedAt == null
                                    ? 'Zaman kaydedilmemiş'
                                    : date(task.completedAt),
                                icon: CupertinoIcons.clock,
                              ),
                          ],
                        ),
                        DetailCard(
                          title: 'Takvim ve tekrar',
                          children: [
                            DetailFact(
                              label: 'Vade',
                              value: task.timing == null
                                  ? 'Vade yok'
                                  : date(task.timing!.dueDate),
                              icon: CupertinoIcons.calendar,
                            ),
                            DetailFact(
                              label: 'Tekrar',
                              value: task.timing?.repetition == null
                                  ? 'Tekrar yok'
                                  : task.timing!.repetition == TaskRepeat.daily
                                  ? 'Her gün'
                                  : 'Her hafta',
                              icon: CupertinoIcons.repeat,
                            ),
                            if (task.rotationMemberIds != null)
                              DetailFact(
                                label: 'Sıra',
                                value: task.rotationMemberIds!
                                    .map(tasks.memberLabel)
                                    .join(' → '),
                                icon: CupertinoIcons.person_2,
                              ),
                            if (tasks.unavailableMemberNotice(task)
                                case final notice?)
                              Text(
                                notice,
                                style: const TextStyle(
                                  color: CupertinoColors.systemRed,
                                  height: 1.5,
                                ),
                              ),
                          ],
                        ),
                        section('Görev işlemleri', [
                          if (!task.done)
                            button('Görevi düzenle', () => edit(task)),
                          if (tasks.isShared &&
                              !task.done &&
                              (task.claimedBy == null ||
                                  task.claimedBy == tasks.actorId))
                            button(
                              task.claimedBy == null
                                  ? 'Ben üstleniyorum'
                                  : 'Üstlenmeyi bırak',
                              () => act(
                                () => task.claimedBy == null
                                    ? tasks.claim(task.id)
                                    : tasks.release(task.id),
                              ),
                            ),
                          button(
                            'Görevi sil',
                            () => remove(task),
                            destructive: true,
                          ),
                        ]),
                      ],
                      if (!browse && task == null)
                        section('Görev listede yok', [
                          const Text(
                            'Görev silinmiş veya artık listede değil. Saklanan gerçekleşme geçmişi aşağıda korunur.',
                          ),
                        ]),
                      if (!detail.cloudHistory)
                        section('Yerel kayıt', [
                          const Text(
                            'Kişisel görevlerde ayrı sunucu gerçekleşme geçmişi tutulmuyor. Yalnız mevcut kayıttaki gerçek bilgiler gösterilir.',
                          ),
                        ])
                      else ...[
                        if (browse)
                          const Text(
                            'Evdeki son 100 gerçekleşme. Bir kaydı açınca o görevin bütün saklanan geçmişi gösterilir.',
                          ),
                        if (detail.fromCache)
                          const Text(
                            'Geçmişin cihazdaki son kopyası gösteriliyor; sunucudan doğrulanması bekleniyor.',
                          ),
                        if (detail.pending)
                          const Text(
                            'Geçmiş işlemi cihazda bekliyor. Sunucu onayı henüz gelmedi.',
                          ),
                        if (!detail.loaded && detail.error == null)
                          const Center(child: CupertinoActivityIndicator()),
                        if (detail.error case final message?)
                          section('Geçmiş okunamadı', [
                            Text(message),
                            TextButton(
                              onPressed: detail.refresh,
                              child: const Text('Geçmişi yeniden dene'),
                            ),
                          ]),
                        if (detail.loaded && detail.events.isEmpty)
                          section('Gerçekleşme geçmişi', [
                            Text(
                              task?.done == true && task?.completionId == null
                                  ? 'Bu eski tamamlamanın ayrı geçmiş kaydı tutulmamış. Mevcut tamamlanma bilgisi yukarıdadır; geçmiş uydurulmaz.'
                                  : 'Henüz kaydedilmiş gerçekleşme yok. Yeni tamamlamalar burada görünecek.',
                            ),
                          ]),
                        if (detail.loaded)
                          ...detail.events.map(
                            (e) => history(e, browse: browse),
                          ),
                      ],
                    ],
                  ),
                ),
        ),
      );
    },
  );
}
