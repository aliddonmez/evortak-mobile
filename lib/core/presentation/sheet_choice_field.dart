import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/swift_style.dart';

// P-EV-44.1: UI selection only; query and scope validity are caller-owned.
class SheetChoiceField extends StatefulWidget {
  const SheetChoiceField({
    super.key,
    required this.label,
    required this.value,
    required this.choices,
    required this.icon,
    required this.onSelected,
    required this.updates,
    required this.current,
    this.enabled = true,
  });
  final String label, value;
  final Map<String, String> choices;
  final IconData icon;
  final ValueChanged<String> onSelected;
  final Listenable updates;
  final bool Function() current;
  final bool enabled;
  @override
  State<SheetChoiceField> createState() => _SheetChoiceFieldState();
}

class _SheetChoiceFieldState extends State<SheetChoiceField> {
  bool _presenting = false;
  Future<void> _open() async {
    if (_presenting || !widget.enabled || !widget.current()) return;
    _presenting = true;
    try {
      final choice = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: SwiftPalette(context).card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        builder: (c) => ListenableBuilder(
          listenable: widget.updates,
          builder: (c, _) {
            final p = SwiftPalette(c), current = mounted && widget.current();
            return FractionallySizedBox(
              heightFactor: .7,
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 8, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${widget.label} seç',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Vazgeç',
                            onPressed: () => Navigator.pop(c),
                            icon: const Icon(CupertinoIcons.xmark),
                          ),
                        ],
                      ),
                    ),
                    if (!current)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Bu alan değişti. Seçimi kapatıp güncel listeye dön.',
                        ),
                      )
                    else
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          children: [
                            for (final option in widget.choices.entries)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Material(
                                  color: option.key == widget.value
                                      ? p.soft
                                      : p.card,
                                  borderRadius: BorderRadius.circular(16),
                                  child: Semantics(
                                    selected: option.key == widget.value,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: widget.enabled && widget.current()
                                          ? () => Navigator.pop(c, option.key)
                                          : null,
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                option.value,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  height: 1.45,
                                                  fontWeight:
                                                      option.key == widget.value
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Icon(
                                              option.key == widget.value
                                                  ? CupertinoIcons
                                                        .check_mark_circled_solid
                                                  : CupertinoIcons.circle,
                                              size: 23,
                                              color: p.accent,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      );
      if (choice != null &&
          mounted &&
          widget.enabled &&
          widget.current() &&
          choice != widget.value) {
        widget.onSelected(choice);
      }
    } finally {
      _presenting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = SwiftPalette(context);
    return Material(
      color: p.soft,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: widget.enabled ? _open : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(widget.icon, size: 21, color: p.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: TextStyle(
                        color: p.secondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.choices[widget.value] ?? widget.value,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: widget.enabled ? null : p.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(CupertinoIcons.chevron_down, size: 15, color: p.accent),
            ],
          ),
        ),
      ),
    );
  }
}
