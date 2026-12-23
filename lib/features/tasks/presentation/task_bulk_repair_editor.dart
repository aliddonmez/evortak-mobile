import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../../core/presentation/record_page.dart';
import '../application/task_view_model.dart';

// P-EV-27.2: preview UI contains no assignment/rotation algorithm or SDK calls.
class TaskBulkRepairEditor extends StatefulWidget {
  const TaskBulkRepairEditor({
    super.key,
    required this.model,
    required this.isCurrent,
    this.scope,
  });
  final TaskViewModel model;
  final bool Function() isCurrent;
  final Listenable? scope;
  @override
  State<TaskBulkRepairEditor> createState() => _TaskBulkRepairEditorState();
}

class _TaskBulkRepairEditorState extends State<TaskBulkRepairEditor> {
  TaskRepairPreview? _preview;
  String? _target;
  String? _error;
  bool _applying = false;
  @override
  void initState() {
    super.initState();
    _target = widget.model.actorId;
    _makePreview();
    widget.model.addListener(_changed);
    widget.scope?.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _makePreview() {
    _error = null;
    try {
      _preview = widget.model.previewDepartedTasks(_target ?? '');
    } on FormatException catch (error) {
      _preview = null;
      _error = error.message;
    }
  }

  Future<void> _pickTarget() async {
    if (!widget.isCurrent()) return;
    final selected = await showCupertinoModalPopup<String>(
      context: context,
      builder: (context) => ListenableBuilder(
        listenable: widget.scope ?? widget.model,
        builder: (context, _) => !widget.isCurrent()
            ? CupertinoActionSheet(
                title: const Text('Hesap veya ev değişti.'),
                cancelButton: CupertinoActionSheetAction(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kapat'),
                ),
              )
            : CupertinoActionSheet(
                title: const Text('Yeni sorumlu'),
                actions: [
                  for (final member in widget.model.members.entries)
                    CupertinoActionSheetAction(
                      onPressed: () => Navigator.pop(context, member.key),
                      child: Text(member.value),
                    ),
                ],
                cancelButton: CupertinoActionSheetAction(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Vazgeç'),
                ),
              ),
      ),
    );
    if (selected != null && mounted && widget.isCurrent()) {
      setState(() {
        _target = selected;
        _makePreview();
      });
    }
  }

  Future<void> _apply() async {
    final preview = _preview;
    if (!widget.isCurrent() || _applying || preview == null) return;
    setState(() {
      _applying = true;
      _error = null;
    });
    final saved = await widget.model.applyDepartedTaskRepair(preview);
    if (!mounted) return;
    if (saved && widget.isCurrent()) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _applying = false;
      _error =
          widget.model.error ??
          'Toplu düzenleme tamamlanamadı. Güncel önizlemeyi kontrol et.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final current = widget.isCurrent();
    final preview = _preview;
    final fresh =
        current && preview != null && model.repairPreviewCurrent(preview);
    final canApply =
        fresh &&
        preview.plan.changes.isNotEmpty &&
        !model.busy &&
        !model.pendingWrites &&
        !_applying;
    return Scaffold(
      backgroundColor: SwiftPalette(context).grouped,
      appBar: RecordEditorHeader(
        title: 'Toplu düzenle',
        saveLabel: 'Uygula',
        cancelLabel: _applying ? 'Kapat' : 'Vazgeç',
        onCancel: () => Navigator.pop(context, false),
        onSave: canApply ? _apply : null,
      ),
      body: !current
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Hesap veya ev değişti. Formu kapatıp güncel evinden yeniden aç.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Ayrılan üyelerin görevlerini toplu düzenle',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Aktif sorumlular korunur. Sırada en az iki kişi kalırsa sıra izlenir; daha az kişi kalırsa dönüşüm kapanır. Ayrılan sorumlu için aşağıdaki kişi kullanılır.',
                ),
                CupertinoButton(
                  alignment: Alignment.centerLeft,
                  onPressed: model.busy || _applying ? null : _pickTarget,
                  child: Text('Yeni sorumlu: ${model.memberLabel(_target)}'),
                ),
                if (preview != null)
                  Text(
                    '${preview.plan.changes.length} açık görev etkilenecek.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                if (!_applying && !fresh) ...[
                  const Text(
                    'Görevler veya üyelik değişmiş olabilir. Uygulamadan önce önizlemeyi yenile.',
                  ),
                  CupertinoButton(
                    onPressed: model.busy ? null : () => setState(_makePreview),
                    child: const Text('Önizlemeyi yenile'),
                  ),
                ],
                if (_applying)
                  const Text(
                    'Paket gönderiliyor. Kapatmak başlayan işlemi iptal etmez.',
                  ),
                RecordConnectionNotice(model: model),
                if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(color: CupertinoColors.systemRed),
                  ),
                for (final change in preview?.plan.changes ?? [])
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: GroupedSection(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                change.before.title,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Sorumlu: ${model.memberLabel(change.before.assignedTo)} → ${model.memberLabel(change.after.assignedTo)}',
                              ),
                              Text(
                                change.after.rotationMemberIds == null
                                    ? 'Dönüşümlü sıra: kapalı'
                                    : 'Yeni sıra: ${change.after.rotationMemberIds!.map(model.memberLabel).join(' → ')}',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    widget.model.removeListener(_changed);
    widget.scope?.removeListener(_changed);
    super.dispose();
  }
}
