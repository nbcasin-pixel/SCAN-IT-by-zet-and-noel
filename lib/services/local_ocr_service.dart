import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import '../utils/category_inference.dart';
import '../utils/date_formatter.dart';

/// Local OCR service using Google ML Kit for on-device text recognition
class LocalOcrService {
  /// Extract receipt data from image using OCR
  static Future<Map<String, dynamic>?> extractReceiptData(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final textRecognizer = TextRecognizer();
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      final text = recognizedText.text;
      if (text.trim().isEmpty) return null;

      // Debug: Print OCR text
      print('=== OCR TEXT ===');
      print(text);
      print('================');

      final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      final fullTextLower = text.toLowerCase();

      // Extract vendor
      final vendor = _extractVendor(lines, fullTextLower);

      // Extract amount
      final amount = _extractAmount(text, lines, fullTextLower);

      // Extract date
      final date = _extractDate(text, fullTextLower);

      // Infer category
      final category = inferCategory(text, vendor);

      print('=== EXTRACTION RESULT ===');
      print('Vendor: $vendor');
      print('Amount: $amount');
      print('Date: ${formatDate(date)}');
      print('Category: $category');
      print('========================');

      return {
        'vendor': vendor.isEmpty || vendor == 'Unknown Vendor' ? 'Unknown Vendor' : vendor,
        'amount': amount ?? 0.0,
        'date': formatDate(date),
        'category': category,
      };
    } catch (e) {
      print('OCR Error: $e');
      return null;
    }
  }

  /// Extract vendor name from receipt text
  static String _extractVendor(List<String> lines, String fullTextLower) {
    String vendor = 'Unknown Vendor';
    bool foundReceivedFrom = false;
    
    for (int i = 0; i < lines.length; i++) {
      final lineLower = lines[i].toLowerCase();
      if (lineLower.contains('received from') || 
          lineLower.contains('received from:') || 
          RegExp(r'received\s+from').hasMatch(lineLower)) {
        final match = RegExp(r'received\s+from\s*:?\s*(.+)', caseSensitive: false).firstMatch(lines[i]);
        if (match != null && match.group(1) != null) {
          vendor = match.group(1)!.trim();
          vendor = vendor.replaceAll(RegExp(r'[^\w\s&/\-\.]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
          vendor = vendor.replaceAll(RegExp(r'\s+with\s+tin.*$', caseSensitive: true), '');
          vendor = vendor.replaceAll(RegExp(r'\s+tin.*$', caseSensitive: true), '');
          if (vendor.isNotEmpty && vendor.length > 2) {
            foundReceivedFrom = true;
            print('Found vendor (RECEIVED from): $vendor');
            break;
          }
        }
        if (i + 1 < lines.length && !foundReceivedFrom) {
          final nextLine = lines[i + 1].trim();
          if (nextLine.isNotEmpty && 
              !nextLine.toLowerCase().contains('tin') && 
              !nextLine.toLowerCase().contains('address') && 
              !nextLine.toLowerCase().contains('id address')) {
            vendor = nextLine.replaceAll(RegExp(r'[^\w\s&/\-\.]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
            vendor = vendor.replaceAll(RegExp(r'\s+with\s+tin.*$', caseSensitive: true), '');
            vendor = vendor.replaceAll(RegExp(r'\s+tin.*$', caseSensitive: true), '');
            if (vendor.isNotEmpty && vendor.length > 2) {
              foundReceivedFrom = true;
              print('Found vendor (next line): $vendor');
              break;
            }
          }
        }
      }
    }

    // Fallback vendor extraction
    if (!foundReceivedFrom) {
      final ignorePatterns = [
        r'official\s+receipt',
        r'service\s+invoice',
        r'sales\s+invoice',
        r'receipt\s+no',
        r'in\s+settlement\s+of\s+the\s+following',
        r'in\s+settlement',
        r'particulars',
        r'amount',
        r'vat',
        r'total',
        r'form\s+of\s+payment',
        r'check\s+no',
        r'bank',
        r'branch',
        r'printer',
        r'address',
        r'phone',
        r'tel',
        r'date\s+of',
        r'received\s+from',
        r'with\s+tin',
        r'id\s+address',
        r'engaged\s+in',
        r'business\s+style',
        r'pesos',
        r'full\s+payment',
        r'partial\s+payment',
      ];

      for (final line in lines) {
        final lineLower = line.toLowerCase();
        bool shouldSkip = false;
        for (final pattern in ignorePatterns) {
          if (RegExp(pattern, caseSensitive: false).hasMatch(lineLower)) {
            shouldSkip = true;
            break;
          }
        }
        if (shouldSkip) continue;
        if (RegExp(r'^[\d\s\-\/\.]+$').hasMatch(line)) continue;
        if (line.length < 3) continue;
        if (line == line.toUpperCase() && (line.contains('OF') || line.contains('THE') || line.contains('FOR'))) {
          continue;
        }

        vendor = line.replaceAll(RegExp(r'[^\w\s&/\-\.]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
        if (vendor.isNotEmpty && 
            vendor.length > 2 && 
            !vendor.toUpperCase().contains('PH PUR') && 
            !vendor.toUpperCase().contains('BGC') &&
            !vendor.toUpperCase().contains('SETTLEMENT') &&
            !vendor.toUpperCase().contains('FOLLOWING')) {
          print('Found vendor (fallback): $vendor');
          break;
        }
      }
    }

    return vendor;
  }

  /// Extract amount from receipt text using multiple patterns
  static double? _extractAmount(String text, List<String> lines, String fullTextLower) {
    final allAmounts = <double>[];

    // Pattern 1: "(P 150)" or "(P150)"
    final parenPattern = RegExp(r'\([\s]*P[\s]*(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)[\s]*\)', caseSensitive: false);
    for (final match in parenPattern.allMatches(text)) {
      final raw = match.group(1)!.replaceAll(',', '').replaceAll(RegExp(r'\s+'), '');
      final val = double.tryParse(raw);
      if (val != null && val > 0) {
        allAmounts.add(val);
        print('Found amount (paren): $val');
      }
    }

    // Pattern 2: "Amount Due"
    final amountDuePattern = RegExp(r'amount\s+due\s*:?\s*(?:₱|PHP|P)?\s*(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)', caseSensitive: false);
    final amountDueMatch = amountDuePattern.firstMatch(fullTextLower);
    if (amountDueMatch != null) {
      final raw = amountDueMatch.group(1)!.replaceAll(',', '').replaceAll(RegExp(r'\s+'), '');
      final val = double.tryParse(raw);
      if (val != null && val > 0) {
        allAmounts.add(val);
        print('Found amount (Amount Due): $val');
      }
    }

    // Pattern 3: Currency symbols
    final currencyPattern = RegExp(r'(?:₱|PHP|P)[\s]*(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)', caseSensitive: false);
    for (final match in currencyPattern.allMatches(text)) {
      final raw = match.group(1)!.replaceAll(',', '').replaceAll(RegExp(r'\s+'), '');
      final val = double.tryParse(raw);
      if (val != null && val > 0 && val < 1000000) {
        allAmounts.add(val);
      }
    }

    // Pattern 4: Numbers near "TOTAL", "Amount", "Sum"
    for (int i = 0; i < lines.length; i++) {
      final lineLower = lines[i].toLowerCase();
      if (lineLower.contains('total') || lineLower.contains('amount') || lineLower.contains('sum')) {
        final numberPattern = RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)');
        final matches = numberPattern.allMatches(lines[i]);
        for (final match in matches) {
          final raw = match.group(1)!.replaceAll(',', '').replaceAll(RegExp(r'\s+'), '');
          final val = double.tryParse(raw);
          if (val != null && val > 0 && val < 1000000) {
            allAmounts.add(val);
          }
        }
        if (i + 1 < lines.length) {
          final nextMatches = numberPattern.allMatches(lines[i + 1]);
          for (final match in nextMatches) {
            final raw = match.group(1)!.replaceAll(',', '').replaceAll(RegExp(r'\s+'), '');
            final val = double.tryParse(raw);
            if (val != null && val > 0 && val < 1000000) {
              allAmounts.add(val);
            }
          }
        }
      }
    }

    // Pattern 5: "the sum of"
    final sumPattern = RegExp(r'the\s+sum\s+of[^\d]*\([\s]*P[\s]*(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)\)', caseSensitive: false);
    final sumMatch = sumPattern.firstMatch(fullTextLower);
    if (sumMatch != null) {
      final raw = sumMatch.group(1)!.replaceAll(',', '').replaceAll(RegExp(r'\s+'), '');
      final val = double.tryParse(raw);
      if (val != null && val > 0) {
        allAmounts.add(val);
        print('Found amount (sum of): $val');
      }
    }

    // Pattern 6: Handle split-lines like "(P" on one line and number on next
    for (int i = 0; i < lines.length; i++) {
      final l = lines[i].trim().toUpperCase();
      if (l == '(P' || l == '( P' || l == 'P' || l == 'P)') {
        for (int j = 1; j <= 2 && i + j < lines.length; j++) {
          final next = lines[i + j];
          final m = RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.[0-9]{1,2})?|\d+(?:\.[0-9]{1,2})?)').firstMatch(next);
          if (m != null) {
            final raw = m.group(1)!.replaceAll(',', '');
            final val = double.tryParse(raw);
            if (val != null && val > 0) {
              allAmounts.add(val);
              print('Found amount (split P): $val');
              break;
            }
          }
        }
      }
      // Pattern 7: Hash-prefixed totals
      final hashMatch = RegExp(r'#\s*(\d{2,})').firstMatch(lines[i]);
      if (hashMatch != null) {
        final candidate = double.tryParse(hashMatch.group(1)!);
        if (candidate != null && candidate > 20 && candidate < 1000000) {
          allAmounts.add(candidate);
          print('Found amount (hash): $candidate');
        }
      }
    }

    allAmounts.removeWhere((a) => a < 0.01);
    allAmounts.sort();
    final amount = allAmounts.isNotEmpty ? allAmounts.last : 0.0;
    print('Final amount: $amount (from ${allAmounts.length} candidates)');
    return amount;
  }

  /// Extract date from receipt text
  static DateTime _extractDate(String text, String fullTextLower) {
    DateTime date = DateTime.now();

    // Pattern 1: "25-02 , 2024" with spaces/comma
    final datePattern1 = RegExp(r'(\d{1,2})\s*[-\/]\s*(\d{1,2})\s*[,\s]+\s*(\d{4})');
    final dateMatch = datePattern1.firstMatch(text);
    if (dateMatch != null) {
      try {
        final d = int.parse(dateMatch.group(1)!);
        final m = int.parse(dateMatch.group(2)!);
        int y = int.parse(dateMatch.group(3)!);
        if (m >= 1 && m <= 12 && d >= 1 && d <= 31 && y >= 2000 && y <= 2100) {
          date = DateTime(y, m, d);
          print('Found date (pattern1): ${dateMatch.group(1)}-${dateMatch.group(2)}-${dateMatch.group(3)}');
          return date;
        }
      } catch (e) {
        print('Date parse error (pattern1): $e');
      }
    }

    // Pattern 2: "25-02-2024" without comma
    final datePattern2 = RegExp(r'(\d{1,2})[-\/](\d{1,2})[-\/](\d{4})');
    final dateMatch2 = datePattern2.firstMatch(text);
    if (dateMatch2 != null) {
      try {
        final d = int.parse(dateMatch2.group(1)!);
        final m = int.parse(dateMatch2.group(2)!);
        int y = int.parse(dateMatch2.group(3)!);
        if (m >= 1 && m <= 12 && d >= 1 && d <= 31 && y >= 2000 && y <= 2100) {
          date = DateTime(y, m, d);
          print('Found date (pattern2): ${dateMatch2.group(1)}-${dateMatch2.group(2)}-${dateMatch2.group(3)}');
          return date;
        }
      } catch (e) {
        print('Date parse error (pattern2): $e');
      }
    }

    // Pattern 3: Date field label
    final dateFieldPattern = RegExp(r'date\s*:?\s*(\d{1,2})\s*[-\/]\s*(\d{1,2})\s*[-\/,\s]+\s*(\d{4})', caseSensitive: false);
    final dateFieldMatch = dateFieldPattern.firstMatch(fullTextLower);
    if (dateFieldMatch != null) {
      try {
        final d = int.parse(dateFieldMatch.group(1)!);
        final m = int.parse(dateFieldMatch.group(2)!);
        int y = int.parse(dateFieldMatch.group(3)!);
        if (m >= 1 && m <= 12 && d >= 1 && d <= 31 && y >= 2000 && y <= 2100) {
          date = DateTime(y, m, d);
          print('Found date (pattern3): ${dateFieldMatch.group(1)}-${dateFieldMatch.group(2)}-${dateFieldMatch.group(3)}');
          return date;
        }
      } catch (e) {
        print('Date parse error (pattern3): $e');
      }
    }

    print('Final date: $date (using current date)');
    return date;
  }
}

