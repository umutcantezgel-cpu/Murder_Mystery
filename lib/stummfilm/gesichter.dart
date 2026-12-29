import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'schatten.dart' show schnitt;

/// Die Leute vom Kino, aus Buntpapier geschnitten. Mitte ist x = 0, das Kinn liegt bei
/// y = 40, der Scheitel bei y = -58, die Schultern gehen bis y = 125.
class Gesicht {
  const Gesicht({
    required this.haut,
    this.breite = 37,
    this.kiefer = 0.62,
    this.hals = 15,
    this.hinten = const [],
    this.kleid = const [],
    this.vorn = const [],
    this.auge = Augen.rund,
    this.augen = 15,
    this.augenhoehe = -8,
    this.iris = const Color(0xFF3B2416),
    this.braue = const (farbe: Color(0xFF2A1B12), dick: 3.0, winkel: 0.0, hoehe: 12.0),
    this.nase = 'M 1 -6 Q 8 8 6 13 Q 0 17 -5 13',
    this.mund = const (y: 25.0, breite: 12.0, bogen: 3.0, farbe: Color(0xFF8E2B22)),
    this.wangen = 0.0,
    this.ohren = 1.0,
  });

  final Color haut, iris;
  final double breite, kiefer, hals, augen, augenhoehe, wangen, ohren;
  final List<(Color, String)> hinten, kleid, vorn;
  final Augen auge;
  final ({Color farbe, double dick, double winkel, double hoehe}) braue;
  final String nase;
  final ({double y, double breite, double bogen, Color farbe}) mund;
}

enum Augen { rund, schmal, zu, gross, keine }

const _schwarz = Color(0xFF1C1210), _braun = Color(0xFF5A3420), _rot = Color(0xFFA8281F), _gold = Color(0xFFD9A441), _creme = Color(0xFFF3E6C8), _grau = Color(0xFFB9AFA0), _nacht = Color(0xFF27303C), _petrol = Color(0xFF1F5A5A);

