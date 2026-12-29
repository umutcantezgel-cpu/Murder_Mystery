import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Der dunkle Flur mit der Haustür: die Scheibe, davor jemand im Sessel, daneben eine Uhr und Platz für die Zettel.
class Glasplan {
  Glasplan(Rect frei, this.g) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final schmal = g.height > g.width * 1.6, b = math.min(g.width * 0.76, frei.height * 0.62);
      scheibe = Rect.fromLTRB(g.width / 2 - b / 2, frei.top + 2.4, g.width / 2 + b / 2, g.height * (schmal ? 0.585 : 0.6));
      tuer = Rect.fromLTRB(scheibe.left - 5, scheibe.top - 5.5, scheibe.right + 5, g.height * 0.8);
      kopf = Offset(g.width * 0.21, g.height * (schmal ? 0.752 : 0.75));
      uhr = Offset(g.width * 0.75, scheibe.bottom + 11.5);
      final h = math.min(7.0, (g.height * 0.8 - scheibe.bottom - 2) / 3);
      _zettel = Rect.fromLTWH(g.width * 0.36, scheibe.bottom + 2, g.width * 0.61, h);
    } else {
      final b = math.min(g.width * 0.34, g.height * 0.8);
      scheibe = Rect.fromLTRB(g.width * 0.555 - b / 2, 7.4, g.width * 0.555 + b / 2, g.height * 0.82);
      tuer = Rect.fromLTRB(scheibe.left - 4.6, -2, scheibe.right + 4.6, g.height * 0.985);
      kopf = Offset(g.width * 0.155, g.height * 0.56);
      uhr = Offset(g.width * 0.3, g.height * 0.41);
      _zettel = Rect.fromLTRB(tuer.right + 1.6, g.height * 0.27, g.width - 1.6, g.height * 0.27 + 7.4);
    }
  }

  /// Quer dürfen Meldungen so breit sein, dann stehen sie neben der Tür.
  static double teil(Size g) => 0.345;

  final Size g;
  late final bool hoch;
  late final Rect scheibe, tuer, _zettel;
  late final Offset kopf, uhr;
  static const uhrGross = 6.6;

  /// Wo der Zettel [i] hängt.
  Rect zettel(int i) => _zettel.translate(0, i * (_zettel.height + (hoch ? 0.7 : 2.2)));

  /// Wo jemand in der Scheibe steht, der bei [x] steht, und wie groß man ihn sieht.
  Offset fuss(double x) => Offset(scheibe.left + scheibe.width * x, scheibe.bottom);

  /// Hierhin flüstert man: neben den Kopf dessen, der stehen bleibt.
  Offset get ohr => Offset(scheibe.center.dx + scheibe.width * 0.1, scheibe.bottom - scheibe.height * 0.66);
}

