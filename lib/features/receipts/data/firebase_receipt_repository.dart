import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

import '../../household/data/firestore_household_context.dart';
import '../domain/expense_receipt.dart';

// P-EV-45.1/2 — resumable two-service protocol, never a public download URL.
class FirebaseReceiptRepository implements ReceiptRepository {
  FirebaseReceiptRepository(
    this.context,
    this.homeID,
    this.expenseID, {
    this.readOnly = false,
  }) : storage = FirebaseStorage.instanceFor(
         app: context.database.app,
         bucket: 'gs://evortak-flutter.firebasestorage.app',
       ) {
    context.documentId(homeID);
    context.documentId(expenseID);
    storage.setMaxUploadRetryTime(const Duration(seconds: 20));
    storage.setMaxOperationRetryTime(const Duration(seconds: 10));
    _auth = context.auth.authStateChanges().listen((u) {
      if (u?.uid != userID) _revoke();
    });
    _home = context.home(homeID).snapshots().listen((s) {
      final d = s.data();
      if (!readOnly &&
          (d == null ||
              d.containsKey('deletedAt') ||
              (d['memberIDs'] is! List ||
                  !(d['memberIDs'] as List).contains(userID)))) {
        _revoke();
      }
    }, onError: (_) => _revoke());
  }
  final FirestoreHouseholdContext context;
  final String homeID, expenseID;
  final FirebaseStorage storage;
  @override
  final bool readOnly;
  @override
  String get userID => context.userId;
  bool _closed = false;
  StreamSubscription<dynamic>? _auth, _home;
  final _access = StreamController<bool>.broadcast();
  @override
  Stream<bool> get accessChanges => _access.stream;
  UploadTask? _upload;
  static const _server = GetOptions(source: Source.server);
  DocumentReference<Map<String, dynamic>> get _ref =>
      context.home(homeID).collection('expenseReceipts').doc(expenseID);
  DocumentReference<Map<String, dynamic>> get _quota =>
      context.database.collection('receiptQuota').doc('global');
  void _check({bool write = false}) {
    if (_closed) {
      throw const ReceiptFailure(
        'Hesap veya ev erişimi değişti. Ekranı yeniden aç.',
      );
    }
    context.checkIdentity();
    if (write && readOnly) {
      throw const ReceiptFailure('Arşiv yalnız görüntülenebilir.');
    }
  }

