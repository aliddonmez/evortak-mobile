import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/household.dart';
import '../domain/household_repository.dart';

// P-EV-15.3: stale reads and disposed account scopes cannot restore old data.
class HouseholdViewModel extends ChangeNotifier {
  HouseholdViewModel({
    required this.userId,
    required this.repository,
    required this.verified,
  });
  final String userId;
  final HouseholdRepository repository;
  final bool Function() verified;
  StreamSubscription<Household?>? _watch;
  bool _started = false;
  bool _disposed = false;
  int _readEpoch = 0;
  Household? household;
  List<HouseholdMember> members = const [];
  bool loaded = false;
  bool busy = false;
  bool membersLoading = false;
  String? error;
  // P-EV-33.1: live snapshots may clear screen errors, not an action's result.
  String? lastOperationError;
  bool get isOwner => household?.ownerId == userId;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  String _message(Object value) => value is HouseholdFailure
      ? value.message
      : 'Ev işlemi tamamlanamadı. Bağlantını kontrol edip yeniden dene.';

  Future<void> start() async {
    if (_disposed) return;
    if (!_started && verified()) {
      _started = true;
      _watch = repository.watch().listen(
        (value) => unawaited(_receive(value)),
        onError: _lost,
      );
    }
    await load();
  }

  void _lost(Object problem) {
    if (_disposed) return;
    _started = false;
    _watch?.cancel();
    _watch = null;
    _readEpoch++;
    // P-EV-16.1: transient network errors do not erase a known membership.
    if (problem is! HouseholdFailure || !problem.retryable) {
      household = null;
      members = const [];
      loaded = false;
    }
    membersLoading = false;
    error = _message(problem);
    _notify();
  }

  Future<void> _receive(Household? value) async {
    if (_disposed) return;
    final ticket = ++_readEpoch;
    final sameHome = value != null && household?.id == value.id;
    household = value;
    if (!sameHome) members = const [];
    if (value != null) {
      members = List.unmodifiable(
        members.where((m) => value.memberIds.contains(m.id)),
      );
    }
    loaded = true;
    error = null;
    membersLoading = value != null;
    _notify();
    if (value == null) return;
    try {
      final next = await repository.members(value);
      if (_disposed || ticket != _readEpoch) return;
      members = List.unmodifiable(next);
      membersLoading = false;
      _notify();
    } catch (problem) {
      if (!_disposed && ticket == _readEpoch) _lost(problem);
    }
  }

  Future<bool> _perform(Future<void> Function() operation) async {
    if (_disposed || busy) return false;
    lastOperationError = null;
    if (!verified()) {
      _lost(const HouseholdFailure('Ev işlemleri için e-postanı doğrula.'));
      lastOperationError = error;
      return false;
    }
    busy = true;
    error = null;
    _notify();
    try {
      await operation();
      return !_disposed;
    } catch (problem) {
      if (!_disposed) {
        lastOperationError = _message(problem);
        error = lastOperationError;
        _notify();
      }
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<bool> load() => _perform(() async {
    final ticket = ++_readEpoch;
    if (household == null) loaded = false;
    _notify();
    try {
      final value = await repository.load();
      if (!_disposed && ticket == _readEpoch) await _receive(value);
    } catch (problem) {
      if (!_disposed && ticket == _readEpoch) _lost(problem);
      rethrow;
    }
  });

  Future<bool> create(String name) => _perform(() async {
    final clean = HouseholdRules.name(name);
    final ticket = _readEpoch;
    final value = await repository.create(clean);
    if (!_disposed && ticket == _readEpoch) await _receive(value);
  });

  Future<bool> saveName(String name) => _perform(() async {
    final current = household;
    if (current == null) throw const HouseholdFailure('Önce evini yenile.');
    final clean = HouseholdRules.memberName(name);
    await repository.saveName(current.id, clean);
    if (!_disposed && household?.id == current.id) await _receive(current);
  });

  // P-EV-16.2: UI visibility is not the authority; port/rules also enforce owner.
  Future<bool> removeMember(String memberId) => _perform(() async {
    final current = household;
    if (current == null ||
        !isOwner ||
        memberId == userId ||
        !current.memberIds.contains(memberId)) {
      throw const HouseholdFailure('Bu üyeyi çıkaramazsın.');
    }
    await repository.removeMember(current.id, memberId);
    if (!_disposed && household?.id == current.id) {
      await _receive(await repository.load());
    }
  });

  // P-EV-16.5: leaving never removes the user's personal tasks or Auth account.
  Future<bool> leaveHome() => _perform(() async {
    final current = household;
    if (current == null || isOwner) {
      throw const HouseholdFailure(
        'Yönetici evi sahipsiz bırakarak ayrılamaz.',
      );
    }
    await repository.leaveHome(current.id);
    if (!_disposed && household?.id == current.id) await _receive(null);
  });

  Future<bool> deleteHome() => _perform(() async {
    final current = household;
    if (current == null || !isOwner) {
      throw const HouseholdFailure('Evi yalnız yönetici silebilir.');
    }
    await repository.deleteHome(current.id);
    if (!_disposed && household?.id == current.id) await _receive(null);
  });

  @override
  void dispose() {
    _disposed = true;
    _readEpoch++;
    _watch?.cancel();
    super.dispose();
  }
}
