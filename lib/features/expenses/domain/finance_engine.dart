import 'expense_split.dart';
import 'finance_record.dart';
import 'payment_ledger.dart';
import 'finance_lifecycle.dart';

// P-EV-31.2/3: authorized state transition proposal; production rules independently enforce it.
class FinanceEngine {
  static const categories = [
    'Market',
    'Aidat',
    'Elektrik',
    'Su',
    'Doğalgaz',
    'İnternet',
    'Diğer',
  ];
  static Map<String, dynamic> paymentMap(ExpensePayment p) => {
    'id': p.id,
    'debtor': p.debtorId,
    'creditor': p.creditorId,
    'amount': p.amount.minor,
    'status': p.status.name,
    'reversal': p.reversal.name,
    'requester': p.reversalRequestedBy ?? '',
    'revision': p.revision,
  };
  static void _require(bool yes, String message) {
    if (!yes) throw ExpenseFailure(message);
  }

  static void _details(
    Map<String, dynamic> d,
    Map<String, dynamic> input,
    Set<String> members,
    Map<String, String> names,
    String actor,
  ) {
    final title = (input['title'] as String).trim();
    final payer = input['payer'] as String;
    final ids = (input['participants'] as List).cast<String>();
    _require(
      title.isNotEmpty && title.length <= 500,
      'Açıklama 1–500 karakter olmalı.',
    );
    _require(categories.contains(input['category']), 'Kategori seç.');
    _require(
      members.contains(payer) &&
          ids.isNotEmpty &&
          ids.length <= 12 &&
          ids.every(members.contains),
      'Güncel evden en fazla 12 katılımcı ve bir ödeyen seç.',
    );
    final total = TryMoney.parse(input['amount'] as String);
    final split = input['split'] == 'equal'
        ? ExpenseSplit.equal(total, ids)
        : ExpenseSplit.custom(total, ids, {
            for (final id in ids)
              id: TryMoney.parse((input['custom'] as Map)[id] as String? ?? ''),
          });
    var sum = 0;
    d.addAll({
      'title': title,
      'payer': payer,
      'category': input['category'],
      'total': total.minor,
      'participants': ids,
      'shares': {for (final s in split.shares) s.memberId: s.amount.minor},
      'cumulative': [for (final s in split.shares) (sum += s.amount.minor)],
      'split': input['split'],
      'draft': false,
    });
    final y = input['year'] as int,
        m = input['month'] as int,
        day = input['day'] as int;
    if (y != 0) {
      final date = DateTime.utc(y, m, day);
      _require(
        y >= 2000 &&
            y <= 2100 &&
            date.year == y &&
            date.month == m &&
            date.day == day,
        'Vade tarihi geçersiz.',
      );
    } else {
      _require(m == 0 && day == 0, 'Vade tarihi geçersiz.');
    }
    _require(
      input['monthly'] == false || y != 0,
      'Aylık fatura için vade seç.',
    );
    final sameDay = d['year'] == y && d['month'] == m && d['day'] == day;
    if (d['base'] != '' && d['base'] != null) {
      _require(
        d['year'] == y && d['month'] == m,
        'Hazırlanan faturanın dönemi değiştirilemez; yeni gider oluştur.',
      );
    }
    d.addAll({
      'year': y,
      'month': m,
      'day': day,
      'monthly': input['monthly'],
      'anchor': sameDay && d['anchor'] != 0 ? d['anchor'] : day,
    });
    d['names'] = {
      ...?(d['names'] as Map?),
      for (final uid in {...ids, payer, actor}) uid: names[uid] ?? 'Ev üyesi',
    };
  }

