import 'package:flutter/cupertino.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/presentation/detail_widgets.dart';
import '../../../app/swift_style.dart';
import '../application/receipt_view_model.dart';
import '../domain/expense_receipt.dart';
import 'document_viewer_page.dart';

// P-EV-45.3 — no Firebase/file paths or authorization business logic in the view.
class ReceiptPanel extends StatefulWidget {
  const ReceiptPanel({
    super.key,
    required this.repository,
    required this.creatorUID,
    this.picker,
    this.startPicker = false,
    this.documentPicker,
  });
  final Future<ExpenseDocument?> Function(DocumentSelectionSource)?
  documentPicker;
  final bool startPicker;
  final ReceiptRepository repository;
  final String creatorUID;
  final Future<ReceiptImage?> Function()? picker;
  @override
  State<ReceiptPanel> createState() => _ReceiptPanelState();
}

class _ReceiptPanelState extends State<ReceiptPanel> {
  late final model = ReceiptViewModel(widget.repository, pick: _pick);
  Uint8List? _renderedImage;
  @override
  void initState() {
    super.initState();
    model.addListener(_clearOldImage);
    _start();
  }

  Future<ReceiptImage?> _pick() async {
    final picker = widget.documentPicker;
    if (picker == null) return widget.picker?.call();
    final source = await showModalBottomSheet<DocumentSelectionSource>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Belge ekle',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Fotoğraflardan seç'),
                  subtitle: const Text('Fiş veya fatura görseli'),
                  onTap: () =>
                      Navigator.pop(c, DocumentSelectionSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.folder_open_rounded),
                  title: const Text('Dosyalardan seç'),
                  subtitle: const Text('PDF, JPEG veya PNG'),
                  onTap: () => Navigator.pop(c, DocumentSelectionSource.files),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(c),
                  child: const Text('Vazgeç'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (source == null || !mounted || !model.active) return null;
    return picker(source);
  }

  Future<void> _open() async {
    await model.open();
    if (mounted && model.active && model.error == null && model.image != null) {
      await Navigator.push<void>(
        context,
        MaterialPageRoute(builder: (_) => DocumentViewerPage(model: model)),
      );
    }
  }

  Future<void> _start() async {
    await model.load();
    // P-EV-46.2: once per new route, only after a successful saved expense.
    if (mounted &&
        widget.startPicker &&
        model.active &&
        model.receipt == null &&
        model.error == null &&
        !widget.repository.readOnly &&
        widget.repository.userID == widget.creatorUID) {
      await model.add();
    }
  }

  void _clearOldImage() {
    if (!identical(_renderedImage, model.image)) {
      final old = _renderedImage;
      if (old != null) MemoryImage(old).evict();
      _renderedImage = model.image;
    }
  }

  @override
  void dispose() {
    model.removeListener(_clearOldImage);
    final old = _renderedImage;
    if (old != null) MemoryImage(old).evict();
    _renderedImage = null;
    model.dispose();
    super.dispose();
  }

