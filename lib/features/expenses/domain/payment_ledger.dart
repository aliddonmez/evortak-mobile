import 'expense_split.dart';

// P-EV-31.1 / AC-EV-31.1-4: pure, exact and immutable bilateral payment ledger.
enum PaymentStatus { pending, approved, rejected, withdrawn, reversed }

enum ReversalStatus { none, pending, rejected, accepted }

class ExpensePayment {
  const ExpensePayment({
    required this.id,
    required this.debtorId,
    required this.creditorId,
    required this.amount,
    this.status = PaymentStatus.pending,
    this.reversal = ReversalStatus.none,
    this.reversalRequestedBy,
    this.revision = 0,
  });
  final String id;
  final String debtorId;
  final String creditorId;
  final TryMoney amount;
  final PaymentStatus status;
  final ReversalStatus reversal;
  final String? reversalRequestedBy;
  final int revision;
  ExpensePayment _with({
    PaymentStatus? status,
    ReversalStatus? reversal,
    String? requester,
  }) => ExpensePayment(
    id: id,
    debtorId: debtorId,
    creditorId: creditorId,
    amount: amount,
    status: status ?? this.status,
    reversal: reversal ?? this.reversal,
    reversalRequestedBy: requester ?? reversalRequestedBy,
    revision: revision + 1,
  );
}

class PaymentLedger {
  PaymentLedger({
    required this.debtorId,
    required this.creditorId,
    required this.share,
    Iterable<ExpensePayment> payments = const [],
  }) : payments = List.unmodifiable(payments) {
    if (debtorId.isEmpty ||
        creditorId.isEmpty ||
        debtorId == creditorId ||
        debtorId.trim() != debtorId ||
        creditorId.trim() != creditorId) {
      throw const ExpenseFailure('Ödeme tarafları geçersiz.');
    }
    final ids = <String>{};
    var approved = 0;
    var pending = 0;
    for (final payment in this.payments) {
      if (payment.revision < 0 ||
          payment.id.trim() != payment.id ||
          payment.id.isEmpty ||
          !ids.add(payment.id) ||
          payment.debtorId != debtorId ||
          payment.creditorId != creditorId ||
          payment.amount.minor == 0) {
        throw const ExpenseFailure('Ödeme kaydı tutarsız; kayıtlar korunuyor.');
      }
      final reversing = payment.reversal != ReversalStatus.none;
      if ((!reversing && payment.reversalRequestedBy != null) ||
          (reversing &&
              ![debtorId, creditorId].contains(payment.reversalRequestedBy)) ||
          (payment.status != PaymentStatus.approved &&
              payment.status != PaymentStatus.reversed &&
              reversing) ||
          (payment.status == PaymentStatus.reversed &&
              payment.reversal != ReversalStatus.accepted) ||
          (payment.status == PaymentStatus.approved &&
              payment.reversal == ReversalStatus.accepted)) {
        throw const ExpenseFailure('Ödeme düzeltme kaydı tutarsız.');
      }
      if (payment.status == PaymentStatus.approved) {
        if (payment.amount.minor > share.minor - approved) {
          throw const ExpenseFailure('Onaylı ödeme payı aşıyor.');
        }
        approved += payment.amount.minor;
      }
      if (payment.status == PaymentStatus.pending) {
        if (payment.amount.minor > share.minor - pending) {
          throw const ExpenseFailure('Bekleyen ödeme payı aşıyor.');
        }
        pending += payment.amount.minor;
      }
    }
    if (pending > share.minor - approved) {
      throw const ExpenseFailure('Bekleyen ödemeler kalan borcu aşıyor.');
    }
  }
  final String debtorId;
  final String creditorId;
  final TryMoney share;
  final List<ExpensePayment> payments;
  int get approvedMinor => payments
      .where((p) => p.status == PaymentStatus.approved)
      .fold(0, (sum, p) => sum + p.amount.minor);
  int get pendingMinor => payments
      .where((p) => p.status == PaymentStatus.pending)
      .fold(0, (sum, p) => sum + p.amount.minor);
  int get remainingMinor => share.minor - approvedMinor;
  int get reportableMinor => remainingMinor - pendingMinor;
  bool get hasPendingReversal =>
      payments.any((p) => p.reversal == ReversalStatus.pending);

  ExpensePayment _find(String id) =>
      payments.where((p) => p.id == id).firstOrNull ??
      (throw const ExpenseFailure('Ödeme bulunamadı.'));
  void _actor(String actor, String requiredId) {
    if (actor != requiredId) {
      throw const ExpenseFailure(
        'Bu işlemi yalnız ilgili ödeme tarafı yapabilir.',
      );
    }
  }

  void _revision(ExpensePayment payment, int expected) {
    if (expected < 0 || payment.revision != expected) {
      throw const ExpenseFailure('Ödeme kaydı değişti. Güncel kaydı yenile.');
    }
  }

