import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import 'geraet.dart';
import 'stift.dart';

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Hinter der Theke: oben die Platte mit den Geräten, darunter im Halbdunkel die Leiste.
class Steckplan {
  Steckplan(Rect frei, this.g, List<String> bilder) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      platte = frei.top + (frei.height * 0.42).clamp(38.0, 56.0);
      leiste = Rect.fromCenter(center: Offset(g.width / 2, platte + (g.height * 0.79 - platte) * 0.72), width: math.min(g.width * 0.88, 58), height: 11);
      zettel = Rect.fromLTWH(g.width * 0.88 - 17, frei.top + 9.6, 17, 14.6);
    } else {
      platte = g.height * 0.5;
      leiste = Rect.fromCenter(center: Offset(g.width * 0.655, g.height * 0.87), width: 54, height: 10);
      zettel = Rect.fromLTWH(g.width * 0.06, frei.top + 0.8, 17.6, 14.5);
    }
    // Was auf der Platte steht, verteilt sich nach seiner Breite. Die Lichterkette hängt darüber.
    final stehend = [for (final b in bilder) if (b != 'kette') b];
    final links = hoch ? 0.0 : g.width * 0.31, rechts = g.width - (hoch ? 0 : 9), breit = stehend.fold(0.0, (a, b) => a + gross(b).width);
    final eng = math.min(hoch ? 1.0 : (platte - 5) / 26, (rechts - links - 3) / breit), luft = (rechts - links - breit * eng) / (stehend.length + 1);
    var x = links + luft;
    for (final b in bilder) {
      if (b == 'kette') {
        ort.add(hoch ? Rect.fromLTRB(0, frei.top - 1, g.width, frei.top + 6) : Rect.fromLTRB(g.width * 0.42, -0.6, g.width, 4.4));
        continue;
      }
      final s = gross(b) * eng;
      ort.add(Rect.fromLTWH(x, platte - s.height, s.width, s.height));
      x += s.width + luft;
    }
    anfang = [for (final (i, b) in bilder.indexed) Offset(b == 'kette' ? g.width - 4.6 : ort[i].center.dx, b == 'kette' ? ort[i].bottom : platte + 4.6)];
  }

  static Size gross(String b) => switch (b) {
    'teekocher' => const Size(12.6, 25),
    'kaffee' => const Size(13, 20),
    'handy' => const Size(6, 10.6),
    'verstaerker' => const Size(17, 16.5),
    _ => const Size(12, 14),
  };

  final Size g;
  late final bool hoch;

  /// Wo die Oberkante der Theke liegt.
  late final double platte;
  late final Rect leiste, zettel;

  /// Wo jedes Gerät steht und wo sein Kabel hinter der Theke hervorkommt.
  final ort = <Rect>[];
  late final List<Offset> anfang;

  Offset dose(int d) => Offset(leiste.left + leiste.width * 0.135 + d * leiste.width * 0.205, leiste.center.dy);
  double get weite => leiste.width * 0.205;

  /// So weit hängt ein Stecker herunter, den niemand braucht.
  double haengt(int i) => anfang[i].dy < platte ? (hoch ? 12.9 + platte + 4.6 - anfang[i].dy : 9) : (hoch ? 9.5 + 3.4 * (i % 2) : 2.2 + 1.6 * (i % 2));

  /// So breit darf eine Meldung quer sein.
  static double teil(Size g) => 0.36;
}

/// Ein Kabel, das wirklich hängt: viele kleine Stücke, jedes so lang wie das andere.
class Kabel {
  Kabel(Offset a, double lang) : _p = [for (var i = 0; i < _n; i++) a + Offset(0, lang * i / (_n - 1))], _alt = [for (var i = 0; i < _n; i++) a + Offset(0, lang * i / (_n - 1))], laenge = lang;

  static const _n = 13;
  final List<Offset> _p, _alt;
  double laenge;

  Offset get ende => _p.last;

  /// In welche Richtung das letzte Stück zeigt.
  double get winkel => (_p[_n - 1] - _p[_n - 3]).direction - math.pi / 2;

