import '../models/expense_draft.dart';
import '../models/receipt_image.dart';
import '../models/scan_error.dart';
import '../utils/app_log.dart';
import 'receipt_parser.dart';

/// Wraps another parser and logs every call: how long it took, what came
/// back, and the raw error if it failed.
///
/// You don't need to change this file during the codelab. Search the logs for
/// `[Gemini]` or `[Demo]` to see what happened.
class LoggingReceiptParser implements ReceiptParser {
  LoggingReceiptParser(this._inner, {required this.tag, this.target});

  final ReceiptParser _inner;

  /// Shown at the start of every log line, e.g. `[Gemini]`.
  final String tag;

  /// Where requests go, e.g. the model name. Optional.
  final String? target;

  @override
  Future<String> sayHello() =>
      _logged('sayHello', null, _inner.sayHello, _short);

  @override
  Future<String> describeReceipt(ReceiptImage image) => _logged(
    'describeReceipt',
    image,
    () => _inner.describeReceipt(image),
    _short,
  );

  @override
  Future<ExpenseDraft> parseReceipt(ReceiptImage image) => _logged(
    'parseReceipt',
    image,
    () => _inner.parseReceipt(image),
    (draft) =>
        'merchant=${draft.merchant}, total=${draft.total} ${draft.currency}, '
        'date=${draft.date.toIso8601String().split('T').first}, '
        'category=${draft.category.label}, confidence=${draft.confidence}',
  );

  Future<T> _logged<T>(
    String call,
    ReceiptImage? image,
    Future<T> Function() run,
    String Function(T result) describe,
  ) async {
    final to = target == null ? '' : ' to $target';
    final kb = image == null
        ? ''
        : ', image ${(image.bytes.length / 1024).toStringAsFixed(0)} KB';
    final sample = image?.sampleId == null ? '' : ' (${image!.sampleId})';
    AppLog.info(tag, '$call: sending$to$kb$sample');

    final stopwatch = Stopwatch()..start();
    String took() => '${stopwatch.elapsedMilliseconds} ms';
    try {
      final result = await run();
      AppLog.info(tag, '$call: OK in ${took()}: ${describe(result)}');
      return result;
    } on UnimplementedError catch (error) {
      AppLog.warning(tag, '$call: not built yet (${error.message})');
      rethrow;
    } on ScanError catch (error, stackTrace) {
      if (error.type == ScanErrorType.notAReceipt) {
        AppLog.warning(tag, '$call: not a receipt (after ${took()})');
      } else {
        AppLog.error(
          tag,
          '$call failed after ${took()} -> ${error.type.name}',
          error.details ?? error.message,
          stackTrace,
        );
      }
      rethrow;
    } catch (error, stackTrace) {
      AppLog.error(tag, '$call failed after ${took()}', error, stackTrace);
      rethrow;
    }
  }

  static String _short(String text) {
    final oneLine = text.replaceAll('\n', ' ');
    return oneLine.length > 200 ? '${oneLine.substring(0, 200)}...' : oneLine;
  }
}
