import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/app_clipboard.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_actions_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_providers.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/hidden_members_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_feedback.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_report_sheet.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_sheets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The taps on the group screen, from sheet to confirmation to result.
class GroupActions {
  const GroupActions(
    this._context,
    this._ref,
    this._group,
    this._uid, {
    required this.canReport,
  });

  final BuildContext _context;
  final WidgetRef _ref;
  final GroupKhatm _group;
  final String _uid;

  /// The server takes no reports from blocked users.
  final bool canReport;

  GroupActionsController get _controller =>
      _ref.read(groupActionsProvider(_group.id).notifier);

  HiddenMembersController get _hidden =>
      _ref.read(hiddenMembersProvider.notifier);

  Future<void> openJuz(int number) async {
    final action = await showJuzSheet(_context, _group, number, _uid);
    if (action == null || !_context.mounted) return;
    switch (action) {
      case JuzAction.claim:
        await _do(() => _controller.claim(number));
      case JuzAction.markDone:
        await markDone(number);
      case JuzAction.undoDone:
        await _do(() => _controller.undoDone(number));
      case JuzAction.release:
        await _do(() => _controller.release(number));
      case JuzAction.assign:
        final to = await showAssignSheet(_context, _group, number);
        if (to != null) await _do(() => _controller.assign(number, to));
    }
  }

  Future<void> markDone(int number) => _do(() => _controller.markDone(number));

  Future<void> openMember(GroupMember member) async {
    final l10n = _context.l10n;
    final action = await showMemberSheet(
      _context,
      member,
      canManage: _group.canManageMembers(_uid),
      canReport: canReport,
    );
    switch (action) {
      case null:
        break;
      case MemberAction.handOver:
        await _confirmAndDo(
          title: l10n.groupHandOver,
          body: l10n.groupHandOverBody(member.name),
          run: () => _controller.handOver(member.uid),
        );
      case MemberAction.remove:
        await _confirmAndDo(
          title: l10n.groupRemove,
          body: l10n.groupRemoveBody(member.name),
          isDanger: true,
          run: () => _controller.removeMember(member.uid),
        );
      case MemberAction.report:
        await _report(member.name, memberUid: member.uid);
      case MemberAction.hide:
        await _do(() => _hidden.hide(member.uid), done: l10n.groupHideDone);
      case MemberAction.show:
        await _do(() => _hidden.show(member.uid));
    }
  }

  Future<void> openInvite() async {
    final l10n = _context.l10n;
    final action = await showInviteSheet(_context, _group, _uid);
    switch (action) {
      case null:
        break;
      case InviteAction.copyLink:
        final base = _ref.read(appConfigProvider).webBaseUrl;
        final link = AppUrls.groupInvite(base, _group.inviteCode);
        await _copy(link, l10n.groupLinkCopied);
      case InviteAction.copyCode:
        await _copy(_group.inviteCode, l10n.groupCodeCopied);
      case InviteAction.replace:
        await _confirmAndDo(
          title: l10n.groupNewCode,
          body: l10n.groupNewCodeBody,
          done: l10n.groupNewCodeDone,
          run: _controller.replaceInvite,
        );
    }
  }

  Future<void> _copy(String text, String done) async {
    final copied = await AppClipboard.copy(text);
    if (!_context.mounted) return;
    _context.showMessage(copied ? done : _context.l10n.copyFailed);
  }

  Future<void> openMenu() async {
    final action = await showGroupMenu(
      _context,
      _group,
      _uid,
      canReport: canReport,
    );
    if (action == null || !_context.mounted) return;
    switch (action) {
      case GroupMenuAction.settings:
        await _context.push(RoutePaths.groupSettings(_group.id));
      case GroupMenuAction.splitEvenly:
        await splitEvenly();
      case GroupMenuAction.report:
        await _report(_group.name);
      case GroupMenuAction.leave:
        await _leave();
      case GroupMenuAction.delete:
        final l10n = _context.l10n;
        await _confirmAndDo(
          title: l10n.groupDelete,
          body: l10n.groupDeleteBody,
          isDanger: true,
          closes: true,
          run: _controller.delete,
        );
    }
  }

  Future<void> splitEvenly() {
    final l10n = _context.l10n;
    return _confirmAndDo(
      title: l10n.groupSplitNow,
      body: l10n.groupSplitNowBody(_context.digits(_group.members.length)),
      run: _controller.splitEvenly,
    );
  }

  Future<void> startNextRound() async {
    final deadline = await showNextRoundSheet(_context);
    if (deadline == null || !_context.mounted) return;
    final end = _ref.read(groupDeadlinesProvider)[deadline];
    if (end != null) await _do(() => _controller.startRound(end));
  }

  Future<void> _report(String name, {String? memberUid}) async {
    if (!_context.mounted) return;
    final reason = await showReportSheet(_context, name);
    if (reason == null || !_context.mounted) return;
    final result = await _controller.report(reason, memberUid: memberUid);
    if (!_context.mounted) return;
    _context.showOutcome(
      result,
      done: _context.l10n.groupReportDone,
      failureText: _context.groupReportFailure,
    );
  }

  Future<void> _leave() {
    final l10n = _context.l10n;
    final next = _group.successor;
    return _confirmAndDo(
      title: l10n.groupLeave,
      body: switch (_group.isOwner(_uid)) {
        false => l10n.groupLeaveBody,
        true when next != null => l10n.groupLeaveOwnerBody(next.name),
        true => l10n.groupLeaveLastBody,
      },
      isDanger: true,
      closes: true,
      run: _controller.leave,
    );
  }

  Future<void> _confirmAndDo({
    required String title,
    required String body,
    required Future<Result<void>?> Function() run,
    String? done,
    bool isDanger = false,
    bool closes = false,
  }) async {
    if (!_context.mounted) return;
    final confirmed = await confirmAction(
      _context,
      title: title,
      body: body,
      action: title,
      isDanger: isDanger,
    );
    if (confirmed) await _do(run, done: done, closes: closes);
  }

  Future<void> _do(
    Future<Result<void>?> Function() run, {
    String? done,
    bool closes = false,
  }) async {
    if (!_context.mounted) return;
    final result = await run();
    if (!_context.mounted) return;
    if (_context.showOutcome(result, done: done) && closes) _context.goBack();
  }
}
