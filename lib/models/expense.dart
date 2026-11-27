import 'package:equatable/equatable.dart';

import 'expense_category.dart';

/// An expense the user has reviewed and saved.
class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.merchant,
    required this.total,
    required this.currency,
    required this.date,
    required this.category,
    this.notes = '',
  });

  final String id;
  final String merchant;
  final double total;
  final String currency;
  final DateTime date;
  final ExpenseCategory category;
  final String notes;

  @override
  List<Object?> get props => [
    id,
    merchant,
    total,
    currency,
    date,
    category,
    notes,
  ];
}
