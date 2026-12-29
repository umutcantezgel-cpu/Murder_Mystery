import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import 'noten.dart';
import 'spielwerk.dart';
import 'vorstellung.dart';

const _papier = Color(0xFFF1E5C8), _linie = Color(0x337A5414), _tinte = Color(0xFF2A1B12), _rot = Color(0xFFB4281C), _messing = Color(0xFFDFAE4C);

/// Die Papierwalze über den Tasten: Löcher laufen herunter, unten warten die Tasten.
/// Alles auf einer Fläche, damit jeder Finger irgendwo in seiner Bahn treffen darf.
class Walze extends StatelessWidget {
  const Walze({super.key, required this.v, required this.uhr, required this.beschriftung, required this.name, this.hinweis});
  final Vorstellung v;

  /// Meldet jedes Bild.
  final Listenable uhr;

  /// Was auf den Tasten steht, leer ohne Tastatur.
  final List<String> beschriftung;

  /// Wie das Klavier vorgelesen wird.
  final String name;

  /// Was bei den ersten Noten dabeisteht, je Bahn.
  final String Function(int bahn)? hinweis;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final n = v.stufe.bahnen;
          final finger = <int, int>{};
          int bahn(Offset o) => (o.dx / box.maxWidth * n).floor().clamp(0, n - 1);
          return Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => v.druecke(finger[e.pointer] = bahn(e.localPosition)),
            onPointerUp: (e) => _weg(finger, e.pointer),
            onPointerCancel: (e) => _weg(finger, e.pointer),
            child: Semantics(
              label: name,
              hint: hinweis?.call(v.werk?.naechster?.bahn ?? 0),
              child: RepaintBoundary(child: CustomPaint(size: box.biggest, painter: _Maler(v, uhr, beschriftung, hinweis, MediaQuery.textScalerOf(context).scale(1)))),
            ),
          );
        },
      );

  void _weg(Map<int, int> finger, int p) {
    if (finger.remove(p) case final b?) v.lasse(b);
  }
}

class _Maler extends CustomPainter {
  _Maler(this.v, Listenable uhr, this.beschriftung, this.hinweis, this.schrift) : super(repaint: uhr);
  final Vorstellung v;
  final List<String> beschriftung;
  final String Function(int)? hinweis;
  final double schrift;

  static final Paint _f = Paint()..isAntiAlias = true;
  static Paint _voll(Color c) => _f
    ..shader = null
    ..style = PaintingStyle.fill
    ..color = c;

