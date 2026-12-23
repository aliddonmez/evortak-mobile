import 'account.dart';

abstract interface class AuthRepository {
  bool get available;
  Account? get current;
  Stream<Account?> watch();
  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> sendVerification();
  Future<void> refresh();
  Future<void> resetPassword(String email);
  Future<void> signOut();
  Future<void> updateName(String name);
}

abstract interface class EmailHistory {
  Future<List<String>> load();
  Future<void> save(List<String> emails);
}

class UnavailableAuthRepository implements AuthRepository {
  @override
  bool get available => false;
  @override
  Account? get current => null;
  @override
  Stream<Account?> watch() => Stream.value(null);
  Never _fail() => throw const AccountFailure(
    'Hesap hizmeti kullanılamıyor. Uygulamayı yeniden açıp tekrar dene.',
  );
  @override
  Future<void> signIn(String email, String password) async => _fail();
  @override
  Future<void> register(String email, String password) async => _fail();
  @override
  Future<void> sendVerification() async => _fail();
  @override
  Future<void> refresh() async => _fail();
  @override
  Future<void> resetPassword(String email) async => _fail();
  @override
  Future<void> signOut() async => _fail();
  @override
  Future<void> updateName(String name) async => _fail();
}
