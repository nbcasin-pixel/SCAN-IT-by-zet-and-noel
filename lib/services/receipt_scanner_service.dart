import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../constants/api_keys.dart';
import 'receipt_parser.dart';
// Removed local OCR fallback per requirement

/// Receipt scanning service that uses ONLY Gemini API (no fallback)
class ReceiptScannerService {
  static const String _philippinesPrompt = '''
You are analyzing a receipt from the PHILIPPINES. Extract the following information and return ONLY valid JSON format (no markdown, no explanations, no code blocks):

{
  "vendor": "store/merchant name",
  "amount": total_amount_as_number,
  "date": "YYYY-MM-DD",
  "category": "one of: Dining, Groceries, Transportation, Utilities, Other"
}

IMPORTANT - Philippine Context Rules:
- Currency is in Philippine Peso (₱ or PHP)
- Common stores: Jollibee, McDonald's, 7-Eleven, SM, Puregold, Mercury Drug, Shell, Petron, Meralco, Manila Water, etc.
- Date format is typically DD/MM/YYYY or MM/DD/YYYY
- Look for "TOTAL", "Total Amount", "Amount Due", "Total Sales" in English or Filipino
- Amounts may use comma as thousands separator (e.g., 1,234.56)
- Tax labels: "VATable Sales", "VAT", "Senior Citizen Discount", "PWD Discount"

Extraction Rules:
- Extract the FINAL TOTAL amount after all discounts and taxes (not subtotal)
- If you cannot read the vendor name clearly, use "Unknown Vendor"
- Categorize based on common Philippine merchants:
  * Dining: Jollibee, McDonald's, KFC, Mang Inasal, restaurants, fast food
  * Groceries: SM Supermarket, Puregold, Robinsons, Savemore, sari-sari stores
  * Transportation: Gas stations (Shell, Petron, Caltex), Grab, tricycle, jeepney
  * Utilities: Meralco, Manila Water, PLDT, Smart, Globe, water bills, electric bills
  * Other: Everything else
- If date is unclear or illegible, use today's date
- Return ONLY valid JSON, no markdown, no explanations, no code blocks, just the JSON object
''';

  /// Scan receipt using Gemini API only
  static Future<Map<String, dynamic>> scanReceipt({
    required String imagePath,
    required Uint8List imageBytes,
  }) async {
    try {
      // First, try to get available models
      final availableModel = await _getAvailableModel();
      if (availableModel == null) {
        throw Exception('No available Gemini vision models found. Please check your API key permissions.');
      }
      
      print('Using model: $availableModel');
      final responseText = await _generateWithGeminiRest(imageBytes, _philippinesPrompt, availableModel);
      if (responseText.isEmpty) {
        throw Exception('Gemini API returned an empty response. Please check your API key and try again.');
      }
      return ReceiptParser.parseGeminiResponse(responseText);
    } catch (e) {
      print('Gemini API Error: $e');
      rethrow;
    }
  }

