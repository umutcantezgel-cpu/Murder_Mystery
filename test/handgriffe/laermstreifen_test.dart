import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/laermstreifen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/laermstreifen.dart';
import 'package:mordakte/handgriffe/laermstreifen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  void laufe(LaermSpiel s, [double sekunden = 2]) {
    for (var i = 0; i < sekunden * 20; i++) {
      s.schritt(0.05, (_) {});
    }
  }

  void schreibe(LaermSpiel s, Laut l) {
    s.toene(l, 1);
    laufe(s, 1.4);
    expect(s.aktiv, l);
  }

  group('Regeln', () {
    test('jede Form bleibt auf dem Papier und ist zu erkennen', () {
      for (final MapEntry(key: name, value: f) in klangformen.entries) {
        final w = [for (var x = 0.0; x <= 1; x += 0.002) f(x)];
        expect(w.every((v) => v.abs() <= 1.001), isTrue, reason: name);
        expect(w.any((v) => v.abs() > 0.15), isTrue, reason: name);
        expect(f(0).abs(), lessThan(0.05), reason: name);
        expect(f(1).abs(), lessThan(0.06), reason: name);
      }
    });

    test('was da ist, steht auf dem Streifen, und wo das Gerät taub ist, steht nichts', () {
      final s = LaermSpiel(laermstreifenSzene), glocke = s.laute[0], stift = s.laute[2];
      for (var x = 0.1; x < 0.9; x += 0.01) {
        expect(s.wert(glocke.minute - 0.5 + x), closeTo(glocke.wert(x), 0.12));
      }
      expect(s.istTaub(stift.minute), isTrue);
      expect(s.wert(stift.minute), 0);
      expect(s.wert(-4.7).abs(), greaterThan(0.001), reason: 'Sonst zittert die Linie immer ein wenig.');
      expect(s.echoBei(stift, -3), isTrue);
    });

    test('ein Geräusch klingt erst zu Ende, dann gibt es den Zettel', () {
      final s = LaermSpiel(laermstreifenSzene), l = s.laute[0];
      expect(s.stempel(), Laermding.ohneZettel);
      expect(s.toene(l, 0.4), Laermding.klingt);
      laufe(s, 1);
      expect(l.fort, closeTo(0.4, 0.001));
      expect(l.geschrieben, isFalse);
      s.toene(l, 0.8);
      laufe(s, 1);
      expect(l.geschrieben, isTrue);
      expect(s.aktiv, l);
      expect(s.toene(l, 1), isNull);
    });

    test('der Streifen rastet auf vollen Minuten ein', () {
      final s = LaermSpiel(laermstreifenSzene);
      s.ziehe(2.3 - s.rolle);
      s.lasse(0);
      laufe(s);
      expect(s.rolle, 2);
      s.ziehe(100);
      s.lasse(8);
      laufe(s);
      expect(s.rolle, 13);
    });

    test('Stempel und Rotstift gelten nur zur richtigen Zeit', () {
      final s = LaermSpiel(laermstreifenSzene), stift = s.laute[2], glocke = s.laute[0];
      schreibe(s, stift);
      s.rolle = -3;
      expect(s.stempel(), Laermding.echo, reason: 'Dieselbe Form, aber viel zu früh.');
      laufe(s, 1);
      s.rolle = 7;
      expect(s.stempel(), Laermding.nurLinie);
      laufe(s, 1);
      expect(s.rotstift(), Laermding.fehlt);
      expect(stift.erledigt, isTrue);
      laufe(s, 1);
      schreibe(s, glocke);
      s.rolle = 5;
      expect(s.rotstift(), Laermding.andereZeit);
      laufe(s, 1);
      s.rolle = 0;
      expect(s.rotstift(), Laermding.dochDa);
      laufe(s, 1);
      expect(s.stempel(), Laermding.passt);
      expect(s.fehler, 4);
    });

    test('was länger dauert, passt an jeder Stelle davon', () {
      final s = LaermSpiel(laermstreifenSzene), l = s.laute[1];
      schreibe(s, l);
      s.rolle = 3;
      expect(s.stempel(), Laermding.passt);
    });

    test('am Ende sucht man selbst, ab wann nichts mehr kommt', () {
      final s = LaermSpiel(laermstreifenSzene);
      for (final l in s.laute) {
        schreibe(s, l);
        s.rolle = l.minute;
        final was = l.da ? s.stempel() : s.rotstift();
        expect(was, l == s.laute.last ? Laermding.alle : (l.da ? Laermding.passt : Laermding.fehlt));
        laufe(s, 1);
      }
      expect(s.suchtAnfang, isTrue);
      expect(s.geschafft, isFalse);
      s.rolle = 9;
      expect(s.rotstift(), Laermding.schonGlatt);
      laufe(s, 1);
      s.rolle = 1;
      expect(s.rotstift(), Laermding.nochNicht);
      laufe(s, 1);
      s.rolle = 5;
      expect(s.rotstift(), Laermding.taub);
      laufe(s, 4);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('ohne taube Stelle ist nach dem letzten Geräusch Schluss', () {
      final s = LaermSpiel({
        ...laermstreifenSzene,
        'taub': null,
        'laute': [(laermstreifenSzene['laute']! as List).first],
        'echos': const <Object>[],
      });
      schreibe(s, s.laute.single);
      s.rolle = 0;
      expect(s.stempel(), Laermding.alle);
      expect(s.geschafft, isTrue);
    });
  });

  group('Szene', () {
    testWidgets('mit der Maus: läuten, vergleichen, stempeln', (t) async {
      HandgriffErgebnis? fertig;
      await zeigeHandgriff(t, laermstreifenSzene, groesse: const Size(1280, 720), onFertig: (e) => fertig = e);
      final z = t.state(find.byType(Laermstreifen)) as dynamic, s = z.spiel as LaermSpiel, p = z.plan as Laermplan, u = z.einheit as double;
      final glocke = s.laute[0], g = await t.startGesture(p.ding(0) * u, kind: PointerDeviceKind.mouse);
      for (var i = 0; i < 120 && !glocke.geschrieben; i++) {
        await g.moveTo((p.ding(0) + Offset(i.isEven ? 4 : -4, 0)) * u);
        await t.pump(const Duration(milliseconds: 30));
      }
      await g.up();
      await warte(t, 12);
      expect(glocke.geschrieben, isTrue);
      // Den Streifen auf den Zettel ziehen, bis zehn Uhr unter ihm liegt.
      final d = (s.rolle - glocke.minute) * p.minute, zug = await t.startGesture((p.mitte + Offset(-d / 2, 0)) * u, kind: PointerDeviceKind.mouse);
      for (var i = 1; i <= 10; i++) {
        await zug.moveTo((p.mitte + Offset(-d / 2 + d * i / 10, 0)) * u);
        await t.pump(const Duration(milliseconds: 30));
      }
      await warte(t, 4);
      await zug.up();
      await warte(t, 20);
      expect(s.rolle, glocke.minute);
      await t.tapAt(p.stempel * u, kind: PointerDeviceKind.mouse);
      await warte(t, 30);
      expect(glocke.erledigt, isTrue);
      expect(find.text('Der große Bogen.'), findsOneWidget);
      expect(fertig, isNull);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('der Bleistift fällt nur, wenn man ihn hochhebt', (t) async {
      await zeigeHandgriff(t, laermstreifenSzene, groesse: const Size(390, 844), onFertig: (_) {});
      final z = t.state(find.byType(Laermstreifen)) as dynamic, s = z.spiel as LaermSpiel, p = z.plan as Laermplan, u = z.einheit as double, stift = s.laute[2];
      await t.tapAt(p.ding(2) * u);
      await warte(t, 20);
      expect(stift.fort, 0);
      expect(find.text('Hochheben und loslassen.'), findsOneWidget);
      final g = await t.startGesture(p.ding(2) * u);
      await g.moveTo((p.ding(2) - Offset(0, 8 * p.m)) * u);
      await warte(t, 4);
      expect(stift.ziel, 0);
      await g.up();
      await warte(t, 40);
      expect(stift.geschrieben, isTrue);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('halten und klopfen', (t) async {
      await zeigeHandgriff(t, laermstreifenSzene, groesse: const Size(844, 390), onFertig: (_) {});
      final z = t.state(find.byType(Laermstreifen)) as dynamic, s = z.spiel as LaermSpiel, p = z.plan as Laermplan, u = z.einheit as double;
      final g = await t.startGesture(p.ding(3) * u);
      await warte(t, 10);
      expect(s.laute[3].fort, inExclusiveRange(0.2, 0.9));
      await warte(t, 24);
      expect(s.laute[3].geschrieben, isTrue);
      await g.up();
      for (var i = 0; i < 3; i++) {
        await t.tapAt(p.ding(4) * u);
        await warte(t, 6);
      }
      await warte(t, 20);
      expect(s.laute[4].geschrieben, isTrue);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('mit den Tasten den Streifen eine Minute weiter', (t) async {
      await zeigeHandgriff(t, laermstreifenSzene, groesse: const Size(1280, 720), onFertig: (_) {});
      final s = (t.state(find.byType(Laermstreifen)) as dynamic).spiel as LaermSpiel, vorher = s.rolle;
      await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await warte(t, 30);
      expect(s.rolle, vorher + 1);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('nur mit Tipps bis zum Ende', (t) async {
      HandgriffErgebnis? fertig;
      await zeigeHandgriff(t, laermstreifenSzene, groesse: const Size(390, 844), onFertig: (e) => fertig = e);
      final s = (t.state(find.byType(Laermstreifen)) as dynamic).spiel as LaermSpiel;
      await t.tap(find.text('Tipp'));
      await warte(t, 4);
      expect(find.text('Hin und her schütteln.'), findsOneWidget);
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        await warte(t, 34);
      }
      expect(s.geschafft, isTrue);
      await warte(t, 120);
      await t.tap(find.byKey(const Key('laermstreifen-fertig')));
      await t.pump();
      expect(fertig?.geschafft, isTrue);
      await t.pumpWidget(const SizedBox());
    });
  });
}
