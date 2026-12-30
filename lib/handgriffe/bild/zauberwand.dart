import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../zauberwand_spiel.dart';
import 'bilderschrift.dart';
import 'geraet.dart';
import 'stift.dart';

/// Oben (quer links) die Wand mit ihren Reihen, unten (quer rechts) das Heft, in dem steht, was sie wirklich bedeuten.
class Zauberplan {
  Zauberplan(Rect frei, this.g, List<Zauberzeichen> zeichen) : hoch = g.height > g.width * 0.9 {
    var reihen = <List<int>>[];
    for (final (i, z) in zeichen.indexed) {
      while (reihen.length <= z.reihe) {
        reihen.add([]);
      }
      reihen[z.reihe].add(i);
    }
    reihen = [for (final r in reihen) if (r.isNotEmpty) r];
    if (hoch) {
      final oben = frei.top + 0.2, ende = g.height * 0.797, h = math.min((ende - oben) * 0.68, reihen.length * 15.5 + 2.4);
      wand = Rect.fromLTRB(1.2, oben, g.width - 1.2, oben + h);
      heft = Rect.fromLTRB(1.8, wand.bottom + 1.2, g.width - 1.8, math.min(ende - 0.4, wand.bottom + 38));
    } else {
      final rechts = g.width - (g.width > 118 ? 11 : 6), oben = math.max(11.2, frei.top - 4), wb = rechts * 0.63;
      wand = Rect.fromLTRB(2, oben, wb, g.height * 0.8);
      heft = Rect.fromLTRB(wb + 1.6, oben + 0.4, rechts - 0.6, g.height * 0.81);
      // Quer stehen sie dichter: zwei oder drei gleich lange Reihen.
      final alle = [for (final r in reihen) ...r], je = (alle.length / (alle.length > 10 ? 3 : 2)).ceil();
      reihen = [for (var i = 0; i < alle.length; i += je) alle.sublist(i, math.min(i + je, alle.length))];
    }
    final innen = wand.deflate(1.2), viele = reihen.fold(1, (a, r) => math.max(a, r.length)), h = innen.height / reihen.length;
    zelle = math.min(math.min(innen.width / viele, h - 0.8), 14.5);
    orte.addAll(List.filled(zeichen.length, Rect.zero));
    for (final (y, r) in reihen.indexed) {
      final weit = math.min(innen.width / r.length, zelle * 1.5);
      for (final (x, i) in r.indexed) {
        orte[i] = Rect.fromCenter(center: Offset(innen.center.dx + (x - (r.length - 1) / 2) * weit, innen.top + (y + 0.5) * h), width: zelle, height: zelle);
      }
      zeilen.add(Rect.fromLTRB(wand.left, innen.top + y * h, wand.right, innen.top + (y + 1) * h));
    }
  }

  static const teil = 0.62;

  final Size g;
  final bool hoch;
  late final Rect wand, heft;
  late final double zelle;

  /// Wo jedes Zeichen in die Wand gemeißelt ist, und die Reihen dazu.
  final orte = <Rect>[], zeilen = <Rect>[];
}

/// Zeichen, die lebendig werden können. Alles in einem Feld von minus fünf bis fünf wie bei [Bilderschrift].
abstract final class Zauberbild {
  static const _rot = Color(0xFFC25B38), _blau = Color(0xFF3F88A4), _gruen = Color(0xFF6C9B4C), _gelb = Color(0xFFDBA43C), _haut = Color(0xFFB9703E), _weiss = Color(0xFFF4EAD2), _dunkel = Color(0xFF3B220C), _teig = Color(0xFFEBCF9A), _lehm = Color(0xFFBE7F4E);

  static Path _p(void Function(Path p) f) {
    final p = Path();
    f(p);
    return p;
  }

