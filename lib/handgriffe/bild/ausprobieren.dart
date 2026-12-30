import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../ausprobieren_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Oben die Notlage in einem Rahmen, darunter (quer daneben) die Sachen ohne Namen.
class Probierplan {
  Probierplan(Rect frei, this.g, int n) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final oben = frei.top + 0.3, unten = g.height * 0.797, h = unten - oben;
      rahmen = Rect.fromLTRB(1.2, oben, g.width - 1.2, oben + h * 0.62);
      brett = Rect.fromLTRB(1.2, rahmen.bottom + 0.9, g.width - 1.2, unten);
    } else {
      final oben = math.max(11.2, frei.top - 4), unten = g.height * 0.8, rechts = g.width - (g.width > 118 ? 11 : 6);
      rahmen = Rect.fromLTRB(2, oben, 2 + (rechts - 2) * 0.57, unten);
      brett = Rect.fromLTRB(rahmen.right + 1.2, oben, rechts, unten);
    }
    bild = rahmen.deflate(1.7);
    k = math.min(bild.width / 54, bild.height / 42);
    final reihen = n > 5 || !hoch ? 2 : (n > 4 ? 2 : 1), je = (n / reihen).ceil();
    for (var i = 0; i < n; i++) {
      final z = i ~/ je, inReihe = z == reihen - 1 ? n - je * z : je, b = brett.width / inReihe, h = brett.height / reihen;
      plaetze.add(Rect.fromLTWH(brett.left + (i - je * z) * b, brett.top + z * h, b, h));
    }
  }

  static const teil = 0.6;

  final Size g;
  final bool hoch;
  late final Rect rahmen, bild, brett;

  /// Das Bild ist innen 54 breit und 42 hoch, die Mitte ist null.
  late final double k;
  final plaetze = <Rect>[];

  Offset innen(Offset p) => (p - bild.center) / k;
  Offset aussen(Offset p) => bild.center + p * k;
  double get dingGross => math.min(plaetze.first.width * 0.8, plaetze.first.height * 0.72);

  /// Wie weit man im Bild ziehen muss, bis es sitzt.
  double get weg => 11 * k;

  /// Hier greift man an, wenn das Ding im Bild liegt.
  static Offset griff(Notlage n) => switch (n) {
    Notlage.tee => const Offset(4, 13),
    Notlage.kerze => const Offset(9, -4),
    Notlage.socke => const Offset(-8, -14),
    Notlage.handschuh => const Offset(-4, 14),
    Notlage.stiefel => const Offset(-3, -10),
    Notlage.ohr => const Offset(15, 4),
    Notlage.ruecken => const Offset(3, 2),
    Notlage.nuss => const Offset(9, 8),
  };
}

