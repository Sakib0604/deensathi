import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_segmented_tabs.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/push_controller.dart';
import 'package:deensathi/features/admin/presentation/push_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Writes a new message. What is typed stays until it was queued.
class PushForm extends ConsumerStatefulWidget {
  const PushForm({super.key});

  @override
  ConsumerState<PushForm> createState() => _PushFormState();
}

class _PushFormState extends ConsumerState<PushForm> {
  /// Null: everyone, each in their own language.
  PushLanguage? _only;
  PushScreen? _screen;
  Map<PushLanguage, PushText> _texts = _empty;

  static final Map<PushLanguage, PushText> _empty = {
    for (final l in PushLanguage.values) l: const PushText(),
  };
  static const List<PushLanguage?> _audiences = [null, ...PushLanguage.values];

  List<PushLanguage> get _languages => switch (_only) {
    final only? => [only],
    null => PushLanguage.values,
  };

  PushMessageDraft get _message => PushMessageDraft(
    texts: {for (final l in _languages) l: _texts[l]!},
    screen: _screen,
  );

  void _write(PushLanguage l, PushText text) =>
      setState(() => _texts = {..._texts, l: text});

  Future<void> _queue() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = _message;
    final confirmed = await confirmAction(
      context,
      title: PushPageText.queueTitle,
      body: '${PushPageText.summary(message)}\n\n${PushPageText.queueWarning}',
      action: PushPageText.queue,
    );
    if (!confirmed || !mounted) return;
    final result = await ref
        .read(pushControllerProvider.notifier)
        .queue(message);
    if (result == null || !messenger.mounted) return;
    messenger.showMessage(AdminText.outcome(result, AdminText.done));
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = ref.watch(pushControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        const AppText.section(PushPageText.audience),
        AppSegmentedTabs(
          labels: [
            for (final l in _audiences)
              l == null ? PushPageText.everyone : PushPageText.only(l),
          ],
          selected: _audiences.indexOf(_only),
          onSelect: (i) => setState(() => _only = _audiences[i]),
        ),
        for (final l in _languages)
          _LanguageFields(
            key: ValueKey(l),
            language: l,
            text: _texts[l]!,
            onChanged: (text) => _write(l, text),
          ),
        const AppText.section(PushPageText.opens),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final s in <PushScreen?>[null, ...PushScreen.values])
                ChoiceRow(
                  isSelected: _screen == s,
                  onTap: () => setState(() => _screen = s),
                  child: AppText(PushPageText.screen(s)),
                ),
            ],
          ),
        ),
        AppButton(
          label: PushPageText.queue,
          isLoading: isBusy,
          onPressed: _message.isReady ? _queue : null,
        ),
      ],
    );
  }
}

class _LanguageFields extends StatefulWidget {
  const _LanguageFields({
    super.key,
    required this.language,
    required this.text,
    required this.onChanged,
  });

  final PushLanguage language;
  final PushText text;
  final ValueChanged<PushText> onChanged;

  @override
  State<_LanguageFields> createState() => _LanguageFieldsState();
}

class _LanguageFieldsState extends State<_LanguageFields> {
  // Filled again when somebody switches the audience and back.
  late final _title = TextEditingController(text: widget.text.title);
  late final _body = TextEditingController(text: widget.text.body);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppTextField(
          label: PushPageText.title(widget.language),
          controller: _title,
          errorText: widget.text.isTitleTooLong
              ? PushPageText.tooLong(PushText.maxTitle)
              : null,
          onChanged: (t) => widget.onChanged(widget.text.copyWith(title: t)),
        ),
        AppTextField(
          label: PushPageText.body(widget.language),
          controller: _body,
          maxLines: 4,
          errorText: widget.text.isBodyTooLong
              ? PushPageText.tooLong(PushText.maxBody)
              : null,
          onChanged: (t) => widget.onChanged(widget.text.copyWith(body: t)),
        ),
      ],
    ),
  );
}
