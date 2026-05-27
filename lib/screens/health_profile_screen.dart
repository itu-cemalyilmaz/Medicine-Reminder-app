import 'package:flutter/material.dart';
import 'package:medicine_reminder/models/models.dart';
import 'package:medicine_reminder/services/db.dart';

import '../l10n/app_localizations.dart';

class HealthProfileScreen extends StatefulWidget {
  const HealthProfileScreen({super.key});

  @override
  State<HealthProfileScreen> createState() => _HealthProfileScreenState();
}

class _HealthProfileScreenState extends State<HealthProfileScreen> {
  List<HealthCondition> _selectedConditions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await AppDatabase().getHealthProfile();
    setState(() {
      _selectedConditions = profile;
      _loading = false;
    });
  }

  Future<void> _saveProfile() async {
    await AppDatabase().updateHealthProfile(_selectedConditions);
    if (mounted) {
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.healthProfileUpdated)),
      );
    }
  }

  void _toggleCondition(HealthCondition condition) {
    setState(() {
      if (_selectedConditions.contains(condition)) {
        _selectedConditions.remove(condition);
      } else {
        _selectedConditions.add(condition);
      }
    });
    _saveProfile();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.healthProfileTitle),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  loc.healthProfileDescription,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ...HealthCondition.values
                    .where((c) => c != HealthCondition.none)
                    .map((condition) {
                  return CheckboxListTile(
                    title: Text(_formatCondition(condition, loc)),
                    value: _selectedConditions.contains(condition),
                    onChanged: (_) => _toggleCondition(condition),
                  );
                }),
              ],
            ),
    );
  }

  String _formatCondition(HealthCondition condition, AppLocalizations loc) {
    switch (condition) {
      case HealthCondition.pregnancy:
        return loc.conditionPregnancy;
      case HealthCondition.highBloodPressure:
        return loc.conditionHighBloodPressure;
      case HealthCondition.diabetes:
        return loc.conditionDiabetes;
      case HealthCondition.heartDisease:
        return loc.conditionHeartDisease;
      case HealthCondition.kidneyDisease:
        return loc.conditionKidneyDisease;
      case HealthCondition.liverDisease:
        return loc.conditionLiverDisease;
      case HealthCondition.asthma:
        return loc.conditionAsthma;
      case HealthCondition.stroke:
        return loc.conditionStroke;
      case HealthCondition.seizureDisorder:
        return loc.conditionSeizureDisorder;
      case HealthCondition.immuneDeficiency:
        return loc.conditionImmuneDeficiency;
      case HealthCondition.ulcer:
        return loc.conditionUlcer;
      case HealthCondition.thyroidDisorder:
        return loc.conditionThyroidDisorder;
      default:
        return '';
    }
  }
}
