import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../kurbelrechner_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Oben oder links die Zettel, darunter oder daneben die Maschine. Sie ist 52 mal 44 eigene Einheiten groß, [o] ist ihre Ecke, [k] ihr Maß.
class Rechenplan {
  Rechenplan(Rect frei, this.g, this.n, {required this.vorrat}) {
    hoch = frei.height > frei.width * 0.9;
    final b = g.width, h = g.height;
    if (hoch) {
      e = math.min(b / 57, h / 123.5);
      k = math.min(1.04 * e, (h * 0.765 - frei.top - 25 * e) / 44);
      o = Offset(b / 2 - 26 * k, h * 0.765 - 44.4 * k);
      blaetter = Rect.fromLTRB(b / 2 - 27 * e, frei.top + 1.4 * e, b / 2 + 27 * e, o.dy - 2.2 * e);
    } else {
      e = math.min(b / 123.5, h / 57);
      k = math.min(1.12 * e, h * 0.78 / 44);
      o = Offset(b - 11 * e - 52 * k, h / 2 - 21.4 * k);
      blaetter = Rect.fromLTRB(3.4 * e, math.max(11.6 * e, h / 2 - 17 * e), o.dx - 3.4 * e, h / 2 + 14.5 * e);
    }
    final reihen = (n / 2).ceil(), spalten = n == 1 ? 1 : 2, bw = (blaetter.width - (spalten - 1) * 1.4 * e) / spalten, bh = math.min(15 * e, (blaetter.height - (reihen - 1) * 1.2 * e) / reihen);
    final top = blaetter.center.dy - (reihen * bh + (reihen - 1) * 1.2 * e) / 2;
    zettel = [
      if (vorrat)
        Rect.fromLTRB(blaetter.left + 16 * e, blaetter.top, math.min(blaetter.right, blaetter.left + 54 * e), blaetter.bottom)
      else
        for (var i = 0; i < n; i++)
          Rect.fromLTWH(blaetter.left + (i == n - 1 && n.isOdd ? (blaetter.width - bw) / 2 : (i % 2) * (bw + 1.4 * e)), top + (i ~/ 2) * (bh + 1.2 * e), bw, bh),
    ];
    flasche = Rect.fromLTRB(blaetter.left + 0.6 * e, blaetter.top, blaetter.left + 14 * e, blaetter.bottom);
  }

  final Size g;
  final int n;
  final bool vorrat;
  late final bool hoch;
  late final double e, k;
  late final Offset o;
  late final Rect blaetter, flasche;
  late final List<Rect> zettel;

  static double teil(Size g) => 0.42;

  // Von hier an in den Einheiten der Maschine.
  static const teilung = 4.8, einer = 31.2, schlitzOben = 10.2, schlitzUnten = 26.4, nabe = Offset(44.2, 17.4), arm = 7.0;
  static const plus = Offset(39.2, 28), minus = Offset(49.2, 28), leeren = Offset(5, 18.4);
  static const ziffer = Size(3.5, 4.8);

  Offset welt(Offset q) => o + q * k;
  Offset maschine(Offset p) => (p - o) / k;
  static double spalte(int stelle) => einer - teilung * stelle;
  static double schieber(double z) => schlitzOben + (schlitzUnten - schlitzOben) * z / 9;

  /// Wo der Griff der Kurbel ist. Unten ruht er, und im Uhrzeigersinn zählt sie dazu.
  static Offset griff(double w) => nabe + Offset(-math.sin(w * 2 * math.pi), math.cos(w * 2 * math.pi)) * arm;
  static double einerUnten(double schlitten) => einer + teilung * schlitten;

  /// Die Knöpfe am Schlitten: nach links, nach rechts, auf null.
  static Offset zurueck(double s) => Offset(einerUnten(s) - 19, 41);
  static Offset vor(double s) => Offset(einerUnten(s) - 9.8, 41);
  static Offset null_(double s) => Offset(einerUnten(s) + 6, 36);
}

abstract final class Rechenmaler {
  static const golden = Color(0xFFFFD98A), _tinte = Color(0xFF2E2A28), blau = Color(0xFF2B4C8C);

  static void tisch(Canvas c, Rechenplan p) => maleHolz(Stift(c, 6501), Path()..addRect((Offset.zero & p.g).inflate(3)), const Color(0xFF6A452C), h: 0);

