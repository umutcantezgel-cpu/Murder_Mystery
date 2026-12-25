import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import '../souffleur_spiel.dart' show Buehnengeste;
import 'geraet.dart' show maleHolz;
import 'mime.dart';
import 'stift.dart';

/// Wo was ist: oben oder links die Bühne, vorn die Karten im Kasten.
class Buehnenplan {
  Buehnenplan(Rect frei, this.g, this.zahl) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      buehne = Rect.fromLTRB(0, 0, g.width, frei.top + (frei.bottom - frei.top) * 0.47);
      kasten = Rect.fromLTRB(1.6, buehne.bottom + 3.4, g.width - 1.6, math.min(frei.top + (frei.bottom - frei.top) * 0.89, g.height - 24));
      spalten = 2;
    } else {
      buehne = Rect.fromLTRB(0, 0, g.width * teil(g), g.height * 0.86);
      kasten = Rect.fromLTRB(buehne.right + 2, math.max(frei.top - 3, 7.5), g.width - 2.5, g.height - (teil(g) < 0.6 ? 12 : 8));
      spalten = 1;
    }
    zeilen = (zahl / spalten).ceil();
    feld = Size(kasten.width / spalten, math.min(kasten.height / zeilen, 14));
    final oben = math.min(frei.top - 1, buehne.bottom * 0.3);
    breite = math.min((buehne.bottom - oben) / 1.1, buehne.width / (hoch ? 1.45 : 1.6));
    ecke = Offset(buehne.center.dx - breite / 2, buehne.bottom - breite * 0.99);
    weite = hoch ? 5 : 9;
  }

  /// Liegt der Kasten neben der Bühne, bekommt sie diesen Teil der Breite. Auf niedrigen Bildschirmen brauchen die Karten mehr.
  static double teil(Size g) => g.width > g.height * 1.9 ? 0.53 : 0.6;

  final Size g;
  final int zahl;
  late final bool hoch;
  late final Rect buehne, kasten;
  late final int spalten, zeilen;
  late final Size feld;

  /// Die Figur: so breit ist ihr Bild, und da liegt seine Ecke, wenn sie in der Mitte steht. [weite]: so weit geht sie auf und ab.
  late final double breite, weite;
  late final Offset ecke;

  Size get karte => Size(feld.width - 1.4, feld.height - 1.2);
  Offset platz(int i) => Offset(kasten.left + (i % spalten + 0.5) * feld.width, kasten.top + (i ~/ spalten + 0.5) * feld.height);

  /// Von hier aus wird geflüstert.
  Offset get mund => Offset(buehne.center.dx, buehne.bottom + (hoch ? 1.6 : 3));
  Rect get zinnen => Rect.fromLTRB(buehne.left, buehne.bottom - breite * 0.16, buehne.right, buehne.bottom);
}

double _auf(double t, double a, double b) {
  final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);
