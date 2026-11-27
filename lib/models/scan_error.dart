import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

enum ScanErrorType {
  notAReceipt,
  unreadable,
  network,
  quota,
  blocked,
  notImplemented,
  unknown,
}

/// What the error view offers as its main button.
enum ScanErrorAction { pickAnother, retry, switchToDemoAndRetry }

/// A friendly, typed error the UI knows how to show.
class ScanError extends Equatable implements Exception {
  const ScanError(this.type, {this.details});

  /// "Complete step N to unlock this", shown instead of a crash.
  const ScanError.notImplemented(String this.details)
    : type = ScanErrorType.notImplemented;

  final ScanErrorType type;

  /// Extra technical text (shown small, for debugging).
  final String? details;

  String get message => switch (type) {
    ScanErrorType.notAReceipt => "That doesn't look like a receipt.",
    ScanErrorType.unreadable => "We couldn't read this receipt.",
    ScanErrorType.network => "Can't reach Gemini right now.",
    ScanErrorType.quota => 'Gemini is busy (free-tier limit reached).',
    ScanErrorType.blocked => 'Gemini declined to read this image.',
    ScanErrorType.notImplemented => 'Not built yet!',
    ScanErrorType.unknown => 'Something went wrong.',
  };

  String get suggestion => switch (type) {
    ScanErrorType.notAReceipt => 'Try a photo of a bill or receipt.',
    ScanErrorType.unreadable => 'Try a clearer, flatter, well-lit photo.',
    ScanErrorType.network => 'Switch on demo mode to keep going.',
    ScanErrorType.quota => 'Wait a minute, or switch on demo mode.',
    ScanErrorType.blocked => 'Try a different photo.',
    ScanErrorType.notImplemented => details ?? '',
    ScanErrorType.unknown => 'Try again, or switch on demo mode.',
  };

  ScanErrorAction get action => switch (type) {
    ScanErrorType.network ||
    ScanErrorType.quota ||
    ScanErrorType.unknown => ScanErrorAction.switchToDemoAndRetry,
    ScanErrorType.notImplemented => ScanErrorAction.retry,
    _ => ScanErrorAction.pickAnother,
  };

  /// Maps anything thrown while talking to Gemini to a friendly [ScanError].
  static ScanError fromException(Object error) {
    if (error is ScanError) return error;
    final text = error.toString();
    final lower = text.toLowerCase();

    if (error is TimeoutException) {
      return ScanError(ScanErrorType.network, details: 'Timed out: $text');
    }
    if (error is QuotaExceeded ||
        lower.contains('429') ||
        lower.contains('resource_exhausted') ||
        lower.contains('quota')) {
      return ScanError(ScanErrorType.quota, details: text);
    }
    if (lower.contains('blocked') || lower.contains('safety')) {
      return ScanError(ScanErrorType.blocked, details: text);
    }
    if (error is FirebaseException && error.code == 'no-app') {
      return const ScanError(
        ScanErrorType.unknown,
        details:
            'Firebase is not initialized. Did you finish step 1 in '
            'main.dart (Firebase.initializeApp)?',
      );
    }
    if (error is ServiceApiNotEnabled) {
      return ScanError(
        ScanErrorType.unknown,
        details:
            'Firebase AI Logic is not enabled for this project. '
            'See TROUBLESHOOTING.md. ($text)',
      );
    }
    if (lower.contains('app check') ||
        lower.contains('appcheck') ||
        lower.contains('app attestation')) {
      return ScanError(
        ScanErrorType.unknown,
        details:
            'App Check could not get a token. Register your debug token '
            '(TROUBLESHOOTING.md). ($text)',
      );
    }
    const networkHints = [
      'socketexception',
      'clientexception',
      'failed host lookup',
      'network',
      'connection',
      'xmlhttprequest',
      'failed to fetch',
    ];
    if (networkHints.any(lower.contains)) {
      return ScanError(ScanErrorType.network, details: text);
    }
    return ScanError(ScanErrorType.unknown, details: text);
  }

  @override
  List<Object?> get props => [type, details];
}
