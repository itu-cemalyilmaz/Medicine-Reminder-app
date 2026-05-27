import 'package:flutter/material.dart';

import 'medicine_list_screen.dart';
import 'pharmacy_map_screen.dart';
import 'settings_screen.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  static const _screens = [
    MedicineListScreen(),
    PharmacyMapScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final loc = lookupAppLocalizations(Localizations.localeOf(context));

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        backgroundColor: cs.surface,
        indicatorColor: cs.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.medication_outlined),
            selectedIcon: const Icon(Icons.medication),
            label: loc.bottomNavMedicine,
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_pharmacy_outlined),
            selectedIcon: const Icon(Icons.local_pharmacy),
            label: loc.bottomNavMap,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: loc.bottomNavSettings,
          ),
        ],
      ),
    );
  }
}
