import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/data/json_file_repository.dart';
import '../features/account/application/account_view_model.dart';
import '../features/shopping/application/shopping_view_model.dart';
import '../features/shopping/domain/shopping_item.dart';
import '../features/tasks/application/task_view_model.dart';
import '../features/tasks/domain/home_task.dart';

class PersonalModels {
  PersonalModels({required this.tasks, required this.shopping});
  final TaskViewModel tasks;
  final ShoppingViewModel shopping;
  Future<void>? _loading;
  Future<void> load() =>
      _loading ??= Future.wait([tasks.load(), shopping.load()])
          .then<void>((_) {})
          .whenComplete(() => _loading = null);
  void dispose() {
    tasks.dispose();
    shopping.dispose();
  }
}

typedef PersonalModelsFactory = PersonalModels Function(String? userId);

class LocalPersonalModels {
  LocalPersonalModels(this.root);
  final Directory root;
  PersonalModels call(String? userId) {
    final scope = userId == null
        ? 'guest'
        : 'accounts/${base64Url.encode(utf8.encode(userId)).replaceAll('=', '')}';
    final directory = '${root.path}/$scope';
    return PersonalModels(
      tasks: TaskViewModel(
        JsonFileRepository<HomeTask>(
          file: File('$directory/tasks-v1.json'),
          decode: HomeTask.fromJson,
          encode: (value) => value.toJson(),
        ),
      ),
      shopping: ShoppingViewModel(
        JsonFileRepository<ShoppingItem>(
          file: File('$directory/shopping-v1.json'),
          decode: ShoppingItem.fromJson,
          encode: (value) => value.toJson(),
        ),
      ),
    );
  }
}

/// Replaces the complete presentation scope before any new account read awaits.
class PersonalWorkspace extends ChangeNotifier {
  PersonalWorkspace(this.account, this.factory) {
    account.addListener(_sync);
    _sync();
  }
  final AccountViewModel account;
  final PersonalModelsFactory factory;
  PersonalModels? models;
  String? scopeKey;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    if (!account.ready) {
      final old = models;
      models = null;
      scopeKey = null;
      if (old != null) {
        notifyListeners();
        old.dispose();
      }
      return;
    }
    final id = account.account?.id;
    final key = id == null ? 'guest' : 'account:$id';
    if (key == scopeKey) return;
    final old = models;
    models = factory(id);
    scopeKey = key;
    notifyListeners();
    old?.dispose();
    models!.load();
  }

  @override
  void dispose() {
    _disposed = true;
    account.removeListener(_sync);
    models?.dispose();
    super.dispose();
  }
}
