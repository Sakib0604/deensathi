import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Short messages at the bottom of the screen; a new one replaces the last.
extension AppMessenger on ScaffoldMessengerState {
  void showMessage(String text) => this
    ..hideCurrentSnackBar()
    ..showSnackBar(
      // The bar is dark, so the text needs its own light colour.
      SnackBar(content: AppText(text, color: AppColors.onPrimary)),
    );
}