  static final _hand = _p((p) => p
    ..moveTo(-4.9, 4.8)
    ..lineTo(-4.9, 0.8)
    ..cubicTo(-4.9, -0.6, -4.5, -1.8, -3.9, -2)
    ..cubicTo(-3.2, -2, -3.3, -0.9, -3.2, -0.2)
    ..cubicTo(-2.4, 1, -1.4, 1, -0.5, 1.3)
    ..cubicTo(-0.1, 1.8, -0.3, 2.4, -0.9, 2.5)
    ..cubicTo(-1.8, 2.8, -2.6, 2.7, -2.9, 3.2)
    ..lineTo(-2.9, 4.8)
    ..close());
  static final _handritzen = _p((p) => p
    ..moveTo(-4.9, 4)
    ..lineTo(-2.9, 4)
    ..moveTo(-2.4, 1.3)
    ..lineTo(-0.8, 1.9));
  static final _flamme = _p((p) => p
    ..moveTo(0, -1)
    ..cubicTo(0.3, 0.4, 1.7, 1.4, 1.5, 3)
    ..cubicTo(1.4, 4.2, 0.7, 4.6, 0, 4.6)
    ..cubicTo(-0.7, 4.6, -1.4, 4.2, -1.5, 3)
    ..cubicTo(-1.6, 1.9, -0.6, 1.5, 0, -1)
    ..close());
  static final _kuppel = _p((p) => p
    ..moveTo(-4.7, 4.8)
    ..lineTo(-4.7, 1)
    ..cubicTo(-4.7, -2, -3, -4, -1, -4.2)
    ..lineTo(-1, -5)
    ..lineTo(1, -5)
    ..lineTo(1, -4.2)
    ..cubicTo(3, -4, 4.7, -2, 4.7, 1)
    ..lineTo(4.7, 4.8)
    ..lineTo(2.4, 4.8)
    ..lineTo(2.4, 1.4)
    ..cubicTo(2.4, -2, -2.4, -2, -2.4, 1.4)
    ..lineTo(-2.4, 4.8)
    ..close());
  static final _oeffnung = _p((p) => p
    ..moveTo(-2.4, 4.8)
    ..lineTo(-2.4, 1.4)
    ..cubicTo(-2.4, -2, 2.4, -2, 2.4, 1.4)
    ..lineTo(2.4, 4.8)
    ..close());
  static final _ziegel = _p((p) => p
    ..moveTo(-4.5, 1.6)
    ..lineTo(-2.8, 1.6)
    ..moveTo(2.8, 1.6)
    ..lineTo(4.5, 1.6)
    ..moveTo(-3.4, -1.6)
    ..quadraticBezierTo(0, -3.4, 3.4, -1.6));
  static final _halbe = _p((p) => p
    ..moveTo(1.6, -4)
    ..cubicTo(0.6, -2.4, -3, -1.4, -3, 1.4)
    ..cubicTo(-3, 3.6, -0.6, 4.4, 1.6, 4.4)
    ..close());
  static final _ringe = _p((p) => p
    ..moveTo(1.5, -2)
    ..cubicTo(-0.4, -1.2, -1.8, -0.2, -1.8, 1.4)
    ..cubicTo(-1.8, 2.8, 0, 3.3, 1.5, 3.4)
    ..moveTo(1.5, -0.4)
    ..cubicTo(0.2, 0, -0.6, 0.6, -0.6, 1.5)
    ..cubicTo(-0.6, 2.2, 0.6, 2.4, 1.5, 2.5));
  static final _tropfen = _p((p) => p
    ..moveTo(0, -1.3)
    ..cubicTo(0.3, -0.5, 0.8, 0, 0.8, 0.6)
    ..cubicTo(0.8, 1.6, -0.8, 1.6, -0.8, 0.6)
    ..cubicTo(-0.8, 0, -0.3, -0.5, 0, -1.3)
    ..close());
  static final _blatt = _p((p) => p
    ..moveTo(0, 0)
    ..cubicTo(1.6, -1.6, 1.4, -4, 0, -5.4)
    ..cubicTo(-1.4, -4, -1.6, -1.6, 0, 0)
    ..close());

  static Path _punkte() {
    final p = Path();
    for (var z = 0; z < 4; z++) {
      for (var i = 0; i <= z; i++) {
        p.addOval(Rect.fromCircle(center: Offset((i - z / 2) * 2.3, -2.6 + z * 2.1), radius: 0.85));
      }
    }
    return p;
  }

  /// So stehen sie in der Wand, bevor jemand sie anfasst.
  static final glyphen = <String, Glyphe>{
    ...Bilderschrift.arten,
    'messer': Glyphe(
      _p((p) => p
        ..moveTo(-0.8, 4.9)
        ..lineTo(-0.9, 1.2)
        ..lineTo(-1.6, 1.2)
        ..lineTo(-1.6, 0.3)
        ..lineTo(-1, 0.3)
        ..cubicTo(-1.2, -2, -0.9, -4, 0.6, -5.2)
        ..cubicTo(2, -3.4, 2, -1.4, 1, 0.3)
        ..lineTo(1.6, 0.3)
        ..lineTo(1.6, 1.2)
        ..lineTo(0.9, 1.2)
        ..lineTo(0.8, 4.9)
        ..close()),
      _p((p) => p
        ..moveTo(0.5, -4)
        ..lineTo(0.2, 0.2)
        ..moveTo(-0.7, 2.4)
        ..lineTo(0.7, 2.4)
        ..moveTo(-0.7, 3.6)
        ..lineTo(0.7, 3.6)),
      _blau,
    ),
    'haende': Glyphe(_p((p) => p..addPath(_hand, Offset.zero)..addPath(_spiegel(_hand), Offset.zero)), _p((p) => p..addPath(_handritzen, Offset.zero)..addPath(_spiegel(_handritzen), Offset.zero)), _rot),
    'aehre': Glyphe(
      _p((p) {
        p.addPolygon(const [Offset(-0.35, 5), Offset(-0.35, -3), Offset(0.35, -3), Offset(0.35, 5)], true);
        p.addOval(Rect.fromCenter(center: const Offset(0, -4.2), width: 1.3, height: 2.4));
        for (var i = 0; i < 4; i++) {
          for (final s in const [-1.0, 1.0]) {
            p.addPath(gedreht(_p((q) => q.addOval(Rect.fromCenter(center: Offset.zero, width: 1.25, height: 2.6))), s * 0.6, Offset(s * 1.25, -2.6 + i * 1.7)), Offset.zero);
          }
        }
      }),
      Path(),
      _gelb,
    ),
    'ofen': Glyphe(_p((p) => p..addPath(_kuppel, Offset.zero)..addPath(_flamme, Offset.zero)), _ziegel, _rot),
    'strich': Glyphe(eckPfad(Offset.zero, 1.7, 8, 0.7), Path(), _gelb),
    'strich2': Glyphe(_p((p) => p..addPath(eckPfad(const Offset(-1.8, 0), 1.7, 8, 0.7), Offset.zero)..addPath(eckPfad(const Offset(1.8, 0), 1.7, 8, 0.7), Offset.zero)), Path(), _gelb),
    'sand': Glyphe(_punkte(), Path(), _gelb),
  };

