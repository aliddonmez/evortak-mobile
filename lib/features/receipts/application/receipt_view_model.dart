import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/expense_receipt.dart';

// P-EV-45.3: discard late picker/download results when the UID/home scope goes away.
class ReceiptViewModel extends ChangeNotifier {
  ReceiptViewModel(this.repository, {required this.pick}) {
    _access = repository.accessChanges.listen((allowed) {
      if (!allowed) invalidate();
    });
  }
  final ReceiptRepository repository;
  final Future<ReceiptImage?> Function() pick;
  StreamSubscription<bool>? _access;
  bool active = true, loading = true, busy = false;
  ExpenseReceipt? receipt;
  Uint8List? image;
  String? error;
  Future<void> load() async {
    if (!active || busy) return;
    loading = true;
    error = null;
    _notify();
    try {
      final next = await repository.load();
      if (!active) return;
      if (next?.uploadID != receipt?.uploadID ||
          next?.status != ReceiptStatus.ready) {
        image = null;
      }
      receipt = next;
    } catch (e) {
      if (active) {
        error = _message(e);
        image = null;
      }
    } finally {
      if (active) {
        loading = false;
        _notify();
      }
    }
  }

  Future<void> add() => _operation(() async {
    final selected = await pick();
    if (!active || selected == null) return;
    await repository.attach(selected);
  });
  Future<void> recover() => _operation(() async {
    final current = receipt;
    if (current != null) await repository.recover(current);
  });
  Future<void> remove() => _operation(() async {
    final current = receipt;
    if (current != null) await repository.remove(current);
  });
  Future<void> open() => _operation(() async {
    final current = receipt;
    if (current == null || current.status != ReceiptStatus.ready) return;
    // Re-authorize even a cached preview; no persistent or cross-account image cache.
    final fresh = await repository.load();
    if (!active) return;
    if (fresh?.uploadID != current.uploadID ||
        fresh?.status != ReceiptStatus.ready) {
      image = null;
      throw const ReceiptFailure('Belge değişti. Yenileyip yeniden aç.');
    }
    if (image == null) {
      final bytes = await repository.download(current);
      if (active) image = bytes;
    }
  }, reload: false);
  Future<void> _operation(
    Future<void> Function() action, {
    bool reload = true,
  }) async {
    if (!active || busy || loading) return;
    busy = true;
    error = null;
    _notify();
    try {
      await action();
    } catch (e) {
      if (active) {
        error = _message(e);
        image = null;
      }
    } finally {
      if (active) {
        busy = false;
        final operationError = error;
        if (reload && operationError == null) await load();
        if (active) {
          error = operationError ?? error;
          _notify();
        }
      }
    }
  }

  String _message(Object e) => e is ReceiptFailure
      ? e.message
      : 'Belge işlemi doğrulanamadı. Bağlantını kontrol edip yeniden dene.';
  void _notify() {
    if (active) notifyListeners();
  }

  void hideImage() {
    if (!active) return;
    image = null;
    _notify();
  }

  void invalidate() {
    if (!active) return;
    image = null;
    receipt = null;
    active = false;
    repository.close();
    notifyListeners();
  }

  @override
  void dispose() {
    active = false;
    image = null;
    _access?.cancel();
    repository.close();
    super.dispose();
  }
}
