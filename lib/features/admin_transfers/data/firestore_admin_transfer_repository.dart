import 'package:cloud_firestore/cloud_firestore.dart';

import '../../household/data/firestore_household_context.dart';
import '../../household/domain/household.dart';
import '../../notifications/data/firestore_notification_repository.dart';
import '../../notifications/domain/notification_models.dart';
import '../domain/admin_transfer.dart';
import '../domain/admin_transfer_repository.dart';

// P-EV-38.2/3: request, household role/pointer and recipient fact are one transaction.
class FirestoreAdminTransferRepository implements AdminTransferRepository {
  FirestoreAdminTransferRepository(this.context, this.homeId);
  final FirestoreHouseholdContext context;
  final String homeId;
  bool _closed = false;
  String? _membershipKey;
  DocumentReference<Map<String, dynamic>> get _home => context.home(homeId);
  CollectionReference<Map<String, dynamic>> get _requests =>
      _home.collection('adminTransfers');
  Query<Map<String, dynamic>> get _recent =>
      _requests.orderBy('createdAt', descending: true).limit(50);
  void check() {
    if (_closed) throw StateError('Devir alanı değişti.');
    context.checkIdentity();
  }

  Map<String, dynamic> dates(Map<String, dynamic> d) {
    final x = Map<String, dynamic>.from(d);
    for (final key in ['createdAt', 'decidedAt']) {
      if (x[key] is Timestamp) x[key] = (x[key] as Timestamp).toDate();
    }
    return x;
  }

  AdminTransfer decode(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    bool pending = false,
  }) {
    final d = doc.data();
    if (d == null || d['id'] != doc.id || d['homeID'] != homeId) {
      throw const FormatException('Devir kimliği okunamadı.');
    }
    return AdminTransfer.decode(dates(d), pendingWrites: pending);
  }

  AdminTransferFeed feed(QuerySnapshot<Map<String, dynamic>> s) {
    check();
    return AdminTransferFeed(
      s.docs
          .map((d) => decode(d, pending: s.metadata.hasPendingWrites))
          .toList(),
      membershipKey: _membershipKey,
      fromCache: s.metadata.isFromCache,
      pending: s.metadata.hasPendingWrites,
    );
  }

  Future<T> _run<T>(Future<T> Function() op) => context.run(() async {
    try {
      return await op();
    } on FormatException catch (e) {
      throw HouseholdFailure(e.message);
    }
  });
  @override
  Stream<AdminTransferFeed> watch() =>
      _recent.snapshots(includeMetadataChanges: true).map(feed);
  @override
  Future<AdminTransferFeed> load({String? requestId}) => _run(() async {
    check();
    final member = await context.membership.get(
      const GetOptions(source: Source.server),
    );
    if (member.data()?['householdID'] != homeId) {
      throw const FormatException('Bu eve erişimin yok.');
    }
    _membershipKey = member.data()!['inviteID'] as String? ?? '';
    final s = await _recent.get(const GetOptions(source: Source.server));
    check();
    final recent = feed(s);
    if (requestId == null || recent.items.any((r) => r.id == requestId)) {
      return recent;
    }
    if (!AdminTransfer.validId(requestId)) {
      throw const FormatException('Geçersiz talep bağlantısı.');
    }
    final selected = await _requests
        .doc(requestId)
        .get(const GetOptions(source: Source.server));
    check();
    if (!selected.exists) {
      throw const FormatException('Bildirimin bağlı olduğu talep bulunamadı.');
    }
    return AdminTransferFeed(
      [...recent.items, decode(selected)],
      membershipKey: _membershipKey,
      fromCache: recent.fromCache,
      pending: recent.pending,
    );
  });
  @override
  Future<void> offer(String id, String target) => _run(() async {
    check();
    if (!AdminTransfer.validId(id)) {
      throw const FormatException('Geçersiz talep kimliği.');
    }
    await context.database.runTransaction(
      (tx) async {
        check();
        final hs = await tx.get(_home),
            existing = await tx.get(_requests.doc(id));
        final house = context.decodeHome(hs);
        if (existing.exists) {
          final r = decode(existing);
          if (r.from == context.userId && r.to == target) return;
          throw const FormatException('Bu talep kimliği kullanılmış.');
        }
        AdminTransfer.offer(
          actor: context.userId,
          owner: house.ownerId,
          target: target,
          members: house.memberIds.toSet(),
          existing: hs.data()?['adminTransferId'] as String?,
        );
        final own = await tx.get(context.membership);
        final targetRef = context.database
            .collection('users')
            .doc(target)
            .collection('membership')
            .doc('current');
        final membership = await tx.get(targetRef);
        if (own.data()?['householdID'] != homeId ||
            membership.data()?['householdID'] != homeId) {
          throw const FormatException(
            'Hedefin veya hesabının üyeliği değişti.',
          );
        }
        check();
        tx.set(_requests.doc(id), {
          'id': id,
          'homeID': homeId,
          'fromUID': context.userId,
          'toUID': target,
          'targetMembershipKey': membership.data()!['inviteID'] ?? '',
          'status': 'pending',
          'revision': 1,
          'createdAt': FieldValue.serverTimestamp(),
          'decidedAt': null,
          'decidedBy': null,
        });
        tx.update(_home, {'adminTransferId': id});
        addNotification(
          (ref, data) => tx.set(ref, data),
          context,
          NotificationIntent(
            homeId: homeId,
            sourceId: id,
            revision: 1,
            type: 'adminTransfer_pending',
            actor: context.userId,
            recipient: target,
          ),
        );
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    );
    check();
  });
  @override
  Future<void> decide(AdminTransfer request, String status) => _run(() async {
    check();
    if (request.homeId != homeId) {
      throw const FormatException('Talep başka eve ait.');
    }
    await context.database.runTransaction(
      (tx) async {
        check();
        final hs = await tx.get(_home),
            ds = await tx.get(_requests.doc(request.id)),
            ms = await tx.get(context.membership);
        final house = context.decodeHome(hs), latest = decode(ds);
        if (ms.data()?['householdID'] != homeId) {
          throw const FormatException('Üyelik değişti.');
        }
        if (!latest.pending) {
          if (latest.status == status && latest.decidedBy == context.userId) {
            return;
          }
          throw const FormatException('Teklif zaten sonuçlandı. Yenile.');
        }
        if (latest.revision != request.revision ||
            latest.to != request.to ||
            latest.from != request.from) {
          throw const FormatException('Teklif değişti. Yenile.');
        }
        latest.decide(
          actor: context.userId,
          owner: house.ownerId,
          members: house.memberIds.toSet(),
          pointer: hs.data()?['adminTransferId'] as String?,
          currentMembershipKey: ms.data()!['inviteID'] as String? ?? '',
          action: status,
        );
        check();
        tx.update(_requests.doc(latest.id), {
          'status': status,
          'revision': 2,
          'decidedAt': FieldValue.serverTimestamp(),
          'decidedBy': context.userId,
        });
        tx.update(_home, {
          'adminTransferId': null,
          if (status == 'accepted') 'ownerID': latest.to,
          if (status == 'accepted') 'adminEpoch': latest.id,
        });
        final recipient = context.userId == latest.from
            ? latest.to
            : latest.from;
        if (house.memberIds.contains(recipient)) {
          addNotification(
            (ref, data) => tx.set(ref, data),
            context,
            NotificationIntent(
              homeId: homeId,
              sourceId: latest.id,
              revision: 2,
              type: 'adminTransfer_$status',
              actor: context.userId,
              recipient: recipient,
            ),
          );
        }
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    );
    check();
  });
  @override
  void close() {
    _closed = true;
  }
}
