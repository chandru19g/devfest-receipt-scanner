import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../models/scan_error.dart';

/// Shrinks a photo before upload: max 1280 px on the long edge, JPEG ~80.
///
/// A 4 MB phone photo usually becomes ~150-300 KB. That matters on venue Wi-Fi.
class ImageDownscaler {
  static const maxEdge = 1280;
  static const jpegQuality = 80;

  Future<Uint8List> shrink(Uint8List original) async {
    // On phones this runs in a background isolate so the UI stays smooth.
    final result = await compute(_shrink, original);
    if (result == null) {
      throw const ScanError(
        ScanErrorType.unreadable,
        details: 'This image format could not be opened. Try a JPEG or PNG.',
      );
    }
    debugPrint(
      '[ImageDownscaler] ${_kb(original.length)} -> ${_kb(result.length)} '
      '(${(100 - result.length * 100 / original.length).round()}% smaller)',
    );
    return result;
  }

  static Uint8List? _shrink(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final alreadySmall = decoded.width <= maxEdge && decoded.height <= maxEdge;
    final upright = (decoded.exif.imageIfd.orientation ?? 1) == 1;
    final isJpeg = img.findDecoderForData(bytes) is img.JpegDecoder;
    if (alreadySmall && upright && isJpeg) {
      return bytes; // Already a small JPEG: re-encoding would only grow it.
    }
    // Respect the phone's rotation flag, then resize the long edge.
    var image = img.bakeOrientation(decoded);
    if (image.width > maxEdge || image.height > maxEdge) {
      image = image.width >= image.height
          ? img.copyResize(image, width: maxEdge)
          : img.copyResize(image, height: maxEdge);
    }
    return img.encodeJpg(image, quality: jpegQuality);
  }

  static String _kb(int bytes) => '${(bytes / 1024).toStringAsFixed(0)} KB';
}
