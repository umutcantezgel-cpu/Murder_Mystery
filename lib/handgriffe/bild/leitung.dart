import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../ui/pfade.dart';
import '../leitung_spiel.dart';
import 'maschinen.dart' show maleKellerwand;
import 'stift.dart';
import 'tuchprobe.dart' show Tuchmaler;

/// Wo das Rohrnetz auf dem Bildschirm liegt. Hochkant läuft die Leitung von oben nach unten.
class Leitungsplan {
  Leitungsplan(Rect frei, this.g) : hoch = frei.height > frei.width {
    final b = hoch ? 54.0 : 100.0, h = hoch ? 100.0 : 54.0;
    m = math.min(frei.width / b, frei.height / h);
    ecke = Offset(frei.center.dx - b * m / 2, frei.center.dy - h * m / 2);
  }

  final Size g;
  final bool hoch;
  late final double m;
  late final Offset ecke;

  Offset ort(Offset o) => ecke + (hoch ? Offset(54 - o.dy, o.dx) : o) * m;
  Offset zurueck(Offset p) {
    final o = (p - ecke) / m;
    return hoch ? Offset(o.dy, 54 - o.dx) : o;
  }
}

/// Eine Ziegelwand voller Rohre, davor der Nebel und eine Hand, die sich hindurchtastet.
class Leitungsmaler {
  Leitungsmaler(this.p, double dichte) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _wand(c);
    });
    nebel = rastere(const Size(420, 420), _nebel);
    final k = p.m * _hand * dichte;
    hand = rastere(_handmass * k, (c) {
      c
        ..scale(k)
        ..translate(_handmass.width / 2, 27);
      // Der Ärmel verschwindet im Nebel.
      const r = Rect.fromLTRB(-12, -27, 12, 14);
      c.saveLayer(r, Paint());
      Tuchmaler.flacheHand(Stift(c, 21), aermel: const Color(0xFF4A4438));
      c
        ..drawRect(r, Paint()
          ..blendMode = BlendMode.dstOut
          ..shader = ui.Gradient.linear(const Offset(0, -26), const Offset(0, -12), const [Color(0xFF000000), Color(0x00000000)]))
        ..restore();
    });
  }

  final Leitungsplan p;
  late final ui.Image grund, nebel, hand;

  /// Wie groß die Hand neben den Rohren ist, und wie viel Platz sie zum Zeichnen braucht.
  static const _hand = 0.62, _handmass = Size(24, 41);

  static const _kupfer = Color(0xFFA9683F), _eisen = Color(0xFF6F6B66), _messing = Color(0xFFC79A4A);

  void dispose() {
    grund.dispose();
    nebel.dispose();
    hand.dispose();
  }

  void _rohr(Canvas c, Offset a, Offset b, double d, Color f) {
    final l = (b - a).distance, w = (b - a).direction;
    c
      ..save()
      ..translate(a.dx, a.dy)
      ..rotate(w);
    // Das Licht kommt immer von oben, auch wenn das Rohr steht.
    final oben = math.cos(w) >= -0.01 ? 1.0 : -1.0, r = Rect.fromLTRB(0, -d / 2, l, d / 2);
    c
      ..drawRect(r.shift(Offset(0, oben * d * 0.42)).inflate(d * 0.1), Paint()..color = const Color(0x66000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, d * 0.3))
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(Offset(0, -d / 2 * oben), Offset(0, d / 2 * oben), [ton(f, -0.1), ton(f, 0.42), f, ton(f, -0.5)], const [0, 0.24, 0.55, 1]));
    c.restore();
  }

  void _muffe(Canvas c, Offset o, double d, Color f) {
    final s = Stift(c, 3);
    s
      ..koerper(kreisPfad(o, d * 0.82), ton(f, -0.12), h: 0.5, glanz: 0.34, tief: 0.36)
      ..kreis(o, d * 0.3, ton(f, -0.3));
    for (var i = 0; i < 6; i++) {
      s.metall(kreisPfad(o + Offset.fromDirection(i * math.pi / 3 + 0.3, d * 0.6), d * 0.11), ton(f, 0.2), h: 0.1);
    }
  }

  /// Staub, wie Zucker auf einem Kuchen. Wo jemand gewischt hat, blankes Kupfer.
  void _staub(Canvas c, Offset a, Offset b, double d, MaterialZufall z) {
    final v = b - a, n = Offset(-v.dy, v.dx) / v.distance, oben = n.dy < 0 || n.dy.abs() < 0.01 && n.dx < 0 ? n : -n;
    final weich = Paint()..color = const Color(0x77D8CFC0)..maskFilter = MaskFilter.blur(BlurStyle.normal, d * 0.1);
    c.drawLine(a + oben * d * 0.26, b + oben * d * 0.26, weich..strokeWidth = d * 0.42..strokeCap = StrokeCap.round);
    for (var i = 0; i < v.distance * 5; i++) {
      final o = a + v * z.naechste() + oben * d * z.zwischen(-0.12, 0.46);
      c.drawCircle(o, d * z.zwischen(0.02, 0.05), Paint()..color = const Color(0x88EFE8DC));
    }
  }

  void _abdruck(Canvas c, Offset o, double k, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    final q = Paint()..color = const Color(0xC8120E0C)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.18);
    var hand = Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-1.75, -1.1, 1.75, 2.4), topLeft: const Radius.circular(0.9), topRight: const Radius.circular(0.9), bottomLeft: const Radius.circular(1.6), bottomRight: const Radius.circular(1.6)));
    for (final (x, y, a, l) in const [(-1.35, -0.7, -0.24, 2.9), (-0.48, -0.9, -0.06, 3.5), (0.45, -0.9, 0.07, 3.4), (1.3, -0.7, 0.24, 2.7), (-1.5, 1.1, -0.95, 2.8)]) {
      hand = verschneide(PathOperation.union, hand, gedreht(eckPfad(Offset(0, -l * 0.5), 0.78, l, 0.39), a, Offset(x, y)));
    }
    c.drawPath(hand, q);
    // Ruß deckt nie ganz: In der Mitte der Hand schimmert das Rohr durch.
    c.drawOval(Rect.fromCenter(center: const Offset(0.1, 0.8), width: 1.5, height: 1.7), Paint()..color = const Color(0x40C89868)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3));
    c.restore();
  }

  void _wand(Canvas c) {
    final m = p.m, d = 3.3 * m;
    c
      ..save()
      ..scale(m);
    maleKellerwand(c, Rect.fromLTWH(0, 0, p.g.width / m, p.g.height / m), 91, farbe: const Color(0xFF7B5546));
    c.restore();
    final z = Stift(c, 17).z;
    for (final r in LeitungSpiel.netz.reversed) {
      final weg = r.id == 'weg', f = switch (r.id) { 'weg' || 'probiersaal' => _kupfer, 'wasser' || 'kuehlraum' => _eisen, 'kontor' => ton(_kupfer, -0.2), _ => ton(_messing, -0.16) };
      final o = [for (final q in r.punkte) p.ort(q)];
      for (var i = 0; i < o.length - 1; i++) {
        _rohr(c, o[i], o[i + 1], weg ? d : d * 0.8, f);
        // Die Schellen, mit denen es an der Wand hängt.
        final v = o[i + 1] - o[i];
        for (var u = 5 * m; u < v.distance - 3 * m; u += 7.5 * m) {
          final a = v / v.distance, q = o[i] + a * u, n = Offset(-a.dy, a.dx) * d * 0.62;
          c.drawLine(q - n, q + n, Paint()..color = const Color(0xFF3A3431)..strokeWidth = m * 0.9..strokeCap = StrokeCap.round);
        }
        if (r.staub) {
          _staub(c, i == 0 ? Offset.lerp(o[i], o[i + 1], math.min(1, 3 * m / v.distance))! : o[i], o[i + 1], d * 0.8, z);
        } else {
          // Gewischt: ein paar lange, helle Streifen.
          for (var n = 0; n < 3; n++) {
            final q = Offset(-v.dy, v.dx) / v.distance * d * z.zwischen(-0.3, 0.1), a = z.zwischen(0.02, 0.2), b = z.zwischen(0.7, 0.98);
            c.drawLine(o[i] + v * a + q, o[i] + v * b + q, Paint()..color = const Color(0x44FFF0DC)..strokeWidth = m * 0.28..strokeCap = StrokeCap.round);
          }
        }
      }
      for (final q in o.skip(weg ? 0 : 1)) {
        _muffe(c, q, weg ? d : d * 0.8, f);
      }
    }
    _enden(c, m);
    for (final (i, a) in LeitungSpiel.abdruecke.indexed) {
      _abdruck(c, p.ort(a) + Offset(m * 0.6, -m * 0.4), m * 1.15, const [0.5, 1.2, 0.3, 0.9, 1.4][i]);
    }
  }

  /// Was am Ende von jedem Rohr hängt.
  void _enden(Canvas c, double m) {
    void bei(Offset o, void Function(Stift s) male) {
      final q = p.ort(o);
      c
        ..save()
        ..translate(q.dx, q.dy)
        ..scale(m);
      male(Stift(c, 8));
      c.restore();
    }

    // Das große Rad, von dem alles losgeht.
    bei(LeitungSpiel.start, (s) {
      s.linie(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 5.4)), const Color(0xFF2A1512), 2);
      for (var i = 0; i < 6; i++) {
        s.strich(Offset.zero, Offset.fromDirection(i * math.pi / 3 + 0.2, 5.4), const Color(0xFF7A2A22), 1.1);
      }
      s
        ..linie(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 5.4)), const Color(0xFFA83A2E), 1.4)
        ..linie(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 5.6), 3.6, 1.6), const Color(0x99FFD0B0), 0.4)
        ..metall(kreisPfad(Offset.zero, 1.6), _messing, h: 0.5);
    });
    // Die Dampfpfeife und noch ein Ventil: beides viel zu heiß.
    for (final o in const [Offset(8, 9), Offset(71, 5), Offset(43, 50)]) {
      bei(o, (s) {
        s
          ..hauch(Offset.zero, 6, const Color(0x55FF7A3A))
          ..metall(eckPfad(Offset.zero, 4.4, 5.6, 1), _messing, h: 0.8)
          ..koerper(eckPfad(const Offset(0, -0.6), 3, 1, 0.3), const Color(0xFF1E1612), h: 0)
          ..koerper(kreisPfad(const Offset(0, 1.6), 0.7), const Color(0xFFC23A28), h: 0.2);
      });
    }
    // Eis am Kühlraum, ein Eimer unter dem Wasserhahn.
    bei(const Offset(61, 5), (s) {
      for (var i = 0; i < 9; i++) {
        final w = i * 0.7;
        s.koerper(vieleck([Offset.fromDirection(w, 1), Offset.fromDirection(w + 0.16, 4 + s.z.zwischen(0, 2)), Offset.fromDirection(w + 0.36, 1)]), const Color(0xCCDCEBF2), h: 0.2, glanz: 0.5);
      }
    });
    bei(const Offset(34, 46), (s) {
      s
        ..koerper(kreisPfad(const Offset(0, 0.6), 3.8), const Color(0xFF8E9AA0), h: 0.7)
        ..koerper(kreisPfad(const Offset(0, 0.6), 3), const Color(0xFF3C5F70), h: 0, glanz: 0.4)
        ..linie(Path()..addOval(Rect.fromCircle(center: const Offset(-0.5, 0.2), radius: 1.2)), const Color(0x99DDF0F6), 0.2);
    });
    // Zugedrehte Deckel.
    for (final o in const [Offset(64, 27), Offset(94, 32)]) {
      bei(o, (s) => s..metall(kreisPfad(Offset.zero, 2.7), const Color(0xFF8A8078), h: 0.6)..koerper(eckPfad(Offset.zero, 3.4, 0.7, 0.3), const Color(0xFF4A423C), h: 0.2));
    }
    // Der Hahn am großen Kessel, mit seinem Glöckchen.
    bei(LeitungSpiel.ziel, (s) {
      s.linie(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 4.2)), const Color(0xFF241A14), 1.7);
      for (var i = 0; i < 5; i++) {
        s.strich(Offset.zero, Offset.fromDirection(i * math.pi * 0.4 - 0.3, 4.2), const Color(0xFF55504A), 1);
      }
      s
        ..linie(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 4.2)), const Color(0xFF7A746C), 1.1)
        ..metall(kreisPfad(Offset.zero, 1.3), _messing, h: 0.4)
        ..linie(Path()..moveTo(-1.6, -8.4)..quadraticBezierTo(0, -10, 1.6, -8.4), const Color(0xFF3A3431), 0.5)
        ..metall(Path()..moveTo(-2.1, -5.4)..quadraticBezierTo(-1.7, -8.6, 0, -8.6)..quadraticBezierTo(1.7, -8.6, 2.1, -5.4)..close(), _messing, h: 0.6)
        ..kreis(const Offset(0, -5), 0.5, const Color(0xFF6A4A1C));
    });
  }

  static void _nebel(Canvas c) {
    final z = MaterialZufall(77);
    c.drawRect(const Rect.fromLTWH(0, 0, 420, 420), Paint()..color = const Color(0xFFB9B4AE));
    for (var i = 0; i < 90; i++) {
      final o = Offset(z.zwischen(0, 420), z.zwischen(0, 420)), r = z.zwischen(40, 110), hell = z.naechste();
      final f = Color.lerp(const Color(0xFF8F8983), const Color(0xFFE4E0DA), hell)!;
      // An den Rändern geht es drüben weiter, damit man die Kacheln nicht sieht.
      for (final v in const [Offset.zero, Offset(420, 0), Offset(-420, 0), Offset(0, 420), Offset(0, -420)]) {
        c.drawCircle(o + v, r, Paint()..shader = ui.Gradient.radial(o + v, r, [f.withValues(alpha: 0.5), f.withValues(alpha: 0)]));
      }
    }
  }

  static const _farben = {Waerme.warm: Color(0xFFFFA24A), Waerme.heiss: Color(0xFFFF4A24), Waerme.kalt: Color(0xFF6FC4F0), Waerme.lau: Color(0xFFD9B08A)};

  void male(Canvas c, LeitungSpiel spiel, {required Offset hand, required double t, required bool fuehlt, required double klar, required double zittert, required bool ruhig}) {
    final m = p.m, h = p.ort(hand), g = Offset.zero & p.g;
    c.drawImageRect(grund, Rect.fromLTWH(0, 0, grund.width.toDouble(), grund.height.toDouble()), g, Paint()..filterQuality = FilterQuality.medium);
    // Die Wärme, die man unter der Hand fühlt, ein kleines Stück in jede Richtung.
    final puls = ruhig ? 0.8 : 0.7 + 0.3 * math.sin(t * 4.2), weit = 11.0;
    for (final s in spiel.stuecke) {
      final r = LeitungSpiel.netz[s.rohr], a = spiel.knoten[s.a], b = spiel.knoten[s.b], v = b - a, l = v.distance;
      final u = (((hand - a).dx * v.dx + (hand - a).dy * v.dy) / (l * l)).clamp(0.0, 1.0), nah = a + v * u;
      final ab = (nah - hand).distance;
      if (ab > weit) continue;
      final rest = math.sqrt(weit * weit - ab * ab), von = math.max(0.0, u - rest / l), bis = math.min(1.0, u + rest / l);
      if (bis <= von) continue;
      final f = _farben[r.waerme]!, stark = (r.waerme == Waerme.lau ? 0.3 : 0.62) * puls * (fuehlt ? 1 : 0.55);
      final x = p.ort(a + v * von), y = p.ort(a + v * bis);
      c.drawLine(x, y, Paint()
        ..blendMode = BlendMode.plus
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.6 * m
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, m * 0.9)
        ..shader = ui.Gradient.radial(h, weit * m, [f.withValues(alpha: stark), f.withValues(alpha: stark * 0.7), f.withValues(alpha: 0)], const [0, 0.5, 1]));
    }
    // Der Nebel, mit einem Loch, so groß wie zwei Armlängen.
    final dicht = 1 - 0.75 * klar;
    c.saveLayer(g, Paint()..color = Color.fromRGBO(255, 255, 255, dicht));
    final k = p.g.longestSide / 420 * 1.1;
    void schicht(double dx, double dy, double gross, double a) {
      final z = Matrix4.identity()
        ..scaleByDouble(k * gross, k * gross, 1, 1)
        ..setTranslationRaw(dx * p.g.width, dy * p.g.height, 0);
      c.drawRect(g, Paint()
        ..color = Color.fromRGBO(255, 255, 255, a)
        ..shader = ui.ImageShader(nebel, TileMode.repeated, TileMode.repeated, z.storage, filterQuality: FilterQuality.low));
    }

    final u = ruhig ? 0.0 : t;
    schicht(u * 0.008, math.sin(u * 0.13) * 0.03, 1, 1);
    schicht(-u * 0.013, math.cos(u * 0.17) * 0.04, 0.6, 0.45);
    final loch = (17 + 8 * klar) * m;
    c
      ..drawCircle(h, loch, Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = ui.Gradient.radial(h, loch, const [Color(0xFF000000), Color(0xEE000000), Color(0x77000000), Color(0x00000000)], const [0, 0.42, 0.74, 1]))
      ..restore();
    // Wo man schon war, bleibt im Nebel ein schwacher Schimmer.
    for (final i in spiel.besucht) {
      final s = spiel.stuecke[i];
      if (s.rohr != 0) continue;
      final a = spiel.knoten[s.a];
      var b = spiel.knoten[s.b];
      if (i == spiel.stueck) b = hand;
      c.drawLine(p.ort(a), p.ort(b), Paint()..color = const Color(0x40FFB35C)..strokeWidth = m * 1.2..strokeCap = StrokeCap.round..maskFilter = MaskFilter.blur(BlurStyle.normal, m * 0.5));
    }
    for (final a in spiel.gefunden) {
      if (a == LeitungSpiel.ziel) continue;
      final o = p.ort(a);
      c.drawCircle(o, 2.4 * m, Paint()..shader = ui.Gradient.radial(o, 2.4 * m, const [Color(0x88FFC878), Color(0x00FFC878)]));
      _abdruck(c, o + Offset(m * 0.6, -m * 0.4), m * 0.8, 0.8);
    }
    c
      ..drawRect(g, Paint()..shader = ui.Gradient.radial(h, p.g.longestSide * 0.7, const [Color(0x00000000), Color(0x11000000), Color(0x99100C10)], const [0, 0.4, 1]))
      ..save()
      ..translate(h.dx + zittert * m * math.sin(t * 60) * 0.5, h.dy)
      // Der Arm kommt von unten rechts, die Finger liegen auf dem Rohr.
      ..rotate(p.hoch ? 2.5 : 2.62)
      ..translate(0, -7.4 * m * _hand)
      ..scale(m * _hand)
      ..drawImageRect(this.hand, Rect.fromLTWH(0, 0, this.hand.width.toDouble(), this.hand.height.toDouble()), Rect.fromLTWH(-_handmass.width / 2, -27, _handmass.width, _handmass.height), Paint()..filterQuality = FilterQuality.medium);
    c.restore();
    if (spiel.hitze > 0) c.drawRect(g, Paint()..shader = ui.Gradient.radial(h, 26 * m, [Color.fromRGBO(255, 70, 30, 0.4 * spiel.hitze), const Color(0x00FF461E)]));
  }
}
