import 'package:flutter/foundation.dart';

import '../features/account/application/account_view_model.dart';
import '../features/expenses/application/finance_view_model.dart';
import 'household_workspace.dart';

// P-EV-31.3/4: a fresh online financial model per observed UID/household scope.
class FinanceWorkspace extends ChangeNotifier {
  FinanceWorkspace(this.account, this.households, this.factory) {
    account.addListener(_sync);
    households.addListener(_sync);
    _sync();
  }
  final AccountViewModel account;
  final HouseholdWorkspace households;
  final FinanceViewModel Function(String uid, String home) factory;
  Listenable? _home;
  FinanceViewModel? model;
  String? scopeKey;
  void _sync() {
    final home = households.models?.home;
    if (!identical(_home, home)) {
      _home?.removeListener(_sync);
      _home = home;
      _home?.addListener(_sync);
    }
    final user = account.ready ? account.account : null;
    final id =
        user?.verified == true &&
            home?.household?.memberIds.contains(user!.id) == true
        ? home!.household!.id
        : null;
    final key = id == null ? null : '${user!.id}:$id';
    if (key != scopeKey) {
      final old = model;
      scopeKey = key;
      model = id == null ? null : factory(user!.id, id);
      old?.dispose();
      model?.start();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    account.removeListener(_sync);
    households.removeListener(_sync);
    _home?.removeListener(_sync);
    model?.dispose();
    super.dispose();
  }
}
