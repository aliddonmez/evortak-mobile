import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/app/notification_workspace.dart';
import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/notifications/application/notification_view_model.dart';

import 'support/fake_auth.dart';
import 'support/fake_household.dart';
import 'notification_test.dart' as notifications;

void main() {
  test('AC-EV-36.6/7 real workspace replaces UID, revokes home links, unverified and logout hide inbox', () async {
    final auth = FakeAuth();
    final session = AccountViewModel(auth);
    final repositories = <FakeHousehold>[];
    final homes = HouseholdWorkspace(session, (uid) {
      final r = FakeHousehold()
        ..value = Household(
          id: 'home',
          name: 'Ev',
          ownerId: 'ali',
          memberIds: ['ali', 'saner', 'mert'],
        );
      repositories.add(r);
      return HouseholdModels(
        HouseholdViewModel(
          userId: uid,
          repository: r,
          verified: () => session.account?.verified == true,
        ),
        InvitationViewModel(
          repository: FakeInvitations(),
          verified: () => session.account?.verified == true,
          actions: FakeInvitationActions(),
        ),
      );
    });
    final created = <notifications.FakeNotifications>[];
    final workspace = NotificationWorkspace(session, homes, (uid) {
      final r = notifications.FakeNotifications();
      created.add(r);
      return NotificationViewModel(r, uid);
    });
    await flushAuth();
    expect(workspace.model, isNull);
    auth.emit(
      const Account(id: 'saner', email: 'saner@example.test', verified: false),
    );
    await flushAuth();
    expect(workspace.model, isNull);
    auth.emit(
      const Account(id: 'saner', email: 'saner@example.test', verified: true),
    );
    await flushAuth();
    await homes.models!.home.start();
    await flushAuth();
    final old = workspace.model!;
    expect(old.uid, 'saner');
    expect(old.homeId, 'home');
    expect(old.visible, isNotEmpty);
    repositories.last.events.add(null);
    await flushAuth();
    expect(old.homeId, isNull);
    expect(old.canOpen(old.visible.single), false);
    auth.emit(
      const Account(id: 'mert', email: 'mert@example.test', verified: true),
    );
    await flushAuth();
    expect(workspace.model!.uid, 'mert');
    expect(old.active, false);
    expect(old.visible, isEmpty);
    expect(created.first.closed, true);
    auth.emit(null);
    await flushAuth();
    expect(workspace.model, isNull);
    expect(created.last.closed, true);
    workspace.dispose();
    homes.dispose();
    session.dispose();
    await auth.events.close();
    for (final r in repositories) {
      await r.events.close();
    }
  });
}
