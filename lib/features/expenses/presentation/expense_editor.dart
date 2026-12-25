import '../../receipts/domain/expense_receipt.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../app/swift_style.dart';
import '../../household/application/household_view_model.dart';
import '../application/finance_view_model.dart';
import '../application/expense_planner_view_model.dart';
import '../domain/finance_engine.dart';
import '../domain/finance_record.dart';
import '../domain/expense_split.dart';

// P-EV-31.4: transient form values; all allocation and finance authority live outside widgets.
class ExpenseEditor extends StatefulWidget {
  const ExpenseEditor({
    super.key,
    required this.model,
    required this.home,
    this.record,
    this.onReceiptRequested,
  });
  final FinanceViewModel model;
  final HouseholdViewModel home;
  final FinanceRecord? record;
  final void Function(String expenseID)? onReceiptRequested;
  @override
  State<ExpenseEditor> createState() => _ExpenseEditorState();
}

class _ExpenseEditorState extends State<ExpenseEditor> {
  late final ExpensePlannerViewModel plan;
  late final TextEditingController title, amount;
  late final String id;
  String category = 'Market', payer = '';
  bool paid = true, monthly = false, addReceipt = false;
  DateTime? due;
  @override
  void initState() {
    super.initState();
    plan = ExpensePlannerViewModel(widget.home, maxParticipants: 12);
    id = widget.record?.id ?? const Uuid().v4();
    final r = widget.record;
    title = TextEditingController(text: r?.title ?? '');
    amount = TextEditingController(
      text: r == null || r.draft ? '' : TryMoney.fromMinor(r.total).text,
    );
    payer = r != null && plan.members.containsKey(r.payer)
        ? r.payer
        : widget.model.userId;
    if (r != null) {
      category = r.data['category'];
      paid = r.paid;
      monthly = r.monthly;
      due = r.due == null
          ? null
          : DateTime(r.due!.year, r.due!.month, r.due!.day);
      if (!r.draft) {
        for (final uid in plan.members.keys) {
          plan.select(uid, r.participants.contains(uid));
          plan.setCustom(
            uid,
            TryMoney.fromMinor(r.amounts('shares')[uid] ?? 0).text,
          );
        }
      }
      plan.setMode(
        r.data['split'] == 'custom'
            ? ExpenseSplitMode.custom
            : ExpenseSplitMode.equal,
      );
    }
    plan.setAmount(amount.text);
  }

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    plan.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    var next = due ?? DateTime.now();
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 330,
        color: SwiftPalette(context).groupedCard,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tamam'),
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: next,
                  minimumYear: 2000,
                  maximumYear: 2100,
                  onDateTimeChanged: (v) => next = v,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() => due = next);
  }

  Future<void> save() async {
    if (!plan.calculate()) return;
    final payload = <String, dynamic>{
      'title': title.text,
      'category': category,
      'payer': payer,
      'participants': plan.selected,
      'amount': amount.text,
      'split': plan.mode.name,
      'custom': {for (final uid in plan.selected) uid: plan.customAmount(uid)},
      'year': due?.year ?? 0,
      'month': due?.month ?? 0,
      'day': due?.day ?? 0,
      'monthly': monthly,
      'paid': paid && payer == widget.model.userId,
    };
    final result = await widget.model.execute(
      widget.record == null ? 'create' : 'edit',
      record: widget.record,
      expenseId: id,
      payload: payload,
    );
    if (mounted && result != null && widget.model.active) {
      final request = addReceipt && widget.record == null
          ? widget.onReceiptRequested
          : null;
      Navigator.pop(context, result.id);
      request?.call(result.id);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([plan, widget.model]),
    builder: (context, _) {
      final busy = widget.model.busy;
      final preview = plan.preview;
      return PopScope(
        canPop: !busy,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              widget.record == null ? 'Masraf ekle' : 'Masrafı düzenle',
            ),
            leading: IconButton(
              onPressed: busy ? null : () => Navigator.pop(context),
              icon: const Icon(CupertinoIcons.back),
            ),
          ),
          body: SafeArea(
            child: !plan.available
                ? const Center(
                    child: Text('Ev üyeliği değişti. Güncel evine dön.'),
                  )
                : AbsorbPointer(
                    absorbing: busy,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        TextField(
                          controller: title,
                          maxLength: 500,
                          decoration: const InputDecoration(
                            labelText: 'Açıklama',
                            hintText: 'Market alışverişi / elektrik faturası',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: category,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                          ),
                          items: FinanceEngine.categories
                              .map(
                                (c) =>
                                    DropdownMenuItem(value: c, child: Text(c)),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => category = v!),
                        ),
                        TextField(
                          controller: amount,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Toplam (TL)',
                            hintText: '100,00',
                          ),
                          onChanged: plan.setAmount,
                        ),
                        DropdownButtonFormField<String>(
                          initialValue: payer,
                          decoration: const InputDecoration(
                            labelText: 'Ödeyen / ödeyecek kişi',
                          ),
                          isExpanded: true,
                          items: [
                            if (!plan.members.containsKey(payer))
                              DropdownMenuItem(
                                value: payer,
                                enabled: false,
                                child: const Text(
                                  'Ödeyen evden ayrılmış; başka kişi seç',
                                ),
                              ),
                            for (final entry in plan.members.entries)
                              DropdownMenuItem(
                                value: entry.key,
                                child: Text(
                                  entry.value,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(() {
                            payer = v!;
                            if (payer != widget.model.userId) paid = false;
                          }),
                        ),
                        if (widget.record == null)
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Mağazaya / kuruma ödendi'),
                            subtitle: Text(
                              payer == widget.model.userId
                                  ? 'Bu ödeme henüz ev arkadaşlarının paylarını kapatmaz.'
                                  : 'Ödendi kaydını yalnız seçilen ödeyen doğrulayabilir.',
                            ),
                            value: paid && payer == widget.model.userId,
                            onChanged: payer == widget.model.userId
                                ? (v) => setState(() => paid = v)
                                : null,
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              widget.record!.paid
                                  ? 'Kuruma ödendi. Kişi payları ayrı takip edilir.'
                                  : 'Henüz kuruma ödenmedi; kişi borcu açılmadı.',
                            ),
                          ),
                        Wrap(
                          spacing: 12,
                          children: [
                            CupertinoButton(
                              onPressed: pickDate,
                              child: Text(
                                due == null
                                    ? 'Vade seç'
                                    : 'Vade: ${due!.day}.${due!.month}.${due!.year}',
                              ),
                            ),
                            if (due != null)
                              CupertinoButton(
                                onPressed: () => setState(() {
                                  due = null;
                                  monthly = false;
                                }),
                                child: const Text('Vadeyi kaldır'),
                              ),
                          ],
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Aylık fatura'),
                          subtitle: const Text(
                            'Yeni dönem tutarı girilmeden borç oluşmaz.',
                          ),
                          value: monthly,
                          onChanged: (v) => setState(() => monthly = v),
                        ),
                        const SizedBox(height: 16),
                        CupertinoSlidingSegmentedControl<ExpenseSplitMode>(
                          groupValue: plan.mode,
                          children: const {
                            ExpenseSplitMode.equal: Text('Eşit'),
                            ExpenseSplitMode.custom: Text('Özel pay'),
                          },
                          onValueChanged: (v) {
                            if (v != null) plan.setMode(v);
                          },
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Katılımcılar — gider başına en fazla 12 kişi',
                          ),
                        ),
                        for (final member in plan.members.entries)
                          Column(
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: CheckboxListTile.adaptive(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(member.value),
                                  value: plan.selected.contains(member.key),
                                  onChanged: (v) =>
                                      plan.select(member.key, v == true),
                                ),
                              ),
                              if (plan.mode == ExpenseSplitMode.custom &&
                                  plan.selected.contains(member.key))
                                TextFormField(
                                  key: ValueKey('custom:${member.key}'),
                                  initialValue: plan.customAmount(member.key),
                                  decoration: InputDecoration(
                                    labelText: '${member.value} payı (TL)',
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: (v) =>
                                      plan.setCustom(member.key, v),
                                ),
                            ],
                          ),
                        if (plan.error != null)
                          Text(
                            plan.error!,
                            style: const TextStyle(
                              color: CupertinoColors.systemRed,
                            ),
                          ),
                        CupertinoButton(
                          onPressed: plan.calculate,
                          child: const Text('Payları hesapla'),
                        ),
                        if (preview != null) ...[
                          for (final s in preview.shares)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                '${plan.members[s.memberId]}: ${s.amount.label}',
                              ),
                            ),
                          Text(
                            'Toplam: ${preview.total.label}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                        if (widget.model.error != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              widget.model.error!,
                              style: const TextStyle(
                                color: CupertinoColors.systemRed,
                              ),
                            ),
                          ),
                        if (widget.record == null &&
                            widget.onReceiptRequested != null &&
                            widget.model.repository is ReceiptSource)
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            secondary: Icon(
                              Icons.attach_file_rounded,
                              color: SwiftPalette(context).accent,
                            ),
                            title: const Text('Kaydettikten sonra belge ekle'),
                            subtitle: const Text(
                              'Masraf kaydolunca galeriden seçebilirsin.',
                            ),
                            value: addReceipt,
                            onChanged: busy
                                ? null
                                : (value) => setState(() => addReceipt = value),
                          ),
                        const SizedBox(height: 20),
                        CupertinoButton.filled(
                          onPressed: !busy && preview != null ? save : null,
                          child: Text(
                            busy ? 'Sunucu onayı bekleniyor…' : 'Gideri kaydet',
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Belge isteğe bağlıdır. Belgesiz de masraf kaydedebilirsin.',
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
          ),
        ),
      );
    },
  );
}
