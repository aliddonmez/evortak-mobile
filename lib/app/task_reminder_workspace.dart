import 'finance_workspace.dart';
import '../features/expenses/application/finance_view_model.dart';
import '../features/expenses/domain/bill_reminder_plan.dart';

import '../features/account/application/account_view_model.dart';
import '../features/reminders/application/task_reminder_view_model.dart';
import '../features/reminders/domain/task_reminder_plan.dart';
import '../features/tasks/application/task_view_model.dart';
import 'personal_workspace.dart';
import 'shared_task_workspace.dart';

// P-EV-28.2: bind both sources, including currently hidden personal/shared tab.
class TaskReminderWorkspace {
  TaskReminderWorkspace(
    this.account,
    this.personal,
    this.shared,
    this.reminders, [
    this.finance,
  ]) {
    account.addListener(_sync);
    personal.addListener(_sync);
    shared?.addListener(_sync);
    finance?.addListener(_sync);
    _sync();
  }
  final AccountViewModel account;
  final PersonalWorkspace personal;
  final SharedTaskWorkspace? shared;
  final TaskReminderViewModel reminders;
  final FinanceWorkspace? finance;
  FinanceViewModel? _finance;
  TaskViewModel? _personal;
  TaskViewModel? _shared;
  void _sync() {
    final nextPersonal = personal.models?.tasks;
    final nextShared = shared?.model;
    if (!identical(_personal, nextPersonal)) {
      _personal?.removeListener(_sync);
      _personal = nextPersonal;
      _personal?.addListener(_sync);
    }
    if (!identical(_shared, nextShared)) {
      _shared?.removeListener(_sync);
      _shared = nextShared;
      _shared?.addListener(_sync);
    }
    final nextFinance = finance?.model;
    if (!identical(_finance, nextFinance)) {
      _finance?.removeListener(_sync);
      _finance = nextFinance;
      _finance?.addListener(_sync);
    }
    final key = personal.scopeKey ?? 'inactive';
    final now = DateTime.now();
    final plan = [
      ...planTaskReminders(
        personal: _personal?.loaded == true ? _personal!.records : [],
        shared: _shared?.loaded == true ? _shared!.records : [],
        userId: account.ready ? account.account?.id : null,
        now: now,
      ),
      ...planBillReminders(
        _finance?.loaded == true ? _finance!.records : [],
        actor: account.ready ? account.account?.id : null,
        now: now,
      ),
    ];
    plan.sort((a, b) {
      final date = a.at.compareTo(b.at);
      return date == 0 ? a.key.compareTo(b.key) : date;
    });
    reminders.update(
      '$key|${shared?.scopeKey ?? '-'}|${finance?.scopeKey ?? '-'}',
      key,
      plan.take(60).toList(),
    );
  }

  void refresh() {
    _sync();
    reminders.refresh();
  }

  void dispose() {
    account.removeListener(_sync);
    personal.removeListener(_sync);
    shared?.removeListener(_sync);
    finance?.removeListener(_sync);
    _finance?.removeListener(_sync);
    _personal?.removeListener(_sync);
    _shared?.removeListener(_sync);
    reminders.dispose();
  }
}
