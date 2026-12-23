import 'package:evortak_mobile/features/expenses/domain/expense_split.dart';
import 'package:evortak_mobile/features/expenses/domain/payment_ledger.dart';
import 'package:flutter_test/flutter_test.dart';

TryMoney money(String text) => TryMoney.parse(text);
PaymentLedger ledger() =>
    PaymentLedger(debtorId: 'saner', creditorId: 'ali', share: money('200'));
PaymentLedger reported() =>
    ledger().report(actor: 'saner', id: 'p1', amount: money('100'));
PaymentLedger approved() => reported().decide(
  actor: 'ali',
  id: 'p1',
  approve: true,
  expectedRevision: 0,
);
final fails = throwsA(isA<ExpenseFailure>());

void main() {
  // P-EV-31.1 / AC-EV-31.1-4: these pure rules are not backend enforcement.
  test('pending reserves amount without reducing debt, excess reports are rejected', () {
    final l = reported();
    expect(l.remainingMinor, 20000);
    expect(l.pendingMinor, 10000);
    expect(l.reportableMinor, 10000);
    expect(
      () => l.report(actor: 'saner', id: 'excess', amount: money('100,01')),
      fails,
    );
    expect(
      () => l.report(actor: 'saner', id: 'zero', amount: money('0')),
      fails,
    );
    final two = l.report(actor: 'saner', id: 'p2', amount: money('100'));
    expect(two.reportableMinor, 0);
    expect(two.remainingMinor, 20000);
  });
  test('only debtor reports and creditor decides, unrelated member has no authority', () {
    expect(
      () => ledger().report(actor: 'ali', id: 'p', amount: money('1')),
      fails,
    );
    expect(
      () => ledger().report(actor: 'mert', id: 'p', amount: money('1')),
      fails,
    );
    for (final actor in ['saner', 'mert']) {
      expect(
        () => reported().decide(
          actor: actor,
          id: 'p1',
          approve: true,
          expectedRevision: 0,
        ),
        fails,
      );
    }
  });
  test(
    'approval reduces once, releases reserve and does not mutate original',
    () {
      final before = reported();
      final after = before.decide(
        actor: 'ali',
        id: 'p1',
        approve: true,
        expectedRevision: 0,
      );
      expect(before.remainingMinor, 20000);
      expect(after.remainingMinor, 10000);
      expect(after.pendingMinor, 0);
      expect(
        after.decide(
          actor: 'ali',
          id: 'p1',
          approve: true,
          expectedRevision: 0,
        ),
        same(after),
      );
      expect(after.payments.single.revision, 1);
    },
  );
  test(
    'reject or debtor withdrawal preserves balance and releases reservation',
    () {
      final rejected = reported().decide(
        actor: 'ali',
        id: 'p1',
        approve: false,
        expectedRevision: 0,
      );
      final withdrawn = reported().withdraw(
        actor: 'saner',
        id: 'p1',
        expectedRevision: 0,
      );
      for (final l in [rejected, withdrawn]) {
        expect(l.remainingMinor, 20000);
        expect(l.reportableMinor, 20000);
      }
      expect(
        () => reported().withdraw(actor: 'ali', id: 'p1', expectedRevision: 0),
        fails,
      );
      expect(
        () => reported().withdraw(actor: 'mert', id: 'p1', expectedRevision: 0),
        fails,
      );
      expect(
        withdrawn.withdraw(actor: 'saner', id: 'p1', expectedRevision: 0),
        same(withdrawn),
      );
    },
  );
  test('withdrawn rejected and approved records cannot accept contradictory late decisions', () {
    final l = reported().withdraw(
      actor: 'saner',
      id: 'p1',
      expectedRevision: 0,
    );
    expect(
      () =>
          l.decide(actor: 'ali', id: 'p1', approve: true, expectedRevision: 0),
      fails,
    );
    expect(
      () => reported().decide(
        actor: 'ali',
        id: 'p1',
        approve: true,
        expectedRevision: 9,
      ),
      fails,
    );
    expect(
      () => approved().withdraw(actor: 'saner', id: 'p1', expectedRevision: 1),
      fails,
    );
  });
  test('duplicate report id returns existing record, different payload is rejected', () {
    final l = approved();
    expect(l.report(actor: 'saner', id: 'p1', amount: money('100')), same(l));
    expect(
      () => l.report(actor: 'saner', id: 'p1', amount: money('99')),
      fails,
    );
    expect(l.payments.length, 1);
  });
  test('approved reversal changes nothing until opposite party accepts', () {
    final request = approved().requestReversal(
      actor: 'saner',
      id: 'p1',
      expectedRevision: 1,
    );
    expect(request.remainingMinor, 10000);
    expect(request.hasPendingReversal, true);
    expect(
      () => request.decideReversal(
        actor: 'saner',
        id: 'p1',
        approve: true,
        expectedRevision: 2,
      ),
      fails,
    );
    expect(
      () => request.decideReversal(
        actor: 'mert',
        id: 'p1',
        approve: true,
        expectedRevision: 2,
      ),
      fails,
    );
    final accepted = request.decideReversal(
      actor: 'ali',
      id: 'p1',
      approve: true,
      expectedRevision: 2,
    );
    expect(accepted.remainingMinor, 20000);
    expect(accepted.payments.single.status, PaymentStatus.reversed);
    expect(
      accepted.decideReversal(
        actor: 'ali',
        id: 'p1',
        approve: true,
        expectedRevision: 2,
      ),
      same(accepted),
    );
  });
  test('creditor may request reversal but debtor must decide; rejection preserves paid balance', () {
    final l = approved().requestReversal(
      actor: 'ali',
      id: 'p1',
      expectedRevision: 1,
    );
    expect(
      () => l.decideReversal(
        actor: 'ali',
        id: 'p1',
        approve: false,
        expectedRevision: 2,
      ),
      fails,
    );
    final rejected = l.decideReversal(
      actor: 'saner',
      id: 'p1',
      approve: false,
      expectedRevision: 2,
    );
    expect(rejected.remainingMinor, 10000);
    expect(rejected.hasPendingReversal, false);
  });
  test(
    'stale reversal decision cannot approve a later request for same payment',
    () {
      final first = approved().requestReversal(
        actor: 'saner',
        id: 'p1',
        expectedRevision: 1,
      );
      final rejected = first.decideReversal(
        actor: 'ali',
        id: 'p1',
        approve: false,
        expectedRevision: 2,
      );
      final second = rejected.requestReversal(
        actor: 'saner',
        id: 'p1',
        expectedRevision: 3,
      );
      expect(
        () => second.decideReversal(
          actor: 'ali',
          id: 'p1',
          approve: true,
          expectedRevision: 2,
        ),
        fails,
      );
      expect(
        second.requestReversal(actor: 'saner', id: 'p1', expectedRevision: 3),
        same(second),
      );
      expect(
        () =>
            second.requestReversal(actor: 'ali', id: 'p1', expectedRevision: 4),
        fails,
      );
      expect(
        second
            .decideReversal(
              actor: 'ali',
              id: 'p1',
              approve: true,
              expectedRevision: 4,
            )
            .remainingMinor,
        20000,
      );
    },
  );
  test('only approved known payments can be reversed and negative revisions are rejected', () {
    expect(
      () => reported().requestReversal(
        actor: 'saner',
        id: 'p1',
        expectedRevision: 0,
      ),
      fails,
    );
    expect(
      () => approved().requestReversal(
        actor: 'mert',
        id: 'p1',
        expectedRevision: 1,
      ),
      fails,
    );
    expect(
      () => approved().requestReversal(
        actor: 'saner',
        id: 'missing',
        expectedRevision: 1,
      ),
      fails,
    );
    expect(
      () => approved().decide(
        actor: 'ali',
        id: 'p1',
        approve: true,
        expectedRevision: -1,
      ),
      fails,
    );
  });
  test('corrupt duplicate cross-party impossible status and overpaid snapshots are rejected', () {
    ExpensePayment p(
      String id, {
      String debtor = 'saner',
      PaymentStatus status = PaymentStatus.approved,
      ReversalStatus reversal = ReversalStatus.none,
      String? requester,
    }) => ExpensePayment(
      id: id,
      debtorId: debtor,
      creditorId: 'ali',
      amount: money('150'),
      status: status,
      reversal: reversal,
      reversalRequestedBy: requester,
    );
    for (final items in [
      [p('p'), p('p')],
      [p('p', debtor: 'mert')],
      [p('p'), p('q')],
      [p('p', status: PaymentStatus.reversed)],
      [
        p(
          'p',
          status: PaymentStatus.pending,
          reversal: ReversalStatus.pending,
          requester: 'saner',
        ),
      ],
      [p('p', requester: 'saner')],
      [p('p'), p('q', status: PaymentStatus.pending)],
    ]) {
      expect(
        () => PaymentLedger(
          debtorId: 'saner',
          creditorId: 'ali',
          share: money('200'),
          payments: items,
        ),
        fails,
      );
    }
    expect(
      () =>
          PaymentLedger(debtorId: 'ali', creditorId: 'ali', share: money('1')),
      fails,
    );
  });
  test('immutable histories and maximum safe amount retain exact balance', () {
    final max = TryMoney.fromMinor(TryMoney.maxMinor);
    final l = PaymentLedger(debtorId: 'saner', creditorId: 'ali', share: max)
        .report(actor: 'saner', id: 'max', amount: max)
        .decide(actor: 'ali', id: 'max', approve: true, expectedRevision: 0);
    expect(l.remainingMinor, 0);
    expect(() => l.payments.clear(), throwsUnsupportedError);
    expect(
      () => l.report(actor: 'saner', id: 'extra', amount: money('0,01')),
      fails,
    );
  });
}
