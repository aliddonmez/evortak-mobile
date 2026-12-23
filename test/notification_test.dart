import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/notifications/domain/notification_models.dart';
import 'package:evortak_mobile/features/notifications/domain/notification_plan.dart';
import 'package:evortak_mobile/features/notifications/domain/notification_repository.dart';
import 'package:evortak_mobile/features/notifications/application/notification_view_model.dart';
import 'package:evortak_mobile/features/notifications/presentation/notification_page.dart';
import 'package:evortak_mobile/features/tasks/domain/home_task.dart';

InboxNotification notice({
  String source = 'task',
  String type = 'taskClaimed',
  String home = 'home',
  String uid = 'saner',
  DateTime? hidden,
}) => InboxNotification(
  NotificationIntent(
    homeId: home,
    sourceId: source,
    revision: 2,
    type: type,
    actor: 'mert',
    recipient: uid,
  ),
  createdAt: DateTime.utc(2026, 12, 23),
  hiddenAt: hidden,
);

class FakeNotifications implements NotificationRepository {
  final prefs = StreamController<NotificationPreferences>.broadcast(sync: true),
      events = StreamController<InboxPage>.broadcast(sync: true);
  NotificationPreferences saved = const NotificationPreferences();
  List<InboxNotification> rows = [notice()];
  List<InboxNotification> next = [];
  bool failed = false, closed = false;
  int writes = 0, verified = 0;
  Completer<void>? gate;
  @override
  Stream<NotificationPreferences> watchPreferences() async* {
    yield saved;
    yield* prefs.stream;
  }

  @override
  Stream<InboxPage> watchInbox() async* {
    yield InboxPage(rows, hasMore: true);
    yield* events.stream;
  }

  @override
  Future<InboxPage> loadPage({String? afterId}) async {
    if (failed) throw StateError('offline');
    return InboxPage(afterId == null ? rows : next);
  }

  @override
  Future<void> savePreferences(NotificationPreferences p) async {
    if (failed) throw StateError('offline');
    writes++;
    saved = NotificationPreferences.decode({
      'uid': 'saner',
      'schemaVersion': 1,
      'revision': p.revision + 1,
      ...p.values,
      'updatedAt': DateTime.now(),
    }, 'saner');
    prefs.add(saved);
  }

  @override
  Future<void> markRead(String id) async {
    if (failed) throw StateError('offline');
    writes++;
  }

  @override
  Future<void> setHidden(String id, bool hidden) async {
    if (failed) throw StateError('offline');
    writes++;
  }

  @override
  Future<void> verifyHome(String homeId) async {
    verified++;
    if (gate != null) await gate!.future;
    if (failed) throw StateError('permission');
  }

  @override
  void close() {
    closed = true;
    prefs.close();
    events.close();
  }
}

Future<NotificationViewModel> started(FakeNotifications r) async {
  final m = NotificationViewModel(r, 'saner')
    ..setHome('home')
    ..start();
  for (var i = 0; i < 5; i++) {
    await Future<void>.value();
  }
  return m;
}

