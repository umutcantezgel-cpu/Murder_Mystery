import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../waehlscheibe_spiel.dart';
import 'stift.dart';

/// Wo am Telefon was ist, und wo der Zettel liegt.
class Telefonplan {
  Telefonplan(Rect frei) {
    if (frei.height > frei.width * 0.9) {
      m = math.min(frei.width / 52, frei.height / 88);
      final x = frei.center.dx;
      zettel = Rect.fromLTWH(x - 25 * m, frei.top, 50 * m, 27 * m);
      mitte = Offset(x, frei.top + 62.5 * m);
    } else {
      m = math.min(frei.width / 104, frei.height / 51);
      final x = frei.center.dx - 51 * m;
      zettel = Rect.fromLTWH(x, frei.top + 5 * m, 46 * m, 36 * m);
      mitte = Offset(x + 76 * m, frei.top + 29.5 * m);
    }
  }

  late final double m;
  late final Rect zettel;

  /// Die Achse der Scheibe.
  late final Offset mitte;

  double get radius => 17.5 * m;
  double get lochkreis => 13 * m;
  double get lochradius => 2.75 * m;

  /// Der Anschlag sitzt rechts unten.
  static const anschlag = 0.62;
  static double winkel(int ziffer) => anschlag - WaehlscheibeSpiel.weg(ziffer);
  Offset loch(int ziffer, [double dreh = 0]) => mitte + Offset.fromDirection(winkel(ziffer) + dreh, lochkreis);

  /// Die Gabel, auf der sonst der Hörer liegt.
  Rect get gabel => Rect.fromCenter(center: mitte - Offset(0, 23.5 * m), width: 27 * m, height: 7 * m);

  /// Das nächste Loch bei [p].
  int? bei(Offset p, double luft) {
    int? wer;
    var nah = luft;
    for (var z = 0; z < 10; z++) {
      final d = (loch(z) - p).distance;
      if (d < nah) (nah, wer) = (d, z);
    }
    return wer;
  }

  /// Das Kästchen für die [i]-te von [n] Ziffern auf dem Zettel.
  Rect kasten(int i, int n) {
    final b = math.min(6.2 * m, (zettel.width - 6 * m) / n - 1.1 * m), x = zettel.center.dx + (i - (n - 1) / 2) * (b + 1.1 * m);
    return Rect.fromCenter(center: Offset(x, zettel.bottom - 5.4 * m), width: b, height: 7 * m);
  }
}

/// Ein Telefon aus einer Zeit, in der man noch wissen musste, wen man anruft.
abstract final class Telefon {
  static const farben = {
    'grau': Color(0xFF8D9490),
    'schwarz': Color(0xFF2B2A2C),
    'gruen': Color(0xFF5F7F58),
    'rot': Color(0xFFB4532F),
    'elfenbein': Color(0xFFD9CBAA),
  };
  static const _tinte = Color(0xFF3D5FA8), _stahl = Color(0xFFC4C8CA);