  static Path _spiegel(Path p) => p.transform((Matrix4.identity()..scaleByDouble(-1, 1, 1, 1)).storage);

  static const _farben = <String, Color>{'zwiebel': Color(0xFFC98A3E), 'messer': _blau, 'auge': _weiss, 'aehre': _gelb, 'welle': _blau, 'haende': _haut, 'strich': _gelb, 'strich2': _gelb, 'sand': _gelb, 'tuer': Color(0xFF8C5A34), 'sonne': Color(0xFFE8A02E), 'knospe': Color(0xFFD98BA0), 'schilf': _gruen, 'feder': _gruen, 'bein': _haut, 'mund': _rot, 'arm': _haut, 'schlange': _gruen, 'korb': _gelb, 'brot': Color(0xFFD29A4E), 'topf': _lehm, 'kaefer': _blau, 'vogel': _gelb, 'eule': _rot, 'schleife': _gelb};

  /// Was man in der Hand hat, wenn man [bild] nimmt, und was so lange dort bleibt.
  static (String, String?) griff(String bild) => switch (bild) {
    'teig' => ('teigball', 'haende'),
    _ => (bild, null),
  };

  /// Alle Bilder, die es gibt, auch die lebendigen.
  static const lebendig = {'zwiebel_klein', 'auge_weint', 'haende_mehl', 'haende_wasser', 'haende_beides', 'teig', 'teigball', 'ofen_brot', 'ofen_aus', 'ofen_sand', 'bluete', 'bein_tritt', 'korb_voll', 'korb_tanzt', 'schilf_hoch', 'topf_voll', 'sonne_weg', 'brot_krume', 'mund_kaut', 'tuer_auf'};
  static bool kennt(String bild) => glyphen.containsKey(bild) || lebendig.contains(bild);

