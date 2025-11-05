import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/app_state_provider.dart';
import '../state/app_state.dart';
import '../models/expense.dart';
import '../utils/date_formatter.dart';
import 'budget_screen.dart';

/// Expense summary screen with statistics and insights
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateProvider.of(context);

    final totalTransactions = state.expenses.length;
    final averageTransaction = totalTransactions > 0 ? state.totalSpent / totalTransactions : 0;
    final totalSpent = state.totalSpent;
    final totalBudget = state.totalBudget;
    final remaining = totalBudget - totalSpent;

    // Find highest spending category
    String highestCategory = 'None';
    double highestAmount = 0;
    for (var category in state.categoryBudgets.keys) {
      final spent = state.spentInCategory(category);
      if (spent > highestAmount) {
        highestAmount = spent;
        highestCategory = category;
      }
    }

    // Find most expensive transaction
    Expense? mostExpensive;
    if (state.expenses.isNotEmpty) {
      mostExpensive = state.expenses.reduce((a, b) => a.amount > b.amount ? a : b);
    }

    // Category breakdown
    final Map<String, double> categorySpending = {};
    for (var category in state.categoryBudgets.keys) {
      categorySpending[category] = state.spentInCategory(category);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Expense Summary', style: TextStyle(fontWeight: FontWeight.w700)),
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
            const Text('Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Total Spent',
                    value: '₱${totalSpent.toStringAsFixed(2)}',
                    icon: Icons.payments,
                    color: AppColors.dining,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    title: 'Remaining',
                    value: '₱${remaining.toStringAsFixed(2)}',
                    icon: Icons.account_balance_wallet,
                    color: remaining >= 0 ? const Color(0xFF51CF66) : AppColors.dining,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Transactions',
                    value: totalTransactions.toString(),
                    icon: Icons.receipt_long,
                    color: AppColors.groceries,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    title: 'Average',
                    value: '₱${averageTransaction.toStringAsFixed(2)}',
                    icon: Icons.analytics,
                    color: AppColors.transportation,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text('Insights', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.trending_up, color: Colors.purple.shade700),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Top Spending Category', style: TextStyle(fontSize: 13, color: Colors.black54)),
                            const SizedBox(height: 4),
                            Text(
                              '$highestCategory (₱${highestAmount.toStringAsFixed(2)})',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (mostExpensive != null) ...[
                    const Divider(height: 32),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.shopping_bag, color: Colors.orange.shade700),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Biggest Expense', style: TextStyle(fontSize: 13, color: Colors.black54)),
                              const SizedBox(height: 4),
                              Text(
                                '${mostExpensive.vendor} (₱${mostExpensive.amount.toStringAsFixed(2)})',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Divider(height: 32),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: remaining >= 0 ? Colors.green.shade50 : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          remaining >= 0 ? Icons.check_circle : Icons.warning,
                          color: remaining >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Budget Status', style: TextStyle(fontSize: 13, color: Colors.black54)),
                            const SizedBox(height: 4),
                            Text(
                              remaining >= 0 ? 'Within budget ✓' : 'Over budget by ₱${(-remaining).toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: remaining >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text('Category Breakdown', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            ...categorySpending.entries.map((entry) {
              final percentage = (totalSpent > 0 ? (entry.value / totalSpent * 100) : 0.0).toDouble();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CategoryBreakdownItem(
                  category: entry.key,
                  amount: entry.value,
                  percentage: percentage,
                  icon: BudgetScreen.categoryIcons[entry.key] ?? Icons.category,
                  color: BudgetScreen.categoryColors[entry.key] ?? Colors.grey,
                ),
              );
            }).toList(),
            const SizedBox(height: 28),
            const Text('Recent Transactions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            if (state.expenses.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text('No transactions yet', style: TextStyle(color: Colors.black54)),
                ),
              )
            else
              ...state.expenses.take(5).map((expense) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (BudgetScreen.categoryColors[expense.category] ?? Colors.grey).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          BudgetScreen.categoryIcons[expense.category] ?? Icons.category,
                          color: BudgetScreen.categoryColors[expense.category] ?? Colors.grey,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expense.vendor,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${expense.category} • ${formatDate(expense.date)}',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₱${expense.amount.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ],
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }
}

/// Summary stat card widget
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Category breakdown item widget
class _CategoryBreakdownItem extends StatelessWidget {
  final String category;
  final double amount;
  final double percentage;
  final IconData icon;
  final Color color;

  const _CategoryBreakdownItem({
    required this.category,
    required this.amount,
    required this.percentage,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('₱${amount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13, color: Colors.black54)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
              ),
              const SizedBox(height: 4),
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (percentage / 100).clamp(0, 1),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

