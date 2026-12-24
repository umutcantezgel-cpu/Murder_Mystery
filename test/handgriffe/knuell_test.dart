import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/knuell.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/knuell.dart';
import 'package:mordakte/handgriffe/knuell_spiel.dart';
import 'package:mordakte/kabinett/werkstatt.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

const _dt = 1 / 60;

/// Zieht in [sekunden] von der Mitte nach außen, so weit das Blatt breit ist.
void _zieh(KnuellSpiel s, double sekunden) {
  final n = (sekunden / _dt).round();
  for (var i = 0; i < n && s.phase == Knuellphase.ziehen; i++) {
    s
      ..ziehe(Offset(i / n, 0), Offset((i + 1) / n, 0))
      ..schritt(_dt);
  }
}

/// Streicht in Strahlen von der Mitte nach außen, bis es glatt ist. Wie viele Striche es gebraucht hat.
int _glaette(KnuellSpiel s, {bool rein = false}) {
  for (var k = 0; k < 60; k++) {
    final e = Offset(math.cos(k * 0.7) * 0.5, math.sin(k * 0.7) * 0.5 * s.hoch);
    for (var i = 0; i < 20; i++) {
      final a = Offset.lerp(Offset.zero, e, i / 20)!, b = Offset.lerp(Offset.zero, e, (i + 1) / 20)!;
      rein ? s.streiche(b, a) : s.streiche(a, b);
    }
    if (s.phase != Knuellphase.glaetten) return k + 1;
  }
  return 99;
}

void _blatt(KnuellSpiel s, int i, {int falsch = 0}) {
  s.nimm(i);
  while (s.phase == Knuellphase.ziehen) {
    _zieh(s, 0.6);
  }
  _glaette(s);
  final b = s.blaetter[i];
  if (b.fremd) return s.beiseite();
  for (final (k, x) in b.saetze.indexed) {
    if (!x.stimmt && falsch-- > 0) expect(s.waehle(k), isFalse);
  }
  expect(s.waehle(b.saetze.indexWhere((x) => x.stimmt)), isTrue);
}

void _liest(KnuellSpiel s) {
  s.lies();
  for (var i = 0; i < 3000 && s.phase == Knuellphase.vorlesen; i++) {
    s.schritt(_dt);
  }
}

