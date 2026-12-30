import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/moderation_repository.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Each moderation action from its button: ask, do, say how it went.
class ModerationActions {
  const ModerationActions(this._context, this._ref);

  final BuildContext _context;
  final WidgetRef _ref;

  Future<bool> resetUserName(String uid) => _ask(
    AdminText.resetUserName,
    AdminText.resetUserNameBody,
    (repo, by) => repo.resetUserName(by, uid),
  );

  Future<bool> block(String uid) => _ask(
    AdminText.block,
    AdminText.blockBody,
    (repo, by) => repo.blockUser(by, uid),
    isDanger: true,
  );

  Future<bool> unblock(String uid) => _ask(
    AdminText.unblock,
    AdminText.unblockBody,
    (repo, by) => repo.unblockUser(by, uid),
  );

  Future<bool> resetGroupName(String id) => _ask(
    AdminText.resetGroupName,
    AdminText.resetGroupNameBody,
    (repo, by) => repo.resetGroupName(by, id),
  );

  Future<bool> deleteGroup(String id) => _ask(
    AdminText.deleteGroup,
    AdminText.deleteGroupBody,
    (repo, by) => repo.deleteGroup(by, id),
    isDanger: true,
  );

  Future<bool> close(ReportCase reportCase, {required bool dismissed}) => _do(
    (repo, by) => repo.close(by, reportCase, dismissed: dismissed),
    done: AdminText.closed,
  );

  Future<bool> _ask(
    String title,
    String body,
    Future<Result<void>> Function(ModerationRepository, Staff) action, {
    bool isDanger = false,
  }) async {
    final confirmed = await confirmAction(
      _context,
      title: title,
      body: body,
      action: title,
      isDanger: isDanger,
    );
    return confirmed && _context.mounted && await _do(action);
  }

  /// True when it worked.
  Future<bool> _do(
    Future<Result<void>> Function(ModerationRepository, Staff) action, {
    String done = AdminText.done,
  }) async {
    final messenger = ScaffoldMessenger.of(_context);
    final result = await _ref
        .read(moderationControllerProvider.notifier)
        .run(action);
    if (result == null) return false;
    if (messenger.mounted) {
      messenger.showMessage(
        result.fold(
          onOk: (_) => done,
          onErr: (f) => f.type == FailureType.noInternet
              ? AdminText.offline
              : AdminText.failed,
        ),
      );
    }
    return result is Ok;
  }
}
