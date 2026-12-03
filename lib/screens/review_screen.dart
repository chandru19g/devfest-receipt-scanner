import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubits/expenses_cubit.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';
import '../models/expense_draft.dart';
import '../widgets/banners.dart';
import '../widgets/brand.dart';
import '../widgets/category_icon.dart';
import '../widgets/money.dart';

/// The form Gemini prefills. The user checks it, fixes mistakes, and saves.
///
/// Pops `true` when saved, `false` for "Retake".
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.draft});

  final ExpenseDraft draft;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _merchant = TextEditingController(text: widget.draft.merchant);
  late final _total = TextEditingController(
    text: widget.draft.total?.toStringAsFixed(2) ?? '',
  );
  late final _currency = TextEditingController(text: widget.draft.currency);
  final _notes = TextEditingController();
  late DateTime _date = widget.draft.date;
  late ExpenseCategory _category = widget.draft.category;

  @override
  void dispose() {
    _merchant.dispose();
    _total.dispose();
    _currency.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ExpensesCubit>().add(
      Expense(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        merchant: _merchant.text.trim(),
        total: double.parse(_total.text.replaceAll(',', '')),
        currency: _currency.text.trim().toUpperCase(),
        date: _date,
        category: _category,
        notes: _notes.text.trim(),
      ),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Expense saved')));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    return Scaffold(
      appBar: AppBar(title: const Text('Review expense')),
      bottomNavigationBar: _ActionBar(
        onRetake: () => Navigator.pop(context, false),
        onSave: _save,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            // Not a ListView: every field must be built so Save validates all.
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListenableBuilder(
                    listenable: Listenable.merge([_total, _currency]),
                    builder: (context, _) => _SummaryCard(
                      total: _totalPreview(),
                      confidence: draft.confidence,
                      unsure: draft.needsDoubleCheck,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (draft.isDemoData)
                    const InfoBanner(
                      icon: Icons.science_outlined,
                      text:
                          'Demo data: a saved Gemini response, not a live call.',
                    ),
                  if (draft.needsDoubleCheck)
                    const InfoBanner(
                      icon: Icons.warning_amber,
                      warning: true,
                      text:
                          "Gemini wasn't sure about this one. "
                          'Please double-check every field.',
                    ),
                  const SectionLabel('Details'),
                  TextFormField(
                    controller: _merchant,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Merchant',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Enter the merchant' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: ListenableBuilder(
                          listenable: _currency,
                          builder: (context, _) => TextFormField(
                            controller: _total,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Total',
                              prefixIcon: const Icon(Icons.payments_outlined),
                              prefixText: '${_symbol()} ',
                            ),
                            validator: (v) =>
                                double.tryParse(
                                      (v ?? '').replaceAll(',', ''),
                                    ) ==
                                    null
                                ? 'Enter an amount'
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _currency,
                          textCapitalization: TextCapitalization.characters,
                          maxLength: 3,
                          decoration: const InputDecoration(
                            labelText: 'Currency',
                            counterText: '',
                          ),
                          validator: (v) =>
                              RegExp(r'^[A-Za-z]{3}$').hasMatch(v ?? '')
                              ? null
                              : '3 letters',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon: Icon(Icons.event_outlined),
                        suffixIcon: Icon(Icons.edit_calendar_outlined),
                      ),
                      child: Text(DateFormat.yMMMd().format(_date)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionLabel('Category'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in ExpenseCategory.values)
                        ChoiceChip(
                          avatar: Icon(c.icon, size: 18),
                          label: Text(c.label),
                          selected: c == _category,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const SectionLabel('Notes'),
                  TextFormField(
                    controller: _notes,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Anything to remember? (optional)',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The total as typed, formatted for the summary card (or a dash).
  String _totalPreview() {
    final amount = double.tryParse(_total.text.replaceAll(',', ''));
    final code = _currency.text.trim().toUpperCase();
    if (amount == null) return '—';
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(code)) {
      return amount.toStringAsFixed(2);
    }
    return formatMoney(amount, code);
  }

  String _symbol() {
    final code = _currency.text.trim().toUpperCase();
    return code.length == 3 ? currencySymbol(code) : '';
  }
}

/// The gradient card at the top: the total and how sure Gemini was.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.confidence,
    required this.unsure,
  });

  final String total;
  final double confidence;
  final bool unsure;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final percent = (confidence.clamp(0, 1) * 100).round();
    return HeroCard(
      icon: Icons.receipt_long,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusPill(
            label: unsure ? 'Needs a check' : 'Read by Gemini',
            dotColor: unsure
                ? const Color(0xFFFBBC04)
                : const Color(0xFF34A853),
          ),
          const SizedBox(height: 14),
          Text(
            'Total paid',
            style: text.labelLarge?.copyWith(
              color: onBrand.withValues(alpha: 0.85),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              total,
              style: text.displaySmall?.copyWith(
                color: onBrand,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Confidence',
                style: text.labelMedium?.copyWith(color: onBrand),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: confidence.clamp(0, 1).toDouble(),
                    minHeight: 6,
                    color: unsure ? const Color(0xFFFBBC04) : onBrand,
                    backgroundColor: onBrand.withValues(alpha: 0.2),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$percent%',
                style: text.labelMedium?.copyWith(
                  color: onBrand,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Retake and Save, pinned to the bottom of the screen.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.onRetake, required this.onSave});

  final VoidCallback onRetake;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.replay),
                      label: const Text('Retake'),
                      onPressed: onRetake,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.check),
                      label: const Text('Save'),
                      onPressed: onSave,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
