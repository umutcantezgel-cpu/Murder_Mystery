import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'stift.dart';

/// Wo Torte, Brett und der andere stehen, wenn man das eine Ende des Bretts in den Händen hat.
class Tragplan {
  Tragplan(Rect frei, Size g) {
    m = frei.height > frei.width * 0.9 ? math.min(frei.width / 52, frei.height / 82) : math.min(frei.width / 84, frei.height / 58);
    final x = g.width / 2, unten = math.min(frei.bottom - 7 * m, frei.top + 74 * m);
    brett = Offset(x, unten);
    flucht = Offset(x, unten - 41 * m);
    kopf = Offset(x, unten - 47 * m);
  }

  /// Die Mitte des Bretts, der Punkt, auf den der Gang zuläuft, und der Kopf dessen, der rückwärts geht.
  late final double m;
  late final Offset brett, flucht, kopf;

  /// So weit kann die Torte auf dem Brett rutschen.
  double get spiel => 10 * m;
}

/// Der Gang durch die Burg, das Brett und eine Torte mit Zinnen.
abstract final class Tortenbild {
  static const _stein = Color(0xFF9A8568), _marzipan = Color(0xFFF1E3C2), _guss = Color(0xFFF7F1E4), _ranke = Color(0xFF6F8F4C);

  // ---------------------------------------------------------------- Die Burg

  /// Ein Bogen aus Stein, wie er im Gang alle paar Schritte steht. Seine lichte Weite ist vierzig,
  /// sein Boden liegt bei null, in der Mitte ist ein Loch. [art] null ist kahl, eins trägt Licht.
  static const bogenblatt = Rect.fromLTRB(-90, -110, 90, 0);

  /// Mit [fabrik] ist es der Flur einer Schokoladenfabrik: Backstein, und oben laufen warme Kupferrohre.
  static void bogen(Canvas c, int art, {bool fabrik = false}) {
    final s = Stift(c, 11 + art), z = MaterialZufall(11 + art);
    final loch = Path()..moveTo(-20, 1)..lineTo(-20, -34)..cubicTo(-20, -52, -9, -60, 0, -62)..cubicTo(9, -60, 20, -52, 20, -34)..lineTo(20, 1)..close();
    c
      ..save()
      ..clipPath(Path()..fillType = PathFillType.evenOdd..addRect(bogenblatt)..addPath(loch, Offset.zero))
      ..drawRect(bogenblatt, Paint()..color = fabrik ? const Color(0xFFB9A48C) : const Color(0xFF5F513F));
    for (var y = 0.0, r = 0; y > -110; y -= 8, r++) {
      for (var x = -96.0 + (r.isEven ? 0 : 7); x < 90; x += 14) {
        final f = fabrik ? misch(const Color(0xFFA65F44), const Color(0xFF86452F), z.naechste()) : misch(const Color(0xFF7D6B53), const Color(0xFF635542), z.naechste());
        s.koerper(eckPfad(Offset(x + 7, y - 4), 13.3 + z.zwischen(-0.4, 0.2), 7.4, 0.9), f, h: 0, glanz: 0.1, kante: 0.25);
      }
    }
    c.restore();
    // Die Keilsteine um die Öffnung.
    final m = loch.computeMetrics().first, n = 21, weit = m.length - 40;
    for (var i = 0; i < n; i++) {
      final t = m.getTangentForOffset(weit * (i + 0.5) / n)!;
      if (t.position.dy > 0) continue;
      final aussen = Offset(t.position.dx.sign * 0.001 + t.position.dx, t.position.dy + 26);
      final w = t.position.dy > -34 ? (t.position.dx < 0 ? math.pi : 0.0) : math.atan2(aussen.dy - 0, aussen.dx);
      final innen = weit / n / 2 - 0.16, breit = innen * (t.position.dy > -34 ? 1 : 1.27);
      s.koerper(gedreht(vieleck([Offset(-0.4, -innen), Offset(5.6, -breit), Offset(5.6, breit), Offset(-0.4, innen)]), w, t.position), misch(_stein, const Color(0xFFB7A080), z.naechste()), h: 0.5, glanz: 0.2, kante: 0.25);
    }
    if (fabrik) {
      for (final (y, d) in const [(-68.0, 4.2), (-75.0, 3.0)]) {
        s.metall(eckPfad(Offset(0, y), 180, d, d / 2), const Color(0xFFB8733C), h: 0.8);
        for (final x in const [-58.0, -24.0, 24.0, 58.0]) {
          s.metall(eckPfad(Offset(x, y), 3, d + 1.6, 0.6), const Color(0xFFD9A55C), h: 0.4);
        }
      }
    }
    if (art == 0) return;
    for (final x in const [-1.0, 1.0]) {
      final o = Offset(x * 26.5, -33);
      s
        ..hauch(o, 15, const Color(0x99FFC46A))
        ..metall(eckPfad(o + const Offset(0, 5), 1.4, 7, 0.4), const Color(0xFF3C342C), h: 0.5)
        ..koerper(vieleck([o + const Offset(-2.2, -3), o + const Offset(2.2, -3), o + const Offset(1.6, 2.4), o + const Offset(-1.6, 2.4)]), const Color(0xFFFFDC92), h: 0.4, glanz: 0.5, tief: 0.05)
        ..linie(vieleck([o + const Offset(-2.2, -3), o + const Offset(2.2, -3), o + const Offset(1.6, 2.4), o + const Offset(-1.6, 2.4)]), const Color(0xFF3C342C), 0.6);
    }
    if (fabrik) return;
    // Reste der Geburtstagsgirlande.
    final leine = Path()..moveTo(-20, -40)..quadraticBezierTo(0, -30, 20, -42);
    s.linie(leine, const Color(0xFFE9DFC8), 0.35);
    final l = leine.computeMetrics().first;
    for (var i = 1; i < 9; i++) {
      final q = l.getTangentForOffset(l.length * i / 9)!.position;
      s.koerper(vieleck([q + const Offset(-1.7, 0), q + const Offset(1.7, 0), q + const Offset(0, 3.8)]), const [Color(0xFFD9A441), Color(0xFF5E8FA8), Color(0xFF7FA35C), Color(0xFFD98452)][i % 4], h: 0.2);
    }
  }

