import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/brief.dart';
import 'package:mordakte/handgriffe/brief_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/zustand.dart';

import 'probe.dart';
import 'szenen.dart';

const _frei = Rect.fromLTRB(2, 15, 55, 107);

BriefSpiel spiel([Map<String, Object?> szene = briefSzene, Map<String, Object?> anders = const {}]) => BriefSpiel({...szene, ...anders})..vermesse(_frei);

void ruhe(BriefSpiel s) {
  for (var i = 0; i < 400 && s.schritt(0.02); i++) {}
}

/// Greift [t] und legt es so ab, wie es an [an] gehört.
bool lege(BriefSpiel s, Schnipsel t, Schnipsel an) {
  Stueck von(Schnipsel x) => s.stuecke.firstWhere((p) => p.teile.contains(x));
  final a = von(t), z = von(an);
  while ((a.viertel - z.viertel) % 4 != 0) {
    a
      ..viertel += 1
      ..zeigeWinkel = a.winkel;
  }
  final w = z.viertel * math.pi / 2, d = (a.anker - z.anker) * s.mass;
  final ziel = z.ort + Offset(d.dx * math.cos(w) - d.dy * math.sin(w), d.dx * math.sin(w) + d.dy * math.cos(w));
  s.inHand = null;
  s.druecke(a.zeigeOrt);
  s.inHand = a;
  s.bewege(a.ort);
  a.ort = ziel;
  a.zeigeOrt = ziel;
  return s.lasse();
}

