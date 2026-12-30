import 'dart:ui';

import '../butler/pinsel.dart';

/// Oma Dietrich. Sie sitzt am Funkgerät und kennt jede Diele der Stadt.
const Gast oma = (haut: Color(0xFFF3CBB0), haar: Color(0xFFEDE8E4), frisur: Haar.dutt, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFF7A4B8C), dame: true, monokel: false, brille: true, breit: 0.96);

/// Die zwölf, bei denen etwas fehlt, in der Reihenfolge der Nächte.
const wirte = <Gast>[
  (haut: Color(0xFFF1BE9A), haar: Color(0xFFC98B45), frisur: Haar.kranz, bart: Bart.walross, hut: Kopfputz.kein, kleid: Color(0xFFF3E7D0), dame: false, monokel: false, brille: false, breit: 1.22),
  (haut: Color(0xFFF0CDB4), haar: Color(0xFF3A3340), frisur: Haar.scheitel, bart: Bart.zwirbel, hut: Kopfputz.kein, kleid: Color(0xFF35416E), dame: false, monokel: true, brille: false, breit: 0.9),
  (haut: Color(0xFFF2C6A4), haar: Color(0xFFE9E3DC), frisur: Haar.turm, bart: Bart.kein, hut: Kopfputz.diadem, kleid: Color(0xFF7B4FA0), dame: true, monokel: false, brille: false, breit: 1.05),
  (haut: Color(0xFF9A6243), haar: Color(0xFF2B1D22), frisur: Haar.locken, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFF2F8F83), dame: true, monokel: false, brille: false, breit: 0.94),
  (haut: Color(0xFFE9AE8C), haar: Color(0xFFBDB7BD), frisur: Haar.glatze, bart: Bart.pinsel, hut: Kopfputz.kein, kleid: Color(0xFF446E4A), dame: false, monokel: false, brille: false, breit: 1.05),
  (haut: Color(0xFF6F4632), haar: Color(0xFFBDB7BD), frisur: Haar.glatze, bart: Bart.spitz, hut: Kopfputz.kein, kleid: Color(0xFF5B3C78), dame: false, monokel: false, brille: true, breit: 1),
  (haut: Color(0xFFD99A76), haar: Color(0xFFE6E3E6), frisur: Haar.wild, bart: Bart.walross, hut: Kopfputz.kein, kleid: Color(0xFF2F5F86), dame: false, monokel: false, brille: false, breit: 1.12),
  (haut: Color(0xFFC98A62), haar: Color(0xFF4A2E2A), frisur: Haar.bob, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFFB0413E), dame: true, monokel: false, brille: false, breit: 0.98),
  (haut: Color(0xFFF4C9B0), haar: Color(0xFFE0A33C), frisur: Haar.kranz, bart: Bart.pinsel, hut: Kopfputz.kein, kleid: Color(0xFFE28BA6), dame: false, monokel: false, brille: false, breit: 1.14),
  (haut: Color(0xFFF6D3B8), haar: Color(0xFFDAD5D8), frisur: Haar.wild, bart: Bart.kein, hut: Kopfputz.kein, kleid: Color(0xFF3B4F97), dame: false, monokel: false, brille: true, breit: 0.92),
  (haut: Color(0xFFEDB48F), haar: Color(0xFF6E6672), frisur: Haar.glatze, bart: Bart.zwirbel, hut: Kopfputz.kein, kleid: Color(0xFF26222F), dame: false, monokel: false, brille: false, breit: 0.88),
  (haut: Color(0xFFF2CDB0), haar: Color(0xFFE6E3E6), frisur: Haar.scheitel, bart: Bart.walross, hut: Kopfputz.kein, kleid: Color(0xFF2E5C4E), dame: false, monokel: false, brille: false, breit: 1.02),
];
