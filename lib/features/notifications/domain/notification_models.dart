// P-EV-36.1: inbox facts and account filters never grant resource permission.
class NotificationPreferences {
  const NotificationPreferences({
    this.revision = 0,
    this.inAppEnabled = true,
    this.taskChanges = true,
    this.payments = true,
    this.invitations = true,
  });
  final int revision;
  final bool inAppEnabled, taskChanges, payments, invitations;
  static const flags = [
    'inAppEnabled',
    'taskChanges',
    'payments',
    'invitations',
  ];
  bool value(String key) => switch (key) {
    'inAppEnabled' => inAppEnabled,
    'taskChanges' => taskChanges,
    'payments' => payments,
    'invitations' => invitations,
    _ => throw const FormatException('Bilinmeyen tercih.'),
  };
  Map<String, bool> get values => {for (final k in flags) k: value(k)};
  NotificationPreferences change(String key, bool enabled) {
    final d = {...values, key: enabled};
    if (!flags.contains(key)) throw const FormatException('Bilinmeyen tercih.');
    return NotificationPreferences(
      revision: revision,
      inAppEnabled: d['inAppEnabled']!,
      taskChanges: d['taskChanges']!,
      payments: d['payments']!,
      invitations: d['invitations']!,
    );
  }

  factory NotificationPreferences.decode(Map<String, dynamic>? d, String uid) {
    if (d == null) return const NotificationPreferences();
    if (d.length != 8 ||
        d['uid'] != uid ||
        d['schemaVersion'] != 1 ||
        d['revision'] is! int ||
        d['revision'] < 1 ||
        d['updatedAt'] is! DateTime ||
        flags.any((k) => d[k] is! bool)) {
      throw const FormatException('Hesap tercihleri okunamadı.');
    }
    return NotificationPreferences(
      revision: d['revision'],
      inAppEnabled: d['inAppEnabled'],
      taskChanges: d['taskChanges'],
      payments: d['payments'],
      invitations: d['invitations'],
    );
  }
  bool allows(InboxNotification n) =>
      inAppEnabled &&
      (n.type.startsWith('task')
          ? taskChanges
          : n.type.startsWith('payment_')
          ? payments
          : invitations);
}

class NotificationIntent {
  const NotificationIntent({
    required this.homeId,
    required this.sourceId,
    required this.revision,
    required this.type,
    required this.actor,
    required this.recipient,
  });
  final String homeId, sourceId, type, actor, recipient;
  final int revision;
  String get id => '$type:${homeId.length}:$homeId:$sourceId:$revision';
  Map<String, dynamic> get data => {
    'id': id,
    'recipientUID': recipient,
    'homeID': homeId,
    'type': type,
    'sourceID': sourceId,
    'sourceRevision': revision,
    'actorUID': actor,
    'readAt': null,
    'hiddenAt': null,
  };
}

class InboxNotification {
  InboxNotification(
    this.intent, {
    required this.createdAt,
    this.readAt,
    this.hiddenAt,
    this.pending = false,
  });
  final NotificationIntent intent;
  final DateTime? createdAt, readAt, hiddenAt;
  final bool pending;
  String get id => intent.id;
  String get type => intent.type;
  String get homeId => intent.homeId;
  String get sourceId => intent.sourceId;
  static const types = [
    'taskClaimed',
    'taskAssigned',
    'taskCompleted',
    'payment_report',
    'payment_approve',
    'payment_reject',
    'payment_withdraw',
    'payment_requestReversal',
    'payment_acceptReversal',
    'payment_rejectReversal',
    'invitationAccepted',
    'adminTransfer_pending',
    'adminTransfer_accepted',
    'adminTransfer_rejected',
    'adminTransfer_cancelled',
  ];
  static bool validId(Object? v) =>
      v is String && v.isNotEmpty && !v.contains('/') && v.length <= 1500;
  factory InboxNotification.decode(
    Map<String, dynamic> d,
    String uid, {
    required bool pending,
  }) {
    const fields = {
      'id',
      'recipientUID',
      'homeID',
      'type',
      'sourceID',
      'sourceRevision',
      'actorUID',
      'createdAt',
      'readAt',
      'hiddenAt',
    };
    if (d.length != fields.length ||
        !fields.containsAll(d.keys) ||
        d['recipientUID'] != uid ||
        !types.contains(d['type']) ||
        [
          'recipientUID',
          'homeID',
          'sourceID',
          'actorUID',
        ].any((k) => !validId(d[k])) ||
        d['sourceRevision'] is! int ||
        d['sourceRevision'] < 1 ||
        d['actorUID'] == uid ||
        (d['createdAt'] == null && !pending) ||
        [
          'createdAt',
          'readAt',
          'hiddenAt',
        ].any((k) => d[k] != null && d[k] is! DateTime)) {
      throw const FormatException('Bildirim güvenle okunamadı.');
    }
    final i = NotificationIntent(
      homeId: d['homeID'],
      sourceId: d['sourceID'],
      revision: d['sourceRevision'],
      type: d['type'],
      actor: d['actorUID'],
      recipient: uid,
    );
    if (i.id != d['id']) {
      throw const FormatException('Bildirim kimliği okunamadı.');
    }
    return InboxNotification(
      i,
      createdAt: d['createdAt'],
      readAt: d['readAt'],
      hiddenAt: d['hiddenAt'],
      pending: pending,
    );
  }
  String get message => switch (type) {
    'taskClaimed' =>
      'Sorumlusu olduğun görev başka bir üye tarafından üstlenildi.',
    'taskAssigned' => 'Görev sorumluluğun güncellendi. Ayrıntıyı kontrol et.',
    'taskCompleted' => 'Sorumlusu olduğun görev tamamlandı.',
    'payment_report' => 'Kontrol etmen gereken bir ödeme bildirimi var.',
    'payment_approve' => 'Ödeme bildirimin onaylandı.',
    'payment_reject' => 'Ödeme bildirimin reddedildi.',
    'payment_withdraw' => 'Bekleyen ödeme bildirimi geri çekildi.',
    'payment_requestReversal' => 'Bir ödeme için düzeltme talebi var.',
    'payment_acceptReversal' => 'Ödeme düzeltme talebi kabul edildi.',
    'payment_rejectReversal' => 'Ödeme düzeltme talebi reddedildi.',
    'adminTransfer_pending' => 'Sana bir yönetici devri teklifi var.',
    'adminTransfer_accepted' => 'Yönetici devri teklifin kabul edildi.',
    'adminTransfer_rejected' => 'Yönetici devri teklifin reddedildi.',
    'adminTransfer_cancelled' => 'Yönetici devri teklifi iptal edildi.',
    _ => 'Oluşturduğun davetle eve bir üye katıldı.',
  };
  InboxNotification metadata({
    DateTime? readAt,
    DateTime? hiddenAt,
    bool restore = false,
  }) => InboxNotification(
    intent,
    createdAt: createdAt,
    readAt: readAt ?? this.readAt,
    hiddenAt: restore ? null : hiddenAt ?? this.hiddenAt,
    pending: pending,
  );
}

class InboxPage {
  const InboxPage(
    this.items, {
    this.fromCache = false,
    this.pending = false,
    this.hasMore = false,
  });
  final List<InboxNotification> items;
  final bool fromCache, pending, hasMore;
}
