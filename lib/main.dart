import 'features/archives/data/firestore_home_archive_repository.dart';
import 'app/finance_workspace.dart';
import 'features/admin_transfers/data/firestore_admin_transfer_repository.dart';
import 'app/notification_workspace.dart';
import 'features/notifications/application/notification_view_model.dart';
import 'features/notifications/data/firestore_notification_repository.dart';
import 'features/expenses/application/finance_view_model.dart';
import 'features/expenses/data/firestore_finance_repository.dart';
import 'app/task_reminder_workspace.dart';
import 'features/reminders/data/native_reminder_repository.dart';
import 'features/reminders/application/task_reminder_view_model.dart';

import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app/session_app.dart';
import 'app/shared_shopping_workspace.dart';
import 'app/shared_task_workspace.dart';
import 'app/network_recovery_coordinator.dart';
import 'core/data/native_network_status.dart';
import 'features/tasks/application/task_view_model.dart';
import 'features/tasks/data/firestore_task_repository.dart';
import 'features/shopping/application/shopping_view_model.dart';
import 'features/shopping/data/firestore_shopping_repository.dart';
import 'app/firebase_startup.dart';
import 'app/personal_workspace.dart';
import 'app/household_workspace.dart';
import 'app/invitation_inbox.dart';
import 'core/data/firebase_runtime.dart';
import 'features/account/application/account_view_model.dart';
import 'features/account/data/device_email_history.dart';
import 'features/account/data/firebase_auth_repository.dart';
import 'features/account/domain/auth_repository.dart';
import 'features/household/application/household_view_model.dart';
import 'features/household/application/invitation_view_model.dart';
import 'features/household/data/firestore_household_context.dart';
import 'features/household/data/firestore_household_repository.dart';
import 'features/household/data/firestore_invitation_repository.dart';
import 'features/household/data/native_invitation_actions.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    InvitationLinkHost(
      links: AppLinks().uriLinkStream,
      builder: (inbox) => FirebaseStartup(
        initialize: initializeFirebase,
        builder: (available) => _Bootstrap(
          inbox: inbox,
          repository: available
              ? FirebaseAuthRepository()
              : UnavailableAuthRepository(),
        ),
      ),
    ),
  );
}

