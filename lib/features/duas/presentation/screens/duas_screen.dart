import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/duas/domain/entities/dua.dart';
import 'package:deensathi/features/duas/presentation/controllers/duas_controller.dart';
import 'package:deensathi/features/duas/presentation/widgets/dua_card.dart';
import 'package:deensathi/features/duas/presentation/widgets/dua_category_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Duas tab: four sections; the chosen dua in full, the section's others
/// below it.
class DuasScreen extends ConsumerStatefulWidget {
  const DuasScreen({super.key});

  @override
  ConsumerState<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends ConsumerState<DuasScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(Dua dua) {
    ref.read(duasControllerProvider.notifier).open(dua);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _copy(Dua dua) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: duaCopyText(dua, l10n, bangla: context.isBangla)),
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: AppText(l10n.duasCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(featureFlagsProvider.select((f) => f.duas));
    if (!enabled) return const FeatureOffView();

    final duas = ref.watch(duasProvider);
    final selection = ref.watch(duasControllerProvider);
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: SafeArea(
        child: AsyncValueView(
          value: duas,
          onRetry: () => ref.invalidate(duasProvider),
          data: (all) {
            final (:open, :others) = selection.arrange(all);
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.columnMaxWidth,
                ),
                child: ListView(
                  controller: _scroll,
                  padding: EdgeInsets.all(padding),
                  children: [
                    AppText.headline(l10n.tabDuas),
                    const SizedBox(height: AppSpacing.md),
                    DuaCategoryChips(
                      selected: selection.category,
                      onSelect: ref
                          .read(duasControllerProvider.notifier)
                          .selectCategory,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (open != null)
                      DuaCard(dua: open, onCopy: () => _copy(open)),
                    if (others.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final (i, dua) in others.indexed)
                              AppNavRow(
                                label: dua.title.of(bangla: bangla),
                                isFirst: i == 0,
                                onTap: () => _open(dua),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
