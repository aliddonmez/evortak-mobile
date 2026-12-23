// P-EV-38.1: immutable request, one pending -> terminal transition.
class AdminTransfer {
  const AdminTransfer({
    required this.id,
    required this.homeId,
    required this.from,
    required this.to,
    required this.membershipKey,
    required this.status,
    required this.revision,
    this.createdAt,
    this.decidedAt,
    this.decidedBy,
  });
  final String id, homeId, from, to, membershipKey, status;
  final int revision;
  final DateTime? createdAt, decidedAt;
  final String? decidedBy;
  bool get pending => status == 'pending';
  static bool validId(Object? id) =>
      id is String && id.isNotEmpty && id.length <= 1500 && !id.contains('/');
  static const fields = {
    'id',
    'homeID',
    'fromUID',
    'toUID',
    'targetMembershipKey',
    'status',
    'revision',
    'createdAt',
    'decidedAt',
    'decidedBy',
  };
  factory AdminTransfer.decode(
    Map<String, dynamic> d, {
    bool pendingWrites = false,
  }) {
    if (d['revision'] is! int ||
        d.length != 10 ||
        !fields.containsAll(d.keys) ||
        ['id', 'homeID', 'fromUID', 'toUID'].any((k) => !validId(d[k])) ||
        d['fromUID'] == d['toUID'] ||
        d['targetMembershipKey'] is! String ||
        !RegExp(r'^([0-9a-f]{64})?$').hasMatch(d['targetMembershipKey']) ||
        ![
          'pending',
          'accepted',
          'rejected',
          'cancelled',
        ].contains(d['status']) ||
        (d['createdAt'] is! DateTime &&
            !(pendingWrites && d['createdAt'] == null))) {
      throw const FormatException('Devir talebi güvenle okunamadı.');
    }
    final pending = d['status'] == 'pending';
    if (pending
        ? (d['revision'] != 1 ||
              d['decidedAt'] != null ||
              d['decidedBy'] != null)
        : (d['revision'] != 2 ||
              (d['decidedAt'] is! DateTime &&
                  !(pendingWrites && d['decidedAt'] == null)) ||
              d['decidedBy'] !=
                  (d['status'] == 'cancelled' ? d['fromUID'] : d['toUID']))) {
      throw const FormatException('Devir kararı okunamadı.');
    }
    return AdminTransfer(
      id: d['id'],
      homeId: d['homeID'],
      from: d['fromUID'],
      to: d['toUID'],
      membershipKey: d['targetMembershipKey'],
      status: d['status'],
      revision: d['revision'],
      createdAt: d['createdAt'],
      decidedAt: d['decidedAt'],
      decidedBy: d['decidedBy'],
    );
  }
  Map<String, dynamic> get data => {
    'id': id,
    'homeID': homeId,
    'fromUID': from,
    'toUID': to,
    'targetMembershipKey': membershipKey,
    'status': status,
    'revision': revision,
    'createdAt': createdAt,
    'decidedAt': decidedAt,
    'decidedBy': decidedBy,
  };
  static void offer({
    required String actor,
    required String owner,
    required String target,
    required Set<String> members,
    required String? existing,
  }) {
    if (actor != owner || !members.contains(actor)) {
      throw const FormatException(
        'Yalnız güncel yönetici teklif gönderebilir.',
      );
    }
    if (actor == target || !members.contains(target)) {
      throw const FormatException('Kendin dışında aktif bir ev üyesi seç.');
    }
    if (existing != null) {
      throw const FormatException(
        'Bekleyen teklif var. Önce onu iptal et veya sonuçlanmasını bekle.',
      );
    }
  }

  void decide({
    required String actor,
    required String owner,
    required Set<String> members,
    required String? pointer,
    required String currentMembershipKey,
    required String action,
  }) {
    if (!pending || pointer != id || owner != from) {
      throw const FormatException('Bu teklif artık güncel değil. Yenile.');
    }
    if (!members.contains(actor)) {
      throw const FormatException('Güncel ev üyeliği gerekiyor.');
    }
    if (action == 'cancelled') {
      if (actor != from) {
        throw const FormatException(
          'Teklifi yalnız gönderen yönetici iptal edebilir.',
        );
      }
    } else if (!['accepted', 'rejected'].contains(action) ||
        actor != to ||
        membershipKey != currentMembershipKey) {
      throw const FormatException(
        'Kararı yalnız aynı üyeliği devam eden hedef kişi verebilir.',
      );
    }
  }
}

class AdminTransferFeed {
  const AdminTransferFeed(
    this.items, {
    this.membershipKey,
    this.fromCache = false,
    this.pending = false,
  });
  final List<AdminTransfer> items;
  final String? membershipKey;
  final bool fromCache, pending;
}
