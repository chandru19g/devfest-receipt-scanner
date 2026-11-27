import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_scanner/data/offline_receipt_parser.dart';
import 'package:receipt_scanner/data/sample_receipts.dart';
import 'package:receipt_scanner/models/expense_category.dart';
import 'package:receipt_scanner/models/receipt_image.dart';
import 'package:receipt_scanner/models/scan_error.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final parser = OfflineReceiptParser(delay: Duration.zero);
  ReceiptImage image([String? sampleId]) =>
      ReceiptImage(bytes: Uint8List(0), sampleId: sampleId);

  test('every sample receipt has a saved response and description', () async {
    for (final sample in sampleReceipts) {
      await rootBundle.load(sample.assetPath); // image exists
      expect(await parser.describeReceipt(image(sample.id)), isNotEmpty);
      if (sample.id == 'not_a_receipt') continue;
      final draft = await parser.parseReceipt(image(sample.id));
      expect(draft.isReceipt, isTrue, reason: sample.id);
      expect(draft.isDemoData, isTrue);
      expect(draft.total, greaterThan(0));
    }
  });

  test('matches responses by sample name', () async {
    final draft = await parser.parseReceipt(image('fuel_receipt'));
    expect(draft.merchant, 'Sunrise Fuels');
    expect(draft.total, 1000);
    expect(draft.category, ExpenseCategory.transport);
  });

  test('the hard receipt has low confidence', () async {
    final draft = await parser.parseReceipt(image('faded_thermal'));
    expect(draft.needsDoubleCheck, isTrue);
  });

  test('the non-receipt throws notAReceipt', () async {
    expect(
      () => parser.parseReceipt(image('not_a_receipt')),
      throwsA(const ScanError(ScanErrorType.notAReceipt)),
    );
  });

  test('your own photo gets the generic demo response', () async {
    final draft = await parser.parseReceipt(image());
    expect(draft.merchant, 'Demo Store');
    expect(draft.isDemoData, isTrue);
    expect(await parser.describeReceipt(image()), contains('demo mode'));
  });

  test('has a canned hello', () async {
    expect(await parser.sayHello(), contains('DevFest Coimbatore'));
  });
}
