import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../hausstrom_spiel.dart';
import 'geraet.dart' show maleSchraube, maleText;
import 'stift.dart';
import 'stromgeraete.dart';

/// Oben oder rechts das aufgeschnittene Haus, darunter oder links der Sicherungskasten.
class Stromplan {
  Stromplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    final n = s.leitungen.length;
    if (hoch) {
      final unten = g.height * 0.795, rh = math.min(9.0, (unten - frei.top) * 0.485 / n);
      kasten = Rect.fromLTRB(0.8, unten - rh * n - 1.6, g.width - 0.8, unten);
      haus = Rect.fromLTRB(0.8, frei.top - 0.8, g.width - 0.8, kasten.top - 0.9);
    } else {
      final o = math.max(11.2, frei.top);
      kasten = Rect.fromLTRB(1.4, o, g.width * 0.395, math.min(g.height * 0.82, o + 11.0 * n + 1.6));
      haus = Rect.fromLTRB(kasten.right + 1.6, math.max(9.2, frei.top - 2), g.width - 10.2, g.height - 1.4);
    }
    // Die Zeilen des Kastens.
    final rh = (kasten.height - 1.6) / n;
    radius = math.min(rh * 0.4, hoch ? 3.5 : 3.8);
    schildbreite = hoch ? 13.6 : 13.2;
    for (var i = 0; i < n; i++) {
      final r = Rect.fromLTWH(kasten.left + 0.8, kasten.top + 0.8 + i * rh, kasten.width - 1.6, rh);
      zeilen.add(r);
      sicherungen.add(Offset(r.left + radius + 0.7, r.center.dy));
      haken.add(Rect.fromCenter(center: Offset(r.right - schildbreite / 2 - 0.3, r.center.dy), width: schildbreite, height: 3.3));
    }
    // Die Zimmer.
    final reihen = switch (n) {
      1 => const [1],
      2 => const [2],
      3 => const [1, 2],
      4 => const [2, 2],
      5 => const [2, 3],
      _ => [n ~/ 2, n - n ~/ 2],
    };
    final oben = haus.top + dach, h = (haus.bottom - oben) / reihen.length;
    var k = 0;
    for (final (z, m) in reihen.indexed) {
      final w = haus.width / m;
      for (var i = 0; i < m; i++, k++) {
        final r = Rect.fromLTWH(haus.left + i * w, oben + z * h, w, h);
        zellen.add(r);
        // Quer liegt unten der Schatten für die Meldungen, dort hängen die Schilder über den Zimmern.
        zimmer.add(Rect.fromLTRB(r.left + 0.4, r.top + (hoch ? 0.35 : 3.6), r.right - 0.4, r.bottom - (hoch ? 3.5 : 0.3)));
        balken.add(Rect.fromLTRB(r.left + 0.4, hoch ? r.bottom - 3.5 : r.top + 0.2, r.right - 0.4, hoch ? r.bottom - 0.1 : r.top + 3.6));
        daheim.add(Rect.fromCenter(center: balken.last.center, width: math.min(schildbreite, w - 1), height: 2.9));
      }
    }
  }

  static const dach = 3.6, teil = 0.4;

  final Size g;
  final HausstromSpiel s;
  final bool hoch;
  late final Rect kasten, haus;
  late final double radius, schildbreite;

  /// Je Leitung: die Zeile im Kasten, die Mitte der Sicherung, der Platz für das Schild.
  final zeilen = <Rect>[], haken = <Rect>[], sicherungen = <Offset>[];

  /// Je Zimmer: mit Wänden, nur das Innere, der Balken, und wo das Schild hängt, bis jemand es holt.
  final zellen = <Rect>[], zimmer = <Rect>[], balken = <Rect>[], daheim = <Rect>[];

  /// In welchem Zimmer steht, was an Leitung [l] hängt?
  int raum(Leitung l) => s.zimmer.indexOf(l.nr);

  /// Wo das Schild von [l] hingehört, so wie es gerade hängt.
  Rect platz(Leitung l) => s.traeger(l) == null ? daheim[raum(l)] : haken[s.traeger(l)!.nr];

  Rect zettel(int i) => Rect.fromLTRB(sicherungen[i].dx + radius + 1.1, zeilen[i].top + 0.35, haken[i].left - 0.5, zeilen[i].bottom - 0.35);
}

