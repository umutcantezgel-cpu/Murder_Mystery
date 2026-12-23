import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/fuehlbar.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

void main() {
  testWidgets('Der Wecker rüttelt dreimal am Telefon, am Rechner nie', (tester) async {
    final getippt = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'HapticFeedback.vibrate') getippt.add(c.arguments);
      return null;
    });
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    fuehle('wecker');
    await tester.pump(const Duration(seconds: 1));
    expect(getippt, List.filled(3, 'HapticFeedbackType.heavyImpact'));
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    fuehle('wecker');
    await tester.pump(const Duration(seconds: 1));
    expect(getippt, hasLength(3));
    debugDefaultTargetPlatformOverride = null;
  });

  test('Zu jeder Berührung gibt es den Klang', () {
    for (final name in fuehlbar.keys.where((n) => !n.startsWith('stich_'))) {
      expect(geraeuschNamen, contains(name));
    }
  });
}
