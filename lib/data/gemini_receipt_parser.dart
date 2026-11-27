import 'package:firebase_ai/firebase_ai.dart';

import '../config/ai_config.dart';
import '../models/expense_draft.dart';
import '../models/receipt_image.dart';
import 'receipt_parser.dart';

// TODO(step-3): Uncomment receiptSchema (select it, press Ctrl+/ or Cmd+/).
// /// Step 3: the exact shape of JSON we want back from Gemini.
// final receiptSchema = Schema.object(
//   properties: {
//     'isReceipt': Schema.boolean(),
//     'merchant': Schema.string(),
//     'total': Schema.number(description: 'Final amount paid (grand total)'),
//     'currency': Schema.string(description: 'ISO 4217 code, e.g. INR'),
//     'date': Schema.string(description: 'YYYY-MM-DD'),
//     'category': Schema.enumString(enumValues: ExpenseCategory.labels),
//     'confidence': Schema.number(description: 'From 0 to 1'),
//   },
//   optionalProperties: ['merchant', 'total', 'currency', 'date', 'category'],
// );

/// Reads receipts with Gemini, through Firebase AI Logic.
class GeminiReceiptParser implements ReceiptParser {
  // Step 1: a model for plain-text answers.
  late final _model = FirebaseAI.googleAI().generativeModel(model: geminiModel);

  // TODO(step-3): Create a model that must answer with JSON (_receiptModel).

  @override
  Future<String> sayHello() async {
    final response = await _model.generateContent([Content.text(helloPrompt)]);
    return response.text ?? '(no answer)';
  }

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

  @override
  Future<ExpenseDraft> parseReceipt(ReceiptImage image) async {
    // TODO(step-3): Ask _receiptModel for JSON, return an ExpenseDraft.
    throw UnimplementedError('Complete step 3 to unlock this.');
  }
}
