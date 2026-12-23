import 'package:cloud_firestore/cloud_firestore.dart';

import '../../household/data/firestore_household_context.dart';
import '../domain/finance_lifecycle.dart';
import '../domain/expense_split.dart';

// P-EV-39.2: bounded steps; no trust in a client's "migration complete" claim.
class FinanceMigrator {
  FinanceMigrator(this.context, this.home, this.check, this.progress);
  final FirestoreHouseholdContext context;
  final String home;
  final void Function() check;
  final void Function(String?) progress;
  DocumentReference<Map<String, dynamic>> expense(String id) =>
      context.home(home).collection('expenses').doc(id);
  DocumentReference<Map<String, dynamic>> marker(String id) =>
      context.home(home).collection('financeMigrations').doc(id);
  DocumentReference<Map<String, dynamic>> archive(String id, int rev) => context
      .home(home)
      .collection('financeLegacy')
      .doc(id)
      .collection('versions')
      .doc('$rev');
  DocumentReference<Map<String, dynamic>> payment(String id, String pay) =>
      expense(id).collection('financePayments').doc(pay);
  DocumentReference<Map<String, dynamic>> correction(String id, String op) =>
      expense(id).collection('paymentCorrections').doc(op);
  Future<T> transaction<T>(Future<T> Function(Transaction) action) =>
      context.run(
        () => context.database.runTransaction(
          action,
          timeout: const Duration(seconds: 12),
          maxAttempts: 2,
        ),
      );
  Future<void> run(String id, {bool abort = false}) async {
    if (abort) {
      await transaction((tx) async {
        check();
        final m = await tx.get(marker(id));
        if (m.data()?['phase'] == 'copying') {
          tx.update(marker(id), {'phase': 'aborted'});
        }
      });
      progress(null);
      return;
    }
    try {
      await transaction((tx) async {
        check();
        final e = await tx.get(expense(id));
        final m = await tx.get(marker(id));
        if (e.data() == null) throw const ExpenseFailure('Gider bulunamadı.');
        if (e.data()!['schemaVersion'] == 2 ||
            m.data()?['phase'] == 'copying') {
          return;
        }
        final d = e.data()!;
        final rev = d['revision'] as int;
        final old = await tx.get(archive(id, rev));
        if (!old.exists) tx.set(archive(id, rev), d);
        tx.set(marker(id), {
          'version': 2,
          'phase': 'copying',
          'sourceRevision': rev,
          'paymentIDs': (d['payments'] as Map).keys.toList(),
          'cursor': 0,
          'lastRequests': <String, String>{},
        });
      });
      while (true) {
        check();
        final more = await transaction((tx) async {
          check();
          final ms = await tx.get(marker(id));
          final m = ms.data();
          if (m == null || m['phase'] == 'active') return false;
          if (m['phase'] == 'aborted') {
            throw const ExpenseFailure(
              'Geçiş durduruldu; eski kayıt korunuyor.',
            );
          }
          final source = await tx.get(archive(id, m['sourceRevision']));
          final raw = source.data()!;
          final r = FinanceV2Codec.hydrate(raw, {});
          final ids = (m['paymentIDs'] as List).cast<String>();
          final cursor = m['cursor'] as int;
          final total = ids.length + r.history.length;
          progress(
            'Finans kaydı hazırlanıyor: $cursor / $total. Eski kayıt ve borç korunuyor.',
          );
          if (cursor == total) {
            final current = await tx.get(expense(id));
            if (current.data()?['revision'] != r.revision) {
              throw const ExpenseFailure('Geçiş kaynağı değişti.');
            }
            tx.set(expense(id), {
              ...FinanceV2Codec.wire(r),
              'updatedAt': raw['updatedAt'],
            });
            tx.update(marker(id), {'phase': 'active'});
            return false;
          }
          final requests = (m['lastRequests'] as Map).cast<String, dynamic>();
          if (cursor < ids.length) {
            final pay = ids[cursor];
            tx.set(payment(id, pay), FinanceV2Codec.envelope(home, r, pay, ''));
          } else {
            final event = r.history[cursor - ids.length];
            final kind = event['kind'];
            final pay = event['paymentId'] as String;
            if (kind == 'requestReversal') {
              // Reads before writes; immutable request ID is the original operation ID.
              final ps = await tx.get(payment(id, pay));
              final env = Map<String, dynamic>.from(ps.data()!);
              requests[pay] = event['op'];
              env['correctionID'] = event['op'];
              tx.set(
                correction(id, event['op']),
                FinanceV2Codec.correction(home, r, event, legacy: true),
              );
              tx.set(payment(id, pay), env);
            } else if (kind == 'acceptReversal' || kind == 'rejectReversal') {
              final op = requests[pay];
              if (op is! String) {
                throw const ExpenseFailure(
                  'Eski düzeltmenin istek kaydı yok; geçmiş uydurulmadı.',
                );
              }
              final cs = await tx.get(correction(id, op));
              if (cs.data()?['status'] != 'pending') {
                throw const ExpenseFailure('Eski düzeltme sırası tutarsız.');
              }
              tx.update(correction(id, op), {
                'status': kind == 'acceptReversal' ? 'accepted' : 'rejected',
                'revision': 2,
                'decidedAt': event['at'],
                'decisionOp': event['op'],
              });
            }
          }
          tx.update(marker(id), {
            'cursor': cursor + 1,
            'lastRequests': requests,
          });
          return true;
        });
        if (!more) break;
      }
    } finally {
      progress(null);
    }
  }
}
