import 'package:medicine_reminder/models/models.dart';
import 'ai_service.dart';

class SafetyService {
  /// Checks for safety issues using AI and local logic.
  Future<List<String>> checkSafety({
    required Medicine newMedicine,
    required List<Medicine> existingMedicines,
    required List<HealthCondition> profile,
  }) async {
    final warnings = <String>[];

    // 1. Local Mock Checks (Fast) - Keep these for basic coverage
    final names = existingMedicines.map((m) => _normalize(m.name)).toList();
    final newName = _normalize(newMedicine.name);

    if ((newName.contains('aspirin') && names.contains('warfarin')) ||
        (newName.contains('warfarin') && names.contains('aspirin'))) {
      warnings.add('Interaction: Aspirin + Warfarin (Bleeding risk)');
    }
    if (profile.contains(HealthCondition.pregnancy) &&
        newName.contains('ibuprofen')) {
      warnings.add('Contraindication: Ibuprofen during Pregnancy');
    }

    // 2. AI Check (Deep)
    final aiResult = await AiService().checkSafety(
      medicineName: newMedicine.name,
      conditions: profile.map((c) => c.name).toList(),
      existingMedicines: existingMedicines.map((m) => m.name).toList(),
    );

    if (aiResult['safe'] == false) {
      warnings.add('AI Warning: ${aiResult['reason']}');
    }

    return warnings;
  }

  String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('İ', 'i')
        .replaceAll('ş', 's')
        .replaceAll('Ş', 's')
        .replaceAll('ğ', 'g')
        .replaceAll('Ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('Ü', 'u')
        .replaceAll('ö', 'o')
        .replaceAll('Ö', 'o')
        .replaceAll('ç', 'c')
        .replaceAll('Ç', 'c');
  }
}
