import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz, maleSchraube;
import 'maschinen.dart';
import 'stift.dart';

/// Der Gepäckwagen, während der Zug fährt: sechs verkeilte Kisten, dahinter ein Koffer, groß wie ein Schrank.
class Kistenstapel extends Maschinenbild {
  Kistenstapel(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(106, 54));

  /// In dieser Reihe stehen sie später hinten im Wagen.
  static const _namen = ['glocken', 'porzellan', 'kaese', 'buecher', 'naehmaschine', 'amboss'];
  static const _masse = {'glocken': Size(13, 9.4), 'porzellan': Size(16, 10), 'kaese': Size(15, 8.6), 'buecher': Size(17.4, 10), 'naehmaschine': Size(15.6, 12.4), 'amboss': Size(20.4, 14)};
  static const _holz = {'glocken': Color(0xFFB98A54), 'porzellan': Color(0xFFA9794A), 'kaese': Color(0xFFC79C62), 'buecher': Color(0xFF8E6440), 'naehmaschine': Color(0xFF9C7048), 'amboss': Color(0xFF74503A)};

  double get _grund => hoch ? 72 : 43;
  double get _hinten => hoch ? 24 : 27;
  double get _klein => hoch ? 0.5 : 0.52;
  Rect get _koffer => hoch ? const Rect.fromLTRB(7, 27, 43, 67) : const Rect.fromLTRB(58, 2.6, 98, 39.6);

  /// Mitte jeder Kiste im Stapel.
  late final Map<String, Offset> _steht = () {
    final x1 = hoch ? 36.0 : 88.4, x2 = hoch ? 14.4 : 66.8;
    final r = <String, Offset>{};
    var y = _grund;
    for (final (k, dx) in const [('buecher', 0.0), ('kaese', -0.8), ('porzellan', 0.6), ('glocken', -0.6)]) {
      r[k] = Offset(x1 + dx, y - _masse[k]!.height / 2);
      y -= _masse[k]!.height;
    }
    y = _grund;
    for (final (k, dx) in const [('amboss', 0.0), ('naehmaschine', 1.0)]) {
      r[k] = Offset(x2 + dx, y - _masse[k]!.height / 2);
      y -= _masse[k]!.height;
    }
    return r;
  }();

  late final Map<String, Offset> _ziel = () {
    final r = <String, Offset>{};
    var x = hoch ? 1.2 : 2.0;
    for (final k in _namen) {
      final g = _masse[k]! * _klein;
      r[k] = Offset(x + g.width / 2, _hinten - g.height / 2);
      x += g.width + (hoch ? 0 : 0.4);
    }
    return r;
  }();

  final _bilder = <String, ui.Image>{};

  @override
  void dispose() {
    for (final b in _bilder.values) {
      b.dispose();
    }
    _bilder.clear();
  }

  @override
  late final teile = {
    for (final k in _namen) k: Maschinenteil(_steht[k]!, weg: _ziel[k]! - _steht[k]!, griff: _masse[k]!.longestSide * 0.52, naehe: 15),
    'koffer': Maschinenteil(_koffer.center, griff: 12),
  };

  /// Den Koffer erreicht man erst, wenn nichts mehr davorsteht.
  @override
  bool da(String teil, MaschinenSpiel s) => teil == 'koffer' ? s.wert('kaese') >= 1 : s.wert(teil) < 1;

  @override
  String klang(String teil) => switch (teil) {
    'glocken' => 'hand_schellen',
    'porzellan' => 'hand_porzellan',
    'buecher' => 'hand_buecher',
    'naehmaschine' => 'hand_eisen',
    'amboss' => 'hand_amboss',
    _ => 'hand_kiste',
  };

