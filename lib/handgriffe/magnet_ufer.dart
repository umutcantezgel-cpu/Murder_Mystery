import 'dart:math' as math;
import 'dart:ui';

import '../game/scene/kleintiere.dart';
import '../game/szenen_erweiterung.dart' show Kleines;

/// Wo der Magnet ins Wasser geht: nachts auf dem See oder (`"kanal": {licht, stelle, wetter}`) am Kanal in der Altstadt, mit
/// Häusern am anderen Ufer, einer Mauer mit Geländer und dem Licht der Tageszeit.
class Ufer {
  Ufer(Map<Object?, Object?>? kanal)
    : stadt = kanal != null,
      licht = kanal?['licht'] as String? ?? 'abend',
      stelle = (kanal?['stelle'] as num? ?? 0).toInt(),
      wetter = kanal?['wetter'] as String? ?? 'clear';

  final bool stadt;
  final String licht, wetter;
  final int stelle;

  bool get sterne => licht == 'abend' && wetter == 'clear';

  List<Color> get himmel => !stadt
      ? const [Color(0xFF070B1E), Color(0xFF1B2850)]
      : switch (licht) {
          'tag' => wetter == 'clear' ? const [Color(0xFF5F97B8), Color(0xFFD5E2DC)] : const [Color(0xFF76838E), Color(0xFFBFC6C6)],
          'daemmerung' => const [Color(0xFF3C3B66), Color(0xFFE09A6C)],
          _ => const [Color(0xFF0A0F24), Color(0xFF232C52)],
        };

  List<Color> get wasser => !stadt
      ? const [Color(0xFF2E6A78), Color(0xFF17424F), Color(0xFF0B2630), Color(0xFF07171C)]
      : switch (licht) {
          'tag' => const [Color(0xFF7FA894), Color(0xFF3F756B), Color(0xFF1F4A48), Color(0xFF123332)],
          'daemmerung' => const [Color(0xFF9A7A72), Color(0xFF46606A), Color(0xFF1D3841), Color(0xFF0E2229)],
          _ => const [Color(0xFF2C5560), Color(0xFF16363F), Color(0xFF0A2029), Color(0xFF061318)],
        };

  /// Licht, das von oben ins Wasser fällt.
  Color get strahl => switch (licht) { 'tag' when stadt => const Color(0x4DFFFBE0), 'daemmerung' when stadt => const Color(0x40FFC890), _ => const Color(0x33FFE2A0) };

  /// Wie wenig man außerhalb der Lampe sieht, 0 bis 1.
  double get truebe => !stadt ? 1 : switch (licht) { 'tag' => 0.5, 'daemmerung' => 0.8, _ => 1 };

  /// Die Häuser am anderen Ufer und ihr Spiegelbild auf den ersten Wellen.
  void haeuser(Canvas c, Size g, Rect w) {
    final r = math.Random(41 + stelle * 7), fuss = w.top - 20;
    final wand = switch (licht) { 'tag' => const Color(0xFF8E8F8C), 'daemmerung' => const Color(0xFF4C4257), _ => const Color(0xFF141A30) };
    var x = -10.0;
    while (x < g.width) {
      final b = 34 + r.nextDouble() * 34, h = 34 + r.nextDouble() * 40, ton = Color.lerp(wand, r.nextBool() ? const Color(0xFFB0744E) : const Color(0xFF6D8590), licht == 'abend' ? 0.08 : 0.3)!;
      final first = r.nextInt(3), o = fuss - h;
      final p = Path()..moveTo(x, fuss)..lineTo(x, o);
      switch (first) {
        case 0:
          p..lineTo(x + b / 2, o - b * 0.42)..lineTo(x + b, o);
        case 1: // Treppengiebel
          for (var i = 1; i <= 3; i++) {
            p..lineTo(x + b * (i - 1) / 7, o - i * 6)..lineTo(x + b * i / 7, o - i * 6);
          }
          for (var i = 3; i >= 1; i--) {
            p..lineTo(x + b - b * i / 7, o - i * 6)..lineTo(x + b - b * (i - 1) / 7, o - i * 6);
          }
          p.lineTo(x + b, o);
        default:
          p..lineTo(x + b * 0.12, o - 11)..lineTo(x + b * 0.88, o - 11)..lineTo(x + b, o);
      }
      p..lineTo(x + b, fuss)..close();
      c.drawPath(p, Paint()..color = ton);
      for (var fy = o + 7; fy < fuss - 24; fy += 13) {
        for (var fx = x + 6; fx < x + b - 8; fx += 11) {
          final an = licht != 'tag' && r.nextInt(licht == 'abend' ? 2 : 3) == 0;
          c.drawRect(Rect.fromLTWH(fx, fy, 5, 7), Paint()..color = an ? const Color(0xFFFFD27A) : const Color(0x44101418));
        }
      }
      c.drawRect(Rect.fromLTWH(x, w.top + 2, b, h * 0.5), Paint()..shader = Gradient.linear(Offset(0, w.top), Offset(0, w.top + h * 0.5), [ton.withValues(alpha: 0.4), ton.withValues(alpha: 0)]));
      x += b + r.nextInt(3) * 4;
    }
  }

