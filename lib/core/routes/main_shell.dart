import 'package:material_ui/material_ui.dart';

import '../../features/home/views/home_view.dart';
import '../../features/maintenance/views/maintenance_view.dart';
import '../../features/services/views/services_view.dart';
import '../../features/settings/views/more_view.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../widgets/adaptive/glass_tab_bar.dart';
import '../widgets/adaptive/platform.dart';

/// The bottom navigation: Home, Maintenance, Services, More.
/// Every tab stays alive (IndexedStack), so switching keeps its scroll
/// position and state. In Arabic the order flips by itself.
///
/// - iOS 26: the floating Liquid Glass tab bar ([GlassTabBar]); pages
///   scroll under it and it shrinks while a page scrolls down.
/// - Android 12+: the Material 3 bar, 80 high, with the brand-soft pill.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _minimized = false;

  static const _tabs = [
    HomeView(),
    MaintenanceView(),
    ServicesView(),
    MoreView(),
  ];

  /// Android 12+ bar height (size-nav-android).
  static const _androidBarHeight = 80.0;

  void _select(int index) => setState(() {
    _index = index;
    _minimized = false;
  });

  /// Scrolling a page down shrinks the iOS tab bar; scrolling up brings it
  /// back.
  bool _onScroll(ScrollUpdateNotification notification) {
    final delta = notification.scrollDelta ?? 0;
    // Only the user's own drags on a page that can scroll: the bounce back
    // after an overscroll must not bring the bar back.
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical ||
        notification.dragDetails == null ||
        notification.metrics.maxScrollExtent <= 0) {
      return false;
    }
    final minimized = delta > 2 && notification.metrics.pixels > 40
        ? true
        : (delta < -2 ? false : _minimized);
    if (minimized != _minimized) setState(() => _minimized = minimized);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = IndexedStack(index: _index, children: _tabs);

    if (context.isCupertino) {
      final bottom = MediaQuery.viewPaddingOf(context).bottom;
      return Scaffold(
        extendBody: true,
        body: NotificationListener<ScrollUpdateNotification>(
          onNotification: _onScroll,
          child: body,
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpace.s4,
            AppSpace.s2,
            AppSpace.s4,
            bottom > AppSpace.s4 ? bottom - AppSpace.s2 : AppSpace.s4,
          ),
          child: GlassTabBar(
            selectedIndex: _index,
            onSelected: _select,
            minimized: _minimized,
            items: [
              GlassTabItem(
                icon: Icons.home_rounded,
                selectedIcon: Icons.home_rounded,
                label: l10n.navHome,
              ),
              GlassTabItem(
                icon: Icons.handyman_rounded,
                selectedIcon: Icons.handyman_rounded,
                label: l10n.navMaintenance,
              ),
              GlassTabItem(
                icon: Icons.storefront_rounded,
                selectedIcon: Icons.storefront_rounded,
                label: l10n.navServices,
              ),
              GlassTabItem(
                icon: Icons.more_horiz_rounded,
                selectedIcon: Icons.more_horiz_rounded,
                label: l10n.navMore,
              ),
            ],
          ),
        ),
      );
    }

    final c = context.colors;
    final theme = NavigationBarTheme.of(context);
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBarTheme(
        // Per the canvas: the selected label is ink, the others ink-muted.
        data: theme.copyWith(
          height: _androidBarHeight,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final style = Theme.of(context).textTheme.labelMedium;
            return states.contains(WidgetState.selected)
                ? style?.copyWith(color: c.ink, fontWeight: FontWeight.w600)
                : style?.copyWith(color: c.inkMuted);
          }),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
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
      ),
    );
  }
}
