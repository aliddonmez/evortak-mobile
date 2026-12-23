import 'dart:async';

import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/account/domain/auth_repository.dart';

class FakeAuth implements AuthRepository {
  @override
  Account? current;
  final events = StreamController<Account?>.broadcast(sync: true);
  AccountFailure? failure;
  bool failVerification = false;
  bool verifiedOnRefresh = false;
  Completer<void>? hold;
  int calls = 0;
  int verificationCalls = 0;
  int resetCalls = 0;
  String? receivedPassword;
  String? receivedEmail;
  @override
  bool get available => true;
  @override
  Stream<Account?> watch() => Stream.multi((controller) {
    controller.addSync(current);
    final subscription = events.stream.listen(
      controller.addSync,
      onError: controller.addErrorSync,
    );
    controller.onCancel = subscription.cancel;
  });
  void emit(Account? account) {
    current = account;
    events.add(account);
  }

  Future<void> _before() async {
    calls++;
    await hold?.future;
    if (failure != null) throw failure!;
  }

  @override
  Future<void> signIn(String email, String password) async {
    receivedPassword = password;
    receivedEmail = email;
    await _before();
    emit(Account(id: email, email: email, verified: false));
  }

  @override
  Future<void> register(String email, String password) =>
      signIn(email, password);
  @override
  Future<void> sendVerification() async {
    verificationCalls++;
    if (failVerification) throw const AccountFailure('mail failed');
  }

  @override
  Future<void> resetPassword(String email) async {
    resetCalls++;
    await _before();
  }

  @override
  Future<void> refresh() async {
    await _before();
    if (current != null && verifiedOnRefresh) {
      emit(
        Account(
          id: current!.id,
          email: current!.email,
          verified: true,
          displayName: current!.displayName,
        ),
      );
    }
  }

  @override
  Future<void> updateName(String name) async {
    final old = current;
    await _before();
    if (old == null || current?.id != old.id) {
      throw const AccountFailure('Oturum değişti.');
    }
    emit(
      Account(
        id: old.id,
        email: old.email,
        verified: old.verified,
        displayName: name,
      ),
    );
  }

  @override
  Future<void> signOut() async {
    await _before();
    emit(null);
  }

  Future<void> close() => events.close();
}

class FakeEmailHistory implements EmailHistory {
  List<String> emails = [];
  bool corrupt = false;
  int writes = 0;
  @override
  Future<List<String>> load() async {
    if (corrupt) throw StateError('corrupt');
    return List.of(emails);
  }

  @override
  Future<void> save(List<String> emails) async {
    writes++;
    this.emails = List.of(emails);
  }
}

Future<void> flushAuth() => Future<void>.delayed(Duration.zero);
