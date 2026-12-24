import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'maschinen.dart';
import 'stift.dart';

/// Wie weit ein Handtuch schon Schwan ist.
class _Falten {
  const _Falten({this.oben = 1, this.unten = 1, this.hals = 1, this.kopf = 1, this.lang = 25, this.winkel = const [-18, -70, -112, -100, -62], this.dick = 1});

  final double oben, unten, hals, kopf, lang, dick;
  final List<double> winkel;
}

/// Der zehntausendste Schwan: Ein Handtuch auf der Theke wird glatt gestrichen, gerollt und gebogen.
class Handtuchschwan extends Maschinenbild {
  Handtuchschwan(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(106, 54));

  Offset get _tuch => hoch ? const Offset(25, 48.6) : const Offset(29, 27.4);
  double get _k => hoch ? 1.08 : 1.12;
  double get _wand => hoch ? 11 : 9;
  double get _klein => hoch ? 0.37 : 0.42;

  /// Vier Plätze hinten auf der Theke. Der erste ist deiner.
  Offset _platz(int i) => hoch ? Offset(7.6 + 12 * i, 23) : Offset(66 + 11.6 * i, 30);

  static const _fertig = _Falten();

  /// Dales Ente, Franks ganz gerader Hals und der von Dottie, mit geschlossenen Augen.
  static const _andere = [
    _Falten(lang: 13, winkel: [-30, -80, -90, -80, -50], dick: 1.25),
    _Falten(lang: 25, winkel: [-88, -90, -90, -90, -88], dick: 0.92),
    _Falten(lang: 27, winkel: [-8, -66, -118, -108, -58]),
  ];

  late final List<Offset> _krumpel = () {
    final z = MaterialZufall(551);
    return [for (var y = 0; y < 5; y++) for (var x = 0; x < 7; x++) _tuch + Offset(-16.8 + 5.6 * x + z.zwischen(-1.6, 1.6), -10.8 + 5.4 * y + z.zwischen(-1.4, 1.4)) * _k];
  }();

