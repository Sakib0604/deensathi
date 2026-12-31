import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/prayer_draft_controller.dart';
import 'package:deensathi/features/admin/presentation/prayer_draft_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The buttons of the prayer-times page: ask, do, say how it went.
class PrayerDraftActions {
  const PrayerDraftActions(this._context, this._ref);

  final BuildContext _context;
  final WidgetRef _ref;

  PrayerDraftController get _controller =>
      _ref.read(prayerDraftControllerProvider.notifier);

  Future<void> submit(PrayerValues from, PrayerValues to) => _ask(
    title: PrayerDraftText.submitTitle,
    body: summary(from, to),
    action: PrayerDraftText.submit,
    run: () => _controller.submit(to),
  );

  Future<void> approve(PrayerDraft draft) => _ask(
    title: PrayerDraftText.approveTitle,
    body: PrayerDraftText.approveBody,
    action: PrayerDraftText.approve,
    run: () => _controller.decide(draft, approved: true),
  );

  Future<void> reject(PrayerDraft draft) =>
      _do(() => _controller.decide(draft, approved: false));

  Future<void> withdraw(PrayerDraft draft) =>
      _do(() => _controller.withdraw(draft));

  Future<void> openPublishing() async {
    final messenger = ScaffoldMessenger.of(_context);
    final opened = await _ref
        .read(linkOpenerProvider)
        .open(AppUrls.publishWorkflow);
    if (!opened && messenger.mounted) {
      messenger.showMessage(AdminText.linkFailed);
    }
  }

  static String summary(PrayerValues from, PrayerValues to) {
    final districts = from.changesTo(to).length;
    return [
      if (from.ramadanStart != to.ramadanStart)
        PrayerDraftText.ramadanChange(from.ramadanStart, to.ramadanStart),
      if (districts > 0) PrayerDraftText.districtCount(districts),
    ].join('\n');
  }

  Future<void> _ask({
    required String title,
    required String body,
    required String action,
    required Future<Result<void>?> Function() run,
  }) async {
    final confirmed = await confirmAction(
      _context,
      title: title,
      body: body,
      action: action,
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
