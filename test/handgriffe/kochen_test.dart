import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kochstelle.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/kochen.dart';
import 'package:mordakte/handgriffe/kochen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Eine Suppe, bei der alles auf dem Feuer steht.
Map<String, Object?> _suppe({double runden = 4}) => {
  'handgriff': 'kochen',
  'feuer': true,
  'schritte': [
    {'id': 'zwiebeln', 'tat': 'hinein', 'runden': runden, 'tempo': 1.0},
    {'id': 'linsen', 'tat': 'streuen', 'runden': runden},
    {'id': 'wasser', 'tat': 'giessen', 'mit': true},
    {'id': 'koriander', 'tat': 'streuen'},
  ],
};

/// Rührt mit [tempo] Runden je Sekunde, bis nichts mehr zu rühren ist, höchstens dreißig Sekunden lang.
({int spritzt, int brennt, double sek}) _ruehre(KochSpiel s, double tempo) {
  var spritzt = 0, brennt = 0, t = 0.0;
  for (; t < 30 && s.offen > 0; t += 1 / 60) {
    if (s.ruehre(tempo / 60, 1 / 60) == Kochereignis.spritzt) spritzt++;
    if (s.schritt(1 / 60) == Kochereignis.brennt) brennt++;
  }
  return (spritzt: spritzt, brennt: brennt, sek: t);
}

