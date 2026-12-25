import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/dienst.dart';
import 'package:mordakte/handgriffe/dienst.dart';
import 'package:mordakte/handgriffe/dienst_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

const dt = 1 / 60;

/// Lässt die Zeit laufen und sagt, was dabei geschah.
List<Dienstding> laufe(DienstSpiel s, double sekunden) => [
  for (var t = 0.0; t < sekunden; t += dt) ?s.schritt(dt),
];

/// Trägt etwas in [n] Schritten hinüber.
List<Dienstding> trage(DienstSpiel s, Traegt g, int n) {
  final da = <Dienstding>[?s.druecke(g.von)];
  for (var i = 1; i <= n; i++) {
    if (s.bewege(Offset.lerp(g.von, g.nach, i / n)!) case final d?) da.add(d);
    if (s.schritt(dt) case final d?) da.add(d);
  }
  s.lasse();
  return da;
}

/// Tut mit den Händen, was gerade dran ist.
List<Dienstding> tu(DienstSpiel s) {
  final g = s.griff, da = <Dienstding>[];
  switch (g) {
    case Traegt(:final leise):
      return trage(s, g, leise ? 180 : 40);
    case Reibt(:final wo):
      s.druecke(wo.center);
      for (var i = 0; i < 200 && s.griff == g && s.phase == Dienstphase.tun; i++) {
        if (s.bewege(wo.center + Offset(i.isEven ? 3 : -3, 0)) case final d?) da.add(d);
      }
      s.lasse();
    case Klopft(:final wo, :final mal):
      for (var i = 0; i < mal; i++) {
        if (s.druecke(wo.center) case final d?) da.add(d);
        s.lasse();
        laufe(s, 0.4);
      }
    case Wartet(:final sekunden):
      s.druecke(const Offset(30, 28));
      da.addAll(laufe(s, sekunden + 0.1));
      s.lasse();
    case Weckt(:final von, :final ziele):
      s.druecke(von);
      for (final z in ziele) {
        if (s.bewege(z) case final d?) da.add(d);
      }
      s.lasse();
  }
  return da;
}

