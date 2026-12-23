import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/swift_style.dart';

// P-EV-23.3: local selection only; cancelling never mutates a task.
Future<List<String>?> pickTaskRotation(
  BuildContext context,
  Map<String, String> members,
  List<String>? initial,
) => showCupertinoModalPopup<List<String>>(
  context: context,
  builder: (_) => Material(
    type: MaterialType.transparency,
    child: _RotationPicker(members: members, initial: initial ?? []),
  ),
);

class _RotationPicker extends StatefulWidget {
  const _RotationPicker({required this.members, required this.initial});
  final Map<String, String> members;
  final List<String> initial;
  @override
  State<_RotationPicker> createState() => _RotationPickerState();
}

class _RotationPickerState extends State<_RotationPicker> {
  late final List<String> order = List.of(widget.initial);
  @override
  Widget build(BuildContext context) {
    final valid =
        order.isEmpty ||
        (order.length >= 2 &&
            order.length <= 50 &&
            order.every(widget.members.containsKey));
    return Container(
      height: MediaQuery.sizeOf(context).height * .8,
      color: SwiftPalette(context).groupedCard,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Vazgeç'),
                ),
                CupertinoButton(
                  onPressed: valid
                      ? () => Navigator.pop(context, List<String>.of(order))
                      : null,
                  child: const Text('Tamam'),
                ),
              ],
            ),
            const Text(
              'Dönüşümlü sıra',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                order.isEmpty ? 'Kapalı. Açmak için en az iki ev üyesi ekle.' : 'En az iki güncel üye seç. Sırayı oklarla değiştir; kaldırmak için eksiye bas.',
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (var index = 0; index < order.length; index++)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${index + 1}. ${widget.members[order[index]] ?? 'Eski ev üyesi'}',
                          ),
                        ),
                        IconButton(
                          tooltip: 'Yukarı taşı ${index + 1}',
                          onPressed: index == 0
                              ? null
                              : () => setState(() {
                                  final id = order.removeAt(index);
                                  order.insert(index - 1, id);
                                }),
                          icon: const Icon(CupertinoIcons.chevron_up),
                        ),
                        IconButton(
                          tooltip: 'Aşağı taşı ${index + 1}',
                          onPressed: index == order.length - 1
                              ? null
                              : () => setState(() {
                                  final id = order.removeAt(index);
                                  order.insert(index + 1, id);
                                }),
                          icon: const Icon(CupertinoIcons.chevron_down),
                        ),
                        IconButton(
                          tooltip: 'Sıradan çıkar ${index + 1}',
                          onPressed: () =>
                              setState(() => order.removeAt(index)),
                          icon: const Icon(CupertinoIcons.minus_circle),
                        ),
                      ],
                    ),
                  for (final member in widget.members.entries.where(
                    (e) => !order.contains(e.key),
                  ))
                    CupertinoButton(
                      onPressed: order.length >= 50
                          ? null
                          : () => setState(() => order.add(member.key)),
                      child: Text('${member.value} — sıraya ekle'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
