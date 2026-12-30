// Die Rechnung hinter „Gerecht geteilt“, „Was fehlt?“, „Das Monokel“ und „Der Applaus“, und alle mit echten Fingern und Tasten.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/applaus.dart';
import 'package:mordakte/bunterabend/monokel.dart';
import 'package:mordakte/bunterabend/nummern/applaus.dart';
import 'package:mordakte/bunterabend/nummern/fehlt.dart';
import 'package:mordakte/bunterabend/nummern/monokel.dart';
import 'package:mordakte/bunterabend/nummern/teilen.dart';
import 'package:mordakte/bunterabend/torte.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/stil/stil.dart';

import '../party_widgets/hilfe.dart';
import 'kleine_hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  test('Jede Torte passt auf den Teller, und beide Stücke ergeben zusammen die ganze', () {
    final formen = <Tortenform>{};
    for (var saat = 0; saat < 400; saat++) {
      final t = Torte(saat), w = math.Random(saat), ganz = Torte.flaeche(t.rand);
      formen.add(t.form);
      expect(t.rand.map((p) => p.x * p.x + p.y * p.y).reduce(math.max), lessThan(0.72));
      expect(ganz, greaterThan(0.45), reason: '${t.form} mit Saat $saat ist zu klein');
      expect(t.kirschen.length, greaterThan(1));
      final s = (winkel: w.nextDouble() * 7 - 3, stelle: w.nextDouble() * 0.8 - 0.4), x = t.packe(s);
      expect(Torte.flaeche(t.stueck(s, erste: true)) + Torte.flaeche(t.stueck(s, erste: false)), closeTo(ganz, 1e-9));
      expect((Torte.gueltig(x), Torte.anteil(x)), (true, t.tausendstel(s)));
      // Aus der Zahl lässt sich der Schnitt wieder malen.
      expect(t.tausendstel(Torte.schnitt(x)), closeTo(Torte.anteil(x), 14));
      // In jeder Richtung gibt es eine Mitte.
      var a = -1.0, b = 1.0;
      for (var i = 0; i < 40; i++) {
        final m = (a + b) / 2;
        t.tausendstel((winkel: s.winkel, stelle: m)) > 500 ? a = m : b = m;
      }
      expect(Torte.daneben(t.packe((winkel: s.winkel, stelle: a))), lessThan(2));
    }
    expect(formen, Tortenform.values.toSet());
  });

  test('Auf dem Requisitentisch liegt nichts doppelt, und jede Sache ist gemalt und benannt', () async {
    final de = await L.delegate.load(const Locale('de')), en = await L.delegate.load(const Locale('en'));
    for (final (i, s) in Requisitentisch.sachen.indexed) {
      expect(fundstuecke[s], isNotNull, reason: s);
      expect(sachenname(de, i), isNot('Knopf'), reason: s);
      expect(sachenname(en, i), isNot('Button'), reason: s);
    }
    expect({for (var i = 0; i < Requisitentisch.sachen.length; i++) sachenname(de, i)}.length, Requisitentisch.sachen.length);
    for (var saat = 0; saat < 200; saat++) {
      for (var stufe = 1; stufe <= 5; stufe++) {
        final t = Requisitentisch(saat, stufe: stufe), alle = [for (final a in t.auftritte) ...a.da];
        expect(alle.toSet().length, alle.length);
        for (final a in t.auftritte) {
          expect((a.vorher.toSet().length, a.nachher.toSet().length, a.wahl.toSet().length), (a.da.length, a.da.length, 4));
          expect(a.wahl.where(a.da.contains).length, 3);
          expect(a.wahl, contains(a.da.first));
        }
      }
    }
  });

  Future<void> zeige(WidgetTester t, Widget kind, [Size groesse = const Size(360, 440)]) async {
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: Scaffold(body: kind)));
    await t.pump();
  }

  testWidgets('Die Torte mit dem Finger teilen: Daneben zählt nicht, danach gilt der erste Schnitt', (t) async {
    final torte = Torte(4), gesagt = <int>[];
    await zeige(t, Tortenschnitt(torte: torte, fertig: false, onAntwort: gesagt.add));
    final r = t.getRect(find.byKey(const ValueKey('teilen-torte')));
    await t.dragFrom(r.topLeft + const Offset(3, 30), const Offset(30, -28));
    await t.pump();
    expect(find.textContaining('vorbei'), findsOneWidget);
    expect(gesagt, isEmpty);
    await teileTorte(t, schief: 20);
    expect(gesagt.length, 1);
    expect(Torte.gueltig(gesagt.single), isTrue);
    expect(Torte.daneben(gesagt.single), lessThan(350));
    await teileTorte(t);
    expect(gesagt.length, 1, reason: 'geschnitten ist geschnitten');
  });

  testWidgets('Die Torte mit den Tasten teilen', (t) async {
    final gesagt = <int>[];
    await zeige(t, Tortenschnitt(torte: Torte(9), fertig: false, onAntwort: gesagt.add));
    for (final k in [LogicalKeyboardKey.enter, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowLeft]) {
      await t.sendKeyEvent(k);
      await t.pump();
    }
    expect(gesagt, isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(Torte.gueltig(gesagt.single), isTrue);
  });

  testWidgets('Dreimal fehlt etwas, und ein falscher Griff kostet drei Sekunden', (t) async {
    final gesagt = <int>[];
    for (final daneben in [false, true]) {
      await zeige(t, Requisitenspiel(key: ValueKey(daneben), tisch: Requisitentisch(7), fertig: false, onAntwort: gesagt.add));
      await findeWasFehlt(t, daneben: daneben);
    }
    expect(gesagt.length, 2);
    expect(gesagt[0], lessThan(1500));
    expect(gesagt[1] - gesagt[0], closeTo(Requisitentisch.strafe, 700));
  });

  test('Je runder der Strich, desto weniger fehlt, und die Form lässt sich aus der Zahl wieder malen', () {
    List<Punkt> strich({double ei = 0, double zittern = 0, double von = 0, double bis = 360, double r = 0.5, Punkt m = (x: 0.1, y: -0.2)}) {
      final w = math.Random(3);
      return [
        for (var g = von; g <= bis; g += 4)
          if (r * (1 + zittern * (w.nextDouble() * 2 - 1)) case final d) (x: m.x + d * (1 + ei) * math.cos(g * math.pi / 180), y: m.y + d * (1 - ei) * math.sin(g * math.pi / 180)),
      ];
    }

    final rund = Monokel.miss(strich()).rund!;
    expect(rund.daneben, lessThan(3));
    expect(rund.radius, closeTo(0.5, 0.002));
    expect(rund.mitte.x, closeTo(0.1, 0.002));
    var davor = -1;
    for (final ei in [0.0, 0.03, 0.08, 0.15, 0.25]) {
      final x = Monokel.miss(strich(ei: ei)).rund!.antwort;
      expect(Monokel.gueltig(x), isTrue);
      expect(Monokel.daneben(x), greaterThan(davor));
      davor = Monokel.daneben(x);
      final f = Monokel.form(x);
      expect(f[0], closeTo(1 + ei, 0.035));
      expect(f[2], closeTo(1 - ei, 0.035));
      expect(Monokel.abstand(f, math.pi), closeTo(f[4], 1e-9));
    }
    expect(Monokel.miss(strich(zittern: 0.04)).rund!.daneben, inInclusiveRange(20, 120));
    // Eine Lücke kostet, ein Bogen ist kein Kreis, ein Punkt kein Glas.
    expect(Monokel.miss(strich(bis: 330)).rund!.daneben, greaterThan(20));
    expect(Monokel.miss(strich(bis: 250)).fehler, Strichfehler.offen);
    expect(Monokel.miss(strich(r: 0.12)).fehler, Strichfehler.klein);
    expect(Monokel.miss(const [(x: 0, y: 0)]).fehler, Strichfehler.klein);
    expect(Monokel.miss([for (var i = 0; i < 40; i++) (x: i / 50, y: i / 90)]).rund, isNull);
    expect(Monokel.gueltig(Monokel.ausgedacht(999, List.filled(8, 1.4))), isTrue);
  });

  test('Was Philomena vorklatscht, wird länger und klingt nie zweimal gleich', () {
    for (var saat = 0; saat < 300; saat++) {
      for (var stufe = 1; stufe <= 4; stufe++) {
        final t = Klatschtakt(saat, stufe: stufe);
        expect(t.muster.length, Klatschtakt.runden);
        for (final (r, m) in t.muster.indexed) {
          expect(m.length, 2 + stufe.clamp(1, 3) + r);
          expect(m.toSet().length, greaterThan(1));
          expect(t.zeiten(r).last, lessThan(7000));
        }
      }
    }
    expect((Klatschtakt.daneben([0, 0]), Klatschtakt.daneben([-100, 50]), Klatschtakt.daneben([5000, 0])), (0, 75, 200));
  });

  testWidgets('Ein Monokel mit dem Finger', (t) async {
    final gesagt = <int>[];
    await zeige(t, Monokelspiel(saat: 5, fertig: false, onAntwort: gesagt.add));
    await maleMonokel(t, grad: 200);
    expect(find.textContaining('offen'), findsOneWidget);
    await maleMonokel(t, gross: 0.06);
    expect(find.textContaining('Auge'), findsOneWidget);
    expect(gesagt, isEmpty);
    await maleMonokel(t);
    expect(Monokel.daneben(gesagt.single), lessThan(25));
    expect(find.textContaining('gedrechselt'), findsOneWidget);
    await maleMonokel(t);
    expect(gesagt.length, 1);
  });

  testWidgets('Ein Monokel mit den Tasten: Wer dagegenhält, malt runder', (t) async {
    final gesagt = <int>[];
    for (final haelt in [false, true]) {
      await zeige(t, Monokelspiel(key: ValueKey(haelt), saat: 5, fertig: false, onAntwort: gesagt.add));
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      final s = t.state<MonokelspielState>(find.byType(Monokelspiel));
      LogicalKeyboardKey? unten;
      for (var i = 0; i < 160; i++) {
        await t.pump(const Duration(milliseconds: 50));
        if (!haelt) continue;
        final soll = s.offen > 0.51 ? LogicalKeyboardKey.arrowLeft : (s.offen < 0.49 ? LogicalKeyboardKey.arrowRight : null);
        if (soll == unten) continue;
        if (unten != null) await t.sendKeyUpEvent(unten);
        if (soll != null) await t.sendKeyDownEvent(soll);
        unten = soll;
      }
      if (unten != null) await t.sendKeyUpEvent(unten);
    }
    expect(gesagt.length, 2);
    expect(Monokel.daneben(gesagt[1]), lessThan(60));
    expect(Monokel.daneben(gesagt[0]), greaterThan(Monokel.daneben(gesagt[1])));
  });

  testWidgets('Nachklatschen: Wer den Takt hält, liegt vorn, und ein vergessener Klatscher kostet', (t) async {
    final gesagt = <int>[];
    for (final (daneben, vergisst) in [(0, false), (150, false), (0, true)]) {
      await zeige(t, Applausspiel(key: ValueKey((daneben, vergisst)), takt: Klatschtakt(5), fertig: false, onAntwort: gesagt.add, haut: const Color(0xFFD9A67C), aermel: const Color(0xFF7A2859)));
      await klatscheNach(t, daneben: daneben, vergisst: vergisst);
    }
    expect(gesagt.length, 3);
    expect(gesagt[0], lessThan(30));
    expect(gesagt[1], inInclusiveRange(120, 190));
    expect(gesagt[2], inInclusiveRange(20, 70));
  });

  testWidgets('Nachklatschen mit der Eingabetaste', (t) async {
    final gesagt = <int>[];
    await zeige(t, Applausspiel(takt: Klatschtakt(8, stufe: 1), fertig: false, onAntwort: gesagt.add, haut: const Color(0xFFD9A67C), aermel: const Color(0xFF7A2859)));
    await t.tap(find.byKey(const ValueKey('applaus-los')));
    final s = t.state<ApplausspielState>(find.byType(Applausspiel));
    for (var i = 0; i < 4000 && gesagt.isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
      if (s.muster != null) await t.sendKeyEvent(LogicalKeyboardKey.enter);
    }
    expect(gesagt.single, inInclusiveRange(1, Klatschtakt.hoechstens));
  });
}
