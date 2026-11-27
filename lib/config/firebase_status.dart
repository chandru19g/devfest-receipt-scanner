import '../firebase_options.dart';

/// The project ID written by `dart run tool/setup_demo.dart`.
const placeholderProjectId = 'demo-not-configured';

/// True when `lib/firebase_options.dart` holds a real Firebase project for
/// this platform (from `flutterfire configure`), and not the demo placeholder.
bool hasRealFirebaseConfig() {
  try {
    return DefaultFirebaseOptions.currentPlatform.projectId !=
        placeholderProjectId;
  } on UnsupportedError {
    // flutterfire configure was run, but not for this platform.
    return false;
  }
}
