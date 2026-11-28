import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Renders loading, error and data states of a Riverpod `AsyncValue` the same
/// way on every screen, so screens only describe the data state.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AppErrorView(
        failure: error is AppFailure ? error : null,
        onRetry: onRetry,
      ),
    );
  }
}

/// A plain-language error message with an optional retry button.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, this.failure, this.onRetry});

  final AppFailure? failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (failure?.type) {
      FailureType.noInternet => l10n.errorNoInternet,
      FailureType.timeout => l10n.errorTimeout,
      FailureType.serverBusy => l10n.errorServerBusy,
      _ => l10n.errorGeneric,
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(message, align: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton.secondary(
                label: l10n.retry,
                onPressed: onRetry,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
