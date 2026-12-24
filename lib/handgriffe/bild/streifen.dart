import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import 'geraet.dart' show maleHolz, maleSchraube;
import 'stift.dart';

/// Woraus die Streifen sind und worauf sie liegen.
enum Streifenart {
  /// Schreibmaschine auf schmalem Papier, das kleine e hängt.
  maschine(MSchriftFamilie.papierMaschine, Color(0xFF2A2622), Color(0xFFF2EAD6), 1),

  /// Handschrift auf festem Papier.
  hand(MSchriftFamilie.papierHand, Color(0xFF23304E), Color(0xFFF4EEDC), 1.22),

  /// Kleine Zettel, dicker Bleistift. Einer war im Punsch.
  zettel(MSchriftFamilie.papierHand, Color(0xFF3A3638), Color(0xFFFBF3C4), 1.3),

  /// Verkohlt. Die Tinte glänzt silbern auf Schwarz.
  asche(MSchriftFamilie.papierHand, Color(0xFFD5DAE2), Color(0xFF26221F), 1.22),

  /// Dünnes, feuchtes Durchschlagpapier aus einem Kopierbuch.
  kopie(MSchriftFamilie.papierHand, Color(0xFF5A3F86), Color(0xFFEDE6E6), 1.22),

  /// Von einem Löschblatt auf Seidenpapier durchgepaust, gegen eine helle Scheibe gehalten.
  loesch(MSchriftFamilie.papierHand, Color(0xFF2C3E72), Color(0xFFF8F1EC), 1.3),

  /// Ein altes, dickes Blatt, von dem jeder nur ein Stück hatte.
  urkunde(MSchriftFamilie.erzaehlung, Color(0xFF3A2414), Color(0xFFE9D6A6), 1.05);

  const Streifenart(this.schrift, this.tinte, this.papier, this.gross);

  final String schrift;
  final Color tinte, papier;

  /// Handschrift braucht mehr Platz, um gleich gut lesbar zu sein.
  final double gross;

  static Streifenart aus(String t) => values.firstWhere((a) => a.name == t, orElse: () => hand);
}

/// Wie hoch und breit die Streifen sind, damit alle untereinanderpassen.
class Streifenplan {
  Streifenplan(this.frei, this.g, this.zeilen, this.art, double schriftgrad) {
    final hoch = frei.height > frei.width;
    raum = Rect.fromLTRB(frei.left, frei.top + 1.5, frei.right, frei.top + frei.height * (hoch ? 0.83 : 0.86));
    breite = math.min(raum.width - 4, 62);
    final soll = raum.height - luecke * (zeilen.length - 1) - 1;
    for (grad = 3.9 * math.min(schriftgrad, 1.3); grad > 1.7; grad -= 0.1) {
      if (_messe() <= soll) break;
    }
  }

  static const seite = 2.8;

  /// Abstand zwischen zweien, die nicht zusammenhängen.
  double get luecke => zeilen.length > (raum.height > raum.width ? 7 : 5) ? 1.3 : 1.9;

  final Rect frei;
  final Size g;
  final List<String> zeilen;
  final Streifenart art;
  late final Rect raum;
  late final double breite;
  late double grad;
  late List<double> hoehen;

  TextPainter satz(int i) => TextPainter(
    text: TextSpan(text: zeilen[i], style: TextStyle(fontFamily: art.schrift, fontSize: grad * art.gross, height: 1.14, color: art.tinte, fontWeight: art.schrift == MSchriftFamilie.papierHand ? FontWeight.w600 : FontWeight.w400)),
    textDirection: TextDirection.ltr,
    textAlign: art == Streifenart.urkunde ? TextAlign.center : TextAlign.left,
  )..layout(minWidth: breite - seite * 2, maxWidth: breite - seite * 2);

  double _messe() {
    hoehen = [];
    var summe = 0.0;
    for (var i = 0; i < zeilen.length; i++) {
      final p = satz(i), h = math.max(p.height + 2, 4.0);
      p.dispose();
      hoehen.add(h);
      summe += h;
    }
    return summe;
  }

