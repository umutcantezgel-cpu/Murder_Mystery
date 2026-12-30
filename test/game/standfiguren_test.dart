import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte/game/standfiguren.dart';
import 'package:mordakte_core/mordakte_core.dart';

/// Im Browser werden Leute, die nur dastehen, der Reihe nach neu gemalt.
void main() {
  Canvas leinwand() => Canvas(PictureRecorder())
    ..scale(1.5)
    ..translate(10.3, 7.7);
  Rect feld(Offset o) => Rect.fromLTRB(o.dx - 24, o.dy - 80, o.dx + 24, o.dy + 10);

  /// Ein Bild mit [leute]; gibt zurück, wer dabei neu gemalt wurde.
  Set<String> bild(Standfiguren s, Iterable<String> leute, {double zeichnet = 5, bool geht = false, Object stand = 0, double blick = 0, bool starr = false}) {
    final neu = <String>{};
    final c = leinwand();
    s.beginne(c, zeichnet, geht: geht);
    for (final (i, id) in leute.indexed) {
      final o = Offset(i * 40, 100);
      // Zwei bewegte Stellen können dieselbe Figur zeigen.
      for (var k = 0; k < 2; k++) {
        s.zeige(c, id, o, feld(o), starr: starr, stand: stand, blick: blick, malen: (c) {
          expect(neu.add(id), isTrue, reason: 'höchstens einmal je Bild');
          c.drawRect(feld(o), Paint());
        });
      }
    }
    return neu;
  }

  test('Zwei Leute je Bild, und jeder kommt dran', () {
    final s = Standfiguren();
    final alle = {'a', 'b', 'c', 'd', 'e'};
    expect(bild(s, alle), alle, reason: 'beim ersten Mal alle');
    for (var runde = 0; runde < 4; runde++) {
      final dran = [for (var i = 0; i < 3; i++) bild(s, alle)];
      expect(dran.every((d) => d.length == 2), isTrue);
      expect(dran.expand((d) => d).toSet(), alle);
    }
    expect(bild(s, alle, zeichnet: 40), hasLength(1), reason: 'ein langsamer Rechner malt weniger');
    expect([for (var i = 0; i < 4; i++) bild(s, alle, zeichnet: 90).length], unorderedEquals([0, 0, 1, 1]));
    expect([for (var i = 0; i < 10; i++) bild(s, alle, zeichnet: 40, geht: true).length].reduce((a, b) => a + b), 2, reason: 'erst die eigenen Schritte');
    s.vergiss();
  });

  test('Stehen viele in einem Feld, wird je Aufnahme nur neu gemalt, wer dran ist', () {
    final s = Standfiguren(), alle = [for (var i = 0; i < 12; i++) 'p$i'];
    Set<String> aufnahme({double zeichnet = 5, bool geht = true, String? anders, double blick = 0}) {
      final neu = <String>{};
      s.beginne(leinwand(), zeichnet, geht: geht);
      s.imFeld(2, () {
        for (final (i, id) in alle.indexed) {
          final o = Offset(i * 40, 100);
          s.zeige(leinwand(), id, o, feld(o), stand: id == anders ? 'liest' : 0, blick: blick, malen: (c) {
            neu.add(id);
            c.drawRect(feld(o), Paint());
          });
        }
      }, wer: alle, dreht: {for (final id in alle) if (s.willSichDrehen(id, blick)) id});
      return neu;
    }

    expect(aufnahme(), alle.toSet(), reason: 'beim ersten Mal alle');
    for (var i = 0; i < 8; i++) {
      aufnahme();
    }
    final runde = [for (var i = 0; i < 4; i++) aufnahme()];
    expect(runde.every((r) => r.length == 3), isTrue, reason: '$runde');
    expect(runde.expand((r) => r).toSet(), alle.toSet());
    expect(aufnahme(zeichnet: 40), hasLength(1), reason: 'ein langsamer Rechner malt weniger');
    expect(aufnahme(zeichnet: 40, geht: false), hasLength(2));
    final dran = aufnahme(zeichnet: 40, anders: 'p5');
    expect(dran, contains('p5'), reason: 'das muss man sofort sehen');
    expect(dran.length, lessThanOrEqualTo(2));
    aufnahme();
    // Alle drehen sich zum Detektiv: einer nach dem anderen, bis niemand mehr wartet.
    final gedreht = <String>{};
    var bilder = 0;
    while (alle.any((id) => s.willSichDrehen(id, 1)) && ++bilder < 40) {
      final neu = aufnahme(zeichnet: 40, blick: 1);
      expect(neu, hasLength(1), reason: 'sonst hakt das Bild');
      gedreht.addAll(neu);
    }
    expect(gedreht, alle.toSet());
    expect(bilder, alle.length);
    s.vergiss();
    expect(aufnahme(), alle.toSet());
    s.vergiss();
  });

  test('Wer am Rand in zwei Feldern steht, erstarrt nicht', () {
    final s = Standfiguren(), wieOft = <String, int>{};
    for (var i = 0; i < 40; i++) {
      s.beginne(leinwand(), 5);
      // Die Felder kommen abwechselnd an die Reihe, „rand“ steht in beiden.
      final wer = i.isEven ? ['a', 'b', 'c', 'rand'] : ['rand', 'd', 'e', 'f'];
      s.imFeld(2, () {
        for (final id in wer) {
          s.zeige(leinwand(), id, const Offset(50, 100), feld(const Offset(50, 100)), stand: 0, blick: 0, malen: (c) => wieOft[id] = (wieOft[id] ?? 0) + 1);
        }
      }, wer: wer);
    }
    expect(wieOft.keys.toSet(), {'a', 'b', 'c', 'd', 'e', 'f', 'rand'});
    expect(wieOft.values.every((n) => n > 8), isTrue, reason: '$wieOft');
    s.vergiss();
  });

  test('Wer etwas anderes tut oder sich umdreht, ist sofort zu sehen', () {
    final s = Standfiguren();
    final alle = {'a', 'b', 'c', 'd', 'e'};
    bild(s, alle);
    expect(bild(s, alle, stand: 'liest'), alle);
    expect(bild(s, alle, stand: 'liest', blick: 0.4), alle);
    expect(bild(s, alle, stand: 'liest', blick: 0.42), hasLength(2));
    s.vergiss();
  });

  test('Eine Figur, an der sich nichts regt, wird nur einmal gemalt', () {
    final s = Standfiguren();
    expect(bild(s, ['ich'], starr: true), {'ich'});
    for (var i = 0; i < 5; i++) {
      expect(bild(s, ['ich'], starr: true), isEmpty);
    }
    expect(bild(s, ['ich'], starr: true, blick: 0.01), {'ich'});
    s.vergiss();
  });

  test('Wer geradeaus geht, wird nach dem ersten Doppelschritt nicht mehr gemalt', () {
    final s = Standfiguren();
    var walk = 0.0;
    int geht(int bilder, {double blick = 0, double dreht = 0, Object stand = 0}) {
      var gemalt = 0;
      for (var i = 0; i < bilder; i++) {
        final c = leinwand(), o = Offset(i * 3.0, 100);
        s.beginne(c, 5);
        s.gehe(c, 'a', o, feld(o), walk: walk += 2 * math.pi / Standfiguren.schritte, blick: blick += dreht, stand: stand, malen: (c, walk) => gemalt++);
      }
      return gemalt;
    }

    expect(geht(1), 1, reason: 'im ersten Bild weiß noch niemand, ob er sich dreht');
    expect(geht(Standfiguren.schritte), Standfiguren.schritte);
    expect(geht(100), 0);
    expect(geht(10, dreht: 0.1), 10, reason: 'in der Drehung sieht jedes Bild anders aus');
    expect(geht(Standfiguren.schritte + 1, stand: 'mit Koffer'), greaterThanOrEqualTo(Standfiguren.schritte));
    s.vergiss();
  });

  test('Das aufgehobene Bild sieht aus wie die Figur selbst', () async {
    const o = Offset(61.4, 95.2), groesse = Size(180, 180);
    final maler = FigurePainter(), look = FigureLook.fromLook(const LookDef());
    Future<ByteData> male(void Function(Canvas c) figur) async {
      final r = PictureRecorder();
      final c = Canvas(r)
        ..drawColor(const Color(0xFF806040), BlendMode.src)
        ..scale(1.5)
        ..translate(-3.35, 6.6);
      figur(c);
      final b = r.endRecording().toImageSync(groesse.width.round(), groesse.height.round());
      final d = (await b.toByteData())!;
      b.dispose();
      return d;
    }

    void figur(Canvas c) => maler.standing(c, o, look, facing: 0.8);
    final direkt = await male(figur);
    final s = Standfiguren();
    final gehoben = await male((c) {
      s.beginne(c, 5);
      s.zeige(c, 'a', o, feld(o), stand: 0, blick: 0, malen: figur);
    });
    var weit = 0, summe = 0;
    for (var i = 0; i < direkt.lengthInBytes; i++) {
      final d = (direkt.getUint8(i) - gehoben.getUint8(i)).abs();
      weit = math.max(weit, d);
      summe += d;
    }
    expect(summe / direkt.lengthInBytes, lessThan(0.3));
    expect(weit, lessThan(24), reason: 'nur Rundung an den Rändern');
    s.vergiss();
  });
}
