import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'maschinen.dart';
import 'stift.dart';
import 'untergrund.dart' show maleMarmor;

/// Ein Marmortisch von oben, ein Topf warmer Schokolade und ein Spachtel. Ausgießen, breit streichen, von den
/// Rändern in die Mitte schaben und wieder von vorn, bis sie dick wird und glänzt. Bei jedem Strich ein Takt Walzer.
class Marmortisch extends Maschinenbild {
  Marmortisch(Rect frei, Size g) : super(frei, g, const Size(50, 80), const Size(106, 56));

  Offset get _mitte => hoch ? const Offset(25, 47) : const Offset(64, 28);

  /// Halbe Breite und Höhe der ausgestrichenen Schokolade und des Haufens in der Mitte.
  Size get _breit => hoch ? const Size(20, 24) : const Size(33, 20);
  static const _haufen = Size(10, 9);
  Offset get _topf => hoch ? const Offset(12, 9) : const Offset(13, 13);
  Offset get _papier => hoch ? const Offset(39, 9) : const Offset(13, 43);

  Offset _rand(double x, double y) => _mitte + Offset(x * (_breit.width - 1), y * (_breit.height - 1));
  Offset _innen(double x, double y) => _mitte + Offset(x * _haufen.width, y * _haufen.height);

  /// Alle Stellen, über die der Spachtel beim Ausstreichen muss.
  late final List<Offset> _stellen = [
    for (var y = -_breit.height + 3; y <= _breit.height - 3; y += 4.6)
      for (var x = -_breit.width + 3; x <= _breit.width - 3; x += 4.8)
        if (math.pow(x / _breit.width, 4) + math.pow(y / _breit.height, 4) < 0.92) _mitte + Offset(x, y),
  ];

  static const _seiten = {'links': (-1.0, 0.0), 'rechts': (1.0, 0.0), 'oben': (0.0, -1.0), 'unten': (0.0, 1.0)};

  @override
  late final teile = {
    'topf': Maschinenteil(_topf, weg: hoch ? const Offset(9, 22) : const Offset(33, 5), griff: 9),
    for (final n in const ['', '2']) ...{
      'breit$n': Maschinenteil(_mitte, griff: 10, flecken: _stellen),
      for (final MapEntry(:key, value: (x, y)) in _seiten.entries) '$key$n': Maschinenteil(_rand(x, y), weg: _innen(x, y) - _rand(x, y), griff: 8),
    },
    'probe': Maschinenteil(_mitte, weg: _papier - _mitte, griff: 8, naehe: 9),
    'gurke': Maschinenteil(hoch ? const Offset(45, 21) : const Offset(100, 50), griff: 4.5),
  };

  @override
  double get lappen => 6.4;

  @override
  bool da(String teil, MaschinenSpiel s) {
    if (teil == 'gurke') return true;
    if (teil == 'topf') return s.wert('topf') < 1;
    final i = s.schritte.indexWhere((x) => x.teile.contains(teil));
    return i >= 0 && i <= s.stand;
  }

  /// Ein kleiner Walzer in G, je Strich ein Takt.
  @override
  List<List<int>> get lied => const [
    [67, 71, 74], [74, 71, 67], [69, 71, 72], [71, 74, 74], [76, 72, 69], [74, 71, 67], //
    [69, 72, 66], [67, 71, 74], [79, 74, 71], [76, 74, 72], [71, 69, 66], [67, 74, 79],
  ];

  @override
  String klang(String teil) => switch (teil) {
    'topf' => 'hand_platsch',
    'probe' => 'tau',
    _ => 'hand_kratzen',
  };

  @override
  String wischklang(String teil) => 'hand_streichen';

  @override
  String antwort(String teil) => 'stiftfall';

