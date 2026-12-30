import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/ablaeufe.dart';
import 'package:mordakte/butler/aufgabe.dart';
import 'package:mordakte/butler/buehne.dart';
import 'package:mordakte/butler/butler_seite.dart';
import 'package:mordakte/butler/dienst.dart';
import 'package:mordakte/butler/klaenge.dart';
import 'package:mordakte/butler/spielwerk.dart';
import 'package:mordakte/butler/stand.dart';
import 'package:mordakte/butler/vorrat.dart';
import 'package:mordakte/butler/werk.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../party_widgets/hilfe.dart';
import 'koenner.dart';

void main() {
  setUpAll(echteSchriften);
  final j = jsonDecode(File('content/butler/vorrat.json').readAsStringSync()) as Map<String, Object?>, de = Butlervorrat(j, 'de'), en = Butlervorrat(j, 'en'), leute = vorratVonPlatte('de').alibi;

  test('Zu jeder Aufgabe gibt es Befehl, Anleitung und Zeugnis, und keine ohne Bühne', () {
    for (final v in [de, en]) {
      expect(v.auftraege.keys.toSet(), {...aufgaben.keys, ...hauptgaenge.keys});
      for (final a in v.auftraege.values) {
        expect(a.zimmer == null, hauptgaenge.containsKey(a.id), reason: a.id);
      }
      expect(v.leute, hasLength(8));
      expect(v.worte('zahlen'), hasLength(6));
      expect(v.zeugnis, hasLength(4));
    }
  });

  test('Jedes Geräusch der Aufgaben gibt es auch', () {
    final ruf = RegExp(r"\b_?(?:klang|ton)\(([^;]*?)\);"), name = RegExp(r"'([a-z_0-9]+)'"), fehlt = <String>{};
    var zahl = 0;
    for (final f in Directory('lib/butler').listSync().whereType<File>().where((f) => !f.path.endsWith('klaenge.dart'))) {
      for (final m in ruf.allMatches(f.readAsStringSync())) {
        for (final n in name.allMatches(m[1]!)) {
          zahl++;
          if (!geraeuschNamen.containsKey(butlerklang(n[1]!))) fehlt.add('${f.path}: ${n[1]}');
        }
      }
    }
    expect(zahl, greaterThan(60));
    expect(fehlt, isEmpty);
  });

  test('Jeder Abend lässt sich mit weißer Weste beenden, und die Geschichte rückt vor', () {
    var j = <String, Object?>{};
    Butlerstand stand() => Butlerstand(j, (n) => j = n);
    final l = lookupL(const Locale('de'));
    for (final a in de.abende) {
      final d = Dienst(Dienstplan.fuerAbend(a));
      spiele(Spielwerk(Dienstlauf(d, de, l, kennt: (_) => false)));
      expect(d.vollbracht, isTrue, reason: '${a.titel}: ${d.ergebnis}');
      expect(d.sterne, greaterThan(1), reason: '${a.titel}: ${d.ergebnis}');
      stand().merke(d);
      expect(stand().abend, a.nr + 1);
    }
    expect(stand().gekonnt, aufgaben.length);
    expect(stand().sterneSumme, greaterThan(28));
  });

  test('Wer nichts tut, verliert vier Handschuhe und nicht mehr', () {
    final d = Dienst(Dienstplan.ohneEnde(3)), w = Spielwerk(Dienstlauf(d, de, lookupL(const Locale('de')), kennt: (_) => true));
    spiele(w, patzt: [(_) => true]);
    expect(d.verloren, isTrue);
    expect(d.flecken, Dienst.handschuhe);
    expect(d.sterne, 0);
  });

  test('Der Dienst des Tages ist für alle derselbe und jeden Tag ein anderer', () {
    final a = Dienstplan.fuerTag(DateTime(2027, 1, 4)), b = Dienstplan.fuerTag(DateTime(2027, 1, 4)), c = Dienstplan.fuerTag(DateTime(2027, 1, 5));
    expect((a.aufgaben, a.haupt, a.saat).toString(), (b.aufgaben, b.haupt, b.saat).toString());
    expect(a.aufgaben.toString(), isNot(c.aufgaben.toString()));
    expect(a.aufgaben!.toSet(), hasLength(12));
  });

  test('Überstunden: Es wird schneller, nichts kommt gleich zweimal, und ein Hauptgang wäscht einen Handschuh', () {
    final d = Dienst(Dienstplan.ohneEnde(11));
    d.merke(false);
    final namen = <String>[d.was(0)];
    var gewaschen = false;
    while (d.nr < 60) {
      namen.add(d.jetzt);
      gewaschen |= d.merke(true);
    }
    expect(gewaschen, isTrue);
    expect(d.flecken, 0);
    expect(d.tempo(58), greaterThan(d.tempo(1) + 0.5));
    for (var i = 1; i < namen.length; i++) {
      expect(namen.sublist(math.max(0, i - 3), i), isNot(contains(namen[i])), reason: '$i');
    }
  });

  test('Reihum: Wer nie trifft, scheidet zuerst aus, und am Ende bleibt eine Person', () {
    final r = Reihumlauf(['Ada', 'Bo', 'Cy'], de, lookupL(const Locale('de')), 5);
    final w = Spielwerk(r);
    // Ada patzt immer, Bo ab der vierten Runde.
    spiele(w, patzt: [(_) => r.dran == 0 || r.dran == 1 && r.runde > 3]);
    expect(r.raus.first, 0);
    expect(r.sieger, 2);
    expect(r.rang, [2, 1, 0]);
  });

  test('Duell: Schneller ist mehr wert, und wer daneben greift, bekommt nichts', () {
    final d = Duelllauf(['Ada', 'Bo'], de, lookupL(const Locale('de')), 9);
    spiele(Spielwerk(d), patzt: [(_) => false, (nr) => nr.isEven]);
    expect(d.sieger, 0);
    expect(d.punkte[0], greaterThanOrEqualTo(Duelllauf.ziel));
    expect(d.punkte[1], greaterThan(0));
  });

  testWidgets('Von der Startseite bis ins Zeugnis, mit dem Finger', (t) async {
    SharedPreferences.setMockInitialValues({});
    final meta = await MetaStore.load();
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(rahmen(ChangeNotifierProvider.value(value: meta, child: ButlerSeite(zurueck: '/', vorrat: de, leute: leute, saat: 1))));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('butler-abend')));
    await t.pump();
    expect(find.text(de.abende.first.titel), findsWidgets);
    await t.tap(find.byKey(const ValueKey('butler-los')));
    await t.pump();
    final s = t.state<ButlerSeiteState>(find.byType(ButlerSeite));
    expect(find.byType(Butlerbuehne), findsOneWidget);
    // Pause und wieder weiter.
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.byKey(const ValueKey('butler-pause')));
    await t.pump();
    expect(find.byKey(const ValueKey('butler-weiter')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('butler-weiter')));
    await t.pump();
    // Echt antippen: Bretter, die warten, gehen mit dem Finger weiter.
    for (var i = 0; i < 8 && s.werk!.akt == Akt.brett; i++) {
      await t.pump(const Duration(milliseconds: 600));
      await t.tapAt(const Offset(200, 500));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(s.werk!.akt, Akt.befehl);
    // Den Rest spielt der Könner.
    spiele(s.werk!);
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('butler-nach-seite')), findsOneWidget);
    expect(meta.butler.abend, 1);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Finger und Pfeile kommen auf der Bühne dort an, wo sie hingehören', (t) async {
    final d = Dienst(Dienstplan.uebung('vasen', 4)), w = Spielwerk(Dienstlauf(d, de, lookupL(const Locale('de')), kennt: (_) => true));
    await t.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(rahmen(Butlerbuehne(werk: w, onEnde: () {}, onRaus: () {})));
    while (w.akt != Akt.spiel) {
      await t.pump(const Duration(milliseconds: 40));
    }
    final f = t.state<ButlerbuehneState>(find.byType(Butlerbuehne)).feld(), a = w.plaetze.first.a! as Schieber;
    expect(f.ganz.contains(const Offset(1, 1)) && f.ganz.contains(const Offset(399, 399)), isTrue);
    final g = await t.startGesture(f.ort.topLeft + (const Offset(80, 330) - f.ganz.topLeft) * f.mass);
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 20));
    }
    expect(a.x, closeTo(80, 3));
    await g.up();
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 20));
    }
    expect(a.x, greaterThan(200));
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpWidget(const SizedBox());
  });
}
