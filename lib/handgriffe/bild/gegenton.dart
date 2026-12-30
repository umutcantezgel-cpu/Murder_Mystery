import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../gegenton_spiel.dart';
import 'geraet.dart' show maleText;
import 'stift.dart';

/// Oben die beiden Spuren, die einander an einer Linie gegenüberstehen, darunter, was übrig bleibt, und der Kasten mit Knopf und Regler.
class Gegenplan {
  Gegenplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final oben = frei.top + 0.8, unten = g.height * 0.795, h = unten - oben;
      ohr = Rect.fromLTWH(2, oben, g.width - 4, h * 0.235);
      band = Rect.fromLTWH(2, ohr.bottom, g.width - 4, ohr.height);
      rest = Rect.fromLTWH(2, band.bottom + 1.6, g.width - 4, h * 0.27);
      kasten = Rect.fromLTRB(2, rest.bottom + 1.8, g.width - 2, unten);
      knopf = Offset(kasten.left + math.min(9, kasten.height * 0.52), kasten.center.dy);
      regler = Rect.fromCenter(center: Offset((knopf.dx + kasten.right) / 2 + 2.6, kasten.center.dy + 0.6), width: kasten.right - knopf.dx - 18.5, height: 6);
    } else {
      final oben = math.max(11.2, frei.top - 4), unten = g.height * 0.8, h = unten - oben, breit = g.width * 0.66;
      ohr = Rect.fromLTWH(3, oben, breit, h * 0.31);
      band = Rect.fromLTWH(3, ohr.bottom, breit, ohr.height);
      rest = Rect.fromLTWH(3, band.bottom + 1.2, breit, h * 0.38 - 1.2);
      kasten = Rect.fromLTRB(rest.right + 2, oben, g.width - (g.width > 118 ? 11 : 9), unten);
      knopf = Offset(kasten.center.dx, kasten.top + kasten.height * 0.33);
      regler = Rect.fromCenter(center: Offset(kasten.center.dx, kasten.top + kasten.height * 0.78), width: kasten.width - 12, height: 6);
    }
    knopfR = hoch ? math.min(5.4, kasten.height * 0.34) : math.min(kasten.width * 0.24, kasten.height * 0.2);
  }

  static const teil = 0.62;

  final Size g;
  final GegentonSpiel s;
  final bool hoch;

  /// Was die Ohren gehört haben, was vom Band kam, was übrig bleibt.
  late final Rect ohr, band, rest, kasten, regler;
  late final Offset knopf;
  late final double knopfR;

  /// Ein Hundertstel des Streifens in Einheiten.
  double get k => ohr.width / 100;
  double zuX(double x) => ohr.left + x * k;
  double vonX(double x) => (x - ohr.left) / k;

  /// Der Griff am Regler.
  double get griff => regler.left + regler.width * (s.laut - GegentonSpiel.leise) / (GegentonSpiel.voll - GegentonSpiel.leise);
  double wert(double x) => GegentonSpiel.leise + (x - regler.left) / regler.width * (GegentonSpiel.voll - GegentonSpiel.leise);

  /// Die beiden Pfeile, mit denen die Spur auch schrittweise geht.
  Rect pfeil(bool rechts) => Rect.fromCenter(center: Offset(rechts ? band.right - 3 : band.left + 3, band.bottom - 3.2), width: 5.4, height: 5.4);
}

