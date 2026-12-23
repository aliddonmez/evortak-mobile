import 'dart:io';

import '../../../core/data/json_file_repository.dart';
import '../domain/auth_repository.dart';

class DeviceEmailHistory implements EmailHistory {
  DeviceEmailHistory(File file)
    : _store = JsonFileRepository<String>(
        file: file,
        decode: (record) {
          final email = record['email'];
          if (email is! String) throw const FormatException('Invalid history.');
          return email;
        },
        encode: (email) => {'email': email},
      );
  final JsonFileRepository<String> _store;
  @override
  Future<List<String>> load() => _store.load();
  @override
  Future<void> save(List<String> emails) =>
      _store.save(emails.take(5).toList());
}
