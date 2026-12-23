import 'dart:async';

import 'package:evortak_mobile/app/household_workspace.dart';
import 'package:evortak_mobile/app/shared_shopping_workspace.dart';
import 'package:evortak_mobile/core/data/record_repository.dart';
import 'package:evortak_mobile/features/account/application/account_view_model.dart';
import 'package:evortak_mobile/features/account/domain/account.dart';
import 'package:evortak_mobile/features/household/application/household_view_model.dart';
import 'package:evortak_mobile/features/household/application/invitation_view_model.dart';
import 'package:evortak_mobile/features/shopping/application/shopping_view_model.dart';
import 'package:evortak_mobile/features/shopping/domain/shared_shopping.dart';
import 'package:evortak_mobile/features/shopping/domain/shopping_item.dart';
import 'package:evortak_mobile/features/shopping/presentation/shopping_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_household.dart';
import 'support/memory_repository.dart';

const milk = ShoppingItem(id: 'milk', name: 'Süt', quantity: '2 litre');

class LiveShopping implements LiveRecordRepository<ShoppingItem> {
  final events = StreamController<RecordFeed<ShoppingItem>>.broadcast(
    sync: true,
  );
  List<ShoppingItem> items = [milk];
  Completer<void>? hold;
  bool failRead = false;
  bool closed = false;
  int writes = 0;
  void emit({bool pending = false, bool cache = false}) =>
      events.add(RecordFeed(items, pending: pending, fromCache: cache));
  @override
  Stream<RecordFeed<ShoppingItem>> watch() => events.stream;
  @override
  Future<List<ShoppingItem>> load() async {
    if (failRead) throw StateError('offline');
    emit();
    return items;
  }

  @override
  Future<void> save(List<ShoppingItem> records) async {
    writes++;
    final before = items;
    items = List.of(records);
    emit(pending: true, cache: true);
    try {
      await hold?.future;
      emit();
    } catch (_) {
      items = before;
      emit();
      rethrow;
    }
  }

  @override
  void close() {
    closed = true;
  }
}

