import 'package:medicine_reminder/models/models.dart';

class AiSuggestion {
  final Medicine medicine;
  final List<String>? sentences;

  const AiSuggestion({
    required this.medicine,
    this.sentences,
  });

  bool get hasContent => sentences != null && sentences!.isNotEmpty;

  factory AiSuggestion.placeholder(Medicine medicine) {
    return AiSuggestion(medicine: medicine, sentences: null);
  }
}
