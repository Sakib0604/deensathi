import 'package:deensathi/features/group_khatm/domain/entities/group_limits.dart';

enum GroupStatus { active, completed, archived }

/// How the 30 juz are shared out.
enum SplitMode { choose, even }

enum JuzStatus { claimed, done }

/// How one juz looks to one member.
enum JuzView { free, mine, taken, done }

class GroupMember {
  const GroupMember({
    required this.uid,
    required this.name,
    required this.joinedAt,
    this.isHidden = false,
  });

  final String uid;
  final String name;
  final DateTime joinedAt;

  /// This user chose not to see the name; [name] is then a stand-in.
  final bool isHidden;
}

/// Who took a juz, and whether it has been read.
class JuzClaim {
  const JuzClaim({required this.uid, required this.status});

  final String uid;
  final JuzStatus status;

  bool get isDone => status == JuzStatus.done;
}

/// One group reading the Quran together. The server checks every change
/// again (`firebase/firestore.rules`); the rules here decide what the app
/// offers.
class GroupKhatm {
  const GroupKhatm({
    required this.id,
    required this.name,
    required this.ownerUid,
    required this.splitMode,
    required this.deadline,
    required this.maxMembers,
    required this.status,
    required this.round,
    required this.inviteCode,
    required this.members,
    required this.juz,
  });

  static const int juzCount = 30;

  final String id;
  final String name;
  final String ownerUid;
  final SplitMode splitMode;
  final DateTime deadline;
  final int maxMembers;
  final GroupStatus status;

  /// 1 for the first khatm; "start another round" adds one.
  final int round;
  final String inviteCode;
  final Map<String, GroupMember> members;

  /// Juz number (1–30) → claim; juz nobody took are missing.
  final Map<int, JuzClaim> juz;

  bool isOwner(String uid) => uid == ownerUid;
  bool canManageMembers(String uid) =>
      isOwner(uid) && status != GroupStatus.archived;
  bool isMember(String uid) => members.containsKey(uid);
  bool get isFull => members.length >= maxMembers;
  int get doneCount => juz.values.where((c) => c.isDone).length;

  /// The group with [placeholder] for the names of [uids].
  GroupKhatm hiding(Set<String> uids, String placeholder) => GroupKhatm(
    id: id,
    name: name,
    ownerUid: ownerUid,
    splitMode: splitMode,
    deadline: deadline,
    maxMembers: maxMembers,
    status: status,
    round: round,
    inviteCode: inviteCode,
    juz: juz,
    members: {
      for (final m in members.values)
        m.uid: uids.contains(m.uid)
            ? GroupMember(
                uid: m.uid,
                name: placeholder,
                joinedAt: m.joinedAt,
                isHidden: true,
              )
            : m,
    },
  );

  /// Free when nobody took it, or when whoever took it has left before
  /// reading it. A juz that was read stays read.
  bool isFree(int number) {
    final claim = juz[number];
    return claim == null || (!claim.isDone && !isMember(claim.uid));
  }

  List<int> get freeJuz => [
    for (var n = 1; n <= juzCount; n++)
      if (isFree(n)) n,
  ];

  List<int> juzOf(String uid) => [
    for (var n = 1; n <= juzCount; n++)
      if (juz[n]?.uid == uid) n,
  ];

  JuzView viewOf(int number, String uid) {
    if (isFree(number)) return JuzView.free;
    final claim = juz[number]!;
    if (claim.isDone) return JuzView.done;
    return claim.uid == uid ? JuzView.mine : JuzView.taken;
  }

  /// The juz this member still has to read, in order.
  List<int> unreadOf(String uid) => [
    for (final n in juzOf(uid))
      if (!juz[n]!.isDone) n,
  ];

  /// The last day for reading.
  DateTime get lastDay => lastDayBefore(deadline);

  /// A deadline is the moment its last day ends.
  static DateTime lastDayBefore(DateTime deadline) {
    final last = deadline.toLocal().subtract(const Duration(seconds: 1));
    return DateTime(last.year, last.month, last.day);
  }

  /// Days after [today] still left: 0 on the last day, negative once over.
  int daysLeft(DateTime today) {
    final last = lastDay;
    return DateTime.utc(
      last.year,
      last.month,
      last.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  }

  bool canClaim(int number, String uid) =>
      _isActiveMember(uid) && _isJuz(number) && isFree(number);

  /// Members give back their own juz; the owner anyone's. Not once read.
  bool canRelease(int number, String uid) {
    final claim = juz[number];
    return _isActiveMember(uid) &&
        claim != null &&
        !claim.isDone &&
        (claim.uid == uid || isOwner(uid));
  }

  /// The owner may give any juz that isn't read yet to a member.
  bool canAssign(int number, String memberUid) =>
      _isActiveMember(memberUid) &&
      _isJuz(number) &&
      !(juz[number]?.isDone ?? false);

  /// Only the person who took a juz can say it was read.
  bool canMarkDone(int number, String uid) {
    final claim = juz[number];
    return _isActiveMember(uid) &&
        claim != null &&
        !claim.isDone &&
        claim.uid == uid;
  }

  /// Taking back a mistaken "done", until the khatm is complete.
  bool canUndoDone(int number, String uid) {
    final claim = juz[number];
    return _isActiveMember(uid) &&
        claim != null &&
        claim.isDone &&
        claim.uid == uid;
  }

  /// Members in the order they joined.
  List<GroupMember> get membersByJoining =>
      members.values.toList()..sort((a, b) {
        final byTime = a.joinedAt.compareTo(b.joinedAt);
        return byTime != 0 ? byTime : a.uid.compareTo(b.uid);
      });

  /// Who becomes owner when the owner leaves without handing over: the
  /// longest-standing other member. Null when the owner is alone (leaving
  /// then deletes the group).
  GroupMember? get successor {
    for (final m in membersByJoining) {
      if (m.uid != ownerUid) return m;
    }
    return null;
  }

  /// "Split evenly" groups with juz nobody has yet, seen by the owner.
  bool awaitsSplit(String uid) =>
      isOwner(uid) &&
      status == GroupStatus.active &&
      splitMode == SplitMode.even &&
      freeJuz.isNotEmpty;

  /// Shares every juz not read yet among the members, as juz → uid. Totals
  /// (counting juz already read) end as equal as possible, and everyone gets
  /// neighbouring juz, in the order they joined.
  Map<int, String> evenSplit() {
    final order = [for (final m in membersByJoining) m.uid];
    final open = [
      for (var n = 1; n <= juzCount; n++)
        if (!(juz[n]?.isDone ?? false)) n,
    ];
    final total = {
      for (final uid in order)
        uid: juz.values.where((c) => c.isDone && c.uid == uid).length,
    };
    final share = {for (final uid in order) uid: 0};
    for (var i = 0; i < open.length; i++) {
      final least = order.reduce((a, b) => total[b]! < total[a]! ? b : a);
      total[least] = total[least]! + 1;
      share[least] = share[least]! + 1;
    }
    final result = <int, String>{};
    var next = 0;
    for (final uid in order) {
      for (var i = 0; i < share[uid]!; i++) {
        result[open[next++]] = uid;
      }
    }
    return result;
  }

  bool _isActiveMember(String uid) =>
      status == GroupStatus.active && isMember(uid);
  static bool _isJuz(int number) => number >= 1 && number <= juzCount;

  /// The smallest member limit the owner may set now.
  int get lowestMaxMembers => members.length > GroupLimits.minMembers
      ? members.length
      : GroupLimits.minMembers;
}
