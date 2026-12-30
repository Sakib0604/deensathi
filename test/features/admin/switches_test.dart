import 'dart:convert';
import 'dart:io';

import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const khatm = FeatureSwitch.groupKhatm;
  const duas = FeatureSwitch.duas;

  test('firebase/switches.json, which the job reads, has the same list', () {
    final file =
        jsonDecode(File('firebase/switches.json').readAsStringSync())
            as Map<String, dynamic>;
    expect(file, {
      for (final f in FeatureSwitch.values)
        f.key: [for (final p in f.platforms) p.name],
    });
    expect(AppFlags.defaultValues.keys, containsAll(file.keys));
  });

  test('starts from the built-in values; odd stored ones are ignored', () {
    final builtIn = SwitchValues.builtIn();
    expect(builtIn.of(khatm, SwitchPlatform.android), 0);
    expect(builtIn.of(duas, SwitchPlatform.web), 100);

    final read = SwitchValues.fromJson({
      khatm.key: {'android': 20, 'web': 500},
      duas.key: 'off',
      'unknown': {'android': 1},
    });
    expect(read.of(khatm, SwitchPlatform.android), 20);
    expect(builtIn.changesTo(read), hasLength(1));
    expect(SwitchValues.fromJson(read.toJson()).changesTo(read), isEmpty);
  });

  test('a change says where, from and to; back again is no change', () {
    final builtIn = SwitchValues.builtIn();
    final off = builtIn.set(duas, SwitchPlatform.web, 0);
    final change = builtIn.changesTo(off).single;
    expect((change.feature, change.platform), (duas, SwitchPlatform.web));
    expect((change.from, change.to), (100, 0));
    expect(builtIn.changesTo(off.set(duas, SwitchPlatform.web, 100)), isEmpty);
  });

  test('a waiting request is shown; the app can be behind', () {
    final wanted = SwitchValues.builtIn().set(duas, SwitchPlatform.web, 0);
    SwitchBoard board(RequestState state) => SwitchBoard(
      request: SwitchRequest(values: wanted, state: state, at: DateTime(2027)),
      isOnlineOff: true,
    );
    expect(board(RequestState.queued).shown.of(duas, SwitchPlatform.web), 0);
    expect(board(RequestState.refused).shown.of(duas, SwitchPlatform.web), 100);
    expect(board(RequestState.queued).isAppBehind, isTrue);
    expect(const SwitchBoard().isAppBehind, isFalse);
  });
}