  static final _rand = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static void _teil(Canvas c, Path form, Color f, {Path? ritzen, double strich = 0.34}) {
    final b = form.getBounds();
    c
      ..drawPath(form, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, [ton(f, 0.26), f, ton(f, -0.2)], const [0, 0.5, 1]))
      ..drawPath(form, _rand..color = _dunkel..strokeWidth = strich);
    if (ritzen != null) c.drawPath(ritzen, _rand..color = _dunkel.withValues(alpha: 0.75)..strokeWidth = strich * 0.8);
  }

  static void _fest(Canvas c, String was) {
    final g = glyphen[was]!;
    _teil(c, g.form, _farben[was] ?? g.farbe, ritzen: g.ritzen);
  }

  static void _mit(Canvas c, Offset o, double w, double k, void Function() f) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    f();
    c.restore();
  }

  static double _auf(double seit, double lang) => Curves.easeOutCubic.transform((seit / lang).clamp(0.0, 1.0));

  static void _feuer(Canvas c, double t, double k) {
    if (k <= 0.02) return;
    c
      ..save()
      ..translate(0, 4.7)
      ..scale(k * (0.96 + 0.06 * math.sin(t * 9)), k * (1 + 0.1 * math.sin(t * 12.7)))
      ..translate(0, -4.7)
      ..drawPath(_flamme, Paint()..color = const Color(0xFFF08A2C))
      ..translate(0, 4.4)
      ..scale(0.55)
      ..translate(0, -4.6)
      ..drawPath(_flamme, Paint()..color = const Color(0xFFFFE08A))
      ..restore();
  }

  static void _tuerblatt(Canvas c, double auf) {
    // Zu: ein Brett vor der Öffnung. Offen: schmal zur Seite geklappt.
    final w = 1 - 0.8 * auf;
    c
      ..save()
      ..translate(-2.4, 0)
      ..scale(w, 1)
      ..translate(2.4, 0);
    _teil(c, _oeffnung, const Color(0xFF8C5A34), ritzen: _p((p) => p..moveTo(-0.8, -0.8)..lineTo(-0.8, 4.7)..moveTo(0.8, -0.8)..lineTo(0.8, 4.7)));
    c
      ..drawCircle(const Offset(1.7, 2.4), 0.45, Paint()..color = _gelb)
      ..restore();
  }

  static final _laib = _p((p) => p
    ..moveTo(-1.9, 4.5)
    ..cubicTo(-1.9, 2, 1.9, 2, 1.9, 4.5)
    ..close());

  /// Ein lebendiges Zeichen. [seit]: Sekunden, seit es so ist, [stufe]: wie oft daran schon etwas getan wurde.
  static void lebe(Canvas c, String was, double t, {double seit = 99, int stufe = 0}) {
    switch (was) {
      case 'zwiebel_klein':
        final a = _auf(seit, 0.45);
        for (final s in const [-1.0, 1.0]) {
          c
            ..save()
            ..translate(s * (1.5 + 0.8 * a), 0.3 * a)
            ..scale(s < 0 ? 0.95 : -0.95, 0.95)
            ..rotate(-0.16 * a);
          _teil(c, _halbe, const Color(0xFFF1E3C4), ritzen: _ringe);
          c
            ..drawPath(_halbe, _rand..color = const Color(0xFFC98A3E)..strokeWidth = 0.7)
            ..drawPath(_halbe, _rand..color = _dunkel..strokeWidth = 0.26)
            ..restore();
        }
      case 'auge':
        _fest(c, 'auge');
        _pupille(c, t % 4.6 < 0.14 ? 0 : 1);
      case 'auge_weint':
        _fest(c, 'auge');
        _pupille(c, 0.55 + 0.1 * math.sin(t * 7));
        for (var i = 0; i < 3; i++) {
          final u = (t * 0.62 + i / 3) % 1;
          if (seit < i * 0.35) continue;
          c
            ..save()
            ..translate(const [-2.2, 0.1, 2.2][i], 1.4 + u * 4.6)
            ..scale(0.6 + 0.4 * u)
            ..drawPath(_tropfen, Paint()..color = const Color(0xFF58B4DA).withValues(alpha: (1.15 - u).clamp(0.0, 1.0)))
            ..restore();
        }
      case 'haende_mehl':
        _haufen(c, 1);
        _rieselt(c, t, seit, const Color(0xFFFFF6DE));
        _fest(c, 'haende');
      case 'haende_wasser':
        _pfuetze(c, t);
        _fest(c, 'haende');
      case 'haende_beides' || 'teig':
        final kneten = was == 'haende_beides', u = kneten ? (seit / 0.4).clamp(0.0, 1.0) : 1.0, druck = math.sin(u * math.pi), glatt = kneten ? (stufe / 4).clamp(0.0, 1.0) : 1.0;
        c
          ..save()
          ..translate(0, -0.6 + 1.5 * druck)
          ..scale(1 + 0.25 * druck - 0.1 * glatt, 1 - 0.3 * druck);
        _klumpen(c, glatt);
        c.restore();
        for (final s in const [1.0, -1.0]) {
          c
            ..save()
            ..scale(s, 1)
            ..translate(1.1 * druck, -1.6 * druck);
          _teil(c, _hand, _haut, ritzen: _handritzen);
          c.restore();
        }
      case 'teigball':
        _klumpen(c, 1);
      case 'ofen' || 'ofen_brot' || 'ofen_aus' || 'ofen_sand':
        final offen = switch (was) {
          'ofen_brot' => 1 - _auf(seit, 0.35),
          'ofen_aus' => _auf(seit, 0.3),
          // Beim zweiten Mal geht sie noch einmal zu und wieder auf.
          'ofen_sand' => seit < 0.5 ? (1 - 2 * (seit / 0.5 - 0.5).abs() < 0.5 ? 1.0 : 0.3) : 1.0,
          _ => 1.0,
        };
        final glut = switch (was) { 'ofen_aus' => 1 - _auf(seit - 0.3, 0.8), 'ofen_sand' => 0.0, _ => 1.0 };
        c.drawPath(_oeffnung, Paint()..color = misch(const Color(0xFF1B0F08), const Color(0xFF7A2E10), glut * 0.7));
        _feuer(c, t, glut * (was == 'ofen_brot' ? 0.5 : 0.95));
        if (was == 'ofen_brot' || was == 'ofen_aus' || (was == 'ofen_sand' && seit < 0.5)) {
          _teil(c, _laib, was == 'ofen_aus' ? _teig : const Color(0xFFD29A4E));
        }
        _teil(c, _kuppel, _lehm, ritzen: _ziegel);
        if (was != 'ofen') {
          // Ab und zu ruckelt sie, als wollte sie, dass jemand nachsieht.
          final ruck = was == 'ofen_brot' && t % 2.6 < 0.3 ? 0.08 * math.sin(t * 60).abs() : 0.0;
          _tuerblatt(c, (offen + ruck).clamp(0.0, 1.0));
        }
        if (was == 'ofen_sand') {
          final a = _auf(seit - 0.5, 1.6);
          c.drawPath(_p((p) => p..moveTo(-3 * a, 5)..quadraticBezierTo(0, 5 - 5.4 * a, 4.4 * a, 5)..close()), Paint()..color = const Color(0xFFE2BC6A));
          for (var i = 0; i < 12; i++) {
            final u = (t * 0.9 + i / 12) % 1;
            c.drawCircle(Offset(-1 + 2.6 * math.sin(i * 2.1) * u + 0.8, 1.6 + 3.4 * u * u), 0.22, Paint()..color = const Color(0xFFF1D48C).withValues(alpha: a));
          }
        }
      case 'bluete':
        final a = _auf(seit, 0.9);
        c.drawRect(const Rect.fromLTRB(-0.5, 0.6, 0.5, 4.9), Paint()..color = _gruen);
        for (final i in const [-3, 3, -2, 2, -1, 1, 0]) {
          _mit(c, const Offset(0, 1.6), i * 0.42 * a, 1 - i.abs() * 0.06, () => _teil(c, _blatt, i.isEven ? const Color(0xFFE9A3B6) : const Color(0xFFD98BA0)));
        }
        c.drawCircle(const Offset(0, 0.6), 0.9 * a, Paint()..color = _gelb);
      case 'bein_tritt':
        final w = -0.75 * math.sin(math.min(seit, 1.2) * 16).abs() * (1 - math.min(seit, 1.2) / 1.2) - 0.05 * math.sin(t * 2);
        c
          ..save()
          ..translate(0, -4.8)
          ..rotate(w)
          ..translate(0, 4.8);
        _fest(c, 'bein');
        c.restore();
      case 'korb_voll':
        final lugt = t % 3.4 < 1.4 ? 1.0 : 0.0;
        for (final s in const [-1.0, 1.0]) {
          c
            ..drawCircle(Offset(s * 0.9, -2.4 + (1 - lugt)), 0.75, Paint()..color = _gruen)
            ..drawCircle(Offset(s * 0.9, -2.5 + (1 - lugt)), 0.42, Paint()..color = _weiss)
            ..drawCircle(Offset(s * 0.9, -2.5 + (1 - lugt)), 0.2, Paint()..color = _dunkel);
        }
        _fest(c, 'korb');
      case 'korb_tanzt':
        final a = _auf(seit, 0.8), p = Path()..moveTo(0, -1);
        for (var i = 1; i <= 16; i++) {
          final u = i / 16;
          p.lineTo(math.sin(u * 7 + t * 4) * 1.5 * u, -1 - 4.6 * u * a);
        }
        final kopf = Offset(math.sin(7 + t * 4) * 1.5, -1 - 4.6 * a);
        c
          ..drawPath(p, _rand..color = _dunkel..strokeWidth = 1.7)
          ..drawPath(p, _rand..color = _gruen..strokeWidth = 1.15)
          ..drawOval(Rect.fromCenter(center: kopf, width: 2.2, height: 1.6), Paint()..color = _gruen)
          ..drawCircle(kopf + const Offset(0.4, -0.2), 0.24, Paint()..color = _dunkel);
        _fest(c, 'korb');
      case 'schilf_hoch':
        final a = _auf(seit, 0.9);
        for (final (x, w, k) in const [(-1.6, -0.3, 0.62), (1.7, 0.28, 0.7)]) {
          _mit(c, Offset(x * a, 4.9 - 4.9 * k * a), w * a, k * a, () => _fest(c, 'schilf'));
        }
        c
          ..save()
          ..translate(0, 4.9)
          ..scale(1, 1 + 0.18 * a)
          ..translate(0, -4.9);
        _fest(c, 'schilf');
        c.restore();
      case 'topf_voll':
        _fest(c, 'topf');
        final y = -4.6 + 0.12 * math.sin(t * 3);
        c.drawOval(Rect.fromCenter(center: Offset(0, y), width: 4.8, height: 1.3), Paint()..color = const Color(0xFF58B4DA));
        for (final (i, x) in const [-2.6, 2.7].indexed) {
          final u = (t * 0.5 + i * 0.5) % 1;
          c
            ..save()
            ..translate(x * (1 + 0.3 * u), -4 + 7 * u * u)
            ..scale(0.6)
            ..drawPath(_tropfen, Paint()..color = const Color(0xFF58B4DA).withValues(alpha: 1 - u))
            ..restore();
        }
      case 'sonne_weg':
        final a = _auf(seit, 1.4);
        c
          ..save()
          ..clipRect(const Rect.fromLTRB(-6, -6, 6, 2.2));
        _mit(c, Offset(0, 3.8 * a), a * 2, 0.95, () => _teil(c, glyphen['sonne']!.form, Color.lerp(const Color(0xFFE8A02E), const Color(0xFFC25B38), a)!, ritzen: glyphen['sonne']!.ritzen));
        c.restore();
        c.drawLine(const Offset(-5, 2.3), const Offset(5, 2.3), _rand..color = _dunkel..strokeWidth = 0.4);
        _mit(c, Offset(-4 + 4 * a, 1.2 - 2.2 * a), 0.25 * math.sin(t * 6), 0.42, () => _fest(c, 'kaefer'));
      case 'brot_krume':
        for (final (x, y, r) in const [(-0.4, 2.2, 1.0), (1.8, 2.7, 0.5), (-2.2, 2.8, 0.45), (0.6, 0.9, 0.4)]) {
          _teil(c, _p((p) => p.addOval(Rect.fromCircle(center: Offset(x, y), radius: r))), const Color(0xFFD29A4E));
        }
      case 'mund_kaut':
        final k = 0.7 + 0.45 * math.sin(t * 9).abs();
        c
          ..save()
          ..scale(1, k);
        _fest(c, 'mund');
        c.restore();
        for (var i = 0; i < 5; i++) {
          final u = (t * 0.9 + i / 5) % 1;
          c.drawCircle(Offset(-2.4 + 1.2 * i + math.sin(i * 3) * u, 1 + 3.6 * u * u), 0.28, Paint()..color = const Color(0xFFD29A4E).withValues(alpha: 1 - u));
        }
      case 'tuer_auf':
        final a = _auf(seit, 0.7);
        c.drawRect(const Rect.fromLTRB(-3.2, -2.6, 3.2, 3.9), Paint()..shader = ui.Gradient.linear(const Offset(0, -2.6), const Offset(0, 3.9), [misch(const Color(0xFF2A1608), const Color(0xFFFFD27A), a), misch(const Color(0xFF2A1608), const Color(0xFFD98A35), a)]));
        // Jemand schaut heraus. Müde.
        final zu = t % 3.6 < 0.16 ? 0.1 : 0.62;
        for (final x in const [-1.0, 1.0]) {
          c
            ..drawOval(Rect.fromCenter(center: Offset(x, 0.2), width: 1.5, height: 1.5 * zu * a), Paint()..color = _weiss)
            ..drawCircle(Offset(x + 0.25 * math.sin(t * 0.9), 0.2), 0.36 * zu * a, Paint()..color = _dunkel);
        }
        _fest(c, 'tuer');
      case 'sonne':
        for (var i = 0; i < 12; i++) {
          final w = i * math.pi / 6 + t * 0.12, a = Offset(math.cos(w), math.sin(w)), lang = 5.5 + 0.35 * math.sin(t * 3 + i * 2.1);
          c.drawLine(a * 4.75, a * lang, _rand..color = const Color(0xFFE8A02E)..strokeWidth = 0.55);
        }
        _mit(c, Offset.zero, 0, 0.92 + 0.02 * math.sin(t * 2), () => _fest(c, 'sonne'));
      case 'welle':
        _mit(c, Offset(0.3 * math.sin(t * 2.4), 0), 0, 1, () => _fest(c, 'welle'));
      default:
        _fest(c, glyphen.containsKey(was) ? was : 'korb');
    }
  }

  static void _pupille(Canvas c, double auf) {
    if (auf < 0.05) {
      c.drawPath(_p((p) => p..moveTo(-4.4, -0.4)..quadraticBezierTo(0, 1.4, 4.4, -0.6)), _rand..color = _dunkel..strokeWidth = 0.5);
      return;
    }
    c
      ..drawOval(Rect.fromCenter(center: const Offset(0, -0.6), width: 2.8, height: 2.8 * auf), Paint()..color = _blau)
      ..drawOval(Rect.fromCenter(center: const Offset(0, -0.6), width: 1.3, height: 1.4 * auf), Paint()..color = _dunkel)
      ..drawCircle(const Offset(-0.5, -1.1), 0.32, Paint()..color = _weiss);
  }

  static void _haufen(Canvas c, double a) => _teil(c, _p((p) => p..moveTo(-2.7, 1.6)..quadraticBezierTo(0, 1.6 - 5 * a, 2.7, 1.6)..close()), const Color(0xFFFFF6DE), strich: 0.24);

  static void _pfuetze(Canvas c, double t) {
    final p = Path()..moveTo(-2.9, 1.9);
    for (var i = 0; i <= 10; i++) {
      p.lineTo(-2.9 + 0.58 * i, -0.2 + 0.35 * math.sin(i * 1.3 + t * 4));
    }
    _teil(c, p..lineTo(2.9, 1.9)..close(), const Color(0xFF58B4DA), strich: 0.24);
  }

  static void _rieselt(Canvas c, double t, double seit, Color f) {
    if (seit > 1.1) return;
    for (var i = 0; i < 14; i++) {
      final u = (seit * 1.6 + i / 14) % 1;
      c.drawCircle(Offset(1.3 * math.sin(i * 2.3), -5 + 5.4 * u), 0.24, Paint()..color = f.withValues(alpha: (1.2 - seit).clamp(0.0, 1.0)));
    }
  }

  /// Teig: erst voller Beulen, mit jedem Kneten runder.
  static void _klumpen(Canvas c, double glatt) {
    final p = Path();
    for (var i = 0; i <= 40; i++) {
      final w = i / 40 * math.pi * 2, r = 2.5 + (1 - glatt) * 0.55 * math.sin(w * 5 + 1) + (1 - glatt) * 0.3 * math.sin(w * 3);
      final o = Offset(math.cos(w) * r * 1.12, -0.4 + math.sin(w) * r * 0.86);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    _teil(c, p..close(), _teig);
    if (glatt < 1) {
      for (var i = 0; i < 6; i++) {
        c.drawCircle(Offset(1.6 * math.cos(i * 2.2), -0.4 + 1.2 * math.sin(i * 1.7)), 0.35, Paint()..color = (i.isEven ? const Color(0xFFFFF6DE) : const Color(0xFF9CC7D6)).withValues(alpha: 1 - glatt));
      }
    }
  }
}