const gesichter = <String, Gesicht>{
  // Neunzehn, abstehende Ohren, eine Locke, die nie liegt.
  'poldi': Gesicht(
    haut: Color(0xFFEFC59C),
    breite: 34,
    kiefer: 0.55,
    hals: 11,
    ohren: 1.7,
    wangen: 0.5,
    hinten: [(_braun, 'M -36 -8 C -44 -50 -26 -74 4 -72 C 34 -72 46 -46 36 -8 Z')],
    kleid: [
      (_creme, 'M -62 125 C -60 82 -40 68 -14 60 L 14 60 C 40 68 60 82 62 125 Z'),
      (Color(0xFFDCC79C), 'M -14 60 L 0 84 L 14 60 L 20 66 L 4 98 L -4 98 L -20 66 Z'),
      (Color(0xFF6A4A2A), 'M -40 72 L -32 69 L -26 125 L -35 125 Z M 40 72 L 32 69 L 26 125 L 35 125 Z'),
      (_rot, 'M -6 66 L 6 66 L 9 88 L 0 104 L -9 88 Z'),
    ],
    vorn: [
      (_braun, 'M -36 -14 C -40 -46 -22 -68 6 -66 C 30 -66 42 -44 36 -16 C 32 -28 26 -36 18 -40 C 6 -32 -14 -30 -26 -36 C -32 -30 -34 -22 -36 -14 Z'),
      (_braun, 'M 2 -64 C 4 -84 20 -90 28 -80 C 18 -82 14 -76 16 -62 Z'),
      (Color(0x55B4642A), 'M -20 8 L -18 6 L -16 8 L -18 10 Z M -12 11 L -10 9 L -8 11 L -10 13 Z M 14 9 L 16 7 L 18 9 L 16 11 Z M 21 12 L 23 10 L 25 12 L 23 14 Z'),
    ],
    braue: (farbe: _braun, dick: 3.4, winkel: -0.12, hoehe: 14),
    mund: (y: 25, breite: 15, bogen: 6, farbe: Color(0xFF9A3A2A)),
  ),
  // Platzanweiserin mit Kappe, Taschenlampe und dem Lachen, das man später sucht.
  'leni': Gesicht(
    haut: Color(0xFFF3CFAE),
    breite: 34,
    kiefer: 0.5,
    hals: 10,
    ohren: 0,
    wangen: 1,
    hinten: [(_schwarz, 'M -44 30 C -54 -20 -40 -64 0 -66 C 40 -64 54 -20 44 30 C 34 38 26 30 26 18 L -26 18 C -26 30 -34 38 -44 30 Z')],
    kleid: [
      (_rot, 'M -56 125 C -54 84 -38 70 -12 62 L 12 62 C 38 70 54 84 56 125 Z'),
      (Color(0xFF7E1712), 'M -12 62 L 0 78 L 12 62 L 16 70 L 0 92 L -16 70 Z'),
      (_gold, 'M -46 88 C -40 78 -32 72 -24 70 L -22 75 C -30 78 -36 83 -41 91 Z M 46 88 C 40 78 32 72 24 70 L 22 75 C 30 78 36 83 41 91 Z'),
      (_gold, 'M -9 100 L -5 96 L -1 100 L -5 104 Z M -9 114 L -5 110 L -1 114 L -5 118 Z M 9 100 L 5 96 L 1 100 L 5 104 Z M 9 114 L 5 110 L 1 114 L 5 118 Z'),
    ],
    vorn: [
      (_schwarz, 'M -38 20 C -46 -20 -38 -52 0 -52 C 38 -52 46 -20 38 20 C 34 6 33 -6 32 -22 L -32 -22 C -33 -6 -34 6 -38 20 Z'),
      (_rot, 'M -30 -48 C -28 -76 30 -80 34 -52 C 16 -58 -12 -56 -30 -48 Z'),
      (_gold, 'M -31 -46 C -12 -55 16 -57 35 -50 L 34 -44 C 16 -51 -12 -49 -30 -40 Z'),
    ],
    auge: Augen.gross,
    iris: Color(0xFF3F6B4A),
    braue: (farbe: _schwarz, dick: 2.2, winkel: -0.16, hoehe: 14),
    nase: 'M 1 0 Q 6 9 4 12 Q 0 14 -3 12',
    mund: (y: 24, breite: 12, bogen: 5, farbe: Color(0xFFB4281C)),
  ),
  // Vorführer. Die Brille sitzt auf der Stirn, gesucht wird sie überall.
  'kratochwil': Gesicht(
    haut: Color(0xFFDDA77E),
    breite: 39,
    kiefer: 0.78,
    hals: 18,
    ohren: 1.2,
    hinten: [(_grau, 'M -42 8 C -48 -30 -40 -50 -30 -54 L 30 -54 C 40 -50 48 -30 42 8 Z')],
    kleid: [
      (Color(0xFF3E4A54), 'M -70 125 C -68 84 -46 70 -18 60 L 18 60 C 46 70 68 84 70 125 Z'),
      (_creme, 'M -18 60 L 0 80 L 18 60 L 12 56 L -12 56 Z'),
      (Color(0xFF6B4426), 'M -34 125 L -30 86 L 30 86 L 34 125 Z M -30 88 L -24 64 L -19 62 L -23 88 Z M 30 88 L 24 64 L 19 62 L 23 88 Z'),
      (Color(0xFF8A5A34), 'M -14 100 L 16 100 L 15 125 L -13 125 Z'),
      (_grau, 'M 2 92 L 5 92 L 5 112 L 2 112 Z M 8 90 L 11 90 L 11 112 L 8 112 Z'),
    ],
    vorn: [
      (_grau, 'M -30 -50 C -20 -62 -6 -62 2 -56 C 12 -64 28 -60 32 -50 C 20 -54 -14 -54 -30 -50 Z'),
      (Color(0xFFCFC6B6), 'M -26 22 C -20 10 -8 12 0 17 C 8 12 20 10 26 22 C 18 32 6 28 0 24 C -6 28 -18 32 -26 22 Z'),
      (_gold, 'M -27 -37 C -27 -48 -7 -48 -7 -37 C -7 -26 -27 -26 -27 -37 Z M -24 -37 C -24 -30 -10 -30 -10 -37 C -10 -44 -24 -44 -24 -37 Z M 7 -37 C 7 -48 27 -48 27 -37 C 27 -26 7 -26 7 -37 Z M 10 -37 C 10 -30 24 -30 24 -37 C 24 -44 10 -44 10 -37 Z M -7 -39 L 7 -39 L 7 -36 L -7 -36 Z'),
      (Color(0x66FFFFFF), 'M -21 -40 L -16 -42 L -20 -33 Z M 13 -40 L 18 -42 L 14 -33 Z'),
    ],
    braue: (farbe: Color(0xFFCFC6B6), dick: 6, winkel: 0.1, hoehe: 11),
    nase: 'M 2 -8 Q 13 8 9 14 Q 0 19 -7 13',
    mund: (y: 29, breite: 9, bogen: 2, farbe: Color(0xFF7A3524)),
  ),
  // Ihr gehört das Haus, und sie gehört dem Haus.
  'kment': Gesicht(
    haut: Color(0xFFEEC6A6),
    breite: 42,
    kiefer: 0.86,
    hals: 20,
    ohren: 0.8,
    wangen: 0.8,
    hinten: [
      (Color(0xFF7D6A5C), 'M -48 4 C -62 -30 -50 -70 -20 -78 C -16 -98 20 -98 22 -78 C 52 -70 62 -30 48 4 Z'),
      (_gold, 'M 6 -84 L 24 -102 L 32 -96 L 16 -76 Z M 23 -101 L 28 -110 L 36 -98 L 31 -95 Z'),
    ],
    kleid: [
      (Color(0xFF3B2140), 'M -78 125 C -76 82 -50 68 -22 58 L 22 58 C 50 68 76 82 78 125 Z'),
      (_creme, 'M -22 44 C -10 54 10 54 22 44 L 25 66 C 10 76 -10 76 -25 66 Z'),
      (Color(0xFFD9C8A2), 'M -20 52 L -14 70 L -11 70 L -16 53 Z M -9 55 L -6 73 L -3 73 L -6 55 Z M 20 52 L 14 70 L 11 70 L 16 53 Z M 9 55 L 6 73 L 3 73 L 6 55 Z'),
      (Color(0xFFF7F0E2), 'M -40 84 C -30 108 30 108 40 84 L 44 88 C 32 116 -32 116 -44 88 Z'),
      (_petrol, 'M 0 66 L 8 76 L 0 88 L -8 76 Z'),
      (_gold, 'M 0 62 L 12 76 L 0 92 L -12 76 Z M 0 67 L -8 76 L 0 87 L 8 76 Z'),
    ],
    vorn: [
      (Color(0xFF7D6A5C), 'M -44 0 C -54 -34 -40 -66 0 -68 C 40 -66 54 -34 44 0 C 42 -20 34 -40 10 -46 C 2 -40 -4 -40 -10 -46 C -34 -40 -42 -20 -44 0 Z'),
      (Color(0xFFB9AFA0), 'M -8 -46 C -26 -44 -38 -28 -42 -8 C -42 -34 -30 -58 -6 -64 Z'),
      (_gold, 'M -44 12 L -40 17 L -44 26 L -48 17 Z M 44 12 L 48 17 L 44 26 L 40 17 Z'),
    ],
    auge: Augen.schmal,
    iris: Color(0xFF3B4A5A),
    braue: (farbe: Color(0xFF5C4A3E), dick: 3.4, winkel: 0.14, hoehe: 13),
    nase: 'M 2 -8 Q 10 6 8 12 Q 0 16 -6 12',
    mund: (y: 26, breite: 13, bogen: 1, farbe: Color(0xFF96302A)),
  ),
  // Schreibt für die Abendzeitung. Hat noch nie einen Film zu Ende gelobt.
  'kalmus': Gesicht(
    haut: Color(0xFFE9C9A8),
    breite: 34,
    kiefer: 0.4,
    hals: 11,
    ohren: 1.3,
    hinten: [(_schwarz, 'M -37 4 C -42 -16 -40 -30 -34 -36 L -28 -8 Z M 37 4 C 42 -16 40 -30 34 -36 L 28 -8 Z')],
    kleid: [
      (_schwarz, 'M -56 125 C -54 86 -38 72 -14 62 L 14 62 C 38 72 54 86 56 125 Z'),
      (_creme, 'M -14 60 L 0 125 L 14 60 Z'),
      (Color(0xFF39302C), 'M -14 62 L -26 80 L -16 88 L 0 125 L -10 125 L -34 76 Z M 14 62 L 26 80 L 16 88 L 0 125 L 10 125 L 34 76 Z'),
      (_petrol, 'M 0 68 L -17 60 L -17 78 Z M 0 68 L 17 60 L 17 78 Z M -4 64 L 4 64 L 4 73 L -4 73 Z'),
    ],
    vorn: [
      (_schwarz, 'M -13 31 C -8 26 8 26 13 31 C 10 44 5 54 0 62 C -5 54 -10 44 -13 31 Z M -16 18 C -8 14 -3 17 0 19 C 3 17 8 14 16 18 C 10 23 4 22 0 21 C -4 22 -10 23 -16 18 Z'),
      (_gold, 'M 4 -8 C 4 -22 27 -22 27 -8 C 27 6 4 6 4 -8 Z M 7 -8 C 7 3 24 3 24 -8 C 24 -19 7 -19 7 -8 Z M 25 0 L 28 -1 C 36 24 34 50 24 74 L 21 73 C 30 50 32 24 25 0 Z'),
      (Color(0x44FFFFFF), 'M 10 -14 L 16 -17 L 10 -4 Z'),
      (Color(0x66FFFFFF), 'M -16 -46 C -8 -52 4 -52 10 -48 C 2 -48 -8 -46 -14 -41 Z'),
    ],
    auge: Augen.schmal,
    braue: (farbe: _schwarz, dick: 2.6, winkel: 0.26, hoehe: 12),
    nase: 'M 2 -10 Q 13 7 9 13 Q 2 16 -3 13',
    mund: (y: 27, breite: 8, bogen: -2, farbe: Color(0xFF7A2A22)),
  ),
  // Reihe drei, Platz eins. Glockenhut, tief gezogen, und eine Schere am Band.
  'vilma': Gesicht(
    haut: Color(0xFFF1D6BC),
    breite: 32,
    kiefer: 0.42,
    hals: 9,
    ohren: 0,
    hinten: [(_schwarz, 'M -36 22 C -44 -6 -42 -30 -34 -40 L 34 -40 C 42 -30 44 -6 36 22 C 30 26 28 14 28 6 L -28 6 C -28 14 -30 26 -36 22 Z')],
    kleid: [
      (_petrol, 'M -52 125 C -50 90 -40 76 -10 64 L 10 64 C 40 76 50 90 52 125 Z'),
      (Color(0xFF123C3C), 'M -10 64 L -30 74 L 6 125 L 26 125 Z'),
      (_gold, 'M -11 64 L 0 104 L 11 64 L 13 65 L 1 108 L -1 108 L -13 65 Z'),
      (_grau, 'M -1 106 L 1 106 L 6 124 L 3 125 L 0 114 L -3 125 L -6 124 Z'),
    ],
    vorn: [
      (_schwarz, 'M -35 16 C -40 -4 -36 -22 -28 -28 C -30 -10 -28 2 -24 10 C -28 16 -32 20 -35 16 Z M 35 16 C 40 -4 36 -22 28 -28 C 30 -10 28 2 24 10 C 28 16 32 20 35 16 Z'),
      (Color(0xFF7A1F2A), 'M -42 -14 C -50 -60 -26 -84 2 -84 C 32 -84 50 -58 42 -16 C 24 -26 -20 -28 -42 -14 Z'),
      (Color(0xFF4E1019), 'M -43 -18 C -22 -34 24 -32 43 -20 L 43 -30 C 24 -42 -24 -44 -45 -30 Z'),
      (_gold, 'M 20 -34 C 30 -62 48 -78 62 -80 C 60 -62 46 -44 24 -32 Z'),
      (Color(0xFF9A6A1E), 'M 22 -33 C 34 -54 46 -68 60 -78 C 48 -64 36 -50 24 -32 Z'),
    ],
    auge: Augen.schmal,
    iris: Color(0xFF2F6B63),
    augenhoehe: -5,
    braue: (farbe: _schwarz, dick: 1.8, winkel: -0.1, hoehe: 9),
    nase: 'M 1 0 Q 6 10 4 13 Q 0 15 -3 13',
    mund: (y: 25, breite: 10, bogen: 2, farbe: Color(0xFF8E1220)),
  ),
  // Melzer-Film. Pelzkragen im Mai.
  'melzer': Gesicht(
    haut: Color(0xFFE3AE88),
    breite: 41,
    kiefer: 0.92,
    hals: 22,
    wangen: 0.7,
    hinten: [(_schwarz, 'M -42 -6 C -48 -44 -30 -66 0 -66 C 30 -66 48 -44 42 -6 Z')],
    kleid: [
      (_nacht, 'M -82 125 C -80 80 -54 66 -22 58 L 22 58 C 54 66 80 80 82 125 Z'),
      (_creme, 'M -18 58 L 0 125 L 18 58 Z'),
      (_rot, 'M -7 66 L 7 66 L 11 96 L 0 116 L -11 96 Z'),
      (Color(0xFF6E4A2C), 'M -24 54 C -52 58 -78 78 -74 125 L -38 125 C -36 100 -28 82 -14 68 Z M 24 54 C 52 58 78 78 74 125 L 38 125 C 36 100 28 82 14 68 Z'),
      (Color(0xFF8E6440), 'M -30 62 L -34 74 L -40 66 L -46 82 L -52 74 L -56 94 L -62 88 L -62 110 L -68 104 L -66 125 L -56 125 L -48 100 L -40 88 L -30 76 Z M 30 62 L 34 74 L 40 66 L 46 82 L 52 74 L 56 94 L 62 88 L 62 110 L 68 104 L 66 125 L 56 125 L 48 100 L 40 88 L 30 76 Z'),
      (_creme, 'M -30 100 L -24 94 L -20 101 L -26 107 L -33 106 Z'),
    ],
    vorn: [
      (_schwarz, 'M -41 -10 C -46 -46 -26 -66 2 -65 C 32 -65 46 -42 41 -10 C 36 -26 30 -38 16 -46 C 2 -40 -16 -38 -20 -48 C -32 -40 -38 -26 -41 -10 Z'),
      (Color(0x66FFFFFF), 'M -10 -58 C 4 -62 20 -58 28 -48 C 16 -54 4 -56 -8 -53 Z'),
      (_schwarz, 'M -15 18 C -8 15 -3 17 -1 19 L -2 21 C -7 20 -11 20 -15 20 Z M 15 18 C 8 15 3 17 1 19 L 2 21 C 7 20 11 20 15 20 Z'),
    ],
    braue: (farbe: _schwarz, dick: 4, winkel: 0.2, hoehe: 12),
    nase: 'M 2 -8 Q 12 7 9 12 Q 0 17 -7 12',
    mund: (y: 27, breite: 16, bogen: 4, farbe: Color(0xFF8E2B22)),
  ),
  // Stimmt das Klavier. Sieht nichts, hört, wer in Reihe drei sitzt.
  'novotny': Gesicht(
    haut: Color(0xFFE8BE96),
    breite: 35,
    kiefer: 0.6,
    hals: 12,
    ohren: 1.2,
    auge: Augen.keine,
    hinten: [(Color(0xFF3A2A1E), 'M -40 0 C -52 -36 -34 -72 0 -70 C 34 -72 52 -36 40 0 Z')],
    kleid: [
      (Color(0xFF6A5A3E), 'M -60 125 C -58 86 -40 72 -14 62 L 14 62 C 40 72 58 86 60 125 Z'),
      (_creme, 'M -14 60 L 0 104 L 14 60 Z'),
      (Color(0xFF52452E), 'M -14 62 L -28 78 L -18 86 L 0 118 L -4 125 L -36 74 Z M 14 62 L 28 78 L 18 86 L 0 118 L 4 125 L 36 74 Z'),
      (_grau, 'M 30 92 L 32 92 L 32 104 C 32 108 40 108 40 104 L 40 92 L 42 92 L 42 104 C 42 109 38 110 37 111 L 37 122 L 35 122 L 35 111 C 33 110 30 109 30 104 Z'),
    ],
    vorn: [
      (Color(0xFF3A2A1E), 'M -38 -10 C -48 -34 -38 -64 -18 -66 C -8 -78 14 -76 20 -66 C 40 -62 48 -32 38 -10 C 36 -26 30 -32 24 -34 C 20 -44 10 -40 6 -34 C 0 -44 -10 -42 -14 -34 C -24 -38 -34 -26 -38 -10 Z'),
      (_schwarz, 'M -28 -8 C -28 -22 -4 -22 -4 -8 C -4 6 -28 6 -28 -8 Z M 4 -8 C 4 -22 28 -22 28 -8 C 28 6 4 6 4 -8 Z M -4 -11 L 4 -11 L 4 -8 L -4 -8 Z M -28 -10 L -36 -12 L -36 -9 L -28 -7 Z M 28 -10 L 36 -12 L 36 -9 L 28 -7 Z'),
      (Color(0x55FFFFFF), 'M -22 -14 L -16 -17 L -21 -4 Z M 10 -14 L 16 -17 L 11 -4 Z'),
    ],
    braue: (farbe: Color(0xFF3A2A1E), dick: 3, winkel: -0.1, hoehe: 18),
    mund: (y: 25, breite: 11, bogen: 4, farbe: Color(0xFF8E3A2A)),
  ),
};

