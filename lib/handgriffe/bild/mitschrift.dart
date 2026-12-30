import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart';
import '../mitschrift_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz, maleText;
import 'stift.dart';

/// Wo was liegt: oben (quer: links) sieht man, woher es kommt, darunter der eigene Zettel und dann die anderen.
class Mitschriftplan {
  Mitschriftplan(Rect frei, this.g, MitschriftSpiel s) : hoch = g.height > g.width * 0.9, laenge = s.laenge {
    final n = s.blaetter.length;
    final Rect r;
    if (hoch) {
      szene = Rect.fromLTRB(0, 0, g.width, math.max(49, g.height * 0.4));
      sicht = Rect.fromLTRB(0, frei.top - 3, g.width, szene.bottom);
      r = Rect.fromLTRB(2.2, szene.bottom + 2.6, g.width - 2.2, g.height - 24.6);
    } else {
      szene = Rect.fromLTRB(0, 0, g.width * 0.385, g.height);
      sicht = Rect.fromLTRB(0, math.max(10, frei.top - 1), szene.right, g.height - (g.height < 60 ? 13 : 8));
      r = Rect.fromLTRB(szene.right + 3, math.max(11, frei.top - 0.5), g.width - 10.6, g.height - 2.6);
    }
    final luft = n > 1 ? 1.3 : 3.0, oben = n > 1 ? r.height * (hoch ? 0.28 : 0.27) : (r.height - luft) / 2;
    eigen = Rect.fromLTWH(r.left, r.top, r.width, math.min(oben, 19));
    final rest = r.bottom - eigen.bottom - luft * 1.7, h = math.min((rest - luft * (n - 1)) / math.max(1, n), n > 1 ? 9.5 : 19.0);
    for (var i = 0; i < n; i++) {
      andere.add(Rect.fromLTWH(r.left, eigen.bottom + luft * 1.7 + i * (h + luft), r.width, h));
    }
  }

  /// So viel der Breite darf eine Meldung unten links einnehmen, wenn das Handy quer liegt.
  static const teil = 0.37;

  final Size g;
  final bool hoch;
  final double laenge;
  late final Rect szene, sicht, eigen;
  final andere = <Rect>[];

  Rect blatt(int nr) => nr < 0 ? eigen : andere[nr];

  /// Der Teil eines Zettels, auf dem geschrieben wird.
  Rect zeile(int nr) {
    final b = blatt(nr);
    return Rect.fromLTRB(b.left + 2.6, b.top + math.max(b.height * 0.14, b.height < 9 ? 2 : 0), b.right - 2, b.bottom - b.height * 0.1);
  }

  double x(int nr, double t) => zeile(nr).left + zeile(nr).width * t / laenge;
  double t(int nr, double x) => (x - zeile(nr).left) / zeile(nr).width * laenge;
}

