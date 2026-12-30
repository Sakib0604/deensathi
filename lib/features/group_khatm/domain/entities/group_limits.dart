/// Limits of Group Khatm. `firebase/firestore.rules` enforces the same
/// numbers; a test keeps the two equal.
abstract final class GroupLimits {
  static const int maxGroupsPerUser = 10;
  static const int maxOwnedGroups = 5;
  static const int maxMembers = 30;
  static const int minMembers = 2;
  static const int maxGroupName = 60;
  static const int maxDisplayName = 40;
  static const int maxDeadlineDays = 120;

  /// 16 random bytes in base64url: 128 bits, so codes can't be guessed.
  static const int inviteCodeLength = 22;
}