  /// Wer an eine Kiste stößt, hört, was darin ist.
  @override
  String antwort(String teil) => klang(teil);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 571), z = s.z, wand = hoch ? 19.0 : 21.0, mitte = alles.center.dx;
    // Bretterwand, zwei Fenster, dahinter fliegt die Nacht vorbei.
    for (var x = alles.left - 1; x < alles.right + 5; x += 4.6) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(x, alles.top - 1, x + 4.45, wand)), misch(const Color(0xFF5E5040), const Color(0xFF4E4236), z.naechste()), h: 0);
    }
    c.drawRect(Rect.fromLTRB(alles.left, wand, alles.right, alles.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, wand), Offset(0, alles.bottom), const [Color(0xFF5A4532), Color(0xFF7E6044), Color(0xFF4A3524)], const [0, 0.5, 1]));
    for (var i = -14; i <= 14; i++) {
      s.strich(Offset(mitte + i * 4.4, wand), Offset(mitte + i * 9.6, alles.bottom + 2), const Color(0x77201408), 0.3);
    }
    s
      ..koerper(Path()..addRect(Rect.fromLTRB(alles.left - 1, wand - 1.2, alles.right + 1, wand + 0.4)), const Color(0xFF3E3226), h: 0.4)
      ..koernung(Path()..addRect(Rect.fromLTRB(alles.left, wand, alles.right, alles.bottom)), 260, const Color(0x1AFFE8C0), const Color(0x33100804), r: 0.14);
    for (final f in _fenster) {
      s
        ..koerper(Path()..addRRect(RRect.fromRectAndRadius(f.inflate(1.2), const Radius.circular(1.4))), const Color(0xFF7A5C3C), h: 0.5)
        ..koerper(Path()..addRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.8))), const Color(0xFF1B2440), h: 0, glanz: 0.1, tief: 0.1);
    }
    // Der Überseekoffer.
    final k = _koffer;
    s.schatten(Path()..addRect(k), h: 1.8);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(k, const Radius.circular(1.6))), const Color(0xFF6A3B26), h: 1, glanz: 0.16, tief: 0.24);
    s.koernung(Path()..addRect(k.deflate(1)), 240, const Color(0x22FFD0A0), const Color(0x33200804), r: 0.14);
    for (final y in [k.top + k.height * 0.24, k.top + k.height * 0.76]) {
      maleHolz(s, Path()..addRect(Rect.fromLTRB(k.left, y - 1.3, k.right, y + 1.3)), const Color(0xFFA9794A), h: 0.4);
    }
    s
      ..strich(Offset(k.center.dx, k.top), Offset(k.center.dx, k.bottom), const Color(0xFF2A140A), 0.5)
      ..metall(eckPfad(k.center, 6.4, 4.6, 0.7), const Color(0xFFC79A48), h: 0.5)
      ..kreis(k.center - const Offset(0, 0.3), 0.7, const Color(0xFF1C0E06))
      ..strich(k.center, k.center + const Offset(0, 1.3), const Color(0xFF1C0E06), 0.5);
    for (final o in [k.topLeft, k.topRight, k.bottomLeft, k.bottomRight]) {
      final d = Offset(o.dx < k.center.dx ? 1 : -1, o.dy < k.center.dy ? 1 : -1), e = o - d * 0.3;
      s.metall(vieleck([e, e + Offset(d.dx * 5, 0), e + Offset(d.dx * 3.6, d.dy * 3.6), e + Offset(0, d.dy * 5)]), const Color(0xFFC79A48), h: 0.4);
      maleSchraube(s, o + d * 1.3, 0.5);
    }
    // Aufkleber aus aller Welt. Der Name fehlt.
    s
      ..papier(gedreht(eckPfad(Offset.zero, 8, 5, 0.6), -0.16, k.topLeft + Offset(k.width * 0.25, k.height * 0.46)), const Color(0xFFD8C290), h: 0.1)
      ..kreis(k.topLeft + Offset(k.width * 0.25, k.height * 0.46), 1.5, const Color(0xFF4E7C8A))
      ..papier(gedreht(ovalPfad(Offset.zero, 7, 5.4), 0.2, k.topLeft + Offset(k.width * 0.76, k.height * 0.6)), const Color(0xFF8FA48A), h: 0.1)
      ..linie(gedreht(ovalPfad(Offset.zero, 5.6, 4.2), 0.2, k.topLeft + Offset(k.width * 0.76, k.height * 0.6)), const Color(0x99FFF6DC), 0.24)
      ..papier(gedreht(eckPfad(Offset.zero, 9, 3.4, 0.1), 0.05, k.topLeft + Offset(k.width * 0.72, k.height * 0.12)), const Color(0xFFEFE4C8), h: 0.1);
    // Die Laterne wirft einen warmen Kreis.
    c.drawRect(alles, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(_laterne + const Offset(0, 8), hoch ? 46 : 50, const [Color(0x55FFC060), Color(0x22E09040), Color(0x00000000)], const [0, 0.5, 1]));
  }

  Offset get _laterne => hoch ? const Offset(25, 5) : const Offset(52, 4);
  List<Rect> get _fenster => hoch ? const [Rect.fromLTRB(3, 2, 15, 12), Rect.fromLTRB(35, 2, 47, 12)] : const [Rect.fromLTRB(5, 3, 20, 14), Rect.fromLTRB(28, 3, 43, 14)];

  ui.Image _bildVon(String k) => _bilder.putIfAbsent(k, () {
    const d = 22.0;
    final g = _masse[k]!;
    return rastere(Size(g.width + 4, g.height + 4) * d, (c) {
      c
        ..scale(d)
        ..translate(g.width / 2 + 2, g.height / 2 + 2);
      _kiste(c, k, g);
    });
  });

  void _kiste(Canvas c, String k, Size g) {
    final s = Stift(c, 580 + _namen.indexOf(k)), z = s.z, f = _holz[k]!, w = g.width / 2, h = g.height / 2, n = (g.height / 3.2).round();
    s.schatten(Path()..addRect(Rect.fromLTRB(-w, -h, w, h)), h: 0.5);
    for (var i = 0; i < n; i++) {
      final r = Rect.fromLTRB(-w, -h + 2 * h * i / n, w, -h + 2 * h * (i + 1) / n - 0.18);
      maleHolz(s, Path()..addRect(r), misch(f, ton(f, -0.12), z.naechste()), h: 0);
    }
    // Rahmen und Nägel.
    for (final r in [Rect.fromLTRB(-w, -h, w, -h + 1.8), Rect.fromLTRB(-w, h - 1.8, w, h), Rect.fromLTRB(-w, -h, -w + 1.8, h), Rect.fromLTRB(w - 1.8, -h, w, h)]) {
      maleHolz(s, Path()..addRect(r), ton(f, 0.05), h: 0.25);
    }
    for (final x in [-w + 0.9, w - 0.9]) {
      for (final y in [-h + 0.9, h - 0.9]) {
        s.kreis(Offset(x, y), 0.32, const Color(0xCC2A2018));
      }
    }
    // Das Zeichen, mit der Schablone aufgetupft, halb abgescheuert.
    const p = Color(0xCC2A1C14);
    final q = math.min(g.width, g.height) * 0.3;
    c
      ..save()
      ..scale(q / 3);
    switch (k) {
      case 'glocken':
        c
          ..drawPath(Path()..moveTo(-2.6, 1.6)..cubicTo(-1.6, 0.6, -2, -2.6, 0, -2.8)..cubicTo(2, -2.6, 1.6, 0.6, 2.6, 1.6)..close(), Paint()..color = p)
          ..drawCircle(const Offset(0, 2.3), 0.62, Paint()..color = p);
      case 'porzellan':
        c
          ..drawPath(Path()..moveTo(-2.4, -1.8)..lineTo(1.8, -1.8)..quadraticBezierTo(1.7, 1.6, -0.3, 1.7)..quadraticBezierTo(-2.3, 1.6, -2.4, -1.8)..close(), Paint()..color = p)
          ..drawArc(const Rect.fromLTRB(1, -1.4, 3, 0.7), -1.6, 3.2, false, Paint()..color = p..style = PaintingStyle.stroke..strokeWidth = 0.5)
          ..drawRect(const Rect.fromLTRB(-3, 2, 2.4, 2.5), Paint()..color = p);
      case 'kaese':
        c.drawPath(Path()..fillType = PathFillType.evenOdd..moveTo(-3, 0.2)..lineTo(2.4, -2.2)..lineTo(3, 0.2)..lineTo(3, 2.2)..lineTo(-3, 2.2)..close()..addOval(Rect.fromCircle(center: const Offset(-0.8, 1.2), radius: 0.55))..addOval(Rect.fromCircle(center: const Offset(1.4, 0.5), radius: 0.7)), Paint()..color = p);
      case 'buecher':
        for (var i = 0; i < 4; i++) {
          c.drawRect(Rect.fromLTRB(-2.8 + i * 1.4, -2.2 + (i % 3) * 0.5, -1.6 + i * 1.4, 2.2), Paint()..color = p);
        }
      case 'naehmaschine':
        c
          ..drawPath(Path()..moveTo(-3, 2.4)..lineTo(3, 2.4)..lineTo(3, 1.5)..lineTo(2.2, 1.5)..lineTo(2.2, -2.2)..lineTo(-2.6, -2.2)..lineTo(-2.6, 0)..lineTo(-1.6, 0)..lineTo(-1.6, -1)..lineTo(0.8, -1)..lineTo(0.8, 1.5)..lineTo(-3, 1.5)..close(), Paint()..color = p)
          ..drawCircle(const Offset(2.9, -1.2), 0.9, Paint()..color = p);
      default:
        c.drawPath(Path()..moveTo(-3.2, -1.8)..lineTo(2.6, -1.8)..lineTo(2.6, -0.8)..quadraticBezierTo(1, -0.4, 0.9, 0.8)..lineTo(1.9, 2)..lineTo(-1.5, 2)..lineTo(-0.5, 0.8)..quadraticBezierTo(-0.8, -0.6, -3.2, -1.8)..close(), Paint()..color = p);
    }
    c.restore();
    for (var i = 0; i < 26; i++) {
      final o = Offset(z.zwischen(-q, q), z.zwischen(-q, q));
      s.strich(o, o + Offset(z.zwischen(0.3, 1.2), z.zwischen(-0.1, 0.1)), f.withValues(alpha: 0.8), 0.18);
    }
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 572), t = l.ruhig ? 0.0 : l.t, schuettelt = l.ruhig ? 0.0 : 0.07 * math.sin(l.t * 9) + 0.05 * math.sin(l.t * 23);
    // Schnee und Lichter ziehen am Fenster vorbei.
    for (final (i, f) in _fenster.indexed) {
      c
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.8)));
      s.koerper(Path()..moveTo(f.left - 1, f.bottom + 1)..lineTo(f.left - 1, f.bottom - 2.4)..quadraticBezierTo(f.center.dx, f.bottom - 4.4 + 0.6 * math.sin(t * 0.7 + i), f.right + 1, f.bottom - 2)..lineTo(f.right + 1, f.bottom + 1)..close(), const Color(0xFF8FA0C4), h: 0, glanz: 0.2);
      for (var j = 0; j < 12; j++) {
        final u = (j * 0.37 + t * (0.5 + 0.05 * (j % 5))) % 1, y = f.top + ((j * 0.618) % 1) * f.height;
        s.strich(Offset(f.right - u * (f.width + 4) + 2, y), Offset(f.right - u * (f.width + 4) + 4, y - 0.2), const Color(0xAAE6ECFF), 0.24);
      }
      c.restore();
    }
    // Die Laterne schwingt mit.
    final w = l.ruhig ? 0.0 : 0.12 * math.sin(l.t * 2.1), o = _laterne;
    c
      ..save()
      ..translate(o.dx, o.dy - 8)
      ..rotate(w);
    s
      ..strich(const Offset(0, -6), const Offset(0, 4), const Color(0xFF2A2018), 0.4)
      ..metall(eckPfad(const Offset(0, 5), 4.6, 1.6, 0.6), const Color(0xFF7A6A44), h: 0.3)
      ..glas(eckPfad(const Offset(0, 8), 3.8, 4.6, 0.8), const Color(0xFFFFE3A0), h: 0, dichte: 0.6)
      ..koerper(ovalPfad(const Offset(0, 8.4), 1.2, 2.4), const Color(0xFFFFF6D0), h: 0)
      ..metall(eckPfad(const Offset(0, 11), 4.6, 1.4, 0.5), const Color(0xFF7A6A44), h: 0.3)
      ..hauch(const Offset(0, 8), 9, const Color(0x66FFD080));
    c.restore();
    // Erst, was schon hinten steht, dann der Stapel von unten nach oben, zuletzt, was jemand trägt.
    final reihe = [..._namen.reversed]..sort((a, b) => (spiel.wert(b) >= 1 ? 1 : 0) - (spiel.wert(a) >= 1 ? 1 : 0));
    for (final k in [...reihe.where((k) => k != l.hand), if (l.hand != null) l.hand!]) {
      if (!_masse.containsKey(k)) continue;
      final p = wo(k, spiel, l), weg = teile[k]!.weg, d = p - _steht[k]!, u = ((d.dx * weg.dx + d.dy * weg.dy) / weg.distanceSquared).clamp(0.0, 1.0);
      final b = _bildVon(k), g = _masse[k]!, f = ui.lerpDouble(1, _klein, u)!, traegt = l.hand == k, wackel = 0.03 * math.sin(l.t * 38) * (l.wackelt[k] ?? 0);
      c
        ..save()
        ..translate(p.dx + schuettelt * (0.6 + 0.2 * (_grund - p.dy) / 20), p.dy)
        ..rotate(wackel + (traegt ? 0.03 : 0))
        ..scale(f);
      if (traegt) c.drawRect(Rect.fromCenter(center: const Offset(1.6, 2.8), width: g.width, height: g.height), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
      c
        ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: g.width + 4, height: g.height + 4), Paint()..filterQuality = FilterQuality.medium)
        ..restore();
      if (k == 'glocken' && (l.wackelt[k] ?? 0) > 0.1) {
        for (final e in const [-1.0, 1.0]) {
          s.linie(Path()..addArc(Rect.fromCircle(center: p, radius: g.width * 0.62), e < 0 ? math.pi - 0.4 : -0.4, 0.8), Color.fromRGBO(255, 226, 150, l.wackelt[k]!), 0.4);
        }
      }
    }
    if (spiel.geschafft) s.hauch(_koffer.center, 24, Color.fromRGBO(255, 214, 140, 0.16 + (l.ruhig ? 0 : 0.05 * math.sin(l.t * 3))));
  }
}