class Zaubermaler {
  Zaubermaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _grund(c);
    });
  }

  final Zauberplan p;
  final ZauberSpiel s;
  final double dichte;
  late final ui.Image grund;

  void dispose() => grund.dispose();

  static const _papier = Color(0xFFF6EBD3), _tinte = Color(0xFF2E4A78), _gold = Color(0xFFFFC96B);
  static const _zur = Offset(-0.16, -0.2);

  void _grund(Canvas c) {
    final w = p.wand, h = p.heft;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(w, const Radius.circular(1)))
      ..translate(w.left, w.top);
    Bilderschrift.wand(c, w.size, [for (final r in p.zeilen) r.shift(-w.topLeft)], p.zelle);
    final o = Offset(w.width * 0.3, w.height * 0.1);
    c
      ..drawRect(Offset.zero & w.size, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, w.longestSide * 0.8, const [Color(0x40FFC070), Color(0x00FFB658)]))
      ..drawRect(Offset.zero & w.size, Paint()..shader = ui.Gradient.radial(o, w.longestSide, const [Color(0x00100804), Color(0x26100804), Color(0xAA100804)], const [0, 0.6, 1]))
      ..restore();
    // Das Heft: ein aufgeschlagenes Blatt mit Linien und einem Faden in der Mitte.
    final st = Stift(c, 6500);
    st
      ..papier(Path()..addRect(h.shift(const Offset(0.5, 0.5))), ton(_papier, -0.14), h: 0.4, fasern: 0)
      ..papier(Path()..addRect(h), _papier, h: 0.2, fasern: 50);
    final n = s.zeilen.length;
    for (var i = 1; i <= n; i++) {
      final y = _zeile(i - 1).bottom;
      c.drawLine(Offset(h.left + 1, y), Offset(h.right - 1, y), Paint()..color = const Color(0x445A86A8)..strokeWidth = 0.14);
    }
    c.drawLine(Offset(_zeile(0).left + _bilderbreite, h.top + 0.6), Offset(_zeile(0).left + _bilderbreite, h.bottom - 0.6), Paint()..color = const Color(0x55A4583A)..strokeWidth = 0.16);
  }

  Rect _zeile(int i) {
    final h = p.heft, n = s.zeilen.length, hoch = math.min((h.height - 1.6) / n, 8.4);
    return Rect.fromLTWH(h.left + 1, h.top + 0.8 + i * hoch, h.width - 2, hoch);
  }

  double get _bilderbreite => math.min(p.heft.width * 0.27, 13);

  final _groessen = <int, double>{};

  void heft(Canvas c, double t) {
    for (final (i, z) in s.zeilen.indexed) {
      final r = _zeile(i), n = z.da ? z.bilder.length : math.min(z.zeigt, z.bilder.length), k = math.min(math.min((_bilderbreite - 0.8) / math.max(1, n), r.height - 0.8), 5.0);
      for (final (j, b) in z.bilder.take(n).indexed) {
        final m = Offset(r.left + _bilderbreite / 2 + (j - (n - 1) / 2) * k, r.center.dy), g = Zauberbild.glyphen[b];
        if (g == null) continue;
        c
          ..save()
          ..translate(m.dx, m.dy)
          ..scale(k / 12.4)
          ..drawPath(g.form, Paint()..color = (z.da ? g.farbe : const Color(0xFF332C3E)).withValues(alpha: z.da ? 0.85 : 0.26))
          ..drawPath(g.form, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = Color.fromRGBO(51, 44, 62, z.da ? 0.9 : 0.4))
          ..drawPath(g.ritzen, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = Color.fromRGBO(51, 44, 62, z.da ? 0.8 : 0.32))
          ..restore();
      }
      final platz = Rect.fromLTRB(r.left + _bilderbreite + 0.9, r.top + 0.2, r.right, r.bottom - 0.1);
      if (!z.da) {
        maleText(c, '?', platz.centerLeft + const Offset(1.4, 0), math.min(3, r.height * 0.7), const Color(0x55332C3E), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
        continue;
      }
      final g = _groessen[i] ??= _passend(z.text, platz), u = ((z.seit - 0.25) / 0.9).clamp(0.0, 1.0);
      c
        ..save()
        ..clipRect(Rect.fromLTRB(platz.left - 0.4, platz.top - 0.6, platz.left + platz.width * u + 0.4, platz.bottom + 0.6));
      final b = TextPainter(text: TextSpan(text: z.text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, height: 0.98, fontWeight: FontWeight.w700, color: _tinte)), textDirection: TextDirection.ltr)..layout(maxWidth: platz.width * 30 / g);
      c
        ..translate(platz.left, platz.center.dy - b.height * g / 60)
        ..scale(g / 30);
      b
        ..paint(c, Offset.zero)
        ..dispose();
      c.restore();
    }
  }

  double _passend(String t, Rect r) {
    for (var h = 3.0; h > 1.4; h -= 0.1) {
      final b = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, height: 0.98, fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout(maxWidth: r.width * 30 / h);
      final gut = b.height * h / 30 <= r.height;
      b.dispose();
      if (gut) return h;
    }
    return 1.4;
  }

  void _zeichne(Canvas c, String bild, Rect r, double t, {required bool bunt, double seit = 99, int stufe = 0, double alpha = 1}) {
    if (!bunt && Zauberbild.glyphen[bild] != null) return Bilderschrift.zeichen(c, Zauberbild.glyphen[bild]!, r, _zur);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..scale(r.width / 13);
    if (alpha < 1) c.saveLayer(const Rect.fromLTWH(-8, -8, 16, 16), Paint()..color = Color.fromRGBO(255, 255, 255, alpha));
    Zauberbild.lebe(c, bild, t, seit: seit, stufe: stufe);
    if (alpha < 1) c.restore();
    c.restore();
  }

  /// [zieht]: Wo das Zeichen aus der Hand gerade schwebt.
  void wand(Canvas c, double t, {Offset? zieht, int? ueber}) {
    final n = s.glimmt ? s.naechstes : null;
    for (final (i, z) in s.zeichen.indexed) {
      final r = p.orte[i], inHand = s.hand == i && zieht != null;
      if (z.weg) {
        // Nur noch eine leere Mulde.
        if (Zauberbild.glyphen[z.bild] case final g?) _mulde(c, g, r);
        continue;
      }
      if (n != null && (n.$2 == i || n.$3 == i)) {
        c.drawCircle(r.center, r.width * 0.58, Paint()..color = _gold.withValues(alpha: 0.4 + 0.25 * math.sin(t * 5)));
      }
      if (ueber == i) c.drawCircle(r.center, r.width * 0.56, Paint()..color = const Color(0x55FFE9B8));
      if (inHand) {
        final (_, rest) = Zauberbild.griff(z.bild);
        if (rest != null) {
          _zeichne(c, rest, r, t, bunt: true);
        } else if (Zauberbild.glyphen[z.bild] case final g?) {
          _mulde(c, g, r);
        }
        continue;
      }
      final an = s.hand == i, ruck = z.seit < 0.3 ? 1 + 0.16 * math.sin(z.seit / 0.3 * math.pi) : 1.0;
      if (an) c.drawCircle(r.center, r.width * 0.56, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.35..color = _gold);
      // Am Ende wacht die ganze Wand auf und hüpft der Reihe nach.
      final fest = s.seitEnde - 0.5 - i * 0.07, hopp = fest > 0 ? 1.4 * math.max(0.0, math.sin(fest * 7)) * math.exp(-fest * 0.9) : 0.0;
      _zeichne(c, z.bild, Rect.fromCenter(center: r.center + Offset(0, (an ? 0.4 * math.sin(t * 3) : 0) - hopp), width: r.width * ruck, height: r.height * ruck), t, bunt: z.bunt || an || fest > 0, seit: z.seit, stufe: z.stufe);
      // Steinstaub, wenn etwas aufwacht.
      if (z.seit < 0.8) {
        for (var k = 0; k < 9; k++) {
          final a = k * 0.698 + i, weit = r.width * (0.3 + 0.35 * (1 - math.exp(-5 * z.seit)));
          c.drawCircle(r.center + Offset(math.cos(a) * weit, math.sin(a) * weit + 5 * z.seit * z.seit), 0.35, Paint()..color = const Color(0xFFE8CC96).withValues(alpha: 0.9 * (1 - z.seit / 0.8)));
        }
      }
    }
  }

  void _mulde(Canvas c, Glyphe g, Rect r) => c
    ..save()
    ..translate(r.center.dx, r.center.dy)
    ..scale(r.width / 13)
    ..drawPath(g.form, Paint()..color = const Color(0x66301A08))
    ..drawPath(g.form, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.35..color = const Color(0x55FFE3AE))
    ..restore();

  void inDerHand(Canvas c, double t, Offset o) {
    final z = s.zeichen[s.hand!], g = p.zelle * 1.14;
    c.drawOval(Rect.fromCenter(center: o + Offset(0.8, g * 0.42), width: g * 0.6, height: g * 0.16), Paint()..color = const Color(0x55100804)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.06 * math.sin(t * 4));
    _zeichne(c, Zauberbild.griff(z.bild).$1, Rect.fromCenter(center: Offset.zero, width: g, height: g), t, bunt: true);
    c.restore();
  }
}
