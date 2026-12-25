import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/record_repository.dart';

// P-EV-17.3: live feed is authoritative; local repositories retain save semantics.
class RecordViewModel<T> extends ChangeNotifier {
  RecordViewModel(
    this.repository, {
    this.confirmationDelay = const Duration(seconds: 15),
    this.recoveryLimit = const Duration(seconds: 15),
  });
  final Duration confirmationDelay;
  final Duration recoveryLimit;

  final RecordRepository<T> repository;
  List<T> _records = [];
  List<T> get records => List.unmodifiable(_records);
  bool loaded = false;
  bool busy = false;
  String? error;
  String? _feedError;
  bool _disposed = false;
  StreamSubscription<RecordFeed<T>>? _feed;
  // P-EV-20.1: a queued write is not an endlessly active foreground request.
  bool _changing = false;
  bool _awaiting = false;
  Timer? _confirmationTimer;
  bool recovering = false;
  bool _automaticRecovery = false;
  String? syncProblem;
  bool get hasUnconfirmedWrite => _changing || pendingWrites;
  bool get awaitingServer => pendingWrites || (_changing && _awaiting);
  bool get showProgress =>
      (recovering && !_automaticRecovery) || (busy && !awaitingServer);
  bool get canReconnect => repository is RecoverableRecordRepository<T>;
  bool fromCache = false;
  bool pendingWrites = false;
  String? get syncMessage => awaitingServer
      ? 'Değişiklik cihazda bekliyor. Sunucu onayı henüz gelmedi. Bu hesapta kal; uygulama açıkken bağlantı otomatik yeniden denenir.'
      : fromCache
      ? 'Cihazdaki son kopya gösteriliyor. Bağlantı gelince güncellenir.'
      : null;

  void _listen() {
    final source = repository;
    if (_feed != null || source is! LiveRecordRepository<T>) return;
    _feed = source.watch().listen(
      (event) {
        if (_disposed) return;
        // P-EV-49.1 / AC49.1–3: a later valid rollback/server feed heals
        // a read error, without swallowing a distinct rejected-write message.
        if (error == _feedError) error = null;
        _feedError = null;
        _records = List.of(event.records);
        fromCache = event.fromCache;
        pendingWrites = event.pending;
        if (event.pending && _changing) {
          _awaiting = true;
          _confirmationTimer?.cancel();
        }
        if (!event.pending && !event.fromCache) syncProblem = null;
        loaded = true;
        _notify();
      },
      onError: (Object problem) {
        if (_disposed) return;
        loaded = false;
        _feedError = problem is FormatException ? problem.message : 'Ortak listeye erişilemiyor. Evini ve bağlantını kontrol edip yenile.';
        error = _feedError;
        // An invalid local overlay is not a terminated SDK listener. Keep its
        // subscription so rejected concurrent writes can roll back into view.
        // Permission/network listen failures still require a fresh subscription.
        if (problem is! FormatException) {
          _feed?.cancel();
          _feed = null;
        }
        _notify();
      },
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void clearError() {
    if (error == null) return;
    error = null;
    _notify();
  }

  // P-EV-20.1/2: pull-to-refresh used to silently return while a write waited.
  Future<void> load() async {
    if (_disposed) return;
    if (canReconnect && hasUnconfirmedWrite) return retryConnection();
    if (busy) return;
    syncProblem = null;
    busy = true;
    error = null;
    _listen();
    _notify();
    try {
      final next = await repository.load();
      if (_disposed) return;
      if (repository is! LiveRecordRepository<T>) _records = next;
      loaded = true;
    } catch (_) {
      if (repository is! LiveRecordRepository<T>) loaded = false;
      error = 'Kayıtlar okunamadı. Mevcut verilerin korunuyor. Yeniden dene.';
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> retryConnection({bool automatic = false}) async {
    final source = repository;
    if (_disposed || recovering || source is! RecoverableRecordRepository<T>) {
      return;
    }
    recovering = true;
    _automaticRecovery = automatic;
    syncProblem = null;
    _notify();
    try {
      await source.reconnect().timeout(recoveryLimit);
    } on TimeoutException {
      if (!_disposed && hasUnconfirmedWrite) syncProblem = 'Sunucu onayı henüz doğrulanamadı. Gönderi iptal edilmedi. Uygulama açıkken otomatik yeniden denenecek; istersen sen de bağlantıyı deneyebilirsin.';
    } catch (_) {
      if (!_disposed) syncProblem = 'Bağlantı veya gönderinin sonucu doğrulanamadı. Bu hesapta kal; uygulama açıkken bağlantı otomatik yeniden denenecek. Yeni bir işlem gönderme.';
    } finally {
      recovering = false;
      _automaticRecovery = false;
      _notify();
    }
  }

  Future<bool> change(List<T> Function(List<T>) transform) async {
    if (!loaded || busy || pendingWrites || _disposed) return false;
    busy = true;
    _changing = true;
    _awaiting = false;
    syncProblem = null;
    _confirmationTimer = Timer(confirmationDelay, () {
      if (!_disposed && _changing) {
        _awaiting = true;
        _notify();
      }
    });
    error = null;
    _notify();
    try {
      final updated = transform(List.of(_records));
      await repository.save(updated);
      if (_disposed) return false;
      if (repository is! LiveRecordRepository<T>) _records = updated;
      return true;
    } on FormatException catch (exception) {
      error = exception.message;
      return false;
    } catch (_) {
      error = repository is LiveRecordRepository<T>
          ? 'Ortak değişiklik kabul edilmedi. Liste başka bir üyede değişmiş veya erişimin kapanmış olabilir. Listeyi yenileyip kontrol et.'
          : 'Değişiklik kaydedilemedi. Önceki kayıtların korundu. Yeniden dene.';
      return false;
    } finally {
      _confirmationTimer?.cancel();
      _changing = false;
      _awaiting = false;
      busy = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _confirmationTimer?.cancel();
    _feed?.cancel();
    final source = repository;
    if (source is LiveRecordRepository<T>) source.close();
    super.dispose();
  }
}
