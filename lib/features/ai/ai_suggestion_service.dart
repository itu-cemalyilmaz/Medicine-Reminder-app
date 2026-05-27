import 'package:medicine_reminder/features/ai/ai_suggestion.dart';
import 'package:medicine_reminder/models/models.dart';
import 'package:medicine_reminder/services/ai_service.dart';

/// Stub service for fetching AI powered leaflet briefings per medicine.
class AiSuggestionService {
  Future<AiSuggestion> getSuggestion(Medicine medicine) async {
    final text = await AiService().getMedicineBriefing(medicine.name);
    return AiSuggestion(
      medicine: medicine,
      sentences: text != null ? [text] : null,
    );
  }
}