  /// Ein Schritt: [a] hält fest, [b] auch, wenn es da ist. Sonst schwingt das Ende frei.
  void schritt(double dt, Offset a, Offset? b, double ruhe) {
    final soll = b == null ? ruhe : math.max(ruhe, (b - a).distance * 1.1 + 1.5);
    laenge += (soll - laenge) * (1 - math.exp(-dt * (soll > laenge ? 30 : 5)));
    final h = math.min(dt, 0.034);
    for (var i = 1; i < _n; i++) {
      final v = (_p[i] - _alt[i]) * 0.965;
      _alt[i] = _p[i];
      _p[i] += v + Offset(0, 190 * h * h * (i == _n - 1 ? 1.4 : 1));
    }
    final stueck = laenge / (_n - 1);
    for (var k = 0; k < 14; k++) {
      _p[0] = a;
      if (b != null) _p[_n - 1] = b;
      for (var i = 0; i < _n - 1; i++) {
        final d = _p[i + 1] - _p[i], l = d.distance;
        if (l < 1e-6) continue;
        final z = d * ((l - stueck) / l);
        final wa = i == 0 ? 0.0 : (i + 1 == _n - 1 ? (b == null ? 0.7 : 1.0) : 0.5), wb = 1 - wa;
        _p[i] += z * wa;
        _p[i + 1] -= z * (i + 1 == _n - 1 && b != null ? 0 : wb);
      }
    }
    _p[0] = a;
    if (b != null) _p[_n - 1] = b;
  }

  Path get weg {
    final w = Path()..moveTo(_p[0].dx, _p[0].dy);
    for (var i = 1; i < _n - 1; i++) {
      final m = i == _n - 2 ? _p[i + 1] : (_p[i] + _p[i + 1]) / 2;
      w.quadraticBezierTo(_p[i].dx, _p[i].dy, m.dx, m.dy);
    }
    return w;
  }
}

abstract final class Steckmaler {
  static const messing = Color(0xFFC79A4B), stahl = Color(0xFFB9BEC4);

  /// Jedes Kabel hat seine Farbe, damit man es wiederfindet.
  static Color farbe(String bild) => switch (bild) {
    'teekocher' => const Color(0xFF8E9298),
    'kaffee' => const Color(0xFFB5483C),
    'handy' => const Color(0xFFE9E6DE),
    'verstaerker' => const Color(0xFFE0A93A),
    'kette' => const Color(0xFF3F8A5C),
    _ => const Color(0xFF5A7FB0),
  };

  // --------------------------------------------------------------- Der Raum