  static TextPainter _setze(String t, double hoehe, Color f, String schrift, FontWeight dick) => TextPainter(
    text: TextSpan(text: t, style: TextStyle(fontFamily: schrift, fontSize: 30, height: 1.2, fontWeight: dick, color: f)),
    textDirection: TextDirection.ltr,
  )..layout();

  /// Eine Zeile, die sich klein macht, wenn sie nicht in [breite] passt. [rechts]: Sie endet bei [ort].
  static void zeile(Canvas c, String t, Offset ort, double hoehe, double breite, Color f, {String schrift = MSchriftFamilie.papierLesen, FontWeight dick = FontWeight.w500, bool rechts = false}) {
    final p = _setze(t, hoehe, f, schrift, dick), m = math.min(hoehe / 30, breite / p.width);
    c
      ..save()
      ..translate(ort.dx - (rechts ? p.width * m : 0), ort.dy - p.height * m / 2)
      ..scale(m);
    p.paint(c, Offset.zero);
    c.restore();
    p.dispose();
  }

  /// Eine Rechnung, die Ecke oben links ist der Ursprung.
  static void rechnung(Canvas c, Size g, int nr, {required String titel, required String posten, required String bezahlt}) {
    final s = Stift(c, 6511 + nr), q = math.min(g.height / 12.4, g.width / 25), w = g.width, m = 1.7 * q;
    // Unten ist sie gezackt, wie von einer Rolle abgerissen.
    final zacken = (w / (0.9 * q)).round(), pfad = Path()..moveTo(0, 0);
    pfad.lineTo(w, 0);
    for (var i = 0; i <= zacken; i++) {
      pfad.lineTo(w - w * i / zacken, g.height - (i.isEven ? 0.55 * q : 0));
    }
    s.papier(pfad..close(), const Color(0xFFF6EFDD), h: 0.5 * q);
    zeile(c, titel, Offset(m, 2.1 * q), 2.7 * q, w - 2 * m, _tinte, dick: FontWeight.w700);
    s.strich(Offset(m, 3.8 * q), Offset(w - m, 3.8 * q), const Color(0x802E2A28), 0.12 * q);
    zeile(c, posten, Offset(m, 5.4 * q), 2.1 * q, w - 2 * m, _tinte);
    zeile(c, bezahlt, Offset(m, 7.8 * q), 2.1 * q, w - 2 * m, _tinte);
  }

