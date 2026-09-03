import 'package:flutter/foundation.dart';

class AppLogger {
  static void info(String scope, String message) {
    debugPrint('[INFO][$scope] $message');
  }

  static void warn(String scope, String message) {
    debugPrint('[WARN][$scope] $message');
  }

  static void error(
    String scope,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    final base = '[ERROR][$scope] $message';
    if (error == null) {
      debugPrint(base);
      return;
    }
    debugPrint('$base | $error');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }
}
