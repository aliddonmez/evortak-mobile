import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// P-EV-20.2: path availability is only a hint; server acknowledgement is separate.
class NativeNetworkStatus {
  static Stream<bool> watch() => defaultTargetPlatform == TargetPlatform.iOS
      ? const EventChannel('evortak/network-status')
            .receiveBroadcastStream()
            .map((value) => value == true)
            .distinct()
      : const Stream<bool>.empty();
}