void main() {
  test('Die Schnipsel decken das Blatt genau ab und hängen zusammen', () {
    for (final samen in [1, 2, 3, 4, 5, 6]) {
      for (final n in [2, 5, 9, 16, 24]) {
        final s = spiel(briefSzene, {'samen': samen, 'teile': n, 'rand': samen.isEven ? 'gerissen' : 'geschnitten'});
        expect(s.teile.length, n);
        for (var x = s.blatt.left + 1; x < s.blatt.right; x += 3.1) {
          for (var y = s.blatt.top + 1; y < s.blatt.bottom; y += 3.1) {
            expect(s.teile.where((t) => t.form.contains(Offset(x, y))).length, 1, reason: 'Samen $samen, $n Teile, bei $x $y');
          }
        }
        // Von einem Schnipsel aus kommt man über Nähte zu allen anderen.
        final da = {0};
        for (var i = 0; i < n; i++) {
          for (final k in s.zerlegung.naehte) {
            if (da.contains(k.a) || da.contains(k.b)) da.addAll([k.a, k.b]);
          }
        }
        expect(da.length, n, reason: 'Samen $samen, $n Teile');
        expect(s.teile.every((t) => t.kasten.shortestSide > 2.5), isTrue, reason: 'keine Fitzel');
      }
    }
  });

  test('Nur was passt und richtig herum liegt, rastet ein', () {
    final s = spiel(), n = s.zerlegung.naehte.first;
    final a = s.teile[n.a], b = s.teile[n.b];
    expect(lege(s, a, b), isTrue);
    expect(s.groesstes, 2);
    final c = s.teile.firstWhere((t) => t != a && t != b && s.zerlegung.naehte.any((k) => k.a == t.nr && k.b == b.nr || k.b == t.nr && k.a == b.nr));
    final p = s.stuecke.firstWhere((x) => x.teile.contains(c));
    lege(s, c, b);
    expect(s.groesstes, 3);
    expect(s.stuecke.contains(p) && p.teile.length == 1, isFalse);
  });

  test('Alles gelegt: das Blatt liegt gerade und groß in der Mitte', () {
    final s = spiel();
    var sicherung = 0;
    while (!s.gelegt && sicherung++ < 40) {
      final gross = s.stuecke.where((x) => !x.fremd).reduce((a, b) => a.teile.length >= b.teile.length ? a : b);
      final nah = s.zerlegung.naehte.firstWhere((k) => gross.teile.any((t) => t.nr == k.a) != gross.teile.any((t) => t.nr == k.b));
      final (t, an) = gross.teile.any((t) => t.nr == nah.a) ? (nah.b, nah.a) : (nah.a, nah.b);
      expect(lege(s, s.teile[t], s.teile[an]), isTrue);
    }
    ruhe(s);
    final blatt = s.stuecke.firstWhere((x) => !x.fremd);
    expect(blatt.zeigeOrt, _frei.center);
    expect(blatt.winkel % (math.pi * 2), 0);
    expect(s.ganz, 1);
    expect(s.fertig, isFalse, reason: 'die Stellen fehlen noch');
    for (final x in s.stellen) {
      s.finde(x);
    }
    expect(s.ergebnis.guete, 3);
    expect(s.ergebnis.gefunden, {'brief_ganz', 'gartenpforte', 'schluessel'});
  });

  test('Tipps legen Stück für Stück an, nichts verlässt das Bild', () {
    for (final t in [6, 9, 14]) {
      final s = spiel(briefSzene, {'teile': t});
      while (!s.gelegt) {
        final vorher = s.groesstes;
        s.tipp();
        ruhe(s);
        expect(s.groesstes, greaterThan(vorher));
        for (final x in s.stuecke.where((x) => x.teile.length > 1)) {
          for (final y in x.teile) {
            expect(_frei.inflate(2).contains(s.nachWelt(x, y.mitte)), isTrue);
          }
        }
      }
      expect(s.ergebnis.gefunden, {'brief_ganz'});
      expect(s.ergebnis.geschafft, isFalse);
    }
  });

  test('Die fremden Schnipsel passen nirgends', () {
    final s = spiel();
    expect(s.fremd.length, 2);
    for (final f in s.fremd) {
      for (final t in s.teile.take(4)) {
        expect(lege(s, f, t), isFalse);
      }
    }
  });

  test('Eine Hälfte: das halbe Blatt, sauber geschnitten', () {
    final s = spiel(haelfteSzene);
    expect(s.umriss.contains(Offset(s.blatt.left + 2, 0)), isTrue);
    expect(s.umriss.contains(Offset(s.blatt.right - 2, 0)), isFalse);
    expect(s.umriss.getBounds().width, lessThan(s.blatt.width * 0.6));
  });

  testWidgets('Nur mit E: Ins Leere gedrückt, geht es zum nächsten Stück, und am Ende ist E „Weiter“', (t) async {
    HandgriffErgebnis? e;
    await zeigeHandgriff(t, haelfteSzene, onFertig: (r) => e = r, groesse: const Size(1280, 720));
    final z = t.state<HandgriffZustand>(find.byWidgetPredicate((w) => w is ZerrissenerBrief));
    expect(z.dingBei(z.zeiger), isNull);
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t);
    expect(z.dingBei(z.zeiger), isNotNull);
    for (var i = 0; i < 14; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyT);
      await warte(t, 3);
    }
    await warte(t);
    final weiter = find.byKey(const Key('handgriff-knopf')), fertig = find.byKey(const Key('brief-fertig'));
    for (var i = 0; i < 12 && e == null; i++) {
      if (weiter.evaluate().isEmpty && fertig.evaluate().isEmpty) await t.sendKeyEvent(LogicalKeyboardKey.keyT);
      await warte(t);
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t);
    }
    expect(e?.geschafft, isTrue);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Antippen dreht, Tipps legen, dann liest man und streicht an', (t) async {
    HandgriffErgebnis? e;
    await zeigeHandgriff(t, briefSzene, onFertig: (r) => e = r);
    expect(find.text('Zieh die Stücke zusammen. Antippen dreht sie.'), findsOneWidget);
    await t.tapAt(stelle(t, 50, 50));
    await warte(t);
    final tipp = find.byKey(const Key('handgriff-tipp'));
    for (var i = 0; i < 8; i++) {
      await t.tap(tipp);
      await warte(t, 3);
    }
    await warte(t);
    expect(find.text('Welche Stelle verrät etwas? Tippe sie an.'), findsOneWidget);
    expect(find.text('0 von 2'), findsOneWidget);
    // Zeile für Zeile lesen, bis beide Stellen angestrichen sind.
    final weiter = find.byKey(const Key('handgriff-knopf'));
    for (var y = 5.0; y < 95 && find.text('2 von 2').evaluate().isEmpty; y += 2) {
      for (final x in [30.0, 60.0]) {
        await t.tapAt(stelle(t, x, y));
        await t.pump(const Duration(milliseconds: 50));
        if (weiter.evaluate().isNotEmpty) {
          await warte(t);
          await t.tap(weiter);
          await t.pump();
        }
      }
    }
    expect(find.text('2 von 2'), findsOneWidget);
    await t.tap(find.byKey(const Key('brief-fertig')));
    expect(e!.gefunden, {'brief_ganz', 'gartenpforte', 'schluessel'});
    expect(e!.guete, 1, reason: 'mit vielen Tipps');
    await t.pumpWidget(const SizedBox());
  });
}
