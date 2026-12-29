import 'dart:math' as math;
import 'dart:ui';

/// Der Vogel, den jemand nachts ausschneidet, zwölfmal, und jedes Mal ein wenig besser. [stufe] geht von 1 bis 12.
/// Mitte im Ursprung, blickt nach rechts, rund hundert Einheiten breit.
void maleUebungsvogel(Canvas c, int stufe, {Color farbe = const Color(0xFF0A0708), Color auge = const Color(0xFFF4ECD6)}) {
  final k = ((stufe - 1) / 11).clamp(0.0, 1.0), krumm = math.pow(1 - k, 1.25).toDouble(), z = math.Random(stufe * 97 + 13);
  Offset wackel(Offset o, [double wie = 1]) => o + Offset(z.nextDouble() - 0.5, z.nextDouble() - 0.5) * (17 * krumm * wie);

  // Über zwölf Bilder schlägt er zweimal mit den Flügeln.
  final schlag = math.sin((stufe - 1) / 12 * 4 * math.pi + 1.2);
  final rumpf = [
    const Offset(52, -3), // Schnabel
    const Offset(40, -14),
    const Offset(29, -15),
    const Offset(15, -11),
    const Offset(-14, -9),
    const Offset(-38, -7),
    const Offset(-62, -15), // Schwanz
    const Offset(-52, -2),
    const Offset(-60, 9),
    const Offset(-34, 6),
    const Offset(-6, 14),
    const Offset(18, 12),
    const Offset(33, 4),
    const Offset(42, 0),
  ].map((o) => wackel(Offset(o.dx > 26 ? 26 + (o.dx - 26) * (0.35 + 0.65 * k) : o.dx, o.dy))).toList();
  final spitze = Offset(-14 - 10 * schlag.abs(), schlag > -0.1 ? -22 - 40 * schlag : 18 - 34 * schlag);
  // Am ersten Vogel sitzt der Flügel am Bauch, danach wandert er dorthin, wo er hingehört.
  final sitz = stufe == 1 ? const Offset(12, 16) : Offset(-4 + 10 * krumm, -6 + 8 * krumm);
  final fluegel = [
    sitz + const Offset(18, -1),
    sitz + spitze * 0.55 + const Offset(16, 0),
    sitz + spitze,
    sitz + spitze * 0.72 + const Offset(-14, 6),
    sitz + spitze * 0.42 + const Offset(-20, 8),
    sitz + const Offset(-19, 3),
  ].map((o) => wackel(o, 1.2)).toList();

  final p = Paint()
    ..isAntiAlias = true
    ..color = farbe;
  c.drawPath(_umriss(rumpf, k), p);
  c.drawPath(_umriss(fluegel, k), p);
  final a = wackel(Offset(26 + 12 * (0.35 + 0.65 * k), -8), 0.5);
  c.drawCircle(a, 2.6 + 2 * krumm, p..color = auge);
}

/// Am Anfang nur gerade Schnitte, am Ende runde.
Path _umriss(List<Offset> o, double k) {
  final weg = Path()..fillType = PathFillType.nonZero;
  if (k < 0.4) return weg..addPolygon(o, true);
  Offset mitte(int i) => Offset.lerp(o[i % o.length], o[(i + 1) % o.length], 0.5)!;
  weg.moveTo(mitte(0).dx, mitte(0).dy);
  for (var i = 1; i <= o.length; i++) {
    final e = o[i % o.length], m = mitte(i), s = Offset.lerp(Offset.lerp(mitte(i - 1), m, 0.5)!, e, 0.45 + 0.55 * (1 - (k - 0.4) * 0.5))!;
    weg.quadraticBezierTo(s.dx, s.dy, m.dx, m.dy);
  }
  return weg..close();
}
