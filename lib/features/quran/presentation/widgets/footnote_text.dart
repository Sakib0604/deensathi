import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Footnote text exactly as published. The only markup QuranEnc uses is
/// `<b>…</b>`, rendered as bold; nothing else is changed.
class FootnoteText extends StatelessWidget {
  const FootnoteText(this.source, {super.key});

  final String source;

  static final RegExp _bold = RegExp(r'<b>(.*?)</b>', dotAll: true);

  /// Split into (text, isBold) runs. Exposed for tests.
  static List<(String, bool)> runs(String source) {
    final runs = <(String, bool)>[];
    var at = 0;
    for (final m in _bold.allMatches(source)) {
      if (m.start > at) runs.add((source.substring(at, m.start), false));
      runs.add((m.group(1)!, true));
      at = m.end;
    }
    if (at < source.length) runs.add((source.substring(at), false));
    return runs;
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppTextStyles.body,
        children: [
          for (final (text, bold) in runs(source))
            TextSpan(
              text: text,
              style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
            ),
        ],
      ),
    );
  }
}
