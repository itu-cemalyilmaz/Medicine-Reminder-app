import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';
import 'package:medicine_reminder/features/notifications/local_notification_service.dart';

import '../models/models.dart';
import '../services/db.dart';
import 'add_edit_medicine_screen.dart';
import 'history_screen.dart';
import 'side_effect_screen.dart';
import 'health_profile_screen.dart';
import '../features/ai/ai_suggestions_card.dart';

class MedicineListScreen extends StatefulWidget {
  const MedicineListScreen({super.key});

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  late Future<List<Medicine>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadMedicines();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initNotifications();
    });
  }

  Future<List<Medicine>> _loadMedicines() => AppDatabase().getMedicines();

  Future<void> _reload() async {
    setState(() {
      _future = _loadMedicines();
    });
  }

  Future<void> _initNotifications() async {
    final granted = await NotificationService().requestPermission();
    if (!mounted) return;
    if (granted) {
      await NotificationService().rescheduleAllFromDatabase();
    } else {
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.notificationsDenied)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Medicine>>(
          future: _future,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final medicines = snapshot.data!;

            return CustomScrollView(
              slivers: [
                // ── Başlık ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                loc.medicineListTitle,
                                style:
                                    theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                              loc.medicineListHeader(medicines.length.toString()),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurface.withAlpha(140),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Geçmiş butonu
                        Tooltip(
                          message: loc.historyTooltip,
                          child: IconButton.filledTonal(
                            icon: const Icon(Icons.history),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const HistoryScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Sağlık
                        Tooltip(
                          message: loc.safetyAndHealth,
                          child: IconButton.filledTonal(
                            icon: const Icon(Icons.health_and_safety_outlined),
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(24),
                                  ),
                                ),
                                builder: (context) => Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(height: 8),
                                    Container(
                                      width: 40,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: cs.onSurface.withAlpha(60),
                                        borderRadius:
                                            BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ListTile(
                                      leading:
                                          const Icon(Icons.report_problem),
                                      title: Text(loc.sideEffects),
                                      onTap: () {
                                        Navigator.pop(context);
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const SideEffectScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                    ListTile(
                                      leading: const Icon(
                                          Icons.medical_information),
                                      title: Text(loc.healthProfile),
                                      onTap: () {
                                        Navigator.pop(context);
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const HealthProfileScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── AI Önerileri kartı ────────────────────────────
                if (medicines.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: AiSuggestionsCard(medicines: medicines),
                    ),
                  ),

                // ── Boş durum ─────────────────────────────────────
                if (medicines.isEmpty)
                  SliverFillRemaining(
                    child: _EmptyState(onAdd: () async {
                      final bool? didChange =
                          await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => const AddEditMedicineScreen(),
                        ),
                      );
                      if (didChange == true) await _reload();
                    }),
                  ),

                // ── İlaç Kartları ─────────────────────────────────
                if (medicines.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    sliver: SliverList.builder(
                      itemCount: medicines.length,
                      itemBuilder: (context, index) {
                        return _MedicineCard(
                          medicine: medicines[index],
                          onChanged: _reload,
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'medicine_list_fab',
        tooltip: loc.addMedicineTooltip,
        onPressed: () async {
          final bool? didChange = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AddEditMedicineScreen()),
          );
          if (didChange == true) {
            await _reload();
          }
        },
        icon: const Icon(Icons.add),
        label: Text(loc.addMedicineTitle),
      ),
    );
  }
}

// ─── Boş Durum ─────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final loc = lookupAppLocalizations(Localizations.localeOf(context));
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.medication_outlined,
                size: 52,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              loc.medicineListEmptyTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              loc.medicineListEmptyDesc,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurface.withAlpha(140),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(loc.medicineListAddFirst),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Premium İlaç Kartı ────────────────────────────────────────────
class _MedicineCard extends StatefulWidget {
  const _MedicineCard({
    required this.medicine,
    required this.onChanged,
  });

  final Medicine medicine;
  final Future<void> Function() onChanged;

  @override
  State<_MedicineCard> createState() => _MedicineCardState();
}

class _MedicineCardState extends State<_MedicineCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  bool _takingDose = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _pulseAnim = Tween(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _takeDose() async {
    if (_takingDose) return;
    setState(() => _takingDose = true);
    _pulseCtrl.forward().then((_) => _pulseCtrl.reverse());
    await AppDatabase().takeDose(widget.medicine.id!);
    // Log da kaydet
    await AppDatabase().updateLogStatus(
      widget.medicine.id!,
      DateTime.now(),
      'taken',
      takenAt: DateTime.now(),
    );
    if (!mounted) return;
    setState(() => _takingDose = false);
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.medicine;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final loc = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('d MMM', loc.localeName);

    // Renk mantığı
    Color progressColor;
    Color cardBorder;
    if (!m.hasStockTracking) {
      progressColor = cs.primary;
      cardBorder = Colors.transparent;
    } else if (m.isCritical) {
      progressColor = cs.error;
      cardBorder = cs.error.withAlpha(120);
    } else if (m.stockRatio < 0.5) {
      progressColor = Colors.orange;
      cardBorder = Colors.orange.withAlpha(80);
    } else {
      progressColor = Colors.green;
      cardBorder = Colors.transparent;
    }

    return ScaleTransition(
      scale: _pulseAnim,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          decoration: BoxDecoration(
            color: m.isCritical
                ? cs.errorContainer.withAlpha(60)
                : cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cardBorder, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Üst satır: ilaç adı + menü ───────────────
                Row(
                  children: [
                    // İlaç ikonu
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: m.isCritical
                            ? cs.errorContainer
                            : cs.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.medication,
                        color: m.isCritical ? cs.error : cs.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  m.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (m.isCritical) ...[
                                const SizedBox(width: 4),
                                Icon(Icons.warning_rounded,
                                    color: cs.error, size: 18),
                              ],
                            ],
                          ),
                          Text(
                            '${m.dose} • '
                            '${dateFormat.format(m.startDate)} – '
                            '${dateFormat.format(m.endDate)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurface.withAlpha(160),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _MedicineMenu(medicine: m, onChanged: widget.onChanged),
                  ],
                ),

                // ── Stok progress bar ─────────────────────────
                if (m.hasStockTracking) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Kalan Stok',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: cs.onSurface.withAlpha(160),
                                  ),
                                ),
                                Text(
                                  '${m.remainingCount} / ${m.totalCount} adet',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: progressColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 600),
                                child: LinearProgressIndicator(
                                  value: m.stockRatio,
                                  backgroundColor:
                                      progressColor.withAlpha(40),
                                  valueColor:
                                      AlwaysStoppedAnimation(progressColor),
                                  minHeight: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],

                // ── Doz Al butonu ─────────────────────────────
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _takingDose
                        ? const SizedBox(
                            height: 44,
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2),
                              ),
                            ),
                          )
                        : FilledButton.icon(
                            key: const ValueKey('dose_btn'),
                            onPressed:
                                (m.hasStockTracking && m.remainingCount == 0)
                                    ? null
                                    : _takeDose,
                            icon: const Icon(Icons.check_circle_outline,
                                size: 18),
                            label: Text(
                              m.hasStockTracking && m.remainingCount == 0
                                  ? loc.outOfStock
                                  : loc.takeTodayDose,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  m.hasStockTracking && m.remainingCount == 0
                                      ? cs.surfaceContainerHighest
                                      : null,
                            ),
                          ),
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

// ─── Menü ──────────────────────────────────────────────────────────
class _MedicineMenu extends StatelessWidget {
  final Medicine medicine;
  final Future<void> Function() onChanged;
  const _MedicineMenu({required this.medicine, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            final bool? didEdit = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) =>
                    AddEditMedicineScreen(editing: medicine),
              ),
            );
            if (didEdit == true) await onChanged();
            break;
          case 'delete':
            final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(loc.deleteMedicineTitle),
                    content: Text(
                      loc.deleteMedicineMessage(medicine.name),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(loc.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: Text(loc.delete),
                      ),
                    ],
                  ),
                ) ??
                false;
            if (!confirm) return;
            await AppDatabase().deleteMedicine(medicine.id!);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text(loc.deletedMedicineMessage(medicine.name)),
                ),
              );
            }
            unawaited(NotificationService().rescheduleAllFromDatabase());
            await onChanged();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(children: [
            const Icon(Icons.edit_outlined, size: 18),
            const SizedBox(width: 8),
            Text(loc.edit),
          ]),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(children: [
            Icon(Icons.delete_outline, size: 18,
                color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 8),
            Text(loc.delete,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error)),
          ]),
        ),
      ],
    );
  }
}
