import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../household/application/household_view_model.dart';
import '../../household/domain/household.dart';
import '../domain/admin_transfer.dart';
import '../domain/admin_transfer_repository.dart';

// P-EV-38.4: server role is authoritative; no optimistic owner/member mutation.
class AdminTransferViewModel extends ChangeNotifier {
  AdminTransferViewModel(
    this.repository,
    this.home,
    this.homeId, {
    String Function()? makeId,
    this.focusId,
  }) : makeId = makeId ?? const Uuid().v4 {
    home.addListener(_homeChanged);
  }
  final AdminTransferRepository repository;
  final HouseholdViewModel home;
  final String homeId;
  final String? focusId;
  AdminTransfer? _focused;
  AdminTransfer? get focused => current ? _focused : null;
  final String Function() makeId;
  StreamSubscription<AdminTransferFeed>? _subscription;
  bool _disposed = false,
      loaded = false,
      busy = false,
      fromCache = false,
      pendingWrites = false;
  String? error, message, membershipKey;
  int _epoch = 0, _live = 0;
  List<AdminTransfer> _items = [];
  bool get current =>
      !_disposed &&
      home.verified() &&
      home.household?.id == homeId &&
      home.household!.memberIds.contains(home.userId);
  List<AdminTransfer> get items => current ? List.unmodifiable(_items) : [];
  AdminTransfer? get pending => items.where((r) => r.pending).firstOrNull;
  List<String> get targets => current
      ? home.household!.memberIds.where((id) => id != home.userId).toList()
      : [];
  String name(String id) =>
      home.members.where((m) => m.id == id).firstOrNull?.displayName ??
      (home.household?.memberIds.contains(id) == true
          ? 'Ev üyesi'
          : 'Ayrılmış üye');
  bool get canOffer =>
      current &&
      loaded &&
      !busy &&
      !pendingWrites &&
      !fromCache &&
      home.isOwner &&
      pending == null &&
      targets.isNotEmpty;
  bool canDecide(AdminTransfer r) =>
      current &&
      loaded &&
      !busy &&
      !pendingWrites &&
      !fromCache &&
      r.pending &&
      r.to == home.userId &&
      r.from == home.household!.ownerId &&
      membershipKey != null &&
      r.membershipKey == membershipKey;
  bool canCancel(AdminTransfer r) =>
      current &&
      loaded &&
      !busy &&
      !pendingWrites &&
      !fromCache &&
      r.pending &&
      home.isOwner &&
      r.from == home.userId;
  bool staleTarget(AdminTransfer r) =>
      current &&
      (!home.household!.memberIds.contains(r.to) ||
          (r.to == home.userId &&
              membershipKey != null &&
              r.membershipKey != membershipKey));
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _homeChanged() {
    if (!current) {
      _epoch++;
      _items = [];
      loaded = false;
      membershipKey = null;
      _subscription?.cancel();
      _subscription = null;
    }
    _notify();
  }

  void _accept(AdminTransferFeed feed) {
    _items = feed.items.toList();
    if (focusId != null) {
      _focused = _items.where((r) => r.id == focusId).firstOrNull ?? _focused;
    }
    fromCache = feed.fromCache;
    pendingWrites = feed.pending;
    if (feed.membershipKey != null) membershipKey = feed.membershipKey;
    loaded = true;
  }

  void start() {
    if (!current) return;
    _subscription ??= repository.watch().listen(
      (s) {
        if (!current) return;
        _live++;
        _accept(s);
        error = null;
        _notify();
      },
      onError: (Object e) {
        if (!current) return;
        loaded = false;
        error = 'Devir talepleri okunamadı. Evini ve bağlantını yenile.';
        _notify();
      },
    );
    refresh();
  }

  Future<void> refresh() async {
    if (!current || busy) return;
    busy = true;
    error = null;
    final epoch = _epoch, live = _live;
    _notify();
    try {
      final s = await repository.load(requestId: focusId);
      if (!current || epoch != _epoch) return;
      if (s.membershipKey != null) membershipKey = s.membershipKey;
      if (live == _live) _accept(s);
    } catch (_) {
      if (current && epoch == _epoch) {
        error = 'Devir bilgileri sunucudan doğrulanamadı. Yeniden dene.';
      }
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<bool> _write(Future<void> Function() op, String text) async {
    if (!current || busy || pendingWrites || !loaded) return false;
    busy = true;
    error = null;
    message = null;
    final epoch = _epoch;
    _notify();
    try {
      await op();
      if (!current || epoch != _epoch) return false;
      message = text;
      return true;
    } catch (e) {
      if (current && epoch == _epoch) {
        error = e is FormatException
            ? e.message
            : e is HouseholdFailure
            ? e.message
            : 'İşlemin sonucu doğrulanamadı. Yenile; yeni bir karar vermeden güncel talebi kontrol et.';
      }
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<bool> offer(String target) {
    if (!canOffer) return Future.value(false);
    return _write(
      () => repository.offer(makeId(), target),
      'Teklif gönderildi. Kabul edilene kadar yönetici değişmez.',
    );
  }

  Future<bool> decide(AdminTransfer r, String status) {
    if (status == 'cancelled' ? !canCancel(r) : !canDecide(r)) {
      return Future.value(false);
    }
    return _write(() => repository.decide(r, status), switch (status) {
      'accepted' =>
        'Devir kabul edildi. Yönetici bilgisi sunucudan güncellenir.',
      'rejected' => 'Teklif reddedildi.',
      _ => 'Teklif iptal edildi.',
    });
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _epoch++;
    home.removeListener(_homeChanged);
    _subscription?.cancel();
    repository.close();
    _items = [];
    super.dispose();
  }
}
