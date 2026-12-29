import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../doppellupe_spiel.dart';
import 'geraet.dart' show maleHolz, maleText;
import 'stift.dart';

/// Wo was ist: das große Glas mit der Naht, darunter die Schiene, die beiden Tasten und die beiden Blätter. Quer liegen die Blätter links.
class Lupenplan {
  Lupenplan(Rect frei, this.g) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final oben = frei.top + 0.6, unten = g.height * 0.795, h = unten - oben, klein = math.min(25.0, h * 0.31);
      radius = math.min(g.width * 0.42, (h - klein - 15.4) / 2);
      mitte = Offset(g.width / 2, oben + radius + 1.4);
      final b = (g.width - 5) / 2;
      blatt = [for (var i = 0; i < 2; i++) Rect.fromLTWH(1.8 + i * (b + 1.4), unten - klein, b, klein)];
    } else {
      final x = g.width * 0.43, b = (x - 5) / 2, rechts = g.width - 1.5;
      radius = math.min((g.height - 9) / 2, (rechts - x) * 0.32);
      mitte = Offset((x + rechts) / 2, math.min(radius + 2.6, g.height * 0.44));
      final h = math.min(b * 1.12, g.height * 0.7 - frei.top);
      blatt = [for (var i = 0; i < 2; i++) Rect.fromLTWH(2 + i * (b + 1.4), frei.top + 0.6, b, h)];
      // Quer passen die Tasten in die unteren Ecken neben dem runden Glas.
      final y = radius * 0.8, innen = math.sqrt((radius + 2.6) * (radius + 2.6) - (y - 3) * (y - 3)) + 1, breit = math.min(24.0, (rechts - x) / 2 - innen);
      tasten = [for (final s in const [-1, 1]) Rect.fromCenter(center: Offset(mitte.dx + s * (innen + breit / 2), mitte.dy + y), width: breit, height: breit < 18 ? 8.4 : 6)];
      return;
    }
    final y = mitte.dy + radius + 9.4, b = math.min(24.0, radius * 1.2);
    tasten = [for (final s in const [-1, 1]) Rect.fromCenter(center: Offset(mitte.dx + s * (b / 2 + 1), y), width: b, height: 5.6)];
  }

  /// Quer bekommen Meldungen diesen Teil der Breite.
  static double teil(Size g) => 0.43;

  final Size g;
  late final bool hoch;
  late final Offset mitte;
  late final double radius;
  late final List<Rect> blatt, tasten;

  /// So groß ist ein Geviert unter dem Glas, und so weit unter der Mitte liegt die Zeile.
  double get zoom => radius * 0.8;
  double get zeile => mitte.dy + zoom * 0.26;

  /// So weit lässt sich die Naht schieben, und dort liegt ihr Knopf.
  double get weit => radius * 0.62;
  Offset knopf(double naht) => Offset(mitte.dx + naht, mitte.dy + radius + 3.6);
}

/// Ein Blatt mit allen Buchstaben an ihrem Platz, gemessen in Geviert.
class Blattbild {
  Blattbild(this.blatt) {
    final breit = <double>[for (final _ in blatt.zeilen) 0];
    if (blatt.hand) {
      for (final (i, z) in blatt.zeilen.indexed) {
        final x = <double>[0];
        for (final b in z.split('')) {
          x.add(x.last + (b == ' ' ? 0.24 : _buchstabe(b).width / _px));
        }
        breit[i] = x.last;
        for (final b in blatt.zeichen.where((b) => b.zeile == i)) {
          orte[b] = Offset((x[b.spalte] + x[b.spalte + 1]) / 2 + 1.1, _y(i));
        }
      }
    } else {
      for (final (i, z) in blatt.zeilen.indexed) {
        breit[i] = z.length * _schritt;
      }
      for (final b in blatt.zeichen) {
        orte[b] = Offset((b.spalte + 0.5) * _schritt + 1.1, _y(b.zeile));
      }
    }
    groesse = Size(breit.fold(4.0, math.max) + 2.2, _y(blatt.zeilen.length - 1) + 1.1);
  }

  static const _px = 40.0, _schritt = 0.62;
  static const _tinte = Color(0xFF2A2622), _schwarz = Color(0xFF17161C);

