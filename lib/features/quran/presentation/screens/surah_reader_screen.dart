import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/presentation/controllers/quran_controllers.dart';
import 'package:deensathi/features/quran/presentation/widgets/ayah_card.dart';
import 'package:deensathi/features/quran/presentation/widgets/reader_sheets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads one surah, opening at [initialAyah].
class SurahReaderScreen extends ConsumerWidget {
  const SurahReaderScreen({
    super.key,
    required this.surahId,
    this.initialAyah = 1,
  });

  final int surahId;
  final int initialAyah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(surahTextProvider(surahId));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(info: text.value?.info),
            Expanded(
              child: AsyncValueView(
                value: text,
                onRetry: () => ref.invalidate(surahTextProvider(surahId)),
                data: (surah) => _AyahList(
                  surah: surah,
                  initialAyah: initialAyah.clamp(1, surah.ayahs.length),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.info});

  final SurahInfo? info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final s = info;
    final showTranslation = ref.watch(
      quranPrefsProvider.select((p) => p.showTranslation),
    );
    String n(int v) => '$v'.withDigits(bangla: bangla);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outline)),
      ),
      child: Row(
        children: [
          AppIconButton.back(
            semanticLabel: l10n.back,
            onPressed: context.goBack,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: s == null
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.section(s.name(bangla: bangla), maxLines: 1),
                      AppText.caption(
                        l10n.quranReaderSubtitle(
                          n(s.id),
                          s.isMeccan ? l10n.quranMeccan : l10n.quranMedinan,
                          n(s.ayahCount),
                        ),
                        color: AppColors.inkMuted,
                        maxLines: 1,
                      ),
                    ],
                  ),
          ),
          FilterChip(
            label: AppText.label(
              l10n.quranTranslation,
              color: showTranslation ? AppColors.onPrimary : AppColors.ink,
            ),
            selected: showTranslation,
            showCheckmark: false,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.outline),
            onSelected: (_) =>
                ref.read(quranPrefsProvider.notifier).toggleTranslation(),
          ),
          AppIconButton(
            icon: Icons.text_fields_rounded,
            semanticLabel: l10n.quranTextSettings,
            onPressed: () => showReaderSettings(context),
          ),
        ],
      ),
    );
  }
}

/// Builds only the ayahs on screen, outward from [initialAyah] in both
/// directions, and records the top ayah as "last read" when scrolling stops.
class _AyahList extends ConsumerStatefulWidget {
  const _AyahList({required this.surah, required this.initialAyah});

  final SurahText surah;
  final int initialAyah;

  @override
  ConsumerState<_AyahList> createState() => _AyahListState();
}

class _AyahListState extends ConsumerState<_AyahList> {
  final Key _center = UniqueKey();
  final Map<int, BuildContext> _onScreen = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _saveLastRead(widget.initialAyah),
    );
  }

  void _saveLastRead(int ayah) {
    if (!mounted) return;
    ref
        .read(quranPrefsProvider.notifier)
        .setLastRead(AyahRef(widget.surah.info.id, ayah));
  }

  /// The first ayah whose card still shows below the top of the list.
  int? _topAyah(BuildContext listContext) {
    final viewport = listContext.findRenderObject() as RenderBox?;
    if (viewport == null || !viewport.hasSize) return null;
    final top = viewport.localToGlobal(Offset.zero).dy;
    int? best;
    double? bestY;
    for (final entry in _onScreen.entries) {
      final box = entry.value.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y + box.size.height <= top + AppSpacing.md) continue;
      if (bestY == null || y < bestY) {
        best = entry.key;
        bestY = y;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(quranPrefsProvider);
    final translation = ref.watch(activeTranslationProvider).value;
    final surah = widget.surah;
    final first = widget.initialAyah - 1;
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);

    Widget item(int i) {
      final ayah = surah.ayahs[i];
      final ref0 = AyahRef(surah.info.id, ayah.number);
      return _Tracked(
        ayah: ayah.number,
        registry: _onScreen,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: AyahCard(
            ayah: ayah,
            bismillah: ayah.number == 1 ? surah.bismillah : null,
            textScale: prefs.textScale,
            showTranslation: prefs.showTranslation,
            isLastRead: prefs.lastRead == ref0,
            isBookmarked: prefs.isBookmarked(ref0),
            onBookmark: () =>
                ref.read(quranPrefsProvider.notifier).toggleBookmark(ref0),
            onFootnotes: () {
              if (translation == null) return;
              showFootnotes(
                context,
                surah: surah.info.id,
                ayah: ayah.number,
                translation: translation,
              );
            },
          ),
        ),
      );
    }

    return Builder(
      builder: (listContext) => NotificationListener<ScrollEndNotification>(
        onNotification: (_) {
          final top = _topAyah(listContext);
          if (top != null) _saveLastRead(top);
          return false;
        },
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.columnMaxWidth,
            ),
            child: CustomScrollView(
              center: _center,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(padding, padding, padding, 0),
                  sliver: SliverList.builder(
                    itemCount: first,
                    itemBuilder: (_, i) => item(first - 1 - i),
                  ),
                ),
                SliverPadding(
                  key: _center,
                  padding: EdgeInsets.fromLTRB(
                    padding,
                    first == 0 ? padding : 0,
                    padding,
                    padding,
                  ),
                  sliver: SliverList.builder(
                    itemCount: surah.ayahs.length - first,
                    itemBuilder: (_, i) => item(first + i),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Registers its context while built, so the list can find the top ayah.
class _Tracked extends StatefulWidget {
  const _Tracked({
    required this.ayah,
    required this.registry,
    required this.child,
  });

  final int ayah;
  final Map<int, BuildContext> registry;
  final Widget child;

  @override
  State<_Tracked> createState() => _TrackedState();
}

class _TrackedState extends State<_Tracked> {
  @override
  void initState() {
    super.initState();
    widget.registry[widget.ayah] = context;
  }

  @override
  void dispose() {
    if (identical(widget.registry[widget.ayah], context)) {
      widget.registry.remove(widget.ayah);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
