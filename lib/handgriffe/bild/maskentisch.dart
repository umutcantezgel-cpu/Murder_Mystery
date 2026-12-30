import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Der Werktisch einer Maskenmacherin von oben: ein Gesicht aus Gips, darauf Papier, Leim und weiße Farbe, bis man ein
/// zweites Gesicht herunterheben kann. Daneben liegen ihr Abendessen und eine Sonne, die noch trocknet.
class Maskentisch extends Maschinenbild {
  Maskentisch(Rect frei, Size g) : super(frei, g, const Size(50, 80), const Size(106, 56));

  Offset get _form => hoch ? const Offset(24, 29) : const Offset(51, 28);
  double get _k => hoch ? 1.35 : 1.5;
  Offset _auf(double x, double y) => _form + Offset(x, y) * _k;

  Offset get _leim => hoch ? const Offset(41, 66) : const Offset(85, 12);
  Offset get _pinsel => hoch ? const Offset(25, 62) : const Offset(84, 30);
  Offset get _stapel => hoch ? const Offset(9, 61) : const Offset(20, 12);
  Offset get _weg => hoch ? const Offset(4, 31) : const Offset(-33, 6);
  Offset get _rolle => hoch ? const Offset(42.5, 9) : const Offset(96, 46);
  Offset get _teller => hoch ? const Offset(10, 73) : const Offset(12, 46);
  Offset get _sonne => hoch ? const Offset(40, 75) : const Offset(80, 49);

  late final List<Offset> _haut = [
    for (var y = -11.0; y <= 11; y += 3.1)
      for (var x = -8.4; x <= 8.4; x += 3.3)
        if (math.pow(x / 9.2, 2) + math.pow(y / 12.4, 2) < 1) _auf(x, y),
  ];

  static const _augen = [Offset(-4.1, -2.6), Offset(4.1, -2.6)];
  static const _streifen = [(Offset(0, -7.6), -0.08), (Offset(-4.6, 3.6), 1.2), (Offset(4.8, 3.8), -1.15)];

  @override
  late final teile = {
    for (final (i, (o, _)) in _streifen.indexed) 'papier${i + 1}': Maschinenteil(_stapel + Offset(0, (i - 1) * 4.6), weg: _auf(o.dx, o.dy) - _stapel - Offset(0, (i - 1) * 4.6), griff: 6.5, naehe: 8),
    'leim': Maschinenteil(_pinsel, weg: _leim - _pinsel, griff: 7, naehe: 8),
    'glatt': Maschinenteil(_form, griff: 12, flecken: _haut),
    'weiss': Maschinenteil(_form, griff: 12, flecken: _haut),
    for (final (i, o) in _augen.indexed) 'auge${i + 1}': Maschinenteil(_auf(o.dx - 2.7, o.dy + 0.2), weg: Offset(5.4, 0) * _k, griff: 6),
    'heben': Maschinenteil(_auf(0, 11), weg: _weg, griff: 9),
    'band': Maschinenteil(_rolle, weg: _form + _weg + Offset(9.4, -1.6) * _k - _rolle, griff: 7, naehe: 9),
    'brot': Maschinenteil(_teller, griff: 6.5),
    'sonne': Maschinenteil(_sonne, griff: 7.5),
  };

  @override
  double get lappen => 4.6;

  @override
  bool da(String teil, MaschinenSpiel s) {
    if (teil == 'brot' || teil == 'sonne') return true;
    final i = s.schritte.indexWhere((x) => x.teile.contains(teil));
    if (i < 0) return false;
    // Auf dem Gesicht liegt alles übereinander: Was erst später kommt, ist noch nicht zu greifen, nur die Augen sieht man schon.
    if (teil == 'glatt' || teil == 'heben') return i <= s.stand;
    if (teil == 'weiss') return i <= s.stand + 1 && s.wert('leim') >= 1;
    return s.wert(teil) < 1;
  }

  @override
  String klang(String teil) => switch (teil) {
    'leim' => 'tau',
    'heben' => 'tau',
    'auge1' || 'auge2' => 'hand_kratzen',
    'band' => 'hand_tuch',
    _ => 'hand_teig',
  };

