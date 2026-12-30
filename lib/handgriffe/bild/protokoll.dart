import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import '../protokoll_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'mime.dart';
import 'stift.dart';

/// Wo was ist: die Schreibmaschine mit dem Blatt darin, und die Zettel. Hochkant liegen sie davor, quer daneben.
class Protokollplan {
  Protokollplan(Rect frei, this.g, this.zahl) {
    hoch = frei.height > frei.width * 0.9;
    final w = g.width * teil(g), oben = hoch ? frei.top - 1 : 1.5, unten = hoch ? math.min(g.height * 0.805, frei.bottom + 2) : g.height - 1.5;
    platz = hoch ? Rect.fromLTRB(0, oben, g.width, unten) : Rect.fromLTRB(w, oben, g.width, unten);
    k = math.min(platz.width / 57.5, platz.height / (hoch ? 72 : 64));
    walze = platz.bottom - 46.5 * k;
    x = platz.center.dx;
    cw = math.max(1.12, 1.25 * k);
    if (hoch) {
      zettel = Rect.fromLTRB(1.4, walze + 4.6 * k, g.width - 1.4, platz.bottom + 1);
      halter = Rect.fromLTWH(math.max(1.4, x - 30), oben + 1, math.min(g.width - 2.8, 60), 8.6);
    } else {
      zettel = Rect.fromLTRB(2, frei.top - 1.5, w - 1.6, g.height * (g.width > g.height * 1.9 ? 0.79 : 0.86));
      halter = Rect.fromLTWH(zettel.left, zettel.top + 1, zettel.width, math.min(13, zettel.height * 0.4));
    }
    zeilen = (zahl / 2).ceil();
    feld = Size(zettel.width / 2, math.min(zettel.height / zeilen, hoch ? 11.5 : 12));
  }

  /// Quer bekommt die linke Seite diesen Teil der Breite.
  static double teil(Size g) => 0.44;

  final Size g;
  final int zahl;
  late final bool hoch;

  /// Wo die Maschine steht, wo die Zettel liegen, und wo der steckt, der gerade dran ist.
  late final Rect platz, zettel, halter;

  /// Maßstab der Maschine, Zeichenbreite, Mitte und die Zeile, auf der geschrieben wird.
  late final double k, cw, x, walze;
  late final int zeilen;
  late final Size feld;

  double get zeile => cw * 2.15;
  double get blattbreite => cw * (ProtokollSpiel.spalten + 5);
  /// Bis hier hinauf reicht das Blatt, darüber biegt es sich weg.
  double get kante => hoch ? platz.top : 5.8;
  Offset get punkt => Offset(x, walze - zeile * 0.42);
  Offset get spule => Offset(x - 20.5 * k, walze + 8.4 * k);

  Size get karte => Size(feld.width - 1.2, feld.height - 1);
  Offset ort(int i) => Offset(zettel.left + (i == zahl - 1 && zahl.isOdd ? (hoch ? 1 : 0.5) : i % 2 + 0.5) * feld.width, zettel.top + (i ~/ 2 + 0.5) * feld.height);

  Offset taste(int i) {
    final (r, s) = i < 11 ? (0, i) : (i < 22 ? (1, i - 11) : (2, i - 22));
    return Offset(x + (-24.4 + s * 4.75 + const [0.0, 1.1, 2.6][r]) * k, walze + (25.6 + r * 5.5) * k);
  }

  static const reihen = 'QWERTZUIOPÜASDFGHJKLÖÄYXCVBNM,.-';

  /// Welche Taste ein Zeichen anschlägt. Was es auf der Maschine nicht gibt, sitzt auf dem Strich, der Zwischenraum auf der Leiste.
  static int nummer(String z) {
    final i = reihen.indexOf(z.toUpperCase());
    return z == ' ' ? 32 : (i < 0 ? 31 : i);
  }

