import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/nachtradio.dart';

void main() {
  testWidgets('Ohne Ton läuft der Text weiter, hält an, springt und kommt zum Schluss', (tester) async {
    final s = Nachtradio.aus(1, [0.6, 2, 4], 6);
    expect(s.hoerbar, isFalse);
    expect(s.zeile, -1);
    s.abspielen();
    await tester.pump(const Duration(milliseconds: 900));
    expect(s.zeile, 0);
    s.anhalten();
    await tester.pump(const Duration(seconds: 5));
    expect(s.zeile, 0);
    s.abZeile(2);
    expect((s.zeile, s.laeuft), (2, true));
    await tester.pump(const Duration(seconds: 3));
    expect((s.zuEnde, s.laeuft), (true, false));
    s.abspielen();
    expect((s.zeile, s.zuEnde), (-1, false));
    s.dispose();
  });
}
