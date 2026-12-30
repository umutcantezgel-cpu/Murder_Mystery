import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/radiobau.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/radiobau.dart';
import 'package:mordakte/handgriffe/radiobau_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

const _bretter = [Rect.fromLTWH(1.6, 22, 53.5, 45), Rect.fromLTWH(1.8, 14, 66, 30.6), Rect.fromLTWH(1.8, 10.6, 60, 40), Rect.fromLTWH(1.6, 20, 48, 38)];

Iterable<List<Radioplatz>> _folgen(List<Radioplatz> l) sync* {
  if (l.isEmpty) yield const [];
  for (final x in l) {
    for (final r in _folgen([...l]..remove(x))) {
      yield [x, ...r];
    }
  }
}

RadiobauSpiel _neu({int brett = 0, Map<String, Object?> dazu = const {}}) {
  final s = RadiobauSpiel({...radiobauSzene, ...dazu});
  return s..brett = Radiobrett(_bretter[brett], s.folge);
}

void _legeAlle(RadiobauSpiel s) {
  for (final t in s.teile.where((t) => t.platz != null)) {
    s.lege(t, t.platz!);
  }
}

Klemme _k(Radioplatz p, {required bool rechts}) => klemmen.firstWhere((k) => k.platz == p && k.rechts == rechts);

void _still(Radioding _, {Radioteil? teil, Kristallfleck? fleck}) {}

