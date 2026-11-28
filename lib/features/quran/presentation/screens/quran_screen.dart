import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Placeholder until this tab's week in the plan.
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText.title(context.l10n.tabQuran),
              AppText.caption(context.l10n.comingSoon),
            ],
          ),
        ),
      ),
    );
  }
}
