import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../regiebuch_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Oben ein kleines Theater, darunter das aufgeschlagene Buch, und davor fünf Dinge zum Anfassen.
class Regieplan {
  Regieplan(Rect frei, this.g) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final oben = frei.top + 0.3, unten = g.height * 0.797, h = unten - oben;
      haus = Rect.fromLTRB(1.2, oben, g.width - 1.2, oben + h * 0.46);
      buch = Rect.fromLTRB(1.8, haus.bottom + 1, g.width - 1.8, haus.bottom + 1 + h * 0.23);
      brett = Rect.fromLTRB(1.2, buch.bottom + 1, g.width - 1.2, unten);
    } else {
      final oben = math.max(11.2, frei.top - 4), unten = g.height * 0.8, h = unten - oben, rechts = g.width - (g.width > 118 ? 11 : 6), mitte = 2 + (rechts - 2) * 0.5;
      haus = Rect.fromLTRB(2, oben, mitte - 0.6, unten);
      buch = Rect.fromLTRB(mitte + 1, oben + 0.2, rechts - 0.4, oben + h * 0.46);
      brett = Rect.fromLTRB(mitte + 0.6, buch.bottom + 1, rechts, unten);
    }
    final r = math.min(haus.width * 0.055, 3.0);
    buehne = Rect.fromLTRB(haus.left + r, haus.top + r * 1.9, haus.right - r, haus.bottom - r * 1.5);
    boden = buehne.bottom - buehne.height * 0.14;
    gross = buehne.height * 0.72;
    fuss = Offset(buehne.center.dx + buehne.width * 0.05, boden + buehne.height * 0.05);
    final b = brett.width / 5;
    for (var i = 0; i < 5; i++) {
      dinge.add(Rect.fromLTWH(brett.left + i * b, brett.top, b, brett.height));
    }
    // Rechts im Buch ist der Rand mit dem Zeichen.
    final rand = math.min(buch.width * 0.2, buch.height * 0.8);
    seite = Rect.fromLTRB(buch.left + 1.6, buch.top + 1, buch.right - rand - 1.2, buch.bottom - 1);
    rahmen = Rect.fromLTRB(buch.right - rand - 0.4, buch.top + 0.9, buch.right - 1.2, buch.bottom - 0.9);
  }

  static const teil = 0.6;

  final Size g;
  final bool hoch;
  late final Rect haus, buehne, buch, brett, seite, rahmen;

  /// Der Bretterrand, die Größe einer Figur, und wo sie steht.
  late final double boden, gross;
  late final Offset fuss;
  final dinge = <Rect>[];

  Rect ding(Regietat t) => dinge[t.index];

  /// Das Ohr, in das man flüstert.
  Offset get ohr => fuss + Offset(-0.15, -0.76) * gross;
  double get k => math.min(brett.width / 5 / 10.6, brett.height / 17);

  /// Der Griff vom Seil, der Trichter und das Kissen.
  Offset mitte(Regietat t) => ding(t).center + (t == Regietat.vorhang ? Offset(0, -2 * k) : Offset.zero);
}