  final Lupenblatt blatt;

  /// Mitte und Zeile von jedem Buchstaben.
  final orte = <Lupenzeichen, Offset>{};
  late final Size groesse;
  final _satz = <String, TextPainter>{};

  double get _hoehe => blatt.hand ? 1.2 : 1.42;
  double _y(int zeile) => 1.75 + zeile * _hoehe;

  /// Welche Zeile liegt bei [y]?
  int zeileBei(double y) => ((y - 1.75 + 0.42 + _hoehe / 2 - 0.1) / _hoehe).floor().clamp(0, blatt.zeilen.length - 1);

  TextPainter _buchstabe(String z) => _satz[z] ??= TextPainter(
    text: TextSpan(
      text: z,
      style: TextStyle(fontFamily: blatt.hand ? MSchriftFamilie.papierHand : MSchriftFamilie.papierMaschine, fontSize: _px * (blatt.hand ? 1.2 : 1), color: blatt.hand ? _schwarz : _tinte, fontWeight: blatt.hand ? FontWeight.w600 : FontWeight.w400, height: 1),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  void dispose() {
    for (final p in _satz.values) {
      p.dispose();
    }
  }

  /// Der Buchstabe, der [p] am nächsten liegt, höchstens [weit] entfernt.
  int? bei(Offset p, double weit) {
    int? n;
    var d = weit;
    for (final (i, b) in blatt.zeichen.indexed) {
      final o = orte[b]! - p, e = math.sqrt(o.dx * o.dx + (o.dy - 0.26) * (o.dy - 0.26) * 0.8);
      if (e < d) {
        d = e;
        n = i;
      }
    }
    return n;
  }

  Color get grund => switch (blatt.papier) {
    'schild' => const Color(0xFFF3F0E8),
    'laus' => const Color(0xFFDDE6C4),
    'karte' => const Color(0xFFF6EFDF),
    'buch' => const Color(0xFFF1E6CB),
    'foto' => const Color(0xFFDCD8CE),
    _ => const Color(0xFFF2E9D2),
  };

  /// Das Papier, von seiner linken oberen Ecke an.
  void papier(Canvas c, {bool nah = false}) {
    final r = Offset.zero & groesse;
    if (blatt.papier == 'schild') {
      // Ein weißes Schildchen auf einem schwarzen Umschlag.
      c.drawRect(r.inflate(nah ? 9 : 0), Paint()..color = const Color(0xFF1C1B20));
      final s = r.deflate(0.55);
      c
        ..drawRRect(RRect.fromRectAndRadius(s.shift(const Offset(0.05, 0.08)), const Radius.circular(0.2)), Paint()..color = const Color(0x99000000))
        ..drawRRect(RRect.fromRectAndRadius(s, const Radius.circular(0.18)), Paint()..color = grund)
        ..drawRRect(RRect.fromRectAndRadius(s.deflate(0.24), const Radius.circular(0.1)), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.035
          ..color = const Color(0xFF8C8474));
      return;
    }
    if (nah) c.drawRect(r.inflate(9), Paint()..color = const Color(0xFF2B2018));
    c.drawRect(r, Paint()..color = grund);
    switch (blatt.papier) {
      case 'buch' || 'foto':
        for (var i = 0; i < blatt.zeilen.length; i++) {
          c.drawLine(Offset(0.5, _y(i) + 0.08), Offset(r.right - 0.5, _y(i) + 0.08), Paint()
            ..strokeWidth = 0.022
            ..color = const Color(0x557A6A8A));
        }
        if (blatt.papier == 'foto') {
          c.drawRect(r.deflate(0.14), Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.28
            ..color = const Color(0xFFFBFAF6));
        }
      case 'karte':
        c.drawRect(r.deflate(0.4), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.05
          ..color = const Color(0xFFB08A4A));
      case 'laus':
        c.drawLine(Offset(0.6, _y(0) + 0.34), Offset(r.right - 0.6, _y(0) + 0.34), Paint()
          ..strokeWidth = 0.05
          ..color = const Color(0xFF6E8A3C));
    }
  }

  /// Alle Buchstaben in [sicht].
  void schrift(Canvas c, [Rect? sicht]) {
    for (final (i, b) in blatt.zeichen.indexed) {
      final o = orte[b]!;
      if (sicht != null && !sicht.contains(o)) continue;
      _male(c, b, o, i);
    }
  }

  void _male(Canvas c, Lupenzeichen b, Offset o, int i) {
    final p = _buchstabe(b.z), grundlinie = p.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    // Keine Maschine trifft zweimal genau gleich.
    final wackel = ((i * 37) % 11 - 5) / 5, dy = switch (b.fehler) {
      'hoch' => -0.15,
      'haengt' => 0.15,
      _ => 0.0,
    };
    c
      ..save()
      ..translate(o.dx, o.dy + dy + wackel * 0.006)
      ..rotate((blatt.hand ? wackel * 0.02 : wackel * 0.008) + (b.fehler == 'schief' ? 0.17 : 0));
    if (b.fehler == 'ecke') {
      // Links oben ist die Type abgebrochen.
      c.clipPath(Path()
        ..moveTo(-0.5, 0.4)
        ..lineTo(0.5, 0.4)
        ..lineTo(0.5, -1)
        ..lineTo(-0.02, -1)
        ..lineTo(-0.06, -0.52)
        ..lineTo(-0.13, -0.47)
        ..lineTo(-0.15, -0.38)
        ..lineTo(-0.5, -0.33)
        ..close());
    }
    if (b.fehler == 'strich') {
      // Kein Punkt, sondern ein kleiner Strich: Die Feder ist zu früh abgehoben.
      c.drawLine(const Offset(-0.07, 0.0), const Offset(0.13, -0.09), Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.07
        ..color = _schwarz);
      c.restore();
      return;
    }
    c.save();
    c.scale(1 / _px);
    p.paint(c, Offset(-p.width / 2, -grundlinie));
    c.restore();
    switch (b.fehler) {
      case 'loch':
        // So fest getippt, dass man durch das Papier sieht.
        const m = Offset(0, -0.075);
        c
          ..drawOval(Rect.fromCenter(center: m, width: 0.25, height: 0.23), Paint()..color = _tinte)
          ..drawPath(vieleck([for (var k = 0; k < 11; k++) m + Offset(math.cos(k * math.pi / 5.5), math.sin(k * math.pi / 5.5)) * (0.078 + 0.012 * (k * 5 % 3))]), Paint()..color = const Color(0xFF8A6238))
          ..drawArc(Rect.fromCenter(center: m, width: 0.17, height: 0.16), 3.4, 2.4, false, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.035
            ..color = const Color(0xAA1A0E06))
          ..drawArc(Rect.fromCenter(center: m, width: 0.19, height: 0.18), 0.3, 2.2, false, Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 0.03
            ..color = const Color(0xFFFFFBEE));
      case 'haken':
        // Der erste Strich fängt mit einem kleinen Haken an.
        final x = -p.width / _px / 2;
        c.drawPath(Path()
          ..moveTo(x + 0.02, -0.04)
          ..quadraticBezierTo(x - 0.12, 0.12, x - 0.2, -0.06)
          ..quadraticBezierTo(x - 0.22, -0.16, x - 0.12, -0.15), Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.05
          ..color = _schwarz);
    }
    c.restore();
  }

  /// Auf diesen Maßstab passt das ganze Blatt in [r], und da fängt es an.
  (double, Offset) klein(Rect r) {
    final m = math.min(r.width / groesse.width, r.height / groesse.height);
    return (m, r.center - Offset(groesse.width, groesse.height) * m / 2);
  }
}

abstract final class Lupenmaler {
  static Paint _p(Color f, double b, [StrokeCap ende = StrokeCap.round]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = ende
    ..strokeWidth = b
    ..color = f;

  /// Der Tisch, die Schiene unter dem Glas und die Schatten der Blätter.
  static void tisch(Canvas c, Lupenplan p, List<Blattbild> blaetter, String ton) {
    final s = Stift(c, 1610), alles = Rect.fromLTRB(-1, -1, p.g.width + 1, p.g.height + 1);
    maleHolz(s, Path()..addRect(alles), Color(int.tryParse('FF$ton', radix: 16) ?? 0xFF5A3D28), h: 0);
    // Das Licht fällt dorthin, wo das Glas liegt.
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.mitte, p.g.longestSide * 0.75, const [Color(0x55FFD9A0), Color(0x00FFD9A0), Color(0xAA080402)], const [0, 0.38, 1]));
    for (final (i, b) in blaetter.indexed) {
      final (m, o) = b.klein(p.blatt[i]);
      final r = o & (b.groesse * m);
      s.schatten(Path()..addRect(r), h: 0.9, staerke: 0.6);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(m);
      b
        ..papier(c)
        ..schrift(c);
      c
        ..restore()
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0x22FFFFFF), Color(0x00FFFFFF), Color(0x22000000)], const [0, 0.5, 1]));
      if (b.blatt.name.isNotEmpty) maleText(c, b.blatt.name, Offset(r.center.dx, r.top - 3), 1.95, const Color(0xE6F4E6C8), breite: p.blatt[i].width, zeilen: 2, zeile: 1.15);
    }
    // Der Schatten vom Glas, dann die Schiene.
    c.drawCircle(p.mitte + const Offset(1.2, 2.2), p.radius + 1.6, Paint()
      ..color = const Color(0xAA000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8));
    final y = p.knopf(0);
    s
      ..metall(eckPfad(y, p.weit * 2 + 7, 2.2, 1.1), const Color(0xFFB9924E), h: 0.8)
      ..linie(Path()
        ..moveTo(y.dx - p.weit, y.dy)
        ..lineTo(y.dx + p.weit, y.dy), const Color(0xFF3B2A14), 0.7);
  }

  /// Was unter dem Glas liegt: links von der Naht das eine Blatt, rechts davon das andere.
  static void glas(Canvas c, Lupenplan p, List<Blattbild> blaetter, List<Offset> sicht, double naht) {
    final kreis = Rect.fromCircle(center: p.mitte, radius: p.radius), x = p.mitte.dx + naht, z = p.zoom;
    c
      ..save()
      ..clipPath(Path()..addOval(kreis));
    for (var i = 0; i < 2; i++) {
      final b = blaetter[i], o = sicht[i];
      c
        ..save()
        ..clipRect(i == 0 ? Rect.fromLTRB(kreis.left, kreis.top, x, kreis.bottom) : Rect.fromLTRB(x, kreis.top, kreis.right, kreis.bottom))
        ..translate(p.mitte.dx, p.zeile)
        ..scale(z)
        ..translate(-o.dx, -o.dy);
      b
        ..papier(c, nah: true)
        ..schrift(c, Rect.fromCenter(center: o, width: p.radius / z * 2 + 1.4, height: p.radius / z * 2 + 2));
      c.restore();
    }
    // Eine Zeile ist ins Glas geritzt, daran sieht man, was hängt und was springt.
    final linie = _p(const Color(0x663A6A9A), 0.14, StrokeCap.butt);
    c.drawLine(Offset(kreis.left, p.zeile), Offset(kreis.right, p.zeile), linie);
    for (var k = -6; k <= 6; k++) {
      final q = p.mitte.dx + k * p.radius / 7;
      c.drawLine(Offset(q, p.zeile), Offset(q, p.zeile + (k.isEven ? 1.1 : 0.7)), linie);
    }
    // Die Naht.
    c
      ..drawLine(Offset(x + 0.24, kreis.top), Offset(x + 0.24, kreis.bottom), _p(const Color(0x55000000), 0.5, StrokeCap.butt))
      ..drawLine(Offset(x, kreis.top), Offset(x, kreis.bottom), _p(const Color(0xFFC79A4E), 0.32, StrokeCap.butt))
      ..drawLine(Offset(x - 0.1, kreis.top), Offset(x - 0.1, kreis.bottom), _p(const Color(0xCCFFF0C8), 0.1, StrokeCap.butt))
      ..restore();
  }

  /// Glanz und Ring, liegt über allem.
  static void ring(Canvas c, double r) {
    final s = Stift(c, 1620), o = Rect.fromCircle(center: Offset.zero, radius: r);
    c
      ..drawCircle(Offset.zero, r, Paint()..shader = ui.Gradient.radial(Offset.zero, r, const [Color(0x00000000), Color(0x00000000), Color(0x77140A04)], const [0, 0.72, 1]))
      ..drawPath(Path()
        ..addArc(Rect.fromCircle(center: Offset.zero, radius: r * 0.9), 3.55, 1.15)
        ..arcTo(Rect.fromCircle(center: Offset(r * 0.1, r * 0.14), radius: r * 0.92), 4.62, -0.98, false)
        ..close(), Paint()..color = const Color(0x38FFFFFF))
      ..drawArc(o.deflate(r * 0.06), 0.5, 0.7, false, _p(const Color(0x33FFFFFF), 0.5));
    // Ein Ring aus Messing mit geriffeltem Rand.
    c.drawCircle(Offset.zero, r + 1.1, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..shader = ui.Gradient.sweep(Offset.zero, const [Color(0xFF7A5424), Color(0xFFF2D592), Color(0xFFB9924E), Color(0xFF6B4519), Color(0xFFE2BE72), Color(0xFF7A5424)], const [0, 0.2, 0.38, 0.6, 0.82, 1]));
    for (var i = 0; i < 90; i++) {
      final a = i * math.pi / 45, d = Offset(math.cos(a), math.sin(a));
      c.drawLine(d * (r + 1.5), d * (r + 2.3), _p(const Color(0x554A2E10), 0.16));
    }
    c
      ..drawCircle(Offset.zero, r - 0.15, _p(const Color(0xFF4A3214), 0.3))
      ..drawCircle(Offset.zero, r + 2.4, _p(const Color(0xAA3A2510), 0.2));
    for (final a in const [0.0, math.pi]) {
      s.metall(kreisPfad(Offset(math.cos(a) * (r + 2.4), 0), 1.3), const Color(0xFFD9B468), h: 0.6);
    }
  }

  static void knopf(Canvas c, Offset o, bool an) {
    final s = Stift(c, 1630);
    s
      ..metall(eckPfad(o, 3.2, 4.4, 0.9), an ? const Color(0xFFF0CC80) : const Color(0xFFD9B468), h: 0.9)
      ..strich(o + const Offset(-0.7, -1.1), o + const Offset(-0.7, 1.1), const Color(0x885A3A14), 0.22)
      ..strich(o + const Offset(0, -1.3), o + const Offset(0, 1.3), const Color(0x885A3A14), 0.22)
      ..strich(o + const Offset(0.7, -1.1), o + const Offset(0.7, 1.1), const Color(0x885A3A14), 0.22);
  }

  /// Die beiden Tasten: ein Gleichheitszeichen und ein durchgestrichenes. [an] von 0 bis 1.
  static void taste(Canvas c, Rect r, String wort, bool gleich, double an, bool gedrueckt) {
    final s = Stift(c, 1640), o = gedrueckt ? r.shift(const Offset(0, 0.3)) : r;
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(o, const Radius.circular(1.2))), Color.lerp(const Color(0xFF6E5B45), const Color(0xFFF4EAD2), an)!, h: gedrueckt ? 0.3 : 0.9);
    // Auf einer schmalen Taste steht das Wort unter dem Zeichen.
    final schmal = o.width < 18, f = Color.lerp(const Color(0xFFB9A78C), const Color(0xFF2F2418), an)!, y = o.center.dy - (schmal ? 1.5 : 0), x = schmal ? o.center.dx : o.left + 3;
    c
      ..drawLine(Offset(x - 1, y - 0.62), Offset(x + 1, y - 0.62), _p(f, 0.5))
      ..drawLine(Offset(x - 1, y + 0.62), Offset(x + 1, y + 0.62), _p(f, 0.5));
    if (!gleich) c.drawLine(Offset(x - 0.7, y + 1.5), Offset(x + 0.7, y - 1.5), _p(f, 0.4));
    schmal ? maleText(c, wort, Offset(x, o.center.dy + 2.1), 2.4, f) : maleText(c, wort, Offset((o.left + 4.6 + o.right) / 2, y), 2.7, f);
  }

  /// Ein Kringel mit blauem Stift um einen Buchstaben auf dem kleinen Blatt.
  static void kringel(Canvas c, Offset o, double r, double a) => c.drawPath(Path()..addArc(Rect.fromCenter(center: o, width: r * 2.2, height: r * 1.9), -1.9, 6.1 * a), _p(const Color(0xFF2B5FA8), 0.34));
}
