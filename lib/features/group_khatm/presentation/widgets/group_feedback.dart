import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/failure_text.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_limits.dart';
import 'package:flutter/material.dart';

extension GroupTexts on BuildContext {
  String groupFailure(AppFailure failure) => switch (failure.type) {
    FailureType.conflict => l10n.groupConflict,
    FailureType.forbidden || FailureType.notFound => l10n.errorNotAllowed,
    FailureType.limitReached => l10n.groupLimitReached(
      digits(GroupLimits.maxGroupsPerUser),
      digits(GroupLimits.maxOwnedGroups),
    ),
    final type => l10n.failureText(type),
  };

  String groupJoinFailure(AppFailure failure) => switch (failure.type) {
    FailureType.notFound => l10n.groupCodeWrong,
    FailureType.forbidden || FailureType.conflict => l10n.groupFullOrClosed,
    _ => groupFailure(failure),
  };

  /// The rules can't say why they refused; a second report is the usual case.
  String groupReportFailure(AppFailure failure) =>
      failure.type == FailureType.forbidden
      ? l10n.groupReportRefused
      : groupFailure(failure);

  /// "5 members · 10 days left"; the time only while people are reading.
  String groupSummary(GroupKhatm group, DateTime today) => [
    l10n.groupMembers(group.members.length, digits(group.members.length)),
    if (group.status == GroupStatus.active) _timeLeft(l10n, group, today),
  ].join(' · ');

  String _timeLeft(AppLocalizations l10n, GroupKhatm group, DateTime today) =>
      switch (group.daysLeft(today)) {
        < 0 => l10n.groupOverdue,
        0 => l10n.groupLastDay,
        final days => l10n.groupDaysLeft(days, digits(days)),
      };

  void showMessage(String text) => ScaffoldMessenger.of(this).showMessage(text);

  /// Shows what went wrong, or [done] when it worked. True when it worked.
  bool showOutcome(
    Result<void>? result, {
    String? done,
    String Function(AppFailure)? failureText,
  }) {
    switch (result) {
      case null:
        return false;
      case Err(:final failure):
        showMessage((failureText ?? groupFailure)(failure));
        return false;
      case Ok():
        if (done != null) showMessage(done);
        return true;
    }
  }
}