  double hoehe(List<int> gruppe) => [for (final i in gruppe) hoehen[i]].fold(0, (a, b) => a + b);

  /// Die Mitten aller Streifen, wenn sie so geordnet liegen.
  Map<int, Offset> orte(List<List<int>> gruppen) {
    final ganz = [for (final g in gruppen) hoehe(g)].fold(0.0, (a, b) => a + b) + luecke * (gruppen.length - 1);
    var y = raum.center.dy - ganz / 2;
    final o = <int, Offset>{};
    for (final g in gruppen) {
      for (final i in g) {
        // Was noch nicht zusammenhängt, liegt nicht ganz gerade.
        o[i] = Offset(raum.center.dx + (g.length == 1 ? math.sin(i * 2.7 + 0.8) * 1.3 : 0), y + hoehen[i] / 2);
        y += hoehen[i];
      }
      y += luecke;
    }
    return o;
  }
}

abstract final class Streifenmaler {
  /// Die Risskante [j] an der Stelle [x] (null bis eins): Über [j] endet der eine Streifen, darunter fängt der nächste an.
  static double kante(int j, double x) {
    final a = j * 1.93 + 0.7;
    return 0.62 * math.sin(x * (9 + j % 3 * 2.4) + a) + 0.42 * math.sin(x * (21 + j * 1.7) + a * 2.3) + 0.16 * math.sin(x * 71 + a * 5);
  }

  static Path form(Streifenplan p, int i) {
    final b = p.breite, h = p.hoehen[i], o = <Offset>[], n = p.zeilen.length;
    const schritte = 56;
    double seitlich(double y, int s) => 0.12 * math.sin(y * 2.1 + i * 3 + s);
    for (var k = 0; k <= schritte; k++) {
      final x = k / schritte;
      o.add(Offset(-b / 2 + x * b, -h / 2 + (i == 0 ? 0 : kante(i, x))));
    }
    for (var k = 1; k < 4; k++) {
      final y = -h / 2 + h * k / 4;
      o.add(Offset(b / 2 + seitlich(y, 1), y));
    }
    for (var k = schritte; k >= 0; k--) {
      final x = k / schritte;
      o.add(Offset(-b / 2 + x * b, h / 2 + (i == n - 1 ? 0 : kante(i + 1, x))));
    }
    for (var k = 3; k > 0; k--) {
      final y = -h / 2 + h * k / 4;
      o.add(Offset(-b / 2 + seitlich(y, 2), y));
    }
    return Path()..addPolygon(o, true);
  }

