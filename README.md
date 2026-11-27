# Receipt Scanner with Gemini

**DevFest Coimbatore 2026 codelab · Saturday 12 December 2026 · Beginner**

Build a Flutter app that reads a photo of a shop receipt with Gemini and fills
in the expense for you: merchant, total, date and category. It uses
**Firebase AI Logic** with the **Gemini Developer API's no-cost tier**, so you
don't need a billing account or a card.

<p>
  <img src="docs/images/home.jpg" width="260" alt="Home screen: scan a receipt">
  &nbsp;
  <img src="docs/images/review.jpg" width="260" alt="Review screen: the expense Gemini filled in">
</p>

> [!IMPORTANT]
> ### Do this before 12 December (about 45 minutes)
>
> 1. [Install the tools](#1-install-the-tools) and get `flutter doctor` passing.
> 2. [Clone this repo and run it in demo mode](#2-clone-and-run-in-demo-mode).
> 3. [Set up your own Firebase project](#3-set-up-firebase) and
>    [check that Gemini says hello](#4-check-that-gemini-answers).
>
> Venue Wi-Fi is shared by everyone, so please download everything at home.
> Stuck on step 3? Come anyway: the app has a demo mode, so you can still
> follow every step.

## What you'll learn

| Step | You build | Time |
|---|---|---|
| 1 | Connect Flutter to Firebase and say hello to Gemini | 8 min |
| 2 | Send a receipt photo to Gemini and get a description back | 7 min |
| 3 | Get **structured JSON** back and fill in a form with it | 12 min |
| 4 | Handle errors, timeouts and non-receipts; meet App Check | 10 min |

The full instructions are in [CODELAB.md](CODELAB.md). If something breaks,
see [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

---

## 1. Install the tools

| Tool | How | Check |
|---|---|---|
| Flutter (stable) | [docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install) | `flutter doctor` |
| Chrome | [google.com/chrome](https://www.google.com/chrome/) | Fastest way to run the app |
| Android emulator or phone *(optional)* | Android Studio > Device Manager, or a phone with USB debugging on | `flutter devices` |
| Xcode *(optional, macOS only)* | Mac App Store, then `sudo xcodebuild -runFirstLaunch` | `flutter doctor` |
| Node.js LTS | [nodejs.org](https://nodejs.org/) | `node --version` |
| Firebase CLI | `npm install -g firebase-tools`, then `firebase login` | `firebase --version` |
| FlutterFire CLI | `dart pub global activate flutterfire_cli` | `flutterfire --version` |

`flutter doctor` only needs a ✓ for **Flutter** and for **one** way to run
apps (Chrome is enough). Missing Android Studio or Xcode is fine.

If `flutterfire` says "command not found", add the Dart tools folder to your
PATH:

- macOS / Linux: add `export PATH="$PATH:$HOME/.pub-cache/bin"` to `~/.zshrc`
  or `~/.bashrc`, then open a new terminal.
- Windows: add `%LOCALAPPDATA%\Pub\Cache\bin` to your user `Path`
  environment variable, then open a new terminal.

## 2. Clone and run in demo mode

```sh
git clone https://github.com/chandru19g/devfest-receipt-scanner.git
cd devfest-receipt-scanner
flutter pub get
dart run tool/setup_demo.dart
flutter run -d chrome
```

`tool/setup_demo.dart` writes placeholder Firebase files, so the app runs with
no Firebase project at all. You should see a banner saying
**"Firebase not configured, running in demo mode"**. Tap **Samples**, pick a
receipt and tap **Read receipt**: you get a saved Gemini answer, marked
**Demo data**.

## 3. Set up Firebase

You need a Google account. Everything here is free, on the Spark plan.

1. **Create a project.** Go to
   [console.firebase.google.com](https://console.firebase.google.com/), click
   **Create a project**, give it any name, and finish the wizard (Google
   Analytics is not needed). Don't upgrade to the Blaze plan.
2. **Turn on Firebase AI Logic.** In your project, open **AI Logic** in the
   left menu (or go to
   `https://console.firebase.google.com/project/YOUR-PROJECT-ID/ailogic`),
   click **Get started** and choose the **Gemini Developer API**.
3. **Check App Check is not enforced.** Open **App Check** in the left menu,
   then the **APIs** tab. If **Firebase AI Logic** says **Enforced**, change
   it to **Monitoring** (or **Unenforced**). If it stays enforced, every
   Gemini call fails with a 401 error, because we only meet App Check in
   step 4.
4. **Connect the app.** In the project folder, run:

   ```sh
   # macOS (Android, iOS and web):
   flutterfire configure --project=YOUR-PROJECT-ID --platforms=android,ios,web

   # Windows or Linux (no iOS):
   flutterfire configure --project=YOUR-PROJECT-ID --platforms=android,web
   ```

   Answer **yes** if it asks to register apps or overwrite
   `lib/firebase_options.dart`. It writes your real config into files that git
   ignores, so you never commit them.

Your project ID is shown under the project name in **Project settings**.

## 4. Check that Gemini answers

The "Say hello" button is built in step 1, so try it on the step 1 branch:

```sh
git checkout -f step-1
flutter run -d chrome
```

1. Turn **demo mode off** (the switch with the Wi-Fi icon, top right).
2. In the **Test Gemini** card, tap **Say hello**.
3. You should see a short greeting from Gemini, without "(demo answer)" at
   the end.

Then go back to the start, ready for the session:

```sh
git checkout -f start
```

Didn't work? See [TROUBLESHOOTING.md](TROUBLESHOOTING.md). Couldn't set up
Firebase at all? Run `dart run tool/setup_demo.dart` and you can still follow
along in demo mode.

---

## During the session

### Branches

| Branch | What's in it |
|---|---|
| `start` | The app UI, demo mode and sample receipts. **You start here.** |
| `step-1` | Step 1 done: Firebase connected, "Say hello" works |
| `step-2` | Step 2 done: "Describe image" works |
| `step-3` | Step 3 done: "Read receipt" fills in the form |
| `step-4` | Step 4 done: friendly errors, timeout, App Check code |
| `final` | Step 4 plus a saved-expenses screen (beyond the codelab) |

### Fell behind? Catch up in one command

```sh
git checkout -f step-2   # or step-1, step-3, step-4, final
```

`-f` throws away your own changes to the code, and gives you a working copy of
that step. Your Firebase config is kept, because git ignores those files.

### Demo mode

The switch in the app bar replays saved Gemini answers from
`assets/demo_responses/`, so the app works without Wi-Fi or Firebase. The app
offers it automatically after network or quota errors. Results shown in demo
mode are marked **Demo data**.

### What's a Cubit?

The app's state is managed with [flutter_bloc](https://bloclibrary.dev/)
Cubits. They are all written for you, so you only write Gemini code.

1. A **Cubit** is a small class that holds one piece of app state.
2. The UI calls a Cubit method, for example `scanCubit.readReceipt()`.
3. The method does the work and calls `emit(newState)`.
4. Widgets wrapped in `BlocBuilder` rebuild when a new state is emitted.
5. So the UI never changes itself: it just shows the latest state.

### Where things are

```
lib/
  main.dart                      Step 1 and 4: Firebase and App Check setup
  config/ai_config.dart          Model name, prompts and switches
  data/gemini_receipt_parser.dart  Steps 1–4: all the Gemini code you write
  data/offline_receipt_parser.dart Demo mode: saved answers
  data/logging_receipt_parser.dart Logs every Gemini call ([Gemini] in the logs)
  cubits/                        App state (pre-written)
  models/                        ExpenseDraft, ScanError and friends
  screens/ widgets/              The UI (pre-written)
assets/receipts/                 Six fictional sample receipts
assets/demo_responses/           Saved Gemini answers for demo mode
tool/setup_demo.dart             Placeholder Firebase config
tool/generate_receipts/          Script that drew the sample receipts
tool/sync_branches.sh            Maintainers: rebuild the branch chain
tool/check_codelab.dart          Maintainers: check CODELAB.md matches the branches
```

The sample receipts are fictional: the shops, addresses and GST numbers are
made up.

---

## Next ideas

Finished early, or want to keep going after DevFest?

- **`final` branch:** a saved-expenses screen with totals.
- **[GenUI SDK for Flutter](https://docs.flutter.dev/ai/genui):** let Gemini
  choose and build parts of the UI, such as a custom summary card per receipt.
- **[Gemini Live API](https://firebase.google.com/docs/ai-logic/live-api):**
  add expenses by voice ("I spent 240 rupees on lunch").
- **[Genkit](https://genkit.dev/) agents:** move the logic to a server-side
  agent that can also categorise spending and answer questions about it.
- **App Check for real:** register Play Integrity, App Attest and
  reCAPTCHA Enterprise, then turn on enforcement (see CODELAB step 4).

## Tested with

| | Version |
|---|---|
| Flutter | 3.38.9 (stable) |
| Dart | 3.10.8 |
| firebase_core / firebase_ai / firebase_app_check | 5.1.0 / 5.1.0 / 0.5.1 |
| Firebase CLI / FlutterFire CLI | 14.1.0 / 1.5.0 |
| Model | `gemini-3.5-flash-lite` (Gemini Developer API, no billing needed) |
| Platforms | Chrome, Android, iOS simulator |

Newer stable Flutter versions should work too. The app needs Dart 3.10.8 or
newer.

---

Made for [GDG Coimbatore](https://gdg.community.dev/gdg-coimbatore/) ·
DevFest Coimbatore 2026.
