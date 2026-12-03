import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the Android resources that Dart code names as strings: a typo or
/// a missing file would only show up on a phone, as a silent or iconless
/// notification.
void main() {
  const res = 'android/app/src/main/res';

  test('notification sounds are valid WAV files', () {
    for (final name in ['stop_chime', 'journey_warning']) {
      final bytes = File('$res/raw/$name.wav').readAsBytesSync();
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF', reason: name);
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE', reason: name);
    }
  });

  test('icons exist and the shrinker keeps the ones named from Dart', () {
    expect(File('$res/drawable/ic_stat_notify.xml').existsSync(), isTrue);
    expect(File('$res/mipmap-anydpi-v26/ic_launcher.xml').existsSync(), isTrue);
    final keep = File('$res/raw/keep.xml').readAsStringSync();
    for (final r in [
      '@drawable/ic_stat_notify',
      '@raw/stop_chime',
      '@raw/journey_warning',
    ]) {
      expect(keep, contains(r));
    }
    final notifier = File(
      'lib/features/proximity_alerts/data/local_stop_notifier.dart',
    ).readAsStringSync();
    expect(notifier, contains("'stop_chime'"));
    expect(notifier, contains("'journey_warning'"));
    expect(notifier, contains("'ic_stat_notify'"));
  });
}