  // P-EV-48.1 / AC-48.1/2: match the app's destructive confirmation sheet.
  Future<void> _remove() async {
    final yes = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        title: const Text('Belge kaldırılsın mı?'),
        message: const Text(
          'Yalnız belge kaldırılır. Masraf ve ödeme geçmişi korunur. Harcanan yükleme bütçesi iade edilmez.',
        ),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Belgeyi kaldır'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (yes == true && mounted && model.active) await model.remove();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      if (!model.active) {
        return const DetailNote(
          'Hesap veya ev erişimi değişti. Belge kapatıldı.',
        );
      }
      final r = model.receipt,
          editable =
              !widget.repository.readOnly &&
              widget.repository.userID == widget.creatorUID;
      final enabled = !model.busy && !model.loading;
      final p = SwiftPalette(context);
      final ready = r?.status == ReceiptStatus.ready;
      return Container(
        key: const ValueKey('receipt-card'),
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Color.alphaBlend(p.accent.withValues(alpha: .045), p.card),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: p.accent.withValues(alpha: .28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.soft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    ready
                        ? (r?.contentType == 'application/pdf'
                              ? Icons.picture_as_pdf_rounded
                              : Icons.description_outlined)
                        : Icons.note_add_outlined,
                    color: p.accent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Belge',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        ready
                            ? 'Masrafın belgesi burada'
                            : 'Masrafına belge ekle',
                        style: TextStyle(color: p.secondary, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Belgeyi yenile',
                  onPressed: enabled ? model.load : null,
                  icon: const Icon(Icons.refresh_rounded),
                ),
                if (editable && r != null)
                  PopupMenuButton<String>(
                    tooltip: 'Belge seçenekleri',
                    // P-EV-48.1 v1.2 / AC-48.5: one quiet surface, full touch target.
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    color: p.card,
                    surfaceTintColor: Colors.transparent,
                    menuPadding: const EdgeInsets.symmetric(vertical: 4),
                    elevation: 3,
                    shadowColor: Colors.black.withValues(alpha: .12),
                    enabled: enabled,
                    onSelected: (value) {
                      if (value == 'remove') _remove();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'remove',
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.trash,
                              size: 18,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                'Belgeyi kaldır',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    icon: const Icon(Icons.more_horiz),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (model.busy || model.loading) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 12),
              Text(
                model.loading
                    ? 'Belge kontrol ediliyor…'
                    : 'Belge işlemi sürüyor…',
              ),
            ],
            if (model.error != null) ...[
              Text(
                model.error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: enabled ? model.load : null,
                icon: const Icon(Icons.refresh),
                label: const Text('Belgeyi yenile'),
              ),
            ] else if (!model.loading && r == null) ...[
              const Text(
                'Bu masrafa belge eklenmemiş.',
                style: TextStyle(height: 1.5),
              ),
              if (editable) ...[
                const SizedBox(height: 6),
                Text(
                  'JPEG, PNG veya PDF · En fazla 1 MB',
                  style: TextStyle(color: p.secondary, fontSize: 13),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: enabled ? model.add : null,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Belge ekle'),
                ),
              ],
            ] else if (ready) ...[
              FilledButton.icon(
                onPressed: enabled ? _open : null,
                icon: Icon(
                  r?.contentType == 'application/pdf'
                      ? Icons.picture_as_pdf_rounded
                      : Icons.open_in_full_rounded,
                ),
                label: const Text('Belgeyi görüntüle'),
              ),
            ] else if (!model.loading) ...[
              Text(
                r?.status == ReceiptStatus.deleting
                    ? 'Belge kaldırma işlemi henüz tamamlanmadı.'
                    : 'Yükleme henüz doğrulanmadı.',
                style: const TextStyle(height: 1.5),
              ),
              if (editable) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: enabled ? model.recover : null,
                  icon: const Icon(Icons.sync),
                  label: const Text('İşlemi tamamla'),
                ),
              ],
            ],
          ],
        ),
      );
    },
  );
}

// Owns exactly one repository across finance snapshot rebuilds.
class ExpenseReceiptPanel extends StatefulWidget {
  const ExpenseReceiptPanel({
    super.key,
    required this.source,
    required this.expenseID,
    required this.creatorUID,
    this.startPicker = false,
  });
  final bool startPicker;
  final ReceiptSource source;
  final String expenseID, creatorUID;
  @override
  State<ExpenseReceiptPanel> createState() => _ExpenseReceiptPanelState();
}

class _ExpenseReceiptPanelState extends State<ExpenseReceiptPanel> {
  late final repository = widget.source.receiptRepository(widget.expenseID);
  @override
  Widget build(BuildContext context) => ReceiptPanel(
    repository: repository,
    creatorUID: widget.creatorUID,
    picker: widget.source.pickReceipt,
    startPicker: widget.startPicker,
    documentPicker: widget.source is DocumentPickerSource
        ? (widget.source as DocumentPickerSource).pickDocument
        : null,
  );
}

// P-EV-46.3: keep one subscription through finance list rebuilds, no images.
class ReceiptBadges extends StatefulWidget {
  const ReceiptBadges({super.key, required this.source, required this.builder});
  final ReceiptBadgeSource source;
  final Widget Function(Set<String>) builder;
  @override
  State<ReceiptBadges> createState() => _ReceiptBadgesState();
}

class _ReceiptBadgesState extends State<ReceiptBadges> {
  late final stream = widget.source.watchReceiptExpenseIDs();
  @override
  Widget build(BuildContext context) => StreamBuilder<Set<String>>(
    stream: stream,
    builder: (_, snapshot) => widget.builder(
      snapshot.hasError ? const {} : snapshot.data ?? const {},
    ),
  );
}
