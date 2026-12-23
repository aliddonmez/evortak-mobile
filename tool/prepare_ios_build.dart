import 'dart:io';

/// Keep generated frameworks outside cloud-synced folders on macOS.
/// Sources remain in the canonical project. Existing output is moved, not deleted.
Future<void> main() async {
  if (!Platform.isMacOS) {
    stdout.writeln('Bu yardımcı yalnız macOS iOS derlemeleri içindir.');
    return;
  }
  final root = File.fromUri(Platform.script).parent.parent;
  final path = '${root.path}/build';
  final kind = await FileSystemEntity.type(path, followLinks: false);
  if (kind == FileSystemEntityType.link) {
    final destination = await Link(path).target();
    if (!destination.startsWith('/')) {
      throw StateError('Mevcut göreli build bağlantısı değiştirilmedi.');
    }
    final systemTemporary = await Directory.systemTemp.resolveSymbolicLinks();
    final parent = await Directory(destination).parent.resolveSymbolicLinks();
    if (parent != systemTemporary && parent != '/private/tmp') {
      throw StateError(
        'Mevcut build bağlantısı geçici alana ait değil; değiştirilmedi.',
      );
    }
    await Directory(destination).create(recursive: true);
    stdout.writeln('Geçici derleme alanı hazır.');
    return;
  }
  if (kind != FileSystemEntityType.notFound &&
      kind != FileSystemEntityType.directory) {
    throw StateError(
      'Build yolundaki mevcut dosya korunuyor; işlem yapılmadı.',
    );
  }
  if (kind == FileSystemEntityType.directory) {
    final backup = await Directory.systemTemp.createTemp(
      'evortak-build-onceki-',
    );
    await Directory(path).rename('${backup.path}/build');
    stdout.writeln('Önceki üretilen çıktı geçici alanda korundu.');
  }
  final output = await Directory.systemTemp.createTemp('evortak-build-');
  await Link(path).create(output.path);
  stdout.writeln('Build çıktısı yerel geçici alana yönlendirildi.');
}