void main() {
  setUpAll(echteSchriften);

  test('In den Kapiteln hat jedes Blatt einen Satz, der stimmt, und mindestens einen, der es nicht tut', () {
    var n = 0;
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync());
      if (j is! Map || j['raetsel'] is! List) continue;
      for (final r in (j['raetsel'] as List).cast<Map<String, Object?>>()) {
        final szene = r['szene'];
        if (szene is! Map || szene['handgriff'] != 'knuell') continue;
        n++;
        final s = KnuellSpiel(szene.cast<String, Object?>());
        expect(s.saetze, inInclusiveRange(3, 6));
        for (final (i, b) in s.blaetter.indexed) {
          expect(Knuellpapier.values.map((p) => p.name), contains(b.papier), reason: b.id);
          expect(b.gut, isNotEmpty, reason: b.id);
          if (b.fremd) continue;
          expect(b.saetze.where((x) => x.stimmt), hasLength(1));
          expect(b.saetze.length, inInclusiveRange(2, 3));
          expect(b.saetze.every((x) => x.text.isNotEmpty && x.sagt.isNotEmpty), isTrue, reason: b.id);
          // Der erste Satz kann nicht zu früh kommen.
          expect(b.frueh, i == 0 ? isEmpty : isNotEmpty, reason: b.id);
        }
      }
    }
    expect(n, greaterThan(0));
  });

  test('Aufziehen, glatt streichen, wählen, ordnen: fehlerfrei gibt es drei Sterne', () {
    final s = KnuellSpiel(knuellSzene);
    for (final i in [3, 2, 0, 1]) {
      _blatt(s, i);
    }
    expect(s.phase, Knuellphase.ordnen);
    expect(s.folge, [2, 0, 1]);
    expect((s.halte(2, 2), s.stelle()), (true, true));
    _liest(s);
    expect((s.geschafft, s.fehler, s.ergebnis.guete), (true, 0, 3));
    while (!s.fertig) {
      s.schritt(_dt);
    }
  });

  test('Wer am Papier reißt, braucht Klebeband, wer sachte zieht, nicht', () {
    final s = KnuellSpiel(knuellSzene)..nimm(0);
    _zieh(s, 0.7);
    expect(s.blaetter[0].risse, 0);
    s.blaetter[0].auf = 0.1;
    s.phase = Knuellphase.ziehen;
    _zieh(s, 0.1);
    expect(s.blaetter[0].risse, greaterThan(0));
  });

  test('Nach außen wird das Blatt in ein paar Strichen glatt, nach innen nie', () {
    final s = KnuellSpiel(knuellSzene)..nimm(0);
    while (s.phase == Knuellphase.ziehen) {
      _zieh(s, 0.7);
    }
    expect(_glaette(s, rein: true), 99);
    expect(s.blaetter[0].falte, greaterThan(0.5));
    expect(s.gegen, greaterThan(0.3));
    expect(_glaette(s), inInclusiveRange(4, 12));
  });

  test('Beim Vorlesen stockt es am ersten Satz, der zu früh kommt, und was stimmt, bleibt liegen', () {
    final s = KnuellSpiel(knuellSzene);
    for (final i in [0, 2, 1, 3]) {
      _blatt(s, i, falsch: i == 0 ? 2 : 0);
    }
    expect((s.fehler, s.blaetter[0].gestrichen.length), (2, 2));
    _liest(s);
    expect((s.stockt, s.fest, s.fehler), (2, 1, 3));
    expect((s.beweglich(0), s.beweglich(1)), (false, true));
    s
      ..halte(1, 0)
      ..stelle();
    expect(s.folge, [0, 1, 2]);
    _liest(s);
    expect(s.geschafft, isTrue);
  });

  test('Nur mit Tipps kommt man ans Ziel', () {
    final s = KnuellSpiel(knuellSzene);
    var n = 0;
    for (; n < 60 && !s.geschafft; n++) {
      s.tipp();
      for (var i = 0; i < 600 && s.phase == Knuellphase.vorlesen; i++) {
        s.schritt(_dt);
      }
    }
    expect((s.geschafft, s.ergebnis.guete), (true, 1));
    expect(n, lessThan(30));
  });

  test('Auch die längsten Sätze aus der Werkstatt passen aufs Blatt und in den Brief, in beiden Sprachen', () {
    final vorrat = jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Map<String, Object?>;
    for (final sprache in ['de', 'en']) {
      final w = Werkstatt(vorrat, sprache);
      for (var saat = 0; saat < 24; saat++) {
        final s = KnuellSpiel(w.baue('knuell', saat, 5));
        for (final (groesse, schrift) in const [(Size(390, 844), 1.0), (Size(360, 640), 1.35), (Size(844, 390), 1.0), (Size(740, 360), 1.35), (Size(1600, 900), 1.0), (Size(1024, 768), 1.0)]) {
          final u = math.sqrt(groesse.width * groesse.height) / 84, g = groesse / u;
          final p = Knuellplan(Rect.fromLTRB(16 / u, 104 / u, g.width - 16 / u, math.max(g.height - 112 / u, 184 / u)), g, s, schrift), wo = '$sprache $saat $groesse';
          for (final z in p.zeilen) {
            for (final r in z.saetze.expand((x) => x)) {
              expect(r.top > -p.blatt.height / 2 && r.bottom < p.blatt.height / 2 && r.right < p.blatt.width / 2, isTrue, reason: '$wo $r in ${p.blatt}');
            }
            expect(z.grad * u, greaterThan(14), reason: wo);
          }
          final o = p.imBrief(p.schritte);
          expect(o[p.schritte.first]!.dy - p.hoehen.first / 2, greaterThan(p.raum.top), reason: wo);
          expect(o[p.schritte.last]!.dy + p.hoehen.last / 2, lessThan(p.raum.bottom), reason: wo);
          expect(p.grad * u, greaterThan(14), reason: wo);
        }
      }
    }
  });

  for (final (name, groesse, schrift, ruhig) in const [('Handy', Size(390, 844), 1.0, false), ('Handy quer, große Schrift', Size(844, 390), 1.3, false), ('PC, ohne Bewegung', Size(1600, 900), 1.0, true)]) {
    testWidgets('Mit dem Finger vom Knäuel bis zum Brief ($name)', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, knuellSzene, groesse: groesse, schrift: schrift, ruhig: ruhig, onFertig: fertig.add);
      await warte(t, 4);
      final z = t.state(find.byType(Knuellpapiere)) as dynamic, s = z.spiel as KnuellSpiel, p = z.plan as Knuellplan, u = z.einheit as double;
      final ganz = Offset.zero & groesse;
      // Kein Knäuel liegt auf einem anderen, alles ist zu sehen, und kein Satz steht über den Rand.
      for (var a = 0; a < s.blaetter.length; a++) {
        expect(ganz.contains(p.platz(a) * u), isTrue);
        for (var b = 0; b < a; b++) {
          expect((p.platz(a) - p.platz(b)).distance, greaterThan(p.ball * 1.7));
        }
        for (final r in p.zeilen[a].saetze.expand((x) => x)) {
          expect(r.top > -p.blatt.height / 2 && r.bottom < p.blatt.height / 2 && r.right < p.blatt.width / 2, isTrue, reason: '$r in ${p.blatt}');
        }
      }
      Future<void> zieh(Offset a, Offset b) async {
        final g = await t.startGesture(a * u);
        for (var i = 1; i <= 14; i++) {
          await g.moveTo(Offset.lerp(a, b, i / 14)! * u);
          await t.pump(const Duration(milliseconds: 30));
        }
        await g.up();
      }

      for (final i in [2, 3, 1, 0]) {
        final b = s.blaetter[i];
        await t.tapAt(p.platz(s.plaetze.indexOf(i)) * u);
        await warte(t, 6);
        expect(s.offen, i);
        for (var k = 0; k < 12 && s.phase == Knuellphase.ziehen; k++) {
          await zieh(p.mitte, p.mitte + Offset.fromDirection(k * 2.1, p.blatt.shortestSide * 0.45));
        }
        expect((s.phase, b.risse), (Knuellphase.glaetten, 0));
        for (var k = 0; k < 40 && s.phase == Knuellphase.glaetten; k++) {
          await zieh(p.mitte, p.mitte + Offset(math.cos(k * 0.7) * p.blatt.width * 0.5, math.sin(k * 0.7) * p.blatt.height * 0.5));
        }
        expect(s.phase, Knuellphase.lesen);
        await warte(t, 8);
        if (b.fremd) {
          expect(find.text(b.gut), findsOneWidget);
          await t.tapAt(p.mitte * u);
        } else {
          for (final stimmt in [false, true]) {
            final k = b.saetze.indexWhere((x) => x.stimmt == stimmt);
            await t.tapAt((p.mitte + p.zeilen[i].saetze[k].first.center) * u);
            await warte(t, 1);
            expect(find.text(b.saetze[k].sagt), findsOneWidget);
          }
        }
        expect(b.erledigt, isTrue);
        await warte(t, 14);
      }
      expect((s.phase, s.fehler), (Knuellphase.ordnen, 3));
      expect(s.folge, [2, 1, 0]);
      await warte(t, 10);
      // Den Gruß nach oben, die Frage nach unten.
      Offset mitte(int satz) => p.imBrief(s.folge)[satz]!;
      await zieh(mitte(0), mitte(2) - const Offset(0, 1.5));
      await warte(t, 5);
      expect(s.folge, [0, 2, 1]);
      await t.tap(find.byKey(const Key('knuell-lies')));
      for (var i = 0; i < 400 && s.phase == Knuellphase.vorlesen; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.pump(const Duration(milliseconds: 50));
      expect((s.stockt, s.fest), (2, 1));
      expect(find.text('Die Frage kommt zum Schluss.'), findsOneWidget);
      await zieh(mitte(2), mitte(1) + const Offset(0, 1.5));
      await warte(t, 5);
      await t.tap(find.byKey(const Key('knuell-lies')));
      for (var i = 0; i < 400 && !s.fertig; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await warte(t, 2);
      await t.tap(find.byKey(const Key('knuell-fertig')));
      expect(fertig.single.geschafft, isTrue);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });
  }

  testWidgets('Pfeiltasten und Eingabe: ein Blatt ganz ohne Finger', (t) async {
    await zeigeHandgriff(t, knuellSzene, groesse: const Size(1280, 800));
    await warte(t, 4);
    final z = t.state(find.byType(Knuellpapiere)) as dynamic, s = z.spiel as KnuellSpiel, p = z.plan as Knuellplan;
    Future<void> nach(Offset ziel) async {
      for (var i = 0; i < 400; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.dx.abs() < 1.7 && d.dy.abs() < 1.7) return;
        final k = d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (d.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await t.pump(const Duration(milliseconds: 30));
        await t.pump(const Duration(milliseconds: 30));
        await t.sendKeyUpEvent(k);
      }
      fail('$ziel nicht erreicht');
    }

    await nach(p.platz(s.plaetze.indexOf(0)));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 6);
    expect(s.offen, 0);
    for (var k = 0; k < 60 && s.phase.index < Knuellphase.lesen.index; k++) {
      await nach(p.mitte);
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await nach(p.mitte + Offset(math.cos(k * 0.8) * p.blatt.width * 0.46, math.sin(k * 0.8) * p.blatt.height * 0.46));
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    }
    expect((s.phase, s.blaetter[0].risse), (Knuellphase.lesen, 0));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });
}
