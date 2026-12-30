import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../handgriffe/bild/fundstuecke.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Was die Bande mitgenommen hat, gemalt. Das meiste kennt der Zeichner der Fundstücke, das Übrige steht hier.
class Beutebild extends StatelessWidget {
  const Beutebild(this.was, {super.key, this.groesse = 90});
  final String was;
  final double groesse;

  @override
  Widget build(BuildContext context) => AlsBild(child: CustomPaint(size: Size.square(groesse), painter: _Beute(was)));
}

class _Beute extends CustomPainter {
  const _Beute(this.was);
  final String was;

  static Paint _f(Color f) => Paint()..color = f;
  static Paint _s(Color f, double b) => Paint()..style = PaintingStyle.stroke..strokeWidth = b..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = f;

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..translate(s.width / 2, s.height / 2);
    if (fundstuecke[was] case final f?) {
      c.scale(s.width / (math.max(f.breite, f.hoehe) * 1.22));
      maleFundstueck(c, was, Rng.hashString(was));
    } else {
      c.scale(s.width / 24);
      _eigen(c);
    }
    c.restore();
  }

  /// Zwanzig mal zwanzig, um den Nullpunkt.
  void _eigen(Canvas c) {
    const eisen = Color(0xFF3B4250), gold = Color(0xFFD9A441), stein = Color(0xFFE9DFC8);
    switch (was) {
      case 'kachel':
        c
          ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-9, -9, 18, 18), const Radius.circular(0.8)), _f(const Color(0xFFF5F2EA)))
          ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-8.4, -8.4, 16.8, 16.8), const Radius.circular(0.6)), _s(const Color(0xFF2F5FA8), 0.7));
        for (var i = 0; i < 4; i++) {
          c
            ..save()
            ..rotate(i * math.pi / 2)
            ..drawPath(Path()..moveTo(0, 0)..cubicTo(-4, -3, -3, -7, 0, -7.4)..cubicTo(3, -7, 4, -3, 0, 0)..close(), _f(const Color(0xFF2F5FA8)))
            ..drawPath(Path()..moveTo(0, -1)..cubicTo(-1.6, -3, -1.2, -5, 0, -5.6)..cubicTo(1.2, -5, 1.6, -3, 0, -1)..close(), _f(const Color(0xFFA8C6EA)))
            ..drawArc(const Rect.fromLTWH(-11.6, -11.6, 6.4, 6.4), 0, math.pi / 2, false, _s(const Color(0xFF2F5FA8), 1))
            ..restore();
        }
        c.drawCircle(Offset.zero, 1.5, _f(gold));
      case 'bank':
        c
          ..drawPath(Path()..moveTo(-10, -5)..cubicTo(-6, -9, -3, -1, 0, -5)..cubicTo(3, -9, 6, -1, 10, -5), _s(const Color(0xFF9C5A2E), 4.4))
          ..drawPath(Path()..moveTo(-10, 2)..cubicTo(-6, -2, -3, 5, 0, 1.6)..cubicTo(3, -2, 6, 5, 10, 1.6), _s(const Color(0xFFB9713C), 4));
        for (final x in const [-7.0, 7.0]) {
          c.drawPath(Path()..moveTo(x - 1.6, 9)..lineTo(x - 1, 3)..moveTo(x + 1.6, 9)..lineTo(x + 1, 3), _s(eisen, 1.2));
        }
        for (var i = 0; i < 7; i++) {
          c.drawCircle(Offset(-9 + i * 3.0, -5 + math.sin(i * 1.6) * 1.2), 0.6, _f([const Color(0xFF3E8C9C), gold, const Color(0xFFC4372B)][i % 3]));
        }
      case 'wetterfahne':
        // Der Wetterhahn, der gar keiner ist: ein kleiner Stadtsoldat mit Fahne.
        c
          ..drawRect(const Rect.fromLTWH(-0.6, 1, 1.2, 9), _f(eisen))
          ..drawCircle(const Offset(0, 5), 1.5, _f(gold))
          ..drawLine(const Offset(-7, 3), const Offset(7, 3), _s(gold, 0.9))
          ..drawPath(Path()..moveTo(-3, 1)..lineTo(-2, -4)..lineTo(2, -4)..lineTo(3, 1)..close(), _f(eisen))
          ..drawCircle(const Offset(0, -5.6), 1.8, _f(eisen))
          ..drawPath(Path()..moveTo(-3, -6.4)..quadraticBezierTo(0, -9.4, 3, -6.4)..close(), _f(eisen))
          ..drawLine(const Offset(2.6, 1), const Offset(3.6, -9.6), _s(eisen, 0.8))
          ..drawPath(Path()..moveTo(3.6, -9.4)..lineTo(10.4, -8)..lineTo(8.4, -6.6)..lineTo(10, -5)..lineTo(3.4, -5)..close(), _f(gold));
      case 'katze':
        c
          ..drawPath(Path()..moveTo(-10, 6)..lineTo(0, 1.6)..lineTo(10, 6), _s(const Color(0xFF9A4A34), 2))
          ..drawPath(Path()..moveTo(-6, 3.4)..cubicTo(-9, -6, 0, -8, 4, -2)..cubicTo(6, 0, 6, 3, 5, 3.4)..close(), _f(const Color(0xFF17161D)))
          ..drawPath(Path()..moveTo(-5.4, 2)..cubicTo(-11, 1, -11, -6, -7.4, -9.4), _s(const Color(0xFF17161D), 1.6))
          ..drawCircle(const Offset(5, -4), 2.9, _f(const Color(0xFF17161D)))
          ..drawPath(Path()..moveTo(2.6, -5.4)..lineTo(3, -9)..lineTo(5, -6.6)..lineTo(7.2, -9)..lineTo(7.6, -5)..close(), _f(const Color(0xFF17161D)))
          ..drawCircle(const Offset(4.1, -4.3), 0.55, _f(gold))
          ..drawCircle(const Offset(6.3, -4.3), 0.55, _f(gold));
      case 'haken':
        c
          ..drawCircle(const Offset(0, -7), 2.4, _s(eisen, 1.6))
          ..drawPath(Path()..moveTo(0, -4.4)..lineTo(0, 0)..cubicTo(7, 1, 7, 9, 0, 9)..cubicTo(-5, 9, -6.4, 5, -5, 2.6), _s(eisen, 2.8))
          ..drawPath(Path()..moveTo(-0.7, -4)..lineTo(-0.7, 0), _s(const Color(0x66FFFFFF), 0.6))
          ..drawRect(const Rect.fromLTWH(-2, -4.4, 4, 2.4), _f(const Color(0xFF7A4528)));
      case 'saeule':
        c
          ..drawRect(const Rect.fromLTWH(-5.4, 7.6, 10.8, 1.8), _f(const Color(0xFFC9BC9C)))
          ..drawRect(const Rect.fromLTWH(-3.6, -6.4, 7.2, 14), _f(stein))
          ..drawPath(Path()..moveTo(-5.4, -9)..lineTo(5.4, -9)..lineTo(5.4, -7.6)..quadraticBezierTo(4.4, -6, 3.6, -6)..lineTo(-3.6, -6)..quadraticBezierTo(-4.4, -6, -5.4, -7.6)..close(), _f(const Color(0xFFF4ECD8)));
        for (final x in const [-2.4, -0.8, 0.8, 2.4]) {
          c.drawLine(Offset(x, -5.4), Offset(x, 7), _s(const Color(0x559C8A62), 0.5));
        }
        c.drawPath(Path()..moveTo(3.6, 1)..lineTo(2.2, 2.4)..lineTo(3.6, 3.8)..close(), _f(const Color(0xFFB9AB88)));
      case 'zeiger':
        c
          ..save()
          ..rotate(0.7)
          ..drawPath(Path()..moveTo(0, -9.6)..lineTo(2.4, -5)..lineTo(0.8, -5)..lineTo(0.8, 3)..lineTo(-0.8, 3)..lineTo(-0.8, -5)..lineTo(-2.4, -5)..close(), _f(gold))
          ..drawCircle(const Offset(0, 4.4), 2.4, _s(gold, 1.4))
          ..drawCircle(const Offset(0, -1), 1.5, _s(gold, 0.9))
          ..drawLine(const Offset(-0.4, -7), const Offset(-0.4, 2.6), _s(const Color(0x88FFF4CE), 0.4))
          ..restore();
      case 'dampf':
        for (final (x, y, r) in const [(-4.0, 3.0, 4.2), (3.0, 4.0, 4.6), (0.0, -0.6, 4.8), (-5.0, -3.4, 3.2), (4.6, -3.0, 3.6), (0.6, -6.6, 3.0)]) {
          c
            ..drawCircle(Offset(x + 0.4, y + 0.7), r, _f(const Color(0x33203050)))
            ..drawCircle(Offset(x, y), r, _f(const Color(0xF2F7FBFA)));
        }
        for (final x in const [-3.0, 0.6, 4.0]) {
          c.drawPath(Path()..moveTo(x, 4)..cubicTo(x - 2, 1, x + 2, -1, x, -4), _s(const Color(0x66709AAA), 0.8));
        }
      case 'wegweiser':
        c
          ..drawPath(Path()..moveTo(-4.4, 9)..lineTo(-4.4, -4)..quadraticBezierTo(-4.4, -9, 0, -9)..quadraticBezierTo(4.4, -9, 4.4, -4)..lineTo(4.4, 9)..close(), _f(stein))
          ..drawPath(Path()..moveTo(1.6, 9)..lineTo(1.6, -8.6)..quadraticBezierTo(4.4, -8, 4.4, -4)..lineTo(4.4, 9)..close(), _f(const Color(0x22000000)))
          ..drawPath(Path()..moveTo(-1.8, 1)..lineTo(-1.8, -5)..moveTo(0, 1)..lineTo(0, -5)..moveTo(1.8, 1)..lineTo(1.8, -5)..moveTo(-2.6, -5)..lineTo(2.6, -5)..moveTo(-2.6, 1)..lineTo(2.6, 1), _s(const Color(0xFF7A6B4A), 0.8))
          ..drawPath(Path()..moveTo(-7, 9.4)..lineTo(7, 9.4), _s(const Color(0xFF5E8A4C), 1.6));
      case 'vorhang':
        c.drawRect(const Rect.fromLTWH(-9.6, -9.4, 19.2, 1.8), _f(gold));
        for (final r in const [-1.0, 1.0]) {
          c.drawPath(Path()..moveTo(r * 9, -8)..lineTo(r * 0.4, -8)..quadraticBezierTo(r * 1.4, 0, r * 6.4, 2.6)..quadraticBezierTo(r * 5, 6, r * 4.6, 9.4)..lineTo(r * 9, 9.4)..close(), _f(const Color(0xFFB3262B)));
          for (final d in const [2.2, 4.2, 6.4]) {
            c.drawPath(Path()..moveTo(r * d, -8)..quadraticBezierTo(r * (d + 0.6), 0, r * 7.6, 2.8), _s(const Color(0x55400008), 0.6));
          }
          c.drawCircle(Offset(r * 7, 2.8), 1.2, _f(gold));
        }
      case _:
        assert(false, 'Kein Bild für: $was');
    }
  }

  @override
  bool shouldRepaint(_Beute alt) => alt.was != was;
}

/// Ein Regalfach aus dem Fundbüro: das Ding, sein Zettel und wem es gehört.
class Beuteblatt extends StatelessWidget {
  const Beuteblatt(this.stadt, {super.key});
  final Stadt stadt;

  @override
  Widget build(BuildContext context) {
    final s = papierschrift(context), breit = MRahmen.doppelseite(context), l = L.of(context), n = stadt.beute.name;
    return Blatt(
      child: Row(
        children: [
          Container(width: breit ? 150 : 104, height: breit ? 150 : 104, alignment: Alignment.center, decoration: BoxDecoration(color: Bahn.blau, borderRadius: BorderRadius.circular(6)), child: Beutebild(stadt.beute.was, groesse: breit ? 130 : 88)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.els_aus(stadt.name), style: s.copyWith(fontSize: s.fontSize! - 2, color: const Color(0xFF8A6A2E), fontWeight: FontWeight.w800)),
                Text(grossVorn(n), style: s.copyWith(fontSize: s.fontSize! + 1.5, height: 1.15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(stadt.beute.text, style: s),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
