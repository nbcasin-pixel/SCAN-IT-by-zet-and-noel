import 'package:flutter/foundation.dart';
import '../models/expense.dart';

/// Application state management using ChangeNotifier
/// Manages expenses, budgets, and authentication state
class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  final List<Expense> _expenses = <Expense>[];
  final Map<String, double> _categoryBudgets = <String, double>{
    'Dining': 100.0,
    'Groceries': 200.0,
    'Transportation': 120.0,
    'Utilities': 150.0,
    'Other': 100.0,
  };

  bool get isLoggedIn => _isLoggedIn;
  List<Expense> get expenses => List.unmodifiable(_expenses);
  Map<String, double> get categoryBudgets => Map.unmodifiable(_categoryBudgets);

  void login() {
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }

  void addExpense(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void deleteExpense(String expenseId) {
    _expenses.removeWhere((e) => e.id == expenseId);
    notifyListeners();
  }

  void setBudget(String category, double value) {
    _categoryBudgets[category] = value;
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
}

