import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/palette.dart' show parseHex;
import '../fleckenprobe_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wo der gefundene Fleck, das eigene Tuch und das Regal sind.
class Fleckenplan {
  Fleckenplan(Rect frei, this.g, FleckenSpiel s) : hoch = g.height > g.width * 0.9 {
    final n = s.flecken.length, z = s.zeug.length;
    if (hoch) {
      final oben = frei.top + 0.8, unten = g.height * 0.797, reihen = z > 4 ? 2 : 1, h = unten - oben, r = n > 1 ? math.min(8.4, h * 0.105) : 0.0, regalH = math.min(reihen == 2 ? 17.0 : 14.0, h * 0.225);
      final feld = (h - r - (n > 1 ? 1 : 0) - regalH - 3) / 2;
      for (var i = 0; i < n && n > 1; i++) {
        reiter.add(Rect.fromLTWH(3 + i * (r * 1.35 + 1.2), oben, r * 1.35, r));
      }
      fund = Rect.fromLTWH(2.6, oben + r + (n > 1 ? 1 : 0), g.width - 5.2, feld);
      tuch = Rect.fromLTWH(2.6, fund.bottom + 1.3, g.width - 5.2, feld);
      regal = Rect.fromLTRB(1.6, tuch.bottom + 1.7, g.width - 1.6, unten);
      final sp = (z / reihen).ceil(), b = (regal.width - 1.6) / sp, zh = (regal.height - 1.6) / reihen;
      for (var i = 0; i < z; i++) {
        // Eine halbe Reihe steht in der Mitte.
        final leer = i ~/ sp == z ~/ sp ? (sp - z % sp) * b / 2 : 0.0;
        faecher.add(Rect.fromLTWH(regal.left + 0.8 + leer + (i % sp) * b, regal.top + 0.8 + (i ~/ sp) * zh, b, zh));
      }
    } else {
      final oben = math.max(11.4, frei.top - 4), unten = g.height * 0.8, h = unten - oben, rechts = g.width - (g.width > 118 ? 11 : 6), r = n > 1 ? 8.6 : 0.0, regalB = math.min(25.0, g.width * 0.21);
      for (var i = 0; i < n && n > 1; i++) {
        reiter.add(Rect.fromLTWH(2.6, oben + i * math.min(8.2, h / n), r, math.min(7.2, h / n - 1)));
      }
      final links = 2.6 + r + (n > 1 ? 1.2 : 0), feld = (rechts - regalB - 3 - links) / 2;
      fund = Rect.fromLTWH(links, oben, feld, h);
      tuch = Rect.fromLTWH(fund.right + 1.3, oben, feld, h);
      regal = Rect.fromLTRB(tuch.right + 1.7, oben, rechts, unten);
      final zh = math.min(12.0, (regal.height - 1.6) / z);
      for (var i = 0; i < z; i++) {
        faecher.add(Rect.fromLTWH(regal.left + 0.8, regal.top + 0.8 + i * zh, regal.width - 1.6, zh));
      }
    }
    k = math.min(tuch.width * 0.6, tuch.height * 1.08);
  }

  static const teil = 0.62;

  final Size g;
  final bool hoch;
  late final Rect fund, tuch, regal;
  final reiter = <Rect>[], faecher = <Rect>[];

  /// Einheiten je Fleckmaß. Beide Tücher haben dasselbe, sonst könnte man nicht vergleichen.
  late final double k;
  Offset zu(Offset o, [Rect? r]) => (r ?? tuch).center + (o - const Offset(0.5, 0.5)) * k;
  Offset von(Offset p) => (p - tuch.center) / k + const Offset(0.5, 0.5);

  /// Das runde Zeichen in der Ecke: ein frisches Tuch.
  Offset get frisch => tuch.bottomRight - const Offset(3.4, 3.4);

  /// Wo das Zeug ruht, wenn gerade kein Finger da ist.
  Offset get rast => tuch.topRight + Offset(-5, hoch ? 11 : 11.5);
}

