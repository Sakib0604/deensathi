import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_segmented_tabs.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/features/admin/domain/entities/home_banner.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/banner_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/banner_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Writes a new message. What is typed stays until it was queued.
class BannerForm extends ConsumerStatefulWidget {
  const BannerForm({super.key, required this.replaces});

  /// There is a message on Home now.
  final bool replaces;

  @override
  ConsumerState<BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends ConsumerState<BannerForm> {
  final _bn = TextEditingController();
  final _en = TextEditingController();
  int? _days = HomeBanner.durations.first;

  @override
  void dispose() {
    _bn.dispose();
    _en.dispose();
    super.dispose();
  }

  HomeBanner _banner(DateTime today) => HomeBanner(
    bn: _bn.text,
    en: _en.text,
    until: HomeBanner.lastDay(today, _days),
  );

  Future<void> _queue(HomeBanner banner) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmAction(
      context,
      title: BannerText.queueTitle,
      body: [
        ...BannerText.lines(banner),
        if (widget.replaces) BannerText.replaces,
      ].join('\n\n'),
      action: BannerText.queue,
    );
    if (!confirmed || !mounted) return;
    final result = await ref
        .read(bannerControllerProvider.notifier)
        .queue(banner);
    if (result == null || !messenger.mounted) return;
    messenger.showMessage(AdminText.outcome(result, AdminText.done));
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner(ref.watch(todayProvider));
    String? problem(String text) =>
        HomeBanner.fits(text) ? null : BannerText.tooLong;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        const AppText.section(BannerText.newTitle),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              AppTextField(
                label: BannerText.bn,
                controller: _bn,
                maxLines: 3,
                errorText: problem(banner.bn),
                onChanged: (_) => setState(() {}),
              ),
              AppTextField(
                label: BannerText.en,
                controller: _en,
                maxLines: 3,
                errorText: problem(banner.en),
                onChanged: (_) => setState(() {}),
              ),
              const AppText.caption(
                BannerText.enHelp,
                color: AppColors.inkMuted,
              ),
            ],
          ),
        ),
        const AppText.section(BannerText.howLong),
        AppSegmentedTabs(
          labels: [
            for (final d in HomeBanner.durations) BannerText.duration(d),
          ],
          selected: HomeBanner.durations.indexOf(_days),
          onSelect: (i) => setState(() => _days = HomeBanner.durations[i]),
        ),
        AppText.caption(
          BannerText.until(banner.until),
          color: AppColors.inkMuted,
        ),
        AppButton(
          label: BannerText.queue,
          isLoading: ref.watch(bannerControllerProvider),
          onPressed: banner.isReady ? () => _queue(banner) : null,
        ),
      ],
    );
  }
}
