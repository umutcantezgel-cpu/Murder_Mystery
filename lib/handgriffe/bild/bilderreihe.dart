import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../stil/stil.dart' show MSchriftFamilie;
import '../bilderreihe_spiel.dart';
import 'geraet.dart' show maleHolz, maleSchraube;
import 'reihe_blaetter.dart';
import 'reihe_daumen.dart';
import 'reihe_fotos.dart';
import 'reihe_hof.dart';
import 'reihe_kinder.dart';
import 'reihe_laternen.dart';
import 'reihe_tafel.dart';
import 'reihe_toene.dart';
import 'stift.dart';

/// Worauf die Bilder sind: alte Fotos im Schaukasten, gezeichnete Blätter auf einem Tisch, Laternen an einer Stange, Daumen an
/// Konrads Werkzeugwand, Wachsmalkreide auf dem Boden im Teppichlager, Ausdrucke mit Magneten an Tugbas Tafel, Zettel
/// mit dem, was durchs Fernrohr zu sehen war. Geräusche sind Licht im Dunkeln, Tonspuren auf einem Schirm, Filzstift auf Servietten, Bleistift im Dienstbuch oder Buntstift
/// auf Pralinenpapier, während man im Nebel sitzt.
enum Reihenart {
  fotos(Size(40, 30), Size(43.4, 33.4)),
  blaetter(Size(30, 38), Size(30, 38)),
  laternen(Size(26, 30), Size(29, 42.4)),
  daumen(Size(31.6, 33.6), Size(31.6, 33.6)),
  kinder(Size(38, 32), Size(38, 32)),
  tafel(Size(36, 34), Size(38, 42)),
  hof(Size(34, 34), Size(37, 41)),
  dunkel(Size(34, 30), Size(34, 30)),
  spur(Size(34, 30), Size(34, 30)),
  tischtuch(Size(34, 30), Size(34, 30)),
  notiz(Size(34, 30), Size(34, 30)),
  nebel(Size(34, 30), Size(34, 30));

  const Reihenart(this.bild, this.ganz);

  /// Die Maße des Motivs und die mit allem, was darum herum ist.
  final Size bild, ganz;

  static Reihenart aus(String t) => values.firstWhere((a) => a.name == t, orElse: () => fotos);
}

/// Wo die Plätze sind. Gesucht wird die Aufteilung, bei der die Bilder am größten werden.
class Reihenplan {
  Reihenplan(this.frei, this.g, this.zahl, this.art) {
    final hoch = frei.height > frei.width;
    // Unten stehen Meldung und Knöpfe.
    raum = hoch ? Rect.fromLTRB(frei.left, frei.top + 1, frei.right, frei.top + frei.height * 0.83) : Rect.fromLTRB(frei.left + 3, frei.top + 1, frei.right - 3, frei.top + frei.height * 0.91);
    var best = 0.0;
    for (var s = 1; s <= zahl; s++) {
      final z = (zahl / s).ceil(), m = math.min(raum.width / s / (art.ganz.width + 1.6), raum.height / z / (art.ganz.height + 4.4));
      if (m > best + 1e-6) {
        best = m;
        spalten = s;
        zeilen = z;
      }
    }
    mass = math.min(best, 0.95);
  }

  final Rect frei;
  final Size g;
  final int zahl;
  final Reihenart art;
  late final Rect raum;
  late int spalten, zeilen;

  /// Einheiten der Fläche je Einheit des Bildes.
  late final double mass;

  Size get feld => Size(math.min(raum.width / spalten, art.ganz.width * mass * 1.3), math.min(raum.height / zeilen, (art.ganz.height + 7) * mass));

  /// Die Mitte des Platzes [i].
  Offset platz(int i) {
    final f = feld, z = i ~/ spalten, inZeile = math.min(spalten, zahl - z * spalten);
    return Offset(raum.center.dx + (i % spalten - (inZeile - 1) / 2) * f.width, raum.center.dy + (z - (zeilen - 1) / 2) * f.height - 1.2 * mass);
  }

  /// Wo die Zahl zum Platz steht.
  Offset zahlBei(int i) => platz(i) + Offset(0, (art.ganz.height / 2 + 2.2) * mass);