class Regiemaler {
  Regiemaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
    });
    vorn = rastere(p.haus.inflate(1).size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(1 - p.haus.left, 1 - p.haus.top);
      _rahmen(c);
    });
    for (final b in {for (final z in s.zeilen) z.bild}) {
      _bilder[b] = rastere(p.buehne.size * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(-p.buehne.left, -p.buehne.top);
        _kulisse(c, b);
      });
    }
    for (final r in {for (final z in s.zeilen) z.rolle}) {
      _rollen[r] = rastere(_feld.size * (p.gross / 22 * dichte), (c) {
        c
          ..scale(p.gross / 22 * dichte)
          ..translate(-_feld.left, -_feld.top);
        _figur(c, r);
      });
    }
    for (final t in const [Regietat.fluestern, Regietat.schnee]) {
      _dinge[t] = rastere(const Size(13, 13) * (p.k * dichte), (c) {
        c
          ..scale(p.k * dichte)
          ..translate(6.5, 6.5);
        if (t == Regietat.schnee) c.scale(0.88);
        t == Regietat.fluestern ? _trichter(Stift(c, 31)) : _kissen(Stift(c, 32));
      });
    }
    for (final z in s.zeilen) {
      _texte.add(_setze(z.text));
    }
  }

  static const _feld = Rect.fromLTRB(-8.5, -23.5, 8.5, 3.5);

  final Regieplan p;
  final RegiebuchSpiel s;
  final double dichte;
  late final ui.Image grund, vorn;
  final _bilder = <String, ui.Image>{}, _rollen = <String, ui.Image>{};
  final _dinge = <Regietat, ui.Image>{};
  final _texte = <TextPainter>[];

  void dispose() {
    for (final b in [grund, vorn, ..._bilder.values, ..._rollen.values, ..._dinge.values]) {
      b.dispose();
    }
    for (final t in _texte) {
      t.dispose();
    }
  }

  static const _samt = Color(0xFF2F6B6A), _gold = Color(0xFFD8AE55), _tinte = Color(0xFF2B2622);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  TextPainter _setze(String text) {
    var g = math.min(3.0, p.seite.height * 0.22);
    while (true) {
      final t = TextPainter(text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierLesen, fontSize: g * 10, height: 1.22, color: _tinte)), textDirection: TextDirection.ltr)..layout(maxWidth: p.seite.width * 10);
      if (t.height <= p.seite.height * 10 || g < 1) return t;
      t.dispose();
      g *= 0.95;
    }
  }

  // ---------------------------------------------------------------- Der Raum

  void _raum(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 1201);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.haus.center, alles.longestSide * 0.75, const [Color(0xFF3B302B), Color(0xFF1E1815), Color(0xFF0C0A09)], const [0, 0.5, 1]));
    // Das Buch: zwei Buchdeckel, ein Stapel Seiten, oben die aufgeschlagene.
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(p.buch.inflate(0.6), const Radius.circular(0.8))), const Color(0xFF6B6F78), h: 0.7);
    for (var i = 3; i > 0; i--) {
      st.papier(Path()..addRect(p.buch.deflate(0.1).shift(Offset(i * 0.16, i * 0.14))), const Color(0xFFE2D7BE), h: 0.1, fasern: 0);
    }
    st.papier(Path()..addRect(p.buch.deflate(0.1)), const Color(0xFFF5EDDA), h: 0.2, fasern: 60);
    final x = p.rahmen.left - 0.6;
    st.strich(Offset(x, p.buch.top + 0.5), Offset(x, p.buch.bottom - 0.5), const Color(0x66C0705A), 0.14);
    // Das Brett mit den fünf Dingen.
    maleHolz(st, Path()..addRRect(RRect.fromRectAndRadius(p.brett, const Radius.circular(1.2))), const Color(0xFF6A4529), h: 0.8);
    c.drawRRect(RRect.fromRectAndRadius(p.brett.deflate(0.6), const Radius.circular(0.9)), Paint()..shader = ui.Gradient.linear(p.brett.topCenter, p.brett.bottomCenter, const [Color(0x8C120A05), Color(0x33120A05)]));
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(alles.center, alles.longestSide * 0.66, const [Color(0x00000000), Color(0x00000000), Color(0x80030202)], const [0, 0.6, 1]));
  }

  /// Der goldene Rahmen, der Himmel aus Samt und die Köpfe davor.
  void _rahmen(Canvas c) {
    final st = Stift(c, 1203), h = p.haus, b = p.buehne;
    final q = Path()
      ..addRRect(RRect.fromRectAndRadius(h, const Radius.circular(1.6)))
      ..addRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.6)))
      ..fillType = PathFillType.evenOdd;
    st
      ..schatten(q, h: 0.6)
      ..koerper(q, const Color(0xFF8A5E2F), h: 0, glanz: 0.3);
    for (final (d, f) in const [(0.35, 0.3), (0.9, 0.16)]) {
      c.drawRRect(RRect.fromRectAndRadius(h.deflate(d), const Radius.circular(1.2)), _z(_gold, f));
    }
    c.drawRRect(RRect.fromRectAndRadius(b.inflate(0.3), const Radius.circular(0.7)), _z(_gold, 0.34));
    // Zwei Masken oben in der Mitte, eine lacht.
    final m = Offset(h.center.dx, (h.top + b.top) / 2 + 0.1), r = (b.top - h.top) * 0.34;
    for (final v in const [-1.0, 1.0]) {
      final o = m + Offset(v * r * 1.1, 0);
      st
        ..metall(ovalPfad(o, r * 1.7, r * 2), _gold, h: 0.2)
        ..kreis(o + Offset(-r * 0.34, -r * 0.2), r * 0.16, const Color(0xFF4A3010))
        ..kreis(o + Offset(r * 0.34, -r * 0.2), r * 0.16, const Color(0xFF4A3010));
      c.drawArc(Rect.fromCenter(center: o + Offset(0, v < 0 ? r * 0.2 : r * 0.62), width: r * 0.9, height: r * 0.7), v < 0 ? 0.3 : math.pi + 0.3, math.pi - 0.6, false, _z(const Color(0xFF4A3010), r * 0.14));
    }
    // Der Samt oben in Bögen.
    const n = 7;
    final w = b.width / n, t = b.height * 0.13;
    for (var i = 0; i < n; i++) {
      final x = b.left + i * w, bogen = Path()..moveTo(x, b.top)..lineTo(x + w, b.top)..lineTo(x + w, b.top + t * 0.5)..quadraticBezierTo(x + w / 2, b.top + t * 1.5, x, b.top + t * 0.5)..close();
      st.koerper(bogen, ton(_samt, i.isEven ? 0.02 : -0.05), h: 0.3, glanz: 0.18);
      c.drawPath(Path()..moveTo(x, b.top + t * 0.5)..quadraticBezierTo(x + w / 2, b.top + t * 1.5, x + w, b.top + t * 0.5), _z(_gold, 0.3));
    }
  }

  void _kulisse(Canvas c, String bild) {
    final b = p.buehne, st = Stift(c, 1300 + bild.length);
    Color f(int i) => switch (bild) {
      'wald' => const [Color(0xFF9CC4C0), Color(0xFFE6E2B8), Color(0xFF6E9A72), Color(0xFF4A7558)],
      'winter' => const [Color(0xFF7D9CC6), Color(0xFFDCE8F2), Color(0xFFF2F6FA), Color(0xFFC4D6E6)],
      'schloss' => const [Color(0xFF4C4A7C), Color(0xFFE09A6A), Color(0xFF3A3560), Color(0xFF2B274A)],
      _ => const [Color(0xFFD9B384), Color(0xFFE9CDA0), Color(0xFFB98A5C), Color(0xFF8F6540)],
    }[i];
    c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, Offset(b.center.dx, p.boden), [f(0), f(1)]));
    final w = b.width, h = b.height;
    switch (bild) {
      case 'wald':
        st.kreis(Offset(b.left + w * 0.78, b.top + h * 0.32), h * 0.09, const Color(0xFFF8E9A8));
        for (var i = 0; i < 9; i++) {
          final x = b.left + w * (0.04 + i * 0.115), g = h * (0.3 + 0.16 * math.sin(i * 2.3).abs());
          st
            ..koerper(Path()..addRect(Rect.fromLTWH(x - w * 0.007, p.boden - g * 0.4, w * 0.014, g * 0.4)), const Color(0xFF6A4A30), h: 0.1)
            ..koerper(vieleck([Offset(x - w * 0.055, p.boden - g * 0.25), Offset(x, p.boden - g * 1.3), Offset(x + w * 0.055, p.boden - g * 0.25)]), i.isEven ? f(2) : f(3), h: 0.2);
        }
      case 'winter':
        st
          ..koerper(ovalPfad(Offset(b.left + w * 0.2, p.boden + h * 0.05), w * 0.7, h * 0.4), f(3), h: 0.1)
          ..koerper(ovalPfad(Offset(b.left + w * 0.8, p.boden + h * 0.06), w * 0.8, h * 0.54), f(2), h: 0.2);
        final x = b.left + w * 0.8, y = p.boden - h * 0.16;
        st
          ..koerper(Path()..addRect(Rect.fromLTWH(x - w * 0.07, y - h * 0.12, w * 0.14, h * 0.14)), const Color(0xFFA9714A), h: 0.2)
          ..koerper(vieleck([Offset(x - w * 0.09, y - h * 0.11), Offset(x, y - h * 0.24), Offset(x + w * 0.09, y - h * 0.11)]), const Color(0xFFFDFEFF), h: 0.2)
          ..koerper(Path()..addRect(Rect.fromLTWH(x - w * 0.02, y - h * 0.08, w * 0.04, h * 0.06)), const Color(0xFFFFDC8A), h: 0);
      case 'schloss':
        st.kreis(Offset(b.left + w * 0.24, b.top + h * 0.36), h * 0.08, const Color(0xFFFDF0C4));
        for (final (x, br, g) in const <(double, double, double)>[(0.6, 0.3, 0.3), (0.5, 0.08, 0.5), (0.72, 0.09, 0.6), (0.84, 0.07, 0.42)]) {
          final l = b.left + w * (x - br / 2), o = p.boden - h * g;
          st.koerper(Path()..addRect(Rect.fromLTRB(l, o, l + w * br, p.boden)), f(2), h: 0.1);
          if (br < 0.2) st.koerper(vieleck([Offset(l - w * 0.012, o), Offset(l + w * br / 2, o - h * 0.15), Offset(l + w * br + w * 0.012, o)]), f(3), h: 0.1);
          st.koerper(Path()..addRect(Rect.fromCenter(center: Offset(l + w * br / 2, o + h * 0.1), width: w * 0.016, height: h * 0.06)), const Color(0xFFFFD27A), h: 0);
        }
      default:
        for (var i = 0; i < 14; i++) {
          st.strich(Offset(b.left + w * (i + 0.5) / 14, b.top), Offset(b.left + w * (i + 0.5) / 14, p.boden), const Color(0x1FFFFFFF), w * 0.022);
        }
        // Ein Fenster und ein schiefes Bild.
        final fe = Rect.fromLTWH(b.left + w * 0.12, b.top + h * 0.24, w * 0.2, h * 0.34);
        st
          ..koerper(Path()..addRect(fe.inflate(w * 0.012)), const Color(0xFFF4E8D0), h: 0.3)
          ..koerper(Path()..addRect(fe), const Color(0xFF6E8FC0), h: 0)
          ..strich(fe.topCenter, fe.bottomCenter, const Color(0xFFF4E8D0), w * 0.012)
          ..strich(fe.centerLeft, fe.centerRight, const Color(0xFFF4E8D0), w * 0.012);
        final a = Offset(b.left + w * 0.83, b.top + h * 0.38);
        st
          ..koerper(gedreht(eckPfad(Offset.zero, w * 0.16, h * 0.2, 0.2), 0.08, a), _gold, h: 0.3)
          ..koerper(gedreht(eckPfad(Offset.zero, w * 0.125, h * 0.14), 0.08, a), const Color(0xFF7FA08A), h: 0);
    }
    // Die Bretter.
    final br = Rect.fromLTRB(b.left, p.boden, b.right, b.bottom);
    maleHolz(st, Path()..addRect(br), bild == 'winter' ? const Color(0xFFB9A48C) : const Color(0xFF9A6B40), h: 0);
    c
      ..drawLine(br.topLeft, br.topRight, _z(const Color(0x66301C0C), 0.2))
      ..drawRect(b, Paint()..shader = ui.Gradient.radial(Offset(b.center.dx, b.top + h * 0.5), w * 0.62, const [Color(0x00000000), Color(0x00000000), Color(0x8C0A0608)], const [0, 0.55, 1]));
  }

  // -------------------------------------------------------------- Die Figuren

  /// Eine Figur aus Pappe an einem Stab, 22 hoch, die Füße bei null.
  static void _figur(Canvas c, String rolle) {
    final st = Stift(c, 1400 + rolle.length);
    const haut = Color(0xFFF0C8A0), haut2 = Color(0xFFC98F62);
    final h = rolle == 'graf' ? haut2 : haut;
    Path rock(double o, double u, double oben, double unten) => Path()..moveTo(-o, oben)..lineTo(o, oben)..quadraticBezierTo(u * 0.7, (oben + unten) / 2, u, unten)..quadraticBezierTo(0, unten + 0.7, -u, unten)..quadraticBezierTo(-u * 0.7, (oben + unten) / 2, -o, oben)..close();
    final kopf = kreisPfad(const Offset(0, -15.4), 3.1);
    final teile = <(Path, Color)>[
      ...switch (rolle) {
        'graf' => [
          (rock(2.8, 5.4, -12.4, -2), const Color(0xFF3B3560)),
          (vieleck(const [Offset(-2.2, -12.3), Offset(2.2, -12.3), Offset(2.7, -4), Offset(-2.7, -4)]), const Color(0xFFE8E0D0)),
          (vieleck(const [Offset(-2.4, -4.6), Offset(2.4, -4.6), Offset(2.1, 0), Offset(0.4, 0), Offset(0, -3), Offset(-0.4, 0), Offset(-2.1, 0)]), const Color(0xFF26243A)),
          (kopf, h),
          (Path()..addRect(const Rect.fromLTRB(-4, -18.2, 4, -17.4)), const Color(0xFF26243A)),
          (vieleck(const [Offset(-2.5, -18), Offset(-2.8, -22.4), Offset(2.8, -22.4), Offset(2.5, -18)]), const Color(0xFF26243A)),
          (Path()..addRect(const Rect.fromLTRB(-2.6, -19.2, 2.6, -18.3)), const Color(0xFFD8AE55)),
        ],
        'holle' => [
          (rock(3, 5.8, -12.2, 0), const Color(0xFF6F8FC4)),
          (rock(2, 3.8, -10.4, -0.8), const Color(0xFFFBF7EC)),
          (ovalPfad(const Offset(0, -16.2), 8.4, 7.6), const Color(0xFFFBF7EC)),
          (kopf, h),
          (Path()..addArc(const Rect.fromLTRB(-3.1, -18.5, 3.1, -12.3), math.pi, math.pi)..close(), const Color(0xFFDDE4EE)),
        ],
        'komiker' => [
          (vieleck(const [Offset(-2.6, -5), Offset(2.6, -5), Offset(3, 0), Offset(0.6, 0), Offset(0, -3.4), Offset(-0.6, 0), Offset(-3, 0)]), const Color(0xFF5A6B4A)),
          (rock(3, 4.4, -12.2, -4), const Color(0xFFE0A23C)),
          (vieleck(const [Offset(-1.2, -12.2), Offset(1.2, -12.2), Offset(0, -6.6)]), const Color(0xFFFBF7EC)),
          (vieleck(const [Offset(-2.4, -17.4), Offset(-4.9, -17.6), Offset(-3.9, -16.5), Offset(-5.2, -15.7), Offset(-3.8, -15.1), Offset(-4.4, -13.9), Offset(-2.4, -14.2)]), const Color(0xFFD9772E)),
          (vieleck(const [Offset(2.4, -17.4), Offset(4.9, -17.6), Offset(3.9, -16.5), Offset(5.2, -15.7), Offset(3.8, -15.1), Offset(4.4, -13.9), Offset(2.4, -14.2)]), const Color(0xFFD9772E)),
          (kopf, h),
          (Path()..moveTo(-2.7, -17.6)..quadraticBezierTo(-2.2, -20.9, 0.4, -20.8)..quadraticBezierTo(2.6, -20.6, 2.7, -17.6)..close(), const Color(0xFF7B5FB0)),
          (eckPfad(const Offset(0, -17.6), 7.4, 0.9, 0.4), const Color(0xFF5E4690)),
          (vieleck(const [Offset(0, -11.6), Offset(-2.3, -12.9), Offset(-2.3, -10.3)]), const Color(0xFF7B5FB0)),
          (vieleck(const [Offset(0, -11.6), Offset(2.3, -12.9), Offset(2.3, -10.3)]), const Color(0xFF7B5FB0)),
        ],
        _ => [
          (kreisPfad(const Offset(-1.6, -19), 2), const Color(0xFFB9B4B8)),
          (rock(2.6, 5.6, -12.2, 0), const Color(0xFF7A5C9E)),
          (ovalPfad(const Offset(0, -16.2), 7.2, 6.8), const Color(0xFFB9B4B8)),
          (kopf, h),
          (Path()..moveTo(-3.1, -15.8)..quadraticBezierTo(-2.4, -18.8, 0.6, -18.6)..quadraticBezierTo(2.8, -18, 3.1, -15.8)..quadraticBezierTo(1, -17.4, -3.1, -15.8)..close(), const Color(0xFFCFCAD0)),
          (ovalPfad(const Offset(0, -11.8), 5.4, 1.6), const Color(0xFFE8D9A8)),
        ],
      },
    ];
    // Der Stab, dann der weiße Rand vom Ausschneiden, dann die Farben.
    st.strang(Path()..moveTo(0, -4)..lineTo(0, 3.4), const Color(0xFFC79A5E), 0.7);
    for (final (q, _) in teile) {
      c.drawPath(q.shift(const Offset(0.35, 0.5)), _z(const Color(0x40000000), 1.1));
    }
    for (final (q, _) in teile) {
      c
        ..drawPath(q, _z(const Color(0xFFFBF5E6), 1.1))
        ..drawPath(q, Paint()..color = const Color(0xFFFBF5E6));
    }
    for (final (q, f) in teile) {
      st.koerper(q, f, h: 0, glanz: 0.14, tief: 0.16);
    }
    if (rolle == 'komiker') {
      c
        ..save()
        ..clipPath(rock(3, 4.4, -12.2, -4));
      for (var i = -5; i < 6; i++) {
        st
          ..strich(Offset(i * 1.3, -13), Offset(i * 1.3, -3), const Color(0x66A85E1C), 0.3)
          ..strich(Offset(-6, -8 + i * 1.3), Offset(6, -8 + i * 1.3), const Color(0x66A85E1C), 0.3);
      }
      c.restore();
    }
    // Wangen, Nase, Bart.
    st
      ..hauch(const Offset(-1.9, -14.6), 1, const Color(0x66E08A70))
      ..hauch(const Offset(1.9, -14.6), 1, const Color(0x66E08A70))
      ..linie(Path()..moveTo(-0.1, -15.6)..quadraticBezierTo(-0.7, -14.8, 0.1, -14.7), const Color(0x996A3A20), 0.18);
    if (rolle == 'graf') {
      st.koerper(Path()..moveTo(0, -14.3)..cubicTo(-1, -14.6, -2, -13.4, -2.9, -14.2)..cubicTo(-2, -12.8, -0.8, -13.2, 0, -13.7)..cubicTo(0.8, -13.2, 2, -12.8, 2.9, -14.2)..cubicTo(2, -13.4, 1, -14.6, 0, -14.3)..close(), const Color(0xFF2A221C), h: 0);
    }
  }

  static void _voll(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  /// Alles, was auf der Bühne geschieht.
  /// [mund] und [blick] der Figur, [dick] beim Luftholen, [vorhang] von 0 (offen) bis 1 (zu), [schnee] und [lacht] in Sekunden.
  void buehne(Canvas c, {required Regiezeile zeile, required double mund, required double blick, required double dick, required double neigt, required double kommt, required double vorhang, required double zeit, double? schnee, double lacht = 0, double huestelt = 0, bool verbeugt = false, String wort = ''}) {
    final b = p.buehne, k = p.gross / 22;
    c
      ..save()
      ..clipRect(b);
    _voll(c, _bilder[zeile.bild]!, b);
    final hoch = 0.35 * k * math.sin(zeit * 9).abs() * mund, von = Offset(b.width * 0.7 * (1 - Curves.easeOutCubic.transform(kommt)), 0);
    c
      ..save()
      ..translate(p.fuss.dx + von.dx, p.fuss.dy - hoch)
      ..rotate(neigt + 0.02 * math.sin(zeit * 1.7) + (kommt < 1 ? 0.06 * math.sin(kommt * 26) : 0))
      ..scale(k * (1 + 0.24 * dick), k * (1 + 0.05 * dick) * (verbeugt ? 0.86 + 0.14 * math.cos(zeit * 3).abs() : 1));
    _voll(c, _rollen[zeile.rolle]!, _feld);
    // Das Gesicht lebt: Augen, die herunterschauen, und ein Mund.
    for (final x in const [-1.2, 1.2]) {
      final zu = (zeit * 0.31 + 0.2) % 1 < 0.03;
      c.drawOval(Rect.fromCenter(center: Offset(x, -15.9), width: 1.1, height: zu ? 0.16 : 1.2), Paint()..color = const Color(0xFFFFFFFF));
      if (!zu) c.drawCircle(Offset(x - 0.18 * blick, -15.9 + 0.3 * blick), 0.36, Paint()..color = const Color(0xFF241A16));
    }
    final auf = mund > 0 ? 0.25 + 0.75 * math.sin(zeit * 13).abs() : (dick > 0.2 ? 0.8 : 0.0);
    if (auf > 0) {
      c.drawOval(Rect.fromCenter(center: const Offset(0.1, -13.3), width: 1.5 - 0.3 * auf, height: 0.3 + 1.1 * auf), Paint()..color = const Color(0xFF6A2E2A));
    } else {
      c.drawLine(const Offset(-0.6, -13.3), const Offset(0.8, -13.3), _z(const Color(0xFF6A2E2A), 0.26));
    }
    c.restore();
    if (wort.isNotEmpty) _blase(c, wort);
    if (schnee != null) {
      final z = MaterialZufall(77);
      for (var i = 0; i < 80; i++) {
        final x = z.zwischen(0, 1), v = z.zwischen(0.8, 1.5), a = z.zwischen(0, 1.2), g = z.zwischen(0.3, 0.8), t = schnee - a;
        if (t < 0) continue;
        final y = b.top - 1 + t * v * b.height * 0.75, o = Offset(b.left + b.width * x + math.sin(t * 4 + i) * 1.1, y);
        c.drawCircle(o, g, Paint()..color = const Color(0xEEFFFFFF));
      }
    }
    if (vorhang > 0) _vorhang(c, vorhang);
    c.restore();
    _voll(c, vorn, p.haus.inflate(1));
    // Köpfe in der ersten Reihe. Wer lacht, wackelt.
    final n = 7, w = p.haus.width / n;
    for (var i = 0; i < n; i++) {
      final d = lacht > 0 ? 0.7 * math.sin(zeit * 15 + i * 1.9).abs() * math.min(1, lacht) : (huestelt > 0 && i == 4 ? 0.6 * math.sin(zeit * 22).abs() : 0.0), r = p.haus.width * 0.044;
      final o = Offset(p.haus.left + w * (i + 0.5) + 0.8 * math.sin(i * 5.1), p.haus.bottom - r * (0.95 + 0.25 * math.sin(i * 3.3)) - d);
      final f = Paint()..color = const Color(0xFF15100E);
      c
        ..save()
        ..clipRect(Rect.fromLTRB(p.haus.left, p.haus.top, p.haus.right, p.haus.bottom + 0.4))
        ..drawCircle(o, r, f)
        ..drawOval(Rect.fromCenter(center: o + Offset(0, r * 1.9), width: r * 3.8, height: r * 2.2), f);
      if (i % 3 == 1) c.drawCircle(o + Offset(-r * 0.3, -r * 1.05), r * 0.5, f);
      if (i % 3 == 2) c.drawRect(Rect.fromCenter(center: o + Offset(0, -r * 0.8), width: r * 2.4, height: r * 0.3), f);
      c
        ..drawArc(Rect.fromCircle(center: o, radius: r), -2.5, 1.7, false, _z(const Color(0x59FFD9A0), 0.16))
        ..restore();
    }
  }

  void _vorhang(Canvas c, double zu) {
    final b = p.buehne, h = b.height * Curves.easeInOut.transform(zu.clamp(0.0, 1.0)), r = Rect.fromLTWH(b.left, b.top, b.width, h);
    const n = 11;
    final w = b.width / n;
    for (var i = 0; i < n; i++) {
      final q = Rect.fromLTWH(b.left + i * w, b.top, w + 0.05, h);
      c.drawRect(q, Paint()..shader = ui.Gradient.linear(q.topLeft, q.topRight, [ton(_samt, -0.28), ton(_samt, 0.1), ton(_samt, -0.24)], const [0, 0.45, 1]));
    }
    c
      ..drawRect(Rect.fromLTRB(r.left, r.bottom - 1, r.right, r.bottom), Paint()..color = _gold)
      ..drawLine(r.bottomLeft - const Offset(0, 1.5), r.bottomRight - const Offset(0, 1.5), _z(_gold, 0.2))
      ..drawRect(Rect.fromLTWH(r.left, r.bottom, r.width, 1.4), Paint()..shader = ui.Gradient.linear(r.bottomLeft, r.bottomLeft + const Offset(0, 1.4), const [Color(0x66000000), Color(0x00000000)]));
  }

  void _blase(Canvas c, String wort) {
    final t = TextPainter(text: TextSpan(text: wort, style: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, height: 1, color: _tinte, fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout();
    final k = math.min(0.1, p.buehne.width * 0.36 / t.width), w = t.width * k + 2, h = t.height * k + 1, o = p.fuss + Offset(p.gross * 0.2 + w / 2, -p.gross * 0.72), r = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: w, height: h), Radius.circular(h * 0.45));
    final q = Path()..addRRect(r)..addPolygon([o + Offset(-w * 0.36, h * 0.3), o + Offset(-w * 0.5 - 1.2, h * 0.75), o + Offset(-w * 0.2, h * 0.46)], true);
    c
      ..drawPath(q.shift(const Offset(0.2, 0.4)), Paint()..color = const Color(0x55000000))
      ..drawPath(q, Paint()..color = const Color(0xFFFFFBEE))
      ..save()
      ..translate(o.dx - t.width * k / 2, o.dy - t.height * k / 2)
      ..scale(k);
    t.paint(c, Offset.zero);
    c.restore();
    t.dispose();
  }

  // ----------------------------------------------------------------- Das Buch

  /// Die Zeile, soweit sie gesprochen ist, und am Rand das Zeichen.
  void buch(Canvas c, int i, {required double bis, required double auf, required double zeit}) {
    final t = _texte[i], o = Offset(p.seite.left, p.seite.center.dy - t.height / 20), l = s.zeilen[i].text.length;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(0.1);
    final n = (l * bis).floor().clamp(0, l);
    if (n > 0) {
      for (final b in t.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: n))) {
        c.drawRRect(RRect.fromRectAndRadius(b.toRect().inflate(1), const Radius.circular(4)), Paint()..color = const Color(0x66F2C866));
      }
    }
    t.paint(c, Offset.zero);
    c.restore();
    final r = p.rahmen, k = r.shortestSide * 0.42 * (0.7 + 0.3 * Curves.easeOutBack.transform(auf));
    if (auf > 0) {
      final hell = 0.5 + 0.5 * math.sin(zeit * 4);
      c.drawCircle(r.center, k * 1.12, Paint()..color = Color.fromRGBO(242, 200, 102, 0.24 + 0.2 * hell));
    }
    zeichen(c, s.zeichen[s.zeilen[i].zeichen].form, r.center, k * 0.74, Color.lerp(const Color(0x592F4C9A), const Color(0xFF2F4C9A), auf)!);
  }

  /// Ein Zeichen, mit Tinte an den Rand gesetzt. [r] ist seine halbe Breite.
  static void zeichen(Canvas c, String form, Offset o, double r, Color f) {
    final z = _z(f, r * 0.2), voll = Paint()..color = f;
    switch (form) {
      case 'bogen':
        c.drawPath(Path()..moveTo(o.dx - r, o.dy + r * 0.35)..quadraticBezierTo(o.dx, o.dy - r * 1.1, o.dx + r, o.dy + r * 0.3), z);
      case 'punkte':
        c
          ..drawCircle(o - Offset(0, r * 0.48), r * 0.24, voll)
          ..drawCircle(o + Offset(r * 0.03, r * 0.48), r * 0.24, voll);
      case 'kringel':
        c.drawPath(Path()..moveTo(o.dx + r * 0.9, o.dy - r * 0.5)..cubicTo(o.dx + r * 0.2, o.dy - r * 1.2, o.dx - r * 1.1, o.dy - r * 0.6, o.dx - r * 0.8, o.dy + r * 0.2)..cubicTo(o.dx - r * 0.5, o.dy + r, o.dx + r * 0.7, o.dy + r * 0.8, o.dx + r * 0.5, o.dy + r * 0.05)..cubicTo(o.dx + r * 0.36, o.dy - r * 0.44, o.dx - r * 0.3, o.dy - r * 0.3, o.dx - r * 0.12, o.dy + r * 0.12), z);
      case 'dach':
        c.drawPath(Path()..moveTo(o.dx - r * 0.95, o.dy + r * 0.45)..lineTo(o.dx, o.dy - r * 0.6)..lineTo(o.dx + r * 0.95, o.dy + r * 0.42), z);
      case 'sterne':
        for (final d in [Offset(-r * 0.62, r * 0.3), Offset(r * 0.02, -r * 0.42), Offset(r * 0.64, r * 0.3)]) {
          for (var i = 0; i < 3; i++) {
            final a = Offset.fromDirection(i * math.pi / 3 + 0.3, r * 0.3);
            c.drawLine(o + d - a, o + d + a, _z(f, r * 0.12));
          }
        }
      case 'welle':
        c.drawPath(Path()..moveTo(o.dx - r, o.dy)..cubicTo(o.dx - r * 0.6, o.dy - r * 0.9, o.dx - r * 0.3, o.dy - r * 0.6, o.dx, o.dy)..cubicTo(o.dx + r * 0.3, o.dy + r * 0.6, o.dx + r * 0.6, o.dy + r * 0.9, o.dx + r, o.dy), z);
      case 'kreuz':
        c
          ..drawLine(o - Offset(r * 0.6, r * 0.6), o + Offset(r * 0.6, r * 0.6), z)
          ..drawLine(o + Offset(-r * 0.6, r * 0.6), o + Offset(r * 0.6, -r * 0.6), z);
      default:
        c
          ..drawLine(o - Offset(0, r * 0.8), o + Offset(0, r * 0.8), z)
          ..drawPath(Path()..moveTo(o.dx - r * 0.5, o.dy + r * 0.3)..lineTo(o.dx, o.dy + r * 0.8)..lineTo(o.dx + r * 0.5, o.dy + r * 0.3), z);
    }
  }

  // --------------------------------------------------------------- Die Dinge

  static void _trichter(Stift st) {
    final q = Path()..moveTo(-1.1, 5.6)..lineTo(-1.3, 0.6)..quadraticBezierTo(-1.8, -2.4, -4.9, -4.6)..lineTo(4.9, -4.6)..quadraticBezierTo(1.8, -2.4, 1.3, 0.6)..lineTo(1.1, 5.6)..close();
    st
      ..metall(q, const Color(0xFFD9A94E), h: 0.6)
      ..metall(ovalPfad(const Offset(0, -4.6), 10, 2.2), const Color(0xFFEBC777), h: 0.1)
      ..koerper(ovalPfad(const Offset(0, -4.5), 8.4, 1.4), const Color(0xFF3A2410), h: 0)
      ..linie(Path()..moveTo(-1.3, 1.2)..lineTo(1.3, 1.2), const Color(0x885A3A10), 0.3);
  }

  static void _kissen(Stift st) {
    final q = Path()..moveTo(-5, -4)..quadraticBezierTo(0, -2.8, 5, -4)..quadraticBezierTo(4, 0, 5, 4)..quadraticBezierTo(0, 2.9, -5, 4)..quadraticBezierTo(-4, 0, -5, -4)..close();
    st.koerper(q, const Color(0xFFF3EEE4), h: 0.8, glanz: 0.3);
    st.c
      ..save()
      ..clipPath(q);
    for (var i = -6; i < 7; i++) {
      st.strich(Offset(i * 1.0, -5), Offset(i * 1.0, 5), i.isEven ? const Color(0x558AA4D0) : const Color(0x228AA4D0), 0.3);
    }
    st.c.restore();
    for (final (x, y) in const [(-5.0, -4.0), (5.0, -4.0), (-5.0, 4.0), (5.0, 4.0)]) {
      st.kreis(Offset(x, y), 0.6, const Color(0xFF8AA4D0));
    }
  }

  void _platz(Canvas c, Regietat t, double hell) {
    final r = p.ding(t).deflate(0.5);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1)), Paint()..color = Color.fromRGBO(255, 220, 150, 0.05 + 0.13 * hell));
  }

  /// Die Sanduhr: [lauf] von 0 bis 1, [kippt] beim Umdrehen.
  void uhr(Canvas c, {double? lauf, double kippt = 0, double hell = 0}) {
    _platz(c, Regietat.warten, hell);
    final o = p.mitte(Regietat.warten), k = p.k, st = Stift(c, 5);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k)
      ..rotate(math.pi * (1 - kippt));
    for (final y in const [-5.6, 5.6]) {
      st.koerper(eckPfad(Offset(0, y), 7.4, 1.2, 0.4), const Color(0xFF9A6636), h: 0.3);
    }
    for (final x in const [-3.1, 3.1]) {
      st.strich(Offset(x, -5), Offset(x, 5), const Color(0xFFB07A44), 0.6);
    }
    final glas = Path()..moveTo(-2.5, -5)..cubicTo(-2.5, -1.8, -0.4, -1, -0.4, 0)..cubicTo(-0.4, 1, -2.5, 1.8, -2.5, 5)..lineTo(2.5, 5)..cubicTo(2.5, 1.8, 0.4, 1, 0.4, 0)..cubicTo(0.4, -1, 2.5, -1.8, 2.5, -5)..close();
    const sand = Color(0xFFE8BE6A);
    final l = lauf ?? 1;
    c
      ..drawPath(glas, Paint()..color = const Color(0x40DDEBF2))
      ..save()
      ..clipPath(glas)
      ..drawRect(Rect.fromLTRB(-3, -4.6 + 4.2 * l, 3, -0.1), Paint()..color = l < 1 ? sand : const Color(0x00000000))
      ..drawPath(Path()..moveTo(-3.6, 5.2)..quadraticBezierTo(0, 5 - 5 * l, 3.6, 5.2)..close(), Paint()..color = sand);
    if (lauf != null && lauf < 1) c.drawLine(const Offset(0, -0.4), const Offset(0, 4.8), _z(sand, 0.24));
    c
      ..restore()
      ..drawPath(glas, _z(const Color(0xB3EAF6FC), 0.22))
      ..restore();
  }

  /// Der Blasebalg, [voll] von 0 bis 1.
  void balg(Canvas c, double voll, {double hell = 0}) {
    _platz(c, Regietat.luft, hell);
    final o = p.mitte(Regietat.luft), k = p.k, st = Stift(c, 6), a = 0.24 + 0.36 * voll;
    c
      ..save()
      ..translate(o.dx, o.dy + 3 * k)
      ..scale(k);
    // Zwei Bretter, dazwischen Leder, das sich auffaltet; die Düse zeigt nach oben.
    final l = Offset.fromDirection(-math.pi / 2 - a, 8.6), r = Offset.fromDirection(-math.pi / 2 + a, 8.6);
    const tief = Offset(0, 2.2);
    st.koerper(Path()..moveTo(tief.dx, tief.dy)..lineTo(l.dx, l.dy)..quadraticBezierTo(0, -9.8 - voll, r.dx, r.dy)..close(), const Color(0xFFA9653E), h: 0.4);
    for (var i = 1; i < 6; i++) {
      final u = i / 6, q = Offset.lerp(l, r, u)!;
      st.strich(tief, q - Offset(0, 0.9 * math.sin(math.pi * u)), i.isEven ? const Color(0x66FFD9A8) : const Color(0x80401C0C), 0.26);
    }
    for (final (q, v) in [(l, -1.0), (r, 1.0)]) {
      final w = math.atan2(q.dy, q.dx);
      c
        ..save()
        ..translate(q.dx * 0.52, q.dy * 0.52)
        ..rotate(w);
      st
        ..koerper(eckPfad(Offset(0.4, v * 0.3), 11.6, 1.5, 0.7), const Color(0xFF8A552D), h: 0.3)
        ..kreis(Offset(5.2, v * 0.3), 0.34, const Color(0xFF3E2410));
      c.restore();
    }
    st.metall(Path()..moveTo(-1.1, 1.6)..lineTo(1.1, 1.6)..lineTo(0.6, 4.4)..lineTo(-0.6, 4.4)..close(), _gold, h: 0.3);
    c.restore();
    // Ein Ring zeigt, wie voll er ist.
    if (voll > 0.02) {
      final m = o - Offset(0, 0.4 * k);
      c
        ..drawArc(Rect.fromCircle(center: m, radius: 6.2 * k), -math.pi / 2, 2 * math.pi, false, _z(const Color(0x40FFFFFF), 0.4))
        ..drawArc(Rect.fromCircle(center: m, radius: 6.2 * k), -math.pi / 2, 2 * math.pi * voll, false, _z(voll >= 0.95 ? const Color(0xFFBFF2C0) : const Color(0xFFFFD27A), 0.5));
    }
  }

  /// Das Seil, um [weit] heruntergezogen.
  void seil(Canvas c, double weit, {double hell = 0}) {
    _platz(c, Regietat.vorhang, hell);
    final r = p.ding(Regietat.vorhang), o = p.mitte(Regietat.vorhang) + Offset(0, weit), k = p.k, st = Stift(c, 7);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(r.left, r.top + 0.3, r.right, r.bottom + weit + 4 * k));
    final q = Path()..moveTo(o.dx, r.top)..lineTo(o.dx, o.dy - 1.5 * k);
    st.strang(q, const Color(0xFFD8B46A), 1.3 * k, h: 0.3);
    for (var y = r.top + 0.4; y < o.dy - 1.6 * k; y += 1.1 * k) {
      st.strich(Offset(o.dx - 0.55 * k, y), Offset(o.dx + 0.55 * k, y + 0.6 * k), const Color(0x885A3A10), 0.2 * k);
    }
    c
      ..translate(o.dx, o.dy)
      ..scale(k);
    st
      ..koerper(kreisPfad(const Offset(0, -0.4), 1.7), const Color(0xFF3E8584), h: 0.3)
      ..koerper(Path()..moveTo(-1.5, 0.8)..lineTo(1.5, 0.8)..lineTo(2.3, 7)..quadraticBezierTo(0, 7.8, -2.3, 7)..close(), const Color(0xFF3E8584), h: 0.4)
      ..strich(const Offset(-1.6, 1), const Offset(1.6, 1), _gold, 0.5);
    for (var i = -3; i < 4; i++) {
      st.strich(Offset(i * 0.36, 1.6), Offset(i * 0.6, 6.9), const Color(0x66D8F0E8), 0.14);
    }
    c.restore();
  }

  /// Trichter und Kissen, die man vom Brett nimmt.
  void lose(Canvas c, Regietat t, Offset o, {double w = 0, double k = 1, double hell = 0, bool imFach = true}) {
    if (imFach || hell > 0) _platz(c, t, hell);
    if (!imFach) c.drawOval(Rect.fromCenter(center: p.mitte(t) + Offset(0, 4.6 * p.k), width: 7 * p.k, height: 1.6 * p.k), Paint()..color = const Color(0x33000000));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(p.k * k);
    _voll(c, _dinge[t]!, const Rect.fromLTWH(-6.5, -6.5, 13, 13));
    c.restore();
  }

  /// Federn, die beim Schütteln fliegen.
  void federn(Canvas c, Iterable<(Offset, double, double)> alle) {
    for (final (o, w, a) in alle) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w)
        ..drawOval(Rect.fromCenter(center: Offset.zero, width: 1.8, height: 0.7), Paint()..color = Color.fromRGBO(255, 255, 255, 0.9 * a))
        ..drawLine(const Offset(-1.1, 0), const Offset(0.8, 0), _z(Color.fromRGBO(150, 170, 200, 0.6 * a), 0.1))
        ..restore();
    }
  }

  /// Was ein Ding bedeutet, sobald man es weiß: das Zeichen klein darunter.
  void gelernt(Canvas c, Regietat t, String form) {
    final r = p.ding(t), o = Offset(r.right - 2.1, r.top + 2.1);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 3.2, height: 3.2), const Radius.circular(0.4)), Paint()..color = const Color(0xFFF5EDDA));
    zeichen(c, form, o, 1.1, const Color(0xFF2F4C9A));
  }
}
