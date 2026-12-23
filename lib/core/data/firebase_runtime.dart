import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// SDK setup only; it does not prove network access or authorize a user.
Future<void> initializeFirebase() async {
  const expectedProject = 'evortak-flutter';
  final options = DefaultFirebaseOptions.currentPlatform;
  if (options.projectId != expectedProject) {
    throw StateError('Unexpected Firebase project configuration.');
  }
  final app = await Firebase.initializeApp(options: options);
  if (app.options.projectId != expectedProject) {
    throw StateError('Unexpected initialized Firebase project.');
  }
  debugPrint('EvOrtak: Firebase Core ready for evortak-flutter.');
}
