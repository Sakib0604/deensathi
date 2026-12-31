import 'package:deensathi/app/admin/admin_paths.dart';
import 'package:deensathi/app/admin/admin_shell.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:deensathi/features/admin/presentation/screens/audit_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/banner_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/district_times_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/prayer_times_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/push_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/report_case_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/reports_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/subject_screens.dart';
import 'package:deensathi/features/admin/presentation/screens/switches_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/users_screen.dart';
import 'package:deensathi/features/admin/presentation/widgets/staff_gate.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final adminRouterProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    routes: [
      ShellRoute(
        // The gate is around everything, so a copied link shows nothing
        // to someone without a role.
        builder: (context, state, child) => StaffGate(
          builder: (staff) =>
              AdminShell(staff: staff, location: state.uri.path, child: child),
        ),
        routes: [
          GoRoute(
            path: AdminPaths.reports,
            // Reviewers have nothing but prayer times.
            builder: (context, state) => _WithStaff(
              (staff) => staff.role?.canModerate ?? false
                  ? ReportsScreen(
                      onOpen: (target) =>
                          context.push(AdminPaths.reportCase(target)),
                    )
                  : _prayerTimes(context, staff),
            ),
          ),
          GoRoute(
            path: AdminPaths.casePattern,
            builder: (context, state) => ReportCaseScreen(
              target: AdminPaths.target(state.pathParameters),
              onOpen: _opener(context),
            ),
          ),
          GoRoute(
            path: AdminPaths.users,
            builder: (context, state) => UsersScreen(onOpen: _opener(context)),
          ),
          GoRoute(
            path: AdminPaths.personPattern,
            builder: (context, state) => PersonScreen(
              uid: state.pathParameters['uid']!,
              onOpen: _opener(context),
            ),
          ),
          GoRoute(
            path: AdminPaths.groupPattern,
            builder: (context, state) => GroupScreen(
              id: state.pathParameters['id']!,
              onOpen: _opener(context),
            ),
          ),
          GoRoute(
            path: AdminPaths.prayerTimes,
            builder: (context, state) =>
                _WithStaff((staff) => _prayerTimes(context, staff)),
          ),
          GoRoute(
            path: AdminPaths.districtPattern,
            builder: (context, state) => _WithStaff(
              (staff) => DistrictTimesScreen(
                me: staff,
                districtId: state.pathParameters['district']!,
              ),
            ),
          ),
          GoRoute(
            path: AdminPaths.messages,
            builder: (context, state) => const PushMessagesScreen(),
          ),
          GoRoute(
            path: AdminPaths.banner,
            builder: (context, state) => const BannerScreen(),
          ),
          GoRoute(
            path: AdminPaths.switches,
            builder: (context, state) => const SwitchesScreen(),
          ),
          GoRoute(
            path: AdminPaths.audit,
            builder: (context, state) => AuditScreen(onOpen: _opener(context)),
          ),
        ],
      ),
    ],
  ),
);

void Function(Subject) _opener(BuildContext context) =>
    (subject) => context.push(AdminPaths.subject(subject));

Widget _prayerTimes(BuildContext context, Staff staff) => PrayerTimesScreen(
  me: staff,
  onOpen: (id) => context.push(AdminPaths.district(id)),
);

/// The gate has already checked that somebody is signed in.
class _WithStaff extends ConsumerWidget {
  const _WithStaff(this.builder);

  final Widget Function(Staff staff) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(staffProvider).value) {
        final staff? => builder(staff),
        null => const SizedBox.shrink(),
      };
}
