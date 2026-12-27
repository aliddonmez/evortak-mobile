import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoButton;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/admin_transfers/domain/admin_transfer.dart';
import 'package:evortak_mobile/features/admin_transfers/domain/admin_transfer_repository.dart';
import 'package:evortak_mobile/features/admin_transfers/application/admin_transfer_view_model.dart';
import 'package:evortak_mobile/features/admin_transfers/presentation/admin_transfer_page.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/notifications/domain/notification_models.dart';

import 'support/fake_household.dart';

import 'package:evortak_mobile/app/invitation_inbox.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/presentation/household_page.dart';

AdminTransfer sample({
  String status = 'pending',
  String to = 'saner',
  String? key,
}) => AdminTransfer(
  id: 'offer',
  homeId: 'home',
  from: 'ali',
  to: to,
  membershipKey: key ?? 'c' * 64,
  status: status,
  revision: status == 'pending' ? 1 : 2,
  createdAt: DateTime.utc(2026, 12, 23),
  decidedAt: status == 'pending' ? null : DateTime.utc(2026, 12, 23, 1),
  decidedBy: status == 'pending'
      ? null
      : status == 'cancelled'
      ? 'ali'
      : to,
);

class FakeTransfers implements AdminTransferRepository {
  FakeTransfers({this.uid = 'ali', this.items = const []});
  final String uid;
  List<AdminTransfer> items;
  final stream = StreamController<AdminTransferFeed>.broadcast(sync: true);
  bool failed = false, closed = false, cache = false;
  int offers = 0, decisions = 0;
  String? requestedId;
  Completer<AdminTransferFeed>? delayedLoad;
  Completer<void>? hold;
  AdminTransferFeed get feed => AdminTransferFeed(
    items,
    membershipKey: uid == 'ali'
        ? ''
        : uid == 'saner'
        ? 'c' * 64
        : 'd' * 64,
    fromCache: cache,
  );
  @override
  Stream<AdminTransferFeed> watch() async* {
    yield feed;
    yield* stream.stream;
  }

  @override
  Future<AdminTransferFeed> load({String? requestId}) async {
    requestedId = requestId;
    if (failed) throw StateError('offline');
    return delayedLoad?.future ?? feed;
  }

  @override
  Future<void> offer(String id, String target) async {
    await hold?.future;
    if (failed) throw const FormatException('Bağlantı yok');
    offers++;
    items = [
      AdminTransfer(
        id: id,
        homeId: 'home',
        from: uid,
        to: target,
        membershipKey: 'c' * 64,
        status: 'pending',
        revision: 1,
        createdAt: DateTime.now(),
      ),
      ...items,
    ];
    stream.add(feed);
  }

  @override
  Future<void> decide(AdminTransfer r, String status) async {
    await hold?.future;
    if (failed) throw const FormatException('Bağlantı yok');
    decisions++;
    items = [
      for (final item in items)
        item.id == r.id
            ? AdminTransfer.decode({
                ...item.data,
                'status': status,
                'revision': 2,
                'decidedAt': DateTime.now(),
                'decidedBy': uid,
              })
            : item,
    ];
    stream.add(feed);
  }

  @override
  void close() {
    if (closed) return;
    closed = true;
    stream.close();
  }
}

Future<({HouseholdViewModel home, FakeHousehold source})> household(
  String uid, {
  String owner = 'ali',
}) async {
  final r = FakeHousehold()
    ..value = Household(
      id: 'home',
      name: 'Ev',
      ownerId: owner,
      memberIds: ['ali', 'saner', 'mert'],
    )
    ..displayNames = {'ali': 'Ali', 'saner': 'Saner', 'mert': 'Mert'};
  final h = HouseholdViewModel(
    userId: uid,
    repository: r,
    verified: () => true,
  );
  await h.start();
  return (home: h, source: r);
}

Future<void> micro() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.value();
  }
}