  /// Eine schmale Tür aus Bohlen, durch die es gleich hindurch muss. Ihr Boden liegt bei null.
  static const tuerblatt = Rect.fromLTRB(-126, -78, 126, 0);

  static void tuer(Canvas c) {
    final s = Stift(c, 21), z = MaterialZufall(21);
    for (final x in const [-1.0, 1.0]) {
      for (var i = 0; i < 14; i++) {
        final f = misch(const Color(0xFF6B4A2C), const Color(0xFF553820), z.naechste());
        s.koerper(eckPfad(Offset(x * (26 + i * 7.6), -38), 7.4, 78, 0.5), f, h: 0, glanz: 0.12, kante: 0.25);
      }
      s
        ..koerper(eckPfad(Offset(x * 20.4, -36), 5, 73, 0.6), const Color(0xFF8A6239), h: 1, glanz: 0.25, kante: 0.3)
        ..metall(eckPfad(Offset(x * 27, -52), 11, 2.4, 0.8), const Color(0xFF4A4640), h: 0.4)
        ..metall(eckPfad(Offset(x * 27, -18), 11, 2.4, 0.8), const Color(0xFF4A4640), h: 0.4);
    }
    s.koerper(eckPfad(const Offset(0, -73), 48, 7, 0.8), const Color(0xFF8A6239), h: 1.2, glanz: 0.25, kante: 0.3);
  }

  /// Zwei Beine, quer über den Weg, mit zwei verschiedenen Socken. Der Boden ist bei null.
  static const beineblatt = Rect.fromLTRB(-58, -14, 24, 8);