final _wege = <String, Path>{};
Path _weg(String s) => _wege[s] ??= schnitt(s);

/// Malt den Kopf von [wer] in die Mitte. [offen] ist der Mund, 0 bis 1, [lid] ein Zwinkern.
/// [matt] legt Schatten auf die, die gerade zuhören.
void maleGesicht(Canvas c, String wer, {double offen = 0, double lid = 0, double matt = 0}) {
  if (wer == 'edison') return _kater(c, lid, matt);
  final g = gesichter[wer]!;
  final f = Paint()..isAntiAlias = true;
  Color t(Color x) => matt == 0 ? x : Color.lerp(x, const Color(0xFF1A0B08), matt * 0.17)!;
  void lage(Path p, Color farbe) {
    c.drawPath(p.shift(const Offset(1.6, 2.6)), f..color = const Color(0x40100604));
    c.drawPath(p, f..color = t(farbe));
  }

  final haut = g.haut, dunkel = Color.lerp(haut, const Color(0xFF8A4A2E), 0.34)!, b = g.breite;
  for (final (farbe, p) in g.hinten) {
    lage(_weg(p), farbe);
  }
  // Hals.
  lage(
      Path()
        ..moveTo(-g.hals, 26)
        ..lineTo(-g.hals - 2, 66)
        ..quadraticBezierTo(0, 82, g.hals + 2, 66)
        ..lineTo(g.hals, 26)
        ..close(),
      dunkel);
  for (final (farbe, p) in g.kleid) {
    lage(_weg(p), farbe);
  }
  if (g.ohren > 0) {
    for (final s in const [-1.0, 1.0]) {
      lage(Path()..addOval(Rect.fromCenter(center: Offset(s * (b + 2.4 * g.ohren), -2), width: 9 + 5 * g.ohren, height: 15 + 4 * g.ohren)), haut);
      c.drawOval(Rect.fromCenter(center: Offset(s * (b + 2.4 * g.ohren), -1), width: 4 + 2 * g.ohren, height: 8 + 2 * g.ohren), f..color = t(dunkel));
    }
  }
  // Der Kopf: oben rund, unten so breit wie der Kiefer.
  final k = b * g.kiefer;
  final kopf = Path()
    ..moveTo(-b, -14)
    ..cubicTo(-b, -48, -b * 0.62, -58, 0, -58)
    ..cubicTo(b * 0.62, -58, b, -48, b, -14)
    ..cubicTo(b, 10, k * 1.12, 26, k * 0.62, 36)
    ..quadraticBezierTo(0, 47, -k * 0.62, 36)
    ..cubicTo(-k * 1.12, 26, -b, 10, -b, -14)
    ..close();
  lage(kopf, haut);
  // Eine Gesichtshälfte liegt im Schatten.
  c.save();
  c.clipPath(kopf);
  c.drawPath(
      Path()
        ..moveTo(b * 0.5, -60)
        ..cubicTo(b * 0.3, -20, b * 0.62, 10, b * 0.12, 48)
        ..lineTo(b + 6, 48)
        ..lineTo(b + 6, -60)
        ..close(),
      f..color = t(dunkel).withValues(alpha: 0.42));
  if (g.wangen > 0) {
    for (final s in const [-1.0, 1.0]) {
      c.drawCircle(Offset(s * b * 0.6, 13), 8, f..color = Color.fromRGBO(196, 62, 44, 0.2 * g.wangen * (1 - matt * 0.5)));
    }
  }
  c.restore();

  final y = g.augenhoehe, strich = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  for (final s in const [-1.0, 1.0]) {
    final m = Offset(s * g.augen, y);
    if (g.auge != Augen.keine) {
      final h = switch (g.auge) { Augen.rund => 5.4, Augen.gross => 7.4, Augen.schmal => 3.9, _ => 0.0 } * (1 - lid), w = g.auge == Augen.gross ? 8.4 : 7.4;
      if (h < 1.2) {
        c.drawArc(Rect.fromCenter(center: m, width: w * 2, height: 7), 0.2, math.pi - 0.4, false, strich
          ..color = t(const Color(0xFF2A1510))
          ..strokeWidth = 2.4);
      } else {
        final auge = Path()
          ..moveTo(m.dx - w, m.dy + 0.6)
          ..quadraticBezierTo(m.dx, m.dy - h * 1.7, m.dx + w, m.dy + 0.6)
          ..quadraticBezierTo(m.dx, m.dy + h * 1.5, m.dx - w, m.dy + 0.6)
          ..close();
        c.drawPath(auge, f..color = t(const Color(0xFFFBF4E6)));
        c.save();
        c.clipPath(auge);
        c.drawCircle(m + Offset(0, h * 0.05), 4.3, f..color = t(g.iris));
        c.drawCircle(m + Offset(0, h * 0.05), 2.1, f..color = const Color(0xFF120806));
        c.drawCircle(m + const Offset(-1.6, -1.6), 1.2, f..color = const Color(0xE6FFFFFF));
        c.restore();
        c.drawPath(
            Path()
              ..moveTo(m.dx - w, m.dy + 0.6)
              ..quadraticBezierTo(m.dx, m.dy - h * 1.7, m.dx + w, m.dy + 0.6),
            strich
              ..color = t(const Color(0xFF2A1510))
              ..strokeWidth = 2.2);
      }
    }
    final br = g.braue;
    c.save();
    c.translate(m.dx, y - br.hoehe);
    c.rotate(s * br.winkel);
    c.drawPath(
        Path()
          ..moveTo(-8.5, br.dick * 0.5)
          ..quadraticBezierTo(0, -br.dick * 1.5, 8.5, br.dick * 0.5)
          ..quadraticBezierTo(0, -br.dick * 0.1, -8.5, br.dick * 0.5)
          ..close(),
        f..color = t(br.farbe));
    c.restore();
  }
  c.drawPath(_weg(g.nase), strich
    ..color = t(Color.lerp(haut, const Color(0xFF6A2E1C), 0.55)!)
    ..strokeWidth = 2.4
    ..strokeJoin = StrokeJoin.round);
  // Mund: geschlossen ein Bogen, beim Sprechen ein Spalt.
  final m = g.mund;
  if (offen > 0.05) {
    final h = 2 + offen * 8;
    final spalt = Path()
      ..moveTo(-m.breite * 0.8, m.y)
      ..quadraticBezierTo(0, m.y - 2 + m.bogen * 0.2, m.breite * 0.8, m.y)
      ..quadraticBezierTo(0, m.y + h * 2 + m.bogen * 0.4, -m.breite * 0.8, m.y)
      ..close();
    c.drawPath(spalt, f..color = t(const Color(0xFF4A120E)));
    c.save();
    c.clipPath(spalt);
    c.drawRect(Rect.fromLTWH(-m.breite, m.y - 3, m.breite * 2, 4.4), f..color = t(const Color(0xFFFBF4E6)));
    c.restore();
    c.drawPath(spalt, strich
      ..color = t(m.farbe)
      ..strokeWidth = 2.2);
  } else {
    c.drawPath(
        Path()
          ..moveTo(-m.breite, m.y - m.bogen * 0.25)
          ..quadraticBezierTo(0, m.y + m.bogen * 1.3, m.breite, m.y - m.bogen * 0.25),
        strich
          ..color = t(m.farbe)
          ..strokeWidth = 3.2);
  }
  for (final (farbe, p) in g.vorn) {
    lage(_weg(p), farbe);
  }
}

