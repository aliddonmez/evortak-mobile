import 'package:cloud_firestore/cloud_firestore.dart';

import '../../notifications/domain/notification_models.dart';
import '../../notifications/data/firestore_notification_repository.dart';

import '../domain/household.dart';
import '../domain/household_repository.dart';
import 'firestore_household_context.dart';

// P-EV-15.2: viewing is read-only; acceptance is a single online transaction.
class FirestoreInvitationRepository implements InvitationRepository {
  FirestoreInvitationRepository(this.context);
  final FirestoreHouseholdContext context;
  static const server = GetOptions(source: Source.server);

  void _token(String token) {
    if (!InvitationLink.validToken(token)) {
      throw const HouseholdFailure('Geçerli bir EvOrtak davet bağlantısı gir.');
    }
  }

  @override
  Future<List<HouseholdInvitation>> list(String homeId) =>
      context.run(() async {
        final currentHome = await context.home(homeId).get(server);
        final epoch = currentHome.data()?['adminEpoch'] as String? ?? '';
        final result = await context.database
            .collection('invitations')
            .where('createdBy', isEqualTo: context.userId)
            .where('householdID', isEqualTo: homeId)
            .get(server);
        return result.docs.map((doc) => _decodeEpoch(doc, epoch)).toList()
          ..sort((a, b) => b.expiresAt.compareTo(a.expiresAt));
      });

  // P-EV-38.3: effective old-period status, without rewriting source history.
  HouseholdInvitation _decodeEpoch(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String epoch,
  ) {
    final i = context.decodeInvitation(doc);
    if (i.status != 'active' || (doc.data()?['ownerEpoch'] ?? '') == epoch) {
      return i;
    }
    return HouseholdInvitation(
      id: i.id,
      householdId: i.householdId,
      householdName: i.householdName,
      createdBy: i.createdBy,
      expiresAt: i.expiresAt,
      status: 'superseded',
    );
  }

  @override
  Future<HouseholdInvitation> create(String homeId) => context.run(() async {
    final token = InvitationLink.createToken();
    final ref = context.invitation(token);
    // The server enforces the authoritative maximum; the small margin avoids
    // ordinary client clock/network jitter extending a seven-day invitation.
    final expiry = DateTime.now().toUtc().add(
      const Duration(days: 7) - const Duration(minutes: 1),
    );
    await context.database.runTransaction((transaction) async {
      context.checkIdentity();
      final homeDocument = await transaction.get(context.home(homeId));
      final house = context.decodeHome(homeDocument);
      if (house.ownerId != context.userId) {
        throw const HouseholdFailure(
          'Daveti yalnız ev yöneticisi oluşturabilir.',
        );
      }
      transaction.set(ref, {
        'householdID': homeId,
        'householdName': house.name,
        'createdBy': context.userId,
        'ownerEpoch': homeDocument.data()?['adminEpoch'] ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(expiry),
        'status': 'active',
      });
    });
    return context.decodeInvitation(await ref.get(server));
  });

  @override
  Future<HouseholdInvitation> preview(String token) => context.run(() async {
    _token(token);
    final invitation = context.decodeInvitation(
      await context.invitation(token).get(server),
    );
    if (!invitation.usable(DateTime.now())) {
      throw const HouseholdFailure(
        'Bu davet kullanılmış, iptal edilmiş veya süresi dolmuş.',
      );
    }
    return invitation;
  });

  @override
  Future<void> accept(String token) => context.run(() async {
    _token(token);
    await context.database.runTransaction((transaction) async {
      context.checkIdentity();
      final membership = await transaction.get(context.membership);
      final document = await transaction.get(context.invitation(token));
      final invite = context.decodeInvitation(document);
      final data = document.data()!;
      if (membership.exists) {
        if (membership.data()?['householdID'] == invite.householdId &&
            membership.data()?['inviteID'] == token &&
            data['status'] == 'accepted' &&
            data['usedBy'] == context.userId) {
          return; // A lost response followed by retry must not duplicate membership.
        }
        throw const HouseholdFailure('Zaten bir eve üyesin. Evini yenile.');
      }
      if (!invite.usable(DateTime.now())) {
        throw const HouseholdFailure('Bu davet artık kullanılamıyor.');
      }
      // Non-members must not read the household; rules validate arrayUnion.
      addNotification(
        (ref, data) => transaction.set(ref, data),
        context,
        NotificationIntent(
          homeId: invite.householdId,
          sourceId: token,
          revision: 1,
          type: 'invitationAccepted',
          actor: context.userId,
          recipient: invite.createdBy,
        ),
      );
      transaction.update(context.home(invite.householdId), {
        'memberIDs': FieldValue.arrayUnion([context.userId]),
      });
      transaction.set(context.membership, {
        'householdID': invite.householdId,
        'inviteID': token,
      });
      transaction.update(context.invitation(token), {
        'status': 'accepted',
        'usedBy': context.userId,
        'usedAt': FieldValue.serverTimestamp(),
      });
    });
  });

  @override
  Future<void> revoke(String token) => context.run(() async {
    _token(token);
    final ref = context.invitation(token);
    await context.database.runTransaction((transaction) async {
      context.checkIdentity();
      final invite = context.decodeInvitation(await transaction.get(ref));
      if (invite.createdBy != context.userId || invite.status != 'active') {
        throw const HouseholdFailure(
          'Bu davet iptal edilemiyor. Davetleri yenile.',
        );
      }
      transaction.update(ref, {'status': 'revoked'});
    });
  });
  // P-EV-16.3: active invites must first be explicitly revoked.
  @override
  Future<void> removeHistory(String token) => context.run(() async {
    _token(token);
    final ref = context.invitation(token);
    await context.database.runTransaction(
      (transaction) async {
        context.checkIdentity();
        final doc = await transaction.get(ref);
        final raw = context.decodeInvitation(doc);
        final home = await transaction.get(context.home(raw.householdId));
        final invite = _decodeEpoch(
          doc,
          home.data()?['adminEpoch'] as String? ?? '',
        );
        if (invite.createdBy != context.userId ||
            invite.usable(DateTime.now())) {
          throw const HouseholdFailure('Aktif daveti önce iptal et.');
        }
        transaction.delete(ref);
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    );
  });
}
