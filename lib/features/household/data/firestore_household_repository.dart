import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/household.dart';
import '../domain/household_repository.dart';
import 'firestore_household_context.dart';

// P-EV-15.2/3: server-authoritative membership and atomic household creation.
class FirestoreHouseholdRepository implements HouseholdRepository {
  FirestoreHouseholdRepository(this.context);
  final FirestoreHouseholdContext context;
  static const server = GetOptions(source: Source.server);

  @override
  Future<Household?> load() => context.run(() async {
    // P-EV-16.2: closed homes are inactive; clear only our stale pointer.
    final id = await context.database.runTransaction<String?>(
      (transaction) async {
        context.checkIdentity();
        final member = await transaction.get(context.membership);
        if (!member.exists) return null;
        final id = context.documentId(member.data()?['householdID']);
        final house = await transaction.get(context.home(id));
        if (house.data()?['deletedAt'] != null) {
          transaction.delete(context.membership);
          return null;
        }
        return id;
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    );
    if (id == null) return null;
    return context.decodeHome(await context.home(id).get(server));
  });

  @override
  Future<Household> create(String name) => context.run(() async {
    final clean = HouseholdRules.name(name);
    final home = context.database.collection('households').doc();
    await context.database.runTransaction((transaction) async {
      context.checkIdentity();
      final existing = await transaction.get(context.membership);
      if (existing.exists) {
        throw const HouseholdFailure('Zaten bir eve üyesin. Evini yenile.');
      }
      transaction.set(home, {
        'name': clean,
        'ownerID': context.userId,
        'memberIDs': [context.userId],
        'createdAt': FieldValue.serverTimestamp(),
      });
      transaction.set(context.membership, {'householdID': home.id});
    });
    return context.decodeHome(await home.get(server));
  });

  @override
  Future<List<HouseholdMember>> members(Household household) =>
      context.run(() async {
        final snapshot = await context
            .home(household.id)
            .collection('members')
            .get(server);
        final names = <String, String>{};
        for (final document in snapshot.docs) {
          names[document.id] = HouseholdRules.memberName(
            document.data()['displayName'] as String,
          );
        }
        return [
          for (var i = 0; i < household.memberIds.length; i++)
            HouseholdMember(
              household.memberIds[i],
              names[household.memberIds[i]] ?? 'Ev üyesi ${i + 1}',
              hasProfileName: names.containsKey(household.memberIds[i]),
            ),
        ];
      });

  @override
  Future<void> saveName(String homeId, String name) => context.run(() async {
    final clean = HouseholdRules.memberName(name);
    final home = context.home(homeId);
    await context.database.runTransaction((transaction) async {
      context.checkIdentity();
      final current = context.decodeHome(await transaction.get(home));
      if (!current.memberIds.contains(context.userId)) {
        throw const HouseholdFailure('Güncel ev üyeliği gerekiyor.');
      }
      transaction.set(home.collection('members').doc(context.userId), {
        'displayName': clean,
      });
    });
  });

  // P-EV-31.3: read the same server guard as the financial transaction.
  Future<void> _financeClear(
    Transaction transaction,
    String homeId,
    String? uid,
  ) async {
    final guard = await transaction.get(
      context.home(homeId).collection('finance').doc('state'),
    );
    if (!guard.exists) return;
    final counts = (guard.data()!['counts'] as Map).cast<String, int>();
    if (uid == null
        ? counts.values.any((v) => v != 0)
        : (counts[uid] ?? 0) != 0) {
      throw const HouseholdFailure(
        'Açık borç, alacak veya bekleyen ödeme düzeltmesi var. Önce Masraflar bölümünde hesaplaşın.',
      );
    }
  }

  // P-EV-16.2: an owner cannot remove themselves; all related writes commit together.
  @override
  Future<void> removeMember(String homeId, String memberId) =>
      context.run(() async {
        final ref = context.home(homeId);
        final membership = context.database
            .collection('users')
            .doc(memberId)
            .collection('membership')
            .doc('current');
        await context.database.runTransaction(
          (transaction) async {
            context.checkIdentity();
            final house = context.decodeHome(await transaction.get(ref));
            final target = await transaction.get(membership);
            await _financeClear(transaction, homeId, memberId);
            if (house.ownerId != context.userId ||
                memberId == context.userId ||
                !house.memberIds.contains(memberId) ||
                target.data()?['householdID'] != homeId) {
              throw const HouseholdFailure(
                'Bu üyeyi çıkaramazsın. Evini yenile.',
              );
            }
            transaction.update(ref, {
              'memberIDs': FieldValue.arrayRemove([memberId]),
            });
            transaction.delete(membership);
            transaction.delete(ref.collection('members').doc(memberId));
          },
          timeout: const Duration(seconds: 12),
          maxAttempts: 2,
        );
      });

  // P-EV-16.5: own membership, alias and member-list removal commit atomically.
  @override
  Future<void> leaveHome(String homeId) => context.run(() async {
    final ref = context.home(homeId);
    await context.database.runTransaction(
      (transaction) async {
        context.checkIdentity();
        final house = context.decodeHome(await transaction.get(ref));
        final current = await transaction.get(context.membership);
        await _financeClear(transaction, homeId, context.userId);
        if (house.ownerId == context.userId ||
            current.data()?['householdID'] != homeId) {
          throw const HouseholdFailure(
            'Yönetici bu şekilde evden ayrılamaz. Evini yenile.',
          );
        }
        transaction.update(ref, {
          'memberIDs': FieldValue.arrayRemove([context.userId]),
        });
        transaction.delete(context.membership);
        transaction.delete(ref.collection('members').doc(context.userId));
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    );
  });

  @override
  Future<void> deleteHome(String homeId) => context.run(() async {
    final ref = context.home(homeId);
    await context.database.runTransaction(
      (transaction) async {
        context.checkIdentity();
        final house = context.decodeHome(await transaction.get(ref));
        await _financeClear(transaction, homeId, null);
        if (house.ownerId != context.userId) {
          throw const HouseholdFailure('Evi yalnız yönetici silebilir.');
        }
        transaction.update(ref, {'deletedAt': FieldValue.serverTimestamp()});
        transaction.delete(context.membership);
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    );
  });

  @override
  Stream<Household?> watch() {
    late StreamController<Household?> controller;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? membership;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? home;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? profiles;
    var generation = 0;
    var cancelled = false;
    String? connected;
    Household? latest;
    void fail(Object error) {
      if (cancelled) return;
      if (error is FirebaseException && error.code == 'permission-denied') {
        final ticket = generation;
        // Removal events can arrive before the current-membership snapshot.
        unawaited(
          load()
              .then((value) {
                if (!cancelled && ticket == generation) controller.add(value);
              })
              .catchError((Object problem) {
                if (!cancelled && ticket == generation) {
                  controller.addError(context.failure(problem));
                }
              }),
        );
      } else {
        controller.addError(context.failure(error));
      }
    }

    Future<void> connect(String? id) async {
      final ticket = ++generation;
      connected = id;
      latest = null;
      await home?.cancel();
      await profiles?.cancel();
      if (cancelled || ticket != generation) return;
      if (id == null) {
        controller.add(null);
        return;
      }
      home = context
          .home(id)
          .snapshots(includeMetadataChanges: true)
          .listen(
            (snapshot) {
              if (cancelled ||
                  ticket != generation ||
                  snapshot.metadata.isFromCache) {
                return;
              }
              try {
                context.checkIdentity();
                if (snapshot.data()?['deletedAt'] != null) {
                  latest = null;
                  controller.add(null);
                  // The server has closed access already. Self-cleanup is idempotent.
                  unawaited(
                    load()
                        .then((value) {
                          if (!cancelled && ticket == generation) {
                            controller.add(value);
                          }
                        })
                        .catchError((Object error) {
                          if (!cancelled && ticket == generation) fail(error);
                        }),
                  );
                  return;
                }
                final next = context.decodeHome(snapshot);
                if (latest != null &&
                    latest!.name == next.name &&
                    latest!.ownerId == next.ownerId &&
                    latest!.memberIds.length == next.memberIds.length &&
                    Iterable<int>.generate(
                      next.memberIds.length,
                    ).every((i) => latest!.memberIds[i] == next.memberIds[i])) {
                  return; // Metadata-only server events must not reload aliases.
                }
                latest = next;
                controller.add(next);
              } catch (error) {
                fail(error);
              }
            },
            onError: (Object error) {
              if (!cancelled && ticket == generation) fail(error);
            },
          );
      profiles = context
          .home(id)
          .collection('members')
          .snapshots()
          .listen(
            (snapshot) {
              if (!cancelled &&
                  ticket == generation &&
                  latest != null &&
                  !snapshot.metadata.isFromCache) {
                controller.add(latest);
              }
            },
            onError: (Object error) {
              if (!cancelled && ticket == generation && latest != null) {
                fail(error);
              }
            },
          );
    }

    controller = StreamController<Household?>(
      onListen: () {
        membership = context.membership
            .snapshots(includeMetadataChanges: true)
            .listen((snapshot) {
              if (cancelled || snapshot.metadata.isFromCache) return;
              try {
                context.checkIdentity();
                final id = snapshot.exists
                    ? context.documentId(snapshot.data()?['householdID'])
                    : null;
                if (connected == id && generation > 0) return;
                unawaited(connect(id));
              } catch (error) {
                fail(error);
              }
            }, onError: fail);
      },
      onCancel: () async {
        cancelled = true;
        generation++;
        await membership?.cancel();
        await home?.cancel();
        await profiles?.cancel();
      },
    );
    return controller.stream;
  }
}
