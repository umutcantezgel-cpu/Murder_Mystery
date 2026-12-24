import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../stil/tokens.dart' show MSchriftFamilie;
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz, maleSchraube;
import 'stift.dart';

/// Wo jemand steht und wo die Karten stecken. Hochkant liegt der Kastendeckel unter ihm, quer daneben.
class Eckenplan {
  Eckenplan(this.frei, this.g, this.anzahl) {
    hoch = frei.height > frei.width * 0.9;
    final f = Rect.fromLTRB(frei.left, frei.top, frei.right, math.max(frei.bottom, g.height - (hoch ? 17 : 10)));
    buehne = hoch ? Rect.fromLTRB(0, f.top - 4, g.width, f.top + f.height * 0.5) : Rect.fromLTRB(0, f.top - 4, g.width * 0.46, g.height * 0.77);
    breite = math.min(buehne.height / 1.12, buehne.width / (hoch ? 1.16 : 1.3));
    ecke = Offset(buehne.center.dx - breite / 2 + (hoch ? 0 : 1), buehne.bottom - breite * 1.12);
    tisch = buehne.bottom;
    deckel = hoch ? Rect.fromLTRB(f.left, tisch + 8, f.right, math.max(f.bottom, tisch + 30)) : Rect.fromLTRB(g.width * 0.48, f.top, f.right, math.min(f.bottom + 4, g.height - 8));
    // So viele Spalten, dass die Karten möglichst groß werden.
    final innen = deckel.deflate(2.2);
    var gross = 0.0;
    for (var s = 1; s <= anzahl; s++) {
      final z = (anzahl / s).ceil(), b = math.min(innen.width / s - 1.4, (innen.height / z - 1.4) * karte.aspectRatio);
      if (b > gross) {
        gross = b;
        spalten = s;
      }
    }
    mass = math.min(gross / karte.width, 1.35);
    zeilen = (anzahl / spalten).ceil();
    schritt = Offset(math.min(innen.width / spalten, karte.width * mass + 5), math.min(innen.height / zeilen, karte.height * mass + (hoch ? 1.8 : 4)));
    // Hochkant ist der Deckel nur so hoch wie nötig: Darunter stehen die Meldungen.
    if (hoch) deckel = Rect.fromLTWH(deckel.left, deckel.top, deckel.width, zeilen * schritt.dy + 5);
  }

  /// Eine Karte in voller Größe.
  static const karte = Size(13, 16);

  final Rect frei;
  final Size g;
  final int anzahl;
  late final bool hoch;
  late final Rect buehne;
  late Rect deckel;
  late final double breite, tisch, mass;
  late final Offset ecke, schritt;
  late final int zeilen;
  int spalten = 1;

  /// Die Mitte der Karte [i].
  Offset platz(int i) {
    final z = i ~/ spalten, inZeile = z == zeilen - 1 ? anzahl - z * spalten : spalten;
    return deckel.center + Offset((i % spalten - (inZeile - 1) / 2) * schritt.dx, (z - (zeilen - 1) / 2) * schritt.dy);
  }

  /// Hier hält man eine Karte hoch, und so groß ist sie dann.
  Offset get halt => Offset(ecke.dx + breite / 2, tisch - 3);
  double get nah => math.max(mass * 1.15, breite * 0.34 / karte.width);

  /// Das Täfelchen zur Geste [i] von [n].
  Offset schild(int i, int n) => Offset(hoch ? ecke.dx + breite / 2 + (i - (n - 1) / 2) * 9.5 : frei.left + 4 + i * 8, tisch + 3.8);
}

