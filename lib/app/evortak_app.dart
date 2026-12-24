import '../core/presentation/experience_widgets.dart';
import 'finance_workspace.dart';
import 'notification_workspace.dart';
import '../features/admin_transfers/presentation/admin_transfer_page.dart';
import '../features/notifications/domain/notification_models.dart';
import '../features/notifications/presentation/notification_page.dart';
import '../features/tasks/presentation/task_detail_page.dart';
import '../features/expenses/presentation/expense_detail_page.dart';
import '../features/household/presentation/household_page.dart';
import '../features/expenses/presentation/expenses_page.dart';
import '../features/reminders/application/task_reminder_view_model.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'swift_style.dart';
import 'shared_shopping_workspace.dart';
import 'shared_task_workspace.dart';
import 'household_workspace.dart';
import 'invitation_inbox.dart';
import '../features/account/application/account_view_model.dart';
import '../features/account/presentation/account_page.dart';
import '../features/shopping/application/shopping_view_model.dart';
import '../features/shopping/presentation/shopping_page.dart';
import '../features/tasks/application/task_view_model.dart';
import '../features/tasks/presentation/task_page.dart';

// P-EV-30.1: navigation identity shared with incoming invitation routing.
enum AppTab { tasks, shopping, expenses, home, account }

class EvOrtakApp extends StatelessWidget {
  const EvOrtakApp({
    super.key,
    required this.tasks,
    required this.shopping,
    this.account,
    this.sharedShopping,
    this.sharedTasks,
    this.reminders,
    this.finance,
    this.notifications,
    this.initialTab = 0,
    this.onTabChanged,
    this.households,
    this.inbox,
    this.inviteRevision = 0,
  });
  final AccountViewModel? account;
  final SharedShoppingWorkspace? sharedShopping;
  final SharedTaskWorkspace? sharedTasks;
  final TaskReminderViewModel? reminders;
  final FinanceWorkspace? finance;
  final NotificationWorkspace? notifications;
  final HouseholdWorkspace? households;
  final InvitationInbox? inbox;
  final int inviteRevision;
  final int initialTab;
  final ValueChanged<int>? onTabChanged;
  final TaskViewModel tasks;
  final ShoppingViewModel shopping;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'EvOrtak',
    debugShowCheckedModeBanner: false,
    locale: const Locale('tr'),
    supportedLocales: const [Locale('tr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: _Home(
      tasks: tasks,
      shopping: shopping,
      sharedShopping: sharedShopping,
      sharedTasks: sharedTasks,
      reminders: reminders,
      finance: finance,
      notifications: notifications,
      account: account,
      initialTab: initialTab,
      onTabChanged: onTabChanged,
      households: households,
      inbox: inbox,
      inviteRevision: inviteRevision,
    ),
  );

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final accent = dark ? const Color(0xffadc3ff) : const Color(0xff315cce);
    return ThemeData(
      brightness: brightness,
      useMaterial3: false,
      fontFamily: '.SF Pro Text',
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
      ).copyWith(primary: accent),
      scaffoldBackgroundColor: dark
          ? const Color(0xff141b29)
          : const Color(0xfff5f7fb),
      appBarTheme: AppBarTheme(
        backgroundColor: dark
            ? const Color(0xff141b29)
            : const Color(0xfff5f7fb),
        foregroundColor: accent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: dark ? Colors.white : Colors.black,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          fontFamily: '.SF Pro Text',
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: accent,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: dark ? const Color(0xff202b3c) : Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      dividerTheme: DividerThemeData(
        color: accent.withValues(alpha: 0.10),
        thickness: 0.7,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home({
    required this.tasks,
    required this.shopping,
    this.account,
    this.sharedShopping,
    this.sharedTasks,
    this.reminders,
    this.finance,
    this.notifications,
    required this.initialTab,
    this.onTabChanged,
    this.households,
    this.inbox,
    required this.inviteRevision,
  });
  final AccountViewModel? account;
  final SharedShoppingWorkspace? sharedShopping;
  final SharedTaskWorkspace? sharedTasks;
  final TaskReminderViewModel? reminders;
  final FinanceWorkspace? finance;
  final NotificationWorkspace? notifications;
  final HouseholdWorkspace? households;
  final InvitationInbox? inbox;
  final int inviteRevision;
  final int initialTab;
  final ValueChanged<int>? onTabChanged;
  final TaskViewModel tasks;
  final ShoppingViewModel shopping;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  late int _index = widget.initialTab;
  bool _homeVisited = false;

  void _select(int value) {
    setState(() {
      _index = value;
      if (value == AppTab.home.index) _homeVisited = true;
    });
    widget.onTabChanged?.call(value);
  }

  Widget _homeArea(BuildContext context) {
    if (!_homeVisited && _index != AppTab.home.index) {
      return const SizedBox.shrink();
    }
    final models = widget.households?.models;
    final user = widget.account?.account;
    if (user?.verified == true &&
        models != null &&
        models.home.userId == user!.id &&
        widget.inbox != null) {
      return HouseholdPage(
        key: ValueKey('home-tab:${user.id}'),
        home: models.home,
        invitations: models.invitations,
        inbox: widget.inbox!,
        adminTransfers: models.adminTransfers,
        archives: models.archives,
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Evim')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const PageIntro(
              title: 'Birlikte daha kolay.',
              subtitle: 'Evin, üyelerin ve ortak düzenin burada.',
            ),
            NavigationTile(
              title: user == null ? 'Evine bağlan' : 'Hesabını kontrol et',
              subtitle: user == null
                  ? 'Giriş yap veya hesap oluştur; sonra evini oluştur ya da davetle katıl.'
                  : user.verified
                  ? 'Ev bağlantısı hazırlanıyor. Hesabım bölümünden kontrol edebilirsin.'
                  : 'Ortak evini kullanmak için e-posta adresini doğrula.',
              icon: CupertinoIcons.house,
              onTap: () => _select(AppTab.account.index),
            ),
            const SizedBox(height: 16),
            Text(
              'Kişisel listelerin evine otomatik aktarılmaz.',
              style: TextStyle(color: SwiftPalette(context).secondary),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNotification(
    BuildContext context,
    InboxNotification n,
  ) async {
    final inbox = widget.notifications?.model;
    final task = widget.sharedTasks?.model, finance = widget.finance?.model;
    final home = widget.households?.models;
    bool current() =>
        inbox?.active == true &&
        identical(widget.notifications?.model, inbox) &&
        inbox?.homeId == n.homeId &&
        widget.account?.account?.id == n.intent.recipient &&
        widget.account?.account?.verified == true;
    if (!current() || home == null) return;
    final Widget target;
    if (n.type.startsWith('task') && task != null) {
      target = TaskDetailPage(
        tasks: task,
        taskId: n.sourceId,
        isCurrent: () =>
            current() && identical(widget.sharedTasks?.model, task),
        scope: widget.sharedTasks,
      );
    } else if (n.type.startsWith('payment_') && finance != null) {
      target = ExpenseDetailPage(
        model: finance,
        home: home.home,
        id: n.sourceId,
      );
    } else if (n.type.startsWith('adminTransfer_') &&
        home.adminTransfers != null) {
      target = AdminTransferPage(
        home: home.home,
        homeId: n.homeId,
        repository: home.adminTransfers!(n.homeId),
        requestId: n.sourceId,
      );
    } else if (n.type == 'invitationAccepted' && widget.inbox != null) {
      target = HouseholdPage(
        home: home.home,
        invitations: home.invitations,
        inbox: widget.inbox!,
        adminTransfers: home.adminTransfers,
        archives: home.archives,
      );
    } else {
      return;
    }
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationTargetGuard(
          scope: Listenable.merge([
            widget.notifications!,
            widget.households!,
            if (widget.sharedTasks != null) widget.sharedTasks!,
            if (widget.finance != null) widget.finance!,
          ]),
          current: current,
          child: target,
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(_Home oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.inviteRevision != widget.inviteRevision) {
      _index = AppTab.account.index;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _index,
      children: [
        TaskPage(
          model: widget.tasks,
          shared: widget.sharedTasks,
          reminders: widget.reminders,
          notifications: widget.notifications,
          onNotificationOpen: _openNotification,
          signedIn: widget.account?.account != null,
          displayName: widget.account?.account?.displayName,
          homeName: widget.households?.models?.home.household?.name,
          onHome: widget.account == null
              ? null
              : () => _select(AppTab.home.index),
        ),
        ShoppingPage(
          model: widget.shopping,
          shared: widget.sharedShopping,
          signedIn: widget.account?.account != null,
        ),
        TickerMode(
          enabled: _index == AppTab.expenses.index,
          child: ExpensesPage(
            account: widget.account,
            households: widget.households,
            finance: widget.finance,
            onAccount: () {
              if (widget.account == null) return;
              setState(() => _index = AppTab.account.index);
              widget.onTabChanged?.call(AppTab.account.index);
            },
          ),
        ),
        if (widget.account != null) _homeArea(context),
        if (widget.account != null)
          AccountPage(
            model: widget.account!,
            visible: _index == AppTab.account.index,
            households: widget.households,
            inbox: widget.inbox,
            notifications: widget.notifications,
            reminders: widget.reminders,
            onNotificationOpen: _openNotification,
          ),
      ],
    ),
    bottomNavigationBar: CupertinoTabBar(
      currentIndex: _index,
      height:
          50 *
          (MediaQuery.textScalerOf(context).scale(10) / 10).clamp(1.0, 2.0),
      activeColor: SwiftPalette(context).accent,
      onTap: _select,
      backgroundColor: SwiftPalette(context).card,
      inactiveColor: SwiftPalette(context).secondary,
      border: Border(
        top: BorderSide(
          color: SwiftPalette(context).secondary.withValues(alpha: 0.10),
        ),
      ),
      items: [
        const BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.sun_max),
          activeIcon: Icon(CupertinoIcons.sun_max_fill),
          label: 'Bugün',
        ),
        const BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.cart),
          activeIcon: Icon(CupertinoIcons.cart_fill),
          label: 'Alışveriş',
        ),
        const BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.doc_text),
          activeIcon: Icon(CupertinoIcons.doc_text_fill),
          label: 'Masraflar',
        ),
        if (widget.account != null)
          const BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house),
            activeIcon: Icon(CupertinoIcons.house_fill),
            label: 'Evim',
          ),
        if (widget.account != null)
          const BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person_crop_circle),
            activeIcon: Icon(CupertinoIcons.person_crop_circle_fill),
            label: 'Hesabım',
          ),
      ],
    ),
  );
}
