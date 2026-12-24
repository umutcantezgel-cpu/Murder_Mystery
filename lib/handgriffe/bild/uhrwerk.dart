import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../maschine_spiel.dart';
import 'geraet.dart' show maleText;
import 'maschinen.dart';
import 'stift.dart';
import 'taschenuhr.dart' show Uhrbild;

/// Eine Taschenuhr in Teilen auf einem weißen Tuch. Das Zifferblatt ist das Tablett, bis es selbst an der Reihe ist.
class Uhrwerk extends Maschinenbild {
  Uhrwerk(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(105, 53));

  Offset get _uhr => hoch ? const Offset(25, 21.4) : const Offset(25.5, 26.8);
  Offset get _tablett => hoch ? const Offset(25, 59.6) : const Offset(77, 26.8);
  double get _k => (hoch ? 18.4 : 23.6) / 19;

  /// Wo die Teile im Werk sitzen, und wo sie vorher auf dem Zifferblatt liegen. Alles für ein Gehäuse von neunzehn.
  static const _sitz = {'federhaus': Offset(-7, -6), 'rad1': Offset(1.6, -2.2), 'rad2': Offset(8.8, -5.4), 'rad3': Offset(11, 1.8), 'unruh': Offset(3.4, 9)};
  static const _liegt = {'federhaus': Offset(-7.4, -7), 'rad1': Offset(6.6, -7.4), 'rad2': Offset(-9.4, 5), 'rad3': Offset(10.4, 4.4), 'unruh': Offset(0.8, 6.6)};
  static const _gross = {'federhaus': 6.2, 'rad1': 5.6, 'rad2': 4.3, 'rad3': 3.2, 'unruh': 6.0};
  static const _schrauben = [Offset(-16.4, 0), Offset(16.4, 0)];

  @override
  late final teile = {
    'platte': Maschinenteil(_uhr, griff: 17 * _k, flecken: _mohn),
    'buerste': Maschinenteil(hoch ? const Offset(44, 41.4) : const Offset(51.5, 6), griff: 7),
    for (final e in _sitz.entries) e.key: Maschinenteil(_tablett + _liegt[e.key]! * _k, weg: _uhr + e.value * _k - _tablett - _liegt[e.key]! * _k, griff: _gross[e.key]! * _k, naehe: 8),
    'blatt': Maschinenteil(_tablett, weg: _uhr - _tablett, griff: 16 * _k, naehe: 12),
    for (final (i, o) in _schrauben.indexed) 'schraube${i + 1}': Maschinenteil(_uhr + o * _k, griff: 5),
    'kurz': Maschinenteil(hoch ? const Offset(4, 66) : const Offset(100.6, 45), weg: _uhr - (hoch ? const Offset(4, 66) : const Offset(100.6, 45)), griff: 7, naehe: 9),
    'lang': Maschinenteil(hoch ? const Offset(46, 68) : const Offset(100.6, 20), weg: _uhr - (hoch ? const Offset(46, 68) : const Offset(100.6, 20)), griff: 8, naehe: 9),
    'uebrig': Maschinenteil(hoch ? const Offset(7, 42) : const Offset(51.4, 47), griff: 5),
  };

  @override
  Map<String, String> get statt => const {'buerste': 'platte'};

  /// Die Schrauben gibt es erst, wenn das Blatt liegt.
  @override
  bool da(String teil, MaschinenSpiel s) => !teil.startsWith('schraube') || s.wert('blatt') >= 1;

  @override
  String klang(String teil) => switch (teil) {
    'kurz' || 'lang' => 'nadel',
    'blatt' => 'hand_blatt',
    'federhaus' => 'hand_feder',
    'schraube1' || 'schraube2' => 'hand_schraube',
    _ => 'hand_rad',
  };

  @override
  double get lappen => 4.2 * _k;

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => s.wert('unruh') < 1 ? const {} : {'quelle_taschenuhren': (laut: s.geschafft ? 0.55 : 0.3, tonhoehe: 1)};

