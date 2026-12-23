import 'household.dart';

// P-EV-15.1: household and invitation lifecycles have separate ports.
abstract interface class HouseholdRepository {
  Stream<Household?> watch();
  Future<Household?> load();
  Future<Household> create(String name);
  Future<List<HouseholdMember>> members(Household household);
  Future<void> saveName(String homeId, String name);
  // P-EV-16.2: owner-only lifecycle operations.
  Future<void> removeMember(String homeId, String memberId);
  Future<void> deleteHome(String homeId);
  // P-EV-16.5: only a non-owner may leave their own active membership.
  Future<void> leaveHome(String homeId);
}

abstract interface class InvitationRepository {
  Future<List<HouseholdInvitation>> list(String homeId);
  Future<HouseholdInvitation> create(String homeId);
  Future<HouseholdInvitation> preview(String token);
  Future<void> accept(String token);
  Future<void> revoke(String token);
  Future<void> removeHistory(String token);
}

typedef ShareAnchor = ({double x, double y, double width, double height});

abstract interface class InvitationActions {
  Future<void> copy(String link);
  Future<void> share(String link, ShareAnchor anchor);
}
