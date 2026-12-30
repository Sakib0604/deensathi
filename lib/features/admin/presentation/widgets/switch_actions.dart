import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/switches_controller.dart';
import 'package:deensathi/features/admin/presentation/switches_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The buttons of the switches page: ask, do, say how it went.
class SwitchActions {
  const SwitchActions(this._context, this._ref);

  final BuildContext _context;
  final WidgetRef _ref;

  SwitchesController get _controller =>
      _ref.read(switchesControllerProvider.notifier);

  Future<void> queue(SwitchValues values, List<SwitchChange> changes) => _ask(
    title: SwitchesText.queueTitle,
    body: changes.map(SwitchesText.change).join('\n'),
    action: SwitchesText.queueAction,
    run: () => _controller.queue(values),
  );

  Future<void> withdraw() => _do(_controller.withdraw);

  Future<void> setOnlineOff({required bool isOff}) => _ask(
    title: isOff ? SwitchesText.stop : SwitchesText.allow,
    body: isOff ? SwitchesText.stopBody : SwitchesText.allowBody,
    action: isOff ? SwitchesText.stop : SwitchesText.allow,
    isDanger: isOff,
    run: () => _controller.setOnlineOff(isOff: isOff),
  );

  Future<void> openPublishing() async {
    final messenger = ScaffoldMessenger.of(_context);
    final opened = await _ref
        .read(linkOpenerProvider)
        .open(AppUrls.publishWorkflow);
    if (!opened && messenger.mounted) {
      messenger.showMessage(SwitchesText.linkFailed);
    }
  }

  Future<void> _ask({
    required String title,
    required String body,
    required String action,
    required Future<Result<void>?> Function() run,
    bool isDanger = false,
  }) async {
    final confirmed = await confirmAction(
      _context,
      title: title,
      body: body,
      action: action,
      isDanger: isDanger,
    );
    if (confirmed && _context.mounted) await _do(run);
  }

  Future<void> _do(Future<Result<void>?> Function() run) async {
    final messenger = ScaffoldMessenger.of(_context);
    final result = await run();
    if (result == null || !messenger.mounted) return;
    messenger.showMessage(AdminText.outcome(result, AdminText.done));
  }
}
