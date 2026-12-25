import '../../receipts/domain/expense_receipt.dart';
import '../../receipts/data/firebase_receipt_repository.dart';
import '../../receipts/data/gallery_receipt_picker.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../notifications/domain/notification_plan.dart';
import '../../notifications/data/firestore_notification_repository.dart';
import 'finance_guard_plan.dart';
import 'finance_migrator.dart';
import '../../household/data/firestore_household_context.dart';
import '../domain/expense_split.dart';
import '../domain/finance_record.dart';
import '../domain/finance_engine.dart';
import '../domain/finance_repository.dart';
import '../domain/finance_lifecycle.dart';

// P-EV-39.2/3: one canonical ledger, atomic projections and resumable V1 migration.
class FirestoreFinanceRepository
    implements
        FinanceRepository,
        FinanceLifecycleRepository,
        ReceiptSource,
        ReceiptBadgeSource,
        DocumentPickerSource {
  // P-EV-46.3 / AC-46.5/6: one bounded metadata listener, no image reads.
  @override
  Stream<Set<String>> watchReceiptExpenseIDs() => context
      .home(homeId)
      .collection('expenseReceipts')
      .where('status', isEqualTo: 'ready')
      .limit(500)
      .snapshots()
      .map((snapshot) {
        _identity();
        return Set<String>.unmodifiable(
          snapshot.docs
              .where((doc) {
                final d = Map<String, dynamic>.from(doc.data());
                for (final k in ['createdAt', 'updatedAt']) {
                  if (d[k] is Timestamp) d[k] = (d[k] as Timestamp).toDate();
                }
                return ExpenseReceipt.decode(d, homeId, doc.id).status ==
                    ReceiptStatus.ready;
              })
              .map((doc) => doc.id),
        );
      });

  @override
  ReceiptRepository receiptRepository(String expenseID) =>
      FirebaseReceiptRepository(context, homeId, expenseID);
  @override
  Future<ExpenseDocument?> pickDocument(DocumentSelectionSource source) =>
      source == DocumentSelectionSource.files
      ? GalleryReceiptPicker().pickFile()
      : GalleryReceiptPicker().pick();
  @override
  Future<ReceiptImage?> pickReceipt() => GalleryReceiptPicker().pick();
  FirestoreFinanceRepository(this.context, this.homeId, this.memberNames);
  final FirestoreHouseholdContext context;
  final String homeId;
  final Map<String, String> Function() memberNames;
  bool _closed = false;
  final _progress = StreamController<String?>.broadcast(sync: true);
  final Map<String, FinanceRecord> _hydrated = {};
  CollectionReference<Map<String, dynamic>> get _expenses =>
      context.home(homeId).collection('expenses');
  CollectionReference<Map<String, dynamic>> get _templates =>
      context.home(homeId).collection('billTemplates');
  DocumentReference<Map<String, dynamic>> get _state =>
      context.home(homeId).collection('finance').doc('state');
  void _identity() {
    if (_closed) throw const ExpenseFailure('Finans alanı değişti.');
    context.checkIdentity();
  }

  FinanceMigrator get _migrator =>
      FinanceMigrator(context, homeId, _identity, (p) {
        if (!_closed) _progress.add(p);
      });
  @override
  Stream<String?> get migrationProgress => _progress.stream;
  @override
  Future<void> migrateExpense(String id, {bool abort = false}) =>
      _migrator.run(id, abort: abort);
  Future<FinanceRecord> _decode(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final d = doc.data();
    if (d == null || d['id'] != doc.id || d['updatedAt'] is! Timestamp) {
      throw const ExpenseFailure('Masraf kaydı okunamadı; veri korunuyor.');
    }
    final payments = <String, Map<String, dynamic>>{};
    if (d['schemaVersion'] == 2) {
      final ps = await doc.reference
          .collection('financePayments')
          .get(const GetOptions(source: Source.server));
      for (final p in ps.docs) {
        final env = CanonicalPayment(p.data());
        if (env.expenseID != doc.id ||
            env.data['homeID'] != homeId ||
            env.payment['id'] != p.id ||
            env.data['sourceRevision'] > d['revision']) {
          throw const ExpenseFailure('Ödeme eşitlemesi sürüyor; yenile.');
        }
        payments[p.id] = env.payment;
      }
    }
    final r = FinanceV2Codec.hydrate(d, payments);
    _hydrated[r.id] = r;
    return r;
  }

  @override
  Stream<List<FinanceRecord>> watch() =>
      _expenses.snapshots().asyncMap((_) => load());
  @override
  Future<List<FinanceRecord>> load() => context.run(() async {
    _identity();
    final s = await _expenses.get(const GetOptions(source: Source.server));
    final records = await Future.wait(s.docs.map(_decode));
    _identity();
    return records;
  });
  @override
  Future<BillTemplate> ensureTemplate(FinanceRecord record) async {
    _identity();
    // Select latest existing period without mutating any historical expense.
    final all = await load();
    final series =
        all
            .where(
              (r) => r.data['series'] == record.data['series'] && r.monthly,
            )
            .toList()
          ..sort(
            (a, b) => (b.data['year'] * 12 + b.data['month']).compareTo(
              a.data['year'] * 12 + a.data['month'],
            ),
          );
    final source = series.isEmpty ? record : series.first;
    return context.run(
      () => context.database.runTransaction(
        (tx) async {
          _identity();
          final ref = _templates.doc(source.data['series']);
          final old = await tx.get(ref);
          if (old.exists) return BillTemplate(old.data()!);
          final wire = await tx.get(_expenses.doc(source.id));
          if (!wire.exists ||
              wire.data()!['revision'] != source.revision ||
              source.creator != context.userId ||
              !source.monthly) {
            throw const ExpenseFailure(
              'Şablonu yalnız faturayı oluşturan hazırlayabilir.',
            );
          }
          final t = BillTemplate.fromExpense(source, const Uuid().v4());
          tx.set(ref, t.data);
          return t;
        },
        timeout: const Duration(seconds: 12),
        maxAttempts: 2,
      ),
    );
  }

  @override
  Future<void> updateTemplate(
    BillTemplate template,
    Map<String, dynamic> changes,
    String op,
  ) => context.run(
    () => context.database.runTransaction(
      (tx) async {
        _identity();
        final ref = _templates.doc(template.id);
        final s = await tx.get(ref);
        final h = context.decodeHome(await tx.get(context.home(homeId)));
        final old = BillTemplate(s.data()!);
        if (old.data['lastOp'] == op) {
          if (changes.entries.every((e) => old.data[e.key] == e.value)) return;
          throw const ExpenseFailure(
            'Aynı işlem kimliği farklı şablon değişikliğinde kullanılamaz.',
          );
        }
        if (old.creator != context.userId ||
            old.revision != template.revision ||
            !h.memberIds.contains(changes['payer'] ?? old.payer)) {
          throw const ExpenseFailure('Şablon veya ödeyen değişti. Yenile.');
        }
        if (changes.keys.any(
          (k) =>
              !['title', 'category', 'payer', 'anchor', 'active'].contains(k),
        )) {
          throw const ExpenseFailure('Şablon değişikliği geçersiz.');
        }
        final next = BillTemplate({
          ...old.data,
          ...changes,
          'revision': old.revision + 1,
          'lastOp': op,
        });
        tx.set(ref, next.data);
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    ),
  );
  @override
  Future<FinanceLifecycleFeed> loadLifecycle({
    String party = 'all',
    String status = 'all',
  }) => context.run(() async {
    _identity();
    Query<Map<String, dynamic>> payments = context.database
        .collectionGroup('financePayments')
        .where('homeID', isEqualTo: homeId);
    Query<Map<String, dynamic>> corrections = context.database
        .collectionGroup('paymentCorrections')
        .where('homeID', isEqualTo: homeId);
    if (party == 'debtor' || party == 'creditor') {
      payments = payments.where('payment.$party', isEqualTo: context.userId);
    }
    if (party == 'requester' || party == 'counterparty') {
      corrections = corrections.where(party, isEqualTo: context.userId);
    }
    if (status != 'all') {
      payments = payments.where('payment.status', isEqualTo: status);
      corrections = corrections.where('status', isEqualTo: status);
    }
    final ts = await _templates.get(const GetOptions(source: Source.server));
    final ps = ['requester', 'counterparty'].contains(party)
        ? null
        : await payments.get(const GetOptions(source: Source.server));
    final cs = ['debtor', 'creditor'].contains(party)
        ? null
        : await corrections.get(const GetOptions(source: Source.server));
    // Ignore stage records until their expense is active. This server read also guards stale membership.
    final es = await _expenses.get(const GetOptions(source: Source.server));
    final active = {
      for (final e in es.docs)
        if (e.data()['schemaVersion'] == 2) e.id,
    };
    _identity();
    return FinanceLifecycleFeed(
      templates: ts.docs.map((d) => BillTemplate(d.data())).toList(),
      payments: (ps?.docs ?? [])
          .where((d) => active.contains(d.data()['expenseID']))
          .map((d) => CanonicalPayment(d.data()))
          .toList(),
      corrections: (cs?.docs ?? [])
          .where((d) => active.contains(d.data()['expenseID']))
          .map((d) => PaymentCorrection(d.data()))
          .toList(),
    );
  });
  @override
  Future<FinanceRecord> execute(FinanceCommand command) async {
    _identity();
    var current = await context.run(
      () => _expenses
          .doc(command.expenseId)
          .get(const GetOptions(source: Source.server)),
    );
    if (current.exists && current.data()!['schemaVersion'] != 2) {
      await migrateExpense(command.expenseId);
    }
    // Capture a validated full snapshot before the transaction. Same expense revision
    // pins it; independent canonical writes cannot change without that revision.
    current = await context.run(
      () => _expenses
          .doc(command.expenseId)
          .get(const GetOptions(source: Source.server)),
    );
    if (current.exists) await context.run(() => _decode(current));
    return context.run(
      () => context.database.runTransaction<FinanceRecord>(
        (tx) async {
          _identity();
          final home = context.decodeHome(await tx.get(context.home(homeId)));
          final membership = await tx.get(context.membership);
          if (membership.data()?['householdID'] != homeId) {
            throw const ExpenseFailure('Ev üyeliği değişti.');
          }
          final ref = _expenses.doc(command.expenseId);
          final snapshot = await tx.get(ref);
          final state = await tx.get(_state);
          FinanceRecord? previous;
          if (snapshot.exists) {
            previous = _hydrated[command.expenseId];
            if (previous == null ||
                previous.revision != snapshot.data()!['revision']) {
              throw const ExpenseFailure(
                'Gider değişti. Yenileyip tekrar dene.',
              );
            }
          }
          FinanceRecord? parent;
          BillTemplate? template;
          if (command.kind == 'prepare') {
            final tr = await tx.get(_templates.doc(command.payload['series']));
            template = BillTemplate(tr.data()!);
            final p = await tx.get(_expenses.doc(template.data['sourceID']));
            parent = _hydrated[p.id];
            if (parent == null || parent.revision != p.data()?['revision']) {
              throw const ExpenseFailure('Kaynak fatura değişti. Yenile.');
            }
            if (previous == null &&
                (template.revision != command.payload['templateRevision'] ||
                    command.expenseId != template.nextID)) {
              throw const ExpenseFailure('Şablon dönemi değişti. Yenile.');
            }
            if (previous != null) return previous;
          }
          final payID = command.payload['paymentId'] as String?;
          DocumentSnapshot<Map<String, dynamic>>? oldPay, oldCorrection;
          if (payID != null) {
            oldPay = await tx.get(ref.collection('financePayments').doc(payID));
            if (['acceptReversal', 'rejectReversal'].contains(command.kind)) {
              final correctionID = oldPay.data()?['correctionID'];
              if (correctionID == null ||
                  correctionID != command.payload['correctionID']) {
                throw const ExpenseFailure('Düzeltme isteği değişti. Yenile.');
              }
              oldCorrection = await tx.get(
                ref.collection('paymentCorrections').doc(correctionID),
              );
            }
          }
          final next = FinanceEngine.apply(
            command: command,
            previous: previous,
            parent: parent,
            template: template,
            actor: context.userId,
            members: home.memberIds.toSet(),
            names: memberNames(),
          );
          if (identical(next, previous)) return next;
          DocumentSnapshot<Map<String, dynamic>>? existingTemplate;
          if (command.kind == 'create' && next.monthly) {
            existingTemplate = await tx.get(
              _templates.doc(next.data['series']),
            );
          }
          final counts = state.exists
              ? (state.data()!['counts'] as Map).cast<String, int>()
              : <String, int>{};
          final plan = FinanceGuardPlan(
            next: next,
            previous: previous,
            counts: counts,
            revision: state.data()?['revision'] as int? ?? 0,
          );
          if (payID != null) {
            final correctionID = command.kind == 'requestReversal'
                ? command.operationId
                : oldPay?.data()?['correctionID'] as String? ?? '';
            tx.set(
              ref.collection('financePayments').doc(payID),
              FinanceV2Codec.envelope(homeId, next, payID, correctionID),
            );
            if (command.kind == 'requestReversal') {
              tx.set(
                ref.collection('paymentCorrections').doc(correctionID),
                FinanceV2Codec.correction(
                  homeId,
                  next,
                  next.history.last,
                  legacy: false,
                ),
              );
            }
            if (oldCorrection != null) {
              tx.update(oldCorrection.reference, {
                'status': command.kind == 'acceptReversal'
                    ? 'accepted'
                    : 'rejected',
                'revision': 2,
                'decidedAt': next.history.last['at'],
                'decisionOp': command.operationId,
              });
            }
          }
          if (command.kind == 'create' &&
              next.monthly &&
              existingTemplate?.exists == false) {
            tx.set(
              _templates.doc(next.data['series']),
              BillTemplate.fromExpense(next, command.operationId).data,
            );
          }
          if (template != null) {
            tx.set(_templates.doc(template.id), {
              ...template.data,
              'lastYear': next.data['year'],
              'lastMonth': next.data['month'],
              'revision': template.revision + 1,
              'lastOp': command.operationId,
            });
          }
          final notification = paymentNotification(
            homeId,
            context.userId,
            next,
          );
          if (notification != null) {
            addNotification(
              (ref, data) => tx.set(ref, data),
              context,
              notification,
            );
          }
          for (final entry in plan.proofs.entries) {
            tx.set(
              context.home(homeId).collection('financeChecks').doc(entry.key),
              entry.value,
            );
          }
          tx.set(ref, {
            ...FinanceV2Codec.wire(next),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          tx.set(_state, plan.state);
          return FinanceRecord(next.data, storageVersion: 2);
        },
        timeout: const Duration(seconds: 12),
        maxAttempts: 2,
      ),
    );
  }

  @override
  void close() {
    _closed = true;
    _progress.close();
  }
}