void main() {
  test(
    'AC-EV-38.9 in-flight action cannot claim success after scope loss',
    () async {
      final h = await household('ali'), r = FakeTransfers();
      final m = AdminTransferViewModel(r, h.home, 'home')..start();
      await micro();
      r.hold = Completer<void>();
      final op = m.offer('saner');
      h.source.events.add(null);
      await micro();
      r.hold!.complete();
      expect(await op, false);
      expect(m.items, isEmpty);
      expect(m.message, isNull);
      m.dispose();
      h.home.dispose();
      await h.source.events.close();
    },
  );
  testWidgets(
    'AC-EV-38.8 notification source focuses exact terminal request without accepting it',
    (t) async {
      final h = await household('saner'),
          r = FakeTransfers(
            uid: 'saner',
            items: [sample(status: 'rejected')],
          );
      await t.pumpWidget(
        MaterialApp(
          home: AdminTransferPage(
            home: h.home,
            homeId: 'home',
            repository: r,
            requestId: 'offer',
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(r.requestedId, 'offer');
      expect(find.text('Bildirimdeki talep'), findsOneWidget);
      expect(find.text('Kabul et'), findsNothing);
      expect(r.decisions, 0);
      await t.pumpWidget(const SizedBox());
      h.home.dispose();
      await h.source.events.close();
    },
  );
  testWidgets(
    'AC-EV-38.10 household entry opens separate transfer route through injected factory',
    (t) async {
      final h = await household('ali'),
          r = FakeTransfers(),
          inbox = InvitationInbox();
      final invitations = InvitationViewModel(
        repository: FakeInvitations(),
        verified: () => true,
        actions: FakeInvitationActions(),
      );
      String? requestedHome;
      await t.pumpWidget(
        MaterialApp(
          home: HouseholdPage(
            home: h.home,
            invitations: invitations,
            inbox: inbox,
            adminTransfers: (id) {
              requestedHome = id;
              return r;
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      final settings = find.text('Ev ayarları');
      await t.scrollUntilVisible(
        settings,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(settings);
      await t.pumpAndSettle();
      final transfer = find.widgetWithText(CupertinoButton, 'Yönetici devri');
      await t.ensureVisible(transfer);
      await t.pumpAndSettle();
      await t.tap(transfer);
      await t.pumpAndSettle();
      expect(find.byType(AdminTransferPage), findsOneWidget);
      expect(requestedHome, 'home');
      await t.pageBack();
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      final listsBefore = (invitations.repository as FakeInvitations).lists;
      h.source.events.add(
        Household(
          id: 'home',
          name: 'Ev',
          ownerId: 'ali',
          memberIds: ['ali', 'saner', 'mert'],
          adminEpoch: 'new-era',
        ),
      );
      await t.pumpAndSettle();
      expect(
        (invitations.repository as FakeInvitations).lists,
        greaterThan(listsBefore),
      );
      await t.pumpWidget(const SizedBox());
      h.home.dispose();
      invitations.dispose();
      inbox.dispose();
      await h.source.events.close();
    },
  );

  test('AC-EV-38.1 exact schema, terminal actor and pending dates', () {
    expect(AdminTransfer.decode(sample().data).pending, true);
    for (final patch in [
      {'toUID': 'ali'},
      {'revision': 2},
      {'revision': 1.0},
      {'decidedBy': 'saner'},
      {'createdAt': null},
      {'targetMembershipKey': 'forged'},
      {'extra': true},
    ]) {
      expect(
        () => AdminTransfer.decode({...sample().data, ...patch}),
        throwsFormatException,
      );
    }
    expect(
      AdminTransfer.decode({
        ...sample().data,
        'createdAt': null,
      }, pendingWrites: true).createdAt,
      isNull,
    );
    expect(
      () => AdminTransfer.decode({
        ...sample(status: 'accepted').data,
        'decidedBy': 'mert',
      }),
      throwsFormatException,
    );
  });
  test(
    'AC-EV-38.2/4 domain actors, self/absent/pending and membership generation',
    () {
      void offer(String actor, String target, {String? pending}) =>
          AdminTransfer.offer(
            actor: actor,
            owner: 'ali',
            target: target,
            members: {'ali', 'saner', 'mert'},
            existing: pending,
          );
      expect(() => offer('mert', 'saner'), throwsFormatException);
      expect(() => offer('ali', 'ali'), throwsFormatException);
      expect(() => offer('ali', 'outsider'), throwsFormatException);
      expect(
        () => offer('ali', 'saner', pending: 'other'),
        throwsFormatException,
      );
      offer('ali', 'saner');
      void decide(
        String actor,
        String action, {
        String key = '',
        String owner = 'ali',
        String pointer = 'offer',
      }) => sample().decide(
        actor: actor,
        owner: owner,
        members: {'ali', 'saner', 'mert'},
        pointer: pointer,
        currentMembershipKey: key,
        action: action,
      );
      expect(() => decide('ali', 'accepted'), throwsFormatException);
      expect(() => decide('mert', 'rejected'), throwsFormatException);
      expect(
        () => decide('saner', 'accepted', key: 'd' * 64),
        throwsFormatException,
      );
      expect(
        () => decide('saner', 'accepted', key: 'c' * 64, pointer: 'stale'),
        throwsFormatException,
      );
      decide('saner', 'accepted', key: 'c' * 64);
      decide('ali', 'cancelled');
    },
  );
  test(
    'AC-EV-38.2/5 VM never changes owner before or after unobserved decision',
    () async {
      final h = await household('ali'), r = FakeTransfers();
      final m = AdminTransferViewModel(r, h.home, 'home', makeId: () => 'offer')
        ..start();
      await micro();
      expect(m.canOffer, true);
      await m.offer('saner');
      expect(r.offers, 1);
      expect(h.home.household!.ownerId, 'ali');
      expect(m.canOffer, false);
      expect(m.canCancel(m.pending!), true);
      m.dispose();
      h.home.dispose();
      await h.source.events.close();
      final target = await household('saner'),
          repo = FakeTransfers(uid: 'saner', items: [sample()]);
      final vm = AdminTransferViewModel(repo, target.home, 'home')..start();
      await micro();
      expect(vm.canDecide(sample()), true);
      await vm.decide(sample(), 'accepted');
      expect(target.home.household!.ownerId, 'ali');
      expect(vm.items.single.status, 'accepted');
      vm.dispose();
      target.home.dispose();
      await target.source.events.close();
    },
  );
  test('AC-EV-38.4/9 non-target and cache cannot decide, target rejoin stale key blocked', () async {
    final h = await household('mert'),
        r = FakeTransfers(uid: 'mert', items: [sample()]);
    final m = AdminTransferViewModel(r, h.home, 'home')..start();
    await micro();
    expect(m.canOffer, false);
    expect(m.canDecide(sample()), false);
    expect(await m.decide(sample(), 'accepted'), false);
    expect(r.decisions, 0);
    m.dispose();
    h.home.dispose();
    await h.source.events.close();
    final target = await household('saner'),
        repo = FakeTransfers(
          uid: 'saner',
          items: [sample(key: 'd' * 64)],
        );
    final vm = AdminTransferViewModel(repo, target.home, 'home')..start();
    await micro();
    expect(vm.staleTarget(vm.pending!), true);
    expect(vm.canDecide(vm.pending!), false);
    repo.items = [sample()];
    repo.cache = true;
    repo.stream.add(repo.feed);
    expect(vm.canDecide(sample()), false);
    vm.dispose();
    target.home.dispose();
    await target.source.events.close();
  });
  test('AC-EV-38.9 late load and action after lost home cannot expose or claim success', () async {
    final h = await household('ali'),
        r = FakeTransfers()..delayedLoad = Completer<AdminTransferFeed>();
    final m = AdminTransferViewModel(r, h.home, 'home')..start();
    await micro();
    h.source.events.add(null);
    await micro();
    r.delayedLoad!.complete(AdminTransferFeed([sample()], membershipKey: ''));
    await micro();
    expect(m.current, false);
    expect(m.items, isEmpty);
    expect(await m.offer('saner'), false);
    m.dispose();
    h.home.dispose();
    await h.source.events.close();
  });
  test(
    'AC-EV-38.9 failed decision retains pending and visible error',
    () async {
      final h = await household('saner'),
          r = FakeTransfers(uid: 'saner', items: [sample()]);
      final m = AdminTransferViewModel(r, h.home, 'home')..start();
      await micro();
      r.failed = true;
      expect(await m.decide(sample(), 'accepted'), false);
      expect(m.pending, isNotNull);
      expect(m.error, 'Bağlantı yok');
      expect(h.home.household!.ownerId, 'ali');
      m.dispose();
      h.home.dispose();
      await h.source.events.close();
    },
  );
  test('AC-EV-38.8 all transfer events decode privately and share management preference', () {
    for (final status in ['pending', 'accepted', 'rejected', 'cancelled']) {
      final type = 'adminTransfer_$status';
      final intent = NotificationIntent(
        homeId: 'home',
        sourceId: 'offer',
        revision: status == 'pending' ? 1 : 2,
        type: type,
        actor: 'ali',
        recipient: 'saner',
      );
      final n = InboxNotification.decode(
        {...intent.data, 'createdAt': DateTime.now()},
        'saner',
        pending: false,
      );
      expect(n.message, isNotEmpty);
      expect(const NotificationPreferences().allows(n), true);
      expect(
        const NotificationPreferences(invitations: false).allows(n),
        false,
      );
    }
  });
  testWidgets(
    'AC-EV-38.10 target screen confirms/cancels at 320/2x and records no early role',
    (t) async {
      final h = await household('saner'),
          r = FakeTransfers(uid: 'saner', items: [sample()]);
      t.view.physicalSize = const Size(320, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: AdminTransferPage(
              home: h.home,
              homeId: 'home',
              repository: r,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.scrollUntilVisible(find.text('Kabul et'), 200);
      await t.ensureVisible(find.text('Kabul et'));
      await t.pumpAndSettle();
      await t.tap(find.text('Kabul et'));
      await t.pumpAndSettle();
      await t.tap(find.text('Vazgeç'));
      await t.pumpAndSettle();
      expect(r.decisions, 0);
      expect(h.home.household!.ownerId, 'ali');
      await t.tap(find.text('Kabul et'));
      await t.pumpAndSettle();
      await t.tap(find.text('Onayla'));
      await t.pumpAndSettle();
      expect(r.decisions, 1);
      expect(h.home.household!.ownerId, 'ali');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      h.home.dispose();
      await h.source.events.close();
    },
  );
  testWidgets(
    'AC-EV-38.10 other member sees pending but no decision or offer controls',
    (t) async {
      final h = await household('mert'),
          r = FakeTransfers(uid: 'mert', items: [sample()]);
      await t.pumpWidget(
        MaterialApp(
          home: AdminTransferPage(home: h.home, homeId: 'home', repository: r),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Kabul et'), findsNothing);
      expect(find.text('Reddet'), findsNothing);
      expect(find.text('Teklif gönder'), findsNothing);
      await t.pumpWidget(const SizedBox());
      h.home.dispose();
      await h.source.events.close();
    },
  );
  testWidgets(
    'AC-EV-38.10 manager selects target and offers, then can cancel only',
    (t) async {
      final h = await household('ali'), r = FakeTransfers();
      await t.pumpWidget(
        MaterialApp(
          home: AdminTransferPage(home: h.home, homeId: 'home', repository: r),
        ),
      );
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Saner'));
      await t.pumpAndSettle();
      await t.tap(find.text('Saner'));
      await t.pump();
      await t.ensureVisible(find.text('Teklif gönder'));
      await t.pumpAndSettle();
      await t.tap(find.text('Teklif gönder'));
      await t.pumpAndSettle();
      await t.tap(find.text('Onayla'));
      await t.pumpAndSettle();
      expect(r.offers, 1);
      expect(find.text('Teklifi iptal et'), findsOneWidget);
      expect(find.text('Kabul et'), findsNothing);
      await t.pumpWidget(const SizedBox());
      h.home.dispose();
      await h.source.events.close();
    },
  );
}
