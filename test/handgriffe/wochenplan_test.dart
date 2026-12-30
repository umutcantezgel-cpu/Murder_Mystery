import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/wochenplan.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/wochenplan.dart';
import 'package:mordakte/handgriffe/wochenplan_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  void reib(WochenplanSpiel s, Plantag t) {
    final z = WochenplanSpiel.zacken(t);
    for (var i = 1; i < z.length; i++) {
      s.reibe(z[i - 1], z[i]);
    }
  }

  group('Regeln', () {
    test('der Plan geht über den Jahreswechsel, sonntags und an Feiertagen ist niemand da', () {
      final s = WochenplanSpiel(wochenplanSzene);
      expect(s.tage, hasLength(28));
      expect(s.wochen, 4);
      expect([for (final t in s.tage.skip(14).take(7)) t.wer], ['Immel', 'Immel', 'Immel', 'Immel', null, 'Immel', null]);
      expect((s.tag('1-1').x, s.tag('1-1').y, s.tag('1-1').wer), (4, 2, null));
      expect(s.tag('1-10').wer, isNull);
      expect(s.tage.where((t) => t.stern), hasLength(10));
      expect(s.loesung.schluessel, '12-21');
    });

    test('was darunter lag, streicht alles davor, was darüber lag, alles danach', () {
      final s = WochenplanSpiel(wochenplanSzene);
      expect(s.moeglich, hasLength(6 + 4 + 5 + 6));
      s.nimm(0);
      expect(s.lege(s.tag('12-19')), Planding.falsch);
      expect(s.hand, 0, reason: 'Man hat es noch in der Hand.');
      expect(s.lege(s.tag('12-20')), Planding.liegt);
      expect(s.tippe(s.tag('12-19')), Planding.vorbei);
      s.nimm(1);
      expect(s.lege(s.tag('12-31')), Planding.alleliegen);
      expect([for (final t in s.moeglich) t.zahl], [21, 22, 23, 24, 28, 29, 30, 31]);
      expect(s.tippe(s.tag('12-25')), Planding.niemand);
      expect(s.fehler, 1);
    });

    test('erst reiben, dann wissen', () {
      final s = WochenplanSpiel(wochenplanSzene), tag = s.tag('12-21');
      expect(s.tippe(tag), Planding.reibt, reason: 'Der erste Tipp ruft den Bleistift.');
      reib(s, tag);
      expect(tag.gerieben, isTrue);
      expect(s.tag('12-22').gerieben, isFalse);
      expect(s.tippe(tag), Planding.erst);
      s
        ..nimm(0)
        ..lege(s.tag('12-20'))
        ..nimm(1)
        ..lege(s.tag('12-31'));
      expect(s.tippe(tag), Planding.offen);
      // Ein langer Strich in Zacken über die ganze Woche.
      final was = <Planding>[];
      for (final y in [1, 2]) {
        for (var i = 1; i < 34; i++) {
          was.addAll(s.reibe(Offset((i - 1) * 0.12, y + (i.isOdd ? 0.25 : 0.75)), Offset(i * 0.12, y + (i.isOdd ? 0.75 : 0.25))).map((x) => x.$1));
        }
      }
      expect(was.where((x) => x == Planding.stern), hasLength(7));
      expect(was.last, Planding.letzter);
      expect(s.tippe(s.tag('12-23')), Planding.besternt);
      expect(s.tippe(tag), Planding.geschafft);
      final danach = <Planding>[];
      for (var i = 0; i < 40; i++) {
        s.schritt(0.05, danach.add);
      }
      expect(danach, [Planding.fertig]);
      expect(s.ergebnis.guete, 3);
    });

    test('nur die Tage von einer bestimmten Person', () {
      final s = WochenplanSpiel({...wochenplanSzene, 'wer': 'Dombrowsky', 'sterne': ['1-5:1-9'], 'funde': const <Object?>[]});
      expect(s.tippe(s.tag('12-21')), Planding.andere);
      expect(s.loesung.schluessel, '1-4');
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, wochenplanSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Wochenplan)) as dynamic, s = z.spiel as WochenplanSpiel, p = z.plan as Wochenbogen, u = z.einheit as double;
      expect(p.zelle.width * u, greaterThan(40), reason: 'Ein Tag ist groß genug für einen Finger.');
      expect(p.zelle.height * u, greaterThan(36));
      expect(p.netz.bottom, lessThanOrEqualTo(p.blatt.bottom));
      // Der erste wird gezogen, einmal falsch, einmal richtig.
      for (final ziel in ['12-24', '12-20']) {
        final f = await t.startGesture(p.ort(0) * u);
        await f.moveTo(Offset.lerp(p.ort(0), p.kasten(s.tag(ziel)).center, 0.5)! * u);
        await warte(t, 1);
        await f.moveTo(p.kasten(s.tag(ziel)).center * u);
        await warte(t, 1);
        await f.up();
        await warte(t, 4);
      }
      expect(s.fehler, 1);
      expect(s.funde.first.liegt, isTrue);
      // Der zweite wird angetippt und dann der Tag.
      await t.tapAt(p.ort(1) * u);
      await warte(t, 2);
      expect(s.hand, 1);
      expect(find.text('Die sind von Silvester.'), findsOneWidget);
      await t.tapAt(p.kasten(s.tag('12-31')).center * u);
      await warte(t, 20);
      expect(s.alleLiegen, isTrue);
      // Eine Woche mit dem Bleistift, die andere mit einzelnen Tipps.
      final a = p.kasten(s.tag('12-21')), f = await t.startGesture((a.topLeft + Offset(a.width * 0.1, a.height * 0.2)) * u);
      for (var i = 1; i < 19; i++) {
        await f.moveTo((a.topLeft + Offset(a.width * (0.1 + 0.22 * i), a.height * (i.isEven ? 0.2 : 0.8))) * u);
        await warte(t, 1);
      }
      await f.up();
      await warte(t, 60);
      expect([for (final d in [21, 22, 23, 24]) s.tag('12-$d').gerieben], everyElement(isTrue));
      for (final d in [28, 29, 30, 31]) {
        await t.tapAt(p.kasten(s.tag('12-$d')).center * u);
        await warte(t, 16);
        expect(s.tag('12-$d').gerieben, isTrue);
      }
      expect(s.letzter, isTrue);
      await t.tapAt(p.kasten(s.tag('12-21')).center * u);
      await warte(t, 50);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('wochenplan-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, wochenplanSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Wochenplan)) as dynamic, s = z.spiel as WochenplanSpiel, p = z.plan as Wochenbogen;
    Future<void> druecke(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await warte(t, 3);
    }

    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, d) in [(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, 0), (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, 1)]) {
        double fehlt() => d == 0 ? ziel.dx - (z.zeiger as Offset).dx : ziel.dy - (z.zeiger as Offset).dy;
        if (fehlt().abs() < 1.5) continue;
        final k = fehlt() < 0 ? minus : plus, war = fehlt().sign;
        await t.sendKeyDownEvent(k);
        for (var i = 0; i < 80 && fehlt().sign == war && fehlt().abs() > 1.2; i++) {
          await warte(t, 1);
        }
        await t.sendKeyUpEvent(k);
      }
    }

    for (var i = 0; i < 2; i++) {
      if (i > 0) await hin(p.ort(i));
      await druecke(LogicalKeyboardKey.enter);
      expect(s.hand, i, reason: 'Beim ersten Druck steht der Zeiger schon richtig.');
      await hin(p.kasten(s.funde[i].tag).center);
      await druecke(LogicalKeyboardKey.enter);
      expect(s.funde[i].liegt, isTrue);
    }
    for (final t0 in s.offen.toList()) {
      await hin(p.kasten(t0).center);
      await druecke(LogicalKeyboardKey.enter);
      await warte(t, 16);
    }
    expect(s.letzter, isTrue);
    await hin(p.kasten(s.loesung).center);
    await druecke(LogicalKeyboardKey.enter);
    expect(s.geschafft, isTrue);
  });

  testWidgets('nur mit Tipps geht es auch', (t) async {
    await zeigeHandgriff(t, wochenplanSzene, onFertig: (_) {});
    final z = t.state(find.byType(Wochenplan)) as dynamic, s = z.spiel as WochenplanSpiel;
    // Nach fünf Tipps fragt das Spiel, ob es übernehmen soll. Hier zählt, was der Tipp selbst kann.
    for (var i = 0; i < 5; i++) {
      await t.tap(find.text('Tipp'));
      await warte(t, 60);
    }
    expect(s.alleLiegen, isTrue);
    expect(s.tag('12-22').gerieben, isTrue);
  });
}
