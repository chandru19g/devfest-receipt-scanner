import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_scanner/cubits/expenses_cubit.dart';
import 'package:receipt_scanner/models/expense_category.dart';
import 'package:receipt_scanner/models/expense_draft.dart';
import 'package:receipt_scanner/screens/review_screen.dart';

void main() {
  testWidgets('review form is prefilled from the draft', (tester) async {
    final draft = ExpenseDraft(
      isReceipt: true,
      merchant: 'Spice Route Kitchen',
      total: 1367,
      date: DateTime(2026, 11, 21),
      category: ExpenseCategory.foodAndDrinks,
      confidence: 0.4,
      isDemoData: true,
    );
    final expenses = ExpensesCubit();

    await tester.pumpWidget(
      BlocProvider.value(
        value: expenses,
        child: MaterialApp(home: ReviewScreen(draft: draft)),
      ),
    );

    expect(find.text('Spice Route Kitchen'), findsOneWidget);
    expect(find.text('1367.00'), findsOneWidget);
    expect(find.text('INR'), findsOneWidget);
    expect(find.text('Nov 21, 2026'), findsOneWidget);
    expect(find.text('Food & Drinks'), findsOneWidget);
    expect(find.textContaining('Demo data'), findsOneWidget);
    expect(find.textContaining('double-check'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Save'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(expenses.state.single.total, 1367);
    expect(expenses.state.single.merchant, 'Spice Route Kitchen');
  });
}
