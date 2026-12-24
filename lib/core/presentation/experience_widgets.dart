import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/swift_style.dart';

// P-EV-42.1/4: shared presentation only; no repository, permission or money logic.
class PageIntro extends StatelessWidget {
  const PageIntro({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });
  final String title, subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: SwiftPalette(context).secondary,
          ),
        ),
      ],
    ),
  );
}

class NavigationTile extends StatelessWidget {
  const NavigationTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
  final String title, subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = SwiftPalette(context);
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: p.accent, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: p.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 15,
                  color: p.secondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ListSummary extends StatelessWidget {
  const ListSummary({
    super.key,
    required this.title,
    required this.pending,
    required this.completed,
    required this.pendingLabel,
    required this.completedLabel,
  });
  final String title, pendingLabel, completedLabel;
  final int pending, completed;

  @override
  Widget build(BuildContext context) {
    final p = SwiftPalette(context);
    final total = pending + completed;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.soft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              Text(
                '$pending $pendingLabel',
                style: TextStyle(
                  fontSize: 15,
                  color: p.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$completed $completedLabel',
                style: TextStyle(fontSize: 15, color: p.secondary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : completed / total,
              minHeight: 5,
              color: p.accent,
              backgroundColor: p.accent.withValues(alpha: 0.12),
              semanticsLabel:
                  'Liste ilerlemesi: $total kayıttan $completed tamamlandı',
              semanticsValue:
                  '${total == 0 ? 0 : (completed * 100 / total).round()}%',
            ),
          ),
        ],
      ),
    );
  }
}
