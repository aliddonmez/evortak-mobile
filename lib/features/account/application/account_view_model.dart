import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/account.dart';
import '../domain/auth_repository.dart';

class AccountViewModel extends ChangeNotifier {
  AccountViewModel(this.repository, {this.history}) {
    _historyReady = _loadHistory();
    retrySession();
  }
  final AuthRepository repository;
  final EmailHistory? history;
  StreamSubscription<Account?>? _subscription;
  late final Future<void> _historyReady;
  Future<void> _historyWrites = Future.value();
  bool _historyReadable = true;
  bool _disposed = false;
  int _watchGeneration = 0;
  Account? account;
  bool ready = false;
  bool busy = false;
  String? sessionError;
  String? message;
  List<String> _recentEmails = [];
  List<String> get recentEmails => List.unmodifiable(_recentEmails);
  bool get available => repository.available;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void clearMessage() {
    message = null;
    _notify();
  }

  void retrySession() {
    final generation = ++_watchGeneration;
    _subscription?.cancel();
    account = null;
    ready = false;
    sessionError = null;
    _notify();
    try {
      _subscription = repository.watch().listen(
        (value) {
          if (_disposed || generation != _watchGeneration) return;
          account = value;
          ready = true;
          sessionError = null;
          if (value != null) _remember(value.email);
          _notify();
        },
        onError: (Object error) {
          if (_disposed || generation != _watchGeneration) return;
          account = null;
          ready = false;
          sessionError = _error(error);
          _notify();
        },
      );
    } catch (error) {
      ready = false;
      sessionError = _error(error);
      _notify();
    }
  }

  void _accept(Account? value) {
    if (_disposed) return;
    account = value;
    ready = true;
    sessionError = null;
    if (value != null) _remember(value.email);
    _notify();
  }

  String _error(Object error) => error is AccountFailure
      ? error.message
      : 'İşlem tamamlanamadı. Bağlantını kontrol edip tekrar dene.';

  Future<bool> _perform(
    Future<void> Function() operation, {
    bool silent = false,
    String? expectedId,
  }) async {
    if (busy || !ready || !available || _disposed) return false;
    final initialId = account?.id;
    busy = true;
    if (!silent) message = null;
    _notify();
    try {
      await operation();
      if (_disposed ||
          (expectedId != null &&
              (account?.id != expectedId ||
                  repository.current?.id != expectedId))) {
        return false;
      }
      _accept(repository.current);
      return true;
    } catch (error) {
      if (!silent && !_disposed && account?.id == initialId) {
        message = _error(error);
      }
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<bool> authenticate({
    required String email,
    required String password,
    required bool registering,
    String? confirmation,
  }) => _perform(() async {
    final clean = AccountRules.email(email);
    AccountRules.password(
      password,
      registering: registering,
      confirmation: confirmation,
    );
    if (registering) {
      await repository.register(clean, password);
      _accept(repository.current);
      final registeredId = account?.id;
      try {
        await repository.sendVerification();
        if (account?.id == registeredId) {
          message =
              'Hesabın oluşturuldu. E-postandaki doğrulama bağlantısını aç.';
        }
      } catch (_) {
        if (account?.id == registeredId) message = 'Hesabın oluşturuldu ancak doğrulama e-postası gönderilemedi. Hesap ekranından yeniden gönderebilirsin.';
      }
    } else {
      await repository.signIn(clean, password);
    }
    _remember(clean);
  });

  Future<bool> resetPassword(String email) => _perform(() async {
    final initialId = account?.id;
    await repository.resetPassword(AccountRules.email(email));
    if (account?.id == initialId) {
      message = 'Bu adres için uygun bir hesap varsa şifre sıfırlama bağlantısı gönderildi.';
    }
  });

  Future<bool> resendVerification() => _perform(() async {
    final id = account?.id;
    if (id == null) throw const AccountFailure('Önce giriş yap.');
    await repository.sendVerification();
    if (account?.id == id) message = 'Doğrulama e-postası gönderildi. Gelen kutunu ve spam klasörünü kontrol et.';
  });

  Future<bool> refresh({bool silent = false}) {
    if (account == null || (silent && account!.verified)) {
      return Future.value(false);
    }
    return _perform(repository.refresh, silent: silent);
  }

  // P-EV-25.2: a late profile result must not become another user's message.
  Future<bool> saveName(
    String name, {
    Duration limit = const Duration(seconds: 15),
  }) {
    final id = account?.id;
    if (id == null) return Future.value(false);
    return _perform(() async {
      final clean = AccountRules.fullName(name);
      try {
        await repository.updateName(clean).timeout(limit);
      } on TimeoutException {
        throw const AccountFailure(
          'Ad soyad kaydının sonucu doğrulanamadı. Bağlantını kontrol edip Hesabım bölümünü yeniden aç.',
        );
      }
      if (!_disposed && account?.id == id && repository.current?.id == id) {
        message = 'Ad soyad kaydedildi.';
      }
    }, expectedId: id);
  }

  Future<bool> signOut() => _perform(repository.signOut);

  Future<void> _loadHistory() async {
    try {
      _recentEmails = (await history?.load() ?? []).take(5).toList();
    } catch (_) {
      _historyReadable = false;
    }
    _notify();
  }

  Future<void> _updateHistory(List<String> Function(List<String>) update) {
    _historyWrites = _historyWrites.then((_) async {
      await _historyReady;
      if (_disposed || !_historyReadable) return;
      final next = update(_recentEmails).take(5).toList();
      if (listEquals(next, _recentEmails)) return;
      try {
        await history?.save(next);
        if (_disposed) return;
        _recentEmails = next;
        _notify();
      } catch (_) {
        _historyReadable = false;
      }
    });
    return _historyWrites;
  }

  Future<void> _remember(String email) => _updateHistory(
    (old) => [
      email.trim(),
      ...old.where(
        (value) => value.toLowerCase() != email.trim().toLowerCase(),
      ),
    ],
  );
  Future<void> forgetEmail(String email) => _updateHistory(
    (old) => old
        .where((value) => value.toLowerCase() != email.toLowerCase())
        .toList(),
  );

  @override
  void dispose() {
    _disposed = true;
    _watchGeneration++;
    _subscription?.cancel();
    super.dispose();
  }
}
