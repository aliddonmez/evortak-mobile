import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../household/domain/household.dart';
import '../domain/expense_split.dart';
import '../domain/finance_record.dart';
import '../domain/finance_repository.dart';
import '../domain/finance_lifecycle.dart';

// P-EV-31.3/4: online intents retain their ID through ambiguous results; no offline queue.
class FinanceViewModel extends ChangeNotifier {
  FinanceViewModel(this.repository, this.userId);
  final FinanceRepository repository;
  final String userId;
  StreamSubscription<List<FinanceRecord>>? _subscription;
  bool active = true, loaded = false, busy = false, loading = false;
  FinanceLifecycleFeed lifecycle = const FinanceLifecycleFeed();
  bool lifecycleLoading = false;
  String? lifecycleError, migrationMessage, migrationExpenseID;
  StreamSubscription<String?>? _migration;
  String partyFilter = 'all', statusFilter = 'all';
  FinanceLifecycleRepository? get lifecycleRepository =>
      repository is FinanceLifecycleRepository
      ? repository as FinanceLifecycleRepository
      : null;
  Future<void> refreshLifecycle({String? party, String? status}) async {
    final port = lifecycleRepository;
    if (port == null || !active) return;
    if (party != null) partyFilter = party;
    if (status != null) statusFilter = status;
    if (lifecycleLoading) return;
    lifecycleLoading = true;
    lifecycleError = null;
    _notify();
    final selectedParty = partyFilter, selectedStatus = statusFilter;
    try {
      final feed = await port.loadLifecycle(
        party: selectedParty,
        status: selectedStatus,
      );
      if (active &&
          selectedParty == partyFilter &&
          selectedStatus == statusFilter) {
        lifecycle = feed;
      }
    } catch (e) {
      if (active) lifecycleError = _message(e);
    } finally {
      if (active) {
        lifecycleLoading = false;
        _notify();
      }
    }
  }

  Future<BillTemplate?> templateFor(FinanceRecord record) async {
    try {
      final t = await lifecycleRepository?.ensureTemplate(record);
      if (active) {
        await refreshLifecycle();
        return t;
      }
    } catch (e) {
      if (active) {
        error = _message(e);
        _notify();
      }
    }
    return null;
  }

  Future<bool> saveTemplate(
    BillTemplate template,
    Map<String, dynamic> changes,
  ) async {
    if (busy || !active || lifecycleRepository == null) return false;
    busy = true;
    error = null;
    _notify();
    try {
      await lifecycleRepository!.updateTemplate(
        template,
        changes,
        const Uuid().v4(),
      );
      if (!active) return false;
      await refreshLifecycle();
      return true;
    } catch (e) {
      if (active) error = _message(e);
      return false;
    } finally {
      if (active) {
        busy = false;
        _notify();
      }
    }
  }

  Future<void> migrate(FinanceRecord record, {bool abort = false}) async {
    if (!active || lifecycleRepository == null || (busy && !abort)) return;
    if (!abort) {
      migrationExpenseID = record.id;
      busy = true;
      error = null;
      _notify();
    }
    try {
      await lifecycleRepository!.migrateExpense(record.id, abort: abort);
      if (active) {
        await refresh();
        await refreshLifecycle();
      }
    } catch (e) {
      if (active) error = _message(e);
    } finally {
      if (active && !abort) {
        busy = false;
        _notify();
      }
    }
  }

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
    _migration ??= lifecycleRepository?.migrationProgress.listen((value) {
      if (active) {
        migrationMessage = value;
        _notify();
      }
    });
    refreshLifecycle();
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
    if (['acceptReversal', 'rejectReversal'].contains(kind) &&
        lifecycleRepository != null &&
        record != null) {
      final requests = record.history
          .where(
            (e) =>
                e['kind'] == 'requestReversal' &&
                e['paymentId'] == payload['paymentId'],
          )
          .toList();
      if (requests.isNotEmpty) {
        payload = {...payload, 'correctionID': requests.last['op']};
      }
    }
    final command = FinanceCommand(
      expenseId: id,
      operationId: op,
      kind: kind,
      expectedRevision: record?.revision ?? 0,
      payload: payload,
    );
    busy = true;
    migrationExpenseID = id;
    error = null;
    _notify();
    try {
      final next = await repository.execute(command);
      if (!active) return null;
      _ingest([next]);
      _intents.remove(key);
      unawaited(refreshLifecycle());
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

  Future<FinanceRecord?> prepareTemplate(BillTemplate template) async {
    if (!active || !template.active) {
      error = 'Bu şablon durdurulmuş. Önce şablondan devam ettir.';
      _notify();
      return null;
    }
    final source = find(template.data['sourceID']);
    if (source == null) {
      error = 'Kaynak fatura yüklenemedi. Yenile.';
      _notify();
      return null;
    }
    return execute(
      'prepare',
      expenseId: template.nextID,
      payload: {
        'parent': source.id,
        'parentRevision': source.revision,
        'series': template.id,
        'templateRevision': template.revision,
      },
    );
  }

  Future<FinanceRecord?> nextPeriod(FinanceRecord record) async {
    final d = record.data;
    final date = DateTime.utc(d['year'], d['month'] + 1, 1);
    final target = '${d['series']}_${date.year}_${date.month}';
    if (lifecycleRepository != null) {
      final template = await templateFor(record);
      if (template == null || !active) return null;
      if (date.year * 12 + date.month <= template.year * 12 + template.month) {
        final existing = find(target);
        if (existing != null) return existing;
        error = 'Bu dönem henüz yüklenmedi. Masrafları yenile.';
        _notify();
        return null;
      }
      return prepareTemplate(template);
    }
    return execute(
      'prepare',
      expenseId: target,
      payload: {'parent': record.id, 'parentRevision': record.revision},
    );
  }

  @override
  void dispose() {
    active = false;
    _subscription?.cancel();
    _migration?.cancel();
    repository.close();
    super.dispose();
  }
}