class Probiermaler {
  Probiermaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
    });
    for (final d in s.dinge) {
      _dinge.add(rastere(Size.square(p.dingGross) * dichte, (c) {
        c
          ..scale(p.dingGross / 12 * dichte)
          ..translate(6, 6);
        ding(Stift(c, 60 + d.nr), d.id, 0);
      }));
    }
    for (final f in s.faelle) {
      _hinten[f.art] = rastere(p.bild.size * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(p.bild.width / 2, p.bild.height / 2)
          ..scale(p.k);
        _hintergrund(c, f.art);
      });
    }
  }

  final Probierplan p;
  final AusprobierenSpiel s;
  final double dichte;
  late final ui.Image grund;
  final _dinge = <ui.Image>[];
  final _hinten = <Notlage, ui.Image>{};

  void dispose() {
    for (final b in [grund, ..._dinge, ..._hinten.values]) {
      b.dispose();
    }
  }

  static const _haut = Color(0xFFEBC09A), _messing = Color(0xFFCFA452), _holz = Color(0xFFB07A46), _porzellan = Color(0xFFF6F1E6), _blau = Color(0xFF3E5F96), _leder = Color(0xFF8A5230);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void _voll(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  // ------------------------------------------------------------- Der Raum

  void _raum(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 1901);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.rahmen.center, alles.longestSide * 0.7, const [Color(0xFF35302E), Color(0xFF1B1817), Color(0xFF0B0A09)], const [0, 0.55, 1]));
    final q = Path()
      ..addRRect(RRect.fromRectAndRadius(p.rahmen, const Radius.circular(1.2)))
      ..addRRect(RRect.fromRectAndRadius(p.bild, const Radius.circular(0.6)))
      ..fillType = PathFillType.evenOdd;
    st.schatten(Path()..addRRect(RRect.fromRectAndRadius(p.rahmen, const Radius.circular(1.2))), h: 0.8);
    maleHolz(st, q, const Color(0xFF6B4428), h: 0);
    c.drawRRect(RRect.fromRectAndRadius(p.bild.inflate(0.25), const Radius.circular(0.7)), _z(_messing, 0.4));
    // Das Brett: Samt, und für jedes Ding eine Mulde.
    maleHolz(st, Path()..addRRect(RRect.fromRectAndRadius(p.brett, const Radius.circular(1.1))), const Color(0xFF6B4428), h: 0.8);
    final samt = p.brett.deflate(0.8);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(samt, const Radius.circular(0.7))), const Color(0xFF2F5A58), h: 0, glanz: 0.12);
    for (final r in p.plaetze) {
      final m = Rect.fromLTRB(r.left + 1.4, r.top + 1.3, r.right - 1.4, r.bottom - 1.2);
      c
        ..drawRRect(RRect.fromRectAndRadius(m, const Radius.circular(0.8)), Paint()..color = const Color(0x2E001410))
        ..drawRRect(RRect.fromRectAndRadius(m, const Radius.circular(0.8)), _z(const Color(0x40BFE4D8), 0.16));
    }
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(alles.center, alles.longestSide * 0.68, const [Color(0x00000000), Color(0x00000000), Color(0x80030202)], const [0, 0.62, 1]));
  }

  void _hintergrund(Canvas c, Notlage n) {
    final st = Stift(c, 1950 + n.index), r = Rect.fromCenter(center: Offset.zero, width: p.bild.width / p.k + 1, height: p.bild.height / p.k + 1);
    final (oben, unten) = switch (n) {
      Notlage.tee => (const Color(0xFFD9C6A0), const Color(0xFFB99A6A)),
      Notlage.kerze => (const Color(0xFF3A3550), const Color(0xFF231E30)),
      Notlage.socke => (const Color(0xFFBFD0C4), const Color(0xFF8FA99A)),
      Notlage.handschuh => (const Color(0xFFD6CBE0), const Color(0xFFA897B8)),
      Notlage.stiefel => (const Color(0xFFC9D6DE), const Color(0xFF93A9B6)),
      Notlage.ohr => (const Color(0xFFE6D2B8), const Color(0xFFC4A282)),
      Notlage.ruecken => (const Color(0xFFC6D6BE), const Color(0xFF93AC88)),
      Notlage.nuss => (const Color(0xFFDCC8B4), const Color(0xFFAE8C72)),
    };
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [oben, unten]));
    if (n != Notlage.kerze) {
      for (var i = 0; i < 17; i++) {
        final x = r.left + r.width * (i + 0.5) / 17;
        c.drawLine(Offset(x, r.top), Offset(x, r.bottom), _z(const Color(0x1AFFFFFF), r.width / 40));
      }
    }
    switch (n) {
      case Notlage.tee || Notlage.kerze || Notlage.handschuh || Notlage.nuss:
        maleHolz(st, Path()..addRect(Rect.fromLTRB(r.left, 16, r.right, r.bottom)), const Color(0xFF7A4E30), h: 0.4);
      case Notlage.stiefel:
        maleHolz(st, Path()..addRect(Rect.fromLTRB(r.left, 13, r.right, r.bottom)), const Color(0xFF8A6A4A), h: 0.2);
        c
          ..drawOval(const Rect.fromLTRB(-9, 15, 21, 20), Paint()..color = const Color(0x8C6A8EA6))
          ..drawOval(const Rect.fromLTRB(-5, 15.6, 10, 17.6), Paint()..color = const Color(0x59D8EAF4));
      case Notlage.socke:
        c.drawLine(Offset(r.left, -15.5), Offset(r.right, -14), _z(const Color(0xFFEFE6D0), 0.5));
      default:
        break;
    }
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset.zero, r.width * 0.62, const [Color(0x00000000), Color(0x00000000), Color(0x4D1A0E08)], const [0, 0.6, 1]));
  }

  // ------------------------------------------------------------ Die Dinge

  /// Ein Ding, zwölf groß, die Mitte ist null. [u] bewegt, was sich bewegen lässt.
  static void ding(Stift st, String id, double u) {
    final c = st.c;
    switch (id) {
      case 'tasse':
        st
          ..strang(Path()..moveTo(3.6, -1.6)..cubicTo(6.4, -2, 6.2, 2.4, 2.9, 2.2), _porzellan, 0.9)
          ..koerper(Path()..moveTo(-4.4, -2.6)..lineTo(4.2, -2.6)..cubicTo(4, 1.8, 2.8, 4, 1.4, 4.3)..lineTo(-1.6, 4.3)..cubicTo(-3, 4, -4.2, 1.8, -4.4, -2.6)..close(), _porzellan, h: 0.5)
          ..koerper(ovalPfad(const Offset(-0.1, -2.6), 8.6, 2), const Color(0xFFD9CDB4), h: 0)
          ..koerper(ovalPfad(const Offset(-0.1, -2.4), 7.6, 1.4), const Color(0xFF8A5A2C), h: 0)
          // Das kleine Dach: Es deckt die halbe Öffnung zu, bis auf einen Schlitz.
          ..koerper(Path()..moveTo(-4.4, -2.7)..cubicTo(-3.8, -4.9, 0.6, -4.9, 1, -2.9)..cubicTo(0, -2.3, -3, -1.9, -4.4, -2.7)..close(), const Color(0xFFFFFBF0), h: 0.3)
          ..koerper(ovalPfad(const Offset(-1.8, -2.9), 2.6, 0.5), const Color(0xFF6E4420), h: 0);
        for (final x in const [-2.4, 0.0, 2.2]) {
          for (var i = 0; i < 5; i++) {
            st.kreis(Offset(x, 1.1 + (x == 0 ? 0.4 : 0)) + Offset.fromDirection(i * 1.257, 0.62), 0.36, _blau);
          }
          st.kreis(Offset(x, 1.1 + (x == 0 ? 0.4 : 0)), 0.3, _messing);
        }
      case 'dochtschere':
        for (final v in const [-1.0, 1.0]) {
          c
            ..save()
            ..rotate(v * (0.34 - 0.26 * u));
          st
            ..metall(vieleck([Offset(v * -0.55, 0.6), Offset(v * 0.5, 0.4), Offset(v * 0.15, -5.4), Offset(v * -0.35, -5)]), const Color(0xFFD8C49A), h: 0.3)
            ..strang(Path()..moveTo(0, 0.6)..quadraticBezierTo(v * 0.4, 2, v * -0.6, 2.9), _messing, 0.8)
            ..linie(Path()..addOval(Rect.fromCenter(center: Offset(v * -1.3, 4.4), width: 2.6, height: 3)), _messing, 0.75);
          c.restore();
        }
        c
          ..save()
          ..rotate(0.34 - 0.26 * u);
        st
          ..metall(eckPfad(const Offset(1.3, -3.4), 2.4, 2.9, 0.3), _messing, h: 0.3)
          ..linie(Path()..addRect(Rect.fromCenter(center: const Offset(1.3, -3.4), width: 1.6, height: 2)), const Color(0x99704A14), 0.16);
        c.restore();
        st.metall(kreisPfad(Offset.zero, 0.6), const Color(0xFFF0DDB0), h: 0.2);
      case 'pilz':
        st
          ..koerper(Path()..moveTo(-1.1, 0)..lineTo(-0.8, 3.6)..quadraticBezierTo(-1.5, 5.3, 0, 5.4)..quadraticBezierTo(1.5, 5.3, 0.8, 3.6)..lineTo(1.1, 0)..close(), _holz, h: 0.4)
          ..koerper(Path()..moveTo(-4.8, 0.2)..cubicTo(-5, -6.4, 5, -6.4, 4.8, 0.2)..quadraticBezierTo(0, 1.6, -4.8, 0.2)..close(), const Color(0xFFC08A52), h: 0.5, glanz: 0.3);
        for (var i = 1; i < 4; i++) {
          st.linie(Path()..moveTo(-4.5 + i * 0.9, -0.2 - i * 0.6)..quadraticBezierTo(0, -4.6 + i * 1.3, 4.5 - i * 0.9, -0.2 - i * 0.6), const Color(0x40603414), 0.16);
        }
      case 'weiter':
        for (final v in const [-1.0, 1.0]) {
          c
            ..save()
            ..translate(0, 1)
            ..rotate(v * 0.17 * u);
          st.koerper(Path()..moveTo(0, 0.4)..lineTo(v * 0.95, 0.2)..quadraticBezierTo(v * 0.8, -3.4, v * 0.12, -6.4)..lineTo(0, -6.4)..close(), const Color(0xFFE6D8BC), h: 0.3);
          c.rotate(v * (0.3 - 0.42 * u));
          st.koerper(Path()..moveTo(0, -0.2)..lineTo(v * 1, 0)..quadraticBezierTo(v * 1.5, 2.6, v * 0.9, 4.8)..lineTo(v * 0.05, 4.6)..close(), const Color(0xFFD9C8A6), h: 0.3);
          c.restore();
        }
        st
          ..metall(kreisPfad(const Offset(0, 1), 0.8), const Color(0xFFB8BEC4), h: 0.2)
          ..linie(Path()..moveTo(-0.7, 2.6)..lineTo(0.7, 2.9)..lineTo(-0.7, 3.2)..lineTo(0.7, 3.5), const Color(0xFF8A9098), 0.24);
      case 'knecht':
        st
          ..koerper(eckPfad(const Offset(0, -1.6), 5.4, 1.3, 0.3), const Color(0xFF7A4E2C), h: 0.5)
          ..koerper(Path()..moveTo(-1.6, 5.6)..lineTo(1.6, 5.6)..lineTo(2.9, -3.2)..lineTo(2.7, -5.6)..lineTo(1.5, -5.6)..quadraticBezierTo(1.3, -2.6, 0, -2.4)..quadraticBezierTo(-1.3, -2.6, -1.5, -5.6)..lineTo(-2.7, -5.6)..lineTo(-2.9, -3.2)..close(), _holz, h: 0.4)
          ..kreis(const Offset(0, 4.4), 0.42, const Color(0xFF4A2A12));
        for (final x in const [-0.8, 0.5]) {
          st.linie(Path()..moveTo(x, 4)..quadraticBezierTo(x * 1.6, 1, x * 1.3, -1.6), const Color(0x4D5A3010), 0.16);
        }
      case 'rohr':
        st
          ..metall(Path()..moveTo(4.6, 3.4)..cubicTo(1.4, 5.6, -2.6, 3.4, -2.4, -0.4)..cubicTo(-2.3, -2, -3.4, -2.6, -5.4, -4.6)..lineTo(-0.2, -5.6)..cubicTo(-0.6, -3, 0.2, -1.6, 0, 0)..cubicTo(-0.2, 2.2, 1.8, 3.4, 4.2, 2.4)..close(), _messing, h: 0.5)
          ..metall(gedreht(ovalPfad(Offset.zero, 5.6, 1.7), -0.18, const Offset(-2.8, -5.1)), const Color(0xFFE8CC86), h: 0.2)
          ..koerper(gedreht(ovalPfad(Offset.zero, 4.5, 1), -0.18, const Offset(-2.8, -5.1)), const Color(0xFF4A3010), h: 0)
          ..koerper(kreisPfad(const Offset(4.6, 2.9), 0.8), const Color(0xFFF3E8D0), h: 0.2);
      case 'kratzer':
        st.strang(Path()..moveTo(3.6, 5.4)..quadraticBezierTo(0.6, 1, -2.2, -2.4), _holz, 0.9);
        for (var i = 0; i < 4; i++) {
          st.strang(Path()..moveTo(-2.6, -3)..quadraticBezierTo(-3.6 + i * 0.5, -4.4 - i * 0.16, -4.6 + i * 0.95, -4.2 - i * 0.5)..lineTo(-4.7 + i * 0.95, -3.4 - i * 0.5), const Color(0xFFE6D8BC), 0.62, h: 0.2);
        }
        st.koerper(gedreht(eckPfad(Offset.zero, 2.2, 1.7, 0.7), -0.7, const Offset(-2.6, -3)), const Color(0xFFE6D8BC), h: 0.2);
      default:
        // Der Nussknacker: zwei Arme, die sich um den Drehpunkt schließen.
        for (final v in const [-1.0, 1.0]) {
          c
            ..save()
            ..translate(0, -4.6)
            ..rotate(v * (-0.36 + 0.24 * u));
          st
            ..strang(Path()..moveTo(v * 0.4, 0.2)..quadraticBezierTo(v * 1.6, 2.4, v * 0.5, 5)..quadraticBezierTo(v * 0.1, 7.6, v * 0.7, 10), const Color(0xFFB9C0C8), 1)
            ..koerper(eckPfad(Offset(v * 0.75, 3.1), 0.7, 2.2, 0.3), const Color(0xFF7E8892), h: 0.1);
          c.restore();
        }
        st.metall(kreisPfad(const Offset(0, -4.6), 0.9), const Color(0xFFDDE2E8), h: 0.2);
    }
  }

  /// Ein Ding auf dem Brett oder am Finger.
  void lose(Canvas c, int i, Offset o, double gross, {double w = 0, double schatten = 0, double alpha = 1}) {
    if (schatten > 0) c.drawOval(Rect.fromCenter(center: o + Offset(schatten, gross * 0.4 + schatten), width: gross * 0.7, height: gross * 0.2), Paint()..color = const Color(0x40000000));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    _voll(c, _dinge[i], Rect.fromCenter(center: Offset.zero, width: gross, height: gross), alpha);
    c.restore();
  }

  void zettel(Canvas c, int i, String text, double da) {
    final r = p.plaetze[i], tp = TextPainter(text: TextSpan(text: text, style: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, height: 1, color: Color(0xFF2B2622), fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout();
    final k = math.min(0.062, (r.width - 3.4) / tp.width), b = Rect.fromCenter(center: Offset(r.center.dx, r.bottom - 2.3), width: tp.width * k + 1.4, height: tp.height * k + 0.7);
    c
      ..save()
      ..translate(b.center.dx, b.center.dy)
      ..rotate(-0.03)
      ..scale(1.5 - 0.5 * da)
      ..translate(-b.center.dx, -b.center.dy);
    Stift(c, 9).papier(Path()..addRect(b), const Color(0xFFF5EDDA), h: 0.3, fasern: 0);
    c
      ..translate(b.center.dx - tp.width * k / 2, b.center.dy - tp.height * k / 2)
      ..scale(k);
    tp.paint(c, Offset.zero);
    c.restore();
    tp.dispose();
  }

  // -------------------------------------------------------- Die Notlagen

  /// Das große Bild: [u] ist die Bewegung mit dem richtigen Ding, [froh] die Zeit danach, [unfug] die Zeit mit einem falschen.
  void notlage(Canvas c, Notlage n, {required double zeit, required bool da, required double u, double? froh, String? falsch, double unfug = 0}) {
    final st = Stift(c, 7);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.bild, const Radius.circular(0.6)));
    _voll(c, _hinten[n]!, p.bild);
    c
      ..translate(p.bild.center.dx, p.bild.center.dy)
      ..scale(p.k);
    final wackelt = falsch == null ? 0.0 : math.exp(-unfug * 1.4) * math.sin(unfug * 22);
    void werkzeug(Offset o, double gross, {double w = 0, double auf = 0, String? was}) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w)
        ..scale(gross / 12);
      ding(st, was ?? n.ding, auf);
      c.restore();
    }

    final f = froh ?? 0;
    switch (n) {
      case Notlage.tee:
        _tee(c, st, zeit, da, u, froh, falsch, wackelt, werkzeug);
      case Notlage.kerze:
        _kerze(c, st, zeit, da, u, froh, falsch, unfug, werkzeug);
      case Notlage.socke:
        _socke(c, st, zeit, da, u, froh, falsch, wackelt, werkzeug);
      case Notlage.handschuh:
        _handschuh(c, st, zeit, da, u, froh, wackelt, werkzeug);
      case Notlage.stiefel:
        _stiefel(c, st, zeit, da, u, froh, wackelt, werkzeug);
      case Notlage.ohr:
        _ohr(c, st, zeit, da, u, froh, wackelt, werkzeug);
      case Notlage.ruecken:
        _ruecken(c, st, zeit, da, u, froh, wackelt, werkzeug);
      case Notlage.nuss:
        _nuss(c, st, zeit, da, u, froh, wackelt, werkzeug);
    }
    // Etwas Falsches zappelt an Ort und Stelle.
    if (falsch != null) {
      final o = switch (n) {
        Notlage.tee => const Offset(1, 5),
        Notlage.kerze => const Offset(1, -7),
        Notlage.socke => const Offset(7, 5),
        Notlage.handschuh => const Offset(-3, -8),
        Notlage.stiefel => const Offset(4, 12),
        Notlage.ohr => const Offset(10, -2),
        Notlage.ruecken => const Offset(1, 0),
        Notlage.nuss => const Offset(-1, 9),
      };
      werkzeug(o + Offset(wackelt * 1.4, -1.6 * math.sin(math.min(1, unfug * 2.4) * math.pi)), 14, w: wackelt * 0.35, was: falsch);
    }
    if (froh != null) {
      for (var i = 0; i < 7; i++) {
        final t = (f * 0.7 + i / 7) % 1, a = Offset(-22 + i * 7.4 + 1.6 * math.sin(f * 3 + i), 14 - 34 * t);
        _stern(c, a, 0.9 * (1 - (2 * t - 1).abs()), const Color(0xFFFFF0B8));
      }
    }
    c.restore();
  }

  static void _stern(Canvas c, Offset o, double r, Color f) {
    final q = Path()..moveTo(o.dx, o.dy - r);
    for (var i = 1; i < 8; i++) {
      final a = Offset.fromDirection(-math.pi / 2 + i * math.pi / 4, i.isEven ? r : r * 0.34);
      q.lineTo(o.dx + a.dx, o.dy + a.dy);
    }
    c.drawPath(q..close(), Paint()..color = f);
  }

  static void _auge(Canvas c, Offset o, double r, {double zu = 0, double weit = 1, Offset blick = Offset.zero}) {
    if (zu > 0.6) {
      c.drawArc(Rect.fromCenter(center: o, width: r * 2, height: r * 1.3), 0.2, math.pi - 0.4, false, _z(const Color(0xFF3A2418), r * 0.34));
      return;
    }
    c
      ..drawOval(Rect.fromCenter(center: o, width: r * 1.9, height: r * 2.1 * weit * (1 - zu)), Paint()..color = const Color(0xFFFFFFFF))
      ..drawCircle(o + blick * (r * 0.4), r * 0.56, Paint()..color = const Color(0xFF2B1B14));
  }

  void _tee(Canvas c, Stift st, double zeit, bool da, double u, double? froh, String? falsch, double wackelt, void Function(Offset, double, {double w, double auf, String? was}) werkzeug) {
    // Schultern, Kragen, Kopf.
    st
      ..koerper(Path()..moveTo(-22, 40)..lineTo(-21, 22)..quadraticBezierTo(-19, 10, -7, 9)..lineTo(7, 9)..quadraticBezierTo(19, 10, 21, 22)..lineTo(22, 40)..close(), const Color(0xFF3F4A66), h: 0.6)
      ..koerper(vieleck(const [Offset(-6, 8), Offset(0, 14), Offset(6, 8), Offset(4, 5), Offset(-4, 5)]), _porzellan, h: 0.2)
      ..koerper(ovalPfad(const Offset(-10.6, -4), 3.4, 5), ton(_haut, -0.06), h: 0.2)
      ..koerper(ovalPfad(const Offset(10.6, -4), 3.4, 5), ton(_haut, -0.06), h: 0.2)
      ..koerper(Path()..addOval(const Rect.fromLTRB(-10.6, -18, 10.6, 9.4)), _haut, h: 0.6)
      ..koerper(Path()..moveTo(-10.8, -7)..cubicTo(-12.4, -21, 12.4, -21, 10.8, -7)..cubicTo(9.6, -14.6, 3, -15.4, -1, -15)..cubicTo(-6, -14.6, -9.6, -12, -10.8, -7)..close(), const Color(0xFF6E5138), h: 0.2);
    final zu = froh != null ? 1.0 : (u > 0.7 ? 0.8 : 0.0), schreck = falsch != null ? 1.3 : 1.0;
    for (final v in const [-1.0, 1.0]) {
      _auge(c, Offset(v * 4.1, -5.4), 1.3, zu: zu, weit: schreck, blick: Offset(0, 0.9));
      c.drawLine(Offset(v * 2.4, -8.8 - (schreck - 1) * 4), Offset(v * 5.8, -8.2 - (schreck - 1) * 6 + (froh != null ? -0.8 : 0)), _z(const Color(0xFF5A4029), 1));
      st.hauch(Offset(v * 6.2, -0.6), 2.6, const Color(0x55D9705A));
    }
    // Die Tasse: erst eine gewöhnliche, dann die mit dem Dach. Sie steigt bis zum Mund.
    final o = Offset(1, 16.4 - 9.6 * Curves.easeInOut.transform(u.clamp(0.0, 1.0)));
    final richtig = da && falsch == null;
    if (!richtig) {
      st
        ..koerper(ovalPfad(const Offset(1, 19.6), 13, 2.6), _porzellan, h: 0.4)
        ..koerper(Path()..moveTo(-4.4, 13.4)..lineTo(6.4, 13.4)..cubicTo(6, 17.6, 4, 19.4, 3, 19.4)..lineTo(-1, 19.4)..cubicTo(-2, 19.4, -4, 17.6, -4.4, 13.4)..close(), _porzellan, h: 0.4)
        ..koerper(ovalPfad(const Offset(1, 13.4), 10.8, 2.4), const Color(0xFF8A5A2C), h: 0);
    }
    if (froh != null || u > 0.86) c.drawArc(const Rect.fromLTRB(-3, 1.6, 3.4, 5.6), 0.3, math.pi - 0.6, false, _z(const Color(0xFF8A3E34), 0.7));
    // Der Schnurrbart, prächtig. Nass hängt er, trocken zwirbelt er sich.
    final trocken = froh != null ? math.min(1.0, froh * 2) : (richtig ? 0.4 : 0.0), kurz = falsch == 'dochtschere';
    const haar = Color(0xFF6E5138);
    for (final v in const [-1.0, 1.0]) {
      final l = kurz && v > 0 ? 0.42 : 1.0, spitze = Offset(v * 12.6 * l, 3.6 - 6.4 * trocken + (falsch == 'weiter' ? -5 : 0) + wackelt * 0.6);
      st.koerper(Path()..moveTo(0, 0)..cubicTo(v * 2, -1.8, v * 6 * l, -1.6, v * 8.6 * l, 1.6)..quadraticBezierTo(v * 11 * l, 3, spitze.dx, spitze.dy)..cubicTo(v * 11.6 * l, 6, v * 5 * l, 5.8, 0, 2.6)..close(), haar, h: 0.3);
      for (var i = 1; i < 4; i++) {
        st.linie(Path()..moveTo(v * 0.6, 0.4 + i * 0.5)..quadraticBezierTo(v * 5 * l, 0.4 + i * 0.9, v * 9.4 * l, 2.4 + i * 0.6), const Color(0x59301C0C), 0.18);
      }
      if (trocken < 0.3 && !kurz) {
        final t = (zeit * 0.7 + (v > 0 ? 0.45 : 0)) % 1;
        if (t > 0.2) c.drawOval(Rect.fromCenter(center: spitze + Offset(0, 1 + 9 * (t - 0.2) * (t - 0.2)), width: 0.8, height: 1.2), Paint()..color = const Color(0xCC8A5A2C));
      }
    }
    st.koerper(ovalPfad(const Offset(0, -1.4), 3.8, 3.4), ton(_haut, -0.05), h: 0.2);
    if (richtig) werkzeug(froh == null ? o : const Offset(1, 6.8), 15, w: -0.14 * u);
  }

  void _kerze(Canvas c, Stift st, double zeit, bool da, double u, double? froh, String? falsch, double unfug, void Function(Offset, double, {double w, double auf, String? was}) werkzeug) {
    final aus = falsch == 'tasse' ? 1.0 : 0.0, gut = froh != null, zuckt = gut ? 0.12 : 1.0;
    final docht = gut ? const Offset(0.3, -4.6) : const Offset(3.6, -8.6), flamme = Offset(docht.dx, docht.dy), gross = (gut ? 0.8 : 1.25 + 0.2 * math.sin(zeit * 11)) * (1 - aus);
    final schein = 25.0 + 3 * math.sin(zeit * 9) * zuckt;
    if (aus == 0) c.drawCircle(flamme, schein, Paint()..shader = ui.Gradient.radial(flamme, schein, const [Color(0x99FFC86A), Color(0x40FF9E3A), Color(0x00FF9E3A)], const [0, 0.45, 1]));
    // Leuchter und Kerze.
    st
      ..metall(ovalPfad(const Offset(0, 17.6), 21, 4.4), _messing, h: 0.7)
      ..linie(Path()..addOval(const Rect.fromLTRB(9.4, 12.6, 15.4, 18)), _messing, 1.1)
      ..metall(eckPfad(const Offset(0, 15), 9, 4, 0.8), _messing, h: 0.3)
      ..koerper(Path()..moveTo(-3.6, 14)..lineTo(-3.6, -2)..quadraticBezierTo(-2, -3.4, 0, -2.4)..quadraticBezierTo(2.4, -1.4, 3.6, -2.6)..lineTo(3.6, 14)..close(), const Color(0xFFF7EBCF), h: 0.4)
      ..koerper(Path()..moveTo(3.4, -2.2)..quadraticBezierTo(5, 1, 4.2, 5)..quadraticBezierTo(3.6, 6.4, 3, 5)..close(), const Color(0xFFFBF3DE), h: 0.2)
      ..linie(gut ? (Path()..moveTo(0, -2.2)..lineTo(0.3, -4.4)) : (Path()..moveTo(0, -2.2)..cubicTo(-0.6, -5.6, 1.4, -9.6, 3.6, -8.4)..cubicTo(4.8, -7.6, 4, -6.4, 3.2, -6.8)), const Color(0xFF241A14), 0.7);
    if (gross > 0) {
      Path fl(double b, double h) => Path()..moveTo(flamme.dx, flamme.dy + 0.8)..cubicTo(flamme.dx - b, flamme.dy - h * 0.2, flamme.dx - b * 0.5, flamme.dy - h * 0.6, flamme.dx + math.sin(zeit * 8) * zuckt * 1.4, flamme.dy - h)..cubicTo(flamme.dx + b * 0.6, flamme.dy - h * 0.5, flamme.dx + b, flamme.dy - h * 0.2, flamme.dx, flamme.dy + 0.8)..close();
      c
        ..drawPath(fl(2.6 * gross, 8.4 * gross), Paint()..color = const Color(0xF2FFB23E))
        ..drawPath(fl(1.4 * gross, 5 * gross), Paint()..color = const Color(0xFFFFF0B4));
    } else {
      for (var i = 0; i < 3; i++) {
        final t = (unfug * 0.5 + i / 3) % 1;
        c.drawCircle(docht + Offset(math.sin(t * 6 + i) * 1.2, -t * 9), 0.5 + t, _z(Color.fromRGBO(200, 200, 215, 0.5 * (1 - t)), 0.3));
      }
    }
    if (da && falsch == null && !gut) werkzeug(const Offset(9.4, -4.4), 15, w: -0.95, auf: u);
    if (gut) {
      final t = math.min(1.0, froh * 1.2);
      c.save();
      werkzeug(Offset(9.4 + 6 * t, -4.4 + 8 * t), 15, w: -0.95 + 0.6 * t, auf: 1);
      c.restore();
    }
  }

  void _socke(Canvas c, Stift st, double zeit, bool da, double u, double? froh, String? falsch, double wackelt, void Function(Offset, double, {double w, double auf, String? was}) werkzeug) {
    c
      ..save()
      ..translate(0, -15)
      ..rotate(0.03 * math.sin(zeit * 1.4) + 0.05 * wackelt)
      ..translate(0, 15);
    final socke = Path()
      ..moveTo(-12, -15)
      ..lineTo(1, -15)
      ..lineTo(2.4, -2)
      ..cubicTo(10, -1, 19, 5, 18, 11)
      ..cubicTo(17, 16, 9, 15, 4, 12)
      ..cubicTo(-2, 9, -9, 8, -11, 2)
      ..close();
    const wolle = Color(0xFFC9803E), streif = Color(0xFF4F7F86);
    // Der Pilz verschwindet von oben im Socken.
    final richtig = da && falsch == null, tief = Curves.easeInOut.transform(u.clamp(0.0, 1.0));
    final pilz = Offset.lerp(const Offset(-6, -20), const Offset(-3.6, 1.4), tief)!;
    if (richtig) werkzeug(pilz, 15, w: math.pi * (0.96 - 0.12 * tief));
    st.koerper(socke, wolle, h: 0.8);
    c
      ..save()
      ..clipPath(socke);
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(-14, -10.5 + i * 5), Offset(8, -10 + i * 5.6), _z(streif, 1.6));
    }
    c.drawOval(const Rect.fromLTRB(12, 2, 22, 18), Paint()..color = streif);
    for (var y = -15; y < 17; y++) {
      for (var x = -13; x < 20; x += 2) {
        c.drawLine(Offset(x + (y.isEven ? 0 : 1), y.toDouble()), Offset(x + (y.isEven ? 0.7 : 1.7), y + 0.7), _z(const Color(0x2E3A1C08), 0.22));
      }
    }
    if (richtig && tief > 0.5) c.drawOval(Rect.fromCenter(center: const Offset(-4, 2.6), width: 12.4, height: 10), Paint()..shader = ui.Gradient.radial(const Offset(-5.4, 0.6), 8, const [Color(0x59FFE0B0), Color(0x00FFE0B0), Color(0x40301400)], const [0, 0.6, 1]));
    c.restore();
    st.koerper(eckPfad(const Offset(-5.5, -14.6), 14, 3, 0.8), streif, h: 0.3);
    // Das Loch an der Ferse. Erst schaut die Wand durch, dann glattes Holz, dann wird es zugestopft.
    final gross = falsch == 'dochtschere' ? 1.7 : 1.0, loch = Path();
    for (var i = 0; i <= 12; i++) {
      final a = Offset.fromDirection(i * math.pi / 6, (3.1 + (i.isEven ? 0.4 : -0.3)) * gross);
      i == 0 ? loch.moveTo(-4 + a.dx, 3 + a.dy * 0.9) : loch.lineTo(-4 + a.dx, 3 + a.dy * 0.9);
    }
    c
      ..drawPath(loch, Paint()..color = richtig && tief > 0.82 ? const Color(0xFFC08A52) : const Color(0xFF93AC9C))
      ..drawPath(loch, _z(const Color(0xFF8A5222), 0.5));
    for (var i = 0; i < 5; i++) {
      final a = Offset.fromDirection(i * 1.3 + 0.4, 3.2 * gross);
      c.drawLine(const Offset(-4, 3) + Offset(a.dx, a.dy * 0.9), const Offset(-4, 3) + Offset(a.dx * 0.62, a.dy * 0.5 + 0.5), _z(wolle, 0.4));
    }
    if (froh != null) {
      c
        ..save()
        ..clipPath(loch);
      final t = math.min(1.0, froh / 1.5);
      for (var i = 0; i < 9; i++) {
        final q = (t * 2 * 9 - i).clamp(0.0, 1.0), q2 = ((t * 2 - 1) * 9 - i).clamp(0.0, 1.0);
        if (q > 0) c.drawLine(Offset(-8, -0.6 + i * 0.86), Offset(-8 + 8 * q, -0.6 + i * 0.86), _z(const Color(0xFFE6B06A), 0.6));
        if (q2 > 0) c.drawLine(Offset(-7.6 + i * 0.86, -1), Offset(-7.6 + i * 0.86, -1 + 8 * q2), _z(const Color(0xFFD9984E), 0.44));
      }
      c.restore();
    }
    for (final x in const [-11.0, 0.0]) {
      st.koerper(eckPfad(Offset(x, -16), 1.3, 4, 0.3), const Color(0xFFD9B27A), h: 0.2);
    }
    c.restore();
  }

  void _handschuh(Canvas c, Stift st, double zeit, bool da, double u, double? froh, double wackelt, void Function(Offset, double, {double w, double auf, String? was}) werkzeug) {
    // Rechts wartet eine große Hand. Am Ende schlüpft sie hinein.
    final rein = froh == null ? 0.0 : Curves.easeInOut.transform(((froh - 0.5) / 0.9).clamp(0.0, 1.0));
    void hand(Offset o) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.05 * math.sin(zeit * 2.2) * (1 - rein));
      st.koerper(eckPfad(const Offset(0, 9), 9.6, 9, 1), const Color(0xFF5E6B8A), h: 0.3);
      for (final (x, h, w) in const <(double, double, double)>[(-3.9, 7.4, -0.12), (-1.3, 9, -0.03), (1.4, 8.4, 0.05), (4, 6.4, 0.14)]) {
        c
          ..save()
          ..translate(x, -3)
          ..rotate(w);
        st.koerper(eckPfad(Offset(0, -h / 2 + 1), 2.7, h, 1.3), _haut, h: 0.2);
        c.restore();
      }
      st
        ..koerper(gedreht(eckPfad(const Offset(0, -2.6), 2.8, 7.4, 1.4), -0.9, const Offset(-4, 2.4)), _haut, h: 0.2)
        ..koerper(eckPfad(const Offset(0, 0.8), 11, 9, 2.6), _haut, h: 0);
      c.restore();
    }

    c.save();
    if (rein > 0.5) c.clipRect(const Rect.fromLTRB(-40, 13.6, 40, 40));
    hand(Offset.lerp(const Offset(15, 7), const Offset(-4, 9), rein)!);
    c.restore();
    // Der Handschuh, viel zu schmal. Geweitet passt er.
    final weit = froh != null ? 1.0 : 0.0, b = 0.66 + 0.34 * weit;
    c
      ..save()
      ..translate(-4 + wackelt * 0.6, 4)
      ..scale(b, 1);
    for (final (i, (x, h, w)) in const <(double, double, double)>[(-4.6, 9.4, -0.14), (-1.6, 11.4, -0.04), (1.5, 10.8, 0.05), (4.5, 8.6, 0.16)].indexed) {
      final dick = 2.5 + (i == 1 && da ? 1.7 * u : 0.0);
      c
        ..save()
        ..translate(x, -4)
        ..rotate(w);
      st
        ..koerper(eckPfad(Offset(0, -h / 2 + 1), dick, h, dick * 0.48), _leder, h: 0.3)
        ..linie(Path()..moveTo(0, -h + 2.6)..lineTo(0, -1), const Color(0x59401C08), 0.2);
      c.restore();
    }
    st
      ..koerper(gedreht(eckPfad(const Offset(0, -3), 2.6, 8.4, 1.3), -0.86, const Offset(-5, 2)), _leder, h: 0.3)
      ..koerper(Path()..moveTo(-6.2, -5)..lineTo(6.2, -5)..quadraticBezierTo(6.6, 2, 5, 6)..lineTo(5.6, 11)..lineTo(-5.6, 11)..lineTo(-5, 6)..quadraticBezierTo(-6.6, 2, -6.2, -5)..close(), _leder, h: 0.3);
    for (final x in const [-2.4, 0.0, 2.4]) {
      st.linie(Path()..moveTo(x, -3.4)..lineTo(x * 0.9, 1.4), const Color(0x66401C08), 0.24);
    }
    st
      ..koerper(eckPfad(const Offset(0, 10.4), 11.6, 2, 0.6), ton(_leder, -0.12), h: 0.2)
      ..kreis(const Offset(0, 7.4), 0.7, _messing);
    c.restore();
    // Die Zange steckt von unten im Mittelfinger.
    if (da && froh == null) {
      c
        ..save()
        ..clipRect(const Rect.fromLTRB(-30, 13.4, 30, 40));
      werkzeug(const Offset(-5, 12), 22, auf: u);
      c.restore();
      for (final v in const [-1.0, 1.0]) {
        c.drawLine(Offset(-5.4 + v * (0.5 + 1.1 * u), -10), Offset(-5 + v * 0.8, 12), _z(const Color(0x4DFFE6C0), 0.6));
      }
    }
  }

  void _stiefel(Canvas c, Stift st, double zeit, bool da, double u, double? froh, double wackelt, void Function(Offset, double, {double w, double auf, String? was}) werkzeug) {
    final hinaus = froh == null ? 0.0 : Curves.easeOutBack.transform((froh * 2.2).clamp(0.0, 1.0)), raus = froh != null ? 1.0 : Curves.easeIn.transform(u.clamp(0.0, 1.0)), hoch = 13.0 * raus + 8.6 * hinaus, x = -3.0 + wackelt * 0.5;
    final zeh = froh == null ? 0.0 : math.sin(froh * 12) * math.exp(-froh);
    // Das Bein mit dem Ringelsocken.
    // Was noch im Stiefel steckt, sieht man nicht.
    c
      ..save()
      ..clipRect(const Rect.fromLTRB(-40, -40, 40, -4.6))
      ..translate(x - 1.6 * hinaus, -hoch)
      ..rotate(-0.1 * hinaus);
    st.koerper(Path()..moveTo(-3.6, -6)..lineTo(3.6, -6)..lineTo(3.4, 9)..cubicTo(6, 9.6, 11, 10.4, 11 + zeh * 0.4, 13)..cubicTo(11, 14.6, 6, 14.4, 2, 14.2)..cubicTo(-2, 14.2, -4, 13, -3.8, 9)..close(), const Color(0xFFE6D9B8), h: 0.4);
    c
      ..save()
      ..clipPath(Path()..moveTo(-3.6, -6)..lineTo(3.6, -6)..lineTo(3.4, 9)..cubicTo(6, 9.6, 11, 10.4, 11, 13)..cubicTo(11, 14.6, 6, 14.4, 2, 14.2)..cubicTo(-2, 14.2, -4, 13, -3.8, 9)..close());
    for (var i = 0; i < 9; i++) {
      c.drawLine(Offset(-5, -5 + i * 2.6), Offset(12, -5 + i * 2.6 + (i > 5 ? 1.2 : 0)), _z(const Color(0xFF4F7F86), 1));
    }
    c.restore();
    st.koerper(Path()..moveTo(-6.4, -26)..lineTo(6.4, -26)..lineTo(5.4, -4)..quadraticBezierTo(0, -2.6, -5.4, -4)..close(), const Color(0xFF5E5A6E), h: 0.5);
    c.restore();
    // Das Brett liegt unter der Ferse.
    if (da) {
      st
        ..koerper(vieleck(const [Offset(-23, 18.4), Offset(-7, 13.2), Offset(-6, 14.8), Offset(-22, 20)]), _holz, h: 0.4)
        ..koerper(vieleck(const [Offset(-14.6, 16.4), Offset(-12, 15.6), Offset(-12, 18.6), Offset(-14.2, 18.8)]), const Color(0xFF7A4E2C), h: 0.2)
        ..koerper(Path()..moveTo(-12.6, 14.6)..lineTo(-7.4, 13)..lineTo(-7.6, 10.6)..lineTo(-9, 10.8)..close(), _holz, h: 0.2);
    }
    // Der Stiefel. Innen ist er dunkel, außen nass.
    st.koerper(ovalPfad(Offset(x, -5), 12, 3), const Color(0xFF24180F), h: 0);
    c
      ..save()
      ..clipRect(const Rect.fromLTRB(-40, -5, 40, 40));
    st.koerper(Path()..moveTo(x - 6, -5)..quadraticBezierTo(x, -3.2, x + 6, -5)..lineTo(x + 5.4, 6.4)..cubicTo(x + 10, 7.4, x + 17, 9, x + 17.4, 14)..lineTo(x + 17.4, 15.6)..lineTo(x - 5.6, 15.6)..cubicTo(x - 6.8, 11, x - 5.4, 6, x - 6, -5)..close(), const Color(0xFF4A3222), h: 0.6);
    st
      ..koerper(Path()..moveTo(x - 6, 15)..lineTo(x + 17.6, 15)..lineTo(x + 17.6, 16.6)..lineTo(x + 3, 16.6)..lineTo(x + 2, 15.8)..lineTo(x, 17)..lineTo(x - 6, 17)..close(), const Color(0xFF2A1C12), h: 0.2)
      ..linie(Path()..moveTo(x + 5.2, 6.4)..quadraticBezierTo(x + 1, 8, x - 1, 7), const Color(0x73201008), 0.4)
      ..linie(Path()..moveTo(x + 4, 2)..lineTo(x + 3.6, -3), const Color(0x59FFE0C0), 0.6);
    c.restore();
    c.drawArc(Rect.fromCenter(center: Offset(x, -5), width: 12, height: 3), 0, math.pi, false, _z(const Color(0xFF6A4A32), 0.7));
    // Tropfen, solange der Fuß noch drinsteckt.
    if (froh == null) {
      for (var i = 0; i < 3; i++) {
        final t = (zeit * 0.6 + i * 0.37) % 1;
        c.drawOval(Rect.fromCenter(center: Offset(x + 13 - i * 8, 10 + 7 * t * t), width: 0.7, height: 1.1), Paint()..color = const Color(0xB38AB4CC));
      }
    }
  }

  void _ohr(Canvas c, Stift st, double zeit, bool da, double u, double? froh, double wackelt, void Function(Offset, double, {double w, double auf, String? was}) werkzeug) {
    final hoert = froh != null ? 1.0 : u;
    st
      ..koerper(Path()..moveTo(-25, 40)..lineTo(-24, 22)..quadraticBezierTo(-20, 11, -8, 10)..lineTo(6, 10)..quadraticBezierTo(16, 12, 18, 22)..lineTo(19, 40)..close(), const Color(0xFF7A5C8E), h: 0.5)
      ..koerper(ovalPfad(const Offset(-3, -9), 27, 22), const Color(0xFFE4E0DC), h: 0.4)
      ..koerper(kreisPfad(const Offset(2, -19), 4.4), const Color(0xFFD8D3CE), h: 0.3)
      ..koerper(Path()..addOval(const Rect.fromLTRB(-15, -16, 8, 11)), _haut, h: 0.4)
      ..koerper(Path()..moveTo(-15, -7)..cubicTo(-14, -17, 4, -20, 8.6, -7)..cubicTo(4, -13, -6, -14.6, -15, -7)..close(), const Color(0xFFEEEAE6), h: 0.2)
      ..koerper(ovalPfad(const Offset(8.4, -2.4), 5.6, 8), ton(_haut, -0.04), h: 0.3)
      ..linie(Path()..moveTo(7.6, 0.4)..cubicTo(6, -3, 8, -5.6, 9.8, -4.4), const Color(0x99904E30), 0.5);
    _auge(c, const Offset(-9.6, -3.6), 1.3, zu: froh != null ? 1 : 0, blick: Offset(1, 0.2 * math.sin(zeit)));
    _auge(c, const Offset(-2.2, -3.6), 1.3, zu: froh != null ? 1 : 0, blick: Offset(1, 0.2 * math.sin(zeit)));
    for (final x in const [-9.6, -2.2]) {
      c.drawCircle(Offset(x, -3.6), 2.9, _z(const Color(0xFF6A5A4A), 0.5));
    }
    c.drawLine(const Offset(-6.7, -3.8), const Offset(-5.1, -3.8), _z(const Color(0xFF6A5A4A), 0.5));
    st
      ..koerper(ovalPfad(const Offset(-6.6, 0.6), 3, 3.4), ton(_haut, -0.05), h: 0.2)
      ..hauch(const Offset(-10.6, 2.4), 2.6, const Color(0x59D9705A))
      ..hauch(const Offset(-0.6, 2.4), 2.6, const Color(0x59D9705A));
    c.drawArc(Rect.fromCenter(center: const Offset(-6, 5), width: 6, height: 1 + 4 * hoert), 0.1, math.pi - 0.2, false, _z(const Color(0xFF8A3E34), 0.7));
    // Was man ihr zuruft, kommt klein an. Mit dem Rohr wird es groß.
    for (var i = 0; i < 4; i++) {
      final t = (zeit * 0.4 + i / 4) % 1, o = Offset(25 - 11 * t, -11 + i * 1.6 + math.sin(t * 7 + i) * 1.4), g = 0.6 + 1.1 * hoert;
      _note(c, o, g, Color.fromRGBO(70, 50, 90, (1 - t) * (0.35 + 0.65 * hoert)));
    }
    if (da) {
      c
        ..save()
        ..translate(16, -4)
        ..scale(-1, 1);
      werkzeug(Offset.zero, 16, w: -0.2 + 0.03 * math.sin(zeit * 9) * hoert);
      c.restore();
    }
  }

  static void _note(Canvas c, Offset o, double g, Color f) => c
    ..drawOval(Rect.fromCenter(center: o, width: 1.5 * g, height: 1.1 * g), Paint()..color = f)
    ..drawLine(o + Offset(0.68 * g, 0), o + Offset(0.68 * g, -3.2 * g), _z(f, 0.28 * g))
    ..drawLine(o + Offset(0.68 * g, -3.2 * g), o + Offset(1.6 * g, -2.4 * g), _z(f, 0.3 * g));

  void _ruecken(Canvas c, Stift st, double zeit, bool da, double u, double? froh, double wackelt, void Function(Offset, double, {double w, double auf, String? was}) werkzeug) {
    final juckt = froh != null ? 0.0 : 1 - u, zuckt = juckt * 0.5 * math.sin(zeit * 13);
    c
      ..save()
      ..translate(zuckt, 0);
    st
      ..koerper(Path()..moveTo(-22, 40)..lineTo(-22, 22)..cubicTo(-23, 4, -20, -5, -7, -7)..lineTo(7, -7)..cubicTo(20, -5, 23, 4, 22, 22)..lineTo(22, 40)..close(), const Color(0xFF6E86A8), h: 0.6)
      ..koerper(eckPfad(const Offset(0, -8), 8, 5, 1.6), _haut, h: 0.2)
      ..koerper(kreisPfad(const Offset(0, -15), 7.4), const Color(0xFF8A5E3A), h: 0.4)
      ..koerper(ovalPfad(const Offset(-7.6, -14), 2.4, 3.6), _haut, h: 0.2)
      ..koerper(ovalPfad(const Offset(7.6, -14), 2.4, 3.6), _haut, h: 0.2);
    // Ein Wirbel im Haar, wie ihn jeder am Hinterkopf hat.
    for (var i = 0; i < 9; i++) {
      final a = Offset.fromDirection(i * 0.7, 1), b = Offset.fromDirection(i * 0.7 + 0.8, 5.6);
      st.linie(Path()..moveTo(a.dx, -16 + a.dy)..quadraticBezierTo(a.dx * 3.4, -16 + a.dy * 3.4, b.dx, -15.4 + b.dy), const Color(0x4D3A2010), 0.4);
    }
    for (var i = 0; i < 12; i++) {
      c.drawLine(Offset(-20 + i * 3.6, -2), Offset(-20.4 + i * 3.7, 40), _z(const Color(0x261A2A40), 0.4));
    }
    // Der Arm kommt nicht hin.
    if (froh == null) {
      st.koerper(Path()..moveTo(-21, 0)..cubicTo(-19, -9, -11, -10, -7, -3)..lineTo(-10, -1)..cubicTo(-12, -5, -15, -4, -15.4, 3)..close(), const Color(0xFF5E7698), h: 0.4);
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(-7.6 + i * 0.9, -2.6), Offset(-6.4 + i * 1.2 + 0.4 * math.sin(zeit * 9 + i), 0.8 - i * 0.3), _z(_haut, 1.2));
      }
    }
    // Hier juckt es.
    for (var i = 0; i < 3; i++) {
      final r = 2.0 + i * 1.7 + 0.4 * math.sin(zeit * 8 + i);
      c.drawArc(Rect.fromCircle(center: const Offset(3, 6), radius: r), zeit * (i.isEven ? 1.6 : -1.3), 4.2, false, _z(Color.fromRGBO(244, 196, 110, 0.9 * juckt), 0.6));
    }
    c.restore();
    if (da) werkzeug(froh == null ? Offset(9, 13 + 2.6 * math.sin(u * 34)) : const Offset(12, 15), 20, w: 0.12);
    if (froh != null) {
      for (var i = 0; i < 3; i++) {
        final t = (froh * 0.6 + i / 3) % 1;
        _herz(c, Offset(-4 + i * 5, -20 - 4 * t), 1.3 * (1 - t), const Color(0xFFE79AA6));
      }
    }
  }

  static void _herz(Canvas c, Offset o, double r, Color f) => c.drawPath(Path()..moveTo(o.dx, o.dy + r)..cubicTo(o.dx - r * 1.8, o.dy - r * 0.2, o.dx - r * 0.8, o.dy - r * 1.4, o.dx, o.dy - r * 0.4)..cubicTo(o.dx + r * 0.8, o.dy - r * 1.4, o.dx + r * 1.8, o.dy - r * 0.2, o.dx, o.dy + r)..close(), Paint()..color = f);

  void _nuss(Canvas c, Stift st, double zeit, bool da, double u, double? froh, double wackelt, void Function(Offset, double, {double w, double auf, String? was}) werkzeug) {
    // Ein Teller Walnüsse, dahinter ein Eichhörnchen, das schon wartet.
    st
      ..koerper(Path()..moveTo(12, 16)..cubicTo(26, 12, 25, -12, 15, -13)..cubicTo(21, -5, 15, 2, 9, 9)..close(), const Color(0xFFB0683A), h: 0.5)
      ..koerper(Path()..moveTo(3, 17)..cubicTo(1, 6, 5, 1, 9, 1)..cubicTo(14, 2, 15, 10, 13, 17)..close(), const Color(0xFFC07A46), h: 0.4)
      ..koerper(ovalPfad(const Offset(8, 11), 5.6, 9), const Color(0xFFF0DCC0), h: 0)
      ..koerper(vieleck(const [Offset(3.4, -7), Offset(3, -12), Offset(6, -8.4)]), const Color(0xFFC07A46), h: 0.2)
      ..koerper(vieleck(const [Offset(9.6, -8.4), Offset(12.4, -12), Offset(12.4, -7)]), const Color(0xFFC07A46), h: 0.2)
      ..koerper(ovalPfad(const Offset(7.6, -3.4), 11, 10), const Color(0xFFC07A46), h: 0.4)
      ..koerper(ovalPfad(const Offset(6, -1), 5.4, 4), const Color(0xFFF0DCC0), h: 0)
      ..kreis(const Offset(5, -2.2), 0.7, const Color(0xFF3A2418));
    _auge(c, const Offset(3.8, -4.8), 1.2, zu: froh != null ? 1 : 0, blick: Offset(-0.9, 0.9));
    _auge(c, const Offset(10, -4.8), 1.2, zu: froh != null ? 1 : 0, blick: Offset(-0.9, 0.9));
    st.koerper(ovalPfad(const Offset(-5, 17), 29, 5), _porzellan, h: 0.6);
    void nuss(Offset o, double r, {bool halb = false}) {
      st
        ..koerper(halb ? (Path()..addArc(Rect.fromCircle(center: o, radius: r), 0, math.pi)..close()) : kreisPfad(o, r), const Color(0xFFB98A54), h: 0.3)
        ..linie(Path()..moveTo(o.dx - r * 0.6, o.dy + r * 0.3)..quadraticBezierTo(o.dx, o.dy + r * 0.7, o.dx + r * 0.6, o.dy + r * 0.2), const Color(0x80603A14), 0.3);
      if (!halb) st.linie(Path()..moveTo(o.dx, o.dy - r)..quadraticBezierTo(o.dx + r * 0.5, o.dy, o.dx, o.dy + r), const Color(0x99603A14), 0.36);
    }

    nuss(const Offset(-14, 14.6), 2.6);
    nuss(const Offset(-10, 15.8), 2.4);
    final o = Offset(-3 + wackelt * 1.2, 12 - wackelt.abs());
    if (froh != null) {
      final t = Curves.easeOut.transform(math.min(1, froh * 2));
      nuss(o + Offset(-4 * t, 3), 3.2, halb: true);
      nuss(o + Offset(4 * t, 3), 3.2, halb: true);
      final kern = Offset.lerp(o, const Offset(5, 1.4), Curves.easeInOut.transform(((froh - 0.6) / 0.7).clamp(0.0, 1.0)))!;
      if (froh < 1.5) st.koerper(Path.from(ovalPfad(kern + const Offset(-0.9, 0), 2.2, 3))..addPath(ovalPfad(kern + const Offset(0.9, 0), 2.2, 3), Offset.zero), const Color(0xFFEBCB92), h: 0.2);
    } else {
      nuss(o, 3.4);
      for (var i = 0; i < 4 && u > i / 5 + 0.2; i++) {
        c.drawLine(o + Offset.fromDirection(i * 1.7, 0.6), o + Offset.fromDirection(i * 1.7 + 0.3, 3.1), _z(const Color(0xFF4A2A10), 0.3));
      }
    }
    if (da && froh == null) werkzeug(o + const Offset(5.4, 1.2), 17, w: 1.9, auf: u);
  }

  /// Ein Pfeil oder ein Ring zeigt, wie man es benutzt.
  void zeigeGeste(Canvas c, Notlage n, double u, double zeit) {
    final o = p.aussen(Probierplan.griff(n)), a = Color.fromRGBO(255, 236, 170, 0.95 - 0.5 * u), h = 3.4 + 0.7 * math.sin(zeit * 5);
    final s = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 0.8
      ..color = a;
    void pfeil(Offset von, Offset nach) {
      final w = nach - von, q = w / w.distance, l = Offset(-q.dy, q.dx);
      c
        ..drawLine(von, nach, s)
        ..drawPath(Path()..moveTo((nach - q * 1.6 + l * 1.3).dx, (nach - q * 1.6 + l * 1.3).dy)..lineTo(nach.dx, nach.dy)..lineTo((nach - q * 1.6 - l * 1.3).dx, (nach - q * 1.6 - l * 1.3).dy), s);
    }

    c.drawCircle(o, 2.6, Paint()..color = Color.fromRGBO(40, 24, 10, 0.4));
    switch (n.geste) {
      case Probiergeste.ziehen:
        final v = n == Notlage.socke ? 1.0 : -1.0;
        pfeil(o, o + Offset(0, v * (h + 3)));
      case Probiergeste.reiben:
        pfeil(o, o + Offset(0, -h));
        pfeil(o, o + Offset(0, h));
      case Probiergeste.halten || Probiergeste.tippen:
        c
          ..drawCircle(o, 1.1 + 0.3 * math.sin(zeit * 5), Paint()..color = a)
          ..drawArc(Rect.fromCircle(center: o, radius: 2.6), -math.pi / 2, n.geste == Probiergeste.tippen ? 2 * math.pi : math.max(0.4, 2 * math.pi * u), false, s);
    }
  }
}
