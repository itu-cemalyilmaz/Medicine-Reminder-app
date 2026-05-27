import 'dart:async';

import 'package:flutter/material.dart';
import 'package:medicine_reminder/features/localization/locale_controller.dart';
import 'package:medicine_reminder/features/notifications/local_notification_service.dart';
import 'package:medicine_reminder/features/theme/app_theme.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/db.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _keyStockThreshold = 'stock_alert_threshold';

  int _stockThreshold = 5;
  List<Medicine> _criticalMedicines = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final threshold = prefs.getInt(_keyStockThreshold) ?? 5;
    final medicines = await AppDatabase().getMedicines();
    final critical = medicines.where((m) => m.isCritical).toList();
    if (!mounted) return;
    setState(() {
      _stockThreshold = threshold;
      _criticalMedicines = critical;
      _loading = false;
    });
  }

  Future<void> _saveThreshold(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyStockThreshold, value);
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final loc = lookupAppLocalizations(Localizations.localeOf(context));

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            const SizedBox(height: 8),
            // ── Başlık ───────────────────────────────────────────
            Text(
              loc.bottomNavSettings,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),


            // ── Stok Uyarı Sınırı ─────────────────────────────────
            _SectionHeader(
              icon: Icons.inventory_2_outlined,
              title: loc.settingsStockWarningTitle,
            ),
            const SizedBox(height: 10),
            _SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: cs.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          loc.settingsStockWarningDesc,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$_stockThreshold adet',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _stockThreshold.toDouble(),
                    min: 1,
                    max: 30,
                    divisions: 29,
                    label: '$_stockThreshold',
                    onChanged: (v) {
                      setState(() => _stockThreshold = v.round());
                      _saveThreshold(v.round());
                    },
                  ),
                  Text(
                    loc.settingsCriticalMedicinesCount(
                      _criticalMedicines.length.toString(),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurface.withAlpha(140),
                    ),
                  ),
                ],
              ),
            ),

            // ── Kritik İlaçlar Listesi ────────────────────────────
            if (_criticalMedicines.isNotEmpty) ...[
              const SizedBox(height: 12),
              _SettingsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.medication_outlined, color: cs.error),
                        const SizedBox(width: 8),
                        Text(
                          loc.settingsCriticalStockWarning,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: cs.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final m in _criticalMedicines)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(Icons.circle, size: 8, color: cs.error),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                loc.settingsMedicinesLeft(
                                  m.name,
                                  m.remainingCount.toString(),
                                ),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // ── Görünüm ───────────────────────────────────────────
            _SectionHeader(
              icon: Icons.palette_outlined,
              title: loc.settingsAppearanceTitle,
            ),
            const SizedBox(height: 10),
            _SettingsCard(
              child: AnimatedBuilder(
                animation: ThemeController(),
                builder: (context, _) {
                  return Column(
                    children: [
                      _ThemeTile(
                        label: loc.languageSystemOption,
                        icon: Icons.brightness_auto,
                        selected:
                            ThemeController().mode == ThemeMode.system,
                        onTap: () =>
                            ThemeController().setMode(ThemeMode.system),
                      ),
                      _ThemeTile(
                        label: 'Light',
                        icon: Icons.light_mode,
                        selected:
                            ThemeController().mode == ThemeMode.light,
                        onTap: () =>
                            ThemeController().setMode(ThemeMode.light),
                      ),
                      _ThemeTile(
                        label: 'Dark',
                        icon: Icons.dark_mode,
                        selected:
                            ThemeController().mode == ThemeMode.dark,
                        onTap: () =>
                            ThemeController().setMode(ThemeMode.dark),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // ── Dil ───────────────────────────────────────────────
            _SectionHeader(icon: Icons.language, title: loc.settingsLanguageSection),
            const SizedBox(height: 10),
            _SettingsCard(
              child: AnimatedBuilder(
                animation: LocaleController(),
                builder: (context, _) {
                  final lc = LocaleController();
                  final loc = AppLocalizations.of(context)!;
                  return Column(
                    children: [
                      _ThemeTile(
                        label: loc.languageSystemOption,
                        icon: Icons.auto_awesome,
                        selected: lc.usesSystemLocale,
                        onTap: () {
                          lc.setLocale(null);
                          unawaited(NotificationService().rescheduleAllFromDatabase());
                        },
                      ),
                      _ThemeTile(
                        label: loc.languageTurkishOption,
                        icon: Icons.flag,
                        selected: lc.locale?.languageCode == 'tr',
                        onTap: () {
                          lc.setLocale(const Locale('tr'));
                          unawaited(NotificationService().rescheduleAllFromDatabase());
                        },
                      ),
                      _ThemeTile(
                        label: loc.languageEnglishOption,
                        icon: Icons.flag_outlined,
                        selected: lc.locale?.languageCode == 'en',
                        onTap: () {
                          lc.setLocale(const Locale('en'));
                          unawaited(NotificationService().rescheduleAllFromDatabase());
                        },
                      ),
                    ],
                  );
                },
              ),
            ),


            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─── Yardımcı Widget'lar ──────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface.withAlpha(140),
      ),
      title: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
          color: selected ? theme.colorScheme.primary : null,
        ),
      ),
      trailing: selected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : const Icon(Icons.circle_outlined),
      onTap: onTap,
    );
  }
}
