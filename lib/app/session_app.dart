import 'finance_workspace.dart';
import 'notification_workspace.dart';
import '../features/reminders/application/task_reminder_view_model.dart';

import 'package:flutter/material.dart';

import '../features/account/application/account_view_model.dart';
import 'evortak_app.dart';
import 'shared_shopping_workspace.dart';
import 'shared_task_workspace.dart';
import 'personal_workspace.dart';
import 'household_workspace.dart';
import 'invitation_inbox.dart';

/// One navigator per identity. A session change discards all previous routes.
class SessionApp extends StatefulWidget {
  const SessionApp({
    super.key,
    required this.account,
    required this.workspace,
    this.households,
    this.inbox,
    this.sharedShopping,
    this.sharedTasks,
    this.reminders,
    this.finance,
    this.notifications,
  });
  final AccountViewModel account;
  final PersonalWorkspace workspace;
  final HouseholdWorkspace? households;
  final InvitationInbox? inbox;
  final SharedShoppingWorkspace? sharedShopping;
  final SharedTaskWorkspace? sharedTasks;
  final TaskReminderViewModel? reminders;
  final FinanceWorkspace? finance;
  final NotificationWorkspace? notifications;
  @override
  State<SessionApp> createState() => _SessionAppState();
}

class _SessionAppState extends State<SessionApp> {
  int _tab = 0;
  @override
  void initState() {
    super.initState();
    if (widget.inbox?.link != null) _tab = AppTab.account.index;
    widget.inbox?.addListener(_incoming);
  }

  void _incoming() {
    if (mounted && widget.inbox?.link != null) {
      setState(() => _tab = AppTab.account.index);
    }
  }

  @override
  void dispose() {
    widget.inbox?.removeListener(_incoming);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      widget.account,
      widget.workspace,
      if (widget.sharedShopping != null) widget.sharedShopping!,
      if (widget.sharedTasks != null) widget.sharedTasks!,
      if (widget.households != null) widget.households!,
      if (widget.finance != null) widget.finance!,
      if (widget.notifications != null) widget.notifications!,
    ]),
    builder: (context, _) {
      final models = widget.workspace.models;
      if (widget.account.ready && models != null) {
        return EvOrtakApp(
          key: ValueKey(
            '${widget.workspace.scopeKey}:${widget.sharedShopping?.scopeKey}:${widget.sharedTasks?.scopeKey}:${widget.finance?.scopeKey}',
          ),
          tasks: models.tasks,
          shopping: models.shopping,
          sharedShopping: widget.sharedShopping,
          sharedTasks: widget.sharedTasks,
          reminders: widget.reminders,
          finance: widget.finance,
          notifications: widget.notifications,
          account: widget.account,
          households: widget.households,
          inbox: widget.inbox,
          inviteRevision: widget.inbox?.revision ?? 0,
          initialTab: _tab,
          onTabChanged: (value) => _tab = value,
        );
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: widget.account.sessionError == null
                  ? const CircularProgressIndicator(
                      semanticsLabel: 'Oturum ve kişisel alan hazırlanıyor',
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.account.sessionError!,
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: widget.account.retrySession,
                          child: const Text('Yeniden dene'),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}
