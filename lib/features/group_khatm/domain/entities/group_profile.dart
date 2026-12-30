import 'package:deensathi/features/group_khatm/domain/entities/group_limits.dart';

/// The user's own record: their name in groups, and which groups they are
/// in. Nobody else can read it.
class GroupProfile {
  const GroupProfile({
    required this.uid,
    required this.displayName,
    this.isBlocked = false,
    this.groupIds = const [],
    this.ownedGroupIds = const [],
  });

  final String uid;
  final String displayName;

  /// Set by a moderator: can leave groups, nothing else.
  final bool isBlocked;
  final List<String> groupIds;
  final List<String> ownedGroupIds;

  GroupProfile renamed(String name) => _with(displayName: name);

  GroupProfile withGroup(String id, {bool owned = false}) => _with(
    groupIds: {...groupIds, id}.toList(),
    ownedGroupIds: owned ? {...ownedGroupIds, id}.toList() : null,
  );

  GroupProfile withoutGroup(String id) => _with(
    groupIds: groupIds.where((g) => g != id).toList(),
    ownedGroupIds: ownedGroupIds.where((g) => g != id).toList(),
  );

  /// Still a member, no longer the owner.
  GroupProfile withoutOwning(String id) =>
      _with(ownedGroupIds: ownedGroupIds.where((g) => g != id).toList());

  GroupProfile _with({
    String? displayName,
    List<String>? groupIds,
    List<String>? ownedGroupIds,
  }) => GroupProfile(
    uid: uid,
    displayName: displayName ?? this.displayName,
    isBlocked: isBlocked,
    groupIds: groupIds ?? this.groupIds,
    ownedGroupIds: ownedGroupIds ?? this.ownedGroupIds,
  );

  bool get canJoin =>
      !isBlocked && groupIds.length < GroupLimits.maxGroupsPerUser;
  bool get canCreate =>
      canJoin && ownedGroupIds.length < GroupLimits.maxOwnedGroups;
}