class _Bootstrap extends StatefulWidget {
  const _Bootstrap({required this.repository, required this.inbox});
  final AuthRepository repository;
  final InvitationInbox inbox;
  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> with WidgetsBindingObserver {
  AccountViewModel? _account;
  PersonalWorkspace? _workspace;
  HouseholdWorkspace? _households;
  SharedShoppingWorkspace? _sharedShopping;
  SharedTaskWorkspace? _sharedTasks;
  NetworkRecoveryCoordinator? _networkRecovery;
  TaskReminderWorkspace? _reminderWorkspace;
  TaskReminderViewModel? _reminders;
  FinanceWorkspace? _finance;
  NotificationWorkspace? _notifications;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() => _failed = false);
    try {
      final root = await getApplicationSupportDirectory();
      final path = root.path;
      if (!mounted) return;
      final account = AccountViewModel(
        widget.repository,
        history: DeviceEmailHistory(File('$path/recent-emails-v1.json')),
      );
      final workspace = PersonalWorkspace(
        account,
        LocalPersonalModels(root).call,
      );
      // P-EV-15.2/3: SDK adaptors are bound once, outside all views.
      final households = widget.repository.available
          ? HouseholdWorkspace(account, (uid) {
              final context = FirestoreHouseholdContext(uid);
              bool verified() =>
                  account.ready &&
                  account.account?.id == uid &&
                  account.account?.verified == true;
              return HouseholdModels(
                HouseholdViewModel(
                  userId: uid,
                  repository: FirestoreHouseholdRepository(context),
                  verified: verified,
                ),
                InvitationViewModel(
                  repository: FirestoreInvitationRepository(context),
                  verified: verified,
                  actions: NativeInvitationActions(),
                ),
                archives: () => FirestoreHomeArchiveRepository(context),
                adminTransfers: (homeId) =>
                    FirestoreAdminTransferRepository(context, homeId),
              );
            })
          : null;
      Map<String, String> homeMemberNames() {
        final current = households?.models?.home;
        final ids = current?.household?.memberIds ?? <String>[];
        return {
          for (var i = 0; i < ids.length; i++)
            ids[i]:
                current!.members
                    .where((member) => member.id == ids[i])
                    .firstOrNull
                    ?.displayName ??
                'Ev üyesi ${i + 1}',
        };
      }

      final sharedShopping = households == null
          ? null
          : SharedShoppingWorkspace(
              account,
              households,
              (uid, home) => ShoppingViewModel(
                FirestoreShoppingRepository(
                  FirestoreHouseholdContext(uid),
                  home,
                ),
                actorId: uid,
                memberNames: homeMemberNames,
              ),
            );
      final sharedTasks = households == null
          ? null
          : SharedTaskWorkspace(
              account,
              households,
              (uid, home) => TaskViewModel(
                FirestoreTaskRepository(
                  FirestoreHouseholdContext(uid),
                  home,
                  activeMembers: () => homeMemberNames().keys.toSet(),
                ),
                actorId: uid,
                memberNames: homeMemberNames,
                actorName: () => households.models?.home.members
                    .where((member) => member.id == uid)
                    .firstOrNull
                    ?.recordedName,
              ),
              startHousehold: false,
            );
      final finance = households == null
          ? null
          : FinanceWorkspace(
              account,
              households,
              (uid, home) => FinanceViewModel(
                FirestoreFinanceRepository(
                  FirestoreHouseholdContext(uid),
                  home,
                  homeMemberNames,
                ),
                uid,
              ),
            );
      final recovery = NetworkRecoveryCoordinator(
        NativeNetworkStatus.watch(),
        () => [
          if (sharedTasks?.model != null) sharedTasks!.model!,
          if (sharedShopping?.model != null) sharedShopping!.model!,
        ],
        sources: [?sharedTasks, ?sharedShopping],
        active:
            WidgetsBinding.instance.lifecycleState == null ||
            WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
      );
      final notifications = households == null
          ? null
          : NotificationWorkspace(
              account,
              households,
              (uid) => NotificationViewModel(
                FirestoreNotificationRepository(FirestoreHouseholdContext(uid)),
                uid,
              ),
            );
      final reminders = TaskReminderViewModel(NativeReminderRepository());
      final reminderWorkspace = TaskReminderWorkspace(
        account,
        workspace,
        sharedTasks,
        reminders,
        finance,
      );
      setState(() {
        _reminders = reminders;
        _reminderWorkspace = reminderWorkspace;
        _finance = finance;
        _notifications = notifications;
        _networkRecovery = recovery;
        _sharedTasks = sharedTasks;
        _sharedShopping = sharedShopping;
        _account = account;
        _workspace = workspace;
        _households = households;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _networkRecovery?.setActive(state == AppLifecycleState.resumed);
    if (state == AppLifecycleState.resumed) _reminderWorkspace?.refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reminderWorkspace?.dispose();
    _finance?.dispose();
    _notifications?.dispose();
    _networkRecovery?.dispose();
    _sharedTasks?.dispose();
    _sharedShopping?.dispose();
    _workspace?.dispose();
    _households?.dispose();
    _account?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final account = _account;
    final workspace = _workspace;
    if (account != null && workspace != null) {
      return SessionApp(
        account: account,
        workspace: workspace,
        households: _households,
        inbox: widget.inbox,
        sharedShopping: _sharedShopping,
        sharedTasks: _sharedTasks,
        reminders: _reminders,
        finance: _finance,
        notifications: _notifications,
      );
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _failed
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Kayıt alanı açılamadı. Verilerin silinmedi.',
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: _initialize,
                          child: const Text('Yeniden dene'),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(
                      semanticsLabel: 'Oturum ve kişisel alan hazırlanıyor',
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
