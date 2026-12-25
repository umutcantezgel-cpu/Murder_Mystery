import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/pfade.dart';
import 'angebot.dart';

const _gold = Color(0xFFFFCB5C), _goldHell = Color(0xFFFFE9B0), _messing = Color(0xFF9A6A2C), _lack = Color(0xFF6E1F38), _lackDunkel = Color(0xFF3D0F22), _nacht = Color(0xFF170A14);

/// Das Kassenhäuschen im Foyer: Lampen ums Dach, ein Bogenfenster, der Tresen mit dem Schlitz. Hinten steht alles, was
/// hinter Kassandra Knips liegt, vorn Tresen, Glas und Lampen.
class Kassenmaler extends CustomPainter {
  const Kassenmaler({required this.vorn});
  final bool vorn;

  /// Wo das Fenster sitzt, in Anteilen des Häuschens; dort steht das Bild von Kassandra Knips.
  static Rect fenster(Size s) => Rect.fromLTRB(s.width * 0.17, s.height * 0.27, s.width * 0.83, s.height * 0.70);

  static Path _bogen(Rect r) {
    final h = r.width * 0.36;
    return Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, r.top + h)
      ..quadraticBezierTo(r.left, r.top, r.center.dx, r.top)
      ..quadraticBezierTo(r.right, r.top, r.right, r.top + h)
      ..lineTo(r.right, r.bottom)
      ..close();
  }

  @override
  void paint(Canvas c, Size s) => vorn ? _vorn(c, s) : _hinten(c, s);

  void _hinten(Canvas c, Size s) {
    final b = s.width, h = s.height, f = fenster(s);
    // Der Lichtfleck auf dem Boden.
    c.drawOval(
      Rect.fromCenter(center: Offset(b / 2, h * 0.985), width: b * 1.25, height: h * 0.10),
      Paint()..shader = RadialGradient(colors: [_gold.withValues(alpha: 0.34), _gold.withValues(alpha: 0)]).createShader(Rect.fromCenter(center: Offset(b / 2, h * 0.985), width: b * 1.25, height: h * 0.10)),
    );
    // Dach in drei Stufen.
    for (final (i, breite) in const [0.98, 0.84, 0.62].indexed) {
      final y = h * (0.205 - i * 0.052);
      final r = Rect.fromLTRB(b * (0.5 - breite / 2), y - h * 0.058, b * (0.5 + breite / 2), y);
      c.drawRRect(
        RRect.fromRectAndCorners(r, topLeft: Radius.circular(b * 0.03), topRight: Radius.circular(b * 0.03)),
        Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_messing, Color(0xFF5A3A17)]).createShader(r),
      );
      c.drawLine(r.bottomLeft, r.bottomRight, Paint()..color = _gold.withValues(alpha: 0.7)..strokeWidth = b * 0.008);
    }
    // Der Kasten.
    final kasten = Rect.fromLTRB(b * 0.08, h * 0.2, b * 0.92, h * 0.985);
    c.drawRect(kasten, Paint()..shader = const LinearGradient(colors: [_lackDunkel, _lack, _lack, _lackDunkel], stops: [0, 0.22, 0.78, 1]).createShader(kasten));
    final leiste = Paint()..color = _gold.withValues(alpha: 0.55)..style = PaintingStyle.stroke..strokeWidth = b * 0.008;
    // Drei Felder unter dem Tresen, mit einem Fächer in der Mitte.
    for (final (l, r) in const [(0.13, 0.33), (0.37, 0.63), (0.67, 0.87)]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(b * l, h * 0.80, b * r, h * 0.95), Radius.circular(b * 0.012)), leiste);
    }
    final fuss = Offset(b * 0.5, h * 0.945);
    for (var i = 0; i <= 6; i++) {
      final w = math.pi * (0.16 + 0.68 * i / 6);
      c.drawLine(fuss, fuss - Offset(math.cos(w) * b * 0.105, math.sin(w) * h * 0.115), leiste);
    }
    // Hinter dem Glas brennt Licht, und an der Wand hängen Kartenrollen.
    final bogen = _bogen(f);
    c.drawPath(bogen, Paint()..shader = const RadialGradient(center: Alignment(0, -0.5), radius: 1.05, colors: [Color(0xFFFFD98A), Color(0xFFC57A3A), Color(0xFF5B2A2A)]).createShader(f));
    c
      ..save()
      ..clipPath(bogen);
    for (final (i, farbe) in const [Color(0xFF6CC4B8), Color(0xFFD9482F), Color(0xFFEDE3CF), Color(0xFF8FBF8A)].indexed) {
      final m = Offset(f.left + f.width * (const [0.1, 0.28, 0.74, 0.92][i]), f.top + f.height * (const [0.42, 0.24, 0.24, 0.42][i])), r = f.width * 0.055;
      c
        ..drawRect(Rect.fromLTWH(m.dx + r * 0.5, m.dy, r * 0.5, r * 2.6), Paint()..color = farbe.withValues(alpha: 0.5))
        ..drawCircle(m, r, Paint()..color = farbe.withValues(alpha: 0.62))
        ..drawCircle(m, r * 0.32, Paint()..color = const Color(0x883A1A1A));
    }
    c.restore();
  }

  void _vorn(Canvas c, Size s) {
    final b = s.width, h = s.height, f = fenster(s), bogen = _bogen(f);
    // Der Glanz auf der Scheibe.
    c
      ..save()
      ..clipPath(bogen)
      ..drawPath(
        Path()
          ..moveTo(f.left + f.width * 0.66, f.top)
          ..lineTo(f.left + f.width * 0.84, f.top)
          ..lineTo(f.left + f.width * 0.5, f.bottom)
          ..lineTo(f.left + f.width * 0.32, f.bottom)
          ..close(),
        Paint()..color = Colors.white.withValues(alpha: 0.07),
      )
      ..restore()
      ..drawPath(bogen, Paint()..color = _messing..style = PaintingStyle.stroke..strokeWidth = b * 0.03)
      ..drawPath(bogen, Paint()..color = _goldHell.withValues(alpha: 0.8)..style = PaintingStyle.stroke..strokeWidth = b * 0.008);
    // Der Tresen mit dem Schlitz für die Karten und einer Klingel.
    final tresen = Rect.fromLTRB(b * 0.03, h * 0.695, b * 0.97, h * 0.765);
    c
      ..drawRRect(RRect.fromRectAndRadius(tresen, Radius.circular(b * 0.012)), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_gold, _messing, Color(0xFF4A2E12)], stops: [0, 0.4, 1]).createShader(tresen))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: tresen.center, width: b * 0.36, height: h * 0.018), Radius.circular(b * 0.01)), Paint()..color = _nacht)
      ..drawArc(Rect.fromCenter(center: Offset(b * 0.79, tresen.top), width: b * 0.11, height: b * 0.1), math.pi, math.pi, true, Paint()..color = _goldHell)
      ..drawCircle(Offset(b * 0.79, tresen.top - b * 0.056), b * 0.012, Paint()..color = _messing);
    // Lampen an der untersten Dachkante und am Bogen.
    final schein = Paint()..color = _gold.withValues(alpha: 0.26), lampe = Paint()..color = _goldHell;
    void birne(Offset o) => c
      ..drawCircle(o, b * 0.026, schein)
      ..drawCircle(o, b * 0.0125, lampe);
    for (var i = 0; i < 13; i++) {
      birne(Offset(b * (0.045 + 0.91 * i / 12), h * 0.223));
    }
    for (var i = 0; i < 6; i++) {
      birne(Offset(b * 0.112, h * (0.29 + 0.075 * i)));
      birne(Offset(b * 0.888, h * (0.29 + 0.075 * i)));
    }
  }

  @override
  bool shouldRepaint(Kassenmaler alt) => alt.vorn != vorn;
}

