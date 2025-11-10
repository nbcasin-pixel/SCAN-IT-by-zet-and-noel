import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/budget_insights_service.dart';

/// Widget for displaying budget recommendations and tips
class RecommendationCard extends StatelessWidget {
  final BudgetRecommendation recommendation;

  const RecommendationCard({
    super.key,
    required this.recommendation,
  });

  @override
  Widget build(BuildContext context) {
    final icon = BudgetInsightsService.getRecommendationIcon(recommendation.type);
    final color = _getColor(recommendation.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    icon,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  recommendation.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Message
          Text(
            recommendation.message,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.black.withOpacity(0.7),
              height: 1.5,
            ),
          ),
          // Action (if available)
          if (recommendation.action != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 16,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      recommendation.action!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: color,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          // Amount (if available)
          if (recommendation.amount != null) ...[
            const SizedBox(height: 8),
            Text(
              recommendation.amount! > 0
                  ? 'Amount: ₱${recommendation.amount!.toStringAsFixed(0)}'
                  : 'Over by: ₱${(-recommendation.amount!).toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: recommendation.amount! > 0 ? AppColors.groceries : AppColors.dining,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getColor(RecommendationType type) {
    switch (type) {
      case RecommendationType.warning:
        return AppColors.dining; // Red
      case RecommendationType.success:
        return AppColors.groceries; // Green
      case RecommendationType.insight:
        return AppColors.primary; // Blue
      case RecommendationType.tip:
        return AppColors.transportation; // Yellow
    }
  }
}

