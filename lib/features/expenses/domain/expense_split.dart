// P-EV-29.1 / AC-EV-29.1-3: exact TRY minor units; no floating point.
class ExpenseFailure implements Exception {
  const ExpenseFailure(this.message);
  final String message;
}

class TryMoney {
  const TryMoney._(this.minor);
  static const maxMinor = 9007199254740991;
  final int minor;

  factory TryMoney.fromMinor(int value) {
    if (value < 0 || value > maxMinor) {
      throw const ExpenseFailure('Tutar desteklenen aralığın dışında.');
    }
    return TryMoney._(value);
  }

  factory TryMoney.parse(String text) {
    final match = RegExp(r'^([0-9]+)(?:[,.]([0-9]{1,2}))?$')
        .firstMatch(text.trim());
    if (match == null) {
      throw const ExpenseFailure(
        'Tutarı 100,00 gibi yaz. En fazla iki ondalık kullan; binlik ayırıcı ekleme.',
      );
    }
    final whole = int.tryParse(match[1]!);
    final cents = int.parse((match[2] ?? '').padRight(2, '0'));
    if (whole == null || whole > maxMinor ~/ 100) {
      throw const ExpenseFailure('Tutar desteklenen aralığın dışında.');
    }
    return TryMoney.fromMinor(whole * 100 + cents);
  }

  String get text =>
      '${minor ~/ 100},${(minor % 100).toString().padLeft(2, '0')}';
  String get label => '$text TL';
}

class ExpenseShare {
  const ExpenseShare(this.memberId, this.amount);
  final String memberId;
  final TryMoney amount;
}

class ExpenseSplit {
  ExpenseSplit._(this.total, Iterable<ExpenseShare> shares)
    : shares = List.unmodifiable(shares);
  final TryMoney total;
  final List<ExpenseShare> shares;

  static void _validate(TryMoney total, List<String> participants) {
    if (total.minor == 0) {
      throw const ExpenseFailure('Toplam tutar sıfırdan büyük olmalı.');
    }
    if (participants.isEmpty) {
      throw const ExpenseFailure('En az bir katılımcı seç.');
    }
    if (participants.any((id) => id.isEmpty || id.trim() != id) ||
        participants.toSet().length != participants.length) {
      throw const ExpenseFailure('Katılımcı listesi geçersiz.');
    }
  }

  static ExpenseSplit equal(TryMoney total, List<String> orderedParticipants) {
    _validate(total, orderedParticipants);
    final each = total.minor ~/ orderedParticipants.length;
    final remainder = total.minor % orderedParticipants.length;
    return ExpenseSplit._(total, [
      for (var i = 0; i < orderedParticipants.length; i++)
        ExpenseShare(
          orderedParticipants[i],
          TryMoney.fromMinor(each + (i < remainder ? 1 : 0)),
        ),
    ]);
  }

  static ExpenseSplit custom(
    TryMoney total,
    List<String> orderedParticipants,
    Map<String, TryMoney> amounts,
  ) {
    _validate(total, orderedParticipants);
    if (amounts.length != orderedParticipants.length ||
        !amounts.keys.toSet().containsAll(orderedParticipants)) {
      throw const ExpenseFailure('Seçilen her katılımcı için bir pay gir.');
    }
    var sum = 0;
    for (final id in orderedParticipants) {
      final value = amounts[id]!.minor;
      // Bound before adding, including on web's safe-integer runtime.
      if (value > total.minor - sum) {
        throw const ExpenseFailure(
          'Payların toplamı masraf tutarına eşit olmalı.',
        );
      }
      sum += value;
    }
    if (sum != total.minor) {
      throw const ExpenseFailure(
        'Payların toplamı masraf tutarına eşit olmalı.',
      );
    }
    return ExpenseSplit._(total, [
      for (final id in orderedParticipants) ExpenseShare(id, amounts[id]!),
    ]);
  }
}
