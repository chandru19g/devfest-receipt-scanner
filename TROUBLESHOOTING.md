# Troubleshooting

Start with the quick fix: **switch demo mode on** (the switch with the Wi-Fi
icon, top right). The app then replays saved Gemini answers, so you can keep
following the codelab while you sort out the problem later.

To see what went wrong, look in the terminal where `flutter run` is running.
Every Gemini call is logged with a `[Gemini]` tag, and errors in the app have
a **Technical details** section with the raw message.

- [Setup](#setup)
  - [`flutter doctor` shows errors](#flutter-doctor-shows-errors)
  - [`flutterfire: command not found`](#flutterfire-command-not-found)
  - [`flutterfire configure` fails](#flutterfire-configure-fails)
  - [`git checkout` says my changes would be overwritten](#git-checkout-says-my-changes-would-be-overwritten)
- [Gemini errors](#gemini-errors)
  - [Firebase AI Logic is not enabled](#firebase-ai-logic-is-not-enabled)
  - [App Check: 401 UNAUTHENTICATED](#app-check-401-unauthenticated)
  - [Quota: 429 / "Gemini is busy"](#quota-429--gemini-is-busy)
  - [500: "high demand"](#500-high-demand)
  - [404: model not found or "no longer available"](#404-model-not-found-or-no-longer-available)
  - ["Firebase is not initialized"](#firebase-is-not-initialized)
  - [App Check debug token (after the session)](#app-check-debug-token-after-the-session)
- [Platforms](#platforms)
  - [Web (Chrome)](#web-chrome)
  - [iOS](#ios)
  - [Android](#android)
- [Demo mode](#demo-mode)

---

## Setup

### `flutter doctor` shows errors

You only need a ✓ for **Flutter** and for **one** way to run apps. Chrome is
enough.

| Message | Fix |
|---|---|
| ✗ Android toolchain / Android Studio not installed | Fine if you use Chrome. Otherwise install Android Studio, then run `flutter doctor --android-licenses` and accept them all. |
| ✗ Xcode | Fine if you use Chrome or Android. Otherwise install Xcode from the App Store and run `sudo xcodebuild -runFirstLaunch`. |
| ✗ CocoaPods | Not needed: this project uses Swift Package Manager for iOS. |
| ✗ Chrome: cannot find Chrome executable | Install Chrome, or set `CHROME_EXECUTABLE` to the path of a Chromium-based browser. |
| ✗ Visual Studio (Windows) | Only needed for Windows desktop apps. Ignore it. |

### `flutterfire: command not found`

`dart pub global activate flutterfire_cli` installs it into a folder that may
not be on your PATH.

- **macOS / Linux:** add this line to `~/.zshrc` (or `~/.bashrc`), then open a
  new terminal:

  ```sh
  export PATH="$PATH:$HOME/.pub-cache/bin"
  ```

- **Windows:** add `%LOCALAPPDATA%\Pub\Cache\bin` to your user `Path`
  (Start > "Edit environment variables for your account"), then open a new
  terminal.

Check with `flutterfire --version`.

### `flutterfire configure` fails

| Message | Fix |
|---|---|
| "Failed to list Firebase projects" or "not logged in" | Run `firebase login` (or `firebase login --reauth`). |
| `firebase: command not found` | Install Node.js LTS, then `npm install -g firebase-tools`. |
| Mentions `xcodeproj` or a Ruby gem (macOS) | Run `gem install --user-install xcodeproj`, then try again. Or skip iOS: `--platforms=android,web`. |
| You're on Windows or Linux | Leave out iOS: `flutterfire configure --project=YOUR-PROJECT-ID --platforms=android,web` |
| It asks which platforms or apps to use | Use the defaults; answer **yes** to registering new apps. |

`flutterfire configure` only writes files git ignores
(`lib/firebase_options.dart`, `android/app/google-services.json`,
`ios/Runner/GoogleService-Info.plist`, `firebase.json`). If `git status` shows
any other changed file after it, tell a mentor.

### `git checkout` says my changes would be overwritten

Use `-f` to throw away your edits and jump to a checkpoint:

```sh
git checkout -f step-2
```

Your Firebase config files are ignored by git, so they're kept.

---

## Gemini errors

### Firebase AI Logic is not enabled

The app shows "Something went wrong" and the technical details say
**"Firebase AI Logic is not enabled for this project"**. The full message
from Firebase is:

```
Enable Firebase AI Logic in your Firebase project by visiting the Firebase
Console at https://console.firebase.google.com/project/YOUR-PROJECT-ID/ailogic
and clicking "Get started". If you enabled this API recently, wait a few
minutes for the action to propagate to our systems and then retry.
```

**Fix:** open that link, click **Get started** and choose the
**Gemini Developer API**. Wait 2–5 minutes, then try again.

### App Check: 401 UNAUTHENTICATED

The technical details mention **App Check**, and the raw error looks like:

```
"code": 401, "message": "Firebase App Check token is invalid.", "status": "UNAUTHENTICATED"
```

App Check is **enforced** for Firebase AI Logic in your project, but the app
doesn't send App Check tokens during the codelab (`useAppCheck` is `false`).
New projects can come with enforcement already on.

**Fix:**

1. In the Firebase console, open **App Check**, then the **APIs** tab.
2. Click **Firebase AI Logic**. If it says **Enforced**, switch it to
   **Monitoring** (or **Unenforced**).
3. Wait a few minutes for the change to reach every server, then try
   again.

The console may show a date when enforcement switches on automatically. Check
again after the session if you keep using the project.

### Quota: 429 / "Gemini is busy"

The app shows **"Gemini is busy (free-tier limit reached)"**. The raw error
mentions `429`, `RESOURCE_EXHAUSTED` or `quota`.

The free tier allows a limited number of requests per minute and per day, per
project. Each attendee uses their own project, so the room doesn't share one
limit.

**Fix:** wait a minute and try again, or tap **Switch to demo mode and retry**. Don't
tap **Read receipt** over and over: each tap is a request.

### 500: "high demand"

```
"code": 500, "message": "This model is currently experiencing high demand.
Spikes in demand are usually temporary. Please try again later.", "status": "INTERNAL"
```

This is Google's side, not your code. **Fix:** try again in a minute, or
switch demo mode on. If it keeps happening, try another model (see below).

### 404: model not found or "no longer available"

For example: `models/gemini-2.5-flash is no longer available to new users`.

Models are retired over time. **Fix:** open `lib/config/ai_config.dart` and
set `geminiModel` to a current model from
[firebase.google.com/docs/ai-logic/models](https://firebase.google.com/docs/ai-logic/models).
Pick one marked "billing not required" that supports structured output, then
hot restart (`R`).

### "Firebase is not initialized"

The technical details say **"Did you finish step 1 in main.dart
(Firebase.initializeApp)?"**

**Fix:** check step 1a in [CODELAB.md](CODELAB.md#step-1-say-hello-to-gemini),
then do a **hot restart** (`R`). Hot reload (`r`) doesn't re-run `main()`.

Also check that `lib/firebase_options.dart` is your real config, not the demo
placeholder: if it contains `demo-not-configured`, run `flutterfire configure`.

### App Check debug token (after the session)

Only needed if you set `useAppCheck = true` in `lib/config/ai_config.dart`.

1. Run the app on **Android or iOS** (on web, App Check stays off until you
   add a reCAPTCHA Enterprise site key).
2. Find the token in the logs:
   - Android: "Enter this debug secret into the allow list in the Firebase
     Console for your project: …"
   - iOS: "Firebase App Check Debug Token: …"
3. In the Firebase console, open **App Check > Apps**, open your app's menu,
   choose **Manage debug tokens** and add the token.
4. Restart the app.

Debug tokens are secrets: don't commit or share them. Keep enforcement off
until **App Check > APIs** shows that your requests are verified.

---

## Platforms

### Web (Chrome)

- **Camera** opens a file picker on a laptop. That's normal: use **Gallery**
  or **Samples**.
- **"This image format could not be opened. Try a JPEG or PNG."** iPhone
  photos are often HEIC. Export as JPEG, or use the samples.
- **Nothing happens when calling Gemini, and the browser console shows a CORS
  or `Failed to fetch` error:** usually an ad blocker or privacy extension
  blocking `firebasevertexai.googleapis.com`. Try an
  incognito window with extensions off. A company VPN can also block it.
- **Blank page after switching branches:** stop the app and run
  `flutter run -d chrome` again. Hot restart isn't always enough on web.

### iOS

- This project uses **Swift Package Manager** (set in `pubspec.yaml`), so you
  don't need CocoaPods. If you see `pod install` errors, you probably have an
  old `ios/Podfile` from another setup: delete `ios/Podfile` and `ios/Pods/`,
  run `flutter clean`, then run again.
- **"Build input file cannot be found: …GoogleService-Info.plist"**: run
  `flutterfire configure`, or `dart run tool/setup_demo.dart` for demo mode.
  Both create that file.
- **Signing errors on a real iPhone:** open `ios/Runner.xcworkspace` in Xcode,
  select **Runner > Signing & Capabilities** and pick your team. Or use the
  simulator.
- **Camera does nothing in the simulator:** simulators have no camera. Use
  **Gallery** or **Samples**.

### Android

- **"File google-services.json is missing"**: shouldn't happen with this repo,
  because the Google Services Gradle plugin only runs when that file exists.
  If you see it, run `dart run tool/setup_demo.dart` or `flutterfire configure`
  and tell a mentor.
- **The emulator is very slow:** use Chrome instead, or a real phone with USB
  debugging on.
- **"No internet" in the emulator:** cold boot it from Device Manager, or turn
  its Wi-Fi off and on.

---

## Demo mode

### The demo switch is greyed out, or stuck on

The app forces demo mode when `lib/firebase_options.dart` is the placeholder
from `tool/setup_demo.dart` (it shows "Firebase not configured, running in
demo mode"). Run `flutterfire configure`, then stop the app and run it again.

### I want demo mode without any Firebase project

```sh
dart run tool/setup_demo.dart
flutter run -d chrome
```

It writes placeholder Firebase files and never overwrites your real config.
To replace a real `lib/firebase_options.dart` with the placeholder, add
`--force`.

### What demo mode shows

Saved Gemini answers from `assets/demo_responses/`, matched to the sample
receipts. For your own photos it shows one generic example. Results are
marked **Demo data**, and there's a 1.2-second delay, so the loading state
still shows.