  static void streifen(Canvas c, Streifenplan p, int i) {
    final s = Stift(c, 40 + i), f = form(p, i), art = p.art, b = p.breite, h = p.hoehen[i], r = Rect.fromCenter(center: Offset.zero, width: b, height: h);
    if (art == Streifenart.asche) {
      s.koerper(f, art.papier, h: 0.7, glanz: 0.05, tief: 0.3);
      c
        ..save()
        ..clipPath(f);
      for (var k = 0; k < 70; k++) {
        final o = Offset(s.z.zwischen(-b / 2, b / 2), s.z.zwischen(-h / 2, h / 2));
        c.drawPath(s.klecks(o, s.z.zwischen(0.4, 2.2), s.z.zwischen(0.2, 0.8)), Paint()..color = (k.isEven ? const Color(0xFF4A4440) : const Color(0xFF120F0D)).withValues(alpha: 0.35));
      }
      c.restore();
      // Am Rand glimmt nichts mehr, aber man sieht noch, wo.
      s
        ..linie(f, const Color(0xFF6A3A1E), 0.42)
        ..linie(f, const Color(0x99B8B0A8), 0.14);
    } else {
      s.papier(f, art.papier, h: 0.6, fasern: 40);
      c
        ..save()
        ..clipPath(f);
      switch (art) {
        case Streifenart.maschine:
          for (final x in [-1.0, 1.0]) {
            // Reste vom Kleber.
            c.drawPath(s.klecks(Offset(x * b * 0.44, s.z.zwischen(-h * 0.2, h * 0.2)), 2.4, 1.4), Paint()..color = const Color(0x44B8903A));
          }
        case Streifenart.zettel:
          for (var y = -h / 2 + 2.2; y < h / 2; y += 2.6) {
            s.strich(Offset(-b / 2, y), Offset(b / 2, y), const Color(0x336A8AB0), 0.12);
          }
          if (i == 4) {
            // Der war im Punsch.
            c.drawPath(s.klecks(Offset(b * 0.3, 0), 7, h * 0.44), Paint()..color = const Color(0x44D8703A));
            s.linie(s.klecks(Offset(b * 0.3, 0), 7, h * 0.44), const Color(0x55B0502A), 0.24);
          }
        case Streifenart.kopie:
          for (var k = 0; k < 7; k++) {
            c.drawPath(s.klecks(Offset(s.z.zwischen(-b / 2, b / 2), s.z.zwischen(-h / 2, h / 2)), s.z.zwischen(3, 8), s.z.zwischen(1, 3)), Paint()..color = const Color(0x1A5A6A9A));
          }
          if (i == p.zeilen.length - 1) {
            final o = Offset(b * 0.36, h * 0.24);
            c.drawPath(s.klecks(o, 1.5, 1.2), Paint()..color = art.tinte);
            s.kreis(o + const Offset(2, 0.5), 0.3, art.tinte);
          }
        case Streifenart.loesch:
          // Man sieht das Rosa vom Löschblatt noch durch, und jede Falte.
          for (var k = 0; k < 5; k++) {
            final x = s.z.zwischen(-b / 2, b / 2);
            c.drawPath(s.klecks(Offset(x, s.z.zwischen(-h / 2, h / 2)), s.z.zwischen(3, 8), s.z.zwischen(1.4, 3)), Paint()..color = const Color(0x22F08A8A));
            s.strich(Offset(x, -h), Offset(x + s.z.zwischen(-6, 6), h), const Color(0x55FFFFFF), 0.3);
          }
        case Streifenart.urkunde:
          c.drawRect(r.inflate(2), Paint()..color = [const Color(0x00000000), const Color(0x22A04A2A), const Color(0x223A6A5A), const Color(0x22405A8A)][i % 4]);
          for (final x in [-b / 2 + 1.5, b / 2 - 1.5]) {
            s.strich(Offset(x, -h), Offset(x, h), const Color(0x888A5A2A), 0.24);
          }
        case _:
      }
      c.restore();
      // Die Rissfaser, heller als das Blatt.
      for (final oben in [true, false]) {
        if (oben ? i == 0 : i == p.zeilen.length - 1) continue;
        final k = Path();
        for (var n = 0; n <= 56; n++) {
          final x = n / 56, q = Offset(-b / 2 + x * b, oben ? -h / 2 + kante(i, x) + 0.14 : h / 2 + kante(i + 1, x) - 0.14);
          n == 0 ? k.moveTo(q.dx, q.dy) : k.lineTo(q.dx, q.dy);
        }
        s.linie(k, ton(art.papier, 0.6).withValues(alpha: 0.9), 0.32);
      }
    }
    _schrift(c, p, i);
  }

