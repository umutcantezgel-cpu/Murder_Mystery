import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../scherenmotive.dart';
import 'geraet.dart';
import 'stift.dart';

/// Ein Leuchttisch mit einer Zeile je Satz, daneben oder darunter Platz für die losen Hälften, und eine Kette fürs Licht.
class Haelftenplan {
  Haelftenplan(Rect frei, this.g, this.n) {
    hoch = frei.height > frei.width * 0.9;
    final b = g.width, h = g.height;
    if (hoch) {
      k = math.min(b / 57, h / 123.5);
      // So hoch, dass auch die losen Hälften noch gut zu lesen sind.
      zeile = math.min(9.8 * k, (h * 0.765 - frei.top - 8.4 * k) / (n + 0.88 * (n / 2).ceil()));
      kasten = Rect.fromLTWH(b / 2 - 27.6 * k, frei.top + 1.4 * k, 55.2 * k, zeile * n + 4.4 * k);
      ablage = Rect.fromLTRB(b / 2 - 27 * k, kasten.bottom + 2.6 * k, b / 2 + 27 * k, h * 0.765);
    } else {
      k = math.min(b / 123.5, h / 57);
      zeile = math.min(9 * k, 44 * k / n);
      kasten = Rect.fromCenter(center: Offset(b / 2 + 24.5 * k, h / 2 + 0.2 * k), width: 54.6 * k, height: zeile * n + 4.4 * k);
      ablage = Rect.fromLTRB(b / 2 - 59.5 * k, h / 2 - 17 * k, kasten.left - 1.6 * k, h / 2 + 10.5 * k);
    }
    breit = (kasten.width - 4.6 * k) / 2;
    hoehe = zeile - 0.7 * k;
    final reihen = (n / 2).ceil();
    klein = math.min(1.0, math.min((ablage.width / 2 - 0.8 * k) / breit, ablage.height / reihen / (hoehe + 0.7 * k)));
    lose = [
      for (var i = 0; i < n; i++)
        Offset(ablage.center.dx + (i == n - 1 && n.isOdd ? 0 : (i.isEven ? -0.5 : 0.5)) * (breit * klein + 1.2 * k), ablage.top + ablage.height * (i ~/ 2 + 0.5) / reihen),
    ];
    kette = Offset(hoch ? b / 2 : ablage.center.dx, ablage.top + (hoch ? 1 : 3) * k);
  }

  final Size g;
  final int n;
  late final bool hoch;

  /// Einheiten der Szene je gezeichneter Einheit, dann die Höhe einer Zeile und Breite und Höhe einer Hälfte.
  late final double k, zeile, breit, hoehe;

  /// So viel kleiner liegt da, was noch lose ist.
  late final double klein;
  late final Rect kasten, ablage;

  /// Die Plätze der losen Hälften, und woran man für das Licht zieht.
  late final List<Offset> lose;
  late final Offset kette;
  double get kettenlaenge => 9 * k;

  double get _mitte => kasten.center.dx;
  double y(int zeile_) => kasten.top + 2.2 * k + zeile * (zeile_ + 0.5);

  /// Die Mitte der linken Hälfte, und wo die rechte liegt. Passen die Schnitte nicht, bleibt dazwischen ein Keil offen.
  Offset links(int z) => Offset(_mitte - breit / 2, y(z));
  Offset rechts(int z, int r) => Offset(_mitte + breit / 2 + keil(z, r), y(z));
  double keil(int z, int r) => (schraeg(z) - schraeg(r)).abs() * hoehe * 0.5;

  Rect feld(int z) => Rect.fromCenter(center: Offset(_mitte, y(z)), width: kasten.width - 2 * k, height: zeile);

  /// Wie schräg geschnitten wurde: jedes Mal ein bisschen anders.
  double schraeg(int paar) => const [0.10, -0.16, 0.22, -0.05, -0.24, 0.16, -0.11, 0.05][paar % 8];

  static double teil(Size g) => 0.42;

  /// Eine Hälfte, die Mitte ist der Ursprung. Der Schnitt ist gerade, bis auf den einen winzigen Zacken, den diese Schere immer macht.
  Path haelfte(int paar, {required bool links}) {
    final x = breit / 2, y = hoehe / 2, m = schraeg(paar), innen = links ? x : -x, aussen = -innen;
    double kante(double yy) => innen - m * yy;
    final zy = y * 0.42, zahn = 0.45 * k;
    return Path()
      ..moveTo(aussen, -y)
      ..lineTo(kante(-y), -y)
      ..lineTo(kante(zy - zahn), zy - zahn)
      ..lineTo(kante(zy) + zahn * 0.9, zy)
      ..lineTo(kante(zy + zahn * 0.4), zy + zahn * 0.4)
      ..lineTo(kante(y), y)
      ..lineTo(aussen, y)
      ..close();
  }
}

