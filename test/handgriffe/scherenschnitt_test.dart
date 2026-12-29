import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/scherenschnitt.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/scherenmotive.dart';
import 'package:mordakte/handgriffe/scherenschnitt.dart';
import 'package:mordakte/handgriffe/scherenschnitt_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <Scherending>[];
  ScherenSpiel neu([Map<String, Object?>? szene]) {
    gehoert.clear();
    return ScherenSpiel(szene ?? const {'motiv': 'katze'});
  }

  /// Fährt mit der Schere bis [bis] (Anteil der Linie), [daneben] Einheiten weiter außen.
  void schneide(ScherenSpiel s, double bis, {double daneben = 0}) {
    final n = s.umriss.length;
    for (var i = 0; i < 4000 && s.weg < s.lang * bis - 0.01 && !s.geschafft; i++) {
      final j = math.min((s.weg / ScherenSpiel.je).floor() + 6 + i % 5, n) % n;
      s
        ..fuehre(s.umriss[j] + s.normale[j] * daneben)
        ..schritt(0.03, gehoert.add);
    }
  }

  group('Regeln', () {
    test('jeder Umriss ist geschlossen, liegt im Feld und kreuzt sich nicht', () {
      for (final MapEntry(key: id, value: m) in Scherenmotiv.alle.entries) {
        final u = m.umriss(2);
        expect(u.length, inInclusiveRange(120, 330), reason: id);
        for (final o in u) {
          expect(o.dx > -3 && o.dx < 103 && o.dy > -1 && o.dy < 127, isTrue, reason: '$id $o');
        }
        // Im Uhrzeigersinn, sonst zeigt außen nach innen.
        var flaeche = 0.0;
        for (var i = 0; i < u.length; i++) {
          final a = u[i], b = u[(i + 1) % u.length];
          flaeche += a.dx * b.dy - b.dx * a.dy;
        }
        for (var i = 0; i < u.length; i++) {
          for (var j = i + 2; j < u.length; j++) {
            if (i == 0 && j == u.length - 1) continue;
            final a = u[i], b = u[(i + 1) % u.length], c = u[j], d = u[(j + 1) % u.length];
            double kreuz(Offset p, Offset q, Offset r) => (q.dx - p.dx) * (r.dy - p.dy) - (q.dy - p.dy) * (r.dx - p.dx);
            expect(kreuz(a, b, c) * kreuz(a, b, d) < 0 && kreuz(c, d, a) * kreuz(c, d, b) < 0, isFalse, reason: '$id kreuzt sich bei $a und $c');
          }
        }
        expect(flaeche.abs(), greaterThan(3000), reason: id);
      }
    });

    test('in einem Zug herum, ohne Absetzen', () {
      final s = neu();
      expect(s.setzeAn(const Offset(200, 200)), isFalse);
      expect(s.setzeAn(s.schere), isTrue);
      schneide(s, 1);
      expect(s.geschafft, isTrue);
      expect(gehoert.where((x) => x == Scherending.schnipp).length, greaterThan(15));
      expect(gehoert.last, Scherending.heraus);
      expect(s.absaetze, isEmpty);
      expect(s.zittern, lessThan(1));
      expect(s.ergebnis.guete, 3);
    });

    test('wer absetzt oder danebenliegt, sieht es am Papier', () {
      final s = neu()..setzeAn(Scherenmotiv.alle['katze']!.umriss(1).first);
      expect(s.hebe(), isNull, reason: 'Noch nichts geschnitten.');
      s.setzeAn(s.schere);
      schneide(s, 0.3, daneben: 9);
      expect(s.hebe(), Scherending.abgesetzt);
      expect(s.hebe(), isNull);
      s.setzeAn(s.schere);
      schneide(s, 0.6, daneben: -9);
      expect(s.hebe(), Scherending.abgesetzt);
      s.setzeAn(s.schere);
      schneide(s, 1);
      expect(s.geschafft, isTrue);
      expect(s.absaetze.length, 2);
      expect(s.abweichung.every((x) => x.abs() <= ScherenSpiel.spiel), isTrue);
      expect(s.zittern, greaterThan(1.3));
      expect(s.ergebnis.guete, 2);
    });

    test('niemand kürzt ab', () {
      final s = neu()..setzeAn(Scherenmotiv.alle['katze']!.umriss(1).first);
      for (var i = 0; i < 200; i++) {
        s
          ..fuehre(s.umriss[s.umriss.length ~/ 2])
          ..schritt(0.03, gehoert.add);
      }
      expect(s.weg, lessThan(s.lang * 0.3));
    });

    test('auf dem Foto zählt man von links', () {
      final s = neu(scherenschnittSzene);
      expect(s.namen, ['Gerda', 'Ilse', 'ich', 'Traudl', '', 'Rosi', 'Annegret']);
      expect(s.zaehle(4), Scherending.falschherum);
      expect([for (var i = 0; i < 7; i++) s.zaehle(i)], [for (var i = 0; i < 4; i++) Scherending.schild, Scherending.loch, Scherending.schild, Scherending.gezaehlt]);
      expect(s.phase, Scherenphase.schnitt);
      expect(s.zaehle(0), isNull);
    });

    test('nur mit Tipps kommt man durch', () {
      final s = neu(scherenschnittSzene);
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        for (var k = 0; k < 80; k++) {
          s.schritt(0.05, gehoert.add);
        }
      }
      expect(s.geschafft, isTrue);
      expect(s.absaetze, isEmpty);
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, scherenschnittSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Scherenschnitt)) as dynamic, s = z.spiel as ScherenSpiel, p = z.plan as Scherenplan, u = z.einheit as double;
      expect(find.text('Von links nach rechts.'), findsOneWidget);
      expect(p.foto.overlaps(p.rueck), isFalse);
      for (var i = 0; i < 7; i++) {
        await t.tapAt(p.sitz[i] * u);
        await warte(t, 2);
        if (i == 4) expect(find.text('Hier fehlt jemand.'), findsOneWidget);
      }
      expect(s.phase, Scherenphase.schnitt);
      for (var i = 0; i < 300 && find.text('Jetzt du.').evaluate().isEmpty; i++) {
        await warte(t, 1);
      }
      for (var i = 0; i < 300 && find.text('Jetzt du.').evaluate().isNotEmpty; i++) {
        await warte(t, 2);
      }
      await warte(t, 24);
      final n = s.umriss.length;
      for (final bis in [n ~/ 2, n + 6]) {
        final g = await t.startGesture(p.zu(s.schere) * u);
        for (var i = s.weg.floor(); i <= bis && !s.geschafft; i += 3) {
          await g.moveTo(p.zu(s.umriss[i % n]) * u);
          await warte(t, 2);
        }
        await g.up();
        await warte(t, 2);
        if (!s.geschafft) expect(find.text('Das sieht man.'), findsOneWidget);
      }
      expect(s.geschafft, isTrue);
      expect(s.absaetze.length, 1);
      expect(find.text('Mit Kerben.'), findsOneWidget);
      await warte(t, 90);
      await t.tap(find.byKey(const Key('scherenschnitt-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }
}