  /// Mohn vom Brötchen. Er findet jeden Weg in jede Uhr.
  late final List<Offset> _mohn = () {
    final z = MaterialZufall(411);
    return [for (var i = 0; i < 34; i++) _uhr + Offset.fromDirection(z.zwischen(0, 2 * math.pi), math.sqrt(z.naechste()) * 14.6) * _k];
  }();

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 401), z = s.z;
    // Das weiße Tuch, in Falten gebügelt, im Licht einer kleinen Tischlampe.
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(_uhr + const Offset(-6, -10), alles.longestSide * 0.75, const [Color(0xFFFBF6E9), Color(0xFFE6DDCA), Color(0xFFB5A78E)], const [0, 0.5, 1]));
    for (var i = 0; i < 1400; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom)), quer = i.isEven;
      s.strich(o, o + (quer ? Offset(z.zwischen(0.5, 1.6), 0) : Offset(0, z.zwischen(0.5, 1.6))), i % 3 == 0 ? const Color(0x18806A48) : const Color(0x24FFFFFF), 0.1);
    }
    void falte(Rect r, bool senkrecht) => c.drawRect(r, Paint()..shader = LinearGradient(begin: senkrecht ? Alignment.centerLeft : Alignment.topCenter, end: senkrecht ? Alignment.centerRight : Alignment.bottomCenter, colors: const [Color(0x00000000), Color(0x22604828), Color(0x44FFFFFF), Color(0x00FFFFFF)]).createShader(r));
    final x = hoch ? 25.0 : 51.5, y = hoch ? 40.6 : 26.8;
    falte(Rect.fromLTRB(x - 1.6, alles.top, x + 1.6, alles.bottom), true);
    falte(Rect.fromLTRB(alles.left, y - 1.6, alles.right, y + 1.6), false);
    // Ein paar Krümel vom Frühstück.
    for (var i = 0; i < 9; i++) {
      s.koerper(s.klecks(Offset(z.zwischen(alles.left + 2, alles.right - 2), z.zwischen(alles.top + 2, alles.bottom - 2)), 0.5, 0.4, ecken: 7), const Color(0xFFC79A5C), h: 0.12);
    }
    // Gehäuse, Bügel und Krone.
    c
      ..save()
      ..translate(_uhr.dx, _uhr.dy)
      ..scale(_k);
    const silber = Color(0xFFC3C7CB), messing = Color(0xFFD0A95C);
    c.drawOval(Rect.fromCircle(center: const Offset(1.2, 2.2), radius: 19.4), Paint()..color = const Color(0x77302010)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8));
    s
      ..metall(eckPfad(const Offset(0, -20), 5, 3, 0.8), silber, h: 0.4)
      ..metall(kreisPfad(Offset.zero, 19), silber, h: 0.4)
      ..metall(kreisPfad(Offset.zero, 17.8), ton(silber, 0.12), h: 0)
      ..koerper(kreisPfad(Offset.zero, 17), const Color(0xFF6E6248), h: 0, glanz: 0, tief: 0.4, kante: 0.3)
      ..metall(kreisPfad(Offset.zero, 16.2), ton(messing, -0.06), h: 0);
    c
      ..save()
      ..clipPath(kreisPfad(Offset.zero, 15.9));
    for (var py = -16.0, r = 0; py < 17; py += 1.5, r++) {
      for (var px = -17.0 + (r.isEven ? 0 : 0.85); px < 17; px += 1.7) {
        c.drawCircle(Offset(px, py), 0.95, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.14..color = r.isEven ? const Color(0x33FFFFFF) : const Color(0x26000000));
      }
    }
    c.restore();
    // Vertiefungen und Lagersteine: Hier fehlt noch alles.
    for (final e in _sitz.entries) {
      final r = _gross[e.key]!;
      s
        ..koerper(kreisPfad(e.value, r + 0.3), const Color(0xFFA9853F), h: 0, glanz: -0.18, tief: -0.12, kante: 0.12)
        ..metall(kreisPfad(e.value, 1.3), const Color(0xFFE3C988), h: 0)
        ..koerper(kreisPfad(e.value, 0.8), const Color(0xFFC77A94), h: 0, glanz: 0.6, tief: 0.3, kante: 0.08);
    }
    c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final laeuft = spiel.wert('unruh') >= 1, t = l.ruhig ? 0.0 : l.t, puls = spiel.geschafft && !l.ruhig ? 0.35 * math.exp(-((l.t * 2.5) % 1) * 7) : 0.0;
    final s = Stift(c, 402);
    // Der Mohn, der noch da ist.
    final weg = spiel.sauber['platte'] ?? const <int>{};
    if (!spiel.getan('mohn') && spiel.stand == 0) {
      for (final (i, o) in _mohn.indexed) {
        if (weg.contains(i)) continue;
        s
          ..koerper(gedreht(ovalPfad(Offset.zero, 1.15, 0.85), i * 1.3, o), const Color(0xFF34343F), h: 0.16, glanz: 0.35)
          ..kreis(o - const Offset(0.16, 0.18), 0.12, const Color(0x99FFFFFF));
      }
    }
    // Erst was sitzt, dann was noch daliegt, zuletzt was die Hand hält.
    const reihe = ['federhaus', 'rad1', 'rad2', 'rad3', 'unruh', 'blatt', 'kurz', 'lang'];
    if (puls > 0) c.translate(0, -puls * 0.4);
    for (final k in reihe) {
      if (spiel.wert(k) >= 1) _teil(c, k, spiel, l, laeuft, t);
      if (k == 'blatt' && spiel.wert(k) >= 1) {
        for (final (i, o) in _schrauben.indexed) {
          final n = 'schraube${i + 1}', wa = 0.2 * math.sin(l.t * 40) * (l.wackelt[n] ?? 0), d = 1 - spiel.wert(n);
          c
            ..save()
            ..translate(_uhr.dx + o.dx * _k, _uhr.dy + o.dy * _k);
          final g = Stift(c, 403), r = 1.7 * _k * (1 + 0.2 * d), w = (l.winkel[n] ?? 0) + wa;
          if (d > 0) g.kreis(Offset(0.3, 0.6 + d), r, const Color(0x44000000));
          c.translate(0, -1.2 * d);
          g
            ..metall(kreisPfad(Offset.zero, r), const Color(0xFF3E6A9C), h: 0.2)
            ..strich(Offset.fromDirection(w, r * 0.75), Offset.fromDirection(w, -r * 0.75), const Color(0xFF15273D), 0.42 * _k);
          c.restore();
        }
      }
    }
    if (puls > 0) c.translate(0, puls * 0.4);
    if (spiel.wert('kurz') >= 1 && spiel.wert('lang') >= 1) s.metall(kreisPfad(_uhr, 1.1 * _k), const Color(0xFFE0BE74), h: 0.3);
    _uebrig(c, l);
    if (l.hand != 'platte') _buerste(c, teile['buerste']!.ort, 0.5, 0.05 * math.sin(l.t * 40) * (l.wackelt['platte'] ?? 0));
    for (final k in ['blatt', 'kurz', 'lang', 'federhaus', 'rad1', 'rad2', 'rad3', 'unruh']) {
      if (spiel.wert(k) < 1 && k != l.hand) _teil(c, k, spiel, l, laeuft, t);
    }
    if (l.hand case final k? when reihe.contains(k) && spiel.wert(k) < 1) _teil(c, k, spiel, l, laeuft, t, hand: true);
    if (l.hand == 'platte') _buerste(c, (l.lampe - ecke) / m, 0.9 + 0.16 * math.sin(l.t * 17), 0);
    // Er tickt so laut, dass man es sieht.
    if (spiel.geschafft && !l.ruhig) {
      final u = (l.t * 2.5) % 1;
      c.drawCircle(_uhr, (19.6 + 3 * u) * _k, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5 * (1 - u)..color = Color.fromRGBO(190, 140, 60, 0.6 * (1 - u)));
    }
  }

  void _teil(Canvas c, String k, MaschinenSpiel spiel, Maschinenlage l, bool laeuft, double t, {bool hand = false}) {
    final o = wo(k, spiel, l), sitzt = spiel.wert(k) >= 1, w = 0.12 * math.sin(l.t * 40) * (l.wackelt[k] ?? 0);
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (hand) {
      final r = switch (k) { 'blatt' => 16.0, 'kurz' || 'lang' => 0.0, _ => _gross[k]! };
      if (r > 0) c.drawCircle(const Offset(1.6, 3), r * _k, Paint()..color = const Color(0x55201408)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
      c.scale(1.06);
    }
    c
      ..scale(_k)
      ..rotate(w);
    final s = Stift(c, 404), dreh = laeuft && sitzt ? t : 0.0;
    const messing = Color(0xFFD0A95C);
    switch (k) {
      case 'federhaus':
        _federhaus(c, s, dreh * 0.05);
      case 'rad1' || 'rad2' || 'rad3':
        final n = k == 'rad1' ? 1 : k == 'rad2' ? 2 : 3, r = _gross[k]!;
        c.rotate(dreh * const [0, 0.16, -0.4, 1.0][n]);
        Uhrbild.raedchen(c, s, Offset.zero, r, const [0, 44, 32, 24][n], ton(messing, const [0.0, 0.1, 0.18, 0.26][n]), speichen: n == 3 ? 4 : 5);
      case 'unruh':
        // Die Spirale atmet, das Rad schwingt hin und her.
        final a = laeuft && sitzt ? 1.5 * math.sin(t * 9.4) : 0.0, p = Path();
        for (var q = 0.0; q < 4.5 * 2 * math.pi; q += 0.24) {
          final e = Offset.fromDirection(q + a * (1 - q / 28.3), 0.8 + q * (0.112 - 0.01 * a));
          q == 0 ? p.moveTo(e.dx, e.dy) : p.lineTo(e.dx, e.dy);
        }
        c
          ..save()
          ..rotate(a);
        Uhrbild.unruhrad(c);
        c.restore();
        s
          ..linie(p, const Color(0xFF3E6A9C), 0.24)
          ..metall(kreisPfad(Offset.zero, 1), const Color(0xFFC98AA0), h: 0.1);
      case 'blatt':
        c.drawPicture(_blatt);
      case 'kurz' || 'lang':
        // Unterwegs dreht sich der Zeiger dorthin, wo er hinzeigen soll.
        final teil = teile[k]!, f = (l.frei[k] ?? teil.weg * spiel.wert(k)).distance / teil.weg.distance;
        c.rotate((k == 'kurz' ? -1.05 : 1.05) * Curves.easeInOut.transform(f.clamp(0.0, 1.0)));
        _zeiger(s, k == 'kurz' ? 8.4 : 13, k == 'kurz', liegt: !sitzt);
    }
    c.restore();
  }

  void _federhaus(Canvas c, Stift s, double w) {
    c.rotate(w);
    Uhrbild.raedchen(c, s, Offset.zero, 6.2, 52, const Color(0xFFC79A4A), speichen: 3);
    s.metall(kreisPfad(Offset.zero, 5.1), const Color(0xFFDCB868), h: 0.4);
    // Durch den Spalt im Deckel sieht man die Feder.
    final p = Path();
    for (var q = 0.0; q < 6 * 2 * math.pi; q += 0.26) {
      final e = Offset.fromDirection(q, 1.5 + q * 0.078);
      q == 0 ? p.moveTo(e.dx, e.dy) : p.lineTo(e.dx, e.dy);
    }
    s
      ..koerper(kreisPfad(Offset.zero, 4.5), const Color(0xFF4A4238), h: 0, glanz: -0.1, tief: 0.1)
      ..linie(p, const Color(0xFFA9B4BC), 0.26)
      ..metall(kreisPfad(Offset.zero, 1.5), const Color(0xFF9BA3AA), h: 0.2)
      ..strich(const Offset(-1, 0), const Offset(1, 0), const Color(0xFF343A40), 0.36);
  }

  /// Emaille mit zwölf Zahlen und einem haarfeinen Sprung, den Huber jedem gezeigt hat.
  late final ui.Picture _blatt = () {
    final r = ui.PictureRecorder(), c = Canvas(r), s = Stift(c, 405);
    s
      ..koerper(kreisPfad(Offset.zero, 17.1), const Color(0xFFF6F1E4), h: 0.7, glanz: 0.5, tief: 0.1, kante: 0.3)
      ..linie(kreisPfad(Offset.zero, 15.7), const Color(0xFF2B2622), 0.14)
      ..linie(kreisPfad(Offset.zero, 14.9), const Color(0xFF2B2622), 0.14);
    for (var i = 0; i < 60; i++) {
      final a = i * math.pi / 30, dick = i % 5 == 0;
      s.strich(Offset.fromDirection(a, dick ? 14.6 : 14.9), Offset.fromDirection(a, 15.7), const Color(0xFF2B2622), dick ? 0.42 : 0.16);
    }
    for (var i = 1; i <= 12; i++) {
      maleText(c, '$i', Offset.fromDirection(i * math.pi / 6 - math.pi / 2, 12), 3.5, const Color(0xFF1F1B18), schrift: MSchriftFamilie.titel);
    }
    s
      ..linie(Path()..moveTo(-9, -13.6)..lineTo(-7.6, -10.4)..lineTo(-8, -8)..lineTo(-6.4, -5), const Color(0x55806A48), 0.12)
      ..koerper(kreisPfad(Offset.zero, 0.9), const Color(0xFF5A4A30), h: 0, glanz: -0.2)
      ..hauch(const Offset(-6, -8), 7, const Color(0x55FFFFFF));
    return r.endRecording();
  }();

  /// Gebläuter Stahl. Der kurze hat eine Birne, der lange fast keine.
  void _zeiger(Stift s, double lang, bool kurz, {required bool liegt}) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(-0.42, 1.6)
      ..lineTo(-0.3, -lang * 0.56)
      ..cubicTo(-0.3, -lang * 0.6, kurz ? -1.7 : -1.1, -lang * 0.64, kurz ? -1.5 : -0.9, -lang * 0.74)
      ..cubicTo(-0.9, -lang * 0.84, -0.3, -lang * 0.84, 0, -lang)
      ..cubicTo(0.3, -lang * 0.84, 0.9, -lang * 0.84, kurz ? 1.5 : 0.9, -lang * 0.74)
      ..cubicTo(kurz ? 1.7 : 1.1, -lang * 0.64, 0.3, -lang * 0.6, 0.3, -lang * 0.56)
      ..lineTo(0.42, 1.6)
      ..close();
    s
      ..metall(p, const Color(0xFF34598C), h: liegt ? 0.5 : 0.35)
      ..metall(kreisPfad(Offset.zero, 1.15), const Color(0xFF34598C), h: 0.2)
      ..kreis(Offset.zero, 0.42, liegt ? const Color(0xFFEDE6D6) : const Color(0xFFB08A48));
  }

  /// Ein kleines Rädchen, das am Ende niemand vermisst.
  void _uebrig(Canvas c, Maschinenlage l) {
    final o = teile['uebrig']!.ort;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.3 + 0.3 * math.sin(l.t * 40) * (l.wackelt['uebrig'] ?? 0))
      ..scale(_k);
    Uhrbild.raedchen(c, Stift(c, 406), Offset.zero, 2.3, 16, const Color(0xFFDDB970), speichen: 3);
    c.restore();
  }

  /// Ein weicher Pinsel, die Haare zeigen nach links unten.
  void _buerste(Canvas c, Offset o, double w, double wackelt) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w + wackelt);
    final s = Stift(c, 407);
    s
      ..koerper(Path()..moveTo(-0.9, -4.4)..cubicTo(-1.7, -8, -0.8, -13, 0, -16.6)..cubicTo(0.8, -13, 1.7, -8, 0.9, -4.4)..close(), const Color(0xFF9A4B2C), h: 0.7, glanz: 0.35)
      ..metall(eckPfad(const Offset(0, -3.3), 2.3, 2.6, 0.3), const Color(0xFFC9CDD0), h: 0.4)
      ..koerper(Path()..moveTo(-1.1, -2)..cubicTo(-2.2, 0, -1.6, 2, -0.3, 3.6)..lineTo(0.5, 3.4)..cubicTo(1.8, 1.8, 2.1, 0, 1.1, -2)..close(), const Color(0xFFE6D2A6), h: 0.4, glanz: 0.2);
    for (var i = -2; i <= 2; i++) {
      s.linie(Path()..moveTo(i * 0.4, -1.8)..quadraticBezierTo(i * 0.8, 0.8, i * 0.25, 3), const Color(0x669A7C48), 0.14);
    }
    c.restore();
  }
}
