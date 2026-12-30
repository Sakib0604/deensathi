import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_segmented_tabs.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/presentation/controllers/quran_controllers.dart';
import 'package:deensathi/features/quran/presentation/widgets/quran_list_rows.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Quran tab: search, continue reading, and surah / para / bookmark lists.
class QuranScreen extends ConsumerWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(quranListControllerProvider);
    final controller = ref.read(quranListControllerProvider.notifier);
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: SafeArea(
        child: AsyncValueView(
          value: ref.watch(quranIndexProvider),
          onRetry: () => ref.invalidate(quranIndexProvider),
          data: (index) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.columnMaxWidth,
              ),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(padding, padding, padding, 0),
                    sliver: SliverList.list(
                      children: [
                        AppText.headline(l10n.tabQuran),
                        const SizedBox(height: AppSpacing.sm),
                        AppTextField.search(
                          hint: l10n.quranSearchHint,
                          semanticLabel: l10n.quranSearchHint,
                          onChanged: controller.search,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _ContinueCard(index: index),
                        AppSegmentedTabs(
                          labels: [
                            l10n.quranTabSurah,
                            l10n.quranTabPara,
                            l10n.quranTabBookmarks,
                          ],
                          selected: state.tab.index,
                          onSelect: (i) =>
                              controller.selectTab(QuranListTab.values[i]),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(padding, 0, padding, padding),
                    sliver: switch (state.tab) {
                      QuranListTab.surah => const _SurahList(),
                      QuranListTab.para => _ParaList(index: index),
                      QuranListTab.bookmarks => _BookmarkList(index: index),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Where you left off" card; hidden until something has been read.
class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({required this.index});

  final QuranIndex index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(quranPrefsProvider.select((p) => p.lastRead));
    if (last == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final bangla = context.isBangla;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        tone: AppCardTone.primary,
        onTap: () =>
            context.push(RoutePaths.surah(last.surah, ayah: last.ayah)),
        child: Row(
          children: [
            const Icon(Icons.bookmark_rounded, color: AppColors.accent),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.caption(
                    l10n.quranLastRead,
                    color: AppColors.onPrimaryMuted,
                  ),
                  AppText(
                    l10n.quranSurahAyah(
                      index.surah(last.surah).name(bangla: bangla),
                      '${last.ayah}'.withDigits(bangla: bangla),
                    ),
                    color: AppColors.onPrimary,
                    weight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            AppText.label(l10n.quranContinue, color: AppColors.onPrimary),
          ],
        ),
      ),
    );
  }
}

class _SurahList extends ConsumerWidget {
  const _SurahList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(filteredSurahsProvider).value ?? const [];
    if (surahs.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppText(
            context.l10n.quranNoSurahFound,
            color: AppColors.inkMuted,
            align: TextAlign.center,
          ),
        ),
      );
    }
    final bangla = context.isBangla;
    return _Card(
      count: surahs.length,
      builder: (i) {
        final s = surahs[i];
        return QuranListRow(
          number: s.id,
          title: s.name(bangla: bangla),
          subtitle: surahMeta(context, s),
          arabic: s.nameAr,
          isFirst: i == 0,
          onTap: () => context.push(RoutePaths.surah(s.id)),
        );
      },
    );
  }
}

class _ParaList extends StatelessWidget {
  const _ParaList({required this.index});

  final QuranIndex index;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    String n(int v) => '$v'.withDigits(bangla: bangla);
    return _Card(
      count: index.juzStarts.length,
      builder: (i) {
        final j = index.juzStarts[i];
        return QuranListRow(
          number: j.juz,
          title: l10n.quranParaName(n(j.juz)),
          subtitle: l10n.quranParaStart(
            index.surah(j.surah).name(bangla: bangla),
            n(j.ayah),
            n(j.page),
          ),
          isFirst: i == 0,
          onTap: () => context.push(RoutePaths.surah(j.surah, ayah: j.ayah)),
        );
      },
    );
  }
}

class _BookmarkList extends ConsumerWidget {
  const _BookmarkList({required this.index});

  final QuranIndex index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(quranPrefsProvider.select((p) => p.bookmarks));
    final l10n = context.l10n;
    final bangla = context.isBangla;
    if (bookmarks.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppText(
            l10n.quranNoBookmarks,
            color: AppColors.inkMuted,
            align: TextAlign.center,
          ),
        ),
      );
    }
    return _Card(
      count: bookmarks.length,
      builder: (i) {
        final b = bookmarks[i];
        final s = index.surah(b.surah);
        return QuranListRow(
          number: s.id,
          title: l10n.quranSurahAyah(
            s.name(bangla: bangla),
            '${b.ayah}'.withDigits(bangla: bangla),
          ),
          subtitle: surahMeta(context, s),
          isFirst: i == 0,
          onTap: () => context.push(RoutePaths.surah(b.surah, ayah: b.ayah)),
        );
      },
    );
  }
}

/// A lazily built list inside one bordered card.
class _Card extends StatelessWidget {
  const _Card({required this.count, required this.builder});

  final int count;
  final Widget Function(int index) builder;

  @override
  Widget build(BuildContext context) {
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: AppColors.outline),
      ),
      sliver: SliverList.builder(
        itemCount: count,
        itemBuilder: (context, i) => builder(i),
      ),
    );
  }
}