  static void beine(Canvas c) {
    final s = Stift(c, 31);
    // Die Kiste, auf der jemand sitzt und schläft.
    for (var i = 0; i < 3; i++) {
      s.koerper(eckPfad(Offset(-47, -4.6 + i * 5), 20, 4.8, 0.6), i.isEven ? const Color(0xFF9A7144) : const Color(0xFF8C653B), h: 0.4, glanz: 0.12, kante: 0.2);
    }
    for (final (y, socke, weit) in const [(-3.0, Color(0xFFE0A83C), 14.0), (1.4, Color(0xFF4F87A0), 19.0)]) {
      s
        ..koerper(Path()..moveTo(-46, y - 5)..lineTo(weit - 13, y - 3)..lineTo(weit - 13, y + 1.6)..lineTo(-46, y + 2.4)..close(), const Color(0xFF3F4C63), h: 0.9, glanz: 0.2)
        ..koerper(eckPfad(Offset(weit - 9.4, y - 0.7), 8, 4, 1), socke, h: 0.6);
      for (var i = 0; i < 3; i++) {
        s.strich(Offset(weit - 12 + i * 2.4, y - 2.5), Offset(weit - 12 + i * 2.4, y + 1.1), ton(socke, 0.45), 0.8);
      }
      s
        ..koerper(Path()..moveTo(weit - 6, y + 1.8)..lineTo(weit - 6, y - 3.4)..quadraticBezierTo(weit - 3.6, y - 9.4, weit - 0.4, y - 8.6)..quadraticBezierTo(weit + 1.6, y - 3, weit + 0.4, y + 1.8)..close(), const Color(0xFFE9E4D8), h: 0.8)
        ..koerper(eckPfad(Offset(weit + 0.6, y - 3.2), 1.6, 10.6, 0.7), const Color(0xFFC9563C), h: 0.2)
        ..strich(Offset(weit - 5, y - 3.8), Offset(weit - 2.4, y - 5), const Color(0xFF8A8172), 0.4)
        ..strich(Offset(weit - 4.6, y - 5.4), Offset(weit - 2, y - 6.4), const Color(0xFF8A8172), 0.4);
    }
  }

  // ---------------------------------------------------------------- Brett und Hände

  /// Das Brett um die Mitte, dazu deine Hände in Topfhandschuhen.
  static const brettblatt = Rect.fromLTRB(-46, -12, 46, 46);

  static void brett(Canvas c) {
    final s = Stift(c, 41), z = MaterialZufall(41);
    final p = vieleck(const [Offset(-18, -7), Offset(18, -7), Offset(24, 6), Offset(-24, 6)]);
    s.koerper(p, const Color(0xFFB98A54), h: 2.4, glanz: 0.24, tief: 0.2, kante: 0.2);
    c
      ..save()
      ..clipPath(p);
    for (var i = -7; i <= 7; i++) {
      s.linie(Path()..moveTo(i * 2.5, -7)..quadraticBezierTo(i * 2.9 + z.zwischen(-0.6, 0.6), 0, i * 3.4, 6), Color.fromRGBO(90, 54, 20, z.zwischen(0.12, 0.34)), 0.2);
    }
    c.restore();
    s
      ..koerper(vieleck(const [Offset(-24, 6), Offset(24, 6), Offset(24, 8), Offset(-24, 8)]), const Color(0xFF8E6436), h: 0.8, kante: 0.1)
      ..koerper(ovalPfad(Offset.zero, 33, 9.4), const Color(0xFFFBF7EC), h: 0.2, glanz: 0.02, tief: 0.06, kante: 0);
    // Papierspitze.
    for (var i = 0; i < 34; i++) {
      final w = i / 34 * 2 * math.pi, o = Offset(math.cos(w) * 16.6, math.sin(w) * 4.7);
      s
        ..kreis(o, 0.86, const Color(0xFFFBF7EC))
        ..kreis(o, 0.3, const Color(0xFFB98A54));
    }
    for (final x in const [-1.0, 1.0]) {
      c
        ..save()
        ..translate(x * 23.6, 8)
        ..scale(x, 1)
        ..rotate(0.2);
      s
        ..koerper(Path()..moveTo(-3.4, 6)..cubicTo(-4, 20, 2, 34, 8, 44)..lineTo(24, 40)..cubicTo(13, 28, 9, 16, 6.6, 6)..close(), const Color(0xFF4B5A66), h: 1, glanz: 0.12, tief: 0.4)
        ..koerper(eckPfad(const Offset(1.6, 6.8), 12, 3.4, 1.4), const Color(0xFFE8E0CE), h: 0.5);
      final hand = Path()..moveTo(-4, 6)..cubicTo(-7, 0, -6.6, -6, -1.4, -7)..cubicTo(4.8, -8, 8, -3.6, 7.2, 6)..close();
      s.koerper(hand, const Color(0xFF5F8FA0), h: 0.9, glanz: 0.22);
      c
        ..save()
        ..clipPath(hand);
      for (var i = -4; i < 5; i++) {
        s
          ..strich(Offset(i * 2.4 - 6, -8), Offset(i * 2.4 + 6, 8), const Color(0x55FFFFFF), 0.5)
          ..strich(Offset(i * 2.4 + 6, -8), Offset(i * 2.4 - 6, 8), const Color(0x55FFFFFF), 0.5);
      }
      c.restore();
      // Der Daumen liegt oben auf dem Brett.
      s.koerper(gedreht(ovalPfad(Offset.zero, 4.4, 8.4), -0.5, const Offset(-4.6, -3.6)), const Color(0xFF6C9BAB), h: 0.7, glanz: 0.25);
      c.restore();
    }
  }

