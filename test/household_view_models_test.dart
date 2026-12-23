import 'dart:async';

import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_household.dart';

void main() {
  test(
    'AC-EV-15.1 doğrulanmamış hesap ve geçersiz ev/ad veri kaynağına yazmaz',
    () async {
      final repository = FakeHousehold();
      var verified = false;
      final model = HouseholdViewModel(
        userId: 'A',
        repository: repository,
        verified: () => verified,
      );
      expect(await model.create('Bizim Ev'), false);
      expect(repository.creates, 0);
      verified = true;
      expect(await model.create(' '), false);
      expect(repository.creates, 0);
      expect(await model.create(' Bizim Ev '), true);
      expect(model.household?.name, 'Bizim Ev');
      expect(model.isOwner, true);
      expect(await model.saveName(' '), false);
      expect(repository.nameWrites, 0);
      expect(await model.saveName(' Üye A '), true);
      expect(repository.savedName, 'Üye A');
      model.dispose();
      await repository.events.close();
    },
  );

  test('AC-EV-15.7 geç ev okuması üyelik kaybını geri açmaz, retry izlemeyi yeniler', () async {
    final repository = FakeHousehold()..value = sampleHouse();
    final model = HouseholdViewModel(
      userId: 'A',
      repository: repository,
      verified: () => true,
    );
    await model.start();
    expect(model.household, isNotNull);
    repository.delayedLoad = Completer<Household?>();
    final old = model.load();
    repository.events.addError(const HouseholdFailure('Üyelik kayboldu'));
    expect(model.household, isNull);
    repository.delayedLoad!.complete(sampleHouse());
    await old;
    expect(model.household, isNull);
    repository.delayedLoad = null;
    await model.start();
    expect(repository.watches, 2);
    expect(model.household, isNotNull);
    model.dispose();
    await repository.events.close();
  });

  test('AC-EV-15.7 eski üye isimleri yeni eve taşınmaz', () async {
    final repository = FakeHousehold();
    final model = HouseholdViewModel(
      userId: 'A',
      repository: repository,
      verified: () => true,
    );
    await model.start();
    repository.delayedMembers = Completer<List<HouseholdMember>>();
    repository.events.add(sampleHouse());
    expect(model.membersLoading, true);
    repository.events.add(null);
    repository.delayedMembers!.complete([
      const HouseholdMember('A', 'Eski isim'),
    ]);
    await flushAuth();
    expect(model.household, isNull);
    expect(model.members, isEmpty);
    model.dispose();
    await repository.events.close();
  });

  test('AC-EV-15.7 çift ev oluşturma gönderilmez, hata sonrası kayıt varmış görünmez', () async {
    final repository = FakeHousehold()..delayedCreate = Completer<Household>();
    final model = HouseholdViewModel(
      userId: 'A',
      repository: repository,
      verified: () => true,
    );
    final first = model.create('Bizim Ev');
    expect(await model.create('İkinci Ev'), false);
    expect(repository.creates, 1);
    repository.delayedCreate!.completeError(const HouseholdFailure('offline'));
    expect(await first, false);
    expect(model.household, isNull);
    expect(model.error, 'offline');
    expect(model.busy, false);
    model.dispose();
    await repository.events.close();
  });

  test(
    'AC-EV-15.2 önizleme kabul etmez ve değiştirilen linkin geç sonucu açılmaz',
    () async {
      final repository = FakeInvitations()
        ..delayedPreview = Completer<HouseholdInvitation>();
      final model = InvitationViewModel(
        repository: repository,
        verified: () => true,
        now: () => DateTime(2026),
      );
      final pending = model.inspect(InvitationLink.forToken('a' * 64));
      model.clearPreview();
      repository.delayedPreview!.complete(sampleInvitation());
      await pending;
      expect(model.preview, isNull);
      expect(repository.accepts, 0);
      expect(model.joined, false);
      model.dispose();
    },
  );

  test(
    'AC-EV-15.5 onayda gösterilen davet değişmişse yeni davet kabul edilmez',
    () async {
      final repository = FakeInvitations();
      final model = InvitationViewModel(
        repository: repository,
        verified: () => true,
        now: () => DateTime(2026),
      );
      await model.inspect(InvitationLink.forToken('a' * 64));
      await model.inspect(InvitationLink.forToken('b' * 64));
      expect(await model.accept(expectedId: 'a' * 64), false);
      expect(repository.accepts, 0);
      expect(model.joined, false);
      repository.delayedAccept = Completer<void>();
      final first = model.accept(expectedId: 'b' * 64);
      expect(await model.accept(expectedId: 'b' * 64), false);
      repository.delayedAccept!.complete();
      expect(await first, true);
      expect(repository.accepts, 1);
      expect(model.joined, true);
      model.dispose();
    },
  );

  test(
    'AC-EV-15.9 kopyala/paylaş ayrı ve iptal başarısı teslim diye sunulmaz',
    () async {
      final repository = FakeInvitations()..values = [sampleInvitation()];
      final actions = FakeInvitationActions();
      final model = InvitationViewModel(
        repository: repository,
        verified: () => true,
        actions: actions,
        now: () => DateTime(2026),
      );
      await model.load('home');
      expect(await model.copy(model.invitations.single), true);
      expect(actions.copies, 1);
      await model.share(model.invitations.single, (
        x: 0,
        y: 0,
        width: 10,
        height: 10,
      ));
      expect(actions.shares, 1);
      expect(model.message, isNull);
      repository.failure = const HouseholdFailure('offline');
      expect(await model.revoke(model.invitations.single), false);
      expect(model.invitations.length, 1);
      expect(model.error, 'offline');
      repository.failure = null;
      await model.revoke(model.invitations.single);
      expect(model.invitations, isEmpty);
      model.dispose();
    },
  );

  test(
    'AC-EV-15.7 A hesabının gecikmiş işlemi B workspace durumunu açmaz',
    () async {
      final auth = FakeAuth();
      final account = AccountViewModel(auth);
      final repositories = <String, FakeHousehold>{};
      final workspace = HouseholdWorkspace(account, (uid) {
        final repo = repositories[uid] = FakeHousehold();
        return HouseholdModels(
          HouseholdViewModel(
            userId: uid,
            repository: repo,
            verified: () => true,
          ),
          InvitationViewModel(
            repository: FakeInvitations(),
            verified: () => true,
          ),
        );
      });
      await flushAuth();
      expect(workspace.models, isNull);
      auth.emit(const Account(id: 'A', email: 'a@example.com', verified: true));
      final old = workspace.models!;
      repositories['A']!.delayedLoad = Completer<Household?>();
      final pending = old.home.load();
      auth.emit(const Account(id: 'B', email: 'b@example.com', verified: true));
      repositories['A']!.delayedLoad!.complete(sampleHouse());
      await pending;
      expect(workspace.models!.home.userId, 'B');
      expect(workspace.models!.home.household, isNull);
      expect(await old.home.create('Eski form'), false);
      auth.events.addError(const AccountFailure('session lost'));
      expect(workspace.models, isNull);
      workspace.dispose();
      account.dispose();
      await auth.close();
      for (final repo in repositories.values) {
        await repo.events.close();
      }
    },
  );
}
