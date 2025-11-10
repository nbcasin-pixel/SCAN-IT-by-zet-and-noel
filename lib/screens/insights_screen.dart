import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/app_state_provider.dart';
import '../state/app_state.dart';
import '../services/budget_insights_service.dart';
import '../widgets/budget_alert_widget.dart';
import '../widgets/recommendation_card.dart';

/// Detailed Budget Insights Screen
/// Shows all alerts, recommendations, and spending analysis
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);

    // Calculate spent amounts per category
    final spentByCategory = <String, double>{};
    for (var category in state.categoryBudgets.keys) {
      spentByCategory[category] = state.spentInCategory(category);
    }

    // Get all alerts
    final alerts = BudgetInsightsService.getBudgetAlerts(
      state.categoryBudgets,
      spentByCategory,
    );

    // Get all recommendations
    final recommendations = BudgetInsightsService.generateRecommendations(
      state.categoryBudgets,
      spentByCategory,
      state.expenses,
    );

    // Separate recommendations by type
    final warnings = recommendations.where((r) => r.type == RecommendationType.warning).toList();
    final successes = recommendations.where((r) => r.type == RecommendationType.success).toList();
    final insights = recommendations.where((r) => r.type == RecommendationType.insight).toList();
    final tips = recommendations.where((r) => r.type == RecommendationType.tip).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Budget Insights',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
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
                  const Text(
                    'Monthly Overview',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Budget',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            '₱${state.totalBudget.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Total Spent',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            '₱${state.totalSpent.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      minHeight: 10,
                      value: state.totalBudget > 0
                          ? (state.totalSpent / state.totalBudget).clamp(0.0, 1.0)
                          : 0,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        state.totalSpent > state.totalBudget
                            ? Colors.redAccent
                            : Colors.greenAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.totalBudget > 0
                        ? '${((state.totalSpent / state.totalBudget) * 100).toStringAsFixed(0)}% of monthly budget used'
                        : 'No budget set',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Budget Alerts Section
            if (alerts.isNotEmpty) ...[
              const Text(
                'Budget Alerts',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              ...alerts.map((alert) => BudgetAlertWidget(alert: alert)),
              const SizedBox(height: 24),
            ],

            // Warnings Section
            if (warnings.isNotEmpty) ...[
              const Text(
                '⚠️ Warnings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              ...warnings.map((rec) => RecommendationCard(recommendation: rec)),
              const SizedBox(height: 24),
            ],

            // Success Section
            if (successes.isNotEmpty) ...[
              const Text(
                '✅ Success Stories',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              ...successes.map((rec) => RecommendationCard(recommendation: rec)),
              const SizedBox(height: 24),
            ],

            // Insights Section
            if (insights.isNotEmpty) ...[
              const Text(
                '📊 Spending Insights',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              ...insights.map((rec) => RecommendationCard(recommendation: rec)),
              const SizedBox(height: 24),
            ],

            // Tips Section
            if (tips.isNotEmpty) ...[
              const Text(
                '💡 Money-Saving Tips',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              ...tips.map((rec) => RecommendationCard(recommendation: rec)),
              const SizedBox(height: 24),
            ],

            // Empty State
            if (alerts.isEmpty && recommendations.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.insights_outlined,
                        size: 64,
                        color: AppColors.black.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No insights yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black.withOpacity(0.5),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start tracking expenses to get personalized budget recommendations',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.black.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

