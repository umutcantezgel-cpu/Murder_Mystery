// ignore_for_file: invalid_use_of_protected_member
// Ein Klick auf die Person heißt dranbleiben: Der Detektiv geht ihr von selbst
// nach, mit Abstand, und hört damit auf, sobald man etwas anderes tut.
import 'dart:ui';

import 'package:flame/game.dart' show Vector2;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/beschattung/karte.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/schleichen.dart';
import 'package:mordakte_core/mordakte_core.dart' show dist;

import 'hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  (StrassenKarte, MordakteGame) spiel() {
    final a = auftraege().first, s = a.abschnitte.first;
    final k = StrassenKarte(
      stadtDaten(wetter: s.wetter ?? a.wetter, zeit: s.zeit ?? a.zeit),
      a,
      onEnde: (_) {},
    );
    addTearDown(k.dispose);
    return (k, MordakteGame(session: k)..onGameResize(Vector2(1280, 720)));
  }

  void lauf(StrassenKarte k, MordakteGame g, double sekunden, [void Function()? jeden]) {
    for (var t = 0.0; t < sekunden && k.gang.ende == null; t += 1 / 30) {
      g.update(1 / 30);
      jeden?.call();
    }
  }

  double abstand(StrassenKarte k, MordakteGame g) => dist(k.gang.ziel.x, k.gang.ziel.y, g.eigenePosition.dx, g.eigenePosition.dy);

  test('Ein Klick auf die Person, und man bleibt mit Abstand an ihr dran', () {
    final (k, g) = spiel();
    lauf(k, g, 3);
    expect(k.verfolgung, isNotNull);
    expect(g.tippen(g.worldToScreen(k.gang.ziel.x, k.gang.ziel.y, 0.8)), isTrue);
    expect(g.gefolgt.value, isTrue);
    final start = g.eigenePosition;
    var naechster = 99.0, weitester = 0.0, gerannt = 0;
    lauf(k, g, 40, () {
      final d = abstand(k, g);
      naechster = d < naechster ? d : naechster;
      weitester = d > weitester ? d : weitester;
      if (k.gang.rennt) gerannt++;
    });
    printOnFailure('$naechster bis $weitester, gerannt $gerannt');
    expect((g.eigenePosition - start).distance, greaterThan(6));
    expect(naechster, greaterThan(2.5));
    expect(weitester, lessThan(11));
    expect(k.gang.ende, isNot(SchleichEnde.verloren));
    // Wer hinterherschlendert, fällt nicht durch Rennen auf.
    expect(gerannt, lessThan(30));
  });

  test('Ein Haus senkt sich im Ganzen, auch wenn es halb aus dem Bild ragt', () {
    final (k, g) = spiel();
    lauf(k, g, 3);
    g.tippen(g.worldToScreen(k.gang.ziel.x, k.gang.ziel.y, 0.8));
    var unterwegs = 0;
    lauf(k, g, 40, () {
      final rec = PictureRecorder();
      g.render(Canvas(rec));
      rec.endRecording().dispose();
      for (final werte in g.haeuserGesenkt) {
        expect(werte, hasLength(1), reason: 'die Scheiben eines Hauses stehen verschieden hoch');
        if (werte.first > 0 && werte.first < 1) unterwegs++;
      }
    });
    expect(unterwegs, greaterThan(20), reason: 'unterwegs senkt sich ein Haus');
  });

  test('Ein Klick auf den Boden beendet das Hinterhergehen', () {
    final (k, g) = spiel();
    lauf(k, g, 3);
    g.tippen(g.worldToScreen(k.gang.ziel.x, k.gang.ziel.y, 0.8));
    lauf(k, g, 1);
    final hier = g.eigenePosition;
    expect(g.tippen(g.worldToScreen(hier.dx, hier.dy)), isTrue);
    lauf(k, g, 1.5);
    final dort = g.eigenePosition;
    lauf(k, g, 2);
    expect((g.eigenePosition - dort).distance, lessThan(0.05));
  });

  test('Nach verlorener Spur geht es gleich hinter der Person weiter, und sie wartet', () {
    final (k, g) = spiel();
    // Stehen bleiben, bis die Spur kalt ist. Die letzte Ecke lag da schon weit weg.
    lauf(k, g, 120);
    expect(k.gang.ende, SchleichEnde.verloren);
    k.nochmal();
    lauf(k, g, 2);
    final z = k.gang.ziel, da = Offset(z.x, z.y);
    expect(k.gang.guete(z, k.detektivX, k.detektivY), greaterThanOrEqualTo(2), reason: 'Man sieht sie gut');
    expect(abstand(k, g), greaterThan(2.4));
    lauf(k, g, 5);
    expect(Offset(z.x, z.y), da, reason: 'Sie wartet, bis man sich rührt');
    expect(g.tippen(g.worldToScreen(z.x, z.y, 0.8)), isTrue);
    lauf(k, g, 25);
    expect(k.gang.ende, isNot(SchleichEnde.verloren));
    expect((Offset(z.x, z.y) - da).distance, greaterThan(3));
  });

  test('Verliert man sie, zeigt ein Zeichen, wo sie steckt', () {
    final (k, g) = spiel();
    // Stehen bleiben, bis sie um die Ecke ist.
    lauf(k, g, 7.1);
    for (var i = 0; i < 1200 && k.gang.kalt < 0.1 && k.gang.ende == null; i++) {
      expect(k.wegzeichen, k.gang.imBlick || k.gang.kalt < 0.06 ? isEmpty : isNotEmpty);
      g.update(1 / 30);
    }
    expect(k.gang.ende, isNull);
    expect(k.wegzeichen.single.bild.name, 'folgen');
    g.render(Canvas(PictureRecorder()));
    expect(g.wegweiser.map((w) => w.id), contains(k.gang.ziel.id));
    expect(g.tippen(g.wegweiser.first.mitte), isTrue);
    expect(g.gefolgt.value, isTrue);
  });

  test('Geschieht etwas, meldet sich die Kamera, bis das Bild gemacht ist', () {
    final a = auftraege().first, s = a.abschnitte.first, zettel = <String>[];
    final k = StrassenKarte(stadtDaten(wetter: s.wetter ?? a.wetter, zeit: s.zeit ?? a.zeit), a, onEnde: (_) {}, onHinweis: zettel.add);
    addTearDown(k.dispose);
    final g = MordakteGame(session: k)..onGameResize(Vector2(1280, 720));
    lauf(k, g, 3);
    g.tippen(g.worldToScreen(k.gang.ziel.x, k.gang.ziel.y, 0.8));
    expect(k.lohntBild, isFalse);
    for (var i = 0; i < 1800 && !k.lohntBild && k.gang.ende == null; i++) {
      g.update(1 / 30);
    }
    expect(k.lohntBild, isTrue);
    expect(zettel, hasLength(1));
    expect(k.gang.ziel.moment, a.augenblicke.keys.first);
  });

  test('Beim ersten Mal wartet die Straße, bis man sich rührt', () {
    final (k, g) = spiel();
    lauf(k, g, 1);
    k.warteAufSpieler();
    final zeit = k.gang.zeit, bei = (k.gang.ziel.x, k.gang.ziel.y);
    lauf(k, g, 20);
    expect(k.gang.zeit, zeit);
    expect((k.gang.ziel.x, k.gang.ziel.y), bei);
    expect(k.wegzeichen.single.id, k.gang.ziel.id);
    g.tippen(g.worldToScreen(k.gang.ziel.x, k.gang.ziel.y, 0.8));
    lauf(k, g, 2);
    expect(k.gang.zeit, greaterThan(zeit + 1));
    // Auch wer mit Klick auf den Boden oder den Tasten losläuft, bringt sie in Gang.
    k.warteAufSpieler();
    expect(g.tippen(g.worldToScreen(g.eigenePosition.dx + 1.5, g.eigenePosition.dy)), isTrue);
    lauf(k, g, 2);
    expect(k.gang.angehalten, isFalse);
  });
}