  // ---------------------------------------------------------------- Wer das andere Ende hält

  /// Der Oberkörper unter dem Kopf, die Schultern liegen bei null.
  static const rumpfblatt = Rect.fromLTRB(-14, -3, 14, 40);

  static void rumpf(Canvas c, Color hemd, Color schuerze) {
    final s = Stift(c, 81);
    s
      ..koerper(Path()..moveTo(-9, -1)..cubicTo(-13, 6, -11.5, 18, -11, 39)..lineTo(11, 39)..cubicTo(11.5, 18, 13, 6, 9, -1)..close(), hemd, h: 0, glanz: 0.1, tief: 0.3, kante: 0)
      ..koerper(Path()..moveTo(-5.4, -2)..lineTo(5.4, -2)..cubicTo(6, 7, 10, 9, 11, 13)..lineTo(11.4, 39)..lineTo(-11.4, 39)..lineTo(-11, 13)..cubicTo(-10, 9, -6, 7, -5.4, -2)..close(), schuerze, h: 0.7, glanz: 0.12, tief: 0.3, kante: 0.14)
      ..linie(Path()..moveTo(-4.9, 0)..cubicTo(-5.2, 8, -9.6, 9.6, -10.3, 13.6), const Color(0x55FFFFFF), 0.18)
      ..linie(Path()..moveTo(4.9, 0)..cubicTo(5.2, 8, 9.6, 9.6, 10.3, 13.6), const Color(0x55FFFFFF), 0.18);
    // Mehl, von der ganzen Nacht.
    final z = MaterialZufall(81);
    for (var i = 0; i < 26; i++) {
      s.kreis(Offset(z.zwischen(-8, 8), z.zwischen(4, 26)), z.zwischen(0.1, 0.42), Color.fromRGBO(255, 252, 240, z.zwischen(0.2, 0.6)));
    }
  }

  /// Der rechte Arm mit hochgekrempeltem Ärmel. Die Schulter liegt bei null, die Hand bei [hand].
  static const armblatt = Rect.fromLTRB(-6, -6, 20, 34), hand = Offset(11.6, 28.5);