void main() {
  test(
    'AC-EV-17.1 invalid duplicate/reserved IDs and malformed fields rejected',
    () {
      for (final items in [
        [milk, milk],
        [const ShoppingItem(id: '_state', name: 'x', quantity: '1')],
        [const ShoppingItem(id: 'x/y', name: 'x', quantity: '1')],
        [const ShoppingItem(id: 'x', name: ' ', quantity: '1')],
      ]) {
        expect(
          () => SharedShoppingBatch(revision: 0, items: items),
          throwsFormatException,
        );
      }
      final next = SharedShoppingBatch(revision: 3, items: [milk]).next([milk]);
      expect(next.revision, 4);
      expect(next.items.single.id, 'milk');
    },
  );

  test(
    'AC-EV-17.3 pending is not ack and duplicate write is blocked',
    () async {
      final repo = LiveShopping()..hold = Completer<void>();
      final model = ShoppingViewModel(repo);
      await model.load();
      final pending = model.setPurchased('milk', true);
      await flushAuth();
      expect(model.pendingWrites, true);
      expect(model.syncMessage, contains('henüz'));
      expect(model.records.single.purchased, true);
      expect(await model.setPurchased('milk', false), false);
      expect(repo.writes, 1);
      repo.hold!.complete();
      expect(await pending, true);
      expect(model.pendingWrites, false);
      expect(model.fromCache, false);
      model.dispose();
      await repo.events.close();
    },
  );

  test(
    'AC-EV-17.3 rejected mutation rolls back visibly with no blind retry',
    () async {
      final repo = LiveShopping()..hold = Completer<void>();
      final model = ShoppingViewModel(repo);
      await model.load();
      final pending = model.delete('milk');
      await flushAuth();
      repo.hold!.completeError(StateError('revision conflict'));
      expect(await pending, false);
      expect(model.records.single.id, 'milk');
      expect(model.pendingWrites, false);
      expect(model.error, contains('kabul edilmedi'));
      expect(repo.writes, 1);
      model.dispose();
      await repo.events.close();
    },
  );

  test('AC-EV-17.3 cached view survives offline refresh; permission stream error locks writes', () async {
    final repo = LiveShopping();
    final model = ShoppingViewModel(repo);
    await model.load();
    repo.emit(cache: true);
    repo.failRead = true;
    await model.load();
    expect(model.loaded, true);
    expect(model.records.single.id, 'milk');
    expect(model.fromCache, true);
    repo.events.addError(StateError('permission denied'));
    expect(model.loaded, false);
    expect(await model.delete('milk'), false);
    model.dispose();
    await repo.events.close();
  });

  test('AC-EV-17.5 disposed live mutation cannot report success or notify next scope', () async {
    final repo = LiveShopping()..hold = Completer<void>();
    final model = ShoppingViewModel(repo);
    await model.load();
    final pending = model.delete('milk');
    await flushAuth();
    model.dispose();
    expect(repo.closed, true);
    repo.hold!.complete();
    expect(await pending, false);
    expect(await model.delete('milk'), false);
    await repo.events.close();
  });

  test('AC-EV-17.5 account/home departure closes old shared model and never touches personal repository', () async {
    final auth = FakeAuth();
    final account = AccountViewModel(auth);
    final homes = <String, FakeHousehold>{};
    final household = HouseholdWorkspace(account, (uid) {
      final repo = homes[uid] = FakeHousehold()
        ..value = sampleHouse(owner: uid);
      return HouseholdModels(
        HouseholdViewModel(userId: uid, repository: repo, verified: () => true),
        InvitationViewModel(
          repository: FakeInvitations(),
          verified: () => true,
        ),
      );
    });
    final repositories = <LiveShopping>[];
    final shared = SharedShoppingWorkspace(account, household, (uid, home) {
      final repo = LiveShopping();
      repositories.add(repo);
      return ShoppingViewModel(repo);
    });
    await flushAuth();
    expect(shared.model, isNull);
    auth.emit(const Account(id: 'A', email: 'a@example.com', verified: true));
    await flushAuth();
    final old = shared.model!;
    expect(shared.scopeKey, 'A:home');
    homes['A']!.events.add(null);
    expect(shared.model, isNull);
    expect(repositories.first.closed, true);
    expect(await old.delete('milk'), false);
    auth.emit(const Account(id: 'B', email: 'b@example.com', verified: true));
    await flushAuth();
    expect(shared.scopeKey, 'B:home');
    auth.emit(null);
    expect(shared.model, isNull);
    shared.dispose();
    household.dispose();
    account.dispose();
    await auth.close();
    for (final repo in homes.values) {
      await repo.events.close();
    }
    for (final repo in repositories) {
      await repo.events.close();
    }
  });

  testWidgets('AC-EV-17.6 guest Evimiz gate never exposes personal products', (
    tester,
  ) async {
    final repo = MemoryRepository<ShoppingItem>([milk]);
    final model = ShoppingViewModel(repo);
    await model.load();
    await tester.pumpWidget(MaterialApp(home: ShoppingPage(model: model)));
    expect(find.text('Süt'), findsOneWidget);
    await tester.tap(find.text('Evimiz'));
    await tester.pumpAndSettle();
    expect(find.text('Süt'), findsNothing);
    expect(find.textContaining('Ortak liste için giriş'), findsOneWidget);
    expect(repo.writes, 0);
    await tester.tap(find.text('Kişisel alanıma dön'));
    await tester.pumpAndSettle();
    expect(find.text('Süt'), findsOneWidget);
    model.dispose();
  });
  testWidgets(
    'AC-EV-17.6 shared create and purchased state never modify personal list',
    (tester) async {
      final auth = FakeAuth()
        ..current = const Account(
          id: 'A',
          email: 'a@example.com',
          verified: true,
        );
      final account = AccountViewModel(auth);
      final homeRepo = FakeHousehold()..value = sampleHouse();
      final household = HouseholdWorkspace(
        account,
        (uid) => HouseholdModels(
          HouseholdViewModel(
            userId: uid,
            repository: homeRepo,
            verified: () => true,
          ),
          InvitationViewModel(
            repository: FakeInvitations(),
            verified: () => true,
          ),
        ),
      );
      final live = LiveShopping();
      final shared = SharedShoppingWorkspace(
        account,
        household,
        (_, _) => ShoppingViewModel(live),
      );
      final privateRepo = MemoryRepository<ShoppingItem>([
        const ShoppingItem(
          id: 'private',
          name: 'Kişisel ürün',
          quantity: '1 adet',
        ),
      ]);
      final personal = ShoppingViewModel(privateRepo);
      await personal.load();
      await tester.pumpWidget(
        MaterialApp(
          home: ShoppingPage(model: personal, shared: shared),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kişisel ürün'), findsOneWidget);
      await tester.tap(find.text('Evimiz'));
      await tester.pumpAndSettle();
      expect(find.text('Kişisel ürün'), findsNothing);
      expect(find.text('Süt'), findsOneWidget);
      await tester.tap(find.text('Süt'));
      await tester.pumpAndSettle();
      expect(shared.model!.purchased.single.id, 'milk');
      await tester.tap(find.byTooltip('Ürün ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Ekmek');
      await tester.enterText(find.byType(TextFormField).last, '2 adet');
      await tester.tap(find.text('Ekle'));
      await tester.pumpAndSettle();
      expect(shared.model!.needed.single.name, 'Ekmek');
      expect(privateRepo.writes, 0);
      expect(personal.records.single.name, 'Kişisel ürün');
      live.events.addError(StateError('permission denied'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kişisel alanıma dön'));
      await tester.pumpAndSettle();
      expect(find.text('Kişisel ürün'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      personal.dispose();
      shared.dispose();
      household.dispose();
      account.dispose();
      await live.events.close();
      await homeRepo.events.close();
      await auth.close();
    },
  );
  testWidgets(
    'AC-EV-17.3/6 pending editor shows Kapat without pretending to cancel queued write',
    (tester) async {
      final live = LiveShopping()..hold = Completer<void>();
      final model = ShoppingViewModel(live);
      await model.load();
      await tester.pumpWidget(
        MaterialApp(home: ShoppingEditor(model: model, shared: true)),
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'Kuyruk denemesi',
      );
      await tester.pump();
      await tester.tap(find.text('Ekle'));
      await tester.pump();
      expect(model.pendingWrites, true);
      expect(find.text('Kapat'), findsOneWidget);
      expect(find.textContaining('Sunucu onayı henüz'), findsOneWidget);
      expect(live.writes, 1);
      await tester.pumpWidget(const SizedBox());
      live.hold!.complete();
      await tester.pump();
      model.dispose();
      await live.events.close();
    },
  );
}
