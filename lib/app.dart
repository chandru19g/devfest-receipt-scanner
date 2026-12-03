import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/demo_mode_cubit.dart';
import 'cubits/expenses_cubit.dart';
import 'cubits/gemini_test_cubit.dart';
import 'cubits/scan_cubit.dart';
import 'config/ai_config.dart';
import 'data/gemini_receipt_parser.dart';
import 'data/logging_receipt_parser.dart';
import 'data/offline_receipt_parser.dart';
import 'data/parser_provider.dart';
import 'screens/home_screen.dart';

class ReceiptScannerApp extends StatelessWidget {
  const ReceiptScannerApp({super.key, required this.firebaseConfigured});

  final bool firebaseConfigured;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DemoModeCubit(firebaseConfigured: firebaseConfigured),
      child: Builder(
        builder: (context) {
          final demoMode = context.read<DemoModeCubit>();
          final parsers = ParserProvider(
            // LoggingReceiptParser only adds logs; the real work is inside.
            gemini: LoggingReceiptParser(
              GeminiReceiptParser(),
              tag: 'Gemini',
              target: geminiModel,
            ),
            offline: LoggingReceiptParser(OfflineReceiptParser(), tag: 'Demo'),
            isDemoMode: () => demoMode.state.enabled,
          );
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => ScanCubit(parser: () => parsers.current),
              ),
              BlocProvider(
                create: (_) => GeminiTestCubit(parser: () => parsers.current),
              ),
              BlocProvider(create: (_) => ExpensesCubit()),
            ],
            child: MaterialApp(
              title: 'Receipt Scanner',
              debugShowCheckedModeBanner: false,
              theme: buildTheme(Brightness.light),
              darkTheme: buildTheme(Brightness.dark),
              home: const HomeScreen(),
            ),
          );
        },
      ),
    );
  }
}

/// The app's look: Google blue, rounded shapes, soft filled text fields.
ThemeData buildTheme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1A73E8),
    brightness: brightness,
  );
  final type = ThemeData(colorScheme: colors).textTheme;
  final buttonText = type.titleMedium!.copyWith(fontWeight: FontWeight.w600);
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  // Filled fields: rounded, no outline, a coloured underline when focused.
  UnderlineInputBorder field(Color color, [double width = 0]) =>
      UnderlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: width == 0
            ? BorderSide.none
            : BorderSide(color: color, width: width),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: type.titleLarge!.copyWith(
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.6),
      border: field(colors.outline),
      enabledBorder: field(colors.outline),
      focusedBorder: field(colors.primary, 2),
      errorBorder: field(colors.error, 1.5),
      focusedErrorBorder: field(colors.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: rounded,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: rounded,
        textStyle: buttonText,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: rounded,
    ),
  );
}
