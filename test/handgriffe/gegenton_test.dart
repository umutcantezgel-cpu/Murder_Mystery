import 'dart:math' as math;

import 'package:flutter/material.dart' show Key;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/gegenton.dart';
import 'package:mordakte/handgriffe/gegenton.dart';
import 'package:mordakte/handgriffe/gegenton_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

GegentonSpiel _neu([Map<String, Object?> dazu = const {}]) => GegentonSpiel({...gegentonSzene, ...dazu});

/// Lässt die Uhr laufen und merkt sich, was gemeldet wurde.
List<Gegending> _lauf(GegentonSpiel s, double sek, [void Function(Tonstueck, double)? spielt]) {
  final da = <Gegending>[];
  for (var i = 0; i < sek * 20; i++) {
    s.schritt(0.05, (w, {ton}) => da.add(w), spielt);
  }
  return da;
}

/// Wie laut es unten insgesamt noch ist.
double _summe(GegentonSpiel s) => math.sqrt([for (var i = 0; i < GegentonSpiel.laenge; i++) s.rest(i) * s.rest(i)].reduce((a, b) => a + b));

Tonstueck _ton(GegentonSpiel s, String id) => s.toene.firstWhere((t) => t.id == id);

GegentonSpiel _passend() {
  final s = _neu();
  s
    ..schiebe(-s.versatz)
    ..stelle(s.lautZiel);
  expect(s.raste(), Gegending.sitzt);
  return s;
}