/// Wer sich anstellt: neun Figuren mit eigenem Mantel und Hut. Noch nicht dabei sind sie nur ein Umriss.
class Figurmaler extends CustomPainter {
  const Figurmaler({required this.nr, required this.dabei});
  final int nr;
  final bool dabei;

  static const _maentel = [Color(0xFFD9482F), Color(0xFF6CC4B8), Color(0xFFFFCB5C), Color(0xFF7E8FD8), Color(0xFF8FBF8A), Color(0xFFE08FB0), Color(0xFFEDE3CF), Color(0xFFB07A4A), Color(0xFFA9A3B8)];
  static const _haut = [Color(0xFFE8C0A0), Color(0xFFB5815A), Color(0xFF7A5038), Color(0xFFF0CDB2), Color(0xFFC99470)];
  static const _breite = [1.0, 0.9, 1.08, 0.94, 1.02, 0.88, 1.06, 0.96, 1.0];
  static const _groesse = [1.0, 0.93, 0.97, 0.88, 1.0, 0.94, 0.9, 0.98, 0.95];

  @override
  void paint(Canvas c, Size s) {
    final i = nr % 9, h = s.height * _groesse[i], unten = s.height * 0.97, m = s.width / 2, k = h * 0.115, b = h * 0.19 * _breite[i];
    final kopf = Offset(m, unten - h * 0.78), schulter = unten - h * 0.64, saum = unten - h * 0.14;
    final koerper = Path()
      ..moveTo(m - b * 0.62, schulter + h * 0.03)
      ..quadraticBezierTo(m - b * 0.6, schulter, m - b * 0.2, schulter - h * 0.02)
      ..lineTo(m + b * 0.2, schulter - h * 0.02)
      ..quadraticBezierTo(m + b * 0.6, schulter, m + b * 0.62, schulter + h * 0.03)
      ..lineTo(m + b * 0.95, saum)
      ..lineTo(m - b * 0.95, saum)
      ..close();
    final beine = Path()
      ..addRRect(RRect.fromLTRBR(m - b * 0.5, saum - 2, m - b * 0.12, unten, const Radius.circular(2)))
      ..addRRect(RRect.fromLTRBR(m + b * 0.12, saum - 2, m + b * 0.5, unten, const Radius.circular(2)));
    final hut = _hut(i, kopf, k);
    if (!dabei) {
      final alles = verschneide(PathOperation.union, verschneide(PathOperation.union, verschneide(PathOperation.union, koerper, beine), Path()..addOval(Rect.fromCircle(center: kopf, radius: k))), hut);
      c
        ..drawPath(alles, Paint()..color = Colors.white.withValues(alpha: 0.07))
        ..drawPath(alles, Paint()..color = Colors.white.withValues(alpha: 0.42)..style = PaintingStyle.stroke..strokeWidth = 1.2);
      return;
    }
    final mantel = _maentel[i], dunkel = Color.lerp(mantel, Colors.black, 0.45)!;
    c
      ..drawOval(Rect.fromCenter(center: Offset(m, unten), width: b * 2.6, height: h * 0.05), Paint()..color = Colors.black.withValues(alpha: 0.4))
      ..drawPath(beine, Paint()..color = const Color(0xFF1C1218))
      ..drawPath(koerper, Paint()..shader = LinearGradient(colors: [Color.lerp(mantel, Colors.white, 0.18)!, mantel, dunkel], stops: const [0, 0.45, 1]).createShader(koerper.getBounds()))
      ..drawLine(Offset(m, schulter + h * 0.02), Offset(m, saum), Paint()..color = dunkel..strokeWidth = 1.2)
      ..drawCircle(kopf, k, Paint()..color = _haut[i % _haut.length])
      ..drawPath(Path()..addArc(Rect.fromCircle(center: kopf, radius: k), -math.pi * 0.42, math.pi * 0.84), Paint()..color = Colors.black.withValues(alpha: 0.12))
      ..drawPath(hut, Paint()..color = i.isEven ? dunkel : const Color(0xFF2B1B24));
    for (final x in [-0.34, 0.34]) {
      c.drawCircle(kopf + Offset(k * x, k * 0.12), k * 0.11, Paint()..color = const Color(0xFF20141A));
    }
    c.drawArc(Rect.fromCenter(center: kopf + Offset(0, k * 0.36), width: k * 0.7, height: k * 0.5), 0.35, math.pi - 0.7, false, Paint()..color = const Color(0xFF20141A)..style = PaintingStyle.stroke..strokeWidth = math.max(1, k * 0.11)..strokeCap = StrokeCap.round);
  }