  /// Query available models from Gemini API
  static Future<String?> _getAvailableModel() async {
    try {
      // Query available models
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1/models?key=$geminiApiKey',
      );
      
      final res = await http.get(uri);
      
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final models = json['models'] as List<dynamic>?;
        
        if (models != null) {
          // Look for vision-capable models that support generateContent
          for (final model in models) {
            final modelData = model as Map<String, dynamic>;
            final name = modelData['name'] as String?;
            final supportedMethods = modelData['supportedGenerationMethods'] as List<dynamic>?;
            
            if (name != null && 
                supportedMethods != null && 
                supportedMethods.contains('generateContent')) {
              // Check if it's a vision model (contains vision or flash in name)
              final modelName = name.split('/').last;
              if (modelName.contains('flash') || 
                  modelName.contains('vision') || 
                  modelName.contains('pro')) {
                print('Found available model: $modelName');
                return modelName;
              }
            }
          }
        }
      }
    } catch (e) {
      print('Error querying models: $e');
    }
    
    // Fallback: try common model names
    return 'gemini-1.5-flash';
  }

  /// Call Gemini API via REST
  static Future<String> _generateWithGeminiRest(
    Uint8List imageBytes, 
    String prompt, 
    String modelName,
  ) async {
    // Try both v1 and v1beta endpoints
    final endpoints = [
      'https://generativelanguage.googleapis.com/v1/models/$modelName:generateContent?key=$geminiApiKey',
      'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$geminiApiKey',
    ];
    
    Exception? lastError;
    
    for (final endpointUrl in endpoints) {
      try {
        print('Trying endpoint: $endpointUrl');
        final uri = Uri.parse(endpointUrl);
        
        final body = {
          'contents': [
            {
              'parts': [
                {'text': prompt},
                {
                  'inline_data': {
                    'mime_type': 'image/jpeg',
                    'data': base64Encode(imageBytes),
                  }
                }
              ]
            }
          ]
        };

        final res = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        ).timeout(const Duration(seconds: 30));

        print('Gemini API Status Code: ${res.statusCode}');
        
        if (res.statusCode == 200) {
          final json = jsonDecode(res.body) as Map<String, dynamic>;
          
          // Check for errors in response
          if (json.containsKey('error')) {
            final error = json['error'] as Map<String, dynamic>;
            final message = error['message'] as String? ?? 'Unknown error';
            throw Exception('Gemini API Error: $message');
          }

          final candidates = json['candidates'] as List<dynamic>?;
          if (candidates == null || candidates.isEmpty) {
            throw Exception('Gemini API returned no candidates. The image might be unclear or invalid.');
          }

          final candidate = candidates.first as Map<String, dynamic>;
          final content = candidate['content'] as Map<String, dynamic>?;
          
          if (content == null) {
            throw Exception('Gemini API response missing content field.');
          }

          final parts = content['parts'] as List<dynamic>?;
          if (parts == null || parts.isEmpty) {
            final finishReason = candidate['finishReason'] as String?;
            if (finishReason == 'SAFETY') {
              throw Exception('Gemini API blocked the request due to safety filters. Please try a different image.');
            } else if (finishReason == 'MAX_TOKENS') {
              throw Exception('Gemini API response was too long. Please try again.');
            } else {
              throw Exception('Gemini API returned empty parts. Finish reason: $finishReason');
            }
          }

          final text = parts.first['text'] as String?;
          if (text == null || text.trim().isEmpty) {
            throw Exception('Gemini API returned empty text response.');
          }

          print('Successfully got response from: $endpointUrl');
          return text;
        } else if (res.statusCode == 404) {
          // Try next endpoint
          print('Endpoint returned 404, trying next...');
          final errorBody = res.body;
          print('Error: ${errorBody.length > 300 ? errorBody.substring(0, 300) : errorBody}');
          lastError = Exception('Model not found at this endpoint');
          continue;
        } else {
          // Handle other errors
          final errorBody = res.body;
          print('Gemini API Error Response: ${errorBody.length > 500 ? errorBody.substring(0, 500) : errorBody}');
          
          try {
            final errorJson = jsonDecode(errorBody) as Map<String, dynamic>;
            final error = errorJson['error'] as Map<String, dynamic>?;
            final message = error?['message'] as String? ?? 'Unknown error';
            final code = error?['code'] as int?;
            
            if (code == 400) {
              throw Exception('Invalid request. Please check your API key and image format.');
            } else if (code == 401) {
              throw Exception('Unauthorized. Please check your Gemini API key.');
            } else if (code == 403) {
              throw Exception('API key does not have permission. Please check your Gemini API key settings.');
            } else if (code == 429) {
              throw Exception('Rate limit exceeded. Please wait a moment and try again.');
            } else {
              throw Exception('Gemini API Error ($code): $message');
            }
          } catch (_) {
            throw Exception('Gemini API returned status ${res.statusCode}: ${res.reasonPhrase}');
          }
        }
      } catch (e) {
        print('Endpoint failed: $e');
        lastError = e is Exception ? e : Exception(e.toString());
        
        // If it's not a 404, don't try other endpoints
        if (!e.toString().contains('404') && !e.toString().contains('Not Found')) {
          rethrow;
        }
        
        // Continue to next endpoint
        continue;
      }
    }
    
    // If all endpoints failed
    throw Exception('Failed to connect to Gemini API. Please verify your API key has access to vision models.');
  }
}

