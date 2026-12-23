import 'dart:convert';

import 'expense_split.dart';
import 'finance_record.dart';
import 'payment_ledger.dart';

// P-EV-39.1/4: canonical lifecycles, not a second editable expense ledger.
class BillTemplate {
  BillTemplate(Map<String, dynamic> value) : data = Map.unmodifiable(value) {
    if (data.length != 12 ||
        id.isEmpty ||
        id.contains('/') ||
        creator.isEmpty ||
        payer.isEmpty ||
        title.trim().isEmpty ||
        title.length > 500 ||
        ![
          'Market',
          'Aidat',
          'Elektrik',
          'Su',
          'Doğalgaz',
          'İnternet',
          'Diğer',
        ].contains(data['category']) ||
        data['active'] is! bool ||
        revision < 1 ||
        anchor < 1 ||
        anchor > 31 ||
        year < 2000 ||
        year > 2100 ||
        month < 1 ||
        month > 12 ||
        (data['sourceID'] as String).isEmpty ||
        (data['lastOp'] as String).isEmpty) {
      throw const ExpenseFailure('Fatura şablonu okunamadı; kayıt korunuyor.');
    }
  }
  final Map<String, dynamic> data;
  String get id => data['id'];
  String get creator => data['creator'];
  String get payer => data['payer'];
  String get title => data['title'];
  int get anchor => data['anchor'];
  int get revision => data['revision'];
  int get year => data['lastYear'];
  int get month => data['lastMonth'];
  bool get active => data['active'];
  DateTime get nextMonth => DateTime.utc(year, month + 1, 1);
  String get nextID => '${id}_${nextMonth.year}_${nextMonth.month}';
  static BillTemplate fromExpense(FinanceRecord r, String op) => BillTemplate({
    'id': r.data['series'],
    'creator': r.creator,
    'payer': r.payer,
    'title': r.title,
    'category': r.data['category'],
    'anchor': r.data['anchor'],
    'active': true,
    'revision': 1,
    'lastOp': op,
    'lastYear': r.data['year'],
    'lastMonth': r.data['month'],
    'sourceID': r.id,
  });
}

class CanonicalPayment {
  CanonicalPayment(Map<String, dynamic> value)
    : data = Map.unmodifiable(value) {
    if (data.length != 5 ||
        data['homeID'] is! String ||
        data['expenseID'] is! String ||
        data['correctionID'] is! String ||
        data['sourceRevision'] is! int ||
        data['payment'] is! Map) {
      throw const ExpenseFailure('Bağımsız ödeme kaydı okunamadı.');
    }
    try {
      final p = payment;
      if (p.length != 8 ||
          p['id'] is! String ||
          (p['id'] as String).isEmpty ||
          p['revision'] is! int ||
          data['sourceRevision'] < 1) {
        throw StateError('shape');
      }
      PaymentLedger(
        debtorId: p['debtor'],
        creditorId: p['creditor'],
        share: TryMoney.fromMinor(9007199254740991),
        payments: [
          ExpensePayment(
            id: p['id'],
            debtorId: p['debtor'],
            creditorId: p['creditor'],
            amount: TryMoney.fromMinor(p['amount']),
            status: PaymentStatus.values.byName(p['status']),
            reversal: ReversalStatus.values.byName(p['reversal']),
            reversalRequestedBy: p['requester'] == '' ? null : p['requester'],
            revision: p['revision'],
          ),
        ],
      );
    } catch (_) {
      throw const ExpenseFailure(
        'Bağımsız ödeme alanları tutarsız; kayıt korunuyor.',
      );
    }
  }
  final Map<String, dynamic> data;
  Map<String, dynamic> get payment =>
      (data['payment'] as Map).cast<String, dynamic>();
  String get expenseID => data['expenseID'];
}

