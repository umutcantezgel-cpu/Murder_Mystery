import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart';
import '../../stil/schriften.dart';
import '../zustellen_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Oben (quer links) das Haus, vor dem man steht, darunter (quer rechts) der Brief auf der Posttasche und die Stempel.
class Zustellplan {
  Zustellplan(Rect frei, this.g, this.n, this.tueren) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final oben = frei.top + 0.2, unten = g.height * 0.797, h = unten - oben;
      haus = Rect.fromLTRB(1.2, oben, g.width - 1.2, oben + h * 0.575);
      tasche = Rect.fromLTRB(1.2, haus.bottom + 0.6, g.width - 1.2, unten);
      final hb = tasche.height * 0.43;
      brief = Rect.fromCenter(center: Offset(g.width / 2, tasche.top + 1.3 + hb / 2), width: hb * 1.72, height: hb);
      _reihen(Rect.fromLTRB(tasche.left + 0.8, brief.bottom + 1.2, tasche.right - 0.8, unten - 0.7), 1);
    } else {
      final rechts = g.width - (g.width > 118 ? 11 : 6), oben = math.max(11.2, frei.top - 4), b = rechts - 2;
      haus = Rect.fromLTRB(2, oben, 2 + b * 0.58, g.height * 0.8);
      tasche = Rect.fromLTRB(haus.right + 0.8, oben, rechts, g.height * 0.88);
      final hb = math.min(tasche.height * 0.4, (tasche.width - 6) / 1.72);
      brief = Rect.fromCenter(center: Offset(tasche.center.dx, tasche.top + 1.6 + hb / 2), width: hb * 1.72, height: hb);
      _reihen(Rect.fromLTRB(tasche.left + 0.8, brief.bottom + 1.4, tasche.right - 0.8, tasche.bottom - 0.8), n > 4 ? 2 : 1);
    }
    k = math.min(haus.height * 0.68 / 30, haus.width / 54);
    schwelle = Offset(haus.center.dx, haus.bottom - haus.height * 0.125);
    // Am Ende stehen alle Häuser klein nebeneinander.
    final sp = tueren > 4 ? 3 : 2, z = (tueren / sp).ceil();
    for (var i = 0; i < tueren; i++) {
      final r = i ~/ sp, inReihe = r == z - 1 ? tueren - r * sp : sp, m = math.min((haus.width - (sp - 1)) / sp / haus.width, (haus.height - (z - 1)) / z / haus.height), w = haus.width * m, h = haus.height * m;
      klein.add(Rect.fromLTWH(haus.center.dx - (inReihe * (w + 1) - 1) / 2 + (i - r * sp) * (w + 1), haus.center.dy - (z * (h + 1) - 1) / 2 + r * (h + 1), w, h));
    }
  }

  void _reihen(Rect r, int z) {
    final je = (n / z).ceil(), h = (r.height - (z - 1) * 0.6) / z;
    for (var i = 0; i < n; i++) {
      final reihe = i ~/ je, inReihe = reihe == z - 1 ? n - reihe * je : je, b = math.min(r.width / je, h * 1.3);
      plaetze.add(Rect.fromLTWH(r.center.dx - inReihe * b / 2 + (i - reihe * je) * b, r.top + reihe * (h + 0.6), b, h));
    }
    gross = math.min(plaetze.first.width / 11.6, h / 15.4);
  }

  static const teil = 0.58;

  final Size g;
  final int n, tueren;
  final bool hoch;
  late final Rect haus, tasche, brief;

  /// Ein Haus hat sein eigenes Maß: Die Tür ist fünfzehn breit und dreißig hoch, null ist die Mitte der Schwelle.
  late final double k, gross;
  late final Offset schwelle;
  final plaetze = <Rect>[], klein = <Rect>[];

  Offset vomHaus(double x, double y) => schwelle + Offset(x, y) * k;
  Offset get klingel => vomHaus(10.2, -15);

  /// Hier landet der Stempel.
  Offset get druck => Offset(brief.left + brief.width * 0.29, brief.center.dy + brief.height * 0.06);
  double get druckR => brief.height * 0.37;

  /// Wo ein Stempel steht, wenn ihn niemand hält: unten in der Mitte.
  Offset stand(int i) => Offset(plaetze[i].center.dx, plaetze[i].bottom - (plaetze[i].height - 15 * gross) / 2);
}

