import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/budget_insights_service.dart';

/// Widget for displaying budget alerts (warnings, critical, exceeded)
class BudgetAlertWidget extends StatelessWidget {
  final BudgetAlert alert;

  const BudgetAlertWidget({
    super.key,
    required this.alert,
  });

  @override
  Widget build(BuildContext context) {
    final color = BudgetInsightsService.getAlertColor(alert.level);
    final icon = _getIcon(alert.level);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                icon,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.category,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alert.message,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.black.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 6),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: alert.percentage.clamp(0.0, 1.0),
                    backgroundColor: color.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(alert.percentage * 100).toStringAsFixed(0)}% used',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getIcon(AlertLevel level) {
    switch (level) {
      case AlertLevel.warning:
        return '⚠️';
      case AlertLevel.critical:
        return '🚨';
      case AlertLevel.exceeded:
        return '❌';
      case AlertLevel.safe:
        return '✅';
    }
  }
}

