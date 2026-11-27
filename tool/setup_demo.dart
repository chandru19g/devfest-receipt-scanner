// Writes placeholder Firebase files so the app builds and runs in offline
// demo mode, without any Firebase project:
//
//   lib/firebase_options.dart          (all platforms)
//   ios/Runner/GoogleService-Info.plist (iOS: the Xcode project expects it)
//
//   dart run tool/setup_demo.dart          # only writes missing files
//   dart run tool/setup_demo.dart --force  # replace lib/firebase_options.dart
//
// Later, run `flutterfire configure` to replace them with your real project.
import 'dart:io';

const _optionsPath = 'lib/firebase_options.dart';
const _plistPath = 'ios/Runner/GoogleService-Info.plist';

const _optionsPlaceholder = '''
// PLACEHOLDER written by `dart run tool/setup_demo.dart`.
// The app sees the 'demo-not-configured' project ID, skips Firebase and runs
// in offline demo mode. Run `flutterfire configure` to use your real project.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'demo',
    appId: 'demo',
    messagingSenderId: 'demo',
    projectId: 'demo-not-configured',
  );
}
''';

// The Xcode project lists this file, so iOS builds fail without it. Its root
// is an empty array, not a dictionary, so the Firebase iOS SDK treats it as
// "no config" and doesn't try to start (a fake dictionary would crash the app).
const _plistPlaceholder = '''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<!-- PLACEHOLDER written by `dart run tool/setup_demo.dart`. -->
<plist version="1.0">
<array/>
</plist>
''';

void main(List<String> args) {
  if (!Directory('lib').existsSync()) {
    stderr.writeln('Run this from the project folder (where pubspec.yaml is).');
    exit(1);
  }
  _writeOptions(force: args.contains('--force'));
  _writePlist();
}

void _writeOptions({required bool force}) {
  final file = File(_optionsPath);
  if (file.existsSync() && !force) {
    final isPlaceholder = file.readAsStringSync().contains(
      'demo-not-configured',
    );
    stdout.writeln(
      isPlaceholder
          ? '$_optionsPath is already the demo placeholder. Nothing to do.'
          : '$_optionsPath already has your real Firebase config. Keeping it.\n'
                '(Use --force to replace it with the demo placeholder.)',
    );
    return;
  }
  file.writeAsStringSync(_optionsPlaceholder);
  stdout.writeln(
    'Wrote placeholder $_optionsPath.\n'
    'The app will run in offline demo mode. Try: flutter run -d chrome',
  );
}

void _writePlist() {
  final file = File(_plistPath);
  // Never replace a real plist from `flutterfire configure`.
  if (file.existsSync() || !Directory('ios/Runner').existsSync()) return;
  file.writeAsStringSync(_plistPlaceholder);
  stdout.writeln('Wrote placeholder $_plistPath (needed for iOS builds).');
}
