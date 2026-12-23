import 'notification_models.dart';

abstract interface class NotificationRepository {
  Stream<NotificationPreferences> watchPreferences();
  Stream<InboxPage> watchInbox();
  Future<InboxPage> loadPage({String? afterId});
  Future<void> savePreferences(NotificationPreferences value);
  Future<void> markRead(String id);
  Future<void> setHidden(String id, bool hidden);
  Future<void> verifyHome(String homeId);
  void close();
}
