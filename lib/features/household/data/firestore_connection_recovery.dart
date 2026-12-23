import 'package:cloud_firestore/cloud_firestore.dart';

// P-EV-20.2: one reset per database; always re-enable without clearing storage.
class FirestoreConnectionRecovery {
  static final _flights = Expando<Future<void>>();
  static Future<void> restart(FirebaseFirestore database) =>
      _flights[database] ??= _restart(database);
  static Future<void> _restart(FirebaseFirestore database) async {
    try {
      try {
        await database.disableNetwork();
      } finally {
        await database.enableNetwork();
      }
    } finally {
      _flights[database] = null;
    }
  }
}