void main() {
  group('Regeln', () {
    test('nur was taugt, bleibt liegen', () {
      final s = _neu(), socken = s.teile[1], eier = s.teile[2];
      expect(s.lege(socken, Radioplatz.antenne), Radioding.unnuetz);
      expect(s.lege(eier, Radioplatz.lautsprecher), Radioding.woanders);
      expect((socken.sitzt, eier.sitzt, s.irrtum), (false, false, 2));
      expect(s.lege(eier, Radioplatz.antenne), Radioding.sitzt);
      expect(s.lege(eier, Radioplatz.antenne), isNull);
      expect(s.lege(s.teile[0], Radioplatz.antenne), isNull, reason: 'dort liegt schon etwas');
      expect([for (final i in const [0, 3, 4]) s.lege(s.teile[i], s.teile[i].platz!)], [Radioding.sitzt, Radioding.sitzt, Radioding.alle]);
      expect((s.phase, s.sitzen), (Radiophase.draehte, 4));
    });

    test('jede Anordnung lässt sich verdrahten, ohne dass sich etwas berührt', () {
      for (final (i, r) in _bretter.indexed) {
        for (final f in _folgen(Radioplatz.values)) {
          for (final plus in const [true, false]) {
            final b = Radiobrett(r, f), l = RadiobauSpiel.loesung(b, plusRechts: plus), grund = '$i $f $plus';
            expect(l, hasLength(4), reason: grund);
            for (final (n, x) in l!.indexed) {
              for (final p in x.weg.skip(6).take(math.max(0, x.weg.length - 12))) {
                expect(b.kasten.values.any((k) => k.contains(p)), isFalse, reason: grund);
              }
              for (final y in l.skip(n + 1)) {
                final nah = x.weg.map((p) => y.weg.map((q) => (p - q).distance).reduce(math.min)).reduce(math.min);
                expect(nah, greaterThan(0.8), reason: '$grund $n');
              }
            }
          }
        }
      }
    });

    test('Drähte: um die Teile herum, nie aneinander, und die Batterie richtig herum', () {
      final s = _neu();
      _legeAlle(s);
      // Oben links die Antenne, oben rechts der Lautsprecher, unten links die Batterie, unten rechts der Detektor.
      final b = s.brett, ar = _k(Radioplatz.antenne, rechts: true), al = _k(Radioplatz.antenne, rechts: false), sl = _k(Radioplatz.strom, rechts: false), sr = _k(Radioplatz.strom, rechts: true);
      final ll = _k(Radioplatz.lautsprecher, rechts: false), lr = _k(Radioplatz.lautsprecher, rechts: true), dl = _k(Radioplatz.detektor, rechts: false), dr = _k(Radioplatz.detektor, rechts: true);
      expect(s.spanne(ar, ll), Radioding.quer);
      expect(s.spanne(sl, ll), Radioding.verpolt);
      expect(s.spanne(sr, al), Radioding.verpolt);
      expect(s.irrtum, 3);
      expect(s.spanne(sr, ll), Radioding.draht);
      expect(s.spanne(sr, al), Radioding.belegt);
      expect(s.spanne(_k(Radioplatz.lautsprecher, rechts: true), dr), Radioding.draht);
      expect(s.spanne(dl, lr), Radioding.belegt);
      // Quer hinüber geht nicht: Dort liegt schon einer.
      expect(s.fasse(ar), isNull);
      Radioding? was;
      for (var i = 1; i <= 20 && was == null; i++) {
        was = s.ziehe(Offset.lerp(b.ort(ar), b.ort(dl), i / 20)!);
      }
      expect(was, Radioding.kurz);
      expect((s.zug, s.draehte.length, s.seitFunke), (null, 2, 0));
      // Mitten durch ein Teil geht es auch nicht: Der Draht bleibt davor hängen.
      s.fasse(sl);
      s.ziehe(b.kasten[Radioplatz.strom]!.center);
      expect(b.kasten[Radioplatz.strom]!.contains(s.zug!.weg.last), isFalse);
      expect(s.lasse(b.kasten[Radioplatz.strom]!.center), Radioding.los);
      expect((s.zug, s.draehte.length), (null, 2));
      // Ein Tipp auf den Draht nimmt ihn ab.
      final m = s.draehte.first.weg;
      expect(s.trenne(m[m.length ~/ 2], 1), Radioding.ab);
      expect(s.draehte, hasLength(1));
      expect(s.trenne(const Offset(-50, -50), 1), isNull);
    });

    test('wer zurückfährt, wickelt den Draht wieder auf', () {
      final s = _neu();
      _legeAlle(s);
      final von = _k(Radioplatz.antenne, rechts: true), o = s.brett.ort(von);
      s
        ..fasse(von)
        ..ziehe(o + const Offset(0, 9));
      final lang = Radiobrett.laenge(s.zug!.weg);
      s.ziehe(o + const Offset(0, 3));
      expect(Radiobrett.laenge(s.zug!.weg), lessThan(lang - 4));
    });

    test('die Drähte wandern mit, wenn das Gerät gedreht wird', () {
      final s = _neu();
      _legeAlle(s);
      s.spanne(_k(Radioplatz.antenne, rechts: false), _k(Radioplatz.strom, rechts: false));
      s.brett = Radiobrett(_bretter[1], s.folge);
      final d = s.draehte.single;
      expect(d.weg.first, s.brett.ort(d.a));
      expect(d.weg.last, s.brett.ort(d.b));
      expect(d.weg.every(_bretter[1].inflate(0.5).contains), isTrue);
    });

    test('auf dem Kristall: falsche Stelle, richtige Stelle, wegrutschen, halten', () {
      final s = _neu(), was = <Radioding>[];
      _legeAlle(s);
      for (final d in RadiobauSpiel.loesung(s.brett, plusRechts: true)!) {
        s.spanne(d.a, d.b);
      }
      expect(s.phase, Radiophase.kristall);
      void warte(double sek) {
        for (var i = 0; i < sek * 20; i++) {
          s.schritt(0.05, (w, {teil, fleck}) => was.add(w));
        }
      }

      expect(s.flecken.map(s.klar), everyElement(isFalse), reason: 'am Anfang rauscht es nur');
      s.setze(s.flecken[1].ort);
      warte(1);
      expect(was, [Radioding.fleck]);
      warte(3);
      expect(was, [Radioding.fleck], reason: 'das sagt man nur einmal');
      s.setze(s.gesucht.ort);
      warte(1.5);
      expect(was.skip(1), [Radioding.da, Radioding.rutscht]);
      expect(s.klar(s.gesucht), isFalse);
      warte(4);
      expect(s.halt, greaterThan(1.2), reason: 'was man schon gehalten hat, bleibt');
      for (var i = 0; i < 2; i++) {
        s.setze(s.gesucht.ort);
        warte(1.6);
      }
      expect(was.last, Radioding.geschafft);
      warte(2);
      expect((s.fertig, s.irrtum), (true, 0));
    });

    test('mit Tipps kommt jeder ans Ziel, auch wenn die Drähte wirr liegen', () {
      for (var brett = 0; brett < 4; brett++) {
        for (final f in _folgen(Radioplatz.values)) {
          final s = _neu(brett: brett, dazu: {'plaetze': f.map((p) => p.name).join(','), 'plus': brett.isEven ? 'links' : 'rechts'});
          _legeAlle(s);
          // Ein Draht, der einmal ganz außen herum geht.
          final a = _k(Radioplatz.antenne, rechts: brett.isEven), b = _k(Radioplatz.detektor, rechts: true);
          s.fasse(a);
          final r = _bretter[brett].deflate(1.5);
          for (final p in [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft, s.brett.ort(b)]) {
            s.ziehe(p);
          }
          s.lasse(s.brett.ort(b));
          for (var i = 0; i < 1500 && !s.fertig; i++) {
            if (i % 60 == 0) s.tipp(_still);
            s.schritt(0.05, _still);
          }
          expect(s.fertig, isTrue, reason: '$brett $f');
        }
      }
    });

    test('jeder Klang und jedes Bild ist da', () {
      final da = {for (final f in Directory('assets/klang').listSync(recursive: true)) f.uri.pathSegments.last};
      for (final k in const ['pfeifton', 'funk', 'uhren', 'gulasch', 'bienen', 'grammophon', 'geige', 'jukebox', 'rauschen']) {
        expect(da, contains('quelle_$k.ogg'));
      }
      for (final w in const ['eierschneider', 'kristall', 'katzengold', 'drahtbuegel', 'kuchengitter', 'schirmgestell', 'zitronenbatterie']) {
        expect(fundstuecke, contains(w));
      }
    });
  });

  Future<void> fahre(WidgetTester t, List<Offset> weg, double u) async {
    final f = await t.startGesture(weg.first * u);
    for (final p in weg.skip(1)) {
      await f.moveTo(p * u);
      await t.pump(const Duration(milliseconds: 16));
    }
    await f.up();
    await warte(t, 3);
  }

  List<Offset> gerade(Offset a, Offset b) => [for (var i = 0; i <= 8; i++) Offset.lerp(a, b, i / 8)!];

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('Tablet', Size(1024, 768)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, radiobauSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Radiobau)) as dynamic, s = z.spiel as RadiobauSpiel, p = z.plan as Radioplan, u = z.einheit as double;
      for (final x in s.teile.where((x) => x.platz != null)) {
        final von = p.daheim[x.nr].mitte, hin = p.auf[x.platz!]!;
        // Die einen zieht man, die anderen tippt man an.
        if (x.nr.isEven) {
          await fahre(t, gerade(von, hin + const Offset(0, 1)), u);
        } else {
          await t.tapAt(von * u);
          await warte(t, 2);
          await t.tapAt(hin * u);
          await warte(t, 2);
        }
        expect(x.sitzt, isTrue, reason: x.name);
      }
      expect(s.phase, Radiophase.draehte);
      for (final (i, d) in RadiobauSpiel.loesung(s.brett, plusRechts: s.plusRechts)!.indexed) {
        if (i.isEven) {
          await fahre(t, [for (var k = 0; k < d.weg.length; k += 2) d.weg[k], d.weg.last], u);
        } else {
          await t.tapAt(s.brett.ort(d.a) * u);
          await warte(t, 2);
          await t.tapAt(s.brett.ort(d.b) * u);
          await warte(t, 2);
        }
        expect(s.draehte, hasLength(i + 1), reason: '$i');
      }
      expect(s.phase, Radiophase.kristall);
      await warte(t, 10);
      // Erst angetippt, dann dreimal geschoben.
      await t.tapAt(p.vomKristall(s.gesucht.ort) * u);
      await warte(t, 2);
      expect(s.klar(s.gesucht), isTrue);
      for (var i = 0; i < 4 && !s.geschafft; i++) {
        await warte(t, 34);
        if (s.geschafft) break;
        final weg = (s.gesucht.ort - s.nadel) * p.lupe, m = p.glas.center;
        await fahre(t, gerade(m - weg / 2, m + weg / 2), u);
      }
      await warte(t, 60);
      expect((s.fertig, s.irrtum), (true, 0));
      await t.tap(find.byKey(const Key('radiobau-fertig')));
      await warte(t, 4);
      expect((ergebnis!.geschafft, ergebnis!.guete), (true, 3));
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, radiobauSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Radiobau)) as dynamic, s = z.spiel as RadiobauSpiel, p = z.plan as Radioplan;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, wert) in [
        (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx),
        (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy),
      ]) {
        for (var i = 0; i < 80; i++) {
          final d = wert(ziel) - wert(z.zeiger as Offset);
          if (d.abs() < 1) break;
          final k = d < 0 ? minus : plus;
          await t.sendKeyDownEvent(k);
          await t.pump(Duration(milliseconds: d.abs() > 6 ? 50 : 16));
          await t.sendKeyUpEvent(k);
          await t.pump(const Duration(milliseconds: 16));
        }
      }
    }

    Future<void> druck() async {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 4);
    }

    // Der erste Druck nimmt das erste Teil, der zweite legt es hin.
    await druck();
    expect(z.zeigerSichtbar, isTrue);
    for (final x in s.teile.where((x) => x.platz != null)) {
      if (x.nr > 0) {
        await hin(p.daheim[x.nr].mitte);
        await druck();
      }
      await hin(p.auf[x.platz!]!);
      await druck();
      expect(x.sitzt, isTrue, reason: x.name);
    }
    for (final d in RadiobauSpiel.loesung(s.brett, plusRechts: s.plusRechts)!) {
      await hin(s.brett.ort(d.a));
      await druck();
      await hin(s.brett.ort(d.b));
      await druck();
    }
    expect((s.phase, s.irrtum), (Radiophase.kristall, 0));
    await warte(t, 10);
    await hin(p.vomKristall(s.gesucht.ort));
    await druck();
    expect(s.klar(s.gesucht), isTrue);
  });
}
