// SDK boundary double sends the actual finance transaction writer to demo rules.
// ignore_for_file: subtype_of_sealed_class
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/expenses/data/firestore_finance_repository.dart';
import 'package:evortak_mobile/features/expenses/domain/finance_record.dart';

import 'task_wire_backend_test.dart' as wire;
import 'task_history_repository_test.dart' as doubles;

class FinanceContext extends wire.WireContext {
  @override
  DocumentReference<Map<String, dynamic>> home(String id) =>
      FinanceDocument('households/$id', this);
  String actor = 'ali';
  @override
  String get userId => actor;
  @override
  FirebaseFirestore get database => FinanceDatabase(this);
  @override
  DocumentReference<Map<String, dynamic>> get membership =>
      doubles.TestDocument('users/$actor/membership/current', this);
  @override
  Future<T> run<T>(Future<T> Function() operation) => operation();
  @override
  Household decodeHome(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Household(
      id: doc.id,
      name: d['name'],
      ownerId: d['ownerID'],
      memberIds: (d['memberIDs'] as List).cast<String>(),
    );
  }
}

class FinanceDatabase extends wire.WireDatabase {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      FinanceCollection(path, c);
  @override
  Query<Map<String, dynamic>> collectionGroup(String id) =>
      FinanceCollection(id, c, group: true);
  FinanceDatabase(this.c) : super(c);
  final FinanceContext c;
  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> handler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final tx = WireTransaction(c);
    final result = await handler(tx);
    if (tx.writer.writes.isNotEmpty) await tx.writer.commit();
    return result;
  }
}

// P-EV-39.6: thin SDK read/query boundary; actual writer remains unmodified.
class FinanceDocument extends doubles.TestDocument {
  FinanceDocument(String path, this.c) : super(path, c);
  final FinanceContext c;
  @override
  CollectionReference<Map<String, dynamic>> collection(String p) =>
      FinanceCollection('$path/$p', c);
  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    final r = await wire.bridge({'op': 'get', 'path': path, 'actor': c.actor});
    return WireDoc(
      this,
      r['exists'] == true ? decodeDocument(r['document']) : null,
    );
  }
}

Map<String, dynamic> decodeDocument(dynamic d) => {
  for (final e in (d['fields'] as Map).entries)
    e.key as String: wire.decodeValue(e.value),
};

class FinanceCollection extends doubles.TestCollection {
  FinanceCollection(
    String path,
    this.c, {
    this.group = false,
    this.filters = const [],
  }) : super(path, c);
  final FinanceContext c;
  final bool group;
  final List<Map<String, dynamic>> filters;
  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      FinanceDocument('$path/$id', c);
  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) => FinanceCollection(
    path,
    c,
    group: group,
    filters: [
      ...filters,
      {'field': field, 'value': wire.encodeValue(isEqualTo)},
    ],
  );
  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    final r = await wire.bridge({
      'op': 'query',
      'path': path,
      'actor': c.actor,
      'group': group,
      'filters': filters,
    });
    return FinanceSnapshot([
      for (final doc in r['documents'] ?? [])
        FinanceQueryDocument(
          FinanceDocument((doc['name'] as String).split('/documents/').last, c),
          decodeDocument(doc),
        ),
    ]);
  }
}

