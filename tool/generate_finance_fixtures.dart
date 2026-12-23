import 'dart:convert';
import 'dart:io';

import 'package:evortak_mobile/features/expenses/domain/finance_engine.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';

void main() {
  final names = {'ali': 'Ali', 'saner': 'Saner', 'mert': 'Mert'};
  final members = names.keys.toSet();
  final steps = <Map<String, dynamic>>[];
  var serial = 0;
  FinanceRecord? current;
  FinanceRecord execute(
    String kind,
    String actor,
    Map<String, dynamic> payload, {
    String id = 'expense',
    FinanceRecord? parent,
  }) {
    final cmd = FinanceCommand(
      expenseId: id,
      operationId: 'operation${++serial}',
      kind: kind,
      expectedRevision: current?.revision ?? 0,
      payload: payload,
    );
    final next = FinanceEngine.apply(
      command: cmd,
      previous: current,
      parent: parent,
      actor: actor,
      members: members,
      names: names,
      now: DateTime.utc(2026, 12, 22),
    );
    steps.add({'kind': kind, 'actor': actor, 'record': next.data});
    current = next;
    return next;
  }

  Map<String, dynamic> details({bool paid = true}) => {
    'title': 'Deneme gideri',
    'category': 'Market',
    'payer': 'ali',
    'participants': names.keys.toList(),
    'amount': '100',
    'split': 'equal',
    'custom': {},
    'year': 2027,
    'month': 1,
    'day': 31,
    'monthly': true,
    'paid': paid,
  };
  final initial = execute('create', 'ali', details());
  final race = <Map<String, dynamic>>[];
  for (final id in ['race1', 'race2']) {
    race.add(
      FinanceEngine.apply(
        command: FinanceCommand(
          expenseId: 'expense',
          operationId: id,
          kind: 'report',
          expectedRevision: 1,
          payload: {'paymentId': id, 'amount': '20'},
        ),
        previous: initial,
        actor: 'saner',
        members: members,
        names: names,
      ).data,
    );
  }
  execute('report', 'saner', {'paymentId': 'pay1', 'amount': '20'});
  execute('approve', 'ali', {'paymentId': 'pay1', 'paymentRevision': 0});
  execute('requestReversal', 'saner', {
    'paymentId': 'pay1',
    'paymentRevision': 1,
  });
  execute('acceptReversal', 'ali', {'paymentId': 'pay1', 'paymentRevision': 2});
  execute('edit', 'ali', details());
  execute('cancel', 'ali', {});
  current = null;
  execute('create', 'ali', details(paid: false), id: 'bill');
  execute('billPaid', 'ali', {}, id: 'bill');
  final parent = current;
  current = null;
  execute(
    'prepare',
    'ali',
    {'parent': 'bill', 'parentRevision': parent!.revision},
    id: 'bill_2027_2',
    parent: parent,
  );
  final settlementStart = steps.length;
  current = null;
  execute('create', 'ali', details(), id: 'settlement');
  execute('report', 'saner', {
    'paymentId': 'fullSaner',
    'amount': '33,33',
  }, id: 'settlement');
  execute('approve', 'ali', {
    'paymentId': 'fullSaner',
    'paymentRevision': 0,
  }, id: 'settlement');
  execute('report', 'mert', {
    'paymentId': 'fullMert',
    'amount': '33,33',
  }, id: 'settlement');
  execute('approve', 'ali', {
    'paymentId': 'fullMert',
    'paymentRevision': 0,
  }, id: 'settlement');
  execute('requestReversal', 'saner', {
    'paymentId': 'fullSaner',
    'paymentRevision': 1,
  }, id: 'settlement');
  execute('rejectReversal', 'ali', {
    'paymentId': 'fullSaner',
    'paymentRevision': 2,
  }, id: 'settlement');
  final settlement = steps.sublist(settlementStart);
  steps.removeRange(settlementStart, steps.length);
  final file = File('/private/tmp/evortak-finance-fixtures.json');
  file.writeAsStringSync(
    jsonEncode({
      'steps': steps,
      'initial': initial.data,
      'race': race,
      'settlement': settlement,
    }),
  );
  stdout.writeln(
    'Financial fixtures generated: ${steps.length} transitions + two competing proposals',
  );
}