class Strommaler {
  Strommaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _himmel(c);
      _haus(c);
      _kasten(c);
    });
    for (final (i, r) in p.zimmer.indexed) {
      final z = stromzimmer[s.leitungen[s.zimmer[i]].geraet]!;
      final (o, u, q) = _mass(r);
      fest.add(
        rastere(r.size * dichte, (c) {
          c
            ..scale(dichte)
            ..clipRect(Offset.zero & r.size)
            ..translate(o.dx - r.left, o.dy - r.top)
            ..scale(u);
          z.fest(Stift(c, 21 + i), q);
        }),
      );
    }
  }

  final Stromplan p;
  final HausstromSpiel s;
  final double dichte;
  late final ui.Image grund;
  final fest = <ui.Image>[];

  void dispose() {
    grund.dispose();
    for (final b in fest) {
      b.dispose();
    }
  }

  /// Nullpunkt, Einheit und Rand eines Zimmers in dessen eigenem Maß.
  static (Offset, double, Rect) _mass(Rect r) {
    final u = math.min(r.width / 10.4, r.height / 11), o = Offset(r.center.dx, r.bottom - 1.1 * u);
    return (o, u, Rect.fromLTRB((r.left - o.dx) / u, (r.top - o.dy) / u, (r.right - o.dx) / u, (r.bottom - o.dy) / u));
  }

  static void bild(Canvas c, ui.Image i, Rect r, [Paint? f]) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), r, (f ?? Paint())..filterQuality = FilterQuality.medium);

  void _himmel(Canvas c) {
    final r = Offset.zero & p.g, s = Stift(c, 8);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF10182C), Color(0xFF1D2740), Color(0xFF1A1512)], const [0, 0.5, 1]));
    for (var i = 0; i < 60; i++) {
      s.kreis(Offset(s.z.zwischen(0, p.g.width), s.z.zwischen(0, p.haus.center.dy)), s.z.zwischen(0.06, 0.17), const Color(0x99FFF6DC));
    }
  }

  void _haus(Canvas c) {
    final s = Stift(c, 9), h = p.haus, o = h.top + Stromplan.dach, wand = Rect.fromLTRB(h.left, o - 0.3, h.right, h.bottom);
    // Schornstein, Dach mit Schnee, dann die Mauern.
    s
      ..koerper(_eck(h.left + h.width * 0.78, h.top - 1.2, h.left + h.width * 0.84, o), const Color(0xFF8A5A48), h: 0.3)
      ..koerper(_eck(h.left + h.width * 0.77, h.top - 1.7, h.left + h.width * 0.85, h.top - 1, 0.3), const Color(0xFFEAF0F8), h: 0, kante: 0)
      ..koerper(vieleck([Offset(h.left - 0.6, o), Offset(h.left + 5, h.top + 0.3), Offset(h.right - 5, h.top + 0.3), Offset(h.right + 0.6, o)]), const Color(0xFF6A3E34), h: 0.5);
    for (var y = h.top + 1.1; y < o - 0.2; y += 0.85) {
      final e = 5 * (1 - (y - h.top - 0.3) / (Stromplan.dach - 0.3));
      s.strich(Offset(h.left + e, y), Offset(h.right - e, y), const Color(0x592A1410), 0.1);
    }
    c.drawPath(
      Stift.weich([Offset(h.left + 3.6, h.top + 1.3), Offset(h.left + 5, h.top), Offset(h.center.dx, h.top - 0.3), Offset(h.right - 5, h.top), Offset(h.right - 3.6, h.top + 1.3), Offset(h.right - 9, h.top + 0.9), Offset(h.center.dx + 3, h.top + 1.4), Offset(h.center.dx - 6, h.top + 0.8), Offset(h.left + 9, h.top + 1.4)]),
      Paint()..color = const Color(0xFFEAF0F8),
    );
    s.koerper(Path()..addRect(wand), const Color(0xFF7D6152), h: 0.6, kante: 0.2);
    for (final (i, b) in p.balken.indexed) {
      // Zu jedem Zimmer ein Balken, an dem sein Schild hängt.
      c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0xFF6B4A34), Color(0xFF4A3122)]));
      s.strich(b.topLeft, b.topRight, const Color(0xFF9A7452), 0.18);
      for (var k = 0; k < 3; k++) {
        s.strich(Offset(b.left, b.top + 0.8 + k * 0.85), Offset(b.right, b.top + 0.9 + k * 0.8), const Color(0x33200F08), 0.1);
      }
      s
        ..linie(_eck(p.daheim[i].left, p.daheim[i].top, p.daheim[i].right, p.daheim[i].bottom, 0.5), const Color(0x59180C06), 0.14)
        ..kreis(p.daheim[i].center, 0.22, const Color(0xFFB9A27A));
    }
  }

  void _kasten(Canvas c) {
    final s = Stift(c, 10), k = p.kasten;
    s
      ..koerper(_eck(k.left, k.top, k.right, k.bottom, 0.8), const Color(0xFF4E5F58), h: 0.8, kante: 0.2)
      ..koerper(_eck(k.left + 0.5, k.top + 0.5, k.right - 0.5, k.bottom - 0.5, 0.5), const Color(0xFF3C4A45), h: 0, kante: 0.1);
    for (final (i, l) in this.s.leitungen.indexed) {
      final z = p.zeilen[i], m = p.sicherungen[i], r = p.radius;
      if (i > 0) s.strich(z.topLeft + const Offset(0.4, 0), z.topRight - const Offset(0.4, 0), const Color(0x661A2420), 0.14);
      // Der Sockel aus Porzellan mit dem Gewinde darin.
      s
        ..koerper(_eck(m.dx - r - 0.4, m.dy - r - 0.3, m.dx + r + 0.4, m.dy + r + 0.3, 1), const Color(0xFFE6DFCE), h: 0.4, glanz: 0.3)
        ..metall(kreisPfad(m, r * 0.86), const Color(0xFFC08A34), h: 0)
        ..kreis(m, r * 0.7, const Color(0xFF1A1310));
      for (final q in const [0.62, 0.5, 0.38]) {
        s.linie(kreisPfad(m + Offset(0, (0.7 - q) * 0.5), r * q), Color.fromRGBO(192, 138, 52, 0.5 * q), 0.13);
      }
      s.kreis(m, r * 0.2, const Color(0xFF8A7A5A));
      for (final d in const [Offset(-1, -1), Offset(1, 1)]) {
        maleSchraube(s, m + Offset(d.dx * (r + 0.05), d.dy * (r - 0.05)), 0.32);
      }
      // Der Zettel daneben, mit einer sehr alten Handschrift.
      final q = p.zettel(i), f = s.z.zwischen(-0.012, 0.012);
      c
        ..save()
        ..translate(q.center.dx, q.center.dy)
        ..rotate(f);
      s.papier(_eck(-q.width / 2, -q.height / 2, q.width / 2, q.height / 2, 0.2), const Color(0xFFF1E6C6), h: 0.2, fasern: 24);
      _passend(c, l.zettel, q.size, const Color(0xFF33241A));
      c.restore();
      final h = p.haken[i];
      s
        ..linie(_eck(h.left, h.top, h.right, h.bottom, 0.5), const Color(0x801A2420), 0.16)
        ..kreis(h.center, 0.26, const Color(0xFFB9A27A));
    }
  }

  /// So groß wie möglich, damit alles auf den Zettel passt.
  static void _passend(Canvas c, String t, Size platz, Color f) {
    final p = TextPainter(
      text: TextSpan(text: t, style: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, height: 0.98, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    );
    double hoch(double h, double breite) => (p..layout(maxWidth: breite / h * 30)).height * h / 30;
    var h = 3.1, b = platz.width - 2.2;
    while (h > 1.5 && hoch(h, b) > platz.height - 0.4) {
      h -= 0.1;
    }
    // Die Zeilen sollen etwa gleich lang sein.
    final voll = hoch(h, b);
    while (b > 6 && hoch(h, b - 0.5) <= voll + 0.01 && p.maxIntrinsicWidth * h / 30 > b - 0.5) {
      b -= 0.5;
    }
    p.dispose();
    maleText(c, t, Offset.zero, h, f, breite: b, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeile: 0.98);
  }

  static final _nachts = Paint()..colorFilter = const ColorFilter.mode(nachtblau, BlendMode.modulate);

  void zimmer(Canvas c, int i, double t) {
    final l = s.leitungen[s.zimmer[i]], r = p.zimmer[i], an = l.hell.clamp(0.0, 1.0);
    final (o, u, q) = _mass(r);
    if (an < 0.995) bild(c, fest[i], r, _nachts);
    if (an > 0.005) bild(c, fest[i], r, Paint()..color = Color.fromRGBO(0, 0, 0, an));
    c
      ..save()
      ..clipRect(r)
      ..translate(o.dx, o.dy)
      ..scale(u);
    stromzimmer[l.geraet]!.lebt(Strombild(c, q, an, t + i * 0.7, l.lage == Dreh.draussen || l.lage == Dreh.fort ? l.seitAus : 0));
    c.restore();
    // Das Zimmer, in dem es gerade dunkel wurde, fällt auf.
    if (l.lage == Dreh.draussen && l.seitAus < 2.4) {
      final k = 1 - l.seitAus / 2.4;
      c.drawRect(
        r.deflate(0.2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = Color.fromRGBO(255, 226, 150, 0.95 * k * (0.6 + 0.4 * math.sin(l.seitAus * 14))),
      );
    }
  }

  /// Ein Schild aus Emaille. [fest] heißt: Hier gehört es hin.
  static void schild(Canvas c, Rect r, String name, {double fest = 0, double hebt = 0, double dreh = 0, double glueht = 0}) {
    final s = Stift(c, 6), q = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height), p = _eck(q.left, q.top, q.right, q.bottom, 0.55);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(dreh)
      ..scale(1 + 0.12 * hebt);
    if (glueht > 0) {
      c.drawPath(
        _eck(q.left - 0.6, q.top - 0.6, q.right + 0.6, q.bottom + 0.6, 1),
        Paint()..color = Color.fromRGBO(255, 214, 120, 0.75 * glueht),
      );
    }
    c.drawPath(p.shift(Offset(0.25 + 0.5 * hebt, 0.35 + 0.9 * hebt)), Paint()..color = const Color(0x66000000));
    s
      ..koerper(p, Color.lerp(const Color(0xFF274C7A), const Color(0xFF1F6A4E), fest)!, h: 0, glanz: 0.25, kante: 0)
      ..linie(_eck(q.left + 0.28, q.top + 0.28, q.right - 0.28, q.bottom - 0.28, 0.36), const Color(0xFFF4F1E6), 0.2);
    final w = r.width - 1.5;
    var h = 1.72;
    final m = TextPainter(
      text: TextSpan(text: name, style: const TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    h = math.min(h, w / m.width * 30);
    m.dispose();
    maleText(c, name, Offset.zero, h, const Color(0xFFFFFDF4), dick: FontWeight.w700, zeile: 1.1);
    c.restore();
  }

  /// Die Kappe einer Sicherung. Je weiter sie heraus ist, desto näher kommt sie.
  void sicherung(Canvas c, int i, {bool gefasst = false}) {
    final l = s.leitungen[i], weg = l.lage == Dreh.fort ? ((l.seitAus - 0.7) / 0.6).clamp(0.0, 1.0) : 0.0;
    // Die letzte verschwindet in der Tasche.
    if (weg >= 1) return;
    if (weg > 0) c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, 1 - weg));
    _kappe(c, i, l, weg, gefasst);
    if (weg > 0) c.restore();
  }

  void _kappe(Canvas c, int i, Leitung l, double weg, bool gefasst) {
    final r = p.radius * 0.94, k = l.dreh, heraus = l.lage == Dreh.draussen || l.lage == Dreh.fort ? (l.seitAus * 5).clamp(0.0, 1.0) : (l.lage == Dreh.zurueck ? ((k - 0.7) / 0.3).clamp(0.0, 1.0) : 0.0);
    final o = p.sicherungen[i] + Offset(0.55 * p.radius * heraus, -0.35 * k - 0.42 * p.radius * heraus + 5 * weg * weg), g = 1 + 0.16 * k + 0.1 * heraus;
    c
      ..drawCircle(o + Offset(0.3 + 0.9 * k, 0.4 + 1.3 * k), r * g, Paint()..color = Color.fromRGBO(0, 0, 0, 0.45 - 0.16 * k))
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    if (heraus > 0) c.drawCircle(const Offset(0.2, 0.55), r * 0.8, Paint()..color = const Color(0xFFB9832E));
    final f = Rect.fromCircle(center: Offset.zero, radius: r);
    c.drawCircle(Offset.zero, r, Paint()..shader = const RadialGradient(center: Alignment(-0.45, -0.55), radius: 1.1, colors: [Color(0xFFFFFDF6), Color(0xFFEDE6D6), Color(0xFFB3A78E)], stops: [0, 0.5, 1]).createShader(f));
    c.save();
    c.rotate(-k * HausstromSpiel.ganz);
    for (var j = 0; j < 14; j++) {
      final d = Offset.fromDirection(j * math.pi / 7);
      c.drawLine(
        d * r * 0.72,
        d * r * 0.97,
        Paint()
          ..strokeWidth = 0.24
          ..strokeCap = StrokeCap.round
          ..color = const Color(0x8C6A5E48),
      );
    }
    // Ein Punkt am Rand, damit man sieht, wie sie sich dreht.
    c.drawCircle(Offset(0, -r * 0.82), r * 0.1, Paint()..color = const Color(0xFFB5402E));
    c.restore();
    c
      ..drawCircle(Offset.zero, r * 0.62, Paint()..color = const Color(0x40584A34))
      ..drawCircle(const Offset(-0.05, -0.08), r * 0.6, Paint()..color = const Color(0xFFF4EEE0))
      ..drawCircle(Offset.zero, r * 0.36, Paint()..color = const Color(0xFF8A6A2C))
      ..drawCircle(Offset.zero, r * 0.29, Paint()..color = Color.lerp(const Color(0xFF3A3430), farben[i % farben.length], l.hell.clamp(0.0, 1.0))!)
      ..drawCircle(Offset(-r * 0.1, -r * 0.12), r * 0.08, Paint()..color = const Color(0xCCFFFFFF));
    if (gefasst) {
      c.drawCircle(
        Offset.zero,
        r + 0.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.35
          ..color = const Color(0xE6FFE09A),
      );
    }
    c.restore();
  }

  static const farben = [Color(0xFFE86A4A), Color(0xFFE8C04A), Color(0xFF5AA8D8), Color(0xFF6AC07A), Color(0xFFC08AD8), Color(0xFFE89AB0)];

  /// Ein Pfeil links herum: So geht es auf.
  void pfeil(Canvas c, int i, double t, double staerke) {
    if (staerke < 0.02) return;
    final m = p.sicherungen[i], r = p.radius + 0.9, von = -math.pi * 0.1 - (t * 1.4) % (math.pi * 2), f = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.55
      ..strokeCap = StrokeCap.round
      ..color = Color.fromRGBO(255, 220, 140, 0.95 * staerke);
    c.drawArc(Rect.fromCircle(center: m, radius: r), von, 1.7, false, f);
    final e = m + Offset.fromDirection(von, r), d = Offset.fromDirection(von - math.pi / 2);
    c.drawPath(vieleck([e + d * 1.3, e + Offset.fromDirection(von) * 0.9 - d * 0.2, e - Offset.fromDirection(von) * 0.9 - d * 0.2]), Paint()..color = f.color);
  }
}

Path _eck(double l, double o, double r, double u, [double rund = 0]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(l, o, r, u), Radius.circular(rund)));
