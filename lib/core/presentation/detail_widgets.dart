import 'package:flutter/cupertino.dart';

import '../../app/swift_style.dart';

// P-EV-44.2/3: presentation hierarchy; values and authorization come from callers.
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final p = SwiftPalette(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.secondary.withValues(alpha: .1)),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 16, height: 1.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.title,
    required this.eyebrow,
    required this.status,
    required this.icon,
    this.value,
  });
  final String title, eyebrow, status;
  final IconData icon;
  final String? value;
  @override
  Widget build(BuildContext context) {
    final p = SwiftPalette(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.soft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: p.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  eyebrow,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          if (value != null) ...[
            const SizedBox(height: 12),
            Text(
              value!,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: p.accent,
                height: 1.2,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: p.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DetailFact extends StatelessWidget {
  const DetailFact({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final p = SwiftPalette(context);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: p.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: p.secondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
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

class DetailNote extends StatelessWidget {
  const DetailNote(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final p = SwiftPalette(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(CupertinoIcons.info_circle, size: 17, color: p.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, height: 1.5, color: p.secondary),
            ),
          ),
        ],
      ),
    );
  }
}

class DetailAction extends StatelessWidget {
  const DetailAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.destructive = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool primary, destructive;
  @override
  Widget build(BuildContext context) {
    final p = SwiftPalette(context);
    final color = destructive
        ? CupertinoColors.systemRed.resolveFrom(context)
        : p.accent;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: primary && onPressed != null ? p.accent : p.soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          onPressed: onPressed,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: onPressed == null
                  ? p.secondary
                  : primary
                  ? p.onAccent
                  : color,
            ),
          ),
        ),
      ),
    );
  }
}