Offset _von(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;

/// So lange dauert eine Regieanweisung, wenn man sie spielt.
const buehnendauer = 3.4;

/// Die Haltung nach [t] Sekunden von [g].
Haltung buehnengeste(Buehnengeste g, double t, Mime mime) => mime.masse.dreh > 0 ? _geste(g, t, mime).gespiegelt : _geste(g, t, mime);

Haltung _geste(Buehnengeste g, double t, Mime mime) {
  final k = mime.masse, h = ruhe(mime, t)..lid = 0, brust = k.schulterY + 4, tisch = k.schulterY + 25, ohr = Offset(50 + k.kopf, k.auge + 6);
  const raus = Offset(1, 0.1);
  switch (g) {
    case Buehnengeste.fenster:
      // Zwei Flügel, die klemmen, und dann das Ohr in den Wind.
      final fasst = _auf(t, 0, 0.35), auf = _auf(t, 0.55, 1.15), lauscht = _auf(t, 1.7, 2.1);
      h
        ..a = _von(_von(Offset(31, tisch), Offset(43, brust - 4), fasst), Offset(6, brust - 6), auf)
        ..b = _von(_von(_von(Offset(69, tisch), Offset(57, brust - 4), fasst), Offset(94, brust - 6), auf), ohr + const Offset(8, 2), lauscht)
        ..ha = Hand.mische(Hand.faust, Hand.offen.mit(w: -0.4), auf)
        ..hb = Hand.mische(Hand.mische(Hand.faust.mit(d: -1), Hand.offen.mit(w: 0.4, d: -1), auf), Hand.flach.mit(w: -0.35, d: -1, f: const [0.6, 0.9, 0.9, 0.9, 0.9]), lauscht)
        ..ea = raus
        ..eb = raus
        ..weg = Offset(0, 1.4 * fasst * (1 - auf))
        ..kopf = 0.1 * lauscht
        ..kopfweg = Offset(2 * lauscht, 0)
        ..mund = 0.35 * auf * (1 - lauscht)
        ..miene = lauscht > 0.5 ? 'hin' : 'hoch';
    case Buehnengeste.drohen:
      // So groß, wie es geht. Eine Faust oben, ein Finger zeigt auf alle.
      final hoch = _auf(t, 0.1, 0.6) * (1 - _auf(t, 3, 3.4)), z = _s(t, 5) * hoch;
      h
        ..a = _von(Offset(31, tisch), Offset(12 + 6 * _s(t, 0.5), brust + 2), hoch)
        ..b = _von(Offset(69, tisch), Offset(84 + z, 34 + 1.6 * z), hoch)
        ..ha = Hand.mische(Hand.flach.mit(w: 1.25), Hand.zeigt.mit(w: -1.2, d: -1), hoch)
        ..hb = Hand.mische(Hand.flach.mit(w: -1.25, d: -1), Hand.faust.mit(w: 0.1 * z, d: -1), hoch)
        ..ea = raus
        ..eb = raus
        ..weg = Offset(0, -4.5 * hoch)
        ..mund = 0.35 * hoch * (1 + z.abs())
        ..wischB = hoch * 0.8
        ..miene = hoch > 0.4 ? 'boese' : 'ruhig';
    case Buehnengeste.werben:
      // Die Arme weit auf. Es kommt niemand.
      final auf = _auf(t, 0.1, 0.8), ab = _auf(t, 2.1, 2.9);
      h
        ..a = _von(_von(Offset(38, brust + 6), Offset(4, 56), auf), Offset(20, tisch - 4), ab)
        ..b = _von(_von(Offset(62, brust + 6), Offset(96, 56), auf), Offset(80, tisch - 4), ab)
        ..ha = Hand.offen.mit(w: -0.5 * auf - 0.7 * ab)
        ..hb = Hand.offen.mit(w: 0.5 * auf + 0.7 * ab, d: -1)
        ..ea = raus
        ..eb = raus
        ..weg = Offset(0, -2 * auf + 4 * ab)
        ..nick = 0.6 * ab
        ..mund = 0.2 * auf * (1 - ab)
        ..miene = ab > 0.4 ? 'traurig' : 'froh';
    case Buehnengeste.ablegen:
      // Ein Zepter, das man nicht sieht, kommt auf die Mauer. Danach sind beide Hände leer.
      final legt = _auf(t, 0.7, 1.4), leer = _auf(t, 1.8, 2.3);
      h
        ..a = _von(Offset(31, tisch), Offset(18, brust + 12), leer)
        ..b = _von(_von(Offset(78, brust - 6), Offset(74, tisch - 1), legt), Offset(82, brust + 12), leer)
        ..ha = Hand.mische(Hand.flach.mit(w: 1.25), Hand.offen.mit(w: -1.1), leer)
        ..hb = Hand.mische(Hand.mische(Hand.faust.mit(d: -1), Hand.faust.mit(w: 1.3, d: -1), legt), Hand.offen.mit(w: 1.1, d: -1), leer)
        ..ea = raus
        ..eb = raus
        ..nick = 0.7 * legt * (1 - leer)
        ..kopf = 0.07 * leer
        ..miene = leer > 0.5 ? 'staunt' : (legt > 0.2 ? 'runter' : 'boese');
    case Buehnengeste.krone:
      final hin = _auf(t, 0.1, 0.6), ab = _auf(t, 0.9, 1.7);
      h
        ..b = _von(_von(Offset(69, tisch), kronenrand(mime), hin), Offset(66, brust + 7), ab)
        ..hb = Hand.mische(Hand.flach.mit(w: -1.25, d: -1), Hand.spitz.mit(w: -0.9 + 0.3 * ab, d: -1, f: const [1, 0.8, 0.7, 0.6, 0.5]), hin)
        ..eb = raus
        ..nick = 0.6 * ab
        ..kopf = -0.05 * hin * (1 - ab)
        ..miene = ab > 0.4 ? 'runter' : 'hoch';
    case Buehnengeste.platz:
      // Ein Stück zur Seite, und die Hand klopft auf den freien Platz.
      final weg = _auf(t, 0.2, 0.9), x = _s(t, 1.8).abs() * _auf(t, 1, 1.2) * (1 - _auf(t, 2.9, 3.2));
      h
        ..weg = Offset(-8 * weg, 0)
        ..b = _von(Offset(69, tisch), Offset(88, tisch - 9 - 9 * x), weg)
        ..hb = Hand.flach.mit(w: 1.45, d: 1)
        ..eb = const Offset(0.9, -0.3)
        ..kopf = 0.05 * weg
        ..kopfweg = Offset(1.4 * weg, 0)
        ..miene = weg > 0.6 ? 'froh' : 'ruhig';
    case Buehnengeste.horchen:
      final legt = _auf(t, 0.1, 0.5);
      h
        ..b = _von(Offset(69, tisch), ohr + const Offset(8, 2), legt)
        ..hb = Hand.flach.mit(w: -0.35, d: -1, f: const [0.6, 0.9, 0.9, 0.9, 0.9])
        ..eb = raus
        ..kopf = 0.1 * legt
        ..kopfweg = Offset(2 * legt, 0)
        ..miene = 'hin';
    case Buehnengeste.schwoeren:
      final auf = _auf(t, 0.1, 0.7);
      h
        ..a = _von(Offset(31, tisch), Offset(46, brust + 9), auf)
        ..b = _von(Offset(69, tisch), const Offset(84, 42), auf)
        ..ha = Hand.flach.mit(w: 1.4)
        ..hb = Hand.zeigt.mit(w: 0, d: -1, f: const [0.6, 1, 1, 0, 0])
        ..eb = raus
        ..miene = 'hoch';
  }
  return h;
}

/// Ein Rand der Krone, an dem man sie fassen kann.
Offset kronenrand(Mime m) => Offset(50 + m.masse.kopf * 0.82, m.masse.oben + 1);

/// Sie weiß nicht weiter und sieht zum Kasten hinunter.
Haltung stockt(Mime m, double t) => ruhe(m, t)
  ..lid = t % 1.9 > 1.75 ? 1 : 0
  ..mund = 0.3
  ..nick = 0.5
  ..kopfweg = Offset(0, 1.6 + 0.4 * _s(t, 0.5))
  ..miene = 'runter';

/// Das Ohr kommt näher.
Haltung lauscht(Mime m, double t) {
  final h = _geste(Buehnengeste.horchen, t + 0.2, m)
    ..kopfweg = const Offset(3, 2)
    ..nick = 0.4;
  return m.masse.dreh > 0 ? h.gespiegelt : h;
}

/// Eine Hand auf dem Herzen, die andere erzählt mit.
Haltung spricht(Mime m, double t, String miene) {
  final y = m.masse.schulterY;
  return ruhe(m, t)
    ..lid = 0
    ..a = Offset(45, y + 13)
    ..ha = Hand.flach.mit(w: 1.35)
    ..b = Offset(84 + 3 * _s(t, 0.45), y - 4 + 3 * _s(t, 0.7))
    ..hb = Hand.offen.mit(w: 0.7 + 0.15 * _s(t, 0.7), d: -1)
    ..eb = const Offset(1, 0.1)
    ..weg = Offset(0, -1.6)
    ..mund = (0.5 + 0.5 * _s(t, 3.1)) * (0.6 + 0.4 * _s(t, 0.8))
    ..miene = miene;
}

/// Sie sieht über alle hinweg in den Saal. Sie hängt nicht. Sie wartet.
Haltung schweigt(Mime m, double t) => ruhe(m, t)
  ..lid = t % 3 > 2.8 ? 1 : 0
  ..weg = Offset(0, -2 + 0.5 * _s(t, 0.25))
  ..miene = 'hoch';

/// Ein Finger vor dem Mund.
Haltung psst(Mime m, double t) {
  final a = _auf(t, 0, 0.2);
  return ruhe(m, t)
    ..lid = 0
    ..b = _von(Offset(69, m.masse.schulterY + 25), Offset(52, m.masse.mund + 2), a)
    ..hb = Hand.zeigt.mit(w: -0.1, d: -1)
    ..eb = const Offset(1, 0.3)
    ..miene = 'schief';
}

Haltung verbeugt(Mime m, double t) {
  final a = _auf(t, 0.1, 0.7) * (1 - _auf(t, 1.6, 2.2));
  return ruhe(m, t)
    ..a = Offset(44, m.masse.schulterY + 12)
    ..ha = Hand.flach.mit(w: 1.3)
    ..weg = Offset(0, 13 * a)
    ..nick = 1.8 * a
    ..lid = a > 0.6 ? 1 : 0
    ..miene = 'froh';
}

abstract final class Souffleurmaler {
  static const _gruen = Color(0xFF9FE8A8), _pappe = Color(0xFFB9A78A), _gold = Color(0xFFE3B544);

  /// Die Bühne von unten, mit der Kulisse aus Pappe.
  static void raum(Canvas c, Buehnenplan p) {
    final s = Stift(c, 171), z = s.z, b = p.buehne, alles = Offset.zero & p.g, m = Offset(b.center.dx, b.bottom - p.breite * 0.62);
    c
      ..drawRect(alles, Paint()..color = const Color(0xFF0E1014))
      ..save()
      ..clipRect(b);
    c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0xFF16202F), Color(0xFF33455C)]));
    s.hauch(m, p.breite * 1.05, const Color(0x88FFE9BC));
    // Die Burg im Hintergrund, mit der Schere geschnitten. Ein Turm lehnt sich an den anderen.
    final boden = b.bottom;
    for (final (x, w, h, d) in const [(-0.86, 0.3, 0.95, 0.02), (-0.5, 0.34, 0.66, 0.0), (0.52, 0.32, 0.74, -0.015), (0.88, 0.32, 1.02, 0.035)]) {
      final o = Offset(b.center.dx + x * b.width / 2, boden), bt = p.breite * w, ht = p.breite * h;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(d);
      final turm = Path()..moveTo(-bt / 2, 0)..lineTo(-bt / 2, -ht);
      final zack = bt / 5;
      for (var i = 0; i < 5; i++) {
        final y = i.isEven ? -ht - zack * 0.9 : -ht;
        turm
          ..lineTo(-bt / 2 + i * zack, y)
          ..lineTo(-bt / 2 + (i + 1) * zack, y);
      }
      turm
        ..lineTo(bt / 2, 0)
        ..close();
      s
        ..koerper(turm, const Color(0xFF6B7488), h: 0.8, tief: 0.2)
        ..linie(turm, const Color(0x66E4D8C0), 0.2);
      // Steine, von jemandem gemalt, der nach drei Reihen keine Lust mehr hatte.
      for (var i = 0; i < 9; i++) {
        final q = Offset(z.zwischen(-0.36, 0.36) * bt, -ht * z.zwischen(0.4, 0.95));
        s.linie(eckPfad(q, bt * 0.2, bt * 0.1, 0.3), const Color(0x55202838), 0.22);
      }
      s.koerper(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: Offset(0, -ht * 0.8), width: bt * 0.24, height: bt * 0.42), topLeft: const Radius.circular(3), topRight: const Radius.circular(3))), const Color(0xFF232B3A), h: 0);
      c.restore();
    }
    // Der Kegel vom Arbeitslicht.
    c.drawPath(
      vieleck([Offset(m.dx - 3, -2), Offset(m.dx + 3, -2), Offset(m.dx + p.breite * 0.75, boden), Offset(m.dx - p.breite * 0.75, boden)]),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.linear(Offset(0, b.top), Offset(0, boden), const [Color(0x33FFE4AC), Color(0x0AFFE4AC)]),
    );
    // Der Vorhang, an beiden Seiten zusammengeschoben.
    for (final seite in const [-1.0, 1.0]) {
      final rand = seite < 0 ? b.left : b.right, w = b.width * (p.hoch ? 0.12 : 0.1);
      for (var i = 4; i >= 0; i--) {
        final x = rand - seite * w * (i + 0.2) / 4.4;
        s.koerper(
          Path()
            ..moveTo(x - w * 0.2, -1)
            ..lineTo(x + w * 0.2, -1)
            ..quadraticBezierTo(x + w * 0.25, b.height * 0.5, x + w * 0.16, boden + 1)
            ..lineTo(x - w * 0.16, boden + 1)
            ..quadraticBezierTo(x - w * 0.25, b.height * 0.5, x - w * 0.2, -1)
            ..close(),
          ton(const Color(0xFF7E2F48), i.isEven ? -0.1 : 0.04),
          h: 0.3,
          glanz: 0.12,
          tief: 0.5,
        );
      }
    }
    c.restore();
    _kasten(c, s, p);
  }

  /// Der Rand des Souffleurkastens, darin das kleine grüne Licht.
  static void _kasten(Canvas c, Stift s, Buehnenplan p) {
    final r = p.hoch ? Rect.fromLTRB(-2, p.buehne.bottom, p.g.width + 2, p.g.height + 2) : Rect.fromLTRB(p.buehne.right, -2, p.g.width + 2, p.g.height + 2);
    maleHolz(s, Path()..addRect(r), const Color(0xFF3A2A20), h: 0.1);
    if (!p.hoch) maleHolz(s, Path()..addRect(Rect.fromLTRB(-2, p.buehne.bottom, p.g.width + 2, p.g.height + 2)), const Color(0xFF3A2A20), h: 0.1);
    final filz = p.kasten.inflate(1);
    s
      ..koerper(eckPfad(filz.center, filz.width, filz.height, 1.2), const Color(0xFF1F3329), h: 0, tief: 0.3)
      ..hauch(Offset(filz.center.dx, filz.top), p.kasten.width * 0.7, const Color(0x5590F0A0));
    // Die Rampe.
    final kante = p.hoch ? Rect.fromLTRB(-2, p.buehne.bottom - 0.6, p.g.width + 2, p.buehne.bottom + 1.8) : Rect.fromLTRB(-2, p.buehne.bottom - 0.6, p.buehne.right + 1.2, p.buehne.bottom + 1.8);
    maleHolz(s, Path()..addRect(kante), const Color(0xFF8A5E38), h: 0.7);
    if (!p.hoch) maleHolz(s, Path()..addRect(Rect.fromLTRB(p.buehne.right - 0.6, -2, p.buehne.right + 1.2, p.buehne.bottom + 1.8)), const Color(0xFF8A5E38), h: 0.7);
    // Die Lampe: eine Klemme, ein Schirm und viel weniger Licht, als man bräuchte.
    final o = p.hoch ? Offset(p.g.width / 2, p.buehne.bottom + 2) : Offset(p.kasten.center.dx, p.kasten.top - 1.4);
    s
      ..metall(vieleck([o + const Offset(-3.4, 1.2), o + const Offset(-2, -1), o + const Offset(2, -1), o + const Offset(3.4, 1.2)]), const Color(0xFF3E7A50), h: 0.5)
      ..hauch(o + const Offset(0, 1.8), 3.4, const Color(0xCCB8FFC0))
      ..strich(o + const Offset(-2.6, 1.3), o + const Offset(2.6, 1.3), const Color(0xFFE4FFE6), 0.4);
  }

  /// Zinnen aus Pappe. Von hinten sind sie mit Klebeband geflickt, von vorn sieht man es auch.
  static void zinnen(Canvas c, Buehnenplan p) {
    final s = Stift(c, 181), z = p.zinnen, h = z.height, n = p.hoch ? 9 : 11, b = z.width / n;
    c
      ..save()
      ..clipRect(p.buehne);
    final mauer = Path()..moveTo(z.left - 1, z.bottom + 1)..lineTo(z.left - 1, z.top);
    for (var i = 0; i < n; i++) {
      final y = i.isEven ? z.top : z.top + h * 0.42, x = z.left + i * b;
      mauer
        ..lineTo(i == 0 ? x - 1 : x, y)
        ..lineTo(i == n - 1 ? x + b + 1 : x + b, y);
    }
    mauer
      ..lineTo(z.right + 1, z.bottom + 1)
      ..close();
    s
      ..koerper(mauer, _pappe, h: 1, glanz: 0.1, tief: 0.16)
      ..linie(mauer, const Color(0xFF5B4B34), 0.3);
    for (var i = 0; i < 18; i++) {
      final q = Offset(z.left + s.z.naechste() * z.width, z.top + h * (0.5 + s.z.naechste() * 0.42));
      s.linie(eckPfad(q, 4.6, 1.9, 0.3), const Color(0x66584632), 0.22);
    }
    final k = Offset(z.left + b * 1.9, z.top + h * 0.34);
    s.koerper(gedreht(eckPfad(Offset.zero, 6.4, 1.8, 0.1), -0.24, k), const Color(0xCCE9DDB6), h: 0.2);
    // Papierschnee, der noch keinen Besen gesehen hat.
    for (var i = 0; i < 60; i++) {
      final q = Offset(z.left + s.z.naechste() * z.width, z.bottom - s.z.naechste() * s.z.naechste() * h * 0.5);
      s.kreis(q, s.z.zwischen(0.16, 0.36), const Color(0xF2FFFFFF));
    }
    c.restore();
  }

  /// Eine nasse Karte um ihre Mitte.
  static void karte(Canvas c, Size g, String text, int i) {
    final s = Stift(c, 190 + i), blatt = s.blatt(g.width, g.height, wellig: 0.06);
    s.papier(blatt, const Color(0xFFF2EBD6), h: 0.6);
    c
      ..save()
      ..clipPath(blatt);
    // Die Nummer ist verlaufen, und das Wasser hat Ränder gelassen.
    final o = Offset(g.width / 2 - 1.7, g.height / 2 - 1.4);
    for (final (r, a) in [if (g.height > 7) ...const [(1.9, 0x1C), (1.2, 0x26), (0.6, 0x3A)]]) {
      s.kreis(o + Offset(s.z.zwischen(-0.4, 0.4), s.z.zwischen(-0.2, 0.5)), r, Color((a << 24) | 0x3A5C9A));
    }
    s
      ..linie(ovalPfad(Offset(-g.width * 0.3, g.height * 0.42), g.width * 0.5, g.height * 0.7), const Color(0x33806A40), 0.2)
      ..linie(ovalPfad(Offset(g.width * 0.2, -g.height * 0.5), g.width * 0.42, g.height * 0.5), const Color(0x26806A40), 0.2);
    c.restore();
    for (var groesse = 2.7; ; groesse -= 0.1) {
      final t = TextPainter(text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: groesse, height: 1.06, fontWeight: FontWeight.w600, color: const Color(0xFF23304E))), textDirection: TextDirection.ltr)
        ..layout(maxWidth: g.width - 2.4);
      if (t.height <= g.height - 1 || groesse < 1.6) {
        t
          ..paint(c, Offset(-g.width / 2 + 1.3, -t.height / 2))
          ..dispose();
        return;
      }
      t.dispose();
    }
  }

  /// Eine Krone aus Goldpapier mit einer Büroklammer, um die Mitte ihres unteren Rands. [b]: ihre Breite.
  static void krone(Canvas c, Offset o, double b, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(b / 10);
    final s = Stift(c, 199), p = Path()
      ..moveTo(-5, 0.4)
      ..lineTo(-5.5, -5)
      ..lineTo(-3, -2.4)
      ..lineTo(-2.3, -6.2)
      ..lineTo(-0.1, -2.8)
      ..lineTo(2.1, -6.3)
      ..lineTo(3, -2.4)
      ..lineTo(5.5, -5.1)
      ..lineTo(5, 0.4)
      ..quadraticBezierTo(0, 1.7, -5, 0.4)
      ..close();
    s
      ..koerper(p, _gold, h: 0.5, glanz: 0.3)
      ..linie(p, const Color(0xFF6E4E12), 0.36);
    for (final (x, f) in const [(-3.0, Color(0xFF4F8FC0)), (0.0, Color(0xFFC04F6A)), (3.0, Color(0xFF5FA868))]) {
      s.koerper(gedreht(eckPfad(Offset.zero, 1.2, 1.2, 0.1), 0.78, Offset(x, -0.7)), f, h: 0.1);
    }
    c.restore();
  }

  /// Drei Punkte: Hier fehlt etwas.
  static void punkte(Canvas c, Offset o, double t) {
    final p = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 9, height: 5), const Radius.circular(2.5)))
      ..addPolygon([o + const Offset(-2.6, 2), o + const Offset(-4.4, 4.6), o + const Offset(-0.6, 2.3)], true);
    c.drawPath(p, Paint()..color = const Color(0xF2FFFDF4));
    for (var i = 0; i < 3; i++) {
      c.drawCircle(o + Offset((i - 1) * 2.3, 0), 0.5 + 0.2 * math.max(0, math.sin(t * 5 - i * 0.9)), Paint()..color = const Color(0xFF33405C));
    }
  }

  /// Ums Ohr: Hierhin muss das Flüstern. [bis]: wie viel schon angekommen ist.
  static void ohr(Canvas c, Offset o, double r, double bis, bool an, double t) {
    final f = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.55
      ..strokeCap = StrokeCap.round;
    c.drawCircle(o, r, f..color = _gruen.withValues(alpha: an ? 0.5 : 0.28 + 0.16 * math.sin(t * 4)));
    if (bis > 0) c.drawArc(Rect.fromCircle(center: o, radius: r), -math.pi / 2, 2 * math.pi * bis, false, f..strokeWidth = 1.1..color = _gruen);
  }

  /// Ein geflüstertes Wort. Es wird unterwegs leiser und größer.
  static void wort(Canvas c, String w, Offset o, double gross, double a, double dreh) {
    final t = TextPainter(text: TextSpan(text: w, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: gross, height: 1, color: _gruen.withValues(alpha: a.clamp(0.0, 1.0)), shadows: [Shadow(color: const Color(0xCC08120C).withValues(alpha: 0.8 * a.clamp(0.0, 1.0)), blurRadius: 1.2)])), textDirection: TextDirection.ltr)..layout();
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreh);
    t
      ..paint(c, Offset(-t.width / 2, -t.height / 2))
      ..dispose();
    c.restore();
  }
}
