import '../../receipts/domain/expense_receipt.dart';
import '../../receipts/presentation/receipt_panel.dart';

import 'package:flutter/material.dart';

import '../domain/home_archive.dart';
import '../application/home_archive_view_model.dart';

// P-EV-41.4: separate read-only purpose; no routes to mutable source editors.
class HomeArchivePage extends StatefulWidget {
  const HomeArchivePage({super.key, required this.repository});
  final HomeArchiveRepository repository;
  @override
  State<HomeArchivePage> createState() => _HomeArchivePageState();
}

class _HomeArchivePageState extends State<HomeArchivePage> {
  late final model = HomeArchiveViewModel(widget.repository)..load();
  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('Ev arşivleri'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: model.busy
                ? null
                : () => model.selected == null
                      ? model.load()
                      : model.select(model.selected!, model.section),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Geçmiş kayıtlar yalnız görüntülenir. Arşivlemek onları silmez veya yeniden açmaz.',
            ),
            const SizedBox(height: 16),
            if (model.busy) const LinearProgressIndicator(),
            if (model.error != null)
              Text(
                model.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (!model.busy && model.error == null && model.archives.isEmpty)
              const Text('Henüz sana ait bir ev arşivi yok.'),
            for (final archive in model.archives)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(archive.name),
                subtitle: Text('Arşivlendi: ${archive.archivedAt.toLocal()}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => model.select(archive, ArchiveSection.tasks),
              ),
            if (model.selected != null) ...[
              const Divider(height: 32),
              Text(
                model.selected!.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ArchiveSection>(
                initialValue: model.section,
                key: ValueKey('${model.selected!.homeID}:${model.section}'),
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Geçmiş türü'),
                items: [
                  for (final s in ArchiveSection.values)
                    DropdownMenuItem(
                      value: s,
                      child: Text(_label(s), overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: model.busy
                    ? null
                    : (s) {
                        if (s != null) model.select(model.selected!, s);
                      },
              ),
              const SizedBox(height: 16),
              if (!model.busy && model.error == null && model.entries.isEmpty)
                const Text('Bu türde saklanan kayıt yok.'),
              for (final e in model.entries)
                Card(
                  elevation: 0,
                  child: ExpansionTile(
                    title: Text(e.title),
                    children: [
                      if (e.expenseID != null &&
                          widget.repository is ArchiveReceiptSource)
                        TextButton.icon(
                          icon: const Icon(Icons.receipt_long),
                          label: const Text('Belgeyi görüntüle'),
                          onPressed: () {
                            final repo =
                                (widget.repository as ArchiveReceiptSource)
                                    .archiveReceiptRepository(
                                      model.selected!.homeID,
                                      e.expenseID!,
                                    );
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              builder: (c) => SingleChildScrollView(
                                padding: const EdgeInsets.all(20),
                                child: ReceiptPanel(
                                  repository: repo,
                                  creatorUID: '',
                                ),
                              ),
                            );
                          },
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            e.details.join('\n'),
                            style: const TextStyle(height: 1.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    ),
  );
  String _label(ArchiveSection s) => const {
    ArchiveSection.tasks: 'Görevler',
    ArchiveSection.completions: 'Görev gerçekleşmeleri',
    ArchiveSection.shopping: 'Alışveriş',
    ArchiveSection.expenses: 'Masraflar ve ödemeler',
    ArchiveSection.templates: 'Fatura şablonları',
    ArchiveSection.transfers: 'Yönetici devirleri',
  }[s]!;
}
