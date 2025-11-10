import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../state/app_state_provider.dart';
import '../../widgets/budget_input_field.dart';
import 'confirmation_screen.dart';
import '../dashboard_screen.dart';

/// Screen 2: Budget Setup
/// Core onboarding task where users set their category budgets
class BudgetSetupScreen extends StatefulWidget {
  const BudgetSetupScreen({super.key});

  @override
  State<BudgetSetupScreen> createState() => _BudgetSetupScreenState();
}

class _BudgetSetupScreenState extends State<BudgetSetupScreen>
    with SingleTickerProviderStateMixin {
  // Controllers for each category
  final Map<String, TextEditingController> _controllers = {
    'Dining': TextEditingController(text: '2500'),
    'Groceries': TextEditingController(text: '5000'),
    'Transportation': TextEditingController(text: '1500'),
    'Utilities': TextEditingController(text: '2000'),
    'Other': TextEditingController(text: '1000'),
  };

  // Category metadata
  static const Map<String, IconData> _categoryIcons = {
    'Dining': Icons.restaurant,
    'Groceries': Icons.shopping_cart,
    'Transportation': Icons.directions_car,
    'Utilities': Icons.lightbulb_outline,
    'Other': Icons.category,
  };

  static const Map<String, Color> _categoryColors = {
    'Dining': AppColors.dining,
    'Groceries': AppColors.groceries,
    'Transportation': AppColors.transportation,
    'Utilities': AppColors.utilities,
    'Other': AppColors.other,
  };

  static const Map<String, double> _suggestedAmounts = {
    'Dining': 2500,
    'Groceries': 5000,
    'Transportation': 1500,
    'Utilities': 2000,
    'Other': 1000,
  };

  double _totalBudget = 12000;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );
    _animationController.forward();

    // Listen to all controllers
    for (var controller in _controllers.values) {
      controller.addListener(_updateTotal);
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _animationController.dispose();
    super.dispose();
  }

  void _updateTotal() {
    double total = 0;
    for (var controller in _controllers.values) {
      final value = double.tryParse(controller.text) ?? 0;
      total += value;
    }
    setState(() {
      _totalBudget = total;
    });
  }

  Future<void> _continue() async {
    // Validate inputs
    bool hasError = false;
    for (var entry in _controllers.entries) {
      final value = double.tryParse(entry.value.text);
      if (value == null || value < 0) {
        hasError = true;
        break;
      }
    }

    if (hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid amounts for all categories'),
          backgroundColor: AppColors.dining,
        ),
      );
      return;
    }

    // Save budgets to state
    final state = AppStateProvider.of(context);
    for (var entry in _controllers.entries) {
      final value = double.tryParse(entry.value.text) ?? 0;
      await state.setBudget(entry.key, value);
    }

    // Mark onboarding as complete and navigate
    await state.completeOnboarding();
    
    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConfirmationScreen(totalBudget: _totalBudget),
        ),
      );
    }
  }

  void _skip() async {
    // Mark onboarding as complete so it doesn't show again
    final state = AppStateProvider.of(context);
    await state.skipOnboarding();
    
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Column(
            children: [
              // Progress Indicator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ProgressDot(isActive: false),
                    const SizedBox(width: 8),
                    _ProgressDot(isActive: true),
                    const SizedBox(width: 8),
                    _ProgressDot(isActive: false),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Text(
                      'Set Your Monthly Budget',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'How much do you plan to spend this month?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.black.withOpacity(0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Don\'t worry, you can always adjust these later.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.black.withOpacity(0.45),
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Budget Input Fields
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      ..._controllers.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: BudgetInputField(
                            category: entry.key,
                            icon: _categoryIcons[entry.key]!,
                            categoryColor: _categoryColors[entry.key]!,
                            controller: entry.value,
                            suggestedAmount: _suggestedAmounts[entry.key],
                            onChanged: (_) => _updateTotal(),
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: 8),
                      // Total Budget Display
                      Container(
                        padding: const EdgeInsets.all(24),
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
                          children: [
                            const Text(
                              'Total Monthly Budget',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white70,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 300),
                              tween: Tween<double>(begin: 0, end: _totalBudget),
                              builder: (context, value, child) {
                                return Text(
                                  '₱${value.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              // Bottom Actions
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _continue,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _skip,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'Skip this step',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black.withOpacity(0.5),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Progress dot indicator widget
class _ProgressDot extends StatelessWidget {
  final bool isActive;

  const _ProgressDot({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