void main() {
  test('AC-EV-36.1 strict preferences default, UID and OS injection', () {
    expect(NotificationPreferences.decode(null, 'saner').inAppEnabled, true);
    final d = {
      'uid': 'saner',
      'schemaVersion': 1,
      'revision': 1,
      'inAppEnabled': true,
      'taskChanges': true,
      'payments': false,
      'invitations': true,
      'updatedAt': DateTime.now(),
    };
    expect(NotificationPreferences.decode(d, 'saner').payments, false);
    expect(
      () => NotificationPreferences.decode(d, 'ali'),
      throwsFormatException,
    );
    expect(
      () =>
          NotificationPreferences.decode({...d, 'deviceAlarm': true}, 'saner'),
      throwsFormatException,
    );
    expect(
      () => NotificationPreferences.decode({...d, 'revision': 0}, 'saner'),
      throwsFormatException,
    );
  });
  test(
    'AC-EV-36.1/4 strict notification owner, immutable identity and dates',
    () {
      final n = notice();
      final d = {...n.intent.data, 'createdAt': n.createdAt};
      expect(InboxNotification.decode(d, 'saner', pending: false).id, n.id);
      for (final mutation in [
        {'recipientUID': 'ali'},
        {'id': 'forged'},
        {'createdAt': null},
        {'text': 'forged'},
        {'type': 'anything'},
      ]) {
        expect(
          () => InboxNotification.decode(
            {...d, ...mutation},
            'saner',
            pending: false,
          ),
          throwsFormatException,
        );
      }
      expect(
        InboxNotification.decode(
          {...d, 'createdAt': null},
          'saner',
          pending: true,
        ).pending,
        true,
      );
    },
  );
  test(
    'AC-EV-36.2 planned recipient differs from claimant and actual actor',
    () {
      final old = HomeTask(
        id: 'task',
        title: 'Mutfak',
        personal: false,
        assignedTo: 'saner',
      );
      final plan = taskNotifications(
        'home',
        'mert',
        {'task': old},
        {'task': old.withClaim('mert')},
        3,
      );
      expect(plan.single.recipient, 'saner');
      expect(plan.single.type, 'taskClaimed');
      expect(
        taskNotifications(
          'home',
          'saner',
          {'task': old},
          {'task': old.withClaim('saner')},
          3,
        ),
        isEmpty,
      );
      expect(
        taskNotifications('home', 'mert', {'task': old}, {'task': old}, 3),
        isEmpty,
      );
      expect(
        taskNotifications(
          'home',
          'mert',
          {'task': old},
          {'task': old.withClaim('mert')},
          3,
        ).single.id,
        plan.single.id,
      );
      expect(
        taskNotifications(
          'home',
          'mert',
          {'task': old},
          {'task': old.withClaim('mert')},
          4,
        ).single.id,
        isNot(plan.single.id),
      );
    },
  );
  test(
    'AC-EV-36.2 task creation routes only new responsible, completion direct',
    () {
      final t = HomeTask(
        id: 'task',
        title: 'Mutfak',
        personal: false,
        assignedTo: 'saner',
      );
      expect(
        taskNotifications('home', 'ali', {}, {'task': t}, 1).single.type,
        'taskAssigned',
      );
      final done = HomeTask(
        id: 'task',
        title: t.title,
        personal: false,
        assignedTo: 'saner',
        done: true,
        completedBy: 'mert',
      );
      expect(
        taskNotifications(
          'home',
          'mert',
          {'task': t},
          {'task': done},
          2,
        ).single.type,
        'taskCompleted',
      );
    },
  );
  test(
    'AC-EV-36.6 category filters preserve stored events and no other account',
    () async {
      final r = FakeNotifications();
      final m = await started(r);
      expect(m.visible.length, 1);
      await m.preference('taskChanges', false);
      expect(m.visible, isEmpty);
      expect(r.rows.length, 1);
      await m.preference('taskChanges', true);
      expect(m.visible.length, 1);
      final other = FakeNotifications();
      expect(other.saved.taskChanges, true);
      other.close();
      m.dispose();
      final reopened = FakeNotifications()..saved = r.saved;
      final n = await started(reopened);
      expect(n.preferences.revision, 2);
      n.dispose();
    },
  );
  test(
    'AC-EV-36.6 read, hide, restore do not remove source or create events',
    () async {
      final r = FakeNotifications();
      final m = await started(r);
      final n = m.visible.single;
      await m.read(n);
      expect(m.unread, 0);
      await m.hide(m.visible.single, true);
      expect(m.visible, isEmpty);
      m.filterHidden(true);
      expect(m.visible.length, 1);
      await m.hide(m.visible.single, false);
      m.filterHidden(false);
      expect(m.visible.length, 1);
      expect(r.rows.length, 1);
      m.dispose();
    },
  );
  test('AC-EV-36.6 failure stays visible, errors not false success', () async {
    final r = FakeNotifications();
    final m = await started(r);
    r.failed = true;
    expect(await m.hide(m.visible.single, true), false);
    expect(m.visible.length, 1);
    expect(m.error, isNotNull);
    m.dispose();
  });
  test('AC-EV-36.6/7 home change during server link verification blocks late route', () async {
    final r = FakeNotifications();
    final m = await started(r);
    r.gate = Completer<void>();
    final open = m.open(m.visible.single);
    m.setHome('other');
    r.gate!.complete();
    expect(await open, false);
    expect(m.canOpen(m.visible.single), false);
    m.dispose();
  });
  test(
    'AC-EV-36.7 offline, old home and permission denied never open',
    () async {
      final r = FakeNotifications();
      final m = await started(r);
      r.events.add(InboxPage(r.rows, fromCache: true));
      expect(await m.open(r.rows.single), false);
      expect(r.verified, 0);
      r.events.add(InboxPage(r.rows));
      r.failed = true;
      expect(await m.open(r.rows.single), false);
      expect(r.verified, 1);
      m.dispose();
    },
  );
  test(
    'AC-EV-36.6 disposed UID cannot accept pending page or stream',
    () async {
      final r = FakeNotifications();
      final m = await started(r);
      m.dispose();
      expect(m.visible, isEmpty);
      expect(await m.preference('inAppEnabled', false), false);
      expect(r.writes, 0);
      expect(r.closed, true);
    },
  );
  test(
    'AC-EV-36.8 paginated inbox deduplicates and preserves old pages',
    () async {
      final r = FakeNotifications()..next = [notice(), notice(source: 'older')];
      final m = await started(r);
      await m.more();
      expect(m.visible.length, 2);
      expect(m.hasMore, false);
      r.events.add(InboxPage([notice()]));
      expect(m.visible.length, 2);
      m.dispose();
    },
  );
  testWidgets('AC-EV-36.8/9 320 and 2x, hidden cancellation and related link', (
    t,
  ) async {
    final r = FakeNotifications();
    final m = await started(r);
    int opened = 0, local = 0;
    t.view.physicalSize = const Size(320, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: NotificationPage(
            model: m,
            onOpen: (_, _) async {
              opened++;
            },
            onLocalSettings: () => local++,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.scrollUntilVisible(find.text('Gizle'), 400);
    await t.ensureVisible(find.text('Gizle'));
    await t.pumpAndSettle();
    await t.tap(find.text('Gizle'));
    await t.pumpAndSettle();
    await t.tap(find.text('Vazgeç'));
    await t.pumpAndSettle();
    expect(r.writes, 0);
    await t.ensureVisible(find.text('İlgili kaydı aç'));
    await t.tap(find.text('İlgili kaydı aç'));
    await t.pumpAndSettle();
    expect(opened, 1);
    expect(local, 0);
    expect(r.verified, 1);
    m.dispose();
  });
  testWidgets('AC-EV-36.7 destination guard hides content on membership loss', (
    t,
  ) async {
    final current = ValueNotifier(true);
    await t.pumpWidget(
      MaterialApp(
        home: NotificationTargetGuard(
          scope: current,
          current: () => current.value,
          child: const Text('özel masraf'),
        ),
      ),
    );
    expect(find.text('özel masraf'), findsOneWidget);
    current.value = false;
    await t.pump();
    expect(find.text('özel masraf'), findsNothing);
    expect(find.textContaining('erişimin yok'), findsOneWidget);
    current.dispose();
  });
}
