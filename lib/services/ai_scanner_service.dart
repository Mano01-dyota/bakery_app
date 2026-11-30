import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIScannerService {
  static const String _prompt = '''
You are an expert AI data extractor for a bakery inventory system.
I will provide you with an image of a grocery bill or receipt.
Extract the most prominent or first baking ingredient found on the receipt.
If there are multiple ingredients, just pick the main one (like flour, sugar, butter, etc).

You must return EXACTLY valid JSON and nothing else. No markdown, no conversational text.
Format:
{
  "name": "Ingredient Name (e.g. Sugar, Flour, Butter)",
  "quantity": 1.5,
  "unit": "kg",
  "price": 150.0
}

Ensure quantity and price are numbers (not strings). Unit should be one of: 'g', 'kg', 'ml', 'L', 'pieces', 'boxes'.
''';

  static Future<Map<String, dynamic>?> scanBill(File imageFile) async {
    try {
      // Fetch API Key from Firestore
      final doc = await FirebaseFirestore.instance.collection('config').doc('api_keys').get();
      if (!doc.exists || !doc.data()!.containsKey('gemini')) {
        throw Exception("API Key not found in Firestore. Please add it to config/api_keys document with key 'gemini'.");
      }

      final apiKey = doc.data()!['gemini'] as String;
      if (apiKey.isEmpty) {
        throw Exception("Gemini API key is empty.");
      }

      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
      );

      final imageBytes = await imageFile.readAsBytes();
      final imagePart = DataPart('image/jpeg', imageBytes);

      final content = [
        Content.multi([
          TextPart(_prompt),
          imagePart,
        ])
      ];

      final response = await model.generateContent(content);
      final text = response.text;

      if (text != null && text.isNotEmpty) {
        // Clean up text if the model returned markdown
        String cleanedText = text.trim();
        if (cleanedText.startsWith('```json')) {
          cleanedText = cleanedText.replaceAll('```json', '');
          cleanedText = cleanedText.replaceAll('```', '');
        } else if (cleanedText.startsWith('```')) {
          cleanedText = cleanedText.replaceAll('```', '');
        }
        
        return jsonDecode(cleanedText.trim());
      }
      return null;
    } catch (e) {
      debugPrint("Error scanning bill: $e");
      rethrow;
    }
  }
}
