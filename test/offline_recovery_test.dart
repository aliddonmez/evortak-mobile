import 'dart:async';

import 'package:evortak_mobile/app/network_recovery_coordinator.dart';
import 'package:evortak_mobile/core/application/record_view_model.dart';
import 'package:evortak_mobile/core/data/record_repository.dart';
import 'package:evortak_mobile/core/presentation/record_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class QueuedRecords implements RecoverableRecordRepository<int> {
  final events = StreamController<RecordFeed<int>>.broadcast(sync: true);
  final commit = Completer<void>();
  Completer<void>? recovery;
  bool emitPending = true;
  int saves = 0;
  int reconnects = 0;
  List<int> items = [0];
  @override
  Stream<RecordFeed<int>> watch() => events.stream;
  @override
  Future<List<int>> load() async {
    events.add(RecordFeed(items));
    return items;
  }

  @override
  Future<void> save(List<int> records) async {
    saves++;
    items = records;
    if (emitPending) {
      events.add(RecordFeed(items, fromCache: true, pending: true));
    }
    await commit.future;
  }

  void acknowledge() {
    events.add(RecordFeed(items));
    commit.complete();
  }

  @override
  Future<void> reconnect() async {
    reconnects++;
    await recovery?.future;
  }

  @override
  void close() {
    events.close();
  }
}

Future<void> flush() => Future<void>.delayed(Duration.zero);

void main() {
  // P-EV-20.4: this is a controlled queue, not a live two-account result.
  test('AC-EV-20.1/2 refresh recovers pending save without duplicate transformation', () async {
    final repo = QueuedRecords();
    final model = RecordViewModel(repo);
    await model.load();
    final saving = model.change((_) => [1]);
    expect(model.awaitingServer, true);
    expect(model.showProgress, false);
    await model.load();
    expect(repo.reconnects, 1);
    expect(repo.saves, 1);
    expect(await model.change((_) => [2]), false);
    expect(model.records, [1]);
    repo.acknowledge();
    expect(await saving, true);
    expect(model.awaitingServer, false);
    model.dispose();
  });

  test('AC-EV-20.3 timeout ends progress, preserves pending data and accepts late acknowledgement', () async {
    final repo = QueuedRecords()..recovery = Completer<void>();
    final model = RecordViewModel(
      repo,
      recoveryLimit: const Duration(milliseconds: 5),
    );
    await model.load();
    final saving = model.change((_) => [1]);
    await model.retryConnection();
    expect(model.recovering, false);
    expect(model.showProgress, false);
    expect(model.syncProblem, contains('iptal edilmedi'));
    expect(model.pendingWrites, true);
    expect(model.busy, true);
    expect(model.records, [1]);
    repo.acknowledge();
    expect(await saving, true);
    expect(model.syncProblem, null);
    expect(repo.saves, 1);
    repo.recovery!.complete();
    await flush();
    model.dispose();
  });

  test('AC-EV-20.1 delayed metadata still stops foreground spinner without unlocking writes', () async {
    final repo = QueuedRecords()..emitPending = false;
    final model = RecordViewModel(
      repo,
      confirmationDelay: const Duration(milliseconds: 5),
    );
    await model.load();
    final saving = model.change((_) => [1]);
    expect(model.showProgress, true);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(model.showProgress, false);
    expect(model.awaitingServer, true);
    expect(await model.change((_) => [2]), false);
    repo.acknowledge();
    expect(await saving, true);
    model.dispose();
  });

  test('AC-EV-20.2 duplicate retry has only one recovery in flight', () async {
    final repo = QueuedRecords()..recovery = Completer<void>();
    final model = RecordViewModel(repo);
    await model.load();
    final saving = model.change((_) => [1]);
    final first = model.retryConnection();
    await model.retryConnection();
    expect(repo.reconnects, 1);
    repo.recovery!.complete();
    await first;
    repo.acknowledge();
    await saving;
    model.dispose();
  });

  test('AC-EV-20.4 reconnect uses current identity models, ignores duplicate online hints and disposal', () async {
    final oldRepo = QueuedRecords();
    final newRepo = QueuedRecords();
    final oldModel = RecordViewModel(oldRepo);
    final newModel = RecordViewModel(newRepo);
    await oldModel.load();
    await newModel.load();
    final oldSave = oldModel.change((_) => [1]);
    final newSave = newModel.change((_) => [2]);
    final network = StreamController<bool>(sync: true);
    var current = oldModel;
    final coordinator = NetworkRecoveryCoordinator(
      network.stream,
      () => [current],
    );
    network.add(false);
    current = newModel;
    network.add(true);
    network.add(true);
    await flush();
    expect(oldRepo.reconnects, 0);
    expect(newRepo.reconnects, 1);
    coordinator.dispose();
    network.add(false);
    network.add(true);
    await flush();
    expect(newRepo.reconnects, 1);
    oldRepo.acknowledge();
    newRepo.acknowledge();
    await Future.wait([oldSave, newSave]);
    oldModel.dispose();
    newModel.dispose();
    await network.close();
  });

  test('AC-EV-20.4 late completion after dispose does not notify a replaced screen', () async {
    final repo = QueuedRecords()..recovery = Completer<void>();
    final model = RecordViewModel(repo);
    await model.load();
    final saving = model.change((_) => [1]);
    final retry = model.retryConnection();
    var notifications = 0;
    model.addListener(() => notifications++);
    model.dispose();
    repo.recovery!.complete();
    repo.commit.complete();
    await retry;
    expect(await saving, false);
    expect(notifications, 0);
  });

  test(
    'AC-EV-20.3 rejection rolls back feed and is never shown as success',
    () async {
      final repo = QueuedRecords();
      final model = RecordViewModel(repo);
      await model.load();
      final saving = model.change((_) => [1]);
      repo.events.add(RecordFeed([0]));
      repo.commit.completeError(StateError('permission-denied'));
      expect(await saving, false);
      expect(model.records, [0]);
      expect(model.pendingWrites, false);
      expect(model.error, contains('kabul edilmedi'));
      expect(model.busy, false);
      model.dispose();
    },
  );

  test('AC-EV-20.3 acknowledged queue is not relabelled pending by late recovery timeout', () async {
    final repo = QueuedRecords()..recovery = Completer<void>();
    final model = RecordViewModel(
      repo,
      recoveryLimit: const Duration(milliseconds: 5),
    );
    await model.load();
    final saving = model.change((_) => [1]);
    final retry = model.retryConnection();
    repo.acknowledge();
    expect(await saving, true);
    await retry;
    expect(model.syncProblem, null);
    expect(model.hasUnconfirmedWrite, false);
    repo.recovery!.complete();
    await flush();
    model.dispose();
  });

  testWidgets(
    'AC-EV-20.5 pending screen offers working retry and refresh without endless progress',
    (tester) async {
      final repo = QueuedRecords();
      final model = RecordViewModel(repo);
      await model.load();
      final saving = model.change((_) => [1]);
      await tester.pumpWidget(
        MaterialApp(
          home: RecordPage(model: model, content: () => [const Text('Görev')]),
        ),
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.textContaining('Sunucu onayı henüz gelmedi'), findsOneWidget);
      await tester.tap(find.text('Bağlantıyı yeniden dene'));
      await tester.pump();
      expect(repo.reconnects, 1);
      await tester.drag(find.text('Görev'), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(repo.reconnects, 2);
      expect(repo.saves, 1);
      repo.acknowledge();
      await saving;
      await tester.pumpWidget(const SizedBox.shrink());
      model.dispose();
    },
  );
}