void main() {
  group('Regeln', () {
    test('erst wenn Ort und Lautstärke stimmen, ist das Band weg', () {
      final s = _neu();
      expect(s.raste(), isNull);
      s.schiebe(-s.versatz + 1);
      expect(s.raste(), Gegending.fast);
      expect((s.versatz, s.sitzt), (0, false));
      expect(s.raste(), isNull, reason: 'einmal gesagt reicht');
      s.stelle(0.83);
      expect(s.raste(), Gegending.sitzt);
      expect((s.laut, s.sitzt, s.nadel), (0.8, true, 0));
      s
        ..schiebe(9)
        ..stelle(1.5);
      expect((s.versatz, s.laut), (0, 0.8), reason: 'dann bewegt sich nichts mehr');
    });

    test('auch andersherum: erst die Lautstärke, dann der Ort', () {
      final s = _neu()..stelle(0.8);
      expect(s.raste(), isNull);
      s.schiebe(-s.versatz - 1);
      expect(s.raste(), Gegending.sitzt);
    });

    test('was in beiden steckt, löscht sich aus, was nur du gehört hast, bleibt', () {
      final s = _neu(), davor = _summe(s);
      s.stelle(s.lautZiel);
      expect(s.hoerbar(_ton(s, 'schrei')), greaterThan(0.7));
      s.schiebe(-s.versatz);
      expect(_summe(s), lessThan(davor * 0.7));
      for (final t in s.vomBand) {
        expect(s.hoerbar(t), lessThan(0.001), reason: t.id);
      }
      for (final t in s.echte) {
        expect(s.hoerbar(t), 1, reason: t.id);
        final mitte = [for (var i = (t.um * 3).ceil(); i < (t.um + t.lang) * 3; i++) s.rest(i).abs()].reduce(math.max);
        expect(mitte, greaterThan(t.stark * 0.4), reason: '${t.id} sieht man');
      }
      // Im Stillen liegt nichts mehr.
      expect(s.rest((_ton(s, 'schrei').um * 3 + 9).round()).abs(), lessThan(0.001));
    });

    test('kurz davor wird es schon stiller', () {
      final s = _neu()..stelle(0.8), laut = <double>[];
      for (final d in const [1.0, 0.6, 0.3, 0.0]) {
        s.schiebe(d - s.versatz);
        laut.add(_summe(s));
      }
      expect(laut, orderedEquals([...laut]..sort((a, b) => b.compareTo(a))));
      expect(laut[2], lessThan(laut[0] * 0.75));
    });

    test('markiert wird nur, was übrig bleibt', () {
      expect(_neu().tippe(22), (Gegending.erst, null));
      final s = _passend();
      expect(s.tippe(88)?.$1, Gegending.band);
      expect(s.tippe(88)?.$2?.id, 'schrei', reason: 'nicht der Wind, der überall liegt');
      expect(s.irrtum, 2);
      expect(s.tippe(12)?.$2?.id, 'wind');
      expect(s.tippe(22)?.$1, Gegending.echt);
      expect(s.tippe(22), isNull, reason: 'zweimal dasselbe zählt nicht');
      for (final x in const [34.0, 45.0]) {
        expect(s.tippe(x)?.$1, Gegending.echt);
      }
      expect(s.tippe(67)?.$1, Gegending.alle);
      expect((s.geschafft, s.fertig, s.nadel), (true, false, null));
      expect(_lauf(s, 2), [Gegending.geschafft]);
      expect((s.fertig, s.ergebnis.guete), (true, 1));
    });

    test('die Nadel spielt alles der Reihe nach, was vom Band kam, nur noch stumm', () {
      final s = _neu()..spiele(), da = <String, double>{};
      _lauf(s, 9, (t, l) => da[t.id] = l);
      expect(da.keys, ['wind', 'knall', 'klimpern', 'ruf', 'ketten', 'tuer', 'schrei']);
      expect(da['schrei'], greaterThan(0.5));
      expect(s.nadel, isNull);
      final p = _passend(), danach = <String, double>{};
      _lauf(p, 9, (t, l) => danach[t.id] = l);
      expect(danach['schrei'], lessThan(0.001));
      expect(danach['tuer'], 0.45);
    });

    test('Tipps schieben, drehen und zeigen bis zum Ende', () {
      final s = _neu(), da = <Gegending>[];
      for (var i = 0; i < 8 && !s.geschafft; i++) {
        s.tipp();
        da.addAll(_lauf(s, 2));
      }
      expect(da, [Gegending.sitzt, Gegending.echt, Gegending.echt, Gegending.echt, Gegending.alle, Gegending.geschafft]);
      expect((s.tipps, s.irrtum, s.ergebnis.guete), (5, 0, 1));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      await zeigeHandgriff(t, gegentonSzene, groesse: g);
      final p = (t.state(find.byType(Gegenton)) as dynamic).plan as Gegenplan, alles = Offset.zero & p.g;
      final teile = [p.ohr, p.band, p.rest, p.kasten];
      for (final (i, a) in teile.indexed) {
        expect(alles.contains(a.topLeft) && alles.contains(a.bottomRight), isTrue, reason: '$i');
        for (final b in teile.skip(i + 1)) {
          expect(a.deflate(0.01).overlaps(b.deflate(0.01)), isFalse);
        }
      }
      expect(p.kasten.contains(p.regler.centerLeft - const Offset(3, 0)) && p.kasten.contains(p.regler.centerRight + const Offset(3, 0)), isTrue, reason: 'auch die Lautsprecherzeichen');
      expect(p.kasten.contains(p.knopf + Offset(0, p.knopfR)) && !p.regler.contains(p.knopf + Offset(0, p.knopfR)), isTrue);
      for (final r in const [false, true]) {
        expect(p.band.contains(p.pfeil(r).topLeft) && p.band.contains(p.pfeil(r).bottomRight), isTrue);
      }
      expect(math.min(p.rest.height, p.band.height), greaterThan(8));
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, gegentonSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Gegenton)) as dynamic, s = z.spiel as GegentonSpiel, p = z.plan as Gegenplan, u = z.einheit as double;
      final weit = -s.versatz * p.k, f = await t.startGesture(p.band.center * u);
      for (var i = 1; i <= 10; i++) {
        await f.moveBy(Offset(weit / 10, 0) * u);
        await warte(t, 1);
      }
      await f.up();
      await warte(t, 4);
      expect((s.versatz, s.sitzt), (0, false));
      await t.tapAt(Offset(p.regler.left + p.regler.width * (s.lautZiel - GegentonSpiel.leise) / (GegentonSpiel.voll - GegentonSpiel.leise), p.regler.center.dy) * u);
      await warte(t, 6);
      expect(s.sitzt, isTrue);
      for (final x in s.echte.toList()) {
        await t.tapAt(Offset(p.zuX(x.um + x.lang / 2), p.rest.center.dy) * u);
        await warte(t, 8);
      }
      await warte(t, 60);
      expect((s.fertig, s.irrtum), (true, 0));
      await t.tap(find.byKey(const Key('gegenton-fertig')));
      await warte(t, 4);
      expect(fertig.single.guete, 3);
    });
  }

  testWidgets('die Pfeile gehen kurz einen Schritt und gehalten von selbst', (t) async {
    await zeigeHandgriff(t, gegentonSzene);
    final z = t.state(find.byType(Gegenton)) as dynamic, s = z.spiel as GegentonSpiel, p = z.plan as Gegenplan, u = z.einheit as double;
    await t.tapAt(p.pfeil(false).center * u);
    await warte(t, 2);
    expect(s.versatz, 29);
    final f = await t.startGesture(p.pfeil(false).center * u);
    await warte(t, 25);
    await f.up();
    await warte(t, 2);
    expect(s.versatz, inInclusiveRange(8, 16));
    await t.tapAt(p.pfeil(true).center * u);
    await warte(t, 2);
    expect(s.geschoben, 3);
  });

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, gegentonSzene, groesse: const Size(1600, 900));
    final z = t.state(find.byType(Gegenton)) as dynamic, s = z.spiel as GegentonSpiel, p = z.plan as Gegenplan;
    Future<void> hin(Offset ziel, {bool druck = true}) async {
      for (var i = 0; i < 900; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.distance < 1.6) break;
        final k = d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (d.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await warte(t, 1);
        await t.sendKeyUpEvent(k);
      }
      if (druck) await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect((s.versatz, s.tipps), (31, 0), reason: 'der erste Druck zeigt nur den Zeiger');
    await hin(p.pfeil(false).center);
    for (var i = 0; i < 30 && s.versatz != 0; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
    }
    expect(s.versatz, 0);
    for (var i = 0; i < 12 && !s.sitzt; i++) {
      await hin(Offset(p.regler.left + p.regler.width * (s.lautZiel - GegentonSpiel.leise) / (GegentonSpiel.voll - GegentonSpiel.leise), p.regler.center.dy), druck: false);
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
    }
    expect(s.sitzt, isTrue);
    for (final x in s.echte.toList()) {
      await hin(Offset(p.zuX(x.um + x.lang / 2), p.rest.center.dy));
      await warte(t, 6);
    }
    await warte(t, 60);
    expect((s.fertig, s.irrtum), (true, 0));
  });
}
