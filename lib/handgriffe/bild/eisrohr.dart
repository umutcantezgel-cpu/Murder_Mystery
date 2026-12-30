import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';
import 'tuchprobe.dart' show Tuchmaler;

/// Ein dickes Rohr im Flur, innen voller Eis. An der Wand kleben kleine Handabdrücke aus Schokolade. Man klopft, bis eine Stelle nicht
/// klingt, wischt den Reif fort und legt die Hand darauf. Eine Hand reicht nicht. Also kommen die anderen dazu, eine nach der anderen,
/// und auf einmal ist an dem Rohr kein Platz mehr und kein Eis.
class Eisrohr extends Maschinenbild {
  Eisrohr(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  static const _d = 9.4;

  /// Quer läuft das Rohr quer durchs Bild und alle greifen von unten hin. Hochkant steht es, und sie kommen von beiden Seiten.
  /// [t] geht am Rohr entlang, [q] quer dazu.
  Offset _am(double t, [double q = 0]) => hoch ? Offset(25 + q, t) : Offset(t, 25 + q);
  double get _anfang => (hoch ? alles.top : alles.left) - 4;
  double get _schluss => (hoch ? alles.bottom : alles.right) + 4;

  /// Wo die Hände liegen und woher sie kommen: zuerst die eigene, dann die der anderen.
  static const _leute = ['hand', 'valentin', 'finchen', 'rosalie', 'florentin', 'eugenie', 'philippa', 'balduin', 'kaspar'];
  ({Offset o, double w}) _platz(String wer) {
    final i = _leute.indexOf(wer);
    if (hoch) return (o: _am(const [38.0, 31.0, 45.0, 24.0, 52.0, 17.0, 59.0, 10.0, 66.0][i]), w: i == 0 || i == 3 || i == 4 || i == 7 || i == 8 ? -math.pi / 2 : math.pi / 2);
    return (o: _am(const [53.0, 42.5, 63.5, 32.0, 74.0, 21.5, 84.5, 11.0, 95.0][i]), w: math.pi);
  }

  /// Woher der Arm kommt.
  Offset _her(String wer) => Offset(math.sin(_platz(wer).w), -math.cos(_platz(wer).w));

  static const _farben = {
    'hand': (Color(0xFF4A4438), Color(0xFFE3B08F)),
    'valentin': (Color(0xFFF1E9DA), Color(0xFFEEBFA0)),
    'finchen': (Color(0xFF7FB069), Color(0xFFF6CFB0)),
    'rosalie': (Color(0xFFD45C86), Color(0xFFF3D0BB)),
    'florentin': (Color(0xFF2F7F86), Color(0xFFDBA884)),
    'eugenie': (Color(0xFF5B3F8C), Color(0xFFF4D8C8)),
    'philippa': (Color(0xFFB3202E), Color(0xFFECC3A4)),
    'balduin': (Color(0xFF8A4B2A), Color(0xFFEFC4A6)),
    'kaspar': (Color(0xFF4A5A6A), Color(0xFFD9A07C)),
  };

  /// Die Stelle, die nicht klingt.
  Offset get _eis => _platz('hand').o;

  @override
  late final teile = {
    'horch1': Maschinenteil(_am(hoch ? 12 : 14), griff: 8),
    'horch2': Maschinenteil(_am(hoch ? 64 : 88), griff: 8),
    'horch3': Maschinenteil(_eis, griff: 8),
    'reif': Maschinenteil(_eis, griff: 9, flecken: [for (var x = -8.0; x <= 8; x += 2.7) for (var y = -3.4; y <= 3.5; y += 3.4) _am((hoch ? _eis.dy : _eis.dx) + x, y)]),
    for (final w in _leute) w: Maschinenteil(_platz(w).o + _her(w) * (w == 'hand' ? 0 : (hoch ? 12 : 8)), griff: 7),
    'alle': Maschinenteil(_eis, griff: 30),
    'antwort': Maschinenteil(_eis, griff: 30),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'horch1' || 'horch2' || 'horch3' => s.jetzt?.teile.contains(teil) ?? false,
    'reif' => _da(s, 'horch3') && !_da(s, 'reif'),
    'hand' => _da(s, 'reif') && !_da(s, 'hand'),
    'alle' || 'antwort' => _da(s, 'kaspar'),
    _ => _da(s, 'hand') && !_da(s, teil),
  };

  bool _da(MaschinenSpiel s, String wer) => Maschinenbild.getan(wer, s);

  @override
  String klang(String teil) => switch (teil) { 'horch1' || 'horch2' => 'taste_rohr_63', 'horch3' => 'hand_kiste', 'reif' => 'hand_kratzen', 'alle' => 'hand_platsch', 'antwort' => 'taste_rohr_57', _ => 'hand_tuch' };
  @override
  String wischklang(String teil) => 'hand_kratzen';

  /// Wie warm es schon ist: jede Hand ein wenig, und dann alle zusammen.
  double _warm(MaschinenSpiel s) {
    final n = _leute.where((w) => _da(s, w)).length, j = s.jetzt;
    final halten = _da(s, 'alle') ? 1.0 : (j != null && j.teil == 'alle' ? (s.wartet / j.sek).clamp(0.0, 1.0) : 0.0);
    return (0.05 * n + 0.55 * halten).clamp(0.0, 1.0);
  }

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => const {};

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 1601), z = s.z;
    // Eine Wand in altem Rosa, unten Holz.
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(alles.topCenter, alles.bottomCenter, const [Color(0xFFB98F84), Color(0xFF94695F)]));
    for (var i = 0; i < 46; i++) {
      s.hauch(Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom)), z.zwischen(4, 13), i.isEven ? const Color(0x12FFF0E0) : const Color(0x12301010));
    }
    final leiste = hoch ? 76.0 : 49.0;
    maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left - 1, leiste, alles.right + 1, alles.bottom + 1)), const Color(0xFF5E3A26), h: 0.8);
    for (var x = alles.left + 4; x < alles.right; x += 13) {
      s.linie(Path()..addRect(Rect.fromLTWH(x, leiste + 5, 9.4, alles.bottom - leiste)), const Color(0x77200E06), 0.5);
    }
    maleHolz(s, Path()..addRect(Rect.fromLTRB(alles.left - 1, leiste - 1.2, alles.right + 1, leiste + 1.6)), const Color(0xFF7A4E32), h: 0.8);
    // Kleine Hände aus Schokolade, vom sechsten Dezember.
    final z2 = Stift(c, 1603);
    for (var i = 0; i < (hoch ? 34 : 40); i++) {
      final o = Offset(z2.z.zwischen(alles.left + 2, alles.right - 2), z2.z.zwischen(alles.top + 3, leiste - 5));
      _kinderhand(c, o, z2.z.zwischen(0.55, 0.8), z2.z.zwischen(-0.5, 0.5), i % 3 == 0 ? const Color(0x995A3018) : const Color(0x7A4A2614));
    }
  }

  void _kinderhand(Canvas c, Offset o, double k, double w, Color f) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    final p = Paint()..color = f, q = Paint()..color = f..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 1.05;
    c.saveLayer(const Rect.fromLTRB(-6, -7, 6, 5), Paint());
    c.drawOval(const Rect.fromLTRB(-1.9, -1.5, 1.9, 2.2), p..blendMode = BlendMode.src);
    q.blendMode = BlendMode.src;
    for (final (a, l) in const [(-1.25, 2.9), (-0.45, 4.1), (-0.05, 4.5), (0.34, 4.2), (0.72, 3.5)]) {
      c.drawLine(Offset(math.sin(a) * 1.5, -math.cos(a) * 1.2), Offset(math.sin(a) * l, -math.cos(a) * l), q);
    }
    c
      ..restore()
      ..restore();
  }

  Path get _weg => Path()..moveTo(_am(_anfang).dx, _am(_anfang).dy)..lineTo(_am(_schluss).dx, _am(_schluss).dy);

  /// Seit wann eine Hand unterwegs ist.
  final _los = <String, double>{};

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 1605), warm = _warm(spiel), offen = _da(spiel, 'alle'), w = _weg, t = l.ruhig ? 1.0 : l.t;
    final farbe = Color.lerp(const Color(0xFF7D8A94), const Color(0xFFB26F42), Curves.easeIn.transform(warm))!;
    c.drawPath(w.shift(Offset(hoch ? 3 : 1.4, hoch ? 1 : 3)), Paint()..style = PaintingStyle.stroke..strokeWidth = _d..color = const Color(0x55180806)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    // Runde Rohre sind in der Mitte hell.
    for (final (b, dy, f) in [(_d, 0.0, ton(farbe, -0.42)), (_d * 0.86, -0.4, ton(farbe, -0.12)), (_d * 0.62, -0.9, farbe), (_d * 0.34, -1.7, ton(farbe, 0.24)), (_d * 0.12, -2.3, ton(farbe, 0.5))]) {
      c.drawPath(w.shift(hoch ? Offset(dy, 0) : Offset(0, dy)), Paint()..style = PaintingStyle.stroke..strokeWidth = b..color = f..maskFilter = b < _d * 0.8 ? MaskFilter.blur(BlurStyle.normal, b * 0.14) : null);
    }
    for (final x in hoch ? const [3.0, 73.0] : const [5.4, 100.6]) {
      s.metall(eckPfad(_am(x), hoch ? _d + 3 : 3, hoch ? 3 : _d + 3, 0.6), ton(farbe, 0.06), h: 0.7);
      for (final q in const [-4.6, 0.0, 4.6]) {
        s.metall(kreisPfad(_am(x, q), 0.62), ton(farbe, 0.3), h: 0.2);
      }
    }
    _maleEis(c, s, spiel, warm, t);
    // Beim Klopfen: Ringe, wo es klingt, und keine, wo es nicht klingt.
    if (spiel.wert('reif') == 0) {
      for (final k in ['horch1', 'horch2', 'horch3']) {
        final o = teile[k]!.ort, dran = spiel.jetzt?.teile.contains(k) ?? false, getan = _da(spiel, k);
        if (getan && k != 'horch3') {
          for (var i = 0; i < 3; i++) {
            s.linie(Path()..addArc(Rect.fromCircle(center: o, radius: 7.4 + i * 1.9), hoch ? -0.65 : -2.2, 1.3), Color.fromRGBO(255, 240, 214, 0.6 - i * 0.17), 0.4);
          }
        }
        if (dran) {
          s
            ..linie(kreisPfad(o, 5.6 + 0.4 * math.sin(t * 4)), const Color(0x88FFF0D0), 0.4)
            ..linie(kreisPfad(o, 1.1), const Color(0xAAFFF0D0), 0.3);
        }
      }
    }
    // Die Hände. Wer noch wartet, reibt sie sich.
    if (spiel.wert('reif') >= 1) {
      for (final wer in _leute.reversed) {
        final p = _platz(wer), liegt = _da(spiel, wer) || wer == 'hand' && spiel.gedrueckt && spiel.jetzt?.teil == 'hand';
        if (wer != 'hand' && !_da(spiel, 'hand')) continue;
        if (liegt) _los.putIfAbsent(wer, () => l.t);
        final u = !liegt ? 0.0 : (l.ruhig ? 1.0 : Curves.easeOutCubic.transform(((l.t - _los[wer]!) / 0.45).clamp(0.0, 1.0)));
        final weit = wer == 'hand' && !liegt ? 9.0 : 10.5, zittert = l.ruhig || liegt && warm > 0.5 ? 0.0 : 0.16 * math.sin(l.t * 31 + _leute.indexOf(wer) * 2) * (1 - 0.7 * u);
        final reibt = liegt || l.ruhig ? 0.0 : 0.8 * math.sin(l.t * 5 + _leute.indexOf(wer) * 1.3);
        final o = p.o + _her(wer) * (ui.lerpDouble(weit, 0, u)! + reibt + 3.4) + Offset(zittert, zittert);
        final (aermel, haut) = _farben[wer]!;
        final kalt = Color.lerp(haut, const Color(0xFF9FB0D0), 0.22 * (1 - warm) * u)!;
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(p.w + (hoch ? (p.o.dy - 38) * (p.w < 0 ? -0.004 : 0.004) : (53 - p.o.dx) * 0.003))
          ..scale(0.8, 0.8);
        Tuchmaler.flacheHand(Stift(c, 1607), aermel: aermel, haut: kalt);
        // Der Ärmel ist länger als das Bild.
        s.koerper(Path()..addRect(const Rect.fromLTRB(-5.9, -70, 6.1, -28.4)), aermel, h: 0.7, glanz: 0.12);
        c.restore();
      }
    }
    if (offen || warm > 0.55) _tropfen(s, warm, t, l.ruhig);
    if (_da(spiel, 'antwort') || spiel.jetzt?.teil == 'antwort' && (spiel.wartet > 0.6)) {
      // Klonk. Es kommt von weit her, und das ganze Rohr weiß Bescheid.
      for (var i = 0; i < 6; i++) {
        final o = _am((hoch ? 2.0 : 5.8) + i * (hoch ? 14.0 : 19.0)), a = l.ruhig ? 0.6 : (0.5 + 0.5 * math.sin(t * 6 - i)).clamp(0.0, 1.0), von = hoch ? -0.6 : -math.pi / 2 - 0.6;
        for (final (d, k) in const [(8.4, 0.8), (10.6, 0.55), (12.8, 0.3)]) {
          s.linie(Path()..addArc(Rect.fromCircle(center: o, radius: d), von, 1.2), Color.fromRGBO(255, 232, 180, k * a), 0.5);
        }
      }
    }
  }

  /// Reif auf dem ganzen Rohr, am dicksten dort, wo es innen zu ist, und Zapfen darunter.
  void _maleEis(Canvas c, Stift s, MaschinenSpiel spiel, double warm, double t) {
    final f = (1 - warm * 1.15).clamp(0.0, 1.0);
    if (f <= 0) return;
    final z = Stift(c, 1609), sauber = spiel.sauber['reif'] ?? const <int>{}, flecken = teile['reif']!.flecken, frei = spiel.wert('reif') >= 1;
    bool gewischt(Offset o) => frei ? (hoch ? (o - _eis).dy : (o - _eis).dx).abs() < 9.6 : sauber.any((i) => (flecken[i] - o).distance < 2.5);
    final mitte = hoch ? _eis.dy : _eis.dx;
    for (var i = 0; i < 620; i++) {
      final x = i > 420 ? mitte + z.z.zwischen(-14, 14) * z.z.naechste() : z.z.zwischen(_anfang, _schluss), nah = math.exp(-math.pow((x - mitte) / 13, 2)), o = _am(x, _d * (z.z.naechste() - 0.5) * (0.8 + 0.3 * nah)), r = z.z.zwischen(0.2, 0.62) * (1 + 0.6 * nah), a = (0.2 + 0.6 * nah) * f;
      if (!gewischt(o)) z.kreis(o, r, Color.fromRGBO(235, 244, 255, a));
    }
    // Der Pfropfen: Unter dem Reif sieht man ihn blau durchscheinen.
    s.hauch(_eis, 12, Color.fromRGBO(170, 210, 255, 0.34 * f));
    if (gewischt(_eis)) {
      for (var i = 0; i < 7; i++) {
        final x = (hoch ? _eis.dy : _eis.dx) - 7 + i * 2.3, a = _am(x, -3.6), b = _am(x + z.z.zwischen(-1.4, 1.4), -0.6), e = _am(x + z.z.zwischen(-1.8, 1.8), 3.6);
        s.linie(Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy)..lineTo(e.dx, e.dy), Color.fromRGBO(224, 240, 255, 0.55 * f), 0.26);
      }
    }
    for (var i = 0; i < 13; i++) {
      final x = _eis.dx + (i - 6) * (hoch ? 0.86 : 2.4) + z.z.zwischen(-0.4, 0.4), h = (7.5 - (i - 6).abs() * 0.7) * z.z.zwischen(0.6, 1.1) * f, y = hoch ? _eis.dy + 9.6 + (i.isEven ? 0 : 1.4) : _eis.dy + _d / 2 - 0.6;
      if (h < 0.8) continue;
      s.koerper(Path()..moveTo(x - 0.9, y)..quadraticBezierTo(x - 0.4, y + h * 0.5, x, y + h)..quadraticBezierTo(x + 0.4, y + h * 0.5, x + 0.9, y)..close(), Color.fromRGBO(214, 232, 250, 0.86), h: 0.3, glanz: 0.6, tief: 0.16);
    }
  }

  void _tropfen(Stift s, double warm, double t, bool ruhig) {
    for (var i = 0; i < 9; i++) {
      final x = _eis.dx + (i - 4) * (hoch ? 1.7 : 3.1), u = ruhig ? (i * 0.37) % 1 : (t * (0.7 + (i % 3) * 0.2) + i * 0.37) % 1, y = _eis.dy + (hoch ? 9 : _d / 2) + u * u * 22;
      s.koerper(Path()..moveTo(x, y - 1.5)..quadraticBezierTo(x + 0.95, y, x, y + 0.7)..quadraticBezierTo(x - 0.95, y, x, y - 1.5)..close(), Color.fromRGBO(206, 230, 250, 0.9 * (1 - u * 0.7)), h: 0.1, glanz: 0.6);
    }
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final warm = _warm(spiel), o = ecke + _eis * m;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o, (hoch ? 84 : 70) * m, [Color.lerp(const Color(0x1880B0FF), const Color(0x00000000), warm)!, Color.lerp(const Color(0x9A0C1430), const Color(0x6A1A0A06), warm)!], const [0.15, 1]));
    if (warm > 0) {
      c.drawCircle(o, 46 * m, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 46 * m, [Color.fromRGBO(255, 150, 70, 0.22 * warm), const Color(0x00FF9646)]));
    }
  }
}
