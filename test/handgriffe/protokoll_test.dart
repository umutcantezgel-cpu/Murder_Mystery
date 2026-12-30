import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/protokoll.dart';
import 'package:mordakte/handgriffe/protokoll.dart';
import 'package:mordakte/handgriffe/protokoll_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    ProtokollSpiel neu() => ProtokollSpiel(protokollSzene);

    /// Tippt den laufenden Satz zu Ende und zählt, was dabei geschah.
    Map<Tippding, int> tippe(ProtokollSpiel s, {double takt = 0.09, int hand = 0}) {
      final was = <Tippding, int>{};
      void merke(Tippding? d) => d == null ? null : was[d] = (was[d] ?? 0) + 1;
      var her = 0.0;
      for (var i = 0; i < 9000 && s.laeuft; i++) {
        her += 1 / 60;
        if (s.klemmt > 0) {
          merke(s.loese());
        } else if (s.trocken) {
          merke(s.drehe(0.8));
        } else if (s.amRand) {
          merke(s.schiebe(3));
        } else if (s.wartetPunkt) {
          s.haelt && s.kraft >= 0.9 ? merke(s.schlagZu()) : s.holAus();
        } else if (her >= takt) {
          her = 0;
          merke(s.schlag(hand == 0 ? s.naechste : hand));
        }
        merke(s.schritt(1 / 60));
      }
      return was;
    }

    test('beim Umbruch geht kein Wort verloren, und keine Zeile ist zu lang', () {
      for (final s in neu().saetze) {
        expect(s.zeilen.join(' '), s.text);
        expect(s.zeilen.every((z) => z.length <= ProtokollSpiel.spalten), isTrue);
      }
    });

    test('im Wechsel getippt verhakt nichts, es klingelt vor dem Rand, und das Band wird einmal müde', () {
      final s = neu();
      final alles = <Tippding, int>{};
      for (var i = 0; i < s.saetze.length; i++) {
        expect(s.nimm(i), Tippding.beginnt);
        tippe(s).forEach((k, v) => alles[k] = (alles[k] ?? 0) + v);
      }
      expect(s.geschafft, isTrue);
      expect(alles[Tippding.klemmt], isNull);
      final raender = s.saetze.fold(0, (n, x) => n + x.zeilen.length - 1);
      expect(alles[Tippding.klingelt], raender);
      expect(alles[Tippding.zurueck], raender);
      expect(alles[Tippding.trocken], 1);
      expect(alles[Tippding.voll], 1);
      expect(s.ergebnis.guete, 3);
      for (final (i, x) in s.saetze.indexed) {
        for (final (k, z) in x.zeilen.indexed) {
          for (var n = 0; n < z.length; n++) {
            expect(s.tinte[i][k][n], greaterThan(0.2), reason: '„${z[n]}“ in „$z“ steht da und ist zu lesen');
          }
        }
      }
    });

    test('mit einer Hand geht es auch, nur nicht so schnell', () {
      expect(tippe(neu()..nimm(0), hand: -1, takt: 0.22)[Tippding.klemmt], isNull);
      final s = neu()..nimm(0);
      expect(tippe(s, hand: -1, takt: 0.1)[Tippding.klemmt], greaterThan(3));
      expect(s.nummer, 1);
    });

    test('beide Hände zugleich verhaken sich', () {
      final s = neu()..nimm(0);
      expect(s.schlag(-1), Tippding.tippt);
      expect(s.schlag(1), Tippding.klemmt);
      expect(s.schlag(-1), Tippding.haengt);
      expect(s.loese(), Tippding.loest);
      expect(s.loese(), Tippding.frei);
      expect(s.schlag(1), Tippding.tippt);
    });

    test('was noch nicht dran ist, wird nicht getippt', () {
      final s = neu();
      expect(s.nimm(3), Tippding.frueh);
      expect(s.laeuft, isFalse);
    });

    test('ein zarter Punkt zählt nicht', () {
      final s = neu();
      for (var i = 0; i < s.saetze.length - 1; i++) {
        s.nimm(i);
        tippe(s);
      }
      s.nimm(s.saetze.length - 1);
      for (var i = 0; i < 400 && !s.wartetPunkt; i++) {
        if (i % 8 == 0) s.schlag(s.naechste);
        s.schritt(1 / 60);
      }
      expect(s.wartetPunkt, isTrue);
      s.holAus();
      s.schritt(0.05);
      expect(s.schlagZu(), Tippding.zart);
      expect(s.geschafft, isFalse);
      s.holAus();
      for (var i = 0; i < 60; i++) {
        s.schritt(1 / 60);
      }
      expect(s.schlagZu(), Tippding.fertig);
      expect(s.geschafft, isTrue);
    });

    test('nach einem Tipp holt es selbst zum Punkt aus, auch wenn dabei eine Taste losgelassen wird', () {
      final s = neu()
        ..nimm(0)
        ..tipp();
      for (var i = 0; i < 4000 && s.laeuft; i++) {
        s
          ..schritt(1 / 60)
          ..schlagZu();
      }
      expect((s.nummer, s.zarte), (1, 0));
    });

    test('mit Tipps allein kommt man auch bis zum Ende', () {
      final s = neu();
      for (var i = 0; i < 20000 && !s.geschafft; i++) {
        if (i % 60 == 0) s.tipp();
        s.schritt(1 / 30);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('hoch', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(320, 568)), ('tablet', Size(768, 1024)), ('pc', Size(1440, 810))]) {
    testWidgets('mit zwei Daumen: $name', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, protokollSzene, groesse: groesse, onFertig: (_) => fertig++);
      final z = t.state(find.byType(Protokolltippen)) as dynamic, s = z.spiel as ProtokollSpiel, p = z.plan as Protokollplan, u = z.einheit as double;
      final schirm = (Offset.zero & groesse).inflate(1);
      for (var i = 0; i < 33; i++) {
        expect(schirm.contains(p.taste(i == 32 ? 0 : i) * u), isTrue, reason: 'Taste $i');
      }
      for (var i = 0; i < s.saetze.length; i++) {
        await t.tapAt(p.ort(s.stapel.indexOf(i)) * u);
        await t.pump(const Duration(milliseconds: 50));
        expect(s.laeuft, isTrue, reason: 'Satz $i');
        TestGesture? liegt;
        for (var k = 0; k < 900 && s.laeuft; k++) {
          if (s.wartetPunkt) {
            await liegt?.up();
            liegt = null;
            final g = await t.startGesture(p.taste(30) * u);
            await warte(t, 20);
            await g.up();
          } else if (s.trocken || s.amRand) {
            await liegt?.up();
            liegt = null;
            await t.tapAt((s.trocken ? p.spule : Offset(p.x, p.walze - 8 * p.k)) * u);
          } else if (s.tippt) {
            // Der andere Daumen liegt noch, wenn der nächste kommt.
            final g = await t.startGesture(Offset(p.x + s.naechste * 14 * p.k, p.walze + 34 * p.k) * u);
            await t.pump(const Duration(milliseconds: 50));
            await liegt?.up();
            liegt = g;
          }
          await t.pump(const Duration(milliseconds: 50));
        }
        await liegt?.up();
        await warte(t, 6);
        expect(s.verhakt, 0);
        expect(s.nummer, i + 1);
      }
      expect(s.geschafft, isTrue);
      await warte(t, 80);
      await t.tap(find.byKey(const Key('protokoll-fertig')));
      await t.pump();
      expect(fertig, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  }

  testWidgets('auf einer richtigen Tastatur darf man wirklich tippen', (t) async {
    await zeigeHandgriff(t, protokollSzene, groesse: const Size(1440, 810));
    final z = t.state(find.byType(Protokolltippen)) as dynamic, s = z.spiel as ProtokollSpiel, p = z.plan as Protokollplan, u = z.einheit as double;
    await t.tapAt(p.ort(s.stapel.indexOf(0)) * u);
    await warte(t, 4);
    await t.sendKeyEvent(LogicalKeyboardKey.keyD, character: 'd');
    await warte(t, 2);
    expect(s.zeichen, 3);
    // Auch T und F sind hier Buchstaben und nicht Tipp und Fertig.
    await t.sendKeyEvent(LogicalKeyboardKey.keyT, character: 't');
    await warte(t, 4);
    await t.sendKeyEvent(LogicalKeyboardKey.keyL, character: 'l');
    await warte(t, 2);
    expect(s.tipps, 0);
    expect(s.verhakt, 0);
    expect(s.zeichen, greaterThan(8));
    for (var i = 0; i < 200 && s.laeuft; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 2);
    }
    expect(s.nummer, 1, reason: 'eine einzige Taste genügt auch');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 9));
  });
}
