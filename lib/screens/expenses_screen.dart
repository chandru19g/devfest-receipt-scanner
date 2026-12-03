import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubits/expenses_cubit.dart';
import '../models/expense.dart';
import '../widgets/money.dart';

/// Beyond the codelab: the list of saved expenses, with a total at the top.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<ExpensesCubit>().state;
    final inr = expenses.where((e) => e.currency == 'INR');
    final total = inr.fold<double>(0, (sum, e) => sum + e.total);
    return Scaffold(
      appBar: AppBar(title: const Text('Saved expenses')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Total spent'),
                      Text(
                        formatMoney(total, 'INR'),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text('${expenses.length} expense(s)'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (expenses.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Nothing saved yet. Scan a receipt to add one.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final expense in expenses) _ExpenseTile(expense: expense),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.receipt_outlined)),
      title: Text(expense.merchant),
      subtitle: Text(
        '${expense.category.label} · ${DateFormat.yMMMd().format(expense.date)}',
      ),
      trailing: Text(
        formatMoney(expense.total, expense.currency),
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