/// Eine Ecke hinter den Kulissen: ein Regal voller Lärm, ein Tisch und ein Schild, dass man bitte still sein soll.
abstract final class Geraeuschecke {
  static void raum(Canvas c, Eckenplan p) {
    final s = Stift(c, 87), z = s.z, alles = Offset.zero & p.g, mitte = Offset(p.ecke.dx + p.breite / 2, p.ecke.dy + p.breite * 0.42);
    c.drawRect(alles, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF16242B), Color(0xFF24383F), Color(0xFF141D22)], stops: [0, 0.5, 1]).createShader(alles));
    // Filz in Bahnen, damit nichts hallt.
    for (var x = -2.0, i = 0; x < p.g.width; x += 9, i++) {
      final f = misch(const Color(0xFF2B4149), const Color(0xFF314B54), z.naechste());
      c.drawRect(Rect.fromLTWH(x + 0.2, 0, 8.6, p.g.height), Paint()..shader = LinearGradient(colors: [ton(f, -0.22), f, ton(f, -0.3)], stops: const [0, 0.4, 1]).createShader(Rect.fromLTWH(x, 0, 9, 1)));
      for (var y = 5.0 + (i % 2) * 6; y < p.tisch; y += 12) {
        s
          ..kreis(Offset(x + 4.4, y), 0.5, const Color(0x55000000))
          ..kreis(Offset(x + 4.3, y - 0.1), 0.34, const Color(0xFF8A9A98));
      }
    }
    // Das Regal hinter ihm, halb im Dunkeln.
    final brett = p.ecke.dy + p.breite * 0.46, k = p.breite / 46;
    final links = p.hoch ? 0.0 : p.buehne.left, rechts = p.hoch ? p.g.width : p.buehne.right;
    s.koerper(Path()..addRect(Rect.fromLTRB(links - 1, brett, rechts + 1, brett + 1.8 * k)), const Color(0xFF4A3524), h: 1);
    void ding(String was, double x, double gross) {
      final f = fundstuecke[was]!, m = gross * k / math.max(f.breite, f.hoehe);
      c
        ..save()
        ..translate(x, brett - f.hoehe * m / 2 + 0.2)
        ..scale(m);
      f.male(Stift(c, was.length));
      c.restore();
    }

    final raum = (rechts - links) / 2;
    ding('giesskanne', links + raum * 0.24, 12);
    ding('topfdeckel', links + raum * 0.62, 9);
    ding('windmaschine', rechts - raum * 0.24, 13);
    ding('tonkrug', rechts - raum * 0.58, 9);
    c.drawRect(alles, Paint()..color = const Color(0x7A0C1418));
    // Eine Lampe nur für ihn.
    c
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..scale(1, 1.15);
    s
      ..hauch(Offset.zero, p.breite * 0.78, const Color(0x66FFE3B4))
      ..hauch(Offset.zero, p.breite * 0.42, const Color(0x40FFF0D2));
    c.restore();
  }

  /// Das Leuchtschild über ihm.
  static void schild(Canvas c, Eckenplan p, String t) {
    final s = Stift(c, 5), k = p.breite / 46, o = Offset(p.hoch ? p.g.width - 11 * k : p.buehne.left + 10 * k, p.ecke.dy + 5.4 * k);
    s
      ..hauch(o, 15 * k, const Color(0x59FFB347))
      ..koerper(eckPfad(o, 17 * k, 6.6 * k, 1 * k), const Color(0xFF3A2A1C), h: 0.8 * k)
      ..koerper(eckPfad(o, 15.4 * k, 5 * k, 0.6 * k), const Color(0xFFFFC463), h: 0, glanz: 0.35, tief: 0.12);
    _wort(c, t, o, 13.6 * k, 2.5 * k, const Color(0xFF4A2A10), MSchriftFamilie.ui, FontWeight.w800);
  }

  /// Der Tisch, vor dem man steht. Er verdeckt, was unterhalb der Brust kommt.
  static void tisch(Canvas c, Eckenplan p) {
    final s = Stift(c, 88), rechts = p.hoch ? p.g.width + 1 : p.buehne.right + 1.5, unten = p.hoch ? p.tisch + 7.4 : p.g.height + 1;
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-1, p.tisch, rechts, unten)), const Color(0xFF6B4529), h: 0);
    s
      ..koerper(eckPfad(Offset((rechts - 1) / 2, p.tisch), rechts + 2, 1.8, 0.4), const Color(0xFF8C6039), h: 0.6, glanz: 0.3)
      ..strich(Offset(-1, p.tisch - 0.5), Offset(rechts, p.tisch - 0.5), const Color(0x66FFE2B0), 0.2);
  }

  /// Der Deckel einer Kiste, innen mit Filz: Hier steckt zu jedem Ding eine Karte.
  static void deckel(Canvas c, Eckenplan p) {
    final s = Stift(c, 89), r = p.deckel;
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.6))), const Color(0xFF7A5433));
    final innen = r.deflate(1.7), f = Path()..addRRect(RRect.fromRectAndRadius(innen, const Radius.circular(0.8)));
    s.koerper(f, const Color(0xFF2F4F4A), h: 0, glanz: 0.06, tief: 0.24);
    s.koernung(f, 420, const Color(0x1FFFFFFF), const Color(0x26000000));
    c.drawPath(f, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = const Color(0x80140C06));
    for (final e in [innen.topLeft, innen.topRight, innen.bottomLeft, innen.bottomRight]) {
      maleSchraube(s, e + Offset(e.dx < r.center.dx ? -0.85 : 0.85, e.dy < r.center.dy ? -0.85 : 0.85), 0.55);
    }
  }

  /// Eine Karte um den Nullpunkt, mit Bild und Namen.
  static void karte(Canvas c, String was, String name, int samen) {
    final s = Stift(c, 300 + samen), f = fundstuecke[was] ?? fundstuecke['knopf']!;
    s
      ..koerper(eckPfad(Offset.zero, 13, 16, 0.9), const Color(0xFFF4EBD6), h: 0.5, glanz: 0.1, tief: 0.08)
      ..linie(eckPfad(Offset.zero, 12, 15, 0.6), const Color(0x59806A48), 0.14);
    final m = math.min(math.min(10.2 / f.breite, 9.2 / f.hoehe), 1.5) * (was == 'schluesselbund' ? 0.8 : 1);
    c
      ..save()
      ..translate(0, -1.9)
      ..scale(m);
    f.male(Stift(c, samen));
    c.restore();
    _wort(c, name, const Offset(0, 5.5), 11.8, 2.2, const Color(0xFF3A2C1E), MSchriftFamilie.papierHand, FontWeight.w600);
  }

  static void _wort(Canvas c, String t, Offset o, double breite, double hoch, Color f, String schrift, FontWeight dick) {
    TextPainter satz(double k) => TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: schrift, fontSize: 10 * k, height: 1.02, fontWeight: dick, color: f)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    var k = hoch / 10;
    // Lieber zwei Zeilen als winzig, aber kein Wort wird zerteilt.
    final laengstes = satz(1)..text = TextSpan(text: t.split(' ').reduce((a, b) => a.length > b.length ? a : b), style: (satz(1).text! as TextSpan).style);
    laengstes.layout();
    k = math.min(k, breite / laengstes.width * 0.98);
    laengstes.dispose();
    final p = satz(k)..layout(maxWidth: breite);
    p.paint(c, o - Offset(p.width / 2, p.height / 2));
    p.dispose();
  }

  /// Ein Bleistiftkreuz: Die war es nicht.
  static void kreuz(Canvas c) {
    for (final (a, b) in const [(Offset(-4.6, -5.8), Offset(4.4, 5.2)), (Offset(4.8, -5.4), Offset(-4.2, 5.8))]) {
      c.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo((a.dx + b.dx) / 2 + 0.7, (a.dy + b.dy) / 2 - 0.4, b.dx, b.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.8
          ..color = const Color(0xB3524A44),
      );
    }
  }
}
