import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/schriften.dart';
import '../papagei_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wo der Vogel sitzt, wo die Schnüre hängen und was auf die Theke passt.
class Papageienplan {
  Papageienplan(Rect frei, this.g, PapageiSpiel s) : hoch = g.height > g.width * 0.9 {
    final n = [for (final r in s.runden) r.stimmen.length].reduce(math.max), spalten = hoch ? 3 : (g.width > 118 ? 5 : 4), reihen = (s.plaetze / spalten).ceil();
    late final Rect felder;
    if (hoch) {
      final oben = frei.top + 0.4, unten = g.height * 0.797, theke = math.max(28.0, reihen * 6.0 + 2.6), leine = n > 2 ? 6.4 : 7.2;
      vogel = Rect.fromLTRB(1.5, oben, g.width - 1.5, unten - theke - n * leine - 0.8);
      felder = Rect.fromLTRB(2, vogel.bottom + 0.2, g.width - 2, vogel.bottom + 0.2 + n * leine);
      this.theke = Rect.fromLTRB(1.4, unten - theke, g.width - 1.4, unten);
    } else {
      final oben = math.max(11.2, frei.top - 4), unten = g.height * 0.8, h = unten - oben, rechts = g.width - (g.width > 118 ? 11 : 6), links = math.min(39.0, g.width * 0.32), leine = math.min(6.4, h * 0.5 / n);
      vogel = Rect.fromLTRB(2, oben - 1, links - 1, unten);
      felder = Rect.fromLTRB(links, oben, rechts, oben + n * leine);
      theke = Rect.fromLTRB(links - 0.6, felder.bottom + 0.8, rechts + 0.6, unten);
    }
    for (var i = 0; i < n; i++) {
      final h = felder.height / n;
      schnuere.add(Rect.fromLTWH(felder.left, felder.top + i * h, felder.width, h));
    }
    k = vogel.height / (hoch ? 1.52 : 1.64);
    fuss = Offset(vogel.left + (hoch ? vogel.width * 0.4 : vogel.width * 0.5), vogel.bottom - 0.42 * k);
    schale = hoch ? Offset(vogel.right - 9, vogel.bottom - 4.6) : Offset(vogel.right - 5.6, vogel.bottom - 4.4);
    final t = theke.deflate(1.1), b = t.width / spalten, h = t.height / reihen;
    for (var i = 0; i < s.plaetze; i++) {
      plaetze.add(Rect.fromLTWH(t.left + (i % spalten) * b, t.top + (i ~/ spalten) * h, b, h));
    }
    final m = s.dinge.length, sp = hoch ? (m == 4 ? 2 : math.min(3, m)) : m, zeilen = (m / sp).ceil(), db = t.width / sp, dh = t.height / zeilen;
    for (var i = 0; i < m; i++) {
      // Eine halbe Reihe steht in der Mitte.
      final leer = i ~/ sp == m ~/ sp ? (sp - m % sp) * db / 2 : 0.0;
      dinge.add(Rect.fromLTWH(t.left + leer + (i % sp) * db, t.top + (i ~/ sp) * dh, db, dh));
    }
  }

  static const teil = 0.62;

  final Size g;
  final bool hoch;
  late final Rect vogel, theke;
  final schnuere = <Rect>[], plaetze = <Rect>[], dinge = <Rect>[];

  /// Wo seine Füße sind, wie groß er ist, und wo die Zuckerschale steht.
  late final Offset fuss, schale;
  late final double k;

  Offset get schnabel => fuss + const Offset(0.4, -0.76) * k;
}

/// Eine Wortfeder als fertiges Bild, mit ihrer Größe in Einheiten.
typedef Papabild = ({ui.Image bild, Size groesse});

