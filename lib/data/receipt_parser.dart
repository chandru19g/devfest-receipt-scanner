import '../models/expense_draft.dart';
import '../models/receipt_image.dart';

/// Something that can read receipts. There are two:
/// - [GeminiReceiptParser] talks to Gemini (this is where you write code).
/// - [OfflineReceiptParser] replays saved answers (demo mode).
abstract class ReceiptParser {
  /// Step 1: a one-line text reply.
  Future<String> sayHello();

  /// Step 2: Gemini's raw, plain-text description of a receipt.
  Future<String> describeReceipt(ReceiptImage image);

  /// Step 3: the receipt as structured data for the review form.
  Future<ExpenseDraft> parseReceipt(ReceiptImage image);
}
