import 'package:deensathi/app/admin/admin_paths.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The panel's navigation: only the pages this person's role can use.
class AdminShell extends StatelessWidget {
  const AdminShell({
    super.key,
    required this.staff,
    required this.location,
    required this.child,
  });

  final Staff staff;
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pages = [
      if (staff.role?.canModerate ?? false) ...[
        (AdminPaths.reports, Icons.flag_outlined, AdminText.reports),
        (AdminPaths.users, Icons.person_search_outlined, AdminText.users),
      ],
      if (staff.role?.canReviewPrayerTimes ?? false)
        (AdminPaths.prayerTimes, Icons.schedule_rounded, AdminText.prayerTimes),
      if (staff.role?.canSendMessages ?? false)
        (AdminPaths.messages, Icons.campaign_outlined, AdminText.messages),
      if (staff.role?.canEditBanner ?? false)
        (AdminPaths.banner, Icons.view_day_outlined, AdminText.banner),
      if (staff.role?.canSwitchFeatures ?? false)
        (AdminPaths.switches, Icons.toggle_on_outlined, AdminText.switches),
      if (staff.role?.canReadAudit ?? false)
        (AdminPaths.audit, Icons.history_rounded, AdminText.audit),
    ];
    // Reviewers have one page: no menu.
    if (pages.length < 2) return Scaffold(body: child);
    // A single district belongs to Prayer times, a single report to Reports.
    final found = pages.indexWhere(
      (p) =>
          p.$1 == location ||
          (p.$1 != AdminPaths.reports && location.startsWith('${p.$1}/')),
    );
    final index = found < 0 ? 0 : found;
    void select(int i) => context.go(pages[i].$1);

    final width = MediaQuery.sizeOf(context).width;
    if (width < AppBreakpoints.medium) {
      return Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: select,
          // The owner's seven names don't fit next to each other.
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          destinations: [
            for (final (_, icon, label) in pages)
              NavigationDestination(icon: Icon(icon), label: label),
          ],
        ),
      );
    }
    final isWide = width >= AppBreakpoints.desktop;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: index,
            onDestinationSelected: select,
            extended: isWide,
            minExtendedWidth: AppSizes.sidebarWidth,
            labelType: isWide
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.primarySoft,
            destinations: [
              for (final (_, icon, label) in pages)
                NavigationRailDestination(icon: Icon(icon), label: Text(label)),
            ],
          ),
          const VerticalDivider(width: 1, color: AppColors.outline),
          Expanded(child: child),
        ],
      ),
    );
  }
}
