import 'dart:async';

// P-EV-16.1: bound UI waiting without claiming the underlying write was cancelled.
Future<T> requestWithDeadline<T>(
  Future<T> Function() operation, {
  Duration limit = const Duration(seconds: 15),
}) => Future<T>.sync(operation).timeout(limit);