  static FinanceRecord apply({
    required FinanceCommand command,
    required FinanceRecord? previous,
    FinanceRecord? parent,
    BillTemplate? template,
    required String actor,
    required Set<String> members,
    required Map<String, String> names,
    DateTime? now,
  }) {
    final c = command;
    final p = c.payload;
    _require(members.contains(actor), 'Güncel ev üyeliği gerekiyor.');
    _require(
      c.expenseId.isNotEmpty &&
          !c.expenseId.contains('/') &&
          c.operationId.isNotEmpty &&
          !c.operationId.contains('/'),
      'İşlem kimliği geçersiz.',
    );
    if (previous != null) {
      final event = previous.history
          .where((e) => e['op'] == c.operationId)
          .firstOrNull;
      if (event != null) {
        _require(
          event['actor'] == actor && event['requestKey'] == c.requestKey,
          'İşlem kimliği başka istekle kullanılmış.',
        );
        return previous;
      }
    }
    Map<String, dynamic> d;
    if (c.kind == 'prepare') {
      _require(
        parent != null &&
            (template != null
                ? template.active
                : (parent.monthly && !parent.draft && !parent.cancelled)) &&
            parent.creator == actor,
        'Bu faturanın sonraki dönemini hazırlayamazsın.',
      );
      final old = parent!.data;
      final date =
          template?.nextMonth ?? DateTime.utc(old['year'], old['month'] + 1, 1);
      final anchor = template?.anchor ?? old['anchor'] as int;
      final payer = template?.payer ?? parent.payer;
      final y = date.year,
          m = date.month,
          day = anchor.clamp(1, DateTime.utc(y, m + 1, 0).day);
      _require(
        y <= 2100 && c.expenseId == '${old['series']}_${y}_$m',
        'Dönem kimliği geçersiz.',
      );
      if (previous != null) return previous;
      _require(
        parent.revision == p['parentRevision'],
        'Fatura değişti. Yenileyip tekrar dene.',
      );
      _require(
        members.contains(payer),
        'Ödeyen artık evde değil; önce faturayı güncelle.',
      );
      d = {
        'id': c.expenseId,
        'title': template?.title ?? parent.title,
        'category': template?.data['category'] ?? old['category'],
        'creator': actor,
        'payer': payer,
        'participants': <String>[],
        'shares': <String, int>{},
        'cumulative': <int>[],
        'total': 0,
        'split': 'equal',
        'paid': false,
        'draft': true,
        'cancelled': false,
        'year': y,
        'month': m,
        'day': day,
        'monthly': true,
        'anchor': anchor,
        'series': old['series'],
        'base': parent.id,
        'names': {
          actor: names[actor] ?? 'Ev üyesi',
          payer: names[payer] ?? 'Ev üyesi',
        },
        'payments': <String, dynamic>{},
        'history': <dynamic>[],
        'opIds': <String>[],
      };
    } else if (c.kind == 'create') {
      _require(
        previous == null && c.expectedRevision == 0,
        'Bu gider zaten kaydedildi; listeyi yenile.',
      );
      d = {
        'id': c.expenseId,
        'creator': actor,
        'paid': p['paid'] == true,
        'cancelled': false,
        'base': '',
        'series': c.expenseId,
        'year': 0,
        'month': 0,
        'day': 0,
        'anchor': 0,
        'names': <String, String>{},
        'payments': <String, dynamic>{},
        'history': <dynamic>[],
        'opIds': <String>[],
      };
      _details(d, p, members, names, actor);
      _require(
        d['paid'] == false || d['payer'] == actor,
        'Ödendi kaydını yalnız ödeyen doğrulayabilir.',
      );
    } else {
      _require(
        previous != null && previous.revision == c.expectedRevision,
        'Gider değişti. Yenileyip tekrar dene.',
      );
      final old = previous!;
      d = old.data;
      _require(!old.cancelled, 'Bu gider iptal edildi.');
      switch (c.kind) {
        case 'edit':
          _require(
            old.creator == actor && old.canChange,
            'Yalnız oluşturan, onaylı/bekleyen ödeme yokken düzenleyebilir.',
          );
          _details(d, p, members, names, actor);
          _require(
            !old.paid || d['payer'] == old.payer || d['payer'] == actor,
            'Ödenmiş gideri başka kişi ödemiş gibi değiştiremezsin.',
          );
        case 'cancel':
          _require(
            old.creator == actor && old.canChange,
            'Gideri yalnız oluşturan, onaylı/bekleyen ödeme yokken iptal edebilir.',
          );
          d['cancelled'] = true;
        case 'billPaid':
          _require(
            actor == old.payer &&
                !old.paid &&
                !old.draft &&
                old.participants.every(members.contains),
            'Yalnız güncel ödeyen, güncel katılımcılı faturayı ödendi yapabilir.',
          );
          d['paid'] = true;
        case 'report':
        case 'approve':
        case 'reject':
        case 'withdraw':
        case 'requestReversal':
        case 'acceptReversal':
        case 'rejectReversal':
          _require(
            old.paid && !old.draft,
            'Önce faturanın kuruma ödenmesi gerekiyor.',
          );
          final paymentId = p['paymentId'] as String;
          final existing = old.payments
              .where((v) => v.id == paymentId)
              .firstOrNull;
          final debtor = c.kind == 'report' ? actor : existing?.debtorId;
          _require(
            debtor != null &&
                debtor != old.payer &&
                members.contains(debtor) &&
                members.contains(old.payer),
            'Ödeme için iki tarafın güncel ev üyeliği gerekiyor.',
          );
          final ledger = old.ledger(debtor!);
          final rev = p['paymentRevision'] as int? ?? 0;
          final next = switch (c.kind) {
            'report' => ledger.report(
              actor: actor,
              id: paymentId,
              amount: TryMoney.parse(p['amount'] as String),
            ),
            'approve' => ledger.decide(
              actor: actor,
              id: paymentId,
              approve: true,
              expectedRevision: rev,
            ),
            'reject' => ledger.decide(
              actor: actor,
              id: paymentId,
              approve: false,
              expectedRevision: rev,
            ),
            'withdraw' => ledger.withdraw(
              actor: actor,
              id: paymentId,
              expectedRevision: rev,
            ),
            'requestReversal' => ledger.requestReversal(
              actor: actor,
              id: paymentId,
              expectedRevision: rev,
            ),
            'acceptReversal' => ledger.decideReversal(
              actor: actor,
              id: paymentId,
              approve: true,
              expectedRevision: rev,
            ),
            _ => ledger.decideReversal(
              actor: actor,
              id: paymentId,
              approve: false,
              expectedRevision: rev,
            ),
          };
          if (identical(next, ledger)) return old;
          final value = next.payments.firstWhere((v) => v.id == paymentId);
          d['payments'] = {
            ...(d['payments'] as Map),
            paymentId: paymentMap(value),
          };
        default:
          throw const ExpenseFailure('Bilinmeyen finans işlemi.');
      }
    }
    _require(
      (d['payments'] as Map).length <= 500 &&
          (d['history'] as List).length < 1000,
      'Bu giderin kayıt sınırına ulaşıldı; yeni işlem yapılamıyor.',
    );
    final approved = <String, int>{},
        pending = <String, int>{},
        reversing = <String, int>{},
        locks = <String>{};
    for (final uid in (d['participants'] as List).cast<String>().where(
      (id) => id != d['payer'],
    )) {
      final ps = (d['payments'] as Map).values
          .where((v) => v['debtor'] == uid && v['creditor'] == d['payer'])
          .map(
            (v) => ExpensePayment(
              id: v['id'],
              debtorId: uid,
              creditorId: d['payer'],
              amount: TryMoney.fromMinor(v['amount']),
              status: PaymentStatus.values.byName(v['status']),
              reversal: ReversalStatus.values.byName(v['reversal']),
              reversalRequestedBy: v['requester'] == '' ? null : v['requester'],
              revision: v['revision'],
            ),
          );
      final l = PaymentLedger(
        debtorId: uid,
        creditorId: d['payer'],
        share: TryMoney.fromMinor(d['shares'][uid]),
        payments: ps,
      );
      if (l.approvedMinor != 0) approved[uid] = l.approvedMinor;
      if (l.pendingMinor != 0) pending[uid] = l.pendingMinor;
      final rev = l.payments
          .where((p) => p.reversal == ReversalStatus.pending)
          .length;
      if (rev != 0) reversing[uid] = rev;
      if (d['paid'] == true &&
          d['cancelled'] == false &&
          (l.remainingMinor > 0 || rev > 0)) {
        locks.add(uid);
      }
    }
    if (locks.isNotEmpty) locks.add(d['payer']);
    d.addAll({
      'approved': approved,
      'pending': pending,
      'reversing': reversing,
      'locks': locks.toList(),
      'revision': (previous?.revision ?? 0) + 1,
      'lastOp': c.operationId,
    });
    d['opIds'] = [...(d['opIds'] as List), c.operationId];
    d['history'] = [
      ...(d['history'] as List),
      {
        'op': c.operationId,
        'actor': actor,
        'kind': c.kind,
        'requestKey': c.requestKey,
        'paymentId': p['paymentId'] ?? '',
        'at': (now ?? DateTime.now()).millisecondsSinceEpoch,
      },
    ];
    return FinanceRecord(d);
  }
}