  static Path _hut(int i, Offset o, double k) {
    Path krempe(double breite, double hoehe, double rund) => Path()
      ..addOval(Rect.fromCenter(center: o - Offset(0, k * 0.55), width: k * 2 * breite, height: k * 0.42))
      ..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(o.dx - k * 0.8, o.dy - k * (0.55 + hoehe), o.dx + k * 0.8, o.dy - k * 0.5), topLeft: Radius.circular(k * rund), topRight: Radius.circular(k * rund)));
    // Haare lassen das Gesicht frei; je größer [tief], desto weiter reichen sie an den Seiten herunter.
    Path haar(double tief) => verschneide(
      PathOperation.difference,
      verschneide(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: o - Offset(0, k * 0.1), radius: k * 1.16)), Path()..addRect(Rect.fromLTRB(o.dx - k * 2, o.dy + k * tief, o.dx + k * 2, o.dy + k * 2))),
      Path()..addOval(Rect.fromCenter(center: o + Offset(0, k * 0.42), width: k * 1.7, height: k * 1.9)),
    );
    return switch (i) {
      0 => krempe(1.55, 0.95, 0.3), // Schlapphut
      1 => verschneide(PathOperation.union, haar(0.1), Path()..addOval(Rect.fromCircle(center: o - Offset(0, k * 1.25), radius: k * 0.5))), // Dutt
      2 => krempe(1.25, 0.8, 0.8), // Melone
      3 => haar(0.95), // Locken
      4 => krempe(1.3, 1.6, 0.1), // Zylinder
      5 => Path()..addOval(Rect.fromCenter(center: o - Offset(k * 0.18, k * 0.72), width: k * 2.5, height: k * 0.95)), // Baskenmütze
      6 => haar(0.25),
      7 => krempe(1.7, 0.7, 0.5),
      _ => haar(0.6),
    };
  }

  @override
  bool shouldRepaint(Figurmaler alt) => alt.nr != nr || alt.dabei != dabei;
}

