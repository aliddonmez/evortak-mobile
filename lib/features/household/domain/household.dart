import 'dart:math';

// P-EV-15.1: SDK-independent household, alias and invitation contracts.
class HouseholdFailure implements Exception {
  const HouseholdFailure(this.message, {this.retryable = false});
  final bool retryable;
  final String message;
}

class Household {
  Household({
    required this.id,
    required this.name,
    required this.ownerId,
    required List<String> memberIds,
    this.adminEpoch = '',
  }) : memberIds = List.unmodifiable(memberIds);
  final String id;
  final String name;
  final String ownerId;
  final String adminEpoch;
  final List<String> memberIds;
}

class HouseholdMember {
  const HouseholdMember(
    this.id,
    this.displayName, {
    this.hasProfileName = true,
  });
  // P-EV-18.1: a display placeholder must not become a claimed historical alias.
  final bool hasProfileName;
  String? get recordedName => hasProfileName ? displayName : null;
  final String id;
  final String displayName;
}

class HouseholdInvitation {
  const HouseholdInvitation({
    required this.id,
    required this.householdId,
    required this.householdName,
    required this.createdBy,
    required this.expiresAt,
    required this.status,
  });
  final String id;
  final String householdId;
  final String householdName;
  final String createdBy;
  final DateTime expiresAt;
  final String status;
  bool usable(DateTime now) => status == 'active' && expiresAt.isAfter(now);
  String get link => InvitationLink.forToken(id);
}

class HouseholdRules {
  static String name(String value) {
    final clean = value.trim();
    if (clean.length < 2 || clean.length > 60) {
      throw const HouseholdFailure('Ev adı 2–60 karakter arasında olmalı.');
    }
    return clean;
  }

  static String memberName(String value) {
    final clean = value.trim();
    if (clean.isEmpty || clean.length > 40) {
      throw const HouseholdFailure('Evde görünen adın 1–40 karakter olmalı.');
    }
    return clean;
  }
}

class InvitationLink {
  static final _token = RegExp(r'^[0-9a-f]{64}$');
  static bool validToken(String token) => _token.hasMatch(token);

  static String? parse(String input) {
    final clean = input.trim();
    if (clean.contains('%')) return null;
    final uri = Uri.tryParse(clean);
    if (uri == null ||
        uri.scheme != 'evortak' ||
        uri.host != 'invite' ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort ||
        uri.hasQuery ||
        uri.hasFragment ||
        !uri.path.startsWith('/')) {
      return null;
    }
    final token = uri.path.substring(1);
    return validToken(token) ? token : null;
  }

  static String forToken(String token) {
    if (!validToken(token)) {
      throw const HouseholdFailure('Davet bağlantısı okunamadı.');
    }
    return 'evortak://invite/$token';
  }

  static String createToken() {
    final random = Random.secure();
    return List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
