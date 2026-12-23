import 'package:cloud_firestore/cloud_firestore.dart';

import '../../household/data/firestore_household_context.dart';
import '../domain/notification_models.dart';
import '../domain/notification_repository.dart';

// P-EV-36.2: reusable wire shape inside the source's existing atomic writer.
void addNotification(
  void Function(DocumentReference<Map<String, dynamic>>, Map<String, dynamic>)
  write,
  FirestoreHouseholdContext context,
  NotificationIntent intent,
) {
  write(
    context.database
        .collection('users')
        .doc(intent.recipient)
        .collection('notifications')
        .doc(intent.id),
    {...intent.data, 'createdAt': FieldValue.serverTimestamp()},
  );
}

class FirestoreNotificationRepository implements NotificationRepository {
  FirestoreNotificationRepository(this.context);
  final FirestoreHouseholdContext context;
  bool _closed = false;
  DocumentReference<Map<String, dynamic>> get _user =>
      context.database.collection('users').doc(context.userId);
  DocumentReference<Map<String, dynamic>> get _prefs =>
      _user.collection('notificationPreferences').doc('current');
  CollectionReference<Map<String, dynamic>> get _items =>
      _user.collection('notifications');
  Query<Map<String, dynamic>> get _first =>
      _items.orderBy('createdAt', descending: true).limit(50);
  void check() {
    if (_closed) throw StateError('Bildirim hesabı değişti.');
    context.checkIdentity();
  }

  Map<String, dynamic> dates(Map<String, dynamic> d) {
    final r = Map<String, dynamic>.from(d);
    for (final k in ['createdAt', 'readAt', 'hiddenAt', 'updatedAt']) {
      if (r[k] is Timestamp) r[k] = (r[k] as Timestamp).toDate();
    }
    return r;
  }

  InboxPage decode(QuerySnapshot<Map<String, dynamic>> s) {
    check();
    return InboxPage(
      s.docs.map((d) {
        final data = dates(d.data());
        if (data['id'] != d.id) {
          throw const FormatException('Bildirim kimliği okunamadı.');
        }
        return InboxNotification.decode(
          data,
          context.userId,
          pending: s.metadata.hasPendingWrites,
        );
      }).toList(),
      fromCache: s.metadata.isFromCache,
      pending: s.metadata.hasPendingWrites,
      hasMore: s.docs.length == 50,
    );
  }

  @override
  Stream<NotificationPreferences> watchPreferences() => _prefs
      .snapshots(includeMetadataChanges: true)
      .where((s) => !s.metadata.hasPendingWrites)
      .map((s) {
        check();
        return NotificationPreferences.decode(
          s.data() == null ? null : dates(s.data()!),
          context.userId,
        );
      });
  @override
  Stream<InboxPage> watchInbox() =>
      _first.snapshots(includeMetadataChanges: true).map(decode);
  @override
  Future<InboxPage> loadPage({String? afterId}) => context.run(() async {
    check();
    Query<Map<String, dynamic>> q = _first;
    if (afterId != null) {
      final cursor = await _items
          .doc(afterId)
          .get(const GetOptions(source: Source.server));
      if (!cursor.exists) {
        throw const FormatException('Bildirim sayfasını yenile.');
      }
      q = q.startAfterDocument(cursor);
    }
    final s = await q.get(const GetOptions(source: Source.server));
    check();
    return decode(s);
  });
  @override
  Future<void> savePreferences(NotificationPreferences value) =>
      context.run(() async {
        check();
        await context.database.runTransaction((tx) async {
          check();
          final doc = await tx.get(_prefs);
          final current = NotificationPreferences.decode(
            doc.data() == null ? null : dates(doc.data()!),
            context.userId,
          );
          if (current.revision != value.revision) {
            throw const FormatException(
              'Tercihler başka cihazda değişti. Yenileyip tekrar dene.',
            );
          }
          tx.set(_prefs, {
            'uid': context.userId,
            'schemaVersion': 1,
            'revision': current.revision + 1,
            ...value.values,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        });
        check();
      });
  @override
  Future<void> markRead(String id) => context.run(() async {
    check();
    await context.database.runTransaction((tx) async {
      check();
      final s = await tx.get(_items.doc(id));
      if (!s.exists) throw const FormatException('Bildirim bulunamadı.');
      if (s.data()!['readAt'] == null) {
        tx.update(s.reference, {'readAt': FieldValue.serverTimestamp()});
      }
    });
    check();
  });
  @override
  Future<void> setHidden(String id, bool hidden) => context.run(() async {
    check();
    await _items.doc(id).update({
      'hiddenAt': hidden ? FieldValue.serverTimestamp() : null,
    });
    check();
  });
  @override
  Future<void> verifyHome(String homeId) => context.run(() async {
    check();
    final m = await context.membership.get(
      const GetOptions(source: Source.server),
    );
    if (m.data()?['householdID'] != homeId) {
      throw const FormatException('Bu eve erişimin yok.');
    }
    context.decodeHome(
      await context.home(homeId).get(const GetOptions(source: Source.server)),
    );
    check();
  });
  @override
  void close() {
    _closed = true;
  }
}
