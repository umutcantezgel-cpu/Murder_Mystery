import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Ein Maltisch von oben: eine Praline, ein Pinsel und drei Töpfchen. Strich für Strich wird eine Rose daraus.
/// Die Pinselspitze ist immer da, wo es weitergeht.
class Zuckerrose extends Maschinenbild {
  Zuckerrose(Rect frei, Size g) : super(frei, g, const Size(50, 76), const Size(106, 56));

  Offset get _praline => hoch ? const Offset(25, 24) : const Offset(63, 28);
  double get _k => hoch ? 1.05 : 1.2;
  Offset get _rose => _praline + Offset(-1.4, -3.4) * _k;
  Offset get _rast => hoch ? const Offset(26, 47) : const Offset(35, 40);
  Offset _topf(int i) => hoch ? Offset(10.0 + 15 * i, 65) : Offset(i == 1 ? 13 : 17, 10.0 + 17 * i);

  /// Die Blütenblätter: von welchem Winkel zu welchem, wie weit außen, wie breit. Das dritte läuft andersherum.
  static const _blaetter = {
    'blatt1': (von: -2.7, bis: 0.1, r: 3.5, breit: 3.0),
    'blatt2': (von: 0.0, bis: 2.7, r: 3.9, breit: 3.2),
    'blatt3': (von: 4.5, bis: 1.9, r: 6.7, breit: 4.2),
    'blatt4': (von: -1.9, bis: 0.5, r: 7.0, breit: 4.3),
    'blatt5': (von: 0.1, bis: 2.5, r: 7.4, breit: 4.4),
  };

  Offset _bei(({double von, double bis, double r, double breit}) b, double t) => _rose + Offset.fromDirection(b.von + (b.bis - b.von) * t, b.r * _k);
  Offset get _stiel => _rose + const Offset(1.4, 10) * _k;

  @override
  late final teile = {
    'rosa': Maschinenteil(_rast, weg: _topf(0) - _rast, griff: 8, naehe: 9),
    'kern': Maschinenteil(_rose + const Offset(-1.6, 0.6) * _k, weg: const Offset(4.4, -2) * _k, griff: 6),
    for (final e in _blaetter.entries) e.key: Maschinenteil(_bei(e.value, 0), weg: _bei(e.value, 1) - _bei(e.value, 0), griff: 6.5),
    'gruen': Maschinenteil(_rast, weg: _topf(1) - _rast, griff: 8, naehe: 9),
    'stiel': Maschinenteil(_stiel, weg: const Offset(3, 6.4) * _k, griff: 6),
    'laub': Maschinenteil(_stiel + const Offset(1, 2.4) * _k, weg: const Offset(-7.4, 1) * _k, griff: 6),
    'dorn': Maschinenteil(_stiel + const Offset(2.4, 3.6) * _k, griff: 6),
    'tau': Maschinenteil(_rose + const Offset(5.4, -4.2) * _k, griff: 6),
    'wasser': Maschinenteil(_topf(2), griff: 7),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    // Zwei Dinge liegen am selben Platz: Der Pinsel holt erst Rosa, dann Grün.
    'gruen' => s.wert('rosa') >= 1 && s.jetzt?.teil != 'rosa',
    'rosa' => s.wert('rosa') < 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) {
    'rosa' || 'gruen' || 'tau' => 'tau',
    'dorn' => 'stift',
    _ => 'hand_pinsel',
  };

  @override
  String antwort(String teil) => 'stiftfall';

