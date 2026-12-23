import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/application/record_view_model.dart';

// P-EV-22.1: path events accelerate recovery; they are not its only trigger.
class NetworkRecoveryCoordinator {
  NetworkRecoveryCoordinator(
    Stream<bool> network,
    this.currentModels, {
    Iterable<Listenable> sources = const [],
    this.active = true,
    this.retryStep = const Duration(seconds: 5),
  }) : _sources = List.of(sources) {
    for (final source in _sources) {
      source.addListener(_syncModels);
    }
    _syncModels();
    _subscription = network.distinct().listen(
      (online) {
        if (online) {
          _round = 0;
          unawaited(_attempt());
        }
      },
      onError: (Object _) {
        /* Pending fallback remains available. */
      },
    );
  }

  final Iterable<RecordViewModel<dynamic>> Function() currentModels;
  final List<Listenable> _sources;
  final Duration retryStep;
  final Set<RecordViewModel<dynamic>> _models = {};
  late final StreamSubscription<bool> _subscription;
  Timer? _timer;
  bool active;
  bool _running = false;
  bool _disposed = false;
  int _round = 0;

  bool get _pending =>
      _models.any((m) => m.hasUnconfirmedWrite && m.canReconnect);

  void _syncModels() {
    if (_disposed) return;
    final next = currentModels().toSet();
    for (final old in _models.difference(next)) {
      old.removeListener(_stateChanged);
    }
    for (final model in next.difference(_models)) {
      model.addListener(_stateChanged);
    }
    _models
      ..clear()
      ..addAll(next);
    _stateChanged();
  }

  void _stateChanged() {
    if (_disposed) return;
    if (!active || !_pending) {
      _timer?.cancel();
      _timer = null;
      _round = 0;
    } else if (!_running && _timer == null) {
      // A bounded 5/10/15-second cadence only while a queue needs attention.
      final multiplier = (_round + 1).clamp(1, 3);
      _timer = Timer(retryStep * multiplier, () {
        _timer = null;
        unawaited(_attempt());
      });
    }
  }

  Future<void> _attempt() async {
    if (_disposed || !active || _running) return;
    _timer?.cancel();
    _timer = null;
    _running = true;
    _syncModels();
    try {
      await Future.wait([
        for (final model in _models)
          if (model.hasUnconfirmedWrite &&
              model.canReconnect &&
              !model.recovering)
            model.retryConnection(automatic: true),
      ]);
    } finally {
      _running = false;
      _round = (_round + 1).clamp(0, 2);
      _stateChanged();
    }
  }

  // P-EV-22.2: returning from Control Center/settings must also nudge the queue.
  void setActive(bool value) {
    if (_disposed || active == value) return;
    active = value;
    _syncModels();
    if (active) {
      _round = 0;
      unawaited(_attempt());
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    for (final source in _sources) {
      source.removeListener(_syncModels);
    }
    for (final model in _models) {
      model.removeListener(_stateChanged);
    }
    _models.clear();
    _subscription.cancel();
  }
}
