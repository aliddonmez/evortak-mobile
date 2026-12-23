import '../../../core/presentation/record_page.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../application/task_view_model.dart';
import '../domain/home_task.dart';
import '../domain/task_rules.dart';
import 'task_rotation_picker.dart';

class TaskEditor extends StatefulWidget {
  const TaskEditor({super.key, required this.model, this.task});
  final TaskViewModel model;
  final HomeTask? task;
  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late bool _dated;
  late DateTime _due;
  TaskRepeat? _repeat;
  String? _assignee;
  List<String>? _order;
  int? _rotationIndex;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.task?.title)
      ..addListener(() => setState(() {}));
    _dated = widget.task?.timing != null;
    _due = widget.task?.timing?.dueDate ?? DateTime.now();
    _repeat = widget.task?.timing?.repetition;
    _assignee = widget.task?.assignedTo;
    _order = widget.task?.rotationMemberIds;
    _rotationIndex = widget.task?.rotationIndex;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    var selection = _due;
    final result = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (context) => Container(
        height: 340,
        color: SwiftPalette(context).groupedCard,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(
                  onPressed: () => Navigator.pop(context, selection),
                  child: const Text('Tamam'),
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  initialDateTime: _due,
                  use24hFormat: true,
                  onDateTimeChanged: (date) => selection = date,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (result != null && mounted) setState(() => _due = result);
  }

  Future<void> _pickRepeat() async {
    final result = await showCupertinoModalPopup<String>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Tekrar'),
        actions: [
          for (final entry in {
            'none': 'Tek sefer',
            'daily': 'Her gün',
            'weekly': 'Her hafta',
          }.entries)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context, entry.key),
              child: Text(entry.value),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _repeat = result == 'none' ? null : TaskRepeat.values.byName(result);
        if (_repeat == null) {
          _order = null;
          _rotationIndex = null;
        }
      });
    }
  }

  // P-EV-19.4: nullable selection; cancellation retains the original value.
  Future<void> _pickAssignee() async {
    final selected = await showCupertinoModalPopup<String>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Görev sorumlusu'),
        actions: [
          if (_order == null)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context, ''),
              child: const Text('Sorumlu yok'),
            ),
          for (final member in widget.model.members.entries.where(
            (e) => _order == null || _order!.contains(e.key),
          ))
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
    );
    if (selected != null && mounted) {
      setState(() {
        _assignee = selected.isEmpty ? null : selected;
        if (_order != null) _rotationIndex = _order!.indexOf(selected);
      });
    }
  }

  Future<void> _pickRotation() async {
    final result = await pickTaskRotation(
      context,
      widget.model.members,
      _order,
    );
    if (result == null || !mounted) return;
    setState(() {
      if (result.isEmpty) {
        _order = null;
        _rotationIndex = null;
        // P-EV-24.2: explicit disable also removes a departed assignee in this unsaved form.
        if (!widget.model.members.containsKey(_assignee)) _assignee = null;
      } else {
        if (!TaskRules.sameOrder(result, _order)) {
          _assignee = result.first;
          _rotationIndex = 0;
        }
        _order = List.of(result);
      }
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final saved = await widget.model.saveTask(
      id: widget.task?.id,
      title: _title.text,
      timing: _dated ? TaskTiming(_due, _repeat) : null,
      assignedTo: widget.model.isShared ? _assignee : null,
      updateAssignee: widget.model.isShared,
      expected: widget.task,
      rotationMemberIds: _order,
      rotationIndex: _rotationIndex,
      updateRotation: widget.model.isShared,
    );
    if (saved && mounted) Navigator.pop(context);
  }

  Widget _row(String title, Widget trailing, {VoidCallback? onTap}) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 17))),
          const SizedBox(width: 10),
          Flexible(child: trailing),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final palette = SwiftPalette(context);
    return ListenableBuilder(
      listenable: widget.model,
      builder: (context, _) => Scaffold(
        backgroundColor: palette.grouped,
        appBar: RecordEditorHeader(
          title: widget.task == null ? 'Yeni görev' : 'Görevi düzenle',
          saveLabel: widget.task == null ? 'Ekle' : 'Kaydet',
          cancelLabel: widget.model.awaitingServer ? 'Kapat' : 'Vazgeç',
          onCancel: widget.model.busy && !widget.model.awaitingServer
              ? null
              : () => Navigator.pop(context),
          onSave:
              widget.model.busy ||
                  widget.model.pendingWrites ||
                  _title.text.trim().isEmpty ||
                  _title.text.length > 500
              ? null
              : _save,
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.task != null &&
                        widget.model.unavailableMemberNotice(widget.task!) !=
                            null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          '${widget.model.unavailableMemberNotice(widget.task!)}${widget.task!.rotationMemberIds == null ? '' : ' İki üye kalmadıysa dönüşümlü sırayı kapatıp sorumlu seçebilirsin.'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: CupertinoColors.systemRed,
                          ),
                        ),
                      ),
                    GroupedSection(
                      children: [
                        TextFormField(
                          controller: _title,
                          maxLength: 500,
                          enabled: !widget.model.busy,
                          style: const TextStyle(fontSize: 17),
                          decoration: const InputDecoration(
                            hintText: 'Görev adı',
                            contentPadding: EdgeInsets.all(16),
                            counterText: '',
                          ),
                          validator: (value) {
                            try {
                              TaskRules.validateTitle(value ?? '');
                              return null;
                            } on FormatException catch (error) {
                              return error.message;
                            }
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Tarih ve saat belirle',
                                  style: TextStyle(fontSize: 17),
                                ),
                              ),
                              CupertinoSwitch(
                                value: _dated,
                                onChanged: widget.model.busy
                                    ? null
                                    : (value) => setState(() {
                                        _dated = value;
                                        if (!value) {
                                          _repeat = null;
                                          _order = null;
                                          _rotationIndex = null;
                                        }
                                      }),
                              ),
                            ],
                          ),
                        ),
                        if (_dated) ...[
                          _row(
                            'Ne zaman?',
                            Text(
                              taskDateLabel(context, _due),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 15,
                                color: palette.accent,
                              ),
                            ),
                            onTap: widget.model.busy ? null : _pickDate,
                          ),
                          _row(
                            'Tekrar',
                            Text(
                              _repeat == null
                                  ? 'Tek sefer'
                                  : _repeat == TaskRepeat.daily
                                  ? 'Her gün'
                                  : 'Her hafta',
                              style: TextStyle(
                                fontSize: 17,
                                color: palette.accent,
                              ),
                            ),
                            onTap: widget.model.busy ? null : _pickRepeat,
                          ),
                        ],
                      ],
                    ),
                    if (_dated)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Text(
                          _repeat == null
                              ? 'Hatırlatma tercihini Bugün ekranındaki zil simgesinden yönetebilirsin.'
                              : 'Tamamlayınca sonraki tarih oluşturulur. Hatırlatma tercihini Bugün ekranındaki zil simgesinden yönetebilirsin.',
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.secondary,
                          ),
                        ),
                      ),
                    GroupedSection(
                      children: [
                        _row(
                          'Alan',
                          Text(
                            widget.model.isShared ? 'Evimiz' : 'Bana özel',
                            style: TextStyle(
                              fontSize: 17,
                              color: palette.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (widget.model.isShared)
                      GroupedSection(
                        children: [
                          _row(
                            'Sorumlu',
                            Text(
                              widget.model.memberLabel(_assignee),
                              style: TextStyle(
                                fontSize: 17,
                                color: palette.accent,
                              ),
                            ),
                            onTap:
                                widget.model.busy || widget.model.pendingWrites
                                ? null
                                : _pickAssignee,
                          ),
                          if (_dated && _repeat != null)
                            _row(
                              'Dönüşümlü sıra',
                              Text(
                                _order == null
                                    ? 'Kapalı'
                                    : '${_order!.length} kişi',
                                style: TextStyle(
                                  fontSize: 17,
                                  color: palette.accent,
                                ),
                              ),
                              onTap:
                                  widget.model.busy ||
                                      widget.model.pendingWrites
                                  ? null
                                  : _pickRotation,
                            ),
                        ],
                      ),
                    RecordConnectionNotice(model: widget.model),
                    if (!widget.model.awaitingServer &&
                        widget.model.syncMessage != null)
                      Text(widget.model.syncMessage!),
                    if (widget.model.error != null)
                      Text(
                        widget.model.error!,
                        style: const TextStyle(
                          color: CupertinoColors.systemRed,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String taskDateLabel(BuildContext context, DateTime date) {
  final l = MaterialLocalizations.of(context);
  return '${l.formatMediumDate(date)} · ${l.formatTimeOfDay(TimeOfDay.fromDateTime(date), alwaysUse24HourFormat: true)}';
}
