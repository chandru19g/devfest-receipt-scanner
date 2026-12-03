import 'package:material_ui/material_ui.dart';

import '../models/expense_category.dart';

/// An icon for each category, used by the category chips.
extension ExpenseCategoryIcon on ExpenseCategory {
  IconData get icon => switch (this) {
    ExpenseCategory.foodAndDrinks => Icons.restaurant_outlined,
    ExpenseCategory.groceries => Icons.local_grocery_store_outlined,
    ExpenseCategory.transport => Icons.directions_car_outlined,
    ExpenseCategory.shopping => Icons.shopping_bag_outlined,
    ExpenseCategory.billsAndUtilities => Icons.receipt_outlined,
    ExpenseCategory.health => Icons.local_pharmacy_outlined,
    ExpenseCategory.entertainment => Icons.movie_outlined,
    ExpenseCategory.other => Icons.category_outlined,
  };
}
