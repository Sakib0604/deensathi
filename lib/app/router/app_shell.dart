import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Bottom navigation on phones, navigation rail from 600 wide
/// (see the "Responsive layout" board). Same tabs, same order.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _onSelect(int index) {
    // Tapping the current tab again returns it to its first screen.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = <({IconData icon, IconData selected, String label})>[
      (
        icon: Icons.home_outlined,
        selected: Icons.home_rounded,
        label: l10n.tabHome,
      ),
      (
        icon: Icons.menu_book_outlined,
        selected: Icons.menu_book_rounded,
        label: l10n.tabQuran,
      ),
      (
        icon: Icons.check_circle_outline,
        selected: Icons.check_circle_rounded,
        label: l10n.tabTracker,
      ),
      (
        icon: Icons.star_outline_rounded,
        selected: Icons.star_rounded,
        label: l10n.tabDuas,
      ),
      (
        icon: Icons.grid_view_outlined,
        selected: Icons.grid_view_rounded,
        label: l10n.tabMore,
      ),
    ];

    final width = MediaQuery.sizeOf(context).width;

    if (width < AppBreakpoints.medium) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _onSelect,
          destinations: [
            for (final t in tabs)
              NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.selected, color: AppColors.primary),
                label: t.label,
              ),
          ],
        ),
      );
    }

    // Sidebar with labels beside the icons on desktop-wide windows.
    final isSidebar = width >= AppBreakpoints.desktop;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _onSelect,
            extended: isSidebar,
            minExtendedWidth: AppSizes.sidebarWidth,
            labelType: isSidebar
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.primarySoft,
            destinations: [
              for (final t in tabs)
                NavigationRailDestination(
                  icon: Icon(t.icon),
                  selectedIcon: Icon(t.selected, color: AppColors.primary),
                  label: Text(t.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1, color: AppColors.outline),
          Expanded(child: shell),
        ],
      ),
    );
  }
}
