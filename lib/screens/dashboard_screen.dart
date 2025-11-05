import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../constants/app_colors.dart';
import '../state/app_state_provider.dart';
import '../state/app_state.dart';
import '../services/receipt_scanner_service.dart';
import '../widgets/scanning_dialog.dart';
import 'budget_screen.dart';
import 'summary_screen.dart';
import 'review_expense_screen.dart';
import 'front_screen.dart';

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
            tooltip: 'Settings',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Settings'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text('Logout'),
                        onTap: () async {
                          await state.logout();
                          if (context.mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (_) => const FrontScreen()),
                              (_) => false,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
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
            ),
            const SizedBox(height: 24),
            Row(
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
            const SizedBox(height: 24),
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

