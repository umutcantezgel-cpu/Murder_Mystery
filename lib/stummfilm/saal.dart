import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ohrenzeuge/band.dart' show Satz;
import 'noten.dart' show satz;

/// Wer im Lichtspielhaus ein und aus geht, und wie die Stimmungen heißen. `content/stummfilm/saal.txt`.
class Kinoworte {
  Kinoworte._(this._stimmungen, this.leute, this._saetze);
  final Map<String, Satz> _stimmungen, _saetze;
  final Map<String, Satz> leute;

  String stimmung(String id) => _stimmungen[id]?.text ?? id;
  Satz get ende => _saetze['ende'] ?? Satz.leer;
  Satz wort(String id) => _saetze[id] ?? Satz.leer;
  Set<String> get stimmungen => _stimmungen.keys.toSet();

  /// Beim Dreh kennt man die Dame aus Reihe drei längst beim Namen.
  Kinoworte get beimDreh => Kinoworte._(_stimmungen, {...leute, 'vilma': const Satz('Vilma Sárkány', 'Vilma Sárkány')}, _saetze);

  static Kinoworte lies(String text) {
    final a = <String, Map<String, Satz>>{'stimmung': {}, 'wer': {}, 'wort': {}};
    for (final roh in text.split('\n')) {
      final z = roh.trim();
      if (z.isEmpty || z.startsWith('//')) continue;
      final t = RegExp(r'^(\w+) (\w+) (.+)$').firstMatch(z);
      if (t == null) throw FormatException('saal.txt: $z');
      a[t[1]!]![t[2]!] = satz(t[3]!);
    }
    return Kinoworte._(a['stimmung']!, a['wer']!, a['wort']!);
  }
}

/// Die dunkle Wand des Saals mit zwei Lampen.
class Saalwand extends CustomPainter {
  const Saalwand();

  @override
  void paint(Canvas c, Size g) {
    c.drawRect(Offset.zero & g, Paint()..shader = const RadialGradient(center: Alignment(-0.3, -0.2), radius: 1.1, colors: [Color(0xFF3A1510), Color(0xFF120605)]).createShader(Offset.zero & g));
    final p = Paint()..color = const Color(0x14E8B45C);
    // Tapete: Fächer in Reihen.
    const w = 54.0;
    for (var y = 0, r = 0; y < g.height; y += 27, r++) {
      for (var x = r.isEven ? 0.0 : w / 2; x < g.width + w; x += w) {
        for (final k in const [24.0, 16.0, 8.0]) {
          c.drawArc(Rect.fromCircle(center: Offset(x, y + 27.0), radius: k), math.pi, math.pi, false, p..style = PaintingStyle.stroke);
        }
      }
    }
  }

  @override
  bool shouldRepaint(Saalwand alt) => false;
}

/// Der Vorhang um die Leinwand [leinwand], gerafft und mit goldener Borte.
class Vorhang extends CustomPainter {
  const Vorhang(this.leinwand);
  final Rect leinwand;

  @override
  void paint(Canvas c, Size g) {
    final l = leinwand, z = math.Random(4);
    // Der Schein, der von der Leinwand auf den Stoff fällt.
    c.drawRect(l.inflate(26), Paint()..shader = RadialGradient(colors: const [Color(0x55FFE2A8), Color(0x00FFE2A8)], stops: const [0.72, 1]).createShader(l.inflate(26)));
    void stoff(double a, double b, bool rechts) {
      if (b - a < 4) return;
      final n = math.max(2, ((b - a) / 15).round()), w = (b - a) / n;
      for (var i = 0; i < n; i++) {
        final x = a + i * w, t = 0.75 + z.nextDouble() * 0.25;
        final farben = [Color.lerp(const Color(0xFF3C0B0B), const Color(0xFF120404), 1 - t)!, Color.lerp(const Color(0xFF9E2320), const Color(0xFF3C0B0B), 1 - t)!, const Color(0xFF2A0707)];
        c.drawRect(Rect.fromLTWH(x, 0, w + 0.6, g.height), Paint()..shader = LinearGradient(colors: farben, stops: const [0, 0.42, 1]).createShader(Rect.fromLTWH(x, 0, w, 10)));
      }
      final k = rechts ? a : b;
      c.drawRect(Rect.fromLTWH(k - (rechts ? 0 : 5), 0, 5, g.height), Paint()..color = const Color(0xFFC9923C));
    }

    stoff(0, l.left - 5, false);
    stoff(l.right + 5, g.width, true);
    c.drawRRect(RRect.fromRectAndRadius(l.inflate(5), const Radius.circular(13)), Paint()..color = const Color(0xFF070303));
  }

  @override
  bool shouldRepaint(Vorhang alt) => alt.leinwand != leinwand;
}
