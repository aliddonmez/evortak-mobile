import 'dart:convert';

import 'expense_split.dart';
import 'payment_ledger.dart';

// P-EV-31.2/3: JSON-safe immutable financial snapshot; UID, never alias, grants authority.
class FinanceRecord {
  FinanceRecord(Map<String, dynamic> value, {this.storageVersion = 1})
    : _stored = _freeze(jsonDecode(jsonEncode(value))) {
    validate();
  }
  static dynamic _freeze(dynamic v) {
    if (v is Map) {
      return Map<String, dynamic>.unmodifiable(
        v.map((k, value) => MapEntry(k as String, _freeze(value))),
      );
    }
    if (v is List) return List<dynamic>.unmodifiable(v.map(_freeze));
    return v;
  }

  final Map<String, dynamic> _stored;
  final int storageVersion;
  Map<String, dynamic> get data =>
      (jsonDecode(jsonEncode(_stored)) as Map).cast<String, dynamic>();
  String get id => _stored['id'] as String;
  String get title => _stored['title'] as String;
  String get creator => _stored['creator'] as String;
  String get payer => _stored['payer'] as String;
  int get revision => _stored['revision'] as int;
  int get total => _stored['total'] as int;
  bool get paid => _stored['paid'] == true;
  bool get draft => _stored['draft'] == true;
  bool get cancelled => _stored['cancelled'] == true;
  bool get monthly => _stored['monthly'] == true;
  List<String> get participants =>
      (_stored['participants'] as List).cast<String>();
  Map<String, String> get names =>
      (_stored['names'] as Map).cast<String, String>();
  String name(String uid) => names[uid] ?? 'Eski ev üyesi';
  Map<String, int> amounts(String field) =>
      (_stored[field] as Map).cast<String, int>();
  List<Map<String, dynamic>> get history => (_stored['history'] as List)
      .map((e) => (e as Map).cast<String, dynamic>())
      .toList();
  List<ExpensePayment> get payments =>
      (_stored['payments'] as Map).values.map((value) {
        final p = (value as Map).cast<String, dynamic>();
        return ExpensePayment(
          id: p['id'],
          debtorId: p['debtor'],
          creditorId: p['creditor'],
          amount: TryMoney.fromMinor(p['amount']),
          status: PaymentStatus.values.byName(p['status']),
          reversal: ReversalStatus.values.byName(p['reversal']),
          reversalRequestedBy: p['requester'] == '' ? null : p['requester'],
          revision: p['revision'],
        );
      }).toList();
  PaymentLedger ledger(String debtor) => PaymentLedger(
    debtorId: debtor,
    creditorId: payer,
    share: TryMoney.fromMinor(amounts('shares')[debtor] ?? 0),
    payments: payments.where(
      (p) => p.debtorId == debtor && p.creditorId == payer,
    ),
  );
  DateTime? get due {
    final d = data;
    return d['year'] == 0
        ? null
        : DateTime.utc(d['year'], d['month'], d['day'], 7);
  }

  bool get canChange =>
      !cancelled &&
      payments.every(
        (p) =>
            p.status != PaymentStatus.approved &&
            p.status != PaymentStatus.pending &&
            p.reversal != ReversalStatus.pending,
      );
  Set<String> get locked {
    if (!paid || cancelled || draft) return {};
    final result = <String>{};
    for (final uid in participants.where((id) => id != payer)) {
      final l = ledger(uid);
      if (l.remainingMinor > 0 || l.hasPendingReversal) result.add(uid);
    }
    if (result.isNotEmpty) result.add(payer);
    return result;
  }

