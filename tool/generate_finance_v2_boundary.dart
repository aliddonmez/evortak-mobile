import 'dart:convert';
import 'dart:io';

import 'package:evortak_mobile/features/expenses/domain/finance_engine.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';

// P-EV-39.6: real domain produces the maximum admitted legacy fixture.
void main() {
  FinanceRecord? r;
  var serial = 0;
  void apply(String kind, String actor, Map<String, dynamic> payload) {
    r = FinanceEngine.apply(
      command: FinanceCommand(
        expenseId: 'boundary',
        operationId: 'bound${++serial}',
        kind: kind,
        expectedRevision: r?.revision ?? 0,
        payload: payload,
      ),
      previous: r,
      actor: actor,
      members: {'ali', 'saner', 'mert'},
      names: {'ali': 'Ali', 'saner': 'Saner', 'mert': 'Mert'},
      now: DateTime.utc(2027),
    );
  }

  apply('create', 'ali', {
    'title': 'Sınır finans fixture',
    'category': 'Market',
    'payer': 'ali',
    'participants': ['ali', 'saner', 'mert'],
    'amount': '100',
    'split': 'equal',
    'custom': {},
    'year': 0,
    'month': 0,
    'day': 0,
    'monthly': false,
    'paid': true,
  });
  for (var i = 0; i < 500; i++) {
    apply('report', 'saner', {'paymentId': 'pay$i', 'amount': '0,01'});
  }
  for (var i = 0; i < 499; i++) {
    apply('withdraw', 'saner', {'paymentId': 'pay$i', 'paymentRevision': 0});
  }
  final value = r!.data;
  File('/private/tmp/evortak-finance-v2-boundary.json')
      .writeAsStringSync(jsonEncode(value));
  stdout.writeln(
    'Boundary actual domain: ${value['payments'].length} payments / ${value['history'].length} events; JSON bytes ${utf8.encode(jsonEncode(value)).length}',
  );
}
