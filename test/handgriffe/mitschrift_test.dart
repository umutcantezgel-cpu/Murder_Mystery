import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/mitschrift.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/mitschrift.dart';
import 'package:mordakte/handgriffe/mitschrift_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

/// Lässt die Musik laufen. [unten] sagt, ob der Stift zur Zeit t gedrückt ist.
List<Mitding> _hoere(MitschriftSpiel s, bool Function(double t) unten) {
  final alles = <Mitding>[?s.druecke()];
  for (var i = 0; i < 2000 && s.phase == Mitphase.hoert; i++) {
    unten(s.zeit) ? s.druecke() : s.lasse();
    s.schritt(0.02, alles.add);
  }
  return alles;
}

void main() {
  group('Regeln', () {
    test('wer mitgeht, bekommt die anderen Zettel', () {
      final s = MitschriftSpiel(mitschriftSzene);
      // Ein Mensch ist immer ein wenig zu spät.
      final was = _hoere(s, (t) => t < 9.8 || t > 13.4);
      expect(was, containsAllInOrder([Mitding.los, Mitding.zeichen, Mitding.still, Mitding.laut, Mitding.zeichen, Mitding.gelungen]));
      expect(s.phase, Mitphase.zeigt);
      expect(s.striche, hasLength(2));
      expect(s.striche.first.$2, closeTo(9.8, 0.1));
      final danach = <Mitding>[];
      for (var i = 0; i < 200; i++) {
        s.schritt(0.05, danach.add);
      }
      expect(danach, [Mitding.sucht]);
      expect(s.kreise(0, 0.8), Mitding.falsch, reason: 'Ganz am Anfang war gestern auch ein Mond.');
      expect(s.kreise(-1, 4), Mitding.falsch);
      expect(s.kreise(-1, 11), Mitding.gefunden);
      expect(s.kreise(-1, 11.4), Mitding.schon);
      expect(s.kreise(0, 9), Mitding.geschafft);
      for (var i = 0; i < 40; i++) {
        s.schritt(0.05, danach.add);
      }
      expect((s.fertig, danach.last, s.ergebnis.guete), (true, Mitding.fertig, 3));
    });

    test('einfach drauflos geht nicht, und jeder Versuch macht es leichter', () {
      final s = MitschriftSpiel(mitschriftSzene);
      expect(_hoere(s, (_) => true).last, Mitding.zuviel);
      expect(s.phase, Mitphase.bereit);
      expect(_hoere(s, (_) => false).last, Mitding.luecke);
      expect(_hoere(s, (t) => t % 1 < 0.5).last, Mitding.gelungen, reason: 'Beim dritten Mal reicht die Hälfte.');
      expect(_hoere(MitschriftSpiel(mitschriftSzene), (t) => t % 1 < 0.5).last, Mitding.luecke);
    });

    test('hängt die Platte, kommt das Wort immer wieder', () {
      final b = MitschriftSpiel(mitschriftSzene).blaetter.single;
      expect(b.zeichen.length, inInclusiveRange(20, 26));
      for (var i = 1; i < b.zeichen.length; i++) {
        expect(b.zeichen[i] - b.zeichen[i - 1], closeTo(0.769, 0.001));
      }
      expect(b.zeichen.last, lessThan(b.laenge));
    });

    test('ein ganzer Zettel zählt überall', () {
      final s = MitschriftSpiel(const {
        'klang': 'quelle_fegen',
        'folge': [1.5, -1.2, 2],
        'blaetter': [
          {'name': 'Montag', 'folge': [2.5, -1.2, 1]},
          {'name': 'Dienstag', 'folge': [1.5, -1.2, 2]},
        ],
        'ziele': [
          {'blatt': 1, 'text': 'Genau.'},
        ],
      });
      _hoere(s, (t) => s.vorlage.bei(t)?.laut ?? false);
      expect(s.kreise(-1, 1), Mitding.falsch, reason: 'Man darf auch schon beim Austeilen zeigen.');
      expect(s.kreise(0, 1), Mitding.falsch);
      expect(s.kreise(1, 4.6), Mitding.geschafft);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, mitschriftSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Mitschreiben)) as dynamic, s = z.spiel as MitschriftSpiel, p = z.plan as Mitschriftplan, u = z.einheit as double;
      final schirm = Offset.zero & groesse;
      for (final b in [p.eigen, ...p.andere]) {
        final r = Rect.fromLTRB(b.left * u, b.top * u, b.right * u, b.bottom * u);
        expect(schirm.contains(r.topLeft) && schirm.contains(r.bottomRight), isTrue, reason: 'Der Zettel liegt auf dem Bildschirm: $r');
        expect(r.height, greaterThan(40));
      }
      expect(p.eigen.overlaps(p.andere.single), isFalse);
      expect(p.eigen.overlaps(p.szene), isFalse, reason: 'Man sieht, was drüben geschieht.');

      // Drücken darf man überall. Hier am Rand des Zettels.
      final f = await t.startGesture(p.eigen.bottomCenter * u);
      await warte(t, 2);
      expect(s.phase, Mitphase.hoert);
      for (var i = 0; i < 400 && !(s.jetzt?.laut == false); i++) {
        await warte(t, 1);
      }
      await f.up();
      for (var i = 0; i < 200 && s.jetzt?.laut == false; i++) {
        await warte(t, 1);
      }
      final f2 = await t.startGesture(p.eigen.center * u);
      for (var i = 0; i < 200 && s.phase == Mitphase.hoert; i++) {
        await warte(t, 1);
      }
      await f2.up();
      await warte(t, 3);
      expect(s.phase, Mitphase.zeigt);
      expect(find.text('Das hier ist von gestern.'), findsOneWidget);
      await warte(t, 140);
      expect(s.phase, Mitphase.sucht);

      // Einmal tippen, einmal einen Kringel ziehen.
      await t.tapAt(Offset(p.x(0, 0.6), p.andere.single.center.dy) * u);
      await warte(t, 2);
      expect(s.fehler, 1);
      await t.tapAt(Offset(p.x(-1, 11), p.eigen.center.dy) * u);
      await warte(t, 2);
      expect(s.ziele.first.gefunden, isNotNull);
      final m = Offset(p.x(0, 9), p.andere.single.center.dy), k = await t.startGesture((m + const Offset(5, 0)) * u);
      for (var i = 1; i <= 12; i++) {
        await k.moveTo((m + Offset.fromDirection(i * 0.52, 5)) * u);
        await warte(t, 1);
      }
      await k.up();
      await warte(t, 45);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('mitschrift-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, mitschriftSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Mitschreiben)) as dynamic, s = z.spiel as MitschriftSpiel, p = z.plan as Mitschriftplan;
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 400 && !(s.jetzt?.laut == false); i++) {
      await warte(t, 1);
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 200 && s.jetzt?.laut == false; i++) {
      await warte(t, 1);
    }
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 200 && s.phase == Mitphase.hoert; i++) {
      await warte(t, 1);
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 140);
    expect(s.phase, Mitphase.sucht);
    for (final ziel in [Offset(p.x(-1, 11), p.eigen.center.dy), Offset(p.x(0, 8), p.andere.single.center.dy)]) {
      for (final (minus, plus, d) in [(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, 0), (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, 1)]) {
        double fehlt() => d == 0 ? ziel.dx - (z.zeiger as Offset).dx : ziel.dy - (z.zeiger as Offset).dy;
        if (fehlt().abs() < 0.5) continue;
        final k = fehlt() < 0 ? minus : plus, war = fehlt().sign;
        await t.sendKeyDownEvent(k);
        for (var i = 0; i < 160 && fehlt().sign == war && fehlt().abs() > 0.4; i++) {
          await warte(t, 1);
        }
        await t.sendKeyUpEvent(k);
      }
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await warte(t, 2);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await warte(t, 3);
    }
    expect(s.geschafft, isTrue);
  });

  testWidgets('nur mit Tipps geht es auch', (t) async {
    await zeigeHandgriff(t, mitschriftSzene, onFertig: (_) {});
    final z = t.state(find.byType(Mitschreiben)) as dynamic, s = z.spiel as MitschriftSpiel;
    s.tipp();
    for (var i = 0; i < 800 && s.phase != Mitphase.sucht; i++) {
      await warte(t, 1);
    }
    expect(s.versuche, 1, reason: 'Der Stift schreibt von selbst richtig mit.');
    for (var i = 0; i < 4; i++) {
      s.tipp();
      await warte(t, 5);
    }
    await warte(t, 40);
    expect(s.fertig, isTrue);
  });
}
