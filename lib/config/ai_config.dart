/// Everything you might want to tweak about Gemini, in one place.
library;

/// The Gemini model the app uses.
///
/// To change it, replace the string with another model name from
/// https://firebase.google.com/docs/ai-logic/models . It must support
/// structured output, and stay on "billing not required" for the free tier.
const geminiModel = 'gemini-3.5-flash-lite';

/// How long we wait for Gemini before giving up (venue Wi-Fi can be slow).
const geminiTimeout = Duration(seconds: 20);

/// Shows the "Test Gemini" card on the home screen (used in steps 1 and 2).
const showTestGeminiCard = false;

/// Step 4: App Check. Keep this false during the codelab.
///
/// When true, every Gemini call must carry an App Check token. On Android and
/// iOS that means first registering the debug token the app prints in its
/// logs (Firebase console > App Check > Apps > Manage debug tokens).
/// Otherwise every call fails. See TROUBLESHOOTING.md.
const useAppCheck = false;

/// Web only: your reCAPTCHA Enterprise site key for App Check.
///
/// Leave this empty during the codelab. App Check is then skipped on web even
/// when [useAppCheck] is true.
const recaptchaEnterpriseSiteKey = '';

/// Step 1: the first prompt we send.
const helloPrompt = 'Say hello to DevFest Coimbatore in one short sentence';

/// Step 2: plain-text instructions sent with the receipt image.
const describeReceiptPrompt =
    'This is a photo of a shop receipt. In a few short lines, tell me the '
    'shop name, the date, the final amount paid and what kind of purchase it '
    'was. If it is not a receipt, say so.';

/// Step 3: the instruction sent with the image when we want JSON back.
const parseReceiptPrompt = 'Read this receipt and fill in the expense.';

/// Step 3: background rules Gemini follows for every receipt.
const receiptSystemInstruction = '''
You read photos of shop receipts and bills, mostly from India.
- Amounts are usually in Indian rupees (₹, Rs., INR). Use currency "INR" unless another currency is clearly printed.
- Bills often list CGST and SGST (GST) lines, service charge, round-off, and a subtotal. "total" must be the final amount paid: the "Grand Total", "Net Amount" or "Total Payable", never the subtotal before tax.
- Dates may be written DD/MM/YYYY or DD-MM-YY. Indian receipts put the day first. Return the date as YYYY-MM-DD.
- "merchant" is the shop or restaurant name printed at the top, not the address or GSTIN.
- Pick the closest category from the list.
- If the image is not a receipt or bill, set isReceipt to false and leave the other fields out.
- "confidence" is 0 to 1: how sure you are that merchant, total and date are correct. Use a low value for blurry, faded or cut-off receipts.
''';