  PaymentLedger _replace(ExpensePayment payment) => PaymentLedger(
    debtorId: debtorId,
    creditorId: creditorId,
    share: share,
    payments: payments.map((p) => p.id == payment.id ? payment : p),
  );
  PaymentLedger report({
    required String actor,
    required String id,
    required TryMoney amount,
  }) {
    _actor(actor, debtorId);
    final previous = payments.where((p) => p.id == id).firstOrNull;
    if (previous != null) {
      if (previous.amount.minor == amount.minor) return this;
      throw const ExpenseFailure(
        'Aynı ödeme kimliği farklı tutarla kullanılamaz.',
      );
    }
    if (id.isEmpty || amount.minor == 0 || amount.minor > reportableMinor) {
      throw const ExpenseFailure(
        'Ödeme sıfırdan büyük ve bildirilebilir borç kadar olmalı.',
      );
    }
    return PaymentLedger(
      debtorId: debtorId,
      creditorId: creditorId,
      share: share,
      payments: [
        ...payments,
        ExpensePayment(
          id: id,
          debtorId: debtorId,
          creditorId: creditorId,
          amount: amount,
        ),
      ],
    );
  }

  PaymentLedger decide({
    required String actor,
    required String id,
    required bool approve,
    required int expectedRevision,
  }) {
    _actor(actor, creditorId);
    final payment = _find(id);
    final target = approve ? PaymentStatus.approved : PaymentStatus.rejected;
    if (expectedRevision >= 0 &&
        payment.status == target &&
        (payment.revision == expectedRevision ||
            payment.revision == expectedRevision + 1)) {
      return this;
    }
    _revision(payment, expectedRevision);
    if (payment.status != PaymentStatus.pending) {
      throw const ExpenseFailure(
        'Ödeme durumu değişti. Güncel kaydı kontrol et.',
      );
    }
    return _replace(payment._with(status: target));
  }

  PaymentLedger withdraw({
    required String actor,
    required String id,
    required int expectedRevision,
  }) {
    _actor(actor, debtorId);
    final payment = _find(id);
    if (expectedRevision >= 0 &&
        payment.status == PaymentStatus.withdrawn &&
        (payment.revision == expectedRevision ||
            payment.revision == expectedRevision + 1)) {
      return this;
    }
    _revision(payment, expectedRevision);
    if (payment.status != PaymentStatus.pending) {
      throw const ExpenseFailure('Yalnız bekleyen ödeme geri çekilebilir.');
    }
    return _replace(payment._with(status: PaymentStatus.withdrawn));
  }

  PaymentLedger requestReversal({
    required String actor,
    required String id,
    required int expectedRevision,
  }) {
    if (![debtorId, creditorId].contains(actor)) {
      throw const ExpenseFailure('Bu ödeme sana ait değil.');
    }
    final payment = _find(id);
    if (expectedRevision >= 0 &&
        payment.status == PaymentStatus.approved &&
        payment.reversal == ReversalStatus.pending &&
        payment.reversalRequestedBy == actor &&
        (payment.revision == expectedRevision ||
            payment.revision == expectedRevision + 1)) {
      return this;
    }
    _revision(payment, expectedRevision);
    if (payment.status != PaymentStatus.approved) {
      throw const ExpenseFailure(
        'Yalnız onaylı ödeme için geri alma istenebilir.',
      );
    }
    if (payment.reversal == ReversalStatus.pending) {
      throw const ExpenseFailure(
        'Bu ödeme için karşı tarafın düzeltme isteği bekliyor.',
      );
    }
    return _replace(
      payment._with(reversal: ReversalStatus.pending, requester: actor),
    );
  }

  PaymentLedger decideReversal({
    required String actor,
    required String id,
    required bool approve,
    required int expectedRevision,
  }) {
    final payment = _find(id);
    final requester = payment.reversalRequestedBy;
    if (requester == null) {
      throw const ExpenseFailure('Geri alma isteği bulunamadı.');
    }
    _actor(actor, requester == debtorId ? creditorId : debtorId);
    final target = approve ? ReversalStatus.accepted : ReversalStatus.rejected;
    if (expectedRevision >= 0 &&
        payment.reversal == target &&
        (payment.revision == expectedRevision ||
            payment.revision == expectedRevision + 1)) {
      return this;
    }
    _revision(payment, expectedRevision);
    if (payment.status != PaymentStatus.approved ||
        payment.reversal != ReversalStatus.pending) {
      throw const ExpenseFailure(
        'Düzeltme durumu değişti. Güncel kaydı kontrol et.',
      );
    }
    return _replace(
      payment._with(
        status: approve ? PaymentStatus.reversed : PaymentStatus.approved,
        reversal: target,
      ),
    );
  }
}
