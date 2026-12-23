import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/data/request_deadline.dart';
import '../domain/household.dart';

// P-EV-15.2: all SDK calls stay bound to one identity and Flutter project.
class FirestoreHouseholdContext {
  FirestoreHouseholdContext(this.userId)
    : database = FirebaseFirestore.instance,
      auth = FirebaseAuth.instance {
    if (database.app.options.projectId != 'evortak-flutter' ||
        auth.app.options.projectId != 'evortak-flutter') {
      throw StateError('Unexpected household project.');
    }
  }

  final String userId;
  final FirebaseFirestore database;
  final FirebaseAuth auth;
  DocumentReference<Map<String, dynamic>> get membership => database
      .collection('users')
      .doc(userId)
      .collection('membership')
      .doc('current');
  DocumentReference<Map<String, dynamic>> home(String id) =>
      database.collection('households').doc(id);
  DocumentReference<Map<String, dynamic>> invitation(String token) =>
      database.collection('invitations').doc(token);

  void checkIdentity() {
    if (auth.currentUser?.uid != userId) {
      throw const HouseholdFailure(
        'Oturum değişti. Hesap ekranını yeniden aç.',
      );
    }
  }

  Future<void> verify() async {
    checkIdentity();
    if (!auth.currentUser!.emailVerified) {
      throw const HouseholdFailure('Ev işlemleri için e-postanı doğrula.');
    }
    // P-EV-16.1: SDK refreshes its token; reads must not force a refresh loop.
  }

  Future<T> run<T>(Future<T> Function() operation) async {
    try {
      await verify();
      final result = await requestWithDeadline(operation);
      checkIdentity();
      return result;
    } on HouseholdFailure {
      rethrow;
    } on TimeoutException {
      throw const HouseholdFailure(
        'İşlemin sonucu zamanında doğrulanamadı. Bağlantını kontrol edip Yenile ile sonucu kontrol et.',
        retryable: true,
      );
    } on FirebaseException catch (error) {
      throw failure(error);
    } on FormatException {
      throw const HouseholdFailure('Ev bilgileri okunamadı. Yeniden dene.');
    }
  }

  HouseholdFailure failure(Object error) => error is HouseholdFailure
      ? error
      : HouseholdFailure(
          switch (error) {
            HouseholdFailure(:final message) => message,
            FirebaseException(code: 'permission-denied') => 'Bu işlem için yetkin yok veya ev bağlantısı henüz hazırlanmadı. Yenileyerek tekrar dene.',
            FirebaseException(code: 'unavailable' || 'deadline-exceeded') => 'Ev işlemi tamamlanamadı. İnternet bağlantını kontrol et; yeniden denemeden önce evini yenile.',
            FirebaseException(code: 'failed-precondition' || 'not-found') => 'Ev hizmeti henüz hazır değil veya kayıt artık kullanılamıyor. Yenileyerek tekrar dene.',
            _ =>
              'Ev işlemi tamamlanamadı. Bağlantını kontrol edip yeniden dene.',
          },
          retryable:
              error is FirebaseException &&
              ['unavailable', 'deadline-exceeded'].contains(error.code),
        );

  String documentId(Object? value) {
    if (value is! String || value.isEmpty || value.contains('/')) {
      throw const FormatException('Invalid document reference.');
    }
    return value;
  }

  Household decodeHome(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    if (data == null ||
        data['deletedAt'] != null ||
        data['createdAt'] is! Timestamp) {
      throw const FormatException('Invalid household.');
    }
    final members = (data['memberIDs'] as List).cast<String>();
    final owner = documentId(data['ownerID']);
    if (members.isEmpty ||
        members.toSet().length != members.length ||
        !members.contains(owner) ||
        !members.contains(userId)) {
      throw const FormatException('Invalid membership.');
    }
    return Household(
      id: document.id,
      name: HouseholdRules.name(data['name'] as String),
      ownerId: owner,
      memberIds: members,
      adminEpoch: data['adminEpoch'] as String? ?? '',
    );
  }

  HouseholdInvitation decodeInvitation(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    if (data == null ||
        !InvitationLink.validToken(document.id) ||
        data['expiresAt'] is! Timestamp ||
        data['createdAt'] is! Timestamp ||
        !['active', 'accepted', 'revoked'].contains(data['status'])) {
      throw const HouseholdFailure('Bu davet artık kullanılamıyor.');
    }
    return HouseholdInvitation(
      id: document.id,
      householdId: documentId(data['householdID']),
      householdName: HouseholdRules.name(data['householdName'] as String),
      createdBy: documentId(data['createdBy']),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      status: data['status'] as String,
    );
  }
}
