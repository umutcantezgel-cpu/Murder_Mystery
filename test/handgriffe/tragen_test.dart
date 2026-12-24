import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/tragen.dart';
import 'package:mordakte/handgriffe/tragen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Trägt die Torte, höchstens [bis] Sekunden lang. [hand] sagt, wie schief das Brett sein soll.
void _trage(TragenSpiel s, double Function(TragenSpiel) hand, {double bis = 120}) {
  for (var t = 0.0; t < bis && !s.fertig; t += 1 / 60) {
    s
      ..kippe(hand(s))
      ..schritt(1 / 60);
  }
}

/// Eine ruhige Hand: dagegen, und zwar früh.
double _ruhig(TragenSpiel s) => (-s.x * 1.5 - s.tempo * 0.5).clamp(-1, 1);

void main() {
  setUpAll(echteSchriften);

  test('Wer früh dagegenhält, bringt sie heil hinüber', () {
    final s = TragenSpiel(trageSzene);
    _trage(s, _ruhig);
    expect(s.fertig, isTrue);
    expect(s.gerutscht, 0);
    expect(s.anteil, 1);
    expect(s.ergebnis.guete, 3);
  });

  test('Wer nichts tut, rutscht, und das Stück beginnt von vorn', () {
    final s = TragenSpiel(trageSzene);
    _trage(s, (_) => 0, bis: 12);
    expect(s.gerutscht, greaterThan(0));
    expect(s.jetzt!.art, isNot(Wegstueck.beine));
    expect(s.geschafft, isFalse);
  });

  test('Mit jedem Rutschen geht es etwas langsamer, damit niemand hängen bleibt', () {
    // Eine träge Hand, die nur halb so weit dagegenhält.
    final s = TragenSpiel(trageSzene);
    _trage(s, (s) => _ruhig(s) * 0.6);
    expect(s.fertig, isTrue);
  });

  test('Der Tipp hält kurz mit', () {
    final ohne = TragenSpiel(trageSzene), mit = TragenSpiel(trageSzene)..tipp();
    _trage(ohne, (_) => 0, bis: 3);
    _trage(mit, (_) => 0, bis: 3);
    expect(mit.unruhig, lessThan(ohne.unruhig));
    expect(mit.ergebnis.guete, lessThan(3));
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: mit dem Finger durch die ganze Burg', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, trageSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final s = (t.state(find.byType(TorteTragen)) as dynamic).spiel as TragenSpiel, o = t.getCenter(find.byKey(const Key('tragen-flaeche')));
      await warte(t, 3);
      expect(s.weg, 0, reason: 'es geht erst los, wenn man zufasst');
      final g = await t.startGesture(o);
      await g.moveBy(const Offset(40, 0));
      await t.pump(const Duration(milliseconds: 50));
      expect(s.ziel, greaterThan(0.2));
      for (var i = 0; i < 1500 && !s.fertig; i++) {
        s.kippe(_ruhig(s));
        await t.pump(const Duration(milliseconds: 40));
      }
      await g.up();
      await warte(t, 3);
      await t.tap(find.byKey(const Key('tragen-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: die Pfeiltasten kippen das Brett, losgelassen wird es wieder gerade', (t) async {
    await zeigeHandgriff(t, trageSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(TorteTragen)) as dynamic).spiel as TragenSpiel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 3);
    expect(s.ziel, greaterThan(0.3));
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 10);
    expect(s.ziel.abs(), lessThan(0.05));
    await t.pumpWidget(const SizedBox());
  });
}
