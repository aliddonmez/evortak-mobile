import 'package:flutter/foundation.dart';

import '../../household/domain/household.dart';
import '../domain/home_archive.dart';

class HomeArchiveViewModel extends ChangeNotifier {
  HomeArchiveViewModel(this.repository);
  final HomeArchiveRepository repository;
  bool active = true, busy = false;
  int _epoch = 0;
  String? error;
  List<HomeArchive> archives = [];
  List<ArchiveEntry> entries = [];
  HomeArchive? selected;
  ArchiveSection section = ArchiveSection.tasks;
  Future<bool> archiveHome(String id) async {
    if (!active || busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository.archive(id);
      return active;
    } catch (e) {
      if (active) error = _message(e);
      return false;
    } finally {
      if (active) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> load() async {
    if (!active) return;
    final epoch = ++_epoch;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final result = await repository.list();
      if (active && epoch == _epoch) {
        archives = result;
      }
    } catch (e) {
      if (active && epoch == _epoch) error = _message(e);
    } finally {
      if (active && epoch == _epoch) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> select(HomeArchive archive, ArchiveSection next) async {
    if (!active) return;
    final epoch = ++_epoch;
    selected = archive;
    section = next;
    entries = [];
    busy = true;
    error = null;
    notifyListeners();
    try {
      final result = await repository.records(archive, next);
      if (active && epoch == _epoch) entries = result;
    } catch (e) {
      if (active && epoch == _epoch) error = _message(e);
    } finally {
      if (active && epoch == _epoch) {
        busy = false;
        notifyListeners();
      }
    }
  }

  String _message(Object e) => e is HouseholdFailure
      ? e.message
      : 'Arşiv okunamadı. Bağlantını ve hesabını kontrol edip yenile.';
  @override
  void dispose() {
    active = false;
    _epoch++;
    archives = [];
    entries = [];
    selected = null;
    repository.close();
    super.dispose();
  }
}