/// Edison, der Kinokater: schwarz, mit einem weißen Fleck in der Form einer Glühbirne.
void _kater(Canvas c, double lid, double matt) {
  final f = Paint()..isAntiAlias = true;
  Color t(Color x) => matt == 0 ? x : Color.lerp(x, const Color(0xFF1A0B08), matt * 0.17)!;
  void lage(String p, Color farbe) {
    c.drawPath(_weg(p).shift(const Offset(1.6, 2.6)), f..color = const Color(0x40100604));
    c.drawPath(_weg(p), f..color = t(farbe));
  }

  lage('M -44 125 C -50 80 -30 50 0 46 C 30 50 50 80 44 125 Z', const Color(0xFF2A2220));
  lage('M -46 14 C -48 -8 -44 -26 -40 -52 L -16 -34 C -6 -38 6 -38 16 -34 L 40 -52 C 44 -26 48 -8 46 14 C 40 44 20 56 0 56 C -20 56 -40 44 -46 14 Z', const Color(0xFF332826));
  lage('M -36 -40 L -34 -24 L -24 -31 Z M 36 -40 L 34 -24 L 24 -31 Z', const Color(0xFF8E4A44));
  lage('M -9 84 C -20 74 -16 58 0 58 C 16 58 20 74 9 84 L 7 96 L -7 96 Z', const Color(0xFFF3E6C8));
  for (final s in const [-1.0, 1.0]) {
    final m = Offset(s * 18, 2);
    if (lid > 0.6) {
      c.drawArc(Rect.fromCenter(center: m, width: 20, height: 9), 0.2, math.pi - 0.4, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..color = t(_gold));
    } else {
      c.drawOval(Rect.fromCenter(center: m, width: 22, height: 19), f..color = t(const Color(0xFFE8B93C)));
      c.drawOval(Rect.fromCenter(center: m, width: 6, height: 16), f..color = const Color(0xFF120806));
      c.drawCircle(m + const Offset(-3.5, -4), 2, f..color = const Color(0xE6FFFFFF));
    }
  }
  lage('M -5 18 L 5 18 L 0 24 Z', const Color(0xFFC46A5E));
  final s = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2
    ..color = t(const Color(0xFFB9AFA0));
  c.drawPath(
      Path()
        ..moveTo(0, 24)
        ..quadraticBezierTo(-2, 32, -10, 31)
        ..moveTo(0, 24)
        ..quadraticBezierTo(2, 32, 10, 31),
      s);
  for (final k in const [-1.0, 1.0]) {
    for (final h in const [18.0, 24.0, 30.0]) {
      c.drawLine(Offset(k * 20, 22 + (h - 24) * 0.3), Offset(k * 54, h + (h - 24) * 0.7), s..strokeWidth = 1.2);
    }
  }
}
