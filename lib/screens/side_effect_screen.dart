import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';
import 'package:medicine_reminder/models/models.dart';
import 'package:medicine_reminder/services/db.dart';

class SideEffectScreen extends StatefulWidget {
  const SideEffectScreen({super.key});

  @override
  State<SideEffectScreen> createState() => _SideEffectScreenState();
}

class _SideEffectScreenState extends State<SideEffectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  int _severity = 3;
  DateTime _date = DateTime.now();
  List<SideEffectLog> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final logs = await AppDatabase().getSideEffects();
    setState(() {
      _logs = logs;
      _loading = false;
    });
  }

  Future<void> _saveLog() async {
    if (!_formKey.currentState!.validate()) return;

    final log = SideEffectLog(
      date: _date,
      description: _descriptionController.text,
      severity: _severity,
    );

    await AppDatabase().addSideEffect(log);
    _descriptionController.clear();
    setState(() {
      _severity = 3;
      _date = DateTime.now();
    });
    await _loadLogs();
    if (mounted) {
      final loc = AppLocalizations.of(context)!;
      Navigator.of(context).pop(); // Close dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.sideEffectLogged)),
      );
    }
  }

  void _showAddDialog() {
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(loc.logSideEffectTitle),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: loc.sideEffectDescription,
                    hintText: loc.sideEffectDescriptionHint,
                  ),
                  validator: (value) =>
                      value == null || value.isEmpty ? loc.requiredField : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(loc.severityLabel),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Slider(
                        value: _severity.toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: _severity.toString(),
                        onChanged: (value) {
                          setDialogState(() => _severity = value.round());
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  loc.severityScale,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(loc.cancel),
            ),
            FilledButton(
              onPressed: _saveLog,
              child: Text(loc.save),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.sideEffectsTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: Text(loc.logNewSideEffect),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _logs.isEmpty
              ? Center(child: Text(loc.noSideEffects))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _logs.length,
                  itemBuilder: (context, index) {
                    final log = _logs[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _severityColor(log.severity),
                          child: Text(
                            log.severity.toString(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(log.description),
                        subtitle: Text(
                          DateFormat.yMMMd().add_jm().format(log.date),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(loc.delete),
                                content: Text(loc.deleteMedicineMessage(log.description)), // Reusing generic delete message or just "Delete this log?"
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: Text(loc.cancel),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: Text(loc.delete),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await AppDatabase().deleteSideEffect(log.id!);
                              _loadLogs();
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Color _severityColor(int severity) {
    switch (severity) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.lightGreen;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.deepOrange;
      case 5:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
