import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'config/ai_config.dart';
import 'config/firebase_status.dart';
import 'firebase_options.dart';
import 'utils/app_log.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  logUncaughtErrors();

  // No real Firebase config (tool/setup_demo.dart was used)? Then we skip
  // Firebase completely and the app runs in demo mode.
  final firebaseConfigured = hasRealFirebaseConfig();
  if (firebaseConfigured) {
    try {
      await setUpFirebase();
      logFirebaseStatus();
    } catch (error, stackTrace) {
      AppLog.error('Firebase', 'Setup failed', error, stackTrace);
    }
  } else {
    AppLog.warning(
      'Firebase',
      'No real config in lib/firebase_options.dart, running in demo mode. '
          'Run `flutterfire configure` to use Gemini.',
    );
  }

  runApp(ReceiptScannerApp(firebaseConfigured: firebaseConfigured));
}

/// Connects the app to your Firebase project.
Future<void> setUpFirebase() async {
  // Step 1: connect to Firebase, using the config from `flutterfire configure`.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // App Check stays off unless you set useAppCheck in lib/config/ai_config.dart.
  // Web also needs a reCAPTCHA Enterprise site key.
  if (!useAppCheck || (kIsWeb && recaptchaEnterpriseSiteKey.isEmpty)) return;

  // Step 4: App Check proves requests come from your app, not a stolen key.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: const AndroidDebugProvider(),
    providerApple: const AppleDebugProvider(),
    providerWeb: kIsWeb
        ? ReCaptchaEnterpriseProvider(recaptchaEnterpriseSiteKey)
        : null,
  );
}

/// Says in the logs whether Firebase and App Check are set up.
void logFirebaseStatus() {
  if (Firebase.apps.isEmpty) {
    AppLog.warning(
      'Firebase',
      'Not connected yet: add Firebase.initializeApp (step 1, main.dart).',
    );
    return;
  }
  AppLog.info('Firebase', 'Connected to ${Firebase.app().options.projectId}');
  if (!useAppCheck) {
    AppLog.info('AppCheck', 'Off (useAppCheck is false in ai_config.dart)');
  } else if (kIsWeb && recaptchaEnterpriseSiteKey.isEmpty) {
    AppLog.warning('AppCheck', 'Off on web: no reCAPTCHA site key set');
  } else {
    AppLog.info(
      'AppCheck',
      'On. If Gemini calls fail, register the debug token from these logs '
          'in the Firebase console (App Check > Apps > Manage debug tokens).',
    );
  }
}

/// Logs errors nobody caught, so they show up next to the other logs.
void logUncaughtErrors() {
  final presentError = FlutterError.onError;
  FlutterError.onError = (details) {
    // Flutter prints the full details and stack trace right after this line.
    AppLog.warning('Flutter', details.exceptionAsString());
    presentError?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLog.error('Uncaught', 'Unhandled async error', error, stackTrace);
    return true;
  };
}
