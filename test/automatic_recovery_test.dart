import 'dart:async';

import 'package:evortak_mobile/app/network_recovery_coordinator.dart';
import 'package:evortak_mobile/core/application/record_view_model.dart';
import 'package:evortak_mobile/core/data/record_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'offline_recovery_test.dart' show QueuedRecords;

Future<void> until(bool Function() ready) async {
  final deadline = DateTime.now().add(const Duration(seconds: 2));
  while (!ready()) {
    if (DateTime.now().isAfter(deadline)) {
      throw StateError('Automatic retry did not run');
    }
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
}

void main() {
  // P-EV-22.3: injected short retry intervals; physical internet is not toggled.
  test('AC-EV-22.1 online before pending still recovers without another path event', () async {
    final repo = QueuedRecords();
    final model = RecordViewModel(repo);
    await model.load();
    final network = StreamController<bool>(sync: true);
    final coordinator = NetworkRecoveryCoordinator(
      network.stream,
      () => [model],
      retryStep: const Duration(milliseconds: 5),
    );
    network.add(true);
    await Future<void>.delayed(Duration.zero);
    final saving = model.change((_) => [1]);
    await until(() => repo.reconnects >= 1);
    expect(repo.reconnects, 1);
    expect(repo.saves, 1);
    repo.acknowledge();
    await saving;
    coordinator.dispose();
    model.dispose();
    await network.close();
  });

  test('AC-EV-22.2 missed path event follows pending at bounded intervals then stops after ACK', () async {
    final repo = QueuedRecords();
    final model = RecordViewModel(repo);
    await model.load();
    final network = StreamController<bool>(sync: true);
    final coordinator = NetworkRecoveryCoordinator(
      network.stream,
      () => [model],
      retryStep: const Duration(milliseconds: 5),
    );
    network.add(
      false,
    ); // A stale offline hint must not disable fallback forever.
    final saving = model.change((_) => [1]);
    await until(() => repo.reconnects >= 1);
    expect(repo.reconnects, 1);
    await until(() => repo.reconnects >= 2);
    expect(repo.reconnects, 2);
    await until(() => repo.reconnects >= 3);
    expect(repo.reconnects, 3);
    repo.acknowledge();
    await saving;
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(repo.reconnects, 3);
    expect(repo.saves, 1);
    coordinator.dispose();
    model.dispose();
    await network.close();
  });

  test('AC-EV-22.3/4 background pauses, resume nudges once and automatic recovery has no foreground spinner', () async {
    final repo = QueuedRecords()..recovery = Completer<void>();
    final model = RecordViewModel(repo);
    await model.load();
    final network = StreamController<bool>(sync: true);
    final coordinator = NetworkRecoveryCoordinator(
      network.stream,
      () => [model],
      active: false,
      retryStep: const Duration(milliseconds: 5),
    );
    final saving = model.change((_) => [1]);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(repo.reconnects, 0);
    coordinator.setActive(true);
    network.add(true);
    expect(repo.reconnects, 1);
    expect(model.recovering, true);
    expect(model.showProgress, false);
    repo.recovery!.complete();
    await Future<void>.delayed(Duration.zero);
    repo.acknowledge();
    await saving;
    coordinator.dispose();
    model.dispose();
    await network.close();
  });

  test('AC-EV-22.3 scope replacement drops old listeners; dispose cancels queued follow-up', () async {
    final oldRepo = QueuedRecords(), nextRepo = QueuedRecords();
    final old = RecordViewModel(oldRepo), next = RecordViewModel(nextRepo);
    await old.load();
    await next.load();
    final network = StreamController<bool>(sync: true);
    final source = ValueNotifier(0);
    var current = old;
    final coordinator = NetworkRecoveryCoordinator(
      network.stream,
      () => [current],
      sources: [source],
      retryStep: const Duration(milliseconds: 5),
    );
    final oldSave = old.change((_) => [1]);
    current = next;
    source.value++;
    final nextSave = next.change((_) => [2]);
    await until(() => nextRepo.reconnects >= 1);
    expect(oldRepo.reconnects, 0);
    expect(nextRepo.reconnects, 1);
    coordinator.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(nextRepo.reconnects, 1);
    oldRepo.acknowledge();
    nextRepo.acknowledge();
    await Future.wait([oldSave, nextSave]);
    old.dispose();
    next.dispose();
    source.dispose();
    await network.close();
  });

  test(
    'AC-EV-22.2 rejection ends follow-up and never resends a write',
    () async {
      final repo = QueuedRecords();
      final model = RecordViewModel(repo);
      await model.load();
      final network = StreamController<bool>(sync: true);
      final coordinator = NetworkRecoveryCoordinator(
        network.stream,
        () => [model],
        retryStep: const Duration(milliseconds: 5),
      );
      final saving = model.change((_) => [1]);
      await until(() => repo.reconnects >= 1);
      repo.events.add(RecordFeed([0]));
      repo.commit.completeError(StateError('permission-denied'));
      expect(await saving, false);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(repo.reconnects, 1);
      expect(repo.saves, 1);
      expect(model.records, [0]);
      coordinator.dispose();
      model.dispose();
      await network.close();
    },
  );
}
