import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_reminder/models/models.dart';
import 'package:medicine_reminder/services/safety_service.dart';

void main() {
  group('SafetyService', () {
    final service = SafetyService();

    test('checkSafety detects Aspirin + Warfarin interaction', () async {
      final newMed = Medicine(
        id: 2,
        name: 'Warfarin',
        dose: '5mg',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
      );
      final existingMeds = [
        Medicine(
          id: 1,
          name: 'Aspirin',
          dose: '100mg',
          startDate: DateTime.now(),
          endDate: DateTime.now(),
        ),
      ];

      final warnings = await service.checkSafety(
        newMedicine: newMed,
        existingMedicines: existingMeds,
        profile: [],
      );

      expect(warnings.length, 1);
      expect(warnings.first, contains('Aspirin + Warfarin'));
    });

    test('checkSafety detects Pregnancy + Ibuprofen contraindication', () async {
      final newMed = Medicine(
        id: 1,
        name: 'Ibuprofen',
        dose: '400mg',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
      );

      final warnings = await service.checkSafety(
        newMedicine: newMed,
        existingMedicines: [],
        profile: [HealthCondition.pregnancy],
      );

      expect(warnings.length, 1);
      expect(warnings.first, contains('Pregnancy'));
    });

    test('checkSafety handles Turkish characters (İbuprofen)', () async {
      final newMed = Medicine(
        id: 1,
        name: 'İbuprofen',
        dose: '400mg',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
      );

      final warnings = await service.checkSafety(
        newMedicine: newMed,
        existingMedicines: [],
        profile: [HealthCondition.pregnancy],
      );

      expect(warnings.length, 1);
      expect(warnings.first, contains('Pregnancy'));
    });
  });
}
