import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/notification_models.dart';
import '../domain/notification_repository.dart';

// P-EV-36.3: recipient account owns lifecycle; home grants only a current link.
class NotificationViewModel extends ChangeNotifier {
  NotificationViewModel(this.repository, this.uid);
  final NotificationRepository repository;
  final String uid;
  String? homeId;
  bool _closed = false,
      ready = false,
      preferencesReady = false,
      busy = false,
      loadingMore = false,
      fromCache = false,
      pending = false,
      hasMore = false,
      showHidden = false;
  String? error, preferencesError;
  NotificationPreferences preferences = const NotificationPreferences();
  final Map<String, InboxNotification> _items = {};
  StreamSubscription<InboxPage>? _inbox;
  StreamSubscription<NotificationPreferences>? _prefs;
  String? _cursor;
  int _epoch = 0;
  bool get active => !_closed;
  List<InboxNotification> get visible =>
      (!preferencesReady || !ready || _closed)
      ? []
      : (_items.values
            .where(
              (n) =>
                  preferences.allows(n) && ((n.hiddenAt != null) == showHidden),
            )
            .toList()
          ..sort(
            (a, b) => (b.createdAt ?? DateTime(2100)).compareTo(
              a.createdAt ?? DateTime(2100),
            ),
          ));
  int get unread => _closed || !preferencesReady
      ? 0
      : _items.values
            .where(
              (n) =>
                  preferences.allows(n) &&
                  n.readAt == null &&
                  n.hiddenAt == null,
            )
            .length;
  bool canOpen(InboxNotification n) =>
      active && homeId == n.homeId && !fromCache && !pending && !n.pending;
  void setHome(String? home) {
    if (homeId == home) return;
    homeId = home;
    _epoch++;
    if (active) notifyListeners();
  }

  void start() {
    if (!active) return;
    _prefs ??= repository.watchPreferences().listen(
      (p) {
        if (!active) return;
        preferences = p;
        preferencesReady = true;
        preferencesError = null;
        notifyListeners();
      },
      onError: (Object e) {
        if (!active) return;
        preferencesReady = false;
        preferencesError = 'Hesap tercihleri okunamadı. Yeniden dene.';
        notifyListeners();
      },
    );
    _inbox ??= repository.watchInbox().listen(
      (page) {
        if (!active) return;
        _accept(page);
        ready = true;
        error = null;
        notifyListeners();
      },
      onError: (Object e) {
        if (!active) return;
        ready = false;
        error = 'Bildirimler okunamadı. Yenileyip tekrar dene.';
        notifyListeners();
      },
    );
  }

  void _accept(InboxPage p) {
    for (final n in p.items) {
      _items[n.id] = n;
    }
    fromCache = p.fromCache;
    pending = p.pending;
    if (_cursor == null && p.items.isNotEmpty) {
      _cursor = p.items.last.id;
      hasMore = p.hasMore;
    }
  }

  Future<void> refresh() async {
    if (!active || busy) return;
    busy = true;
    error = null;
    final epoch = _epoch;
    notifyListeners();
    await _prefs?.cancel();
    _prefs = null;
    await _inbox?.cancel();
    _inbox = null;
    if (!active) {
      return;
    }
    _items.clear();
    _cursor = null;
    ready = false;
    hasMore = false;
    start();
    try {
      final p = await repository.loadPage();
      if (active && epoch == _epoch) {
        _accept(p);
        ready = true;
      }
    } catch (_) {
      if (active && epoch == _epoch) {
        error = 'Sunucudan yenilenemedi. Bağlantını kontrol et.';
      }
    } finally {
      if (active) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> more() async {
    if (!active || loadingMore || !hasMore || _cursor == null) return;
    loadingMore = true;
    final epoch = _epoch;
    notifyListeners();
    try {
      final p = await repository.loadPage(afterId: _cursor);
      if (active && epoch == _epoch) {
        _accept(p);
        if (p.items.isNotEmpty) _cursor = p.items.last.id;
        hasMore = p.hasMore;
      }
    } catch (_) {
      if (active && epoch == _epoch) {
        error = 'Eski bildirimler yüklenemedi. Yeniden dene.';
      }
    } finally {
      if (active) {
        loadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<bool> _act(
    Future<void> Function() operation,
    void Function() accepted,
  ) async {
    if (!active || busy) return false;
    busy = true;
    error = null;
    final epoch = _epoch;
    notifyListeners();
    try {
      await operation();
      if (!active || epoch != _epoch) return false;
      accepted();
      return true;
    } catch (_) {
      if (active && epoch == _epoch) {
        error = 'İşlem doğrulanamadı. Bağlantını kontrol edip yenile.';
      }
      return false;
    } finally {
      if (active) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<bool> preference(String key, bool enabled) => _act(
    () => repository.savePreferences(preferences.change(key, enabled)),
    () {},
  );
  Future<bool> read(InboxNotification n) => _act(
    () => repository.markRead(n.id),
    () {
      final current = _items[n.id] ?? n;
      _items[n.id] = current.metadata(readAt: current.readAt ?? DateTime.now());
    },
  );
  Future<bool> hide(InboxNotification n, bool hidden) =>
      _act(() => repository.setHidden(n.id, hidden), () {
        _items[n.id] = (_items[n.id] ?? n).metadata(
          hiddenAt: hidden ? DateTime.now() : null,
          restore: !hidden,
        );
      });
  Future<bool> open(InboxNotification n) async {
    if (!canOpen(n)) {
      error = 'Bu evin güncel bilgilerine erişimin yok. İnternete bağlanıp evini yenile.';
      notifyListeners();
      return false;
    }
    return _act(() => repository.verifyHome(n.homeId), () {});
  }

  void filterHidden(bool value) {
    showHidden = value;
    if (active) notifyListeners();
  }

  @override
  void dispose() {
    if (_closed) return;
    _closed = true;
    _epoch++;
    _items.clear();
    _prefs?.cancel();
    _inbox?.cancel();
    repository.close();
    super.dispose();
  }
}
