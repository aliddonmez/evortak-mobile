import 'dart:async';

import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/data/firebase_auth_repository.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/account/domain/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';

void main() {
  late FakeAuth repository;
  late AccountViewModel model;
  setUp(() async {
    repository = FakeAuth();
    model = AccountViewModel(repository);
    await flushAuth();
  });
  tearDown(() async {
    model.dispose();
    await repository.close();
  });

  test('restore olayından sonra hazır; boş/geçersiz/eşleşmeyen şifre backend çağırmaz', () async {
    expect(model.ready, true);
    expect(
      await model.authenticate(
        email: 'wrong',
        password: '123456',
        registering: false,
      ),
      false,
    );
    expect(
      await model.authenticate(
        email: 'a@example.com',
        password: '12345',
        confirmation: '12345',
        registering: true,
      ),
      false,
    );
    expect(
      await model.authenticate(
        email: 'a@example.com',
        password: '123456',
        confirmation: '654321',
        registering: true,
      ),
      false,
    );
    expect(repository.calls, 0);
  });
  test(
    'e-posta trim edilir; şifre boşluk ve büyük harfleriyle aynen iletilir',
    () async {
      const password = ' AbC 12 ';
      expect(
        await model.authenticate(
          email: ' A@example.com ',
          password: password,
          registering: false,
        ),
        true,
      );
      expect(repository.receivedEmail, 'A@example.com');
      expect(repository.receivedPassword, password);
      expect(model.account?.id, 'A@example.com');
    },
  );
  test('Unicode birleşik karakterler Swift gibi sayılır', () {
    expect(
      () => AccountRules.password(
        '👨‍👩‍👧‍👦abc',
        registering: true,
        confirmation: '👨‍👩‍👧‍👦abc',
      ),
      throwsA(isA<AccountFailure>()),
    );
  });
  test(
    'kayıt olur ama doğrulama e-postası gönderilemezse oturum korunur',
    () async {
      repository.failVerification = true;
      expect(
        await model.authenticate(
          email: 'a@example.com',
          password: 'Abc123',
          confirmation: 'Abc123',
          registering: true,
        ),
        true,
      );
      expect(model.account, isNotNull);
      expect(model.message, contains('Hesabın oluşturuldu ancak'));
      repository.failVerification = false;
      expect(await model.resendVerification(), true);
      expect(repository.verificationCalls, 2);
    },
  );
  test(
    'başarılı kayıt doğrulama gönderir; refresh doğrulanmayı yeniler',
    () async {
      await model.authenticate(
        email: 'a@example.com',
        password: 'Abc123',
        confirmation: 'Abc123',
        registering: true,
      );
      expect(repository.verificationCalls, 1);
      repository.verifiedOnRefresh = true;
      await model.refresh();
      expect(model.account?.verified, true);
    },
  );
  test('eşzamanlı ikinci giriş gönderilmez; başarısız çıkış hesabı gizlice kapatmaz', () async {
    repository.hold = Completer<void>();
    final first = model.authenticate(
      email: 'a@example.com',
      password: 'Abc123',
      registering: false,
    );
    expect(
      await model.authenticate(
        email: 'b@example.com',
        password: 'Abc123',
        registering: false,
      ),
      false,
    );
    expect(repository.calls, 1);
    repository.hold!.complete();
    await first;
    repository.failure = const AccountFailure('offline');
    expect(await model.signOut(), false);
    expect(model.account?.email, 'a@example.com');
    expect(model.busy, false);
  });
  test('sessiz refresh hatası doğrulanmış gibi göstermez; manuel refresh hatayı açıklar', () async {
    repository.emit(
      const Account(id: 'a', email: 'a@example.com', verified: false),
    );
    repository.failure = const AccountFailure('offline');
    await model.refresh(silent: true);
    expect(model.account?.verified, false);
    expect(model.message, isNull);
    await model.refresh();
    expect(model.message, 'offline');
  });
  test(
    'sıfırlama hesap varlığını ifşa etmeyen mesaj verir; boş adres gönderilmez',
    () async {
      await model.resetPassword('');
      expect(repository.resetCalls, 0);
      await model.resetPassword('a@example.com');
      expect(model.message, contains('uygun bir hesap varsa'));
    },
  );
  test(
    'oturum stream hatası eski hesabı kaldırır; retry güncel durumu geri okur',
    () async {
      repository.emit(
        const Account(id: 'a', email: 'a@example.com', verified: true),
      );
      repository.events.addError(const AccountFailure('session failed'));
      expect(model.ready, false);
      expect(model.account, isNull);
      model.retrySession();
      await flushAuth();
      expect(model.ready, true);
      expect(model.account?.id, 'a');
    },
  );
  test('geçmiş son beş hesabı tekilleştirir; kaldırma hesap silmez', () async {
    final history = FakeEmailHistory();
    final other = AccountViewModel(repository, history: history);
    await flushAuth();
    for (var i = 0; i < 6; i++) {
      repository.emit(
        Account(id: '$i', email: '$i@example.com', verified: true),
      );
    }
    await flushAuth();
    repository.emit(
      const Account(id: '5', email: '5@EXAMPLE.com', verified: true),
    );
    await flushAuth();
    expect(other.recentEmails.length, 5);
    expect(other.recentEmails.first, '5@EXAMPLE.com');
    expect(other.recentEmails, isNot(contains('0@example.com')));
    await other.forgetEmail('5@example.com');
    expect(other.account?.id, '5');
    expect(other.recentEmails.length, 4);
    other.dispose();
  });
  test('bozuk e-posta geçmişi auth engellemez ve üzerine yazılmaz', () async {
    final history = FakeEmailHistory()..corrupt = true;
    final other = AccountViewModel(repository, history: history);
    await flushAuth();
    expect(
      await other.authenticate(
        email: 'a@example.com',
        password: 'Abc123',
        registering: false,
      ),
      true,
    );
    await flushAuth();
    expect(history.writes, 0);
    other.dispose();
  });
  test('A yenilemesinin geç gelen hatası B hesabına mesaj taşımaz', () async {
    repository.emit(
      const Account(id: 'A', email: 'a@example.com', verified: false),
    );
    repository.hold = Completer<void>();
    final pending = model.refresh();
    repository.emit(
      const Account(id: 'B', email: 'b@example.com', verified: false),
    );
    repository.failure = const AccountFailure('A old error');
    repository.hold!.complete();
    await pending;
    expect(model.account?.id, 'B');
    expect(model.message, isNull);
  });

  test('güvenli oturum hatası yanlış şifre sayılmaz', () {
    expect(authErrorMessage('keychain-error'), contains('güvenli oturum'));
    expect(
      authErrorMessage('keychain-error'),
      isNot(contains('E-posta veya şifre')),
    );
  });
  test('Core fallback auth açmaz; misafir restore mümkündür', () async {
    final other = AccountViewModel(UnavailableAuthRepository());
    await flushAuth();
    expect(other.ready, true);
    expect(other.available, false);
    expect(
      await other.authenticate(
        email: 'a@example.com',
        password: 'Abc123',
        registering: false,
      ),
      false,
    );
    other.dispose();
  });
}
