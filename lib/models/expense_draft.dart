import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'expense_category.dart';

/// What Gemini (or demo mode) read from a receipt, before the user reviews it.
///
/// Every field has a safe default, so a half-read receipt still opens the form.
class ExpenseDraft extends Equatable {
  const ExpenseDraft({
    required this.isReceipt,
    required this.date,
    this.merchant = '',
    this.total,
    this.currency = 'INR',
    this.category = ExpenseCategory.other,
    this.confidence = 0,
    this.isDemoData = false,
  });

  final bool isReceipt;
  final String merchant;
  final double? total;
  final String currency;
  final DateTime date;
  final ExpenseCategory category;

  /// 0 to 1: how sure Gemini is about what it read.
  final double confidence;

  /// True when this came from offline demo mode instead of a live Gemini call.
  final bool isDemoData;

  /// Below this, the review screen asks the user to double-check.
  static const lowConfidence = 0.6;
  bool get needsDoubleCheck => confidence < lowConfidence;

  /// Builds a draft from Gemini's JSON. Never throws: odd or missing fields
  /// fall back to defaults (today's date, "Other", INR, ...).
  factory ExpenseDraft.fromJson(
    Object? json, {
    bool isDemoData = false,
    DateTime? today,
  }) {
    final map = json is Map ? json : const {};
    return ExpenseDraft(
      isReceipt: map['isReceipt'] == true,
      merchant: _text(map['merchant']),
      total: _number(map['total']),
      currency: _currency(map['currency']),
      date: _date(map['date']) ?? _dateOnly(today ?? DateTime.now()),
      category: ExpenseCategory.fromLabel(map['category']),
      confidence: (_number(map['confidence']) ?? 0).clamp(0, 1).toDouble(),
      isDemoData: isDemoData,
    );
  }

  /// Same as [ExpenseDraft.fromJson], but starts from Gemini's raw text.
  /// Text that isn't valid JSON gives an empty "not a receipt" draft.
  factory ExpenseDraft.fromGeminiText(String? text, {bool isDemoData = false}) {
    Object? json;
    try {
      json = jsonDecode(text ?? '');
    } on FormatException {
      json = null;
    }
    return ExpenseDraft.fromJson(json, isDemoData: isDemoData);
  }

  static String _text(Object? value) => value is String ? value.trim() : '';

  static double? _number(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      // Handles "₹1,234.50" or "Rs. 99".
      return double.tryParse(value.replaceAll(RegExp(r'[^0-9.\-]'), ''));
    }
    return null;
  }

  static String _currency(Object? value) {
    final code = _text(value).toUpperCase();
    return RegExp(r'^[A-Z]{3}$').hasMatch(code) ? code : 'INR';
  }

  static DateTime? _date(Object? value) {
    final parsed = DateTime.tryParse(_text(value));
    return parsed == null ? null : _dateOnly(parsed);
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  List<Object?> get props => [
    isReceipt,
    merchant,
    total,
    currency,
    date,
    category,
    confidence,
    isDemoData,
  ];
}