  @override
  void paint(Canvas c, Size g) {
    final n = v.stufe.bahnen, w = g.width / n, taste = math.min(118.0, g.height * 0.3), y0 = g.height - taste, w0 = v.werk;
    c.clipRect(Offset.zero & g);
    c.drawRect(Rect.fromLTWH(0, 0, g.width, y0), _voll(_papier));
    // Ränder der Walze: Transportlöcher.
    final weg = w0 == null ? 0.0 : w0.pos;
    final je = w0 == null ? 60.0 : y0 * 0.42 / (w0.partie.blatt.tempo / 60);
    for (var i = 1; i < n; i++) {
      c.drawRect(Rect.fromLTWH(i * w - 0.7, 0, 1.4, y0), _voll(_linie));
    }
    if (w0 != null) _noten(c, w0, w, y0, je, weg);
    // Der Schatten der Messingleiste.
    c.drawRect(Rect.fromLTWH(0, y0 - 7, g.width, 7), _voll(_messing));
    c.drawRect(Rect.fromLTWH(0, y0 - 7, g.width, 1.6), _voll(const Color(0xFFFFEFC2)));
    c.drawRect(Rect.fromLTWH(0, y0 - 1.6, g.width, 1.6), _voll(const Color(0xFF7A5414)));
    _tasten(c, n, w, y0, taste);
    // Oben kommt das Papier aus dem Dunkel.
    c.drawRect(
        Rect.fromLTWH(0, 0, g.width, y0 * 0.2),
        _f
          ..style = PaintingStyle.fill
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF140806).withValues(alpha: 0.75), const Color(0x00140806)]).createShader(Rect.fromLTWH(0, 0, g.width, y0 * 0.2)));
    _f.shader = null;
    if (hinweis != null && w0 != null && w0.treffer < 4) _hinweis(c, g, w0, y0);
  }

  /// Ein Zettel über den Noten, bis die ersten vier sitzen.
  void _hinweis(Canvas c, Size g, Spielwerk s, double y0) {
    if (s.naechster case final n?) {
      final t = TextPainter(
          text: TextSpan(text: hinweis!(n.bahn), style: TextStyle(fontFamily: MRohSchrift.text, fontSize: math.min(21, y0 * 0.08) * schrift.clamp(1.0, 1.4), height: 1.2, fontWeight: FontWeight.w700, color: const Color(0xFFF7E9CF))),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr)
        ..layout(maxWidth: math.min(g.width - 44, 320));
      final r = Rect.fromCenter(center: Offset(g.width / 2, y0 * 0.3), width: t.width + 28, height: t.height + 18);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), _voll(const Color(0xF02A1B12)));
      t.paint(c, r.topLeft + const Offset(14, 9));
      t.dispose();
    }
  }

  void _noten(Canvas c, Spielwerk s, double w, double y0, double je, double pos) {
    final p = s.partie, takt = p.blatt.takt, linie = y0 - 7;
    double y(double schlag) => linie - (schlag - pos) * je;
    // Taktstriche.
    for (var t = (math.max(0, pos - 1) / takt).floor() * takt; t <= p.laenge + 0.01; t += takt) {
      final yy = y(t);
      if (yy < -4) break;
      c.drawRect(Rect.fromLTWH(0, yy - 0.8, w * v.stufe.bahnen, 1.6), _voll(_linie));
    }
    // Wo Stille sein soll, ist das Papier dunkel.
    for (final (a, b) in p.szene.pausen) {
      final unten = y(p.musik(a) + 0.35), oben = y(p.musik(b) - 0.35);
      if (unten < 0 || oben > y0) continue;
      final r = Rect.fromLTRB(0, oben, w * v.stufe.bahnen, math.min(unten, linie));
      c.drawRect(r, _voll(const Color(0xD92A1B12)));
      // Eine Fermate.
      final m = r.center, k = _f
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _messing;
      c.drawArc(Rect.fromCenter(center: m + const Offset(0, 8), width: 44, height: 40), math.pi, math.pi, false, k);
      c.drawCircle(m + const Offset(0, 4), 4, _voll(_messing));
    }
    for (var i = math.max(0, s.stelle - 1); i < p.griffe.length; i++) {
      final griff = p.griffe[i];
      final haelt = identical(s.haelt, griff);
      if (i < s.stelle && !haelt) continue;
      final yy = y(griff.schlag);
      if (yy < -30) break;
      final x = (griff.bahn + 0.5) * w, b = math.min(w * 0.56, 78.0), naechster = i == s.stelle;
      if (griff.halten > 0) {
        // Ein Wirbel: ein langes gezacktes Loch.
        final oben = y(griff.schlag + griff.halten), unten = haelt ? linie : yy;
        final weg = Path()..moveTo(x - b * 0.3, unten);
        var links = true;
        for (var h = unten; h > oben; h -= 9) {
          weg.lineTo(x + (links ? -b * 0.36 : -b * 0.24), h);
          links = !links;
        }
        weg.lineTo(x, oben - 8);
        for (var h = oben; h < unten; h += 9) {
          weg.lineTo(x + (links ? b * 0.36 : b * 0.24), h);
          links = !links;
        }
        c.drawPath(weg..close(), _voll(haelt ? _rot : _tinte));
      }
      if (haelt) continue;
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, yy), width: b, height: 21), const Radius.circular(10.5));
      if (griff.akzent != null) {
        _stern(c, Offset(x, yy), b * 0.44, _rot);
        _stern(c, Offset(x, yy), b * 0.24, _messing);
      } else {
        c.drawRRect(r, _voll(naechster && (s.kurbel == null ? s.steht : pos >= griff.schlag - 0.001) ? _rot : _tinte));
        c.drawRRect(r.deflate(5), _voll(const Color(0x33F1E5C8)));
      }
    }
  }

  void _stern(Canvas c, Offset m, double r, Color f) {
    final p = Path();
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8 - math.pi / 2, l = i.isEven ? r : r * 0.66;
      final o = m + Offset(math.cos(a) * l, math.sin(a) * l);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    c.drawPath(p..close(), _voll(f));
  }

  void _tasten(Canvas c, int n, double w, double y0, double h) {
    c.drawRect(Rect.fromLTWH(0, y0, w * n, h), _voll(const Color(0xFF0E0605)));
    for (var i = 0; i < n; i++) {
      final unten = v.gedrueckt.contains(i), last = v.letzte[i], her = last == null ? 9.0 : v.zeit - last.$1, tief = unten ? 5.0 : 0.0;
      final r = RRect.fromRectAndCorners(Rect.fromLTWH(i * w + 2, y0 + 1, w - 4, h - 12 + tief), bottomLeft: const Radius.circular(8), bottomRight: const Radius.circular(8));
      // Die Vorderkante der Taste, dann ihre Fläche.
      c.drawRRect(r.shift(const Offset(0, 7)), _voll(const Color(0xFFB9A67E)));
      c.drawRRect(r, _voll(unten ? const Color(0xFFE6D8B4) : const Color(0xFFFBF5E4)));
      // Der Film wartet auf diese Taste: Sie glüht, bis jemand sie drückt.
      if (v.werk case final s? when s.steht && s.kurbel == null && s.brand == 0 && s.naechster?.bahn == i) {
        c.drawRRect(r, _voll(_messing.withValues(alpha: (s.wartet * 2).clamp(0.0, 1.0) * (0.42 + 0.26 * math.sin(v.zeit * 6)))));
      }
      if (last != null && her < 0.42) {
        final a = 1 - her / 0.42, farbe = switch (last.$2) { Guete.glatt => _messing, Guete.gut => const Color(0xFF7FB07A), Guete.holprig => const Color(0xFFB9A67E), Guete.daneben => _rot };
        c.drawRRect(r, _voll(farbe.withValues(alpha: 0.62 * a)));
        if (last.$2 == Guete.glatt) {
          // Ein Ring steigt aus der Taste.
          c.drawCircle(
              Offset((i + 0.5) * w, y0 - 3),
              14 + her * 90,
              _f
                ..style = PaintingStyle.stroke
                ..strokeWidth = 4 * a
                ..color = _messing.withValues(alpha: a));
        }
      }
      if (i < beschriftung.length && beschriftung[i].isNotEmpty) {
        final t = TextPainter(text: TextSpan(text: beschriftung[i], style: TextStyle(fontFamily: MRohSchrift.text, fontSize: math.min(24, w * 0.26), fontWeight: FontWeight.w700, color: const Color(0xFF6B5C4C))), textDirection: TextDirection.ltr)..layout();
        t.paint(c, Offset((i + 0.5) * w - t.width / 2, y0 + h - 22 - t.height + tief));
      }
    }
    // Schwarze Tasten dazwischen, damit es ein Klavier ist.
    for (var i = 1; i < n; i++) {
      final b = math.min(w * 0.26, 34.0), r = RRect.fromRectAndCorners(Rect.fromLTWH(i * w - b / 2, y0 + 1, b, h * 0.46), bottomLeft: const Radius.circular(4), bottomRight: const Radius.circular(4));
      c.drawRRect(r, _voll(const Color(0xFF150C09)));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i * w - b / 2 + 3, y0 + 1, b - 6, h * 0.4), const Radius.circular(3)), _voll(const Color(0xFF2E1D16)));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => alt.v != v || alt.beschriftung != beschriftung;
}