  static const _rosa = Color(0xFFE8789F), _gruen = Color(0xFF5E9A56), _schoko = Color(0xFF4A2616);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 881), z = s.z;
    maleHolz(s, Path()..addRect(alles), const Color(0xFF8A5F3C), h: 0);
    // Zwanzig Jahre Farbe: Kleckse, Ringe von Gläsern, ein abgestrichener Pinsel neben dem anderen.
    const bunt = [_rosa, Color(0xFFF3C9D6), _gruen, Color(0xFFF0C24E), Color(0xFF7D9BD1), Color(0xFFF4EDE2)];
    for (var i = 0; i < 90; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom)), r = z.zwischen(0.12, 0.7);
      if ((o - _praline).distance < 24) continue;
      s.koerper(ovalPfad(o, r * 2, r * z.zwischen(1.3, 2.2)), bunt[i % bunt.length].withValues(alpha: 0.85), h: 0, glanz: 0.2, tief: 0.1, kante: 0);
    }
    for (final (o, r) in [(_topf(2) + const Offset(9, 5), 5.0), (_praline + Offset(hoch ? -17 : 30, hoch ? 21 : 15), 4.4)]) {
      s.linie(kreisPfad(o, r), const Color(0x3AF6D9E4), 0.5);
    }
    // Das Kärtchen mit der Vorlage. Darauf ist schon eine Rose, aber nur mit Bleistift.
    final karte = hoch ? const Offset(41, 5) : const Offset(97, 12);
    c
      ..save()
      ..translate(karte.dx, karte.dy)
      ..rotate(0.12);
    s.papier(eckPfad(Offset.zero, 13, 15, 0.3), const Color(0xFFF2E9D6), h: 0.5, fasern: 40);
    for (final b in _blaetter.values) {
      s.linie(_bogen(b, 1, const Offset(-0.4, -2), 0.5), const Color(0x88605850), 0.22);
    }
    s
      ..linie(Path()..moveTo(0.2, 2.8)..quadraticBezierTo(0.8, 5, 1.8, 6.2), const Color(0x88605850), 0.24)
      ..kreis(const Offset(-0.4, -2), 0.5, const Color(0x88605850));
    c.restore();
    // Die drei Töpfchen.
    for (var i = 0; i < 3; i++) {
      final o = _topf(i), f = i == 0 ? _rosa : i == 1 ? _gruen : const Color(0xFFD5E6EA);
      s
        ..koerper(kreisPfad(o, 6.4), const Color(0xFFF3EFE7), h: 1.4, glanz: 0.3, tief: 0.24)
        ..koerper(kreisPfad(o, 5.2), ton(f, -0.18), h: 0, glanz: -0.1, tief: -0.12)
        ..koerper(ovalPfad(o + const Offset(0.3, 0.5), 9.4, 9), f, h: 0, glanz: 0.22, tief: 0.12, kante: 0)
        ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: 3.4), 2.6, 1.7), const Color(0x99FFFFFF), 0.5);
      if (i == 2) {
        for (var n = 0; n < 5; n++) {
          s.hauch(o + Offset(z.zwischen(-3, 3), z.zwischen(-3, 3)), z.zwischen(1.2, 2.4), _rosa.withValues(alpha: 0.35));
        }
      }
    }
    // Das Papier unter der Praline, dann sie selbst: dunkel, rund und blank.
    final p = _praline, r = 15.5 * _k, falten = Path();
    for (var i = 0; i <= 72; i++) {
      final o = p + Offset.fromDirection(i * math.pi / 36, r + (i.isEven ? 2.3 : 0.9));
      i == 0 ? falten.moveTo(o.dx, o.dy) : falten.lineTo(o.dx, o.dy);
    }
    s.koerper(falten..close(), const Color(0xFFD9B86A), h: 1.2, glanz: 0.35, tief: 0.3);
    for (var i = 0; i < 72; i++) {
      s.strich(p + Offset.fromDirection(i * math.pi / 36, r - 0.4), p + Offset.fromDirection(i * math.pi / 36, r + 1.5), i.isEven ? const Color(0x66FFF3CF) : const Color(0x66604716), 0.22);
    }
    c
      ..drawCircle(p, r, Paint()..shader = ui.Gradient.radial(p - Offset(r * 0.4, r * 0.5), r * 1.7, [ton(_schoko, 0.34), _schoko, ton(_schoko, -0.45)], const [0, 0.45, 1]))
      ..drawCircle(p, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = const Color(0x55140803))
      ..drawPath(Path()..addArc(Rect.fromCircle(center: p, radius: r * 0.86), -2.7, 1.1), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..strokeCap = StrokeCap.round..color = const Color(0x55FFE6D2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p, alles.longestSide * 0.7, const [Color(0x22FFDDA8), Color(0x18000000), Color(0xB0000000)], const [0, 0.45, 1]));
  }

  Path _bogen(({double von, double bis, double r, double breit}) b, double w, Offset m, double k) {
    final p = Path();
    for (var i = 0; i <= 14; i++) {
      final o = m + Offset.fromDirection(b.von + (b.bis - b.von) * w * i / 14, b.r * k);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p;
  }

  /// Ein Blütenblatt, zu [w] gemalt: außen hell, innen dunkel. Beim dritten ist es andersherum.
  void _blatt(Stift s, String name, double w) {
    if (w <= 0) return;
    final b = _blaetter[name]!, k = _k, innen = <Offset>[], aussen = <Offset>[], verkehrt = name == 'blatt3';
    const n = 26;
    for (var i = 0; i <= n; i++) {
      final t = w * i / n, d = Offset.fromDirection(b.von + (b.bis - b.von) * t), v = b.breit * k * math.pow(math.sin(math.pi * (0.04 + 0.92 * t)), 0.62);
      aussen.add(_rose + d * (b.r * k + v * 0.52 + (verkehrt ? 0.35 * k * math.sin(t * 19) : 0)));
      innen.add(_rose + d * (b.r * k - v * 0.5));
    }
    final form = vieleck([...aussen, ...innen.reversed]), hell = ton(_rosa, 0.42), dunkel = ton(_rosa, -0.3);
    s.schatten(form, h: 0.35, staerke: 0.4);
    final (i0, i1) = ((b.r - b.breit * 0.5) * k, (b.r + b.breit * 0.55) * k);
    s.c.drawPath(form, Paint()..shader = ui.Gradient.radial(_rose, i1, verkehrt ? [hell, hell, dunkel] : [dunkel, dunkel, hell], [0, i0 / i1, 1]));
    // Die Borsten haben Spuren gelassen.
    for (final (f, a) in const [(0.25, 0.22), (0.5, 0.3), (0.76, 0.24)]) {
      final p = Path();
      for (var i = 1; i < n; i++) {
        final o = Offset.lerp(innen[i], aussen[i], f)!;
        i == 1 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      s.linie(p, const Color(0xFFFFFFFF).withValues(alpha: a), 0.16 * k);
    }
    final rand = Path()..addPolygon(verkehrt ? innen : aussen, false);
    s.linie(rand, const Color(0xCCFFF1F5), 0.3 * k);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 882), k = _k;
    double w(String t) => spiel.wert(t);
    // Erst das Grün, denn die Blüte liegt darauf.
    final st = _stiel, ende = const Offset(3, 6.4) * k;
    if (w('stiel') > 0) {
      final u = w('stiel'), a = st - const Offset(0.6, 3) * k, b = st + ende * u;
      s.strang(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2 - 0.9 * k, (a.dy + b.dy) / 2 + 0.4, b.dx, b.dy), _gruen, 1.15 * k, h: 0.25);
    }
    for (var i = 0; i < 3; i++) {
      if (w('dorn') < (i + 1) / 3 - 0.01) continue;
      final o = Offset.lerp(st, st + ende, 0.16 + i * 0.3)!, d = i.isEven ? 1.0 : -1.0;
      s.koerper(vieleck([o + Offset(d * 0.3, -0.7) * k, o + Offset(d * 1.9, -1) * k, o + Offset(d * 0.3, 0.4) * k]), ton(_gruen, -0.12), h: 0.1);
    }
    if (w('laub') > 0) {
      final u = w('laub'), a = st + const Offset(1, 2.4) * k, b = a + const Offset(-7.4, 1) * k * u, h = 1.9 * k * math.sqrt(u);
      final p = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 - h * 1.5, b.dx, b.dy)
        ..quadraticBezierTo((a.dx + b.dx) / 2 + 0.6, (a.dy + b.dy) / 2 + h * 1.5, a.dx, a.dy);
      s
        ..koerper(p, ton(_gruen, 0.06), h: 0.25, glanz: 0.25)
        ..linie(Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy), const Color(0x99E4F2D8), 0.18 * k);
    }
    for (final n in const ['blatt5', 'blatt4', 'blatt3', 'blatt2', 'blatt1']) {
      _blatt(s, n, w(n));
    }
    if (w('kern') > 0) {
      final p = Path(), u = w('kern');
      for (var i = 0; i <= 40 * u; i++) {
        final o = _rose + Offset.fromDirection(-0.6 + i * 0.27, (0.3 + i * 0.052) * k);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      s
        ..linie(p, ton(_rosa, -0.42), 1.5 * k)
        ..linie(p.shift(Offset(-0.12 * k, -0.16 * k)), ton(_rosa, 0.12), 0.8 * k);
    }
    // Der Tautropfen wird größer, solange man wartet.
    if (w('tau') > 0) {
      final o = teile['tau']!.ort, r = 1.7 * k * math.sqrt(w('tau'));
      c
        ..drawCircle(o + Offset(r * 0.25, r * 0.4), r, Paint()..color = const Color(0x55401020)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3))
        ..drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o + Offset(r * 0.3, r * 0.4), r * 1.4, const [Color(0xCCFFFFFF), Color(0x55FFE3EC), Color(0x99B0506F)], const [0, 0.55, 1]))
        ..drawCircle(o - Offset(r * 0.35, r * 0.38), r * 0.24, Paint()..color = const Color(0xF2FFFFFF));
    }
    if (spiel.geschafft && !l.ruhig) {
      final a = (0.5 + 0.5 * math.sin(l.t * 2.4)) * math.min(1, spiel.vorbei);
      s.hauch(_rose, 15 * k, Color.fromRGBO(255, 226, 190, 0.16 * a));
    }
    _pinsel(c, spiel, l);
  }

  void _pinsel(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final j = spiel.jetzt, teil = j == null ? null : (j.teile.contains(l.hand) ? l.hand! : j.teile.firstWhere((t) => !spiel.erledigt.contains(t), orElse: () => j.teil));
    var o = teil == null ? _rast : wo(teil, spiel, l);
    if (teil != null && _blaetter[teil] != null) o = _bei(_blaetter[teil]!, spiel.wert(teil));
    if (teil == 'dorn') o = Offset.lerp(_stiel, _stiel + const Offset(3, 6.4) * _k, 0.16 + 0.3 * (spiel.wert('dorn') * 3).floor().clamp(0, 2))! + Offset(0, l.runde < 0.2 ? 0.8 : -0.8);
    o += Offset(0.5 * math.sin(l.t * 40) * (l.wackelt[teil] ?? 0), teil == null || l.ruhig || l.hand != null ? 0 : 0.35 * math.sin(l.t * 3));
    final s = Stift(c, 883), gruen = spiel.wert('gruen') >= 1, farbe = gruen && teil == 'tau' ? const Color(0xFFE8F2F4) : gruen ? _gruen : spiel.wert('rosa') >= 1 ? _rosa : const Color(0xFF8A6A4C);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(hoch ? 0.75 : 0.62);
    // Von der Spitze nach rechts: Borsten, Zwinge, Stiel.
    s
      ..koerper(Path()..moveTo(0, 0)..quadraticBezierTo(2.4, -1.5, 5, -1.1)..lineTo(5, 1.1)..quadraticBezierTo(2.4, 1.5, 0, 0)..close(), const Color(0xFF8A5E3A), h: 1.1)
      ..koerper(Path()..moveTo(0, 0)..quadraticBezierTo(1.6, -1.2, 3.1, -1)..quadraticBezierTo(2.6, 0, 3.1, 1)..quadraticBezierTo(1.6, 1.2, 0, 0)..close(), farbe, h: 0, glanz: 0.3)
      ..metall(eckPfad(const Offset(7.2, 0), 4.8, 2.4, 0.3), const Color(0xFFC9A24E), h: 1.1)
      ..koerper(Path()..moveTo(9.4, -1)..cubicTo(14, -1.8, 20, -1, 31, -0.4)..quadraticBezierTo(31.8, 0, 31, 0.4)..cubicTo(20, 1, 14, 1.8, 9.4, 1)..close(), const Color(0xFFB6476A), h: 1.3, glanz: 0.4)
      ..strich(const Offset(12, -0.7), const Offset(26, -0.3), const Color(0x88FFFFFF), 0.24);
    c.restore();
  }
}