  /// -1: linke Hand, 1: rechte Hand.
  static int hand(int taste) => taste == 32 ? 0 : ((taste < 11 ? taste : (taste < 22 ? taste - 11 : taste - 22)) < 5 ? -1 : 1);

  /// Wo der Kopf des Hebels ruht, der zu einer Taste gehört.
  Offset hebel(int i) {
    final a = math.pi * (0.94 - 0.88 * ((taste(i).dx - x) / (50 * k) + 0.5).clamp(0.0, 1.0));
    return Offset(x + 13.4 * k * math.cos(a), walze + 6.4 * k + 10.6 * k * math.sin(a));
  }

  Offset lager(int i) => Offset.lerp(Offset(x, walze + 6.4 * k), hebel(i), 0.3)!;
}

/// Eine Zeile auf dem Blatt: aus welchem Satz, die wievielte davon, und wie weit unter dem Kopf.
typedef Blattzeile = ({int satz, int zeile, double y});

abstract final class Protokollmaler {
  static const lack = Color(0xFF7FA393), _chrom = Color(0xFFC9CED0), _band = Color(0xFF1C1B1D);

  static final _zeichen = <(String, int), TextPainter>{};

  /// Ein getippter Buchstabe. Jeder sitzt ein klein wenig anders.
  static void buchstabe(Canvas c, String z, Offset mitte, double cw, double tinte, int same) {
    final a = (tinte * 1.5).clamp(0.06, 0.92), stufe = (a * 12).round();
    final t = _zeichen[(z, stufe)] ??= TextPainter(text: TextSpan(text: z, style: TextStyle(fontFamily: MSchriftFamilie.papierMaschine, fontSize: 20, color: Color.fromRGBO(34, 32, 40, stufe / 12))), textDirection: TextDirection.ltr)..layout();
    final m = cw * 1.72 / 20;
    c
      ..save()
      ..translate(mitte.dx, mitte.dy + ((same * 7919) % 13 - 6) * 0.012 * cw)
      ..scale(m);
    t.paint(c, Offset(-t.width / 2, -t.height / 2));
    c.restore();
  }

