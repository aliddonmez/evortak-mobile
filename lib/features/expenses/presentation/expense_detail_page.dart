import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../app/swift_style.dart';
import '../../household/application/household_view_model.dart';
import '../application/finance_view_model.dart';
import '../domain/finance_record.dart';
import '../domain/payment_ledger.dart';
import '../domain/expense_split.dart';
import 'expense_editor.dart';
import 'finance_lifecycle_panel.dart';

// P-EV-31.4: current VM snapshot, explicit confirmations and separate counterparty decisions.
class ExpenseDetailPage extends StatelessWidget {
  const ExpenseDetailPage({
    super.key,
    required this.model,
    required this.home,
    required this.id,
  });
  final FinanceViewModel model;
  final HouseholdViewModel home;
  final String id;
  Future<void> confirm(
    BuildContext context,
    String title,
    String message,
    Future<void> Function() action,
  ) async {
    final yes = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        title: Text(title),
        message: Text(message),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Onayla'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Vazgeç'),
        ),
      ),
    );
    if (yes == true && context.mounted && model.active) await action();
  }

  Future<void> report(BuildContext context, FinanceRecord r) async {
    final controller = TextEditingController(
      text: TryMoney.fromMinor(r.ledger(model.userId).reportableMinor).text,
    );
    final paymentId = const Uuid().v4();
    String? error;
    bool saving = false;
    await showCupertinoDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => CupertinoAlertDialog(
          title: const Text('Ödediğin tutarı bildir'),
          content: Column(
            children: [
              Text('${r.name(r.payer)} onaylayınca borcun azalacak.'),
              CupertinoTextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                placeholder: 'Tutar (TL)',
              ),
              if (error != null)
                Text(
                  error!,
                  style: const TextStyle(color: CupertinoColors.systemRed),
                ),
            ],
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: saving ? null : () => Navigator.pop(c),
              child: const Text('Vazgeç'),
            ),
            CupertinoDialogAction(
              onPressed: saving
                  ? null
                  : () async {
                      setState(() => saving = true);
                      final result = await model.execute(
                        'report',
                        record: r,
                        payload: {
                          'paymentId': paymentId,
                          'amount': controller.text,
                        },
                      );
                      if (!c.mounted) return;
                      if (result != null) {
                        Navigator.pop(c);
                      } else {
                        setState(() {
                          saving = false;
                          error = model.error;
                        });
                      }
                    },
              child: Text(saving ? 'Bekleniyor…' : 'Onaya gönder'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Widget _button(String label, VoidCallback action) => Align(
    alignment: Alignment.centerLeft,
    child: CupertinoButton(
      onPressed: model.busy ? null : action,
      child: Text(label),
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([model, home]),
    builder: (context, _) {
      final r = model.active ? model.find(id) : null;
      if (r == null || home.household == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Masraf')),
          body: const Center(
            child: Text('Masraf veya ev alanı değişti. Güncel listeye dön.'),
          ),
        );
      }
      final me = model.userId;
      return Scaffold(
        appBar: AppBar(title: const Text('Masraf ayrıntısı')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                r.title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                r.draft
                    ? 'Yeni dönem tutarı bekleniyor'
                    : TryMoney.fromMinor(r.total).label,
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 12),
              Text(
                'Kategori: ${r.data['category']}\nÖdeyen / ödeyecek kişi: ${r.name(r.payer)}\nOluşturan: ${r.name(r.creator)}\n${r.cancelled
                    ? 'İptal edildi'
                    : r.paid
                    ? 'Kuruma ödendi — kişi payları ayrı'
                    : 'Kuruma henüz ödenmedi — üye borcu oluşmadı'}',
                style: const TextStyle(height: 1.6),
              ),
              if (r.due != null)
                Text('Vade: ${r.due!.day}.${r.due!.month}.${r.due!.year}'),
              if (r.monthly)
                const Text(
                  'Aylık fatura — yeni tutar girilmeden borç oluşmaz.',
                ),
              if (model.busy) const LinearProgressIndicator(),
              if (model.migrationMessage != null) Text(model.migrationMessage!),
              if (model.error != null)
                Text(
                  model.error!,
                  style: const TextStyle(color: CupertinoColors.systemRed),
                ),
              if (model.lifecycleRepository != null &&
                  r.creator == me &&
                  r.monthly)
                _button('Aylık şablonu yönet', () async {
                  final t = await model.templateFor(r);
                  if (context.mounted && t != null) {
                    await editBillTemplate(context, model, home, t);
                  }
                }),
              if (model.lifecycleRepository != null && r.storageVersion != 2)
                _button(
                  'Eski finans kaydını güvenle hazırla',
                  () => model.migrate(r),
                ),
              if (model.migrationMessage != null &&
                  model.migrationExpenseID == r.id)
                TextButton(
                  onPressed: () => model.migrate(r, abort: true),
                  child: const Text('Geçişi durdur — eski kaydı koru'),
                ),
              if (!r.cancelled) ...[
                if (r.creator == me && r.canChange)
                  _button(
                    r.draft ? 'Dönem tutarını gir' : 'Masrafı düzenle',
                    () => Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ExpenseEditor(model: model, home: home, record: r),
                      ),
                    ),
                  ),
                if (r.creator == me && r.canChange)
                  _button(
                    'Masrafı iptal et',
                    () => confirm(
                      context,
                      'Masraf iptal edilsin mi?',
                      'Paylar kapanır; geçmiş silinmez.',
                      () async {
                        await model.execute('cancel', record: r);
                      },
                    ),
                  ),
                if (!r.paid && !r.draft && r.payer == me)
                  _button(
                    'Kuruma ödendi olarak kaydet',
                    () => confirm(context, 'Kuruma ödendi mi?', 'Bu işlem kişi paylarını açar; üyelerin sana ödeme yaptığını göstermez.', () async {
                      await model.execute('billPaid', record: r);
                    }),
                  ),
                if (r.monthly && !r.draft && r.creator == me)
                  _button('Sonraki ayı hazırla', () async {
                    final next = await model.nextPeriod(r);
                    if (context.mounted && next != null) {
                      if (next.draft) {
                        Navigator.push<String>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExpenseEditor(
                              model: model,
                              home: home,
                              record: next,
                            ),
                          ),
                        );
                      } else {
                        Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExpenseDetailPage(
                              model: model,
                              home: home,
                              id: next.id,
                            ),
                          ),
                        );
                      }
                    }
                  }),
              ],
              const SizedBox(height: 20),
              GroupedSection(
                title: 'Kişilere düşen pay',
                children: [
                  for (final uid in r.participants)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${r.name(uid)} — ${TryMoney.fromMinor(r.amounts('shares')[uid]!).label}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            r.cancelled
                                ? 'Gider iptal edildi'
                                : uid == r.payer
                                ? 'Kendi payı'
                                : !r.paid
                                ? 'Faturanın kuruma ödenmesi bekleniyor'
                                : 'Kalan: ${TryMoney.fromMinor(r.ledger(uid).remainingMinor).label} · Onay bekleyen: ${TryMoney.fromMinor(r.ledger(uid).pendingMinor).label}',
                          ),
                          if (!r.cancelled &&
                              r.paid &&
                              uid == me &&
                              uid != r.payer &&
                              r.ledger(uid).reportableMinor > 0)
                            _button(
                              'Ödedim — onaya gönder',
                              () => report(context, r),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
              const Text(
                'Ödemeler ve düzeltmeler',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              if (r.payments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Henüz ödeme bildirimi yok.'),
                ),
              for (final p in r.payments)
                GroupedSection(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${r.name(p.debtorId)} → ${r.name(p.creditorId)} · ${p.amount.label}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(switch (p.status) {
                            PaymentStatus.pending => 'Onay bekliyor',
                            PaymentStatus.approved => 'Onaylandı',
                            PaymentStatus.rejected => 'Reddedildi',
                            PaymentStatus.withdrawn => 'Gönderen geri çekti',
                            PaymentStatus.reversed =>
                              'Karşılıklı onayla geri alındı',
                          }),
                          if (p.reversal == ReversalStatus.pending)
                            Text(
                              '${r.name(p.reversalRequestedBy!)} geri alma istedi. Karşı tarafın kararı bekleniyor.',
                            ),
                          if (p.status == PaymentStatus.pending &&
                              me == p.creditorId) ...[
                            _button(
                              'Ödemeyi onayla',
                              () => confirm(
                                context,
                                'Ödeme onaylansın mı?',
                                'Onay sonrası bu tutar borçtan düşer.',
                                () async {
                                  await model.execute(
                                    'approve',
                                    record: r,
                                    payload: {
                                      'paymentId': p.id,
                                      'paymentRevision': p.revision,
                                    },
                                  );
                                },
                              ),
                            ),
                            _button(
                              'Ödemeyi reddet',
                              () => confirm(
                                context,
                                'Ödeme reddedilsin mi?',
                                'Borç değişmez.',
                                () async {
                                  await model.execute(
                                    'reject',
                                    record: r,
                                    payload: {
                                      'paymentId': p.id,
                                      'paymentRevision': p.revision,
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                          if (p.status == PaymentStatus.pending &&
                              me == p.debtorId)
                            _button(
                              'Bildirimi geri çek',
                              () => confirm(
                                context,
                                'Bildirim geri çekilsin mi?',
                                'Borç değişmez; bekleyen tutar serbest kalır.',
                                () async {
                                  await model.execute(
                                    'withdraw',
                                    record: r,
                                    payload: {
                                      'paymentId': p.id,
                                      'paymentRevision': p.revision,
                                    },
                                  );
                                },
                              ),
                            ),
                          if (p.status == PaymentStatus.approved &&
                              p.reversal != ReversalStatus.pending &&
                              [p.debtorId, p.creditorId].contains(me))
                            _button(
                              'Ödeme için geri alma iste',
                              () => confirm(context, 'Geri alma istensin mi?', 'Karşı taraf kabul ederse bu ödeme borca geri eklenir. Doğru tutarı sonra yeniden bildirebilirsin.', () async {
                                await model.execute(
                                  'requestReversal',
                                  record: r,
                                  payload: {
                                    'paymentId': p.id,
                                    'paymentRevision': p.revision,
                                  },
                                );
                              }),
                            ),
                          if (p.reversal == ReversalStatus.pending &&
                              me != p.reversalRequestedBy &&
                              [p.debtorId, p.creditorId].contains(me)) ...[
                            _button(
                              'Geri almayı kabul et',
                              () => confirm(
                                context,
                                'Geri alma kabul edilsin mi?',
                                'Onaylı ödeme iptal olur ve borç geri açılır.',
                                () async {
                                  await model.execute(
                                    'acceptReversal',
                                    record: r,
                                    payload: {
                                      'paymentId': p.id,
                                      'paymentRevision': p.revision,
                                    },
                                  );
                                },
                              ),
                            ),
                            _button(
                              'Geri almayı reddet',
                              () => confirm(
                                context,
                                'Geri alma reddedilsin mi?',
                                'Mevcut onaylı ödeme korunur.',
                                () async {
                                  await model.execute(
                                    'rejectReversal',
                                    record: r,
                                    payload: {
                                      'paymentId': p.id,
                                      'paymentRevision': p.revision,
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              const Text(
                'İşlem geçmişi',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              for (final e in r.history.reversed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    '${r.name(e['actor'])} · ${_kind(e['kind'])}\n${DateTime.fromMillisecondsSinceEpoch(e['at']).toLocal()}',
                  ),
                ),
              FinanceLifecyclePanel(model: model, home: home, expenseID: r.id),
              const SizedBox(height: 20),
              const Text(
                'Fiş yükleme şimdilik kapalı. Kayıtlı ödemeler para transferi değildir.',
              ),
            ],
          ),
        ),
      );
    },
  );
  String _kind(String kind) =>
      const {
        'create': 'Gider eklendi',
        'edit': 'Gider düzenlendi',
        'cancel': 'Gider iptal edildi',
        'billPaid': 'Kuruma ödeme kaydedildi',
        'prepare': 'Yeni fatura dönemi hazırlandı',
        'report': 'Ödeme bildirildi',
        'approve': 'Ödeme onaylandı',
        'reject': 'Ödeme reddedildi',
        'withdraw': 'Bildirim geri çekildi',
        'requestReversal': 'Geri alma istendi',
        'acceptReversal': 'Geri alma kabul edildi',
        'rejectReversal': 'Geri alma reddedildi',
      }[kind] ??
      kind;
}
