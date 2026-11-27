import 'package:intl/intl.dart';

/// Formats an amount like ₹1,234.50 (or $12.00 for other currencies).
String formatMoney(double amount, String currency) =>
    NumberFormat.simpleCurrency(name: currency, locale: 'en_IN').format(amount);

/// Just the symbol, e.g. ₹ for INR.
String currencySymbol(String currency) =>
    NumberFormat.simpleCurrency(name: currency, locale: 'en_IN').currencySymbol;
