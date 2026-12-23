import 'dart:async';

import 'package:flutter/foundation.dart';

import '../features/account/application/account_view_model.dart';
import '../core/application/record_view_model.dart';
import 'household_workspace.dart';

// P-EV-18.4: no personal repository is ever migrated into an open household.
class HouseholdRecordWorkspace<T, M extends RecordViewModel<T>>
    extends ChangeNotifier {
  HouseholdRecordWorkspace(
    this.account,
    this.households,
    this.factory, {
    this.startHousehold = true,
  }) {
    account.addListener(_sync);
    households.addListener(_sync);
    _sync();
  }
  final AccountViewModel account;
  final HouseholdWorkspace households;
  final M Function(String uid, String home) factory;
  final bool startHousehold;
  M? model;
  String? scopeKey;
  Listenable? _home;
  String? _startedUid;
  bool _disposed = false;

  String get notice => account.account == null
      ? 'Ortak liste için giriş yap.'
      : !account.account!.verified
      ? 'Ortak liste için e-postanı doğrula.'
      : households.models?.home.error ??
            (households.models?.home.loaded == true
                ? 'Önce Hesabım → Evim bölümünden bir ev oluştur veya davetle katıl.'
                : 'Ev bilgileri yükleniyor.');

  void _sync() {
    if (_disposed) return;
    final home = households.models?.home;
    if (!identical(_home, home)) {
      _home?.removeListener(_sync);
      _home = home;
      _home?.addListener(_sync);
    }
    final user = account.ready ? account.account : null;
    final verified = user?.verified == true;
    if (startHousehold && verified && _startedUid != user!.id && home != null) {
      _startedUid = user.id;
      scheduleMicrotask(() {
        if (!_disposed && identical(_home, home)) home.start();
      });
    }
    if (!verified) _startedUid = null;
    final id = verified ? home?.household?.id : null;
    final key = id == null ? null : '${user!.id}:$id';
    if (key != scopeKey) {
      final old = model;
      scopeKey = key;
      model = id == null ? null : factory(user!.id, id);
      old?.dispose();
      model?.load();
    }
    notifyListeners();
  }

  Future<void> retry() async {
    await households.models?.home.start();
    await model?.load();
  }

  @override
  void dispose() {
    _disposed = true;
    account.removeListener(_sync);
    households.removeListener(_sync);
    _home?.removeListener(_sync);
    model?.dispose();
    super.dispose();
  }
}