abstract final class Haelftenmaler {
  static const golden = Color(0xFFFFD98A), _tinte = Color(0xFF2B2A3A);
  static const _zeichen = ['ente', 'glocke', 'katze', 'teekanne', 'fisch', 'schluessel', 'tanne', 'hedda'];

  static void tisch(Canvas c, Haelftenplan p) {
    final s = Stift(c, 6101), k = p.k;
    maleHolz(s, Path()..addRect((Offset.zero & p.g).inflate(3)), const Color(0xFF5A3A26), h: 0);
    // Ein Filz, auf dem die losen Hälften liegen.
    final f = p.ablage.inflate(1.6 * k);
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(f, Radius.circular(1.6 * k))), const Color(0xFF2E4A40), h: 0.3 * k, glanz: 0.05, tief: 0.2)
      ..koernung(Path()..addRRect(RRect.fromRectAndRadius(f, Radius.circular(1.6 * k))), 900, const Color(0x14FFFFFF), const Color(0x24000000), r: 0.09 * k);
    // Der Leuchttisch: ein Rahmen aus dunklem Holz mit Ecken aus Messing.
    final r = p.kasten;
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.4 * k))), const Color(0xFF3A2418), h: 1.4 * k);
    for (final (x, y) in const [(0, 0), (1, 0), (0, 1), (1, 1)]) {
      final o = Offset(x == 0 ? r.left : r.right, y == 0 ? r.top : r.bottom), dx = x == 0 ? 1.0 : -1.0, dy = y == 0 ? 1.0 : -1.0;
      s.metall(vieleck([o + Offset(0.2 * dx, 0.2 * dy) * k, o + Offset(3.6 * dx, 0.2 * dy) * k, o + Offset(0.2 * dx, 3.6 * dy) * k]), const Color(0xFFC29A50), h: 0.3 * k);
    }
    c.drawRect(Offset.zero & p.g, Paint()..shader = ui.Gradient.radial(r.center, (p.hoch ? 92 : 96) * k, const [Color(0x22FFE9B8), Color(0x0AFFE2A8), Color(0x52101018), Color(0xA60A0A12)], const [0, 0.4, 0.7, 1]));
  }

  static Rect scheibe(Haelftenplan p) => p.kasten.deflate(1.3 * p.k);

  /// Die Scheibe. Ohne Licht ist sie milchig grau, mit Licht so hell, dass man durch das Papier sieht.
  static void glas(Canvas c, Haelftenplan p, double licht) {
    final r = scheibe(p), k = p.k, rr = RRect.fromRectAndRadius(r, Radius.circular(0.7 * k));
    if (licht > 0) {
      c.drawRRect(
        rr.inflate(1.5 * k),
        Paint()
          ..color = Color.fromRGBO(255, 236, 190, 0.55 * licht)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3.4 * k),
      );
    }
    c
      ..drawRRect(rr, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [Color.lerp(const Color(0xFF8E979C), const Color(0xFFFFFDF2), licht)!, Color.lerp(const Color(0xFF6C767C), const Color(0xFFFFF3CF), licht)!]))
      ..save()
      ..clipRRect(rr);
    // Eine Spiegelung vom Fenster.
    final hell = Paint()..color = Color.fromRGBO(255, 255, 255, 0.10 * (1 - licht));
    for (final (x, w) in const [(0.12, 0.10), (0.26, 0.03)]) {
      c.drawPath(vieleck([Offset(r.left + r.width * (x + 0.18), r.top), Offset(r.left + r.width * (x + w + 0.18), r.top), Offset(r.left + r.width * (x + w), r.bottom), Offset(r.left + r.width * x, r.bottom)]), hell);
    }
    for (var i = 1; i < p.n; i++) {
      final y = p.kasten.top + 2.2 * k + p.zeile * i;
      c.drawLine(Offset(r.left, y), Offset(r.right, y), Paint()..strokeWidth = 0.1 * k..color = Color.fromRGBO(30, 40, 46, 0.22 * (1 - licht)));
    }
    c.restore();
  }

  /// Eine Hälfte ohne Licht. Der Ursprung ist ihre Mitte.
  static void papier(Canvas c, Haelftenplan p, int paar, String text, {required bool links, required String schrift}) {
    final s = Stift(c, 6200 + paar * 2 + (links ? 0 : 1)), k = p.k, pfad = p.haelfte(paar, links: links), b = pfad.getBounds();
    c.drawPath(pfad, Paint()..color = const Color(0xFFF2E8D2));
    c
      ..save()
      ..clipPath(pfad);
    final fein = Paint()..strokeWidth = 0.05 * k;
    for (var j = 0; j < 46; j++) {
      final o = Offset(s.z.zwischen(b.left, b.right), s.z.zwischen(b.top, b.bottom)), w = s.z.zwischen(0, math.pi);
      c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * s.z.zwischen(0.3, 1) * k, fein..color = j.isEven ? const Color(0x18503A20) : const Color(0x2EFFFFFF));
    }
    s.hauch(Offset(links ? b.left : b.right, b.bottom), 3.4 * k, const Color(0x1F8A5A20));
    final r = Rect.fromLTRB(-p.breit / 2 + (links ? 1.1 : 1.7) * k, -p.hoehe / 2 + 0.4 * k, p.breit / 2 - (links ? 1.6 : 0.9) * k, p.hoehe / 2 - 0.4 * k);
    TextPainter satz(double grad) => TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: schrift, fontSize: grad, height: schrift == MSchriftFamilie.papierHand ? 0.98 : 1.14, fontWeight: schrift == MSchriftFamilie.papierHand ? FontWeight.w700 : FontWeight.w400, color: _tinte)),
      textAlign: links ? TextAlign.right : TextAlign.left,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width);
    var grad = (schrift == MSchriftFamilie.papierHand ? 3.5 : 2.5) * k, t = satz(grad);
    while (grad > 1.4 * k && t.height > r.height) {
      t.dispose();
      t = satz(grad *= 0.95);
    }
    t
      ..paint(c, Offset(links ? r.right - t.width : r.left, r.top + (r.height - t.height) / 2))
      ..dispose();
    c.restore();
    c.drawPath(
      pfad,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.12 * k
        ..color = const Color(0x8C6E5636),
    );
  }

  /// Was man nur gegen das Licht sieht: warmes Papier und darin die Hälfte eines Wasserzeichens.
  static void durchlicht(Canvas c, Haelftenplan p, int paar, double licht, {required bool links}) {
    if (licht <= 0) return;
    final k = p.k, pfad = p.haelfte(paar, links: links), m = p.hoehe * 0.74 / 125, motiv = Scherenmotiv.alle[_zeichen[paar % _zeichen.length]]!;
    c
      ..drawPath(
        pfad,
        Paint()
          ..blendMode = BlendMode.multiply
          ..color = Color.lerp(const Color(0xFFFFFFFF), const Color(0xFFFFE8BA), licht)!,
      )
      ..save()
      ..clipPath(pfad)
      ..translate((links ? 1 : -1) * p.breit / 2 - 50 * m, -62.5 * m)
      ..scale(m);
    c
      ..drawPath(motiv.pfad, Paint()..color = Color.fromRGBO(255, 252, 232, 0.62 * licht))
      ..drawPath(
        motiv.pfad,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.16 * k / m
          ..color = Color.fromRGBO(176, 118, 44, 0.6 * licht),
      )
      ..restore();
  }

  /// Eine Kette mit einem Griff aus Porzellan. [zug] geht von 0 bis 1.
  static void kette(Canvas c, Haelftenplan p, double zug, double da, double t) {
    if (da <= 0) return;
    final s = Stift(c, 6401), k = p.k, o = p.kette - Offset(0, (1 - da) * 18 * k), l = p.kettenlaenge + 4 * k * zug, w = math.sin(t * 1.7) * 0.5 * k * (1 - zug);
    c.saveLayer(Rect.fromCenter(center: o + Offset(0, l / 2), width: 30 * k, height: 60 * k), Paint()..color = Color.fromRGBO(255, 255, 255, da));
    s.metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 6 * k, height: 2 * k), Radius.circular(0.8 * k))), const Color(0xFFC29A50), h: 0.5 * k);
    for (var y = 1.4 * k; y < l; y += 0.95 * k) {
      final q = o + Offset(w * y / l, y);
      s
        ..kreis(q + Offset(0.12, 0.16) * k, 0.4 * k, const Color(0x55100C08))
        ..kreis(q, 0.4 * k, const Color(0xFFD3AE62))
        ..kreis(q - Offset(0.12, 0.13) * k, 0.14 * k, const Color(0xFFFFF0C4));
    }
    final e = o + Offset(w, l + 2.4 * k), griff = Path()
      ..moveTo(e.dx - 0.8 * k, e.dy - 2.6 * k)
      ..quadraticBezierTo(e.dx - 2.6 * k, e.dy - 0.6 * k, e.dx - 1.9 * k, e.dy + 1.6 * k)
      ..quadraticBezierTo(e.dx, e.dy + 3.4 * k, e.dx + 1.9 * k, e.dy + 1.6 * k)
      ..quadraticBezierTo(e.dx + 2.6 * k, e.dy - 0.6 * k, e.dx + 0.8 * k, e.dy - 2.6 * k)
      ..close();
    s.koerper(griff, const Color(0xFFF4F0E6), h: 0.8 * k, glanz: 0.4);
    c.restore();
  }
}