/// Malt den Blick unter dem Feldbett hinaus (oder die Wand zu den Nachbarn), die Zettel und was darauf steht.
class Mitschriftmaler {
  Mitschriftmaler(this.p, this.s, {required this.dichte, required this.heute}) {
    zelt = s.szene['ort'] == 'feldbett';
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _boden(c);
      c
        ..save()
        ..clipRect(p.szene);
      zelt ? _draussen(c) : _wand(c);
      c.restore();
    });
    vorn = rastere(p.szene.size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(-p.szene.left, -p.szene.top);
      if (zelt) _bett(c);
    });
    for (var i = -1; i < s.blaetter.length; i++) {
      final b = p.blatt(i);
      zettel.add(
        rastere(Size(b.width + 2, b.height + 2) * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(1 - b.left, 1 - b.top);
          _zettel(c, i);
        }),
      );
    }
    stifte = [
      for (final f in const [null, Color(0xFF2F7F98)])
        rastere(const Size(15, 4) * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(7.5, 2);
          maleFundstueck(c, 'bleistift', 3, farbe: f);
        }),
    ];
  }

  final Mitschriftplan p;
  final MitschriftSpiel s;
  final double dichte;

  /// Was auf dem eigenen Zettel steht.
  final String heute;
  late final bool zelt;
  late final ui.Image grund, vorn;
  late final List<ui.Image> stifte;
  final zettel = <ui.Image>[];

  void dispose() {
    for (final b in [grund, vorn, ...stifte, ...zettel]) {
      b.dispose();
    }
  }

  static const _graphit = Color(0xFF3A3F4B), blau = Color(0xFF2F7F98), kreide = Color(0xFFD2662F), _glut = Color(0xFFFFC46B);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) =>
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  // ------------------------------------------------------------- Was still liegt

  /// Worauf die Zettel liegen: Zeltboden mit Sand oder ein Dielenboden.
  void _boden(Canvas c) {
    final g = p.g, st = Stift(c, 31);
    if (!zelt) {
      maleHolz(st, Path()..addRect((Offset.zero & g).inflate(1)), const Color(0xFF5A3C28), h: 0);
    } else {
      c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF5B4A38));
      // Grobes Segeltuch.
      for (var x = -1.0; x < g.width + 1; x += 0.8) {
        c.drawLine(Offset(x, 0), Offset(x + 0.2, g.height), _z(Color.fromRGBO(255, 235, 200, 0.03 + 0.03 * st.z.naechste()), 0.3));
      }
      for (var y = 0.0; y < g.height; y += 0.8) {
        c.drawLine(Offset(0, y), Offset(g.width, y), _z(Color.fromRGBO(20, 12, 6, 0.05 + 0.05 * st.z.naechste()), 0.3));
      }
      for (var i = 0; i < 420; i++) {
        final o = Offset(st.z.zwischen(0, g.width), st.z.zwischen(0, g.height));
        c.drawCircle(o, st.z.zwischen(0.06, 0.2), Paint()..color = Color.fromRGBO(236, 206, 150, st.z.zwischen(0.15, 0.5)));
      }
    }
    final licht = p.hoch ? Offset(g.width * 0.5, p.szene.bottom) : Offset(p.szene.right, g.height * 0.4);
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(licht, g.longestSide * 0.72, const [Color(0x44FFC27A), Color(0x00000000), Color(0x99060403)], const [0, 0.42, 1]));
  }

  Rect get _drueben {
    final r = p.sicht, b = math.min(r.width * 0.86, (r.height - 6) * 1.7), h = b / 1.72, unten = math.min(r.bottom - 3, r.center.dy + h * 0.62);
    return Rect.fromLTRB(r.center.dx - b / 2, unten - h, r.center.dx + b / 2, unten);
  }

  /// Der Blick unter dem Bett hinaus: Nacht, Sand in der Luft, gegenüber ein Zelt, in dem Licht brennt.
  void _draussen(Canvas c) {
    final r = p.szene, d = _drueben, st = Stift(c, 7);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF16182A), Color(0xFF2C2636), Color(0xFF5A4233)], const [0, 0.6, 1]));
    for (var i = 0; i < 24; i++) {
      c.drawCircle(Offset(st.z.zwischen(r.left, r.right), st.z.zwischen(r.top, d.top + 6)), st.z.zwischen(0.06, 0.16), Paint()..color = const Color(0x88FFF0D0));
    }
    // Der Sand zwischen den Zelten.
    final sand = Path()..moveTo(r.left, d.bottom - 1);
    for (var x = r.left; x <= r.right + 2; x += 2) {
      sand.lineTo(x, d.bottom - 1 + 0.6 * math.sin(x * 0.4));
    }
    sand
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..close();
    c.drawPath(sand, Paint()..color = const Color(0xFF8A6B48));
    final first = Offset(d.center.dx, d.top), l = Offset(d.left, d.top + d.height * 0.52), re = Offset(d.right, d.top + d.height * 0.52);
    // Spannseile und ein Schein um das ganze Zelt.
    c.drawCircle(d.center.translate(0, d.height * 0.1), d.width * 0.62, Paint()..shader = ui.Gradient.radial(d.center.translate(0, d.height * 0.1), d.width * 0.62, const [Color(0x66FFB45A), Color(0x00FFB45A)]));
    for (final (a, x) in [(l, -5.0), (re, 5.0)]) {
      c.drawLine(a, Offset(a.dx + x, d.bottom), _z(const Color(0xFF2B2018), 0.16));
    }
    final zeltbahn = Path()
      ..moveTo(d.left + 1.4, d.bottom)
      ..lineTo(l.dx, l.dy)
      ..quadraticBezierTo(d.left + d.width * 0.28, d.top + d.height * 0.36, first.dx, first.dy)
      ..quadraticBezierTo(d.right - d.width * 0.28, d.top + d.height * 0.36, re.dx, re.dy)
      ..lineTo(d.right - 1.4, d.bottom)
      ..close();
    c.drawPath(zeltbahn, Paint()..shader = ui.Gradient.radial(d.center.translate(d.width * 0.06, d.height * 0.16), d.width * 0.58, const [Color(0xFFFFD98E), Color(0xFFEFA14E), Color(0xFF8A4F2C)], const [0, 0.5, 1]));
    c
      ..save()
      ..clipPath(zeltbahn);
    for (final x in const [0.17, 0.83]) {
      c.drawLine(Offset(d.left + d.width * x, d.top), Offset(d.left + d.width * (x < 0.5 ? x - 0.03 : x + 0.03), d.bottom), _z(const Color(0x55703A1C), 0.24));
    }
    c
      ..drawLine(l, re, _z(const Color(0x44703A1C), 0.3))
      ..drawRect(Rect.fromLTRB(d.left, d.bottom - 1.2, d.right, d.bottom), Paint()..color = const Color(0x66502A14))
      ..restore()
      ..drawPath(zeltbahn, _z(const Color(0xFF4A2A18), 0.26));
  }

  /// Vorn hängt die Liegefläche des Feldbetts durch, links und rechts stehen seine gekreuzten Beine.
  void _bett(Canvas c) {
    final r = p.szene, y = p.sicht.top + (p.hoch ? 1.2 : -1), st = Stift(c, 11);
    const holz = Color(0xFF6B4226);
    for (final (x, w) in [(r.left + r.width * 0.045, 1.0), (r.right - r.width * 0.045, -1.0)]) {
      for (final v in const [1.0, -1.0]) {
        final a = Offset(x - 3.4 * w * v, y), b = Offset(x + 3.4 * w * v, r.bottom + 0.4), q = Offset.fromDirection((b - a).direction + math.pi / 2, 0.75);
        st.koerper(Path()..addPolygon([a - q, b - q, b + q, a + q], true), v > 0 ? ton(holz, -0.25) : holz, h: 0.4);
      }
      st.metall(kreisPfad(Offset(x, (y + r.bottom) / 2), 0.62), const Color(0xFFB08A4A), h: 0.2);
    }
    final tuch = Path()
      ..moveTo(r.left - 1, r.top - 1)
      ..lineTo(r.right + 1, r.top - 1)
      ..lineTo(r.right + 1, y)
      ..quadraticBezierTo(r.center.dx, y + (p.hoch ? 5 : 4), r.left - 1, y)
      ..close();
    st.schatten(tuch, h: 1.6, staerke: 0.6);
    c.drawPath(tuch, Paint()..shader = ui.Gradient.linear(Offset(0, r.top), Offset(0, y + 4), const [Color(0xFF14110F), Color(0xFF2B241C), Color(0xFF5A4A33)], const [0, 0.55, 1]));
    c
      ..save()
      ..clipPath(tuch);
    for (var x = r.left; x < r.right; x += 0.9) {
      c.drawLine(Offset(x, r.top), Offset(x + 0.1, y + 5), _z(const Color(0x0EFFE6B8), 0.24));
    }
    c.restore();
    // Eine Naht, damit man sieht, dass es Stoff ist.
    for (var i = 0; i < 46; i++) {
      final u = i / 46, a = _bogen(r, y, u), b = _bogen(r, y, u + 0.011);
      c.drawLine(a.translate(0, -0.9), b.translate(0, -0.9), _z(const Color(0x99D8C08C), 0.14));
    }
  }

  Offset _bogen(Rect r, double y, double u) => Offset(r.left - 1 + (r.width + 2) * u, y + (p.hoch ? 5 : 4) * 2 * u * (1 - u));

  /// Die Wand zur Nachbarwohnung: Tapete, Sockelleiste. Das Bild daran hängt nicht ganz fest.
  void _wand(Canvas c) {
    final r = p.szene, st = Stift(c, 13), leiste = r.bottom - (p.hoch ? 4.2 : 9);
    c.drawRect(r, Paint()..color = const Color(0xFF3E5C5A));
    for (var x = r.left - 2; x < r.right + 4; x += 5.4) {
      c.drawRect(Rect.fromLTWH(x, r.top, 2.7, r.height), Paint()..color = const Color(0xFF4A6B67));
      for (var y = r.top + 1.5; y < leiste; y += 6) {
        final o = Offset(x + 1.35, y + ((x / 5.4).round().isEven ? 0 : 3));
        for (var i = 0; i < 5; i++) {
          c.drawOval(Rect.fromCenter(center: o + Offset.fromDirection(-math.pi / 2 + i * math.pi * 2 / 5, 0.55), width: 0.55, height: 0.55), Paint()..color = const Color(0x55E9D9A8));
        }
        c.drawCircle(o, 0.22, Paint()..color = const Color(0x88D9A24A));
      }
    }
    maleHolz(st, Path()..addRect(Rect.fromLTRB(r.left - 1, leiste, r.right + (p.hoch ? 1 : 0), r.bottom)), const Color(0xFF6B4A30), h: 0.8);
    c
      ..drawLine(Offset(r.left, leiste + 0.7), Offset(r.right, leiste + 0.7), _z(const Color(0x55FFE2B0), 0.2))
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(p.sicht.center, r.longestSide * 0.75, const [Color(0x33FFD9A0), Color(0x00000000), Color(0xAA060807)], const [0, 0.4, 1]));
  }

  void _zettel(Canvas c, int nr) {
    final b = p.blatt(nr), st = Stift(c, 50 + nr * 7), f = nr < 0 ? const Color(0xFFF6EFDD) : (s.blaetter.length == 1 ? const Color(0xFFEBDDBE) : const Color(0xFFF1E6CC)), rand = Path()..moveTo(b.left, b.top);
    // Oben aus einem Block gerissen.
    for (var x = b.left; x < b.right; x += 1.1) {
      rand
        ..lineTo(x + 0.35, b.top + st.z.zwischen(-0.05, 0.3))
        ..lineTo(x + 0.75, b.top + st.z.zwischen(0.05, 0.42));
    }
    rand
      ..lineTo(b.right, b.top)
      ..lineTo(b.right - 0.2, b.bottom)
      ..lineTo(b.left + 0.15, b.bottom - 0.1)
      ..close();
    st
      ..schatten(rand, h: 0.6)
      ..papier(rand, f, h: 0);
    c
      ..save()
      ..clipPath(rand);
    for (var y = b.top + 2.2; y < b.bottom - 0.6; y += 2.2) {
      c.drawLine(Offset(b.left, y), Offset(b.right, y), _z(const Color(0x226A8AA8), 0.1));
    }
    c
      ..drawLine(Offset(b.left + 1.7, b.top), Offset(b.left + 1.7, b.bottom), _z(const Color(0x44C96A5A), 0.12))
      ..restore();
    final name = nr < 0 ? heute : s.blaetter[nr].name;
    if (name.isNotEmpty) maleText(c, name, Offset(b.left + 2.5, b.top + 0.35), math.min(2.7, math.max(1.9, b.height * 0.2)), nr < 0 ? _graphit : blau, schrift: MSchriftFamilie.papierHand, mittig: false, zeile: 1.1);
    if (nr >= 0) schrift(c, nr, [for (final x in s.blaetter[nr].stuecke) if (x.laut) (x.von, x.bis)]);
  }

  // ------------------------------------------------------------- Was geschrieben wird

  double _welle(int nr, double t) {
    final b = nr < 0 ? s.vorlage : s.blaetter[nr], stueck = b.bei(t);
    if (stueck == null || !stueck.laut) return 0.03 * math.sin(t * 9);
    final kreis = b.kreis, a = kreis > 0
        ? 0.3 + 0.6 * math.pow(math.sin(math.pi * ((t - stueck.von) % kreis) / kreis), 0.8)
        : MitschriftSpiel.lautstaerke(b.klang.isEmpty ? s.vorlage.klang : b.klang, t - stueck.von, 3);
    return (0.12 + 0.88 * a) * (0.74 * math.sin(t * 19 + 0.8 * math.sin(t * 1.7)) + 0.26 * math.sin(t * 47 + nr));
  }

  Offset punkt(int nr, double t) {
    final z = p.zeile(nr);
    return Offset(p.x(nr, t), z.center.dy + z.height * (s.vorlage.zeichen.isEmpty ? 0.02 : 0.13) - z.height * 0.36 * _welle(nr, t));
  }

  /// Ein Bleistiftstrich, der zittert, solange etwas klingt.
  void schrift(Canvas c, int nr, Iterable<(double, double)> striche) {
    for (final (a, b) in striche) {
      final w = Path();
      final o = punkt(nr, a);
      w.moveTo(o.dx, o.dy);
      for (var t = a + 0.03; t < b; t += 0.03) {
        final q = punkt(nr, t);
        w.lineTo(q.dx, q.dy);
      }
      final f = nr < 0 || s.vorlage.zeichen.isEmpty ? _graphit : const Color(0xFF46505E);
      c
        ..drawPath(w, _z(f.withValues(alpha: 0.28), 0.62))
        ..drawPath(w, _z(f.withValues(alpha: 0.9), 0.3));
    }
  }

  double zeichengroesse(int nr) {
    final kreis = nr < 0 ? 0.0 : s.blaetter[nr].kreis, eng = kreis > 0 ? (p.x(nr, kreis) - p.x(nr, 0)) * 0.42 : 9.0;
    return math.min(eng, math.min(1.5, p.zeile(nr).height * 0.12));
  }

  Offset zeichenort(int nr, int i, double t) => Offset(p.x(nr, t), p.zeile(nr).top + p.zeile(nr).height * (0.19 + 0.03 * math.sin(i * 2.3)));

  /// Ein kleiner Mond, mit dem Buntstift hingesetzt.
  void mond(Canvas c, int nr, int i, double t, double da, {double hell = 0}) {
    if (da <= 0) return;
    final r = zeichengroesse(nr) * (1 + 0.4 * hell) * Curves.easeOutBack.transform(math.min(1, da)), o = zeichenort(nr, i, t);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.35 + 0.2 * math.sin(i * 5.1));
    final m = Path()
      ..moveTo(0.25 * r, -r)
      ..arcToPoint(Offset(0.25 * r, r), radius: Radius.circular(r), clockwise: false)
      ..arcToPoint(Offset(0.25 * r, -r), radius: Radius.circular(r * 1.35), clockwise: true)
      ..close();
    if (hell > 0) c.drawCircle(Offset.zero, r * 2, Paint()..shader = ui.Gradient.radial(Offset.zero, r * 2, [_glut.withValues(alpha: 0.6 * hell), _glut.withValues(alpha: 0)]));
    c
      ..drawPath(m, Paint()..color = blau.withValues(alpha: 0.82))
      ..drawPath(m, _z(blau, r * 0.16))
      ..restore();
  }

  /// Der Kringel um eine gefundene Stelle. [t] läuft in einer halben Sekunde herum.
  void kringel(Canvas c, Rect r, double t, {Color farbe = kreide, bool eckig = false}) {
    final w = Path(), v = (t / 0.45).clamp(0.0, 1.0);
    for (var i = 0; i <= 60 * v; i++) {
      final a = -2.2 + i / 60 * math.pi * 2.16, k = 1 + (eckig ? 0.01 : 0.05) * math.sin(a * 2 + 1) + (eckig ? 0.012 : 0.03) * i / 60;
      // Um einen ganzen Zettel herum wird der Kringel fast ein Rechteck.
      double rund(double x) => eckig ? x.sign * math.pow(x.abs(), 0.34).toDouble() : x;
      final o = r.center + Offset(rund(math.cos(a)) * r.width / 2 * k, rund(math.sin(a)) * r.height / 2 * k);
      i == 0 ? w.moveTo(o.dx, o.dy) : w.lineTo(o.dx, o.dy);
    }
    c
      ..drawPath(w, _z(farbe.withValues(alpha: 0.35), 0.95))
      ..drawPath(w, _z(farbe, 0.42));
  }

  Rect umkreis(Mitziel z) {
    final b = p.zeile(z.blatt);
    if (z.von == null) return p.blatt(z.blatt).inflate(0.35);
    return Rect.fromLTRB(p.x(z.blatt, z.von!) - 0.8, b.top + b.height * 0.02, p.x(z.blatt, z.bis!) + 0.8, b.bottom + b.height * 0.02);
  }

  /// Ein Stift, dessen Spitze bei [o] steht. [hoch] hebt ihn an.
  void stift(Canvas c, Offset o, double hoch, {bool blauer = false}) {
    final w = blauer ? -0.95 : -0.72, lang = 7.0;
    void setz(Offset q, double alpha, {bool schatten = false}) {
      c
        ..save()
        ..translate(q.dx, q.dy)
        ..rotate(w);
      if (schatten) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(0.4, -0.5, lang * 1.8, 0.5), const Radius.circular(0.5)), Paint()
          ..color = Color.fromRGBO(20, 12, 8, alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
      } else {
        // Auf dem Bild zeigt die Spitze nach rechts, hier nach links unten.
        c.scale(-1.1, 1.1);
        bild(c, stifte[blauer ? 1 : 0], Rect.fromLTWH(-13.6, -2, 15, 4), alpha);
      }
      c.restore();
    }

    setz(o + Offset(0.6 + 1.6 * hoch, 0.7 + 1.2 * hoch), 0.35 - 0.12 * hoch, schatten: true);
    setz(o + Offset(0.7 * hoch, -2.2 * hoch), 1);
  }

  // ------------------------------------------------------------- Woher es kommt

  /// Was sich drüben tut. [laut] ist die Lautstärke von null bis eins, [kurbelt] sagt, dass jemand aufgestanden ist.
  void quelle(Canvas c, double t, double laut, double kurbelt) => zelt ? _schatten(c, t, laut, kurbelt) : _rahmen(c, t, laut);

  void _note(Canvas c, Offset o, double r, double w, Color f) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: r * 1.5, height: r * 1.1), Paint()..color = f)
      ..drawLine(Offset(r * 0.66, -r * 0.1), Offset(r * 0.66, -r * 3), _z(f, r * 0.3))
      ..drawPath(Path()..moveTo(r * 0.66, -r * 3)..quadraticBezierTo(r * 1.9, -r * 2.3, r * 1.5, -r * 1.2), _z(f, r * 0.34))
      ..restore();
  }

  void _schatten(Canvas c, double t, double laut, double kurbelt) {
    final d = _drueben, m = d.width / 40, boden = d.bottom - 1.1 * m, f = const Color(0xCC4A2413), voll = Paint()..color = f;
    Offset q(double x, double y) => Offset(d.center.dx + x * m, boden - y * m);
    // Die Lampe flackert ein wenig.
    c.drawCircle(q(3, 9), 9 * m, Paint()..shader = ui.Gradient.radial(q(3, 9), 9 * m, [Color.fromRGBO(255, 240, 190, 0.32 + 0.06 * math.sin(t * 11) + 0.05 * math.sin(t * 6.3)), const Color(0x00FFF0C0)]));
    // Tisch, Kasten, Arm und Trichter.
    c
      ..drawRect(Rect.fromPoints(q(-9.5, 5.6), q(1.8, 5)), voll)
      ..drawRect(Rect.fromPoints(q(-8.8, 5), q(-8.1, 0)), voll)
      ..drawRect(Rect.fromPoints(q(0.4, 5), q(1.1, 0)), voll)
      ..drawRect(Rect.fromPoints(q(-6.6, 8), q(-1.2, 5.6)), voll);
    final a = 0.05 * laut * math.sin(t * 23), mund = q(-9.6, 13.4);
    c
      ..save()
      ..translate(q(-3.4, 8.4).dx, q(-3.4, 8.4).dy)
      ..rotate(a);
    Offset h(double x, double y) => Offset((x + 3.4) * m, -(y - 8.4) * m);
    c
      ..drawPath(Path()..moveTo(h(-3.4, 8).dx, h(-3.4, 8).dy)..quadraticBezierTo(h(-2.4, 10.6).dx, h(-2.4, 10.6).dy, h(-5.4, 11).dx, h(-5.4, 11).dy), _z(f, 0.7 * m))
      ..drawPath(
        Path()
          ..moveTo(h(-5, 11.5).dx, h(-5, 11.5).dy)
          ..quadraticBezierTo(h(-7.6, 12.4).dx, h(-7.6, 12.4).dy, h(-8.4, 16.4).dx, h(-8.4, 16.4).dy)
          ..quadraticBezierTo(h(-11.4, 13.4).dx, h(-11.4, 13.4).dy, h(-10.6, 9.6).dx, h(-10.6, 9.6).dy)
          ..quadraticBezierTo(h(-7.4, 11).dx, h(-7.4, 11).dy, h(-5, 10.4).dx, h(-5, 10.4).dy)
          ..close(),
        voll,
      )
      ..restore();
    // Wer da sitzt, steht auf, beugt sich über den Kasten und kurbelt.
    final k = Curves.easeInOut.transform(kurbelt), dreh = t * 9, hand = Offset.lerp(q(6.4, 6.4), q(-0.4 + 0.9 * math.cos(dreh), 7 + 0.9 * math.sin(dreh)), k)!, kopf = Offset.lerp(q(9.4, 11.6), q(4.6, 13.6), k)!, huefte = Offset.lerp(q(10, 4.6), q(6.8, 6.2), k)!, schulter = Offset.lerp(kopf, huefte, 0.36)!;
    c
      ..drawCircle(q(-0.9, 7), 0.3 * m, voll)
      ..drawLine(q(-0.9, 7), Offset.lerp(q(-0.9, 7), hand, k)!, _z(f, 0.35 * m))
      ..drawPath(
        Path()
          ..moveTo(schulter.dx - 1.9 * m, schulter.dy)
          ..quadraticBezierTo(schulter.dx, schulter.dy - 1.3 * m, schulter.dx + 1.9 * m, schulter.dy + 0.3 * m)
          ..lineTo(huefte.dx + 2.1 * m, huefte.dy)
          ..lineTo(huefte.dx + 1.9 * m, boden)
          ..lineTo(huefte.dx - 1.5 * m, boden)
          ..lineTo(huefte.dx - 1.7 * m, huefte.dy)
          ..close(),
        voll,
      )
      ..drawLine(schulter.translate(-1.2 * m, 0.5 * m), hand, _z(f, 0.95 * m))
      ..drawCircle(kopf, 1.75 * m, voll)
      // Ein Bleistift steckt im Haarknoten.
      ..drawCircle(kopf.translate(1.5 * m, -0.7 * m), 0.95 * m, voll)
      ..drawLine(kopf.translate(0.4 * m, -2.4 * m), kopf.translate(3 * m, 0.7 * m), _z(f, 0.28 * m));
    // Noten steigen aus dem Trichter und werden vom Wind mitgenommen.
    for (var i = 0; i < 6; i++) {
      final x = (t * 0.3 + i / 6) % 1, stark = math.min(1, laut * 1.6) * math.sin(math.pi * x);
      if (stark < 0.03) continue;
      _note(c, mund + Offset(-1.6 * m + (2 + 11 * x * x) * m * (i.isEven ? 1 : 0.8), -(1.5 + 9.5 * x) * m + math.sin(x * 9 + i) * m), (0.85 + 0.3 * (i % 3)) * m, 0.25 * math.sin(t * 2 + i), Color.fromRGBO(255, 240, 200, 0.95 * stark));
    }
    if (k > 0.3) {
      for (var i = 0; i < 3; i++) {
        final x = (t * 1.7 + i / 3) % 1;
        c.drawArc(Rect.fromCircle(center: q(-0.9, 7), radius: (1.8 + 1.8 * x) * m), -1.2 + i, 0.8, false, _z(Color.fromRGBO(255, 236, 190, 0.7 * (1 - x) * k), 0.22 * m));
      }
    }
    // Sand fegt vorbei.
    for (var i = 0; i < 26; i++) {
      final v = 0.55 + 0.45 * ((i * 37) % 11) / 11, x = ((t * v * 0.9 + i * 0.137) % 1.2 - 0.1) * p.szene.width, y = p.sicht.top + 4 + (p.sicht.height - 5) * ((i * 53) % 29) / 29 + math.sin(t * 2 + i) * 0.5;
      c.drawLine(Offset(x, y), Offset(x + 2.2 + 3 * v, y + 0.15), _z(Color.fromRGBO(240, 208, 150, 0.1 + 0.16 * v), 0.13));
    }
  }

  void _rahmen(Canvas c, double t, double laut) {
    final r = p.sicht, m = math.min(r.width / 46, r.height / 27), o = Offset(r.center.dx, r.top + r.height * 0.47), nagel = o.translate(0, -11.4 * m);
    // Je lauter es nebenan ist, desto mehr wackelt das Bild.
    for (var i = 0; i < 4; i++) {
      final x = (t * 0.8 + i / 4) % 1;
      if (laut > 0.02) c.drawOval(Rect.fromCenter(center: o, width: (20 + 26 * x) * m, height: (17 + 20 * x) * m), _z(Color.fromRGBO(255, 230, 170, 0.5 * laut * (1 - x)), 0.4 * m));
    }
    c
      ..save()
      ..translate(nagel.dx, nagel.dy)
      ..rotate(0.035 + 0.05 * laut * math.sin(t * 27) + 0.02 * laut * math.sin(t * 41));
    final st = Stift(c, 4), k = Rect.fromCenter(center: Offset(0, 11.4 * m), width: 18 * m, height: 14 * m);
    final motiv = '${s.szene['motiv'] ?? 'igelbild'}', ding = fundstuecke[motiv], passt = math.min(12.6 / (ding?.breite ?? 12), 8.8 / (ding?.hoehe ?? 9));
    c.drawPath(Path()..moveTo(k.left + 3 * m, k.top)..lineTo(0, 0)..lineTo(k.right - 3 * m, k.top), _z(const Color(0xFFCDB98A), 0.24 * m));
    st.koerper(eckPfad(k.center, k.width, k.height, 0.5 * m), const Color(0xFFB98A3E), h: 1.1 * m, kante: 0.3 * m);
    c
      ..drawRect(k.deflate(1.5 * m), Paint()..color = const Color(0xFFEFE2C2))
      ..save()
      ..translate(k.center.dx, k.center.dy)
      ..scale(passt * m);
    maleFundstueck(c, motiv, 3);
    c
      ..restore()
      ..restore();
    st.metall(kreisPfad(nagel, 0.5 * m), const Color(0xFFC9A24B), h: 0.2);
  }
}
