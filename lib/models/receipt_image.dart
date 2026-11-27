import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A receipt photo, already shrunk and ready to send.
class ReceiptImage extends Equatable {
  const ReceiptImage({required this.bytes, this.sampleId});

  /// JPEG bytes (max 1280 px on the long edge).
  final Uint8List bytes;

  /// Set when the image is one of the bundled samples, e.g. 'cafe_bill'.
  /// Demo mode uses it to find the matching saved Gemini response.
  final String? sampleId;

  @override
  List<Object?> get props => [bytes.length, sampleId];
}