  @override
  String wischklang(String teil) => teil == 'glatt' ? 'hand_streichen' : 'hand_pinsel';

  @override
  String antwort(String teil) => 'stiftfall';

  static const _gips = Color(0xFFDAD3C6), _papier = Color(0xFFD9C9A4), _weiss = Color(0xFFF7F4EE), _gold = Color(0xFFD9A63C);

  /// Der Umriss eines Gesichts, zwanzig breit und sechsundzwanzig hoch.
  static final Path _gesicht = Path()
    ..moveTo(0, -13)
    ..cubicTo(7.8, -13, 10.4, -7.6, 9.9, -0.6)
    ..cubicTo(9.3, 6.6, 5.4, 13, 0, 13.2)
    ..cubicTo(-5.4, 13, -9.3, 6.6, -9.9, -0.6)
    ..cubicTo(-10.4, -7.6, -7.8, -13, 0, -13)
    ..close();

  static Path _auge(Offset o) => Path()
    ..moveTo(o.dx - 2.7, o.dy + 0.2)
    ..quadraticBezierTo(o.dx - 0.4, o.dy - 2.3, o.dx + 2.7, o.dy)
    ..quadraticBezierTo(o.dx + 0.2, o.dy + 1.6, o.dx - 2.7, o.dy + 0.2)
    ..close();

