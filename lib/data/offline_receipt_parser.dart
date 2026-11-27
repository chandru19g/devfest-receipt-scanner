import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/expense_draft.dart';
import '../models/receipt_image.dart';
import '../models/scan_error.dart';
import '../utils/app_log.dart';
import 'receipt_parser.dart';

/// Demo mode: replays Gemini answers saved in `assets/demo_responses/`.
///
/// Works with no network and no Firebase at all.
class OfflineReceiptParser implements ReceiptParser {
  OfflineReceiptParser({
    AssetBundle? bundle,
    this.delay = const Duration(milliseconds: 1200),
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Fake "thinking" time, so the loading state is visible.
  final Duration delay;

  static const _folder = 'assets/demo_responses';

  @override
  Future<String> sayHello() async {
    await Future<void>.delayed(delay);
    final texts = await _texts();
    return texts['hello'] as String;
  }

  @override
  Future<String> describeReceipt(ReceiptImage image) async {
    await Future<void>.delayed(delay);
    final descriptions = (await _texts())['describe'] as Map<String, dynamic>;
    return (descriptions[image.sampleId] ?? descriptions['generic']) as String;
  }

  @override
  Future<ExpenseDraft> parseReceipt(ReceiptImage image) async {
    await Future<void>.delayed(delay);
    final name = image.sampleId ?? 'generic';
    String text;
    try {
      text = await _bundle.loadString('$_folder/$name.json');
    } on FlutterError {
      // Unknown sample: fall back to the generic answer.
      AppLog.info('Demo', 'No saved answer for "$name", using generic.json');
      text = await _bundle.loadString('$_folder/generic.json');
    }
    AppLog.info('Demo', 'Replaying saved answer for "$name"');
    final draft = ExpenseDraft.fromJson(jsonDecode(text), isDemoData: true);
    if (!draft.isReceipt) throw const ScanError(ScanErrorType.notAReceipt);
    return draft;
  }

  Future<Map<String, dynamic>> _texts() async {
    final text = await _bundle.loadString('$_folder/text_responses.json');
    return jsonDecode(text) as Map<String, dynamic>;
  }
}
