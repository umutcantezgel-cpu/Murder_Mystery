import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../buecherwand_spiel.dart';
import '../scherenmotive.dart';
import 'geraet.dart';
import 'stift.dart';

/// Der Ausschnitt der Wand, den man sieht. [k] ist das Maß, [mitte] der Punkt auf der Fläche, um den sich alles dreht.
class Buecherplan {
  Buecherplan(Rect frei, this.g, this.spiel) {
    hoch = frei.height > frei.width * 0.9;
    final b = g.width, h = g.height;
    e = hoch ? math.min(b / 57, h / 123.5) : math.min(b / 123.5, h / 57);
    k = hoch ? 1.02 * e : 0.94 * e;
    sicht = hoch ? Rect.fromLTRB(0, frei.top - 1 * e, b, h * 0.775) : Rect.fromLTRB(0, 1 * e, b, h - 5 * e);
    mitte = sicht.center;
  }

  final Size g;
  final WandSpiel spiel;
  late final bool hoch;
  late final double e, k;
  late final Rect sicht;
  late final Offset mitte;

  /// So viel ist um die Wand herum noch zu sehen: der Sims oben, die Dielen unten.
  static const oben = 7.0, unten = 5.0, seite = 3.0;

  static double teil(Size g) => 0.44;

  /// Wohin die Kamera sieht, wenn man auf der Leiter bei [x], [y] steht.
  Offset kamera(double x, double y) {
    double eng(double wert, double von, double bis, double sichtbar) => bis - von <= sichtbar ? (von + bis) / 2 : wert.clamp(von + sichtbar / 2, bis - sichtbar / 2);
    return Offset(eng(x, -seite, spiel.breite + seite, sicht.width / k), eng(y, -oben, spiel.hoehe + unten, sicht.height / k));
  }

  Offset flaeche(Offset wand, Offset kam) => mitte + (wand - kam) * k;
  Offset wand(Offset p, Offset kam) => kam + (p - mitte) / k;
}

abstract final class Wandmaler {
  static const golden = Color(0xFFFFD98A), _holz = Color(0xFF4A2C1C), _gold = Color(0xFFD9B25A);
  static const _farben = [Color(0xFF6A4028), Color(0xFF2F4F3E), Color(0xFF2B4060), Color(0xFF6E5A2A), Color(0xFF4C3654), Color(0xFF3A3A42), Color(0xFF80603E), Color(0xFF24505A)];

