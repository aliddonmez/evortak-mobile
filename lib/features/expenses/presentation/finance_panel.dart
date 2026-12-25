import '../../receipts/domain/expense_receipt.dart';
import '../../receipts/presentation/receipt_panel.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../household/application/household_view_model.dart';
import '../application/finance_view_model.dart';
import '../domain/expense_split.dart';
import 'expense_editor.dart';
import 'expense_detail_page.dart';
import 'finance_lifecycle_panel.dart';

class FinancePanel extends StatelessWidget {
  const FinancePanel({super.key, required this.model, required this.home});
  final FinanceViewModel model;
  final HouseholdViewModel home;
  String _money(BigInt cents) =>
      '${cents ~/ BigInt.from(100)},${(cents % BigInt.from(100)).toString().padLeft(2, '0')} TL';
  void _create(BuildContext context) {
    final homeID = home.household?.id;
    Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseEditor(
          model: model,
          home: home,
          onReceiptRequested: (id) {
            if (context.mounted &&
                model.active &&
                home.household?.id == homeID &&
                home.household?.memberIds.contains(model.userId) == true) {
              Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => ExpenseDetailPage(
                    model: model,
                    home: home,
                    id: id,
                    startReceiptPicker: true,
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => model.repository is ReceiptBadgeSource
      ? ReceiptBadges(
          key: ObjectKey(model.repository),
          source: model.repository as ReceiptBadgeSource,
          builder: (ids) => _content(context, ids),
        )
      : _content(context, const {});
  Widget _content(
    BuildContext context,
    Set<String> receiptIDs,
  ) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      if (!model.active) return const SizedBox.shrink();
      final records = List.of(model.records)
        ..sort(
          (a, b) => (b.history.first['at'] as int).compareTo(
            a.history.first['at'] as int,
          ),
        );
      var debt = BigInt.zero, credit = BigInt.zero;
      for (final r in records.where(
        (r) => r.paid && !r.cancelled && !r.draft,
      )) {
        for (final uid in r.participants.where((uid) => uid != r.payer)) {
          final amount = BigInt.from(r.ledger(uid).remainingMinor);
          if (uid == model.userId) debt += amount;
          if (r.payer == model.userId) credit += amount;
        }
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Masrafların',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Masrafları yenile',
                onPressed: model.loading ? null : model.refresh,
                icon: const Icon(CupertinoIcons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CupertinoButton.filled(
            onPressed: model.busy ? null : () => _create(context),
            child: const Text('Masraf ekle'),
          ),
          const SizedBox(height: 20),
          if (model.error != null)
            Text(
              model.error!,
              style: const TextStyle(color: CupertinoColors.systemRed),
            ),
          if (model.loading) const LinearProgressIndicator(),
          if (model.loaded) ...[
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: SwiftPalette(context).card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _balance(context, 'Borcun', _money(debt)),
                  const Divider(height: 28),
                  _balance(context, 'Alacağın', _money(credit)),
                  const SizedBox(height: 12),
                  Text(
                    'Bekleyen ödemeler onaylanınca bakiyene yansır.',
                    style: TextStyle(
                      fontSize: 13,
                      color: SwiftPalette(context).secondary,
                    ),
                  ),
                ],
              ),
            ),
            const Text(
              'Giderler ve faturalar',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (records.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Henüz kayıtlı masraf yok.'),
              ),
            for (final r in records)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CupertinoButton(
                  padding: const EdgeInsets.all(16),
                  color: SwiftPalette(context).card,
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ExpenseDetailPage(model: model, home: home, id: r.id),
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                r.title,
                                style: TextStyle(
                                  color: SwiftPalette(context).accent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            if (receiptIDs.contains(r.id)) ...[
                              const SizedBox(width: 10),
                              Semantics(
                                label: 'Bu masrafta belge var',
                                child: Tooltip(
                                  message: 'Belge eklendi',
                                  child: Icon(
                                    Icons.attach_file_rounded,
                                    size: 22,
                                    color: SwiftPalette(context).accent,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          r.cancelled
                              ? 'İptal edildi'
                              : r.draft
                              ? 'Tutar bekleniyor'
                              : '${TryMoney.fromMinor(r.total).label} · ${r.paid ? 'Kuruma ödendi' : 'Henüz ödenmedi'}',
                          style: TextStyle(
                            color: SwiftPalette(context).secondary,
                          ),
                        ),
                        if (r.due != null)
                          Text(
                            'Vade: ${r.due!.day}.${r.due!.month}.${r.due!.year}',
                            style: TextStyle(
                              color: SwiftPalette(context).secondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ] else if (!model.loading)
            const Text('Masraflar henüz yüklenemedi; yeniden dene.'),
          FinanceLifecyclePanel(model: model, home: home),
          const SizedBox(height: 16),
          const Text(
            'Ödeme kayıtları ev halkının beyanıdır. Uygulama para transferi yapmaz. Belgeyi masraf ayrıntısından ekleyebilirsin.',
          ),
        ],
      );
    },
  );
  Widget _balance(BuildContext context, String label, String amount) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 14, color: SwiftPalette(context).secondary),
      ),
      const SizedBox(height: 4),
      Text(
        amount,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
      ),
    ],
  );
}
