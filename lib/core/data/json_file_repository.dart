import 'dart:convert';
import 'dart:io';

import 'record_repository.dart';

/// A failed read never becomes an empty archive or enables overwriting it.
class JsonFileRepository<T> implements RecordRepository<T> {
  JsonFileRepository({
    required this.file,
    required this.decode,
    required this.encode,
  });

  final File file;
  final T Function(Map<String, dynamic>) decode;
  final Map<String, dynamic> Function(T) encode;

  @override
  Future<List<T>> load() async {
    final backup = File('${file.path}.bak');
    final source = await file.exists() ? file : backup;
    if (!await source.exists()) return [];
    final archive = jsonDecode(await source.readAsString());
    if (archive is! Map<String, dynamic> ||
        archive['version'] != 1 ||
        archive['records'] is! List) {
      throw const FormatException('Desteklenmeyen veya bozuk kayıt.');
    }
    return (archive['records'] as List).map((record) {
      if (record is! Map<String, dynamic>) {
        throw const FormatException('Bozuk kayıt.');
      }
      return decode(record);
    }).toList();
  }

  @override
  Future<void> save(List<T> records) async {
    final content = jsonEncode({
      'version': 1,
      'records': records.map(encode).toList(),
    });
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    final backup = File('${file.path}.bak');
    await temporary.writeAsString(content, flush: true);
    final hadOriginal = await file.exists();
    if (hadOriginal) await file.rename(backup.path);
    try {
      await temporary.rename(file.path);
    } catch (_) {
      if (hadOriginal && await backup.exists()) {
        await backup.rename(file.path);
      }
      rethrow;
    }
    // Cleanup failure must not report a failed save after a committed write.
    try {
      if (await backup.exists()) await backup.delete();
    } on FileSystemException catch (_) {
      // The authoritative archive is already committed.
    }
  }
}
