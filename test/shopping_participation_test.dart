import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/shopping/domain/shared_shopping.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/data/firestore_shopping_repository.dart';
import 'package:evortak_mobile/features/shopping/presentation/shopping_page.dart';

import 'support/memory_repository.dart';
import 'shared_shopping_test.dart' show LiveShopping;

const milk = ShoppingItem(id: 'milk', name: 'Süt', quantity: '2 litre');
ShoppingViewModel shopper(String uid, {List<ShoppingItem>? initial}) =>
    ShoppingViewModel(
      MemoryRepository<ShoppingItem>(initial ?? [milk]),
      actorId: uid,
      memberNames: () => {'ali': 'Ali', 'saner': 'Saner', 'mert': 'Mert'},
    );
void main() {
  // P-EV-26.3: fakes prove VM/UI policy; real revision races are checked in demo rules.
  test('AC-EV-26.1/2 self claim is not purchase; another actor cannot release or replace claimant', () async {
    final vm = shopper('saner');
    await vm.load();
    expect(await vm.claim('milk'), true);
    expect(vm.records.single.claimedBy, 'saner');
    expect(vm.records.single.purchased, false);
    final other = shopper('ali', initial: vm.records);
    await other.load();
    expect(await other.claim('milk'), false);
    expect(await other.release('milk'), false);
    expect(await vm.release('milk'), true);
    expect(vm.records.single.claimedBy, null);
    other.dispose();
    vm.dispose();
  });
  test('AC-EV-26.3 another member purchasing clears claimant and reopening starts unclaimed', () async {
    final vm = shopper('ali', initial: [milk.withClaim('saner')]);
    await vm.load();
    expect(await vm.setPurchased('milk', true), true);
    expect(vm.records.single.claimedBy, null);
    expect(await vm.claim('milk'), false);
    expect(await vm.setPurchased('milk', false), true);
    expect(vm.records.single.claimedBy, null);
    expect(vm.records.single.quantity, '2 litre');
    vm.dispose();
  });
  test('AC-EV-26.3 edits retain claimant while old form is rejected after claim changed', () async {
    final vm = shopper('saner');
    await vm.load();
    final original = vm.records.single;
    await vm.claim('milk');
    expect(
      await vm.saveItem(
        id: 'milk',
        name: 'Eski form',
        quantity: '1',
        expected: original,
      ),
      false,
    );
    final latest = vm.records.single;
    expect(
      await vm.saveItem(
        id: 'milk',
        name: 'Yeni süt',
        quantity: '3 litre',
        expected: latest,
      ),
      true,
    );
    expect(vm.records.single.claimedBy, 'saner');
    expect(vm.records.single.name, 'Yeni süt');
    vm.dispose();
  });
  test('AC-EV-26.3 personal JSON remains unchanged, legacy shared wire reads null, malformed claims rejected', () async {
    final codec = SharedShoppingCodec();
    final legacy = {...milk.toJson(), '_revision': 1};
    expect(codec.acceptsKeys(legacy.keys), true);
    expect(codec.decode(legacy, pending: false).claimedBy, null);
    final claimed = milk.withClaim('ali');
    expect(
      codec.decode(codec.encode(claimed), pending: false).claimedBy,
      'ali',
    );
    expect(claimed.toJson().keys.toSet(), {
      'id',
      'name',
      'quantity',
      'purchased',
    });
    expect(
      () => codec.validate([
        const ShoppingItem(
          id: 'x',
          name: 'Süt',
          quantity: '1',
          purchased: true,
          claimedBy: 'ali',
        ),
      ]),
      throwsFormatException,
    );
    expect(SharedShoppingBatch.same(milk, claimed), false);
    final personal = ShoppingViewModel(MemoryRepository<ShoppingItem>([milk]));
    await personal.load();
    expect(await personal.claim('milk'), false);
    personal.dispose();
    final departed = shopper('gone');
    await departed.load();
    expect(await departed.claim('milk'), false);
    departed.dispose();
  });
  test('AC-EV-26.2/4 pending claim blocks duplicate save and rejected queue restores old item', () async {
    final repo = LiveShopping()..hold = Completer<void>();
    final vm = ShoppingViewModel(
      repo,
      actorId: 'ali',
      memberNames: () => {'ali': 'Ali'},
    );
    await vm.load();
    final pending = vm.claim('milk');
    await Future<void>.delayed(Duration.zero);
    expect(vm.pendingWrites, true);
    expect(await vm.claim('milk'), false);
    expect(repo.writes, 1);
    repo.hold!.completeError(StateError('rejected'));
    expect(await pending, false);
    expect(vm.records.single.claimedBy, null);
    expect(vm.error, contains('kabul edilmedi'));
    vm.dispose();
  });
  testWidgets(
    'AC-EV-26.4 claim button is separate from purchase tap and actor name is visible',
    (tester) async {
      final vm = shopper('saner');
      await vm.load();
      await tester.pumpWidget(MaterialApp(home: ShoppingPage(model: vm)));
      await tester.scrollUntilVisible(find.text('Ben üstleniyorum'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ben üstleniyorum'));
      await tester.pumpAndSettle();
      expect(vm.records.single.purchased, false);
      expect(find.text('Üstlenen: Saner'), findsOneWidget);
      expect(find.text('Üstlenmeyi bırak'), findsOneWidget);
      await tester.tap(find.text('Üstlenmeyi bırak'));
      await tester.pumpAndSettle();
      expect(vm.records.single.claimedBy, null);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
  testWidgets(
    'AC-EV-26.2/4 foreign claim has label but no takeover button at 320/2x',
    (tester) async {
      tester.view.physicalSize = const Size(320, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final vm = shopper('ali', initial: [milk.withClaim('saner')]);
      await vm.load();
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: ShoppingPage(model: vm),
        ),
      );
      await tester.scrollUntilVisible(find.text('Üstlenen: Saner'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Ben üstleniyorum'), findsNothing);
      expect(find.text('Üstlenmeyi bırak'), findsNothing);
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox.shrink());
      vm.dispose();
    },
  );
}
