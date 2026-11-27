import 'receipt_parser.dart';

/// Picks the right parser: Gemini normally, the offline one in demo mode.
class ParserProvider {
  ParserProvider({
    required this.gemini,
    required this.offline,
    required this.isDemoMode,
  });

  final ReceiptParser gemini;
  final ReceiptParser offline;
  final bool Function() isDemoMode;

  ReceiptParser get current => isDemoMode() ? offline : gemini;
}
