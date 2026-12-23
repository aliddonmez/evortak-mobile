import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../household/domain/household.dart';
import '../domain/expense_split.dart';
import '../domain/finance_record.dart';
import '../domain/finance_repository.dart';

// P-EV-31.3/4: online intents retain their ID through ambiguous results; no offline queue.
class FinanceViewModel extends ChangeNotifier {
  FinanceViewModel(this.repository, this.userId);
  final FinanceRepository repository;
  final String userId;
  StreamSubscription<List<FinanceRecord>>? _subscription;
  bool active = true, loaded = false, busy = false, loading = false;
  String? error;
  List<FinanceRecord> records = [];
  final Map<String, String> _intents = {};
  void _notify() {
    if (active) notifyListeners();
  }

  String _message(Object e) => e is ExpenseFailure
      ? e.message
      : e is HouseholdFailure
      ? e.message
      : 'Finans işlemi doğrulanamadı. İnternetini kontrol edip listeyi yenile; ödeme işlemleri çevrimdışı yapılmaz.';
  void _ingest(List<FinanceRecord> incoming) {
    final merged = {for (final r in records) r.id: r};
    for (final r in incoming) {
      if ((merged[r.id]?.revision ?? 0) <= r.revision) merged[r.id] = r;
    }
    records = List.unmodifiable(merged.values);
    loaded = true;
    error = null;
  }

  void start() {
    _subscription ??= repository.watch().listen(
      (value) {
        if (!active) return;
        _ingest(value);
        _notify();
      },
      onError: (Object e) {
        if (!active) return;
        error = _message(e);
        _notify();
      },
    );
    refresh();
  }

  Future<void> refresh() async {
    if (!active || loading) return;
    loading = true;
    _notify();
    try {
      final value = await repository.load();
      if (active) {
        _ingest(value);
      }
    } catch (e) {
      if (active) error = _message(e);
    } finally {
      if (active) {
        loading = false;
        _notify();
      }
    }
  }

  FinanceRecord? find(String id) =>
      records.where((r) => r.id == id).firstOrNull;
  Future<FinanceRecord?> execute(
    String kind, {
    FinanceRecord? record,
    String? expenseId,
    Map<String, dynamic> payload = const {},
  }) async {
    if (!active || busy) return null;
    final id = expenseId ?? record?.id ?? const Uuid().v4();
    final key = jsonEncode([id, kind, payload]);
    final op = _intents.putIfAbsent(key, () => const Uuid().v4());
    final command = FinanceCommand(
      expenseId: id,
      operationId: op,
      kind: kind,
      expectedRevision: record?.revision ?? 0,
      payload: payload,
    );
    busy = true;
    error = null;
    _notify();
    try {
      final next = await repository.execute(command);
      if (!active) return null;
      _ingest([next]);
      _intents.remove(key);
      return next;
    } catch (e) {
      if (active) error = _message(e);
      return null;
    } finally {
      if (active) {
        busy = false;
        _notify();
      }
    }
  }

  Future<FinanceRecord?> nextPeriod(FinanceRecord record) {
    final d = record.data;
    final date = DateTime.utc(d['year'], d['month'] + 1, 1);
    return execute(
      'prepare',
      expenseId: '${d['series']}_${date.year}_${date.month}',
      payload: {'parent': record.id, 'parentRevision': record.revision},
    );
  }

  @override
  void dispose() {
    active = false;
    _subscription?.cancel();
    repository.close();
    super.dispose();
  }
}
