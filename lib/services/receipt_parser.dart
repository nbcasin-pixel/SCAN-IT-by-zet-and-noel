import 'dart:convert';
import '../utils/category_inference.dart';
import '../utils/date_formatter.dart';

/// Parses receipt data from various sources (Gemini JSON, OCR text, etc.)
class ReceiptParser {
  /// Parse Gemini AI JSON response
  static Map<String, dynamic> parseGeminiResponse(String jsonText) {
    try {
      // Try parsing as proper JSON first
      try {
        final json = jsonDecode(jsonText) as Map<String, dynamic>;
        return _validateAndNormalize(json);
      } catch (_) {
        // Fallback to regex parsing if JSON decode fails
        return _parseWithRegex(jsonText);
      }
    } catch (e) {
      print('Parse error: $e');
      return _getDefaultValues();
    }
  }

  /// Validate and normalize parsed data
  static Map<String, dynamic> _validateAndNormalize(Map<String, dynamic> data) {
    const validCategories = ['Dining', 'Groceries', 'Transportation', 'Utilities', 'Other'];
    
    return {
      'vendor': (data['vendor'] as String? ?? 'Unknown Vendor').trim(),
      'amount': (data['amount'] as num? ?? 0.0).toDouble(),
      'date': data['date'] as String? ?? DateTime.now().toIso8601String().split('T')[0],
      'category': validCategories.contains(data['category']) 
          ? (data['category'] as String) 
          : 'Other',
    };
  }

  /// Fallback regex parsing for non-standard JSON
  static Map<String, dynamic> _parseWithRegex(String jsonText) {
    final data = <String, dynamic>{};
    
    final vendorMatch = RegExp(r'"vendor"\s*:\s*"([^"]*)"').firstMatch(jsonText);
    final amountMatch = RegExp(r'"amount"\s*:\s*(\d+\.?\d*)').firstMatch(jsonText);
    final dateMatch = RegExp(r'"date"\s*:\s*"([^"]*)"').firstMatch(jsonText);
    final categoryMatch = RegExp(r'"category"\s*:\s*"([^"]*)"').firstMatch(jsonText);
    
    data['vendor'] = vendorMatch?.group(1) ?? 'Unknown Vendor';
    data['amount'] = double.tryParse(amountMatch?.group(1) ?? '0') ?? 0.0;
    data['date'] = dateMatch?.group(1) ?? DateTime.now().toIso8601String().split('T')[0];
    data['category'] = categoryMatch?.group(1) ?? 'Other';
    
    return _validateAndNormalize(data);
  }

  /// Default values when parsing fails
  static Map<String, dynamic> _getDefaultValues() {
    return {
      'vendor': 'Unknown Vendor',
      'amount': 0.0,
      'date': formatDate(DateTime.now()),
      'category': 'Other',
    };
  }
}