  static void _schrift(Canvas c, Streifenplan p, int i) {
    final t = p.satz(i), o = Offset(-p.breite / 2 + Streifenplan.seite, -t.height / 2 + 0.1);
    if (p.art != Streifenart.maschine) {
      if (p.art == Streifenart.asche) {
        // Silbern, und nur, wenn das Licht richtig steht.
        c.drawRect(o & Size(t.width, t.height), Paint()..shader = const RadialGradient(radius: 0.9, colors: [Color(0x44A8B4C8), Color(0x00A8B4C8)]).createShader(o & Size(t.width, t.height)));
      }
      t.paint(c, o);
      t.dispose();
      return;
    }
    // Eine Maschine, bei der das kleine e ein wenig tiefer anschlägt.
    final e = <Rect>[
      for (final m in 'e'.allMatches(p.zeilen[i]))
        for (final b in t.getBoxesForSelection(TextSelection(baseOffset: m.start, extentOffset: m.end))) b.toRect().shift(o),
    ];
    final ohne = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((o & Size(t.width, t.height)).inflate(2));
    for (final r in e) {
      ohne.addRect(r);
    }
    c
      ..save()
      ..clipPath(ohne);
    t.paint(c, o);
    c.restore();
    for (final r in e) {
      c
        ..save()
        ..translate(0, p.grad * 0.12)
        ..clipRect(r);
      t.paint(c, o);
      c.restore();
    }
    t.dispose();
  }

  /// Zwei Stückchen Klebefilm über der Naht unter dem Streifen [i], dessen Mitte der Nullpunkt ist.
  static void naht(Canvas c, Streifenplan p, int i) {
    if (p.art == Streifenart.asche) return;
    final s = Stift(c, 70 + i), y = p.hoehen[i] / 2;
    for (final x in [-0.4, 0.4]) {
      final f = gedreht(eckPfad(Offset.zero, 2.5, 5.2, 0.1), 0.06 * math.sin(i * 3 + x * 9), Offset(p.breite * x, y));
      c.drawPath(f, Paint()..color = const Color(0x55FFF8DC));
      s
        ..linie(f, const Color(0x44FFFFFF), 0.12)
        ..strich(Offset(p.breite * x - 0.7, y - 2.2), Offset(p.breite * x - 0.5, y + 2.1), const Color(0x55FFFFFF), 0.4);
    }
  }

  static void raum(Canvas c, Streifenplan p) {
    final s = Stift(c, 5), r = Offset.zero & p.g;
    switch (p.art) {
      case Streifenart.asche:
        _kamin(c, s, r, p);
      case Streifenart.kopie || Streifenart.hand:
        // Ein Schreibtisch mit grünem Leder.
        maleHolz(s, Path()..addRect(r), const Color(0xFF4A2A1C), h: 0.1);
        s.koerper(eckPfad(r.center, r.width - 5, r.height - 5, 1.4), const Color(0xFF27493C), h: 0.5, glanz: 0.12);
        s
          ..linie(eckPfad(r.center, r.width - 7.4, r.height - 7.4, 1), const Color(0xAAC9A24E), 0.24)
          ..koernung(eckPfad(r.center, r.width - 6, r.height - 6, 1.2), 700, const Color(0x1AFFFFFF), const Color(0x33000000), r: 0.14);
      case Streifenart.maschine:
        maleHolz(s, Path()..addRect(r), const Color(0xFF6A4A30), h: 0.1);
        // Der offene Aktendeckel, aus dem sie kommen.
        s
          ..koerper(eckPfad(p.raum.center, p.breite + 9, p.raum.height + 3, 0.8), const Color(0xFFB79A68), h: 0.8)
          ..koerper(eckPfad(p.raum.center + const Offset(0.8, 0.6), p.breite + 6.4, p.raum.height + 0.4, 0.5), const Color(0xFFCDB486), h: 0.3);
      case Streifenart.zettel:
        // Das Rednerpult, und darüber Lampions.
        maleHolz(s, Path()..addRect(r), const Color(0xFF7A5234), h: 0.1);
        for (var k = 0; k < 7; k++) {
          s.hauch(Offset(r.width * (k + 0.5) / 7, 2), 9, [const Color(0x55FFB45A), const Color(0x55F0785A), const Color(0x5580C080)][k % 3]);
        }
        s.koerper(eckPfad(p.raum.center, p.breite + 8, p.raum.height + 2.6, 1), const Color(0xFF8E6340), h: 0.8);
        for (final e in [const Offset(-1, -1), const Offset(1, -1), const Offset(-1, 1), const Offset(1, 1)]) {
          maleSchraube(s, p.raum.center + Offset(e.dx * (p.breite / 2 + 2.8), e.dy * p.raum.height / 2), 0.6);
        }
      case Streifenart.loesch:
        _trockner(c, s, r, p);
      case Streifenart.urkunde:
        maleHolz(s, Path()..addRect(r), const Color(0xFF3E2A22), h: 0.1);
        s
          ..koerper(eckPfad(p.raum.center, p.breite + 8, p.raum.height + 3, 0.6), const Color(0xFF6A2F2C), h: 0.8)
          ..linie(eckPfad(p.raum.center, p.breite + 6, p.raum.height + 1, 0.4), const Color(0xAAD9AE5C), 0.3)
          ..hauch(p.raum.center, 40, const Color(0x33FFD79A));
    }
    c.drawRect(r, Paint()..shader = RadialGradient(radius: 1, colors: const [Color(0x00000000), Color(0x77000000)], stops: const [0.6, 1]).createShader(r));
  }

