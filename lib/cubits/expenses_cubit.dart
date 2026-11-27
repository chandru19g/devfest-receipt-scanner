import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/expense.dart';

/// The saved expenses. In memory only: they disappear when the app restarts.
class ExpensesCubit extends Cubit<List<Expense>> {
  ExpensesCubit() : super(const []);

  void add(Expense expense) => emit([expense, ...state]);

  double get total => state.fold(0, (sum, e) => sum + e.total);
}
