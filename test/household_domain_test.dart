import 'package:evortak_mobile/app/invitation_inbox.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'AC-EV-15.1 ev ve ad sınırları UTF-16 ile doğrulanır, üyeler değişmez',
    () {
      for (final name in ['', ' ', 'A', 'x' * 61, '😀' * 31]) {
        expect(
          () => HouseholdRules.name(name),
          throwsA(isA<HouseholdFailure>()),
        );
      }
      expect(HouseholdRules.name('  Bizim Ev  '), 'Bizim Ev');
      expect(HouseholdRules.name('x' * 60).length, 60);
      expect(HouseholdRules.memberName(' A '), 'A');
      for (final name in ['', ' ', 'x' * 41, '😀' * 21]) {
        expect(
          () => HouseholdRules.memberName(name),
          throwsA(isA<HouseholdFailure>()),
        );
      }
      final source = ['A'];
      final house = Household(
        id: 'h',
        name: 'Ev',
        ownerId: 'A',
        memberIds: source,
      );
      source.add('B');
      expect(house.memberIds, ['A']);
      expect(() => house.memberIds.add('C'), throwsUnsupportedError);
    },
  );

  test(
    'AC-EV-15.2 yalnız Flutter şeması ve tam 64 küçük hex davet kabul edilir',
    () {
      final token = 'a' * 64;
      expect(InvitationLink.parse('  evortak://invite/$token  '), token);
      for (final bad in [
        token,
        'https://invite/$token',
        'evasistani://invite/$token',
        'evortak://other/$token',
        'evortak://invite/${'a' * 63}',
        'evortak://invite/${'A' * 64}',
        'evortak://invite/$token/',
        'evortak://invite/$token?',
        'evortak://invite/$token#',
        'evortak://invite:1/$token',
        'evortak://user@invite/$token',
        'evortak://invite/%61${'a' * 63}',
      ]) {
        expect(
          InvitationLink.parse(bad),
          isNull,
          reason: 'Malformed fixture rejected',
        );
      }
      final generated = InvitationLink.createToken();
      expect(InvitationLink.validToken(generated), true);
      expect(
        InvitationLink.parse(InvitationLink.forToken(generated)),
        generated,
      );
    },
  );

  test(
    'AC-EV-15.2 süre bitişine eşit an ve iptal edilmiş davet kullanılamaz',
    () {
      final expiry = DateTime(2030);
      HouseholdInvitation invite(String status) => HouseholdInvitation(
        id: 'a' * 64,
        householdId: 'h',
        householdName: 'Ev',
        createdBy: 'A',
        expiresAt: expiry,
        status: status,
      );
      expect(
        invite('active').usable(expiry.subtract(const Duration(seconds: 1))),
        true,
      );
      expect(invite('active').usable(expiry), false);
      expect(invite('revoked').usable(DateTime(2026)), false);
      expect(invite('accepted').usable(DateTime(2026)), false);
    },
  );

  test('AC-EV-15.9 bekleyen davet bellekte kalır, yeni davet yanlışlıkla temizlenmez', () {
    final inbox = InvitationInbox();
    final first = InvitationLink.forToken('a' * 64);
    final second = InvitationLink.forToken('b' * 64);
    expect(inbox.receive(Uri.parse('https://example.com/other')), false);
    expect(inbox.link, isNull);
    inbox.receive(Uri.parse(first));
    expect(inbox.revision, 1);
    inbox.receive(Uri.parse(first));
    expect(inbox.revision, 1);
    inbox.receive(Uri.parse(second));
    inbox.clearIfMatches(first);
    expect(inbox.link, second);
    inbox.clearIfMatches(second);
    expect(inbox.link, isNull);
    inbox.dispose();
  });
}
