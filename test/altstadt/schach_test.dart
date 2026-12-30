import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/schach.dart';
import 'package:mordakte/altstadt/schachspiel.dart';
import 'package:mordakte/altstadt/seite.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/schach/brett_ansicht.dart';
import 'package:mordakte/schach/regeln.dart';

import '../party_widgets/hilfe.dart';
import 'seiten.dart';

void main() {
  setUpAll(echteSchriften);

  void groesse(WidgetTester t, Size s) {
    t.view.physicalSize = s;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  SchachspielState spiel(WidgetTester t) => t.state<SchachspielState>(find.byType(Schachspiel));

  Future<void> bis(Altstadtprobe p, bool Function() fertig) async {
    for (var i = 0; i < 400 && !fertig(); i++) {
      await p.warte(1);
    }
    expect(fertig(), isTrue);
  }

  /// Die Mitte des Feldes [feld] auf dem Bildschirm.
  Offset mitte(WidgetTester t, String feld, {bool weissUnten = true}) {
    final r = t.getRect(find.byType(Schachbrett)), i = feldVon(feld), s = r.width / 8;
    final x = i % 8, y = i ~/ 8;
    return r.topLeft + Offset(((weissUnten ? x : 7 - x) + .5) * s, ((weissUnten ? 7 - y : y) + .5) * s);
  }

  test('Der Stand vom Schach bleibt erhalten, alte Stände laden weiter', () {
    final s = Stadtstand()..schach.mit('timo')[0] = 2;
    s.schach
      ..geloest = 7
      ..gelernt.add('turm')
      ..partie = (gegner: 'oskar', weiss: false, zuege: [1, 2]);
    final neu = Stadtstand.ausJson((jsonDecode(jsonEncode(s.toJson())) as Map).cast());
    expect(neu.schach.bilanz['timo'], [2, 0, 0]);
    expect((neu.schach.geloest, neu.schach.gelernt.single, neu.schach.partie!.gegner, neu.schach.partie!.zuege.length), (7, 'turm', 'oskar', 2));
    expect(Stadtstand.ausJson((jsonDecode(jsonEncode(Stadtstand().toJson()..remove('schach'))) as Map).cast()).schach.geloest, 0);
  });

  testWidgets('Eine Partie mit Timo: ziehen, Rat holen, zurücknehmen, stehen lassen, weiterspielen', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t);
    await p.hinaus();
    p.seite.spieleSchach('timo');
    await p.warteAuf(find.byType(Schachbrett));
    final b = spiel(t).partie!.brett;
    await t.tapAt(mitte(t, 'e2'));
    await p.warte();
    expect(p.seite.leben!.stand.schach.gelernt, {'bauer'}, reason: 'Timo erklärt, was man zum ersten Mal anfasst');
    await t.tapAt(mitte(t, 'e4'));
    await bis(p, () => b.verlauf.length == 2);
    expect(feldname(b.verlauf.first.nach), 'e4');
    expect(spiel(t).partie!.amZug, isTrue);

    // Nur mit Tasten: von e4 zur Dame hinüber und irgendwohin.
    await t.sendKeyEvent(LogicalKeyboardKey.keyN);
    await bis(p, () => spiel(t).ratFuer != null);
    final rat = spiel(t).ratFuer!;
    await t.tapAt(mitte(t, feldname(rat.von)));
    await p.warte();
    await t.tapAt(mitte(t, feldname(rat.nach)));
    await bis(p, () => b.verlauf.length == 4);
    await p.tippe('schach-zurueck');
    expect(b.verlauf.length, 2);

    await p.tippe('schach-auf');
    expect(p.seite.auflage, Auflagenart.keine);
    p.seite.spieleSchach('timo');
    await p.warteAuf(find.byType(Schachbrett));
    expect(spiel(t).partie!.fortgesetzt, isTrue);
    expect(spiel(t).partie!.brett.verlauf.length, 2);
    await p.schliesse();
  });

  testWidgets('Die Schachecke: ein falscher Zug kommt zurück, der richtige löst die Aufgabe', (t) async {
    groesse(t, const Size(390, 844));
    final p = await Altstadtprobe.oeffne(t);
    await p.hinaus();
    p.seite.spieleSchach('berta');
    await p.warteAuf(find.byType(Schachbrett));
    final s = p.seite.leben!.stand.schach;
    Future<void> zieh(Zug z) async {
      await t.tapAt(mitte(t, feldname(z.von)));
      await p.warte();
      await t.tapAt(mitte(t, feldname(z.nach)));
      await p.warte();
      if (z.wird == null) return;
      final r = t.getRect(find.byType(Schachbrett)), f = r.width / 8;
      await t.tapAt(r.topLeft + Offset((1.4 + 1.3 * const [Figur.dame, Figur.turm, Figur.laeufer, Figur.springer].indexOf(z.wird!) + .65) * f, 4 * f));
      await p.warte();
    }

    final a = spiel(t).heft!.aufgaben.first, vorher = spiel(t).brett!.fen;
    final gut = erzwingtMatt(spiel(t).brett!, a.matt).single;
    await zieh(spiel(t).brett!.zuege().firstWhere((z) => z != gut && z.wird == null));
    await bis(p, () => spiel(t).brett!.fen == vorher);
    expect(s.geloest, 0);
    await p.warte(20);
    await zieh(gut);
    await bis(p, () => s.geloest == 1);
    await p.tippe('schach-noch');
    expect(spiel(t).brett!.fen, startsWith(spiel(t).heft!.aufgaben[1].fen.split(' ').first));
    await p.schliesse();
  });

  testWidgets('Die Schachecke nur mit Tasten: ziehen, lösen und mit E zur nächsten Aufgabe', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t, tastatur: true);
    await p.hinaus();
    p.seite.spieleSchach('berta');
    await p.warteAuf(find.byType(Schachbrett));
    await p.warte();
    final s = p.seite.leben!.stand.schach, a = spiel(t).heft!.aufgaben.first;
    final gut = erzwingtMatt(spiel(t).brett!, a.matt).single;
    var zeiger = feldVon('e2');
    Future<void> druecke(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await p.warte();
    }

    Future<void> nimm(int feld) async {
      for (; (zeiger & 7) < (feld & 7); zeiger++) {
        await druecke(LogicalKeyboardKey.arrowRight);
      }
      for (; (zeiger & 7) > (feld & 7); zeiger--) {
        await druecke(LogicalKeyboardKey.arrowLeft);
      }
      for (; zeiger < feld; zeiger += 8) {
        await druecke(LogicalKeyboardKey.arrowUp);
      }
      for (; zeiger > feld; zeiger -= 8) {
        await druecke(LogicalKeyboardKey.arrowDown);
      }
      await druecke(LogicalKeyboardKey.keyE);
    }

    await nimm(gut.von);
    await nimm(gut.nach);
    await bis(p, () => s.geloest == 1);
    await druecke(LogicalKeyboardKey.keyE);
    expect(spiel(t).brett!.fen, startsWith(spiel(t).heft!.aufgaben[1].fen.split(' ').first));
    await p.schliesse();
  });

  test('Jede Aufgabe im Heft hat genau einen richtigen ersten Zug, jeder Gegner spielt eine Partie zu Ende', () {
    Object? lies(String pfad) => jsonDecode(File(pfad).readAsStringSync());
    final heft = Schachheft((lies('content/altstadt/schach.json')! as Map).cast(), lies('content/schach/aufgaben.json')! as List);
    expect(heft.gegner.keys.toSet(), Schachheft.spieler);
    for (final a in heft.aufgaben) {
      expect(erzwingtMatt(Brett.aus(a.fen), a.matt), hasLength(1), reason: a.fen);
    }
    final stand = Schachstand(), g = heft.gegner['timo']!, w = math.Random(3);
    for (var n = 0; n < 4; n++) {
      final p = Schachpartie(g, stand);
      expect(p.weiss, n.isEven, reason: 'die Farben wechseln');
      while (p.ausgang == Ausgang.laeuft) {
        final z = p.brett.zuege();
        p.ziehe(z[w.nextInt(z.length)]);
      }
      expect(p.beende().length, n < g.geschichten.length ? greaterThan(1) : 1, reason: 'nach jeder der ersten drei Partien eine Geschichte');
      expect((stand.gespielt('timo'), stand.partie), (n + 1, null));
    }
  });
}
