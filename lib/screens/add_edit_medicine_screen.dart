import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';
import 'package:medicine_reminder/features/notifications/local_notification_service.dart';

import '../models/models.dart';
import '../services/db.dart';
import '../services/safety_service.dart';
//import '../services/notification_service.dart';

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String _formatTimeOfDay(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

List<TimeOfDay> _expandTimes(String csv) => csv
        .split(',')
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .map((entry) {
      final parts = entry.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }).toList();

class AddEditMedicineScreen extends StatefulWidget {
  const AddEditMedicineScreen({super.key, this.editing});

  final Medicine? editing;

  @override
  State<AddEditMedicineScreen> createState() => _AddEditMedicineScreenState();
}

class _AddEditMedicineScreenState extends State<AddEditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _doseCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _totalCountCtrl = TextEditingController();

  DateTime _start = _dateOnly(DateTime.now());
  DateTime _end = _dateOnly(DateTime.now().add(const Duration(days: 30)));
  final List<TimeOfDay> _times = [const TimeOfDay(hour: 9, minute: 0)];
  List<bool> _days =
      List<bool>.filled(7, true); // Pazartesi ba\u015Flang\u0131\u00E7

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null) {
      _nameCtrl.text = editing.name;
      _doseCtrl.text = editing.dose;
      _notesCtrl.text = editing.notes ?? '';
      if (editing.totalCount > 0) {
        _totalCountCtrl.text = editing.totalCount.toString();
      }
      _start = editing.startDate;
      _end = editing.endDate;
      AppDatabase().getSchedulesFor(editing.id!).then((items) {
        if (!mounted || items.isEmpty) return;
        final first = items.first;
        setState(() {
          _times
            ..clear()
            ..addAll(_expandTimes(first.timeOfDay));
          _days = _maskToList(first.daysMask);
        });
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _doseCtrl.dispose();
    _notesCtrl.dispose();
    _totalCountCtrl.dispose();
    super.dispose();
  }

  int _daysToMask(List<bool> days) {
    var mask = 0;
    for (var i = 0; i < days.length; i++) {
      if (days[i]) {
        mask |= (1 << i);
      }
    }
    return mask;
  }

  List<bool> _maskToList(int mask) =>
      List<bool>.generate(7, (index) => ((mask >> index) & 1) == 1);

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _start : _end;
    final loc = AppLocalizations.of(context)!;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: start ? loc.startDatePickerHelp : loc.endDatePickerHelp,
      cancelText: loc.cancel,
      confirmText: loc.select,
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = _dateOnly(picked);
      } else {
        _end = _dateOnly(picked);
      }
    });
  }

  Future<void> _pickTime(int index) async {
    final loc = AppLocalizations.of(context)!;
    final picked = await showTimePicker(
      context: context,
      initialTime: _times[index],
      helpText: loc.timePickerHelp,
      cancelText: loc.cancel,
      confirmText: loc.select,
    );
    if (picked == null) return;
    setState(() {
      _times[index] = picked;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_end.isBefore(_start)) {
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.errorEndBeforeStart)),
      );
      return;
    }
    if (_times.isEmpty) {
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.errorNoTimes)),
      );
      return;
    }
    if (_days.every((selected) => !selected)) {
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.errorNoDays)),
      );
      return;
    }

    final totalCount = int.tryParse(_totalCountCtrl.text.trim()) ?? 0;
    final medicine = Medicine(
      id: widget.editing?.id,
      name: _nameCtrl.text.trim(),
      dose: _doseCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      startDate: _start,
      endDate: _end,
      totalCount: totalCount,
      remainingCount: widget.editing != null
          ? widget.editing!.remainingCount  // düzenlemede mevcut kalan
          : totalCount,                     // yeni eklemede toplam = kalan
    );

    final csvTimes = _times.map(_formatTimeOfDay).join(',');
    final schedule = ScheduleItem(
      medicineId: medicine.id ?? 0,
      timeOfDay: csvTimes,
      daysMask: _daysToMask(_days),
    );

    // Safety Checks
    final safetyService = SafetyService();
    final allMedicines = await AppDatabase().getMedicines();
    // Exclude current medicine if editing
    if (widget.editing != null) {
      allMedicines.removeWhere((m) => m.id == widget.editing!.id);
    }
    
    // Show loading dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
    }

    final profile = await AppDatabase().getHealthProfile();
    final warnings = await safetyService.checkSafety(
      newMedicine: medicine,
      existingMedicines: allMedicines,
      profile: profile,
    );

    // Hide loading dialog
    if (mounted) {
      Navigator.of(context).pop();
    }

    if (warnings.isNotEmpty && mounted) {
      final loc = AppLocalizations.of(context)!;
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(loc.safetyWarningTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.safetyIssuesDetected,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...warnings.map((w) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.warning_amber,
                              color: Colors.orange, size: 20),
                          const SizedBox(width: 8),
                          Expanded(child: Text(w)),
                        ],
                      ),
                    )),
                const SizedBox(height: 16),
                Text(loc.safetyProceedQuestion),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(loc.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(loc.proceedAnyway),
            ),
          ],
        ),
      );

      if (proceed != true) return;
    }

    if (widget.editing == null) {
      await AppDatabase().insertMedicine(medicine, [schedule]);
      // Newly saved medicine is automatically included when rescheduling.
    } else {
      await AppDatabase().updateMedicine(
        medicine,
        [schedule.copyWith(medicineId: medicine.id!)],
      );
    }

    unawaited(NotificationService().rescheduleAllFromDatabase());
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('dd.MM.yyyy', loc.localeName);
    final weekdayLabels = [
      loc.weekdayShortMonday,
      loc.weekdayShortTuesday,
      loc.weekdayShortWednesday,
      loc.weekdayShortThursday,
      loc.weekdayShortFriday,
      loc.weekdayShortSaturday,
      loc.weekdayShortSunday,
    ];
    final title =
        widget.editing == null ? loc.addMedicineTitle : loc.editMedicineTitle;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(labelText: loc.medicineNameLabel),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? loc.requiredField
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _doseCtrl,
                  decoration: InputDecoration(labelText: loc.doseLabel),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? loc.requiredField
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  decoration: InputDecoration(labelText: loc.notesLabel),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _totalCountCtrl,
                  decoration: InputDecoration(
                    labelText: loc.totalQuantityLabel,
                    hintText: loc.totalQuantityHint,
                    prefixIcon: const Icon(Icons.inventory_2_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final n = int.tryParse(v.trim());
                    if (n == null || n < 1) return loc.invalidNumberError;
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _DateTile(
                        label: loc.startLabel,
                        value: dateFormat.format(_start),
                        onTap: () => _pickDate(start: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DateTile(
                        label: loc.endLabel,
                        value: dateFormat.format(_end),
                        onTap: () => _pickDate(start: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(loc.reminderTimes,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Column(
                  children: List.generate(_times.length, (index) {
                    final time = _times[index];
                    return Card(
                      child: ListTile(
                        title: Text(_formatTimeOfDay(time)),
                        leading: const Icon(Icons.access_time),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: loc.editTime,
                              icon: const Icon(Icons.edit),
                              onPressed: () => _pickTime(index),
                            ),
                            if (_times.length > 1)
                              IconButton(
                                tooltip: loc.remove,
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  setState(() {
                                    _times.removeAt(index);
                                  });
                                },
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _times.add(const TimeOfDay(hour: 9, minute: 0));
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: Text(loc.addTime),
                  ),
                ),
                const SizedBox(height: 16),
                Text(loc.days, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List.generate(7, (index) {
                    return FilterChip(
                      label: Text(weekdayLabels[index]),
                      selected: _days[index],
                      onSelected: (_) {
                        setState(() {
                          _days[index] = !_days[index];
                        });
                      },
                    );
                  }),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          for (var i = 0; i < 5; i++) {
                            _days[i] = true;
                          }
                          _days[5] = _days[6] = false;
                        });
                      },
                      child: Text(loc.weekdaysPreset),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          for (var i = 0; i < 5; i++) {
                            _days[i] = false;
                          }
                          _days[5] = _days[6] = true;
                        });
                      },
                      child: Text(loc.weekendPreset),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          for (var i = 0; i < 7; i++) {
                            _days[i] = true;
                          }
                        });
                      },
                      child: Text(loc.allDaysPreset),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save),
                    label: Text(loc.save),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(value),
        trailing: const Icon(Icons.calendar_today),
        onTap: onTap,
      ),
    );
  }
}
