import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/schriften.dart';
import '../zuzweit_spiel.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Das Fest: Reihen aus lauter Zweierplätzen. Wer daneben steht, gehört vielleicht dazu.
class Festplan {
  Festplan(Rect frei, this.g, this.n) : hoch = g.height > g.width * 0.9 {
    bild = hoch ? Rect.fromLTRB(1, frei.top + 0.3, g.width - 1, g.height * 0.797) : Rect.fromLTRB(2, math.max(11.2, frei.top - 4), g.width - (g.width > 118 ? 11 : 6), g.height * 0.8);
    himmel = hoch ? 7.5 : 4.6;
    for (var s = 2; s <= n + 1; s += 2) {
      final r = (n / s).ceil(), cw = (bild.width - 1) / s, h = (bild.height - himmel) / r, x = math.min(cw * (r > 1 ? 1.74 : 2), h / 0.97);
      // Eine einzige lange Reihe nur, wenn die Leute dabei deutlich größer werden.
      if (x <= breite * (r > 1 ? 1 : 1.12)) continue;
      spalten = s;
      reihen = r;
      breite = x;
      _cw = cw;
      _h = h;
    }
    abstand = math.min(_cw, breite * 0.74);
  }

  static const teil = 0.6;

  final Size g;
  final int n;
  final bool hoch;
  late final Rect bild;
  late final double himmel, abstand;
  int spalten = 2, reihen = 1;
  double breite = 0, _cw = 0, _h = 0;

  int reihe(int platz) => platz ~/ spalten;

  /// Mitte oben an der Büste.
  Offset ort(int platz) {
    final z = reihe(platz), inReihe = z == reihen - 1 ? n - z * spalten : spalten, s = platz - z * spalten;
    final links = bild.center.dx - inReihe * _cw / 2 + (z.isOdd ? 0.6 : -0.6);
    return Offset(links + (s ~/ 2 * 2 + 1) * _cw + (s.isEven ? -0.5 : 0.5) * abstand, bild.top + himmel + z * _h + (_h - breite * 0.97) * (z + 1) / (reihen + (reihen > 1 ? 1 : 0)));
  }

  Rect feld(int platz) {
    final o = ort(platz);
    return Rect.fromLTWH(o.dx - abstand / 2, o.dy + breite * 0.02, abstand, breite * 0.86);
  }
}

