import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../radiobau_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz, maleSchraube, maleText;
import 'stift.dart';

/// Wo ein Teil liegt, und wie groß es dort ist.
typedef Teillage = ({Offset mitte, double gross});

Teillage mischeTeil(Teillage a, Teillage b, double k) => (mitte: Offset.lerp(a.mitte, b.mitte, k)!, gross: a.gross + (b.gross - a.gross) * k);

/// Oben oder links das Brett mit den vier Plätzen, darunter oder daneben erst die Teile, dann der Plan, dann der Kristall unter der Lupe.
class Radioplan {
  Radioplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final unten = g.height * 0.795, o = frei.top + 0.2;
      brett = Rect.fromLTRB(1.6, o, g.width - 1.6, o + (unten - o) * 0.605);
      feld = Rect.fromLTRB(1.6, brett.bottom + 1.6, g.width - 1.6, unten);
    } else {
      final o = math.max(10.6, frei.top);
      brett = Rect.fromLTRB(1.8, o, g.width * 0.55, g.height * 0.805);
      feld = Rect.fromLTRB(brett.right + 2, o, g.width - 10.4, g.height * 0.84);
    }
    s.brett = Radiobrett(brett, s.folge);
    final n = s.teile.length, spalten = hoch ? (n <= 4 ? 2 : (n <= 6 ? 3 : 4)) : (n <= 4 ? 2 : (n <= 6 ? 3 : 4)), reihen = (n / spalten).ceil(), w = feld.width / spalten, h = feld.height / reihen;
    for (final (i, t) in s.teile.indexed) {
      final z = i ~/ spalten, da = math.min(spalten, n - z * spalten), l = feld.center.dx - da * w / 2, c = Offset(l + (i % spalten + 0.5) * w, feld.top + (z + 0.5) * h), f = fundstuecke[t.was]!;
      daheim.add((mitte: c - const Offset(0, 1.3), gross: math.min(1.2, math.min((w - 1.6) / f.breite, (h - 4) / f.hoehe))));
      zellen.add(Rect.fromCenter(center: c, width: w, height: h));
    }
    for (final MapEntry(:key, value: r) in s.brett.kasten.entries) {
      auf[key] = Offset(r.center.dx, r.center.dy + streifen / 2 - 0.1);
    }
    // Der Kristall und das Band mit dem Ton darüber.
    lupe = math.min(feld.width / 41, (feld.height - 5.4) / 21.4);
    final ganz = 5.4 + 21.4 * lupe, oben = feld.center.dy - ganz / 2;
    band = Rect.fromLTRB(feld.left + 1, oben, feld.right - 1, oben + 4.8);
    glas = Rect.fromCenter(center: Offset(feld.center.dx, oben + 5.4 + 10.7 * lupe), width: 40.4 * lupe, height: 21.2 * lupe);
  }

  static const teil = 0.52, streifen = 2.3;

  final Size g;
  final RadiobauSpiel s;
  final bool hoch;
  late final Rect brett, feld, band, glas;

  /// Einheiten der Szene je Einheit des Kristalls.
  late final double lupe;
  final daheim = <Teillage>[], zellen = <Rect>[];
  final auf = <Radioplatz, Offset>{};

  Teillage platz(Radioteil t) {
    if (!t.sitzt) return daheim[t.nr];
    final r = s.brett.kasten[t.platz!]!, f = fundstuecke[t.was]!;
    return (mitte: auf[t.platz!]!, gross: math.min(1.2, math.min((r.width - 1.2) / f.breite, (r.height - streifen - 0.6) / f.hoehe)));
  }

  Offset vomKristall(Offset p) => glas.center + p * lupe;
  Offset zumKristall(Offset p) => (p - glas.center) / lupe;
}

/// Die Wörter auf Brett und Plan.
typedef Radioworte = Map<Radioplatz, ({String name, String tut})>;