/// Kleines Notenbild für ein Blatt auf dem Pult: die ersten Takte der Melodie als Punkte.
class Notenbild extends CustomPainter {
  const Notenbild(this.blatt, this.farbe);
  final Blatt blatt;
  final Color farbe;

  @override
  void paint(Canvas c, Size g) {
    final p = Paint()
      ..color = farbe.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    final zeilen = g.height > 60 ? 2 : 1, h = g.height / zeilen;
    for (var z = 0; z < zeilen; z++) {
      final mitte = z * h + h * 0.55, stufe = math.min(5.0, h * 0.1);
      for (var i = -2; i <= 2; i++) {
        c.drawLine(Offset(0, mitte + i * stufe * 2), Offset(g.width, mitte + i * stufe * 2), p);
      }
      final weite = blatt.takt * (g.width / 46).floor().clamp(2, 4), ab = z * weite;
      final toene = blatt.rechts.where((t) => t.schlag >= ab && t.schlag < ab + weite);
      for (final t in toene) {
        final x = 8 + (t.schlag - ab) / weite * (g.width - 14), y = (mitte - (t.midi - 71) * stufe * 0.58).clamp(z * h + 3.0, z * h + h - 2);
        final k = Paint()..color = farbe;
        c.save();
        c.translate(x, y);
        c.rotate(-0.35);
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: stufe * 2.5, height: stufe * 1.8), k);
        c.restore();
        final auf = t.midi < 71;
        c.drawLine(Offset(x + (auf ? stufe * 1.1 : -stufe * 1.1), y), Offset(x + (auf ? stufe * 1.1 : -stufe * 1.1), y + (auf ? -1 : 1) * stufe * 5.4), k..strokeWidth = 1.3);
      }
    }
  }

  @override
  bool shouldRepaint(Notenbild alt) => alt.blatt != blatt || alt.farbe != farbe;
}