class Zustellmaler {
  Zustellmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tasche(c);
    });
    for (final t in s.tueren) {
      _haeuser.add(rastere(p.haus.size * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(-p.haus.left, -p.haus.top)
          ..translate(p.schwelle.dx, p.schwelle.dy)
          ..scale(p.k);
        _haus(c, t);
      }));
      _vorn.add(rastere(p.haus.size * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(p.schwelle.dx - p.haus.left, p.schwelle.dy - p.haus.top)
          ..scale(p.k);
        _davor(Stift(c, 1780 + t.nr), t);
      }));
      _blaetter.add(rastere(const Size(15, 30) * p.k * dichte, (c) {
        c
          ..scale(p.k * dichte)
          ..translate(7.5, 30);
        _tuerblatt(Stift(c, 60 + t.nr), t);
      }));
      _briefe.add(rastere(p.brief.size * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(-p.brief.left, -p.brief.top);
        _brief(c, t);
      }));
      final l = _wer(t);
      _leute.add(l == null ? null : Mime(l, 17 * p.k, dichte * 1.2, haut: parseHex(l.skin) ?? const Color(0xFFE0B89A)));
    }
    for (final x in s.stempel) {
      _stempel.add(rastere(Size(12, 16) * p.gross * dichte, (c) {
        c
          ..scale(p.gross * dichte)
          ..translate(6, 15.5);
        _stempelholz(Stift(c, 200 + x.nr), x);
      }));
      _druecke[x.was] = _druckbild(x.was);
    }
    if (s.frage != null) _druecke[s.gefragt] ??= _druckbild(s.gefragt);
  }

  final Zustellplan p;
  final ZustellSpiel s;
  final double dichte;
  late final ui.Image grund;
  final _haeuser = <ui.Image>[], _vorn = <ui.Image>[], _blaetter = <ui.Image>[], _briefe = <ui.Image>[], _stempel = <ui.Image>[];
  final _druecke = <Vorfall, ui.Image>{};
  final _leute = <Mime?>[];

  void dispose() {
    for (final b in [grund, ..._haeuser, ..._vorn, ..._blaetter, ..._briefe, ..._stempel, ..._druecke.values]) {
      b.dispose();
    }
    for (final m in _leute) {
      m?.dispose();
    }
  }

  static const _messing = Color(0xFFCFA452), _papier = Color(0xFFF3EBD8), _schnee = Color(0xFFE6ECF4), _tinte = Color(0xFF2E2A3A);
  static const _waende = [Color(0xFFC2A878), Color(0xFF8FA3B0), Color(0xFFBE8F7E), Color(0xFF9FAE94), Color(0xFFC9BDA2), Color(0xFF8E93B4), Color(0xFFB9A0A8)];
  static const _tuerfarben = [Color(0xFF3F6B5C), Color(0xFF8A4632), Color(0xFF37496B), Color(0xFF6B4A2C), Color(0xFF2F5F72), Color(0xFF6E5A2E), Color(0xFF54406A)];

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  static double auf(double t, double a, double b) {
    final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// Wer bei welchem Vorfall zu sehen ist.
  static LookDef? _wer(Posttuer t) => switch (t.was) {
    Vorfall.umzug => const LookDef(coat: '#6d5a86', skin: '#e6bfa2', hair: '#8d8178', hat: 'kopftuch', headColor: '#c98a3a', outfit: 'dress', gender: 'w', build: 'broad'),
    Vorfall.porto => const LookDef(coat: '#5a4433', skin: '#e2b896', hair: '#d8d4cc', gender: 'm', build: 'slim', clothing: 'Schlafrock', feature: 'Brille, weißer Bart'),
    Vorfall.verwischt => const LookDef(coat: '#3f6a72', skin: '#c99772', hair: '#2f221b', hat: 'bun', outfit: 'dress', gender: 'w'),
    Vorfall.schlaf => const LookDef(coat: '#cfd4e2', skin: '#e8c0a4', hair: '#a8683a', hat: 'cap', headColor: '#8fa6c8', gender: 'm', build: 'broad'),
    _ => null,
  };

  // ----------------------------------------------------------------- Das Haus

  static const _eigen = Rect.fromLTRB(-23.4, -24.6, -11.4, -9.4), _neben = Rect.fromLTRB(14.8, -24.6, 25.6, -9.4);

  void _haus(Canvas c, Posttuer t) {
    final st = Stift(c, 1700 + t.nr * 13), links = (p.haus.left - p.schwelle.dx) / p.k, rechts = -links, oben = (p.haus.top - p.schwelle.dy) / p.k, unten = (p.haus.bottom - p.schwelle.dy) / p.k;
    final wand = _waende[t.nr % _waende.length], andere = ton(_waende[(t.nr + 3) % _waende.length], -0.12);
    void mauer(Rect r, Color f) {
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [ton(f, -0.34), ton(f, -0.06), ton(f, -0.2)], const [0, 0.62, 1]));
      st.koernung(Path()..addRect(r), (r.width * r.height * 0.9).round(), ton(f, 0.2), ton(f, -0.4), r: 0.13);
      c.drawRect(Rect.fromLTRB(r.left, -4.4, r.right, 0), Paint()..color = ton(f, -0.46));
      st.strich(Offset(r.left, -4.4), Offset(r.right, -4.4), ton(f, 0.12), 0.3);
    }

    mauer(Rect.fromLTRB(links, oben, 12.9, 0.4), wand);
    mauer(Rect.fromLTRB(12.9, oben, rechts, 0.4), andere);
    c.drawRect(Rect.fromLTRB(12.6, oben, 13.3, 0), Paint()..color = const Color(0x66201812));
    // Weiter draußen (quer) noch ein Fenster auf jeder Seite.
    for (final x in [-36.0, 38.0]) {
      if (x.abs() - 6 < rechts) _fenster(st, Rect.fromCenter(center: Offset(x, -17), width: 11, height: 15.2), licht: x > 0, vorhang: 1);
    }
    _fenster(st, _neben, licht: true, vorhang: t.was == Vorfall.umzug ? 0.35 : 0.8);
    _eigenesFenster(st, t.was);
    // Der Türrahmen, darüber ein kleines Dach mit Schnee und eine Lampe.
    st
      ..koerper(Path()..addRect(const Rect.fromLTRB(-9, -31.4, 9, 0)), ton(wand, 0.42), h: 0.6)
      ..koerper(Path()..addRect(const Rect.fromLTRB(-7.5, -30, 7.5, 0)), const Color(0xFF1D1512), h: 0);
    final dach = Path()..moveTo(-11.4, -31.6)..lineTo(-9.6, -33.6)..lineTo(9.6, -33.6)..lineTo(11.4, -31.6)..close();
    st.koerper(dach, ton(wand, 0.24), h: 0.8);
    st.koerper(Path()..moveTo(-11.2, -32.6)..quadraticBezierTo(-10, -35.6, -4, -35)..quadraticBezierTo(2, -36.2, 6, -35)..quadraticBezierTo(10.6, -35.4, 11.2, -32.6)..quadraticBezierTo(4, -33.4, 0, -33)..quadraticBezierTo(-6, -33.6, -11.2, -32.6)..close(), _schnee, h: 0.5, tief: 0.12);
    for (var i = 0; i < 6; i++) {
      final x = -9.6 + i * 3.7 + st.z.zwischen(-0.6, 0.6), l = st.z.zwischen(0.9, 2.4);
      c.drawPath(vieleck([Offset(x - 0.36, -31.8), Offset(x + 0.36, -31.8), Offset(x, -31.8 + l)]), Paint()..color = const Color(0xB3DCEBF7));
    }
    // Hausnummer: ein Emailschild ohne Eile.
    st.koerper(ovalPfad(const Offset(-10.3, -25.6), 3.2, 2.5), const Color(0xFF2C4A7C), h: 0.3, glanz: 0.5);
    maleText(c, '${3 + t.nr * 4}', const Offset(-10.3, -25.6), 1.7, const Color(0xFFF6F1E4), schrift: MSchriftFamilie.titel);
    // Die Platte des Klingelzugs.
    st.metall(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(9.4, -18.6, 11, -12), const Radius.circular(0.7))), _messing, h: 0.3);
    _gehsteig(st, t, links, rechts, unten);
    // Abend: oben kühl, vor der Tür warm.
    final alles = Rect.fromLTRB(links, oben, rechts, unten);
    c
      ..drawRect(alles, Paint()..shader = ui.Gradient.linear(alles.topCenter, alles.bottomCenter, const [Color(0x8C16203C), Color(0x33202A48), Color(0x26202A48)], const [0, 0.5, 1]))
      ..drawRect(alles, Paint()..shader = ui.Gradient.radial(const Offset(0, -24), 26, const [Color(0x47FFC874), Color(0x1FFFB860), Color(0x00FFB860)], const [0, 0.5, 1]))
      ..drawRect(alles, Paint()..shader = ui.Gradient.radial(const Offset(0, -14), alles.longestSide * 0.66, const [Color(0x00000000), Color(0x00000000), Color(0x8A060814)], const [0, 0.62, 1]));
  }

  void _fenster(Stift st, Rect r, {required bool licht, double vorhang = 0, void Function(Canvas c)? drin}) {
    final c = st.c;
    st
      ..koerper(Path()..addRect(r.inflate(1.1)), const Color(0xFFD9D0BC), h: 0.5)
      ..koerper(Path()..addRect(Rect.fromLTRB(r.left - 2, r.bottom + 0.9, r.right + 2, r.bottom + 2.1)), const Color(0xFFCFC6B2), h: 0.5);
    c
      ..save()
      ..clipRect(r)
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, licht ? const [Color(0xFFFFDC96), Color(0xFFE9A95A)] : const [Color(0xFF39465A), Color(0xFF232B38)]));
    drin?.call(c);
    if (vorhang > 0) {
      for (final v in const [-1.0, 1.0]) {
        final b = r.width / 2 * vorhang, rand = v < 0 ? r.left : r.right, q = Path()..moveTo(rand, r.top)..lineTo(rand - v * b, r.top)..quadraticBezierTo(rand - v * b * 0.86, r.center.dy, rand - v * b * 0.72, r.bottom)..lineTo(rand, r.bottom)..close();
        c.drawPath(q, Paint()..color = licht ? const Color(0xD9F2E2C0) : const Color(0xFF5B5566));
        for (var i = 1; i < 4; i++) {
          st.strich(Offset(rand - v * b * i / 4, r.top), Offset(rand - v * b * i / 5, r.bottom), const Color(0x33402A18), 0.3);
        }
      }
    }
    c.restore();
    _sprossen(st, r);
  }

  void _sprossen(Stift st, Rect r) {
    st
      ..strich(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), const Color(0xFFD9D0BC), 0.8)
      ..strich(Offset(r.left, r.top + r.height * 0.36), Offset(r.right, r.top + r.height * 0.36), const Color(0xFFD9D0BC), 0.7);
    st.c.drawRect(r, _z(const Color(0x59302418), 0.3));
    // Schnee auf dem Sims.
    st.koerper(Path()..moveTo(r.left - 1.9, r.bottom + 1)..quadraticBezierTo(r.left, r.bottom - 0.7, r.center.dx - 2, r.bottom - 0.1)..quadraticBezierTo(r.right - 2, r.bottom - 0.9, r.right + 1.9, r.bottom + 1)..close(), _schnee, h: 0.2, tief: 0.1);
  }

  void _eigenesFenster(Stift st, Vorfall was) {
    const r = _eigen;
    switch (was) {
      case Vorfall.umzug:
        _fenster(st, r, licht: false, drin: (c) {
          c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF8C8A78), Color(0xFF5E5C52)]));
          // Wo das Bild hing, ist die Tapete noch jung.
          for (var i = 0; i < 8; i++) {
            st.strich(Offset(r.left + i * 1.7, r.top), Offset(r.left + i * 1.7, r.bottom), const Color(0x26302A1C), 0.5);
          }
          c.drawRect(const Rect.fromLTRB(-21.6, -18, -18, -13.2), Paint()..color = const Color(0xFFC9C4A6));
          st
            ..kreis(const Offset(-19.8, -18.5), 0.24, const Color(0xFF2A241C))
            ..strich(const Offset(-14.4, -24.6), const Offset(-14.4, -17), const Color(0xFF2A241C), 0.22)
            ..kreis(const Offset(-14.4, -16.2), 0.9, const Color(0xFFD9D4C0));
        });
      case Vorfall.trauer:
        _fenster(st, r, licht: false, vorhang: 1.04);
        st.koerper(eckPfad(Offset(r.center.dx - 2.6, r.bottom - 1.9), 1.5, 3.4, 0.2), const Color(0xFFF0E6CC), h: 0.2);
      case Vorfall.reise:
        _fenster(st, r, licht: false);
        for (final v in const [0, 1]) {
          _laden(st, Rect.fromLTWH(r.left + v * r.width / 2, r.top, r.width / 2, r.height));
        }
      case Vorfall.schlaf:
        _fenster(st, r, licht: false, drin: (c) => c.drawRect(r, Paint()..color = const Color(0xFF1B2236)));
      case Vorfall.porto:
        _fenster(st, r, licht: true, vorhang: 0.3, drin: (c) {
          for (var i = 0; i < 9; i++) {
            final x = -22.6 + i * 1.25, h = st.z.zwischen(4, 7.5);
            c.drawRect(Rect.fromLTRB(x, r.bottom - h, x + 1.1, r.bottom), Paint()..color = [const Color(0xFF8A4632), const Color(0xFF3F6B5C), const Color(0xFF6B4A2C), const Color(0xFF37496B)][i % 4].withValues(alpha: 0.8));
          }
        });
      case Vorfall.hund:
        _fenster(st, r, licht: true, vorhang: 0.7);
        // Jemand war mit der Nase an der Scheibe, und am Vorhang fehlt ein Stück.
        for (final (x, y) in const [(-19.0, -12.4), (-15.4, -13.2), (-17.2, -11.4)]) {
          st.kreis(Offset(x, y), 0.75, const Color(0x59FFFFFF));
        }
      case Vorfall.zurueck || Vorfall.verwischt:
        _fenster(st, r, licht: true, vorhang: was == Vorfall.zurueck ? 0.96 : 0.5);
    }
  }

  void _laden(Stift st, Rect r) {
    const f = Color(0xFF4C6E5C);
    st.koerper(Path()..addRect(r.deflate(0.15)), f, h: 0.3);
    for (var y = r.top + 1; y < r.bottom - 0.8; y += 1.15) {
      st.strich(Offset(r.left + 0.9, y), Offset(r.right - 0.9, y), ton(f, -0.42), 0.36);
    }
  }

  void _gehsteig(Stift st, Posttuer t, double links, double rechts, double unten) {
    final c = st.c;
    st.koerper(Path()..addRect(const Rect.fromLTRB(-9.6, -0.6, 9.6, 1.6)), const Color(0xFF9A948C), h: 0.5);
    final weg = Path()..moveTo(links, 0.6);
    for (var x = links; x < rechts; x += 5) {
      final m = (x + 2.5).abs() < 9 ? 1.4 : 0.2;
      weg.quadraticBezierTo(x + 2.5, m - 0.9, x + 5, m);
    }
    weg
      ..lineTo(rechts, unten)
      ..lineTo(links, unten)
      ..close();
    c.drawPath(weg, Paint()..shader = ui.Gradient.linear(Offset(0, 0.2), Offset(0, unten), const [Color(0xFFEFF3F8), Color(0xFFB9C6DA)]));
    if (t.was == Vorfall.umzug) {
      // Zwei Räder, einmal von der Tür weg und um die Ecke.
      for (final d in const [0.0, 1.3]) {
        st.linie(Path()..moveTo(1 - d, 1.8)..quadraticBezierTo(-1 - d, 3.4 + d * 0.4, links, 3.0 + d * 0.9), const Color(0x8C7C8CA8), 0.5);
      }
    } else {
      for (var i = 0; i < 6; i++) {
        c.drawOval(Rect.fromCenter(center: Offset(-3 - i * 3.6, 2.6 + (i.isEven ? 0 : 1) + i * 0.16), width: 1.9, height: 0.8), Paint()..color = const Color(0x59788AA8));
      }
    }
  }

  void _davor(Stift st, Posttuer t) {
    final c = st.c;
    switch (t.was) {
      case Vorfall.reise:
        // Zeitungen von acht Tagen und Milch, die schon Hüte trägt.
        for (var i = 0; i < 6; i++) {
          c
            ..save()
            ..translate(-3.6 + st.z.zwischen(-0.7, 0.7), 0.6 - i * 1.1)
            ..rotate(st.z.zwischen(-0.06, 0.06));
          _zeitungsrolle(st);
          c.restore();
        }
        for (final x in const [3.2, 5.0, 6.8]) {
          st
            ..glas(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x - 0.7, -2.6, x + 0.7, 1), const Radius.circular(0.4))), const Color(0xFFF4F1EA), dichte: 0.9)
            ..koerper(ovalPfad(Offset(x, -3), 1.7, 1.3), _schnee, h: 0.2, tief: 0.1);
        }
      case Vorfall.umzug:
        // Etwas Kleines ist vom Wagen gefallen.
        c
          ..save()
          ..translate(-10.6, 2.4)
          ..rotate(-0.4);
        st
          ..koerper(eckPfad(Offset.zero, 3, 1.5, 0.3), const Color(0xFFB9623A), h: 0.3)
          ..kreis(const Offset(-0.8, 0.9), 0.55, const Color(0xFF3A2A20))
          ..kreis(const Offset(0.9, 0.9), 0.55, const Color(0xFF3A2A20));
        c.restore();
      case Vorfall.zurueck:
        // Es ist nicht der erste, der hier wieder herauskam.
        for (final (x, w) in const [(-5.4, 0.3), (4.6, -0.5)]) {
          c
            ..save()
            ..translate(x, 2.2)
            ..rotate(w);
          _kleinbrief(st);
          c.restore();
        }
      default:
        break;
    }
  }

  void _zeitungsrolle(Stift st) {
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-4, -0.6, 4, 0.6), const Radius.circular(0.5))), const Color(0xFFDDD6C6), h: 0.3);
    st
      ..strich(const Offset(-3, -0.1), const Offset(2.6, -0.1), const Color(0x66302A24), 0.16)
      ..strich(const Offset(0.4, -0.6), const Offset(0.4, 0.6), const Color(0xFF8A6A3E), 0.4);
  }

  static void _kleinbrief(Stift st) {
    st.papier(eckPfad(Offset.zero, 6.2, 3.9, 0.15), _papier, h: 0.3, fasern: 0);
    st
      ..linie(Path()..moveTo(-3, -1.8)..lineTo(0, 0.5)..lineTo(3, -1.8), const Color(0x806A5A40), 0.18)
      ..kreis(const Offset(2.2, -1.1), 0.5, const Color(0xFF9A6A3A));
  }

  void _tuerblatt(Stift st, Posttuer t) {
    final f = _tuerfarben[t.nr % _tuerfarben.length];
    maleHolz(st, Path()..addRect(const Rect.fromLTRB(-7.5, -30, 7.5, 0)), f, h: 0);
    for (final r in const [Rect.fromLTRB(-5.8, -28.2, -0.7, -17.4), Rect.fromLTRB(0.7, -28.2, 5.8, -17.4), Rect.fromLTRB(-5.8, -10.8, -0.7, -2), Rect.fromLTRB(0.7, -10.8, 5.8, -2)]) {
      st
        ..koerper(Path()..addRect(r), ton(f, -0.16), h: 0)
        ..koerper(Path()..addRect(r.deflate(0.7)), ton(f, 0.1), h: 0.3);
    }
    // Der Schlitz für die Post.
    st.metall(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-4.2, -15.6, 4.2, -12.8), const Radius.circular(0.5))), _messing, h: 0.3);
    st.koerper(Path()..addRect(const Rect.fromLTRB(-3.4, -14.9, 3.4, -13.9)), const Color(0xFF17110D), h: 0);
    maleKnauf(st, const Offset(5.9, -14.2), 0.9, farbe: _messing);
    switch (t.was) {
      case Vorfall.trauer:
        _schleife(st);
      case Vorfall.reise:
        st.papier(gedreht(eckPfad(Offset.zero, 6.4, 5), 0.05, const Offset(0, -22.4)), _papier, h: 0.3, fasern: 0);
        st.c
          ..save()
          ..translate(0, -22.3)
          ..rotate(0.05)
          ..scale(2);
        zeichen(st.c, Vorfall.reise, const Color(0xFFD08A1E));
        st.c.restore();
        st.kreis(const Offset(0, -24.6), 0.34, const Color(0xFFB8502E));
      case Vorfall.hund:
        for (var i = 0; i < 7; i++) {
          final x = -4.4 + i * 1.3 + st.z.zwischen(-0.3, 0.3);
          st.strich(Offset(x, -5.6 + st.z.zwischen(-1, 1)), Offset(x + 0.5, -1.6), ton(f, 0.4), 0.2);
        }
      case Vorfall.verwischt:
        st.linie(Path()..addOval(Rect.fromCircle(center: const Offset(0, -22.6), radius: 2.7)), const Color(0xFF7A5434), 1.1);
        for (var i = 0; i < 9; i++) {
          st.kreis(const Offset(0, -22.6) + Offset.fromDirection(i * 0.7, 2.7), 0.42, i.isEven ? const Color(0xFFC4572F) : const Color(0xFFE0B25A));
        }
      default:
        break;
    }
  }

  void _schleife(Stift st) {
    const f = Color(0xFF22202A);
    const m = Offset(0, -22.8);
    for (final v in const [-1.0, 1.0]) {
      st
        ..koerper(Path()..moveTo(m.dx, m.dy)..quadraticBezierTo(m.dx + v * 1.6, m.dy + 4, m.dx + v * 2.6, m.dy + 7.4)..lineTo(m.dx + v * 0.8, m.dy + 6.6)..quadraticBezierTo(m.dx + v * 0.4, m.dy + 3, m.dx - v * 0.3, m.dy)..close(), f, h: 0.3, glanz: 0.24)
        ..koerper(Path()..moveTo(m.dx, m.dy)..cubicTo(m.dx + v * 1.4, m.dy - 3.6, m.dx + v * 5.4, m.dy - 3.2, m.dx + v * 4.6, m.dy)..cubicTo(m.dx + v * 5, m.dy + 2.6, m.dx + v * 1.4, m.dy + 2.2, m.dx, m.dy)..close(), f, h: 0.4, glanz: 0.3);
    }
    st.koerper(ovalPfad(m, 1.7, 1.9), f, h: 0.3, glanz: 0.3);
  }

  // ------------------------------------------------------------- Was geschieht

  /// Das Haus [nr] mit allem, was [e] Sekunden nach dem Klingeln geschieht (unter null: noch nichts). [zug] ist, wie weit am Griff gezogen ist.
  void haus(Canvas c, int nr, double e, double t, {double dx = 0, double zug = 0, double glimmt = 0}) {
    final tuer = s.tueren[nr], st = Stift(c, 900 + nr);
    c
      ..save()
      ..clipRect(p.haus)
      ..translate(dx, 0);
    bild(c, _haeuser[nr], p.haus);
    c
      ..translate(p.schwelle.dx, p.schwelle.dy)
      ..scale(p.k);
    _geschieht(c, st, tuer, e, t);
    if (tuer.was != Vorfall.reise) _bildVorn(c, nr);
    // Der Griff zum Ziehen.
    final y = -15.6 + zug * 2;
    if (glimmt > 0) c.drawCircle(Offset(10.2, y + 1), 3.1, Paint()..shader = ui.Gradient.radial(Offset(10.2, y + 1), 3.1, [Color.fromRGBO(255, 220, 140, 0.7 * glimmt), const Color(0x00FFDC8C)]));
    st
      ..strich(const Offset(10.2, -17.8), Offset(10.2, y), const Color(0xFF8A6A34), 0.4)
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(10.2, y + 1), width: 2.5, height: 1.3), const Radius.circular(0.6))), _messing, h: 0.4);
    c.restore();
  }

  /// Was vor der Tür liegt, auch wenn dahinter jemand steht.
  void _bildVorn(Canvas c, int nr) => bild(c, _vorn[nr], Rect.fromLTWH((p.haus.left - p.schwelle.dx) / p.k, (p.haus.top - p.schwelle.dy) / p.k, p.haus.width / p.k, p.haus.height / p.k));

  void _blattAuf(Canvas c, int nr, double o, {void Function()? dahinter}) {
    const r = Rect.fromLTRB(-7.5, -30, 7.5, 0);
    if (o > 0) {
      c
        ..save()
        ..clipRect(r);
      dahinter?.call();
      c.restore();
    }
    final w = math.cos(o * 1.5);
    c
      ..save()
      ..translate(-7.5, 0)
      ..scale(w, 1)
      ..translate(7.5, 0);
    bild(c, _blaetter[nr], r);
    if (o > 0) c.drawRect(r, Paint()..color = Color.fromRGBO(10, 8, 12, 0.4 * o));
    c.restore();
  }

  /// Der Flur hinter der Tür.
  void _flur(Canvas c, {required bool warm}) {
    const r = Rect.fromLTRB(-7.5, -30, 7.5, 0);
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(const Offset(1, -22), 24, warm ? const [Color(0xFFF2C781), Color(0xFFB07A46), Color(0xFF5E3C24)] : const [Color(0xFFA9A68E), Color(0xFF6E6C5E), Color(0xFF3A3932)], const [0, 0.5, 1]))
      ..drawPath(vieleck(const [Offset(-4.4, -6), Offset(4.4, -6), Offset(7.5, 0), Offset(-7.5, 0)]), Paint()..color = warm ? const Color(0xFF6E4A2C) : const Color(0xFF6A5C48));
    for (final x in const [-2.6, -0.9, 0.9, 2.6]) {
      c.drawLine(Offset(x, -6), Offset(x * 1.7, 0), _z(const Color(0x59201408), 0.16));
    }
  }

  /// Jemand steht in der Tür, bis zu den Pantoffeln.
  void _steht(Canvas c, Stift st, int nr, Haltung h, {VoidCallback? davor}) {
    final m = _leute[nr]!, l = _wer(s.tueren[nr])!, f = parseHex(l.coat) ?? const Color(0xFF3A3A44);
    st
      ..koerper(ovalPfad(const Offset(-2.2, -0.9), 3.2, 1.5), const Color(0xFF7A3E32), h: 0.2)
      ..koerper(ovalPfad(const Offset(2.2, -0.9), 3.2, 1.5), const Color(0xFF7A3E32), h: 0.2)
      ..koerper(Path()..moveTo(-3.6, -13)..lineTo(3.6, -13)..quadraticBezierTo(4.6, -6, 5.2, -1.6)..quadraticBezierTo(0, -0.7, -5.2, -1.6)..quadraticBezierTo(-4.6, -6, -3.6, -13)..close(), ton(f, -0.08), h: 0.2);
    m.male(c, const Offset(-8.5, -27.4), 17, h, davor: davor);
  }

  void _geschieht(Canvas c, Stift st, Posttuer t, double e, double zeit) {
    final nr = t.nr;
    switch (t.was) {
      case Vorfall.umzug:
        _blattAuf(c, nr, e < 0 ? 0 : auf(e, 0.7, 1.7) * 0.9, dahinter: () {
          _flur(c, warm: false);
          // Nur ein Haken, und an der Wand noch hell, was einmal dort hing.
          c.drawRect(const Rect.fromLTRB(-1, -21, 3.4, -15), Paint()..color = const Color(0x59F2EDD0));
          st.kreis(const Offset(1.2, -21.6), 0.26, const Color(0xFF2A241C));
        });
        final da = e < 0 ? 0.0 : auf(e, 1.7, 2.3);
        if (da <= 0) return;
        _amFenster(c, st, nr, _neben, da, (m) {
          final zeigt = auf(e, 2.3, 2.8), wippt = zeigt * math.sin(e * 6) * 2, h = ruhe(m, zeit);
          return h
            ..a = Offset.lerp(h.a, Offset(-10 - wippt, 78), zeigt)!
            ..ha = Hand.mische(h.ha, Hand.zeigt.mit(w: -math.pi / 2), zeigt)
            ..ea = Offset.lerp(h.ea, const Offset(0.9, 0.5), zeigt)!
            ..mund = e < 4.2 ? (0.4 + 0.4 * math.sin(e * 13)).clamp(0, 1) : 0
            ..miene = 'froh';
        });
      case Vorfall.zurueck:
        _blattAuf(c, nr, 0);
        if (e < 0) return;
        // Hinein, heraus, hinein, heraus. Der dritte Versuch landet im Schnee.
        final d = e < 1.0 ? 1 - auf(e, 0.5, 0.85) : (e < 1.55 ? auf(e, 1.2, 1.35) * 0.8 : (e < 2.4 ? 0.8 * (1 - auf(e, 1.6, 1.9)) : (e < 3.0 ? auf(e, 2.4, 2.5) * 0.9 : -1.0)));
        if (e < 0.5) {
          _brieflein(c, st, Offset(0, -9 + 12 * (1 - auf(e, 0, 0.45))), 0);
        } else if (d > 0.02) {
          c
            ..save()
            ..clipRect(const Rect.fromLTRB(-5, -14.4, 5, 2))
            ..translate(0, -14.4 + 3.9 * d - 1.9);
          _kleinbrief(st);
          c.restore();
        } else if (d < 0) {
          final f = auf(e, 3.0, 3.6);
          _brieflein(c, st, Offset(2.4 * f, -12.2 + 14.6 * f * f), 1.9 * f);
        }
        // Dann kommt noch ein Finger hinterher.
        final finger = auf(e, 3.7, 4.0) * (1 - auf(e, 5.0, 5.3));
        if (finger > 0) {
          final w = math.sin(e * 14) * 0.4;
          c
            ..save()
            ..clipRect(const Rect.fromLTRB(-6, -24, 6, -13.6))
            ..translate(-0.4, -14.2 + 5 * (1 - finger));
          st.strang(Path()..moveTo(0, 1)..lineTo(0, -2), const Color(0xFF6B5A7E), 2.6);
          c.rotate(w * 0.5);
          st
            ..koerper(ovalPfad(const Offset(0, -3.2), 2.7, 2.6), const Color(0xFFE6BFA2), h: 0.3)
            ..strang(Path()..moveTo(-0.5, -4)..lineTo(-0.7, -7), const Color(0xFFE6BFA2), 1.05);
          c.restore();
        }
      case Vorfall.trauer:
        _blattAuf(c, nr, 0);
        final f = Offset(_eigen.center.dx - 2.6, _eigen.bottom - 4), w = math.sin(zeit * 5) * 0.12 + (e > 1.9 && e < 2.7 ? math.sin(e * 24) * 0.4 : 0);
        c
          ..drawCircle(f, 5, Paint()..shader = ui.Gradient.radial(f, 5, const [Color(0x8CFFC05A), Color(0x00FFC05A)]))
          ..drawPath(Path()..moveTo(f.dx - 0.55, f.dy + 0.4)..quadraticBezierTo(f.dx - 0.5, f.dy - 0.9, f.dx + w, f.dy - 2.2)..quadraticBezierTo(f.dx + 0.6, f.dy - 0.8, f.dx + 0.55, f.dy + 0.4)..close(), Paint()..color = const Color(0xFFFFD67A));
        // Wer es begriffen hat, nimmt die Mütze ab.
        final m = e < 0 ? 0.0 : auf(e, 2.7, 3.5);
        if (m > 0) {
          c
            ..save()
            ..translate(0, 1.6 + 9 * (1 - m))
            ..scale(0.62);
          maleFundstueck(c, 'schirmmuetze', 5);
          c.restore();
        }
      case Vorfall.porto:
        _blattAuf(c, nr, e < 0 ? 0 : auf(e, 0.5, 1.2) * 0.94, dahinter: () {
          _flur(c, warm: true);
          final m = _leute[nr]!, h = ruhe(m, zeit), l = auf(e, 1.4, 1.9), r = auf(e, 2.0, 2.5), knopf = auf(e, 3.4, 3.9);
          h
            ..a = Offset.lerp(h.a, const Offset(17, 108), l)!
            ..ha = Hand.mische(h.ha, Hand.spitz.mit(w: math.pi * 0.94), l)
            ..b = Offset.lerp(Offset.lerp(h.b, const Offset(83, 108), r)!, const Offset(74, 60), knopf)!
            ..hb = Hand.mische(Hand.mische(h.hb, Hand.spitz.mit(w: -math.pi * 0.94, d: -1), r), Hand.spitz.mit(w: 0.1, d: -1), knopf)
            ..miene = knopf > 0.5 ? 'froh' : (l > 0.5 ? 'traurig' : 'ruhig');
          _steht(c, st, nr, h, davor: () {
            // Das Futter der Taschen hängt heraus.
            for (final (v, w) in [(-1.0, l), (1.0, r * (1 - 0.3 * knopf))]) {
              if (w > 0.02) st.koerper(Path()..moveTo(50 + v * 24, 99)..lineTo(50 + v * 33, 104)..quadraticBezierTo(50 + v * 36, 104 + 14 * w, 50 + v * 29, 104 + 15 * w)..quadraticBezierTo(50 + v * 22, 104 + 9 * w, 50 + v * 24, 99)..close(), const Color(0xFFF3EBD8), h: 1);
            }
          });
          if (knopf > 0.3) {
            final o = m.imBild(const Offset(74, 49), const Offset(-8.5, -27.4), 17);
            st.koerper(kreisPfad(o, 1.1), const Color(0xFF3A6A8C), h: 0.2, glanz: 0.4);
            for (final (x, y) in const [(-0.3, -0.3), (0.3, -0.3), (-0.3, 0.3), (0.3, 0.3)]) {
              st.kreis(o + Offset(x, y), 0.14, const Color(0xFF17303F));
            }
          }
        });
        // Eine Motte zieht aus.
        final fort = (e - 2.1) / 2.4;
        if (fort > 0 && fort < 1) {
          final o = Offset(-6 - 12 * fort + math.sin(e * 5) * 1.4, -9 - 16 * fort + math.sin(e * 7) * 1.2), fl = 0.4 + 0.6 * math.sin(e * 30).abs();
          for (final v in const [-1.0, 1.0]) {
            c.drawPath(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + v * 1.6 * fl, o.dy - 1.5, o.dx + v * 1.5 * fl, o.dy + 0.4)..close(), Paint()..color = const Color(0xFFE4D8BC));
          }
        }
      case Vorfall.hund:
        _blattAuf(c, nr, e < 0 ? 0 : auf(e, 0.6, 0.9) * 0.9, dahinter: () {
          _flur(c, warm: true);
          _dackelauf(c, st, e, zeit);
        });
      case Vorfall.reise:
        _blattAuf(c, nr, 0);
        _bildVorn(c, nr);
        // Die Zeitung von heute rutscht vom Stapel, und dann kommt noch der Schnee vom Dach.
        final f = e < 0 ? 0.0 : auf(e, 0.7, 1.3), o = Offset(-3.6 - 5 * f, -6 + 7.4 * f * f);
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(-0.4 * math.sin(f * math.pi) - 0.12 * f);
        _zeitungsrolle(st);
        c.restore();
        if (e > 1.8) {
          final s = ((e - 1.8) / 0.5).clamp(0.0, 1.0), y = -31 + 25.4 * s * s, platt = auf(e, 2.3, 2.5);
          st.koerper(ovalPfad(Offset(-3.4, y - 1.2 * (1 - platt)), 6 + 4 * platt, 3.4 - 0.9 * platt), _schnee, h: 0.4, tief: 0.12);
          if (platt > 0 && platt < 1) {
            for (var i = 0; i < 8; i++) {
              st.kreis(const Offset(-3.4, -5.4) + Offset.fromDirection(-0.3 - i * 0.36, 4 + 5 * platt), 0.5 * (1 - platt * 0.6), _schnee);
            }
          }
        }
      case Vorfall.verwischt:
        _blattAuf(c, nr, e < 0 ? 0 : auf(e, 0.5, 1.2) * 0.94, dahinter: () {
          _flur(c, warm: true);
          final m = _leute[nr]!, h = ruhe(m, zeit), nimmt = auf(e, 1.3, 1.8), dreht = auf(e, 2.0, 2.5) + auf(e, 2.9, 3.3), zuckt = auf(e, 3.8, 4.2);
          final mitte = Offset(50, 88 - 14 * auf(e, 2.0, 2.5));
          h
            ..a = Offset.lerp(Offset.lerp(h.a, mitte + const Offset(-20, 2), nimmt)!, const Offset(12, 80), zuckt)!
            ..b = Offset.lerp(Offset.lerp(h.b, mitte + const Offset(20, 2), nimmt)!, const Offset(88, 80), zuckt)!
            ..ha = Hand.mische(Hand.mische(h.ha, Hand.spitz.mit(w: 0.9), nimmt), Hand.offen.mit(w: -1.1), zuckt)
            ..hb = Hand.mische(Hand.mische(h.hb, Hand.spitz.mit(w: -0.9, d: -1), nimmt), Hand.offen.mit(w: 1.1, d: -1), zuckt)
            ..kopf = 0.16 * math.sin(dreht * math.pi) + 0.1 * zuckt
            ..miene = zuckt > 0.5 ? 'hoch' : (nimmt > 0.5 ? 'schief' : 'ruhig');
          _steht(c, st, nr, h, davor: nimmt < 0.3 || zuckt > 0.4
              ? null
              : () {
                  c
                    ..save()
                    ..translate(mitte.dx, mitte.dy)
                    ..rotate(dreht * math.pi)
                    ..scale(6.4);
                  _kleinbrief(st);
                  c.drawOval(Rect.fromCenter(center: const Offset(-0.4, 0.6), width: 3.4, height: 1.7), Paint()..color = const Color(0x803A4A8C));
                  c.restore();
                });
        });
      case Vorfall.schlaf:
        _blattAuf(c, nr, 0);
        final o = e < 0 ? 0.0 : auf(e, 0.9, 1.4) * (1 - auf(e, 4.0, 4.5));
        if (o > 0) {
          _amFenster(c, st, nr, _eigen, 1, (m) {
            final gaehnt = auf(e, 1.8, 2.2) * (1 - auf(e, 3.0, 3.3));
            return ruhe(m, zeit)
              ..lid = 1
              ..mund = gaehnt
              ..kopf = 0.12 * math.sin(e * 1.6)
              ..nick = auf(e, 3.3, 3.8) * 1.4
              ..miene = 'ruhig';
          });
        }
        for (final v in const [-1.0, 1.0]) {
          c
            ..save()
            ..translate(v < 0 ? _eigen.left : _eigen.right, 0)
            ..scale(math.cos(o * 2.3) * -v, 1);
          _laden(st, Rect.fromLTWH(0, _eigen.top, _eigen.width / 2, _eigen.height));
          c.restore();
        }
        if (o < 0.3) {
          for (var i = 0; i < 3; i++) {
            final x = (zeit * 0.42 + i / 3) % 1;
            maleText(c, 'Z', Offset(_eigen.center.dx + 1 + 6 * x + math.sin(x * 7), _eigen.top + 3 - 11 * x), 2 + 2.4 * x, Color.fromRGBO(220, 230, 255, math.sin(x * math.pi) * 0.9), schrift: MSchriftFamilie.titel);
          }
        }
    }
  }

  void _brieflein(Canvas c, Stift st, Offset o, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    _kleinbrief(st);
    c.restore();
  }

  void _amFenster(Canvas c, Stift st, int nr, Rect r, double da, Haltung Function(Mime m) wie) {
    final m = _leute[nr]!, h = wie(m), o = Offset(r.center.dx - 8, r.top - 1 + 12 * (1 - da));
    c
      ..drawRect(r, Paint()..color = const Color(0xFFE2AE66))
      ..save()
      ..clipRect(r);
    m.male(c, o, 16, h, arme: false);
    c.restore();
    c
      ..save()
      ..clipRect(Rect.fromLTRB(r.left - 40, r.top, r.right, r.bottom));
    m.male(c, o, 16, h, leib: false);
    c.restore();
    st.c.drawRect(r, _z(const Color(0xFFD9D0BC), 0.6));
  }

  /// Ein Hund, der Post für ein Spielzeug hält.
  void _dackelauf(Canvas c, Stift st, double e, double t) {
    const fell = Color(0xFFA0683A), hell = Color(0xFFD9A874), dunkel = Color(0xFF5A3820);
    final kommt = auf(e, 0.8, 1.2), bellt = e < 2 ? math.max(0.0, math.sin((e - 1) * 14)) * (e > 1 ? 1 : 0) : 0.0, hat = auf(e, 2.1, 2.3), zerrt = hat * (1 - auf(e, 3.8, 4.1));
    c
      ..save()
      ..translate(0, 1 - 1.2 * bellt + 12 * (1 - kommt))
      ..scale(1.12);
    // Der Schwanz wedelt immer.
    final w = math.sin(t * 13) * 0.7;
    st.strang(Path()..moveTo(3, -5)..quadraticBezierTo(6, -7, 5.4 + w * 2.4, -11), fell, 1.1);
    st
      ..koerper(Path()..moveTo(-3.4, 0)..quadraticBezierTo(-4.4, -7, -2, -10)..lineTo(2, -10)..quadraticBezierTo(4.4, -7, 3.4, 0)..close(), fell, h: 0.4)
      ..koerper(ovalPfad(const Offset(0, -4), 3.6, 6), hell, h: 0)
      ..koerper(ovalPfad(const Offset(-2.2, -0.7), 2.4, 1.6), fell, h: 0.3)
      ..koerper(ovalPfad(const Offset(2.2, -0.7), 2.4, 1.6), fell, h: 0.3);
    c
      ..translate(0, -12.4)
      ..rotate(zerrt * math.sin(e * 17) * 0.3 + 0.08 * math.sin(t * 1.6));
    for (final v in const [-1.0, 1.0]) {
      st.koerper(Path()..moveTo(v * 2.6, -2.8)..cubicTo(v * 5.6, -2.8 - bellt, v * 5.8, 2.4 - bellt * 2, v * 4.4, 3.8 - bellt * 2)..quadraticBezierTo(v * 3, 3, v * 2.6, 0)..close(), dunkel, h: 0.4);
    }
    st
      ..koerper(ovalPfad(const Offset(0, -0.6), 7, 6.6), fell, h: 0.3)
      ..koerper(ovalPfad(Offset(0, 1.5 - bellt * 0.4), 4.4, 3.4), hell, h: 0.2);
    if (bellt > 0.1 || (e > 4.1 && hat == 1)) st.koerper(ovalPfad(Offset(0, 3 + bellt * 0.6), 2.2, 0.8 + bellt * 1.4), const Color(0xFF7A3438), h: 0);
    if (e > 4.1) st.koerper(ovalPfad(const Offset(0.3, 3.9), 1.2, 2), const Color(0xFFE08A8A), h: 0.1);
    st
      ..koerper(ovalPfad(Offset(0, 0.5 - bellt * 0.4), 1.8, 1.2), const Color(0xFF201612), h: 0.1, glanz: 0.6)
      ..kreis(const Offset(-1.6, -1.4), 0.55, const Color(0xFF201612))
      ..kreis(const Offset(1.6, -1.4), 0.55, const Color(0xFF201612))
      ..kreis(const Offset(-1.45, -1.6), 0.17, const Color(0xFFFFFFFF))
      ..kreis(const Offset(1.75, -1.6), 0.17, const Color(0xFFFFFFFF));
    if (hat > 0 && e <= 4.1) {
      c
        ..save()
        ..translate(0, 3.4)
        ..rotate(0.14);
      _kleinbrief(st);
      c.restore();
    }
    c.restore();
  }

  /// Schnee fällt vor dem Haus.
  void schnee(Canvas c, double t, double dx) {
    final r = p.haus, m = Paint()..color = const Color(0xB3FFFFFF);
    c
      ..save()
      ..clipRect(r);
    for (var i = 0; i < 34; i++) {
      final v = 0.05 + (i * 37 % 11) * 0.006, y = (t * v + i * 0.618) % 1, x = (i * 0.381 + 0.02 * math.sin(t * 0.8 + i) + dx / r.width * (0.6 + (i % 3) * 0.3)) % 1;
      c.drawCircle(Offset(r.left + x * r.width, r.top + y * r.height), 0.16 + (i % 4) * 0.07, m);
    }
    c.restore();
  }

  /// Am Ende alle Häuser klein, so wie sie zuletzt aussahen.
  void klein(Canvas c, int i, double t, {double glimmt = 0, double da = 1}) {
    final r = p.klein[i], m = r.width / p.haus.width;
    c
      ..save()
      ..translate(r.left, r.top + (1 - da) * 4)
      ..scale(m)
      ..translate(-p.haus.left, -p.haus.top);
    haus(c, i, s.tueren[i].was.dauer + 1, t);
    c.restore();
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5)), _z(glimmt > 0 ? Color.fromRGBO(255, 214, 120, 0.4 + 0.6 * glimmt) : const Color(0xFF1C1512), glimmt > 0 ? 0.9 : 0.6));
  }

  // ------------------------------------------------------------ Brief und Tasche

  void _tasche(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 1801), r = p.tasche;
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.haus.center, alles.longestSide * 0.7, const [Color(0xFF1E2438), Color(0xFF11141F), Color(0xFF08090E)], const [0, 0.55, 1]));
    const f = Color(0xFF7A4E30);
    final q = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.8)));
    st
      ..koerper(q, f, h: 0.8, glanz: 0.12)
      ..koernung(q, (r.width * r.height * 1.4).round(), ton(f, 0.18), ton(f, -0.36), r: 0.12);
    // Naht rundherum.
    final innen = r.deflate(0.9), w = _z(const Color(0xB3E4C48C), 0.2);
    for (var x = innen.left + 0.4; x < innen.right - 0.6; x += 1.1) {
      c
        ..drawLine(Offset(x, innen.top), Offset(x + 0.6, innen.top), w)
        ..drawLine(Offset(x, innen.bottom), Offset(x + 0.6, innen.bottom), w);
    }
    for (var y = innen.top + 0.4; y < innen.bottom - 0.6; y += 1.1) {
      c
        ..drawLine(Offset(innen.left, y), Offset(innen.left, y + 0.6), w)
        ..drawLine(Offset(innen.right, y), Offset(innen.right, y + 0.6), w);
    }
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(alles.center, alles.longestSide * 0.7, const [Color(0x00000000), Color(0x00000000), Color(0x73030204)], const [0, 0.62, 1]));
  }

  void _brief(Canvas c, Posttuer t) {
    final r = p.brief, st = Stift(c, 1850 + t.nr), h = r.height;
    st.papier(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.2), const Radius.circular(0.3))), [_papier, const Color(0xFFE9E4D6), const Color(0xFFEFE2C6), const Color(0xFFE3E6E4)][t.nr % 4], h: 0.4, fasern: 40);
    final x = r.left + r.width * 0.53, b = r.width * 0.42;
    maleText(c, t.name, Offset(x + b / 2, r.top + h * 0.55), h * 0.13, _tinte, breite: b, schrift: MSchriftFamilie.papierHand, zeilen: 2, zeile: 1.05);
    for (final (i, l) in const [0.86, 0.6].indexed) {
      final y = r.top + h * (0.76 + i * 0.1), q = Path()..moveTo(x + b * (1 - l) / 2, y);
      for (var k = 0; k < 9; k++) {
        final xx = x + b * (1 - l) / 2 + b * l * (k + 1) / 9;
        q.quadraticBezierTo(xx - b * l / 18, y + (k.isEven ? -1 : 1) * h * 0.034, xx, y);
      }
      st.linie(q, _tinte.withValues(alpha: 0.75), h * 0.018);
    }
    // Die Marke, oder eben keine.
    final m = Rect.fromLTWH(r.right - h * 0.36, r.top + h * 0.09, h * 0.27, h * 0.32);
    if (t.was == Vorfall.porto) {
      c.drawRect(m, _z(const Color(0x40604830), h * 0.01));
    } else {
      st
        ..papier(Path()..addRect(m), const Color(0xFFF8F2E2), h: 0.15, fasern: 0)
        ..koerper(Path()..addRect(m.deflate(h * 0.025)), [const Color(0xFF7C8E5A), const Color(0xFFA8664A), const Color(0xFF5A7896), const Color(0xFF8A6A9A)][(t.nr * 3 + 1) % 4], h: 0)
        ..kreis(m.center - Offset(0, h * 0.02), h * 0.06, const Color(0x99FFF6E0))
        ..koerper(ovalPfad(m.center + Offset(0, h * 0.09), h * 0.15, h * 0.09), const Color(0x99FFF6E0), h: 0);
    }
    if (t.was == Vorfall.verwischt) {
      // Eine Schneeflocke zu viel.
      for (var i = 0; i < 5; i++) {
        final o = Offset(x + b * (0.2 + 0.15 * i), r.top + h * (0.56 + 0.07 * (i % 3)));
        c.drawOval(Rect.fromCenter(center: o, width: b * 0.4, height: h * 0.26), Paint()..color = const Color(0x8C49548E)..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.045));
      }
    }
  }

  /// Der Brief zur Tür [nr], [weg] ist, wie weit er schon in der Tasche verschwunden ist.
  void brief(Canvas c, int nr, double weg) {
    final r = p.brief.shift(Offset(0, weg * weg * p.brief.height * 0.9));
    if (weg >= 1) return;
    c
      ..save()
      ..clipRect(p.tasche);
    Stift(c, 3).schatten(Path()..addRect(r.deflate(0.3)), h: 0.7, staerke: 0.5 * (1 - weg) * (1 - weg));
    bild(c, _briefe[nr], r, 1 - weg);
    c.restore();
  }

  void abdruck(Canvas c, Vorfall was, Offset o, double r, double w, double da) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    bild(c, _druecke[was]!, Rect.fromCircle(center: Offset.zero, radius: r), da);
    c.restore();
  }

  ui.Image _druckbild(Vorfall was) {
    final r = p.druckR;
    return rastere(Size.square(2 * r) * dichte, (c) {
      c
        ..scale(dichte * r)
        ..translate(1, 1);
      final f = Color(was.farbe), alles = Rect.fromCircle(center: Offset.zero, radius: 1.1);
      c
        ..saveLayer(alles, Paint())
        ..drawCircle(Offset.zero, 0.93, _z(f, 0.055))
        ..drawCircle(Offset.zero, 0.82, _z(f, 0.022))
        ..save()
        ..scale(0.66);
      zeichen(c, was, f);
      c.restore();
      // Kein Stempel drückt überall gleich.
      final z = MaterialZufall(40 + was.index);
      for (var i = 0; i < 240; i++) {
        c.drawCircle(Offset(z.zwischen(-1, 1), z.zwischen(-1, 1)), z.zwischen(0.006, 0.026), Paint()..blendMode = BlendMode.dstOut..color = const Color(0xB3000000));
      }
      c.restore();
    });
  }

  /// Die halben Umschläge vom Schluss, alle mit demselben Stempel.
  void halbe(Canvas c, double da, double t) {
    final n = s.frage!['zahl'] is num ? (s.frage!['zahl']! as num).round() : 1, r = p.brief, h = r.height * 0.96, b = h * 0.86, abstand = n < 2 ? 0.0 : math.min(b * 1.06, (p.tasche.width - b - 3) / (n - 1)), st = Stift(c, 1900);
    for (var i = 0; i < n; i++) {
      final x = r.center.dx + (i - (n - 1) / 2) * abstand, d = auf(da, i * 0.12, 0.5 + i * 0.12);
      c
        ..save()
        ..translate(x, r.center.dy + (1 - d) * 5)
        ..rotate(const [-0.07, 0.05, -0.03, 0.08][i % 4]);
      final q = Path()..moveTo(-b / 2, -h / 2)..lineTo(b * 0.4, -h / 2);
      final z = MaterialZufall(70 + i);
      for (var k = 1; k <= 9; k++) {
        q.lineTo(b * 0.4 + z.zwischen(-0.09, 0.07) * b, -h / 2 + h * k / 9);
      }
      q
        ..lineTo(-b / 2, h / 2)
        ..close();
      st.schatten(q, h: 0.4);
      c
        ..save()
        ..clipPath(q)
        ..drawPath(q, Paint()..color = const Color(0xFFEFE6D0))
        ..drawPath(q, _z(const Color(0x99402614), h * 0.09)..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.03));
      st.schrift(Rect.fromLTRB(-b * 0.4, h * 0.2, b * 0.3, h * 0.42), 2, const Color(0xB32E2A3A), breite: 0.16);
      c.restore();
      abdruck(c, s.gefragt, Offset(-b * 0.06, -h * 0.1), h * 0.31, -0.16 + 0.1 * i, d);
      c.restore();
    }
  }

  // ---------------------------------------------------------------- Die Stempel

  void _stempelholz(Stift st, Poststempel x) {
    const holz = Color(0xFFB07A48);
    final c = st.c, f = Color(x.was.farbe);
    // Null ist unten in der Mitte, wo das Gummi aufsetzt.
    st
      ..koerper(Path()..moveTo(-1.7, -10)..quadraticBezierTo(-1.1, -11.6, -2.3, -13)..quadraticBezierTo(-2.4, -15.2, 0, -15.2)..quadraticBezierTo(2.4, -15.2, 2.3, -13)..quadraticBezierTo(1.1, -11.6, 1.7, -10)..close(), holz, h: 0.4, glanz: 0.4)
      ..koerper(eckPfad(const Offset(0, -5.4), 10.8, 9.8, 1), holz, h: 0.7, glanz: 0.2)
      ..koerper(eckPfad(const Offset(0, -0.4), 10, 0.9, 0.2), ton(f, -0.2), h: 0)
      ..papier(eckPfad(const Offset(0, -5.6), 9.2, 8.2, 0.5), const Color(0xFFF7F1E2), h: 0.15, fasern: 10);
    c
      ..save()
      ..translate(0, -5.6)
      ..scale(3.5);
    zeichen(c, x.was, f, loch: const Color(0xFFF7F1E2));
    c.restore();
  }

  /// Der Stempel [i], sein Gummi steht bei [o]. [hoch] ist, wie weit er in der Hand ist.
  void stempel(Canvas c, int i, Offset o, {double hoch = 0, double glimmt = 0, bool blass = false}) {
    final x = s.stempel[i], b = Size(12, 16) * p.gross, r = Rect.fromLTWH(o.dx - 6 * p.gross, o.dy - 15.5 * p.gross - hoch * 2.2, b.width, b.height), st = Stift(c, 5);
    if (hoch > 0) st.schatten(ovalPfad(o + Offset(0.4, 0.2), 9 * p.gross, 2.6 * p.gross), h: 0.8 * hoch, staerke: 0.4);
    if (glimmt > 0) c.drawOval(r.inflate(1.6), Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.7, [Color.fromRGBO(255, 220, 140, 0.85 * glimmt), const Color(0x00FFDC8C)]));
    bild(c, _stempel[i], r, blass ? 0.5 : 1);
    if (x.bekannt && x.wort.isNotEmpty && p.gross > 0.72) {
      final m = Offset(r.center.dx, r.top + 2.9 * p.gross), hs = 1.9 * p.gross;
      st.papier(eckPfad(m, 11.4 * p.gross, 4.6 * p.gross, 0.2), const Color(0xFFFFF6DC), h: 0.25, fasern: 0);
      maleText(c, x.wort, m, hs, _tinte, breite: 11 * p.gross, schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w700, zeilen: 2, zeile: 1.02);
    }
  }

  /// Das Bild auf einem Stempel, zwei Einheiten groß um den Ursprung.
  static void zeichen(Canvas c, Vorfall was, Color f, {Color? loch}) {
    final m = Paint()..color = f, z = _z(f, 0.15);
    switch (was) {
      case Vorfall.umzug:
        c
          ..drawPath(vieleck(const [Offset(-1.05, -0.1), Offset(-0.42, -0.72), Offset(0.21, -0.1)]), m)
          ..drawRect(const Rect.fromLTRB(-0.86, -0.06, 0.02, 0.72), m)
          ..drawRect(const Rect.fromLTRB(-0.56, 0.28, -0.28, 0.72), loch == null ? (Paint()..blendMode = BlendMode.dstOut) : (Paint()..color = loch))
          ..drawLine(const Offset(0.28, 0.32), const Offset(0.96, 0.32), z)
          ..drawPath(Path()..moveTo(0.68, 0.04)..lineTo(0.98, 0.32)..lineTo(0.68, 0.6), z);
      case Vorfall.zurueck:
        // Eine offene Hand, und davor ein Brief, der wieder geht.
        for (final (x, y) in const [(-0.86, -0.36), (-0.64, -0.6), (-0.41, -0.62), (-0.19, -0.42)]) {
          c.drawLine(Offset(x, y), Offset(x, 0.2), _z(f, 0.17));
        }
        c
          ..drawRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-0.945, -0.02, -0.105, 0.74), bottomLeft: const Radius.circular(0.34), bottomRight: const Radius.circular(0.3)), m)
          ..drawLine(const Offset(-0.24, 0.46), const Offset(0.1, 0.12), _z(f, 0.17))
          ..save()
          ..translate(0.62, -0.18)
          ..rotate(0.22)
          ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-0.36, -0.25, 0.36, 0.25), const Radius.circular(0.05)), _z(f, 0.1))
          ..drawPath(Path()..moveTo(-0.34, -0.22)..lineTo(0, 0.05)..lineTo(0.34, -0.22), _z(f, 0.08))
          ..restore()
          ..drawLine(const Offset(0.42, 0.42), const Offset(0.84, 0.5), _z(f, 0.09))
          ..drawLine(const Offset(0.34, 0.66), const Offset(0.66, 0.72), _z(f, 0.09));
      case Vorfall.trauer:
        c
          ..drawLine(const Offset(0, -0.82), const Offset(0, 0.84), _z(f, 0.24))
          ..drawLine(const Offset(-0.52, -0.32), const Offset(0.52, -0.32), _z(f, 0.24));
      case Vorfall.porto:
        c
          ..drawCircle(Offset.zero, 0.76, _z(f, 0.16))
          ..drawCircle(Offset.zero, 0.54, _z(f, 0.06));
        for (var i = 0; i < 24; i++) {
          c.drawLine(Offset.fromDirection(i * math.pi / 12, 0.84), Offset.fromDirection(i * math.pi / 12, 0.92), _z(f, 0.07));
        }
      case Vorfall.hund:
        c.drawPath(Path()..moveTo(0, -0.06)..cubicTo(0.5, -0.06, 0.72, 0.5, 0.5, 0.72)..quadraticBezierTo(0.24, 0.86, 0, 0.68)..quadraticBezierTo(-0.24, 0.86, -0.5, 0.72)..cubicTo(-0.72, 0.5, -0.5, -0.06, 0, -0.06)..close(), m);
        for (final (x, y, w) in const [(-0.72, -0.12, -0.4), (-0.28, -0.54, -0.14), (0.28, -0.54, 0.14), (0.72, -0.12, 0.4)]) {
          c
            ..save()
            ..translate(x, y)
            ..rotate(w)
            ..drawOval(Rect.fromCenter(center: Offset.zero, width: 0.34, height: 0.48), m)
            ..restore();
        }
      case Vorfall.reise:
        c
          ..drawCircle(const Offset(0, -0.28), 0.34, m)
          ..drawPath(Path()..moveTo(-0.9, 0.42)..quadraticBezierTo(-0.6, 0.18, -0.3, 0.42)..quadraticBezierTo(0, 0.66, 0.3, 0.42)..quadraticBezierTo(0.6, 0.18, 0.9, 0.42), z)
          ..drawPath(Path()..moveTo(-0.7, 0.76)..quadraticBezierTo(-0.45, 0.56, -0.2, 0.76)..quadraticBezierTo(0.05, 0.94, 0.3, 0.76)..quadraticBezierTo(0.5, 0.6, 0.7, 0.76), _z(f, 0.12));
        for (var i = 0; i < 7; i++) {
          final w = -math.pi + i * math.pi / 6;
          c.drawLine(const Offset(0, -0.28) + Offset.fromDirection(w, 0.48), const Offset(0, -0.28) + Offset.fromDirection(w, 0.68), _z(f, 0.1));
        }
      case Vorfall.verwischt:
        c
          ..drawPath(Path()..moveTo(-0.4, -0.38)..cubicTo(-0.4, -1.0, 0.5, -1.0, 0.44, -0.36)..cubicTo(0.4, 0.02, 0, 0, 0, 0.36), _z(f, 0.22))
          ..drawCircle(const Offset(0, 0.74), 0.15, m);
      case Vorfall.schlaf:
        c.drawPath(
          Path()
            ..moveTo(0.02, -0.76)
            ..arcToPoint(const Offset(0.62, 0.34), radius: const Radius.circular(0.76), largeArc: true, clockwise: false)
            ..arcToPoint(const Offset(0.02, -0.76), radius: const Radius.circular(0.62))
            ..close(),
          m,
        );
        for (final (x, y, r) in const [(0.44, -0.3, 0.12), (0.72, 0.12, 0.08)]) {
          c.drawCircle(Offset(x, y), r, m);
        }
    }
  }
}