  @override
  late final teile = () {
    final flach = _halslinie(const _Falten(hals: 0, kopf: 0)).last, hoch0 = _halslinie(const _Falten(kopf: 0)).last, vorn = _halslinie(_fertig).last;
    return {
      'tuch': Maschinenteil(_tuch, griff: 16, flecken: _krumpel),
      'oben': Maschinenteil(_tuch + const Offset(-5, -13) * _k, weg: const Offset(0, 8.6) * _k, griff: 10),
      'unten': Maschinenteil(_tuch + const Offset(-5, 13) * _k, weg: const Offset(0, -8.6) * _k, griff: 10),
      'hals': Maschinenteil(_tuch + flach * _k, weg: (hoch0 - flach) * _k, griff: 9),
      'kopf': Maschinenteil(_tuch + hoch0 * _k, weg: (vorn - hoch0) * _k, griff: 9),
      'schwan': Maschinenteil(_tuch, weg: _platz(0) - _tuch, griff: 15, naehe: 11),
    };
  }();

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'tuch' => s.wert('tuch') < 1,
    'oben' || 'unten' => s.wert('tuch') >= 1 && s.wert('hals') <= 0,
    'hals' => s.wert('oben') >= 1 && s.wert('unten') >= 1 && s.wert('hals') < 1,
    'kopf' => s.wert('hals') >= 1 && s.wert('kopf') < 1,
    _ => s.wert('kopf') >= 1,
  };

  @override
  String klang(String teil) => 'hand_tuch';

  @override
  String wischklang(String teil) => 'hand_streichen';

  @override
  double get lappen => 4.6 * _k;

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 541), z = s.z;
    // Die Wand: rosa Kacheln, ein Fenster, draußen wird es hell über dem Wasser.
    c.drawRect(alles, Paint()..color = const Color(0xFFD9879A));
    for (var y = _wand - 5.2, i = 0; y > alles.top - 6; y -= 5.2, i++) {
      for (var x = alles.left - (i.isEven ? 0 : 3.6); x < alles.right; x += 7.2) {
        s.koerper(eckPfad(Offset(x + 3.6, y + 2.6), 6.9, 4.9, 0.5), misch(const Color(0xFFF0A9B6), const Color(0xFFE497A8), z.naechste()), h: 0, glanz: 0.2, tief: 0.1, kante: 0.16);
      }
    }
    final f = hoch ? Rect.fromLTRB(12, alles.top - 2, 38, _wand - 2.4) : Rect.fromLTRB(58, alles.top - 2, 102, _wand - 2);
    s.metall(Path()..addRRect(RRect.fromRectAndRadius(f.inflate(1.1), const Radius.circular(1.4))), const Color(0xFFD5DADC), h: 0.5);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.8)))
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF7FB8D8), Color(0xFFFFD7A8), Color(0xFFFFB585)], const [0, 0.7, 1]))
      ..drawRect(Rect.fromLTRB(f.left, f.bottom - 3, f.right, f.bottom), Paint()..color = const Color(0xFF4E9FB4));
    final sonne = Offset(f.right - 8, f.bottom - 3);
    s
      ..hauch(sonne, 9, const Color(0x99FFF0C0))
      ..kreis(sonne, 2.2, const Color(0xFFFFF6D8));
    c.drawRect(Rect.fromLTRB(f.left, f.bottom - 3, f.right, f.bottom), Paint()..color = const Color(0xFF3F8FA6));
    for (var i = 0; i < 7; i++) {
      final x = sonne.dx + z.zwischen(-5, 5), y = f.bottom - z.zwischen(0.3, 2.6);
      s.strich(Offset(x - 1, y), Offset(x + 1, y), const Color(0xBBFFE9BC), 0.2);
    }
    final palme = Offset(f.left + 5, f.bottom);
    s.strang(Path()..moveTo(palme.dx, palme.dy + 1)..quadraticBezierTo(palme.dx + 0.4, palme.dy - 5, palme.dx + 2, palme.dy - 8), const Color(0xFF4A3A34), 0.9, h: 0);
    for (final w in const [-2.9, -2.3, -1.6, -0.9, -0.2, 0.4]) {
      final o = palme + const Offset(2, -8), e = o + Offset.fromDirection(w, 5) + const Offset(0, 1.6);
      s.strang(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo((o.dx + e.dx) / 2, math.min(o.dy, e.dy) - 1.4, e.dx, e.dy), const Color(0xFF2E4A40), 0.7, h: 0);
    }
    c.restore();
    // Die Theke: türkis gesprenkelt, hinten mit einer Leiste aus Chrom.
    final theke = Rect.fromLTRB(alles.left, _wand, alles.right, alles.bottom);
    c.drawRect(theke, Paint()..shader = ui.Gradient.linear(theke.topCenter, theke.bottomCenter, const [Color(0xFF8ED0C8), Color(0xFF6DB9B2), Color(0xFF3F8785)], const [0, 0.55, 1]));
    for (var i = 0; i < 420; i++) {
      final o = Offset(z.zwischen(theke.left, theke.right), z.zwischen(theke.top + 1.4, theke.bottom)), r = z.zwischen(0.5, 1.6), w = z.zwischen(0, math.pi);
      s.linie(Path()..moveTo(o.dx, o.dy)..relativeQuadraticBezierTo(r * math.cos(w), r * math.sin(w), r * math.cos(w + 1), r * math.sin(w + 1)), i % 3 == 0 ? const Color(0x66FFFFFF) : i % 3 == 1 ? const Color(0x55E6788C) : const Color(0x442E6A68), 0.22);
    }
    s.metall(Path()..addRect(Rect.fromLTRB(alles.left - 1, _wand - 0.9, alles.right + 1, _wand + 0.9)), const Color(0xFFD5DADC), h: 0.7);
    // Vier Spitzendeckchen warten.
    for (var i = 0; i < 4; i++) {
      final o = _platz(i) + const Offset(0, 0.4), p = Path();
      for (var j = 0; j < 14; j++) {
        p.addPath(ovalPfad(o + Offset(4.9 * math.cos(j * math.pi / 7), 1.9 * math.sin(j * math.pi / 7)), 2.2, 1), Offset.zero);
      }
      p.addPath(ovalPfad(o, 10, 3.9), Offset.zero);
      s
        ..koerper(p, const Color(0xFFFBF4E6), h: 0.15, glanz: 0.1, tief: 0.06)
        ..linie(ovalPfad(o, 7.6, 2.8), const Color(0x33806040), 0.14);
    }
    // Zuckerstreuer und ein Becher Kaffee.
    final q = hoch ? const Offset(45, 34) : const Offset(95, 44), b = hoch ? const Offset(5.4, 33.4) : const Offset(82, 45);
    s
      ..schatten(ovalPfad(q + const Offset(0, 2.6), 4.4, 1.8), h: 0.5)
      ..glas(eckPfad(q, 4, 5.8, 0.9), const Color(0xFFE8F2F2), h: 0.2, dichte: 0.4)
      ..koerper(eckPfad(q + const Offset(0, 1), 3.4, 3.4, 0.7), const Color(0xFFFFFFFF), h: 0, glanz: 0, tief: 0.08)
      ..metall(Path()..addArc(Rect.fromCenter(center: q + const Offset(0, -2.7), width: 4.2, height: 4), math.pi, math.pi), const Color(0xFFC9CED2), h: 0.2)
      ..linie(Path()..addArc(Rect.fromCenter(center: b + const Offset(2.6, 0.2), width: 3, height: 3), -1.5, 3), const Color(0xFFF6EEE0), 0.8)
      ..koerper(eckPfad(b, 5, 5.2, 0.8), const Color(0xFFF6EEE0), h: 0.6)
      ..koerper(ovalPfad(b + const Offset(0, -2.4), 5, 1.7), const Color(0xFFE6DCCB), h: 0)
      ..koerper(ovalPfad(b + const Offset(0, -2.3), 4.1, 1.1), const Color(0xFF4A2A18), h: 0, glanz: 0.3);
    // Morgenlicht.
    c.drawRect(alles, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(sonne, alles.longestSide * 0.8, const [Color(0x33FFD9A0), Color(0x00000000)]));
  }

  /// Die Mittellinie des Halses, vom Leib bis zur Schnabelspitze. Der Nullpunkt ist die Mitte des Tuchs.
  static List<Offset> _halslinie(_Falten f) {
    const n = 30;
    final lang = ui.lerpDouble(19, f.lang, f.hals)!;
    var o = Offset(1, -0.3 * f.hals);
    final l = [o];
    for (var i = 0; i < n; i++) {
      final s = (i + 0.5) / n, q = s * 4, j = q.floor().clamp(0, 3), a = ui.lerpDouble(f.winkel[j], f.winkel[j + 1], q - j)! * f.hals;
      final t = ((s - 0.62) / 0.2).clamp(0.0, 1.0), w = (a + f.kopf * (28 - f.winkel.last) * t * t * (3 - 2 * t)) * math.pi / 180;
      l.add(o += Offset(math.cos(w), math.sin(w)) * (lang / n));
    }
    return l;
  }

  void _male(Canvas c, Offset o, double k, _Falten f, {double glatt = 1, Set<int> weg = const {}, double atem = 0, double schatten = 0.6}) {
    const weiss = Color(0xFFF7F2E8), blau = Color(0xFF6CA6CC);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    final s = Stift(c, 542), z = s.z;
    double y(double x, double seite, double w) => seite * ui.lerpDouble(14, ui.lerpDouble(7.5, 1.6, (x + 20) / 40)! * f.dick, w)!;
    final ganz = f.hals <= 0, rechts = ganz ? 20.0 : 0.8, hoch = 3.4 * f.hals;
    // Das flache Tuch, solange noch etwas davon zu sehen ist.
    final p = Path()..moveTo(-20, y(-20, -1, f.oben) - hoch);
    final r = (1 - glatt) * 0.9;
    for (var i = 1; i <= 8; i++) {
      final x = -20 + (rechts + 20) * i / 8;
      p.lineTo(x, y(x, -1, f.oben) - hoch * (1 - i / 8) + z.zwischen(-r, r));
    }
    if (!ganz) p.quadraticBezierTo(rechts + 2.6, 0, rechts, y(rechts, 1, f.unten));
    for (var i = 8; i >= 0; i--) {
      final x = -20 + (rechts + 20) * i / 8;
      p.lineTo(x, y(x, 1, f.unten) + z.zwischen(-r, r));
    }
    p.close();
    s
      ..schatten(p, h: 0.5 + 0.6 * f.hals, staerke: schatten)
      ..koerper(p, weiss, h: 0, glanz: 0.12, tief: 0.1);
    c
      ..save()
      ..clipPath(p);
    for (final x in const [-17.4, -15.9]) {
      s.strich(Offset(x, -20), Offset(x, 20), blau, x < -17 ? 1 : 0.4);
    }
    if (ganz) {
      for (final x in const [17.4, 15.9]) {
        s.strich(Offset(x, -20), Offset(x, 20), blau, x > 17 ? 1 : 0.4);
      }
    }
    // Frottee.
    for (var i = 0; i < 260; i++) {
      final q = Offset(z.zwischen(-20, 20), z.zwischen(-14, 14));
      s.strich(q, q + const Offset(0.25, 0.3), i.isEven ? const Color(0x22806848) : const Color(0x55FFFFFF), 0.2);
    }
    if (glatt < 1) {
      for (final (i, q) in _krumpel.indexed) {
        final a = z.zwischen(0, math.pi), l = z.zwischen(2.4, 4.6), m = (q - _tuch) / _k;
        if (weg.contains(i)) continue;
        final d = Offset(math.cos(a), math.sin(a)) * l, n = Offset(-d.dy, d.dx) * 0.22, falte = Path()
          ..moveTo(m.dx - d.dx, m.dy - d.dy)
          ..quadraticBezierTo(m.dx + n.dx * 2, m.dy + n.dy * 2, m.dx + d.dx, m.dy + d.dy);
        c.drawPath(falte, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..strokeCap = StrokeCap.round..color = const Color(0x4A5E4C3A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6));
        s
          ..linie(falte.shift(const Offset(-0.2, -0.55)), const Color(0x99FFFFFF), 0.5)
          ..linie(falte, const Color(0x55685440), 0.16);
      }
    }
    c.restore();
    // Die beiden Rollen.
    for (final (seite, w) in [(-1.0, f.oben), (1.0, f.unten)]) {
      if (w < 0.03) continue;
      final a = y(-20, seite, w) - hoch * (seite < 0 ? 1 : 0.4), b = y(rechts, seite, w), da = -seite * 7.5 * f.dick * w, db = -seite * (ganz ? 1.6 : 4.2) * f.dick * w;
      final q = Path()
        ..moveTo(-20, a)
        ..quadraticBezierTo((rechts - 20) / 2, (a + b) / 2 + seite * 0.9 * w, rechts, b)
        ..lineTo(rechts, b + db)
        ..lineTo(-20, a + da)
        ..close();
      s.koerper(q, seite < 0 ? weiss : ton(weiss, -0.04), h: 0.45 * w, glanz: 0.1, tief: 0.24, kante: 0.1);
      c
        ..save()
        ..clipPath(q);
      s
        ..strich(Offset(-17.4, -20), Offset(-17.4, 20), blau, 1)
        ..strich(Offset(-15.9, -20), Offset(-15.9, 20), blau, 0.4);
      c.restore();
      // Am dicken Ende sieht man, wie es gerollt ist.
      final m = Offset(-20, a + da / 2), h = da.abs();
      s.koerper(ovalPfad(m, 0.42 * h + 0.6, h), ton(weiss, -0.05), h: 0.1, glanz: 0.05, tief: 0.12);
      for (var i = 1; i < 4; i++) {
        s.linie(ovalPfad(m, (0.42 * h + 0.4) * (1 - i * 0.24), h * (1 - i * 0.24)), const Color(0x66907858), 0.24);
      }
    }
    if (!ganz) _hals(s, f, weiss, atem);
    c.restore();
  }

  void _hals(Stift s, _Falten f, Color weiss, double atem) {
    final l = _halslinie(f), n = l.length - 1, links = <Offset>[], rechts = <Offset>[], mitte = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final u = i / n, d = l[math.min(i + 1, n)] - l[math.max(i - 1, 0)], q = Offset(-d.dy, d.dx) / math.max(d.distance, 0.01);
      final kopf = 0.95 * f.kopf * math.exp(-math.pow((u - 0.82) / 0.08, 2)), spitz = 1 - 0.8 * f.kopf * ((u - 0.88) / 0.12).clamp(0.0, 1.0);
      final b = (ui.lerpDouble(4.5, 1.6, math.pow(u, 0.62).toDouble())! * f.dick + kopf) * spitz;
      links.add(l[i] + q * b);
      rechts.add(l[i] - q * b);
      mitte.add(l[i] + q * b * 0.1);
    }
    // Hinten ist die Brust rund, dort liegt sie auf den Rollen.
    final a = (links.first - l.first).direction, r = (links.first - l.first).distance;
    final p = vieleck([...links, ...rechts.reversed, for (var i = 1; i < 9; i++) l.first + Offset.fromDirection(a - math.pi - math.pi * i / 9, r)]);
    s
      ..koerper(p, weiss, h: 0.5, glanz: 0.14, tief: 0.22)
      // Hier stoßen die beiden Rollen aneinander.
      ..linie(Path()..addPolygon(mitte.sublist(0, (n * 0.72).round()), false), const Color(0x55806848), 0.3);
    if (f.kopf > 0.5) {
      final i = (n * 0.83).round(), d = l[i + 1] - l[i - 1], e = l[i] + Offset(d.dy, -d.dx) / d.distance * 0.7;
      // Ein geschlossenes Auge und ein Lächeln, beides nur Falten.
      s
        ..linie(Path()..addArc(Rect.fromCenter(center: e, width: 1.5, height: 1.1 + 0.2 * atem), 0.3, 2.5), Color.fromRGBO(70, 52, 40, (f.kopf - 0.5) * 1.8), 0.32)
        ..linie(Path()..moveTo(l[i + 1].dx, l[i + 1].dy + 0.9)..lineTo(l[n - 1].dx, l[n - 1].dy + 0.2), Color.fromRGBO(120, 90, 70, f.kopf - 0.4), 0.2);
    }
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final glatt = spiel.wert('tuch'), da = spiel.wert('schwan') >= 1 && l.frei['schwan'] == null;
    // Die anderen drei kommen dazu, sobald deiner steht und niemand etwas sagt.
    if (da) {
      final u = spiel.geschafft ? 3.0 : spiel.jetzt!.art == Bedienung.warten ? spiel.wartet / spiel.jetzt!.sek * 3.4 : 0.0;
      for (var i = 0; i < 3; i++) {
        final a = l.ruhig && u > i ? 1.0 : ((u - i) * 1.6).clamp(0.0, 1.0);
        if (a <= 0) continue;
        final v = 1 - math.pow(1 - a, 3).toDouble();
        c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, v));
        _male(c, _platz(i + 1) + Offset(1.4, -1.6 - 5 * (1 - v)), _klein, _andere[i]);
        c.restore();
      }
    }
    final o = wo('schwan', spiel, l), weg = teile['schwan']!.weg, u = (((o - _tuch).dx * weg.dx + (o - _tuch).dy * weg.dy) / weg.distanceSquared).clamp(0.0, 1.0);
    final f = _Falten(oben: spiel.wert('oben'), unten: spiel.wert('unten'), hals: spiel.wert('hals'), kopf: spiel.wert('kopf'));
    _male(
      c,
      o + Offset(1.4, -1.6) * u + Offset(0.4 * math.sin(l.t * 40) * (l.wackelt['schwan'] ?? 0), 0),
      ui.lerpDouble(_k, _klein, u)!,
      f,
      glatt: glatt,
      weg: spiel.sauber['tuch'] ?? const {},
      atem: da && !l.ruhig ? math.sin(l.t * 2) : 0,
      schatten: l.hand == 'schwan' ? 1 : 0.6,
    );
  }
}
