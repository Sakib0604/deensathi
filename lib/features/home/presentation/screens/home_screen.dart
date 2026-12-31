import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/clock_provider.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/home/presentation/controllers/home_controller.dart';
import 'package:deensathi/features/home/presentation/widgets/announcement_card.dart';
import 'package:deensathi/features/home/presentation/widgets/countdown_card.dart';
import 'package:deensathi/features/home/presentation/widgets/home_header.dart';
import 'package:deensathi/features/home/presentation/widgets/home_layout.dart';
import 'package:deensathi/features/home/presentation/widgets/install_hint_card.dart';
import 'package:deensathi/features/home/presentation/widgets/last_nights_card.dart';
import 'package:deensathi/features/home/presentation/widgets/prayer_list_card.dart';
import 'package:deensathi/features/khatm/presentation/widgets/khatm_home_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// UI only: reads state from [homeControllerProvider] and lays it out.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    final window = MediaQuery.sizeOf(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final layout = HomeLayout.of(window, textScale: textScale);
    final compact = layout == HomeLayout.compact;
    final fixed = layout.keepsCountdown(window, textScale: textScale);
    final padding = AppSpacing.screen(window.width);

    return Scaffold(
      body: SafeArea(
        child: AsyncValueView(
          value: state,
          onRetry: ref.read(homeControllerProvider.notifier).retry,
          data: (data) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: layout == HomeLayout.wide
                    ? AppSizes.contentMaxWidth
                    : AppSizes.columnMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (fixed)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        padding,
                        padding,
                        padding,
                        0,
                      ),
                      child: _Top(data: data, compact: compact),
                    ),
                  Expanded(
                    child: ListView(
                      padding: fixed
                          ? EdgeInsets.fromLTRB(padding, 0, padding, padding)
                          : EdgeInsets.all(padding),
                      children: layout == HomeLayout.wide
                          ? _wide(data)
                          : [
                              if (!fixed) _Top(data: data, compact: compact),
                              ..._column(data, compact: compact),
                            ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _column(HomeData data, {required bool compact}) {
    final gap = SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md);
    return [
      const AnnouncementCard(),
      const InstallHintCard(),
      _LastNights(data: data),
      gap,
      _TodaysPrayers(data: data),
      gap,
      const KhatmHomeCard(),
    ];
  }

  List<Widget> _wide(HomeData data) => [
    HomeHeader(data: data),
    const AnnouncementCard(),
    const InstallHintCard(),
    const SizedBox(height: AppSpacing.md),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Countdown(data: data),
              _LastNights(data: data),
              const SizedBox(height: AppSpacing.md),
              const KhatmHomeCard(),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(child: _TodaysPrayers(data: data)),
      ],
    ),
  ];
}

/// The date and the countdown: the part of a phone's Home that stays in place.
class _Top extends StatelessWidget {
  const _Top({required this.data, required this.compact});

  final HomeData data;
  final bool compact;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HomeHeader(data: data, compact: compact),
      SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),
      _Countdown(data: data, compact: compact),
    ],
  );
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.data, this.compact = false});

  final HomeData data;
  final bool compact;

  @override
  Widget build(BuildContext context) => CountdownCard(
    schedules: data.schedules,
    isRamadan: data.isRamadan,
    compact: compact,
  );
}

/// Last 10 nights mode; takes no space on other days.
class _LastNights extends ConsumerWidget {
  const _LastNights({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
      featureFlagsProvider.select((f) => f.last10Nights),
    );
    final night = ref.watch(
      clockProvider.select(
        (clock) => data.lastNightAt(clock.value ?? DateTime.now()),
      ),
    );
    if (!enabled || night == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: LastNightsCard(night: night),
    );
  }
}

class _TodaysPrayers extends StatelessWidget {
  const _TodaysPrayers({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: AppText.section(context.l10n.todaysPrayers)),
            AppButton.text(
              label: context.l10n.fullTimetable,
              onPressed: () => context.push(RoutePaths.timetable),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        PrayerListCard(schedule: data.schedules.today),
      ],
    );
  }
}
