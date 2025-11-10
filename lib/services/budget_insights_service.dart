import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../constants/app_colors.dart';

/// Budget recommendation data model
class BudgetRecommendation {
  final String title;
  final String message;
  final String category;
  final RecommendationType type;
  final double? amount;
  final String? action;

  BudgetRecommendation({
    required this.title,
    required this.message,
    required this.category,
    required this.type,
    this.amount,
    this.action,
  });
}

enum RecommendationType {
  warning,      // Approaching or over budget
  success,      // Under budget, doing well
  insight,      // Spending pattern observation
  tip,          // Actionable advice
}

/// Budget alert data model
class BudgetAlert {
  final String category;
  final double spent;
  final double budget;
  final double percentage;
  final AlertLevel level;
  final String message;

  BudgetAlert({
    required this.category,
    required this.spent,
    required this.budget,
    required this.percentage,
    required this.level,
    required this.message,
  });
}

enum AlertLevel {
  safe,      // 0-79%
  warning,  // 80-94%
  critical, // 95-99%
  exceeded, // 100%+
}

/// Service for analyzing spending patterns and generating budget insights
class BudgetInsightsService {
  /// Get budget alerts for all categories
  static List<BudgetAlert> getBudgetAlerts(
    Map<String, double> budgets,
    Map<String, double> spent,
  ) {
    final alerts = <BudgetAlert>[];

    for (var entry in budgets.entries) {
      final category = entry.key;
      final budget = entry.value;
      final categorySpent = spent[category] ?? 0.0;
      final percentage = budget > 0 ? (categorySpent / budget) : 0.0;

      AlertLevel level;
      String message;

      if (percentage >= 1.0) {
        level = AlertLevel.exceeded;
        final over = categorySpent - budget;
        message = 'You\'ve exceeded your $category budget by ₱${over.toStringAsFixed(0)}';
      } else if (percentage >= 0.95) {
        level = AlertLevel.critical;
        final remaining = budget - categorySpent;
        message = '⚠️ Critical: Only ₱${remaining.toStringAsFixed(0)} left in $category budget';
      } else if (percentage >= 0.80) {
        level = AlertLevel.warning;
        final remaining = budget - categorySpent;
        message = 'You\'ve spent ${(percentage * 100).toStringAsFixed(0)}% of your $category budget. ₱${remaining.toStringAsFixed(0)} remaining';
      } else {
        level = AlertLevel.safe;
        final remaining = budget - categorySpent;
        message = 'You have ₱${remaining.toStringAsFixed(0)} remaining in $category';
      }

      alerts.add(BudgetAlert(
        category: category,
        spent: categorySpent,
        budget: budget,
        percentage: percentage,
        level: level,
        message: message,
      ));
    }

    return alerts.where((a) => a.level != AlertLevel.safe).toList()
      ..sort((a, b) => b.percentage.compareTo(a.percentage));
  }

