import 'package:flutter/foundation.dart';

import '../features/archives/domain/home_archive.dart';

import '../features/account/application/account_view_model.dart';
import '../features/household/application/household_view_model.dart';
import '../features/household/application/invitation_view_model.dart';
import '../features/admin_transfers/domain/admin_transfer_repository.dart';

class HouseholdModels {
  HouseholdModels(
    this.home,
    this.invitations, {
    this.adminTransfers,
    this.archives,
  });
  final HomeArchiveRepository Function()? archives;
  final HouseholdViewModel home;
  final InvitationViewModel invitations;
  final AdminTransferRepository Function(String homeId)? adminTransfers;
  void dispose() {
    home.dispose();
    invitations.dispose();
  }
}

// P-EV-15.3: preserve personal storage; replace the complete home/invite scope.
class HouseholdWorkspace extends ChangeNotifier {
  HouseholdWorkspace(this.account, this.factory) {
    account.addListener(_sync);
    _sync();
  }
  final AccountViewModel account;
  final HouseholdModels Function(String uid) factory;
  HouseholdModels? models;
  String? _uid;
  bool _disposed = false;
  void _sync() {
    if (_disposed) return;
    final uid = account.ready ? account.account?.id : null;
    if (uid == _uid) return;
    final old = models;
    _uid = uid;
    models = uid == null ? null : factory(uid);
    notifyListeners();
    old?.dispose();
  }

  @override
  void dispose() {
    _disposed = true;
    account.removeListener(_sync);
    models?.dispose();
    super.dispose();
  }
}
