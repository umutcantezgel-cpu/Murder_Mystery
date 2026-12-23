import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tokens.dart';

/// Lage eines Würfels im Raum: eine Drehung als 3 × 3-Matrix (zeilenweise). x zeigt nach rechts,
/// y nach unten, z zum Betrachter.
@immutable
class WuerfelLage {
  const WuerfelLage._(this.m);

  /// Dreht nacheinander um x, y und z (Bogenmaß).
  factory WuerfelLage.um({double x = 0, double y = 0, double z = 0}) {
    final (cx, sx) = (math.cos(x), math.sin(x));
    final (cy, sy) = (math.cos(y), math.sin(y));
    final (cz, sz) = (math.cos(z), math.sin(z));
    final um = WuerfelLage._([1, 0, 0, 0, cx, -sx, 0, sx, cx]);
    final uy = WuerfelLage._([cy, 0, sy, 0, 1, 0, -sy, 0, cy]);
    final uz = WuerfelLage._([cz, -sz, 0, sz, cz, 0, 0, 0, 1]);
    return uz * (uy * um);
  }

  /// Der Würfel liegt auf dem Tisch und zeigt [augen] nach oben, zum Betrachter gekippt.
  /// [drall] dreht ihn auf der Tischplatte.
  factory WuerfelLage.liegt(int augen, {double drall = 0.5}) {
    final nachVorn = switch (augen) {
      2 => WuerfelLage.um(y: -math.pi / 2),
      3 => WuerfelLage.um(x: math.pi / 2),
      4 => WuerfelLage.um(x: -math.pi / 2),
      5 => WuerfelLage.um(y: math.pi / 2),
      6 => WuerfelLage.um(y: math.pi),
      _ => WuerfelLage.um(),
    };
    return WuerfelLage.um(x: 0.62) * (WuerfelLage.um(z: drall) * nachVorn);
  }

  final List<double> m;

  WuerfelLage operator *(WuerfelLage o) => WuerfelLage._([
        for (var i = 0; i < 3; i++)
          for (var j = 0; j < 3; j++) m[i * 3] * o.m[j] + m[i * 3 + 1] * o.m[3 + j] + m[i * 3 + 2] * o.m[6 + j],
      ]);

  (double, double, double) dreht((double, double, double) p) => (
        m[0] * p.$1 + m[1] * p.$2 + m[2] * p.$3,
        m[3] * p.$1 + m[4] * p.$2 + m[5] * p.$3,
        m[6] * p.$1 + m[7] * p.$2 + m[8] * p.$3,
      );

