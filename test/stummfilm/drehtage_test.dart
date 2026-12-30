import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/stummfilm/abend_seite.dart';
import 'package:mordakte/stummfilm/dinge.dart';
import 'package:mordakte/stummfilm/drehplan.dart';
import 'package:mordakte/stummfilm/film.dart';
import 'package:mordakte/stummfilm/film_seite.dart';
import 'package:mordakte/stummfilm/gesichter.dart';
import 'package:mordakte/stummfilm/kino_seite.dart' show Standbild;
import 'package:mordakte/stummfilm/noten.dart';
import 'package:mordakte/stummfilm/partie.dart';
import 'package:mordakte/stummfilm/programm.dart';
import 'package:mordakte/stummfilm/puppen.dart';
import 'package:mordakte/stummfilm/schatten.dart';
import 'package:mordakte/stummfilm/vorstellung.dart';
import 'package:mordakte/stummfilm/zuviel_seite.dart';
import 'package:mordakte_klang/mordakte_klang.dart';
import 'package:provider/provider.dart';

import '../schriften.dart';

String _datei(String n) => File('content/stummfilm/$n.txt').readAsStringSync();
String _nr(int i) => '$i'.padLeft(2, '0');

void main() {
  final programm = Kinoprogramm.aus(_datei('saal'), _datei('noten'), _datei('reste'), [for (var i = 1; i <= Kinoprogramm.anzahl; i++) _datei(_nr(i))], [for (var i = 1; i <= Kinoprogramm.anzahl; i++) _datei('dreh${_nr(i)}')]);
  final blaetter = programm.blaetter, tage = programm.drehtage;

  test('Zwölf Drehtage, und jede Szene hat drei Klappen, die sich wirklich unterscheiden', () {
    final fehler = <String>[];
    expect(tage, hasLength(12));
    for (final a in tage) {
      expect(a.film.length, a.nr == 12 ? 1 : 3, reason: 'Drehtag ${a.nr}');
      for (final (i, roh) in a.film.indexed) {
        void f(String was) => fehler.add('Drehtag ${a.nr} Szene ${i + 1}: $was');
        if (!roh.drehbuch || roh.auftrag.de.isEmpty || roh.auftrag.en.isEmpty) f('kein Drehbuch');
        if (roh.karte.de.isEmpty || roh.karte.en.isEmpty) f('keine Karte');
        if (roh.klappen.length != 3 || roh.pult.toSet().length != 3) f('Klappen ${roh.pult}');
        if (roh.klappen.where((k) => k.gut).length != 1) f('nicht genau eine wie im Drehbuch');
        final wege = <String>{};
        for (final k in roh.klappen) {
          final s = roh.gedreht(k.blatt);
          if (!blaetter.containsKey(k.blatt)) f('Blatt ${k.blatt}');
          for (final t in [k.kurz, k.sagt]) {
            if (t.de.isEmpty || t.en.isEmpty) f('${k.blatt}: Text fehlt');
          }
          for (final l in s.leute) {
            if (l.ding ? !dingeNamen.contains(l.wer) && l.wer != 'papiervogel' : !puppen.containsKey(l.wer)) f('${l.wer} gibt es nicht');
            for (final x in l.aktionen) {
              if (x.was case final w? when !haltungen.contains(w)) f('${k.blatt}, ${l.id}: Haltung $w');
              if (x.bis > s.laenge) f('${k.blatt}, ${l.id} bis ${x.bis}, die Szene hat ${s.laenge}');
            }
            for (final (_, _, wer) in l.gehalten) {
              if (!s.leute.any((x) => x.id == wer)) f('$wer hält ${l.id}');
            }
          }
          for (final (ab, n) in s.akzente) {
            if (!geraeuschNamen.containsKey(n)) f('Geräusch $n');
            if (ab >= s.laenge) f('Geräusch $n nach dem Ende');
          }
          for (final (_, _, wer, _) in s.nah) {
            if (!s.leute.any((x) => x.id == wer)) f('nah $wer');
          }
          final blende = s.leute.where((l) => l.id == s.blende).firstOrNull;
          if (blende == null) {
            f('Blende ${s.blende}');
          } else {
            final x = blende.bei(s.laenge - 0.1).x - s.kameraBei(s.laenge - 0.1);
            if (x < -0.35 || x > 1.45) f('${k.blatt}: Blende auf ${s.blende}, ist aber bei ${x.toStringAsFixed(2)}');
          }
          if (Partie(s, blaetter[k.blatt]!, Stufe.alle[2]).griffe.length < 8) f('${k.blatt} lässt sich kaum spielen');
          wege.add([for (var t = 4.0; t < s.laenge; t += 4) for (final l in s.leute) '${l.id}${l.bei(t).x.toStringAsFixed(1)}${l.bei(t).was}'].join());
        }
        if (wege.length != 3) f('zwei Klappen sind gleich');
      }
    }
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });

  test('Texte: nur Leute aus dem Haus, kurze Sätze, keine Ziffern, beide Sprachen', () {
    final fehler = <String>[];
    void pruefe(int nr, String de, String en) {
      for (final t in [de, en]) {
        if (t.isEmpty || t.contains('//') || t.contains(RegExp(r'\d|–|—'))) fehler.add('Drehtag $nr: „$t“');
        for (final satz in t.split(RegExp(r'[.!?:]+["“”]?\s'))) {
          if (satz.split(' ').length > 25) fehler.add('Drehtag $nr, zu lang: „$satz“');
        }
      }
    }

    for (final a in tage) {
      for (final r in [...a.davor, ...a.danach, ...a.schluss]) {
        if (r.wer.isNotEmpty && (!gesichter.containsKey(r.wer) || !programm.worte.leute.containsKey(r.wer))) fehler.add('Drehtag ${a.nr}: ${r.wer}');
        pruefe(a.nr, r.text.de, r.text.en);
      }
      for (final s in a.film) {
        for (final t in [s.karte, s.auftrag, for (final k in s.klappen) ...[k.kurz, k.sagt]]) {
          pruefe(a.nr, t.de, t.en);
        }
      }
      for (final (wer, t) in a.verdacht) {
        if (!programm.worte.leute.containsKey(wer)) fehler.add('Verdacht $wer');
        pruefe(a.nr, t.de, t.en);
      }
      pruefe(a.nr, a.titel.de, a.titel.en);
      pruefe(a.nr, a.folge.de, a.folge.en);
      if (a.nr < 12 && a.zuviel == null) fehler.add('Drehtag ${a.nr}: kein Vogel');
      if (a.verdacht.isNotEmpty && !a.verdacht.any((v) => v.$1 == a.taeter)) fehler.add('Drehtag ${a.nr}: Täter ${a.taeter}');
    }
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });

  test('Die Premiere zeigt, was gedreht wurde, und zu jeder Szene passt genau das eine Blatt', () {
    for (var i = 0; i < 3; i++) {
      final film = programm.premiere((tag, sz) => tages(programm, tag, sz, i));
      expect(film, hasLength(11));
      for (final (t, s) in film.indexed) {
        final roh = tage[t].film[tage[t].plakat.$1], blatt = roh.klappen[i].blatt;
        expect(s.drehbuch, isFalse);
        expect(s.pult.toSet(), hasLength(3));
        expect([for (final b in s.pult) s.passung(blaetter[b]!.passt)]..sort(), [0, 0, 3], reason: 'Szene ${t + 1}: ${s.pult}');
        expect(s.passung(blaetter[blatt]!.passt), 3);
      }
    }
    expect(programm.premiere((_, _) => null), hasLength(11));
  });

  group('Seiten', () {
    late MetaStore meta;
    setUpAll(ladeSchriften);

    Future<void> zeige(WidgetTester t, Widget seite, {Size groesse = const Size(1280, 720)}) async {
      t.view
        ..physicalSize = groesse
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(ChangeNotifierProvider.value(value: meta, child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: seite)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump();
    }

    /// Spielt einen Drehtag vom ersten Satz bis zum letzten. [andere]: jede Szene noch einmal mit einem anderen Blatt.
    Future<void> spiele(WidgetTester t, int nr, {bool andere = false, Size groesse = const Size(1280, 720)}) async {
      var zu = false;
      await zeige(t, AbendSeite(key: ValueKey(nr), programm: programm, nr: nr, dreh: true, onZu: () => zu = true), groesse: groesse);
      final nochmal = <int>{};
      for (var i = 0; i < 9000 && !zu; i++) {
        Finder k(String s) => find.byKey(ValueKey(s));
        if (k('kino-weiter').evaluate().isNotEmpty) {
          await t.tap(k('kino-weiter'));
        } else if (find.byType(ZuvielSeite).evaluate().isNotEmpty) {
          final s = t.state<ZuvielSeiteState>(find.byType(ZuvielSeite));
          if (!s.gefunden) {
            s.waehle(s.richtig);
            await t.pump();
            s.pruefe();
          } else {
            await t.tap(k('zuviel-hier'));
          }
        } else if (k('wer-melzer').evaluate().isNotEmpty) {
          if (k('wer-weiter').evaluate().isEmpty) {
            await t.tap(k('wer-novotny'));
            await t.pump();
            expect(find.textContaining('Schritte gezählt'), findsOneWidget);
            await t.tap(k('wer-melzer'));
            await t.pump();
          } else {
            await t.tap(k('wer-weiter'));
          }
        } else if (k('film-weiter').evaluate().isNotEmpty) {
          await t.ensureVisible(k('film-weiter'));
          await t.pump();
          await t.tap(k('film-weiter'));
        } else if (find.byType(FilmSeite).evaluate().isNotEmpty) {
          final v = t.widget<FilmSeite>(find.byType(FilmSeite)).v;
          if (v.akt == Akt.blaettern) {
            v.waehle(nochmal.contains(v.nr) ? 1 : 0);
          } else if (v.akt == Akt.klappe && k('klappe-nehmen').evaluate().isNotEmpty) {
            if (andere && nochmal.add(v.nr)) {
              await t.ensureVisible(k('klappe-nochmal'));
              await t.pump();
              await t.tap(k('klappe-nochmal'));
            } else {
              await t.ensureVisible(k('klappe-nehmen'));
              await t.pump();
              await t.tap(k('klappe-nehmen'));
            }
          }
        }
        await t.pump(const Duration(milliseconds: 240));
        expect(t.takeException(), isNull);
      }
      expect(zu, isTrue, reason: 'Drehtag $nr hört nicht auf');
      // Nach dem letzten Wort bleibt die Musik noch einen Augenblick leise.
      await t.pump(const Duration(seconds: 1));
    }

    setUp(() {
      meta = MetaStore.memory();
      for (var i = 1; i <= 12; i++) {
        meta.kino.merkeAbend(i);
      }
      meta.kino.setze(selbst: true);
    });

    testWidgets('Zwölf Drehtage von der Kassa bis zur Premiere', (t) async {
      for (var nr = 1; nr <= 12; nr++) {
        await spiele(t, nr, andere: nr == 1);
        expect(meta.kino.drehFertig, nr);
        expect(meta.kino.klappenAm(nr), nr == 1 ? 6 : nr == 12 ? 1 : 3);
      }
    }, timeout: const Timeout(Duration(minutes: 6)));

    testWidgets('Am Handy passt alles aufs Bild', (t) async {
      for (final g in const [Size(360, 640), Size(740, 360)]) {
        await spiele(t, 11, andere: true, groesse: g);
      }
    }, timeout: const Timeout(Duration(minutes: 4)));

    testWidgets('Die Eingangsseite: zu, offen, fertig', (t) async {
      for (final (abende, dreh) in const [(3, 0), (12, 0), (12, 5), (12, 12)]) {
        meta = MetaStore.memory();
        for (var i = 1; i <= abende; i++) {
          meta.kino.merkeAbend(i);
        }
        for (var i = 1; i <= dreh; i++) {
          // Jeder Stand ist ein Schnappschuss: nach jedem Merken frisch holen.
          meta.kino.merkeKlappe(i, tage[i - 1].plakat.$1, tage[i - 1].film[tage[i - 1].plakat.$1].klappen[1].blatt);
          meta.kino.merkeDrehtag(i);
        }
        for (final g in const [Size(1280, 720), Size(360, 740)]) {
          await zeige(t, Scaffold(body: SingleChildScrollView(child: Drehplan(key: ValueKey('$abende$dreh$g'), programm: programm, breit: g.width > 800, onTag: (_, _) {}))), groesse: g);
          await t.pump(const Duration(milliseconds: 300));
          expect(t.takeException(), isNull);
          expect(find.byKey(const ValueKey('kino-dreh')), abende == 12 ? findsOneWidget : findsNothing);
          expect(find.byType(Standbild), findsNWidgets(dreh));
          expect(find.byKey(const ValueKey('kino-daumenkino')), dreh > 0 ? findsOneWidget : findsNothing);
          if (dreh > 0) {
            await t.ensureVisible(find.byKey(const ValueKey('kino-daumenkino')));
            await t.tap(find.byKey(const ValueKey('kino-daumenkino')));
            await t.pump(const Duration(seconds: 4));
          }
        }
      }
    });
  });
}

String tages(Kinoprogramm p, int tag, int sz, int i) => p.drehtage[tag - 1].film[sz].klappen[i].blatt;
