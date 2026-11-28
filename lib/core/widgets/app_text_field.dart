import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The app's only text input. The label sits above the field, as in the
/// designs, and is merged into the field for screen readers.
/// Works inside a `Form` (pass [validator]) or on its own (pass [onChanged]).
///
/// ```dart
/// AppTextField(label: 'দেখানো নাম', hint: 'যেমন: রাফি', controller: nameCtrl)
/// AppTextField(label: 'আমন্ত্রণ কোড', monospace: true, textCapitalization: TextCapitalization.characters)
/// AppTextField.search(hint: 'সূরার নাম বা নম্বর', onChanged: controller.search)
/// ```
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.helper,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.validator,
    this.inputFormatters,
    this.autofillHints,
    this.monospace = false,
  });

  /// Search box: no visible label, search icon, search keyboard action.
  const AppTextField.search({
    super.key,
    required String this.hint,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    String semanticLabel = '',
  }) : label = semanticLabel,
       helper = null,
       errorText = null,
       keyboardType = TextInputType.text,
       textInputAction = TextInputAction.search,
       textCapitalization = TextCapitalization.none,
       obscureText = false,
       enabled = true,
       readOnly = false,
       autofocus = false,
       maxLines = 1,
       maxLength = null,
       prefixIcon = Icons.search_rounded,
       suffix = null,
       onTap = null,
       validator = null,
       inputFormatters = null,
       autofillHints = null,
       monospace = false;

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? helper;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int maxLines;
  final int? maxLength;
  final IconData? prefixIcon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool monospace;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscureText;

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: AppRadius.inputAll,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showLabel =
        widget.label.isNotEmpty && widget.prefixIcon != Icons.search_rounded;

    final field = TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      obscureText: _hidden,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      maxLength: widget.maxLength,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      onTap: widget.onTap,
      validator: widget.validator,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      style: AppTextStyles.body.copyWith(
        fontSize: 16,
        fontFamily: widget.monospace ? 'monospace' : null,
        letterSpacing: widget.monospace ? 2 : null,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
        helperText: widget.helper,
        helperStyle: AppTextStyles.caption,
        errorText: widget.errorText,
        errorStyle: AppTextStyles.caption.copyWith(color: AppColors.danger),
        filled: true,
        fillColor: widget.enabled ? AppColors.surface : AppColors.divider,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        prefixIcon: widget.prefixIcon == null
            ? null
            : Icon(widget.prefixIcon, color: AppColors.inkMuted, size: 20),
        suffixIcon: widget.obscureText
            ? IconButton(
                tooltip: _hidden ? 'Show' : 'Hide',
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : widget.suffix,
        border: _border(AppColors.outline),
        enabledBorder: _border(AppColors.outline),
        focusedBorder: _border(AppColors.primary, 1.5),
        errorBorder: _border(AppColors.danger),
        focusedErrorBorder: _border(AppColors.danger, 1.5),
        disabledBorder: _border(AppColors.divider),
      ),
    );

    if (!showLabel) {
      return Semantics(
        label: widget.label.isEmpty ? widget.hint : widget.label,
        child: field,
      );
    }

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText.label(widget.label),
          const SizedBox(height: AppSpacing.xs - 2),
          field,
        ],
      ),
    );
  }
}