  static void raum(Canvas c, Steckplan p, {required String schild}) {
    final g = p.g, s = Stift(c, 3105), alles = Offset.zero & g;
    // Kacheln hinter der Theke.
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, p.platte), const [Color(0xFF3B4A4C), Color(0xFF56666A)]));
    const kw = 7.6, kh = 3.9;
    for (var y = 0, j = 0; y * kh < p.platte; y++, j++) {
      for (var x = -1; x * kw < g.width; x++) {
        final r = Rect.fromLTWH(x * kw + (j.isOdd ? kw / 2 : 0) + 0.12, y * kh + 0.12, kw - 0.24, kh - 0.24), f = misch(const Color(0xFF4E6264), const Color(0xFF6C8080), s.z.zwischen(0, 1));
        c
          ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.4)), Paint()..color = f)
          ..drawLine(r.topLeft + const Offset(0.4, 0.3), r.topRight + const Offset(-0.4, 0.3), Paint()
            ..strokeWidth = 0.16
            ..color = const Color(0x33FFFFFF));
      }
    }
    final licht = Offset(g.width * 0.55, p.platte * 0.1);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(licht, g.longestSide * 0.62, const [Color(0x44FFE1A6), Color(0x00FFE1A6), Color(0x66060A10)], const [0, 0.45, 1]));
    // Darunter: Bretter im Halbdunkel.
    final unten = Rect.fromLTRB(0, p.platte, g.width, g.height);
    c.drawRect(unten, Paint()..color = const Color(0xFF2A2019));
    for (var x = 0.0; x < g.width; x += 9.5) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(x + 0.1, p.platte, x + 9.4, g.height)), const Color(0xFF4A3626), h: 0);
    }
    c.drawRect(unten, Paint()..shader = ui.Gradient.linear(Offset(0, p.platte), Offset(0, p.platte + 16), const [Color(0xCC0C0806), Color(0x220C0806)]));
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2, p.platte, g.width + 2, p.platte + 3.6)), const Color(0xFF8A5E38), h: 1.6);
    c.drawRect(Rect.fromLTRB(0, p.platte, g.width, p.platte + 0.5), Paint()..color = const Color(0x55FFE2B0));
    // Löcher, durch die die Kabel kommen.
    for (final a in p.anfang) {
      if (a.dy > p.platte) s.koerper(ovalPfad(a - const Offset(0, 0.4), 2.6, 1.3), const Color(0xFF15100C), h: 0);
    }
    _leiste(c, s, p, schild);
  }

  static void _leiste(Canvas c, Stift s, Steckplan p, String schild) {
    final r = p.leiste, hell = const Color(0xFFE9E2D0);
    s.koerper(eckPfad(r.center, r.width, r.height, 2.2), hell, h: 1.4, glanz: 0.3);
    s.linie(eckPfad(r.center, r.width - 1.6, r.height - 1.6, 1.6), ton(hell, -0.16), 0.2);
    for (var d = 0; d < 4; d++) {
      final m = p.dose(d), q = math.min(4.3, r.height * 0.41);
      s.koerper(kreisPfad(m, q), ton(hell, -0.06), h: 0, kante: 0.2);
      c.drawCircle(m, q * 0.8, Paint()..shader = ui.Gradient.radial(m - Offset(0, q * 0.3), q, [ton(hell, -0.34), ton(hell, -0.16)]));
      for (final x in const [-1.0, 1.0]) {
        s.kreis(m + Offset(x * q * 0.4, 0), q * 0.14, const Color(0xFF17130F));
      }
      for (final y in const [-1.0, 1.0]) {
        s.metall(eckPfad(m + Offset(0, y * q * 0.72), q * 0.34, q * 0.22, 0.1), stahl, h: 0.1);
      }
    }
    // Tims Oma hat sie mit Weihnachtsklebeband geflickt.
    for (final x in [p.dose(0).dx + p.weite / 2, p.dose(2).dx + p.weite / 2]) {
      final b = eckPfad(Offset(x, r.center.dy), p.weite * 0.2, r.height + 0.7);
      s.koerper(b, const Color(0xFF2F7A4A), h: 0.3, glanz: 0.3);
      for (var y = r.top + 0.6; y < r.bottom; y += 2.3) {
        final o = Offset(x + (((y - r.top) / 2.3).round().isEven ? -0.4 : 0.4), y + 0.4);
        s.c.drawPath(vieleck([for (var i = 0; i < 10; i++) o + Offset.fromDirection(i * math.pi / 5 - math.pi / 2, i.isEven ? 0.62 : 0.26)]), Paint()..color = const Color(0xFFF4D27A));
      }
    }
    final o = Offset(r.right - r.width * 0.075, r.center.dy);
    s.koerper(eckPfad(o - const Offset(0, 1), 3, 4.6, 0.5), const Color(0xFF7E2A22), h: 0.3, glanz: 0.4);
    // Quer ist darunter kein Platz, da steht es an der Theke.
    maleText(c, schild, p.hoch ? Offset(r.center.dx, r.bottom + 2.2) : Offset((p.ort[0].center.dx + p.ort[1].center.dx) / 2, p.platte + 1.8), 1.9, const Color(0xCCEFE4CC), schrift: MSchriftFamilie.ui);
  }

  // -------------------------------------------------------------- Die Geräte

  /// Was sich an einem Gerät nicht bewegt.
  static void geraet(Canvas c, String bild, Rect r, String watt) {
    final s = Stift(c, 3110 + bild.length), b = r.width, h = r.height, m = r.center;
    switch (bild) {
      case 'teekocher':
        s.metall(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(r.left + b * 0.06, r.top + h * 0.2, r.right - b * 0.06, r.bottom - h * 0.09), topLeft: const Radius.circular(1.4), topRight: const Radius.circular(1.4))), const Color(0xFFC2C6CC), h: 1);
        s.koerper(eckPfad(Offset(m.dx, r.bottom - h * 0.05), b, h * 0.1, 0.8), const Color(0xFF2A2A2E), h: 0.6);
        s.metall(Path()
          ..moveTo(r.left + b * 0.08, r.top + h * 0.21)
          ..quadraticBezierTo(m.dx, r.top + h * 0.03, r.right - b * 0.08, r.top + h * 0.21)
          ..close(), const Color(0xFFD2D6DA), h: 0.4);
        s.koerper(kreisPfad(Offset(m.dx, r.top + h * 0.075), 1.3), const Color(0xFF26262A), h: 0.4);
        for (final x in [r.left + b * 0.02, r.right - b * 0.02]) {
          s.koerper(eckPfad(Offset(x, r.top + h * 0.36), 1.5, 5, 0.7), const Color(0xFF26262A), h: 0.5);
        }
        // Das Röhrchen, an dem man sieht, wie viel noch da ist.
        s.glas(eckPfad(Offset(r.left + b * 0.27, r.top + h * 0.5), 1.2, h * 0.36, 0.5), const Color(0xFFBFE0E8));
        s.metall(eckPfad(Offset(m.dx + b * 0.12, r.bottom - h * 0.26), 2.6, 1.8, 0.4), messing, h: 0.6);
        s.koerper(eckPfad(Offset(m.dx + b * 0.12, r.bottom - h * 0.33), 1.1, 2.6, 0.4), const Color(0xFF1E1E22), h: 0.5);
        s.metall(eckPfad(Offset(m.dx + b * 0.12, r.bottom - h * 0.2), 1.1, 1.8, 0.2), messing, h: 0.3);
      case 'kaffee':
        s.koerper(eckPfad(Offset(m.dx, r.bottom - 1.2), b, 2.4, 0.7), const Color(0xFF7E2F28), h: 0.6);
        s.koerper(eckPfad(Offset(r.left + b * 0.16, m.dy + 0.6), b * 0.32, h * 0.92, 0.9), const Color(0xFF9A3B32), h: 0.8);
        s.koerper(Path()
          ..moveTo(r.left, r.top + 0.8)
          ..lineTo(r.right - 0.4, r.top + 0.8)
          ..lineTo(r.right - 1.6, r.top + h * 0.38)
          ..lineTo(r.left + b * 0.3, r.top + h * 0.38)
          ..lineTo(r.left, r.top + h * 0.3)
          ..close(), const Color(0xFFB04A3E), h: 0.9);
        s.koerper(eckPfad(Offset(m.dx, r.top + 0.7), b * 0.98, 1.4, 0.6), const Color(0xFF2A2226), h: 0.3);
        // Die Kanne. Was darin steht, kommt später dazu.
        s.glas(_kanne(r), const Color(0xFFD9E6EA), dichte: 0.3);
        s.linie(Path()
          ..moveTo(r.right - b * 0.09, r.top + h * 0.54)
          ..quadraticBezierTo(r.right + b * 0.1, r.top + h * 0.62, r.right - b * 0.08, r.top + h * 0.8), const Color(0xFF221C20), 1);
        s.koerper(eckPfad(Offset(m.dx + b * 0.15, r.top + h * 0.475), b * 0.5, 1, 0.3), const Color(0xFF221C20), h: 0.2);
      case 'handy':
        s.koerper(eckPfad(m, b, h, 1), const Color(0xFF23262E), h: 0.8, glanz: 0.35);
        c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.6), const Radius.circular(0.6)), Paint()..color = const Color(0xFF0C0E14));
        s.linie(Path()
          ..moveTo(r.left + 1.4, r.top + 1.6)
          ..lineTo(r.left + 3, r.top + 3.4)
          ..lineTo(r.left + 2.2, r.top + 5), const Color(0x55FFFFFF), 0.12);
      case 'verstaerker':
        maleHolz(s, eckPfad(m, b, h, 1), const Color(0xFF6A4128), h: 1);
        final tuch = Rect.fromLTRB(r.left + 1.2, r.top + h * 0.3, r.right - 1.2, r.bottom - 1.2);
        s.koerper(eckPfad(tuch.center, tuch.width, tuch.height, 0.5), const Color(0xFF3B352F), h: 0, glanz: 0.1);
        c
          ..save()
          ..clipRect(tuch);
        for (var x = tuch.left - tuch.height; x < tuch.right; x += 0.62) {
          c
            ..drawLine(Offset(x, tuch.top), Offset(x + tuch.height, tuch.bottom), Paint()
              ..strokeWidth = 0.13
              ..color = const Color(0x55D8B878))
            ..drawLine(Offset(x + tuch.height, tuch.top), Offset(x, tuch.bottom), Paint()
              ..strokeWidth = 0.13
              ..color = const Color(0x44000000));
        }
        c.restore();
        maleBlech(s, eckPfad(Offset(m.dx, r.top + h * 0.16), b - 2, h * 0.2, 0.3), messing, h: 0.2);
        for (var i = 0; i < 3; i++) {
          maleKnauf(s, Offset(r.right - 2.6 - i * 2.5, r.top + h * 0.16), 0.95);
        }
        s.koerper(eckPfad(Offset(m.dx, r.top - 0.3), b * 0.4, 1.1, 0.5), const Color(0xFF241C18), h: 0.4);
      case 'kette':
        c.drawPath(_schnur(r), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.34
          ..color = const Color(0xFF1F4A30));
      default:
        s.koerper(eckPfad(m, b, h, 1.4), const Color(0xFF5A7FB0), h: 0.8);
    }
    // Das Typenschild.
    final o = switch (bild) {
      'kette' => Offset(r.right - 8.6, r.bottom + 0.4),
      'handy' => Offset(m.dx, r.bottom + 1.8),
      'teekocher' => Offset(m.dx + b * 0.14, r.top + h * 0.34),
      'kaffee' => Offset(m.dx + b * 0.1, r.top + h * 0.2),
      _ => Offset(m.dx, r.bottom - 3.4),
    };
    final w = 1.7 * watt.length * 0.62 + 1.4;
    s.koerper(eckPfad(o, w, 2.7, 0.3), const Color(0xFFF1E8D2), h: 0.3, glanz: 0.1);
    maleText(c, watt, o, 1.7, const Color(0xFF2A2320));
  }

  static Path _kanne(Rect r) {
    final b = r.width, h = r.height, l = r.left + b * 0.36, x = r.right - b * 0.08;
    return Path()
      ..moveTo(l + 0.8, r.top + h * 0.5)
      ..lineTo(x - 0.8, r.top + h * 0.5)
      ..quadraticBezierTo(x + 1, r.top + h * 0.72, x - 0.4, r.bottom - 2.6)
      ..lineTo(l + 0.4, r.bottom - 2.6)
      ..quadraticBezierTo(l - 1, r.top + h * 0.72, l + 0.8, r.top + h * 0.5)
      ..close();
  }

  static Path _schnur(Rect r) {
    final w = Path()..moveTo(r.left - 2, r.top), breit = r.width - 2.6;
    const n = 4;
    for (var i = 0; i < n; i++) {
      final a = r.left - 2 + breit * i / n, b = r.left - 2 + breit * (i + 1) / n;
      w.quadraticBezierTo((a + b) / 2, r.bottom + 2.6, b, i == n - 1 ? r.bottom : r.top + 0.6);
    }
    return w;
  }

  static const _bunt = [Color(0xFFFF6B5A), Color(0xFFFFD35A), Color(0xFF6BE08A), Color(0xFF6BB8FF), Color(0xFFFF9AE0)];

  /// Was sich an einem Gerät regt. [an]: null bis eins, [seit]: wie lange es schon läuft.
  static void laeuft(Canvas c, String bild, Rect r, double an, double seit, double t) {
    final b = r.width, h = r.height, m = r.center;
    Paint glut(Color f, double a) => Paint()..color = f.withValues(alpha: (f.a * a).clamp(0, 1));
    void schein(Offset o, double w, Color f, double a) => a <= 0.01 ? null : c.drawCircle(o, w, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(o, w, [f.withValues(alpha: a), f.withValues(alpha: 0)]));
    switch (bild) {
      case 'teekocher':
        final rohr = Rect.fromCenter(center: Offset(r.left + b * 0.27, r.top + h * 0.5), width: 0.8, height: h * 0.33), y = rohr.top + rohr.height * (0.36 + 0.03 * an * _s(t, 1.7));
        c.drawRect(Rect.fromLTRB(rohr.left, y, rohr.right, rohr.bottom), Paint()..color = const Color(0xAAC98A3E));
        final o = Offset(m.dx + b * 0.3, r.bottom - h * 0.05);
        c.drawCircle(o, 0.55, glut(const Color(0xFFFF9A3A), 0.25 + 0.75 * an));
        schein(o, 3, const Color(0xFFFF9A3A), 0.6 * an);
        // Der Deckel klappert ein wenig, und oben steigt es warm auf.
        for (var i = 0; i < 3; i++) {
          final u = (t * 0.32 + i / 3) % 1;
          c.drawPath(
            Path()
              ..moveTo(m.dx + (i - 1) * 1.6, r.top + 0.6 - u * 5)
              ..quadraticBezierTo(m.dx + (i - 1) * 1.6 + 1.2 * _s(t, 0.6, i / 3), r.top - 1.2 - u * 5, m.dx + (i - 1) * 2, r.top - 3 - u * 6),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 0.7 + u
              ..color = Color.fromRGBO(255, 255, 255, 0.22 * an * math.sin(u * math.pi)),
          );
        }
      case 'kaffee':
        final voll = (seit / 7).clamp(0.0, 1.0) * 0.72, kanne = _kanne(r), q = kanne.getBounds(), y = q.bottom - q.height * voll;
        if (voll > 0.01) {
          c
            ..save()
            ..clipPath(kanne)
            ..drawRect(Rect.fromLTRB(q.left, y, q.right, q.bottom), Paint()..color = const Color(0xE63A2015))
            ..drawRect(Rect.fromLTRB(q.left, y, q.right, y + 0.5), Paint()..color = const Color(0x88A8703E))
            ..restore();
        }
        if (an > 0.5) {
          final u = (t * 2.4) % 1, von = r.top + h * 0.5;
          c.drawOval(Rect.fromCenter(center: Offset(q.center.dx, von + (y - von) * u * u), width: 0.5, height: 0.9), Paint()..color = const Color(0xFF3A2015));
        }
        final o = Offset(r.left + b * 0.16, r.bottom - 4);
        c.drawCircle(o, 0.6, glut(const Color(0xFFFF5A3A), 0.25 + 0.75 * an));
        schein(o, 3.2, const Color(0xFFFF6A3A), 0.6 * an);
      case 'handy':
        if (an < 0.02) return;
        final z = r.deflate(0.6);
        c.drawRRect(RRect.fromRectAndRadius(z, const Radius.circular(0.6)), Paint()..shader = ui.Gradient.linear(z.topLeft, z.bottomRight, [glut(const Color(0xFF3C6AA8), an).color, glut(const Color(0xFF1C2E54), an).color]));
        // Ein Akku, ganz unten rot.
        final a = Rect.fromCenter(center: m, width: 2.4, height: 4.4);
        c
          ..drawRRect(RRect.fromRectAndRadius(a, const Radius.circular(0.4)), Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.28
            ..color = Color.fromRGBO(255, 255, 255, 0.9 * an))
          ..drawRect(Rect.fromLTWH(a.left + 0.7, a.top - 0.7, 1, 0.5), Paint()..color = Color.fromRGBO(255, 255, 255, 0.9 * an))
          ..drawRect(Rect.fromLTRB(a.left + 0.35, a.bottom - 0.4 - (0.5 + 1.4 * ((t * 0.7) % 1)), a.right - 0.35, a.bottom - 0.35), glut(const Color(0xFFFF7A5A), an));
        schein(m, 9, const Color(0xFF6BA8FF), 0.4 * an);
      case 'verstaerker':
        final o = Offset(r.left + 4.4, r.top + h * 0.16);
        c
          ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 4.6, height: 2.6), const Radius.circular(0.3)), Paint()..color = misch(const Color(0xFF2A2418), const Color(0xFFFFE3A0), an))
          ..drawLine(o + const Offset(0, 1.1), o + const Offset(0, 1.1) + Offset.fromDirection(-math.pi / 2 - 0.9 + an * (1.1 + 0.4 * _s(t, 2.1) + 0.3 * _s(t, 3.7)), 2.1), Paint()
            ..strokeWidth = 0.2
            ..color = const Color(0xFFB23A2A));
        schein(o, 5, const Color(0xFFFFD98A), 0.4 * an);
        // Das Tuch bebt.
        for (var i = 0; i < 3; i++) {
          final u = (t * 1.5 + i / 3) % 1;
          c.drawOval(Rect.fromCenter(center: Offset(m.dx, r.top + h * 0.62), width: 3 + b * 0.8 * u, height: 2 + h * 0.5 * u), Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.35
            ..color = Color.fromRGBO(255, 214, 140, 0.34 * an * (1 - u)));
        }
      case 'kette':
        for (final (i, x) in _schnur(r).computeMetrics().expand((x) => [for (var d = 2.6; d < x.length - 13; d += 4.6) x.getTangentForOffset(d)!.position]).indexed) {
          final f = _bunt[i % _bunt.length], a = an * (0.72 + 0.28 * _s(t, 0.7, i * 0.37));
          c.drawOval(Rect.fromCenter(center: x + const Offset(0, 0.9), width: 1.3, height: 1.9), Paint()..color = misch(ton(f, -0.55), f, a));
          schein(x + const Offset(0, 0.9), 4.2, f, 0.55 * a);
        }
      default:
        schein(m, b, const Color(0xFFFFE0A0), 0.3 * an);
    }
  }

  // ------------------------------------------------------------ Die Stecker

  /// Ein Stecker, der hängt oder in der Hand liegt. [o] ist, wo das Kabel hineingeht.
  static void stecker(Canvas c, Offset o, double winkel, Color f, {bool hebt = false}) {
    final s = Stift(c, 3140);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(hebt ? 1.12 : 1);
    for (final x in const [-1.15, 1.15]) {
      s.metall(eckPfad(Offset(x, 7.6), 0.72, 3, 0.3), stahl, h: 0.2);
    }
    s
      ..koerper(Path()
        ..moveTo(-0.8, 0)
        ..lineTo(0.8, 0)
        ..quadraticBezierTo(2.9, 1.2, 2.9, 4)
        ..lineTo(2.9, 5.6)
        ..lineTo(-2.9, 5.6)
        ..lineTo(-2.9, 4)
        ..quadraticBezierTo(-2.9, 1.2, -0.8, 0)
        ..close(), f, h: hebt ? 1.6 : 0.8, glanz: 0.35)
      ..koerper(eckPfad(const Offset(0, 5.9), 6.6, 1.1, 0.4), ton(f, -0.14), h: 0.2)
      ..linie(Path()
        ..moveTo(-1.3, 2.4)
        ..lineTo(-1.3, 4.6)
        ..moveTo(0, 2.2)
        ..lineTo(0, 4.6)
        ..moveTo(1.3, 2.4)
        ..lineTo(1.3, 4.6), ton(f, -0.3), 0.24);
    c.restore();
  }

  /// Ein Stecker, der in der Leiste steckt, von hinten gesehen.
  static void gesteckt(Canvas c, Offset m, Color f, double gross) {
    final s = Stift(c, 3141);
    s
      ..koerper(kreisPfad(m, gross), f, h: 1, glanz: 0.35)
      ..linie(kreisPfad(m, gross * 0.78), ton(f, -0.2), 0.2)
      ..koerper(eckPfad(m - Offset(0, gross * 0.3), gross * 0.7, gross * 1.3, gross * 0.3), ton(f, -0.08), h: 0.5, glanz: 0.3);
  }

  static void kabel(Canvas c, Path w, Color f) {
    for (final (o, b, x) in [(const Offset(0.4, 0.7), 1.1, const Color(0x55000000)), (Offset.zero, 1.05, ton(f, -0.45)), (Offset.zero, 0.8, f), (const Offset(-0.12, -0.16), 0.22, const Color(0x66FFFFFF))]) {
      c.drawPath(o == Offset.zero ? w : w.shift(o), Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = b
        ..color = x);
    }
  }

  // ---------------------------------------------------------------- Der Rest

  /// Der Zettel mit der Rechnung. Er rechnet mit, was gerade steckt, oder lässt die Summe offen ([mitSumme]).
  static void rechnung(Canvas c, Rect r, List<int> watt, int grenze, {bool mitSumme = true}) {
    final s = Stift(c, 3150), summe = watt.fold(0, (a, b) => a + b);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(-0.035)
      ..translate(-r.center.dx, -r.center.dy);
    s.papier(Path()..addRect(r), const Color(0xFFF5ECD4), h: 0.6);
    s.koerper(eckPfad(Offset(r.center.dx, r.top + 0.2), 5, 1.7), const Color(0x99E8D9A0), h: 0.1);
    final zeile = math.min(2.7, (r.height - 3.2) / 5.1);
    void rechts(String t, double y, {Color f = const Color(0xFF39414E)}) {
      final p = TextPainter(
        text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: zeile * 1.12, height: 1, fontWeight: FontWeight.w700, color: f)),
        textDirection: TextDirection.ltr,
      )..layout();
      p
        ..paint(c, Offset(r.right - 2.4 - p.width, y))
        ..dispose();
    }

    var y = r.top + 1.6;
    for (final (i, w) in watt.take(4).indexed) {
      rechts(i == 0 ? '$w' : '+ $w', y);
      y += zeile;
    }
    if (watt.length > 1) {
      final zu = summe > grenze;
      c.drawLine(Offset(r.left + 2.6, y + 0.1), Offset(r.right - 2, y + 0.1), Paint()
        ..strokeWidth = 0.22
        ..color = const Color(0xFF39414E));
      rechts(mitSumme ? '$summe' : '?', y + 0.5, f: !mitSumme ? const Color(0xFF39414E) : zu ? const Color(0xFFC0452F) : const Color(0xFF2F6A46));
      if (zu && mitSumme) {
        c.drawOval(Rect.fromCenter(center: Offset(r.right - 5.6, y + 0.5 + zeile * 0.55), width: 10, height: zeile * 1.5), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.24
          ..color = const Color(0xFFC0452F));
      }
    }
    c.restore();
  }

  /// Wie warm die Leiste ist: Erst glimmt es zwischen den Dosen, dann wird das Klebeband braun.
  static void hitze(Canvas c, Steckplan p, double w, double braun) {
    final r = p.leiste;
    if (braun > 0.01) {
      final o = Offset(p.dose(1).dx + p.weite / 2, r.center.dy);
      for (final x in [p.dose(0).dx + p.weite / 2, p.dose(2).dx + p.weite / 2]) {
        c.drawPath(eckPfad(Offset(x, r.center.dy), p.weite * 0.2, r.height + 0.7), Paint()..color = Color.fromRGBO(74, 42, 18, 0.85 * braun));
      }
      c.drawOval(Rect.fromCenter(center: o, width: r.width * 0.5, height: r.height * 1.1), Paint()..shader = ui.Gradient.radial(o, r.width * 0.26, [Color.fromRGBO(40, 22, 10, 0.8 * braun), const Color(0x00281608)]));
    }
    final a = ((w - 0.45) / 0.55).clamp(0.0, 1.0);
    if (a <= 0.01) return;
    c.drawRect(r.inflate(14), Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(r.center, r.width * 0.6, [Color.fromRGBO(255, 120, 40, 0.55 * a), const Color(0x00FF7828)], null, TileMode.clamp, (Matrix4.translationValues(r.center.dx, r.center.dy, 0)..multiply(Matrix4.diagonal3Values(1, 0.42, 1))..multiply(Matrix4.translationValues(-r.center.dx, -r.center.dy, 0))).storage));
  }

  /// Elf Funken. Tim hat sie gezählt.
  static void funken(Canvas c, Offset o, double u) {
    if (u < 0 || u > 1.5) return;
    final z = MaterialZufall(3160);
    for (var i = 0; i < 11; i++) {
      final ab = i * 0.045, v = Offset(z.zwischen(-24, 24), z.zwischen(-40, -14)), leb = z.zwischen(0.6, 1.0), x = u - ab;
      if (x < 0 || x > leb) continue;
      Offset wo(double x) => o + v * x + Offset(0, 46 * x * x);
      final a = 1 - x / leb;
      c
        ..drawLine(wo(math.max(0, x - 0.05)), wo(x), Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.5 * a + 0.15
          ..color = Color.fromRGBO(255, 226, 150, a))
        ..drawCircle(wo(x), 1.6 * a, Paint()
          ..blendMode = BlendMode.plus
          ..color = Color.fromRGBO(255, 170, 60, 0.35 * a));
    }
    if (u < 0.22) {
      c.drawCircle(o, 34, Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(o, 34, [Color.fromRGBO(255, 246, 214, 0.9 * (1 - u / 0.22)), const Color(0x00FFF6D6)]));
    }
  }
}
