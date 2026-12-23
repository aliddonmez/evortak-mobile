import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/app/notification_workspace.dart';
import 'package:evortak_mobile/features/notifications/application/notification_view_model.dart';
import 'package:evortak_mobile/features/notifications/presentation/notification_entry.dart';
import 'package:evortak_mobile/features/notifications/presentation/notification_page.dart';
import 'package:evortak_mobile/features/tasks/application/task_view_model.dart';
import 'package:evortak_mobile/features/tasks/presentation/task_page.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';
import 'package:evortak_mobile/features/reminders/application/task_reminder_view_model.dart';
import 'package:evortak_mobile/features/reminders/presentation/task_reminder_settings.dart';

import 'notification_test.dart' as fixtures;
import 'task_reminders_test.dart' as alarms;
import 'support/memory_repository.dart';

class EntryWorkspace extends ChangeNotifier implements NotificationWorkspace {
  EntryWorkspace(this.model);
  @override
  NotificationViewModel? model;
  void revoke() {
    model = null;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'AC-EV-37.3/4 Today bell shows unread badge and guarded inbox, keeps local alarm reachable',
    (t) async {
      final model = await fixtures.started(fixtures.FakeNotifications());
      final workspace = EntryWorkspace(model);
      final native = alarms.FakeReminders();
      final reminders = TaskReminderViewModel(native);
      final tasks = TaskViewModel(MemoryRepository<HomeTask>());
      await tasks.load();
      await t.pumpWidget(
        MaterialApp(
          home: TaskPage(
            model: tasks,
            notifications: workspace,
            reminders: reminders,
            onNotificationOpen: (_, _) async {},
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(Badge), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      await t.tap(find.byTooltip('Bildirimler (1 okunmamış, yüklenenlerde)'));
      await t.pumpAndSettle();
      expect(find.byType(NotificationPage), findsOneWidget);
      await t.scrollUntilVisible(
        find.text('Bu cihazdaki görev / fatura alarmları'),
        250,
      );
      await t.ensureVisible(find.text('Bu cihazdaki görev / fatura alarmları'));
      await t.pumpAndSettle();
      await t.tap(find.text('Bu cihazdaki görev / fatura alarmları'));
      await t.pumpAndSettle();
      expect(find.byType(TaskReminderSettings), findsOneWidget);
      expect(native.requests, 0);
      await t.pageBack();
      await t.pumpAndSettle();
      workspace.revoke();
      await t.pumpAndSettle();
      expect(find.byType(NotificationPage), findsNothing);
      expect(find.textContaining('erişimin yok'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      tasks.dispose();
      reminders.dispose();
      model.dispose();
      workspace.dispose();
    },
  );
  testWidgets('AC-EV-37.4 inbox unavailable keeps original bell action', (
    t,
  ) async {
    final workspace = EntryWorkspace(null);
    int opened = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotificationEntry(
            workspace: workspace,
            compact: true,
            onOpen: (_, _) async {},
            onUnavailable: () => opened++,
          ),
        ),
      ),
    );
    await t.tap(find.byTooltip('Hatırlatma ayarları'));
    expect(opened, 1);
    expect(find.byType(Badge), findsNothing);
    workspace.dispose();
  });
  testWidgets(
    'AC-EV-37.2/3 Account entry fits 320 and 2x and visibly opens same inbox',
    (t) async {
      final model = await fixtures.started(fixtures.FakeNotifications()),
          workspace = EntryWorkspace(null);
      workspace.model = model;
      t.view.physicalSize = const Size(320, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: NotificationEntry(
                workspace: workspace,
                onOpen: (_, _) async {},
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.text('Bildirimler'), findsOneWidget);
      await t.tap(find.text('Bildirimler'));
      await t.pumpAndSettle();
      expect(find.byType(NotificationPage), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      model.dispose();
      workspace.dispose();
    },
  );
}
