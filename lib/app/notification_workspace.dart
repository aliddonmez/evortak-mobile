import 'package:flutter/foundation.dart';

import '../features/account/application/account_view_model.dart';
import '../features/notifications/application/notification_view_model.dart';
import 'household_workspace.dart';

// P-EV-36.3: one inbox per verified account, preferences survive home changes.
class NotificationWorkspace extends ChangeNotifier {
  NotificationWorkspace(this.account, this.households, this.factory) {
    account.addListener(_sync);
    households.addListener(_sync);
    _sync();
  }
  final AccountViewModel account;
  final HouseholdWorkspace households;
  final NotificationViewModel Function(String) factory;
  Listenable? _home;
  NotificationViewModel? model;
  String? _uid;
  void _sync() {
    final home = households.models?.home;
    if (!identical(_home, home)) {
      _home?.removeListener(_sync);
      _home = home;
      _home?.addListener(_sync);
    }
    final user = account.ready ? account.account : null;
    final uid = user?.verified == true ? user!.id : null;
    if (_uid != uid) {
      model?.dispose();
      _uid = uid;
      model = uid == null ? null : factory(uid);
      model?.start();
    }
    model?.setHome(
      home?.household?.memberIds.contains(uid) == true
          ? home!.household!.id
          : null,
    );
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
