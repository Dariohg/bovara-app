import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Centralized logger for Bovara.
///
/// In debug mode logs go to `debugPrint` + `dart:developer` (visible in
/// DevTools). In release mode only `dart:developer` is used so messages
/// still appear in platform log viewers (logcat, Console.app) without
/// the overhead of `print`.
class AppLogger {
  AppLogger._();

  /// Log an error with optional stack trace and context tag.
  static void error(
    Object error, [
    StackTrace? stackTrace,
    String? tag,
  ]) {
    final label = tag != null ? '[$tag] ' : '';
    final message = '$label$error';

    developer.log(
      message,
      level: 1000, // SEVERE
      name: 'bovara',
      error: error,
      stackTrace: stackTrace,
    );

    if (kDebugMode) {
      debugPrint('ERROR $message');
      if (stackTrace != null) {
        debugPrint(stackTrace.toString());
      }
    }
  }

  /// Log a warning (non-critical but worth noting).
  static void warning(String message, [String? tag]) {
    final label = tag != null ? '[$tag] ' : '';
    developer.log(
      '$label$message',
      level: 900, // WARNING
      name: 'bovara',
    );
    if (kDebugMode) {
      debugPrint('WARN $label$message');
    }
  }

  /// Log informational messages (debug-only by default).
  static void info(String message, [String? tag]) {
    if (!kDebugMode) return;
    final label = tag != null ? '[$tag] ' : '';
    debugPrint('INFO $label$message');
  }

  /// Alias for [warning] with positional (scope, message) signature.
  ///
  /// Kept for backward compatibility with callers that used the legacy
  /// `AppLogger.warn(scope, message)` API.
  static void warn(String scope, String message) {
    warning(message, scope);
  }
}