/// Wie jemand hinter der Scheibe aussieht: einmal nah und einmal weiter weg, dazu, wo das Bild hingehört.
class Schattenbild {
  Schattenbild(Mime m, Haltung h, {required double breite, required double hoehe, required double dichte, required double weich, double dunkel = 0.8, Color leib = const Color(0xFF3A3F48), void Function(Canvas c)? davor}) {
    // Der Kopf reicht bis zur Höhe, unten geht der Mantel weiter, so weit man sieht.
    final b = breite, o = Offset(-b / 2, -hoehe - m.imBild(Offset(50, m.masse.oben), Offset.zero, b).dy);
    rand = Rect.fromLTRB(-b * 0.62, -hoehe - b * 0.24, b * 0.62, 2).inflate(weich * 2.4);
    bild = rastere(rand.size * dichte, (c) {
      final schatten = ColorFilter.mode(const Color(0xFF1B2230).withValues(alpha: dunkel), BlendMode.srcATop);
      c
        ..scale(dichte)
        ..translate(-rand.left, -rand.top)
        ..saveLayer(rand, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: weich, sigmaY: weich))
        ..saveLayer(rand, Paint()..colorFilter = schatten);
      Offset wo(Offset p) => m.imBild(p, o, b);
      final y = m.masse.schulterY, k = b / 100 * m.masse.mass, l = wo(Offset(50 - m.masse.schulter * 0.86, y + 20)), r = wo(Offset(50 + m.masse.schulter * 0.86, y + 20));
      c.drawPath(
        Path()
          ..moveTo(l.dx, l.dy)
          ..lineTo(r.dx, r.dy)
          ..lineTo(r.dx + 5 * k, 6)
          ..lineTo(l.dx - 5 * k, 6)
          ..close(),
        Paint()..color = leib,
      );
      m.male(c, o, b, h, davor: () => davor?.call(c));
      c
        ..restore()
        ..restore();
    });
  }

  late final Rect rand;
  late final ui.Image bild;

  void male(Canvas c, Offset fuss, {double deckt = 1, double gross = 1}) {
    if (deckt <= 0.01) return;
    final r = Rect.fromLTRB(fuss.dx + rand.left * gross, fuss.dy + rand.top * gross, fuss.dx + rand.right * gross, fuss.dy + rand.bottom);
    c.drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), r, Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, deckt.clamp(0, 1)));
  }

  void dispose() => bild.dispose();
}

abstract final class Glasmaler {
  /// Wie jemand vor der Tür steht, der gehört werden will. Jeder macht es anders.
  static Haltung draussen(Mime m, int i) {
    final y = m.masse.schulterY, k = m.masse, h = ruhe(m, 0);
    switch (i % 6) {
      case 0: // Beide Hände um den Mund.
        return h
          ..a = Offset(50 - k.kopf * 0.8, k.mund + 3)
          ..b = Offset(50 + k.kopf * 0.8, k.mund + 3)
          ..ha = Hand.flach.mit(w: 0.35)
          ..hb = Hand.flach.mit(w: -0.35, d: -1);
      case 1: // Klopft.
        return h
          ..b = Offset(50 + k.schulter + 4, k.auge)
          ..hb = Hand.faust.mit(w: 0, d: -1)
          ..eb = const Offset(1, 0.6);
      case 2: // Zeigt mit zwei Fingern, wie wenig.
        return h
          ..a = Offset(50 - k.schulter - 3, y - 6)
          ..ha = Hand.spitz.mit(w: 0)
          ..ea = const Offset(1, 0.7);
      case 3: // Hebt den Zeigefinger, vierzig Jahre Übung.
        return h
          ..b = Offset(50 + k.schulter + 2, k.auge - 8)
          ..hb = Hand.zeigt.mit(w: 0.1, d: -1)
          ..eb = const Offset(1, 0.7);
      case 4: // Beide Hände flach auf der Scheibe.
        return h
          ..a = Offset(50 - k.schulter - 5, k.kinn)
          ..b = Offset(50 + k.schulter + 5, k.kinn)
          ..ha = Hand.offen.mit(w: -0.1)
          ..hb = Hand.offen.mit(w: 0.1, d: -1);
      default: // Winkt.
        return h
          ..a = Offset(50 - k.schulter - 6, k.auge - 4)
          ..ha = Hand.offen.mit(w: -0.3)
          ..ea = const Offset(1, 0.5);
    }
  }

  /// Das Kind von damals winkt und sagt jeden Morgen denselben Satz. [u] läuft von null bis eins und fängt dann von vorn an.
  static Haltung damals(Mime m, double u) => ruhe(m, 0)
    ..b = Offset(50 + m.masse.schulter + 6 + 1.6 * _s(u, 2), m.masse.auge + 2)
    ..hb = Hand.offen.mit(w: 0.34 * _s(u, 2), d: -1)
    ..eb = const Offset(1, 0.5)
    ..mund = 0.4 + 0.4 * _s(u, 3)
    ..kopf = 0.05 * _s(u, 1)
    ..miene = 'froh';