  static void arm(Canvas c, Color hemd, Color haut) {
    final s = Stift(c, 91);
    s.koerper(Path()..moveTo(7.6, 14)..cubicTo(10.6, 18, 9.6, 23, 9.4, 27)..lineTo(14.2, 27.6)..cubicTo(15.4, 22, 14.6, 17, 13, 12)..close(), haut, h: 0.4, glanz: 0.12, tief: 0.3, kante: 0.08);
    s.koerper(Path()..moveTo(-4, -1.4)..cubicTo(1.6, -2.8, 7, 0, 10.4, 5.4)..cubicTo(12.6, 8.4, 13.8, 11, 14.4, 15)..cubicTo(12, 17, 9, 17.4, 6.4, 16.4)..cubicTo(6, 11.4, 2.6, 6.6, -4.4, 5.2)..close(), hemd, h: 0.8, glanz: 0.12, tief: 0.32, kante: 0.1);
    s.koerper(gedreht(eckPfad(Offset.zero, 9, 2.8, 1.2), -0.16, const Offset(10.6, 15.6)), ton(hemd, 0.12), h: 0.4, tief: 0.2, kante: 0.1);
    for (final (a, b) in const [(Offset(3, 1), Offset(7.6, 8)), (Offset(6.6, 1.4), Offset(10, 9.4))]) {
      s.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(b.dx - 1, a.dy + 2, b.dx, b.dy), const Color(0x2A2A2018), 0.3);
    }
    // Vier Finger um die Kante, der Daumen obenauf.
    s.koerper(ovalPfad(const Offset(11.8, 27.6), 7, 5), haut, h: 0.4, glanz: 0.14, tief: 0.2, kante: 0.08);
    for (var i = 0; i < 4; i++) {
      s.koerper(gedreht(eckPfad(Offset.zero, 1.5, 3.8, 0.75), 0.06 * (1.5 - i), Offset(9.4 + i * 1.58, 29.8 + (i == 0 || i == 3 ? -0.4 : 0))), ton(haut, 0.04), h: 0.2, glanz: 0.16, tief: 0.16, kante: 0.1);
    }
  }

  /// Der Tisch, auf dem sie endlich stehen darf. Die Mitte des Bretts liegt bei null.
  static const tischblatt = Rect.fromLTRB(-90, -16, 90, 50);

  static void tisch(Canvas c) {
    final s = Stift(c, 101), z = MaterialZufall(101);
    s
      ..koerper(eckPfad(const Offset(0, 22), 180, 60, 1), const Color(0xFFEFE6D2), h: 1.6, glanz: 0.1, tief: 0.12, kante: 0.1)
      ..strich(const Offset(-90, -5.4), const Offset(90, -5.4), const Color(0x885E8FA8), 0.5)
      ..strich(const Offset(-90, -4.2), const Offset(90, -4.2), const Color(0x555E8FA8), 0.24);
    for (final x in const [-1.0, 1.0]) {
      for (final (o, w) in [(Offset(x * 34, 1), 15.0), (Offset(x * 53, 12), 19.0), (Offset(x * 74, -1), 15.0)]) {
        s
          ..koerper(ovalPfad(o, w, w * 0.34), const Color(0xFFFCFAF4), h: 0.5, glanz: 0.3, tief: 0.1, kante: 0.1)
          ..linie(ovalPfad(o + const Offset(0, -0.1), w * 0.68, w * 0.2), const Color(0x885E8FA8), 0.22);
      }
    }
    for (var i = 0; i < 90; i++) {
      final f = const [Color(0xFFD9A441), Color(0xFF5E8FA8), Color(0xFF7FA35C), Color(0xFFD98452)][i % 4];
      s.koerper(gedreht(eckPfad(Offset.zero, z.zwischen(0.6, 1.4), z.zwischen(0.3, 0.6), 0.1), z.zwischen(0, 3), Offset(z.zwischen(-84, 84), z.zwischen(-4, 40))), f, h: 0.05, kante: 0);
    }
  }

  // ---------------------------------------------------------------- Die Torte

  /// Die drei Stockwerke: halbe Breite, Höhe, sichtbare Zinnen. Fuß jeweils bei null.
  static const stockwerke = [(13.0, 10.5, 5), (9.6, 9.0, 4), (6.4, 7.6, 3)];

  static Rect stockblatt(int i) => Rect.fromLTRB(-stockwerke[i].$1 - 3, -stockwerke[i].$2 - 7, stockwerke[i].$1 + 3, stockwerke[i].$1 * 0.3 + 3);

  static void stockwerk(Canvas c, int i) {
    final (b, h, _) = stockwerke[i];
    final s = Stift(c, 51 + i), z = MaterialZufall(51 + i), k = b * 0.24;
    Rect ring(double y) => Rect.fromCenter(center: Offset(0, y), width: b * 2, height: k * 2);
    final mantel = Path()..moveTo(-b, -h)..lineTo(-b, 0)..arcTo(ring(0), math.pi, -math.pi, false)..lineTo(b, -h)..arcTo(ring(-h), 0, math.pi, false)..close();
    s.schatten(mantel, h: 0.8, staerke: 0.35);
    c.drawPath(mantel, Paint()..shader = LinearGradient(colors: [ton(_marzipan, -0.12), ton(_marzipan, 0.35), _marzipan, ton(_marzipan, -0.34)], stops: const [0, 0.28, 0.6, 1]).createShader(Rect.fromLTRB(-b, -h, b, k)));
    // Fugen, mit dem Messerrücken gezogen.
    c
      ..save()
      ..clipPath(mantel);
    for (var r = 0; r * 2.4 < h + k; r++) {
      final y = -h + k + r * 2.4;
      s.linie(Path()..addArc(ring(y - k), 0, math.pi), const Color(0x40886A3C), 0.18);
      for (var j = -5; j <= 5; j++) {
        final a = (j + (r.isEven ? 0 : 0.5)) * 0.32, x = b * math.sin(a), yy = y - k + k * math.cos(a);
        s.strich(Offset(x, yy), Offset(x, yy + 2.4), const Color(0x33886A3C), 0.18);
      }
    }
    c.restore();
    // Fenster, unten ein Tor.
    for (final a in i == 0 ? const [-0.85, 0.85] : const [-0.45, 0.45]) {
      final o = Offset(b * math.sin(a), k * math.cos(a) - h * 0.42);
      s.koerper(Path()..moveTo(o.dx - 1, o.dy + 1.6)..lineTo(o.dx - 1, o.dy - 0.6)..quadraticBezierTo(o.dx, o.dy - 2.4, o.dx + 1, o.dy - 0.6)..lineTo(o.dx + 1, o.dy + 1.6)..close(), const Color(0xFF8A5B35), h: 0, tief: 0.1, kante: 0.16);
    }
    if (i == 0) {
      s
        ..koerper(Path()..moveTo(-3, k)..lineTo(-3, k - 4.4)..cubicTo(-3, k - 7.4, 3, k - 7.4, 3, k - 4.4)..lineTo(3, k)..close(), const Color(0xFF7A4A28), h: 0, tief: 0.16, kante: 0.3)
        ..strich(Offset(0, k - 6), Offset(0, k - 0.1), const Color(0x88402410), 0.24)
        ..kreis(Offset(0.8, k - 2.8), 0.34, const Color(0xFFE6C160));
    }
    // Eine Ranke aus grünem Zucker.
    final ranke = Path()..moveTo(-b * 0.96, 0)..cubicTo(-b * 0.7, -h * 0.4, -b * 0.95, -h * 0.6, -b * 0.6, -h * 0.72);
    s.linie(ranke, ton(_ranke, -0.2), 0.36);
    final rm = ranke.computeMetrics().first;
    for (var j = 0; j < 7; j++) {
      final t = rm.getTangentForOffset(rm.length * (j + 0.5) / 7)!;
      s.koerper(gedreht(ovalPfad(const Offset(0.8, 0), 1.5, 0.9), t.angle * -1 + (j.isEven ? 1 : -1), t.position), _ranke, h: 0.1, kante: 0.05);
    }
    // Perlen am Fuß.
    for (var j = 0; j <= 16; j++) {
      final a = -math.pi / 2 + math.pi * j / 16;
      s.koerper(kreisPfad(Offset(b * 1.01 * math.sin(a), k * 1.02 * math.cos(a)), 0.72), _guss, h: 0.1, kante: 0.05, glanz: 0.4);
    }
    // Oben der Guss und die Zinnen.
    s.koerper(Path()..addOval(ring(-h)), _guss, h: 0, glanz: 0.1, tief: 0.08, kante: 0.1);
    final tropf = Path()..moveTo(-b, -h);
    for (var j = 0; j < 9; j++) {
      final a0 = -math.pi / 2 + math.pi * j / 9, a1 = a0 + math.pi / 9, mi = (a0 + a1) / 2, tief = z.zwischen(1.2, 2.6);
      tropf.cubicTo(b * math.sin(a0 + 0.05), -h + k * math.cos(a0) + tief, b * math.sin(mi + 0.12), -h + k * math.cos(mi) + tief * 1.2, b * math.sin(a1), -h + k * math.cos(a1) + 0.3);
    }
    tropf
      ..arcTo(ring(-h), 0, math.pi, false)
      ..close();
    s.koerper(tropf, _guss, h: 0.2, glanz: 0.2, tief: 0.1, kante: 0.1);
  }

  /// Die Zinnen am vorderen Rand. Sie stehen vor dem nächsten Stockwerk, darum auf einem eigenen Blatt.
  static void zinnen(Canvas c, int i) {
    final (b, h, zinnen) = stockwerke[i];
    final s = Stift(c, 71 + i), k = b * 0.24;
    for (var j = 0; j < zinnen; j++) {
      final a = (j - (zinnen - 1) / 2) * (2.3 / (zinnen - 1)), x = b * 0.97 * math.sin(a), y = -h + k * math.cos(a), w = b * 0.27 * math.max(0.6, math.cos(a));
      s
        ..koerper(eckPfad(Offset(x, y - 1.7), w, 3.6, 0.3), ton(_marzipan, -0.03 + 0.06 * math.cos(a)), h: 0.3, glanz: 0.2, kante: 0.16)
        ..koerper(eckPfad(Offset(x, y - 3.6), w * 1.12, 0.8, 0.3), _guss, h: 0.1, kante: 0.08);
    }
  }

  // ---------------------------------------------------------------- Ein Block Eis

  /// Was statt der Torte auf dem Brett steht. Sein Fuß liegt bei null.
  static const eisblatt = Rect.fromLTRB(-20, -27, 20, 8);

  static void eisblock(Canvas c) {
    final s = Stift(c, 111), z = MaterialZufall(111);
    // Stroh, damit er nicht anfriert.
    for (var i = 0; i < 70; i++) {
      final o = Offset(z.zwischen(-15, 15), z.zwischen(-0.5, 5.6)), w = z.zwischen(-0.5, 0.5), l = z.zwischen(2, 5);
      s.strich(o - Offset(math.cos(w), math.sin(w)) * l / 2, o + Offset(math.cos(w), math.sin(w)) * l / 2, misch(const Color(0xFFE2C069), const Color(0xFFA9853A), z.naechste()), 0.36);
    }
    const lu = Offset(-13, 2), ru = Offset(9, 4), hu = Offset(14.5, -1), h = Offset(0, -21);
    final vorn = vieleck([lu, ru, ru + h, lu + h]), seite = vieleck([ru, hu, hu + h, ru + h]), oben = vieleck([lu + h, ru + h, hu + h, const Offset(-7.5, -3) + h]);
    void flaeche(Path p, List<Color> f) {
      final r = p.getBounds();
      c.drawPath(p, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: f).createShader(r));
    }

    s.schatten(vorn, h: 1, staerke: 0.3);
    flaeche(seite, const [Color(0xF0A9CFE2), Color(0xF06FA3C4)]);
    flaeche(vorn, const [Color(0xF0E6F6FC), Color(0xF0B4DAEA), Color(0xF08FC0D8)]);
    flaeche(oben, const [Color(0xF8FFFFFF), Color(0xF8D6EEF8)]);
    c
      ..save()
      ..clipPath(vorn);
    // Innen: weiße Adern, Blasen, und ein Blatt vom letzten Herbst.
    for (var i = 0; i < 9; i++) {
      final x = z.zwischen(-10, 7);
      s.linie(Path()..moveTo(x, 4)..quadraticBezierTo(x + z.zwischen(-4, 4), -9, x + z.zwischen(-3, 3), -20), Color.fromRGBO(255, 255, 255, z.zwischen(0.2, 0.55)), z.zwischen(0.2, 0.7));
    }
    for (var i = 0; i < 40; i++) {
      s.kreis(Offset(z.zwischen(-12, 8), z.zwischen(-18, 2)), z.zwischen(0.14, 0.5), const Color(0x99FFFFFF));
    }
    s.koerper(gedreht(Path()..moveTo(0, -2.4)..quadraticBezierTo(2.2, 0, 0, 2.8)..quadraticBezierTo(-2.2, 0, 0, -2.4)..close(), 0.7, const Offset(-4, -7)), const Color(0x99B0703A), h: 0, kante: 0);
    c.restore();
    s
      ..linie(vorn, const Color(0xCCFFFFFF), 0.4)
      ..linie(seite, const Color(0x99FFFFFF), 0.3)
      ..linie(oben, const Color(0xEEFFFFFF), 0.4)
      ..strich(lu + h + const Offset(2, 3), lu + h + const Offset(2, 12), const Color(0xCCFFFFFF), 0.9);
    // Er taut schon ein wenig.
    for (final (x, y) in const [(-10.0, 3.2), (-3.0, 4.0), (5.0, 4.8), (11.6, 2.4)]) {
      s.koerper(ovalPfad(Offset(x, y), 1.8, 0.8), const Color(0xAAD6EEF8), h: 0.1, glanz: 0.5, kante: 0);
    }
  }

  /// Ganz oben: ein Ritter aus Zucker, der immer noch erschrocken aussieht, und das Fähnchen.
  static void spitze(Canvas c, double t, double lehnt) {
    final s = Stift(c, 61);
    s.strich(const Offset(1.9, 0.6), const Offset(1.9, -8), const Color(0xFFB07A3C), 0.34);
    final w = math.sin(t * 5) * 0.5 - lehnt * 2;
    s
      ..koerper(Path()..moveTo(1.9, -8)..quadraticBezierTo(4, -8.6 + w, 7, -7 + w)..lineTo(5.6, -5.9 + w)..lineTo(6.8, -4.8 + w)..quadraticBezierTo(4, -5 + w * 0.6, 1.9, -4.6)..close(), const Color(0xFFD9763A), h: 0.2, kante: 0.08)
      ..koerper(eckPfad(const Offset(-0.9, -1), 2.2, 3, 0.7), const Color(0xFFD6DCE2), h: 0.2, glanz: 0.4, kante: 0.08)
      ..koerper(eckPfad(const Offset(-0.9, -3.4), 2.3, 2.3, 1), const Color(0xFFE3E8EC), h: 0.2, glanz: 0.4, kante: 0.08)
      ..koerper(eckPfad(const Offset(-0.9, -3.4), 1.7, 0.9, 0.3), const Color(0xFF3A3F48), h: 0, kante: 0)
      ..kreis(const Offset(-1.3, -3.4), 0.26, const Color(0xFFFFFFFF))
      ..kreis(const Offset(-0.5, -3.4), 0.26, const Color(0xFFFFFFFF));
  }

  /// Der Boden und das Licht am Ende des Gangs. [voran] eins heißt: Man ist gleich da.
  static void ferne(Canvas c, Size g, Tragplan p, double voran, double biegung) {
    final f = p.flucht + Offset(biegung, 0), alles = Offset.zero & g, m = p.m;
    c
      ..drawRect(alles, Paint()..color = const Color(0xFF2C241C))
      ..drawRect(Rect.fromLTRB(0, f.dy, g.width, g.height), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6B5A46), Color(0xFF8C775C), Color(0xFF5A4B39)]).createShader(Rect.fromLTRB(0, f.dy, g.width, g.height)))
      ..drawCircle(f + Offset(0, -2 * m), 26 * m, Paint()..shader = RadialGradient(colors: [Color.fromRGBO(255, 233, 178, 0.55 + 0.45 * voran), const Color(0x00FFD890)]).createShader(Rect.fromCircle(center: f + Offset(0, -2 * m), radius: 26 * m)));
  }
}
