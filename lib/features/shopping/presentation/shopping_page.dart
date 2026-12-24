import '../../../core/presentation/experience_widgets.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../../app/shared_shopping_workspace.dart';
import '../../../core/presentation/record_page.dart';
import '../application/shopping_view_model.dart';
import '../domain/shopping_item.dart';

// P-EV-17.4: preserve the personal UI while selecting a separate household model.
class ShoppingPage extends StatefulWidget {
  const ShoppingPage({
    super.key,
    required this.model,
    this.signedIn = false,
    this.shared,
  });
  final bool signedIn;
  final ShoppingViewModel model;
  final SharedShoppingWorkspace? shared;
  @override
  State<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends State<ShoppingPage> {
  WorkArea _area = WorkArea.personal;
  ShoppingViewModel get model =>
      personal ? widget.model : widget.shared?.model ?? widget.model;
  bool get available => personal || widget.shared?.model != null;
  bool get personal => _area == WorkArea.personal;
  Future<void> _edit([ShoppingItem? item]) async {
    final editing = model;
    editing.clearError();
    await showRecordEditor<void>(
      context,
      ShoppingEditor(model: editing, item: item, shared: !personal),
      compact: true,
    );
    if (mounted && identical(editing, model)) editing.clearError();
  }

  Widget _actions(ShoppingItem item) => RecordActions(
    label: '${item.name} işlemleri',
    enabled: !model.busy && !model.pendingWrites,
    icon: Icon(
      CupertinoIcons.ellipsis_circle,
      color: SwiftPalette(context).accent,
      size: 22,
    ),
    onSelected: (value) async {
      if (value == 'edit') {
        _edit(item);
        return;
      }
      final target = model;
      if (await confirmDelete(context, item.name) &&
          mounted &&
          identical(target, model)) {
        await target.delete(item.id);
      }
    },
  );

  Widget _details(ShoppingItem item) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        item.name,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      if (model.isShared && item.claimedBy != null)
        Text(
          'Üstlenen: ${model.memberLabel(item.claimedBy!)}',
          style: TextStyle(
            fontSize: 13,
            color: SwiftPalette(context).secondary,
          ),
        ),
      const SizedBox(height: 4),
      Text(
        item.quantity,
        style: TextStyle(fontSize: 15, color: SwiftPalette(context).secondary),
      ),
    ],
  );

  Widget _row(ShoppingItem item) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _itemRow(item),
      if (model.isShared &&
          !item.purchased &&
          (item.claimedBy == null || item.claimedBy == model.actorId))
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: model.busy || model.pendingWrites
                ? null
                : () => item.claimedBy == null
                      ? model.claim(item.id)
                      : model.release(item.id),
            child: Text(
              item.claimedBy == null ? 'Ben üstleniyorum' : 'Üstlenmeyi bırak',
            ),
          ),
        ),
    ],
  );

  Widget _itemRow(ShoppingItem item) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
    child: item.purchased
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _details(item)),
                  _actions(item),
                ],
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 8),
                onPressed: (model.busy || model.pendingWrites)
                    ? null
                    : () => model.setPurchased(item.id, false),
                child: Semantics(
                  label: '${item.name} yeniden listeye ekle',
                  child: const Text(
                    'Yine lazım / İşareti geri al',
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: Semantics(
                  label: '${item.name} alındı',
                  button: true,
                  child: InkWell(
                    onTap: (model.busy || model.pendingWrites)
                        ? null
                        : () => model.setPurchased(item.id, true),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.circle,
                            size: 23,
                            color: SwiftPalette(context).accent,
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _details(item)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _actions(item),
            ],
          ),
  );

  @override
  Widget build(BuildContext context) => widget.shared == null
      ? _build(context)
      : ListenableBuilder(
          listenable: widget.shared!,
          builder: (context, _) => _build(context),
        );

  Widget _build(BuildContext context) {
    final palette = SwiftPalette(context);
    return RecordPage<ShoppingItem>(
      model: model,
      recoveryAction: personal
          ? null
          : CupertinoButton(
              onPressed: () => setState(() => _area = WorkArea.personal),
              child: const Text('Kişisel alanıma dön'),
            ),
      backgroundColor: palette.grouped,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      appBar: AppBar(
        toolbarHeight: 44,
        actions: [
          ListenableBuilder(
            listenable: model,
            builder: (context, _) => IconButton(
              tooltip: 'Ürün ekle',
              onPressed:
                  available &&
                      model.loaded &&
                      !model.busy &&
                      !model.pendingWrites
                  ? () => _edit()
                  : null,
              icon: const Icon(CupertinoIcons.plus, size: 26),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      content: () => [
        const PageIntro(
          title: 'Alışveriş',
          subtitle: 'Eksikleri ekle, aldıklarını işaretle.',
        ),
        AreaPicker(
          value: _area,
          onChanged: (value) => setState(() => _area = value),
        ),
        const SizedBox(height: 16),
        if (available) ...[
          ListSummary(
            title: model.needed.isEmpty
                ? 'Listen tamam.'
                : 'Bir sonraki alışveriş için',
            pending: model.needed.length,
            completed: model.purchased.length,
            pendingLabel: 'alınacak',
            completedLabel: 'alınan',
          ),
          const SizedBox(height: 20),
        ],
        if (!personal && available) ...[
          Text(
            (model.awaitingServer ? null : model.syncMessage) ??
                'Evindeki üyelerle ortak liste.',
            style: TextStyle(fontSize: 13, color: palette.secondary),
          ),
          const SizedBox(height: 16),
        ],
        if (available) ...[
          GroupedSection(
            title: 'Alınacaklar',
            children: [
              if (model.needed.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Listen boş. İhtiyaçlarını ekleyebilir veya geçmişten ‘Yine lazım’ diyebilirsin.',
                    style: TextStyle(fontSize: 17, color: palette.secondary),
                  ),
                ),
              for (final item in model.needed) _row(item),
            ],
          ),
          GroupedSection(
            title: 'Daha önce alınanlar',
            children: [
              if (model.purchased.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Aldığın ürünler burada görünecek.',
                    style: TextStyle(fontSize: 17, color: palette.secondary),
                  ),
                ),
              for (final item in model.purchased) _row(item),
            ],
          ),
        ] else
          GroupedSection(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.shared?.notice ??
                      'Ortak liste için giriş yapıp bir eve katıl.',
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
        const SizedBox(height: 8),
        GroupedSection(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  personal
                      ? 'Liste bu cihazda saklanır.'
                      : 'Ortak liste yalnız güncel ev üyelerine açıktır.',
                  style: TextStyle(fontSize: 13, color: palette.secondary),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  !personal
                      ? 'Kişisel listen bu alana otomatik aktarılmaz.'
                      : widget.signedIn
                      ? 'Bu hesabın kişisel listesi bu cihazda ayrı saklanır. Bulut eşitleme henüz yok.'
                      : 'Girişsiz alışveriş listesi yalnız bu cihazda saklanır.',
                  style: TextStyle(fontSize: 13, color: palette.secondary),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ShoppingEditor extends StatefulWidget {
  const ShoppingEditor({
    super.key,
    required this.model,
    this.item,
    this.shared = false,
  });
  final ShoppingViewModel model;
  final ShoppingItem? item;
  final bool shared;
  @override
  State<ShoppingEditor> createState() => _ShoppingEditorState();
}

class _ShoppingEditorState extends State<ShoppingEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name)
    ..addListener(_changed);
  late final _quantity = TextEditingController(
    text: widget.item?.quantity ?? '1 adet',
  )..addListener(_changed);
  void _changed() => setState(() {});
  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _name.text.length <= 500 &&
      _quantity.text.trim().isNotEmpty &&
      _quantity.text.length <= 200;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final saved = await widget.model.saveItem(
      id: widget.item?.id,
      name: _name.text,
      quantity: _quantity.text,
      expected: widget.item,
    );
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) => Scaffold(
      backgroundColor: SwiftPalette(context).grouped,
      appBar: RecordEditorHeader(
        title: widget.item == null ? 'Ürün ekle' : 'Ürünü düzenle',
        saveLabel: widget.item == null ? 'Ekle' : 'Kaydet',
        cancelLabel: widget.model.awaitingServer ? 'Kapat' : 'Vazgeç',
        onCancel: widget.model.busy && !widget.model.awaitingServer
            ? null
            : () => Navigator.pop(context),
        onSave: widget.model.busy || widget.model.pendingWrites || !_valid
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
                  GroupedSection(
                    children: [
                      TextFormField(
                        controller: _name,
                        maxLength: 500,
                        enabled: !widget.model.busy,
                        style: const TextStyle(fontSize: 17),
                        decoration: const InputDecoration(
                          hintText: 'Ürün adı',
                          contentPadding: EdgeInsets.all(16),
                          counterText: '',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Ürün adını yaz.'
                            : null,
                      ),
                      TextFormField(
                        controller: _quantity,
                        maxLength: 200,
                        enabled: !widget.model.busy,
                        style: const TextStyle(fontSize: 17),
                        decoration: const InputDecoration(
                          hintText: 'Miktar (ör. 2 litre)',
                          contentPadding: EdgeInsets.all(16),
                          counterText: '',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Miktarı yaz.'
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Text('Alan', style: TextStyle(fontSize: 17)),
                            Spacer(),
                            Text(
                              widget.shared ? 'Evimiz' : 'Bana özel',
                              style: TextStyle(
                                fontSize: 17,
                                color: CupertinoColors.secondaryLabel,
                              ),
                            ),
                          ],
                        ),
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
                      style: const TextStyle(color: CupertinoColors.systemRed),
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
