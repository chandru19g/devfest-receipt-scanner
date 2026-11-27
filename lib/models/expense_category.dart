/// The categories Gemini may choose from (also used in the response schema).
enum ExpenseCategory {
  foodAndDrinks('Food & Drinks'),
  groceries('Groceries'),
  transport('Transport'),
  shopping('Shopping'),
  billsAndUtilities('Bills & Utilities'),
  health('Health'),
  entertainment('Entertainment'),
  other('Other');

  const ExpenseCategory(this.label);

  /// Human-readable name, exactly as Gemini returns it.
  final String label;

  /// All labels, in order. Handy for `Schema.enumString(enumValues: ...)`.
  static List<String> get labels => [for (final c in values) c.label];

  /// Turns Gemini's text back into a category. Unknown text becomes [other].
  static ExpenseCategory fromLabel(Object? text) {
    final wanted = text.toString().trim().toLowerCase();
    for (final c in values) {
      if (c.label.toLowerCase() == wanted || c.name.toLowerCase() == wanted) {
        return c;
      }
    }
    return other;
  }
}