/// Die Bahnhofsuhr über der Frage nach der Zeit: zehn Minuten als Tortenstück, eine Stunde als volle Runde, der ganze
/// Abend mit Mond und Sternen.
class Uhrmaler extends CustomPainter {
  const Uhrmaler(this.zeit, {required this.an});
  final Zeit zeit;
  final bool an;

  @override
  void paint(Canvas c, Size s) {
    final r = s.shortestSide / 2 * 0.94, o = s.center(Offset.zero), abend = zeit == Zeit.abend, tinte = const Color(0xFF2B1B24);
    c
      ..drawCircle(o, r, Paint()..color = abend ? const Color(0xFF2B2F5E) : (an ? const Color(0xFFF7EFDD) : const Color(0xFFD9CFBC)))
      ..drawCircle(o, r, Paint()..color = an ? _gold : _messing..style = PaintingStyle.stroke..strokeWidth = r * 0.11);
    if (abend) {
      final mond = verschneide(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: o + Offset(-r * 0.05, 0), radius: r * 0.5)), Path()..addOval(Rect.fromCircle(center: o + Offset(r * 0.2, -r * 0.14), radius: r * 0.44)));
      c.drawPath(mond, Paint()..color = _goldHell);
      for (final (x, y, g) in const [(0.42, -0.42, 0.075), (0.56, 0.08, 0.05), (0.26, 0.5, 0.06), (-0.62, -0.36, 0.045)]) {
        c.drawCircle(o + Offset(r * x, r * y), r * g, Paint()..color = Colors.white);
      }
      return;
    }
    final stueck = Paint()..color = const Color(0xFFD9482F).withValues(alpha: an ? 0.95 : 0.6);
    if (zeit == Zeit.kurz) {
      c.drawArc(Rect.fromCircle(center: o, radius: r * 0.76), -math.pi / 2, math.pi / 3, true, stueck);
    } else {
      c.drawCircle(o, r * 0.62, stueck..style = PaintingStyle.stroke..strokeWidth = r * 0.24);
    }
    for (var i = 0; i < 12; i++) {
      final w = math.pi * i / 6;
      c.drawLine(o + Offset(math.cos(w), math.sin(w)) * r * 0.82, o + Offset(math.cos(w), math.sin(w)) * r * (i % 3 == 0 ? 0.66 : 0.74), Paint()..color = tinte..strokeWidth = r * (i % 3 == 0 ? 0.07 : 0.04));
    }
    void zeiger(double winkel, double lang, double dick) =>
        c.drawLine(o, o + Offset(math.sin(winkel), -math.cos(winkel)) * r * lang, Paint()..color = tinte..strokeWidth = r * dick..strokeCap = StrokeCap.round);
    zeiger(zeit == Zeit.kurz ? math.pi / 3 : 0, 0.64, 0.08);
    zeiger(-math.pi / 3, 0.42, 0.11);
    c.drawCircle(o, r * 0.09, Paint()..color = tinte);
  }

  @override
  bool shouldRepaint(Uhrmaler alt) => alt.zeit != zeit || alt.an != an;
}

