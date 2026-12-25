// P-EV-41.1: immutable access grant, not a copy of mutable household records.
class HomeArchive {
  HomeArchive({
    required this.homeID,
    required this.name,
    required this.reader,
    required this.createdAt,
    required this.archivedAt,
  });
  final String homeID, name, reader;
  final DateTime createdAt, archivedAt;
  static HomeArchive decode(Map<String, dynamic> d, String id, String uid) {
    if (d.length != 8 ||
        d['homeID'] != id ||
        id.isEmpty ||
        id.contains('/') ||
        d['authorizedReaderUID'] != uid ||
        d['archivedBy'] != uid ||
        d['reason'] != 'lastMember' ||
        d['schemaVersion'] is! int ||
        d['schemaVersion'] != 1 ||
        d['name'] is! String ||
        (d['name'] as String).trim().isEmpty ||
        d['createdAt'] is! DateTime ||
        d['archivedAt'] is! DateTime) {
      throw const FormatException('Arşiv kaydı güvenle okunamadı.');
    }
    return HomeArchive(
      homeID: id,
      name: d['name'],
      reader: uid,
      createdAt: d['createdAt'],
      archivedAt: d['archivedAt'],
    );
  }
}

class ArchiveEntry {
  const ArchiveEntry(this.title, this.details, {this.expenseID});
  final String? expenseID;
  final String title;
  final List<String> details;
}

enum ArchiveSection {
  tasks,
  completions,
  shopping,
  expenses,
  templates,
  transfers,
}

abstract interface class HomeArchiveRepository {
  Future<List<HomeArchive>> list();
  Future<HomeArchive> archive(String homeID);
  Future<List<ArchiveEntry>> records(
    HomeArchive archive,
    ArchiveSection section,
  );
  void close();
}