  int naechster(Offset p) {
    var best = 0;
    for (var i = 1; i < zahl; i++) {
      if ((platz(i) - p).distance < (platz(best) - p).distance) best = i;
    }
    return best;
  }

  /// Aus der Nähe: in der Mitte und so groß, dass die Zeile darunter noch Platz hat. Auf einem quer gehaltenen Handy nimmt der
  /// Titel zu viel Höhe weg, dort hängt es rechts daneben.
  late final bool _daneben = frei.width > frei.height && frei.top > g.height * 0.16;
  double get _unten => frei.top + frei.height * 0.87;
  late final double gross = _daneben
      ? math.min(frei.width * 0.46 / art.ganz.width, (_unten - 1.4) / art.ganz.height)
      : math.min(frei.width / art.ganz.width, (frei.height * (frei.height > frei.width ? 0.8 : 0.86)) / art.ganz.height);
  late final Offset mitte = _daneben
      ? Offset(frei.right - 2 - gross * art.ganz.width / 2, (_unten + 1.4) / 2)
      : Offset(g.width / 2, frei.top + (frei.height > frei.width ? frei.height * 0.4 : frei.height * 0.44));
}

abstract final class Reihenmaler {
  /// Der Hintergrund, mit den Zahlen der Plätze.
  static void raum(Canvas c, Reihenplan p) {
    final s = Stift(c, 31), r = Offset.zero & p.g;
    switch (p.art) {
      case Reihenart.fotos:
        _schaukasten(c, s, r, p);
      case Reihenart.blaetter:
        _tisch(c, s, r, p);
      case Reihenart.laternen:
        _wintergarten(c, s, r, p);
      case Reihenart.daumen:
        Reihendaumen.raum(c, s, r);
      case Reihenart.kinder:
        Reihenkinder.raum(c, s, r);
      case Reihenart.tafel:
        Reihentafel.raum(c, s, r);
      case Reihenart.hof:
        Reihenhof.raum(c, s, r);
      case Reihenart.dunkel || Reihenart.spur || Reihenart.tischtuch || Reihenart.notiz || Reihenart.nebel:
        Reihentoene.raum(c, s, r, p);
    }
    for (var i = 0; i < p.zahl; i++) {
      final o = p.zahlBei(i), k = math.max(p.mass, 0.74);
      s
        ..metall(kreisPfad(o, 1.75 * k), const Color(0xFFD9AE5C), h: 0.35)
        ..kreis(o, 1.42 * k, const Color(0xFF3A2A18));
      _zahl(c, '${i + 1}', o, 2.6 * k, const Color(0xFFF6E3B4));
    }
  }

