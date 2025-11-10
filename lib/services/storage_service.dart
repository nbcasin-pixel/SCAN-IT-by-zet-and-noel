import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

/// Service for persisting application data locally using SharedPreferences
class StorageService {
  static const String _keyExpenses = 'expenses';
  static const String _keyBudgets = 'category_budgets';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyCurrentUser = 'current_user';
  static const String _keyRememberMe = 'remember_me';
  static const String _keyRememberedEmail = 'remembered_email';
  static const String _keyRememberedPassword = 'remembered_password';
  static const String _keyOnboardingCompleted = 'onboarding_completed';

  /// Save expenses to local storage
  static Future<void> saveExpenses(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    final expensesJson = expenses.map((e) => {
      'id': e.id,
      'vendor': e.vendor,
      'amount': e.amount,
      'date': e.date.toIso8601String(),
      'category': e.category,
    }).toList();
    await prefs.setString(_keyExpenses, jsonEncode(expensesJson));
  }

  /// Load expenses from local storage
  static Future<List<Expense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final expensesJson = prefs.getString(_keyExpenses);
    if (expensesJson == null) return [];
    
    try {
      final List<dynamic> decoded = jsonDecode(expensesJson);
      return decoded.map((e) => Expense(
        id: e['id'] as String,
        vendor: e['vendor'] as String,
        amount: (e['amount'] as num).toDouble(),
        date: DateTime.parse(e['date'] as String),
        category: e['category'] as String,
      )).toList();
    } catch (e) {
      return [];
    }
  }

  /// Save category budgets to local storage
  static Future<void> saveBudgets(Map<String, double> budgets) async {
    final prefs = await SharedPreferences.getInstance();
    final budgetsJson = budgets.map((key, value) => MapEntry(key, value));
    await prefs.setString(_keyBudgets, jsonEncode(budgetsJson));
  }

  /// Load category budgets from local storage
  static Future<Map<String, double>> loadBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    final budgetsJson = prefs.getString(_keyBudgets);
    if (budgetsJson == null) {
      // Return default budgets if none exist
      return {
        'Dining': 100.0,
        'Groceries': 200.0,
        'Transportation': 120.0,
        'Utilities': 150.0,
        'Other': 100.0,
      };
    }
    
    try {
      final Map<String, dynamic> decoded = jsonDecode(budgetsJson);
      return decoded.map((key, value) => MapEntry(key, (value as num).toDouble()));
    } catch (e) {
      return {
        'Dining': 100.0,
        'Groceries': 200.0,
        'Transportation': 120.0,
        'Utilities': 150.0,
        'Other': 100.0,
      };
    }
  }

  /// Save login state
  static Future<void> saveLoginState(bool isLoggedIn, {String? userEmail}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, isLoggedIn);
    if (userEmail != null) {
      await prefs.setString(_keyCurrentUser, userEmail);
    }
  }

  /// Load login state
  static Future<bool> loadLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Get current user email
  static Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrentUser);
  }

  /// Clear all stored data (for logout)
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyCurrentUser);
    // Note: We keep expenses and budgets even after logout for testing
  }

  /// Save remembered credentials
  static Future<void> saveRememberedCredentials(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRememberMe, true);
    await prefs.setString(_keyRememberedEmail, email);
    await prefs.setString(_keyRememberedPassword, password);
  }

  /// Clear remembered credentials
  static Future<void> clearRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRememberMe, false);
    await prefs.remove(_keyRememberedEmail);
    await prefs.remove(_keyRememberedPassword);
  }

  /// Check if remember me is enabled
  static Future<bool> isRememberMeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyRememberMe) ?? false;
  }

  /// Get remembered email
  static Future<String?> getRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRememberedEmail);
  }

  /// Get remembered password
  static Future<String?> getRememberedPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRememberedPassword);
  }

  /// Save onboarding completion status
  static Future<void> saveOnboardingStatus(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingCompleted, completed);
  }

  /// Load onboarding completion status
  static Future<bool> loadOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingCompleted) ?? false;
  }
}

