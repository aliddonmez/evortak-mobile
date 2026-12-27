import 'dart:async';

import 'package:evortak_mobile/app/invitation_inbox.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/household/domain/household.dart';
import 'package:evortak_mobile/features/household/presentation/household_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_household.dart';

const reason =
    'Açık borç, alacak veya bekleyen ödeme düzeltmesi var. '
    'Önce Masraflar bölümünde hesaplaşın.';

// AC-EV-33: only the presentation is fake; unchanged backend guards have DEV-033 evidence.
class FinanceBlockedHome extends FakeHousehold {
  bool blocked = true;
  int attempts = 0;
  Completer<void>? decision;
  Future<void> reject() async {
    attempts++;
    await decision?.future;
    throw const HouseholdFailure(reason);
  }

  @override
  Future<void> leaveHome(String homeId) =>
      blocked ? reject() : super.leaveHome(homeId);
  @override
  Future<void> removeMember(String homeId, String memberId) =>
      blocked ? reject() : super.removeMember(homeId, memberId);
  @override
  Future<void> deleteHome(String homeId) =>
      blocked ? reject() : super.deleteHome(homeId);
}

class FeedbackRig {
  FeedbackRig(String actor) {
    repository.value = sampleHouse(
      owner: 'ali',
      members: ['ali', 'saner', 'mert'],
    );
    repository.displayNames = {'ali': 'Ali', 'saner': 'Saner', 'mert': 'Mert'};
    model = HouseholdViewModel(
      userId: actor,
      repository: repository,
      verified: () => true,
    );
    invitations = InvitationViewModel(
      repository: FakeInvitations(),
      verified: () => true,
      actions: FakeInvitationActions(),
      now: () => DateTime(2026),
    );
    addTearDown(() async {
      model.dispose();
      invitations.dispose();
      inbox.dispose();
      await repository.events.close();
    });
  }
  final repository = FinanceBlockedHome();
  final inbox = InvitationInbox();
  late final HouseholdViewModel model;
  late final InvitationViewModel invitations;
  Future<void> open(WidgetTester tester, {bool large = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: large
            ? (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              )
            : null,
        home: HouseholdPage(
          home: model,
          invitations: invitations,
          inbox: inbox,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> begin(WidgetTester tester, String label) async {
  // ListView builds lazily; wait for a hittable action, not just an existing Text.
  for (
    var i = 0;
    i < 35 && find.text(label).hitTestable().evaluate().isEmpty;
    i++
  ) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -180));
    await tester.pumpAndSettle();
  }
  final target = find.text(label).hitTestable().first;
  expect(target, findsOneWidget);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  for (final action in ['leave', 'remove', 'delete']) {
    testWidgets(
      'AC-EV-33.2/3 $action gives immediate finance explanation, keeps membership',
      (tester) async {
        final rig = FeedbackRig(action == 'leave' ? 'saner' : 'ali');
        if (action == 'remove') {
          tester.view.physicalSize = const Size(320, 740);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
        }
        await rig.open(tester, large: action == 'remove');
        if (action == 'delete') {
          await begin(tester, 'Ev ayarları');
        }
        final label = action == 'leave'
            ? 'Evden ayrıl'
            : action == 'remove'
            ? 'Evden çıkar'
            : 'Evi sil';
        await begin(tester, label);
        final confirm = action == 'remove' ? 'Üyeyi çıkar' : label;
        await tester.tap(find.text(confirm).last);
        await tester.pumpAndSettle();
        final alert = find.byType(CupertinoAlertDialog);
        expect(alert, findsOneWidget);
        expect(
          find.descendant(of: alert, matching: find.text(reason)),
          findsOneWidget,
        );
        expect(rig.model.household!.memberIds, ['ali', 'saner', 'mert']);
        expect(rig.repository.attempts, 1);
        expect(
          rig.repository.removals +
              rig.repository.departures +
              rig.repository.deletions,
          0,
        );
        await tester.tap(find.text('Tamam'));
        await tester.pumpAndSettle();
        expect(alert, findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'AC-EV-33.3 cancel and successful departure do not show an error alert',
    (tester) async {
      final rig = FeedbackRig('saner');
      await rig.open(tester);
      await begin(tester, 'Evden ayrıl');
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(rig.repository.attempts, 0);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      rig.repository.blocked = false;
      await begin(tester, 'Evden ayrıl');
      await tester.tap(find.text('Evden ayrıl').last);
      await tester.pumpAndSettle();
      expect(rig.model.household, isNull);
      expect(rig.repository.departures, 1);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
    },
  );

  testWidgets(
    'AC-EV-33.3 late rejected operation cannot open a dialog on a closed page',
    (tester) async {
      final rig = FeedbackRig('saner');
      rig.repository.decision = Completer<void>();
      await rig.open(tester);
      await begin(tester, 'Evden ayrıl');
      await tester.tap(find.text('Evden ayrıl').last);
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      rig.repository.decision!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AC-EV-33.3 late rejection cannot appear on a changed household',
    (tester) async {
      final rig = FeedbackRig('saner');
      rig.repository.decision = Completer<void>();
      await rig.open(tester);
      await begin(tester, 'Evden ayrıl');
      await tester.tap(find.text('Evden ayrıl').last);
      await tester.pump();
      rig.repository.value = Household(
        id: 'other',
        name: 'Başka ev',
        ownerId: 'ali',
        memberIds: ['ali', 'saner'],
      );
      rig.repository.events.add(rig.repository.value);
      await tester.pump();
      rig.repository.decision!.complete();
      await tester.pumpAndSettle();
      expect(rig.model.household!.id, 'other');
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  test('AC-EV-33.1 same-home snapshot preserves action reason; next operation clears it', () async {
    final rig = FeedbackRig('saner');
    await rig.model.start();
    expect(await rig.model.leaveHome(), isFalse);
    expect(rig.model.lastOperationError, reason);
    rig.repository.events.add(rig.repository.value);
    await Future<void>.delayed(Duration.zero);
    expect(rig.model.error, isNull);
    expect(rig.model.lastOperationError, reason);
    expect(rig.model.household!.memberIds, ['ali', 'saner', 'mert']);
    await rig.model.load();
    expect(rig.model.lastOperationError, isNull);
  });
}
