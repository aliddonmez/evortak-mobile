import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';
import '../../household/application/household_view_model.dart';
import '../application/expense_planner_view_model.dart';

// P-EV-29.2: real members and VM output; UI never recomputes monetary shares.
class ExpensePlannerPage extends StatefulWidget {
  const ExpensePlannerPage({super.key, required this.home});
  final HouseholdViewModel home;
  @override
  State<ExpensePlannerPage> createState() => _ExpensePlannerPageState();
}

class _ExpensePlannerPageState extends State<ExpensePlannerPage> {
  late final model = ExpensePlannerViewModel(widget.home);
  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final palette = SwiftPalette(context);
      final result = model.preview;
      return Scaffold(
        backgroundColor: palette.grouped,
        appBar: AppBar(title: const Text('Masraf paylaşımı')),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: !model.available
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Ev üyeliği değişti veya bilgiler yükleniyor. Evim ekranına dönüp güncel evi aç.',
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const Text(
                          'Tutar ve katılımcılar',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Bu önizleme gider kaydı veya borç oluşturmaz. Payları hesaplayıp kontrol edebilirsin.',
                        ),
                        const SizedBox(height: 22),
                        GroupedSection(
                          title: 'Toplam tutar',
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: TextFormField(
                                key: const ValueKey('expense-total'),
                                initialValue: model.amount,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Tutar (TL)',
                                  hintText: '100,00',
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: model.setAmount,
                              ),
                            ),
                          ],
                        ),
                        CupertinoSlidingSegmentedControl<ExpenseSplitMode>(
                          groupValue: model.mode,
                          children: const {
                            ExpenseSplitMode.equal: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Eşit'),
                            ),
                            ExpenseSplitMode.custom: Padding(
                              padding: EdgeInsets.all(8),
                              child: Text('Özel pay'),
                            ),
                          },
                          onValueChanged: (value) {
                            if (value != null) model.setMode(value);
                          },
                        ),
                        const SizedBox(height: 20),
                        GroupedSection(
                          title: 'Katılımcılar — dağıtım sırası',
                          children: [
                            for (final entry in model.members.entries)
                              Column(
                                children: [
                                  Material(
                                    color: palette.groupedCard,
                                    child: CheckboxListTile.adaptive(
                                      key: ValueKey('participant:${entry.key}'),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                      title: Text(
                                        '${entry.value}${entry.key == widget.home.userId ? ' (Sen)' : ''}',
                                      ),
                                      value: model.selected.contains(entry.key),
                                      onChanged: (value) => model.select(
                                        entry.key,
                                        value == true,
                                      ),
                                    ),
                                  ),
                                  if (model.mode == ExpenseSplitMode.custom &&
                                      model.selected.contains(entry.key))
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        0,
                                        16,
                                        16,
                                      ),
                                      child: TextFormField(
                                        key: ValueKey('share:${entry.key}'),
                                        initialValue: model.customAmount(
                                          entry.key,
                                        ),
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        decoration: InputDecoration(
                                          labelText: '${entry.value} payı (TL)',
                                          border: const OutlineInputBorder(),
                                        ),
                                        onChanged: (text) =>
                                            model.setCustom(entry.key, text),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                        if (model.error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              model.error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        CupertinoButton.filled(
                          onPressed: model.calculate,
                          child: const Text('Paylaşımı hesapla'),
                        ),
                        const SizedBox(height: 22),
                        if (result != null)
                          GroupedSection(
                            title: 'Pay önizlemesi',
                            children: [
                              for (final share in result.shares)
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    spacing: 16,
                                    runSpacing: 8,
                                    children: [
                                      Text(
                                        model.members[share.memberId]!,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(share.amount.label),
                                    ],
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'Toplam: ${result.total.label}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        Text(
                          model.mode == ExpenseSplitMode.equal
                              ? 'Artan kuruşlar seçili kişilere yukarıda gösterilen sıranın başından dağıtılır.'
                              : 'Seçili kişilerin payları toplam tutara tam eşit olmalı. Payı olmayan kişi için 0 yazabilirsin.',
                          style: TextStyle(color: palette.secondary),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}