  /// Stirn, Nase, Mund und Wangen als Licht und Schatten auf [f].
  static void _zuege(Stift s, Color f, {double tief = 1}) {
    Color d(double a) => ton(f, -0.62).withValues(alpha: a * tief);
    const hell = Color(0xFFFFFFFF);
    s
      ..hauch(const Offset(-3.6, -8), 5, hell.withValues(alpha: 0.5 * tief))
      ..hauch(const Offset(-5.2, 3), 3, hell.withValues(alpha: 0.42 * tief))
      ..hauch(const Offset(5.4, 3.4), 3, hell.withValues(alpha: 0.2 * tief));
    for (final x in const [-1.0, 1.0]) {
      s
        ..hauch(Offset(x * 4.1, -2.2), 3.5, d(0.42))
        ..linie(Path()..moveTo(x * 1.7, -4.4)..quadraticBezierTo(x * 4.4, -6.4, x * 7.2, -4.3), d(0.4), 0.42);
    }
    s
      ..linie(Path()..moveTo(1.1, -4.2)..quadraticBezierTo(1.5, 0.6, 2.1, 2.8)..quadraticBezierTo(1.2, 4, 0, 3.7), d(0.6), 0.5)
      ..linie(Path()..moveTo(-0.5, -4.2)..quadraticBezierTo(-0.7, 0.4, -0.7, 2.6), hell.withValues(alpha: 0.75 * tief), 0.8)
      ..linie(Path()..moveTo(-0.4, 3.7)..quadraticBezierTo(-1.4, 3.8, -1.8, 2.8), d(0.4), 0.36)
      ..linie(Path()..moveTo(-3.1, 7.2)..quadraticBezierTo(-1.4, 6.5, 0, 7)..quadraticBezierTo(1.4, 6.5, 3.1, 7.2)..quadraticBezierTo(0, 8.2, -3.1, 7.2), d(0.62), 0.36)
      ..linie(Path()..moveTo(-1.8, 8.9)..quadraticBezierTo(0, 9.7, 1.8, 8.9), d(0.4), 0.4)
      ..hauch(const Offset(0, 11), 1.8, hell.withValues(alpha: 0.3 * tief));
  }

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 1701), z = s.z;
    maleHolz(s, Path()..addRect(alles), const Color(0xFF75543A), h: 0);
    // Gips und Goldstaub in allen Ritzen, Farbe von dreihundert Gesichtern.
    for (var i = 0; i < 60; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom));
      s.hauch(o, z.zwischen(1.4, 6), const Color(0xFFEDE6D8).withValues(alpha: z.zwischen(0.04, 0.16)));
    }
    s.hauch(_form, 27 * _k, const Color(0x55EFE8DA));
    for (var i = 0; i < 160; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom));
      s.kreis(o, z.zwischen(0.06, 0.2), i % 3 == 0 ? const Color(0xAAE9C15C) : const Color(0x88F4EFE6));
    }
    const bunt = [Color(0xFFB03A3A), Color(0xFF3A6EA0), Color(0xFFD9A63C), Color(0xFF2E2A33), Color(0xFFF4EFE6)];
    for (var i = 0; i < 26; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom));
      if ((o - _form).distance < 20 * _k) continue;
      s.koerper(s.klecks(o, z.zwischen(0.2, 0.9), z.zwischen(0.2, 0.8), unruhe: 0.3), bunt[i % bunt.length].withValues(alpha: 0.8), h: 0, kante: 0);
    }
    // Ein Tuch dort, wo die fertige Maske hinkommt.
    final tuch = _form + _weg;
    s
      ..koerper(gedreht(eckPfad(Offset.zero, 27 * _k * 0.9, 30 * _k * 0.92, 1.4), 0.07, tuch), const Color(0xFF6E2437), h: 0.8, glanz: 0.2, tief: 0.3)
      ..linie(gedreht(eckPfad(Offset.zero, 24.6 * _k * 0.9, 27.6 * _k * 0.92, 1), 0.07, tuch), const Color(0x66E9C15C), 0.3);
    // Fiammettas Abendessen: ein Brot, ein Stück Käse, und es ist angebissen.
    s
      ..koerper(kreisPfad(_teller, 7), const Color(0xFFE9E3D6), h: 0.9, glanz: 0.4)
      ..koerper(kreisPfad(_teller, 5.2), const Color(0xFFDAD2C2), h: 0, glanz: -0.1, tief: -0.2)
      ..koerper(gedreht(s.klecks(Offset.zero, 4.2, 3, ecken: 16, unruhe: 0.06), -0.3, _teller + const Offset(-0.6, -0.6)), const Color(0xFFB9803F), h: 0.6, glanz: 0.3)
      ..koerper(gedreht(s.klecks(Offset.zero, 3.4, 2.3, ecken: 16, unruhe: 0.06), -0.3, _teller + const Offset(-0.7, -0.7)), const Color(0xFFEBD3A0), h: 0, glanz: 0.2)
      ..koerper(vieleck([_teller + const Offset(0.6, 3.6), _teller + const Offset(4.8, 1.2), _teller + const Offset(4.2, 4)]), const Color(0xFFE9C04E), h: 0.5, glanz: 0.4);
    // Die Sonne für heute Abend. Das Gold ist noch feucht.
    final o = _sonne;
    s
      ..koerper(gedreht(eckPfad(Offset.zero, 19, 18, 0.4), -0.06, o), const Color(0xFFCFC2A6), h: 0.4)
      ..metall(vieleck([for (var i = 0; i < 32; i++) o + Offset.fromDirection(i * math.pi / 16 + 0.1, i.isOdd ? 5.2 : (i % 4 == 0 ? 8.4 : 7))]), ton(_gold, -0.12), h: 0.9)
      ..metall(kreisPfad(o, 5.1), _gold, h: 0.3);
    for (final x in const [-1.0, 1.0]) {
      c.drawOval(Rect.fromCenter(center: o + Offset(x * 1.9, -0.9), width: 2.2, height: 1.2), Paint()..color = const Color(0xFF241708));
      s.linie(Path()..moveTo(o.dx + x * 0.8, o.dy - 2.1)..quadraticBezierTo(o.dx + x * 2, o.dy - 3, o.dx + x * 3.2, o.dy - 2), ton(_gold, -0.5), 0.28);
    }
    s
      ..linie(Path()..addArc(Rect.fromCenter(center: o + const Offset(0, 1.4), width: 4.2, height: 2.8), 0.35, 2.4), ton(_gold, -0.55), 0.34)
      ..linie(Path()..moveTo(o.dx + 0.2, o.dy - 1.1)..quadraticBezierTo(o.dx - 1, o.dy + 0.8, o.dx + 0.4, o.dy + 1.1), ton(_gold, -0.42), 0.26);
    // Der Leimtopf.
    s
      ..koerper(kreisPfad(_leim, 5.6), const Color(0xFF8A6A48), h: 1.3, glanz: 0.3)
      ..koerper(kreisPfad(_leim, 4.6), const Color(0xFF5E4630), h: 0)
      ..koerper(s.klecks(_leim + const Offset(0.2, 0.3), 4.1, 4, unruhe: 0.06), const Color(0xFFE3C98C), h: 0, glanz: 0.5, tief: 0.1, kante: 0)
      ..linie(Path()..addArc(Rect.fromCircle(center: _leim, radius: 2.9), 2.7, 1.6), const Color(0xBBFFFFFF), 0.44);
    // Das Gesicht aus Gips, auf dem alles entsteht.
    c
      ..save()
      ..translate(_form.dx, _form.dy)
      ..scale(_k);
    s.koerper(gedreht(eckPfad(Offset.zero, 26, 31, 3), 0, const Offset(0, 0.4)), const Color(0xFFB9AE9C), h: 1.1, glanz: 0.2);
    s.koerper(_gesicht, _gips, h: 1.2, glanz: 0.42, tief: 0.3, kante: 0.2);
    _zuege(s, _gips);
    for (final a in _augen) {
      s.linie(_auge(a), const Color(0x66605444), 0.24);
    }
    c.restore();
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(_form, alles.longestSide * 0.66, const [Color(0x2AFFE0A8), Color(0x10201008), Color(0xBC0E0705)], const [0, 0.5, 1]));
  }

  /// Ein Streifen Papier, auf dem einmal etwas stand.
  void _bogen(Stift s, int i, Offset o, double w, double k, {double h = 0.5, double nass = 0}) {
    s.c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    s.papier(vieleck([const Offset(-6.6, -2.4), const Offset(-2, -2.8), const Offset(3, -2.3), const Offset(6.8, -2.7), const Offset(6.3, 2.5), const Offset(1, 2.2), const Offset(-3, 2.8), const Offset(-6.9, 2.3)]), misch(_papier, const Color(0xFFB49E70), nass * 0.55), h: h, fasern: 30);
    s.schrift(const Rect.fromLTRB(-5.6, -1.7, 5.8, 1.8), 3, const Color(0x884A3A28), breite: 0.13);
    s.c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final k = _k;
    double w(String t) => spiel.wert(t);
    final hebt = w('heben'), klebt = w('leim') >= 1, glatt = (spiel.sauber['glatt'] ?? const {}).length / _haut.length, weiss = spiel.sauber['weiss'] ?? const <int>{};
    final fertigGlatt = Maschinenbild.getan('glatt', spiel), fertigWeiss = Maschinenbild.getan('weiss', spiel), g = fertigGlatt ? 1.0 : glatt;
    // Was noch auf dem Stapel liegt oder gerade in der Hand ist, und was schon klebt.
    for (var i = 2; i >= 0; i--) {
      final t = 'papier${i + 1}';
      final (o, dreht) = _streifen[i];
      if (w(t) >= 1 && klebt) continue;
      final an = w(t) >= 1, bei = an ? _auf(o.dx, o.dy) : wo(t, spiel, l), hand = l.hand == t;
      final nah = (1 - (bei - _auf(o.dx, o.dy)).distance / 30).clamp(0.0, 1.0);
      _bogen(Stift(c, 1710 + i), i, bei, an ? dreht : (0.05 - i * 0.04) * (1 - nah) + dreht * nah, an || hand ? k * 0.92 : 1, h: hand ? 1.6 : 0.3);
    }
    // Die Maske: erst faltiges Papier, dann glatt, dann weiß. Zum Schluss hebt sie sich ab.
    if (klebt && w('papier1') >= 1) {
      final s = Stift(c, 1720), hoehe = math.sin(hebt * math.pi) * 1.6, o = _form + _weg * hebt;
      c
        ..save()
        ..translate(o.dx, o.dy - hoehe * 2)
        ..rotate(0.07 * hebt)
        ..scale(k * (1 + hoehe * 0.05));
      if (hebt > 0) s.schatten(_gesicht, h: 1 + hoehe * 1.6, staerke: 0.6);
      final f = misch(const Color(0xFFC0AA7C), const Color(0xFFD8C8A2), g);
      s.koerper(_gesicht, f, h: 0, glanz: 0.3, tief: 0.3, kante: 0.24);
      c
        ..save()
        ..clipPath(_gesicht);
      if (!fertigWeiss) {
        s.schrift(const Rect.fromLTRB(-8, -11, 8, 11), 13, const Color(0x3A4A3A28), breite: 0.12);
        // Falten, die unter der Hand verschwinden.
        final z = Stift(c, 1721);
        for (var i = 0; i < 26; i++) {
          final a = Offset(z.z.zwischen(-9, 9), z.z.zwischen(-12, 12)), b = a + Offset.fromDirection(z.z.zwischen(0, 6), z.z.zwischen(2, 6)), alpha = (1 - g) * 0.7;
          if (alpha <= 0.02) continue;
          s
            ..linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2 + 0.6, (a.dy + b.dy) / 2 - 0.5, b.dx, b.dy), Color.fromRGBO(82, 60, 30, alpha), 0.34)
            ..linie(Path()..moveTo(a.dx - 0.2, a.dy - 0.24)..quadraticBezierTo((a.dx + b.dx) / 2 + 0.4, (a.dy + b.dy) / 2 - 0.7, b.dx - 0.2, b.dy - 0.24), Color.fromRGBO(255, 246, 220, alpha * 0.8), 0.22);
        }
      }
      if (fertigWeiss) {
        c.drawPath(_gesicht, Paint()..shader = const RadialGradient(center: Alignment(-0.4, -0.5), radius: 1.1, colors: [Color(0xFFFFFFFF), _weiss, Color(0xFFC9C2B6)], stops: [0, 0.5, 1]).createShader(_gesicht.getBounds()));
      } else {
        for (final i in weiss) {
          final p = (_haut[i] - _form) / k;
          c.drawPath(Stift(c, 1730 + i).klecks(p, 2.9, 2.6, unruhe: 0.16), Paint()..color = _weiss.withValues(alpha: 0.92));
        }
      }
      _zuege(s, fertigWeiss ? _weiss : f, tief: fertigWeiss ? 0.9 : 0.8);
      // Frischer Leim glänzt.
      if (!fertigWeiss) s.linie(Path()..moveTo(-6, -7)..quadraticBezierTo(-4.6, -10, -1.6, -11), Color.fromRGBO(255, 255, 255, 0.35 + 0.3 * g), 0.9);
      c.restore();
      for (final (i, a) in _augen.indexed) {
        final t = w('auge${i + 1}'), form = _auge(a);
        if (t < 1 && fertigWeiss) s.linie(form, const Color(0x99706858), 0.22);
        if (t <= 0) continue;
        c
          ..save()
          ..clipRect(Rect.fromLTRB(a.dx - 4, a.dy - 4, a.dx - 2.8 + 5.6 * t, a.dy + 4));
        s.c.drawPath(form, Paint()..color = hebt > 0.2 ? const Color(0xFF3A1420) : const Color(0xFF6A5F50));
        s
          ..linie(form, const Color(0xFF8A8070), 0.26)
          ..linie(Path()..moveTo(a.dx - 2.4, a.dy)..quadraticBezierTo(a.dx - 0.4, a.dy - 1.9, a.dx + 2.4, a.dy - 0.1), const Color(0xAA2A2018), 0.4);
        c.restore();
      }
      // Das Band an beiden Seiten.
      if (w('band') >= 1) {
        for (final x in const [-1.0, 1.0]) {
          s
            ..kreis(Offset(x * 9, -1.6), 0.5, const Color(0xFF2A2018))
            ..strang(Path()..moveTo(x * 9, -1.6)..cubicTo(x * 13.4, -1, x * 11, 5, x * 14.6, 9.4), const Color(0xFF2B2530), 0.62);
        }
      }
      c.restore();
    }
    _band(c, spiel, l);
    _werkzeug(c, spiel, l);
  }

  /// Die Rolle mit dem schwarzen Band.
  void _band(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    if (spiel.wert('band') >= 1) return;
    final o = wo('band', spiel, l), s = Stift(c, 1740), hand = l.hand == 'band';
    s
      ..strang(Path()..moveTo(o.dx - 2.6, o.dy + 1.6)..cubicTo(o.dx - 5, o.dy + 3.4, o.dx - 3, o.dy + 5.4, o.dx - 6, o.dy + 6.2), const Color(0xFF2B2530), 0.9)
      ..koerper(kreisPfad(o, 3.9), const Color(0xFF2B2530), h: hand ? 1.8 : 0.8, glanz: 0.3)
      ..linie(kreisPfad(o, 3.1), const Color(0x66FFFFFF), 0.16)
      ..linie(kreisPfad(o, 2.4), const Color(0x55FFFFFF), 0.16)
      ..koerper(kreisPfad(o, 1.6), const Color(0xFFB98A54), h: 0, glanz: 0.4)
      ..kreis(o, 0.6, const Color(0xFF3A2616));
  }

  /// Der Pinsel, die flache Hand oder das kleine Messer, je nachdem, was gerade dran ist.
  void _werkzeug(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final j = spiel.jetzt, s = Stift(c, 1750), t = l.ruhig ? 0.0 : l.t, zeiger = (l.lampe - ecke) / m, teil = j?.teil;
    final schneidet = teil == 'auge1' || teil == 'auge2';
    if (schneidet) {
      final n = j!.teile.contains(l.hand) ? l.hand! : j.teile.firstWhere((x) => !spiel.erledigt.contains(x), orElse: () => j.teil);
      final o = wo(n, spiel, l);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(-0.7);
      s
        ..metall(Path()..moveTo(0, 0)..lineTo(5.4, -1.3)..lineTo(6.6, 0.8)..close(), const Color(0xFFC9CDD2), h: 0.9)
        ..koerper(eckPfad(const Offset(13, -0.2), 13, 2.2, 1), const Color(0xFF6E4A2C), h: 1.1, glanz: 0.4);
      c.restore();
    }
    // Der Pinsel liegt bereit, taucht ein und streicht dann.
    final streicht = teil == 'weiss' && spiel.wert('leim') >= 1, taucht = spiel.wert('leim') < 1;
    final o = taucht
        ? wo('leim', spiel, l)
        : streicht
        ? (l.hand == 'weiss' ? zeiger : _auf(3 + 2 * math.sin(t * 1.5), -3))
        : _leim + const Offset(0.4, -0.6);
    if (teil == 'glatt' && l.hand == 'glatt') {
      s.hauch(zeiger, 5.4, const Color(0x44FFFFFF));
    }
    final farbe = taucht && l.hand != 'leim' ? const Color(0xFF8A6A4C) : streicht || Maschinenbild.getan('weiss', spiel) ? _weiss : const Color(0xFFE3C98C);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(hoch ? 0.95 : 0.42);
    s
      ..koerper(Path()..moveTo(-0.6, -1.7)..lineTo(4.6, -1.9)..lineTo(4.6, 1.9)..lineTo(-0.4, 1.7)..quadraticBezierTo(-1.2, 0, -0.6, -1.7)..close(), const Color(0xFF9C7448), h: 1.1)
      ..koerper(Path()..moveTo(-0.6, -1.7)..lineTo(1.9, -1.8)..quadraticBezierTo(1.2, 0, 1.9, 1.8)..lineTo(-0.4, 1.7)..quadraticBezierTo(-1.2, 0, -0.6, -1.7)..close(), farbe, h: 0, glanz: 0.3);
    for (var i = 0; i < 6; i++) {
      s.strich(Offset(-0.2, -1.3 + i * 0.52), Offset(4.4, -1.5 + i * 0.6), const Color(0x44301C0C), 0.12);
    }
    s
      ..metall(eckPfad(const Offset(6, 0), 3.2, 4, 0.3), const Color(0xFFB9BEC4), h: 1.1)
      ..koerper(Path()..moveTo(7.6, -1.7)..cubicTo(12, -1.6, 16, -0.9, 24, -0.8)..quadraticBezierTo(25, 0, 24, 0.8)..cubicTo(16, 0.9, 12, 1.6, 7.6, 1.7)..close(), const Color(0xFFA8432C), h: 1.3, glanz: 0.4)
      ..strich(const Offset(9.4, -0.9), const Offset(20, -0.4), const Color(0x88FFFFFF), 0.24);
    c.restore();
  }
}
