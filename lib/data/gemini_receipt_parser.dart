import 'package:firebase_ai/firebase_ai.dart';

import '../config/ai_config.dart';
import '../models/expense_category.dart';
import '../models/expense_draft.dart';
import '../models/receipt_image.dart';
import '../models/scan_error.dart';
import 'receipt_parser.dart';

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

/// Reads receipts with Gemini, through Firebase AI Logic.
class GeminiReceiptParser implements ReceiptParser {
  // Step 1: a model for plain-text answers.
  late final _model = FirebaseAI.googleAI().generativeModel(model: geminiModel);

  // Step 3: a model that must answer with JSON that matches receiptSchema.
  late final _receiptModel = FirebaseAI.googleAI().generativeModel(
    model: geminiModel,
    systemInstruction: Content.system(receiptSystemInstruction),
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: receiptSchema,
    ),
  );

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
}
