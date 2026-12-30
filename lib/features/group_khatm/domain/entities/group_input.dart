import 'dart:convert';
import 'dart:math';

import 'package:deensathi/features/group_khatm/domain/entities/group_limits.dart';

/// Checks and prepares what people type or choose for a group.
abstract final class GroupInput {
  static final RegExp _spaces = RegExp(r'\s+');
  static final RegExp _inviteCode = RegExp(
    '^[A-Za-z0-9_-]{${GroupLimits.inviteCodeLength}}\$',
  );

  static final RegExp _inviteLink = RegExp(
    '/join/([A-Za-z0-9_-]{${GroupLimits.inviteCodeLength}})(?![A-Za-z0-9_-])',
  );

  /// A tidy group name, or null if it is empty or too long.
  static String? groupName(String raw) => _name(raw, GroupLimits.maxGroupName);

  /// A tidy display name, or null if it is empty or too long.
  static String? displayName(String raw) =>
      _name(raw, GroupLimits.maxDisplayName);

  static String? _name(String raw, int max) {
    final name = raw.replaceAll(_spaces, ' ').trim();
    return name.isEmpty || name.length > max ? null : name;
  }

  static bool isInviteCode(String code) => _inviteCode.hasMatch(code);

  /// The code in what someone pasted: the code itself, or an invite link
  /// (also inside a message). Null when there is none.
  static String? inviteCodeIn(String text) {
    final trimmed = text.trim();
    if (isInviteCode(trimmed)) return trimmed;
    return _inviteLink.firstMatch(trimmed)?.group(1);
  }

  static String newInviteCode([Random? random]) {
    final source = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => source.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }
}

/// The deadlines offered when creating a group or starting a round.
enum GroupDeadline {
  tenDays,
  twentyDays,
  withinRamadan;

  /// The end of the last day, or null when it can't be chosen: Ramadan is
  /// over or too far away. [ramadanLastDay] is the 30th fast's date.
  DateTime? endsAt({required DateTime now, required DateTime ramadanLastDay}) {
    final end = switch (this) {
      tenDays => DateTime(now.year, now.month, now.day + 11),
      twentyDays => DateTime(now.year, now.month, now.day + 21),
      withinRamadan => DateTime(
        ramadanLastDay.year,
        ramadanLastDay.month,
        ramadanLastDay.day + 1,
      ),
    };
    final latest = now.add(const Duration(days: GroupLimits.maxDeadlineDays));
    return end.isAfter(now) && !end.isAfter(latest) ? end : null;
  }
}
