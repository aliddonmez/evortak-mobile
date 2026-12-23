import 'package:characters/characters.dart';

class Account {
  const Account({
    required this.id,
    required this.email,
    required this.verified,
    this.displayName,
  });
  final String id;
  final String email;
  final bool verified;
  final String? displayName;
}

class AccountFailure implements Exception {
  const AccountFailure(this.message);
  final String message;
}

class AccountRules {
  // P-EV-25.1: full names are user-entered labels, never identity/role proof.
  static String fullName(String value) {
    final clean = value.trim();
    if (clean.isEmpty ||
        clean.characters.length > 80 ||
        RegExp(r'[\x00-\x1f\x7f]').hasMatch(clean)) {
      throw const AccountFailure('Ad soyadını 1–80 karakter olarak gir.');
    }
    return clean;
  }

  static String email(String value) {
    final clean = value.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(clean)) {
      throw const AccountFailure('Geçerli bir e-posta adresi gir.');
    }
    return clean;
  }

  static void password(
    String value, {
    required bool registering,
    String? confirmation,
  }) {
    if (value.isEmpty) throw const AccountFailure('Şifreni gir.');
    if (registering && value.characters.length < 6) {
      throw const AccountFailure('Şifren en az 6 karakter olmalı.');
    }
    if (registering && value != confirmation) {
      throw const AccountFailure('Şifreler eşleşmiyor.');
    }
  }
}