void main() {
  DienstSpiel neu() => DienstSpiel(dienstSzene);

  /// Erledigt Zeile für Zeile, bis [n] dran ist.
  DienstSpiel bis(int n) {
    final s = neu();
    while (s.nummer < n) {
      expect(s.nimm(s.nummer), Dienstding.los);
      while (s.phase == Dienstphase.tun) {
        expect(tu(s), isNotEmpty, reason: '${s.motiv} ${s.griffnummer}');
      }
      laufe(s, DienstSpiel.schauzeit + 0.1);
    }
    return s;
  }

  test('die Zeilen liegen durcheinander, und keine der ersten beiden steht schon richtig', () {
    final s = neu();
    expect([...s.stapel]..sort(), [0, 1, 2, 3, 4, 5, 6, 7]);
    expect(s.stapel, isNot([0, 1, 2, 3, 4, 5, 6, 7]));
    expect(s.stapel, neu().stapel, reason: 'für alle gleich');
  });

  test('wer der Uhr folgt und alles selbst tut, kommt mit vollen Sternen ans Ende', () {
    final s = bis(8);
    expect(s.geschafft, isTrue);
    laufe(s, DienstSpiel.schluss + 0.1);
    expect((s.fertig, s.fehler, s.ergebnis.guete), (true, 0, 3));
    expect(s.blatt, [0, 1, 2, 3, 4, 5, 6, 7]);
  });

  test('eine Zeile, die noch nicht dran ist, bleibt liegen', () {
    final s = neu();
    expect(s.nimm(4), Dienstding.frueh);
    expect((s.phase, s.nummer, s.fehler), (Dienstphase.waehlen, 0, 1));
    expect(s.nimm(0), Dienstding.los);
    expect(s.nimm(1), isNull, reason: 'Erst wird fertig gemacht, was angefangen ist.');
  });

  test('was erledigt ist, steht oben, und der Rest bleibt in seiner Folge', () {
    final s = bis(2);
    expect(s.blatt.take(2), [0, 1]);
    expect(s.blatt.skip(2), s.stapel.where((i) => i > 1));
    expect(s.nimm(0), isNull);
  });

  test('wer es eilig hat, nimmt die nächste Zeile, während die alte noch trocknet', () {
    final s = neu()..nimm(0);
    while (s.phase == Dienstphase.tun) {
      tu(s);
    }
    expect(s.phase, Dienstphase.schauen);
    expect(s.nimm(1), Dienstding.los);
    expect((s.nummer, s.motiv), (1, Dienstmotiv.loeffel));
  });

  test('beim Tee: kein Tropfen Milch', () {
    final s = neu()..nimm(0);
    expect(s.druecke(Dienstmotiv.tee.nie!.center), Dienstding.nie);
    expect(s.druecke(Dienstmotiv.tee.nie!.center), isNull, reason: 'Einmal sagen reicht.');
    s.lasse();
    expect(tu(s), contains(Dienstding.weiter));
    expect(s.griff, isA<Wartet>());
    s.druecke(const Offset(30, 28));
    laufe(s, 0.7);
    s.lasse();
    final t = s.t;
    laufe(s, 2);
    expect(s.t, t, reason: 'Wer absetzt, verschüttet nichts.');
  });

  test('mit dem Schlüsselring muss man schleichen', () {
    final s = bis(2)..nimm(2);
    final g = s.griff as Traegt;
    expect(trage(s, g, 20), contains(Dienstding.klirrt));
    expect((s.phase, s.klirrte), (Dienstphase.tun, 1));
    expect(s.greift, isFalse);
    expect(tu(s), isNot(contains(Dienstding.klirrt)));
  });

  test('der Donner kommt nur, wenn man bleibt', () {
    final s = bis(3)..nimm(3);
    laufe(s, 8);
    expect(s.t, 0);
    expect(tu(s), [Dienstding.getan]);
  });

  test('vier Lampen in beliebiger Folge, die fünfte bleibt dunkel', () {
    final s = bis(4)..nimm(4);
    final g = s.griff as Weckt;
    s.druecke(g.von);
    expect(s.bewege(g.ziele[3]), Dienstding.ziel);
    expect(s.bewege(Dienstmotiv.lampen.nie!.center), Dienstding.nie);
    s.lasse();
    expect(s.brennt, {3}, reason: 'Was brennt, brennt weiter.');
    s.druecke(g.von);
    expect([for (final i in [2, 0, 1]) s.bewege(g.ziele[i])], [Dienstding.ziel, Dienstding.ziel, Dienstding.getan]);
  });

  test('zweimal klopfen, nicht einmal ganz schnell', () {
    final s = bis(7)..nimm(7);
    final p = (s.griff as Klopft).wo.center;
    expect(s.druecke(p), Dienstding.schlag);
    s.lasse();
    laufe(s, 0.1);
    expect(s.druecke(p), isNull);
    s.lasse();
    laufe(s, 0.4);
    expect(s.druecke(p), Dienstding.getan);
  });

  test('nur mit Tipps kommt man auch ans Ende', () {
    final s = neu();
    for (var i = 0; i < 8; i++) {
      s.tipp();
      expect(s.glimmt, i);
      expect(s.tipp(), Dienstding.los);
      for (var k = 0; k < 9 && s.phase == Dienstphase.tun; k++) {
        s.tipp();
        laufe(s, 6);
      }
      laufe(s, 2);
    }
    expect(s.geschafft, isTrue);
    expect(s.ergebnis.guete, 1);
  });

  test('auf jedem Bildschirm liegen alle Zeilen auf dem Blatt und kein Griff außerhalb der Bühne', () {
    for (final g in const [Size(57, 123.5), Size(55, 128), Size(63, 112), Size(72.7, 97), Size(97, 72.7), Size(112, 63), Size(123.5, 57), Size(130, 54)]) {
      final p = Dienstaufteilung(Rect.fromLTRB(2, g.height * 0.14, g.width - 2, g.height * 0.86), g, 8);
      expect(p.blatt.overlaps(p.buehne), isFalse, reason: '$g');
      expect(p.zeile.height, greaterThan(2.5), reason: '$g');
      expect(p.ausZimmer(const Offset(-9, -9)).dx, lessThanOrEqualTo(0), reason: '$g: links bleibt nichts leer');
      expect(p.ausZimmer(const Offset(-9, -9)).dy, lessThanOrEqualTo(0), reason: '$g: oben auch nicht');
      expect((Offset.zero & g).contains(p.blatt.bottomRight), isTrue, reason: '$g');
      for (var i = 0; i < 8; i++) {
        expect(p.blatt.contains(p.platz(i.toDouble()) + Offset(0, p.zeile.height / 2)), isTrue, reason: '$g $i');
      }
      for (final m in Dienstmotiv.values) {
        for (final b in m.griffe) {
          final stellen = switch (b) {
            Traegt(:final von, :final nach) => [von, nach],
            Weckt(:final von, :final ziele) => [von, ...ziele],
            Reibt(:final wo) || Klopft(:final wo) => [wo.center],
            Wartet() => const <Offset>[],
          };
          for (final o in stellen) {
            expect(p.buehne.contains(p.ausZimmer(o)), isTrue, reason: '$g $m $o');
            expect(p.ausZimmer(o).dy, greaterThan(g.height * 0.14), reason: '$g $m $o liegt unter der Überschrift');
            expect((p.insZimmer(p.ausZimmer(o)) - o).distance, lessThan(0.001));
          }
        }
      }
    }
  });

  group('auf dem Schirm', () {
    Future<(dynamic, List<int>)> los(WidgetTester t, {Size schirm = const Size(390, 844), bool ruhig = false}) async {
      final fertig = <int>[];
      await zeigeHandgriff(t, dienstSzene, groesse: schirm, ruhig: ruhig, onFertig: (e) => fertig.add(e.guete));
      return (t.state(find.byType(Dienstabend)) as dynamic, fertig);
    }

    for (final (name, schirm, ruhig) in const [('hochkant', Size(390, 844), false), ('quer', Size(844, 390), false), ('am PC ohne Bewegung', Size(1280, 720), true)]) {
      testWidgets('mit dem Finger bis zum Ende, $name', (t) async {
        final (z, fertig) = await los(t, schirm: schirm, ruhig: ruhig);
        final s = z.spiel as DienstSpiel, p = z.plan as Dienstaufteilung, u = z.einheit as double;
        Offset da(Offset o) => p.ausZimmer(o) * u;
        Offset platz(int i) => p.platz(s.blatt.indexOf(i).toDouble()) * u;
        await t.tapAt(platz(3));
        await warte(t, 1);
        expect(find.text('Noch ist es still.'), findsOneWidget);
        for (var n = 0; n < 8; n++) {
          await t.tapAt(platz(n));
          await warte(t, 2);
          expect(s.phase, Dienstphase.tun, reason: '$n');
          while (s.phase == Dienstphase.tun) {
            final g = s.griff, k = s.griffnummer;
            switch (g) {
              case Traegt(:final von, :final nach, :final leise):
                final f = await t.startGesture(da(von)), m = leise ? 70 : 12;
                for (var i = 1; i <= m; i++) {
                  await f.moveTo(da(Offset.lerp(von, nach, i / m)!));
                  await t.pump(const Duration(milliseconds: 50));
                }
                await f.up();
              case Reibt(:final wo):
                final f = await t.startGesture(da(wo.center));
                for (var i = 0; i < 80 && s.griffnummer == k; i++) {
                  await f.moveTo(da(wo.center + Offset(i.isEven ? 3 : -3, 0)));
                  await t.pump(const Duration(milliseconds: 20));
                }
                await f.up();
              case Klopft(:final wo, :final mal):
                for (var i = 0; i < mal; i++) {
                  await t.tapAt(da(wo.center));
                  await warte(t, 9);
                }
              case Wartet():
                final f = await t.startGesture(da(const Offset(30, 28)));
                for (var i = 0; i < 120 && s.griffnummer == k && s.phase == Dienstphase.tun; i++) {
                  await t.pump(const Duration(milliseconds: 50));
                }
                await f.up();
              case Weckt(:final von, :final ziele):
                final f = await t.startGesture(da(von));
                for (final o in ziele) {
                  await f.moveTo(da(o));
                  await t.pump(const Duration(milliseconds: 50));
                }
                await f.up();
            }
            await t.pump(const Duration(milliseconds: 50));
          }
          expect(find.text(s.zeilen[n].gut), findsOneWidget);
          for (var i = 0; i < 60 && s.phase == Dienstphase.schauen; i++) {
            await t.pump(const Duration(milliseconds: 50));
          }
        }
        expect(s.klirrte, 0);
        await warte(t, 44);
        await t.tap(find.byKey(const Key('dienst-fertig')));
        expect(fertig, [3]);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
      });
    }

    testWidgets('nur mit Tasten: Zeile suchen, zugreifen, hinübertragen, auch der Schlüsselring klirrt dabei nicht', (t) async {
      final (z, _) = await los(t, schirm: const Size(1280, 720));
      final s = z.spiel as DienstSpiel, p = z.plan as Dienstaufteilung;
      final an = <LogicalKeyboardKey>{};
      Future<void> stelle(Set<LogicalKeyboardKey> soll) async {
        for (final k in {...an, ...soll}) {
          if (soll.contains(k) && an.add(k)) await t.sendKeyDownEvent(k);
          if (!soll.contains(k) && an.remove(k)) await t.sendKeyUpEvent(k);
        }
      }

      Future<void> gehe(Offset ziel, bool Function() fertig, {bool halten = false, double nah = 1}) async {
        for (var i = 0; i < 400 && !fertig(); i++) {
          final d = ziel - (z.zeiger as Offset);
          await stelle({
            if (halten) LogicalKeyboardKey.space,
            if (d.dx > nah) LogicalKeyboardKey.arrowRight,
            if (d.dx < -nah) LogicalKeyboardKey.arrowLeft,
            if (d.dy > nah) LogicalKeyboardKey.arrowDown,
            if (d.dy < -nah) LogicalKeyboardKey.arrowUp,
          });
          await t.pump(const Duration(milliseconds: 25));
        }
        await stelle({});
        expect(fertig(), isTrue);
      }

      for (var n = 0; n < 3; n++) {
        final ziel = p.platz(s.blatt.indexOf(n).toDouble());
        await gehe(ziel, () => ((z.zeiger as Offset) - ziel).distance < 1.6);
        await t.sendKeyDownEvent(LogicalKeyboardKey.space);
        await t.pump(const Duration(milliseconds: 50));
        await t.sendKeyUpEvent(LogicalKeyboardKey.space);
        await t.pump(const Duration(milliseconds: 50));
        expect((s.nummer, s.phase), (n, Dienstphase.tun));
        while (s.phase == Dienstphase.tun) {
          final k = s.griffnummer, g = s.griff;
          bool durch() => s.griffnummer != k || s.phase != Dienstphase.tun;
          if (g is Traegt) {
            expect((p.insZimmer(z.zeiger as Offset) - s.ort!).distance, lessThan(2), reason: 'Die Hand liegt schon richtig.');
            await gehe(p.ausZimmer(g.nach), durch, halten: true, nah: 0.1);
          } else {
            await gehe(z.zeiger as Offset, durch, halten: true);
          }
          await t.pump(const Duration(milliseconds: 50));
        }
        await warte(t, 40);
      }
      expect((s.nummer, s.klirrte), (3, 0));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  });
}