  /// Was schon so lange unten liegt, dass kein Magnet es mehr hebt.
  void wrack(Canvas c, Rect w, double Function(double x) boden) {
    final s = (w.shortestSide / 300).clamp(0.8, 1.7), strich = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.4
      ..color = const Color(0xCC22332E);
    final x = w.width * const [0.7, 0.22, 0.5][stelle % 3];
    c
      ..save()
      ..translate(w.left + x, w.top + boden(x) - w.top + 4)
      ..scale(s);
    switch (stelle % 3) {
      case 0: // Ein Fahrrad, das sich ausruht.
        c.rotate(-0.16);
        for (final m in const [Offset(-34, -20), Offset(34, -20)]) {
          c.drawCircle(m, 22, strich);
          for (var i = 0; i < 6; i++) {
            final a = i * math.pi / 6;
            c.drawLine(m - Offset(math.cos(a), math.sin(a)) * 21, m + Offset(math.cos(a), math.sin(a)) * 21, Paint()..color = const Color(0x8822332E)..strokeWidth = 1);
          }
        }
        c
          ..drawPath(Path()..moveTo(-34, -20)..lineTo(-12, -50)..lineTo(24, -50)..lineTo(0, -20)..lineTo(-34, -20)..moveTo(0, -20)..lineTo(-15, -58)..moveTo(34, -20)..lineTo(22, -60)..lineTo(33, -65), strich)
          ..drawLine(const Offset(-24, -58), const Offset(-7, -59), strich);
      case 1: // Ein Gartenstuhl, bis zu den Knien im Schlamm.
        c
          ..rotate(0.2)
          ..drawPath(Path()..moveTo(-20, 4)..lineTo(-20, -34)..lineTo(18, -34)..lineTo(20, 4)..moveTo(-20, -34)..lineTo(-29, -78)..moveTo(-8, -34)..lineTo(-18, -80)..moveTo(-29, -78)..lineTo(-14, -81)..moveTo(-26, -62)..lineTo(-14, -64), strich);
      default: // Der Rest von einem Ruderboot.
        final p = Path()..moveTo(-84, -30)..quadraticBezierTo(-60, 6, 0, 6)..quadraticBezierTo(58, 6, 78, -22)..lineTo(70, -24)..quadraticBezierTo(40, -8, 0, -8)..quadraticBezierTo(-52, -8, -76, -32)..close();
        c.drawPath(p, Paint()..color = const Color(0xE0283830));
        for (var i = -3; i <= 3; i++) {
          c.drawLine(Offset(i * 20, -4), Offset(i * 22, -26 + i.abs() * 2 - (i.isOdd ? 8 : 0)), strich);
        }
    }
    c.restore();
  }

  /// Mauerkrone und Geländer, über der Wasserlinie. Vorn schwimmt manchmal jemand vorbei.
  void kaimauer(Canvas c, Size g, Rect w, double t) {
    final y = w.top - 34, hell = switch (licht) { 'tag' => const Color(0xFFA9A695), 'daemmerung' => const Color(0xFF7E6C6C), _ => const Color(0xFF43485A) };
    final fuge = Paint()..color = const Color(0x55000000)..strokeWidth = 1.4;
    final eisen = Paint()..color = const Color(0xFF23282C)..strokeWidth = 3;
    c
      ..drawLine(Offset(0, y - 26), Offset(g.width, y - 26), eisen)
      ..drawLine(Offset(0, y - 12), Offset(g.width, y - 12), eisen..strokeWidth = 2);
    for (var x = 26.0; x < g.width; x += 74) {
      c
        ..drawLine(Offset(x, y - 27), Offset(x, y), eisen..strokeWidth = 3.4)
        ..drawCircle(Offset(x, y - 29), 3.2, eisen);
    }
    c
      ..drawRect(Rect.fromLTRB(0, y, g.width, y + 16), Paint()..shader = Gradient.linear(Offset(0, y), Offset(0, y + 16), [hell, Color.lerp(hell, const Color(0xFF000000), 0.45)!]))
      ..drawRect(Rect.fromLTRB(0, y + 16, g.width, y + 20), Paint()..color = const Color(0x77000000))
      ..drawLine(Offset(0, y + 1), Offset(g.width, y + 1), Paint()..color = const Color(0x55FFFFFF)..strokeWidth = 1.4);
    for (var x = 14.0; x < g.width; x += 58) {
      c.drawLine(Offset(x, y + 1), Offset(x + 2, y + 16), fuge);
    }
    if (licht == 'abend') {
      final m = Offset(w.center.dx + 90, y - 20);
      c.drawCircle(m, 80, Paint()
        ..blendMode = BlendMode.plus
        ..shader = Gradient.radial(m, 80, const [Color(0x44FFC873), Color(0x00FFC873)]));
    }
    final weit = g.width + 160;
    for (var i = 0; i < 2; i++) {
      final x = ((t * (11 + i * 5) + 120 + i * 330) % weit) - 80, links = i.isOdd;
      c
        ..save()
        ..translate(links ? g.width - x : x, w.top + 3 + math.sin(t * 1.1 + i * 2) * 1.4)
        ..scale(1.5);
      Kleintiere.male(c, Offset.zero, Kleines('ente$i', 'ente', 0, 0, blick: links ? math.pi * 0.75 : -math.pi / 4, tut: 'schwimmt'), t);
      c.restore();
    }
  }
}