class Radiomaler {
  Radiomaler(this.p, this.s, this.worte, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _decke(c);
      _brett(c);
    });
    final n = _papier;
    zettel = rastere(n.inflate(2).size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(2 - n.left, 2 - n.top);
      _plan(c, n);
    });
    stein = rastere(p.glas.inflate(3).size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(3 - p.glas.left, 3 - p.glas.top);
      _kristall(c);
    });
    for (final t in s.teile) {
      final f = fundstuecke[t.was]!, k = dichte * 1.2;
      teile.add(
        rastere(Size(f.breite + 4, f.hoehe + 4) * k, (c) {
          c
            ..scale(k)
            ..translate(f.breite / 2 + 2, f.hoehe / 2 + 2);
          maleFundstueck(c, t.was, 40 + t.nr);
        }),
      );
    }
  }

  final Radioplan p;
  final RadiobauSpiel s;
  final Radioworte worte;
  final double dichte;
  late final ui.Image grund, zettel, stein;
  final teile = <ui.Image>[];

  static const kreide = Color(0xFFF6EFDC), kupfer = Color(0xFFD98A4E);

  void dispose() {
    for (final b in [grund, zettel, stein, ...teile]) {
      b.dispose();
    }
  }

  static void bild(Canvas c, ui.Image i, Rect r, [double deckt = 1]) => c.drawImageRect(
    i,
    Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()),
    r,
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(255, 255, 255, deckt.clamp(0.0, 1.0)),
  );

  static Path _eck(Rect r, double rund) => Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(rund)));

  // -------------------------------------------------------------------- Decke

  void _decke(Canvas c) {
    final r = Offset.zero & p.g, s = Stift(c, 61), z = s.z;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF33466A), Color(0xFF283857), Color(0xFF1A2540)], const [0, 0.55, 1]));
    // Grobe Wolle.
    for (var i = 0; i < 900; i++) {
      final o = Offset(z.zwischen(0, r.width), z.zwischen(0, r.height)), w = z.zwischen(-0.5, 0.5) + (i.isEven ? 0 : math.pi / 2);
      s.strich(o, o + Offset.fromDirection(w, z.zwischen(0.5, 1.4)), i % 3 == 0 ? const Color(0x1AFFFFFF) : const Color(0x22000814), 0.12);
    }
    // Zwei Streifen, wie sie auf jeder Decke der Eisenbahn sind.
    for (final (y, b, f) in [(r.height * 0.045, 1.8, const Color(0x66E9DDBE)), (r.height * 0.045 + 2.6, 0.5, const Color(0x66C08A4A)), (r.height * 0.965, 1.8, const Color(0x4DE9DDBE))]) {
      c.drawRect(Rect.fromLTWH(0, y, r.width, b), Paint()..color = f);
      for (var x = 0.0; x < r.width; x += 0.7) {
        s.strich(Offset(x, y), Offset(x + 0.3, y + b), const Color(0x1F0A1020), 0.14);
      }
    }
    for (final (a, b, d) in [(const Offset(0.1, 0.72), const Offset(0.5, 0.66), 1.4), (const Offset(0.62, 0.92), const Offset(1.02, 0.82), 1.8), (const Offset(0.7, 0.03), const Offset(1.0, 0.16), 1.6)]) {
      final von = Offset(a.dx * r.width, a.dy * r.height), bis = Offset(b.dx * r.width, b.dy * r.height), m = (von + bis) / 2 + const Offset(1, 2.4);
      for (final (o, f) in const [(Offset(0, 0.9), Color(0x330A1020)), (Offset.zero, Color(0x1FFFFFFF))]) {
        c.drawPath(
          Path()
            ..moveTo(von.dx + o.dx, von.dy + o.dy)
            ..quadraticBezierTo(m.dx + o.dx, m.dy + o.dy, bis.dx + o.dx, bis.dy + o.dy),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = d
            ..color = f
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
        );
      }
    }
    // Die Leselampe über dem Bett.
    final l = Offset(p.hoch ? r.width * 0.5 : r.width * 0.45, p.brett.center.dy), w = r.longestSide * 0.62;
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(l, w, const [Color(0x52FFD79A), Color(0x1FFFC070), Color(0x00000000)], const [0, 0.5, 1]));
  }

  // -------------------------------------------------------------------- Brett

  void _brett(Canvas c) {
    final s = Stift(c, 62), r = p.brett, b = p.s.brett;
    maleHolz(s, _eck(r, 1.2), const Color(0xFF8A5F3A));
    s.linie(_eck(r.deflate(0.5), 0.9), const Color(0x33FFE6B8), 0.16);
    for (final e in [r.topLeft + const Offset(1.3, 1.3), r.topRight + const Offset(-1.3, 1.3), r.bottomLeft + const Offset(1.3, -1.3), r.bottomRight + const Offset(-1.3, -1.3)]) {
      maleSchraube(s, e, 0.5);
    }
    for (final MapEntry(key: x, value: k) in b.kasten.entries) {
      final w = worte[x]!;
      // Ein Feld aus Kreide, von Hand gezogen.
      c.drawRRect(RRect.fromRectAndRadius(k, const Radius.circular(1)), Paint()..color = const Color(0x402A1608));
      final strich = Path();
      for (final m in _eck(k, 1).computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 1.9) {
          strich.addPath(m.extractPath(d, math.min(m.length, d + 1.25)), Offset(s.z.zwischen(-0.06, 0.06), s.z.zwischen(-0.06, 0.06)));
        }
      }
      s.linie(strich, kreide.withValues(alpha: 0.75), 0.24);
      maleText(c, w.name, Offset(k.center.dx, k.top + 1.45), 1.75, kreide, dick: FontWeight.w700, zeilen: 1, breite: k.width - 0.6);
      final frei = k.height - Radioplan.streifen;
      symbol(s, x, Offset(k.center.dx, k.top + Radioplan.streifen + frei * 0.34), math.min(1, frei / 9.6), kreide.withValues(alpha: 0.8), plusRechts: this.s.plusRechts);
      maleText(c, w.tut, Offset(k.center.dx, k.bottom - 2.1), 1.6, kreide.withValues(alpha: 0.9), breite: k.width - 1, zeilen: 2, zeile: 1.12);
    }
    for (final k in klemmen) {
      _klemme(s, b.ort(k), k.nr);
      if (k.platz == Radioplatz.strom) _polung(s, b.ort(k) + const Offset(0, -2.8), 0.85, this.s.plus(k), kreide, 0.3);
    }
  }

  static void _polung(Stift s, Offset o, double g, bool plus, Color f, double b) {
    s.strich(o - Offset(g, 0), o + Offset(g, 0), f, b);
    if (plus) s.strich(o - Offset(0, g), o + Offset(0, g), f, b);
  }

  static void _klemme(Stift s, Offset o, int nr) {
    s
      ..metall(kreisPfad(o, 1.25), const Color(0xFFB98B3A), h: 0.35, kante: 0.1)
      ..metall(kreisPfad(o, 0.8), const Color(0xFFE2BE6C), h: 0.15, kante: 0.08)
      ..strich(o + Offset.fromDirection(nr * 1.1, 0.6), o - Offset.fromDirection(nr * 1.1, 0.6), const Color(0xFF5A3C12), 0.2);
  }

  /// Das Zeichen, mit dem jeder Bastler sofort weiß, was gemeint ist.
  static void symbol(Stift s, Radioplatz x, Offset o, double g, Color f, {required bool plusRechts}) {
    final b = 0.34 * g;
    Offset q(double x, double y) => o + Offset(x, y) * g;
    switch (x) {
      case Radioplatz.antenne:
        s
          ..strich(q(0, 2.4), q(0, -2), f, b)
          ..strich(q(0, 0.2), q(-1.9, -2.1), f, b)
          ..strich(q(0, 0.2), q(1.9, -2.1), f, b);
      case Radioplatz.detektor:
        s
          ..linie(vieleck([q(-1.2, -1.5), q(-1.2, 1.5), q(1.1, 0)]), f, b)
          ..strich(q(1.2, -1.6), q(1.2, 1.6), f, b)
          ..strich(q(-3, 0), q(-1.2, 0), f, b)
          ..strich(q(1.2, 0), q(3, 0), f, b);
      case Radioplatz.lautsprecher:
        s
          ..linie(eckPfad(q(-1.3, 0), 1.1 * g, 1.9 * g), f, b)
          ..linie(vieleck([q(-0.7, -0.9), q(1.3, -2.2), q(1.3, 2.2), q(-0.7, 0.9)]), f, b);
        for (final r in const [1.5, 2.4]) {
          s.linie(Path()..addArc(Rect.fromCircle(center: q(0.9, 0), radius: r * g), -0.6, 1.2), f, b * 0.8);
        }
      case Radioplatz.strom:
        final v = plusRechts ? 1.0 : -1.0;
        s
          ..strich(q(0.6 * v, -2), q(0.6 * v, 2), f, b)
          ..strich(q(-0.6 * v, -1), q(-0.6 * v, 1), f, b * 1.9)
          ..strich(q(0.6 * v, 0), q(3 * v, 0), f, b)
          ..strich(q(-0.6 * v, 0), q(-3 * v, 0), f, b);
        _polung(s, q(2.1 * v, -1.4), 0.6 * g, true, f, b * 0.8);
        _polung(s, q(-2.1 * v, -1.4), 0.6 * g, false, f, b * 0.8);
    }
  }

  // --------------------------------------------------------------------- Plan

  Rect get _papier => Rect.fromCenter(center: p.feld.center, width: math.min(p.feld.width - 3, 41), height: math.min(p.feld.height - 1, 27));

  /// Die vier Ecken auf dem Papier, in der Reihenfolge, in der es herumgeht.
  Map<Radioplatz, Offset> get ecken {
    final r = _papier, x = r.width * 0.27, y = r.height * 0.24, m = r.center;
    return {Radioplatz.antenne: m + Offset(-x, -y), Radioplatz.detektor: m + Offset(x, -y), Radioplatz.lautsprecher: m + Offset(x, y), Radioplatz.strom: m + Offset(-x, y)};
  }

  static const _tinte = Color(0xFF35507E);

  /// Von wo nach wo der Strich zwischen zwei Zeichen geht.
  Path strecke(Radioplatz a, Radioplatz b) {
    final e = ecken, x = e[a]!, y = e[b]!;
    // Oben und unten gerade hinüber, an den Seiten außen herum.
    if ((x.dy - y.dy).abs() < 1) {
      final d = Offset((y - x).dx.sign * 4.4, 0);
      return Path()
        ..moveTo(x.dx + d.dx, x.dy)
        ..quadraticBezierTo((x.dx + y.dx) / 2, x.dy - 0.5, y.dx - d.dx, y.dy);
    }
    final aussen = x.dx + (x.dx > _papier.center.dx ? 6.4 : -6.4), v = (x.dx - aussen).sign * 2;
    return Path()
      ..moveTo(aussen + v, x.dy)
      ..quadraticBezierTo(aussen, x.dy, aussen - 0.1, x.dy + (y.dy - x.dy) * 0.25)
      ..lineTo(aussen + 0.1, y.dy - (y.dy - x.dy) * 0.25)
      ..quadraticBezierTo(aussen, y.dy, aussen + v, y.dy);
  }

  void _plan(Canvas c, Rect r) {
    final s = Stift(c, 63);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(-0.012)
      ..translate(-r.center.dx, -r.center.dy);
    s.papier(_eck(r, 0.3), const Color(0xFFF4ECD6), h: 0.7, fasern: 40);
    for (var x = r.left + 1.5; x < r.right - 0.4; x += 1.5) {
      s.strich(Offset(x, r.top + 0.2), Offset(x, r.bottom - 0.2), const Color(0x26708CB4), 0.08);
    }
    for (var y = r.top + 1.5; y < r.bottom - 0.4; y += 1.5) {
      s.strich(Offset(r.left + 0.2, y), Offset(r.right - 0.2, y), const Color(0x26708CB4), 0.08);
    }
    // Zweimal gefaltet, und ein Rand von einer Tasse.
    s
      ..strich(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), const Color(0x22000000), 0.2)
      ..strich(Offset(r.center.dx + 0.2, r.top), Offset(r.center.dx + 0.2, r.bottom), const Color(0x66FFFFFF), 0.14)
      ..linie(Path()..addArc(Rect.fromCircle(center: r.bottomRight + const Offset(-3, -0.6), radius: 4.2), 3.2, 2.2), const Color(0x33A06A30), 0.5);
    for (final (a, b) in const [(Radioplatz.antenne, Radioplatz.detektor), (Radioplatz.detektor, Radioplatz.lautsprecher), (Radioplatz.lautsprecher, Radioplatz.strom), (Radioplatz.strom, Radioplatz.antenne)]) {
      s.linie(strecke(a, b), _tinte, 0.34);
    }
    for (final MapEntry(key: x, value: o) in ecken.entries) {
      symbol(s, x, o - Offset(0, x.index < 2 ? 0 : 0), 0.98, _tinte, plusRechts: true);
      maleText(c, worte[x]!.name, o + const Offset(0, 4), 2, _tinte, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w600, zeilen: 1);
    }
    c.restore();
  }

  /// Der Plan auf der Decke. Was schon verbunden ist, ist mit Rotstift nachgezogen.
  void plan(Canvas c, double da) {
    if (da < 0.01) return;
    final r = _papier.inflate(2), weg = Offset(0, (1 - da) * 6);
    bild(c, zettel, r.shift(weg), da);
    c
      ..save()
      ..translate(weg.dx, weg.dy)
      ..translate(r.center.dx, r.center.dy)
      ..rotate(-0.012)
      ..translate(-r.center.dx, -r.center.dy);
    for (final d in s.draehte) {
      final x = d.a.platz, y = d.b.platz, vor = (y.index - x.index) % 4 == 1;
      for (final m in strecke(vor ? x : y, vor ? y : x).computeMetrics()) {
        c.drawPath(
          m.extractPath(0, m.length * (d.seit / 0.6).clamp(0.0, 1.0)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFFD9793A).withValues(alpha: 0.9 * da),
        );
      }
    }
    c.restore();
  }

  // ----------------------------------------------------------------- Kristall

  void _kristall(Canvas c) {
    final s = Stift(c, 64), r = p.glas, z = s.z, k = p.lupe, rahmen = _eck(r, 4 * k);
    s
      ..schatten(_eck(r.inflate(0.6), 4.4 * k), h: 1.4, staerke: 0.7)
      ..metall(_eck(r.inflate(0.7), 4.6 * k), const Color(0xFFC79A3F), h: 0, kante: 0.16);
    c
      ..drawPath(rahmen, Paint()..shader = ui.Gradient.radial(r.center, r.width * 0.6, const [Color(0xFF3B3446), Color(0xFF15121E)]))
      ..save()
      ..clipPath(rahmen)
      ..translate(r.center.dx, r.center.dy)
      ..scale(k);
    // Lauter Würfel, von hinten nach vorn, die größten in der Mitte.
    final (f, blitz) = switch (this.s.teile.firstWhere((t) => t.platz == Radioplatz.detektor).was) {
      'katzengold' => (const Color(0xFFA8883E), const Color(0xFFFFF0B4)),
      'kohle' => (const Color(0xFF3A3A44), const Color(0xFFA9B0C4)),
      _ => (const Color(0xFF8790A0), const Color(0xFFEAF1FB)),
    };
    final w = <(double, double, double, double)>[];
    for (var y = -8.2; y <= 8.4; y += 2.1) {
      for (var x = -18.0 + (w.length.isEven ? 0 : 1.4); x <= 18; x += 2.9) {
        final o = Offset(x + z.zwischen(-0.9, 0.9), y + z.zwischen(-0.7, 0.7));
        if (RadiobauSpiel.imKristall(o, 0.6)) w.add((o.dx, o.dy, z.zwischen(1.5, 2.7), z.zwischen(-0.7, 0.7)));
      }
    }
    final rand = Path();
    for (var i = 0; i < 40; i++) {
      final a = i * math.pi / 20, e = Offset(math.cos(a), math.sin(a));
      var l = 6.0;
      while (RadiobauSpiel.imKristall(e * l)) {
        l += 0.3;
      }
      final o = e * (l + z.zwischen(-0.5, 0.5));
      i == 0 ? rand.moveTo(o.dx, o.dy) : rand.lineTo(o.dx, o.dy);
    }
    s.koerper(rand..close(), ton(f, -0.45), h: 1, glanz: 0.1, tief: 0.4);
    for (final (x, y, g, dreh) in w) {
      Offset o(double a, double b) => Offset(x, y) + Offset(a * math.cos(dreh) - b * math.sin(dreh), a * math.sin(dreh) + b * math.cos(dreh)) * g;
      final h = z.zwischen(0, 0.4), oben = vieleck([o(-1, -0.4), o(0, -1), o(1, -0.4), o(0, 0.2)]);
      s
        ..schatten(vieleck([o(-1, -0.4), o(0, -1), o(1, -0.4), o(1, 0.5), o(0, 1.1), o(-1, 0.5)]), h: 0.3, staerke: 0.55)
        ..koerper(oben, misch(f, blitz, 0.2 + h), h: 0, glanz: 0.4)
        ..koerper(vieleck([o(-1, -0.4), o(0, 0.2), o(0, 1.1), o(-1, 0.5)]), misch(f, blitz, h * 0.4), h: 0, glanz: 0.14)
        ..koerper(vieleck([o(1, -0.4), o(0, 0.2), o(0, 1.1), o(1, 0.5)]), ton(f, -0.4), h: 0, glanz: 0.1)
        ..linie(Path()..moveTo(o(-1, -0.4).dx, o(-1, -0.4).dy)..lineTo(o(0, 0.2).dx, o(0, 0.2).dy)..lineTo(o(1, -0.4).dx, o(1, -0.4).dy), blitz.withValues(alpha: 0.6), 0.12);
      // Stufen auf manchen Flächen, wie Treppen für sehr kleine Leute.
      if (h > 0.2) {
        for (final u in const [0.3, 0.6]) {
          s.strich(Offset.lerp(o(-1, -0.4), o(0, 0.2), u)!, Offset.lerp(o(0, -1), o(1, -0.4), u)!, const Color(0x59FFFFFF), 0.09);
        }
      }
    }
    // Licht von links oben und ein dunkler Rand.
    c
      ..drawRect(const Rect.fromLTRB(-24, -14, 24, 14), Paint()..shader = ui.Gradient.radial(const Offset(-7, -6), 26, const [Color(0x40FFE7B8), Color(0x00FFE7B8)]))
      ..restore()
      ..drawPath(
        rahmen,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = const Color(0x80000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 1.2),
      );
    s.linie(Path()..addArc(r.deflate(1.2), 3.5, 0.9), const Color(0x40FFFFFF), 0.5);
  }

  /// Der Kristall unter der Lupe und die Nadel darauf.
  void kristall(Canvas c, double da, double t, {required bool gefasst}) {
    if (da < 0.01) return;
    final hinein = 0.86 + 0.14 * da, m = p.glas.center;
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(hinein)
      ..translate(-m.dx, -m.dy);
    bild(c, stein, p.glas.inflate(3), da);
    if (da > 0.6) {
      final f = (da - 0.6) / 0.4;
      _nadel(c, t, f, gefasst: gefasst);
    }
    c.restore();
  }

  void _nadel(Canvas c, double t, double da, {required bool gefasst}) {
    final s = Stift(c, 65), k = p.lupe, r = p.glas, zittert = this.s.seitRutsch < 0.6 ? 0.5 * math.sin(this.s.seitRutsch * 60) * (1 - this.s.seitRutsch / 0.6) : 0.0;
    final spitze = p.vomKristall(this.s.nadel) + Offset(zittert, zittert * 0.4), hebt = (gefasst ? 0.0 : 0.0) + (1 - da) * 5;
    // Der Arm kommt von rechts oben, davor eine kleine Spirale, damit die Spitze ganz sanft aufsitzt.
    final arm = Offset(r.right - 2.6 * k, r.top - 0.4), kopf = Offset.lerp(arm, spitze, 0.34)! + Offset(0, -1.6 * k - hebt), ziel = spitze - Offset(0, hebt), d = ziel - kopf, w = d.direction;
    c.drawPath(
      Path()
        ..moveTo(arm.dx, arm.dy + 1)
        ..quadraticBezierTo(kopf.dx + 1, kopf.dy + 3 * k, spitze.dx + 0.2, spitze.dy + 0.3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.4),
    );
    s
      ..strang(Path()..moveTo(arm.dx, arm.dy)..lineTo(kopf.dx, kopf.dy), const Color(0xFFC79A3F), 1.1 * k, h: 0.8)
      ..metall(kreisPfad(arm, 1.7 * k), const Color(0xFFB98B3A), h: 0.6)
      ..kreis(arm, 0.6 * k, const Color(0xFF4A3210));
    final feder = Path()..moveTo(kopf.dx, kopf.dy);
    const n = 64;
    for (var i = 1; i <= n; i++) {
      final u = i / n, a = u * 5 * 2 * math.pi, dick = u < 0.62 ? 0.95 * k : 0.95 * k * math.max(0, 1 - (u - 0.62) / 0.12), o = Offset.lerp(kopf, ziel, u)! + Offset.fromDirection(w + math.pi / 2, math.sin(a) * dick) + Offset.fromDirection(w, math.cos(a) * dick * 0.4);
      feder.lineTo(o.dx, o.dy);
    }
    feder.lineTo(ziel.dx, ziel.dy);
    s
      ..linie(feder.shift(const Offset(0.1, 0.14)), const Color(0x80000000), 0.3)
      ..linie(feder, const Color(0xFFF0C878), 0.26)
      ..metall(kreisPfad(kopf, 0.9 * k), const Color(0xFFE2BE6C), h: 0.3);
    // An der Spitze glimmt es, je deutlicher es wird.
    final g = this.s.gesucht, v = this.s.staerke(g), halt = this.s.halt / this.s.ganzeZeit;
    if (v > 0.05) {
      c.drawCircle(
        spitze,
        3.4 * k,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(colors: [Color.fromRGBO(255, 205, 110, 0.6 * v * (0.8 + 0.2 * math.sin(t * 13))), const Color(0x00FFCD6E)]).createShader(Rect.fromCircle(center: spitze, radius: 3.4 * k)),
      );
    }
    s.kreis(spitze, 0.34, const Color(0xFFFFF2C8));
    final kreis = Rect.fromCircle(center: spitze, radius: 2.7 * k);
    c.drawCircle(
      spitze,
      2.7 * k,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.3
        ..color = Color.fromRGBO(255, 244, 214, 0.55 * da),
    );
    if (halt > 0) {
      c.drawArc(
        kreis,
        -math.pi / 2,
        2 * math.pi * halt.clamp(0.0, 1.0),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.75
          ..color = const Color(0xFFFFD36A),
      );
    }
  }

  // ---------------------------------------------------------------------- Ton

  static double _rausch(double x) => (math.sin(x * 12.9898) * 43758.5453 % 1) * 2 - 1;

  /// Was gerade aus dem Radio kommt, zum Hinsehen: Rauschen ist kraus, ein Pfeifen eng, eine Stimme weich und golden.
  void ton_(Canvas c, double da, double t) {
    if (da < 0.01) return;
    final r = p.band, f = s.gesucht, v = s.staerke(f), alle = s.flecken.map(s.staerke).fold(0.0, math.max), m = r.center.dy, h = r.height * 0.46, weg = Path();
    const n = 150;
    for (var i = 0; i <= n; i++) {
      final u = i / n, x = u * 34, rand = math.sin(math.pi * u);
      var y = (1 - 0.92 * alle) * 0.34 * _rausch(i * 1.7 + (t * 24).floor() * 3.1);
      for (final k in s.flecken) {
        final a = s.staerke(k);
        if (a < 0.02) continue;
        y += a * _muster(k, x, t);
      }
      final o = Offset(r.left + r.width * u, m + y.clamp(-1.0, 1.0) * h * rand);
      i == 0 ? weg.moveTo(o.dx, o.dy) : weg.lineTo(o.dx, o.dy);
    }
    final farbe = Color.lerp(Color.lerp(const Color(0xFFB9C3D6), const Color(0xFF8FD0E8), alle)!, const Color(0xFFFFD36A), v)!;
    Paint stift(double b, double a) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = b
      ..color = farbe.withValues(alpha: a * da);
    c
      ..drawPath(weg, stift(1.3, 0.16 + 0.14 * v))
      ..drawPath(weg, stift(0.28 + 0.16 * v, 0.95));
  }

  double _muster(Kristallfleck k, double x, double t) {
    if (k.richtig) return math.pow(math.sin(x * 0.42 - t * 2.1), 2) * math.sin(x * 2.3 - t * 11) * 0.95;
    return switch (k.klang) {
      'quelle_pfeifton' => 0.5 * math.sin(x * 7 - t * 9),
      'quelle_funk' => math.sin(x * 0.9 - t * 3) + math.sin(x * 0.37 - t * 1.23) > 0.3 ? 0.7 * math.sin(x * 9 - t * 6) : 0.03 * math.sin(x * 9),
      'quelle_uhren' || 'quelle_regen' => (x * 0.35 - t).floor() != (x * 0.35 - t - 0.12).floor() ? 0.9 : 0.03,
      _ => 0.75 * math.sin(x * 1.1 - t * 3.4) * (0.6 + 0.4 * math.sin(x * 0.23 - t)),
    };
  }

  // -------------------------------------------------------------------- Teile

  void teil(Canvas c, Radioteil t, Teillage l, {double hebt = 0, double dreh = 0, double glueht = 0}) {
    final f = fundstuecke[t.was]!, k = l.gross * (1 + 0.12 * hebt);
    if (hebt > 0.02) {
      c.drawOval(
        Rect.fromCenter(center: l.mitte + Offset(1, 2.6) * hebt, width: f.breite * k * 0.9, height: f.hoehe * k * 0.8),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, 0.35 * hebt)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
    }
    if (glueht > 0) {
      final r = math.max(f.breite, f.hoehe) * k * 0.72;
      c.drawCircle(l.mitte, r, Paint()..shader = RadialGradient(colors: [Color.fromRGBO(255, 214, 130, 0.55 * glueht), const Color(0x00FFD682)]).createShader(Rect.fromCircle(center: l.mitte, radius: r)));
    }
    c
      ..save()
      ..translate(l.mitte.dx, l.mitte.dy)
      ..rotate(dreh)
      ..scale(k);
    bild(c, teile[t.nr], Rect.fromCenter(center: Offset.zero, width: f.breite + 4, height: f.hoehe + 4));
    c.restore();
  }

  void name(Canvas c, Radioteil t, double da) {
    if (da < 0.02) return;
    final z = p.zellen[t.nr];
    maleText(c, t.name, Offset(z.center.dx, z.bottom - 1.6), 1.6, const Color(0xFFF3E9D0).withValues(alpha: da), breite: z.width - 0.6, zeilen: 2, zeile: 1.05);
  }

  /// Der Platz auf dem Brett wird unter dem Teil wieder dunkel, damit man nur noch das Teil sieht.
  void belegt(Canvas c, Radioplatz x, double da) {
    if (da < 0.02) return;
    final k = s.brett.kasten[x]!, r = Rect.fromLTRB(k.left + 0.3, k.top + Radioplan.streifen, k.right - 0.3, k.bottom - 0.3);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)), Paint()..color = const Color(0xFF6B4526).withValues(alpha: da));
  }

  // ------------------------------------------------------------------- Drähte

  static Path _zug(List<Offset> w) {
    final q = Path()..moveTo(w.first.dx, w.first.dy);
    for (var i = 1; i < w.length; i += 2) {
      q.lineTo(w[i].dx, w[i].dy);
    }
    return q..lineTo(w.last.dx, w.last.dy);
  }

  void draht(Canvas c, List<Offset> w, {bool neu = false, bool warnt = false}) {
    if (w.length < 2) return;
    final s = Stift(c, 66), q = _zug(w), f = warnt ? const Color(0xFFFFB27A) : kupfer;
    c.drawPath(
      q.shift(const Offset(0.25, 0.4)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0x80000000),
    );
    s
      ..linie(q, ton(f, -0.45), 0.72)
      ..linie(q, neu ? ton(f, 0.2) : f, 0.5)
      ..linie(q.shift(const Offset(-0.06, -0.12)), ton(f, 0.6), 0.14);
  }

  /// Der Draht ist um die Schraube gewickelt, und die Schraube ist fest.
  void ende(Canvas c, Offset o, int nr) {
    final s = Stift(c, 67);
    s
      ..linie(kreisPfad(o, 1.02), ton(kupfer, -0.4), 0.62)
      ..linie(kreisPfad(o, 1.02), kupfer, 0.4)
      ..metall(kreisPfad(o, 0.72), const Color(0xFFF0D080), h: 0.2, kante: 0.08)
      ..strich(o + Offset.fromDirection(nr * 1.1 + 0.8, 0.5), o - Offset.fromDirection(nr * 1.1 + 0.8, 0.5), const Color(0xFF5A3C12), 0.18);
  }

  /// Kleine Lichter, die im Kreis herumlaufen: Hier fließt etwas.
  void strom(Canvas c, List<Offset> w, double t, double da, {required bool vorwaerts}) {
    final l = Radiobrett.laenge(w);
    if (l < 1) return;
    for (var i = 0; i < 3; i++) {
      final u = ((t * 9 / l + i / 3) % 1), z = (vorwaerts ? u : 1 - u) * l;
      var a = 0.0;
      for (var k = 1; k < w.length; k++) {
        final d = (w[k] - w[k - 1]).distance;
        if (a + d >= z) {
          final o = Offset.lerp(w[k - 1], w[k], d == 0 ? 0 : (z - a) / d)!;
          c
            ..drawCircle(
              o,
              1.5,
              Paint()
                ..blendMode = BlendMode.plus
                ..shader = RadialGradient(colors: [Color.fromRGBO(255, 214, 120, 0.6 * da), const Color(0x00FFD678)]).createShader(Rect.fromCircle(center: o, radius: 1.5)),
            )
            ..drawCircle(o, 0.24, Paint()..color = const Color(0xFFFFF6DA).withValues(alpha: da));
          break;
        }
        a += d;
      }
    }
  }

  void funke(Canvas c, Offset o, double seit) {
    if (seit > 0.5) return;
    final a = 1 - seit / 0.5, z = MaterialZufall(5 + (seit * 30).floor());
    c.drawCircle(
      o,
      6 * (0.6 + seit),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(colors: [Color.fromRGBO(190, 220, 255, 0.8 * a), const Color(0x00BEDCFF)]).createShader(Rect.fromCircle(center: o, radius: 6 * (0.6 + seit))),
    );
    for (var i = 0; i < 7; i++) {
      final w = i * 2 * math.pi / 7 + z.zwischen(-0.3, 0.3), l = z.zwischen(1.6, 4), m = o + Offset.fromDirection(w + z.zwischen(-0.4, 0.4), l * 0.5), e = o + Offset.fromDirection(w, l);
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..lineTo(m.dx, m.dy)
          ..lineTo(e.dx, e.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.28
          ..color = Color.fromRGBO(255, 248, 214, a),
      );
    }
  }

  /// Was aus dem Lautsprecher kommt: Bögen, und wenn es hält, Noten.
  void laut(Canvas c, double t, double stark, double noten) {
    final k = s.brett.kasten[Radioplatz.lautsprecher]!, o = p.auf[Radioplatz.lautsprecher]!, innen = o.dx > p.brett.center.dx ? math.pi : 0.0;
    if (stark > 0.04) {
      for (var i = 0; i < 3; i++) {
        final u = (t * 0.9 + i / 3) % 1, r = k.width * 0.4 + u * 7;
        c.drawArc(
          Rect.fromCircle(center: o, radius: r),
          innen - 0.55,
          1.1,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 0.45
            ..color = Color.fromRGBO(255, 224, 150, 0.75 * stark * math.sin(math.pi * u)),
        );
      }
    }
    if (noten <= 0) return;
    final hoch = math.min(17.0, o.dy - p.brett.top - 1.6);
    for (var i = 0; i < 6; i++) {
      final u = (t * 0.32 + i / 6) % 1, x = math.sin(t * 1.3 + i * 2.2) * 2.4 + (i - 2.5) * 2.3 + (innen > 0 ? -4 : 4), y = -3 - u * hoch, a = noten * math.sin(math.pi * u), q = o + Offset(x, y), f = Paint()..color = Color.fromRGBO(255, 226, 150, 0.95 * a);
      c
        ..save()
        ..translate(q.dx, q.dy)
        ..rotate(0.25 * math.sin(t * 2 + i));
      c
        ..drawOval(Rect.fromCenter(center: Offset.zero, width: 1.5, height: 1.1), f)
        ..drawRect(const Rect.fromLTWH(0.52, -3.4, 0.22, 3.4), f);
      if (i.isEven) {
        c.drawPath(
          Path()
            ..moveTo(0.6, -3.4)
            ..quadraticBezierTo(0.9, -2.5, 1.9, -2)
            ..quadraticBezierTo(1.1, -2.1, 0.7, -2.4)
            ..close(),
          f,
        );
      } else {
        c
          ..drawOval(Rect.fromCenter(center: const Offset(2.4, 0.2), width: 1.5, height: 1.1), f)
          ..drawRect(const Rect.fromLTWH(2.92, -3.2, 0.22, 3.4), f)
          ..drawRect(const Rect.fromLTWH(0.52, -3.5, 2.62, 0.5), f);
      }
      c.restore();
    }
  }
}