  /// Die ganze Wand mit allem, was darauf steht. Der Ursprung ist die obere linke Ecke des ersten Regals.
  static void wand(Canvas c, WandSpiel w) {
    final s = Stift(c, 6701), b = w.breite, h = w.hoehe;
    c.drawRect(Rect.fromLTRB(-9, -12, b + 9, h + 12), Paint()..color = const Color(0xFF1A110C));
    // Dielen unten, dann der Korpus.
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-9, h + 1.5, b + 9, h + 12)), const Color(0xFF5A3A26), h: 0);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-1.5, -4.6, b + 1.5, h + 2.4)), _holz, h: 1);
    for (var f = 0; f < w.felder.length; f++) {
      final r = Rect.fromLTRB(f * WandSpiel.feldBreite + 1.2, 0, (f + 1) * WandSpiel.feldBreite - 1.2, h - 0.6);
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.topRight, const [Color(0xFF0E0907), Color(0xFF1C120C), Color(0xFF0E0907)], const [0, 0.5, 1]));
    }
    final dunkel = Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 2.4), const [Color(0xB3000000), Color(0x00000000)]);
    for (var reihe = 0; reihe < w.reihen; reihe++) {
      final y = WandSpiel.brett(reihe);
      // Oben im Fach ist es immer finster.
      c
        ..save()
        ..translate(0, y - WandSpiel.reiheHoehe + 1.6)
        ..drawRect(Rect.fromLTRB(0, 0, b, 2.4), dunkel)
        ..restore();
      _brett(s, w, reihe);
    }
    for (final d in w.dinge) {
      _ding(s, d);
    }
    for (final band in w.baende) {
      ruecken(s, band);
    }
    // Pfosten zwischen den Regalen, oben der Sims.
    for (var f = 0; f <= w.felder.length; f++) {
      final x = f * WandSpiel.feldBreite, p = Path()..addRect(Rect.fromLTRB(x - 1.3, -1, x + 1.3, h + 1.6));
      maleHolz(s, p, ton(_holz, 0.08), h: 0.5);
      s
        ..strich(Offset(x - 0.45, 1), Offset(x - 0.45, h - 1), const Color(0x59000000), 0.22)
        ..strich(Offset(x + 0.45, 1), Offset(x + 0.45, h - 1), const Color(0x33FFD9A0), 0.16);
    }
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2.6, -6.4, b + 2.6, -4.9)), ton(_holz, 0.14), h: 0.8);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2, -4.9, b + 2, -0.2)), ton(_holz, 0.05), h: 0.5);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2.2, h + 0.2, b + 2.2, h + 2.6)), ton(_holz, 0.02), h: 0.8);
    // Die Schiene, auf der die Leiter fährt.
    s.metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-1.6, -1, b + 1.6, -0.3), const Radius.circular(0.35))), const Color(0xFFB08A48), h: 0.4);
  }

  /// Ein Brett. Vorn liegt Staub, nur vor dem richtigen Buch nicht, und dort, wo jemand etwas verschoben hat.
  static void _brett(Stift s, WandSpiel w, int reihe) {
    final c = s.c, y = WandSpiel.brett(reihe), b = w.breite;
    maleHolz(s, Path()..addRect(Rect.fromLTRB(0, y + 0.95, b, y + 2)), ton(_holz, 0.12), h: 0.3);
    final auf = Rect.fromLTRB(0, y, b, y + 1);
    c.drawRect(auf, Paint()..shader = ui.Gradient.linear(auf.topCenter, auf.bottomCenter, [ton(_holz, -0.5), ton(_holz, 0.2)]));
    final frei = [
      for (final z in w.ziele)
        if (z.reihe == reihe) (z.links - 0.1, z.links + z.breite + 0.1),
      for (final d in w.dinge)
        if (d.reihe == reihe) (d.x + 1.4, d.x + d.breite - 0.6),
    ];
    for (var x = 0.2; x < b; x += 0.16) {
      if (x % WandSpiel.feldBreite < 1.2 || x % WandSpiel.feldBreite > WandSpiel.feldBreite - 1.2) continue;
      if (frei.any((f) => x > f.$1 && x < f.$2)) continue;
      final hell = s.z.zwischen(0.5, 0.95);
      c.drawRect(Rect.fromLTWH(x, y + s.z.zwischen(0.1, 0.24), 0.18, s.z.zwischen(0.6, 0.86)), Paint()..color = Color.fromRGBO(206, 196, 176, hell));
    }
    // Blankes Holz glänzt.
    for (final (von, bis) in frei) {
      s.strich(Offset(von + 0.4, y + 0.6), Offset(bis - 0.4, y + 0.6), const Color(0x80FFC98A), 0.16);
    }
  }

  static void _ding(Stift s, Regalding d) {
    final c = s.c, y = WandSpiel.brett(d.reihe) + 0.4, m = Offset(d.x + d.breite / 2, y);
    switch (d.was) {
      case 'globus':
        final o = m - const Offset(0, 6.2);
        s
          ..metall(vieleck([m + const Offset(-1.8, 0), m + const Offset(1.8, 0), m + const Offset(0.5, -0.9), m + const Offset(-0.5, -0.9)]), messing, h: 0.2)
          ..strang(Path()..addArc(Rect.fromCircle(center: o, radius: 3.4), -1.2, 3.3), messing, 0.4)
          ..koerper(kreisPfad(o, 2.9), const Color(0xFF3F6C78), h: 0.4, glanz: 0.35);
        c
          ..save()
          ..clipPath(kreisPfad(o, 2.9));
        s
          ..c.drawPath(s.klecks(o + const Offset(-0.9, -0.6), 1.3, 1.1), Paint()..color = const Color(0xCC9A8A4E))
          ..c.drawPath(s.klecks(o + const Offset(1.3, 1), 1.1, 0.8), Paint()..color = const Color(0xCC9A8A4E));
        c.restore();
      case 'sanduhr':
        final glas = Path()
          ..moveTo(m.dx - 1.5, y - 1)
          ..quadraticBezierTo(m.dx - 1.5, y - 3.2, m.dx - 0.2, y - 4.1)
          ..quadraticBezierTo(m.dx - 1.5, y - 5, m.dx - 1.5, y - 7.2)
          ..lineTo(m.dx + 1.5, y - 7.2)
          ..quadraticBezierTo(m.dx + 1.5, y - 5, m.dx + 0.2, y - 4.1)
          ..quadraticBezierTo(m.dx + 1.5, y - 3.2, m.dx + 1.5, y - 1)
          ..close();
        s.c.drawPath(vieleck([Offset(m.dx - 1.3, y - 1), Offset(m.dx + 1.3, y - 1), Offset(m.dx, y - 2.6)]), Paint()..color = const Color(0xFFD9B878));
        s
          ..glas(glas, const Color(0xFFCFE0E0), h: 0.1)
          ..metall(eckPfad(Offset(m.dx, y - 0.5), 4.2, 1, 0.3), const Color(0xFF8A5A32), h: 0.2)
          ..metall(eckPfad(Offset(m.dx, y - 7.7), 4.2, 1, 0.3), const Color(0xFF8A5A32), h: 0.1);
        for (final x in const [-1.7, 1.7]) {
          s.strich(Offset(m.dx + x, y - 1), Offset(m.dx + x, y - 7.4), const Color(0xFF7A4E2A), 0.34);
        }
      case 'vase':
        for (var i = 0; i < 7; i++) {
          final d = Offset((i - 3) * 0.75, -11.4 + (i - 3).abs() * 0.6);
          s
            ..strich(m + const Offset(0, -5), m + d, const Color(0xFF9A8850), 0.14)
            ..c.drawPath(gedreht(ovalPfad(Offset.zero, 0.6, 1.9), (i - 3) * 0.13, m + d), Paint()..color = const Color(0xFFC2AC74));
        }
        final v = Path()
          ..moveTo(m.dx - 1.2, y - 5.8)
          ..cubicTo(m.dx - 1, y - 4.4, m.dx - 2.6, y - 3.6, m.dx - 1.5, y)
          ..lineTo(m.dx + 1.5, y)
          ..cubicTo(m.dx + 2.6, y - 3.6, m.dx + 1, y - 4.4, m.dx + 1.2, y - 5.8)
          ..close();
        s.koerper(v, const Color(0xFF5B7A86), h: 0.4, glanz: 0.4);
      default:
        // Eine kleine Tischuhr.
        final o = m - const Offset(0, 4.4), kasten = Path()
          ..moveTo(m.dx - 2.7, y - 0.8)
          ..lineTo(m.dx - 2.7, y - 4.6)
          ..arcToPoint(Offset(m.dx + 2.7, y - 4.6), radius: const Radius.circular(2.7))
          ..lineTo(m.dx + 2.7, y - 0.8)
          ..close();
        s
          ..koerper(kasten, const Color(0xFF7A4A2A), h: 0.4, glanz: 0.3)
          ..metall(eckPfad(m - const Offset(0, 0.4), 6.2, 0.9, 0.3), messing, h: 0.2)
          ..metall(kreisPfad(o, 1.95), messing, h: 0)
          ..kreis(o, 1.65, const Color(0xFFF4ECD6))
          ..strich(o, o + const Offset(-0.5, -0.8), const Color(0xFF2A2220), 0.24)
          ..strich(o, o + const Offset(1.1, -0.7), const Color(0xFF2A2220), 0.16);
    }
  }

  /// Ein Buchrücken.
  static void ruecken(Stift s, Band b) {
    final c = s.c, y = WandSpiel.brett(b.reihe) + 0.35, r = Rect.fromLTWH(b.links + 0.04, y - b.hoehe, b.breite - 0.08, b.hoehe), hell = b.art == 3, f = hell ? const Color(0xFFCDBE9C) : _farben[b.farbe];
    final p = Path()..addRRect(RRect.fromRectAndCorners(r, topLeft: const Radius.circular(0.35), topRight: const Radius.circular(0.35)));
    // Rund wie ein Rücken: an den Kanten dunkel, in der Mitte ein Glanz.
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [ton(f, -0.55), ton(f, 0.02), ton(f, 0.2), f, ton(f, -0.6)], const [0, 0.2, 0.38, 0.68, 1]));
    final gold = Paint()
      ..strokeWidth = 0.16
      ..color = hell ? const Color(0xB36A4A24) : _gold.withValues(alpha: 0.85);
    void linie(double t) => c.drawLine(Offset(r.left + 0.12, r.top + r.height * t), Offset(r.right - 0.12, r.top + r.height * t), gold);
    switch (b.art) {
      case 0:
        // Bünde aus Leder.
        for (final t in b.titel.isEmpty ? const [0.16, 0.36, 0.56, 0.76] : const [0.07, 0.93]) {
          c.drawRect(Rect.fromLTWH(r.left, r.top + r.height * t, r.width, 0.5), Paint()..color = ton(f, 0.16));
          linie(t - 0.008);
          linie(t + 0.05);
        }
      case 1:
        for (final t in const [0.05, 0.075, 0.925, 0.95]) {
          linie(t);
        }
        if (b.titel.isEmpty && b.breite > 2) {
          c.drawRect(Rect.fromLTWH(r.left + 0.3, r.top + r.height * 0.2, r.width - 0.6, 2.4), Paint()..color = const Color(0xFF2A1A12));
          linie(0.21);
          linie(0.37);
        }
      case 2:
        for (var i = 0; i < (b.titel.isEmpty ? 5 : 0); i++) {
          final m = Offset(r.center.dx, r.top + r.height * (0.16 + 0.17 * i)), q = math.min(0.7, r.width * 0.3);
          c.drawPath(vieleck([m - Offset(0, q), m + Offset(q * 0.7, 0), m + Offset(0, q), m - Offset(q * 0.7, 0)]), Paint()..color = gold.color);
        }
        linie(0.04);
        linie(0.96);
      case 3:
        linie(0.06);
        linie(0.94);
      default:
        c.drawRect(Rect.fromLTWH(r.left, r.top, r.width, r.height * 0.1), Paint()..color = ton(f, -0.4));
        c.drawRect(Rect.fromLTWH(r.left, r.bottom - r.height * 0.1, r.width, r.height * 0.1), Paint()..color = ton(f, -0.4));
        linie(0.1);
        linie(0.9);
    }
    if (b.titel.isNotEmpty) {
      // Von unten nach oben gelesen, wie auf deutschen Buchrücken.
      c
        ..save()
        ..translate(r.center.dx, r.center.dy)
        ..rotate(-math.pi / 2);
      _titel(c, b.titel, r.height * 0.8, r.width - 0.7, hell ? const Color(0xFF3A2614) : const Color(0xFFF2D898));
      c.restore();
    }
    // Der Schnitt oben, und wo eins das andere beschattet.
    c.drawRect(Rect.fromLTWH(r.left + 0.2, r.top - 0.12, r.width - 0.4, 0.22), Paint()..color = const Color(0x99E6D8B8));
  }

  static void _titel(Canvas c, String t, double lang, double hoch, Color f) {
    for (var groesse = 2.05; groesse > 0.8; groesse -= 0.1) {
      final p = TextPainter(
        text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierLesen, fontSize: 30, height: 1.02, fontWeight: FontWeight.w700, color: f)),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: lang / groesse * 30);
      final m = groesse / 30, passt = p.height * m <= hoch && p.minIntrinsicWidth * m <= lang;
      if (passt || groesse < 0.95) {
        c
          ..save()
          ..scale(m);
        p.paint(c, Offset(-p.width / 2, -p.height / 2));
        c.restore();
        p.dispose();
        return;
      }
      p.dispose();
    }
  }

  /// Das Schild über einem Regal.
  static void schild(Canvas c, WandSpiel w, int feld, {double hell = 0}) {
    final name = w.felder[feld];
    if (name.isEmpty) return;
    final s = Stift(c, 6711 + feld), m = Offset((feld + 0.5) * WandSpiel.feldBreite, -2.9), p = eckPfad(m, 17, 3, 0.5);
    if (hell > 0) {
      c.drawPath(
        p,
        Paint()
          ..color = golden.withValues(alpha: 0.7 * hell)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 1.6),
      );
    }
    s.metall(p, messing, h: 0.2);
    maleText(c, name, m, 2.1, const Color(0xFF2A1A0C), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w700);
  }

  /// Die Leiter, der Ursprung ist oben an der Schiene. [lang] ist die ganze Höhe der Wand.
  static void leiter(Canvas c, double lang) {
    final s = Stift(c, 6721);
    for (var y = 3.0; y < lang; y += 4) {
      s.strang(Path()..moveTo(-3.6, y)..lineTo(3.6, y), const Color(0xFF9A6A3A), 0.75, h: 0.7);
    }
    for (final x in const [-3.9, 3.9]) {
      s.strang(Path()..moveTo(x, -1.2)..lineTo(x, lang + 0.6), const Color(0xFFA8743F), 1.1, h: 1);
      s
        ..metall(eckPfad(Offset(x, -0.8), 1.8, 1.7, 0.4), messing, h: 0.4)
        ..koerper(kreisPfad(Offset(x, lang + 0.9), 1.1), const Color(0xFF2A2626), h: 0.5, glanz: 0.3)
        ..metall(kreisPfad(Offset(x, lang + 0.9), 0.4), messing, h: 0);
    }
  }

  /// Die Laterne hängt rechts an der Leiter.
  static void laterne(Canvas c, Offset o, double t) {
    final s = Stift(c, 6731), w = math.sin(t * 2.1) * 0.05;
    c
      ..save()
      ..translate(o.dx + 5.6, o.dy - 2.4)
      ..rotate(w);
    s
      ..strang(Path()..addArc(Rect.fromCircle(center: const Offset(0, 1.6), radius: 1.5), math.pi, math.pi), const Color(0xFF6A5030), 0.24, h: 0.2)
      ..metall(vieleck(const [Offset(-1.7, 3), Offset(1.7, 3), Offset(0.9, 1.6), Offset(-0.9, 1.6)]), const Color(0xFF8A6A34), h: 0.3)
      ..metall(eckPfad(const Offset(0, 7.6), 3.8, 1, 0.3), const Color(0xFF8A6A34), h: 0.4);
    c.drawRect(const Rect.fromLTRB(-1.45, 3, 1.45, 7.2), Paint()..shader = ui.Gradient.radial(const Offset(0, 5.6), 2.8, const [Color(0xFFFFF2C8), Color(0xFFFFC46A), Color(0xCCB86A20)], const [0, 0.5, 1]));
    for (final x in const [-1.5, 0.0, 1.5]) {
      s.strich(Offset(x, 3), Offset(x, 7.2), const Color(0xFF6A5030), 0.2);
    }
    c.restore();
  }

  /// Wo die Laterne nicht hinreicht, ist Nacht.
  static void dunkelheit(Canvas c, Rect alles, Offset licht, double r, double t) {
    final f = r * (1 + 0.012 * math.sin(t * 7.3) + 0.012 * math.sin(t * 11.9));
    c
      ..drawRect(alles, Paint()..shader = ui.Gradient.radial(licht, f, const [Color(0x00080403), Color(0x14080403), Color(0x8C080403), Color(0xD1080403)], const [0, 0.46, 0.78, 1]))
      ..drawCircle(
        licht,
        f * 0.8,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(licht, f * 0.8, const [Color(0x3DFFB45A), Color(0x14FFB45A), Color(0x00FFB45A)], const [0, 0.5, 1]),
      );
  }

  /// Das richtige Buch, aufgeschlagen, die Mitte ist der Ursprung. [auf] geht von 0 bis 1.
  static void aufgeschlagen(Canvas c, double auf, int farbe, {String bild = '', bool lesezeichen = true}) {
    final s = Stift(c, 6741), b = 15.0 * auf;
    s.koerper(Path()..addRRect(RRect.fromLTRBR(-b - 0.8, -10.8, b + 0.8, 10.8, const Radius.circular(0.8))), _farben[farbe], h: 1.6);
    for (final x in const [-1.0, 1.0]) {
      final r = x < 0 ? Rect.fromLTRB(-b, -10, 0, 10) : Rect.fromLTRB(0, -10, b, 10);
c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(b * x, 0), const [Color(0xFFBCA980), Color(0xFFF7EFDB), Color(0xFFF1E6CC)], const [0, 0.24, 1]));
    }
    if (auf < 0.6) return;
    final a = (auf - 0.6) / 0.4;
    c.saveLayer(const Rect.fromLTRB(-16, -11, 16, 11), Paint()..color = Color.fromRGBO(255, 255, 255, a));
    if (bild == 'holz') {
      _holzbuch(s);
      c.restore();
      return;
    }
    // Links ein Baum, mit der Feder gezeichnet, rechts ein paar Zeilen und Lesezeichen.
    const m = Offset(-7.6, 0), tinte = Color(0xFF4A3A28);
    if (Scherenmotiv.alle[bild] case final motiv?) {
      const q = 0.124;
      c
        ..save()
        ..translate(m.dx - 50 * q, -62.5 * q)
        ..scale(q)
        ..drawPath(motiv.pfad, Paint()..color = const Color(0xFF3E3630));
      c.restore();
    } else {
      s
        ..strich(m + const Offset(0, 7), m + const Offset(0, -1), tinte, 0.6)
        ..strich(m + const Offset(0, 1.6), m + const Offset(-2.4, -1.6), tinte, 0.3)
        ..strich(m + const Offset(0, 0.6), m + const Offset(2.6, -2.4), tinte, 0.3)
        ..strich(m + const Offset(-4, 7.1), m + const Offset(4.4, 7.1), tinte, 0.2);
      for (final (x, y, r) in const [(-2.8, -2.4, 2.4), (2.9, -2.8, 2.5), (0.0, -4.6, 3.2), (-1.6, -5.6, 2.4), (1.9, -5.8, 2.3), (0.0, -2.2, 2.2)]) {
        c.drawPath(s.klecks(m + Offset(x, y), r, r * 0.86, unruhe: 0.1), Paint()..color = const Color(0x596E8A52));
      }
      for (var i = 0; i < 130; i++) {
        final d = Offset.fromDirection(s.z.zwischen(0, 2 * math.pi), 4.9 * math.sqrt(s.z.zwischen(0, 1)));
        s.linie(Path()..addArc(Rect.fromCircle(center: m + const Offset(0, -3.9) + Offset(d.dx, d.dy * 0.82), radius: 0.62), s.z.zwischen(0, 6), 2.6), Color.fromRGBO(62, 88, 48, s.z.zwischen(0.4, 0.9)), 0.17);
      }
    }
    s.schrift(const Rect.fromLTRB(1.8, -8.2, 13.2, 7.6), 10, const Color(0xCC4A3A28), breite: 0.16, gedruckt: true);
    for (final (x, f) in lesezeichen ? const [(3.4, Color(0xFFE9DEC2)), (7.0, Color(0xFFDDD0AE)), (10.6, Color(0xFFEFE6CF))] : const <(double, Color)>[]) {
      s.papier(Path()..addRect(Rect.fromLTWH(x, -12.4, 1.5, 6)), f, h: 0.2, fasern: 6);
    }
    c.restore();
  }

  /// Kein Buch, nur ein Griff, der so tut: innen ein Brett mit einer Feder und einem Haken, rechts ein Satz in Tinte.
  static void _holzbuch(Stift s) {
    const holz = Color(0xFFB98A55), messing = Color(0xFFD0A54C);
    for (final x in const [-1.0, 1.0]) {
      final r = x < 0 ? const Rect.fromLTRB(-15, -10, -0.2, 10) : const Rect.fromLTRB(0.2, -10, 15, 10);
      s.koerper(Path()..addRect(r), x < 0 ? holz : ton(holz, 0.1), h: 0.3, glanz: 0.14, tief: 0.16);
      for (var i = 0; i < 9; i++) {
        final y = -9 + i * 2.2;
        s.linie(Path()..moveTo(r.left + 0.3, y)..cubicTo(r.left + 5, y + s.z.zwischen(-1, 1), r.right - 5, y + s.z.zwischen(-1, 1), r.right - 0.3, y + 0.2), const Color(0x44583414), 0.16);
      }
    }
    // Die Mulde mit der Feder: Wer zieht, spannt sie.
    s.koerper(Path()..addRRect(RRect.fromLTRBR(-12.4, -6.4, -2.8, 6.4, const Radius.circular(1))), const Color(0xFF4A2E18), h: 0, tief: 0.4);
    final feder = Path()..moveTo(-7.6, -5.6);
    for (var i = 0; i < 7; i++) {
      feder
        ..lineTo(-5.8, -4.9 + i * 0.9)
        ..lineTo(-9.4, -4.5 + i * 0.9);
    }
    feder.lineTo(-7.6, 2);
    s
      ..strang(feder, const Color(0xFFB9BEC2), 0.42, h: 0.4)
      ..strang(Path()..moveTo(-7.6, 1.8)..lineTo(-7.6, 3)..arcToPoint(const Offset(-5.2, 3.6), radius: const Radius.circular(1.5), clockwise: false), messing, 0.8, h: 0.4)
      ..metall(Path()..addOval(Rect.fromCircle(center: const Offset(-7.6, -5.7), radius: 0.8)), messing, h: 0.3);
    s.schrift(const Rect.fromLTRB(3, -3.4, 12.8, 1.8), 2, const Color(0xDD3A2A1A), breite: 0.3);
    final herz = Path()
      ..moveTo(7.8, 6.6)
      ..cubicTo(4.6, 4.4, 5.6, 2.4, 7.8, 3.8)
      ..cubicTo(10, 2.4, 11, 4.4, 7.8, 6.6)
      ..close();
    s.linie(herz, const Color(0xDD3A2A1A), 0.3);
  }

  /// Ein schmaler Streifen Papier, der zu Boden segelt.
  static void streifen(Canvas c, Offset o, double w, double kippt) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(1, 0.35 + 0.65 * kippt.abs());
    final s = Stift(c, 6751);
    s
      ..papier(Path()..addRect(const Rect.fromLTRB(-5.4, -0.95, 5.4, 0.95)), const Color(0xFFF3EAD2), h: 0.5, fasern: 10)
      ..schrift(const Rect.fromLTRB(-4.8, -0.7, 4.6, 0.7), 1, const Color(0xD92B2A3A), breite: 0.22);
    c.restore();
  }
}
