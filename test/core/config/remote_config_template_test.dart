import 'dart:convert';
import 'dart:io';

import 'package:deensathi/core/config/app_flags.dart';
import 'package:flutter_test/flutter_test.dart';

/// The console template and the app's built-in defaults must never drift.
void main() {
  test('template has exactly the app\'s parameters and defaults', () {
    final template =
        jsonDecode(
              File('firebase/remoteconfig.template.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final parameters = (template['parameters'] as Map<String, dynamic>).map(
      (key, value) => MapEntry(
        key,
        ((value as Map<String, dynamic>)['defaultValue']
                as Map<String, dynamic>)['value']
            as String,
      ),
    );
    expect(parameters, AppFlags.defaultValues);
  });
}
