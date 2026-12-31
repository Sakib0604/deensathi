import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/controllers/lookup_controller.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';
import 'package:intl/intl.dart';

/// Every text of the panel, which is in English only. Kept out of the ARB
/// files so the app doesn't carry it and nobody translates it.
abstract final class AdminText {
  static const appName = 'Deen Sathi admin';
  static const staging = 'Staging';
  static const signInBody =
      'For the Deen Sathi team. Your account needs a '
      'role before you can see anything.';
  static const signIn = 'Sign in with Google';
  static const signInFailed = "Couldn't sign in. Allow pop-ups and try again.";
  static const signOut = 'Sign out';
  static String signedInAs(String account, StaffRole role) =>
      'Signed in as $account · ${roleName(role)}';
  static String roleName(StaffRole role) => switch (role) {
    StaffRole.owner => 'Owner',
    StaffRole.reviewer => 'Reviewer',
    StaffRole.moderator => 'Moderator',
  };
  static const noRoleTitle = 'No access yet';
  static String noRoleBody(String account) =>
      '$account has no role. Ask the owner to add you, then check again.';
  static const checkAgain = 'Check again';
  static const reports = 'Reports';
  static const users = 'Users';
  static const blocked = 'Blocked people';
  static const prayerTimes = 'Prayer times';
  static const messages = 'Messages';
  static const banner = 'Banner';
  static const switches = 'Switches';
  static const audit = 'Audit log';
  static const refresh = 'Refresh';

  static const reportsEmpty = 'No open reports.';
  static const blockedEmpty = 'Nobody is blocked.';
  static const auditEmpty = 'Nothing has been done yet.';

  static const person = 'Person';
  static const nameTitle = 'Name in groups';
  static const find = 'Find';
  static const lookupLabel = 'Find a person or group';
  static const lookupHelp =
      'Paste an invite link, or an id from the audit log. Names can’t be '
      'searched.';
  static String? lookupProblem(LookupState state) => switch (state) {
    LookupState.idle || LookupState.searching => null,
    LookupState.invalid => "That isn't an invite link or an id.",
    LookupState.notFound =>
      'Nothing found. The link may have been replaced, or the account or '
          'group deleted.',
    LookupState.offline => 'No connection.',
    LookupState.failed => "The search didn't work. Try again.",
  };

  static const aPerson = 'A person in a group';
  static const aGroup = 'A group';
  static String reportCount(int n) => n == 1 ? '1 report' : '$n reports';
  static String since(DateTime at) => 'Since ${date(at)}';

  static String reason(ReportReason r) => switch (r) {
    ReportReason.name => 'Offensive name',
    ReportReason.behaviour => 'Bad behaviour',
    ReportReason.spam => 'Spam',
    ReportReason.other => 'Something else',
  };
  static String reasonCount(ReportReason r, int n) =>
      n == 1 ? reason(r) : '${reason(r)} × $n';

  static const personTitle = 'Reported person';
  static const personGone = 'This account was deleted.';
  static const isBlocked = 'Blocked';
  static String inGroups(int n) => n == 1 ? 'In 1 group' : 'In $n groups';
  static const groupTitle = 'Group';
  static const groupGone = 'This group was deleted.';
  static const membersTitle = 'Members';
  static const owner = 'Owner';
  static const reported = 'Reported';
  static String groupSummary(int members, int done) =>
      '$members members · $done of 30 juz read';

  static const resetUserName = 'Reset name';
  static const resetUserNameBody =
      'Their name becomes “${NeutralNames.user}” in every group. They can '
      'choose a new one.';
  static const block = 'Block';
  static const blockBody =
      'Their name becomes “${NeutralNames.user}” and they can no longer create '
      'or join groups, take juz or send reports. They can still leave. The '
      'rest of the app keeps working.';
  static const unblock = 'Unblock';
  static const unblockBody = 'They can use groups and choose a name again.';
  static const resetGroupName = 'Reset group name';
  static const resetGroupNameBody =
      'The name becomes “${NeutralNames.group}”. The owner can change it.';
  static const deleteGroup = 'Delete group';
  static const deleteGroupBody =
      "Deleted for every member, with its progress. This can't be undone.";
  static const resolve = 'Close: dealt with';
  static const dismiss = 'Close: nothing wrong';
  static const done = 'Done';
  static const closed = 'Reports closed';
  static const linkFailed = "Couldn't open the page.";
  static const failed = "That didn't work. Refresh and try again.";
  static const offline = 'No connection. Nothing was changed.';

  static String action(AuditAction a) => switch (a) {
    AuditAction.resetUserName => 'Reset a name',
    AuditAction.blockUser => 'Blocked a person',
    AuditAction.unblockUser => 'Unblocked a person',
    AuditAction.resetGroupName => 'Reset a group name',
    AuditAction.deleteGroup => 'Deleted a group',
    AuditAction.resolveReports => 'Closed reports: dealt with',
    AuditAction.dismissReports => 'Closed reports: nothing wrong',
    AuditAction.requestSwitches => 'Queued feature switches',
    AuditAction.withdrawSwitches => 'Withdrew queued switches',
    AuditAction.onlineOff => 'Turned everything online off',
    AuditAction.onlineOn => 'Turned online features back on',
    AuditAction.draftPrayerTimes => 'Sent prayer times for approval',
    AuditAction.withdrawPrayerTimes => 'Withdrew prayer times',
    AuditAction.approvePrayerTimes => 'Approved prayer times',
    AuditAction.rejectPrayerTimes => 'Rejected prayer times',
    AuditAction.queueMessage => 'Queued a message',
    AuditAction.withdrawMessage => 'Withdrew a message',
    AuditAction.requestBanner => 'Queued a message for Home',
    AuditAction.withdrawBanner => 'Withdrew a message for Home',
    AuditAction.publishSwitches => 'Published feature switches',
    AuditAction.publishPrayerTimes => 'Published prayer times',
    AuditAction.sendMessage => 'Sent a message',
    AuditAction.publishBanner => 'Published the message on Home',
  };
  static String actor(AuditEntry e, Staff? me) => e.action.isFromJob
      ? 'Job'
      : e.actorUid == me?.uid
      ? 'You'
      : '${e.actorRole} ${e.actorUid}';

  /// [done], or what went wrong.
  static String outcome(Result<void> result, String done) => result.fold(
    onOk: (_) => done,
    onErr: (f) => f.type == FailureType.noInternet ? offline : failed,
  );

  static String date(DateTime at) =>
      DateFormat('d MMM y, HH:mm', 'en').format(at.toLocal());
}