class PaymentCorrection {
  PaymentCorrection(Map<String, dynamic> value)
    : data = Map.unmodifiable(value) {
    if (data.length != 13 ||
        !['pending', 'accepted', 'rejected'].contains(data['status']) ||
        data['revision'] is! int ||
        [
          'id',
          'homeID',
          'expenseID',
          'paymentID',
          'requester',
          'counterparty',
        ].any((k) => data[k] is! String || (data[k] as String).isEmpty) ||
        data['createdAt'] is! int ||
        data['sourceRevision'] is! int ||
        data['legacy'] is! bool ||
        data['requester'] == data['counterparty'] ||
        (data['status'] == 'pending'
            ? (data['revision'] != 1 ||
                  data['decidedAt'] != null ||
                  data['decisionOp'] != null)
            : (data['revision'] != 2 ||
                  data['decidedAt'] is! int ||
                  data['decisionOp'] is! String))) {
      throw const ExpenseFailure('Karşılıklı düzeltme kaydı okunamadı.');
    }
  }
  final Map<String, dynamic> data;
  String get id => data['id'];
  String get expenseID => data['expenseID'];
}

class FinanceLifecycleFeed {
  const FinanceLifecycleFeed({
    this.templates = const [],
    this.payments = const [],
    this.corrections = const [],
  });
  final List<BillTemplate> templates;
  final List<CanonicalPayment> payments;
  final List<PaymentCorrection> corrections;
}

abstract interface class FinanceLifecycleRepository {
  Stream<String?> get migrationProgress;
  Future<FinanceLifecycleFeed> loadLifecycle({
    String party = 'all',
    String status = 'all',
  });
  Future<BillTemplate> ensureTemplate(FinanceRecord record);
  Future<void> updateTemplate(
    BillTemplate template,
    Map<String, dynamic> changes,
    String op,
  );
  Future<void> migrateExpense(String id, {bool abort = false});
}

class FinanceV2Codec {
  static Map<String, dynamic> wire(FinanceRecord r) => {
    ...r.data,
    'payments': <String, dynamic>{},
    'schemaVersion': 2,
    'paymentIDs': (r.data['payments'] as Map).keys.toList(),
  };
  static FinanceRecord hydrate(
    Map<String, dynamic> wire,
    Map<String, Map<String, dynamic>> payments,
  ) {
    final d = Map<String, dynamic>.from(wire)..remove('updatedAt');
    if (d['schemaVersion'] == null) return FinanceRecord(d);
    if (d.remove('schemaVersion') != 2 ||
        d['payments'] is! Map ||
        (d['payments'] as Map).isNotEmpty) {
      throw const ExpenseFailure('Finans sürümü güvenle okunamadı.');
    }
    final ids = (d.remove('paymentIDs') as List).cast<String>();
    if (ids.length != ids.toSet().length ||
        ids.any((id) => !payments.containsKey(id))) {
      throw const ExpenseFailure(
        'Ödeme kayıtları eşitleniyor; yeniden yenile.',
      );
    }
    d['payments'] = {for (final id in ids) id: payments[id]};
    return FinanceRecord(d, storageVersion: 2);
  }

  static Map<String, dynamic> envelope(
    String home,
    FinanceRecord r,
    String paymentID,
    String correctionID,
  ) => {
    'homeID': home,
    'expenseID': r.id,
    'payment': r.data['payments'][paymentID],
    'correctionID': correctionID,
    'sourceRevision': r.revision,
  };
  static Map<String, dynamic> correction(
    String home,
    FinanceRecord r,
    Map<String, dynamic> event, {
    required bool legacy,
  }) {
    final p = r.data['payments'][event['paymentId']] as Map;
    final actor = event['actor'];
    return {
      'id': event['op'],
      'homeID': home,
      'expenseID': r.id,
      'paymentID': p['id'],
      'requester': actor,
      'counterparty': actor == p['debtor'] ? p['creditor'] : p['debtor'],
      'status': 'pending',
      'revision': 1,
      'createdAt': event['at'],
      'decidedAt': null,
      'decisionOp': null,
      'sourceRevision': r.revision,
      'legacy': legacy,
    };
  }

  static bool same(dynamic a, dynamic b) => jsonEncode(a) == jsonEncode(b);
}
