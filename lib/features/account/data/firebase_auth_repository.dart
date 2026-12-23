import 'package:firebase_auth/firebase_auth.dart' as sdk;

import '../domain/account.dart';
import '../domain/auth_repository.dart';

String authErrorMessage(String code) => switch (code) {
  'invalid-credential' || 'wrong-password' || 'user-not-found' => 'E-posta veya şifre doğrulanamadı. Adresini ve bu uygulama için belirlediğin şifreyi kontrol et.',
  'invalid-email' => 'Geçerli bir e-posta adresi gir.',
  'email-already-in-use' => 'Bu e-posta adresiyle bir hesap bulunuyor. Giriş yapmayı veya şifre sıfırlamayı deneyebilirsin.',
  'weak-password' => 'Daha güçlü bir şifre seç.',
  'user-disabled' =>
    'Bu hesap devre dışı bırakılmış. Destek ile iletişime geç.',
  'operation-not-allowed' =>
    'E-posta ile giriş şu anda kullanılamıyor. Daha sonra tekrar dene.',
  'network-request-failed' => 'İnternet bağlantını kontrol edip tekrar dene.',
  'too-many-requests' =>
    'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
  'keychain-error' => 'Cihazın güvenli oturum alanına erişilemedi. Uygulamanın imzalama ayarları kontrol edilmeli.',
  'requires-recent-login' ||
  'user-token-expired' ||
  'invalid-user-token' => 'Oturumunu yenilemek için yeniden giriş yap.',
  _ =>
    'İşlem tamamlanamadı. Bilgilerini ve bağlantını kontrol edip tekrar dene.',
};

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository() : _auth = sdk.FirebaseAuth.instance {
    if (_auth.app.options.projectId != 'evortak-flutter') {
      throw StateError('Unexpected authentication project.');
    }
  }
  final sdk.FirebaseAuth _auth;
  @override
  bool get available => true;
  @override
  Account? get current => _account(_auth.currentUser);
  Account? _account(sdk.User? user) => user == null
      ? null
      : Account(
          id: user.uid,
          email: user.email ?? '',
          verified: user.emailVerified,
          displayName: user.displayName?.trim().isEmpty == true
              ? null
              : user.displayName,
        );
  @override
  Stream<Account?> watch() =>
      _auth.userChanges().map(_account).handleError((Object error) {
        throw AccountFailure(
          error is sdk.FirebaseAuthException
              ? authErrorMessage(error.code)
              : authErrorMessage('unknown'),
        );
      });

  Future<void> _perform(
    Future<void> Function() action, {
    String? expectedUid,
  }) async {
    try {
      await action();
    } on sdk.FirebaseAuthException catch (error) {
      if ((expectedUid == null || _auth.currentUser?.uid == expectedUid) &&
          (error.code == 'user-disabled' ||
              error.code == 'user-token-expired' ||
              error.code == 'invalid-user-token')) {
        await _auth.signOut();
      }
      throw AccountFailure(authErrorMessage(error.code));
    }
  }

  @override
  Future<void> signIn(String email, String password) => _perform(() async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  });
  @override
  Future<void> register(String email, String password) => _perform(() async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  });
  @override
  Future<void> sendVerification() => _perform(() async {
    final user = _auth.currentUser;
    if (user == null) throw const AccountFailure('Önce giriş yap.');
    await _auth.setLanguageCode('tr');
    await user.sendEmailVerification();
  });
  @override
  Future<void> refresh() => _perform(() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.reload();
      if (_auth.currentUser?.uid == user.uid) {
        await _auth.currentUser?.getIdToken(true);
      }
    } on sdk.FirebaseAuthException catch (error) {
      if (error.code == 'user-not-found') await _auth.signOut();
      rethrow;
    }
  });
  @override
  Future<void> resetPassword(String email) => _perform(() async {
    await _auth.setLanguageCode('tr');
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on sdk.FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found') rethrow;
    }
  });
  // P-EV-25.1: pin the user, including error-triggered sign-out handling.
  @override
  Future<void> updateName(String name) async {
    final clean = AccountRules.fullName(name);
    final user = _auth.currentUser;
    if (user == null) throw const AccountFailure('Önce giriş yap.');
    await _perform(() async {
      await user.updateDisplayName(clean);
      if (_auth.currentUser?.uid != user.uid) {
        throw const AccountFailure(
          'Oturum değişti. Hesabım bölümünü yeniden aç.',
        );
      }
    }, expectedUid: user.uid);
  }

  @override
  Future<void> signOut() => _perform(_auth.signOut);
}
