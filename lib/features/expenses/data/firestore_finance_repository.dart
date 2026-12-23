import 'package:cloud_firestore/cloud_firestore.dart';

import '../../notifications/domain/notification_plan.dart';
import '../../notifications/data/firestore_notification_repository.dart';

import 'finance_guard_plan.dart';

import '../../household/data/firestore_household_context.dart';
import '../domain/expense_split.dart';
import '../domain/finance_record.dart';
import '../domain/finance_engine.dart';
import '../domain/finance_repository.dart';

// P-EV-31.3: online transactions; scoped immutable intents and atomic departure counters.
class FirestoreFinanceRepository implements FinanceRepository {
  FirestoreFinanceRepository(this.context, this.homeId, this.memberNames);
  final FirestoreHouseholdContext context;
  final String homeId;
  final Map<String, String> Function() memberNames;
  bool _closed = false;
  CollectionReference<Map<String, dynamic>> get _expenses =>
      context.home(homeId).collection('expenses');
  DocumentReference<Map<String, dynamic>> get _state =>
      context.home(homeId).collection('finance').doc('state');
  void _identity() {
    if (_closed) throw const ExpenseFailure('Finans alanı değişti.');
    context.checkIdentity();
  }

  FinanceRecord _decode(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    if (d == null || d['id'] != doc.id || d['updatedAt'] is! Timestamp) {
      throw const ExpenseFailure(
        'Masraf kaydı okunamadı; mevcut veri korunuyor.',
      );
    }
    final copy = Map<String, dynamic>.from(d)..remove('updatedAt');
    return FinanceRecord(copy);
  }

  @override
  Stream<List<FinanceRecord>> watch() => _expenses.snapshots().map((s) {
    _identity();
    return s.docs.map(_decode).toList();
  });
  @override
  Future<List<FinanceRecord>> load() => context.run(() async {
    _identity();
    final s = await _expenses.get(const GetOptions(source: Source.server));
    _identity();
    return s.docs.map(_decode).toList();
  });
  @override
  Future<FinanceRecord> execute(
    FinanceCommand command,
  ) => context.run(() async {
    _identity();
    return context.database.runTransaction<FinanceRecord>(
      (tx) async {
        _identity();
        final home = context.decodeHome(await tx.get(context.home(homeId)));
        final membership = await tx.get(context.membership);
        if (membership.data()?['householdID'] != homeId) {
          throw const ExpenseFailure('Ev üyeliği değişti.');
        }
        final ref = _expenses.doc(command.expenseId);
        final snapshot = await tx.get(ref);
        final previous = snapshot.exists ? _decode(snapshot) : null;
        final state = await tx.get(_state);
        FinanceRecord? parent;
        if (command.kind == 'prepare') {
          final p = await tx.get(
            _expenses.doc(command.payload['parent'] as String),
          );
          if (!p.exists) {
            throw const ExpenseFailure('Kaynak fatura bulunamadı.');
          }
          parent = _decode(p);
        }
        final next = FinanceEngine.apply(
          command: command,
          previous: previous,
          parent: parent,
          actor: context.userId,
          members: home.memberIds.toSet(),
          names: memberNames(),
        );
        if (identical(next, previous)) return next;
        final counts = state.exists
            ? (state.data()!['counts'] as Map).cast<String, int>()
            : <String, int>{};
        final plan = FinanceGuardPlan(
          next: next,
          previous: previous,
          counts: counts,
          revision: state.data()?['revision'] as int? ?? 0,
        );
        final notification = paymentNotification(homeId, context.userId, next);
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
        tx.set(ref, {...next.data, 'updatedAt': FieldValue.serverTimestamp()});
        tx.set(_state, plan.state);
        return next;
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    );
  });
  @override
  void close() {
    _closed = true;
  }
}
