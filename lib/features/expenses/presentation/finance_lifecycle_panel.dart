import '../../../app/swift_style.dart';
import '../../../core/presentation/detail_widgets.dart';
import '../../../core/presentation/sheet_choice_field.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../application/finance_view_model.dart';
import '../domain/finance_lifecycle.dart';
import '../domain/expense_split.dart';
import '../../household/application/household_view_model.dart';
import 'expense_detail_page.dart';

// P-EV-39.4/5: forms contain no Firebase or monetary transition rules.
Future<void> editBillTemplate(
  BuildContext context,
  FinanceViewModel model,
  HouseholdViewModel home,
  BillTemplate original,
) async {
  final title = TextEditingController(text: original.title);
  final anchor = TextEditingController(text: '${original.anchor}');
  var payer = original.payer;
  var category = original.data['category'] as String;
  var enabled = original.active;
  var saving = false;
  String? error;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.viewInsetsOf(c).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Aylık fatura şablonu',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              const Text(
                'Değişiklik yalnız sonraki hazırlanacak ayı etkiler. Eski gider, borç ve alarm değişmez.',
              ),
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: title,
                placeholder: 'Şablon başlığı',
                maxLength: 500,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: [
                  for (final k in [
                    'Market',
                    'Aidat',
                    'Elektrik',
                    'Su',
                    'Doğalgaz',
                    'İnternet',
                    'Diğer',
                  ])
                    DropdownMenuItem(value: k, child: Text(k)),
                ],
                onChanged: saving ? null : (v) => set(() => category = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: home.household?.memberIds.contains(payer) == true
                    ? payer
                    : null,
                hint: const Text('Güncel ödeyen seç'),
                isExpanded: true,
                items: [
                  for (final id in home.household?.memberIds ?? <String>[])
                    DropdownMenuItem(
                      value: id,
                      child: Text(
                        home.members
                                .where((m) => m.id == id)
                                .firstOrNull
                                ?.displayName ??
                            'Ev üyesi',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: saving ? null : (v) => set(() => payer = v!),
              ),
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: anchor,
                placeholder: 'Asıl vade günü (1–31)',
                keyboardType: TextInputType.number,
              ),
              Row(
                children: [
                  const Expanded(child: Text('Gelecek dönemlere devam et')),
                  CupertinoSwitch(
                    value: enabled,
                    onChanged: saving ? null : (v) => set(() => enabled = v),
                  ),
                ],
              ),
              if (error != null)
                Text(
                  error!,
                  style: const TextStyle(color: CupertinoColors.systemRed),
                ),
              CupertinoButton.filled(
                onPressed: saving
                    ? null
                    : () async {
                        final day = int.tryParse(anchor.text);
                        if (day == null ||
                            day < 1 ||
                            day > 31 ||
                            title.text.trim().isEmpty) {
                          set(
                            () => error =
                                'Başlık ve 1–31 arasında vade günü gir.',
                          );
                          return;
                        }
                        set(() => saving = true);
                        final ok = await model.saveTemplate(original, {
                          'title': title.text.trim(),
                          'category': category,
                          'payer': payer,
                          'anchor': day,
                          'active': enabled,
                        });
                        if (!c.mounted) return;
                        if (ok) {
                          Navigator.pop(c);
                        } else {
                          set(() {
                            saving = false;
                            error = model.error;
                          });
                        }
                      },
                child: Text(saving ? 'Bekleniyor…' : 'Kaydet'),
              ),
              CupertinoButton(
                onPressed: saving ? null : () => Navigator.pop(c),
                child: const Text('Vazgeç'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  title.dispose();
  anchor.dispose();
}

class FinanceLifecyclePanel extends StatelessWidget {
  const FinanceLifecyclePanel({
    super.key,
    required this.model,
    required this.home,
    this.expenseID,
  });
  final FinanceViewModel model;
  final HouseholdViewModel home;
  final String? expenseID;
  String name(String id) =>
      home.members.where((m) => m.id == id).firstOrNull?.displayName ??
      'Eski ev üyesi';
  Widget recordLink(BuildContext c, String id) => DetailAction(
    label: 'İlgili masrafı aç',
    onPressed: () => Navigator.push<void>(
      c,
      MaterialPageRoute(
        builder: (_) => ExpenseDetailPage(model: model, home: home, id: id),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (model.lifecycleRepository == null) return const SizedBox.shrink();
    final f = model.lifecycle;
    final payments = f.payments
        .where((p) => expenseID == null || p.expenseID == expenseID)
        .toList();
    final corrections = f.corrections
        .where((p) => expenseID == null || p.expenseID == expenseID)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        if (model.migrationMessage != null) ...[
          Text(model.migrationMessage!),
          const LinearProgressIndicator(),
        ],
        if (expenseID == null) ...[
          const Text(
            'Aylık fatura şablonları',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          for (final t in f.templates)
            Card(
              elevation: 0,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${t.active ? 'Devam ediyor' : 'Durduruldu'} · Asıl vade günü: ${t.anchor}',
                    ),
                    Text('Ödeyen: ${name(t.payer)}'),
                    if (t.creator == model.userId)
                      TextButton(
                        onPressed: model.busy
                            ? null
                            : () => editBillTemplate(context, model, home, t),
                        child: const Text('Şablonu düzenle / durdur'),
                      ),
                    if (t.creator == model.userId && t.active)
                      TextButton(
                        onPressed: model.busy
                            ? null
                            : () async {
                                await model.prepareTemplate(t);
                              },
                        child: const Text('Sonraki ayı boş hazırla'),
                      ),
                  ],
                ),
              ),
            ),
          if (f.templates.isEmpty)
            const Text('Aylık faturaların şablonları burada görünür.'),
          const SizedBox(height: 20),
          const Text(
            'Ödeme geçmişi',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _filter(context, 'Kişi', model.partyFilter, const {
            'all': 'Herkes',
            'debtor': 'Borçlu olduğum',
            'creditor': 'Alacaklı olduğum',
            'requester': 'İstediğim düzeltmeler',
            'counterparty': 'Karar vereceğim düzeltmeler',
          }, (v) => model.refreshLifecycle(party: v)),
          const SizedBox(height: 12),
          _filter(context, 'Durum', model.statusFilter, const {
            'all': 'Tüm durumlar',
            'pending': 'Bekleyen',
            'approved': 'Onaylı',
            'rejected': 'Reddedilen',
            'withdrawn': 'Geri çekilen',
            'accepted': 'Düzeltmesi kabul edilen',
          }, (v) => model.refreshLifecycle(status: v)),
        ],
        if (model.lifecycleLoading) const LinearProgressIndicator(),
        if (model.lifecycleError != null)
          Text(
            model.lifecycleError!,
            style: const TextStyle(color: CupertinoColors.systemRed),
          ),
        TextButton(
          onPressed: model.lifecycleLoading
              ? null
              : () => model.refreshLifecycle(
                  party: expenseID == null ? null : 'all',
                  status: expenseID == null ? null : 'all',
                ),
          child: const Text('Ödeme geçmişini yenile'),
        ),
        if (expenseID == null)
          for (final p in payments)
            Card(
              elevation: 0,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${name(p.payment['debtor'])} → ${name(p.payment['creditor'])} · ${TryMoney.fromMinor(p.payment['amount']).label}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        _status(p.payment['status']),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: SwiftPalette(context).accent,
                        ),
                      ),
                    ),
                    recordLink(context, p.expenseID),
                  ],
                ),
              ),
            ),
        if (expenseID != null || corrections.isNotEmpty)
          const Text(
            'Düzeltmeler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        for (final c in corrections)
          Card(
            elevation: 0,
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${name(c.data['requester'])} → ${name(c.data['counterparty'])}',
                  ),
                  Text(_status(c.data['status'])),
                  Text(
                    'İstek: ${DateTime.fromMillisecondsSinceEpoch(c.data['createdAt']).toLocal()}',
                  ),
                  if (c.data['legacy'] == true)
                    const Text(
                      'Eski işlem geçmişinden korunmuş istemci zamanı.',
                    ),
                  if (expenseID == null) recordLink(context, c.expenseID),
                ],
              ),
            ),
          ),
        if (payments.isEmpty && corrections.isEmpty)
          const Text('Bu seçimde kayıt yok.'),
      ],
    );
  }

  Widget _filter(
    BuildContext context,
    String label,
    String value,
    Map<String, String> choices,
    ValueChanged<String> select,
  ) {
    final homeID = home.household?.id;
    return SheetChoiceField(
      label: label,
      value: value,
      choices: choices,
      icon: label == 'Kişi'
          ? CupertinoIcons.person_2
          : CupertinoIcons.slider_horizontal_3,
      enabled: model.active && !model.lifecycleLoading,
      updates: Listenable.merge([model, home]),
      current: () => model.active && home.household?.id == homeID,
      onSelected: select,
    );
  }

  String _status(String s) =>
      {
        'pending': 'Onay bekliyor',
        'approved': 'Ödeme onaylandı',
        'rejected': 'Reddedildi',
        'withdrawn': 'Geri çekildi',
        'reversed': 'Ödeme geri alındı',
        'accepted': 'Düzeltme kabul edildi',
      }[s] ??
      s;
}
