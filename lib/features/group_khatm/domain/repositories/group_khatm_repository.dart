import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';

/// Group Khatm on the server. Methods that take a [GroupKhatm] act on the
/// version the user is looking at; if it turns out to be old, they try once
/// more with the newest one. `conflict` means the change no longer makes
/// sense (someone took that juz first, or the group changed).
abstract interface class GroupKhatmRepository {
  /// Null before the user has chosen a name.
  Future<Result<GroupProfile?>> profile(String uid);

  /// Creates the profile, or renames the user here and in every group.
  Future<Result<void>> saveDisplayName(String uid, String name);

  /// Leaves every group as [leave] does, then deletes the profile. Safe to
  /// repeat after a failure. `forbidden` for a blocked user, once they are
  /// out of their groups: only a moderator deletes that profile.
  Future<Result<void>> deleteProfile(String uid);

  /// The group now and after every change. `forbidden` when the user is no
  /// longer a member or the group is gone.
  Stream<Result<GroupKhatm>> watchGroup(String groupId);

  /// The new group's id. `limitReached` when the user has too many.
  Future<Result<String>> create(GroupProfile owner, GroupSettings settings);

  /// The joined group's id. `notFound` for a wrong or replaced code,
  /// `forbidden` when the group is full or closed.
  Future<Result<String>> join(GroupProfile user, String inviteCode);

  Future<Result<void>> claim(GroupKhatm group, int juz, String uid);
  Future<Result<void>> release(GroupKhatm group, int juz, String uid);
  Future<Result<void>> markDone(GroupKhatm group, int juz, String uid);
  Future<Result<void>> undoDone(GroupKhatm group, int juz, String uid);

  /// Leaves the group: an owner's place goes to the longest-standing
  /// member, and a group without members is deleted.
  Future<Result<void>> leave(GroupKhatm group, String uid);

  /// Takes a group the user is no longer in off their list.
  Future<Result<void>> forget(String groupId, String uid);

  // Owner only.
  Future<Result<void>> assign(GroupKhatm group, int juz, String memberUid);
  Future<Result<void>> splitEvenly(GroupKhatm group);
  Future<Result<void>> changeSettings(GroupKhatm group, GroupSettings settings);
  Future<Result<void>> replaceInvite(GroupKhatm group);

  /// Also replaces the invite code, or they could come back.
  Future<Result<void>> removeMember(GroupKhatm group, String memberUid);
  Future<Result<void>> handOver(GroupKhatm group, String memberUid);
  Future<Result<void>> startRound(GroupKhatm group, DateTime deadline);
  Future<Result<void>> delete(GroupKhatm group);

  /// Reports the group, or one member. `forbidden` also when this user
  /// already reported the same thing: the first report counts.
  Future<Result<void>> report(
    GroupKhatm group, {
    required String reporterUid,
    required ReportReason reason,
    String? memberUid,
  });
}
