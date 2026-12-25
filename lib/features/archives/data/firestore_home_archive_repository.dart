import '../../receipts/domain/expense_receipt.dart';
import '../../receipts/data/firebase_receipt_repository.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../household/data/firestore_household_context.dart';
import '../../household/domain/household.dart';
import '../../expenses/domain/finance_lifecycle.dart';
import '../../expenses/domain/expense_split.dart';
import '../domain/home_archive.dart';

// P-EV-41.2/3: archive access and closure are one transaction; no source mutation API.
class FirestoreHomeArchiveRepository
    implements HomeArchiveRepository, ArchiveReceiptSource {
  @override
  ReceiptRepository archiveReceiptRepository(String homeID, String expenseID) {
    check();
    return FirebaseReceiptRepository(
      context,
      homeID,
      expenseID,
      readOnly: true,
    );
  }

  FirestoreHomeArchiveRepository(this.context);
  final FirestoreHouseholdContext context;
  bool _closed = false;
  static const server = GetOptions(source: Source.server);
  CollectionReference<Map<String, dynamic>> get _archives =>
      context.database.collection('householdArchives');
  void check() {
    if (_closed) throw const HouseholdFailure('Arşiv alanı değişti.');
    context.checkIdentity();
  }

  HomeArchive decode(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = Map<String, dynamic>.from(doc.data() ?? {});
    for (final k in ['createdAt', 'archivedAt']) {
      if (d[k] is Timestamp) d[k] = (d[k] as Timestamp).toDate();
    }
    return HomeArchive.decode(d, doc.id, context.userId);
  }

  @override
  Future<List<HomeArchive>> list() => context.run(() async {
    check();
    final s = await _archives
        .where('authorizedReaderUID', isEqualTo: context.userId)
        .get(server);
    check();
    return s.docs.map(decode).toList()
      ..sort((a, b) => b.archivedAt.compareTo(a.archivedAt));
  });
  @override
  Future<HomeArchive> archive(String homeID) => context.run(() async {
    check();
    final ref = context.home(homeID);
    final ar = _archives.doc(homeID);
    await context.database.runTransaction(
      (tx) async {
        check();
        final old = await tx.get(ar);
        if (old.exists) {
          decode(old);
          return;
        }
        final h = await tx.get(ref);
        final membership = await tx.get(context.membership);
        final guard = await tx.get(ref.collection('finance').doc('state'));
        final house = context.decodeHome(h);
        if (house.ownerId != context.userId ||
            house.memberIds.length != 1 ||
            house.memberIds.single != context.userId ||
            membership.data()?['householdID'] != homeID) {
          throw const HouseholdFailure(
            'Evi yalnız evde kalan son yönetici arşivleyebilir.',
          );
        }
        if (guard.exists) {
          final counts = (guard.data()!['counts'] as Map).cast<String, int>();
          if (counts.values.any((v) => v != 0)) {
            throw const HouseholdFailure(
              'Açık borç, alacak veya bekleyen ödeme düzeltmesi var. Önce hesaplaşın.',
            );
          }
        }
        tx.set(ar, {
          'homeID': homeID,
          'name': house.name,
          'archivedBy': context.userId,
          'authorizedReaderUID': context.userId,
          'reason': 'lastMember',
          'schemaVersion': 1,
          'createdAt': h.data()!['createdAt'],
          'archivedAt': FieldValue.serverTimestamp(),
        });
        tx.update(ref, {'deletedAt': FieldValue.serverTimestamp()});
        tx.delete(context.membership);
      },
      timeout: const Duration(seconds: 12),
      maxAttempts: 2,
    );
    check();
    return decode(await ar.get(server));
  });
  String text(Map<String, dynamic> d, String k) =>
      d[k] is String && (d[k] as String).isNotEmpty ? d[k] : 'Belirtilmemiş';
  String date(dynamic value) => value is Timestamp
      ? value.toDate().toLocal().toString()
      : value is int
      ? DateTime.fromMillisecondsSinceEpoch(value).toLocal().toString()
      : 'Kayıtta tarih yok';
  String status(dynamic s) =>
      {
        'pending': 'Bekliyor',
        'approved': 'Onaylandı',
        'rejected': 'Reddedildi',
        'withdrawn': 'Geri çekildi',
        'reversed': 'Geri alındı',
        'accepted': 'Kabul edildi',
        'cancelled': 'İptal edildi',
      }[s] ??
      'Kayıttaki durum: $s';
  @override
  Future<List<ArchiveEntry>> records(
    HomeArchive archive,
    ArchiveSection section,
  ) => context.run(() async {
    check();
    decode(await _archives.doc(archive.homeID).get(server));
    const paths = {
      ArchiveSection.tasks: 'tasks',
      ArchiveSection.completions: 'taskCompletions',
      ArchiveSection.shopping: 'shopping',
      ArchiveSection.expenses: 'expenses',
      ArchiveSection.templates: 'billTemplates',
      ArchiveSection.transfers: 'adminTransfers',
    };
    final source = context.home(archive.homeID).collection(paths[section]!);
    final docs = await source.get(server);
    final profiles = await context
        .home(archive.homeID)
        .collection('members')
        .get(server);
    final names = {
      for (final p in profiles.docs) p.id: p.data()['displayName'] as String,
    };
    String alias(dynamic uid) =>
        uid == null ? 'Kimse' : names[uid] ?? 'Eski ev üyesi (adı saklanmamış)';
    final entries = <ArchiveEntry>[];
    for (final doc in docs.docs.where((d) => d.id != '_state')) {
      check();
      final d = doc.data();
      final lines = <String>[];
      String title;
      if (section == ArchiveSection.expenses) {
        final payments = <String, Map<String, dynamic>>{};
        if (d['schemaVersion'] == 2) {
          final ps = await doc.reference
              .collection('financePayments')
              .get(server);
          for (final p in ps.docs) {
            payments[p.id] = CanonicalPayment(p.data()).payment;
          }
        }
        final r = FinanceV2Codec.hydrate(d, payments);
        title = r.title;
        lines.addAll([
          r.draft
              ? 'Tutar girilmemiş taslak'
              : TryMoney.fromMinor(r.total).label,
          'Ödeyen: ${r.name(r.payer)}',
          r.cancelled
              ? 'İptal edildi'
              : r.paid
              ? 'Kuruma ödendi'
              : 'Kuruma ödenmemiş',
        ]);
        if (r.due != null) {
          lines.add('Vade: ${r.due!.day}.${r.due!.month}.${r.due!.year}');
        }
        if (r.monthly) lines.add('Aylık fatura dönemi');
        for (final uid in r.participants) {
          lines.add(
            '${r.name(uid)} payı: ${TryMoney.fromMinor(r.amounts('shares')[uid]!).label}',
          );
        }
        for (final p in r.payments) {
          lines.add(
            '${r.name(p.debtorId)} → ${r.name(p.creditorId)}: ${p.amount.label} · ${status(p.status.name)}',
          );
        }
        if (d['schemaVersion'] == 2) {
          final cs = await doc.reference
              .collection('paymentCorrections')
              .get(server);
          for (final c in cs.docs) {
            final correction = PaymentCorrection(c.data());
            lines.add(
              'Düzeltme: ${r.name(correction.data['requester'])} → ${r.name(correction.data['counterparty'])} · ${status(correction.data['status'])}',
            );
          }
        }
        for (final e in r.history) {
          lines.add(
            '${r.name(e['actor'])} · ${_kind(e['kind'])} · ${date(e['at'])}',
          );
        }
      } else {
        if (section != ArchiveSection.templates &&
            section != ArchiveSection.transfers &&
            section != ArchiveSection.shopping &&
            d['title'] is! String) {
          throw const FormatException('Arşivdeki kaynak kaydı okunamadı.');
        }
        title = text(d, 'title');
        if (section == ArchiveSection.tasks) {
          lines.add(d['done'] == true ? 'Tamamlandı' : 'Tamamlanmamış');
          lines.add('Sorumlu: ${alias(d['assignedTo'])}');
          lines.add('Üstlenen: ${alias(d['claimedBy'])}');
          if (d['dueAt'] != null) lines.add('Vade: ${date(d['dueAt'])}');
        }
        if (section == ArchiveSection.shopping) {
          if (d['name'] is! String || d['quantity'] is! String) {
            throw const FormatException('Alışveriş geçmişi okunamadı.');
          }
          title = text(d, 'name');
          lines.add('Miktar: ${d['quantity']}');
          lines.add(
            d['purchased'] == true || d['bought'] == true
                ? 'Alındı'
                : 'Kayıttaki ürün',
          );
        }
        if (section == ArchiveSection.completions) {
          lines.add(
            'Yapan: ${d['completedByName'] ?? alias(d['completedBy'])}',
          );
          lines.add('O zamanki sorumlu: ${alias(d['assignedTo'])}');
          lines.add('Tamamlanma: ${date(d['completedAt'])}');
          if (d['undoneAt'] != null) {
            lines.add('Geri alındı: ${date(d['undoneAt'])}');
          }
        }
        if (section == ArchiveSection.templates) {
          final t = BillTemplate(d);
          title = t.title;
          lines.add(t.active ? 'Kapanışta devam ediyordu' : 'Durdurulmuş');
          lines.add('Asıl vade günü: ${t.anchor}');
          lines.add('Ödeyen: ${alias(t.payer)}');
        }
        if (section == ArchiveSection.transfers) {
          title = 'Yönetici devri';
          lines.add(status(d['status']));
          lines.add(date(d['decidedAt'] ?? d['createdAt']));
        }
      }
      entries.add(
        ArchiveEntry(
          title,
          List.unmodifiable(lines),
          expenseID: section == ArchiveSection.expenses ? doc.id : null,
        ),
      );
    }
    check();
    return List.unmodifiable(entries);
  });
  String _kind(String s) =>
      {
        'create': 'Gider oluşturuldu',
        'edit': 'Gider düzenlendi',
        'cancel': 'Gider iptal edildi',
        'report': 'Ödeme bildirildi',
        'approve': 'Ödeme onaylandı',
        'reject': 'Ödeme reddedildi',
        'withdraw': 'Bildirim geri çekildi',
        'requestReversal': 'Düzeltme istendi',
        'acceptReversal': 'Düzeltme kabul edildi',
        'rejectReversal': 'Düzeltme reddedildi',
        'billPaid': 'Kuruma ödendi',
        'prepare': 'Yeni dönem hazırlandı',
      }[s] ??
      s;
  @override
  void close() {
    _closed = true;
  }
}