  static TextPainter _text(String t, double grad, Color f, {String? schrift, FontWeight dicke = FontWeight.w600, double breit = double.infinity, TextAlign lage = TextAlign.center}) =>
      TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: schrift ?? MSchriftFamilie.papierHand, fontSize: grad, height: 1.06, fontWeight: dicke, color: f)), textAlign: lage, textDirection: TextDirection.ltr)..layout(maxWidth: breit);

  /// Das Vereinsheim am Morgen: Bretter, ein Fenster zum Garten, und der Tisch, auf dem die Maschine steht.
  static void raum(Canvas c, Protokollplan p) {
    final s = Stift(c, 611), z = s.z, b = Rect.fromLTRB(p.hoch ? -1 : p.platz.left, -1, p.g.width + 1, p.walze + 9 * p.k);
    maleHolz(s, Path()..addRect(Offset.zero & p.g), const Color(0xFF4A3426), h: 0);
    c
      ..save()
      ..clipRect(b)
      ..drawRect(b, Paint()..color = const Color(0xFF6D5A48));
    for (var y = b.top; y < b.bottom; y += 4.4) {
      s
        ..strich(Offset(b.left, y), Offset(b.right, y), const Color(0x55271A10), 0.35)
        ..strich(Offset(b.left, y + 0.4), Offset(b.right, y + 0.4), const Color(0x22FFFFFF), 0.2);
    }
    final f = Rect.fromCenter(center: Offset(p.x, b.top + (b.height) * 0.42), width: math.min(p.platz.width * 0.86, 62), height: b.height * 0.74);
    s.koerper(Path()..addRect(f.inflate(1.4)), const Color(0xFFE6DFD0), h: 0.6);
    c
      ..save()
      ..clipRect(f)
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFFB9D8E4), Color(0xFFEAF0D2)]));
    for (var i = 0; i < 26; i++) {
      final o = Offset(z.zwischen(f.left, f.right), f.bottom - z.zwischen(0, f.height * 0.34));
      s.hauch(o, z.zwischen(3, 7), [const Color(0xAA7C9B5E), const Color(0xAA5E8152), const Color(0xAA94AE6B)][i % 3]);
    }
    // Rechts der Flieder.
    for (var i = 0; i < 46; i++) {
      final a = z.zwischen(0, 6.28), r = z.zwischen(0, 1);
      final o = Offset(f.right - 6 + math.cos(a) * 9 * r, f.bottom - f.height * 0.42 + math.sin(a) * f.height * 0.3 * r);
      s.kreis(o, z.zwischen(0.5, 1.3), [const Color(0xCCB79CCB), const Color(0xCC9C80B8), const Color(0xCC6F8E5A), const Color(0xCCD3BFE0)][i % 4]);
    }
    c.restore();
    s
      ..strich(Offset(f.center.dx, f.top), Offset(f.center.dx, f.bottom), const Color(0xFFE6DFD0), 1)
      ..strich(Offset(f.left, f.top + f.height * 0.38), Offset(f.right, f.top + f.height * 0.38), const Color(0xFFE6DFD0), 1);
    c
      ..drawRect(b, Paint()..shader = ui.Gradient.radial(Offset(f.center.dx, f.bottom), math.max(b.width, b.height), const [Color(0x00000000), Color(0x99160F0A)]))
      ..restore();
    s.strich(Offset(b.left, b.bottom), Offset(b.right, b.bottom), const Color(0xFF2C1D14), 0.7);
    if (!p.hoch) {
      final l = Rect.fromLTRB(-1, -1, p.platz.left, p.g.height + 1);
      maleHolz(s, Path()..addRect(l), const Color(0xFF33251C), h: 0);
      s.strich(l.topRight, l.bottomRight, const Color(0xFF17100C), 0.8);
    }
    // Unter der Maschine ist es dunkler.
    s.hauch(Offset(p.x, p.platz.bottom - 3 * p.k), 38 * p.k, const Color(0x77000000));
  }

  /// Der Wagen ohne das Blatt: die Walze mit ihren Knöpfen. Null ist die Mitte der Schreibzeile.
  static void wagen(Canvas c, Protokollplan p) {
    final s = Stift(c, 620), k = p.k, h = p.blattbreite / 2 + 2 * k, o = p.zeile * 0.42;
    for (final d in const [-1.0, 1.0]) {
      s
        ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(d * (h + 1.6 * k), o + 2 * k), width: 3.4 * k, height: 2.2 * k), Radius.circular(0.5 * k))), _chrom, h: 0.3)
        ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(d * (h + 4.2 * k), o + 2 * k), width: 2.8 * k, height: 4.4 * k), Radius.circular(0.9 * k))), const Color(0xFF2A2A2D), h: 0.4);
    }
    s
      ..koerper(Path()..addRRect(RRect.fromLTRBR(-h, o - 0.2 * k, h, o + 4.4 * k, Radius.circular(1.4 * k))), const Color(0xFF29292C), h: 0.6)
      ..strich(Offset(-h + k, o + 1 * k), Offset(h - k, o + 1 * k), const Color(0x44FFFFFF), 0.4 * k)
      // Der Hebel, mit dem man den Wagen zurückschiebt.
      ..linie(Path()
        ..moveTo(-h - 0.4 * k, o + 0.4 * k)
        ..quadraticBezierTo(-h - 2.4 * k, o - 3.4 * k, -h + 1.2 * k, o - 5.8 * k), const Color(0xFF6F7678), 1.3 * k)
      ..linie(Path()
        ..moveTo(-h - 0.5 * k, o + 0.2 * k)
        ..quadraticBezierTo(-h - 2.5 * k, o - 3.5 * k, -h + 1.1 * k, o - 5.9 * k), _chrom, 0.7 * k);
  }

  /// Das leere Blatt, [h] hoch. Null ist oben in der Mitte.
  static void blatt(Canvas c, Protokollplan p, double h) {
    Stift(c, 630).papier(Path()..addRect(Rect.fromLTRB(-p.blattbreite / 2, 0, p.blattbreite / 2, h)), const Color(0xFFF7F2E4), h: 0.7);
  }

  /// Die Maschine von vorn, mit allen Tasten in Ruhe.
  static void maschine(Canvas c, Protokollplan p, {Color lack = Protokollmaler.lack}) {
    final s = Stift(c, 640), k = p.k, x = p.x, w = p.walze;
    final koerper = Path()
      ..moveTo(x - 25 * k, w + 3.2 * k)
      ..lineTo(x + 25 * k, w + 3.2 * k)
      ..quadraticBezierTo(x + 27.4 * k, w + 3.4 * k, x + 27.6 * k, w + 7 * k)
      ..lineTo(x + 28.4 * k, w + 43 * k)
      ..quadraticBezierTo(x + 28.4 * k, w + 46 * k, x + 25 * k, w + 46 * k)
      ..lineTo(x - 25 * k, w + 46 * k)
      ..quadraticBezierTo(x - 28.4 * k, w + 46 * k, x - 28.4 * k, w + 43 * k)
      ..lineTo(x - 27.6 * k, w + 7 * k)
      ..quadraticBezierTo(x - 27.4 * k, w + 3.4 * k, x - 25 * k, w + 3.2 * k)
      ..close();
    s.koerper(koerper, lack, h: 1.2, glanz: 0.2);
    // Das Loch, in dem die Hebel liegen.
    final loch = Path()
      ..moveTo(x - 16 * k, w + 3.4 * k)
      ..lineTo(x + 16 * k, w + 3.4 * k)
      ..cubicTo(x + 17 * k, w + 14 * k, x + 10 * k, w + 19.6 * k, x, w + 19.6 * k)
      ..cubicTo(x - 10 * k, w + 19.6 * k, x - 17 * k, w + 14 * k, x - 16 * k, w + 3.4 * k)
      ..close();
    c
      ..drawPath(loch, Paint()..color = const Color(0xFF1B1D1D))
      ..drawPath(loch, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6 * k
        ..color = ton(lack, -0.42));
    for (var i = 0; i < 32; i++) {
      hebel(c, p, i, 0);
    }
    // Zwei Spulen, dazwischen läuft das Band an der Schreibstelle vorbei.
    for (final d in const [-1.0, 1.0]) {
      final o = Offset(x + d * 20.5 * k, p.spule.dy);
      s
        ..koerper(kreisPfad(o, 5 * k), ton(lack, -0.34), h: 0.2)
        ..linie(Path()
          ..moveTo(o.dx - d * 2.4 * k, o.dy - 3 * k)
          ..lineTo(x + d * 3 * k, w + 1 * k), _band, 0.7 * k);
    }
    s.koerper(vieleck([Offset(x - 2.6 * k, w + 3.6 * k), Offset(x - 2.2 * k, w + 0.6 * k), Offset(x + 2.2 * k, w + 0.6 * k), Offset(x + 2.6 * k, w + 3.6 * k)]), _chrom, h: 0.2);
    final feld = Path()..addRRect(RRect.fromLTRBR(x - 27.2 * k, w + 22 * k, x + 27.2 * k, w + 44.8 * k, Radius.circular(2 * k)));
    c.drawPath(feld, Paint()..color = ton(lack, -0.46));
    for (var i = 0; i < 33; i++) {
      taste(c, p, i, false);
    }
  }

  static void taste(Canvas c, Protokollplan p, int i, bool unten, {double glimmt = 0}) {
    final k = p.k;
    if (i == 32) {
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(p.x, p.walze + (42.2 + (unten ? 0.5 : 0)) * k), width: 25 * k, height: 2.9 * k), Radius.circular(1.2 * k));
      c
        ..drawRRect(r.shift(Offset(0, unten ? 0.2 * k : 0.6 * k)), Paint()..color = const Color(0x88000000))
        ..drawRRect(r, Paint()..color = unten ? const Color(0xFFD9CFB6) : const Color(0xFFF0E8D3));
      return;
    }
    final o = p.taste(i) + Offset(0, unten ? 0.6 * k : 0), r = 2.05 * k;
    c
      ..drawCircle(o + Offset(0, unten ? 0.25 * k : 0.8 * k), r, Paint()..color = const Color(0x99000000))
      ..drawCircle(o, r, Paint()..color = const Color(0xFF8D9294))
      ..drawCircle(o, r * 0.86, Paint()..color = unten ? const Color(0xFFD9CFB6) : const Color(0xFFF3ECD9));
    if (glimmt > 0) {
      c.drawCircle(o, r + 0.5 * k, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8 * k
        ..color = Color.fromRGBO(140, 240, 155, glimmt));
    }
    final t = _text(Protokollplan.reihen[i], 2.3 * k, const Color(0xFF3A362F), schrift: MSchriftFamilie.papierMaschine);
    t
      ..paint(c, o - Offset(t.width / 2, t.height / 2 - 0.12 * k))
      ..dispose();
  }

  /// Ein Typenhebel: [auf] 0 ruht er im Korb, bei 1 schlägt er an.
  static void hebel(Canvas c, Protokollplan p, int i, double auf, {int fest = 0, double zittert = 0}) {
    // Verhakt liegen sie über Kreuz: Der von links lehnt nach rechts und umgekehrt.
    final k = p.k, kopf = fest == 0 ? Offset.lerp(p.hebel(i), p.punkt, auf)! : p.punkt + Offset(-fest * 2 + zittert, 1.6) * k, l = fest == 0 ? p.lager(i) : Offset(p.x + fest * 5 * k, p.walze + 10.5 * k), f = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (fest != 0 ? 0.9 : (auf > 0 ? 0.6 : 0.36)) * k
      ..color = auf > 0 ? const Color(0xFFE3E7E8) : const Color(0xFF7C8284);
    if (fest != 0) {
      c.drawLine(l, kopf, Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2 * k
        ..color = const Color(0x998CF09B));
    }
    c.drawLine(l, kopf, f);
    final w = (kopf - l).direction + math.pi / 2;
    c
      ..save()
      ..translate(kopf.dx, kopf.dy)
      ..rotate(w)
      ..drawRect(Rect.fromCenter(center: Offset.zero, width: 1.1 * k, height: 1.5 * k), Paint()..color = auf > 0 ? const Color(0xFF55595B) : const Color(0xFFA9AEB0))
      ..restore();
  }

  /// Eine Bandspule, von oben. [voll]: wie viel Farbe noch darin ist.
  static void spule(Canvas c, Offset o, double k, double w, double voll, {double glimmt = 0}) {
    c
      ..drawCircle(o, 4.3 * k, Paint()..color = const Color(0xFF9BA1A3))
      ..drawCircle(o, 3.8 * k, Paint()..color = Color.lerp(const Color(0xFF8C8A8C), _band, voll)!)
      ..drawCircle(o, 1.5 * k, Paint()..color = const Color(0xFFC9CED0));
    for (var i = 0; i < 3; i++) {
      final a = w + i * math.pi * 2 / 3, d = Offset(math.cos(a), math.sin(a));
      c.drawLine(o + d * 0.6 * k, o + d * 4 * k, Paint()
        ..strokeWidth = 0.6 * k
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFDFE3E4));
    }
    if (glimmt > 0) {
      c.drawCircle(o, 5.4 * k, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7 * k
        ..color = Color.fromRGBO(140, 240, 155, glimmt));
      // Ein Pfeil, der zeigt, wie herum.
      final a = w * 1.3, r = 7 * k;
      c.drawArc(Rect.fromCircle(center: o, radius: r), a, 1.7, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7 * k
        ..strokeCap = StrokeCap.round
        ..color = Color.fromRGBO(140, 240, 155, glimmt));
      final e = o + Offset(math.cos(a + 1.7), math.sin(a + 1.7)) * r;
      pfeilspitze(c, e, a + 1.7 + math.pi / 2, k, Color.fromRGBO(140, 240, 155, glimmt));
    }
  }

  static void pfeilspitze(Canvas c, Offset e, double w, double k, Color f) {
    final d = Offset(math.cos(w), math.sin(w)), n = Offset(-d.dy, d.dx);
    c.drawPath(vieleck([e + d * 1.8 * k, e + n * 1.4 * k, e - n * 1.4 * k]), Paint()..color = f);
  }

  /// Ein Zettel, noch leer.
  static void zettel(Canvas c, Size g, int nr) {
    final s = Stift(c, 660 + nr), l = -g.width / 2, r = g.width / 2, o = -g.height / 2, u = g.height / 2, z = s.z;
    final p = Path()..moveTo(l, o);
    for (var i = 1; i <= 10; i++) {
      p.lineTo(l + g.width * i / 10, o + z.zwischen(0, 0.4));
    }
    p
      ..lineTo(r, u)
      ..lineTo(l, u)
      ..close();
    s.papier(p, const [Color(0xFFF3E7C6), Color(0xFFE4EBDD), Color(0xFFF0E1D0), Color(0xFFE6E4F0)][nr % 4], h: 0.6);
  }

  /// Der Satz darauf. [bis]: So viele Zeichen davon sind schon getippt, [dran]: So viele kommen als Nächstes. Zurück kommt der Schriftgrad.
  static double satz(Canvas c, Size g, String text, {double gross = 2.6, int bis = 0, int dran = 0}) {
    const f = Color(0xFF332D27);
    for (var grad = gross; ; grad -= 0.08) {
      final t = TextPainter(
        text: TextSpan(
          style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1.04, fontWeight: FontWeight.w700, color: f),
          children: bis + dran == 0
              ? [TextSpan(text: text)]
              : [
                  TextSpan(text: text.substring(0, bis), style: const TextStyle(color: Color(0x66332D27))),
                  TextSpan(text: text.substring(bis, math.min(text.length, bis + dran)), style: const TextStyle(color: Color(0xFF2F7A48))),
                  TextSpan(text: text.substring(math.min(text.length, bis + dran))),
                ],
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: g.width - 1.8);
      if (grad < 1.4 || t.height <= g.height - 1.1) {
        t
          ..paint(c, Offset(-(g.width - 1.8) / 2 + ((g.width - 1.8) - t.width) / 2, -t.height / 2 + 0.15))
          ..dispose();
        return grad;
      }
      t.dispose();
    }
  }

  /// Eine Hand, deren Zeigefinger auf [spitze] steht. [d]: -1 die linke, 1 die rechte.
  static void hand(Canvas c, Protokollplan p, int d, Offset spitze, Color haut, Color aermel, {double hoch = 0, double gross = 1}) {
    final k = 0.74 * p.k * gross, w = -d * 0.2, o = spitze + Offset(d * 0.6, -2.6) * hoch * p.k;
    // Die Spitze des ausgestreckten Zeigefingers, vom Handteller aus, mit dem Daumen innen.
    final f = Offset(-d * 3.9 * 1.18, -11.8 * 1.18) * k, m = o - Offset(f.dx * math.cos(w) - f.dy * math.sin(w), f.dx * math.sin(w) + f.dy * math.cos(w));
    final gelenk = m + Offset(-math.sin(w), math.cos(w)) * 8 * k, ende = Offset(gelenk.dx + d * 7 * p.k, math.max(p.g.height + 4, gelenk.dy + 20 * p.k));
    Paint strich(Color f, double b) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = b
      ..color = f;
    final arm = Path()
      ..moveTo(ende.dx, ende.dy)
      ..quadraticBezierTo(gelenk.dx + d * 1.2 * p.k, gelenk.dy + 8 * p.k, gelenk.dx, gelenk.dy + 1.4 * k), s = Offset(0.8, 1.6) * p.k * (0.5 + hoch);
    c
      ..drawPath(arm.shift(s), strich(const Color(0x33000000), 9.4 * k))
      ..drawCircle(m + s, 5.6 * k, Paint()..color = const Color(0x33000000))
      ..drawPath(arm, strich(ton(aermel, -0.55), 10.8 * k))
      ..drawPath(arm, strich(aermel, 9.4 * k))
      ..drawPath(arm.shift(Offset(-1.8 * k, 0)), strich(ton(aermel, 0.14), 2 * k))
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(k);
    // Von oben gesehen zeigt der Daumen nach innen.
    Mime.hand(c, Offset.zero, Hand(w: w, f: const [0.45, 1, 0.42, 0.34, 0.28], spreiz: 0.5, d: d < 0 ? 1 : -1), haut: haut);
    c.restore();
  }

  /// Oben biegt sich das Blatt nach hinten weg.
  static void biegung(Canvas c, Rect r) => c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xB33A2C20), Color(0x223A2C20), Color(0x00F7F2E4)], const [0, 0.55, 1]));

  /// Das Loch vom letzten Punkt. Man sieht hindurch bis in den Garten, und von dort kommt Licht.
  static void loch(Canvas c, Offset o, double cw, double t) {
    final r = cw * 0.6, an = Curves.easeOut.transform((t / 0.7).clamp(0.0, 1.0));
    Path rand(double g, double unruhe) => vieleck([for (var i = 0; i < 13; i++) o + Offset(math.cos(i / 13 * math.pi * 2), math.sin(i / 13 * math.pi * 2)) * r * (g + unruhe * ((i * 5) % 4 - 1.5) / 3)]);
    for (var i = 0; i < 9; i++) {
      final a = i / 9 * math.pi * 2 + 0.4 + t * 0.1, d = Offset(math.cos(a), math.sin(a)), n = Offset(-d.dy, d.dx) * cw * 0.7, l = cw * (4 + i % 3 * 1.6) * an;
      c.drawPath(vieleck([o, o + d * l + n * an, o + d * l - n * an]), Paint()..shader = ui.Gradient.radial(o, l + 0.01, const [Color(0x99FFCF6B), Color(0x00FFCF6B)]));
    }
    c
      ..drawPath(rand(1.5, 0.5), Paint()..color = const Color(0xFFCDBF9E))
      ..drawPath(rand(1.3, 0.45), Paint()..color = const Color(0xFFFFFBEF))
      ..drawPath(rand(1.06, 0.3), Paint()..color = const Color(0xFF3B3A40));
    final loch = rand(0.92, 0.28);
    c
      ..save()
      ..clipPath(loch)
      ..drawPath(loch, Paint()..shader = ui.Gradient.linear(o - Offset(0, r), o + Offset(0, r), const [Color(0xFFBFE2F0), Color(0xFFFFF1C4), Color(0xFF7C9B5E)], const [0, 0.5, 0.75]));
    for (final (x, y, g) in const [(0.5, 0.05, 0.3), (0.72, 0.35, 0.26), (0.28, 0.34, 0.2)]) {
      c.drawCircle(o + Offset(x, y) * r, g * r, Paint()..color = const Color(0xFFB79CCB));
    }
    c.restore();
    // Was herausgeflogen ist.
    if (t < 1.1) {
      for (var i = 0; i < 9; i++) {
        final a = i * 2.4, q = o + Offset(math.cos(a), math.sin(a) - 0.5) * cw * 5 * t + Offset(0, cw * 7 * t * t);
        c.drawCircle(q, cw * (0.1 + i % 3 * 0.05), Paint()..color = Color.fromRGBO(255, 251, 239, 1 - t / 1.1));
      }
    }
  }
}
