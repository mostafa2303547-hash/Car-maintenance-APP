import 'package:flutter/material.dart';

import '../../features/home/views/home_view.dart';
import '../../features/maintenance/views/maintenance_view.dart';
import '../../features/services/views/services_view.dart';
import '../../features/settings/views/more_view.dart';
import '../../l10n/app_localizations.dart';

/// The bottom navigation: Home, Maintenance, Services, More.
/// Every tab stays alive (IndexedStack), so switching keeps its scroll
/// position and state. In Arabic the order flips by itself.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _tabs = [
    HomeView(),
    MaintenanceView(),
    ServicesView(),
    MoreView(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.handyman_outlined),
            selectedIcon: const Icon(Icons.handyman_rounded),
            label: l10n.navMaintenance,
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront_rounded),
            label: l10n.navServices,
          ),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz_rounded),
            label: l10n.navMore,
          ),
        ],
      ),
    );
  }
}
