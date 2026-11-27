# Codelab: Build a Receipt-Scanning Flutter App with Gemini

DevFest Coimbatore 2026 · 45 minutes · Beginner

You start from a working app with no AI in it. In four steps you connect it to
Gemini through Firebase AI Logic, until a photo of a receipt turns into a
filled-in expense form.

| | Time | Checkpoint branch |
|---|---|---|
| [Before you start](#before-you-start) | 5 min | `start` |
| [Step 1: Say hello to Gemini](#step-1-say-hello-to-gemini) | 8 min | `step-1` |
| [Step 2: Show Gemini the receipt](#step-2-show-gemini-the-receipt) | 7 min | `step-2` |
| [Step 3: Get structured JSON back](#step-3-get-structured-json-back) | 12 min | `step-3` |
| [Step 4: Ship it safely](#step-4-ship-it-safely) | 10 min | `step-4` |
| [Wrap-up](#wrap-up) | 3 min | `final` |

Each step has a **🎤 What to say** box. These are the presenter notes, and
they also explain the "why" if you're following along at home.

---

## Before you start

You need the setup from the [README](README.md): the tools installed, and
either `flutterfire configure` done or `dart run tool/setup_demo.dart` run.

```sh
git checkout -f start
flutter run -d chrome
```

Look around the app:

- **Samples** opens six fictional receipts. Pick one, tap **Read receipt**:
  you'll see "Not built yet! Complete step 3 to unlock this."
- The **demo mode** switch (top right) replays saved Gemini answers. Use it
  any time the Wi-Fi or Gemini lets you down.
- Every `TODO(step-N)` in the code marks a place you'll fill in. Search for
  `TODO(step-1)` to find step 1's.

> **Everyone without a Firebase project:** keep demo mode on. You'll type the
> same code, and the app shows saved answers instead of live ones.

> **🎤 What to say**
> - "Everything you see is already built: screens, state, demo mode. You'll
>   only write the Gemini code, about 60 lines in total."
> - "We use **Firebase AI Logic**. It lets a mobile or web app call Gemini
>   directly, without writing your own server. The Gemini API key stays on
>   Firebase's servers, never in your app."
> - "We use the **Gemini Developer API's free tier**: no credit card."
> - What's a Cubit (30 seconds): "A Cubit holds one piece of state. The UI
>   calls a method, the Cubit emits a new state, and `BlocBuilder` widgets
>   redraw. They're all written; you won't touch them."
> - "Fall behind? `git checkout -f step-N` jumps to that step. Your Firebase
>   config survives."

---

## Step 1: Say hello to Gemini

**Goal:** connect the app to Firebase and send Gemini its first prompt.

**Files:** `lib/main.dart`, `lib/data/gemini_receipt_parser.dart`

### 1a. Connect to Firebase (`lib/main.dart`)

Add this import next to the other `import` lines at the top:

```dart
import 'firebase_options.dart';
```

Find `TODO(step-1)` in `setUpFirebase()` and replace that line with:

```dart
  // Step 1: connect to Firebase, using the config from `flutterfire configure`.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
```

### 1b. Create the model and say hello (`lib/data/gemini_receipt_parser.dart`)

Add these imports at the very top of the file:

```dart
import 'package:firebase_ai/firebase_ai.dart';

import '../config/ai_config.dart';
```

Replace `// TODO(step-1): Create the Gemini model (_model).` with:

```dart
  // Step 1: a model for plain-text answers.
  late final _model = FirebaseAI.googleAI().generativeModel(model: geminiModel);
```

Replace the body of `sayHello()` (the TODO and the `throw` line) so the method
looks like this:

```dart
  @override
  Future<String> sayHello() async {
    final response = await _model.generateContent([Content.text(helloPrompt)]);
    return response.text ?? '(no answer)';
  }
```

### Run it

`main()` changed, so do a **hot restart** (press `R` in the terminal, or stop
and run again).

1. Turn **demo mode off**.
2. In the **Test Gemini** card, tap **Say hello**.

**You should see** a one-line greeting to DevFest Coimbatore, written by
Gemini. Tap it again and the wording changes. In the terminal, a line like
`[Gemini] sayHello: OK in 900 ms` appears.

**Checkpoint:** `git checkout -f step-1`

> **Stuck?**
> - "Firebase is not initialized": check 1a, then hot restart (`R`), not hot
>   reload.
> - "Firebase AI Logic is not enabled" or 403: in the Firebase console, open
>   **AI Logic** and click **Get started**. Wait a minute and try again.
> - 401 or "App Check": App Check is enforced for your project. See
>   [TROUBLESHOOTING.md](TROUBLESHOOTING.md#app-check-401-unauthenticated).
> - Anything else: switch demo mode on and keep going.

> **🎤 What to say**
> - "`Firebase.initializeApp` reads the config `flutterfire configure` wrote.
>   That file is in `.gitignore`, so it's never committed."
> - "`FirebaseAI.googleAI()` means: use the Gemini Developer API. Swap in
>   `FirebaseAI.vertexAI()` later for the paid Vertex AI backend."
> - "The model name lives in `ai_config.dart`. We use
>   `gemini-3.5-flash-lite`: fast, cheap and on the free tier."
> - "`generateContent` takes a list of `Content`. Here it's one piece of
>   text: the prompt."
> - "Every response is different. That's a language model, not a database."

---

## Step 2: Show Gemini the receipt

**Goal:** send an image and a prompt together: a **multimodal** request.

**File:** `lib/data/gemini_receipt_parser.dart`

Replace the body of `describeReceipt()` so it looks like this:

```dart
  @override
  Future<String> describeReceipt(ReceiptImage image) async {
    final response = await _model.generateContent([
      Content.multi([
        TextPart(describeReceiptPrompt),
        InlineDataPart('image/jpeg', image.bytes),
      ]),
    ]);
    return response.text ?? '(no answer)';
  }
```

### Run it

Hot reload (`r`) is enough.

1. Tap **Samples** and pick the **café bill**.
2. In the **Test Gemini** card, tap **Describe image**.

**You should see** a few lines with the shop name, date, amount paid and what
was bought. Now try the **non-receipt** picture: Gemini says it isn't a
receipt.

**Checkpoint:** `git checkout -f step-2`

> **Stuck?**
> - "Describe image" is greyed out: pick a receipt first.
> - The answer ends with "(demo answer)" or "this is demo mode": demo mode is
>   still on. Switch it off.

> **🎤 What to say**
> - "`Content.multi` sends several parts in one message: our instructions as
>   `TextPart`, and the photo as `InlineDataPart` with its MIME type."
> - "The app shrinks photos to at most 1280 pixels on the longest side before sending. That's
>   faster on venue Wi-Fi and uses fewer tokens."
> - "This answer is great for a human, but useless for a form. Is the total
>   '315', 'Rs. 315.00' or 'three hundred fifteen'? Next step fixes that."

---

## Step 3: Get structured JSON back

**Goal:** make Gemini answer with JSON in an exact shape, and fill in the
review form with it.

**File:** `lib/data/gemini_receipt_parser.dart`

### 3a. Uncomment the schema

At the top of the file, select every line from
`// /// Step 3: the exact shape of JSON we want back from Gemini.` down to
`// );` and press **Ctrl+/** (Windows, Linux) or **Cmd+/** (macOS). Then
delete the `// TODO(step-3): Uncomment receiptSchema ...` line above it.

It should now read:

```dart
/// Step 3: the exact shape of JSON we want back from Gemini.
final receiptSchema = Schema.object(
  properties: {
    'isReceipt': Schema.boolean(),
    'merchant': Schema.string(),
    'total': Schema.number(description: 'Final amount paid (grand total)'),
    'currency': Schema.string(description: 'ISO 4217 code, e.g. INR'),
    'date': Schema.string(description: 'YYYY-MM-DD'),
    'category': Schema.enumString(enumValues: ExpenseCategory.labels),
    'confidence': Schema.number(description: 'From 0 to 1'),
  },
  optionalProperties: ['merchant', 'total', 'currency', 'date', 'category'],
);
```

`ExpenseCategory` is now underlined in red. Add its import with the other
`../models/` imports:

```dart
import '../models/expense_category.dart';
```

### 3b. A model that must answer with JSON

Replace `// TODO(step-3): Create a model that must answer with JSON (_receiptModel).`
with:

```dart
  // Step 3: a model that must answer with JSON that matches receiptSchema.
  late final _receiptModel = FirebaseAI.googleAI().generativeModel(
    model: geminiModel,
    systemInstruction: Content.system(receiptSystemInstruction),
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: receiptSchema,
    ),
  );
```

### 3c. Read the receipt

Replace the body of `parseReceipt()` so it looks like this:

```dart
  @override
  Future<ExpenseDraft> parseReceipt(ReceiptImage image) async {
    // TODO(step-4): Add a timeout, friendly errors and the isReceipt check.
    final response = await _receiptModel.generateContent([
      Content.multi([
        TextPart(parseReceiptPrompt),
        InlineDataPart('image/jpeg', image.bytes),
      ]),
    ]);
    return ExpenseDraft.fromGeminiText(response.text);
  }
```

### Run it

Hot restart (`R`).

1. Pick the **supermarket bill** and tap **Read receipt**.
2. The review screen opens with the merchant, total, date and category
   filled in, plus how confident Gemini is.

**You should see** the grand total (₹1,846.40), not the subtotal, and the date
read day-first. Now try the **faded thermal** receipt: confidence drops and the
app asks you to double-check. Then try the **non-receipt**: you get an empty
form. That's a bug we fix in step 4. (In demo mode you already get the
"not a receipt" error, because the saved answers include that check.)

**Checkpoint:** `git checkout -f step-3`

> **Stuck?**
> - Red errors after uncommenting: check you removed the `// ` from every
>   line, including `// );`, and added the `expense_category.dart` import.
> - Every receipt gives an empty form: Gemini's answer wasn't JSON in our
>   shape. Check `responseMimeType` is exactly `'application/json'` and
>   `responseSchema` is `receiptSchema`.

> **🎤 What to say**
> - "This is the most useful trick in the whole session: **structured
>   output**. We give Gemini a schema, and it must answer with JSON in exactly
>   that shape."
> - "`enumString` means category can only be one of our eight labels. No
>   'Food/Beverages', no 'Snacks'. Gemini can't make one up."
> - "The **system instruction** is the model's standing orders. Open
>   `receiptSystemInstruction` in `ai_config.dart`: it teaches Indian receipt
>   rules, like CGST and SGST, 'Grand Total' vs subtotal, and day-first
>   dates."
> - "We ask for a **confidence** score, and the UI warns when it's low. AI
>   output should always be reviewable by a human."
> - "`ExpenseDraft.fromGeminiText` is the only place that trusts Gemini's
>   JSON, and it has unit tests for good, partial and garbage input."

---

## Step 4: Ship it safely

**Goal:** handle the real world: slow Wi-Fi, quota limits, non-receipts. Then
meet App Check, which protects your Gemini quota.

**Files:** `lib/data/gemini_receipt_parser.dart`, `lib/main.dart`

### 4a. Friendly errors (`lib/data/gemini_receipt_parser.dart`)

Add this import with the other `../models/` imports:

```dart
import '../models/scan_error.dart';
```

Replace the whole `parseReceipt()` method (including the `TODO(step-4)`
comment) with this. It's easiest to paste it:

```dart
  @override
  Future<ExpenseDraft> parseReceipt(ReceiptImage image) async {
    try {
      final response = await _receiptModel
          .generateContent([
            Content.multi([
              TextPart(parseReceiptPrompt),
              InlineDataPart('image/jpeg', image.bytes),
            ]),
          ])
          .timeout(geminiTimeout);
      final draft = ExpenseDraft.fromGeminiText(response.text);
      if (!draft.isReceipt) throw const ScanError(ScanErrorType.notAReceipt);
      return draft;
    } catch (error) {
      throw ScanError.fromException(error);
    }
  }
```

### 4b. App Check (`lib/main.dart`)

Add this import at the top:

```dart
import 'package:firebase_app_check/firebase_app_check.dart';
```

Replace `// TODO(step-4): Turn on App Check with the debug providers.` with:

```dart
  // Step 4: App Check proves requests come from your app, not a stolen key.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: const AndroidDebugProvider(),
    providerApple: const AppleDebugProvider(),
    providerWeb: kIsWeb
        ? ReCaptchaEnterpriseProvider(recaptchaEnterpriseSiteKey)
        : null,
  );
```

This code doesn't run yet: `useAppCheck` in `lib/config/ai_config.dart` is
`false`, so `setUpFirebase()` returns before it. **Leave it false today.**

### Run it

Hot restart (`R`).

1. Pick the **non-receipt** and tap **Read receipt**: "That doesn't look
   like a receipt."
2. Turn your Wi-Fi off and read a receipt: after up to 20 seconds, "Can't
   reach Gemini right now", with a **Switch to demo mode and retry**
   button.
3. Open **Technical details** on an error to see the raw message.

**Checkpoint:** `git checkout -f step-4`

> **Stuck?**
> - Errors still show the raw text: check the `catch` block calls
>   `ScanError.fromException(error)`.
> - `kIsWeb` is red: `lib/main.dart` already imports
>   `package:flutter/foundation.dart`. Check you didn't remove it.

> **🎤 What to say**
> - "Three lines make this production-ready: a **timeout** (venue Wi-Fi), a
>   **catch** that turns raw errors into friendly ones, and the **isReceipt**
>   check."
> - "`ScanError.fromException` maps errors to messages people understand:
>   429 means 'busy, wait a minute', a timeout means 'check your network'.
>   Read it later in `lib/models/scan_error.dart`."
> - "Why **App Check**? Firebase AI Logic keeps your API key on the server,
>   but anyone could copy your app's Firebase config and call Gemini on your
>   quota. App Check proves each request comes from *your* app on a real
>   device."
> - "Today we use **debug providers**. In production, you register **Play
>   Integrity** (Android), **App Attest** or **DeviceCheck** (Apple) and
>   **reCAPTCHA Enterprise** (web)."
> - "**Don't turn on enforcement in the console today.** Leave App Check on
>   Monitoring. Enforce only once every platform sends valid tokens, or your
>   app stops working."

### Trying App Check after the session (optional)

1. Set `useAppCheck = true` in `lib/config/ai_config.dart` and hot restart.
2. Run on Android or iOS (not web) and find the debug token in the logs.
   Android prints "Enter this debug secret into the allow list";
   iOS prints "Firebase App Check Debug Token".
3. In the Firebase console, open **App Check > Apps**, then your app's menu >
   **Manage debug tokens**, and add it.
4. Check **App Check > APIs > Firebase AI Logic**: requests show as
   **verified**. Only then consider enforcing.

---

## Wrap-up

You've built an app that:

- sends text and images to Gemini,
- gets structured JSON back in an exact schema,
- shows confidence and lets a human review it, and
- handles slow networks, quota and bad input without crashing.

`git checkout -f final` adds a saved-expenses screen. For more ideas, see
[Next ideas](README.md#next-ideas) in the README.

> **🎤 What to say**
> - "The pattern is the same for any document: invoices, ID cards, menus,
>   prescriptions. Image in, schema out, human reviews."
> - "The repo stays up. Every step is a branch, so you can redo it at home."
> - "Please share what you build, and tag GDG Coimbatore!"