  @override
  bool operator ==(Object other) {
    if (other is! WuerfelLage) return false;
    for (var i = 0; i < 9; i++) {
      if (other.m[i] != m[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(m);
}

/// Ein Würfel im Raum: runde Kanten, Licht von oben links, gegenüberliegende Seiten zählen sieben.
/// [groesse] ist die Kantenlänge, der Platz ist um die Hälfte größer, damit er sich darin drehen kann.
class MWuerfel extends StatelessWidget {
  const MWuerfel({super.key, required this.lage, this.groesse = 56, this.hoehe = 0});

  final WuerfelLage lage;
  final double groesse;

  /// Wie hoch er über dem Tisch fliegt (in Kantenlängen); der Schatten bleibt unten.
  final double hoehe;

  static const platz = 1.6;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox.square(dimension: groesse * platz, child: CustomPaint(painter: _WuerfelMaler(lage, groesse, hoehe, MFarben.von(context).signal))),
      );
}

typedef _P = (double, double, double);

class _WuerfelMaler extends CustomPainter {
  _WuerfelMaler(this.lage, this.kante, this.hoehe, this.rot);

  final WuerfelLage lage;
  final double kante, hoehe;
  final Color rot;

  /// Augen, Normale, Achse nach rechts, Achse nach unten.
  static const List<(int, _P, _P, _P)> _seiten = [
    (1, (0, 0, 1), (1, 0, 0), (0, 1, 0)),
    (6, (0, 0, -1), (-1, 0, 0), (0, 1, 0)),
    (2, (1, 0, 0), (0, 0, -1), (0, 1, 0)),
    (5, (-1, 0, 0), (0, 0, 1), (0, 1, 0)),
    (3, (0, 1, 0), (1, 0, 0), (0, 0, -1)),
    (4, (0, -1, 0), (1, 0, 0), (0, 0, 1)),
  ];

  static const _lagen = <int, List<(int, int)>>{
    1: [(0, 0)],
    2: [(-1, -1), (1, 1)],
    3: [(-1, -1), (0, 0), (1, 1)],
    4: [(-1, -1), (1, -1), (-1, 1), (1, 1)],
    5: [(-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)],
    6: [(-1, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (1, 1)],
  };

  /// Abstand des Auges in halben Kanten, Rundung der Kanten.
  static const _fern = 7.0, _rund = 0.24;

  static const _elfenbein = Color(0xFFFFF8E9), _schatten = Color(0xFF9C8460), _tinte = Color(0xFF1B1310);

  double _licht(_P n) => math.max(0.0, n.$1 * -0.34 + n.$2 * -0.62 + n.$3 * 0.71).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final s = kante / 2;
    final mitte = size.center(Offset.zero);
    // Der Schatten bleibt auf dem Tisch und wird weicher, je höher der Würfel fliegt.
    final weit = 1 + hoehe * 0.35;
    canvas.drawOval(
      Rect.fromCenter(center: mitte.translate(s * 0.12, s * 0.95), width: s * 2.5 * weit, height: s * 1.25 * weit),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.6 / weit)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * (0.22 + hoehe * 0.2)),
    );
    canvas.save();
    canvas.translate(mitte.dx, mitte.dy - hoehe * kante);
    Offset wirft(_P p) {
      final (x, y, z) = lage.dreht(p);
      final w = 1 - z / _fern;
      return Offset(x * s / w, y * s / w);
    }

    final sichtbar = [for (final a in _seiten) if (lage.dreht(a.$2).$3 > 1 / _fern) a];
    // Kern: die sichtbaren Seiten etwas kleiner, mit runder Feder umfahren. So bekommt der Umriss runde Ecken.
    const k = 1 - _rund;
    final kern = Path();
    for (final (_, n, u, v) in sichtbar) {
      _P ecke(double a, double b) => (n.$1 * k + u.$1 * a + v.$1 * b, n.$2 * k + u.$2 * a + v.$2 * b, n.$3 * k + u.$3 * a + v.$3 * b);
      kern.addPolygon([wirft(ecke(-k, -k)), wirft(ecke(k, -k)), wirft(ecke(k, k)), wirft(ecke(-k, k))], true);
    }
    final rand = Paint()
      ..shader = ui.Gradient.linear(Offset(-s, -s * 1.2), Offset(s, s * 1.2), [_elfenbein, Color.lerp(_elfenbein, _schatten, 0.55)!, _schatten], const [0, 0.55, 1]);
    canvas.drawPath(
      kern,
      rand
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 2 * _rund
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(kern, rand..style = PaintingStyle.fill);
    for (final (augen, n, u, v) in sichtbar) {
      final (nn, uu, vv) = (lage.dreht(n), lage.dreht(u), lage.dreht(v));
      canvas.save();
      canvas.transform(Float64List.fromList([
        uu.$1 * s, uu.$2 * s, 0, -uu.$3 / _fern, //
        vv.$1 * s, vv.$2 * s, 0, -vv.$3 / _fern, //
        0, 0, 1, 0, //
        nn.$1 * s, nn.$2 * s, 0, 1 - nn.$3 / _fern, //
      ]));
      final hell = _licht(nn);
      final grund = Color.lerp(_schatten, _elfenbein, 0.25 + 0.75 * hell)!;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCircle(center: Offset.zero, radius: 1 - _rund * 0.55), const Radius.circular(0.3)),
        Paint()..shader = ui.Gradient.radial(const Offset(-0.35, -0.4), 1.9, [Color.lerp(grund, Colors.white, 0.35 * hell)!, grund]),
      );
      final eins = augen == 1;
      final r = eins ? 0.27 : 0.165;
      for (final (a, b) in _lagen[augen]!) {
        final m = Offset(a * 0.46, b * 0.46);
        // Eingesenkt: unten rechts fängt der Rand Licht.
        canvas.drawCircle(m.translate(0.025, 0.03), r + 0.012, Paint()..color = Colors.white.withValues(alpha: 0.5 * hell + 0.1));
        canvas.drawCircle(m, r, Paint()..color = eins ? Color.lerp(Colors.black, rot, 0.55 + 0.45 * hell)! : _tinte);
        canvas.drawCircle(m.translate(-0.02, -0.03), r * 0.8, Paint()..color = Colors.black.withValues(alpha: eins ? 0.16 : 0.45));
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WuerfelMaler alt) => alt.lage != lage || alt.kante != kante || alt.hoehe != hoehe || alt.rot != rot;
}
