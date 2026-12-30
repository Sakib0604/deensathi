import 'package:deensathi/features/admin/domain/entities/moderation.dart';

/// The panel's addresses. It is a separate web app, so `/` is its own.
abstract final class AdminPaths {
  static const String reports = '/';
  static const String casePattern = '/reports/:groupId/:target';
  static const String blocked = '/blocked';
  static const String switches = '/switches';
  static const String audit = '/audit';

  /// `:target` when the report is about the group itself.
  static const String wholeGroup = 'group';

  static String reportCase(ReportTarget t) =>
      '/reports/${t.groupId}/${t.memberUid ?? wholeGroup}';

  static ReportTarget target(Map<String, String> parameters) {
    final target = parameters['target'];
    return ReportTarget(
      groupId: parameters['groupId']!,
      memberUid: target == wholeGroup ? null : target,
    );
  }
}
