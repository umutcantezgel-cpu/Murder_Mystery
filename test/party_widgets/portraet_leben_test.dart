import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  const look = LookDef(coat: '#30406a', hat: 'none', hair: '#5a3a20');

  test('Stimmungen mischen sich stufenlos', () {
    final a = Miene.fuer(PortraitStimmung.ruhig), b = Miene.fuer(PortraitStimmung.erschrocken);
    expect(Miene.mische(a, b, 0), a);
    expect(Miene.mische(a, b, 1), b);
    expect(Miene.mische(a, b, 0.5).offen, closeTo(b.offen / 2, 1e-9));
  });

  test('Neu gezeichnet wird nur, wenn sich etwas ändert', () {
    final p = PortraitPainter(look: look);
    expect(PortraitPainter(look: look).shouldRepaint(p), isFalse);
    expect(PortraitPainter(look: look, lid: 1).shouldRepaint(p), isTrue);
    expect(PortraitPainter(look: look, mund: 0.3).shouldRepaint(p), isTrue);
    expect(PortraitPainter(look: look, stimmung: PortraitStimmung.traurig).shouldRepaint(p), isTrue);
    expect(PortraitPainter(look: look, kante: Colors.amber).shouldRepaint(p), isTrue);
  });

  testWidgets('Die lebendige Büste spricht, wechselt die Stimmung und wird auf Wunsch still', (t) async {
    Widget seite(PortraitStimmung s, {bool ruhig = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: ruhig),
      child: Center(
        child: LebendesPortrait(look: look, stimmung: s, spricht: true, kante: Colors.amber),
      ),
    );
    await t.pumpWidget(seite(PortraitStimmung.ruhig));
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpWidget(seite(PortraitStimmung.aergerlich));
    await t.pump(const Duration(milliseconds: 200));
    expect(t.hasRunningAnimations, isTrue);
    await t.pumpWidget(seite(PortraitStimmung.aergerlich, ruhig: true));
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
    await t.pumpWidget(const SizedBox());
  });
}
