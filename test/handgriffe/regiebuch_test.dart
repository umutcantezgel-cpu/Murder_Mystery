import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/regiebuch.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/regiebuch.dart';
import 'package:mordakte/handgriffe/regiebuch_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

RegiebuchSpiel _neu([Map<String, Object?> dazu = const {}]) => RegiebuchSpiel({...regiebuchSzene, ...dazu});

void _still(Regiesagt was, {Regietat? tat}) {}

List<Regiesagt> _lauf(RegiebuchSpiel s, double sek) {
  final da = <Regiesagt>[];
  for (var t = 0.0; t < sek; t += 0.05) {
    s.schritt(0.05, (w, {tat}) => da.add(w));
  }
  return da;
}

/// Bis zum nächsten Zeichen.
List<Regiesagt> _bis(RegiebuchSpiel s) {
  final da = <Regiesagt>[];
  for (var i = 0; i < 400 && !s.wartet; i++) {
    s.schritt(0.05, (w, {tat}) => da.add(w));
  }
  return da;
}

void main() {
  group('Regeln', () {
    test('erst die Zeile, dann das Zeichen, vorher geht nichts', () {
      final s = _neu();
      s.tu(Regietat.warten, _still);
      expect((s.lage, s.irrtum), (Regielage.spricht, 0));
      expect(_bis(s), [Regiesagt.zeile, Regiesagt.zeichen]);
      expect((s.dran.id, s.dran.tat, s.dran.gelernt), ('punkte', Regietat.warten, false));
      expect(s.gesprochen, 1);
    });

    test('wer es eilig hat, tippt die Zeile weg', () {
      final s = _neu();
      _lauf(s, 0.4);
      s.eile();
      _lauf(s, 0.05);
      expect(s.wartet, isTrue);
    });

    test('warten heißt: Uhr umdrehen und nichts anfassen', () {
      final s = _neu();
      _bis(s);
      final da = <Regiesagt>[];
      s.drehUhr((w, {tat}) => da.add(w));
      _lauf(s, 1);
      expect(s.stoere((w, {tat}) => da.add(w)), isTrue);
      expect((s.uhrLaeuft, s.irrtum), (false, 0));
      expect(da, [Regiesagt.uhr, Regiesagt.stoert]);
      expect(_lauf(s, 4), isEmpty, reason: 'ohne Uhr wartet niemand');
      s.drehUhr(_still);
      expect(_lauf(s, 3), [Regiesagt.gelernt]);
      expect(s.dran.gelernt, isTrue);
    });

    test('falsch ist nur komisch, danach steht dasselbe Zeichen noch da', () {
      final s = _neu();
      _bis(s);
      final da = <Regiesagt>[];
      s.tu(Regietat.schnee, (w, {tat}) => da.add(w));
      expect(da, [Regiesagt.falsch]);
      s.tu(Regietat.warten, _still);
      expect((s.irrtum, s.lage), (1, Regielage.misslingt), reason: 'erst schneit es aus');
      _lauf(s, 2.6);
      expect((s.lage, s.zeile, s.tat, s.dran.erinnert), (Regielage.zeichen, 0, null, false));
    });

    test('ein vergessenes Zeichen steht danach an seinem Ding', () {
      final s = _neu();
      while (s.zeile < 5) {
        _bis(s);
        s.tu(s.dran.tat, _still);
        _lauf(s, 1);
        while (s.lage == Regielage.gelingt) {
          _lauf(s, 0.05);
        }
      }
      _bis(s);
      expect((s.dran.id, s.dran.gelernt, s.dran.erinnert), ('punkte', true, false));
      s.tu(Regietat.vorhang, _still);
      expect(s.dran.erinnert, isTrue);
      _lauf(s, 3);
      final da = <Regiesagt>[];
      s.tu(Regietat.warten, (w, {tat}) => da.add(w));
      expect(da, [Regiesagt.richtig], reason: 'gelernt hat man es nur einmal');
      expect(_lauf(s, 4), [Regiesagt.geschafft]);
      expect((s.fertig, s.ergebnis.guete), (true, 2));
    });

    test('Tipps bringen es zu Ende', () {
      final s = _neu();
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        if (i % 9 == 0) s.tipp(_still);
        s.schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 6));
    });

    test('ohne Wort wird das letzte wiederholt', () {
      expect(_neu().zeilen.first.letztes, 'davon');
      expect(_neu({'zeilen': [{'text': 'Der Wolf, und …', 'zeichen': 'dach'}]}).jetzt.letztes, 'und');
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      await zeigeHandgriff(t, regiebuchSzene, groesse: g);
      final z = t.state(find.byType(Regiebuch)) as dynamic, p = z.plan as Regieplan, u = z.einheit as double, alles = Offset.zero & p.g, teile = [p.haus, p.buch, p.brett];
      for (final (i, a) in teile.indexed) {
        expect(alles.contains(a.topLeft) && alles.contains(a.bottomRight), isTrue, reason: '$i');
        for (final b in teile.skip(i + 1)) {
          expect(a.overlaps(b), isFalse, reason: '$i');
        }
      }
      for (final d in p.dinge) {
        expect(math.min(d.width, d.height) * u, greaterThan(44), reason: 'groß genug für einen Finger');
        expect(p.brett.inflate(0.1).contains(d.topLeft) && p.brett.inflate(0.1).contains(d.bottomRight), isTrue);
      }
      expect(p.buehne.contains(p.ohr) && p.buehne.contains(p.fuss - Offset(0, p.gross)), isTrue);
      expect(p.seite.right, lessThan(p.rahmen.left));
      expect(p.gross * u, greaterThan(70), reason: 'die Figur ist zu erkennen');
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, regiebuchSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Regiebuch)) as dynamic, s = z.spiel as RegiebuchSpiel, p = z.plan as Regieplan, u = z.einheit as double;
      Future<void> bis() async {
        for (var i = 0; i < 300 && !s.wartet && !s.geschafft; i++) {
          await warte(t, 1);
        }
      }

      Future<void> tu(Regietat tat) async {
        final a = p.mitte(tat);
        if (tat == Regietat.warten) {
          await t.tapAt(a * u);
          return warte(t, 60);
        }
        final f = await t.startGesture(a * u);
        for (var i = 1; i < 40 && s.wartet; i++) {
          await f.moveTo(switch (tat) {
                Regietat.fluestern => Offset.lerp(a, p.ohr + const Offset(0, 4.5), math.min(1, i / 8))!,
                Regietat.vorhang => a + Offset(0, p.k * i),
                Regietat.schnee => a + Offset(i.isEven ? 4 : -4, 0),
                _ => a,
              } *
              u);
          await warte(t, 1);
          if (tat == Regietat.luft && i == 26) break;
        }
        await f.up();
        await warte(t, 1);
      }

      await bis();
      // Nur angetippt: ein Hinweis, sonst nichts.
      for (final d in const [Regietat.luft, Regietat.fluestern, Regietat.vorhang, Regietat.schnee]) {
        await t.tapAt(p.mitte(d) * u);
        await warte(t, 2);
      }
      expect((s.irrtum, s.wartet), (0, true));
      // Zu früh losgelassen: Der Blasebalg ist noch nicht voll.
      final f = await t.startGesture(p.mitte(Regietat.luft) * u);
      await warte(t, 8);
      await f.up();
      await warte(t, 2);
      expect(s.irrtum, 0);
      // Einmal schneit es im Wohnzimmer.
      await tu(Regietat.schnee);
      expect((s.irrtum, s.lage), (1, Regielage.misslingt));
      while (!s.geschafft) {
        await bis();
        final zeile = s.zeile, soll = s.dran.tat;
        await tu(soll);
        expect((s.irrtum, s.zeile, s.lage), (1, zeile, Regielage.gelingt), reason: '$zeile $soll');
        while (s.lage == Regielage.gelingt) {
          await warte(t, 1);
        }
      }
      await warte(t, 60);
      await t.tap(find.byKey(const Key('regiebuch-fertig')));
      await t.pump();
      expect((fertig.single.geschafft, fertig.single.guete), (true, 2));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('nur mit Tasten, bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, regiebuchSzene, groesse: const Size(1600, 900), onFertig: fertig.add);
    final z = t.state(find.byType(Regiebuch)) as dynamic, s = z.spiel as RegiebuchSpiel, p = z.plan as Regieplan;
    Future<void> geh(Offset ziel, {bool Function()? bis}) async {
      for (var i = 0; i < 500 && !(bis?.call() ?? false); i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.dx.abs() < 1.4 && d.dy.abs() < 1.4) break;
        final waag = d.dx.abs() > d.dy.abs(), x = waag ? d.dx : d.dy;
        final k = waag ? (x > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (x > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await t.pump(Duration(milliseconds: math.min(50, (x.abs() * 14).round())));
        await t.sendKeyUpEvent(k);
        await t.pump(const Duration(milliseconds: 10));
      }
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    while (!s.geschafft) {
      for (var i = 0; i < 300 && !s.wartet; i++) {
        await warte(t, 1);
      }
      final tat = s.dran.tat, a = p.mitte(tat);
      await geh(a);
      if (tat == Regietat.warten) {
        await t.sendKeyEvent(LogicalKeyboardKey.keyE);
        await warte(t, 60);
      } else {
        await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
        await warte(t, tat == Regietat.luft ? 26 : 1);
        bool los() => !s.wartet;
        if (tat == Regietat.fluestern) await geh(p.ohr, bis: los);
        if (tat == Regietat.vorhang) await geh(a + Offset(0, 10 * p.k), bis: los);
        for (var i = 0; i < 12 && tat == Regietat.schnee && s.wartet; i++) {
          await geh(a + Offset(i.isEven ? 5 : -5, 0), bis: los);
        }
        await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
        await warte(t, 1);
      }
      expect((s.irrtum, s.lage), (0, Regielage.gelingt), reason: '$tat');
      while (s.lage == Regielage.gelingt) {
        await warte(t, 1);
      }
    }
    await warte(t, 60);
    await t.tap(find.byKey(const Key('regiebuch-fertig')));
    await t.pump();
    expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
  });
}