  static void _kamin(Canvas c, Stift s, Rect r, Streifenplan p) {
    c.drawRect(r, Paint()..color = const Color(0xFF1C1714));
    for (var y = 0.0, z = 0; y < r.height; y += 6, z++) {
      for (var x = z.isEven ? -5.0 : 0.0; x < r.width; x += 11) {
        s.koerper(eckPfad(Offset(x + 5.2, y + 2.8), 10.2, 5.2, 0.5), misch(const Color(0xFF4A3028), const Color(0xFF2E211C), s.z.naechste()), h: 0.3, glanz: 0.05);
      }
    }
    c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xCC0E0A08), Color(0x440E0A08)]).createShader(r));
    // Ein Backblech aus der Küche: Darauf kann man sie auslegen.
    s
      ..koerper(eckPfad(p.raum.center, p.breite + 7, p.raum.height + 3, 1.2), const Color(0xFF6A6E72), h: 1)
      ..koerper(eckPfad(p.raum.center, p.breite + 4.6, p.raum.height + 0.6, 0.8), const Color(0xFF9AA0A2), h: 0.1, glanz: 0.22);
    for (var k = 0; k < 150; k++) {
      final o = Offset(s.z.naechste() * r.width, s.z.naechste() * r.height);
      c.drawPath(s.klecks(o, s.z.zwischen(0.1, 0.6), s.z.zwischen(0.1, 0.4)), Paint()..color = [const Color(0x99B8B0A8), const Color(0x99302822), const Color(0x99706860)][k % 3]);
    }
  }

  /// Die runde Scheibe vom Trockner, und dahinter ist Licht.
  static void _trockner(Canvas c, Stift s, Rect r, Streifenplan p) {
    c.drawRect(r, Paint()..color = const Color(0xFFD8DCD8));
    s.koerper(Path()..addRect(r), const Color(0xFFD4DAD6), h: 0);
    final m = p.raum.center, q = math.max(p.breite, p.raum.height) * 0.62;
    s
      ..metall(kreisPfad(m, q + 3.4), const Color(0xFFB8C0C4), h: 1)
      ..kreis(m, q, const Color(0xFF2A3036));
    c.drawCircle(m, q - 0.6, Paint()..shader = const RadialGradient(colors: [Color(0xFFFFF6D8), Color(0xFFE8D8A8), Color(0xFF8A8468)], stops: [0, 0.6, 1]).createShader(Rect.fromCircle(center: m, radius: q)));
    for (var k = 0; k < 40; k++) {
      final w = k * 2.399, d = math.sqrt(k / 40) * (q - 3);
      s.kreis(m + Offset(math.cos(w), math.sin(w)) * d, 0.5, const Color(0x33706A50));
    }
    s.linie(Path()..addArc(Rect.fromCircle(center: m, radius: q - 2.4), -2.6, 0.9), const Color(0x99FFFFFF), 1);
  }
}