class Fleckenmaler {
  Fleckenmaler(this.p, this.s, {required this.dichte, required this.probe, required this.arten}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
    });
    serviette = rastere(p.tuch.size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(-p.tuch.left, -p.tuch.top);
      _serviette(c);
    });
    for (final f in s.flecken) {
      funde.add(
        rastere(p.fund.size * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(-p.fund.left, -p.fund.top);
          stoff(c, p.fund, f.grund, 7 + f.nr);
          for (final t in f.teile) {
            fleck(c, t, p.fund);
          }
        }),
      );
    }
  }

  final Fleckenplan p;
  final FleckenSpiel s;
  final double dichte;
  final String probe;
  final Map<Fleckart, String> arten;
  late final ui.Image grund;
  final funde = <ui.Image>[];
  late final ui.Image serviette;

  void dispose() {
    grund.dispose();
    for (final b in [...funde, serviette]) {
      b.dispose();
    }
  }

  static const _hell = Color(0xFFF6EFDF), _dunkel = Color(0xFF241C14), gold = Color(0xFFF2B65A), gruen = Color(0xFF5E9C62);

  Color farbe(int zeug) => parseHex(s.zeug[zeug].farbe) ?? const Color(0xFF7A4A2A);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  // ---------------------------------------------------------------- Untergrund

  void _tisch(Canvas c) {
    final r = Offset.zero & p.g, st = Stift(c, 311);
    maleHolz(st, Path()..addRect(r.inflate(1)), const Color(0xFF4A3A30), h: 0);
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(p.g.width * 0.4, p.g.height * 0.4), p.g.longestSide * 0.75, const [Color(0x38FFD9A0), Color(0x00000000), Color(0xB3080504)], const [0, 0.45, 1]));
    st
      ..schatten(Path()..addRect(p.fund.inflate(0.3)), h: 1.1, staerke: 0.6)
      ..schatten(Path()..addRect(p.tuch.deflate(0.4)), h: 0.5, staerke: 0.5);
    // Das Regal: ein flacher Kasten mit Fächern.
    maleHolz(st, Path()..addRRect(RRect.fromRectAndRadius(p.regal, const Radius.circular(1))), const Color(0xFF7A5434), h: 1);
    for (final f in p.faecher) {
      final q = RRect.fromRectAndRadius(f.deflate(0.45), const Radius.circular(0.7));
      c
        ..drawRRect(q, Paint()..shader = ui.Gradient.linear(f.topLeft, f.bottomLeft, const [Color(0xFF1E140D), Color(0xFF3A281A)]))
        ..drawRRect(q, _z(const Color(0x55FFE2B8), 0.14));
    }
  }

  /// Eine frische Serviette, der Rand ist mit der Zackenschere geschnitten.
  void _serviette(Canvas c) {
    final r = p.tuch, w = Path()..moveTo(r.left, r.top);
    const z = 1.1;
    void kante(Offset von, Offset nach, Offset innen) {
      final n = ((nach - von).distance / z).round();
      for (var i = 1; i <= n; i++) {
        final m = Offset.lerp(von, nach, (i - 0.5) / n)! + innen * 0.6, e = Offset.lerp(von, nach, i / n)!;
        w
          ..lineTo(m.dx, m.dy)
          ..lineTo(e.dx, e.dy);
      }
    }

    kante(r.topLeft, r.topRight, const Offset(0, 1));
    kante(r.topRight, r.bottomRight, const Offset(-1, 0));
    kante(r.bottomRight, r.bottomLeft, const Offset(0, -1));
    kante(r.bottomLeft, r.topLeft, const Offset(1, 0));
    c
      ..save()
      ..clipPath(w);
    stoff(c, r, 'leinen', 77);
    // Einmal gefaltet war sie auch.
    c
      ..drawLine(r.topCenter, r.bottomCenter, _z(const Color(0x1F000000), 0.3))
      ..drawLine(r.topCenter + const Offset(0.3, 0), r.bottomCenter + const Offset(0.3, 0), _z(const Color(0x55FFFFFF), 0.2))
      ..drawLine(r.centerLeft, r.centerRight, _z(const Color(0x1A000000), 0.3))
      ..restore();
  }

  /// Worauf der gefundene Fleck ist.
  static void stoff(Canvas c, Rect r, String art, int samen) {
    final z = Stift(c, samen).z;
    void grund(Color f, [double dunkel = 0.16]) => c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [ton(f, 0.06), f, ton(f, -dunkel)], const [0, 0.5, 1]));
    void gewebe(Color hell, Color tief, double w) {
      final a = _z(hell, w * 0.42)..strokeCap = StrokeCap.butt, b = _z(tief, w * 0.34)..strokeCap = StrokeCap.butt;
      for (var y = r.top; y < r.bottom; y += w) {
        c.drawLine(Offset(r.left, y), Offset(r.right, y), a);
      }
      for (var x = r.left; x < r.right; x += w) {
        c.drawLine(Offset(x, r.top), Offset(x, r.bottom), b);
      }
    }

    c
      ..save()
      ..clipRect(r);
    switch (art) {
      case 'holz':
        maleHolz(Stift(c, samen), Path()..addRect(r.inflate(1)), const Color(0xFFB48A5A), h: 0);
        for (var y = r.top + r.height * 0.32; y < r.bottom; y += r.height * 0.36) {
          c
            ..drawLine(Offset(r.left, y), Offset(r.right, y), _z(const Color(0xAA3A2413), 0.34))
            ..drawLine(Offset(r.left, y + 0.34), Offset(r.right, y + 0.34), _z(const Color(0x40FFF0D0), 0.16));
        }
      case 'papier':
        grund(const Color(0xFFF2E8CF), 0.1);
        for (var y = r.top + 3.4; y < r.bottom - 2; y += 6.4) {
          for (var i = 0; i < 5; i++) {
            c.drawLine(Offset(r.left + 2, y + i * 0.72), Offset(r.right - 2, y + i * 0.72), _z(const Color(0x66403830), 0.1));
          }
          for (var x = r.left + 4 + z.zwischen(0, 3); x < r.right - 3; x += z.zwischen(2.6, 5.4)) {
            final o = Offset(x, y + 0.36 * z.zwischen(0, 8).floorToDouble());
            c
              ..drawOval(Rect.fromCenter(center: o, width: 0.98, height: 0.7), Paint()..color = const Color(0x99302A24))
              ..drawLine(o + const Offset(0.44, 0), o + const Offset(0.44, -2.3), _z(const Color(0x99302A24), 0.13));
          }
        }
      case 'wolle':
        grund(const Color(0xFF5F7E96), 0.2);
        for (var y = r.top; y < r.bottom + 1; y += 1.05) {
          for (var x = r.left; x < r.right + 1; x += 1.3) {
            final o = Offset(x, y);
            c
              ..drawLine(o, o + const Offset(0.6, 0.72), _z(const Color(0x38E4F0F8), 0.42))
              ..drawLine(o + const Offset(1.2, 0), o + const Offset(0.6, 0.72), _z(const Color(0x381A2A38), 0.42));
          }
        }
      // Brauner Tuchrock: schräg gewebt, mit einer Naht und zwei Knöpfen.
      case 'rock':
        grund(const Color(0xFFA5825F), 0.18);
        for (var d = -r.height; d < r.width; d += 0.95) {
          c
            ..drawLine(Offset(r.left + d, r.bottom), Offset(r.left + d + r.height, r.top), _z(const Color(0x2A3A2414), 0.4))
            ..drawLine(Offset(r.left + d + 0.45, r.bottom), Offset(r.left + d + 0.45 + r.height, r.top), _z(const Color(0x24FFE8C8), 0.3));
        }
        final x = r.right - 3.4;
        c.drawLine(Offset(x, r.top), Offset(x, r.bottom), _z(const Color(0x88402A1A), 0.36));
        for (var y = r.top + 0.8; y < r.bottom; y += 1.5) {
          c.drawLine(Offset(x + 0.7, y), Offset(x + 0.7, y + 0.8), _z(const Color(0xAAE2C49A), 0.2));
        }
        for (final y in const [0.3, 0.76]) {
          final o = Offset(x + 2, r.top + r.height * y);
          c
            ..drawCircle(o.translate(0.14, 0.3), 1.2, Paint()..color = const Color(0x66201008))
            ..drawCircle(o, 1.15, Paint()..color = const Color(0xFFC9A24A))
            ..drawCircle(o, 0.75, _z(const Color(0xFF8A6A24), 0.2))
            ..drawCircle(o.translate(-0.36, -0.4), 0.26, Paint()..color = const Color(0xCCFFF4C8));
        }
      case 'kariert':
        grund(const Color(0xFFF1ECDF), 0.1);
        for (var i = 0; i * 3.2 < math.max(r.width, r.height); i += 2) {
          c
            ..drawRect(Rect.fromLTWH(r.left + i * 3.2, r.top, 3.2, r.height), Paint()..color = const Color(0x4D3F7A86))
            ..drawRect(Rect.fromLTWH(r.left, r.top + i * 3.2, r.width, 3.2), Paint()..color = const Color(0x4D3F7A86));
        }
        gewebe(const Color(0x14FFFFFF), const Color(0x12000000), 0.5);
      case 'leder':
        grund(const Color(0xFFC79A6B), 0.2);
        for (var i = 0; i < r.width * r.height * 1.1; i++) {
          final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), w = z.zwischen(0, 6.2), l = z.zwischen(0.3, 0.9);
          c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * l, _z(i.isEven ? const Color(0x22301808) : const Color(0x1CFFEBD0), 0.12));
        }
      case 'handschuh':
        // Ein heller Stoffhandschuh liegt quer auf dem Tisch, die Finger nach rechts.
        maleHolz(Stift(c, samen), Path()..addRect(r.inflate(1)), const Color(0xFF5E4230), h: 0);
        const stoffton = Color(0xFFE9E2D2);
        final e = math.min(r.height / 24, r.width / 46), o = r.center + Offset(-1.5 * e, 1.4 * e), hs = Stift(c, samen);
        Path finger(double x, double y, double lang, double dick, double w) => gedreht(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-3 * e, -dick * e / 2, (lang + 3) * e, dick * e), Radius.circular(dick * e / 2))), w, o + Offset(x, y) * e);
        final teile = [
          Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - 21 * e, o.dy - 7.6 * e, o.dx - 11 * e, o.dy + 7.8 * e), Radius.circular(1.2 * e))),
          finger(-6, -7, 13, 5.2, -0.62),
          finger(7, -6.6, 13.4, 4.7, -0.1),
          finger(8, -2, 15.4, 4.8, -0.02),
          finger(8, 2.8, 14, 4.7, 0.05),
          finger(7, 7.2, 10.8, 4.3, 0.14),
          Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - 14 * e, o.dy - 9.2 * e, o.dx + 10 * e, o.dy + 9.6 * e), Radius.circular(3.4 * e))),
        ];
        for (final q in teile.take(6)) {
          hs.koerper(q, stoffton, h: 0.7 * e, kante: 0.12 * e);
        }
        hs.koerper(teile.last, stoffton, h: 0, kante: 0, glanz: 0.08, tief: 0.1);
        for (final q in teile) {
          c
            ..save()
            ..clipPath(q);
          gewebe(const Color(0x2CFFFFFF), const Color(0x15000000), 0.62);
          c.restore();
        }
        // Drei Ziernähte auf dem Rücken, ein Saum am Bund.
        for (var i = -1; i < 2; i++) {
          c.drawLine(o + Offset(-9 * e, (i * 3.6 + 0.4) * e), o + Offset(5 * e, (i * 4.1 + 0.4) * e), _z(const Color(0x4A8A7A62), 0.3 * e));
        }
        for (final x in const [-19.6, -12.4]) {
          for (var y = -7.0; y < 7.2; y += 1.1) {
            c.drawLine(o + Offset(x, y) * e, o + Offset(x, y + 0.6) * e, _z(const Color(0x668A7A62), 0.2 * e));
          }
        }
      default:
        grund(const Color(0xFFEDE7DA), 0.12);
        gewebe(const Color(0x3CFFFFFF), const Color(0x16000000), 0.62);
    }
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.62, const [Color(0x00000000), Color(0x00000000), Color(0x38000000)], const [0, 0.6, 1]))
      ..restore();
  }

  // -------------------------------------------------------------------- Flecken

  /// Ein Teil eines Flecks auf dem Tuch [r].
  void fleck(Canvas c, Fleckteil t, Rect r, {double jung = 1}) {
    final z = s.zeug[t.zeug], f = farbe(t.zeug);
    c
      ..save()
      ..clipRect(r);
    switch (t.art) {
      case Fleckart.getropft:
        for (final (i, (o, dick)) in t.punkte.indexed) {
          // Der jüngste Tropfen breitet sich gerade erst aus.
          final auf = i == t.punkte.length - 1 ? 0.4 + 0.6 * jung : 1.0;
          _tropfen(c, p.zu(o, r), p.k * 0.052 * (0.8 + 0.35 * dick) * auf, z.sorte, f, i * 7 + t.zeug);
        }
      case Fleckart.gerieben:
        for (final (i, l) in t.striche.indexed) {
          _wisch(c, [for (final o in l) p.zu(o, r)], p.k * 0.135, z.sorte, f, i * 5 + t.zeug);
        }
      case Fleckart.gedrueckt:
        for (final (i, (o, stark)) in t.punkte.indexed) {
          _ring(c, p.zu(o, r), p.k * 0.15, stark * (i == t.punkte.length - 1 ? 0.4 + 0.6 * jung : 1), z.sorte, f, i * 11 + t.zeug);
        }
    }
    c.restore();
  }

  void _tropfen(Canvas c, Offset o, double r, String sorte, Color f, int samen) {
    final st = Stift(c, 401 + samen), z = st.z;
    final wachs = sorte == 'wachs', saft = sorte == 'saft', kleb = sorte == 'klebrig';
    if (saft) {
      // Dünnes zieht in den Stoff, der Rand wird dunkler, und es spritzt.
      c.drawPath(st.klecks(o, r * 1.5, r * 1.42, ecken: 18, unruhe: 0.12), Paint()..color = f.withValues(alpha: 0.26));
      final q = st.klecks(o, r * 1.16, r * 1.12, ecken: 18, unruhe: 0.1);
      c
        ..drawPath(q, Paint()..color = f.withValues(alpha: 0.7))
        ..drawPath(q, _z(ton(f, -0.4).withValues(alpha: 0.75), r * 0.12));
      for (var i = 0; i < 5; i++) {
        final w = z.zwischen(0, 6.3), d = r * z.zwischen(1.6, 2.4);
        c.drawCircle(o + Offset(math.cos(w), math.sin(w)) * d, r * z.zwischen(0.07, 0.17), Paint()..color = f.withValues(alpha: 0.7));
      }
      return;
    }
    final q = st.klecks(o, r, r * 0.95, ecken: wachs ? 16 : 11, unruhe: wachs ? 0.05 : 0.12), b = q.getBounds();
    c
      ..drawPath(q.shift(Offset(r * 0.13, r * 0.2)), Paint()..color = const Color(0x55100804))
      ..drawPath(
        q,
        Paint()..shader = ui.Gradient.radial(b.topLeft + Offset(b.width * 0.36, b.height * 0.32), r * 1.6, [ton(f, kleb ? 0.42 : 0.28).withValues(alpha: kleb ? 0.86 : 1), f.withValues(alpha: kleb ? 0.86 : 1), ton(f, -0.34)], const [0, 0.5, 1]),
      )
      ..drawPath(q, _z(ton(f, -0.42).withValues(alpha: 0.7), r * 0.07));
    if (wachs) {
      // Festes Wachs: eine Perle mit flachem Rand.
      c.drawCircle(o, r * 0.68, _z(ton(f, 0.3).withValues(alpha: 0.55), r * 0.09));
    }
    c.drawArc(Rect.fromCircle(center: o, radius: r * 0.62), -2.7, wachs ? 0.9 : 1.3, false, _z(Color.fromRGBO(255, 255, 255, kleb ? 0.85 : (wachs ? 0.6 : 0.34)), r * (kleb ? 0.2 : 0.15)));
  }

  void _wisch(Canvas c, List<Offset> l, double b, String sorte, Color f, int samen) {
    if (l.length < 2) return;
    final st = Stift(c, 501 + samen), z = st.z, w = Path()..moveTo(l.first.dx, l.first.dy), saft = sorte == 'saft', kleb = sorte == 'klebrig', wachs = sorte == 'wachs';
    for (var i = 1; i < l.length; i++) {
      w.lineTo(l[i].dx, l[i].dy);
    }
    c
      ..drawPath(w, _z(f.withValues(alpha: saft ? 0.2 : 0.24), b * 1.12))
      ..drawPath(w, _z(f.withValues(alpha: saft ? 0.26 : 0.34), b * 0.82));
    // Die einzelnen Fäden, in denen es hängen bleibt.
    for (var i = 0; i < 9; i++) {
      final a = z.zwischen(0, 6.3), d = b * 0.44 * math.sqrt(z.zwischen(0, 1)), dunkel = i.isEven;
      c.drawPath(w.shift(Offset(math.cos(a), math.sin(a)) * d), _z((dunkel ? ton(f, -0.3) : ton(f, 0.12)).withValues(alpha: (saft ? 0.18 : 0.4) + (dunkel ? 0.12 : 0)), b * z.zwischen(0.04, 0.14)));
    }
    if (kleb) c.drawPath(w.shift(Offset(-b * 0.16, -b * 0.2)), _z(const Color(0x66FFFFFF), b * 0.09));
    if (!saft && !kleb) {
      // Krümel, die am Rand liegen bleiben.
      for (var i = 0; i < l.length; i += 3) {
        final a = z.zwischen(0, 6.3), o = l[i] + Offset(math.cos(a), math.sin(a)) * b * z.zwischen(0.35, 0.66);
        c.drawCircle(o, b * z.zwischen(0.02, wachs ? 0.09 : 0.05), Paint()..color = (i.isEven ? f : ton(f, -0.25)).withValues(alpha: 0.85));
      }
    }
  }

  void _ring(Canvas c, Offset o, double r, double stark, String sorte, Color f, int samen) {
    final st = Stift(c, 601 + samen), z = st.z, saft = sorte == 'saft', a = 0.35 + 0.6 * stark, b = r * (saft ? 0.13 : 0.24);
    c.drawPath(st.klecks(o, r, r * 0.97, ecken: 20, unruhe: 0.03), Paint()..color = f.withValues(alpha: 0.16 * stark + 0.05));
    // Nie ganz rund: Hier drückt es stärker, da schwächer.
    final q = Rect.fromCenter(center: o, width: r * 2, height: r * 1.94);
    c.drawOval(q, _z(f.withValues(alpha: a * 0.55), b * 0.7));
    var w = z.zwischen(0, 6.3);
    for (var i = 0; i < 6; i++) {
      final weit = z.zwischen(0.7, 1.4), dick = b * z.zwischen(0.7, 1.2);
      c
        ..drawArc(q, w, weit, false, _z(ton(f, -0.18).withValues(alpha: a * z.zwischen(0.35, 0.7)), dick)..strokeCap = StrokeCap.butt)
        ..drawArc(q.deflate(dick * 0.2), w + 0.1, weit * 0.7, false, _z(ton(f, 0.28).withValues(alpha: a * 0.35), b * 0.16));
      w += z.zwischen(0.8, 1.5);
    }
  }

  // ------------------------------------------------------------------------ Zeug

  /// Wie weit man etwas neigt, damit es tropft, und wo es herauskommt (von unten Mitte, in Zehnteln der Höhe).
  static double neigung(String bild) => switch (bild) {
    'tube' || 'riegel' => 0.3,
    'dose' => 1.5,
    'kerze' => 2.2,
    _ => 2.05,
  };
  static Offset muendung(String bild, double h) =>
      switch (bild) {
        'tube' || 'riegel' => Offset.zero,
        'dose' => const Offset(3.4, -4),
        'kerze' => const Offset(0.8, -6.8),
        'tasse' => const Offset(3, -7.4),
        'krug' => const Offset(3.9, -9),
        _ => const Offset(0, -9),
      } *
      (h / 10);

  /// Womit man Flecken macht, von der Seite. [o] ist die Mitte unten, [h] die Höhe.
  static void zeug(Canvas c, String bild, Color f, Offset o, double h, {double kipp = 0, bool an = false, double zeit = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(kipp)
      ..scale(h / 10);
    final st = Stift(c, 9);
    RRect eck(double l, double t, double r, double b, double q) => RRect.fromRectAndRadius(Rect.fromLTRB(l, t, r, b), Radius.circular(q));
    switch (bild) {
      case 'kerze':
        st.koerper(
          Path()
            ..moveTo(-1.7, 0)
            ..lineTo(-1.7, -6.6)
            ..cubicTo(-1.4, -7.4, -0.8, -6.7, 0, -7)
            ..cubicTo(0.7, -7.3, 1.4, -6.9, 1.7, -6.3)
            ..lineTo(1.7, 0)
            ..close(),
          f,
          h: 0.3,
        );
        st
          ..koerper(Path()..addRRect(eck(-1.9, -6.5, -1.1, -3.4, 0.4)), ton(f, 0.1), h: 0.1)
          ..strich(const Offset(0, -6.9), const Offset(0.1, -8), const Color(0xFF2A1C14), 0.24);
        final fl = 0.12 * math.sin(zeit * 9);
        c
          ..drawCircle(const Offset(0.1, -8.9), 2.4, Paint()..shader = ui.Gradient.radial(const Offset(0.1, -8.9), 2.4, const [Color(0x66FFD070), Color(0x00FFD070)]))
          ..drawPath(
            Path()
              ..moveTo(0.1 + fl, -10.6)
              ..cubicTo(1.1, -9, 0.9, -7.9, 0.1, -7.8)
              ..cubicTo(-0.7, -7.9, -0.8, -9, 0.1 + fl, -10.6),
            Paint()..shader = ui.Gradient.linear(const Offset(0, -10.6), const Offset(0, -7.8), const [Color(0xFFFFE9A8), Color(0xFFF08A2A)]),
          );
      case 'dose':
        st
          ..koerper(Path()..addRRect(eck(-4.4, -9.2, -3.5, -2.2, 0.5)), const Color(0xFF8C9298), h: 0.3)
          ..metall(Path()..addRRect(eck(-3.6, -4, 4.4, 0, 0.6)), const Color(0xFFA9AFB4), h: 0.4);
        c
          ..drawRRect(eck(-3.2, -3, 4, -0.8, 0.3), Paint()..color = ton(f, -0.2))
          ..drawRRect(eck(-2.4, -2.5, 3.2, -1.3, 0.2), Paint()..color = _hell);
        st.koerper(st.klecks(const Offset(0.4, -4.4), 3.5, 1, ecken: 12, unruhe: 0.12), f, h: 0.1);
      case 'glas':
        final q = Path()..addRRect(eck(-3.2, -7.4, 3.2, 0, 1.2));
        st.koerper(Path()..addRRect(eck(-2.8, -6, 2.8, -0.4, 0.9)), f, glanz: 0.3, h: 0.3);
        st
          ..glas(q, const Color(0xFFDCEBEA), h: 0, dichte: 0.03)
          ..koerper(Path()..addRRect(eck(-3.3, -9, 3.3, -7.2, 0.5)), const Color(0xFFD9C9A2), h: 0.2);
        c
          ..drawRRect(eck(-2.1, -4.6, 2.1, -1.8, 0.3), Paint()..color = _hell)
          ..drawLine(const Offset(-1.3, -3.6), const Offset(1.3, -3.6), _z(const Color(0xFF6A5A48), 0.24))
          ..drawLine(const Offset(-1.3, -2.8), const Offset(0.7, -2.8), _z(const Color(0xFF6A5A48), 0.24));
      case 'flasche':
        st
          ..koerper(Path()..addRRect(eck(-2.8, -5.4, 2.8, 0, 0.8)), f, glanz: 0.35, h: 0.3)
          ..koerper(Path()..addRRect(eck(-1.2, -7.6, 1.2, -5.2, 0.3)), ton(f, 0.12), h: 0)
          ..koerper(Path()..addRRect(eck(-1.6, -9.4, 1.6, -7.4, 0.4)), const Color(0xFF3A2C22), h: 0.2);
        c
          ..drawRRect(eck(-2, -4.2, 2, -1.4, 0.2), Paint()..color = _hell)
          ..drawPath(st.klecks(const Offset(0, -2.8), 0.7, 0.8), Paint()..color = f);
      case 'tube':
        st
          ..koerper(vieleck(const [Offset(-3, -10), Offset(3, -10), Offset(2, -2.4), Offset(-2, -2.4)]), const Color(0xFFE8E4DA), h: 0.3)
          ..koerper(Path()..addRRect(eck(-1.3, -2.5, 1.3, 0, 0.3)), ton(f, -0.1), h: 0.1);
        c.drawPath(vieleck(const [Offset(-2.6, -7.4), Offset(2.6, -7.4), Offset(2.2, -4.6), Offset(-2.2, -4.6)]), Paint()..color = f);
      case 'tasse':
        c.drawArc(const Rect.fromLTRB(1.8, -6, 5.2, -2), -1.5, 3, false, _z(const Color(0xFFDAD3C4), 0.8));
        st.koerper(
          Path()
            ..moveTo(-3.6, -7.4)
            ..lineTo(3.4, -7.4)
            ..cubicTo(3.4, -2.4, 2.4, -0.4, 1.6, 0)
            ..lineTo(-1.8, 0)
            ..cubicTo(-2.8, -0.6, -3.6, -2.6, -3.6, -7.4),
          const Color(0xFFF0EADC),
          h: 0.3,
        );
        c.drawOval(const Rect.fromLTRB(-3.5, -8.2, 3.3, -6.6), Paint()..color = f);
      case 'krug':
        // Ein Waschkrug aus Porzellan, blau bemalt.
        c.drawPath(Path()..moveTo(-2.4, -8.2)..cubicTo(-5.6, -8.4, -5.2, -3.4, -2.8, -3.2), _z(const Color(0xFFE6E2D8), 0.9));
        st.koerper(
          Path()
            ..moveTo(-2.2, -9.2)
            ..quadraticBezierTo(0.6, -8.6, 3.9, -9.6)
            ..quadraticBezierTo(2.4, -7.6, 1.9, -6.6)
            ..cubicTo(3.6, -5.4, 4.2, -2, 2.2, 0)
            ..lineTo(-2.2, 0)
            ..cubicTo(-4.2, -2, -3.6, -5.4, -2, -6.6)
            ..close(),
          const Color(0xFFF6F2E8),
          glanz: 0.34,
          h: 0.3,
        );
        c.drawPath(
          Path()
            ..moveTo(-1.9, -8.95)
            ..quadraticBezierTo(0.6, -8.4, 3.3, -9.2)
            ..quadraticBezierTo(1, -7.9, -1.9, -8.95),
          Paint()..color = f,
        );
        for (final (x, y, r) in const [(0.0, -3.4, 0.62), (-1.7, -2.6, 0.42), (1.7, -2.6, 0.42)]) {
          for (var i = 0; i < 5; i++) {
            st.kreis(Offset(x, y) + Offset.fromDirection(i * 1.2566 - 1.57, r), r * 0.52, const Color(0xFF4F74B8));
          }
          st.kreis(Offset(x, y), r * 0.42, const Color(0xFFE9C46A));
        }
        c
          ..drawPath(Path()..moveTo(-3, -1.2)..quadraticBezierTo(0, -0.4, 3, -1.2), _z(const Color(0xFF4F74B8), 0.22))
          ..drawPath(Path()..moveTo(-1.9, -6.2)..quadraticBezierTo(0, -5.6, 1.9, -6.2), _z(const Color(0xFF4F74B8), 0.22));
      case 'stift':
        st
          ..metall(Path()..addRRect(eck(-1.7, -4.4, 1.7, 0, 0.4)), const Color(0xFFC79A3F), h: 0.3)
          ..metall(Path()..addRRect(eck(-1.3, -6, 1.3, -4.2, 0.2)), const Color(0xFFD8D4C8), h: 0)
          ..koerper(
            Path()
              ..moveTo(-1.1, -5.9)
              ..lineTo(-1.1, -8.4)
              ..quadraticBezierTo(0.2, -10.2, 1.1, -9.6)
              ..lineTo(1.1, -5.9)
              ..close(),
            f,
            h: 0.1,
          );
      default: // Riegel
        st.koerper(Path()..addRRect(eck(-3.4, -9, 3.4, 0, 0.5)), f, h: 0.4);
        for (var y = -8.0; y < -1; y += 2.7) {
          for (final x in const [-2.7, 0.3]) {
            c.drawRRect(eck(x, y, x + 2.4, y + 2, 0.3), _z(ton(f, 0.25), 0.2));
          }
        }
    }
    c.restore();
  }

  // -------------------------------------------------------------------- Bewegtes

  void fund(Canvas c, int i, Rect r) => c.drawImageRect(funde[i], Offset.zero & Size(funde[i].width.toDouble(), funde[i].height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  /// Das eigene Tuch mit allem, was darauf ist.
  void tuch(Canvas c, {double jung = 1}) {
    final b = serviette, r = p.tuch;
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);
    for (final (i, t) in s.tuch.indexed) {
      fleck(c, t, r, jung: i == s.tuch.length - 1 ? jung : 1);
    }
  }

  void schild(Canvas c, String text, Offset links, {Color papier = _hell, double h = 1.9, double auf = 1}) {
    if (auf <= 0) return;
    final b = text.length * h * 0.49 + 1.8, r = Rect.fromLTWH(links.dx, links.dy, b, h * 1.6);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..scale(auf)
      ..translate(-r.center.dx, -r.center.dy)
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.2, 0.3)), const Radius.circular(0.5)), Paint()..color = const Color(0x77000000))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5)), Paint()..color = papier);
    maleText(c, text, r.center, h, _dunkel, dick: FontWeight.w700, zeilen: 1);
    c.restore();
  }

  /// Unter dem gelösten Fleck: womit und wie.
  void loesung(Canvas c, Fleckfund f, double auf) {
    for (final (i, t) in f.teile.reversed.indexed) {
      schild(c, '${s.zeug[t.zeug].name}, ${arten[t.art]}', p.fund.bottomLeft + Offset(1, -4 - 3.5 * i), papier: gold, auf: auf);
    }
  }

  void reiter(Canvas c, int i, {required bool an, required double hell}) {
    final r = p.reiter[i], q = RRect.fromRectAndRadius(r, const Radius.circular(0.8)), f = s.flecken[i];
    // Aus der Mitte des Bilds, sonst sähe man nur Stoff.
    final b = funde[i], h = b.height * 0.92, w = h * r.width / r.height;
    c
      ..save()
      ..clipRRect(q)
      ..drawImageRect(b, Rect.fromCenter(center: Offset(b.width / 2, b.height / 2), width: math.min(w, b.width.toDouble()), height: math.min(h, b.width * r.height / r.width)), r, Paint()..filterQuality = FilterQuality.medium);
    if (!an) c.drawRect(r, Paint()..color = Color.fromRGBO(20, 12, 6, 0.4 - 0.25 * hell));
    c
      ..restore()
      ..drawRRect(q, _z(an ? gold : const Color(0xFF6A5442), an ? 0.5 : 0.3));
    if (f.geklaert) haken(c, r.bottomRight - const Offset(1.4, 1.4), 1.5, math.min(1, f.seit / 0.3));
  }

  static void haken(Canvas c, Offset o, double r, double auf) {
    if (auf <= 0) return;
    c
      ..drawCircle(o, r * auf, Paint()..color = gruen)
      ..drawPath(
        Path()
          ..moveTo(o.dx - r * 0.45, o.dy)
          ..lineTo(o.dx - r * 0.1, o.dy + r * 0.38)
          ..lineTo(o.dx + r * 0.5, o.dy - r * 0.36),
        _z(const Color(0xFFFFFFFF), r * 0.26 * auf),
      );
  }

  void fach(Canvas c, int i, {required bool leer, required double hell, required double zeit}) {
    final f = p.faecher[i], z = s.zeug[i], quer = f.width > f.height * 1.7;
    if (hell > 0.02) c.drawRRect(RRect.fromRectAndRadius(f.deflate(0.45), const Radius.circular(0.7)), _z(gold.withValues(alpha: hell.clamp(0, 1)), 0.4));
    final h = quer ? math.min(f.height * 0.68, f.width * 0.3) : f.height * 0.56, o = quer ? Offset(f.left + f.width * 0.2, f.bottom - (f.height - h) / 2 + 0.2) : Offset(f.center.dx, f.top + h + f.height * 0.1);
    if (!leer) {
      zeug(c, z.bild, farbe(i), o, h, zeit: zeit + i);
    } else {
      c.drawOval(Rect.fromCenter(center: o, width: h * 0.7, height: h * 0.16), Paint()..color = const Color(0x66000000));
    }
    final b = quer ? f.width * 0.58 : f.width - 1.8, lang = [for (final z in s.zeug) ...z.name.split(' ').map((w) => w.length)].reduce(math.max), g = math.min(quer ? 2.1 : 1.95, b / math.max(4, lang) / 0.56);
    maleText(c, z.name, quer ? Offset(f.left + f.width * 0.67, f.center.dy) : Offset(f.center.dx, f.bottom - f.height * 0.17), g, leer ? gold : const Color(0xFFEBDDC4), dick: FontWeight.w600, breite: b, zeilen: 2);
  }

  /// Der runde Pfeil in der Ecke: frisches Tuch.
  void neu(Canvas c, double hell) {
    if (hell <= 0.02) return;
    final o = p.frisch;
    c
      ..drawCircle(o, 2.3, Paint()..color = _dunkel.withValues(alpha: 0.75 * hell))
      ..drawArc(Rect.fromCircle(center: o, radius: 1.2), -0.6, 4.9, false, _z(_hell.withValues(alpha: hell), 0.42))
      ..drawPath(vieleck([o + const Offset(0.4, -1.5), o + const Offset(1.9, -1.2), o + const Offset(1.2, 0.1)]), Paint()..color = _hell.withValues(alpha: hell));
  }

  /// Die Lupe fährt vom Fund zum eigenen Tuch.
  void lupe(Canvas c, double t) {
    final w = ((t - 0.38) / 0.26).clamp(0.0, 1.0), h = w * w * (3 - 2 * w), auf = (math.min(t, 1 - t) / 0.12).clamp(0.0, 1.0), r = math.min(p.fund.height, p.fund.width) * 0.36 * auf, kreis = 0.6 * math.sin(t * 9);
    if (r < 0.5) return;
    final o = Offset.lerp(p.zu(const Offset(0.5, 0.5), p.fund), p.zu(const Offset(0.5, 0.5)), h)! + Offset(math.cos(t * 9), kreis);
    c
      ..drawLine(o + Offset(r * 0.72, r * 0.72), o + Offset(r * 1.5, r * 1.5), _z(const Color(0xFF3A2618), r * 0.24))
      ..save()
      ..clipPath(kreisPfad(o, r))
      ..translate(o.dx, o.dy)
      ..scale(1.45)
      ..translate(-o.dx, -o.dy);
    fund(c, s.an, p.fund);
    tuch(c);
    c
      ..restore()
      ..drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o - Offset(r * 0.4, r * 0.5), r * 1.5, const [Color(0x40FFFFFF), Color(0x00FFFFFF), Color(0x40000000)], const [0, 0.5, 1]))
      ..drawCircle(o, r, _z(const Color(0xFFC79A3F), r * 0.12))
      ..drawCircle(o, r * 0.97, _z(const Color(0x66FFF2C8), r * 0.03));
  }
}