class Festmaler {
  Festmaler(this.p, this.s, this.look, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
    });
    for (final g in s.gaeste) {
      final l = look(g);
      leute.add(Mime(l, p.breite, dichte * 1.3, haut: parseHex(l.skin) ?? const Color(0xFFE0B89A)));
    }
  }

  final Festplan p;
  final ZuzweitSpiel s;
  final LookDef Function(Festgast g) look;
  final double dichte;
  late final ui.Image grund;
  final leute = <Mime>[];

  /// Alle Birnen der Kette, je Paar geht eine Gruppe an.
  final birnen = <Offset>[];

  void dispose() {
    grund.dispose();
    for (final m in leute) {
      m.dispose();
    }
  }

  static const _bunt = [Color(0xFFFFC861), Color(0xFFFF9A7A), Color(0xFF9FD8C8), Color(0xFFF4E3A8), Color(0xFFB6C8F2)];

  void _raum(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 2077), r = p.bild;
    c.drawRect(alles, Paint()..color = const Color(0xFF0B0A0E));
    final rahmen = RRect.fromRectAndRadius(r, const Radius.circular(1.4));
    c
      ..save()
      ..clipRRect(rahmen);
    final (oben, mitte, unten) = switch (s.ort) {
      Festort.terrasse => (const Color(0xFF0D1430), const Color(0xFF24305C), const Color(0xFF3A3558)),
      Festort.saal => (const Color(0xFF3A1D22), const Color(0xFF6B3436), const Color(0xFF4A2A24)),
      Festort.garten => (const Color(0xFF2B2A4E), const Color(0xFF5E4A6A), const Color(0xFF2F4A44)),
    };
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [oben, mitte, unten], const [0, 0.5, 1]));
    final z = st.z, boden = p.ort(0).dy + p.breite * 0.5;
    switch (s.ort) {
      case Festort.terrasse:
        for (var i = 0; i < 90; i++) {
          c.drawCircle(Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, boden)), z.zwischen(0.06, 0.2), Paint()..color = Color.fromRGBO(255, 250, 230, z.zwischen(0.3, 0.9)));
        }
        // Die Stadt im Tal, und der Mast mit seiner roten Lampe.
        for (var i = 0; i < 26; i++) {
          final x = r.left + r.width * i / 25, h = z.zwischen(1.6, 5);
          c.drawRect(Rect.fromLTRB(x - r.width / 40, boden - h, x + r.width / 40, boden + 2), Paint()..color = const Color(0xFF141A36));
          for (var k = 0; k < 4; k++) {
            c.drawRect(Rect.fromCenter(center: Offset(x + z.zwischen(-0.8, 0.8), boden - z.zwischen(0.3, h)), width: 0.35, height: 0.45), Paint()..color = const Color(0xB3FFD98A));
          }
        }
        final m = Offset(r.right - r.width * 0.09, r.top + 1.6);
        for (final v in const [-1.0, 1.0]) {
          st.linie(Path()..moveTo(m.dx, m.dy)..lineTo(m.dx + v * 2.2, boden), const Color(0xFF565F86), 0.3);
        }
        for (var i = 1; i < 7; i++) {
          final y = m.dy + (boden - m.dy) * i / 7, w = 2.2 * i / 7;
          st.linie(Path()..moveTo(m.dx - w, y)..lineTo(m.dx + w * 1.1, y + 1.6), const Color(0xFF565F86), 0.2);
        }
        st.hauch(m, 2.6, const Color(0x99E8604A));
        c.drawCircle(m, 0.55, Paint()..color = const Color(0xFFFF8A70));
        st.koerper(Path()..addRect(Rect.fromLTRB(r.left, boden, r.right, boden + 2.2)), const Color(0xFF8E94B0), h: 0.6);
        c.drawRect(Rect.fromLTRB(r.left, boden - 0.7, r.right, boden + 0.3), Paint()..color = const Color(0xFFEFF3FF));
      case Festort.saal:
        for (var i = 0; i < 24; i++) {
          final x = r.left + r.width * (i + 0.5) / 24;
          c.drawLine(Offset(x, r.top), Offset(x, r.bottom), Paint()
            ..strokeWidth = r.width / 52
            ..color = const Color(0x14FFD9B0));
        }
        for (final x in [r.left + r.width * 0.2, r.right - r.width * 0.2]) {
          final f = Path()
            ..moveTo(x - 5, boden + 4)
            ..lineTo(x - 5, r.top + 5)
            ..quadraticBezierTo(x, r.top - 1, x + 5, r.top + 5)
            ..lineTo(x + 5, boden + 4)
            ..close();
          st.koerper(f, const Color(0xFF26355E), h: 0.3);
          c.drawPath(f, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7
            ..color = const Color(0xFFCFA452));
        }
      case Festort.garten:
        for (var i = 0; i < 15; i++) {
          final x = r.left + r.width * i / 14;
          st.koerper(ovalPfad(Offset(x, boden + 1), r.width / 9, z.zwischen(6, 10)), ton(const Color(0xFF2F4F48), z.zwischen(-0.05, 0.05)), h: 0.4);
        }
        for (var i = 0; i < 40; i++) {
          c.drawCircle(Offset(z.zwischen(r.left, r.right), z.zwischen(boden, r.bottom)), z.zwischen(0.08, 0.2), Paint()..color = Color.fromRGBO(244, 240, 170, z.zwischen(0.3, 0.9)));
        }
    }
    // Verschwommene Lichter, damit es zwischen den Leuten nicht leer ist.
    for (var i = 0; i < 34; i++) {
      c.drawCircle(Offset(z.zwischen(r.left, r.right), z.zwischen(boden + 3, r.bottom)), z.zwischen(0.7, 2.1), Paint()..color = _bunt[i % _bunt.length].withValues(alpha: z.zwischen(0.05, 0.16)));
    }
    // Die Kette: Die Birnen sind noch aus.
    final bogen = p.hoch ? 2 : 4, je = p.hoch ? 6 : 5;
    for (var b = 0; b < bogen; b++) {
      final x0 = r.left + r.width * b / bogen, x1 = r.left + r.width * (b + 1) / bogen;
      Offset auf(double t) => Offset(x0 + (x1 - x0) * t, r.top + 0.6 + 3 * 4 * t * (1 - t) * (p.hoch ? 1 : 0.7));
      final w = Path()..moveTo(auf(0).dx, auf(0).dy);
      for (var i = 1; i <= 16; i++) {
        w.lineTo(auf(i / 16).dx, auf(i / 16).dy);
      }
      st.linie(w, const Color(0xFF1A1820), 0.24);
      for (var i = 0; i < je; i++) {
        final o = auf((i + 0.5) / je) + const Offset(0, 1);
        birnen.add(o);
        st
          ..koerper(eckPfad(o - const Offset(0, 0.8), 0.5, 0.5, 0.1), const Color(0xFF2A2630), h: 0.1)
          ..koerper(ovalPfad(o, 0.95, 1.25), const Color(0xFF6E6A78), h: 0.1, glanz: 0.4);
      }
    }
    c.restore();
    c.drawRRect(rahmen, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.4
      ..color = const Color(0xFF8A6A3A));
  }

  void kette(Canvas c, double an, double t) {
    final wieviele = an * birnen.length;
    for (final (i, o) in birnen.indexed) {
      final x = (wieviele - i).clamp(0.0, 1.0);
      if (x <= 0) continue;
      final f = _bunt[i % _bunt.length], h = 1 + 0.06 * math.sin(t * 3 + i * 2);
      c
        ..drawCircle(o, 3 * h, Paint()..shader = ui.Gradient.radial(o, 3 * h, [f.withValues(alpha: 0.6 * x), f.withValues(alpha: 0)]))
        ..drawPath(ovalPfad(o, 0.95, 1.25), Paint()..color = Color.lerp(f, const Color(0xFFFFFFFF), 0.35)!.withValues(alpha: x));
    }
  }

  /// Warmes Licht hinter zweien, die sich gefunden haben.
  void schein(Canvas c, Offset m, double wie, double t) {
    final r = p.breite * (0.86 + 0.03 * math.sin(t * 2));
    c.drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m, r, [Color.fromRGBO(255, 200, 110, 0.55 * wie), Color.fromRGBO(255, 170, 90, 0.2 * wie), const Color(0x00FFAA5A)], const [0, 0.5, 1]));
  }

  /// Nach unten hin verschwinden alle im Dunkeln, sonst sähe man, wo die Bilder aufhören.
  void dunst(Canvas c, int reihe) {
    final y = p.ort(reihe * p.spalten).dy, r = Rect.fromLTRB(p.bild.left, y + p.breite * 0.8, p.bild.right, y + p.breite * 1.66);
    final f = switch (s.ort) { Festort.terrasse => const Color(0xFF131A38), Festort.saal => const Color(0xFF301A1C), Festort.garten => const Color(0xFF1E2B33) };
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [f.withValues(alpha: 0), f, f, f.withValues(alpha: 0)], const [0, 0.24, 0.6, 1]));
  }

  /// Wer geführt wird, strampelt ein bisschen.
  void beine(Canvas c, int i, Offset o, double t, double w) {
    final b = p.breite, l = parseHex(look(s.gaeste[i]).coat) ?? const Color(0xFF3A3A44), st = Stift(c, 40 + i);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(b / 100);
    for (final v in const [-1.0, 1.0]) {
      final x = 12 * math.sin(t * 9 + v * 1.4), knie = Offset(v * 11 + x * 0.4, 122), fuss = Offset(v * 11 + x, 142 - x.abs() * 0.4);
      st
        ..strang(Path()..moveTo(v * 9, 92)..quadraticBezierTo(knie.dx, knie.dy, fuss.dx, fuss.dy), ton(l, -0.14), 12)
        ..koerper(ovalPfad(fuss + Offset(v * 4, 4), 20, 10), const Color(0xFF2A1F1A), h: 0.6);
    }
    c.restore();
  }

  /// [o] ist oben in der Mitte.
  void gast(Canvas c, int i, Offset o, Haltung h, {double gross = 1, double w = 0}) {
    final b = p.breite * gross;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    leute[i].male(c, Offset(-b / 2, 0), b, h);
    c.restore();
  }

  void name(Canvas c, String text, Offset o, double da, {bool hell = false}) {
    if (da <= 0) return;
    final tp = TextPainter(text: TextSpan(text: text, style: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, height: 1, color: Color(0xFF2B2622), fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout();
    final k = math.min(p.hoch ? 0.064 : 0.056, (p.abstand - 1.6) / tp.width), r = Rect.fromCenter(center: o, width: tp.width * k + 1.2, height: tp.height * k + 0.7);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(da)
      ..translate(-o.dx, -o.dy);
    Stift(c, 5).papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.3))), hell ? const Color(0xFFFFE6A6) : const Color(0xFFF1E9D6), h: 0.25, fasern: 0);
    c
      ..translate(o.dx - tp.width * k / 2, o.dy - tp.height * k / 2)
      ..scale(k);
    tp.paint(c, Offset.zero);
    c.restore();
    tp.dispose();
  }

  /// Eine Blase über dem Kopf: `?`, `!` oder drei Punkte.
  void blase(Canvas c, Offset o, String was, double da, bool links) {
    if (da <= 0) return;
    final r = p.breite * 0.15 * da, auf = o + Offset((links ? -1 : 1) * p.breite * 0.2, p.breite * 0.04), m = Offset(auf.dx.clamp(p.bild.left + p.breite * 0.2, p.bild.right - p.breite * 0.2), auf.dy);
    final q = Path()..addOval(Rect.fromCenter(center: m, width: r * 2.3, height: r * 1.9));
    Stift(c, 3).schatten(q, h: 0.4);
    c.drawPath(
      vieleck([m + Offset((links ? 0.2 : -0.2) * r, r * 0.8), m + Offset((links ? 0.7 : -0.7) * r, r * 0.6), m + Offset((links ? 0.9 : -0.9) * r, r * 1.5)]),
      Paint()..color = const Color(0xFFFFFBF0),
    );
    c.drawPath(q, Paint()..color = const Color(0xFFFFFBF0));
    if (was == '…') {
      for (var i = -1; i < 2; i++) {
        c.drawCircle(m + Offset(i * r * 0.5, 0), r * 0.15, Paint()..color = const Color(0xFF6A5A4A));
      }
    } else {
      maleText(c, was, m, r * 1.4, was == '!' ? const Color(0xFFB8502E) : const Color(0xFF3A3548), schrift: MSchriftFamilie.titel);
    }
  }
}
