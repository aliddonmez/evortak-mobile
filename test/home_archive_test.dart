import 'package:evortak_mobile/features/household/presentation/household_page.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/app/invitation_inbox.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/archives/domain/home_archive.dart';
import 'package:evortak_mobile/features/archives/application/home_archive_view_model.dart';
import 'package:evortak_mobile/features/archives/presentation/home_archive_page.dart';
import 'package:evortak_mobile/features/account/presentation/account_page.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';

import 'support/fake_auth.dart';
import 'support/fake_household.dart';

Map<String, dynamic> wire(String id) => {
  'homeID': id,
  'name': 'Eski ev',
  'archivedBy': 'ali',
  'authorizedReaderUID': 'ali',
  'reason': 'lastMember',
  'schemaVersion': 1,
  'createdAt': DateTime.utc(2026),
  'archivedAt': DateTime.utc(2027),
};
HomeArchive home(String id) => HomeArchive.decode(wire(id), id, 'ali');

class FakeArchive implements HomeArchiveRepository {
  List<HomeArchive> rows = [home('old')];
  bool closed = false, failed = false;
  int calls = 0;
  Completer<List<HomeArchive>>? waiting;
  final Map<String, Completer<List<ArchiveEntry>>> pending = {};
  @override
  Future<List<HomeArchive>> list() async {
    if (failed) throw StateError('offline');
    return waiting?.future ?? rows;
  }

  @override
  Future<HomeArchive> archive(String id) async {
    calls++;
    if (failed) throw StateError('debt');
    return home(id);
  }

  @override
  Future<List<ArchiveEntry>> records(HomeArchive a, ArchiveSection s) async =>
      pending[a.homeID]?.future ??
      [
        const ArchiveEntry('Kayıttaki görev', ['Tamamlanmış', 'Ali']),
      ];
  @override
  void close() {
    closed = true;
  }
}

void main() {
  test('AC-EV-41.1 exact archive schema rejects wrong identity/old fabricated data', () {
    expect(home('old').reader, 'ali');
    for (final change in [
      {'schemaVersion': 1.0},
      {'authorizedReaderUID': 'saner'},
      {'archivedAt': null},
      {'reason': 'oldHouse'},
      {'extra': 1},
    ]) {
      expect(
        () => HomeArchive.decode({...wire('old'), ...change}, 'old', 'ali'),
        throwsFormatException,
      );
    }
  });
  test('AC-EV-41.8 load failure retains valid list rather than replacing with empty', () async {
    final r = FakeArchive();
    final vm = HomeArchiveViewModel(r);
    await vm.load();
    r.failed = true;
    await vm.load();
    expect(vm.archives.length, 1);
    expect(vm.error, isNotNull);
    vm.dispose();
  });
  test(
    'AC-EV-41.8 late selected source cannot overwrite another archive',
    () async {
      final r = FakeArchive();
      r.pending['a'] = Completer();
      r.pending['b'] = Completer();
      final vm = HomeArchiveViewModel(r);
      final a = vm.select(home('a'), ArchiveSection.tasks);
      final b = vm.select(home('b'), ArchiveSection.shopping);
      r.pending['b']!.complete([const ArchiveEntry('B', [])]);
      await b;
      r.pending['a']!.complete([const ArchiveEntry('A', [])]);
      await a;
      expect(vm.selected!.homeID, 'b');
      expect(vm.entries.single.title, 'B');
      vm.dispose();
    },
  );
  test(
    'AC-EV-41.8 dispose hides UID data and late load cannot revive',
    () async {
      final r = FakeArchive()..waiting = Completer();
      final vm = HomeArchiveViewModel(r);
      final future = vm.load();
      vm.dispose();
      r.waiting!.complete([home('old')]);
      await future;
      expect(vm.archives, isEmpty);
      expect(r.closed, isTrue);
      await vm.load();
    },
  );
  test('AC-EV-41.3/8 archive failure never reports success', () async {
    final r = FakeArchive()..failed = true;
    final vm = HomeArchiveViewModel(r);
    expect(await vm.archiveHome('old'), isFalse);
    expect(vm.busy, isFalse);
    expect(vm.error, isNotNull);
    vm.dispose();
  });
  testWidgets(
    'AC-EV-41.7 last-member archive confirmation can be cancelled without writes',
    (t) async {
      final r = FakeArchive();
      final homeVM = HouseholdViewModel(
        repository: FakeHousehold(),
        userId: 'ali',
        verified: () => true,
      );
      homeVM.household = Household(
        id: 'live',
        name: 'Deneme ev',
        ownerId: 'ali',
        memberIds: ['ali'],
      );
      (homeVM.repository as FakeHousehold).value = homeVM.household;
      final invitations = InvitationViewModel(
        repository: FakeInvitations(),
        verified: () => true,
      );
      await t.pumpWidget(
        MaterialApp(
          home: HouseholdPage(
            home: homeVM,
            invitations: invitations,
            inbox: InvitationInbox(),
            archives: () => r,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Ev ayarları'));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Evi arşivle'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(find.text('Evi arşivle'));
      await t.pumpAndSettle();
      await t.tap(find.text('Evi arşivle'));
      await t.pumpAndSettle();
      expect(find.text('Arşivle'), findsOneWidget);
      await t.tap(find.text('Vazgeç'));
      await t.pumpAndSettle();
      expect(r.calls, 0);
      await t.pumpWidget(const SizedBox());
      homeVM.dispose();
      invitations.dispose();
    },
  );
  testWidgets(
    'AC-EV-41.7/8 archive page is readable at 320/2x and has no mutable source controls',
    (t) async {
      await t.binding.setSurfaceSize(const Size(320, 850));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final r = FakeArchive();
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: HomeArchivePage(repository: r),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Eski ev'));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Kayıttaki görev'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Kayıttaki görev'));
      await t.pumpAndSettle();
      expect(find.text('Tamamlanmış\nAli'), findsOneWidget);
      expect(find.text('Düzenle'), findsNothing);
      expect(find.text('Onayla'), findsNothing);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      expect(r.closed, isTrue);
    },
  );
  testWidgets(
    'AC-EV-41.7 account archive navigation works without active home and loses access on account change',
    (t) async {
      final auth = FakeAuth()
        ..current = const Account(
          id: 'ali',
          email: 'ali@example.test',
          verified: true,
        );
      final account = AccountViewModel(auth);
      final archives = FakeArchive();
      final ws = HouseholdWorkspace(
        account,
        (uid) => HouseholdModels(
          HouseholdViewModel(
            userId: uid,
            repository: FakeHousehold(),
            verified: () => true,
          ),
          InvitationViewModel(
            repository: FakeInvitations(),
            verified: () => true,
          ),
          archives: () => archives,
        ),
      );
      await t.pumpWidget(
        MaterialApp(
          home: AccountPage(model: account, visible: true, households: ws),
        ),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Ev arşivleri'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Ev arşivleri'));
      await t.pumpAndSettle();
      expect(find.text('Eski ev'), findsOneWidget);
      auth.current = null;
      auth.events.add(null);
      await t.pumpAndSettle();
      expect(find.text('Eski ev'), findsNothing);
      expect(archives.closed, isTrue);
      await t.pumpWidget(const SizedBox());
      ws.dispose();
      account.dispose();
    },
  );
}
