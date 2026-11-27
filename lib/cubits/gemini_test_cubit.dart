import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/receipt_parser.dart';
import '../models/receipt_image.dart';

enum GeminiTestStatus { idle, loading, done, error }

class GeminiTestState extends Equatable {
  const GeminiTestState(this.status, [this.text = '']);

  final GeminiTestStatus status;
  final String text;

  @override
  List<Object?> get props => [status, text];
}

/// Powers the "Test Gemini" card used in steps 1 and 2.
class GeminiTestCubit extends Cubit<GeminiTestState> {
  GeminiTestCubit({required this.parser})
    : super(const GeminiTestState(GeminiTestStatus.idle));

  final ReceiptParser Function() parser;

  Future<void> sayHello() => _run(() => parser().sayHello());

  Future<void> describe(ReceiptImage image) =>
      _run(() => parser().describeReceipt(image));

  Future<void> _run(Future<String> Function() ask) async {
    emit(const GeminiTestState(GeminiTestStatus.loading));
    try {
      emit(GeminiTestState(GeminiTestStatus.done, await ask()));
    } on UnimplementedError catch (error) {
      emit(GeminiTestState(GeminiTestStatus.error, error.message ?? '$error'));
    } catch (error) {
      emit(GeminiTestState(GeminiTestStatus.error, '$error'));
    }
  }
}
