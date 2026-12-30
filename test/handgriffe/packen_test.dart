import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/packen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/packen.dart';
import 'package:mordakte/handgriffe/packen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    Packding ding(PackSpiel s, String was) => s.dinge.firstWhere((d) => d.was == was);

    test('Formen drehen sich nach rechts, vier Mal ist einmal herum', () {
      final f = Packform.alle['schirm']!;
      expect(f.lagen[0], const [math.Point(0, 0), math.Point(1, 0), math.Point(2, 0), math.Point(3, 0), math.Point(3, 1)]);
      expect(f.lagen[1], const [math.Point(1, 0), math.Point(1, 1), math.Point(1, 2), math.Point(0, 3), math.Point(1, 3)]);
      expect(f.mass(1), (2, 4));
      for (final MapEntry(key: k, value: f) in Packform.alle.entries) {
        expect(f.zeilen.map((z) => z.length).toSet(), hasLength(1), reason: k);
        for (final (d, l) in f.lagen.indexed) {
          final (b, h) = f.mass(d);
          expect(l, hasLength(f.groesse), reason: k);
          expect(l.every((p) => p.x >= 0 && p.y >= 0 && p.x < b && p.y < h), isTrue, reason: '$k $d');
        }
      }
      expect(Packform.alle['tuch']!.verschieden, hasLength(1));
      expect(Packform.alle['zahnbuerste']!.verschieden, hasLength(2));
    });

    test('nichts liegt übereinander, und was einrastet, liegt ganz im Koffer', () {
      final s = PackSpiel(packenSzene), pulli = ding(s, 'pullover'), buerste = ding(s, 'zahnbuerste');
      expect(s.platz(pulli, 0.4, -0.5, 0), (x: 0, y: 0, dreh: 0));
      expect(s.lege(pulli, s.platz(pulli, 0.4, -0.5, 0)), Packereignis.drin);
      expect(s.bei(1, 2), pulli);
      expect(s.passt(buerste, 1, 0, 0), isFalse);
      expect(s.platz(buerste, 1.2, 0, 0), (x: 2, y: 0, dreh: 0), reason: 'Es rückt daneben.');
      expect(s.lege(buerste, s.platz(buerste, -3, 0, 0)), Packereignis.passtNicht);
      expect(buerste.drin, isFalse);
      expect(s.nimm(pulli), Packereignis.genommen);
      expect(s.bei(1, 2), isNull);
    });

    test('was nicht mitsoll, kommt nicht mit, auch wenn Platz ist', () {
      final s = PackSpiel(packenSzene), leuchter = ding(s, 'leuchter');
      expect(s.lege(leuchter, s.platz(leuchter, 0, 0, 0)), Packereignis.nein);
      expect(leuchter.drin, isFalse);
      expect(s.noetig, isNot(contains(leuchter)));
    });

    test('drehen geht im Koffer nur, wo Platz ist', () {
      final s = PackSpiel(packenSzene), buerste = ding(s, 'zahnbuerste'), pulli = ding(s, 'pullover'), schirm = ding(s, 'schirm');
      s.lege(buerste, (x: 0, y: 0, dreh: 1));
      expect(s.drehe(buerste), Packereignis.gedreht);
      expect(buerste.dreh, 2);
      s
        ..lege(buerste, (x: 0, y: 0, dreh: 1))
        ..lege(pulli, (x: 1, y: 0, dreh: 0))
        ..lege(schirm, (x: 0, y: 3, dreh: 2));
      expect(s.drehe(buerste), Packereignis.klemmt);
      expect(buerste.dreh, 1);
    });

    test('Kleines springt in die engste Lücke', () {
      final s = PackSpiel(packenSzene), pulli = ding(s, 'pullover'), apfel = ding(s, 'apfel');
      s
        ..lege(pulli, (x: 1, y: 0, dreh: 0))
        ..hopse(apfel);
      expect((apfel.x, apfel.y), (0, 0));
    });

    test('der Deckel braucht drei Mal', () {
      final s = PackSpiel(packenSzene), wege = s.loese()!;
      expect(s.druecke(), isNull);
      for (final d in s.noetig.where((d) => !d.klein)) {
        s.lege(d, wege[d]);
      }
      final klein = s.noetig.where((d) => d.klein).toList();
      for (final d in klein) {
        expect(s.hopse(d), d == klein.last ? Packereignis.voll : Packereignis.drin);
      }
      expect([s.druecke(), s.druecke(), s.druecke(), s.druecke()], [Packereignis.deckel, Packereignis.deckel, Packereignis.zu, null]);
      final gehoert = <Packereignis>[];
      for (var i = 0; i < 60; i++) {
        s.schritt(0.05, gehoert.add);
      }
      expect(gehoert, [Packereignis.fertig]);
      expect(s.ergebnis.guete, 3);
    });

    test('Tipps räumen auf und kommen immer ans Ziel', () {
      final s = PackSpiel(packenSzene), klein = s.noetig.where((d) => d.klein).toList();
      // Alles Kleine liegt mitten im Weg.
      for (final (i, d) in klein.indexed) {
        s.lege(d, (x: 1 + i % 3, y: 1 + i ~/ 3 * 2, dreh: 0));
      }
      s.lege(ding(s, 'schirm'), (x: 0, y: 2, dreh: 0));
      var n = 0;
      for (; n < 60 && !s.geschafft; n++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
      expect(n, lessThan(20));
      expect(s.ergebnis.guete, 1);
    });
  });

  test('alles liegt frei auf der Decke, in jedem Format', () {
    for (final (g, oben) in const [(Size(57, 123.5), 17.0), (Size(123.5, 57), 14.0), (Size(112, 63), 9.0), (Size(66, 106), 15.0), (Size(84, 84), 12.0)]) {
      for (final (b, h) in const [(5, 4), (5, 5), (7, 6)]) {
        final s = PackSpiel({...packenSzene, 'breite': b, 'hoehe': h}), p = Packplan(Rect.fromLTRB(2, oben, g.width - 2, g.height - 14), g, s), grund = '$g $b×$h';
        expect(p.k, greaterThan(4), reason: grund);
        expect(p.klein, greaterThan(p.k * 0.4), reason: grund);
        expect(p.aussen.left, greaterThan(1), reason: grund);
        expect(p.aussen.right, lessThan(g.width - 1), reason: grund);
        final felder = [
          for (final d in s.dinge)
            for (final f in d.felder)
              (d, Rect.fromCenter(center: p.daheim[d.nr] + Offset(f.x + 0.5 - d.form.mass(d.dreh).$1 / 2, f.y + 0.5 - d.form.mass(d.dreh).$2 / 2) * p.klein, width: p.klein, height: p.klein)),
        ];
        for (final (d, r) in felder) {
          expect(p.tisch.inflate(0.1).contains(r.topLeft) && p.tisch.inflate(0.1).contains(r.bottomRight), isTrue, reason: '$grund ${d.was} $r in ${p.tisch}');
          expect(felder.where((q) => q.$1 != d && q.$2.deflate(p.klein * 0.12).overlaps(r)), isEmpty, reason: '$grund ${d.was}');
        }
      }
    }
  });

  group('mit der Hand', () {
    for (final g in const [Size(390, 844), Size(844, 390)]) {
      testWidgets('ziehen, drehen, antippen und zudrücken ${g.width.toInt()}×${g.height.toInt()}', (t) async {
        HandgriffErgebnis? ende;
        await zeigeHandgriff(t, packenSzene, groesse: g, onFertig: (e) => ende = e);
        await warte(t, 4);
        final z = t.state(find.byType(Packen)) as dynamic, s = z.spiel as PackSpiel, plan = z.plan as Packplan, u = z.einheit as double, wege = s.loese()!;
        Future<void> zieh(Packding d, Offset hin) async {
          final ziel = z.fingerziel(d, hin) as Offset, h = await t.startGesture((z.griffpunkt(d) as Offset) * u);
          await h.moveTo(ziel * u);
          await warte(t, 4);
          await h.up();
          await warte(t, 12);
        }

        final leuchter = s.dinge.firstWhere((d) => d.nein);
        await zieh(leuchter, plan.kasten.center);
        expect(leuchter.drin, isFalse);
        expect(find.text('Viel zu schwer.'), findsOneWidget);
        for (final d in s.noetig.where((d) => !d.klein).toList()) {
          for (var i = 0; i < 4 && d.dreh != wege[d]!.dreh; i++) {
            await t.tapAt((z.griffpunkt(d) as Offset) * u);
            await warte(t, 8);
          }
          await zieh(d, plan.mitte(d, wege[d]!.x, wege[d]!.y, wege[d]!.dreh) + const Offset(1.4, -1.2));
          expect((d.drin, d.x, d.y), (true, wege[d]!.x, wege[d]!.y), reason: d.was);
        }
        for (final d in s.noetig.where((d) => d.klein).toList()) {
          await t.tapAt((z.ort(d) as Offset) * u);
          await warte(t, 3);
        }
        expect(s.voll, isTrue);
        await warte(t, 60);
        for (var i = 0; i < 3; i++) {
          await t.tapAt(plan.kasten.center * u);
          await warte(t, 10);
        }
        expect(s.geschafft, isTrue);
        await warte(t, 60);
        await t.tap(find.byKey(const Key('packen-fertig')));
        await warte(t, 2);
        expect(ende?.geschafft, isTrue);
      });
    }

    testWidgets('mit der Maus dreht das Rad, was man hält, mit den Tasten das R', (t) async {
      await zeigeHandgriff(t, packenSzene, groesse: const Size(1280, 720));
      await warte(t, 4);
      final z = t.state(find.byType(Packen)) as dynamic, s = z.spiel as PackSpiel, u = z.einheit as double, hemd = s.dinge.first;
      final maus = await t.createGesture(kind: PointerDeviceKind.mouse);
      await maus.addPointer(location: (z.ort(hemd) as Offset) * u);
      await maus.moveTo((z.ort(hemd) as Offset) * u);
      await warte(t, 2);
      final vorher = hemd.dreh;
      await t.sendKeyEvent(LogicalKeyboardKey.keyR);
      expect(hemd.dreh, (vorher + 1) % 4);
      await maus.down((z.ort(hemd) as Offset) * u);
      await maus.moveBy(const Offset(60, 20));
      await warte(t, 3);
      await t.sendKeyEvent(LogicalKeyboardKey.keyR);
      expect(hemd.dreh, (vorher + 2) % 4);
      await maus.up();
      await warte(t, 10);
    });
  });
}