  /// Der Rock. Er beginnt unter der Taille und reicht bis unter den Rand der Scheibe.
  static void rock(Canvas c, Mime m) {
    final k = m.masse, y = 50 + (Mime.hoehe * 100 - k.hoch) / k.mass - 11, b = k.schulter - 6.5;
    final p = Path()
      ..moveTo(50 - b, y)
      ..quadraticBezierTo(50, y + 2.4, 50 + b, y)
      ..lineTo(50 + b + 9, y + 60)
      ..lineTo(50 - b - 9, y + 60)
      ..close();
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(50, y), Offset(50, y + 40), const [Color(0xFFB98A2E), Color(0xFFD9A53C)]));
    for (var i = -2; i <= 2; i++) {
      c.drawLine(Offset(50 + i * b * 0.36, y + 3), Offset(50 + i * (b + 9) * 0.42, y + 60), Paint()
        ..strokeWidth = 0.9
        ..color = const Color(0x44604010));
    }
    c.drawPath(
      Path()
        ..moveTo(50 - b, y)
        ..quadraticBezierTo(50, y + 2.4, 50 + b, y)
        ..lineTo(50 + b, y + 3)
        ..quadraticBezierTo(50, y + 5.4, 50 - b, y + 3)
        ..close(),
      Paint()..color = const Color(0xFF8A5A30),
    );
  }

  /// Zwei Zöpfe mit Schleifen und die Riemen der Schultasche.
  static void zoepfe(Canvas c, Mime m, Color haar) {
    final k = m.masse, s = Stift(c, 1204);
    for (final x in const [-1.0, 1.0]) {
      for (var i = 0; i < 5; i++) {
        s.koerper(ovalPfad(Offset(50 + x * (k.kopf * 0.98 + 0.5 * i), k.kinn - 4.0 + i * 4.3), 6.6 - i * 0.55, 5.4), haar, h: 0.2);
      }
      final o = Offset(50 + x * (k.kopf * 0.98 + 2.4), k.kinn + 17);
      for (final w in const [-1.0, 1.0]) {
        s.koerper(gedreht(ovalPfad(Offset.zero, 4.8, 3.4), w * 0.4, o + Offset(w * 2.6, 0)), const Color(0xFFE05A4A), h: 0.2);
      }
      s.koerper(kreisPfad(o, 1.3), const Color(0xFFB23C30), h: 0);
      // Der Riemen über der Schulter.
      final r = Path()
        ..moveTo(50 + x * k.schulter * 0.62, k.schulterY - 3)
        ..lineTo(50 + x * (k.schulter * 0.62 + 4), k.schulterY - 2)
        ..lineTo(50 + x * (k.schulter * 0.58 + 3), k.schulterY + 34)
        ..lineTo(50 + x * k.schulter * 0.55, k.schulterY + 34)
        ..close();
      s.koerper(r, const Color(0xFF8A5A30), h: 0.2);
    }
  }

  // ------------------------------------------------------------------- Draußen

  /// Was hinter der Scheibe liegt, ganz verschwommen: die Straße um zehn vor sechs, im März, mit einer Laterne. Oder ein früher Morgen.
  static void strasse(Canvas c, Rect r, {required bool frueher}) {
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, frueher ? const [Color(0xFFCFE3EC), Color(0xFFFBE6B4), Color(0xFFF3C98A)] : const [Color(0xFF7488AE), Color(0xFFA9ABBA), Color(0xFFCDB29C)], const [0, 0.62, 1]));
    c.saveLayer(r, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 2.1, sigmaY: 2.1));
    final w = r.width, h = r.height, haus = Paint()..color = frueher ? const Color(0xFFD9B48C) : const Color(0xFF6C7690), fenster = Paint()..color = frueher ? const Color(0xFFFFF6DA) : const Color(0xFFF2C877);
    for (final (x, y, b) in const [(-0.05, 0.3, 0.34), (0.3, 0.42, 0.26), (0.58, 0.26, 0.5)]) {
      c.drawRect(Rect.fromLTRB(r.left + w * x, r.top + h * y, r.left + w * (x + b), r.bottom), haus);
      for (var j = 0; j < 3; j++) {
        for (var i = 0; i < 2; i++) {
          if ((i + j * 2 + (x * 10).round()) % 3 == 0) continue;
          c.drawRect(Rect.fromLTWH(r.left + w * (x + b * (0.18 + 0.4 * i)), r.top + h * (y + 0.08 + 0.15 * j), w * b * 0.22, h * 0.07), fenster);
        }
      }
    }
    c.restore();
    final o = frueher ? Offset(r.left + w * 0.8, r.top + h * 0.34) : Offset(r.left + w * 0.2, r.top + h * 0.24);
    c.drawCircle(o, w * 0.62, Paint()..shader = ui.Gradient.radial(o, w * 0.62, frueher ? const [Color(0xFFFFFBEA), Color(0x99FFEBB0), Color(0x00FFE2A0)] : const [Color(0xFFFFF0C4), Color(0x77FFD78A), Color(0x00FFC870)], const [0, 0.22, 1]));
  }

  /// Das Glas selbst: feine Körnung und eine geätzte Ranke am Rand.
  static void glas(Canvas c, Rect r) {
    final z = MaterialZufall(1207), p = Paint();
    for (var i = 0; i < 900; i++) {
      final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom));
      c.drawCircle(o, z.zwischen(0.05, 0.2), p..color = i.isEven ? const Color(0x24FFFFFF) : const Color(0x18000000));
    }
    final rand = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.34
      ..color = const Color(0x66FFFFFF);
    c.drawRRect(RRect.fromRectAndRadius(r.deflate(2), const Radius.circular(2.4)), rand);
    for (final (o, x, y) in [(r.topLeft, 1.0, 1.0), (r.topRight, -1.0, 1.0), (r.bottomLeft, 1.0, -1.0), (r.bottomRight, -1.0, -1.0)]) {
      c
        ..save()
        ..translate(o.dx + 2 * x, o.dy + 2 * y)
        ..scale(x, y);
      final ranke = Path()
        ..moveTo(0.4, 9)
        ..quadraticBezierTo(1, 4.4, 4, 4)
        ..quadraticBezierTo(6, 4, 5.4, 2.4)
        ..moveTo(9, 0.4)
        ..quadraticBezierTo(4.4, 1, 4, 4);
      c.drawPath(ranke, rand);
      for (final (a, b, w) in const [(1.3, 6.4, 0.9), (2.6, 4.7, 0.5), (6.4, 1.3, 0.6), (4.7, 2.6, 1.0), (3, 3, 0.8)]) {
        c.drawPath(gedreht(ovalPfad(Offset.zero, 2, 0.9), w * 1.0, Offset(a * 1.0, b * 1.0)), Paint()..color = const Color(0x55FFFFFF));
      }
      c.restore();
    }
    c.drawPath(
      Path()
        ..moveTo(r.left + r.width * 0.1, r.top)
        ..lineTo(r.left + r.width * 0.3, r.top)
        ..lineTo(r.left, r.top + r.width * 0.62)
        ..lineTo(r.left, r.top + r.width * 0.2)
        ..close(),
      Paint()..color = const Color(0x14FFFFFF),
    );
  }

  // --------------------------------------------------------------------- Drinnen

  /// Der Flur mit der Tür, die Scheibe bleibt ausgespart.
  static void flur(Canvas c, Glasplan p) {
    final g = p.g, alles = Rect.fromLTRB(-1, -1, g.width + 1, g.height + 1), s = Stift(c, 1201), boden = p.hoch ? g.height * 0.86 : g.height * 0.94;
    c.saveLayer(alles, Paint());
    c.drawRect(alles, Paint()..color = const Color(0xFF35433F));
    // Tapete mit kleinen Zweigen.
    final streif = Paint()..color = const Color(0x16FFFFFF), zweig = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.2
      ..color = const Color(0x33D9C48A);
    for (var x = 0.0, i = 0; x < g.width; x += 5.2, i++) {
      if (i.isEven) c.drawRect(Rect.fromLTWH(x, 0, 2.6, boden), streif);
      for (var y = (i % 3) * 3.2; y < boden; y += 9.6) {
        c.drawPath(
          Path()
            ..moveTo(x + 1.3, y + 2.4)
            ..quadraticBezierTo(x + 1.9, y + 1.2, x + 1.2, y)
            ..moveTo(x + 1.5, y + 1.4)
            ..lineTo(x + 2.4, y + 0.8)
            ..moveTo(x + 1.5, y + 1)
            ..lineTo(x + 0.6, y + 0.5),
          zweig,
        );
      }
    }
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-1, boden, g.width + 1, g.height + 1)), const Color(0xFF4A3424), h: 0);
    if (!p.hoch) _garderobe(c, p);
    // Die Tür: Zarge, Blatt und unten ein Feld mit dem Briefschlitz.
    final t = p.tuer, r = p.scheibe;
    maleHolz(s, Path()..addRect(t.inflate(1.7)), const Color(0xFF3B281B), h: 0.8);
    maleHolz(s, Path()..addRect(t), const Color(0xFF6A4529), h: 0.4);
    final feld = Rect.fromLTRB(r.left, r.bottom + 2.6, r.right, t.bottom - 2.4);
    if (feld.height > 5) {
      maleHolz(s, Path()..addRect(feld), const Color(0xFF5C3A22), h: -0.5);
      final schlitz = Rect.fromCenter(center: Offset(r.left + r.width * (p.hoch ? 0.42 : 0.5), math.min(feld.top + 4.4, feld.center.dy)), width: 13, height: 3);
      maleBlech(s, _eck(schlitz, 0.7), const Color(0xFFB08A3E), h: 0.5);
      c.drawRect(Rect.fromCenter(center: schlitz.center, width: 9.6, height: 0.7), Paint()..color = const Color(0xFF241810));
    }
    // Die Leiste um die Scheibe.
    final leiste = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(r.inflate(1.5))
      ..addRect(r.inflate(0.1));
    maleHolz(s, leiste, const Color(0xFF7A5232), h: 0.6);
    // Klinke und Kette. Die Kette ist vorgelegt.
    final k = Offset(r.right + (t.right - r.right) * 0.55, r.bottom - (p.hoch ? 2 : 6));
    maleBlech(s, _eck(Rect.fromCenter(center: k, width: 2, height: 6.4), 0.8), const Color(0xFFB08A3E), h: 0.5);
    maleBlech(s, _eck(Rect.fromLTRB(k.dx - 5.4, k.dy - 1.9, k.dx + 0.7, k.dy - 0.7), 0.6), const Color(0xFFD0A850), h: 0.7);
    final von = Offset(t.right + 1.2, k.dy - 12), bis = Offset(r.right + 1.8, k.dy - 11.4);
    for (var i = 0; i <= 8; i++) {
      final u = i / 8, o = Offset.lerp(von, bis, u)! + Offset(0, 3.4 * math.sin(u * math.pi));
      c.drawOval(Rect.fromCenter(center: o, width: i.isEven ? 1.2 : 0.7, height: 0.9), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.32
        ..color = const Color(0xFFC9A24E));
    }
    // Licht fällt nur durch die Scheibe.
    c
      ..drawRect(alles, Paint()..shader = ui.Gradient.radial(r.center, math.max(g.width, g.height) * 0.72, const [Color(0x18080C14), Color(0x8A080C14), Color(0xE0060910)], const [0, 0.5, 1]))
      ..drawRect(r, Paint()..blendMode = BlendMode.clear)
      ..restore();
  }

  static void _garderobe(Canvas c, Glasplan p) {
    final g = p.g, s = Stift(c, 1203), y = g.height * 0.24, x = g.width * 0.035;
    maleHolz(s, Path()..addRect(Rect.fromLTRB(x, y, g.width * 0.235, y + 2.6)), const Color(0xFF5E3E26), h: 0.6);
    for (var i = 0; i < 4; i++) {
      s.koerper(kreisPfad(Offset(x + 3 + i * 6.6, y + 1.5), 0.9), const Color(0xFFB08A3E), h: 0.5);
    }
    // Ein Mantel, der den ganzen Winter dort hing.
    final o = Offset(x + 9.6, y + 1.8);
    s.koerper(
      Path()
        ..moveTo(o.dx - 1, o.dy)
        ..quadraticBezierTo(o.dx - 5, o.dy + 1.4, o.dx - 5.6, o.dy + 6)
        ..lineTo(o.dx - 6.6, o.dy + 27)
        ..lineTo(o.dx + 6.4, o.dy + 27)
        ..lineTo(o.dx + 5.4, o.dy + 6)
        ..quadraticBezierTo(o.dx + 5, o.dy + 1.4, o.dx + 1, o.dy)
        ..close(),
      const Color(0xFF6D7F5A),
      h: 0.8,
    );
    for (var i = 0; i < 4; i++) {
      s.koerper(kreisPfad(Offset(o.dx + 0.4, o.dy + 7 + i * 5), 0.6), const Color(0xFFD9C48A), h: 0.2);
    }
  }

  /// Wer drinnen sitzt, von hinten: eine Lehne, ein Dutt, zwei Schultern. [duckt]: null bis eins, [hebt]: null bis eins.
  static void sessel(Canvas c, Glasplan p, double t, {required double duckt, required double hebt}) {
    final s = Stift(c, 1205), o = p.kopf, y = duckt * 3.4 - hebt * 2.6 + 0.14 * _s(t, 0.24);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(p.hoch ? 1.02 : 1.2);
    c
      ..save()
      ..translate(0, y)
      ..rotate(0.03 * _s(t, 0.17) + 0.05 * hebt);
    s
      ..koerper(_eck(Rect.fromLTRB(-7.2, 4.2, 7.2, 20), 5), const Color(0xFF7E9068), h: 0.6)
      ..koerper(_eck(const Rect.fromLTRB(-1.7, 1.6, 1.7, 6), 1), const Color(0xFFD9BBA4), h: 0.2)
      ..koerper(ovalPfad(const Offset(0, -0.8), 9, 9.8), const Color(0xFFDAD8D0), h: 0.7);
    final haar = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.22
      ..color = const Color(0x55706C64);
    for (var i = -3; i <= 3; i++) {
      c.drawPath(
        Path()
          ..moveTo(i * 1.2, 3.4 - i.abs() * 0.5)
          ..quadraticBezierTo(i * 1.5, -1.6, i * 0.3, -4.4),
        haar,
      );
    }
    s
      ..koerper(ovalPfad(const Offset(0, -5.6), 5.2, 4.4), const Color(0xFFE6E4DC), h: 0.6)
      ..strich(const Offset(-3.6, -7), const Offset(3.2, -4.4), const Color(0xFF5A3A22), 0.4);
    // Das Licht von der Tür streift das Haar.
    final x = p.hoch ? 1.0 : 1.0;
    c
      ..drawArc(const Rect.fromLTRB(-4.5, -5.7, 4.5, 4.1), x > 0 ? -1.3 : -2.6, 1.6, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.5
        ..color = const Color(0x99FFE9BE))
      ..restore();
    // Die Lehne steht davor.
    final lehne = Path()
      ..moveTo(-9.4, 24)
      ..lineTo(-9.8, 11)
      ..quadraticBezierTo(-9.6, 6.8, -5, 6.6)
      ..quadraticBezierTo(0, 5, 5, 6.6)
      ..quadraticBezierTo(9.6, 6.8, 9.8, 11)
      ..lineTo(9.4, 24)
      ..close();
    s.koerper(lehne, const Color(0xFF6B3D3A), h: 1);
    c
      ..save()
      ..clipPath(lehne);
    for (var j = 0; j < 4; j++) {
      for (var i = -3; i <= 3; i++) {
        c.drawCircle(Offset(i * 3.0 + (j.isOdd ? 1.5 : 0), 9.6 + j * 3.4), 0.42, Paint()..color = const Color(0x55E8C08A));
      }
    }
    c
      ..restore()
      ..restore();
  }

  /// Die Wanduhr. [stunde] zählt von null bis zwölf und darf auch dazwischenliegen.
  static void uhr(Canvas c, Offset o, double stunde) {
    final s = Stift(c, 1206);
    const r = Glasplan.uhrGross;
    maleHolz(s, kreisPfad(o, r), const Color(0xFF6A4529), h: 0.9);
    s.koerper(kreisPfad(o, r * 0.82), const Color(0xFFEFE6CF), h: -0.3);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, d = Offset(math.sin(w), -math.cos(w));
      c.drawLine(o + d * r * (i % 3 == 0 ? 0.58 : 0.66), o + d * r * 0.74, Paint()
        ..strokeWidth = i % 3 == 0 ? 0.5 : 0.24
        ..color = const Color(0xFF3A2E22));
    }
    void zeiger(double w, double lang, double breit) => c.drawLine(o - Offset(math.sin(w), -math.cos(w)) * r * 0.12, o + Offset(math.sin(w), -math.cos(w)) * r * lang, Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = breit
      ..color = const Color(0xFF2A2018));
    zeiger(stunde * math.pi / 6, 0.42, 0.62);
    zeiger(stunde * 2 * math.pi, 0.64, 0.36);
    c.drawCircle(o, 0.5, Paint()..color = const Color(0xFFB08A3E));
  }

  // --------------------------------------------------------------------- Zettel

  static TextPainter schrift(String t, double grad) => TextPainter(
    text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1, fontWeight: FontWeight.w600, color: const Color(0xFF34343A))),
    textDirection: TextDirection.ltr,
  )..layout();

  static double grad(Iterable<String> worte, double breite, double hoehe) {
    var g = hoehe * 0.5;
    for (final w in worte) {
      final t = schrift(w, g);
      if (t.width > breite) g *= breite / t.width;
      t.dispose();
    }
    return g;
  }

  /// Ein Zettel um [o] herum, so groß wie [r]. [deckt]: null bis eins.
  static void zettel(Canvas c, Offset o, Rect r, String text, double grad, {double dreh = 0, double deckt = 1, double hoch = 0, bool glimmt = false, double t = 0}) {
    if (deckt <= 0.01) return;
    final s = Stift(c, 1208), f = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreh)
      ..scale(1 + hoch * 0.04);
    if (deckt < 1) c.saveLayer(f.inflate(3), Paint()..color = Color.fromRGBO(0, 0, 0, deckt));
    s.papier(Path()..addRect(f), const Color(0xFFF7EFD9), h: 0.5 + hoch);
    for (var y = f.top + r.height * 0.3; y < f.bottom - 0.6; y += r.height * 0.3) {
      c.drawLine(Offset(f.left, y), Offset(f.right, y), Paint()
        ..strokeWidth = 0.1
        ..color = const Color(0x446E96BE));
    }
    final w = schrift(text, grad);
    w
      ..paint(c, Offset(-w.width / 2, -w.height / 2))
      ..dispose();
    if (glimmt) {
      c.drawRect(f.inflate(0.4), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = Color.fromRGBO(224, 170, 60, 0.6 + 0.4 * math.sin(t * 6)));
    }
    if (deckt < 1) c.restore();
    c.restore();
  }
}

Path _eck(Rect r, double rund) => eckPfad(r.center, r.width, r.height, rund);
