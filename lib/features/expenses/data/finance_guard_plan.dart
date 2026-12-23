import '../domain/expense_split.dart';
import '../domain/finance_record.dart';

// P-EV-31.3 / AC-EV-31.7/8: wire metadata for one indivisible transaction.
class FinanceGuardPlan {
  FinanceGuardPlan({
    required FinanceRecord next,
    required FinanceRecord? previous,
    required Map<String, int> counts,
    required int revision,
  }) {
    final data = next.data;
    final kind = (data['history'] as List).last['kind'] as String;
    final updated = Map<String, int>.from(counts);
    for (final uid in {...?previous?.locked, ...next.locked}) {
      final value =
          (counts[uid] ?? 0) +
          (next.locked.contains(uid) ? 1 : 0) -
          ((previous?.locked.contains(uid) ?? false) ? 1 : 0);
      if (value < 0) {
        throw const ExpenseFailure(
          'Finans koruma kaydı tutarsız; işlem yapılmadı.',
        );
      }
      updated[uid] = value;
    }
    final indices = <int>[-2];
    if (['create', 'edit', 'cancel', 'billPaid'].contains(kind)) {
      final oldSize = previous?.participants.length ?? 0;
      final n = next.participants.length > oldSize
          ? next.participants.length
          : oldSize;
      indices.addAll(List.generate(n, (i) => i));
    } else if (kind != 'prepare') {
      indices.add(-1);
    }
    proofs = Map.unmodifiable({
      for (final i in indices)
        '${next.id}_$i': Map<String, dynamic>.unmodifiable({
          'expenseId': next.id,
          'operation': data['lastOp'],
          'index': i,
        }),
    });
    state = Map.unmodifiable({
      'revision': revision + 1,
      'expenseId': next.id,
      'lastOp': data['lastOp'],
      'counts': Map<String, int>.unmodifiable(updated),
    });
  }
  late final Map<String, Map<String, dynamic>> proofs;
  late final Map<String, dynamic> state;
}
