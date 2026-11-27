import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:receipt_scanner/data/image_downscaler.dart';
import 'package:receipt_scanner/models/scan_error.dart';

void main() {
  final downscaler = ImageDownscaler();

  test('shrinks a big photo to 1280 px on the long edge', () async {
    final big = Uint8List.fromList(
      img.encodePng(img.Image(width: 3000, height: 4000)),
    );
    final out = img.decodeJpg(await downscaler.shrink(big))!;
    expect(out.height, 1280);
    expect(out.width, 960);
  });

  test('keeps an already-small JPEG as it is', () async {
    final small = Uint8List.fromList(
      img.encodeJpg(img.Image(width: 600, height: 800)),
    );
    expect(await downscaler.shrink(small), equals(small));
  });

  test('throws unreadable for bytes that are not an image', () async {
    expect(
      () => downscaler.shrink(Uint8List.fromList([1, 2, 3])),
      throwsA(
        isA<ScanError>().having(
          (e) => e.type,
          'type',
          ScanErrorType.unreadable,
        ),
      ),
    );
  });
}
