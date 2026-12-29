import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/abend.dart';
import 'package:mordakte/stummfilm/dinge.dart';
import 'package:mordakte/stummfilm/film.dart';
import 'package:mordakte/stummfilm/filmbild.dart';
import 'package:mordakte/stummfilm/gesichter.dart';
import 'package:mordakte/stummfilm/kulissen.dart';
import 'package:mordakte/stummfilm/noten.dart';
import 'package:mordakte/stummfilm/partie.dart';
import 'package:mordakte/stummfilm/programm.dart';
import 'package:mordakte/stummfilm/puppen.dart';
import 'package:mordakte/stummfilm/schatten.dart';
import 'package:mordakte_klang/mordakte_klang.dart';

import 'finger.dart';

const _kulissen = {'dach', 'gasse', 'salon', 'oper', 'museum', 'bahnhof', 'zug', 'hafen', 'prater', 'wald', 'burg', 'turm', 'keller', 'himmel', 'atelier', 'gericht', 'bruecke', 'kanal'};

String _datei(String n) => File('content/stummfilm/$n.txt').readAsStringSync();

void main() {
  final blaetter = leseBlaetter(_datei('noten'));
  final programm = Kinoprogramm.aus(_datei('saal'), _datei('noten'), _datei('reste'), [for (var i = 1; i <= Kinoprogramm.anzahl; i++) _datei('$i'.padLeft(2, '0'))]);

  test('Die geretteten Bilder ergeben einen Namen', () => expect(programm.name, 'VILMASÁRKÁNY'));

  test('Jede Szene hat ihre Leute, Dinge, Geräusche und drei Blätter, von denen genau eins am besten passt', () {
    final fehler = <String>[];
    final gibt = <String>{for (final b in blaetter.keys) b};
    for (final a in programm.abende) {
      expect(a.film.length, inInclusiveRange(4, 5), reason: 'Abend ${a.nr}');
      for (final (i, s) in a.film.indexed) {
        void f(String was) => fehler.add('Abend ${a.nr} Szene ${i + 1}: $was');
        if (!_kulissen.contains(s.kulisse)) f('Kulisse ${s.kulisse}');
        if (!filmtoene.containsKey(s.ton)) f('Ton ${s.ton}');
        if (s.karte.de.isEmpty || s.karte.en.isEmpty) f('keine Karte');
        for (final l in s.leute) {
          if (l.ding ? !dingeNamen.contains(l.wer) : !puppen.containsKey(l.wer)) f('${l.wer} gibt es nicht');
          for (final x in l.aktionen) {
            if (x.was case final w? when !haltungen.contains(w)) f('${l.id}: Haltung $w');
            if (x.bis > s.laenge) f('${l.id} bis ${x.bis}, die Szene hat ${s.laenge}');
          }
          for (final (ab, _, wer) in l.gehalten) {
            if (!s.leute.any((x) => x.id == wer)) f('$wer hält ${l.id} ab $ab');
          }
        }
        for (final (ab, n) in s.akzente) {
          if (!geraeuschNamen.containsKey(n)) f('Geräusch $n');
          if (ab >= s.laenge) f('Geräusch $n nach dem Ende');
          if ([...s.pausen, ...s.wirbel].any((p) => ab > p.$1 && ab < p.$2)) f('Geräusch $n mitten in Pause oder Wirbel');
        }
        for (final (_, _, wer, _) in s.nah) {
          if (!s.leute.any((x) => x.id == wer)) f('nah $wer');
        }
        if (s.pult.length != 3 || s.pult.toSet().length != 3) f('Pult ${s.pult}');
        for (final p in s.pult) {
          if (!gibt.contains(p)) f('Blatt $p');
        }
        final wie = [for (final p in s.pult) if (blaetter[p] case final b?) s.passung(b.passt)]..sort();
        if (wie.isEmpty || wie.last < 3 || (wie.length > 1 && wie[wie.length - 2] >= wie.last)) f('Passung $wie bei ${s.pult}');
        final b = s.blende;
        if (b == null) {
          f('keine Blende');
        } else {
          final l = s.leute.where((l) => l.id == b);
          if (l.isEmpty) {
            f('Blende $b');
          } else {
            final x = l.first.bei(s.laenge - 0.1).x - s.kameraBei(s.laenge - 0.1);
            if (x < -0.35 || x > 1.65) f('Blende auf $b, ist aber bei ${x.toStringAsFixed(2)}');
          }
        }
      }
    }
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });

  test('Das beste Blatt liegt mal oben, mal in der Mitte, mal unten', () {
    final wo = [0, 0, 0];
    for (final a in programm.abende) {
      for (final s in a.film) {
        wo[s.pult.indexWhere((b) => s.passung(blaetter[b]!.passt) == 3)]++;
      }
    }
    expect(wo.every((n) => n >= 13), isTrue, reason: '$wo');
  });

  test('Gespräche: nur Leute aus dem Haus, kurze Sätze, keine Ziffern, beide Sprachen', () {
    final fehler = <String>[];
    for (final a in programm.abende) {
      for (final r in [...a.davor, ...a.danach, ...a.schluss]) {
        if (r.wer.isNotEmpty && !gesichter.containsKey(r.wer)) fehler.add('Abend ${a.nr}: ${r.wer}');
        if (r.wer.isNotEmpty && !programm.worte.leute.containsKey(r.wer)) fehler.add('Abend ${a.nr}: ${r.wer} hat keinen Namen');
        for (final t in [r.text.de, r.text.en]) {
          if (t.isEmpty || t.contains('//')) fehler.add('Abend ${a.nr}: „${r.text.de}“');
          if (t.contains(RegExp(r'\d|–|—'))) fehler.add('Abend ${a.nr}: „$t“');
          for (final satz in t.split(RegExp(r'[.!?:]+["“]?\s'))) {
            if (satz.split(' ').length > 25) fehler.add('Abend ${a.nr}, zu lang: „$satz“');
          }
        }
      }
      if (a.schluss.isEmpty || a.davor.isEmpty || a.danach.isEmpty) fehler.add('Abend ${a.nr}: Gespräch fehlt');
    }
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });

  test('Restefilme: drei Orte, eigene Tafeln, ein Blatt, das passt, und jeder lässt sich spielen', () {
    final kiste = programm.kiste, fehler = <String>[], gesehen = <String>{};
    for (final a in programm.abende) {
      for (final s in a.film) {
        if (kiste.ort(s.kulisse) == null) fehler.add('Ort ${s.kulisse}');
        for (final l in s.leute) {
          if (!l.ding && !kiste.kennt(l.wer)) fehler.add('Name ${l.wer}');
        }
      }
    }
    for (var samen = 0; samen < 400; samen++) {
      final bis = 1 + samen % 12, f = programm.reste(bis: bis, samen: samen);
      expect(f.szenen, hasLength(3));
      expect({for (final (a, i) in f.herkunft) (a, i)}, hasLength(3), reason: 'Samen $samen');
      expect(f.herkunft.every((h) => h.$1 < bis), isTrue);
      if (bis > 2) expect({for (final s in f.szenen) s.kulisse}, hasLength(3), reason: 'Samen $samen');
      expect(programm.reste(bis: bis, samen: samen).titel.de, f.titel.de);
      gesehen.add('${f.titel.de}${f.herkunft}');
      for (final s in f.szenen) {
        if (s.pult.toSet().length != 3 || !s.pult.any((b) => s.passung(blaetter[b]!.passt) == 3)) fehler.add('Samen $samen: Pult ${s.pult}');
      }
      for (final t in [f.titel, f.ende, for (final s in f.szenen) s.karte]) {
        for (final x in [t.de, t.en]) {
          if (x.isEmpty || x.contains(RegExp(r'[{}]|\d|–|—|//')) || x[0] != x[0].toUpperCase()) fehler.add('„$x“');
        }
      }
    }
    expect(gesehen.length, greaterThan(380));
    // Jede Szene geht mit jedem Blatt auf.
    for (final a in programm.abende) {
      for (final (i, s) in a.film.indexed) {
        for (final b in blaetter.values) {
          if (Partie(s, b, Stufe.alle[2]).griffe.length < 8) fehler.add('Abend ${a.nr} Szene ${i + 1} mit ${b.id}');
        }
      }
    }
    expect(fehler, isEmpty, reason: fehler.toSet().join('\n'));
  });

  test('Wer im richtigen Tempo spielt, bringt jeden Abend mit drei Sternen nach Hause', () {
    final zeilen = <String>[];
    for (final a in programm.abende) {
      var dauer = 0.0, wert = 0.0;
      for (final (i, s) in a.film.indexed) {
        final b = s.pult.map((p) => blaetter[p]!).reduce((x, y) => s.passung(y.passt) > s.passung(x.passt) ? y : x);
        final f = Finger(Partie(s, b, Stufe.alle[1]))..spiele(tempo: (w) => w);
        expect(f.werk.fertig, isTrue, reason: 'Abend ${a.nr} Szene ${i + 1}');
        dauer += f.dauer;
        wert += f.werk.note;
      }
      zeilen.add('Abend ${a.nr}: ${(dauer / 60).toStringAsFixed(1)} min, Note ${(wert / a.film.length).toStringAsFixed(2)}');
      expect(wert / a.film.length, greaterThan(0.85), reason: 'Abend ${a.nr}');
    }
    if (Platform.environment['ZEIGE'] == '1') print(zeilen.join('\n')); // ignore: avoid_print
  });

  testWidgets('Am Leuchttisch sieht man den Schnitt, und nur ein Stück passt', (t) async {
    final fehler = <String>[], zeilen = <String>[];
    await t.runAsync(() async {
      for (final a in programm.abende) {
        final tisch = a.tisch!, bilder = <int, Filmbild>{};
        Future<Uint8List> bild(Streifen s, int i) async {
          final b = bilder[s.szene] ??= Filmbild(a.film[s.szene], schaerfe: 0.4);
          final rec = ui.PictureRecorder(), c = ui.Canvas(rec)..scale(0.4);
          b.male(c, Leuchttisch.schlag(s, s.verkehrt ? s.zahl - 1 - i : i));
          final img = await rec.endRecording().toImage(160, 120);
          return (await img.toByteData())!.buffer.asUint8List();
        }

        // Anteil der Bildpunkte, die sich deutlich ändern.
        double anders(Uint8List x, Uint8List y) {
          var n = 0;
          for (var i = 0; i < x.length; i += 4) {
            if ((x[i] - y[i]).abs() + (x[i + 1] - y[i + 1]).abs() + (x[i + 2] - y[i + 2]).abs() > 90) n++;
          }
          return n / (x.length / 4) * 100;
        }

        final s = tisch.streifen, ganz = [for (var i = 0; i < s.zahl; i++) await bild(s, i)];
        final rest = [for (var i = 0; i < s.zahl; i++) if (i < tisch.schnitt || i >= tisch.schnitt + tisch.fehlt) i];
        final naht = anders(ganz[tisch.schnitt - 1], ganz[tisch.schnitt + tisch.fehlt]);
        var sonst = 0.0;
        for (var i = 1; i < rest.length; i++) {
          if (rest[i] == rest[i - 1] + 1) sonst = math.max(sonst, anders(ganz[rest[i - 1]], ganz[rest[i]]));
        }
        final vor = ganz[tisch.schnitt - 1], nach = ganz[tisch.schnitt + tisch.fehlt];
        Future<double> sprung(Streifen x) async => anders(vor, await bild(x, 0)) + anders(await bild(x, x.zahl - 1), nach);
        final gut = await sprung(tisch.richtig), schlecht = [for (final f in tisch.falsche) await sprung(f)];
        zeilen.add('Abend ${a.nr}: Naht ${naht.toStringAsFixed(1)} gegen ${sonst.toStringAsFixed(1)}, passt ${gut.toStringAsFixed(1)}, falsch ${schlecht.map((x) => x.toStringAsFixed(1)).join(' ')}');
        if (naht < sonst * 1.5 || naht < 7) fehler.add(zeilen.last);
        if (schlecht.length != 2 || schlecht.any((x) => x < gut * 1.4)) fehler.add(zeilen.last);
      }
    });
    if (Platform.environment['ZEIGE'] == '1') print(zeilen.join('\n')); // ignore: avoid_print
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });
}