  static void apparat(Canvas c, Size g, Telefonplan p, {required String farbe, required List<String> zettel, required int stellen, int herz = 0}) {
    final s = Stift(c, 81), z = MaterialZufall(81), m = p.m, alles = Offset.zero & g, f = farben[farbe] ?? farben['grau']!, o = p.mitte;
    // Der Tisch darunter.
    c.drawRect(alles, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF6B4930), Color(0xFF4A3020), Color(0xFF2A1A11)]).createShader(alles));
    for (var i = 0; i < 90; i++) {
      final y = z.zwischen(0, g.height), x = z.zwischen(-20, g.width);
      s.linie(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 16 * m, y + z.zwischen(-1, 1) * m, x + z.zwischen(24, 50) * m, y + z.zwischen(-0.6, 0.6) * m),
        i.isEven ? const Color(0x22000000) : const Color(0x12FFD9A8),
        z.zwischen(0.12, 0.45) * m,
      );
    }
    // Die Schnur zum Hörer, den jemand in der Hand hält.
    final schnur = Path()..moveTo(o.dx - 17 * m, o.dy - 20 * m);
    for (var i = 0; i <= 90; i++) {
      final k = i / 90, x = o.dx - 17 * m - k * 26 * m, y = o.dy - 20 * m + math.sin(k * math.pi) * 9 * m + k * 14 * m;
      schnur.lineTo(x + math.cos(i * 1.4) * 0.9 * m, y + math.sin(i * 1.4) * 1.1 * m);
    }
    s.linie(schnur, ton(f, -0.55), 0.75 * m);

    // Das Gehäuse, unten breiter als oben.
    Path form(double um) => Path()
      ..moveTo(o.dx - (15 + um) * m, o.dy - (20 + um) * m)
      ..quadraticBezierTo(o.dx, o.dy - (22.5 + um) * m, o.dx + (15 + um) * m, o.dy - (20 + um) * m)
      ..cubicTo(o.dx + (20 + um) * m, o.dy - 14 * m, o.dx + (22 + um) * m, o.dy + 8 * m, o.dx + (23 + um) * m, o.dy + (18 + um) * m)
      ..quadraticBezierTo(o.dx + (22 + um) * m, o.dy + (21.5 + um) * m, o.dx + (18 + um) * m, o.dy + (21.5 + um) * m)
      ..lineTo(o.dx - (18 + um) * m, o.dy + (21.5 + um) * m)
      ..quadraticBezierTo(o.dx - (22 + um) * m, o.dy + (21.5 + um) * m, o.dx - (23 + um) * m, o.dy + (18 + um) * m)
      ..cubicTo(o.dx - (22 + um) * m, o.dy + 8 * m, o.dx - (20 + um) * m, o.dy - 14 * m, o.dx - (15 + um) * m, o.dy - (20 + um) * m)
      ..close();
    // Die Gabel sitzt dahinter.
    for (final v in [-1.0, 1.0]) {
      final x = o.dx + v * 10.5 * m;
      s
        ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, o.dy - 23 * m), width: 6.2 * m, height: 5.6 * m), Radius.circular(1.2 * m))), ton(f, -0.12), h: 0.5 * m)
        ..metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, o.dy - 26 * m), width: 3 * m, height: 2.2 * m), Radius.circular(0.6 * m))), _stahl, h: 0.3 * m);
    }
    s
      ..koerper(form(0), f, h: 1.4 * m, glanz: 0.26, tief: 0.32)
      ..linie(form(-1.4), ton(f, 0.35).withValues(alpha: 0.35), 0.3 * m);

    // Der feste Ring unter der Scheibe, mit den Ziffern.
    s
      ..metall(Path()..addOval(Rect.fromCircle(center: o, radius: p.radius + 1.3 * m)), _stahl, h: 0.5 * m)
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: p.radius)), const Color(0xFFEDE6D4), h: 0, glanz: 0.05, tief: 0.12);
    for (var n = 0; n < 10; n++) {
      _text(c, '$n', p.loch(n), 3.4 * m, 5 * m, const TextStyle(fontFamily: MSchriftFamilie.ui, fontWeight: FontWeight.w700, color: Color(0xFF22201E)));
    }

    // Der Zettel.
    c
      ..save()
      ..translate(p.zettel.center.dx, p.zettel.center.dy)
      ..rotate(-0.012)
      ..translate(-p.zettel.center.dx, -p.zettel.center.dy);
    s.papier(Path()..addRRect(RRect.fromRectAndRadius(p.zettel, Radius.circular(0.5 * m))), const Color(0xFFF5ECD6), h: 0.6 * m, fasern: 90);
    final oben = p.zettel.top + 2 * m, hoch = p.zettel.height - 13 * m;
    TextPainter satz(double gross) => TextPainter(
      text: TextSpan(text: zettel.join('\n'), style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: gross, height: 1.06, fontWeight: FontWeight.w700, color: _tinte)),
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: p.zettel.width - 5 * m);
    var gross = 5.2 * m, t = satz(gross);
    while (t.height > hoch && gross > 2 * m) {
      t.dispose();
      t = satz(gross *= 0.94);
    }
    t.paint(c, Offset(p.zettel.center.dx - t.width / 2, oben + (hoch - t.height) / 2));
    t.dispose();
    for (var i = 0; i < stellen; i++) {
      final k = p.kasten(i, stellen);
      c.drawRRect(RRect.fromRectAndRadius(k, Radius.circular(0.7 * m)), Paint()..color = const Color(0x14000000));
      s.linie(Path()..addRRect(RRect.fromRectAndRadius(k, Radius.circular(0.7 * m))), const Color(0x803D5FA8), 0.28 * m);
      if (i == herz - 1) {
        final o = k.center + Offset(0, 0.3 * m), a = k.width * 0.4;
        s.linie(
          Path()
            ..moveTo(o.dx, o.dy + a * 0.95)
            ..cubicTo(o.dx - a * 1.7, o.dy - a * 0.1, o.dx - a * 0.8, o.dy - a * 1.25, o.dx, o.dy - a * 0.4)
            ..cubicTo(o.dx + a * 0.8, o.dy - a * 1.25, o.dx + a * 1.7, o.dy - a * 0.1, o.dx, o.dy + a * 0.95),
          const Color(0xB35E8FD0),
          0.55 * m,
        );
      }
    }
    c
      ..restore()
      ..drawRect(alles, Paint()..shader = RadialGradient(center: Alignment(o.dx / g.width * 2 - 1, o.dy / g.height * 2 - 1.2), radius: 1.1, colors: const [Color(0x00000000), Color(0x8C060306)], stops: const [0.55, 1]).createShader(alles));
  }

  static void _text(Canvas c, String t, Offset o, double hoch, double breit, TextStyle stil) {
    final p = TextPainter(text: TextSpan(text: t, style: stil.copyWith(fontSize: 40, height: 1)), textDirection: ui.TextDirection.ltr)..layout();
    final k = math.min(hoch / 40 * 1.25, breit / p.width);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    p.dispose();
  }

  /// Die durchsichtige Scheibe mit zehn Löchern, im Ruhezustand um die Mitte von [r] gezeichnet.
  static void scheibe(Canvas c, double r) {
    final m = r / 17.5, s = Stift(c, 82);
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 16.6 * m));
    for (var n = 0; n < 10; n++) {
      p.addOval(Rect.fromCircle(center: Offset.fromDirection(Telefonplan.winkel(n), 13 * m), radius: 2.75 * m));
    }
    s.koerper(p, const Color(0xFFD9DDDB), h: 0.35 * m, glanz: 0.45, tief: 0.24);
    for (var n = 0; n < 10; n++) {
      final o = Offset.fromDirection(Telefonplan.winkel(n), 13 * m);
      c
        ..drawCircle(o, 2.75 * m, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4 * m..color = const Color(0x73303436))
        ..drawArc(Rect.fromCircle(center: o, radius: 2.9 * m), 0.4, 1.8, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3 * m..color = const Color(0xCCFFFFFF));
    }
    s
      ..metall(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 7.4 * m)), const Color(0xFFB9BEC1), h: 0.4 * m)
      ..papier(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 6.2 * m)), const Color(0xFFF3EAD3), h: 0, fasern: 30);
  }

  /// Der Anschlag, über der Scheibe.
  static void anschlag(Canvas c, Telefonplan p) {
    final m = p.m, e = Offset.fromDirection(Telefonplan.anschlag + 0.08), q = Offset(-e.dy, e.dx), s = Stift(c, 83);
    s.metall(
      Path()
        ..moveTo((p.mitte + e * 18.4 * m + q * 1.3 * m).dx, (p.mitte + e * 18.4 * m + q * 1.3 * m).dy)
        ..lineTo((p.mitte + e * 10.6 * m + q * 0.7 * m).dx, (p.mitte + e * 10.6 * m + q * 0.7 * m).dy)
        ..quadraticBezierTo((p.mitte + e * 9.6 * m).dx, (p.mitte + e * 9.6 * m).dy, (p.mitte + e * 10.6 * m - q * 0.7 * m).dx, (p.mitte + e * 10.6 * m - q * 0.7 * m).dy)
        ..lineTo((p.mitte + e * 18.4 * m - q * 1.3 * m).dx, (p.mitte + e * 18.4 * m - q * 1.3 * m).dy)
        ..close(),
      _stahl,
      h: 0.8 * m,
    );
  }

  /// Eine gewählte Ziffer im Kästchen, mit Bleistift.
  static void eingetragen(Canvas c, Rect k, String ziffer, double m) => _text(c, ziffer, k.center, 5.4 * m, k.width, const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontWeight: FontWeight.w700, color: Color(0xFF33302C)));
}
