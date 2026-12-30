import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/film.dart';
import 'package:mordakte/stummfilm/noten.dart';
import 'package:mordakte/stummfilm/partie.dart';

import 'finger.dart';

void main() {
  final blaetter = leseBlaetter(File('content/stummfilm/noten.txt').readAsStringSync());

  test('Alle Blätter lassen sich spielen: Töne im Umfang des Klaviers, für jede Hand genug zu tun', () {
    expect(blaetter.length, greaterThanOrEqualTo(24));
    for (final b in blaetter.values) {
      expect(b.passt, isNotEmpty, reason: b.id);
      for (final t in [...b.rechts, ...b.links]) {
        expect(t.midi, inInclusiveRange(31, 98), reason: '${b.id} Schlag ${t.schlag}');
      }
      for (final s in Stufe.alle) {
        final g = grade(b, s).griffe;
        expect(g.every((x) => x.bahn >= 0 && x.bahn < s.bahnen), isTrue, reason: b.id);
        // Jede Taste kommt vor, und zwischen zwei Anschlägen bleibt Zeit.
        expect(g.map((x) => x.bahn).toSet().length, s.bahnen, reason: '${b.id} Stufe ${s.nr}');
        for (var i = 1; i < g.length; i++) {
          expect((g[i].schlag - g[i - 1].schlag) * 60 / b.tempo, greaterThan(s.abstand - 0.01), reason: '${b.id} Stufe ${s.nr} bei ${g[i].schlag}');
        }
        if (Platform.environment['ZEIGE'] == '1') {
          // ignore: avoid_print
          print('${b.id.padRight(14)} Stufe ${s.nr}: ${g.length} Anschläge in ${(b.laenge * 60 / b.tempo).toStringAsFixed(1)} s');
        }
      }
    }
  });

  Szene szene([int laenge = 64]) {
    final s = Szene('dach', 'nacht'), l = Szenenleser(s);
    for (final z in ['laenge $laenge', 'will schleichen 3 gefahr 2', 'figur nachtigall 0.2', '0-16 nachtigall schleicht x 0.6', '! 17 donner', '17 nachtigall erschrickt', 'pause 20-24', 'wirbel 30-36', 'tempo 40 1.25']) {
      l.lies(z);
    }
    return s;
  }

  test('Was im Film geschieht, fällt genau auf einen Anschlag', () {
    for (final b in blaetter.values) {
      for (final s in Stufe.alle) {
        final p = Partie(szene(), b, s);
        final a = p.griffe.where((g) => g.akzent == 'donner').toList();
        expect(a, hasLength(1), reason: '${b.id} ${s.nr}');
        expect(p.film(a.single.schlag), closeTo(17, 0.01), reason: b.id);
        // Vorwärts und nie zurück, vom Anfang bis zum Ende.
        var vorher = -1.0;
        for (var m = 0.0; m <= p.laenge; m += 0.25) {
          expect(p.film(m), greaterThan(vorher), reason: '${b.id} bei $m');
          vorher = p.film(m);
        }
        expect(p.film(p.laenge), closeTo(64, 0.01));
        // In der Pause ist nichts zu tun, der Wirbel ist ein einziger langer Griff.
        expect(p.griffe.where((g) => p.film(g.schlag) > 20.2 && p.film(g.schlag) < 23.8), isEmpty, reason: b.id);
        expect(p.griffe.where((g) => g.halten > 0), hasLength(1), reason: b.id);
      }
    }
  });

  test('Der Film folgt den Fingern', () {
    final b = blaetter['stufe']!, s = Stufe.alle[1];
    // Genau im Takt: glatt, volles Haus, richtiges Tempo bis auf die Stelle, an der es schneller werden soll.
    final brav = Finger(Partie(szene(), b, s))..spiele(tempo: (w) => w);
    expect(brav.werk.fertig, isTrue);
    expect(brav.werk.sauber, greaterThan(0.95));
    expect(brav.werk.imTempo, greaterThan(0.9));
    expect(brav.werk.publikum, greaterThan(0.8));
    expect(brav.gehoert, contains('donner'));
    // Zu schnell: Der Film rennt mit, sauber ist es trotzdem.
    final hastig = Finger(Partie(szene(), b, s))..spiele(tempo: (w) => w * 1.4);
    expect(hastig.dauer, lessThan(brav.dauer * 0.84));
    expect(hastig.werk.imTempo, lessThan(0.35));
    expect(hastig.werk.sauber, greaterThan(0.7));
    // Wer nicht spielt, dem brennt der Film durch, und es geht vorher weiter.
    final muede = Finger(Partie(szene(), b, s))..spiele(tempo: (w) => w, schlaeftBei: 12);
    expect(muede.gehoert, contains('brennt'));
    expect(muede.werk.fertig, isTrue);
    // Mit Geduld wartet er.
    final ruhig = Finger(Partie(szene(), b, s), geduldig: true)..spiele(tempo: (w) => w, schlaeftBei: 12);
    expect(ruhig.gehoert, isNot(contains('brennt')));
    // Das falsche Blatt: Das Publikum lacht, auch wenn alles stimmt.
    final falsch = Finger(Partie(szene(), blaetter['cancan']!, s))..spiele(tempo: (w) => w);
    expect(falsch.werk.publikum, lessThan(0.5));
    expect(falsch.werk.note, lessThan(brav.werk.note - 0.3));
  });

  test('Das Walzenklavier spielt jede Partie allein zu Ende', () {
    for (final b in blaetter.values) {
      final p = Partie(szene(), b, Stufe.alle.first);
      final f = Finger(p, selbst: true)..spiele(tempo: (w) => w);
      expect(f.werk.fertig, isTrue, reason: b.id);
      expect(f.werk.treffer, p.griffe.length, reason: b.id);
    }
  });

  test('Zu zweit: Eine Person dreht, eine spielt, und manchmal klemmt der Film', () {
    final p = Partie(szene(110), blaetter['stufe']!, Stufe.alle[1]);
    for (final tasten in [false, true]) {
      final gut = Zwei(p, tasten: tasten)..drehe();
      expect(gut.werk.fertig, isTrue);
      expect(gut.gehoert, contains('klemmt'));
      expect(gut.gehoert, contains('donner'));
      expect(gut.werk.note, greaterThan(0.93), reason: 'tasten $tasten');
      expect(gut.werk.publikum, greaterThan(0.8));
    }
    // Wer an der Kurbel trödelt oder rast, verdirbt den Abend auch dem besten Klavier.
    for (final hand in [0.7, 1.4]) {
      final schief = Zwei(p)..drehe(hand: hand);
      expect(schief.werk.sauber, greaterThan(0.95));
      expect(schief.werk.note, lessThan(0.7));
    }
    // Ohne Klavier läuft der Film weiter, aber der Saal schläft ein.
    final stumm = Zwei(p)..drehe(spielt: false);
    expect(stumm.werk.fertig, isTrue);
    expect(stumm.werk.publikum, lessThan(0.2));
    // Klemmt es lange, hält nur das Klavier den Film vom Brennen ab.
    expect((Zwei(p)..drehe(schreck: 6)).gehoert, isNot(contains('brennt')));
    expect((Zwei(p)..drehe(schreck: 6, spielt: false)).gehoert, contains('brennt'));
    // Das Walzenklavier spielt auch zur Kurbel, und der geduldige Saal wartet auf jede Note.
    final walze = Zwei(p, selbst: true)..drehe();
    expect(walze.werk.treffer, p.griffe.length);
    expect(walze.werk.note, greaterThan(0.93));
    expect((Zwei(p, geduldig: true)..drehe()).werk.patzer, 0);
  });
}
