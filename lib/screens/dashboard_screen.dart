import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../constants/app_colors.dart';
import '../state/app_state_provider.dart';
import '../state/app_state.dart';
import '../services/receipt_scanner_service.dart';
import '../services/budget_insights_service.dart';
import '../widgets/scanning_dialog.dart';
import '../widgets/logout_confirmation_dialog.dart';
import '../widgets/budget_alert_widget.dart';
import '../widgets/recommendation_card.dart';
import 'budget_screen.dart';
import 'summary_screen.dart';
import 'review_expense_screen.dart';
import 'front_screen.dart';
import 'insights_screen.dart';

/// Dashboard screen - main screen after login
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateProvider.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('SCAN-IT!', style: TextStyle(fontWeight: FontWeight.w700)),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Summary',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SummaryScreen()),
              );
            },
            icon: const Icon(Icons.bar_chart_rounded),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              final shouldLogout = await LogoutConfirmationDialog.show(context);
              if (shouldLogout && context.mounted) {
                await state.logout();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const FrontScreen()),
                    (_) => false,
                  );
                }
              }
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // Stats Cards
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 140,
                            decoration: BoxDecoration(
                              color: AppColors.inputBackground,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
                              ],
                            ),
                            child: Center(
                              child: Text(
                                'Total Spent\n₱${state.totalSpent.toStringAsFixed(2)}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            height: 140,
                            decoration: BoxDecoration(
                              color: AppColors.inputBackground,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
                              ],
                            ),
                            child: Center(
                              child: Text(
                                'Budget\n₱${state.totalBudget.toStringAsFixed(2)}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Budget Insights Section
                    _BudgetInsightsSection(state: state),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            // Action Buttons (Fixed at bottom)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Gallery button
                  GestureDetector(
                    onTap: () => _openGallery(context),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                        ],
                      ),
                      child: const Icon(Icons.photo_library, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Camera button
                  GestureDetector(
                    onTap: () => _scanReceiptWithCamera(context),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
                        ],
                      ),
                      child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Budget button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const BudgetScreen()),
                      );
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                        ],
                      ),
                      child: const Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Open gallery and scan receipt
  static Future<void> _openGallery(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      
      if (image == null || !context.mounted) return;

      // Show scanning dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: ScanningDialog()),
      );

      final Uint8List imageBytes = await image.readAsBytes();
      final result = await ReceiptScannerService.scanReceipt(
        imagePath: image.path,
        imageBytes: imageBytes,
      );

      if (!context.mounted) return;
      Navigator.of(context).pop(); // Close scanning dialog

      // Navigate to review screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReviewExpenseScreen(
            initialVendor: result['vendor'] as String,
            initialAmount: (result['amount'] as num).toDouble(),
            initialDate: DateTime.parse(result['date'] as String),
            initialCategory: result['category'] as String,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop(); // Close scanning dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error scanning receipt: $e')),
      );
    }
  }

  /// Scan receipt with camera
  static Future<void> _scanReceiptWithCamera(BuildContext context) async {
    final ImagePicker picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null || !context.mounted) return;

      // Show scanning dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: ScanningDialog()),
      );

      final Uint8List imageBytes = await image.readAsBytes();
      final result = await ReceiptScannerService.scanReceipt(
        imagePath: image.path,
        imageBytes: imageBytes,
      );

      if (!context.mounted) return;
      Navigator.of(context).pop(); // Close scanning dialog

      // Navigate to review screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReviewExpenseScreen(
            initialVendor: result['vendor'] as String,
            initialAmount: (result['amount'] as num).toDouble(),
            initialDate: DateTime.parse(result['date'] as String),
            initialCategory: result['category'] as String,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop(); // Close scanning dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error scanning receipt: $e')),
      );
    }
  }
}

/// Budget Insights Section Widget
class _BudgetInsightsSection extends StatelessWidget {
  final AppState state;

  const _BudgetInsightsSection({required this.state});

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

    // Get recommendations
    final recommendations = BudgetInsightsService.generateRecommendations(
      state.categoryBudgets,
      spentByCategory,
      state.expenses,
    );

    // Show top 3 alerts and top 2 recommendations
    final topAlerts = alerts.take(3).toList();
    final topRecommendations = recommendations.take(2).toList();

    if (topAlerts.isEmpty && topRecommendations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Budget Insights',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const InsightsScreen()),
                );
              },
              child: const Text(
                'View All',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Alerts
        if (topAlerts.isNotEmpty) ...[
          ...topAlerts.map((alert) => BudgetAlertWidget(alert: alert)),
          const SizedBox(height: 8),
        ],
        // Recommendations
        if (topRecommendations.isNotEmpty) ...[
          ...topRecommendations.map(
            (rec) => RecommendationCard(recommendation: rec),
          ),
        ],
      ],
    );
  }
}

