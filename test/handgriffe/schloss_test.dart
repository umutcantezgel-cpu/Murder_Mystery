import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/dietrich.dart';
import 'package:mordakte/handgriffe/dietrich_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/tresor_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Dietrich', () {
    /// Hebt Stift [i] bis knapp über seine Höhe und lässt los.
    void setze(DietrichSpiel s, int i) {
      s.unter(i);
      expect(s.hebe((s.stifte[i].soll + 0.2) / 0.55), Stiftereignis.klick);
      expect(s.lasse(), isTrue);
    }

    test('Nur der klemmende Stift rastet ein, die Reihenfolge ist fest', () {
      final s = DietrichSpiel(schlossSzene);
      expect(DietrichSpiel(schlossSzene).folge, s.folge);
      s.unter(s.folge[1]);
      expect(s.hebe(5), Stiftereignis.locker);
      expect(s.lasse(), isFalse);
      s.unter(s.folge[0]);
      expect(s.hebe(5), Stiftereignis.klemmt);
      expect(s.lasse(), isFalse, reason: 'Vor dem Klick bleibt er nicht oben.');
      for (final i in s.folge) {
        setze(s, i);
      }
      expect(s.offen, isTrue);
      expect(s.ergebnis.guete, 3);
      expect(s.ergebnis.gefunden, {'kammer_offen'});
    });

    test('Zu weit gedrückt fällt der letzte Stift, der Rest bleibt', () {
      final s = DietrichSpiel(schlossSzene);
      setze(s, s.folge[0]);
      setze(s, s.folge[1]);
      s.unter(s.folge[2]);
      expect(s.hebe(20), Stiftereignis.zuWeit);
      expect(s.lasse(), isFalse);
      expect(s.gesetzt, 1);
      expect(s.klemmt, s.folge[1]);
      while (s.feder(0.05, haelt: false)) {}
      expect(s.stifte.every((x) => x.hub == 0), isTrue);
    });

    testWidgets('Mit dem Finger bis zur offenen Tür', (t) async {
      HandgriffErgebnis? e;
      await zeigeHandgriff(t, schlossSzene, onFertig: (x) => e = x);
      final s = DietrichSpiel(schlossSzene);
      final (frei, u) = freieFlaeche(t);
      final m = Schlossmasse(frei, s.stifte.length);
      for (final i in s.folge) {
        final o = m.nachWelt(Offset(m.x(i), 36)) * u, g = await t.startGesture(o);
        for (var k = 1; k <= 10; k++) {
          await g.moveTo(o - Offset(0, (s.stifte[i].soll + 0.3) / 0.55 * m.mass * u * k / 10));
          await t.pump(const Duration(milliseconds: 30));
        }
        await g.up();
        await warte(t, 2);
      }
      await warte(t, 60);
      await t.tap(find.text('Weiter'));
      expect(e?.geschafft, isTrue);
      expect(e?.guete, 3);
    });
  });

  group('Tresor', () {
    double dreheBis(TresorSpiel s, int ziel, {required bool rechts}) {
      var laut = 0.0;
      while (s.marke != ziel) {
        laut = s.drehe(rechts ? 1 : -1) ?? 0;
        s.takt(0.1);
      }
      return laut;
    }

    test('Laut klickt es nur an der richtigen Stelle und in der richtigen Richtung', () {
      final s = TresorSpiel(tresorSzene);
      expect(dreheBis(s, 80, rechts: true), lessThan(0.6));
      expect(s.nimm(), isFalse);
      expect(dreheBis(s, 72, rechts: true), 1);
      s.drehe(3);
      expect(dreheBis(s, 72, rechts: false), lessThan(0.6), reason: 'falsch herum bleibt es still');
      expect(s.nimm(), isTrue);
      expect(dreheBis(s, 18, rechts: false), 1);
      expect(s.nimm(), isTrue);
      expect(dreheBis(s, 45, rechts: true), 1);
      expect(s.nimm(), isTrue);
      expect(s.offen, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('Zu schnell gedreht hört man nichts', () {
      final s = TresorSpiel(tresorSzene);
      var laut = 0.0;
      for (var i = 0; i < 40; i++) {
        final l = s.drehe(4) ?? 0;
        if (i > 3 && l > laut) laut = l;
        s.takt(0.033);
      }
      expect(s.zuSchnell, isTrue);
      expect(laut, lessThan(1));
    });

    test('Eine bekannte Folge wird erst am Ende geprüft, auch mit Buchstaben', () {
      final s = TresorSpiel(const {
        'gehoer': false,
        'buchstaben': true,
        'folge': ['M', 'A', 'I'],
      });
      expect(s.zeige(s.folge.first), 'M');
      for (final m in const [12, 3, 8]) {
        dreheBis(s, m, rechts: true);
        s.nimm();
      }
      expect(s.genommen, isEmpty, reason: 'falsch, also von vorn');
      for (final m in s.folge) {
        dreheBis(s, m, rechts: true);
        expect(s.nimm(), isTrue);
      }
      expect(s.offen, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    testWidgets('Mit Tasten bis zur offenen Tür', (t) async {
      HandgriffErgebnis? e;
      await zeigeHandgriff(t, tresorSzene, onFertig: (x) => e = x);
      Future<void> dreh(int um) async {
        for (var i = 0; i < um.abs(); i++) {
          await t.sendKeyEvent(um > 0 ? LogicalKeyboardKey.pageDown : LogicalKeyboardKey.pageUp);
          await t.pump(const Duration(milliseconds: 50));
        }
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await warte(t, 2);
      }

      // Pfeile: Jeder Druck ist genau eine Marke, auch schnell hintereinander.
      for (var i = 0; i < 28; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        if (i.isEven) await t.pump(const Duration(milliseconds: 30));
      }
      await dreh(0);
      await dreh(-46);
      await dreh(73);
      await warte(t, 60);
      await t.tap(find.text('Weiter'));
      expect(e?.geschafft, isTrue);
    });
  });
}
