import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/expenses/application/finance_view_model.dart';
import 'package:evortak_mobile/features/expenses/presentation/finance_lifecycle_panel.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/notifications/presentation/notification_page.dart';
import 'package:evortak_mobile/features/notifications/application/notification_view_model.dart';

import 'finance_v2_test.dart' as finance;
import 'notification_test.dart' as notice;
import 'support/fake_household.dart';

void main() {
  testWidgets(
    'AC-EV-40.2/3 labelled compact filters preserve party and status at 320/2x',
    (t) async {
      await t.binding.setSurfaceSize(const Size(320, 850));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final repo = finance.LifecycleFake();
      final vm = FinanceViewModel(repo, 'ali');
      await vm.refreshLifecycle();
      final home = HouseholdViewModel(
        repository: FakeHousehold(),
        userId: 'ali',
        verified: () => true,
      );
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: ListView(
                children: [FinanceLifecyclePanel(model: vm, home: home)],
              ),
            ),
          ),
        ),
      );
      expect(find.byType(ChoiceChip), findsNothing);
      await t.scrollUntilVisible(
        find.text('Herkes'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Herkes'));
      await t.pumpAndSettle();
      await t.tap(find.text('Borçlu olduğum').last);
      await t.pumpAndSettle();
      expect(repo.party, 'debtor');
      await t.ensureVisible(find.text('Tüm durumlar'));
      await t.tap(find.text('Tüm durumlar'));
      await t.pumpAndSettle();
      await t.tap(find.text('Bekleyen').last);
      await t.pumpAndSettle();
      expect(repo.status, 'pending');
      expect(t.takeException(), isNull);
      vm.dispose();
      home.dispose();
    },
  );
  testWidgets('AC-EV-40.4 inbox and its actions precede account settings', (
    t,
  ) async {
    final repo = notice.FakeNotifications();
    final vm = NotificationViewModel(repo, 'saner')..homeId = 'home';
    await vm.refresh();
    await t.pumpWidget(
      MaterialApp(
        home: NotificationPage(model: vm, onOpen: (_, n) async {}),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text(repo.rows.first.message), findsOneWidget);
    expect(
      t.getTopLeft(find.text(repo.rows.first.message)).dy,
      lessThan(
        t
            .getTopLeft(
              find.text('Hesaba bağlı tercihler'),
              warnIfMissed: false,
            )
            .dy,
      ),
    );
    vm.dispose();
  });
}
