import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../household/application/household_view_model.dart';
import '../application/finance_view_model.dart';
import '../domain/expense_split.dart';
import 'expense_editor.dart';
import 'expense_detail_page.dart';

class FinancePanel extends StatelessWidget {
  const FinancePanel({super.key, required this.model, required this.home});
  final FinanceViewModel model;
  final HouseholdViewModel home;
  String _money(BigInt cents) =>
      '${cents ~/ BigInt.from(100)},${(cents % BigInt.from(100)).toString().padLeft(2, '0')} TL';
  @override
  Widget build(BuildContext context) => ListenableBuilder(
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
          CupertinoButton.filled(
            onPressed: model.busy
                ? null
                : () => Navigator.push<String>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpenseEditor(model: model, home: home),
                    ),
                  ),
            child: const Text('Masraf ekle'),
          ),
          const SizedBox(height: 20),
          if (model.error != null)
            Text(
              model.error!,
              style: const TextStyle(color: CupertinoColors.systemRed),
            ),
          if (model.loading) const LinearProgressIndicator(),
          CupertinoButton(
            onPressed: model.loading ? null : model.refresh,
            child: const Text('Masrafları yenile'),
          ),
          if (model.loaded) ...[
            GroupedSection(
              title: 'Kalan kişi payların',
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Borcun: ${_money(debt)}\nAlacağın: ${_money(credit)}\nBekleyen ödeme onaylanmadan bakiye azalmaz.',
                    style: const TextStyle(height: 1.6),
                  ),
                ),
              ],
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
                  padding: const EdgeInsets.all(18),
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
                        Text(
                          r.title,
                          style: TextStyle(
                            color: SwiftPalette(context).accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          r.cancelled
                              ? 'İptal edildi — geçmiş korunuyor'
                              : r.draft
                              ? 'Yeni dönem tutarı bekleniyor'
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
          const SizedBox(height: 16),
          const Text(
            'Ödeme kayıtları ev halkının beyanıdır. Uygulama para transferi yapmaz. Fiş yükleme şimdilik kapalı.',
          ),
        ],
      );
    },
  );
}