class FinanceSnapshot implements QuerySnapshot<Map<String, dynamic>> {
  FinanceSnapshot(this.docs);
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
  @override
  SnapshotMetadata get metadata => doubles.TestMetadata();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FinanceQueryDocument
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  FinanceQueryDocument(this.reference, this.value);
  @override
  final DocumentReference<Map<String, dynamic>> reference;
  final Map<String, dynamic> value;
  @override
  String get id => reference.path.split('/').last;
  @override
  Map<String, dynamic> data() => value;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class WireDoc<T> implements DocumentSnapshot<T> {
  WireDoc(this.reference, this.values);
  @override
  final DocumentReference<T> reference;
  final T? values;
  @override
  T? data() => values;
  @override
  bool get exists => values != null;
  @override
  String get id => reference.path.split('/').last;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class WireTransaction implements Transaction {
  WireTransaction(this.c) : writer = wire.WireBatch(c);
  final FinanceContext c;
  final wire.WireBatch writer;
  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> doc,
  ) async {
    final r = await wire.bridge({
      'op': 'get',
      'path': doc.path,
      'actor': c.actor,
    });
    final data = r['exists'] == true
        ? <String, dynamic>{
            for (final e in (r['document']['fields'] as Map).entries)
              e.key as String: wire.decodeValue(e.value),
          }
        : null;
    return WireDoc<T>(doc, data as T?);
  }

  @override
  Transaction set<T>(DocumentReference<T> doc, T data, [SetOptions? options]) {
    writer.set(doc, data, options);
    return this;
  }

  @override
  Transaction update(DocumentReference doc, Map<Object, Object?> data) {
    writer.write(doc, data, update: true);
    return this;
  }

  @override
  Transaction delete(DocumentReference doc) {
    writer.delete(doc);
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('AC-EV-36.2/3/5 real 12-person finance transaction emits only counterparty events for all payment outcomes', () async {
    await wire.bridge({'op': 'seed'});
    await wire.bridge({'op': 'expand'});
    final c = FinanceContext();
    final names = {
      for (final id in [
        'ali',
        'saner',
        'mert',
        ...List.generate(9, (i) => 'extra$i'),
      ])
        id: id,
    };
    final repo = FirestoreFinanceRepository(c, 'wire-home', () => names);
    FinanceRecord? previous;
    int op = 0;
    FinanceCommand? last;
    Future<void> execute(
      String kind,
      String actor,
      Map<String, dynamic> payload,
    ) async {
      c.actor = actor;
      if (['acceptReversal', 'rejectReversal'].contains(kind)) {
        payload = {
          ...payload,
          'correctionID': previous!.history.lastWhere(
            (e) =>
                e['kind'] == 'requestReversal' &&
                e['paymentId'] == payload['paymentId'],
          )['op'],
        };
      }
      last = FinanceCommand(
        expenseId: 'expense',
        operationId: 'op${++op}',
        kind: kind,
        expectedRevision: previous?.revision ?? 0,
        payload: payload,
      );
      previous = await repo.execute(last!);
    }

    await execute('create', 'ali', {
      'title': '12 kişilik gider',
      'category': 'Market',
      'payer': 'ali',
      'participants': names.keys.toList(),
      'amount': '120',
      'split': 'equal',
      'custom': {},
      'year': 0,
      'month': 0,
      'day': 0,
      'monthly': false,
      'paid': true,
    });
    await execute('report', 'saner', {'paymentId': 'pay1', 'amount': '5'});
    await execute('approve', 'ali', {
      'paymentId': 'pay1',
      'paymentRevision': previous!.payments.first.revision,
    });
    await execute('requestReversal', 'saner', {
      'paymentId': 'pay1',
      'paymentRevision': previous!.payments.first.revision,
    });
    await execute('rejectReversal', 'ali', {
      'paymentId': 'pay1',
      'paymentRevision': previous!.payments.first.revision,
    });
    await execute('requestReversal', 'saner', {
      'paymentId': 'pay1',
      'paymentRevision': previous!.payments.first.revision,
    });
    await execute('acceptReversal', 'ali', {
      'paymentId': 'pay1',
      'paymentRevision': previous!.payments.first.revision,
    });
    await execute('report', 'saner', {'paymentId': 'pay2', 'amount': '5'});
    await execute('withdraw', 'saner', {
      'paymentId': 'pay2',
      'paymentRevision': previous!.payments
          .firstWhere((p) => p.id == 'pay2')
          .revision,
    });
    await execute('report', 'saner', {'paymentId': 'pay3', 'amount': '5'});
    await execute('reject', 'ali', {
      'paymentId': 'pay3',
      'paymentRevision': previous!.payments
          .firstWhere((p) => p.id == 'pay3')
          .revision,
    });
    final again = await repo.execute(last!);
    expect(again.revision, previous!.revision);
    final ali = await wire.bridge({'op': 'inbox', 'actor': 'ali'}),
        saner = await wire.bridge({'op': 'inbox', 'actor': 'saner'}),
        mert = await wire.bridge({'op': 'inbox', 'actor': 'mert'});
    expect(
      (ali['documents'] as List).length + (saner['documents'] as List).length,
      10,
    );
    expect(mert['documents'] ?? [], isEmpty);
    for (final d in [...ali['documents'], ...saner['documents']]) {
      final fields = d['fields'];
      expect(
        wire.decodeValue(fields['actorUID']),
        isNot(wire.decodeValue(fields['recipientUID'])),
      );
    }
    repo.close();
  }, skip: !const bool.fromEnvironment('TASK_WIRE_BACKEND'));
}
