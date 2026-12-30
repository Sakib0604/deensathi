import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_segmented_tabs.dart';
import 'package:flutter/material.dart';

/// Three segments: days 1–10 (mercy), 11–20 (forgiveness), 21–30 (salvation).
class AshraTabs extends StatelessWidget {
  const AshraTabs({super.key, required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String n(int v) => '$v'.withDigits(bangla: context.isBangla);
    return AppSegmentedTabs(
      labels: [
        for (var i = 0; i < 3; i++)
          l10n.ashraRange(n(i * 10 + 1), n(i * 10 + 10)),
      ],
      subtitles: [l10n.ashraMercy, l10n.ashraForgiveness, l10n.ashraSalvation],
      selected: selected,
      onSelect: onSelect,
    );
  }
}