  static void _zahl(Canvas c, String t, Offset o, double h, Color f) {
    final p = TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: h, height: 1, color: f)),
      textDirection: TextDirection.ltr,
    )..layout();
    p
      ..paint(c, o - Offset(p.width / 2, p.height / 2))
      ..dispose();
  }

  /// Kork hinter Glas, mit einem grünen Rahmen, der jeden Sommer neu gestrichen wird.
  static void _schaukasten(Canvas c, Stift s, Rect r, Reihenplan p) {
    c.drawRect(r, Paint()..color = const Color(0xFF24443F));
    final kork = Rect.fromLTRB(p.raum.left - 1.6, p.raum.top - 2, p.raum.right + 1.6, p.raum.bottom + 1.6), k = Path()..addRect(kork);
    for (var y = r.top; y < r.bottom; y += 7) {
      s.strich(Offset(r.left, y), Offset(r.right, y), const Color(0x33000000), 0.3);
    }
    s
      ..koerper(eckPfad(kork.center, kork.width + 3.4, kork.height + 3.4, 0.8), const Color(0xFF3F7A6C), h: 1)
      ..koerper(k, const Color(0xFFB98A58), h: 0.2, glanz: 0.08);
    c
      ..save()
      ..clipPath(k);
    s.koernung(k, 900, const Color(0x55E8C28E), const Color(0x55583412), r: 0.22);
    // Heller Fleck, wo nachmittags die Sonne steht.
    s.hauch(kork.topRight + const Offset(-14, 12), 30, const Color(0x33FFF0C8));
    // Das Glas ist beiseitegeschoben, ein Streifen davon ragt noch herein.
    c
      ..drawRect(Rect.fromLTRB(kork.left, kork.top, kork.right, kork.top + 1.6), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66000000), Color(0x00000000)]).createShader(Rect.fromLTRB(kork.left, kork.top, kork.right, kork.top + 1.6)))
      ..restore();
    for (final e in [kork.topLeft + const Offset(-0.9, -0.9), kork.topRight + const Offset(0.9, -0.9), kork.bottomLeft + const Offset(-0.9, 0.9), kork.bottomRight + const Offset(0.9, 0.9)]) {
      maleSchraube(s, e, 0.55);
    }
    // Leere Nadellöcher, wo die Fotos hingen.
    for (var i = 0; i < p.zahl; i++) {
      final o = p.platz(i) - Offset(0, p.art.ganz.height / 2 * p.mass - 1.2 * p.mass);
      s
        ..kreis(o, 0.3, const Color(0xAA3A200C))
        ..kreis(o + const Offset(1.1, 0.4), 0.2, const Color(0x663A200C));
    }
  }

  /// Der Tisch mit den Schnittchen, kurz nachdem jemand Platz gemacht hat.
  static void _tisch(Canvas c, Stift s, Rect r, Reihenplan p) {
    maleHolz(s, Path()..addRect(r), const Color(0xFF6A4128), h: 0.1);
    s
      ..hauch(Offset(r.width * 0.3, r.height * 0.2), 46, const Color(0x44FFD79A))
      ..hauch(Offset(r.width, r.height), 50, const Color(0x55000000));
    // Ein Teller am Rand, darauf noch zwei Brote mit Gurke.
    final o = Offset(5, r.height - (r.height > r.width ? 5 : 8));
    s
      ..koerper(kreisPfad(o, 9.5), const Color(0xFFE9E4D8), h: 0.8)
      ..linie(kreisPfad(o, 7), const Color(0x33806040), 0.2);
    for (final (d, w) in const [(Offset(-3.2, -2.6), 0.3), (Offset(1.6, -4.4), -0.2)]) {
      final q = o + d;
      s
        ..koerper(gedreht(eckPfad(Offset.zero, 5, 3.6, 0.7), w, q), const Color(0xFFC4935A), h: 0.4)
        ..koerper(gedreht(eckPfad(Offset.zero, 4.5, 3, 0.4), w, q - const Offset(0, 0.25)), const Color(0xFFF0CE62), h: 0.15)
        ..koerper(kreisPfad(q - const Offset(0, 0.4), 1.1), const Color(0xFF7FA653), h: 0.15)
        ..kreis(q - const Offset(0, 0.4), 0.72, const Color(0xFFC7DC9A));
    }
    // Krümel und zwei Stifte.
    for (var i = 0; i < 26; i++) {
      final q = Offset(s.z.naechste() * r.width, s.z.naechste() * r.height);
      s.kreis(q, 0.1 + s.z.naechste() * 0.16, const Color(0x99D9A968));
    }
  }

  /// Der Wintergarten am Abend: Scheiben, dahinter ein dunkler Garten, davor zwei Stangen.
  static void _wintergarten(Canvas c, Stift s, Rect r, Reihenplan p) {
    c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF16233C), Color(0xFF2B3A52), Color(0xFF1C2230)], stops: [0, 0.62, 1]).createShader(r));
    // Bäume im Garten und ein paar Lichter aus der Stadt.
    for (var i = 0; i < 9; i++) {
      final x = r.width * (i + s.z.naechste()) / 9, h = r.height * (0.2 + s.z.naechste() * 0.22);
      s
        ..linie(Path()..moveTo(x, r.height)..lineTo(x + 1, r.height * 0.8 - h * 0.4), const Color(0xFF111A2A), 1.4)
        ..kreis(Offset(x + 1, r.height * 0.8 - h * 0.6), h * 0.4, const Color(0x66111A2A));
    }
    for (var i = 0; i < 12; i++) {
      s.kreis(Offset(s.z.naechste() * r.width, r.height * (0.66 + s.z.naechste() * 0.14)), 0.24, const Color(0x99FFD58A));
    }
    // Sprossen.
    final b = r.width / (r.width / 17).round();
    for (var x = 0.0; x <= r.width + 0.1; x += b) {
      s.koerper(Path()..addRect(Rect.fromLTRB(x - 0.55, 0, x + 0.55, r.height)), const Color(0xFF5E6B62), h: 0.6);
    }
    for (final y in [r.height * 0.3, r.height * 0.88]) {
      s.koerper(Path()..addRect(Rect.fromLTRB(0, y - 0.5, r.width, y + 0.5)), const Color(0xFF66746A), h: 0.6);
    }
    c.drawRect(Rect.fromLTRB(0, r.height * 0.9, r.width, r.height), Paint()..color = const Color(0xCC1A1712));
    // Die Stangen, an denen die Laternen hängen.
    for (var z = 0; z < p.zeilen; z++) {
      final n = math.min(p.spalten, p.zahl - z * p.spalten), a = p.platz(z * p.spalten), e = p.platz(z * p.spalten + n - 1), y = a.dy - 19.8 * p.mass, f = p.feld.width / 2;
      s.strang(Path()..moveTo(a.dx - f, y)..lineTo(e.dx + f, y), const Color(0xFFB88A4E), 0.8, h: 0.8);
      for (final q in [Offset(a.dx - f, y), Offset(e.dx + f, y)]) {
        s.metall(kreisPfad(q, 0.8), const Color(0xFFD9AE5C), h: 0.5);
      }
    }
  }

  /// Ein Bild mit allem, was darum herum gehört, um seine Mitte.
  static void bild(Canvas c, Reihenart art, Reihenbild b, int i, LookDef? Function(String) look, {bool offen = true}) {
    final s = Stift(c, 60 + i), g = art.ganz;
    switch (art) {
      case Reihenart.fotos:
        final rand = Rect.fromCenter(center: Offset.zero, width: g.width - 1.4, height: g.height - 1.4);
        // Der Rand ist gezackt, wie es früher üblich war. Die letzten beiden sind glatt.
        final p = Path();
        if (i < 3) {
          final o = <Offset>[];
          void kante(Offset a, Offset e) {
            final n = ((e - a).distance / 0.8).round(), q = Offset(-(e - a).dy, (e - a).dx) / (e - a).distance * 0.32;
            for (var k = 0; k < n; k++) {
              o.add(Offset.lerp(a, e, k / n)! + (k.isEven ? Offset.zero : q));
            }
          }

          kante(rand.topLeft, rand.topRight);
          kante(rand.topRight, rand.bottomRight);
          kante(rand.bottomRight, rand.bottomLeft);
          kante(rand.bottomLeft, rand.topLeft);
          p.addPolygon(o, true);
        } else {
          p.addRRect(RRect.fromRectAndRadius(rand, const Radius.circular(0.7)));
        }
        s.koerper(p, i < 3 ? const Color(0xFFEFE3C8) : const Color(0xFFF7F5EF), h: 0.7, glanz: 0.05, tief: 0.06);
        c
          ..save()
          ..translate(-art.bild.width / 2, -art.bild.height / 2)
          ..clipRect(Offset.zero & art.bild);
        Reihenfotos.male(c, b.motiv, look);
        c.restore();
        s
          ..metall(kreisPfad(Offset(0, rand.top + 0.9), 0.85), const Color(0xFFD9503C), h: 0.7)
          ..kreis(Offset(-0.25, rand.top + 0.65), 0.24, const Color(0xCCFFFFFF));
      case Reihenart.blaetter:
        final p = s.blatt(g.width - 0.8, g.height - 0.8, wellig: 0.05);
        s.papier(p, const Color(0xFFF4EEDC), h: 0.6);
        c
          ..save()
          ..clipPath(p)
          ..translate(-g.width / 2, -g.height / 2);
        Reihenblaetter.male(c, b, i, look);
        c.restore();
      case Reihenart.laternen:
        Reihenlaternen.male(c, b.motiv, i);
      case Reihenart.daumen:
        Reihendaumen.male(c, b.motiv, i);
      case Reihenart.kinder:
        Reihenkinder.male(c, b.motiv, i);
      case Reihenart.tafel:
        Reihentafel.male(c, b.motiv, i, look);
      case Reihenart.hof:
        Reihenhof.male(c, b.motiv, i);
      case Reihenart.dunkel || Reihenart.spur || Reihenart.tischtuch || Reihenart.notiz || Reihenart.nebel:
        Reihentoene.karte(c, art, b, i, offen: offen);
    }
  }
}