void main() {
  setUpAll(echteSchriften);

  test('Das Rezept hat eine Reihenfolge, und zwei Dinge dürfen gleichzeitig hinein', () {
    final s = KochSpiel(_suppe()), z = s.schritte;
    expect(z.map((x) => x.stufe), [0, 1, 1, 2]);
    expect(s.nimm(z[1]), Kochereignis.zufrueh);
    expect(s.nimm(z[0]), Kochereignis.nichts);
    expect(s.schuette(z[1], 1), Kochereignis.nichts, reason: 'zu früh bleibt es in der Tüte');
    expect(s.schuette(z[0], 1), Kochereignis.drin);
    expect(s.offen, 4);
    // Die nächste Zutat wartet, bis gerührt ist, die übernächste ist einfach zu früh.
    expect(s.nimm(z[1]), Kochereignis.erst);
    expect(s.nimm(z[3]), Kochereignis.zufrueh);
    expect(_ruehre(s, 0.8).spritzt, 0);
    expect(s.stufe, 1);
    expect(s.schuette(z[2], 1), Kochereignis.drin);
    expect(s.stufe, 1);
    expect(s.schuette(z[1], 0.5), Kochereignis.nichts);
    expect(s.schuette(z[1], 0.6), Kochereignis.drin);
    _ruehre(s, 1.4);
    expect(s.stufe, 2);
    expect(s.schuette(z[3], 1), Kochereignis.geschafft);
    expect(s.geschafft, isTrue);
    expect(s.fehler, 3);
  });

  test('Zu schnell spritzt es, zu langsam brennt es an, und beides dauert länger', () {
    KochSpiel neu() {
      final s = KochSpiel(_suppe());
      s.schuette(s.schritte[0], 1);
      return s;
    }

    final ruhig = _ruehre(neu(), 0.85), wild = _ruehre(neu(), 3);
    expect(ruhig.sek, closeTo(4 / 0.85, 0.3));
    expect(wild.spritzt, greaterThan(1));
    // Wer gar nicht rührt, dem setzt es an.
    final faul = neu();
    faul.ruehre(1, 2);
    var brennt = 0;
    for (var t = 0.0; t < 13; t += 1 / 60) {
      if (faul.schritt(1 / 60) == Kochereignis.brennt) brennt++;
    }
    expect(brennt, 2);
    expect(faul.offen, 4, reason: 'mehr als alles muss man nie noch einmal rühren');
  });

  test('Zwiebeln: Wer zu schnell schneidet, sieht nichts mehr', () {
    final s = KochSpiel(kochenSzene), z = s.schritte.first;
    var schnitte = 0, weint = 0;
    for (var t = 0.0; t < 30 && z.schnitte < z.alleSchnitte; t += 0.2) {
      final e = s.schneide(z);
      if (e != Kochereignis.nichts) schnitte++;
      if (s.blind && e != Kochereignis.nichts) weint++;
      for (var i = 0; i < 12; i++) {
        s.schritt(1 / 60);
      }
    }
    expect(schnitte, 12);
    expect(weint, 1);
    // Mit Geduld geht es ohne Pause.
    final r = KochSpiel(kochenSzene), y = r.schritte.first;
    for (var i = 0; i < 12; i++) {
      expect(r.schneide(y), isNot(Kochereignis.nichts));
      for (var k = 0; k < 75; k++) {
        r.schritt(1 / 60);
      }
    }
    expect(y.schnitte, 12);
  });

  test('Unter den Deckel schauen kostet Zeit', () {
    final s = KochSpiel(kochenSzene), z = s.schritte;
    s
      ..schuette(z[0], 1)
      ..schuette(z[1], 1)
      ..schuette(z[2], 1);
    expect(s.knetet, isTrue);
    for (var i = 0; i < 8; i++) {
      s.ruehre(1, 1);
    }
    for (var i = 0; i < 7; i++) {
      expect(s.forme(z[4]), Kochereignis.fladen);
    }
    expect(s.forme(z[4]), Kochereignis.drin);
    s.schuette(z[5], 1);
    expect(s.wartet, z[5]);
    double warte({required bool neugierig}) {
      var t = 0.0;
      for (; t < 40 && !s.geschafft; t += 1 / 60) {
        if (neugierig && (t * 60).round() == 120) expect(s.schaue(), Kochereignis.nachgesehen);
        s.schritt(1 / 60);
      }
      return t;
    }

    expect(warte(neugierig: true), greaterThan(6));
    expect(s.geschafft, isTrue);
  });

  for (final g in const [Size(390, 844), Size(360, 640), Size(1280, 720), Size(1920, 1080)]) {
    testWidgets('Von Hand gebacken bei ${g.width.round()} mal ${g.height.round()}', (t) async {
      HandgriffErgebnis? e;
      await zeigeHandgriff(t, kochenSzene, groesse: g, onFertig: (x) => e = x);
      final z = t.state(find.byType(Kochen)) as dynamic, s = z.spiel as KochSpiel, p = z.plan as Kochplan, u = z.einheit as double;
      Offset wo(int i) => p.platz(s.dinge.indexOf(s.schritte[i])) * u;
      for (var i = 0; i < s.dinge.length; i++) {
        for (var k = 0; k < i; k++) {
          expect((p.platz(i) - p.platz(k)).distance, greaterThan(16 * p.m));
        }
      }
      Future<void> trage(int i) async {
        final f = await t.startGesture(wo(i));
        await f.moveTo(Offset.lerp(wo(i), p.topf * u, 0.5)!);
        await warte(t, 2);
        await f.moveTo(p.topf * u);
        await warte(t, 2);
        await f.up();
        await warte(t, 2);
      }

      await trage(1);
      expect(find.text('Noch kein Mehl.'), findsOneWidget);
      expect(s.drin, isEmpty);
      await warte(t, 8);
      await trage(0);
      await warte(t, 10);
      // Jeder Zug nach unten ein Schnitt.
      for (var k = 0; k < 60 && s.schritte[0].schnitte < 12; k++) {
        await t.timedDragFrom((p.topf - Offset(-3, 8) * p.m) * u, Offset(0, 13 * p.m * u), const Duration(milliseconds: 160));
        await warte(t, 6);
      }
      expect(s.schritte[0].schnitte, 12);
      await warte(t, 40);
      expect(s.drin.map((x) => x.id), ['zwiebeln']);
      // Schütteln, bis das Mehl in der Schüssel ist.
      final f = await t.startGesture(wo(1));
      for (var k = 0; k < 60 && !s.schritte[1].erledigt; k++) {
        await f.moveTo((p.ueber + Offset(k.isEven ? 5 : -5, 0) * p.m) * u);
        await warte(t, 1);
      }
      await f.up();
      expect(s.schritte[1].erledigt, isTrue);
      final w = await t.startGesture(wo(2));
      await w.moveTo(p.ueber * u);
      await warte(t, 50);
      await w.up();
      expect(s.schritte[2].erledigt, isTrue);
      await warte(t, 4);
      for (var k = 0; k < 20 && s.knetet; k++) {
        final r = Offset(math.cos(k * 2.0), math.sin(k * 2.0) * 0.6) * 9 * p.m;
        await t.timedDragFrom((p.topf - r) * u, r * 2 * u, const Duration(milliseconds: 200));
        await warte(t, 3);
      }
      expect(s.knetet, isFalse);
      await trage(4);
      await warte(t, 16);
      for (var k = 0; k < 8; k++) {
        await t.tapAt(p.fladen(k) * u);
        await warte(t, 3);
      }
      expect(s.fladen, 8);
      await trage(5);
      await warte(t, 6);
      expect(s.wartet, isNotNull);
      await t.tapAt(p.topf * u);
      await t.pump();
      expect(find.text('Finger weg.'), findsOneWidget);
      await warte(t, 200);
      expect(s.geschafft, isTrue);
      await t.tap(find.byKey(const Key('kochen-fertig')));
      expect(e!.geschafft, isTrue);
      expect(e!.gefunden, {'kochen'});
      await t.pumpWidget(const SizedBox());
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Im Kreis rühren, und mit Antippen geht alles auch', (t) async {
    await zeigeHandgriff(t, {..._suppe(runden: 2), 'titel': 'Suppe', 'auftrag': 'Rühren.', 'gefaess': 'topf', 'ort': 'garten'}, ruhig: true);
    final z = t.state(find.byType(Kochen)) as dynamic, s = z.spiel as KochSpiel, p = z.plan as Kochplan, u = z.einheit as double;
    await t.tapAt(p.platz(s.dinge.indexOf(s.schritte[0])) * u);
    await warte(t, 20);
    expect(s.offen, 2);
    Offset kreis(double w) => p.ausTopf(Offset(math.cos(w), math.sin(w)) * 0.6) * u;
    final f = await t.startGesture(kreis(0));
    for (var w = 0.0; w < 5 * math.pi && s.offen > 0; w += 0.25) {
      await f.moveTo(kreis(w));
      await t.pump(const Duration(milliseconds: 50));
    }
    await f.up();
    expect(s.offen, 0);
    expect(s.fehler, 0);
    for (var i = 1; i < 4; i++) {
      await t.tapAt(p.platz(s.dinge.indexOf(s.schritte[i])) * u);
      await warte(t, 45);
      for (var k = 0; k < 12 && s.offen > 0; k++) {
        await t.tapAt(p.topf * u);
        await warte(t, 5);
      }
    }
    expect(s.geschafft, isTrue);
    await t.pumpWidget(const SizedBox());
  });
}
