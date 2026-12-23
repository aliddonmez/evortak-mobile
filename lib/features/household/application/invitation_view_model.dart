import 'package:flutter/foundation.dart';

import '../domain/household.dart';
import '../domain/household_repository.dart';

// P-EV-15.3/5: no implicit acceptance, persistent tokens or cross-account results.
class InvitationViewModel extends ChangeNotifier {
  InvitationViewModel({
    required this.repository,
    required this.verified,
    this.actions,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;
  final InvitationRepository repository;
  final InvitationActions? actions;
  final bool Function() verified;
  final DateTime Function() now;
  List<HouseholdInvitation> invitations = const [];
  HouseholdInvitation? preview;
  bool busy = false;
  bool joined = false;
  String? error;
  String? message;
  bool _disposed = false;
  int _previewEpoch = 0;
  int _homeEpoch = 0;
  int _operationEpoch = 0;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void clearPreview() {
    if (_disposed) return;
    _previewEpoch++;
    preview = null;
    joined = false;
    error = null;
    message = null;
    _notify();
  }

  Future<bool> _perform(Future<void> Function(int ticket) operation) async {
    if (_disposed || busy) return false;
    if (!verified()) {
      error = 'Davet işlemleri için giriş yapıp e-postanı doğrula.';
      _notify();
      return false;
    }
    final ticket = _homeEpoch;
    final operationId = ++_operationEpoch;
    busy = true;
    error = null;
    message = null;
    _notify();
    try {
      await operation(ticket);
      return !_disposed && ticket == _homeEpoch;
    } catch (problem) {
      if (!_disposed && ticket == _homeEpoch) {
        error = problem is HouseholdFailure ? problem.message : 'Davet işlemi tamamlanamadı. Bağlantını kontrol et; katılmayı denediysen evini yenile.';
      }
      return false;
    } finally {
      if (operationId == _operationEpoch) {
        busy = false;
        _notify();
      }
    }
  }

  void clearForHome() {
    _homeEpoch++;
    _operationEpoch++;
    busy = false;
    clearPreview();
    invitations = const [];
    _notify();
  }

  Future<bool> load(String homeId) => _perform((homeTicket) async {
    final next = await repository.list(homeId);
    if (!_disposed && homeTicket == _homeEpoch) {
      invitations = List.unmodifiable(next);
    }
  });

  Future<bool> create(String homeId) => _perform((homeTicket) async {
    final value = await repository.create(homeId);
    if (!_disposed && homeTicket == _homeEpoch) {
      invitations = List.unmodifiable([
        value,
        ...invitations.where((item) => item.id != value.id),
      ]);
    }
  });

  Future<bool> inspect(String link) => _perform((homeTicket) async {
    final ticket = ++_previewEpoch;
    preview = null;
    joined = false;
    final token = InvitationLink.parse(link);
    if (token == null) {
      throw const HouseholdFailure('Geçerli bir EvOrtak davet bağlantısı gir.');
    }
    final value = await repository.preview(token);
    if (!_disposed && homeTicket == _homeEpoch && ticket == _previewEpoch) {
      if (!value.usable(now())) {
        throw const HouseholdFailure('Bu davet artık kullanılamıyor.');
      }
      preview = value;
    }
  });

  Future<bool> accept({required String expectedId}) =>
      _perform((homeTicket) async {
        final value = preview;
        if (value == null || value.id != expectedId || !value.usable(now())) {
          throw const HouseholdFailure('Daveti yeniden görüntüle.');
        }
        await repository.accept(value.id);
        if (!_disposed && homeTicket == _homeEpoch) {
          preview = null;
          joined = true;
          message = 'Eve katıldın. Kişisel kayıtların paylaşılmadı.';
        }
      });

  Future<bool> revoke(HouseholdInvitation value) =>
      _perform((homeTicket) async {
        await repository.revoke(value.id);
        if (!_disposed && homeTicket == _homeEpoch) {
          invitations = List.unmodifiable(
            invitations.where((item) => item.id != value.id),
          );
          message = 'Davet iptal edildi.';
        }
      });

  // P-EV-16.3: remove only unusable history, independently of membership.
  Future<bool> removeHistory(HouseholdInvitation value) =>
      _perform((homeTicket) async {
        if (value.usable(now())) {
          throw const HouseholdFailure('Aktif daveti önce iptal et.');
        }
        await repository.removeHistory(value.id);
        if (!_disposed && homeTicket == _homeEpoch) {
          invitations = List.unmodifiable(
            invitations.where((item) => item.id != value.id),
          );
          message = 'Davet geçmişten kaldırıldı.';
        }
      });

  Future<bool> copy(HouseholdInvitation value) => _perform((homeTicket) async {
    if (!value.usable(now()) || actions == null) {
      throw const HouseholdFailure(
        'Bu davet kopyalanamıyor. Davetleri yenile.',
      );
    }
    await actions!.copy(value.link);
    if (!_disposed && homeTicket == _homeEpoch) {
      message = 'Bağlantı kopyalandı.';
    }
  });

  Future<bool> share(HouseholdInvitation value, ShareAnchor anchor) =>
      _perform((homeTicket) async {
        if (!value.usable(now()) || actions == null) {
          throw const HouseholdFailure(
            'Bu davet paylaşılamıyor. Davetleri yenile.',
          );
        }
        await actions!.share(value.link, anchor);
        // Opening/dismissing the OS sheet is not proof of delivery to anyone.
      });

  @override
  void dispose() {
    _disposed = true;
    _previewEpoch++;
    preview = null;
    invitations = const [];
    super.dispose();
  }
}
