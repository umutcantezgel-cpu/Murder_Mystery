import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/schach/denken.dart';
import 'package:mordakte/schach/regeln.dart';

void main() {
  test('Alle Regeln: So viele Zugfolgen gibt es wirklich', () {
    // Bekannte Zahlen aus der Schachprogrammierung. Sie stimmen nur, wenn Rochade, Schlagen im Vorbeigehen, Verwandlung,
    // Fesselung und Schach alle stimmen.
    for (final (fen, zahlen) in const [
      ('rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -', [20, 400, 8902]),
      ('r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq -', [48, 2039, 97862]),
      ('8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - -', [14, 191, 2812, 43238]),
      ('r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq -', [6, 264, 9467]),
      ('rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ -', [44, 1486, 62379]),
    ]) {
      final b = Brett.aus(fen);
      for (final (i, n) in zahlen.indexed) {
        expect(b.zaehle(i + 1), n, reason: '$fen, Tiefe ${i + 1}');
      }
      expect(b.fen, startsWith(fen), reason: 'Danach steht alles wie vorher.');
    }
  });

  test('Matt, Patt, dreimal dieselbe Stellung und zu wenig Holz', () {
    final narr = Brett();
    for (final z in ['f2f3', 'e7e5', 'g2g4', 'd8h4']) {
      narr.ziehe(Zug.von(feldVon(z), feldVon(z.substring(2))));
    }
    expect(narr.ausgang, Ausgang.matt);
    expect(Brett.aus('7k/5Q2/6K1/8/8/8/8/8 b - -').ausgang, Ausgang.patt);
    expect(Brett.aus('7k/8/6K1/8/8/8/8/5N2 b - -').ausgang, Ausgang.zuwenig);
    final hin = Brett();
    for (var i = 0; i < 2; i++) {
      expect(hin.ausgang, Ausgang.laeuft);
      for (final z in ['g1f3', 'g8f6', 'f3g1', 'f6g8']) {
        hin.ziehe(Zug.von(feldVon(z), feldVon(z.substring(2))));
      }
    }
    expect(hin.ausgang, Ausgang.dreimal);
    hin.nimmZurueck();
    expect(hin.ausgang, Ausgang.laeuft);
  });

  test('Matt in zwei Zügen wird gefunden', () {
    final b = Brett.aus('kbK5/pp6/1P6/8/8/8/8/R7 w - -');
    expect(erzwingtMatt(b, 1), isEmpty);
    expect(erzwingtMatt(b, 2).map((z) => z.text), ['a1a6']);
  });

  test('Wer weiter vorausdenkt, gewinnt', () async {
    const schwach = Spielweise(tiefe: 1, streuung: 120, uebersieht: 0.3, ruhe: false), stark = Spielweise(tiefe: 3, streuung: 10);
    var siege = 0;
    for (var i = 0; i < 4; i++) {
      final b = Brett(), zufall = math.Random(i);
      while (b.ausgang == Ausgang.laeuft && b.zahlDerZuege < 200) {
        b.ziehe((await Denker(b, b.weiss == i.isEven ? stark : schwach, zufall).denke())!);
      }
      if (b.ausgang == Ausgang.matt && b.weiss != i.isEven) siege++;
    }
    expect(siege, greaterThanOrEqualTo(3));
  });
}
