import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../household/application/household_view_model.dart';
import '../domain/expense_split.dart';

enum ExpenseSplitMode { equal, custom }

// P-EV-29.2: transient planning, no repository writes or fabricated debts.
class ExpensePlannerViewModel extends ChangeNotifier {
  ExpensePlannerViewModel(this.home, {this.maxParticipants})
    : _homeId = home.household?.id {
    home.addListener(_sync);
    _sync();
  }
  final HouseholdViewModel home;
  final int? maxParticipants;
  final String? _homeId;
  String _context = '';
  bool _initialized = false;
  Map<String, String> _members = {};
  final Set<String> _selected = {};
  final Map<String, String> _custom = {};
  Map<String, String> get members => Map.unmodifiable(_members);
  List<String> get selected =>
      _members.keys.where(_selected.contains).toList(growable: false);
  String customAmount(String id) => _custom[id] ?? '';
  String amount = '';
  ExpenseSplitMode mode = ExpenseSplitMode.equal;
  ExpenseSplit? preview;
  String? error;
  bool get available =>
      _homeId != null &&
      home.loaded &&
      !home.membersLoading &&
      home.verified() &&
      home.household?.id == _homeId &&
      (home.household?.memberIds.contains(home.userId) ?? false);

  void _sync() {
    final ids = available ? home.household!.memberIds : <String>[];
    final next = <String, String>{
      for (var i = 0; i < ids.length; i++)
        ids[i]:
            home.members
                .where((m) => m.id == ids[i])
                .firstOrNull
                ?.displayName ??
            'Ev üyesi ${i + 1}',
    };
    final signature = jsonEncode([available, next]);
    if (_context == signature) return;
    _context = signature;
    _members = next;
    if (!_initialized && available) {
      _selected.addAll(next.keys);
      _initialized = true;
    }
    if (available) {
      _selected.removeWhere((id) => !next.containsKey(id));
      _custom.removeWhere((id, _) => !next.containsKey(id));
    }
    preview = null;
    error = null;
    notifyListeners();
  }

  void _changed() {
    preview = null;
    error = null;
    notifyListeners();
  }

  void setAmount(String text) {
    amount = text;
    _changed();
  }

  void setMode(ExpenseSplitMode value) {
    mode = value;
    _changed();
  }

  void select(String id, bool value) {
    if (!available || !_members.containsKey(id)) return;
    if (value) {
      _selected.add(id);
    } else {
      _selected.remove(id);
    }
    _changed();
  }

  void setCustom(String id, String text) {
    if (!available || !_members.containsKey(id)) return;
    _custom[id] = text;
    _changed();
  }

  bool calculate() {
    _sync();
    if (!available) {
      preview = null;
      error = 'Ev üyeliği değişti. Evim ekranına dönüp güncel evi aç.';
      notifyListeners();
      return false;
    }
    try {
      final total = TryMoney.parse(amount);
      final ids = selected;
      if (maxParticipants != null && ids.length > maxParticipants!) {
        throw ExpenseFailure(
          'Bir giderde en fazla $maxParticipants katılımcı seçebilirsin.',
        );
      }
      preview = mode == ExpenseSplitMode.equal
          ? ExpenseSplit.equal(total, ids)
          : ExpenseSplit.custom(total, ids, {
              for (final id in ids) id: TryMoney.parse(customAmount(id)),
            });
      error = null;
    } on ExpenseFailure catch (failure) {
      preview = null;
      error = failure.message;
    }
    notifyListeners();
    return preview != null;
  }

  @override
  void dispose() {
    home.removeListener(_sync);
    super.dispose();
  }
}