  /// Generate smart recommendations based on spending patterns
  static List<BudgetRecommendation> generateRecommendations(
    Map<String, double> budgets,
    Map<String, double> spent,
    List<Expense> expenses,
  ) {
    final recommendations = <BudgetRecommendation>[];

    // Analyze each category
    for (var entry in budgets.entries) {
      final category = entry.key;
      final budget = entry.value;
      final categorySpent = spent[category] ?? 0.0;
      final percentage = budget > 0 ? (categorySpent / budget) : 0.0;

      // Get category expenses
      final categoryExpenses = expenses.where((e) => e.category == category).toList();

      // Recommendation 1: Over budget warnings
      if (percentage >= 1.0) {
        final over = categorySpent - budget;
        recommendations.add(BudgetRecommendation(
          title: '⚠️ Budget Exceeded',
          message: 'You\'ve exceeded your $category budget by ₱${over.toStringAsFixed(0)}. Consider reducing spending in this category.',
          category: category,
          type: RecommendationType.warning,
          amount: over,
          action: _getCategoryAction(category, true),
        ));
      } else if (percentage >= 0.95) {
        recommendations.add(BudgetRecommendation(
          title: '🚨 Critical Alert',
          message: 'You\'re almost out of budget for $category! Only ₱${(budget - categorySpent).toStringAsFixed(0)} remaining.',
          category: category,
          type: RecommendationType.warning,
          action: _getCategoryAction(category, true),
        ));
      } else if (percentage >= 0.80) {
        recommendations.add(BudgetRecommendation(
          title: '⚠️ Budget Warning',
          message: 'You\'ve spent ${(percentage * 100).toStringAsFixed(0)}% of your $category budget. Slow down spending to stay within budget.',
          category: category,
          type: RecommendationType.warning,
          action: _getCategoryAction(category, true),
        ));
      }

      // Recommendation 2: Under budget success
      if (percentage < 0.5 && budget > 0) {
        final saved = budget - categorySpent;
        recommendations.add(BudgetRecommendation(
          title: '✅ Great Job!',
          message: 'You\'re ${((1 - percentage) * 100).toStringAsFixed(0)}% under budget in $category. You\'ve saved ₱${saved.toStringAsFixed(0)}!',
          category: category,
          type: RecommendationType.success,
          amount: saved,
        ));
      }

      // Recommendation 3: Spending pattern insights
      if (categoryExpenses.length >= 4) {
        final avgExpense = categorySpent / categoryExpenses.length;
        if (avgExpense > budget * 0.3) {
          recommendations.add(BudgetRecommendation(
            title: '📊 Spending Pattern',
            message: 'Your average $category expense is ₱${avgExpense.toStringAsFixed(0)}. Consider smaller, more frequent purchases.',
            category: category,
            type: RecommendationType.insight,
          ));
        }
      }

      // Recommendation 4: Weekly spending analysis
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      final weeklyExpenses = categoryExpenses.where((e) => e.date.isAfter(weekAgo)).toList();
      final weeklySpent = weeklyExpenses.fold(0.0, (sum, e) => sum + e.amount);
      
      if (weeklySpent > 0 && budget > 0) {
        final weeklyBudget = budget / 4; // Approximate weekly budget
        if (weeklySpent > weeklyBudget * 1.2) {
          recommendations.add(BudgetRecommendation(
            title: '📈 Weekly Trend',
            message: 'You spent ₱${weeklySpent.toStringAsFixed(0)} on $category this week, which is ${((weeklySpent / weeklyBudget) * 100).toStringAsFixed(0)}% of your weekly budget.',
            category: category,
            type: RecommendationType.insight,
            amount: weeklySpent,
          ));
        }
      }
    }

    // Recommendation 5: Budget rebalancing
    final totalBudget = budgets.values.fold(0.0, (sum, v) => sum + v);
    final totalSpent = spent.values.fold(0.0, (sum, v) => sum + v);
    
    if (totalSpent < totalBudget * 0.7) {
      // Find categories that are over and under budget
      final overCategories = <String>[];
      final underCategories = <String, double>{};
      
      for (var entry in budgets.entries) {
        final category = entry.key;
        final budget = entry.value;
        final categorySpent = spent[category] ?? 0.0;
        final percentage = budget > 0 ? (categorySpent / budget) : 0.0;
        
        if (percentage >= 1.0) {
          overCategories.add(category);
        } else if (percentage < 0.5) {
          underCategories[category] = budget - categorySpent;
        }
      }
      
      if (overCategories.isNotEmpty && underCategories.isNotEmpty) {
        final underCategory = underCategories.entries.first;
        recommendations.add(BudgetRecommendation(
          title: '💡 Budget Rebalancing',
          message: 'You\'re under budget in ${underCategory.key} (₱${underCategory.value.toStringAsFixed(0)} saved). Consider moving some budget to ${overCategories.first}.',
          category: underCategory.key,
          type: RecommendationType.tip,
          amount: underCategory.value,
        ));
      }
    }

    // Recommendation 6: Category-specific tips
    for (var entry in budgets.entries) {
      final category = entry.key;
      final categorySpent = spent[category] ?? 0.0;
      final budget = entry.value;
      final percentage = budget > 0 ? (categorySpent / budget) : 0.0;
      
      if (percentage > 0.7) {
        final tip = _getCategoryTip(category);
        if (tip != null) {
          recommendations.add(BudgetRecommendation(
            title: '💡 Money-Saving Tip',
            message: tip,
            category: category,
            type: RecommendationType.tip,
          ));
        }
      }
    }

    return recommendations;
  }

  /// Get category-specific action suggestions
  static String? _getCategoryAction(String category, bool isOverBudget) {
    if (isOverBudget) {
      switch (category) {
        case 'Dining':
          return 'Try cooking at home 2 more times per week';
        case 'Groceries':
          return 'Consider meal planning and buying in bulk';
        case 'Transportation':
          return 'Use public transport or carpool to save';
        case 'Utilities':
          return 'Reduce energy usage to lower bills';
        default:
          return 'Reduce spending in this category';
      }
    }
    return null;
  }

  /// Get category-specific money-saving tips
  static String? _getCategoryTip(String category) {
    switch (category) {
      case 'Dining':
        return 'Try cooking at home 2 more times per week to save ₱800/month. Meal prep on weekends can help!';
      case 'Groceries':
        return 'Your grocery spending is high. Consider buying in bulk, using coupons, or shopping at discount stores to save ₱500/month.';
      case 'Transportation':
        return 'Consider carpooling, using public transport, or biking for short trips. Could save ₱600/month on gas and parking.';
      case 'Utilities':
        return 'Reduce energy usage by turning off lights, using energy-efficient appliances, and adjusting thermostat. Save ₱300/month.';
      case 'Other':
        return 'Review your "Other" expenses. Many small purchases add up quickly. Track them to identify unnecessary spending.';
      default:
        return null;
    }
  }

  /// Get color for alert level
  static Color getAlertColor(AlertLevel level) {
    switch (level) {
      case AlertLevel.safe:
        return AppColors.groceries; // Green
      case AlertLevel.warning:
        return AppColors.transportation; // Yellow
      case AlertLevel.critical:
        return AppColors.dining; // Orange/Red
      case AlertLevel.exceeded:
        return AppColors.dining; // Red
    }
  }

  /// Get icon for recommendation type
  static String getRecommendationIcon(RecommendationType type) {
    switch (type) {
      case RecommendationType.warning:
        return '⚠️';
      case RecommendationType.success:
        return '✅';
      case RecommendationType.insight:
        return '📊';
      case RecommendationType.tip:
        return '💡';
    }
  }
}