const lustFarben = {Lust.egal: Color(0xFFEDE3CF), Lust.knobeln: Color(0xFF6CC4B8), Lust.erzaehlen: Color(0xFFFFCB5C), Lust.lachen: Color(0xFFF0806A), Lust.schleichen: Color(0xFF9AA6E6), Lust.lauschen: Color(0xFFA5CF9A)};

/// Eine Kartenrolle an der Wand. Vom gewählten Streifen hängt mehr herunter ([lang] von 0 bis 1).
class Rollenmaler extends CustomPainter {
  const Rollenmaler(this.lust, {required this.lang});
  final Lust lust;
  final double lang;

  @override
  void paint(Canvas c, Size s) {
    final farbe = lustFarben[lust]!, matt = Color.lerp(farbe, const Color(0xFF2B1B24), 0.42 * (1 - lang))!, dunkel = Color.lerp(matt, Colors.black, 0.3)!;
    final r = s.width * 0.24, o = Offset(s.width / 2, r + 3), b = s.width * 0.52;
    final unten = o.dy + (s.height - o.dy - 4) * (0.68 + 0.32 * lang);
    // Der Streifen mit Zacken unten und Lochreihen dazwischen.
    final streifen = Path()..moveTo(o.dx - b / 2, o.dy)..lineTo(o.dx - b / 2, unten);
    for (var i = 0; i < 5; i++) {
      streifen
        ..lineTo(o.dx - b / 2 + b * (i + 0.5) / 5, unten + 3.5)
        ..lineTo(o.dx - b / 2 + b * (i + 1) / 5, unten);
    }
    streifen
      ..lineTo(o.dx + b / 2, o.dy)
      ..close();
    c
      ..drawPath(streifen.shift(const Offset(2, 3)), Paint()..color = Colors.black.withValues(alpha: 0.35))
      ..drawPath(streifen, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [dunkel, matt], stops: const [0, 0.5]).createShader(streifen.getBounds()));
    // Die Rolle auf ihrem Messingstift.
    c
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: b * 1.02, height: r * 1.6), Radius.circular(r * 0.7)), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(matt, Colors.white, 0.3)!, matt, dunkel]).createShader(Rect.fromCenter(center: o, width: b, height: r * 1.6)))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: b * 1.42, height: r * 0.34), Radius.circular(r * 0.2)), Paint()..color = _messing);
  }

  @override
  bool shouldRepaint(Rollenmaler alt) => alt.lust != lust || alt.lang != lang;
}
