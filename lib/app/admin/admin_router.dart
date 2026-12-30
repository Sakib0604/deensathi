import 'package:deensathi/app/admin/admin_paths.dart';
import 'package:deensathi/app/admin/admin_shell.dart';
import 'package:deensathi/features/admin/presentation/screens/audit_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/blocked_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/report_case_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/reports_screen.dart';
import 'package:deensathi/features/admin/presentation/screens/switches_screen.dart';
import 'package:deensathi/features/admin/presentation/widgets/staff_gate.dart';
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
            builder: (context, state) => ReportsScreen(
              onOpen: (target) => context.push(AdminPaths.reportCase(target)),
            ),
          ),
          GoRoute(
            path: AdminPaths.casePattern,
            builder: (context, state) => ReportCaseScreen(
              target: AdminPaths.target(state.pathParameters),
            ),
          ),
          GoRoute(
            path: AdminPaths.blocked,
            builder: (context, state) => const BlockedScreen(),
          ),
          GoRoute(
            path: AdminPaths.switches,
            builder: (context, state) => const SwitchesScreen(),
          ),
          GoRoute(
            path: AdminPaths.audit,
            builder: (context, state) => const AuditScreen(),
          ),
        ],
      ),
    ],
  ),
);
