import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the bundled fonts' licences to Flutter's licence page.
void registerFontLicenses() {
  const files = {
    'Hind Siliguri': 'assets/fonts/HindSiliguri-OFL.txt',
    'Amiri': 'assets/fonts/Amiri-OFL.txt',
  };
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: font, value: path) in files.entries) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString(path));
    }
  });
}
