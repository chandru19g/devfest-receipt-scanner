import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:receipt_scanner/cubits/scan_cubit.dart';
import 'package:receipt_scanner/cubits/scan_state.dart';
import 'package:receipt_scanner/data/image_downscaler.dart';
import 'package:receipt_scanner/data/receipt_parser.dart';
import 'package:receipt_scanner/models/expense_draft.dart';
import 'package:receipt_scanner/models/receipt_image.dart';
import 'package:receipt_scanner/models/scan_error.dart';

class FakeParser extends Mock implements ReceiptParser {}

/// Skips the real resizing so tests stay fast.
class FakeDownscaler extends ImageDownscaler {
  @override
  Future<Uint8List> shrink(Uint8List original) async => original;
}

void main() {
  late FakeParser parser;
  final bytes = Uint8List.fromList([1, 2, 3]);
  final image = ReceiptImage(bytes: bytes, sampleId: 'cafe_bill');
  final draft = ExpenseDraft(
    isReceipt: true,
    merchant: 'Bean & Brew Cafe',
    total: 315,
    date: DateTime(2026, 11, 5),
    confidence: 0.9,
  );

  setUpAll(() => registerFallbackValue(image));
  setUp(() => parser = FakeParser());

  ScanCubit build() =>
      ScanCubit(parser: () => parser, downscaler: FakeDownscaler());

  blocTest<ScanCubit, ScanState>(
    'selecting an image emits imageSelected',
    build: build,
    act: (cubit) => cubit.selectImage(bytes, sampleId: 'cafe_bill'),
    expect: () => [ScanState.imageSelected(image)],
  );

  blocTest<ScanCubit, ScanState>(
    'reading a receipt emits analyzing then success',
    setUp: () =>
        when(() => parser.parseReceipt(any())).thenAnswer((_) async => draft),
    build: build,
    seed: () => ScanState.imageSelected(image),
    act: (cubit) => cubit.readReceipt(),
    expect: () => [ScanState.analyzing(image), ScanState.success(image, draft)],
  );

  blocTest<ScanCubit, ScanState>(
    'a ScanError from the parser emits failure with that error',
    setUp: () => when(
      () => parser.parseReceipt(any()),
    ).thenThrow(const ScanError(ScanErrorType.notAReceipt)),
    build: build,
    seed: () => ScanState.imageSelected(image),
    act: (cubit) => cubit.readReceipt(),
    expect: () => [
      ScanState.analyzing(image),
      ScanState.failure(image, const ScanError(ScanErrorType.notAReceipt)),
    ],
  );

  blocTest<ScanCubit, ScanState>(
    'an unfinished step shows a friendly "complete step N" error',
    setUp: () => when(
      () => parser.parseReceipt(any()),
    ).thenThrow(UnimplementedError('Complete step 3 to unlock this.')),
    build: build,
    seed: () => ScanState.imageSelected(image),
    act: (cubit) => cubit.readReceipt(),
    expect: () => [
      ScanState.analyzing(image),
      ScanState.failure(
        image,
        const ScanError.notImplemented('Complete step 3 to unlock this.'),
      ),
    ],
  );

  blocTest<ScanCubit, ScanState>(
    'reading does nothing without an image',
    build: build,
    act: (cubit) => cubit.readReceipt(),
    expect: () => <ScanState>[],
  );

  blocTest<ScanCubit, ScanState>(
    'backToImage keeps the image, reset clears it',
    build: build,
    seed: () => ScanState.success(image, draft),
    act: (cubit) => cubit
      ..backToImage()
      ..reset(),
    expect: () => [ScanState.imageSelected(image), const ScanState.initial()],
  );

  test('ScanError.fromException maps common failures', () {
    ScanErrorType map(Object e) => ScanError.fromException(e).type;
    expect(
      map(Exception('SocketException: Failed host lookup')),
      ScanErrorType.network,
    );
    expect(map(Exception('429 RESOURCE_EXHAUSTED')), ScanErrorType.quota);
    expect(
      map(Exception('Response was blocked due to SAFETY')),
      ScanErrorType.blocked,
    );
    expect(map(Exception('???')), ScanErrorType.unknown);
  });
}