  /// Zehn Striche je Reihe, einer für jeden Tag. Liefert, wo sie stehen.
  static List<Offset> strichliste(Canvas? c, Size g, int stueck, {String titel = ''}) {
    final q = math.min(g.height / 27, g.width / 36), oben = 5.4 * q, dy = (g.height - oben - 1.8 * q) / (stueck / 10).ceil(), dx = (g.width - 5 * q) / 10;
    final orte = [for (var i = 0; i < stueck; i++) Offset(2.5 * q + dx * (i % 10 + 0.5), oben + dy * (i ~/ 10 + 0.5))];
    if (c != null) {
      final s = Stift(c, 6531);
      s.papier(Path()..addRect(Offset.zero & g), const Color(0xFFF3EBD6), h: 0.5 * q);
      zeile(c, titel, Offset(2.5 * q, 2.7 * q), 3 * q, g.width - 5 * q, _tinte, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
      for (var y = oben; y < g.height - 1.2 * q; y += dy) {
        s.strich(Offset(2 * q, y), Offset(g.width - 2 * q, y), const Color(0x406080A8), 0.1 * q);
      }
      for (final o in orte) {
        s.strich(o + Offset(0.22 * q, -0.3 * dy), o + Offset(-0.22 * q, 0.3 * dy), _tinte, 0.26 * q);
      }
    }
    return orte;
  }

  /// Eine braune Apothekerflasche. [voll] geht von 0 bis 1, [strich] ist der Kreidestrich von heute.
  static void flasche(Canvas c, Rect r, double voll, double? strich, String schild, double t, {bool trifft = false}) {
    final s = Stift(c, 6541), e = r.width / 13.4, m = r.center.dx, unten = r.bottom - 0.8 * e, schulter = r.top + 7.6 * e;
    final leib = Path()
      ..moveTo(m - 1.9 * e, r.top + 2.6 * e)
      ..lineTo(m + 1.9 * e, r.top + 2.6 * e)
      ..lineTo(m + 1.9 * e, r.top + 5 * e)
      ..cubicTo(m + 2 * e, r.top + 6.4 * e, m + 5.8 * e, r.top + 6 * e, m + 5.8 * e, schulter + 1.6 * e)
      ..lineTo(m + 5.8 * e, unten - 1.2 * e)
      ..quadraticBezierTo(m + 5.8 * e, unten, m + 4.6 * e, unten)
      ..lineTo(m - 4.6 * e, unten)
      ..quadraticBezierTo(m - 5.8 * e, unten, m - 5.8 * e, unten - 1.2 * e)
      ..lineTo(m - 5.8 * e, schulter + 1.6 * e)
      ..cubicTo(m - 5.8 * e, r.top + 6 * e, m - 2 * e, r.top + 6.4 * e, m - 1.9 * e, r.top + 5 * e)
      ..close();
    double hoehe(double v) => unten - 0.7 * e - (unten - 0.7 * e - schulter - 1.2 * e) * v;
    s
      ..schatten(leib, h: 0.9 * e, staerke: 0.6)
      ..glas(leib, const Color(0xFF9A5B22), h: 0, dichte: 0.42);
    c
      ..save()
      ..clipPath(leib);
    if (voll > 0) {
      final y = hoehe(voll), welle = Path()..moveTo(r.left, y);
      for (var x = 0.0; x <= 1.001; x += 0.1) {
        welle.lineTo(r.left + r.width * x, y + math.sin(x * 9 + t * 3) * 0.12 * e);
      }
      welle
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.left, r.bottom)
        ..close();
      c.drawPath(welle, Paint()..shader = ui.Gradient.linear(Offset(r.left, y), Offset(r.right, y), const [Color(0xE64A230C), Color(0xE67A3E14), Color(0xE6401C08)], const [0, 0.35, 1]));
      c.drawLine(Offset(r.left, y), Offset(r.right, y), Paint()..strokeWidth = 0.22 * e..color = const Color(0xB3E8A860));
    }
    c.drawRect(Rect.fromLTWH(m - 4.6 * e, schulter + 0.6 * e, 0.8 * e, unten - schulter - 3 * e), Paint()..color = const Color(0x66FFFFFF)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.25 * e));
    c.restore();
    // Der Korken, und das Schild mit der Zahl.
    s
      ..koerper(eckPfad(Offset(m, r.top + 1.4 * e), 3.2 * e, 2.8 * e, 0.4 * e), const Color(0xFFC79A63), h: 0.2 * e)
      ..metall(eckPfad(Offset(m, r.top + 2.9 * e), 4.6 * e, 0.9 * e, 0.4 * e), const Color(0xFFA9703A), h: 0.1 * e);
    final feld = Rect.fromCenter(center: Offset(m, unten - 4 * e), width: 8.4 * e, height: 4.2 * e);
    s.papier(Path()..addRRect(RRect.fromRectAndRadius(feld, Radius.circular(0.5 * e))), const Color(0xFFF4EBD2), h: 0.1 * e, fasern: 20);
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(feld.deflate(0.45 * e), Radius.circular(0.3 * e))), const Color(0xFF8C6A3A), 0.12 * e);
    zeile(c, schild, Offset(feld.right - 1 * e, feld.center.dy), 3 * e, 6.6 * e, _tinte, rechts: true, dick: FontWeight.w700);
    if (strich != null) {
      final y = hoehe(strich), f = trifft ? golden : const Color(0xFFF7F4EA);
      if (trifft) c.drawLine(Offset(m - 6.6 * e, y), Offset(m + 6.6 * e, y), Paint()..strokeWidth = 1.4 * e..color = const Color(0x80FFD98A)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.7 * e));
      for (var i = 0; i < 9; i++) {
        final x = m - 5.6 * e + 11.2 * e * i / 9;
        s.strich(Offset(x, y + s.z.zwischen(-0.1, 0.1) * e), Offset(x + 0.95 * e, y + s.z.zwischen(-0.1, 0.1) * e), f.withValues(alpha: s.z.zwischen(0.75, 1)), 0.34 * e);
      }
      s.strich(Offset(m + 5.2 * e, y), Offset(m + 6.8 * e, y - 0.9 * e), f, 0.3 * e);
      s.strich(Offset(m + 5.2 * e, y), Offset(m + 6.8 * e, y + 0.9 * e), f, 0.3 * e);
    }
  }

  /// Was unten auf der Rechnung steht: die richtige Summe, in Juttas Blau, und was noch fehlt.
  static void ergebnis(Canvas c, Rect r, {required String summe, String? rest, required bool gut, required double da}) {
    final q = math.min(r.height / 12.4, r.width / 25), y = r.bottom - 2.4 * q, f = blau.withValues(alpha: da);
    zeile(c, summe, Offset(r.right - (gut ? 4.6 : 1.8) * q, y), 3.2 * q, 10.5 * q, f, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, rechts: true);
    if (gut) {
      c.drawPath(
        Path()
          ..moveTo(r.right - 3.9 * q, y)
          ..lineTo(r.right - 2.9 * q, y + 1 * q)
          ..lineTo(r.right - 1.2 * q, y - 1.8 * q),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5 * q
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF3C7A4A).withValues(alpha: da),
      );
    } else if (rest != null) {
      zeile(c, rest, Offset(r.left + 1.7 * q, y), 2.8 * q, 11 * q, const Color(0xFFB5622A).withValues(alpha: da), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
    }
  }

  /// Eine Klammer aus Messing: Dieser Zettel ist dran.
  static void klammer(Canvas c, Rect r, double e) {
    final s = Stift(c, 6551), m = Offset(r.center.dx, r.top + 0.1 * e);
    s
      ..metall(eckPfad(m, 5.4 * e, 1.9 * e, 0.5 * e), const Color(0xFFC79A3F), h: 0.3 * e)
      ..metall(kreisPfad(m + Offset(-1.5 * e, 0), 0.5 * e), const Color(0xFFE6C77C), h: 0)
      ..metall(kreisPfad(m + Offset(1.5 * e, 0), 0.5 * e), const Color(0xFFE6C77C), h: 0);
  }

  // ---------------------------------------------------------------- die Maschine, in ihren eigenen Einheiten

  /// Alles, was sich nicht bewegt.
  static void gehaeuse(Canvas c, Color farbe, String marke, int komma) {
    final s = Stift(c, 6601), leib = Path()
      ..moveTo(1, 44)
      ..lineTo(1, 6)
      ..quadraticBezierTo(1, 1, 6, 1)
      ..lineTo(46, 1)
      ..quadraticBezierTo(51.4, 1, 51.4, 6)
      ..lineTo(51.4, 44)
      ..close();
    // Der Sockel, dann der Guss mit goldenem Zierstrich.
    s
      ..koerper(eckPfad(const Offset(26, 43), 54, 3.4, 1.2), ton(farbe, -0.45), h: 1.2)
      ..koerper(leib, farbe, glanz: 0.22, tief: 0.4, h: 1);
    final b = leib.getBounds();
    c.drawPath(leib, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0x40FFFFFF), Color(0x00FFFFFF), Color(0x33000000), Color(0x59000000)], const [0, 0.22, 0.62, 1]));
    s.linie(
      Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(2.2, 2.2, 50.2, 30.3), const Radius.circular(4))),
      const Color(0xB3D9B25A),
      0.2,
    );
    // Eine Platte aus Nickel mit einem Schlitz je Stelle.
    const platte = Rect.fromLTRB(9.2, 3, 34.4, 27.8);
    maleBlech(s, Path()..addRRect(RRect.fromRectAndRadius(platte, const Radius.circular(1.2))), const Color(0xFFB9B6AC), h: 0.3);
    for (var i = 0; i < RechenSpiel.stellen; i++) {
      final x = Rechenplan.spalte(i);
      _fenster(s, Offset(x, 6), Rechenplan.ziffer);
      final schlitz = RRect.fromLTRBR(x - 0.55, Rechenplan.schlitzOben - 0.7, x + 0.55, Rechenplan.schlitzUnten + 0.7, const Radius.circular(0.55));
      c.drawRRect(schlitz.inflate(0.18), Paint()..color = const Color(0xFF6E6B63));
      c.drawRRect(schlitz, Paint()..color = const Color(0xFF17161A));
      for (var z = 0; z <= 9; z++) {
        maleText(c, '$z', Offset(x - 1.55, Rechenplan.schieber(z.toDouble())), 1.55, const Color(0xFF35322E), dick: FontWeight.w700);
      }
    }
    if (komma > 0) s.metall(kreisPfad(Offset(Rechenplan.spalte(komma) + Rechenplan.teilung / 2, 8.1), 0.7), const Color(0xFFC07A48), h: 0.15);
    // Zählwerk über der Kurbel, die Nabe, und die beiden Knöpfe mit den Pfeilen.
    maleBlech(s, eckPfad(const Offset(44.2, 5.6), 11.6, 5.4, 1), const Color(0xFFB9B6AC), h: 0.2);
    for (var i = 0; i < 3; i++) {
      _fenster(s, Offset(47.6 - 3.4 * i, 5.6), const Size(2.6, 3.6));
    }
    c.drawCircle(Rechenplan.nabe, 5.6, Paint()..shader = ui.Gradient.radial(Rechenplan.nabe, 5.6, const [Color(0x33000000), Color(0x14000000), Color(0x00000000)], const [0, 0.8, 1]));
    for (var i = 0; i < 20; i++) {
      final d = Offset.fromDirection(i / 20 * 2 * math.pi);
      s.strich(Rechenplan.nabe + d * 4.6, Rechenplan.nabe + d * 5.2, const Color(0x99D9B25A), 0.16);
    }
    _knopf(s, Rechenplan.plus, 2.1, const Color(0xFFD0A24A));
    _knopf(s, Rechenplan.minus, 2.1, const Color(0xFFB9B6AC));
    final f = Paint()
      ..strokeWidth = 0.5
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2A2220);
    c
      ..drawLine(Rechenplan.plus - const Offset(1, 0), Rechenplan.plus + const Offset(1, 0), f)
      ..drawLine(Rechenplan.plus - const Offset(0, 1), Rechenplan.plus + const Offset(0, 1), f)
      ..drawLine(Rechenplan.minus - const Offset(1, 0), Rechenplan.minus + const Offset(1, 0), f);
    // Links: alle Schieber auf null.
    _knopf(s, Rechenplan.leeren, 2.6, const Color(0xFFC07A48));
    maleText(c, '0', Rechenplan.leeren, 3, const Color(0xFF2A1A12), dick: FontWeight.w800);
    maleText(c, marke, const Offset(21.8, 29.1), 1.9, const Color(0xFFD9B25A), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w700);
    // Die Schiene für den Schlitten.
    c.drawRect(const Rect.fromLTRB(1, 31, 51.4, 42.2), Paint()..color = const Color(0xFF141216));
    s.metall(eckPfad(const Offset(26.2, 42.2), 51, 0.9, 0.3), const Color(0xFF9A9890), h: 0.1);
  }

  static void _fenster(Stift s, Offset m, Size g) {
    s.metall(eckPfad(m, g.width + 0.8, g.height + 0.8, 0.5), const Color(0xFF8F8C84), h: 0);
    s.c.drawRect(Rect.fromCenter(center: m, width: g.width, height: g.height), Paint()..color = const Color(0xFF121114));
  }

  static void _knopf(Stift s, Offset m, double r, Color f) => s
    ..metall(kreisPfad(m, r), f, h: 0.35)
    ..linie(kreisPfad(m, r * 0.8), ton(f, -0.3).withValues(alpha: 0.6), 0.12);

  /// Der Schlitten, der Ursprung ist die Mitte seiner Einer.
  static void schlitten(Canvas c, int komma) {
    final s = Stift(c, 6651), r = RRect.fromLTRBR(-31.6, -4.6, 9.2, 7.2, const Radius.circular(1));
    maleBlech(s, Path()..addRRect(r), const Color(0xFFC9C5B8), h: 0.6);
    for (var i = 0; i < RechenSpiel.fenster; i++) {
      _fenster(s, Offset(-Rechenplan.teilung * i, 0), Rechenplan.ziffer);
      // Jede Stelle hat oben einen kleinen Zeiger zu dem Schieber, der sie dreht.
      c.drawPath(vieleck([Offset(-Rechenplan.teilung * i - 0.6, -3.2), Offset(-Rechenplan.teilung * i + 0.6, -3.2), Offset(-Rechenplan.teilung * i, -4.2)]), Paint()..color = const Color(0xFF6B4A22));
    }
    if (komma > 0) s.metall(kreisPfad(Offset(-Rechenplan.teilung * (komma - 0.5), 2.1), 0.7), const Color(0xFFC07A48), h: 0.15);
    for (final (x, r) in const [(-19.0, -1.0), (-9.8, 1.0)]) {
      final m = Offset(x, 5);
      s.koerper(eckPfad(m, 7.4, 3, 1), const Color(0xFF3A3436), h: 0.2, glanz: 0.3);
      c.drawPath(vieleck([m + Offset(1.3 * r, 0), m + Offset(-0.9 * r, -1), m + Offset(-0.9 * r, 1)]), Paint()..color = const Color(0xFFF3E6C4));
    }
    _knopf(s, const Offset(6, 0), 2.4, const Color(0xFFC07A48));
    maleText(c, '0', const Offset(6, 0), 2.8, const Color(0xFF2A1A12), dick: FontWeight.w800);
  }

  /// Der Knopf eines Schiebers.
  static void griff(Canvas c, Offset m, {bool gehalten = false}) {
    final s = Stift(c, 6661);
    s
      ..metall(eckPfad(m, 3, 1.5, 0.7), gehalten ? const Color(0xFFFFD98A) : const Color(0xFFD0A24A), h: 0.35)
      ..strich(m - const Offset(0.8, 0), m + const Offset(0.8, 0), const Color(0x99402A10), 0.2);
  }

  static void kurbel(Canvas c, double w, {bool gehalten = false}) {
    final s = Stift(c, 6671), a = Rechenplan.nabe, g = Rechenplan.griff(w), d = (g - a) / (g - a).distance, q = Offset(-d.dy, d.dx);
    s
      ..metall(vieleck([a - d * 1.6 + q * 1.1, a - d * 1.6 - q * 1.1, g - q * 0.75, g + q * 0.75]), const Color(0xFFBEBBB2), h: 0.8)
      ..metall(kreisPfad(a, 1.9), const Color(0xFFD0A24A), h: 0.4)
      ..kreis(a, 0.5, const Color(0xFF4A3414))
      ..koerper(kreisPfad(g, 2.3), gehalten ? const Color(0xFF8A4A2A) : const Color(0xFF6A3820), h: 0.9, glanz: 0.4)
      ..kreis(g - const Offset(0.7, 0.8), 0.6, const Color(0x73FFFFFF));
  }

  /// Ein Streifen mit den Ziffern 0 bis 9 und noch einmal 0, jede ein Feld hoch.
  static void ziffern(Canvas c) {
    const z = Rechenplan.ziffer;
    c.drawRect(Rect.fromLTWH(0, 0, z.width, z.height * 11), Paint()..color = const Color(0xFF1B191D));
    for (var i = 0; i < 11; i++) {
      maleText(c, '${i % 10}', Offset(z.width / 2, z.height * (i + 0.5)), 4.4, const Color(0xFFF7F1E0), dick: FontWeight.w700);
    }
  }

  /// Eine Ziffernrolle. [v] ist, was sie zeigt, auch zwischen zwei Ziffern.
  static void rolle(Canvas c, ui.Image streifen, Offset m, double v, {Size g = Rechenplan.ziffer, double hell = 0}) {
    final h = streifen.height / 11, r = Rect.fromCenter(center: m, width: g.width, height: g.height), w = (v % 10 + 10) % 10;
    c
      ..drawImageRect(streifen, Rect.fromLTWH(0, h * w, streifen.width.toDouble(), h), r, Paint()..filterQuality = FilterQuality.medium)
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xB3000000), Color(0x00000000), Color(0x00000000), Color(0x99000000)], const [0, 0.26, 0.72, 1]));
    if (hell > 0) {
      c
        ..drawRect(
          r.inflate(0.5),
          Paint()
            ..color = golden.withValues(alpha: hell)
            ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 1.1),
        )
        ..drawRect(
          r,
          Paint()
            ..blendMode = BlendMode.plus
            ..color = golden.withValues(alpha: 0.22 * hell),
        );
    }
  }
}
