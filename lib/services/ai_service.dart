import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  static final AiService _instance = AiService._internal();
  factory AiService() => _instance;
  AiService._internal();

  GenerativeModel? _jsonModel;
  GenerativeModel? _textModel;

  void init(String apiKey) {
    _jsonModel = GenerativeModel(
      model: 'gemini-3.1-flash-lite',
      apiKey: apiKey,
    );
    _textModel = GenerativeModel(
      model: 'gemini-3.1-flash-lite',
      apiKey: apiKey,
    );
  }

  Future<Map<String, dynamic>> checkSafety({
    required String medicineName,
    required List<String> conditions,
    required List<String> existingMedicines,
  }) async {
    if (_jsonModel == null) {
      // Fallback if API key not set
      return {'safe': true, 'reason': 'AI service not configured.'};
    }

    final prompt = '''
    Analyze the safety of taking the following medicine:
    Target Medicine: $medicineName
    
    Patient Health Conditions: ${conditions.join(', ')}
    Currently Taking: ${existingMedicines.join(', ')}

    Check for:
    1. Contraindications ONLY with the listed health conditions.
    2. Drug-drug interactions ONLY with the listed existing medicines.
    
    IGNORE general warnings that do not apply to the specific conditions or medicines listed above.
    If the patient has no conditions and no other medicines, consider it SAFE unless there is a universal extreme risk.

    Respond ONLY in JSON format:
    {
      "safe": boolean, // true if no specific conflict found, false if conflict exists
      "reason": "string" // Brief explanation of the SPECIFIC conflict. Max 2 sentences.
    }
    ''';

    try {
      final content = [Content.text(prompt)];
      final response = await _jsonModel!.generateContent(content);
      final text = response.text;
      if (text == null) return {'safe': true, 'reason': 'No response from AI.'};

      // Clean up potential markdown code blocks
      final jsonString = text.replaceAll('```json', '').replaceAll('```', '').trim();
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e, stacktrace) {
      print('AiService checkSafety Error: $e\n$stacktrace');
      return {'safe': true, 'reason': 'AI check failed: $e'};
    }
  }

  // Deprecated: Use getMedicineBriefing instead
  Future<Map<String, dynamic>> fetchSuggestions(List<String> medicineNames) async {
    if (_jsonModel == null) return {};
    // ... implementation omitted as it's not used ...
    return {};
  }

  Future<String?> getMedicineBriefing(String medicineName) async {
    if (_textModel == null) return null;

    final prompt = '''
    Provide a CRITICAL, 2-sentence summary of the most important warnings from the official package insert (prospectus) for the medicine "$medicineName".
    Focus ONLY on severe side effects or critical safety alerts.
    Keep it very concise.
    Do not include any JSON formatting, just the plain text.
    ''';

    try {
      final content = [Content.text(prompt)];
      final response = await _textModel!.generateContent(content);
      return response.text?.trim();
    } catch (e, stacktrace) {
      print('AiService getMedicineBriefing Error: $e\n$stacktrace');
      return null;
    }
  }
}