  static const _warm = Color(0xFF3F2114), _dick = Color(0xFF5C3521);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 911), z = s.z;
    maleMarmor(s, alles);
    // Politur von vielen Jahren: ein weicher Schein in der Mitte, wo immer gearbeitet wird.
    s.hauch(_mitte, 34, const Color(0x38FFFFFF));
    // Ein Streifen Papier für die Probe und die Gurke auf ihrem Tellerchen.
    c
      ..save()
      ..translate(_papier.dx, _papier.dy)
      ..rotate(-0.08);
    s.papier(eckPfad(Offset.zero, 17, 9, 0.2), const Color(0xFFF7F1E2), h: 0.4, fasern: 30);
    c.restore();
    final t = teile['gurke']!.ort;
    s
      ..koerper(kreisPfad(t, 4.8), const Color(0xFFF7F5F0), h: 0.8, glanz: 0.2, tief: 0.16)
      ..linie(kreisPfad(t, 3.7), const Color(0x885C7FA8), 0.3);
    c
      ..save()
      ..translate(t.dx, t.dy)
      ..rotate(-0.5);
    final g = ovalPfad(Offset.zero, 6, 2.5);
    s.koerper(g, const Color(0xFF6F8A3A), h: 0.6, glanz: 0.4, tief: 0.4);
    for (var i = 0; i < 12; i++) {
      final o = Offset(z.zwischen(-2.4, 2.4), z.zwischen(-0.8, 0.8));
      s.kreis(o, 0.13, const Color(0xFF93AC5C));
    }
    c.restore();
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(_mitte, alles.longestSide * 0.68, const [Color(0x16FFD9A0), Color(0x2A3A2412), Color(0xB00F0906)], const [0, 0.55, 1]));
  }

  double _wert(MaschinenSpiel s, String n) => s.wert(n);

  /// Wie weit die Schokolade auf jeder Seite noch reicht, von der Mitte aus.
  Rect _feld(MaschinenSpiel s, String n) {
    double seite(String name, double a, double b) => a + (b - a) * _wert(s, '$name$n');
    return Rect.fromLTRB(
      _mitte.dx - seite('links', _breit.width, _haufen.width),
      _mitte.dy - seite('oben', _breit.height, _haufen.height),
      _mitte.dx + seite('rechts', _breit.width, _haufen.width),
      _mitte.dy + seite('unten', _breit.height, _haufen.height),
    );
  }

  Path _kissen(Rect r) => Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(math.min(r.width, r.height) * 0.46)));

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 912);
    final zweite = spiel.wert('breit2') > 0, n = zweite ? '2' : '';
    final wisch = spiel.wert('breit$n'), gewischt = spiel.sauber['breit$n'] ?? const <int>{};
    // Dicker und heller wird sie mit jedem Strich.
    final gar = ((wisch + spiel.wert('links$n') + spiel.wert('rechts$n') + spiel.wert('unten$n')) / 4 + (zweite ? 1 : 0)) / 2;
    final farbe = Color.lerp(_warm, _dick, gar)!;
    if (spiel.wert('topf') > 0) {
      // Was schon einmal bestrichen war, trägt einen dünnen Film.
      if (zweite || wisch >= 1) {
        c.save();
        c.clipPath(_kissen(Rect.fromCenter(center: _mitte, width: _breit.width * 2, height: _breit.height * 2)));
        for (var i = 0; i < 46; i++) {
          final y = _mitte.dy - _breit.height + i * _breit.height / 23;
          s.linie(Path()..moveTo(_mitte.dx - _breit.width, y + math.sin(i * 1.7))..quadraticBezierTo(_mitte.dx, y + math.sin(i * 2.9) * 1.6, _mitte.dx + _breit.width, y + math.cos(i * 1.3)), farbe.withValues(alpha: 0.13 + 0.09 * math.sin(i * 2.3).abs()), 0.5 + 0.5 * math.sin(i * 5.1).abs());
        }
        c.restore();
      }
      if (wisch >= 1) {
        _masse(c, s, _kissen(_feld(spiel, n)), farbe, gar, _feld(spiel, n));
      } else {
        // Die Pfütze läuft aus, der Spachtel nimmt sie mit.
        final r = zweite ? _haufen.width * (1 - wisch * 0.6) : 12 * math.sqrt(spiel.wert('topf')) * (1 - wisch * 0.5);
        final p = Path()..addOval(Rect.fromCenter(center: _mitte, width: r * 2.1, height: r * (zweite ? 1.8 : 1.9)));
        for (final i in gewischt) {
          p.addOval(Rect.fromCenter(center: _stellen[i], width: 10.4, height: 8.8));
        }
        _masse(c, s, p, farbe, gar, null, striche: gewischt);
      }
    }
    _probe(c, s, spiel, farbe);
    _maleTopf(c, s, spiel, l);
    _spachtel(c, spiel, l, farbe);
    if (spiel.geschafft && !l.ruhig) s.hauch(_mitte, 16, Color.fromRGBO(255, 236, 200, 0.14 * (0.5 + 0.5 * math.sin(l.t * 2.2)) * math.min(1, spiel.vorbei)));
  }

  /// Die Schokolade selbst: ein dunkler Rand, die Fläche und der Glanz der Lampe darauf.
  void _masse(Canvas c, Stift s, Path p, Color f, double gar, Rect? feld, {Set<int> striche = const {}}) {
    p.fillType = PathFillType.nonZero;
    final dick = 0.5 + gar * 0.9;
    c
      ..drawPath(p.shift(Offset(dick * 0.7, dick)), Paint()..color = const Color(0x66281206)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 + dick * 0.4))
      ..drawPath(p.shift(Offset(0, dick * 0.45)), Paint()..color = ton(f, -0.4))
      ..drawPath(p, Paint()..color = f);
    c.save();
    c.clipPath(p);
    for (final i in striche) {
      final o = _stellen[i], w = math.sin(i * 1.9) * 0.25;
      s.linie(gedreht(Path()..moveTo(-4.4, 0.6)..quadraticBezierTo(0, -0.8, 4.4, 0.4), w, o), ton(f, 0.2).withValues(alpha: 0.55), 0.5);
      s.linie(gedreht(Path()..moveTo(-4, 2.2)..quadraticBezierTo(0, 1.2, 4, 2), w, o), ton(f, -0.25).withValues(alpha: 0.5), 0.4);
    }
    if (feld != null) {
      // Geschobene Falten, enger, je dicker sie wird.
      final n = 5 + (gar * 6).round();
      for (var i = 0; i < n; i++) {
        final u = (i + 0.5) / n, y = feld.top + feld.height * u, h = 1.1 + 1.4 * gar;
        final q = Path()
          ..moveTo(feld.left - 1, y + h * math.sin(i * 2.1))
          ..cubicTo(feld.left + feld.width * 0.3, y - h * 1.4, feld.left + feld.width * 0.6, y + h * 1.4, feld.right + 1, y - h * math.sin(i * 1.4));
        s
          ..linie(q.shift(const Offset(0, 0.6)), ton(f, -0.32).withValues(alpha: 0.6), 0.9)
          ..linie(q, ton(f, 0.26).withValues(alpha: 0.75), 0.7);
      }
      s.hauch(Offset(feld.left + feld.width * 0.34, feld.top + feld.height * 0.28), feld.shortestSide * 0.42, Color.fromRGBO(255, 240, 224, 0.2 + 0.22 * gar));
    }
    if (feld == null) {
      final b = p.getBounds();
      s.hauch(Offset(b.left + b.width * 0.36, b.top + b.height * 0.3), b.shortestSide * 0.36, const Color(0x3DFFF0E0));
    }
    c.restore();
  }

  void _probe(Canvas c, Stift s, MaschinenSpiel spiel, Color f) {
    if (spiel.wert('probe') < 1) return;
    final j = spiel.jetzt, glanz = spiel.geschafft ? 1.0 : j?.art == Bedienung.warten ? (spiel.wartet / j!.sek).clamp(0.0, 1.0) : 0.0;
    c
      ..save()
      ..translate(_papier.dx, _papier.dy)
      ..rotate(-0.08);
    final p = Path()
      ..moveTo(-6.6, 0.4)
      ..cubicTo(-6, -2.4, -2, -1.8, 1, -2.1)
      ..cubicTo(4.6, -2.4, 7, -1.4, 6.6, 0.3)
      ..cubicTo(6, 2.4, 2, 1.7, -1.4, 2)
      ..cubicTo(-4.8, 2.4, -6.8, 2, -6.6, 0.4)
      ..close();
    s.koerper(p, f, h: 0.3, glanz: 0.12 + 0.3 * glanz, tief: 0.3);
    s.linie(Path()..moveTo(-5, -0.4)..quadraticBezierTo(0, -1.5, 5, -0.7), Color.fromRGBO(255, 255, 255, 0.75 * glanz), 0.6);
    s.linie(Path()..moveTo(-3.4, 0.7)..quadraticBezierTo(0, -0.1, 3, 0.5), Color.fromRGBO(255, 255, 255, 0.35 * glanz), 0.3);
    c.restore();
  }

  double _zurueck = -1;

  void _maleTopf(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l) {
    final w = spiel.wert('topf');
    // Leer geht er von selbst wieder an seinen Platz.
    if (w >= 1 && _zurueck < 0) _zurueck = l.t;
    if (w < 1) _zurueck = -1;
    final heim = w < 1 ? 0.0 : l.ruhig ? 1.0 : ((l.t - _zurueck) / 0.6).clamp(0.0, 1.0), u = w < 1 ? w : 1 - Curves.easeInOut.transform(heim);
    final o = _topf + teile['topf']!.weg * u + Offset(0.5 * math.sin(l.t * 40) * (l.wackelt['topf'] ?? 0), 0);
    if (w > 0.05 && w < 1) {
      // Der Strahl von der Tülle in die Pfütze.
      final a = o + (hoch ? const Offset(2.4, 6.6) : const Offset(7, 2)), b = Offset.lerp(a, _mitte, 0.72)!;
      s.strang(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 - 1, b.dx, b.dy), _warm, 1.5 + 0.2 * math.sin(l.t * 9), h: 0.6);
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate((hoch ? 0.9 : 0.24) + 0.18 * u);
    s
      ..strang(Path()..moveTo(-6, 0)..lineTo(-15, 0), const Color(0xFF6A4A30), 2.1, h: 1)
      ..metall(eckPfad(const Offset(-7.4, 0), 3.2, 2.9, 0.6), const Color(0xFFA9613A), h: 0.8)
      ..metall(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 7.4))..addPath(vieleck(const [Offset(5.6, -2.4), Offset(8.8, 0), Offset(5.6, 2.4)]), Offset.zero), const Color(0xFFC77B4A), h: 1.4)
      ..koerper(kreisPfad(Offset.zero, 6.2), const Color(0xFF7C4527), h: 0, glanz: -0.1, tief: -0.2)
      ..koerper(ovalPfad(Offset(1.2 * u, 0), 11.4 * (w >= 1 ? 0.5 : 1 - 0.35 * w), 11 * (w >= 1 ? 0.45 : 1 - 0.3 * w)), _warm, h: 0, glanz: 0.35);
    c.restore();
  }

  void _spachtel(Canvas c, MaschinenSpiel spiel, Maschinenlage l, Color f) {
    final j = spiel.jetzt, rast = hoch ? const Offset(40, 74) : const Offset(97, 22);
    final teil = j == null ? null : (j.teile.contains(l.hand) ? l.hand! : j.teile.firstWhere((t) => !spiel.erledigt.contains(t), orElse: () => j.teil));
    var o = rast, w = hoch ? -0.5 : -0.3, voll = false;
    if (teil != null && teil != 'topf' && j!.art != Bedienung.warten) {
      final seite = _seiten[teil.replaceAll('2', '')];
      if (j.art == Bedienung.wischen) {
        o = l.hand == teil ? (l.lampe - ecke) / m : _mitte + Offset(l.ruhig ? 0 : 2 * math.sin(l.t * 1.6), 0);
        w = -0.5 + 0.35 * math.sin(l.t * (l.ruhig ? 0 : 3));
        voll = true;
      } else if (seite != null) {
        o = wo(teil, spiel, l) + Offset(seite.$1, seite.$2) * (l.ruhig || spiel.fasst == teil ? 0 : 0.6 + 0.6 * math.sin(l.t * 3));
        w = Offset(-seite.$1, -seite.$2).direction;
        voll = true;
      } else if (teil == 'probe') {
        o = wo(teil, spiel, l);
        voll = true;
      }
      o += Offset(0.5 * math.sin(l.t * 40) * (l.wackelt[teil] ?? 0), 0);
    }
    // Von der Schneide nach hinten: Klinge, Zwinge, Griff.
    final s = Stift(c, 913);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    if (voll) s.koerper(ovalPfad(const Offset(0.8, 0), 2.6, 11.6), ton(f, 0.06), h: 0.5, glanz: 0.3);
    s
      ..metall(vieleck(const [Offset(0, -6.2), Offset(0, 6.2), Offset(-8, 4.6), Offset(-10, 1.6), Offset(-10, -1.6), Offset(-8, -4.6)]), const Color(0xFFB9C0C6), h: 1.1)
      ..strich(const Offset(-0.5, -5.8), const Offset(-0.5, 5.8), const Color(0xCCFFFFFF), 0.3)
      ..strich(const Offset(-3, -4.4), const Offset(-7, -3.2), const Color(0x88FFFFFF), 0.5)
      ..metall(eckPfad(const Offset(-11, 0), 2.6, 3, 0.5), const Color(0xFFA0793E), h: 1.1)
      ..koerper(Path()..moveTo(-12, -1.4)..cubicTo(-15, -2.4, -20, -1.9, -24, -1.6)..quadraticBezierTo(-26, 0, -24, 1.6)..cubicTo(-20, 1.9, -15, 2.4, -12, 1.4)..close(), const Color(0xFF7A4B2A), h: 1.4, glanz: 0.35)
      ..kreis(const Offset(-14.6, 0), 0.42, const Color(0xFFD9B66A))
      ..kreis(const Offset(-21, 0), 0.42, const Color(0xFFD9B66A));
    c.restore();
  }
}
