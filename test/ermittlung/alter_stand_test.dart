import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/stand.dart';

/// Ein Zwischenstand aus einer älteren Fassung des Kapitels darf es nie versperren.
void main() {
  final kapitel = Kapitel({
    'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
    'start': 'a',
    'ziele': [
      {'id': 'z1', 'text': 'Melde dich bei Pell.', 'fertig': ['m_eins']},
    ],
    'bericht': {
      'titel': 'Bericht', 'wenn': <String>[], 'saetze': ['{wer} war es.'], 'hilfen': <String>[], 'gibt': <String>[],
      'luecken': {'wer': {'liste': 'namen', 'wort': 0}},
      'listen': {'namen': [{'text': 'Pell'}, {'text': 'Hanna'}]},
    },
  });

  test('Was noch passt, bleibt; was es nicht mehr gibt, fällt weg', () {
    final s = ErmittlungsStand(kapitel, stand: {
      'merkmale': ['m_eins', 'f_gestrichen'],
      'ungelesen': ['f_gestrichen'],
      'bericht': {'wer': 7, 'gestrichen': 0},
      'verhoer': {'gestrichen': [0, 3]},
      'sekunden': 90,
    });
    expect(s.weiss('m_eins'), isTrue);
    expect(s.ungelesen, 0);
    expect(s.eingesetzt('wer'), isNull);
    expect(s.eingesetzt('gestrichen'), isNull);
    expect(s.sekunden, 90);
    expect(s.notizbuch, isEmpty);
  });

  test('Ein kaputtes Feld nimmt die anderen nicht mit', () {
    final s = ErmittlungsStand(kapitel, stand: {
      'merkmale': ['m_eins', 3, null],
      'ungelesen': 'nichts',
      'verhoer': [1],
      'hilfen': {'z1': 'zwei'},
      'raetsel': 4,
      'bericht': {'wer': 1},
      'fehler': 'x',
      'sekunden': 12.0,
      'stelle': ['a', 2],
    });
    expect(s.weiss('m_eins'), isTrue);
    expect(s.eingesetzt('wer'), 1);
    expect(s.sekunden, 12);
    expect(s.stelle, isNull);
  });
}
