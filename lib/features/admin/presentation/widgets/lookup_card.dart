import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/lookup_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the person or group behind an invite link or an id.
class LookupCard extends ConsumerStatefulWidget {
  const LookupCard({super.key, required this.onFound});

  final void Function(Subject) onFound;

  @override
  ConsumerState<LookupCard> createState() => _LookupCardState();
}

class _LookupCardState extends ConsumerState<LookupCard> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final found = await ref
        .read(lookupControllerProvider.notifier)
        .find(_text.text);
    if (found != null && mounted) widget.onFound(found);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(lookupControllerProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          AppTextField(
            label: AdminText.lookupLabel,
            helper: AdminText.lookupHelp,
            errorText: AdminText.lookupProblem(state),
            controller: _text,
            textInputAction: TextInputAction.search,
            onChanged: (_) =>
                ref.read(lookupControllerProvider.notifier).clear(),
            onSubmitted: (_) => _find(),
          ),
          AppButton(
            label: AdminText.find,
            size: AppButtonSize.small,
            expand: false,
            onPressed: state == LookupState.searching ? null : _find,
          ),
        ],
      ),
    );
  }
}
