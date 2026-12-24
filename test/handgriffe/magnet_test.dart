import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/magnet_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Führt den Magneten mit gleichmäßigem Tempo (Hundertstel je Sekunde) nach [ziel].
List<MagnetEreignis> _fuehre(MagnetSpiel s, Offset ziel, double tempo) {
  final was = <MagnetEreignis>[];
  for (var i = 0; i < 4000; i++) {
    final weg = ziel - s.ziel, d = tempo / 60;
    s.ziel = weg.distance <= d ? ziel : s.ziel + weg / weg.distance * d;
    final e = s.schritt(1 / 60);
    if (e != null) was.add(e);
    if (e == MagnetEreignis.oben || (weg.distance < 0.01 && (s.magnet - ziel).distance < 0.3)) break;
  }
  return was;
}

void main() {
  setUpAll(echteSchriften);

  test('Langsam gezogen bleibt es hängen, schnell gezogen fällt es ab', () {
    final s = MagnetSpiel(magnetSzene), glas = s.funde.first;
    expect(_fuehre(s, glas.ort, 40), [MagnetEreignis.haftet]);
    expect(_fuehre(s, Offset(glas.ort.dx, 2), 110), contains(MagnetEreignis.faellt));
    expect(s.geangelt, isEmpty);
    _fuehre(s, s.orte.first, 40);
    for (var i = 0; i < 300; i++) {
      s.ziel = s.orte.first;
      s.schritt(1 / 60);
    }
    expect(s.haengt, 0);
    expect(_fuehre(s, Offset(s.magnet.dx, 2), MagnetSpiel.hoechstens(glas.schwer) * 0.7), [MagnetEreignis.oben]);
    expect(s.stand, [0]);
    expect(s.fertig, isFalse);
  });

  test('Schweres braucht mehr Geduld, der Stand kommt zurück', () {
    expect(MagnetSpiel.hoechstens(3), lessThan(MagnetSpiel.hoechstens(1) * 0.5));
    final s = MagnetSpiel(magnetSzene)..uebernimm([0, 3, 99]);
    expect(s.stand, [0, 3]);
    expect(s.fertig, isTrue);
    s.uebernimm(['x']);
    expect(s.stand, [0, 3]);
  });

  testWidgets('Mit Tipps geht es bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, magnetSzene, onFertig: fertig.add, onStand: staende.add);
    for (var i = 0; i < 30 && fertig.isEmpty; i++) {
      final tipp = find.byKey(const Key('handgriff-tipp'));
      if (tipp.evaluate().isEmpty) break;
      await t.tap(tipp);
      await warte(t, 14);
    }
    await warte(t, 40);
    expect(fertig, hasLength(1));
    expect(staende.last, [0, 3]);
  });

  testWidgets('Nur mit Tasten', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, {...magnetSzene, 'funde': [{...((magnetSzene['funde']! as List).first as Map), 'x': 50, 'tief': 95}]}, onFertig: fertig.add, ruhig: true, groesse: const Size(1200, 700));
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await warte(t, 60);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await warte(t, 3);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
    await warte(t, 140);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    await warte(t, 30);
    expect(fertig, hasLength(1));
    expect(fertig.single.guete, 3);
  });
}
