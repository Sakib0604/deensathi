import 'package:flutter/services.dart';

/// The clipboard without surprises: a browser may refuse access, which
/// Flutter reports by throwing.
abstract final class AppClipboard {
  /// False when the text couldn't be copied.
  static Future<bool> copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return true;
    } on PlatformException {
      return false;
    }
  }

  /// The copied text, or null when there is none or it can't be read.
  static Future<String?> paste() async {
    try {
      final text = (await Clipboard.getData(
        Clipboard.kTextPlain,
      ))?.text?.trim();
      return text == null || text.isEmpty ? null : text;
    } on PlatformException {
      return null;
    }
  }
}
