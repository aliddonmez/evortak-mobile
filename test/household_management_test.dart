import 'dart:async';

import 'package:evortak_mobile/core/data/request_deadline.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_household.dart';

void main() {
  test('AC-EV-16.1 aynı ev yenilenirken ve isim snapshotı beklenirken ad kaybolmaz', () async {
    final repo = FakeHousehold()
      ..value = sampleHouse()
      ..savedName = 'Ali';
    final vm = HouseholdViewModel(
      userId: 'A',
      repository: repo,
      verified: () => true,
    );
    await vm.start();
    repo.delayedLoad = Completer<Household?>();
    final refreshing = vm.load();
    expect(vm.loaded, true);
    expect(vm.members.single.displayName, 'Ali');
    repo.delayedMembers = Completer<List<HouseholdMember>>();
    repo.delayedLoad!.complete(sampleHouse());
    await flushAuth();
    expect(vm.members.single.displayName, 'Ali');
    repo.delayedMembers!.complete([const HouseholdMember('A', 'Yeni ad')]);
    await refreshing;
    expect(vm.members.single.displayName, 'Yeni ad');
    repo.events.add(null);
    expect(vm.members, isEmpty);
    vm.dispose();
    await repo.events.close();
  });
  test('AC-EV-16.2 geçici bağlantı hatası son evi korur ve retry yeniden abone olur', () async {
    final repo = FakeHousehold()
      ..value = sampleHouse()
      ..savedName = 'Ali';
    final vm = HouseholdViewModel(
      userId: 'A',
      repository: repo,
      verified: () => true,
    );
    await vm.start();
    repo.failure = const HouseholdFailure('Bağlantı yok', retryable: true);
    expect(await vm.load(), false);
    expect(vm.loaded, true);
    expect(vm.members.single.displayName, 'Ali');
    expect(vm.busy, false);
    repo.failure = null;
    await vm.start();
    expect(repo.watches, 2);
    expect(vm.error, isNull);
    vm.dispose();
    await repo.events.close();
  });
  test('AC-EV-16.2 bekleme sınırlıdır; geç sonuç iptal edilmiş veya başarı diye sunulmaz', () async {
    final pending = Completer<int>();
    final result = requestWithDeadline(
      () => pending.future,
      limit: const Duration(milliseconds: 5),
    );
    await expectLater(result, throwsA(isA<TimeoutException>()));
    pending.complete(
      42,
    ); // A deadline never cancels the transport or applies a late UI result.
    expect(await requestWithDeadline(() async => 7), 7);
  });
  test('AC-EV-16.3/4 owner çıkarma ve kapatma, üye/kendi çıkarma ret ve hata koruması', () async {
    final repo = FakeHousehold()..value = sampleHouse(members: ['A', 'B']);
    final vm = HouseholdViewModel(
      userId: 'A',
      repository: repo,
      verified: () => true,
    );
    await vm.start();
    expect(await vm.removeMember('A'), false);
    expect(repo.removals, 0);
    expect(await vm.removeMember('B'), true);
    expect(vm.household!.memberIds, ['A']);
    repo.failure = const HouseholdFailure('Ret');
    expect(await vm.deleteHome(), false);
    expect(vm.household, isNotNull);
    repo.failure = null;
    expect(await vm.deleteHome(), true);
    expect(vm.household, isNull);
    expect(vm.members, isEmpty);
    vm.dispose();
    await repo.events.close();
    final memberRepo = FakeHousehold()
      ..value = sampleHouse(members: ['A', 'B']);
    final member = HouseholdViewModel(
      userId: 'B',
      repository: memberRepo,
      verified: () => true,
    );
    await member.start();
    expect(await member.deleteHome(), false);
    expect(await member.removeMember('A'), false);
    expect(memberRepo.deletions, 0);
    expect(memberRepo.removals, 0);
    member.dispose();
    await memberRepo.events.close();
  });
  test(
    'AC-EV-16.5 aktif geçmiş silinmez; hata listeyi korur; pasif davet silinir',
    () async {
      final active = sampleInvitation();
      final old = HouseholdInvitation(
        id: 'b' * 64,
        householdId: 'home',
        householdName: 'Bizim Ev',
        createdBy: 'A',
        expiresAt: DateTime(2020),
        status: 'revoked',
      );
      final repo = FakeInvitations()..values = [active, old];
      final vm = InvitationViewModel(
        repository: repo,
        verified: () => true,
        now: () => DateTime(2026),
      );
      await vm.load('home');
      expect(await vm.removeHistory(active), false);
      expect(repo.historyRemovals, 0);
      repo.failure = const HouseholdFailure('Ret');
      expect(await vm.removeHistory(old), false);
      expect(vm.invitations.length, 2);
      repo.failure = null;
      expect(await vm.removeHistory(old), true);
      expect(vm.invitations, [active]);
      vm.dispose();
    },
  );
  test('AC-EV-16.1 ev değişince geç gelen davet listesi geri dönmez', () async {
    final repo = FakeInvitations()
      ..delayedList = Completer<List<HouseholdInvitation>>();
    final vm = InvitationViewModel(repository: repo, verified: () => true);
    final old = vm.load('old-home');
    final pending = repo.delayedList!;
    vm.clearForHome();
    repo.delayedList = null;
    expect(await vm.load('new-home'), true);
    pending.complete([sampleInvitation()]);
    expect(await old, false);
    expect(vm.invitations, isEmpty);
    expect(vm.busy, false);
    vm.dispose();
  });
  test('AC-EV-16.9/10 üye kendi ayrılır, owner ayrılmaz; hata ve çift istek korunur', () async {
    final repo = FakeHousehold()
      ..value = sampleHouse(owner: 'B', members: ['B', 'A']);
    final vm = HouseholdViewModel(
      userId: 'A',
      repository: repo,
      verified: () => true,
    );
    await vm.start();
    repo.failure = const HouseholdFailure('İnternet yok');
    expect(await vm.leaveHome(), false);
    expect(vm.household, isNotNull);
    expect(repo.departures, 0);
    repo.failure = null;
    repo.delayedLeave = Completer<void>();
    final pending = vm.leaveHome();
    expect(await vm.leaveHome(), false);
    expect(repo.departures, 1);
    repo.delayedLeave!.complete();
    expect(await pending, true);
    expect(vm.household, isNull);
    expect(vm.members, isEmpty);
    vm.dispose();
    await repo.events.close();
    final ownerRepo = FakeHousehold()..value = sampleHouse();
    final owner = HouseholdViewModel(
      userId: 'A',
      repository: ownerRepo,
      verified: () => true,
    );
    await owner.start();
    expect(await owner.leaveHome(), false);
    expect(ownerRepo.departures, 0);
    expect(owner.household, isNotNull);
    owner.dispose();
    await ownerRepo.events.close();
  });
}
