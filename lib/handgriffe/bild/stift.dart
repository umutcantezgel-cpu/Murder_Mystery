import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/mappe/material.dart' show MaterialZufall;

export '../../stil/mappe/material.dart' show MaterialZufall;

/// Mischt [a] zu [b].
Color misch(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// [f] heller (über 0) oder dunkler (unter 0).
Color ton(Color f, double t) => t >= 0 ? misch(f, const Color(0xFFFFFFFF), t) : misch(f, const Color(0xFF000000), -t);

/// Zeichnet Gegenstände von oben gesehen, das Licht kommt immer von links oben.
/// Alle Maße sind in Einheiten der Szene (etwa ein Hundertstel ihrer Kante).
class Stift {
  Stift(this.c, int samen, {this.farbe}) : z = MaterialZufall(samen);

  final Canvas c;
  final MaterialZufall z;

  /// Wunschfarbe der Beschreibung, sonst die übliche Farbe des Dings.
  final Color? farbe;

  Color wahl(Color sonst) => farbe ?? sonst;

  static const _licht = Alignment(-0.8, -1), _dunkel = Alignment(0.8, 1);

  /// Weicher Schlagschatten von [p], [h] ist die Höhe über dem Untergrund.
  void schatten(Path p, {double h = 0.5, double staerke = 0.5}) {
    c.drawPath(
      p.shift(Offset(h * 0.7, h)),
      Paint()
        ..color = Color.fromRGBO(8, 5, 4, staerke)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.2 + h * 0.5),
    );
  }

  /// Körper mit Licht von links oben und feiner Kante.
  void koerper(Path p, Color f, {double glanz = 0.16, double tief = 0.22, double kante = 0.14, double h = 0.5}) {
    if (h > 0) schatten(p, h: h);
    final b = p.getBounds();
    c.drawPath(
      p,
      Paint()..shader = LinearGradient(begin: _licht, end: _dunkel, colors: [ton(f, glanz), f, ton(f, -tief)], stops: const [0, 0.45, 1]).createShader(b),
    );
    if (kante > 0) {
      c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = kante
          ..shader = LinearGradient(begin: _licht, end: _dunkel, colors: [ton(f, 0.45), ton(f, -0.45)]).createShader(b),
      );
    }
  }

  /// Metall: mehrere Glanzbänder über dem Körper.
  void metall(Path p, Color f, {double h = 0.4, double kante = 0.12}) {
    if (h > 0) schatten(p, h: h);
    final b = p.getBounds();
    c.drawPath(
      p,
      Paint()
        ..shader = LinearGradient(
          begin: _licht,
          end: _dunkel,
          colors: [ton(f, 0.25), ton(f, 0.62), f, ton(f, -0.35), ton(f, 0.2), ton(f, -0.4)],
          stops: const [0, 0.18, 0.38, 0.62, 0.8, 1],
        ).createShader(b),
    );
    linie(p, ton(f, -0.6), kante);
  }

  /// Glas: fast durchsichtig, mit Glanzkante.
  void glas(Path p, Color f, {double h = 0.35, double dichte = 0.28}) {
    if (h > 0) schatten(p, h: h, staerke: 0.3);
    final b = p.getBounds();
    c.drawPath(
      p,
      Paint()
        ..shader = LinearGradient(
          begin: _licht,
          end: _dunkel,
          colors: [ton(f, 0.7).withValues(alpha: dichte + 0.3), f.withValues(alpha: dichte), ton(f, -0.3).withValues(alpha: dichte + 0.12)],
          stops: const [0, 0.5, 1],
        ).createShader(b),
    );
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.14
        ..shader = LinearGradient(begin: _licht, end: _dunkel, colors: [const Color(0xE6FFFFFF), ton(f, -0.2).withValues(alpha: 0.5)]).createShader(b),
    );
  }

  void linie(Path p, Color f, double breite, {bool rund = true}) => c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = breite
      ..strokeCap = rund ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = StrokeJoin.round
      ..color = f,
  );

  void strich(Offset a, Offset b, Color f, double breite) => c.drawLine(
    a,
    b,
    Paint()
      ..strokeWidth = breite
      ..strokeCap = StrokeCap.round
      ..color = f,
  );

  /// Schnur, Draht, Haar: eine Linie mit eigenem Schatten und Glanz.
  void strang(Path p, Color f, double breite, {double h = 0.3, bool glanz = true}) {
    c.drawPath(
      p.shift(Offset(h * 0.7, h)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = breite
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x66080504)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.1 + h * 0.3),
    );
    linie(p, ton(f, -0.35), breite);
    linie(p.shift(Offset(-breite * 0.12, -breite * 0.14)), f, breite * 0.66);
    if (glanz) linie(p.shift(Offset(-breite * 0.2, -breite * 0.24)), ton(f, 0.5).withValues(alpha: 0.7), breite * 0.2);
  }

  void kreis(Offset m, double r, Color f) => c.drawCircle(m, r, Paint()..color = f);

  /// Weicher Fleck ohne Rand.
  void hauch(Offset m, double r, Color f) => c.drawCircle(
    m,
    r,
    Paint()..shader = RadialGradient(colors: [f, f.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: m, radius: r)),
  );

  /// Körnung in [p]: [n] feine Punkte.
  void koernung(Path p, int n, Color hell, Color dunkel, {double r = 0.09}) {
    final b = p.getBounds();
    final a = <Offset>[], d = <Offset>[];
    for (var i = 0; i < n; i++) {
      final o = Offset(z.zwischen(b.left, b.right), z.zwischen(b.top, b.bottom));
      if (p.contains(o)) (i.isEven ? a : d).add(o);
    }
    final s = Paint()
      ..strokeWidth = r * 2
      ..strokeCap = StrokeCap.round;
    c.drawPoints(ui.PointMode.points, a, s..color = hell);
    c.drawPoints(ui.PointMode.points, d, s..color = dunkel);
  }

  /// Unruhiger Umriss um [m]: Fleck, Scherbe, Laub, Erdklumpen.
  Path klecks(Offset m, double rx, double ry, {int ecken = 14, double unruhe = 0.18, bool eckig = false}) {
    final o = [
      for (var i = 0; i < ecken; i++)
        () {
          final w = i / ecken * math.pi * 2, k = 1 + (z.naechste() * 2 - 1) * unruhe;
          return m + Offset(math.cos(w) * rx * k, math.sin(w) * ry * k);
        }(),
    ];
    if (eckig) return Path()..addPolygon(o, true);
    return weich(o);
  }

  /// Geschlossene weiche Kurve durch [o].
  static Path weich(List<Offset> o) {
    final n = o.length;
    Offset mitte(int i) => (o[i % n] + o[(i + 1) % n]) / 2;
    final a = mitte(n - 1), p = Path()..moveTo(a.dx, a.dy);
    for (var i = 0; i < n; i++) {
      final m = mitte(i);
      p.quadraticBezierTo(o[i].dx, o[i].dy, m.dx, m.dy);
    }
    return p..close();
  }

  /// Rechteck um die Mitte mit leicht welligen Rändern (Papier).
  Path blatt(double b, double h, {double wellig = 0.06, double r = 0.1}) {
    final p = <Offset>[];
    void seite(Offset a, Offset e) {
      for (var i = 0; i < 5; i++) {
        final t = i / 5;
        p.add(Offset.lerp(a, e, t)! + Offset((z.naechste() - 0.5) * wellig, (z.naechste() - 0.5) * wellig));
      }
    }

    final x = b / 2, y = h / 2;
    seite(Offset(-x, -y), Offset(x, -y));
    seite(Offset(x, -y), Offset(x, y));
    seite(Offset(x, y), Offset(-x, y));
    seite(Offset(-x, y), Offset(-x, -y));
    return Path()..addPolygon(p, true);
  }

  /// Papier mit Alterung und feinen Fasern.
  void papier(Path p, Color f, {double h = 0.25, int fasern = 60}) {
    schatten(p, h: h, staerke: 0.42);
    final b = p.getBounds();
    c.drawPath(p, Paint()..shader = LinearGradient(begin: _licht, end: _dunkel, colors: [ton(f, 0.3), f, ton(f, -0.12)]).createShader(b));
    c.save();
    c.clipPath(p);
    final s = Paint()..strokeWidth = 0.04;
    for (var i = 0; i < fasern; i++) {
      final o = Offset(z.zwischen(b.left, b.right), z.zwischen(b.top, b.bottom)), w = z.zwischen(0, math.pi);
      c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * z.zwischen(0.2, 0.9), s..color = i.isEven ? const Color(0x14503A20) : const Color(0x28FFFFFF));
    }
    for (var i = 0; i < 3; i++) {
      hauch(Offset(z.zwischen(b.left, b.right), z.zwischen(b.top, b.bottom)), z.zwischen(0.8, 2.6), const Color(0x1A8A5A20));
    }
    c.restore();
    linie(p, ton(f, -0.4).withValues(alpha: 0.5), 0.07);
  }

  /// Geschriebene Zeilen als Tintenzüge, ohne lesbare Buchstaben.
  void schrift(Rect r, int zeilen, Color f, {double breite = 0.13, bool gedruckt = false}) {
    final hoehe = r.height / zeilen;
    for (var i = 0; i < zeilen; i++) {
      final y = r.top + hoehe * (i + 0.62), ende = i == zeilen - 1 ? r.left + r.width * z.zwischen(0.35, 0.7) : r.right - z.zwischen(0, r.width * 0.12);
      var x = r.left;
      if (gedruckt) {
        while (x < ende) {
          final w = z.zwischen(0.5, 1.7);
          c.drawLine(Offset(x, y), Offset(math.min(x + w, ende), y), Paint()..strokeWidth = hoehe * 0.34..color = f.withValues(alpha: f.a * z.zwischen(0.55, 0.85)));
          x += w + 0.3;
        }
        continue;
      }
      final p = Path()..moveTo(x, y);
      while (x < ende) {
        final w = z.zwischen(0.16, 0.34), a = z.zwischen(-1, 1) * hoehe * (z.naechste() < 0.2 ? 0.55 : 0.24);
        p.quadraticBezierTo(x + w * 0.5, y + a, x + w, y + z.zwischen(-0.06, 0.06));
        x += w;
        if (z.naechste() < 0.13) {
          x += 0.4;
          p.moveTo(x, y);
        }
      }
      linie(p, f, breite);
    }
  }
}

Path kreisPfad(Offset m, double r) => Path()..addOval(Rect.fromCircle(center: m, radius: r));
Path ovalPfad(Offset m, double b, double h) => Path()..addOval(Rect.fromCenter(center: m, width: b, height: h));
Path eckPfad(Offset m, double b, double h, [double r = 0]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: b, height: h), Radius.circular(r)));
Path vieleck(List<Offset> o) => Path()..addPolygon(o, true);

/// Dreht [p] um [w] und verschiebt es nach [m].
Path gedreht(Path p, double w, [Offset m = Offset.zero]) => p.transform((Matrix4.translationValues(m.dx, m.dy, 0)..rotateZ(w)).storage);

/// Rastert, was [male] zeichnet, in ein Bild von [pixel] Größe.
ui.Image rastere(Size pixel, void Function(Canvas c) male) {
  final r = ui.PictureRecorder();
  male(Canvas(r));
  final p = r.endRecording(), b = p.toImageSync(math.max(1, pixel.width.ceil()), math.max(1, pixel.height.ceil()));
  p.dispose();
  return b;
}

/// Farbe aus sechs Ziffern der Beschreibung.
Color? farbeAus(String t) => t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;