  void validate() {
    try {
      final d = data;
      const fields = {
        'id',
        'title',
        'category',
        'creator',
        'payer',
        'names',
        'participants',
        'shares',
        'cumulative',
        'total',
        'split',
        'paid',
        'cancelled',
        'draft',
        'year',
        'month',
        'day',
        'monthly',
        'anchor',
        'series',
        'base',
        'payments',
        'history',
        'opIds',
        'revision',
        'lastOp',
        'approved',
        'pending',
        'reversing',
        'locks',
      };
      if (d.keys.toSet().difference(fields).isNotEmpty ||
          fields.difference(d.keys.toSet()).isNotEmpty ||
          !['equal', 'custom'].contains(d['split']) ||
          ![
            'Market',
            'Aidat',
            'Elektrik',
            'Su',
            'Doğalgaz',
            'İnternet',
            'Diğer',
          ].contains(d['category'])) {
        throw StateError('schema');
      }
      Map<String, String>.from(d['names'] as Map);

      if (d['id'] is! String ||
          id.isEmpty ||
          id.contains('/') ||
          title.trim() != title ||
          title.isEmpty ||
          title.length > 500 ||
          creator.isEmpty ||
          payer.isEmpty ||
          revision < 1 ||
          participants.length > 12 ||
          participants.toSet().length != participants.length ||
          (d['history'] as List).isEmpty ||
          history.length > 1000 ||
          (d['payments'] as Map).length > 500) {
        throw StateError('shape');
      }
      if (draft) {
        if (total != 0 ||
            paid ||
            participants.isNotEmpty ||
            amounts('shares').isNotEmpty) {
          throw StateError('draft');
        }
      } else {
        final split = ExpenseSplit.custom(
          TryMoney.fromMinor(total),
          participants,
          amounts('shares').map((k, v) => MapEntry(k, TryMoney.fromMinor(v))),
        );
        if (d['split'] == 'equal' &&
            jsonEncode(split.shares.map((s) => s.amount.minor).toList()) !=
                jsonEncode(
                  ExpenseSplit.equal(
                    TryMoney.fromMinor(total),
                    participants,
                  ).shares.map((s) => s.amount.minor).toList(),
                )) {
          throw StateError('equal');
        }
        var sum = 0;
        final cumul = (d['cumulative'] as List).cast<int>();
        if (cumul.length != participants.length) throw StateError('sum');
        for (var i = 0; i < participants.length; i++) {
          sum += amounts('shares')[participants[i]]!;
          if (cumul[i] != sum) throw StateError('sum');
        }
      }
      if (d['year'] != 0) {
        final date = DateTime.utc(d['year'], d['month'], d['day']);
        if (date.year != d['year'] ||
            date.month != d['month'] ||
            date.day != d['day']) {
          throw StateError('date');
        }
      } else if (monthly) {
        throw StateError('monthly');
      }
      if (monthly && ((d['anchor'] as int) < 1 || (d['anchor'] as int) > 31)) {
        throw StateError('anchor');
      }
      final seen = <String>{};
      for (final p in payments) {
        if (!seen.add(p.id) ||
            ((p.status == PaymentStatus.approved ||
                    p.status == PaymentStatus.pending ||
                    p.reversal == ReversalStatus.pending) &&
                (p.creditorId != payer ||
                    p.debtorId == payer ||
                    !participants.contains(p.debtorId)))) {
          throw StateError('payment');
        }
      }
      for (final uid in participants.where((id) => id != payer)) {
        final l = ledger(uid);
        if ((amounts('approved')[uid] ?? 0) != l.approvedMinor ||
            (amounts('pending')[uid] ?? 0) != l.pendingMinor ||
            (amounts('reversing')[uid] ?? 0) !=
                l.payments
                    .where((p) => p.reversal == ReversalStatus.pending)
                    .length) {
          throw StateError('balance');
        }
      }
      for (final field in ['approved', 'pending', 'reversing']) {
        if (amounts(field).keys
            .any((id) => !participants.contains(id) || id == payer)) {
          throw StateError('balance');
        }
      }
      final locks = (d['locks'] as List).cast<String>();
      if (locks.length != locks.toSet().length ||
          locks.toSet().difference(locked).isNotEmpty ||
          locked.difference(locks.toSet()).isNotEmpty) {
        throw StateError('locks');
      }
      if ((d['opIds'] as List).toSet().length != history.length ||
          (d['opIds'] as List).length != history.length ||
          history.last['op'] != d['lastOp']) {
        throw StateError('history');
      }
    } catch (_) {
      throw const ExpenseFailure(
        'Masraf kaydı güvenle okunamadı; mevcut veriler korunuyor.',
      );
    }
  }
}

class FinanceCommand {
  FinanceCommand({
    required this.expenseId,
    required this.operationId,
    required this.kind,
    required this.expectedRevision,
    required Map<String, dynamic> payload,
  }) : _payload = jsonEncode(payload);
  final String expenseId, operationId, kind;
  final int expectedRevision;
  final String _payload;
  Map<String, dynamic> get payload =>
      (jsonDecode(_payload) as Map).cast<String, dynamic>();
  String get requestKey => jsonEncode([kind, payload]);
}
