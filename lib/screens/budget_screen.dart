import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/app_state_provider.dart';
import '../state/app_state.dart';
import '../models/expense.dart';
import '../utils/date_formatter.dart';
import '../services/budget_insights_service.dart';
import '../widgets/budget_alert_widget.dart';

/// Budget management screen with category budgets and expense tracking
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  static const Map<String, IconData> categoryIcons = {
    'Dining': Icons.restaurant,
    'Groceries': Icons.shopping_cart,
    'Transportation': Icons.directions_car,
    'Utilities': Icons.lightbulb_outline,
    'Other': Icons.category,
  };

  static const Map<String, Color> categoryColors = {
    'Dining': AppColors.dining,
    'Groceries': AppColors.groceries,
    'Transportation': AppColors.transportation,
    'Utilities': AppColors.utilities,
    'Other': AppColors.other,
  };

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateProvider.of(context);
    final entries = state.categoryBudgets.entries.toList();
    final totalBudget = state.totalBudget;
    final totalSpent = state.totalSpent;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Budget Management', style: TextStyle(fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Budget Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
                          SizedBox(width: 12),
                          Text(
                            'Total Budget',
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => _showEditTotalBudgetDialog(context, entries),
                        icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                        tooltip: 'Edit Budget',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '₱${totalBudget.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      minHeight: 12,
                      value: totalBudget <= 0 ? 0 : (totalSpent / totalBudget).clamp(0, 1),
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        totalSpent > totalBudget ? Colors.redAccent : Colors.greenAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Spent: ₱${totalSpent.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      Text(
                        '${totalBudget <= 0 ? 0 : ((totalSpent / totalBudget) * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            // Budget Alerts Section
            _BudgetAlertsSection(state: state),
            const SizedBox(height: 24),
            const Text(
              'Categories',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            // Category Budget Cards
            ...entries.map((entry) {
              final spent = state.spentInCategory(entry.key);
              final budget = entry.value;
              final pct = (budget <= 0 ? 0.0 : (spent / budget).clamp(0.0, 1.0)).toDouble();
              final overBudget = spent > budget;
              final categoryExpenses = state.expenses
                  .where((e) => e.category == entry.key)
                  .toList();

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _BudgetCategoryCard(
                  category: entry.key,
                  spent: spent,
                  budget: budget,
                  percentage: pct,
                  icon: categoryIcons[entry.key] ?? Icons.category,
                  color: categoryColors[entry.key] ?? Colors.grey,
                  overBudget: overBudget,
                  expenses: categoryExpenses,
                  onBudgetChanged: (newBudget) async => await state.setBudget(entry.key, newBudget),
                  onAddExpense: () => _showAddExpenseDialog(context, entry.key),
                  onViewExpenses: () => _showExpensesListDialog(context, entry.key, categoryExpenses, categoryColors[entry.key] ?? Colors.grey),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  static void _showEditTotalBudgetDialog(BuildContext context, List<MapEntry<String, double>> entries) {
    final state = AppStateProvider.of(context);
    final currentTotal = state.totalBudget;
    final totalController = TextEditingController(text: currentTotal.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Total Budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your total monthly budget:',
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: totalController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Total Budget (₱)',
                prefixIcon: const Icon(Icons.account_balance_wallet),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                helperText: 'Will be distributed among categories',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final newTotal = double.tryParse(totalController.text);
              if (newTotal != null && newTotal > 0) {
                await state.setTotalBudget(newTotal);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Budget set to ₱${newTotal.toStringAsFixed(2)}')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid amount')),
                );
              }
            },
            child: const Text('Set Budget'),
          ),
        ],
      ),
    );
  }

  static void _showAddExpenseDialog(BuildContext context, String category) {
    final vendorController = TextEditingController();
    final amountController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Expense - $category'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: vendorController,
                decoration: const InputDecoration(
                  labelText: 'Vendor/Store',
                  prefixIcon: Icon(Icons.store),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount (₱)',
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(formatDate(selectedDate)),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => selectedDate = picked);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final amount = double.tryParse(amountController.text);
              if (amount != null && amount > 0) {
                final state = AppStateProvider.of(context);
                await state.addExpense(Expense(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  vendor: vendorController.text.trim().isEmpty ? 'Manual Entry' : vendorController.text.trim(),
                  amount: amount,
                  date: selectedDate,
                  category: category,
                ));
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Expense added successfully')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid amount')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  static void _showExpensesListDialog(BuildContext context, String category, List<Expense> expenses, Color color) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$category Expenses'),
        content: SizedBox(
          width: double.maxFinite,
          child: expenses.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No expenses yet')),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: expenses.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withOpacity(0.2),
                        child: Icon(Icons.receipt, color: color, size: 20),
                      ),
                      title: Text(expense.vendor),
                      subtitle: Text(formatDate(expense.date)),
                      trailing: Text(
                        '₱${expense.amount.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      onLongPress: () => _showDeleteExpenseDialog(context, expense),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  static void _showDeleteExpenseDialog(BuildContext context, Expense expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to delete this expense?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(expense.vendor, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    '₱${expense.amount.toStringAsFixed(2)} • ${expense.category}',
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  Text(
                    formatDate(expense.date),
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final state = AppStateProvider.of(context);
              await state.deleteExpense(expense.id);
              if (context.mounted) {
                Navigator.pop(context);
                if (Navigator.canPop(context)) Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Expense deleted')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

/// Budget category card widget
class _BudgetCategoryCard extends StatefulWidget {
  final String category;
  final double spent;
  final double budget;
  final double percentage;
  final IconData icon;
  final Color color;
  final bool overBudget;
  final List<Expense> expenses;
  final Future<void> Function(double) onBudgetChanged;
  final VoidCallback onAddExpense;
  final VoidCallback onViewExpenses;

  const _BudgetCategoryCard({
    required this.category,
    required this.spent,
    required this.budget,
    required this.percentage,
    required this.icon,
    required this.color,
    required this.overBudget,
    required this.expenses,
    required this.onBudgetChanged,
    required this.onAddExpense,
    required this.onViewExpenses,
  });

  @override
  State<_BudgetCategoryCard> createState() => _BudgetCategoryCardState();
}

class _BudgetCategoryCardState extends State<_BudgetCategoryCard> {
  late TextEditingController _controller;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.budget.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, color: widget.color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.category,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₱${widget.spent.toStringAsFixed(2)} of ₱${widget.budget.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: widget.overBudget ? Colors.red : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isEditing = !_isEditing),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _isEditing ? Icons.check : Icons.edit,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (_isEditing) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Budget Amount (₱)',
                prefixText: '₱',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
              ),
              onSubmitted: (text) async {
                final v = double.tryParse(text);
                if (v != null && v >= 0) {
                  await widget.onBudgetChanged(v);
                  setState(() => _isEditing = false);
                }
              },
            ),
          ],
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 14,
              value: widget.percentage,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.overBudget ? Colors.redAccent : widget.color,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.overBudget
                    ? 'Over budget!'
                    : 'Remaining: ₱${(widget.budget - widget.spent).toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 12,
                  color: widget.overBudget ? Colors.red : Colors.black54,
                  fontWeight: widget.overBudget ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              Text(
                '${(widget.percentage * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: widget.overBudget ? Colors.red : AppColors.primary,
                ),
              ),
            ],
          ),
          if (widget.expenses.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${widget.expenses.length} transaction${widget.expenses.length != 1 ? 's' : ''}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                TextButton.icon(
                  onPressed: widget.onViewExpenses,
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('View All'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
              ],
            ),
            ...widget.expenses.take(2).map((expense) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: InkWell(
                  onTap: () => BudgetScreen._showDeleteExpenseDialog(context, expense),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                    child: Row(
                      children: [
                        Icon(Icons.receipt, size: 16, color: widget.color.withOpacity(0.6)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            expense.vendor,
                            style: const TextStyle(fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '₱${expense.amount.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.delete_outline, size: 14, color: Colors.red.shade400),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
            if (widget.expenses.length > 2)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+${widget.expenses.length - 2} more',
                  style: const TextStyle(fontSize: 11, color: Colors.black45, fontStyle: FontStyle.italic),
                ),
              ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: widget.onAddExpense,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Expense'),
              style: OutlinedButton.styleFrom(
                foregroundColor: widget.color,
                side: BorderSide(color: widget.color),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Budget Alerts Section Widget
class _BudgetAlertsSection extends StatelessWidget {
  final AppState state;

  const _BudgetAlertsSection({required this.state});

  @override
  Widget build(BuildContext context) {
    // Calculate spent amounts per category
    final spentByCategory = <String, double>{};
    for (var category in state.categoryBudgets.keys) {
      spentByCategory[category] = state.spentInCategory(category);
    }

    // Get alerts
    final alerts = BudgetInsightsService.getBudgetAlerts(
      state.categoryBudgets,
      spentByCategory,
    );

    if (alerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '⚠️ Budget Alerts',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 12),
        ...alerts.map((alert) => BudgetAlertWidget(alert: alert)),
      ],
    );
  }
}

