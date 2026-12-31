import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';

/// The panel's addresses. It is a separate web app, so `/` is its own.
abstract final class AdminPaths {
  static const String reports = '/';
  static const String casePattern = '/reports/:groupId/:target';
  static const String users = '/users';
  static const String personPattern = '/users/:uid';
  static const String groupPattern = '/users/groups/:id';
  static const String prayerTimes = '/prayer-times';
  static const String districtPattern = '/prayer-times/:district';
  static const String messages = '/messages';
  static const String banner = '/banner';
  static const String switches = '/switches';
  static const String audit = '/audit';

  /// `:target` when the report is about the group itself.
  static const String wholeGroup = 'group';

  static String reportCase(ReportTarget t) =>
      '/reports/${t.groupId}/${t.memberUid ?? wholeGroup}';

  static String subject(Subject s) => switch (s) {
    PersonSubject(:final id) => '$users/$id',
    GroupSubject(:final id) => '$users/groups/$id',
  };

  static String district(String id) => '$prayerTimes/$id';

  static ReportTarget target(Map<String, String> parameters) {
    final target = parameters['target'];
    return ReportTarget(
      groupId: parameters['groupId']!,
      memberUid: target == wholeGroup ? null : target,
    );
  }
}