  void _revoke() {
    if (_closed) return;
    _access.add(false);
    close();
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      _check();
      await context.verify();
      final r = await action();
      _check();
      return r;
    } on ReceiptFailure {
      rethrow;
    } on TimeoutException {
      throw const ReceiptFailure(
        'Belge işleminin sonucu doğrulanamadı. Yenile ile kontrol et.',
      );
    } on FirebaseException catch (e) {
      throw ReceiptFailure(switch (e.code) {
        'permission-denied' || 'unauthorized' || 'unauthenticated' => 'Belgee erişim yetkin yok veya belge hizmeti henüz etkin değil. Yenileyip kontrol et.',
        'quota-exceeded' =>
          'Belge hizmetinin kotası doldu. Şu an yükleme yapılamıyor.',
        'bucket-not-found' || 'project-not-found' =>
          'Belge deposu henüz etkin değil. Kurulum tamamlanınca tekrar dene.',
        'object-not-found' =>
          'Belge dosyası henüz yüklenmemiş. Kaldırıp yeniden seçebilirsin.',
        _ => 'Belge işlemi doğrulanamadı. İnternet bağlantını kontrol edip Yenile ile tekrar dene.',
      });
    }
  }

  ExpenseReceipt _decode(DocumentSnapshot<Map<String, dynamic>> s) {
    final d = Map<String, dynamic>.from(s.data()!);
    for (final k in ['createdAt', 'updatedAt']) {
      if (d[k] is Timestamp) d[k] = (d[k] as Timestamp).toDate();
    }
    return ExpenseReceipt.decode(d, homeID, expenseID);
  }

  Future<T> _wait<T>(Future<T> f) => f.timeout(const Duration(seconds: 20));
  @override
  Future<ExpenseReceipt?> load() => _run(() async {
    final s = await _wait(_ref.get(_server));
    _check();
    return s.exists ? _decode(s) : null;
  });
  Future<void> _state(ExpenseReceipt r, String status) =>
      context.database.runTransaction((tx) async {
        _check(write: true);
        final s = await tx.get(_ref);
        _check(write: true);
        if (!s.exists || _decode(s).uploadID != r.uploadID) {
          throw const ReceiptFailure('Belge değişti. Yenileyip kontrol et.');
        }
        final current = _decode(s);
        if (current.status.name == status) return;
        if (status == 'ready' && current.status != ReceiptStatus.pending) {
          throw const ReceiptFailure(
            'Belge kaldırılıyor. Yenile ile kontrol et.',
          );
        }
        tx.update(_ref, {
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }, timeout: const Duration(seconds: 15));
  @override
  Future<void> attach(ReceiptImage image) => _run(() async {
    _check(write: true);
    final uploadID = const Uuid().v4();
    final path = ExpenseReceipt.objectPath(homeID, expenseID, uploadID);
    await context.database.runTransaction((tx) async {
      _check(write: true);
      final previous = await tx.get(_ref), quota = await tx.get(_quota);
      _check(write: true);
      if (previous.exists) {
        throw const ReceiptFailure(
          'Bu giderin belgeyi var veya yüklemesi yarım kaldı. Yenileyip kontrol et.',
        );
      }
      final uploads = quota.data()?['uploads'] ?? 0,
          bytes = quota.data()?['bytes'] ?? 0;
      if (uploads is! int || bytes is! int || uploads < 0 || bytes < 0) {
        throw const ReceiptFailure(
          'Yükleme bütçesi okunamadı. Kayıt değiştirilmedi.',
        );
      }
      if (uploads >= 500 ||
          bytes + image.bytes.length > 500 * ReceiptImage.maxBytes) {
        throw const ReceiptFailure(
          'Projenin toplam belge yükleme bütçesi doldu. Yeni belge eklenemiyor. Silmek bu bütçeyi geri artırmaz.',
        );
      }
      tx.set(_quota, {
        'uploads': uploads + 1,
        'bytes': bytes + image.bytes.length,
        'lastHome': homeID,
        'lastExpense': expenseID,
        'lastUpload': uploadID,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(_ref, {
        'schemaVersion': 1,
        'homeID': homeID,
        'expenseID': expenseID,
        'creatorUID': userID,
        'uploadID': uploadID,
        'path': path,
        'contentType': image.contentType,
        'size': image.bytes.length,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }, timeout: const Duration(seconds: 15));
    _check(write: true);
    final task = storage
        .ref(path)
        .putData(
          image.bytes,
          SettableMetadata(
            contentType: image.contentType,
            cacheControl: 'private, no-store',
            customMetadata: {'uploadID': uploadID, 'creatorUID': userID},
          ),
        );
    _upload = task;
    try {
      await task.timeout(const Duration(seconds: 30));
    } on TimeoutException {
      await task.cancel();
      rethrow;
    } finally {
      if (identical(_upload, task)) _upload = null;
    }
    _check(write: true);
    final r = await load();
    _check(write: true);
    if (r == null || r.uploadID != uploadID) {
      throw const ReceiptFailure('Belge değişti. Yenileyip kontrol et.');
    }
    await _confirm(r);
  });
  Future<void> _confirm(ExpenseReceipt r) async {
    final m = await _wait(storage.ref(r.path).getMetadata());
    _check(write: true);
    if (m.size != r.size ||
        m.contentType != r.contentType ||
        m.customMetadata?['uploadID'] != r.uploadID ||
        m.customMetadata?['creatorUID'] != r.creatorUID) {
      throw const ReceiptFailure(
        'Yüklenen belge doğrulanamadı. Belgeyi kaldırıp yeniden seç.',
      );
    }
    await _state(r, 'ready');
  }

  @override
  Future<void> recover(ExpenseReceipt r) => _run(() async {
    _check(write: true);
    if (r.status == ReceiptStatus.pending) {
      await _confirm(r);
    } else if (r.status == ReceiptStatus.deleting) {
      await _delete(r);
    }
  });
  @override
  Future<void> remove(ExpenseReceipt r) => _run(() async {
    _check(write: true);
    await _state(r, 'deleting');
    _check(write: true);
    await _delete(r);
  });
  Future<void> _delete(ExpenseReceipt r) async {
    try {
      await _wait(storage.ref(r.path).delete());
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
    _check(write: true);
    await context.database.runTransaction((tx) async {
      final s = await tx.get(_ref);
      _check(write: true);
      if (!s.exists) return;
      final current = _decode(s);
      if (current.uploadID != r.uploadID ||
          current.status != ReceiptStatus.deleting) {
        throw const ReceiptFailure('Belge değişti. Yenileyip kontrol et.');
      }
      tx.delete(_ref);
    }, timeout: const Duration(seconds: 15));
  }

  @override
  Future<Uint8List> download(ExpenseReceipt r) => _run(() async {
    final current = await load();
    _check();
    if (current?.uploadID != r.uploadID ||
        current?.status != ReceiptStatus.ready) {
      throw const ReceiptFailure('Belge değişti. Yenileyip kontrol et.');
    }
    final bytes = await _wait(
      storage.ref(r.path).getData(ReceiptImage.maxBytes),
    );
    _check();
    if (bytes == null ||
        bytes.length != r.size ||
        ReceiptImage(bytes).contentType != r.contentType) {
      throw const ReceiptFailure('Belge görseli doğrulanamadı.');
    }
    return bytes;
  });
  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _upload?.cancel();
    _auth?.cancel();
    _home?.cancel();
    _access.close();
  }
}
