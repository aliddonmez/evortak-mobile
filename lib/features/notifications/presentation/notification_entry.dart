import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/notification_workspace.dart';
import '../../../app/swift_style.dart';
import '../../reminders/application/task_reminder_view_model.dart';
import '../../reminders/presentation/task_reminder_settings.dart';
import '../application/notification_view_model.dart';
import '../domain/notification_models.dart';
import 'notification_page.dart';

// P-EV-37.2: Today and Account share the same destination and scope guard.
class NotificationEntry extends StatelessWidget {
  const NotificationEntry({
    super.key,
    required this.workspace,
    required this.onOpen,
    this.reminders,
    this.compact = false,
    this.onUnavailable,
  });
  final NotificationWorkspace workspace;
  final Future<void> Function(BuildContext, InboxNotification) onOpen;
  final TaskReminderViewModel? reminders;
  final bool compact;
  final VoidCallback? onUnavailable;
  Future<void> open(BuildContext context, NotificationViewModel model) async {
    if (!model.active || !identical(workspace.model, model)) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (routeContext) => NotificationTargetGuard(
          scope: workspace,
          current: () => model.active && identical(workspace.model, model),
          child: NotificationPage(
            model: model,
            onOpen: onOpen,
            onLocalSettings: reminders == null
                ? null
                : () => Navigator.push<void>(
                    routeContext,
                    MaterialPageRoute(
                      builder: (_) => TaskReminderSettings(model: reminders!),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: workspace,
    builder: (context, _) {
      final model = workspace.model;
      if (model == null || !model.active) {
        return compact
            ? IconButton(
                tooltip: 'Hatırlatma ayarları',
                onPressed: onUnavailable,
                icon: Icon(
                  CupertinoIcons.bell,
                  color: SwiftPalette(context).accent,
                  size: 21,
                ),
              )
            : const SizedBox.shrink();
      }
      return ListenableBuilder(
        listenable: model,
        builder: (context, _) {
          final palette = SwiftPalette(context), unread = model.unread;
          final badge = Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            child: Icon(CupertinoIcons.bell, color: palette.accent, size: 22),
          );
          if (compact) {
            return IconButton(
              tooltip: unread > 0
                  ? 'Bildirimler ($unread okunmamış, yüklenenlerde)'
                  : 'Bildirimler',
              onPressed: () => open(context, model),
              style: IconButton.styleFrom(
                backgroundColor: palette.card,
                shape: const CircleBorder(),
              ),
              icon: badge,
            );
          }
          return Padding(
            padding: const EdgeInsets.all(12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.soft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: CupertinoButton(
                padding: const EdgeInsets.all(16),
                onPressed: () => open(context, model),
                child: Row(
                  children: [
                    badge,
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Bildirimler',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: palette.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      CupertinoIcons.chevron_forward,
                      size: 16,
                      color: palette.accent,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
