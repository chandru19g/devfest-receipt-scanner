import 'package:equatable/equatable.dart';

import '../models/expense_draft.dart';
import '../models/receipt_image.dart';
import '../models/scan_error.dart';

enum ScanStatus { initial, imageSelected, analyzing, success, failure }

/// One state class with a [status]; the other fields are filled as we go.
class ScanState extends Equatable {
  const ScanState._(this.status, {this.image, this.draft, this.error});

  const ScanState.initial() : this._(ScanStatus.initial);
  const ScanState.imageSelected(ReceiptImage image)
    : this._(ScanStatus.imageSelected, image: image);
  const ScanState.analyzing(ReceiptImage image)
    : this._(ScanStatus.analyzing, image: image);
  const ScanState.success(ReceiptImage image, ExpenseDraft draft)
    : this._(ScanStatus.success, image: image, draft: draft);
  const ScanState.failure(ReceiptImage? image, ScanError error)
    : this._(ScanStatus.failure, image: image, error: error);

  final ScanStatus status;
  final ReceiptImage? image;
  final ExpenseDraft? draft;
  final ScanError? error;

  @override
  List<Object?> get props => [status, image, draft, error];
}
