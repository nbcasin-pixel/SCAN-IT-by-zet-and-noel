import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../services/storage_service.dart';

/// Application state management using ChangeNotifier
/// Manages expenses, budgets, and authentication state
class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isInitialized = false;
  bool _hasCompletedOnboarding = false;
  final List<Expense> _expenses = <Expense>[];
  Map<String, double> _categoryBudgets = <String, double>{
    'Dining': 100.0,
    'Groceries': 200.0,
    'Transportation': 120.0,
    'Utilities': 150.0,
    'Other': 100.0,
  };

  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  List<Expense> get expenses => List.unmodifiable(_expenses);
  Map<String, double> get categoryBudgets => Map.unmodifiable(_categoryBudgets);

  /// Initialize app state by loading saved data
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // Load expenses
    _expenses.clear();
    _expenses.addAll(await StorageService.loadExpenses());
    
    // Load budgets
    _categoryBudgets = await StorageService.loadBudgets();
    
    // Load login state
    _isLoggedIn = await StorageService.loadLoginState();
    
    // Load onboarding status
    _hasCompletedOnboarding = await StorageService.loadOnboardingStatus();
    
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> login({String? userEmail}) async {
    _isLoggedIn = true;
    await StorageService.saveLoginState(true, userEmail: userEmail);
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    // Don't reset onboarding - it should only show on first app launch
    await StorageService.saveLoginState(false);
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    _expenses.insert(0, expense);
    await StorageService.saveExpenses(_expenses);
    notifyListeners();
  }

  Future<void> deleteExpense(String expenseId) async {
    _expenses.removeWhere((e) => e.id == expenseId);
    await StorageService.saveExpenses(_expenses);
    notifyListeners();
  }

  Future<void> setBudget(String category, double value) async {
    _categoryBudgets[category] = value;
    await StorageService.saveBudgets(_categoryBudgets);
    notifyListeners();
  }

  Future<void> setTotalBudget(double totalBudget) async {
    final currentTotal = _categoryBudgets.values.fold(0.0, (s, v) => s + v);
    if (currentTotal == 0) return;
    
    final ratio = totalBudget / currentTotal;
    _categoryBudgets = _categoryBudgets.map((key, value) => 
      MapEntry(key, value * ratio)
    );
    await StorageService.saveBudgets(_categoryBudgets);
    notifyListeners();
  }

  double get totalSpent {
    return _expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  double spentInCategory(String category) {
    return _expenses
        .where((e) => e.category == category)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get totalBudget {
    return _categoryBudgets.values.fold(0.0, (s, v) => s + v);
  }

  /// Mark onboarding as completed
  Future<void> completeOnboarding() async {
    _hasCompletedOnboarding = true;
    await StorageService.saveOnboardingStatus(true);
    notifyListeners();
  }

  /// Skip onboarding (also marks as completed)
  Future<void> skipOnboarding() async {
    _hasCompletedOnboarding = true;
    await StorageService.saveOnboardingStatus(true);
    notifyListeners();
  }
}

