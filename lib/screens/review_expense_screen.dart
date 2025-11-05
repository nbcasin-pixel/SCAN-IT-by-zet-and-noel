import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/app_state_provider.dart';
import '../state/app_state.dart';
import '../models/expense.dart';
import '../utils/date_formatter.dart';

/// Review expense screen - allows user to review and edit scanned receipt data
class ReviewExpenseScreen extends StatefulWidget {
  final String initialVendor;
  final double initialAmount;
  final DateTime initialDate;
  final String initialCategory;
  
  const ReviewExpenseScreen({
    super.key,
    required this.initialVendor,
    required this.initialAmount,
    required this.initialDate,
    required this.initialCategory,
  });

  @override
  State<ReviewExpenseScreen> createState() => _ReviewExpenseScreenState();
}

class _ReviewExpenseScreenState extends State<ReviewExpenseScreen> {
  late final TextEditingController _vendor;
  late final TextEditingController _amount;
  late DateTime _date;
  late String _category;

  @override
  void initState() {
    super.initState();
    _vendor = TextEditingController(text: widget.initialVendor);
    _amount = TextEditingController(text: widget.initialAmount.toStringAsFixed(2));
    _date = widget.initialDate;
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _vendor.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateProvider.of(context);
    final List<String> categories = state.categoryBudgets.keys.toList();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Review Expense'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _vendor,
                      decoration: const InputDecoration(
                        labelText: 'Vendor',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixIcon: Icon(Icons.payments_outlined),
                        prefixText: '₱ ',
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                          initialDate: _date,
                        );
                        if (picked != null) setState(() => _date = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.event_outlined),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(formatDate(_date), style: const TextStyle(fontWeight: FontWeight.w600)),
                            const Icon(Icons.calendar_today_outlined),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((c) {
                        final bool selected = _category == c;
                        return ChoiceChip(
                          label: Text(c),
                          selected: selected,
                          onSelected: (_) => setState(() => _category = c),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () async {
                final double? amt = double.tryParse(_amount.text);
                if (amt == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid amount')),
                  );
                  return;
                }
                await state.addExpense(Expense(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  vendor: _vendor.text.trim().isEmpty ? 'Unknown Vendor' : _vendor.text.trim(),
                  amount: amt,
                  date: _date,
                  category: _category,
                ));
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Expense saved')),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ),
        ),
      ),
    );
  }
}

