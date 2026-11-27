import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/image_downscaler.dart';
import '../data/receipt_parser.dart';
import '../models/receipt_image.dart';
import '../models/scan_error.dart';
import '../utils/app_log.dart';
import 'scan_state.dart';

const _tag = 'Scan';

/// Drives the scan flow:
/// initial -> imageSelected -> analyzing -> success | failure.
class ScanCubit extends Cubit<ScanState> {
  ScanCubit({required this.parser, ImageDownscaler? downscaler})
    : _downscaler = downscaler ?? ImageDownscaler(),
      super(const ScanState.initial());

  /// Returns the parser to use right now (Gemini or demo mode).
  final ReceiptParser Function() parser;
  final ImageDownscaler _downscaler;

  Future<void> selectImage(Uint8List bytes, {String? sampleId}) async {
    try {
      final small = await _downscaler.shrink(bytes);
      emit(
        ScanState.imageSelected(ReceiptImage(bytes: small, sampleId: sampleId)),
      );
    } on ScanError catch (error) {
      AppLog.warning(_tag, 'Image rejected: ${error.details}');
      emit(ScanState.failure(null, error));
    }
  }

  Future<void> readReceipt() async {
    final image = state.image;
    if (image == null) return;
    emit(ScanState.analyzing(image));
    try {
      final draft = await parser().parseReceipt(image);
      emit(ScanState.success(image, draft));
    } on ScanError catch (error) {
      AppLog.warning(
        _tag,
        'Showing error "${error.message}" (${error.type.name})',
      );
      emit(ScanState.failure(image, error));
    } on UnimplementedError catch (error) {
      emit(
        ScanState.failure(
          image,
          ScanError.notImplemented(error.message ?? 'Finish the next step.'),
        ),
      );
    } catch (error, stackTrace) {
      // Raw error until step 4 adds friendly error handling.
      AppLog.error(_tag, 'Unexpected error', error, stackTrace);
      emit(
        ScanState.failure(
          image,
          ScanError(ScanErrorType.unknown, details: '$error'),
        ),
      );
    }
  }

  /// Back to the selected image (e.g. "Retake" on the review screen).
  void backToImage() {
    final image = state.image;
    emit(
      image == null
          ? const ScanState.initial()
          : ScanState.imageSelected(image),
    );
  }

  void reset() => emit(const ScanState.initial());
}
