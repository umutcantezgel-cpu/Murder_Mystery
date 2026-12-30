import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'maschinen.dart';
import 'stift.dart';

/// Ein Fußboden unter einer Decke aus fester Schokolade, von oben. Den Spachtel über der Laterne wärmen, an den Rändern
/// entlangfahren, die Tafeln abheben: Darunter liegen die Spuren, die sie zugedeckt hat.
class Schokoboden extends Maschinenbild {
  Schokoboden(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  /// Von der Schwelle ([u] null) bis zum Stuhl (62), und [v] quer dazu.
  Offset _p(double u, double v) => hoch ? Offset(25 + v * 1.25, 67 - u * 0.98) : Offset(9 + u * 1.02, 30 + v * 1.25);
  double get _gang => hoch ? -math.pi / 2 : 0;

  static const _u = [1.0, 21.0, 41.0, 61.0], _v = 14.0;
  Offset get _laterne => hoch ? const Offset(41, 77) : const Offset(94, 12);
  Offset get _stapel => hoch ? const Offset(15, 78.5) : const Offset(91, 43);

  Rect _tafel(int i) => Rect.fromPoints(_p(_u[i], -_v), _p(_u[i + 1], _v));

  /// Der Abdruck, der am besten zu lesen ist.
  Offset get _bester => _p(31, 5);

  @override
  late final teile = {
    'waerme': Maschinenteil(_laterne, griff: 8),
    'kante1': Maschinenteil(_p(1, -_v), weg: _p(61, -_v) - _p(1, -_v), griff: 7),
    'kante2': Maschinenteil(_p(1, _v), weg: _p(61, _v) - _p(1, _v), griff: 7),
    'quer1': Maschinenteil(_p(21, -_v), weg: _p(21, _v) - _p(21, -_v), griff: 7),
    'quer2': Maschinenteil(_p(41, -_v), weg: _p(41, _v) - _p(41, -_v), griff: 7),
    for (var i = 0; i < 3; i++) 'tafel${i + 1}': Maschinenteil(_tafel(i).center, weg: _stapel + Offset(i * 0.8 - 0.8, -i * 1.6) - _tafel(i).center, griff: 11, naehe: 15),
    'krumen': Maschinenteil(_bester, griff: 9, flecken: [
      for (var y = -5.0; y <= 5; y += 2.5)
        for (var x = -7.5; x <= 7.5; x += 2.5) _bester + (hoch ? Offset(y, x) : Offset(x, y)),
    ]),
    'faden': Maschinenteil(_bester, griff: 6),
  };

  @override
  double get lappen => 4.4;

  @override
  bool da(String teil, MaschinenSpiel s) {
    final i = s.schritte.indexWhere((x) => x.teile.contains(teil));
    if (i < 0) return false;
    return teil.startsWith('tafel') ? s.wert(teil) < 1 : i <= s.stand;
  }

  @override
  String klang(String teil) => teil.startsWith('tafel') ? 'riegel' : 'stiftfall';

  @override
  String antwort(String teil) => 'stiftfall';

  static const _schoko = Color(0xFF43241A), _fliese = Color(0xFFE6D9BD);

  /// Eine Stiefelsohle, die Spitze zeigt nach rechts. Genagelt, und quer darüber zweimal Bindfaden, mit einem Knoten.
  static void maleStiefelsohle(Stift s, {required bool links, double alpha = 1, bool faden = true}) {
    final k = links ? 1.0 : -1.0, f = Color.fromRGBO(38, 28, 24, 0.86 * alpha);
    s.c
      ..save()
      ..scale(1, k);
    final sohle = Path()
      ..moveTo(-1.2, -1.8)
      ..cubicTo(1, -2, 2.4, -2.9, 5, -2.6)
      ..cubicTo(7.8, -2.2, 8, 0.6, 6.4, 1.8)
      ..cubicTo(4.4, 3, 1.4, 1.9, -1.2, 1.7)
      ..close();
    final absatz = Path()
      ..moveTo(-2.2, -1.9)
      ..lineTo(-4.6, -2)
      ..cubicTo(-6.8, -1.8, -6.8, 1.8, -4.6, 1.9)
      ..lineTo(-2.2, 1.8)
      ..close();
    s.c
      ..drawPath(sohle, Paint()..color = f)
      ..drawPath(absatz, Paint()..color = f);
    final hell = _fliese.withValues(alpha: 0.85 * alpha);
    for (final p in [sohle, absatz]) {
      for (final q in p.computeMetrics()) {
        for (var d = 0.6; d < q.length; d += 1.25) {
          final o = q.getTangentForOffset(d)!.position, c = p.getBounds().center;
          s.kreis(Offset.lerp(o, c, 0.16)!, 0.2, hell);
        }
      }
    }
    if (faden) {
      for (final x in const [1.9, 3.1]) {
        s.linie(Path()..moveTo(x, -2.7)..quadraticBezierTo(x + 0.5, 0, x - 0.3, 2.5), hell, 0.42);
      }
      s
        ..kreis(const Offset(2.6, -0.3), 0.62, hell)
        ..linie(Path()..moveTo(2.6, -0.3)..quadraticBezierTo(4.2, -1, 4.6, 0.2)..moveTo(2.6, -0.3)..quadraticBezierTo(3.6, 1, 4.6, 1), hell, 0.3);
    }
    s.c.restore();
  }

  void _schritt(Stift s, Offset o, double w, {required bool links, double alpha = 1, double k = 0.72}) {
    s.c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    maleStiefelsohle(s, links: links, alpha: alpha);
    s.c.restore();
  }

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 731), z = s.z;
    c.drawRect(alles, Paint()..color = const Color(0xFF8D8069));
    const k = 8.6;
    for (var x = (alles.left / k).floor() * k; x < alles.right; x += k) {
      for (var y = (alles.top / k).floor() * k; y < alles.bottom; y += k) {
        final q = eckPfad(Offset(x + k / 2, y + k / 2), k - 0.35, k - 0.35, 0.25), blau = ((x + y) / k).round().isEven;
        s.koerper(q, Color.lerp(blau ? const Color(0xFFB9C4C2) : _fliese, const Color(0xFF9A8A6C), z.zwischen(0, 0.16))!, h: 0, glanz: 0.12, tief: 0.12, kante: 0.1);
        if (blau) s.linie(Path()..addOval(Rect.fromCircle(center: Offset(x + k / 2, y + k / 2), radius: 2)), const Color(0x445A7480), 0.3);
      }
    }
    // Hinein und wieder hinaus. Vor dem Stuhl stand jemand eine Weile.
    for (final (i, u) in const [6.0, 14.0, 20.5, 31.0, 41.0, 48.0].indexed) {
      if (u == 31) continue;
      _schritt(s, _p(u, i.isEven ? 8.6 : 5), _gang + z.zwischen(-0.06, 0.06), links: i.isEven, alpha: 0.9);
    }
    _schritt(s, _bester, _gang + 0.03, links: false, k: 1);
    _schritt(s, _p(55.5, 3.4), _gang - 0.05, links: false);
    _schritt(s, _p(55.5, -2.4), _gang + 0.08, links: true);
    for (final (i, u) in const [47.0, 37.0, 27.5, 17.5, 8.0].indexed) {
      _schritt(s, _p(u, i.isEven ? -5 : -8.8), _gang + math.pi + z.zwischen(-0.08, 0.08), links: i.isOdd, alpha: 0.62);
    }
    // Ein Film Schokolade blieb überall liegen.
    for (var i = 0; i < 90; i++) {
      final o = _p(z.zwischen(0, 62), z.zwischen(-_v, _v));
      s.hauch(o, z.zwischen(1.4, 4), Color.fromRGBO(84, 46, 28, z.zwischen(0.04, 0.16)));
    }
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 733), z = s.z;
    // Krümel auf dem besten Abdruck.
    final weg = spiel.sauber['krumen'] ?? const <int>{};
    if (spiel.wert('krumen') < 1) {
      for (final (i, o) in teile['krumen']!.flecken.indexed) {
        for (var n = 0; n < 4; n++) {
          final q = o + Offset(z.zwischen(-1.7, 1.7), z.zwischen(-1.7, 1.7)), r = z.zwischen(0.35, 1.15), p = s.klecks(q, r, r * 0.8, ecken: 6, unruhe: 0.3, eckig: true);
          if (!weg.contains(i)) s.koerper(p, ton(_schoko, z.zwischen(-0.05, 0.22)), h: 0.35, glanz: 0.35, kante: 0.08);
        }
      }
    }
    _decke(c, s, spiel);
    // Wo geschnitten ist.
    for (final n in const ['kante1', 'kante2', 'quer1', 'quer2']) {
      final w = spiel.wert(n), t = teile[n]!;
      if (w <= 0) continue;
      // Zwischen zwei offenen Feldern gibt es keine Kante mehr.
      if (n == 'quer1' && spiel.wert('tafel1') >= 1 && spiel.wert('tafel2') >= 1 || n == 'quer2' && spiel.wert('tafel2') >= 1 && spiel.wert('tafel3') >= 1) continue;
      final p = Path()..moveTo(t.ort.dx, t.ort.dy);
      for (var i = 1; i <= 14; i++) {
        final u = w * i / 14, q = t.ort + t.weg * u, d = Offset(-t.weg.dy, t.weg.dx) / t.weg.distance;
        final o = q + d * (0.18 * math.sin(i * 2.3));
        p.lineTo(o.dx, o.dy);
      }
      s
        ..linie(p.shift(const Offset(0.16, 0.22)), ton(_schoko, 0.4).withValues(alpha: 0.7), 0.6)
        ..linie(p, const Color(0xFF170A06), 0.62);
    }
    if (hoch) {
      c.drawRect(Rect.fromLTRB(alles.left, 69, alles.right, alles.bottom), Paint()..color = const Color(0xFF3A2A1E));
      s.koerper(Path()..addRect(Rect.fromLTRB(alles.left, 68.2, alles.right, 71)), const Color(0xFF6B4A30), h: 0.8);
    } else {
      s.koerper(Path()..addRect(Rect.fromLTRB(alles.left, alles.top, 7, alles.bottom)), const Color(0xFF6B4A30), h: 0.8, glanz: 0.1);
      s.koerper(Path()..addRect(Rect.fromLTRB(78, alles.top - 1, alles.right + 1, alles.bottom + 1)), const Color(0xFF4A3626), h: 1, glanz: 0.12);
      for (var i = 1; i < 8; i++) {
        s.strich(Offset(78 + i * 6.5, alles.top), Offset(78 + i * 6.5, alles.bottom), const Color(0x551A0E08), 0.3);
      }
    }
    _stuhl(s);
    // Der Stapel und was gerade getragen wird.
    for (var i = 0; i < 3; i++) {
      final n = 'tafel${i + 1}', o = wo(n, spiel, l), w = spiel.wert(n), hand = spiel.fasst == n && l.frei[n] != null;
      if (w <= 0 && !hand) continue;
      final r = _tafel(i), k = w >= 1 ? 0.62 : 1.0;
      c
        ..save()
        ..translate(o.dx + 0.5 * math.sin(l.t * 40) * (l.wackelt[n] ?? 0), o.dy)
        ..rotate(w >= 1 ? 0.05 - i * 0.09 : -0.03)
        ..scale(k);
      _platte(c, s, Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height), h: w >= 1 ? 1.2 : 3.2);
      c.restore();
    }
    _maleLaterne(c, s, l);
    _spachtel(c, spiel, l);
    if (spiel.jetzt?.teil == 'faden' || spiel.geschafft) {
      final a = l.ruhig ? 1.0 : 0.6 + 0.4 * math.sin(l.t * 3);
      s.hauch(_bester, 9, Color.fromRGBO(255, 214, 130, 0.16 * a));
    }
  }

  void _platte(Canvas c, Stift s, Rect r, {required double h}) {
    final p = Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.2), const Radius.circular(0.5)));
    s.schatten(p, h: h, staerke: 0.6);
    c.drawPath(p.shift(const Offset(0.5, 0.9)), Paint()..color = ton(_schoko, -0.35));
    s.koerper(p, _schoko, h: 0, glanz: 0.22, tief: 0.2, kante: 0.24);
    s.linie(Path()..moveTo(r.left + 2, r.top + r.height * 0.3)..quadraticBezierTo(r.center.dx, r.top + r.height * 0.1, r.right - 3, r.top + r.height * 0.24), const Color(0x33FFF0E0), 1.6);
  }

  /// Die Decke, mit Löchern, wo schon eine Tafel fehlt. Glatt wie ein See, und die Lampen stehen darin auf dem Kopf.
  void _decke(Canvas c, Stift s, MaschinenSpiel spiel) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(alles);
    final offen = <Rect>[];
    for (var i = 0; i < 3; i++) {
      final n = 'tafel${i + 1}';
      if (spiel.wert(n) >= 1 || (spiel.fasst == n && spiel.jetzt?.art == Bedienung.tragen)) {
        offen.add(_tafel(i));
        p.addRect(_tafel(i));
      }
    }
    // Der Schatten der Kante fällt auf den Boden.
    for (final r in offen) {
      c.save();
      c.clipRect(r);
      c.drawPath(p.shift(const Offset(0.9, 1.3)), Paint()..color = const Color(0x99140904)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
      c.restore();
    }
    c.save();
    c.clipPath(p);
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(alles.topLeft, alles.bottomRight, const [Color(0xFF5C3626), _schoko, Color(0xFF2C150E)], const [0, 0.45, 1]));
    for (final (u, v, r) in const [(12.0, -10.0, 9.0), (36.0, 3.0, 12.0), (56.0, 10.0, 8.0)]) {
      final o = _p(u, v);
      s
        ..hauch(o, r, const Color(0x3CFFE2B8))
        ..hauch(o, r * 0.3, const Color(0x55FFF4DC));
    }
    for (var i = 0; i < 7; i++) {
      final a = _p(-6, -13 + i * 4.4), b = _p(70, -15 + i * 5);
      s.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2 + 2, (a.dy + b.dy) / 2 - 2, b.dx, b.dy), const Color(0x12FFFFFF), 0.9);
    }
    c.restore();
    for (final r in offen) {
      s.linie(Path()..addRect(r), ton(_schoko, 0.22), 0.34);
    }
  }

  void _stuhl(Stift s) {
    // Vom Stuhl sieht man nur zwei Beine.
    for (final v in const [-6.5, 7.5]) {
      final o = _p(65, v);
      s
        ..metall(kreisPfad(o, 2), const Color(0xFFB08A4A), h: 1)
        ..koerper(kreisPfad(o, 1.3), const Color(0xFF6B4127), h: 0.4);
    }
  }

  void _maleLaterne(Canvas c, Stift s, Maschinenlage l) {
    final o = _laterne, f = l.ruhig ? 1.0 : 0.94 + 0.06 * math.sin(l.t * 9) * math.sin(l.t * 3.1);
    s
      ..hauch(o, 22, Color.fromRGBO(255, 196, 110, 0.2 * f))
      ..metall(kreisPfad(o, 6.6), const Color(0xFF6E6A62), h: 1.2)
      ..koerper(kreisPfad(o, 5.2), const Color(0xFF2A211A), h: 0)
      ..hauch(o, 5.4, Color.fromRGBO(255, 176, 74, 0.95 * f))
      ..hauch(o, 2.6 * f, const Color(0xFFFFF3CE));
    for (var i = 0; i < 4; i++) {
      final d = Offset.fromDirection(math.pi / 4 + i * math.pi / 2);
      s.strich(o + d * 2.8, o + d * 6, const Color(0xFF8A857A), 0.7);
    }
  }

  void _spachtel(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final j = spiel.jetzt;
    final teil = j == null ? null : (j.teile.contains(l.hand) ? l.hand! : j.teile.firstWhere((t) => !spiel.erledigt.contains(t), orElse: () => j.teil));
    var o = hoch ? const Offset(43, 64) : const Offset(90, 27), w = hoch ? -0.6 : 0.3, warm = spiel.getan(spiel.schritte.first.id) ? 1.0 : 0.0;
    if (j?.art == Bedienung.druecken) {
      o = _laterne + Offset(l.ruhig ? 0 : 0.7 * math.sin(l.t * 2.1), 1);
      w = hoch ? math.pi - 0.5 : 2.5;
      warm = (spiel.wartet / j!.sek).clamp(0.0, 1.0);
    } else if (j?.art == Bedienung.ziehen) {
      final t = teile[teil]!, d = t.weg / t.weg.distance;
      o = wo(teil!, spiel, l) + (l.ruhig || spiel.fasst == teil ? Offset.zero : d * (0.7 + 0.7 * math.sin(l.t * 3)));
      w = d.direction;
    } else if (j?.art == Bedienung.wischen || j?.art == Bedienung.klopfen) {
      // Zum Fegen reicht ein Pinsel.
      final q = j!.art == Bedienung.wischen && l.hand == teil ? (l.lampe - ecke) / m : _bester + (hoch ? const Offset(9, 8) : const Offset(9, -8));
      final s = Stift(c, 737);
      c
        ..save()
        ..translate(q.dx, q.dy)
        ..rotate(-0.7 + (l.ruhig ? 0 : 0.12 * math.sin(l.t * 5)));
      s
        ..koerper(vieleck(const [Offset(-2.4, 2.6), Offset(2.4, 2.6), Offset(1.7, -2.4), Offset(-1.7, -2.4)]), const Color(0xFFD8C49A), h: 0.8)
        ..metall(eckPfad(const Offset(0, -3.4), 3.6, 2.4, 0.3), const Color(0xFFB9BEC2), h: 0.8)
        ..koerper(eckPfad(const Offset(0, -10.4), 1.7, 12, 0.8), const Color(0xFF9A4B32), h: 0.9, glanz: 0.35);
      c.restore();
      return;
    }
    final s = Stift(c, 739);
    c
      ..save()
      ..translate(o.dx + 0.5 * math.sin(l.t * 40) * (l.wackelt[teil ?? ''] ?? 0), o.dy)
      ..rotate(w);
    s
      ..metall(vieleck(const [Offset(0.4, -2.4), Offset(0.4, 2.4), Offset(-6, 1.9), Offset(-8, 0.9), Offset(-8, -0.9), Offset(-6, -1.9)]), Color.lerp(const Color(0xFFB9C0C6), const Color(0xFFE8A878), warm * 0.6)!, h: 1.1)
      ..strich(const Offset(-0.2, -2.1), const Offset(-0.2, 2.1), Color.lerp(const Color(0xCCFFFFFF), const Color(0xFFFFB070), warm)!, 0.34)
      ..metall(eckPfad(const Offset(-8.8, 0), 1.8, 2.2, 0.4), const Color(0xFFA0793E), h: 1)
      ..koerper(eckPfad(const Offset(-15, 0), 11, 2.5, 1.2), const Color(0xFF7A4B2A), h: 1.2, glanz: 0.35);
    c.restore();
  }
}