class Papageienmaler {
  Papageienmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
    });
    final kd = p.k * dichte;
    _leib = rastere(_feld.size * kd, (c) {
      c
        ..scale(kd)
        ..translate(-_feld.left, -_feld.top);
      _maleLeib(c);
    });
    _fluegel = rastere(_feld.size * kd, (c) {
      c
        ..scale(kd)
        ..translate(-_feld.left, -_feld.top);
      _maleFluegel(c);
    });
    _kopf = rastere(_feld.size * kd, (c) {
      c
        ..scale(kd)
        ..translate(-_feld.left, -_feld.top);
      _maleKopf(c);
    });
    // Ein Satz muss auf seine Schnur passen.
    final h = math.min(5.6, p.plaetze.first.height - 0.3);
    for (final r in s.runden) {
      for (final v in r.stimmen) {
        for (final w in s.stimmen[v].worte) {
          federn[(v, w)] ??= _feder(w, v, h);
        }
      }
      for (final w in r.eigen) {
        federn[(-1, w)] ??= _feder(w, null, h * 0.92);
      }
    }
    for (final v in s.stimmen) {
      final b = [for (final w in v.worte) federn[(v.nr, w)]!.groesse], lang = b.fold<double>(0, (a, g) => a + g.width - _dicht) + _dicht, platz = p.schnuere.first.width - 5.6, f = math.min(math.min(1.0, platz / lang), (p.schnuere.first.height - 0.6) / h);
      var x = 4.6 + math.max(0.0, (platz - lang * f) * 0.12);
      _wo[v.nr] = [
        for (final g in b)
          () {
            final m = x + g.width * f / 2;
            x += (g.width - _dicht) * f;
            return m;
          }(),
      ];
      mass[v.nr] = f;
    }
    for (final (i, nr) in s.dinge.indexed) {
      _dinge.add(
        rastere(p.dinge[i].size * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(-p.dinge[i].left, -p.dinge[i].top);
          _maleDing(c, p.dinge[i], s.stimmen[nr]);
        }),
      );
    }
  }

  static const _feld = Rect.fromLTRB(-0.72, -1.2, 0.72, 0.52), _dicht = 1.0;

  final Papageienplan p;
  final PapageiSpiel s;
  final double dichte;
  late final ui.Image grund, _leib, _fluegel, _kopf;
  final federn = <(int, String), Papabild>{};
  final _dinge = <ui.Image>[];
  final _wo = <int, List<double>>{};

  /// So stark sind die Federn einer Stimme auf ihrer Schnur verkleinert.
  final mass = <int, double>{};

  void dispose() {
    for (final b in [grund, _leib, _fluegel, _kopf, ..._dinge, for (final f in federn.values) f.bild]) {
      b.dispose();
    }
  }

  static const farben = [Color(0xFFF2A65E), Color(0xFF7FC4E8), Color(0xFFF3D662), Color(0xFFF3A8B8), Color(0xFFCBA8E6), Color(0xFF7FD6C6), Color(0xFFB7C7F0), Color(0xFFD9C3A0)];
  static const _eigen = Color(0xFFB9B4AA), _tinte = Color(0xFF211A14);

  Color farbe(int? v) => v == null || v < 0 ? _eigen : (parseHex(s.stimmen[v].farbe) ?? farben[v % farben.length]);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  // ---------------------------------------------------------------- Der Raum

  /// Das Lager vom Zoll: Bretterwand, ein Regal mit Beschlagnahmtem, eine Theke mit grünem Filz.
  void _raum(Canvas c) {
    final r = Offset.zero & p.g, st = Stift(c, 512);
    maleHolz(st, Path()..addRect(r.inflate(1)), const Color(0xFF33302C), h: 0);
    for (var x = 5.0; x < r.width; x += 9.5) {
      c
        ..drawLine(Offset(x, 0), Offset(x, r.height), _z(const Color(0x66000000), 0.3))
        ..drawLine(Offset(x + 0.35, 0), Offset(x + 0.35, r.height), _z(const Color(0x14FFE6C0), 0.16));
    }
    final v = p.vogel;
    // Eine Lampe über dem Vogel.
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(p.fuss + Offset(p.k * 0.1, -p.k * 0.7), p.k * 2.1, const [Color(0x7AFFD79A), Color(0x2EFFC47A), Color(0x00000000)], const [0, 0.45, 1]));
    void brett(double x1, double x2, double y) {
      st.schatten(Path()..addRect(Rect.fromLTRB(x1, y, x2, y + 1.1)), h: 1, staerke: 0.7);
      maleHolz(st, Path()..addRect(Rect.fromLTRB(x1, y, x2, y + 1.1)), const Color(0xFF6E4C30), h: 0);
    }

    void steht(String was, double x, double y, double gross, [Color? f]) {
      final q = fundstuecke[was]!, k = gross / q.hoehe;
      c
        ..save()
        ..translate(x, y - gross / 2)
        ..scale(k);
      maleFundstueck(c, was, 31 + x.round(), farbe: f);
      c.restore();
    }

    void zettel(double x, double y, double w) {
      c
        ..save()
        ..translate(x, y)
        ..rotate(w);
      st.strich(const Offset(0, -1.6), Offset.zero, const Color(0xAAE8DCC0), 0.14);
      st.papier(vieleck(const [Offset(-0.9, 0.5), Offset(0, -0.2), Offset(0.9, 0.5), Offset(0.9, 2.6), Offset(-0.9, 2.6)]), const Color(0xFFE6D9B8), h: 0.2, fasern: 8);
      for (final y in const [1.1, 1.6, 2.1]) {
        st.strich(Offset(-0.55, y), Offset(0.5, y), const Color(0x88553F2A), 0.14);
      }
      c.restore();
    }

    if (p.hoch) {
      // Rechts die Uhr und das Brett mit der Schale, links eins mit einem Koffer.
      brett(v.right - 17.5, v.right + 1, p.schale.dy + 2.6);
      final y = v.top + v.height * 0.46;
      brett(-1, p.fuss.dx - p.k * 0.42, y);
      steht('koffer', 5.4, y, 6.6, const Color(0xFF7A4B2C));
      zettel(8.2, y - 3.2, 0.12);
      final y2 = v.bottom - 0.9;
      brett(-1, p.fuss.dx - p.k * 0.42, y2);
      steht('glocke', 4.6, y2, 6, null);
      zettel(6.4, y2 - 2.6, -0.1);
    } else {
      final y = v.bottom - 1;
      brett(-1, p.fuss.dx - p.k * 0.46, y);
      steht('koffer', 5, y, 5.6, const Color(0xFF7A4B2C));
      zettel(7.4, y - 2.7, 0.12);
      brett(p.schale.dx - 5.4, p.schale.dx + 5, p.schale.dy + 2.6);
    }
    // Die Stange hat einen Fuß, der bis unten geht.
    final m = p.fuss + Offset(0.06 * p.k, 0.03 * p.k);
    st.metall(Path()..addRect(Rect.fromLTRB(m.dx - 0.5, m.dy, m.dx + 0.5, v.bottom - 0.6)), messing, h: 0.5);
    st.metall(ovalPfad(Offset(m.dx, v.bottom - 0.5), p.k * 0.44, 1.7), messing, h: 0.6);
    // Die Theke.
    final t = p.theke;
    maleHolz(st, Path()..addRRect(RRect.fromRectAndRadius(t, const Radius.circular(1.2))), const Color(0xFF6B452A), h: 1.2);
    final f = t.deflate(0.8), filz = RRect.fromRectAndRadius(f, const Radius.circular(0.7));
    c
      ..drawRRect(filz, Paint()..shader = ui.Gradient.radial(f.center, f.longestSide * 0.62, const [Color(0xFF3E6A56), Color(0xFF2C5143), Color(0xFF1C372D)], const [0, 0.55, 1]))
      ..save()
      ..clipRRect(filz);
    for (var i = 0; i < f.width * f.height * 1.6; i++) {
      final o = Offset(st.z.zwischen(f.left, f.right), st.z.zwischen(f.top, f.bottom)), w = st.z.zwischen(0, 6.3);
      c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * 0.34, _z(i.isEven ? const Color(0x12FFFFFF) : const Color(0x1C000000), 0.09));
    }
    c
      ..restore()
      ..drawRRect(filz, _z(const Color(0x88140A05), 0.24));
    _uhr(c, st);
    _schale(c, st);
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.66, const [Color(0x00000000), Color(0x00000000), Color(0x8C060403)], const [0, 0.6, 1]));
  }

  Offset get uhr => p.hoch ? Offset(p.vogel.right - 9, p.vogel.top + 7.2) : Offset(p.vogel.left + 4.6, p.vogel.top + 9);

  /// Eine Kuckucksuhr ohne Papiere.
  void _uhr(Canvas c, Stift st) {
    final o = uhr;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(p.hoch ? 1 : 0.9);
    for (final (x, l) in const [(-1.5, 9.4), (1.5, 7.2)]) {
      st.strich(Offset(x, 4), Offset(x, l), const Color(0xFFB8974A), 0.16);
      st.koerper(Path()..moveTo(x - 0.55, l)..quadraticBezierTo(x - 0.8, l + 1.5, x, l + 2.1)..quadraticBezierTo(x + 0.8, l + 1.5, x + 0.55, l)..close(), const Color(0xFF6B4A2B), h: 0.3);
    }
    maleHolz(st, vieleck(const [Offset(-4.1, -1.4), Offset(4.1, -1.4), Offset(3.7, 4.6), Offset(-3.7, 4.6)]), const Color(0xFF7A5232), h: 0.7);
    maleHolz(st, vieleck(const [Offset(-5.4, -0.9), Offset(0, -6), Offset(5.4, -0.9), Offset(4.7, 0), Offset(0, -4.2), Offset(-4.7, 0)]), const Color(0xFF4A3220), h: 0.6);
    st.koerper(vieleck(const [Offset(-3.7, -1), Offset(0, -4.1), Offset(3.7, -1)]), const Color(0xFF6A4629), h: 0);
    st.koerper(kreisPfad(const Offset(0, 2), 2.25), const Color(0xFFEFE4C8), h: 0.2);
    for (var i = 0; i < 12; i++) {
      final d = Offset.fromDirection(i * math.pi / 6);
      st.strich(const Offset(0, 2) + d * 1.65, const Offset(0, 2) + d * 1.98, const Color(0xFF3A2818), i % 3 == 0 ? 0.26 : 0.13);
    }
    st
      ..strich(const Offset(0, 2), const Offset(-0.9, 1.2), const Color(0xFF3A2818), 0.28)
      ..strich(const Offset(0, 2), const Offset(0.5, 0.5), const Color(0xFF3A2818), 0.2)
      ..koerper(eckPfad(const Offset(0, -1.7), 1.9, 1.9, 0.9), const Color(0xFF2A1A10), h: 0);
    c.restore();
  }

  void _schale(Canvas c, Stift st) {
    final o = p.schale;
    c
      ..save()
      ..translate(o.dx, o.dy);
    st.schatten(ovalPfad(const Offset(0, 2.3), 8, 1.4), h: 0.5, staerke: 0.6);
    for (final (x, y, w) in const <(double, double, double)>[(-2.1, -0.8, 0.2), (1.9, -0.9, -0.3), (-0.2, -1.4, 0.5), (-1, -2.3, 0.1), (0.9, -2.2, -0.2), (0, -3.4, 0.35)]) {
      _zucker(st, Offset(x, y), w);
    }
    final b = Path()..moveTo(-4.1, -0.9)..cubicTo(-3.8, 1.9, -2, 2.4, 0, 2.4)..cubicTo(2, 2.4, 3.8, 1.9, 4.1, -0.9)..quadraticBezierTo(0, 0.6, -4.1, -0.9)..close();
    st
      ..koerper(b, const Color(0xFFE9EEF2), h: 0, glanz: 0.6, tief: 0.32)
      ..linie(Path()..moveTo(-3.6, 0.5)..quadraticBezierTo(0, 2, 3.6, 0.5), const Color(0xFF4F7FA8), 0.36)
      ..linie(Path()..moveTo(-3, 1.3)..quadraticBezierTo(0, 2.5, 3, 1.3), const Color(0x884F7FA8), 0.16);
    c.restore();
  }

  static void _zucker(Stift st, Offset o, double w, [double g = 1]) {
    st.koerper(gedreht(eckPfad(Offset.zero, 1.9 * g, 1.5 * g, 0.2), w, o), const Color(0xFFFBFAF5), h: 0.2, glanz: 0.4, tief: 0.16, kante: 0.12);
    st.koerper(gedreht(vieleck([Offset(-0.95 * g, -0.75 * g), Offset(-0.6 * g, -1.15 * g), Offset(1.2 * g, -1.15 * g), Offset(0.95 * g, -0.75 * g)]), w, o), const Color(0xFFFFFFFF), h: 0, tief: 0.05, kante: 0.08);
  }

  static void zucker(Canvas c, Offset o, double w) => _zucker(Stift(c, 5), o, w, 1.15);

  /// Er selbst ruft „Kuckuck“, und die Uhr fühlt sich angesprochen. [auf] von 0 bis 1.
  void kuckuck(Canvas c, double auf) {
    if (auf <= 0.01) return;
    final k = p.hoch ? 1.0 : 0.9, o = uhr + Offset(0, -1.7 * k);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    for (final x in const [-1.0, 1.0]) {
      c.drawRect(Rect.fromLTRB(x + (x < 0 ? -0.9 * auf : 0), -0.9, x + (x < 0 ? 0 : 0.9 * auf), 0.9), Paint()..color = const Color(0xFF8A5E3A));
    }
    c
      ..translate(0, 0.2)
      ..scale(0.4 + 1.3 * auf)
      ..drawOval(const Rect.fromLTRB(-0.75, -0.7, 0.75, 0.9), Paint()..color = const Color(0xFF7C96B8))
      ..drawCircle(const Offset(0, -0.6), 0.5, Paint()..color = const Color(0xFF93ABC8))
      ..drawPath(vieleck(const [Offset(-0.22, -0.62), Offset(0.22, -0.62), Offset(0, -0.1)]), Paint()..color = const Color(0xFFF0B43C))
      ..drawCircle(const Offset(-0.24, -0.74), 0.09, Paint()..color = _tinte)
      ..drawCircle(const Offset(0.24, -0.74), 0.09, Paint()..color = _tinte)
      ..restore();
  }

  // ------------------------------------------------------------------ Der Vogel

  static void _flaeche(Canvas c, Path q, Color f, {double hell = 0.24, double tief = 0.34}) {
    final b = q.getBounds();
    c.drawPath(q, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, [ton(f, hell), f, ton(f, -tief)], const [0, 0.45, 1]));
  }

  /// Eine Schwungfeder von [a] nach [b], in der Mitte [breit].
  static Path _blatt(Offset a, Offset b, double breit) {
    final d = b - a, n = Offset(-d.dy, d.dx) / d.distance * breit, m = Offset.lerp(a, b, 0.62)!;
    return Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(m.dx + n.dx, m.dy + n.dy, b.dx, b.dy)
      ..quadraticBezierTo(m.dx - n.dx, m.dy - n.dy, a.dx, a.dy)
      ..close();
  }

  void _schuppen(Canvas c, Rect r, double g, Color Function(Offset o) f) {
    // Von unten nach oben: Jede Reihe liegt auf der darunter.
    for (var reihe = (r.height / (g * 0.62)).ceil(); reihe >= 0; reihe--) {
      final y = r.top + reihe * g * 0.62;
      for (var x = r.left + (reihe.isOdd ? g / 2 : 0); x < r.right + g; x += g) {
        final o = Offset(x, y), q = Path()..moveTo(x - g * 0.56, y)..cubicTo(x - g * 0.58, y + g * 0.62, x - g * 0.3, y + g * 1.02, x, y + g * 1.12)..cubicTo(x + g * 0.3, y + g * 1.02, x + g * 0.58, y + g * 0.62, x + g * 0.56, y)..close(), h = f(o);
        c
          ..drawPath(q, Paint()..shader = ui.Gradient.linear(o, o + Offset(0, g * 1.1), [ton(h, -0.12), ton(h, 0.12)]))
          ..drawPath(q, _z(ton(h, -0.34).withValues(alpha: 0.55), g * 0.06))
          ..drawLine(o + Offset(0, g * 0.3), o + Offset(0, g * 0.95), _z(ton(h, 0.3).withValues(alpha: 0.4), g * 0.05));
      }
    }
  }

  void _maleLeib(Canvas c) {
    // Der Schwanz, die langen Federn zuunterst.
    for (final (x, y, b, f) in const [(-0.5, 0.36, 0.05, Color(0xFF2E6FB4)), (-0.33, 0.46, 0.055, Color(0xFF2E6FB4)), (-0.43, 0.44, 0.055, Color(0xFFE8B63A)), (-0.4, 0.3, 0.05, Color(0xFF2F9E8C)), (-0.26, 0.32, 0.05, Color(0xFF3BA557))]) {
      final q = _blatt(const Offset(-0.1, -0.1), Offset(x, y), b);
      _flaeche(c, q, f);
      c
        ..drawPath(q, _z(ton(f, -0.5).withValues(alpha: 0.6), 0.006))
        ..drawLine(const Offset(-0.1, -0.1), Offset(x, y), _z(ton(f, 0.4).withValues(alpha: 0.5), 0.006));
    }
    final leib = Path()
      ..moveTo(0.02, -0.9)
      ..cubicTo(-0.18, -0.8, -0.32, -0.52, -0.28, -0.22)
      ..cubicTo(-0.25, -0.04, -0.12, 0.05, 0.04, 0.04)
      ..cubicTo(0.24, 0.02, 0.35, -0.18, 0.33, -0.38)
      ..cubicTo(0.32, -0.55, 0.29, -0.64, 0.29, -0.8)
      ..close();
    _flaeche(c, leib, const Color(0xFF3BA557));
    c
      ..save()
      ..clipPath(leib);
    _schuppen(c, const Rect.fromLTRB(-0.34, -0.92, 0.4, 0.06), 0.075, (o) {
      // Hinten grün, vorn gelb, dazwischen wird es wärmer.
      final t = ((o.dx + 0.02 - 0.12 * math.sin((o.dy + 0.4) * 3)) / 0.28).clamp(0.0, 1.0);
      return Color.lerp(const Color(0xFF3BA557), const Color(0xFFF2C544), t)!;
    });
    c
      ..drawRect(_feld, Paint()..shader = ui.Gradient.radial(const Offset(0.12, -0.5), 0.62, const [Color(0x00000000), Color(0x00000000), Color(0x8C0A1E10)], const [0, 0.5, 1]))
      ..restore()
      ..drawPath(leib, _z(const Color(0x99123018), 0.009));
  }

  void _fuesse(Canvas c) {
    for (final x in const [-0.02, 0.15]) {
      for (final (dx, dy) in const [(-0.055, 0.05), (0.0, 0.062), (0.055, 0.05)]) {
        final a = Offset(x, -0.02), b = Offset(x + dx, dy);
        c
          ..drawLine(a, b, _z(const Color(0xFF3C3A3A), 0.05))
          ..drawLine(a + const Offset(-0.006, -0.004), b + const Offset(-0.006, -0.008), _z(const Color(0xFF8E8A86), 0.026))
          ..drawLine(b, b + const Offset(0.004, 0.024), _z(const Color(0xFF1E1C1C), 0.018));
      }
    }
  }

  void _maleFluegel(Canvas c) {
    for (final (i, (x, y)) in const [(-0.38, 0.2), (-0.32, 0.17), (-0.27, 0.12), (-0.22, 0.06), (-0.17, 0.0), (-0.12, -0.07)].indexed) {
      final q = _blatt(const Offset(-0.02, -0.5), Offset(x, y), 0.075), f = Color.lerp(const Color(0xFF2A5FA8), const Color(0xFF3F93CF), i / 5)!;
      _flaeche(c, q, f);
      c
        ..drawPath(q, _z(const Color(0x99102A4C), 0.007))
        ..drawLine(const Offset(-0.02, -0.5), Offset(x, y), _z(const Color(0x66D8ECFF), 0.006));
    }
    final decke = Path()
      ..moveTo(0.1, -0.66)
      ..cubicTo(0.2, -0.48, 0.12, -0.24, -0.08, -0.1)
      ..cubicTo(-0.2, -0.12, -0.27, -0.24, -0.25, -0.38)
      ..cubicTo(-0.22, -0.58, -0.06, -0.74, 0.1, -0.66)
      ..close();
    _flaeche(c, decke, const Color(0xFF2F9E8C));
    c
      ..save()
      ..clipPath(decke);
    _schuppen(c, const Rect.fromLTRB(-0.3, -0.74, 0.2, -0.06), 0.085, (o) => o.dy > -0.28 ? const Color(0xFF2F9E8C) : (o.dy > -0.44 ? const Color(0xFFEDBE3E) : const Color(0xFFE8854A)));
    c
      ..restore()
      ..drawPath(decke, _z(const Color(0x88102A24), 0.008));
  }

  void _maleKopf(Canvas c) {
    final kopf = Path()
      ..moveTo(0.0, -0.7)
      ..cubicTo(-0.09, -0.82, -0.06, -1.02, 0.13, -1.04)
      ..cubicTo(0.26, -1.05, 0.34, -0.97, 0.34, -0.86)
      ..cubicTo(0.34, -0.74, 0.28, -0.66, 0.2, -0.64)
      ..cubicTo(0.12, -0.6, 0.04, -0.62, 0.0, -0.7)
      ..close();
    _flaeche(c, kopf, const Color(0xFF3BA557));
    c
      ..save()
      ..clipPath(kopf);
    _schuppen(c, const Rect.fromLTRB(-0.1, -1.08, 0.36, -0.58), 0.056, (o) => o.dy < -0.94 && o.dx > 0.02 ? const Color(0xFFE8854A) : (o.dy > -0.7 ? const Color(0xFFB9C544) : const Color(0xFF3BA557)));
    c.restore();
    // Das helle Gesicht mit den feinen Strichen.
    final wange = Path()..moveTo(0.3, -0.98)..cubicTo(0.16, -1.0, 0.08, -0.92, 0.1, -0.82)..cubicTo(0.12, -0.74, 0.22, -0.7, 0.3, -0.74)..close();
    _flaeche(c, wange, const Color(0xFFF4EEDF), hell: 0.4, tief: 0.14);
    for (final (y, l) in const [(-0.79, 0.12), (-0.765, 0.1), (-0.74, 0.07)]) {
      c.drawLine(Offset(0.15, y), Offset(0.15 + l, y - 0.004), _z(const Color(0xAA2A2622), 0.007));
    }
    // Der Oberschnabel.
    final oben = Path()..moveTo(0.27, -0.985)..cubicTo(0.44, -1.02, 0.54, -0.86, 0.445, -0.66)..cubicTo(0.43, -0.75, 0.38, -0.79, 0.275, -0.785)..close();
    _flaeche(c, oben, const Color(0xFF45413F), hell: 0.42, tief: 0.5);
    c
      ..drawPath(oben, _z(const Color(0xCC161414), 0.008))
      ..drawPath(Path()..moveTo(0.32, -0.955)..quadraticBezierTo(0.43, -0.95, 0.455, -0.82), _z(const Color(0x88FFFFFF), 0.014))
      ..drawCircle(const Offset(0.31, -0.935), 0.01, Paint()..color = const Color(0xFF161414))
      ..drawPath(kopf, _z(const Color(0x66123018), 0.008));
  }

  void _bild(Canvas c, ui.Image b) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), _feld, Paint()..filterQuality = FilterQuality.medium);

  /// Der ganze Vogel. [kopf] neigt den Kopf, [schnabel] öffnet ihn, [haube] stellt je Stimme eine Feder auf, [flattert] hebt den Flügel.
  void papagei(Canvas c, {required double kopf, required double schnabel, required List<double> haube, required double flattert, required double blinzelt, required Offset blick, required double zeit}) {
    final k = p.k, atmet = 1 + 0.008 * math.sin(zeit * 2.1), hoch = flattert * 0.03 * math.sin(zeit * 26);
    c
      ..save()
      ..translate(p.fuss.dx, p.fuss.dy)
      ..scale(k);
    // Die Stange liegt vor dem Schwanz und hinter den Füßen.
    void leib() {
      c
        ..save()
        ..translate(0, -hoch.abs())
        ..scale(2 - atmet, atmet);
      _bild(c, _leib);
      c.restore();
    }

    leib();
    const stange = Rect.fromLTRB(-0.42, 0.012, 0.54, 0.058);
    c
      ..drawRRect(RRect.fromRectAndRadius(stange, const Radius.circular(0.023)), Paint()..shader = ui.Gradient.linear(stange.topCenter, stange.bottomCenter, const [Color(0xFFF3DB9A), Color(0xFFC79A3F), Color(0xFF6E4F1C)], const [0, 0.4, 1]))
      ..drawCircle(const Offset(-0.42, 0.035), 0.036, Paint()..color = const Color(0xFFD9B25A))
      ..drawCircle(const Offset(0.54, 0.035), 0.036, Paint()..color = const Color(0xFFD9B25A))
      ..save()
      ..translate(0, -hoch.abs());
    _fuesse(c);
    c.restore();
    // Ohne Papiere: ein Schild am Fuß.
    c
      ..save()
      ..translate(0.17, 0.04)
      ..rotate(0.09 * math.sin(zeit * 1.7) - kopf * 0.3)
      ..drawLine(Offset.zero, const Offset(0.02, 0.1), _z(const Color(0xFFE8DCC0), 0.01))
      ..drawPath(vieleck(const [Offset(-0.05, 0.13), Offset(0.02, 0.09), Offset(0.09, 0.13), Offset(0.09, 0.28), Offset(-0.05, 0.28)]), Paint()..color = const Color(0xFFEADFC0))
      ..drawPath(vieleck(const [Offset(-0.05, 0.13), Offset(0.02, 0.09), Offset(0.09, 0.13), Offset(0.09, 0.28), Offset(-0.05, 0.28)]), _z(const Color(0x88553F2A), 0.008));
    for (final y in const [0.17, 0.205, 0.24]) {
      c.drawLine(Offset(-0.025, y), Offset(0.065, y), _z(const Color(0x99553F2A), 0.01));
    }
    c
      ..restore()
      ..save()
      ..translate(0.02, -0.6 - hoch.abs())
      ..rotate(flattert * (0.75 + 0.55 * math.sin(zeit * 26)))
      ..translate(-0.02, 0.6);
    _bild(c, _fluegel);
    c
      ..restore()
      ..save()
      ..translate(0.1, -0.7 - hoch.abs())
      ..rotate(kopf)
      ..translate(-0.1, 0.7);
    // Die Haube: je Stimme eine Feder, wer redet, steht auf.
    for (var i = haube.length - 1; i >= 0; i--) {
      final n = haube.length, auf = haube[i], w = ui.lerpDouble(-3.0 + i * 0.12, -2.25 + (n == 1 ? 0.5 : i / (n - 1)) * 1.25, 0.18 + 0.82 * auf)! + 0.03 * math.sin(zeit * 3 + i), a = Offset(0.02 + 0.13 * (n == 1 ? 0.5 : i / (n - 1)), -1.0), l = 0.2 + 0.07 * auf, q = _blatt(a, a + Offset(math.cos(w), math.sin(w)) * l, 0.05 + 0.012 * auf), f = farbe(i);
      _flaeche(c, q, f);
      c
        ..drawPath(q, _z(ton(f, -0.5).withValues(alpha: 0.7), 0.007))
        ..drawLine(a, a + Offset(math.cos(w), math.sin(w)) * l * 0.9, _z(ton(f, -0.4).withValues(alpha: 0.5), 0.006));
    }
    // Der Unterschnabel klappt nach unten.
    c
      ..save()
      ..translate(0.27, -0.78)
      ..rotate(schnabel * 0.62);
    if (schnabel > 0.1) c.drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(0.08, -0.03 * schnabel, 0.12, 0.01)..quadraticBezierTo(0.07, 0.03, 0, 0.02)..close(), Paint()..color = const Color(0xFF8E5C66));
    final unten = Path()..moveTo(-0.01, -0.01)..cubicTo(0.06, 0.0, 0.12, 0.01, 0.135, 0.07)..cubicTo(0.1, 0.11, 0.03, 0.1, -0.02, 0.05)..close();
    _flaeche(c, unten, const Color(0xFF3A3634), hell: 0.3, tief: 0.4);
    c
      ..drawPath(unten, _z(const Color(0xCC161414), 0.008))
      ..restore();
    _bild(c, _kopf);
    // Das Auge schaut dorthin, wo sich etwas tut.
    const o = Offset(0.2, -0.88);
    c
      ..drawCircle(o, 0.048, Paint()..color = const Color(0xFF3A3028))
      ..drawCircle(o, 0.041, Paint()..color = const Color(0xFFF6D25A))
      ..drawCircle(o + blick * 0.013, 0.024, Paint()..color = const Color(0xFF16100C))
      ..drawCircle(o + blick * 0.013 + const Offset(-0.009, -0.01), 0.0075, Paint()..color = const Color(0xFFFFFFFF));
    if (blinzelt > 0.02) {
      c
        ..save()
        ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: 0.049)))
        ..drawRect(Rect.fromLTRB(o.dx - 0.06, o.dy - 0.06, o.dx + 0.06, o.dy - 0.055 + 0.11 * blinzelt), Paint()..color = const Color(0xFFDDD3BE))
        ..restore();
    }
    c
      ..restore()
      ..restore();
  }

  // -------------------------------------------------------------------- Federn

  Papabild _feder(String wort, int? v, double h) {
    final f = farbe(v), text = TextPainter(
      text: TextSpan(text: wort, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, height: 1, fontWeight: FontWeight.w700, color: _tinte)),
      textDirection: TextDirection.ltr,
    )..layout();
    final k = h * 0.5 / 30, auge = v != null && v % 5 == 3 ? 1.9 : 0.0, b = math.max(7.4, text.width * k + 5.4) + auge, g = Size(b, h);
    final bild = rastere(Size(b + 0.6, h + 0.6) * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(0.3, 0.3);
      _maleFeder(c, g, f, v == null ? -1 : v % 5, wort.length * 7 + (v ?? 9));
      c
        ..save()
        ..translate((b - auge - text.width * k) / 2 - 0.1, h / 2 - 15.6 * k)
        ..scale(k);
      text.paint(c, Offset.zero);
      c.restore();
    });
    text.dispose();
    return (bild: bild, groesse: g);
  }

  /// Links der Kiel, rechts die Spitze. Jede Stimme hat ihr eigenes Muster, nicht nur ihre Farbe.
  static void _maleFeder(Canvas c, Size g, Color f, int muster, int samen) {
    final b = g.width, h = g.height, st = Stift(c, samen), m = h / 2;
    final fahne = Path()
      ..moveTo(1.3, m)
      ..cubicTo(1.6, m - h * 0.36, 2.8, h * 0.05, 4.4, h * 0.05)
      ..lineTo(b - 3.6, h * 0.03)
      ..cubicTo(b - 1.6, h * 0.05, b - 0.5, h * 0.3, b, m)
      ..cubicTo(b - 0.7, h * 0.74, b - 1.8, h * 0.95, b - 3.4, h * 0.97)
      ..lineTo(4.2, h * 0.95)
      ..cubicTo(2.6, h * 0.95, 1.6, m + h * 0.34, 1.3, m)
      ..close();
    st.schatten(fahne, h: 0.35, staerke: 0.45);
    c
      ..drawPath(fahne, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [ton(f, 0.34), ton(f, 0.12), ton(f, -0.2)], const [0, 0.5, 1]))
      ..save()
      ..clipPath(fahne);
    // Feine Äste, schräg zur Spitze.
    for (var x = -2.0; x < b + 2; x += 0.42) {
      c
        ..drawLine(Offset(x, m), Offset(x + 1.5, 0), _z(ton(f, x.round().isEven ? -0.3 : 0.4).withValues(alpha: 0.28), 0.1))
        ..drawLine(Offset(x, m), Offset(x + 1.5, h), _z(ton(f, x.round().isEven ? -0.4 : 0.3).withValues(alpha: 0.26), 0.1));
    }
    final dunkel = ton(f, -0.42);
    switch (muster) {
      case 0:
        // Eine dunkle Spitze.
        c.drawRect(Rect.fromLTRB(b - 3.2, 0, b, h), Paint()..shader = ui.Gradient.linear(Offset(b - 3.2, 0), Offset(b - 0.6, 0), [dunkel.withValues(alpha: 0), dunkel.withValues(alpha: 0.85)]));
      case 1:
        // Quer gestreift.
        for (var x = 2.4; x < b; x += 1.7) {
          c.drawPath(Path()..moveTo(x - 0.5, 0)..lineTo(x + 0.5, m)..lineTo(x - 0.5, h), _z(dunkel.withValues(alpha: 0.3), 0.5));
        }
      case 2:
        // Punkte an beiden Rändern.
        for (var x = 2.6; x < b - 1; x += 1.35) {
          c
            ..drawCircle(Offset(x, h * 0.14), 0.34, Paint()..color = dunkel.withValues(alpha: 0.6))
            ..drawCircle(Offset(x + 0.6, h * 0.86), 0.34, Paint()..color = dunkel.withValues(alpha: 0.6));
        }
      case 3:
        // Ein Auge an der Spitze, wie beim Pfau.
        final o = Offset(b - 2.2, m);
        c
          ..drawOval(Rect.fromCenter(center: o, width: 3, height: 2.8), Paint()..color = dunkel.withValues(alpha: 0.7))
          ..drawOval(Rect.fromCenter(center: o, width: 1.9, height: 1.7), Paint()..color = const Color(0xFFF7E9A8))
          ..drawCircle(o, 0.5, Paint()..color = const Color(0xFF26486E));
      case 4:
        // Ein Rand ringsum.
        c.drawPath(fahne, _z(dunkel.withValues(alpha: 0.62), 1.1));
      default:
        for (var x = 1.8; x < b; x += 0.9) {
          c.drawCircle(Offset(x, x.round().isEven ? h * 0.1 : h * 0.9), 0.5, Paint()..color = const Color(0x55FFFFFF));
        }
    }
    c
      ..restore()
      ..drawPath(fahne, _z(ton(f, -0.5).withValues(alpha: 0.75), 0.13));
    // Der Kiel. Hinter dem Wort hört er auf, sonst liest man schlecht.
    final kiel = _z(ton(f, 0.62), 0.34);
    c
      ..drawLine(Offset(0, m + 0.12), Offset(2.4, m), _z(ton(f, -0.5), 0.56))
      ..drawLine(Offset(0.1, m + 0.1), Offset(2.4, m), kiel);
  }

  /// Eine Feder an [o], [k] mal so groß wie auf der Theke, um [w] gedreht.
  void feder(Canvas c, Papafeder f, Offset o, {double k = 1, double w = 0, double alpha = 1, double hell = 0}) {
    final b = federn[(f.stimme ?? -1, f.wort)]!, g = b.groesse;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    final r = Rect.fromCenter(center: Offset.zero, width: g.width + 0.6, height: g.height + 0.6);
    c.drawImageRect(b.bild, Offset.zero & Size(b.bild.width.toDouble(), b.bild.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));
    if (hell > 0) c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.1), Radius.circular(g.height * 0.45)), _z(Color.fromRGBO(255, 240, 190, 0.9 * hell), 0.3));
    c.restore();
  }

  // -------------------------------------------------------------------- Schnüre

  /// Wo das [i]. Wort der Stimme [v] auf der Schnur [zeile] steckt.
  Offset haengt(int zeile, int v, int i) {
    final r = p.schnuere[zeile], x = r.left + _wo[v]![i];
    return Offset(x, _hoehe(r, x) + 0.5);
  }

  double _hoehe(Rect r, double x) {
    final t = (x - r.left) / r.width;
    return r.center.dy - 0.5 + 4 * 0.9 * t * (1 - t);
  }

  void schnur(Canvas c, int zeile, int v, double sichtbar, {double hell = 0, double zeit = 0}) {
    if (sichtbar <= 0.01) return;
    final r = p.schnuere[zeile], st = s.stimmen[v], a = Offset(r.left + 0.6, r.center.dy - 0.5), b = Offset(r.right - 0.6, r.center.dy - 0.5), f = farbe(v);
    c.saveLayer(r.inflate(1.2), Paint()..color = Color.fromRGBO(255, 255, 255, sichtbar));
    if (hell > 0.01) c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.25), const Radius.circular(1.4)), Paint()..color = Color.fromRGBO(255, 226, 160, 0.2 * hell));
    final q = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(r.center.dx, a.dy + 1.8, b.dx, b.dy);
    c
      ..drawPath(q.shift(const Offset(0.2, 0.5)), _z(const Color(0x66000000), 0.3))
      ..drawPath(q, _z(const Color(0xFFD9C79C), 0.26));
    for (final o in [a, b]) {
      c
        ..drawCircle(o + const Offset(0.1, 0.2), 0.62, Paint()..color = const Color(0x88000000))
        ..drawCircle(o, 0.56, Paint()..color = const Color(0xFFC9A24C))
        ..drawCircle(o - const Offset(0.16, 0.16), 0.18, Paint()..color = const Color(0xFFF8E7B4));
    }
    // Vorn hängt ein Büschel in der Farbe der Stimme, dann eine leere Klammer für jedes Wort.
    for (final w in const [0.9, 1.57, 2.24]) {
      final o = Offset(r.left + 2.5, _hoehe(r, r.left + 2.5)), e = o + Offset(math.cos(w), math.sin(w)) * r.height * 0.42, l = _blatt(o, e, 0.62);
      _flaeche(c, l, f);
      c.drawPath(l, _z(ton(f, -0.5).withValues(alpha: 0.7), 0.1));
    }
    for (var i = st.steckt; i < st.worte.length; i++) {
      final o = haengt(zeile, v, i) + const Offset(0, -0.5);
      _klammer(c, o, i == st.steckt ? 1 : 0.55);
    }
    c.restore();
  }

  static void _klammer(Canvas c, Offset o, double an) {
    final q = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - 0.42, o.dy - 0.9, o.dx + 0.42, o.dy + 1.7), const Radius.circular(0.25)));
    c
      ..drawPath(q.shift(const Offset(0.14, 0.25)), Paint()..color = Color.fromRGBO(0, 0, 0, 0.35 * an))
      ..drawPath(q, Paint()..color = Color.lerp(const Color(0xFF7A6242), const Color(0xFFD8B27A), an)!)
      ..drawLine(o + const Offset(0, -0.8), o + const Offset(0, 1.6), _z(const Color(0x88402A14), 0.12))
      ..drawLine(o + const Offset(-0.42, 0.1), o + const Offset(0.42, 0.1), _z(const Color(0xFF8A8F94), 0.22));
  }

  static void klammerchen(Canvas c, Offset o) => _klammer(c, o, 1);

  // --------------------------------------------------------------------- Dinge

  void _maleDing(Canvas c, Rect r, Papastimme v) {
    final schild = math.min(5.2, r.height * 0.38), q = fundstuecke[v.ding] ?? fundstuecke['knopf']!, platz = Rect.fromLTRB(r.left + 0.8, r.top + 0.5, r.right - 0.8, r.bottom - schild - 0.5), k = math.min(platz.width / q.breite, platz.height / q.hoehe) * 0.86;
    c
      ..save()
      ..translate(platz.center.dx, platz.center.dy)
      ..scale(k);
    maleFundstueck(c, v.ding, 60 + v.nr);
    c.restore();
    final t = Rect.fromLTRB(r.left + 0.5, r.bottom - schild, r.right - 0.5, r.bottom - 0.2), st = Stift(c, 90 + v.nr);
    st.papier(gedreht(eckPfad(Offset.zero, t.width, t.height, 0.3), v.nr.isEven ? -0.012 : 0.014, t.center), const Color(0xFFEFE4C6), h: 0.25, fasern: 14);
    var h = 2.05;
    // Lange Namen werden kleiner, bis sie in zwei Zeilen passen.
    while (h > 1.4) {
      final m = TextPainter(text: TextSpan(text: v.name, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, height: 1.08, fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr, textAlign: TextAlign.center)..layout(maxWidth: (t.width - 0.8) / h * 30);
      final passt = m.height * h / 30 < t.height - 0.3;
      m.dispose();
      if (passt) break;
      h -= 0.1;
    }
    maleText(c, v.name, t.center, h, _tinte, breite: t.width - 0.8, dick: FontWeight.w700, zeile: 1.08, zeilen: 3);
  }

  /// Ein Ding auf der Theke. [her] von 0 bis 1: wie weit es hereingeschoben ist. Wem die Stimme gehört, der trägt ihre Federn.
  void ding(Canvas c, int i, double her, {double hell = 0, double zeit = 0, double schuettelt = 0}) {
    if (her <= 0.01) return;
    final r = p.dinge[i], v = s.stimmen[s.dinge[i]], b = _dinge[i], schub = (1 - Curves.easeOutBack.transform(her)) * (p.theke.right - r.left + 2), o = r.shift(Offset(schub + 0.5 * schuettelt * math.sin(zeit * 40), 0));
    if (hell > 0.01) c.drawRRect(RRect.fromRectAndRadius(o.deflate(0.15), const Radius.circular(1)), Paint()..color = Color.fromRGBO(255, 230, 170, 0.22 * hell));
    if (v.erkannt) strauss(c, v.nr, Offset(o.center.dx, o.top + o.height * 0.38), math.min(math.min(o.height * 0.44, o.width * 0.48), 8.5), auf: math.min(1, v.seitErkannt / 0.4), zeit: zeit);
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), o, Paint()..filterQuality = FilterQuality.medium);
    if (v.erkannt) haken(c, Offset(o.right - 2, o.top + 2), 1.5, (v.seitErkannt / 0.3).clamp(0.0, 1.0));
  }

  /// Die Federn einer Stimme als Büschel, [l] lang.
  void strauss(Canvas c, int v, Offset o, double l, {double auf = 1, double zeit = 0}) {
    final f = farbe(v);
    for (var i = 0; i < 5; i++) {
      final j = const [0, 4, 1, 3, 2][i], w = -math.pi / 2 + (j - 2) * 0.46 * auf + 0.03 * math.sin(zeit * 2.4 + j), e = o + Offset(math.cos(w), math.sin(w)) * l * (j == 2 ? 1.12 : (j.isEven ? 0.92 : 1.02)) * (0.3 + 0.7 * auf), q = _blatt(o, e, l * 0.2);
      _flaeche(c, q, ton(f, j == 2 ? 0.08 : (j - 2) * -0.05));
      c
        ..drawPath(q, _z(ton(f, -0.5).withValues(alpha: 0.75), 0.12))
        ..drawLine(o, e, _z(ton(f, -0.45).withValues(alpha: 0.55), 0.12));
    }
  }

  static void haken(Canvas c, Offset o, double r, double da) {
    if (da <= 0) return;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(0.4 + 0.6 * da)
      ..drawCircle(const Offset(0.15, 0.25), r, Paint()..color = const Color(0x66000000))
      ..drawCircle(Offset.zero, r, Paint()..color = const Color(0xFF5E9C62))
      ..drawPath(Path()..moveTo(-r * 0.45, 0)..lineTo(-r * 0.1, r * 0.38)..lineTo(r * 0.5, -r * 0.36), _z(const Color(0xFFFFFFFF), r * 0.24))
      ..restore();
  }
}
