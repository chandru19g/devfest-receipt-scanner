import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_scanner/models/expense_category.dart';
import 'package:receipt_scanner/models/expense_draft.dart';

void main() {
  final today = DateTime(2026, 12, 12);

  group('ExpenseDraft.fromJson', () {
    test('reads a good response', () {
      final draft = ExpenseDraft.fromJson({
        'isReceipt': true,
        'merchant': ' Bean & Brew Cafe ',
        'total': 315,
        'currency': 'inr',
        'date': '2026-11-05',
        'category': 'Food & Drinks',
        'confidence': 0.96,
      });
      expect(draft.isReceipt, isTrue);
      expect(draft.merchant, 'Bean & Brew Cafe');
      expect(draft.total, 315.0);
      expect(draft.currency, 'INR');
      expect(draft.date, DateTime(2026, 11, 5));
      expect(draft.category, ExpenseCategory.foodAndDrinks);
      expect(draft.needsDoubleCheck, isFalse);
    });

    test('fills defaults for a partial response', () {
      final draft = ExpenseDraft.fromJson({
        'isReceipt': true,
        'total': '₹1,846.40',
        'confidence': 0.4,
      }, today: today);
      expect(draft.merchant, '');
      expect(draft.total, 1846.4);
      expect(draft.currency, 'INR');
      expect(draft.date, today);
      expect(draft.category, ExpenseCategory.other);
      expect(draft.needsDoubleCheck, isTrue);
    });

    test('never throws on garbage', () {
      for (final junk in <Object?>[
        null,
        42,
        'hello',
        [1, 2],
        {
          'isReceipt': 'yes',
          'total': {},
          'date': 'last tuesday',
          'category': 'Spaceships',
          'confidence': 7,
          'currency': 'rupees',
        },
      ]) {
        final draft = ExpenseDraft.fromJson(junk, today: today);
        expect(draft.date, today);
        expect(draft.category, ExpenseCategory.other);
        expect(draft.currency, 'INR');
        expect(draft.confidence, inInclusiveRange(0, 1));
      }
    });

    test('isReceipt false is kept', () {
      final draft = ExpenseDraft.fromJson({
        'isReceipt': false,
        'confidence': 1,
      });
      expect(draft.isReceipt, isFalse);
      expect(draft.total, isNull);
    });
  });

  group('ExpenseDraft.fromGeminiText', () {
    test('parses JSON text', () {
      final draft = ExpenseDraft.fromGeminiText(
        '{"isReceipt": true, "merchant": "Sunrise Fuels", "total": 1000}',
      );
      expect(draft.merchant, 'Sunrise Fuels');
      expect(draft.total, 1000);
    });

    test('treats non-JSON text as not a receipt', () {
      expect(
        ExpenseDraft.fromGeminiText('Sorry, I cannot help').isReceipt,
        isFalse,
      );
      expect(ExpenseDraft.fromGeminiText(null).isReceipt, isFalse);
    });
  });
}
