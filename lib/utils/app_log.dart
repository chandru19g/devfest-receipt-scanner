import 'package:flutter/foundation.dart';

/// A tiny logger for the app.
///
/// Every line looks like `[Tag] message` and shows up in the `flutter run`
/// terminal, the IDE debug console and, on web, the browser console.
/// Search for a tag (for example `[Gemini]`) to follow one part of the app.
abstract final class AppLog {
  /// Normal events: "request sent", "answer received in 1234 ms".
  static void info(String tag, String message) => debugPrint('[$tag] $message');

  /// Something went wrong, but the app expected it and handled it.
  static void warning(String tag, String message, [Object? error]) {
    debugPrint('[$tag] WARNING: $message');
    if (error != null) _printError(tag, error);
  }

  /// A real failure. Prints the raw error and where it happened.
  static void error(
    String tag,
    String message,
    Object error, [
    StackTrace? stackTrace,
  ]) {
    debugPrint('[$tag] ERROR: $message');
    _printError(tag, error);
    if (stackTrace != null) {
      debugPrintStack(
        label: '[$tag] stack trace',
        stackTrace: stackTrace,
        maxFrames: 12,
      );
    }
  }

  static void _printError(String tag, Object error) {
    debugPrint('[$tag]   ${error.runtimeType}: $error');
  }
}
