import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/home/presentation/controllers/home_controller.dart';
import 'package:deensathi/features/home/presentation/widgets/countdown_card.dart';
import 'package:deensathi/features/home/presentation/widgets/prayer_list_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
          data: (schedule) => ListView(
            padding: EdgeInsets.all(padding),
            children: [
              AppText.headline(context.l10n.appName),
              const SizedBox(height: AppSpacing.md),
              CountdownCard(schedule: schedule),
              const SizedBox(height: AppSpacing.md),
              AppText.section(context.l10n.todaysPrayers),
              const SizedBox(height: AppSpacing.xs),
              PrayerListCard(schedule: schedule),
            ],
          ),
        ),
      ),
    );
  }
}
