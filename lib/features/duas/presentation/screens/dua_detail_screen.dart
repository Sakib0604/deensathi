import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/duas/presentation/controllers/duas_controller.dart';
import 'package:deensathi/features/duas/presentation/widgets/dua_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One dua on its own, opened from elsewhere in the app.
class DuaDetailScreen extends ConsumerWidget {
  const DuaDetailScreen({super.key, required this.duaId});

  final String duaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(featureFlagsProvider.select((f) => f.duas));
    if (!enabled) return const FeatureOffView();

    final l10n = context.l10n;
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.columnMaxWidth,
            ),
            child: ListView(
              padding: EdgeInsets.all(padding),
              children: [
                Row(
                  children: [
                    AppIconButton.back(
                      semanticLabel: l10n.back,
                      onPressed: context.goBack,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: AppText.title(l10n.tabDuas)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AsyncValueView(
                  value: ref.watch(duaByIdProvider(duaId)),
                  onRetry: () => ref.invalidate(duasProvider),
                  data: (dua) => dua == null
                      ? const SizedBox.shrink()
                      : DuaCard(dua: dua, onCopy: () => copyDua(context, dua)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
