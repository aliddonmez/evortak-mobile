// P-EV-20.4: LOCAL DIAGNOSTIC ONLY. Use a separate debug bundle and demo emulator.
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:evortak_mobile/features/household/data/firestore_connection_recovery.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const Directionality(
      textDirection: TextDirection.ltr,
      child: Text('Local SDK diagnostic'),
    ),
  );
  if (!kDebugMode) throw StateError('Debug only');
  try {
    final app = await Firebase.initializeApp(
      name: 'offline-diagnostic',
      options: const FirebaseOptions(
        apiKey: 'A00000000000000000000000000000000000000',
        appId: '1:123456789:ios:0123456789abcdef',
        messagingSenderId: '123456789',
        projectId: 'demo-evortak-offline-sdk',
      ),
    );
    if (app.options.projectId != 'demo-evortak-offline-sdk') {
      throw StateError('Demo required');
    }
    final db = FirebaseFirestore.instanceFor(app: app);
    db.useFirestoreEmulator('127.0.0.1', 8790);
    final doc = db.collection('diagnostics').doc('offline');
    await doc.set({'stage': 0}).timeout(const Duration(seconds: 15));
    final pending = Completer<void>();
    final confirmed = Completer<void>();
    final subscription = doc.snapshots(includeMetadataChanges: true).listen((
      event,
    ) {
      if (event.data()?['stage'] != 1) return;
      if (event.metadata.hasPendingWrites && !pending.isCompleted) {
        pending.complete();
      }
      if (!event.metadata.hasPendingWrites &&
          !event.metadata.isFromCache &&
          !confirmed.isCompleted) {
        confirmed.complete();
      }
    });
    await db.disableNetwork();
    var acknowledged = false;
    final write = doc.set({'stage': 1}).then((_) {
      acknowledged = true;
    });
    await pending.future.timeout(const Duration(seconds: 15));
    if (acknowledged) {
      throw StateError('Offline write was reported acknowledged');
    }
    final first = FirestoreConnectionRecovery.restart(db);
    final second = FirestoreConnectionRecovery.restart(db);
    if (!identical(first, second)) {
      throw StateError('Recovery was not single-flight');
    }
    await first.timeout(const Duration(seconds: 15));
    await write.timeout(const Duration(seconds: 15));
    await confirmed.future.timeout(const Duration(seconds: 15));
    final server = await doc.get(const GetOptions(source: Source.server));
    if (server.data()?['stage'] != 1 || server.metadata.hasPendingWrites) {
      throw StateError('Missing server result');
    }
    await subscription.cancel();
    debugPrint(
      'EV22_NATIVE_SDK_PASS pending-then-ack single-flight server-stage-1',
    );
  } catch (error) {
    debugPrint('EV22_NATIVE_SDK_FAIL ${error.runtimeType}');
  }
}
