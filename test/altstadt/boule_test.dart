import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/boule.dart';
import 'package:mordakte/altstadt/boulespiel.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/boule/platz_bild.dart' show Kugelart;
import 'package:mordakte/boule/regeln.dart';

import '../party_widgets/hilfe.dart';
import 'seiten.dart';

void main() {
  setUpAll(echteSchriften);

  void groesse(WidgetTester t, Size s) {
    t.view.physicalSize = s;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  BoulespielState spiel(WidgetTester t) => t.state<BoulespielState>(find.byType(Boulespiel));

  /// Wartet, bis der Ring klein ist.
  Future<void> ruhig(WidgetTester t) async {
    for (var s = 0.0; s < BoulespielState.umlauf / 2; s += 0.05) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> bis(Altstadtprobe p, bool Function() fertig) async {
    for (var i = 0; i < 600 && !fertig(); i++) {
      await p.warte(1);
    }
    expect(fertig(), isTrue);
    await p.warte(2);
  }

  test('Der Stand vom Boule bleibt erhalten, alte Stände laden weiter', () {
    final s = Stadtstand()..boule.mit('rosa')[1] = 2;
    s.boule
      ..kann = true
      ..partie = (gegner: 'emil', ich: 3, er: 5, anwurf: Seite.gegner, runde: 4);
    final neu = Stadtstand.ausJson((jsonDecode(jsonEncode(s.toJson())) as Map).cast()).boule;
    expect(neu.bilanz['rosa'], [0, 2]);
    expect((neu.kann, neu.partie), (true, s.boule.partie));
    expect(Stadtstand.ausJson((jsonDecode(jsonEncode(Stadtstand().toJson()..remove('boule'))) as Map).cast()).boule.kann, isFalse);
  });

  testWidgets('Eine ganze Partie gegen Mila, nur mit der Taste E', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t, tastatur: true);
    await p.hinaus();
    p.seite.spieleBoule('mila');
    await bis(p, () => t.any(find.byType(Boulespiel)) && spiel(t).phase == Boulephase.zielen);
    final s = spiel(t);
    var wuerfe = 0;
    while (s.phase != Boulephase.aus && wuerfe < 200) {
      if (s.phase == Boulephase.zielen) {
        wuerfe++;
        await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
        await ruhig(t);
        expect(s.phase, Boulephase.holtAus);
        await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
        expect(s.phase, Boulephase.fliegt);
      } else if (s.phase == Boulephase.gezaehlt) {
        await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      }
      await p.warte(1);
    }
    final b = p.seite.leben!.stand.boule;
    expect(b.mit('mila'), [1, 0], reason: 'Wer immer ruhig loslässt, schlägt Mila');
    expect(b.partie, isNull);
    expect([for (final k in s.heft!.saetze) if (s.heft!.frei(k, b)) k.id], ['messing', 'murmel'], reason: 'Milas Murmeln gibt es für den Sieg');
    // Nach dem Schluss kommt eine Geschichte, dann noch eine Partie.
    expect(find.byKey(const ValueKey('boule-weiter')), findsOneWidget);
    for (var i = 0; i < 12 && s.phase == Boulephase.aus; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await p.warte(1);
    }
    expect(s.partie!.punkte.values, everyElement(0));
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await p.warte();
    expect(find.byType(Boulespiel), findsNothing);
    // Nach dem letzten Satz kommt die Musik erst nach einer Weile zurück.
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('Beginnt der andere, hört man trotzdem erst seine Begrüßung; spannend wird die Musik erst, wenn es knapp ist', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t, tastatur: true);
    await p.hinaus();
    p.seite.leben!.stand.boule.mit('rosa')[1] = 1;
    p.seite.spieleBoule('rosa');
    await bis(p, () => t.any(find.byType(Boulespiel)) && spiel(t).phase == Boulephase.denkt);
    final s = spiel(t), punkte = s.partie!.punkte;
    expect(t.widget<Text>(find.byKey(const ValueKey('boule-satz'))).data, s.gegner.satz('start', 1));
    for (final (ich, er, wie) in const [(0, 0, 0.0), (3, 3, 0.0), (6, 6, 1.0), (6, 2, 0.0), (5, 4, 0.5)]) {
      punkte[Seite.ich] = ich;
      punkte[Seite.gegner] = er;
      expect(s.knapp, closeTo(wie, 0.001), reason: '$ich zu $er');
    }
    await p.warte(60);
  });

  testWidgets('Mit der Maus: an der Kiste jemanden wählen, zielen, halten, loslassen; nach einer Runde später weiter', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t);
    await p.hinaus();
    p.seite.spieleBoule();
    await p.warteAuf(find.byKey(const ValueKey('boule-mit-mila')));
    await p.tippe('boule-mit-mila');
    final s = spiel(t);
    await bis(p, () => s.phase == Boulephase.zielen);
    final maus = await t.createGesture(kind: PointerDeviceKind.mouse);
    await maus.addPointer(location: Offset.zero);
    addTearDown(maus.removePointer);
    while (s.phase != Boulephase.gezaehlt) {
      if (s.phase == Boulephase.zielen) {
        final sau = s.partie!.welt.sau, ort = s.bild.blick.fuer(const Size(1280, 720)).p(sau?.x ?? 0.4, (sau?.y ?? 7) - 0.1);
        await maus.moveTo(ort);
        expect(s.zielX, closeTo(sau?.x ?? 0.4, 0.01));
        expect(s.zielY, closeTo((sau?.y ?? 7) - 0.1, 0.02));
        await maus.down(ort);
        await ruhig(t);
        await maus.up();
        expect(s.phase, Boulephase.fliegt);
      }
      await p.warte(1);
    }
    final punkte = {...s.partie!.punkte};
    expect(punkte.values.reduce((a, b) => a + b), greaterThan(0));
    await p.tippe('boule-zu');
    expect(p.seite.leben!.stand.boule.partie!.gegner, 'mila');
    p.seite.spieleBoule('mila');
    await bis(p, () => t.any(find.byType(Boulespiel)) && spiel(t).partie != null);
    expect(spiel(t).partie!.punkte, punkte);
    // Nach dem letzten Satz kommt die Musik erst nach einer Weile zurück.
    await t.pump(const Duration(seconds: 1));
  });

  for (final (name, s) in const [('hoch', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(320, 568))]) {
    testWidgets('Auf dem Handy ($name): der Finger zieht den Ring, „Werfen“ wirft', (t) async {
      groesse(t, s);
      final p = await Altstadtprobe.oeffne(t);
      await p.hinaus();
      p.seite.spieleBoule('gustl');
      await bis(p, () => t.any(find.byType(Boulespiel)) && spiel(t).phase == Boulephase.zielen);
      final zustand = spiel(t), feld = t.getRect(find.byKey(const ValueKey('boule-kies')));
      final von = feld.topLeft + zustand.bild.blick.fuer(feld.size).p(0, 7), finger = await t.startGesture(von);
      await finger.moveBy(const Offset(12, 0));
      await finger.up();
      expect(zustand.phase, Boulephase.zielen, reason: 'Der Finger zielt nur');
      expect(zustand.zielX, greaterThan(0.02));
      final werfen = await t.startGesture(t.getCenter(find.byKey(const ValueKey('boule-werfen'))));
      await ruhig(t);
      await werfen.up();
      expect(zustand.phase, Boulephase.fliegt);
      await bis(p, () => zustand.phase == Boulephase.zielen && !zustand.partie!.ohneSau);
      for (final art in Wurfart.values) {
        await p.tippe('boule-${art.name}');
        expect(zustand.art, art);
      }
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Emils Karten: alle zwölf nur mit E, danach der Umschlag und die Kugeln darin', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t, tastatur: true);
    await p.hinaus();
    p.seite.spieleBoule();
    await p.warteAuf(find.byKey(const ValueKey('boule-karten')));
    await p.tippe('boule-kugeln-sterne');
    expect(p.seite.leben!.stand.boule.kugeln, Kugelart.messing, reason: 'Noch nicht freigespielt');
    await t.sendKeyEvent(LogicalKeyboardKey.keyK);
    await p.warte(3);
    final s = spiel(t), boule = p.seite.leben!.stand.boule;
    Future<void> wirf(Wurfart art, double x, double y) async {
      await bis(p, () => s.phase == Boulephase.zielen);
      await t.sendKeyEvent(const [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3][art.index]);
      s
        ..zielX = x
        ..zielY = y;
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
      await ruhig(t);
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      expect(s.phase, Boulephase.fliegt);
    }

    // Fünfmal daneben: Alles liegt wieder da, und Emil hilft mit einem Stern.
    for (var i = 0; i < 4; i++) {
      await wirf(Wurfart.legen, -1.5, 4);
    }
    await bis(p, () => s.phase == Boulephase.zielen);
    expect((s.versuch, s.bild.stern?.x), (5, s.kunst!.loesung.first.x));
    expect(boule.kunst, isEmpty);
    // Weiterblättern geht auch ungelöst, und zurück.
    final erste = s.kunst!.id;
    await t.sendKeyEvent(LogicalKeyboardKey.keyK);
    expect(s.kunst!.id, isNot(erste));
    await t.sendKeyEvent(LogicalKeyboardKey.pageUp);
    expect((s.kunst!.id, s.versuch), (erste, 1));
    for (var i = 0; i < 12; i++) {
      final k = s.kunst!;
      expect(boule.kunst, isNot(contains(k.id)));
      for (final w in k.loesung) {
        await wirf(w.art, w.x, w.y);
      }
      await bis(p, () => s.phase == Boulephase.gezaehlt);
      await p.warte(8);
      expect(boule.kunst, contains(k.id));
      expect(find.text(k.rueck), findsOneWidget, reason: 'Die Karte dreht sich um');
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await p.warte(2);
    }
    expect(find.byKey(const ValueKey('boule-brief')), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await p.warte(3);
    await p.tippe('boule-kugeln-sterne');
    final neu = Stadtstand.ausJson((jsonDecode(jsonEncode(p.seite.leben!.stand.toJson())) as Map).cast()).boule;
    expect((neu.kunst.length, neu.kugeln), (12, Kugelart.sterne));
    // Nach dem letzten Satz kommt die Musik erst nach einer Weile zurück.
    await t.pump(const Duration(seconds: 1));
  });

  test('Die Gegner werfen verschieden gut, und jeder hat etwas zu sagen', () {
    final heft = Bouleheft((jsonDecode(File('content/altstadt/boule.json').readAsStringSync()) as Map).cast()), en = Bouleheft((jsonDecode(File('content/altstadt/en/boule.json').readAsStringSync()) as Map).cast());
    expect(heft.gegner.keys.toSet(), Bouleheft.spieler);
    expect(en.gegner.keys, heft.gegner.keys);
    expect(heft.gegner.values.map((g) => g.stufe).toSet(), {1, 2, 3, 4, 5});
    final streuung = [for (final h in Boulegegner.haende) h.streuung];
    expect(streuung, [...streuung]..sort((a, b) => b.compareTo(a)));
    expect(math.max(0, heft.gegner['mila']!.geschichten.length), 3);
  });
}
