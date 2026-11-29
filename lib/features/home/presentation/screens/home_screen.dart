import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/home/presentation/controllers/home_controller.dart';
import 'package:deensathi/features/home/presentation/widgets/countdown_card.dart';
import 'package:deensathi/features/home/presentation/widgets/home_header.dart';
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
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: SafeArea(
        child: AsyncValueView(
          value: state,
          onRetry: ref.read(homeControllerProvider.notifier).retry,
          data: (data) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.columnMaxWidth,
              ),
              child: ListView(
                padding: EdgeInsets.all(padding),
                children: [
                  HomeHeader(data: data),
                  const SizedBox(height: AppSpacing.md),
                  CountdownCard(
                    schedules: data.schedules,
                    isRamadan: data.isRamadan,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppText.section(context.l10n.todaysPrayers),
                      ),
                      AppButton.text(
                        label: context.l10n.fullTimetable,
                        onPressed: () => context.push(RoutePaths.timetable),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  PrayerListCard(schedule: data.schedules.today),
                  const SizedBox(height: AppSpacing.md),
                  const KhatmHomeCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