class Gegenmaler {
  Gegenmaler(this.p, this.s, {required this.dichte, required String oben, required String unten, required String uebrig}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _wand(c, oben, unten, uebrig);
    });
  }

  final Gegenplan p;
  final GegentonSpiel s;
  final double dichte;
  late final ui.Image grund;

  static const gold = Color(0xFFF2B65A), blau = Color(0xFF6FB3D6), rest = Color(0xFFFFF0CF);

  void dispose() => grund.dispose();

  void _wand(Canvas c, String oben, String unten, String uebrig) {
    final r = Offset.zero & p.g, st = Stift(c, 23), z = st.z;
    c.drawRect(r, Paint()..color = const Color(0xFF2B2A33));
    // Eine Mauer im Halbdunkel, von unten rechts ein wenig Feuerschein.
    var y = -1.0, reihe = 0;
    while (y < r.height) {
      final h = z.zwischen(6.4, 8.2);
      for (var x = reihe.isEven ? -4.0 : -9.0; x < r.width;) {
        final b = z.zwischen(9, 15), q = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 0.25, y + 0.25, b - 0.5, h - 0.5), const Radius.circular(0.9)));
        st.koerper(q, misch(const Color(0xFF3C3A44), const Color(0xFF4B454A), z.zwischen(0, 1)), h: 0.2, glanz: 0.05, tief: 0.22, kante: 0.1);
        x += b;
      }
      y += h;
      reihe++;
    }
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.width * 0.9, r.height * 0.95), r.longestSide * 0.8, const [Color(0x5CE88A38), Color(0x24A84E20), Color(0x00000000)], const [0, 0.45, 1]))
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.7, const [Color(0x40000000), Color(0xB3000000)]));
    for (final (q, f) in [(Rect.fromLTRB(p.ohr.left, p.ohr.top, p.ohr.right, p.band.bottom), const Color(0xFF14161E)), (p.rest, const Color(0xFF1B1717))]) {
      final rr = RRect.fromRectAndRadius(q, const Radius.circular(1.2));
      st.schatten(Path()..addRRect(rr), h: 0.7, staerke: 0.7);
      c
        ..drawRRect(rr.inflate(0.4), Paint()..color = const Color(0xFF6B5638))
        ..drawRRect(rr, Paint()..color = f)
        ..drawRRect(rr, Paint()..shader = ui.Gradient.linear(q.topCenter, q.bottomCenter, const [Color(0x80000000), Color(0x00000000), Color(0x14FFFFFF)], const [0, 0.25, 1]))
        ..save()
        ..clipRRect(rr);
      for (var i = 1; i < 10; i++) {
        final x = q.left + q.width * i / 10;
        c.drawLine(Offset(x, q.top), Offset(x, q.bottom), Paint()..strokeWidth = 0.1..color = const Color(0x1FFFFFFF));
      }
      c.restore();
    }
    final h = p.hoch ? 1.9 : 1.75;
    maleText(c, oben, p.ohr.topLeft + const Offset(1.4, 0.7), h, gold.withValues(alpha: 0.85), mittig: false, dick: FontWeight.w700);
    maleText(c, unten, Offset(p.band.left + 7, p.band.bottom - h * 1.3 - 0.8), h, blau.withValues(alpha: 0.9), mittig: false, dick: FontWeight.w700);
    maleText(c, uebrig, p.rest.topLeft + const Offset(1.4, 0.7), h, rest.withValues(alpha: 0.75), mittig: false, dick: FontWeight.w700);
    _kasten(c, st);
  }

  /// Der Kasten, aus dem es kam: graues Plastik, rundes Gitter, ein Schieber.
  void _kasten(Canvas c, Stift st) {
    final q = p.kasten;
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(q, const Radius.circular(2.4))), const Color(0xFF565B63), h: 1.1, glanz: 0.2, tief: 0.35);
    c.drawRRect(RRect.fromRectAndRadius(q.deflate(0.9), const Radius.circular(1.8)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..color = const Color(0x40000000));
    final r = p.knopfR;
    st.metall(kreisPfad(p.knopf, r + 0.9), const Color(0xFF8D9299), h: 0.3);
    c
      ..drawCircle(p.knopf, r, Paint()..color = const Color(0xFF17191D))
      ..save()
      ..clipPath(kreisPfad(p.knopf, r));
    for (var y = -r; y <= r; y += 1) {
      for (var x = -r; x <= r; x += 1) {
        c.drawCircle(p.knopf + Offset(x + ((y + r).round().isOdd ? 0.5 : 0), y), 0.27, Paint()..color = const Color(0xFF3B3F46));
      }
    }
    c.restore();
    // Die Schiene des Reglers, davor ein kleiner, dahinter ein großer Lautsprecher.
    final s = p.regler;
    for (final (o, k) in [(Offset(s.left - 2.6, s.center.dy), 0.62), (Offset(s.right + 2.8, s.center.dy), 1.0)]) {
      _lautsprecher(c, o, k);
    }
    c
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: s.center, width: s.width + 1, height: 1.3), const Radius.circular(0.65)), Paint()..color = const Color(0xFF15171B))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: s.center + const Offset(0, 0.75), width: s.width + 1, height: 0.2), const Radius.circular(0.1)), Paint()..color = const Color(0x55FFFFFF));
    for (var i = 0; i <= 10; i++) {
      final x = s.left + s.width * i / 10;
      c.drawLine(Offset(x, s.center.dy + 2), Offset(x, s.center.dy + (i % 5 == 0 ? 3.2 : 2.7)), Paint()..strokeWidth = 0.16..color = const Color(0x99E8E4DA));
    }
  }

  void _lautsprecher(Canvas c, Offset o, double k) {
    final f = Paint()..color = const Color(0xCCE8E4DA), l = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.24..strokeCap = StrokeCap.round..color = const Color(0xCCE8E4DA);
    c.drawPath(vieleck([o + const Offset(-1.2, -0.45), o + const Offset(-0.6, -0.45), o + const Offset(0.1, -1.1), o + const Offset(0.1, 1.1), o + const Offset(-0.6, 0.45), o + const Offset(-1.2, 0.45)]), f);
    c.drawArc(Rect.fromCircle(center: o + const Offset(0.2, 0), radius: 0.7), -0.8, 1.6, false, l);
    if (k > 0.9) c.drawArc(Rect.fromCircle(center: o + const Offset(0.2, 0), radius: 1.3), -0.8, 1.6, false, l);
  }

  // --------------------------------------------------------------------- Laufend

  void boden(Canvas c) => c.drawImageRect(grund, Offset.zero & Size(grund.width.toDouble(), grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);

  /// Balken an einer Linie: nach [oben], nach unten oder nach beiden Seiten. [wert] gibt die Höhe für eine Stelle, von 0 bis etwa 1.
  void _balken(Canvas c, Rect r, double linie, double hoehe, double Function(int i) wert, Color f, {bool oben = true, bool unten = false, double deckt = 1, double Function(double x)? hell}) {
    const schritt = 2, n = GegentonSpiel.laenge ~/ schritt;
    final b = r.width / n, punkte = <Offset>[], leuchtet = <Offset>[];
    for (var i = 0; i < n; i++) {
      var w = 0.0;
      for (var j = 0; j < schritt; j++) {
        w = math.max(w, wert(i * schritt + j).abs());
      }
      final h = math.min(1.0, w) * hoehe, x = r.left + (i + 0.5) * b;
      final ziel = hell != null && hell((i + 0.5) * 100 / n) > 0.5 ? leuchtet : punkte;
      ziel
        ..add(Offset(x, linie - (oben ? math.max(0.12, h) : 0)))
        ..add(Offset(x, linie + (unten ? math.max(0.12, h) : 0)));
    }
    final q = Paint()
      ..strokeWidth = b * 0.68
      ..strokeCap = StrokeCap.round
      ..color = f.withValues(alpha: deckt);
    c.drawPoints(ui.PointMode.lines, punkte, q);
    if (leuchtet.isNotEmpty) {
      c
        ..drawPoints(ui.PointMode.lines, leuchtet, Paint()..strokeWidth = b * 1.9..strokeCap = StrokeCap.round..color = f.withValues(alpha: 0.28 * deckt))
        ..drawPoints(ui.PointMode.lines, leuchtet, Paint()..strokeWidth = b * 0.8..strokeCap = StrokeCap.round..color = const Color(0xFFFFFFFF).withValues(alpha: deckt));
    }
  }

  void spuren(Canvas c, {required double hell, required double weg, required double t}) {
    final linie = p.ohr.bottom, h = p.ohr.height - 3.4;
    c
      ..save()
      ..clipRect(Rect.fromLTRB(p.ohr.left, p.ohr.top, p.ohr.right, p.band.bottom));
    // Die Folie mit der Spur vom Band: Sie ist so lang wie der Streifen und liegt verschoben darunter.
    if (weg < 1) {
      final f = Rect.fromLTWH(p.band.left + s.versatz * p.k, p.band.top, p.band.width, p.band.height);
      c
        ..drawRect(f, Paint()..color = blau.withValues(alpha: (0.1 + 0.08 * hell) * (1 - weg)))
        ..drawRect(f.deflate(0.1), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.26..color = blau.withValues(alpha: (0.4 + 0.4 * hell) * (1 - weg)));
    }
    _balken(c, p.ohr, linie, h, s.ohr, gold, deckt: 1 - 0.55 * weg);
    _balken(c, p.band, linie, h, s.spur, blau, oben: false, unten: true, deckt: 1 - 0.6 * weg);
    c
      ..drawLine(Offset(p.ohr.left, linie), Offset(p.ohr.right, linie), Paint()..strokeWidth = 0.16..color = const Color(0x99FFFFFF))
      ..restore();
  }

  void uebrig(Canvas c, {double Function(double x)? hell, double deckt = 1}) {
    c
      ..save()
      ..clipRect(p.rest);
    _balken(c, p.rest, p.rest.center.dy + 0.9, p.rest.height * 0.5 - 2.2, s.rest, rest, unten: true, hell: hell, deckt: deckt);
    c.restore();
  }

  void nadel(Canvas c, double x) {
    final u = Paint()..strokeWidth = 0.3..color = const Color(0xE6FF7A4A), o = p.zuX(x);
    c
      ..drawLine(Offset(o, p.ohr.top + 0.4), Offset(o, p.band.bottom - 0.4), u)
      ..drawLine(Offset(o, p.rest.top + 0.4), Offset(o, p.rest.bottom - 0.4), u);
  }

  /// Ein Schildchen an einer Nadel über der Stelle [t], im Feld [r]. [stufe] setzt es höher, wenn es eng wird.
  void schild(Canvas c, Tonstueck t, Rect r, double auf, {required Color farbe, required double y}) {
    if (auf <= 0) return;
    // Was die ganze Zeit darunter liegt, bekommt sein Schildchen gleich am Anfang.
    final x = p.zuX(t.um + (t.lang > 60 ? 5 : t.lang / 2)), h = p.hoch ? 2.05 : 1.9, b = t.kurz.length * h * 0.56 + 1.8, m = x.clamp(r.left + b / 2 + 0.4, r.right - b / 2 - 0.4);
    c
      ..drawLine(Offset(x, y), Offset(x, r.center.dy + 0.9), Paint()..strokeWidth = 0.2..color = farbe.withValues(alpha: 0.8 * auf))
      ..save()
      ..translate(m, y)
      ..scale(auf);
    final q = Rect.fromCenter(center: Offset.zero, width: b, height: h * 1.55);
    c
      ..drawRRect(RRect.fromRectAndRadius(q.shift(const Offset(0.2, 0.3)), const Radius.circular(0.7)), Paint()..color = const Color(0x99000000))
      ..drawRRect(RRect.fromRectAndRadius(q, const Radius.circular(0.7)), Paint()..color = farbe);
    maleText(c, t.kurz, Offset.zero, h, const Color(0xFF241C14), dick: FontWeight.w700, zeilen: 1);
    c.restore();
  }

  void kasten(Canvas c, {required double hell, required double hellRegler, required double wummert, required double zeit}) {
    final o = p.knopf, r = p.knopfR;
    if (wummert > 0) {
      for (var i = 0; i < 2; i++) {
        final w = (zeit * 1.4 + i * 0.5) % 1;
        c.drawCircle(o, r * (0.4 + 0.6 * w), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = blau.withValues(alpha: (1 - w) * 0.8 * wummert));
      }
    }
    if (s.nadel != null) {
      // Ein Viereck: anhalten.
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: r * 0.62, height: r * 0.62), Radius.circular(r * 0.08)), Paint()..color = const Color(0xE6FFFFFF));
    } else {
      c.drawPath(vieleck([o + Offset(-r * 0.28, -r * 0.42), o + Offset(r * 0.46, 0), o + Offset(-r * 0.28, r * 0.42)]), Paint()..color = const Color(0xE6FFFFFF));
    }
    if (hell > 0.02) c.drawCircle(o, r + 0.9, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = Color.fromRGBO(255, 214, 120, hell.clamp(0.0, 1.0)));
    final g = Rect.fromCenter(center: Offset(p.griff, p.regler.center.dy), width: 2.9, height: 5), st = Stift(c, 3);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(g, const Radius.circular(0.6))), const Color(0xFFD8D2C4), h: 0.6);
    c.drawLine(g.topCenter + const Offset(0, 0.8), g.bottomCenter - const Offset(0, 0.8), Paint()..strokeWidth = 0.34..color = const Color(0xFFC0512F));
    if (hellRegler > 0.02) {
      c.drawRRect(RRect.fromRectAndRadius(g.inflate(0.5), const Radius.circular(0.9)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = Color.fromRGBO(255, 214, 120, hellRegler.clamp(0.0, 1.0)));
    }
  }

  void pfeil(Canvas c, bool rechts, double hell) {
    if (hell <= 0.02) return;
    final r = p.pfeil(rechts), o = r.center, d = rechts ? 1.0 : -1.0;
    c
      ..drawCircle(o, 2.4, Paint()..color = const Color(0xFF17242D).withValues(alpha: 0.96 * hell))
      ..drawCircle(o, 2.4, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22..color = blau.withValues(alpha: 0.8 * hell))
      ..drawPath(
        Path()
          ..moveTo(o.dx - 0.5 * d, o.dy - 1)
          ..lineTo(o.dx + 0.6 * d, o.dy)
          ..lineTo(o.dx - 0.5 * d, o.dy + 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = blau.withValues(alpha: hell),
      );
  }

  /// Zum Schluss zwei Listen: was wirklich passiert ist, und was nur aus dem Kasten kam.
  void liste(Canvas c, double auf, String echt, String band) {
    if (auf <= 0) return;
    final q = Rect.fromLTRB(p.ohr.left, p.ohr.top, p.ohr.right, p.band.bottom), zeilen = math.max(s.echte.length, s.vomBand.length), h = math.min(3.3, (q.height - 7) / (zeilen + 0.4) * 0.72);
    c.drawRRect(RRect.fromRectAndRadius(q, const Radius.circular(1.2)), Paint()..color = const Color(0xFF14161E).withValues(alpha: 0.94 * auf));
    for (final (i, kopf, l, f) in [(0, echt, s.echte.toList(), gold), (1, band, s.vomBand.toList(), blau)]) {
      final x = q.left + q.width * (0.25 + 0.5 * i);
      maleText(c, kopf, Offset(x, q.top + 3), 2, f.withValues(alpha: auf), dick: FontWeight.w700, breite: q.width * 0.46, zeilen: 1);
      for (final (j, t) in l.indexed) {
        final a = ((auf * 1.6 - 0.12 * (j + i * 0.5)) * 1.4).clamp(0.0, 1.0);
        maleText(c, t.kurz, Offset(x, q.top + 7.4 + (j + 0.3) * h / 0.72), h, (i == 0 ? rest : const Color(0xFF9DB6C4)).withValues(alpha: a), dick: i == 0 ? FontWeight.w700 : FontWeight.w500, breite: q.width * 0.46, zeilen: 1);
      }
    }
    c.drawLine(Offset(q.center.dx, q.top + 2), Offset(q.center.dx, q.bottom - 2), Paint()..strokeWidth = 0.16..color = const Color(0x55FFFFFF).withValues(alpha: 0.33 * auf));
  }
}
