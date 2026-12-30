import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../wochenplan_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wo der Plan hängt und wo der Haufen liegt, in dem alles übereinander war.
class Wochenbogen {
  Wochenbogen(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    final w = s.wochen, n = s.funde.length + 1;
    if (hoch) {
      final oben = frei.top + 0.6, unten = g.height * 0.8, h = math.min(17.0, 8 + n * 3.0);
      m = g.width / 57;
      kopf = 6.2 * m;
      tage = 3 * m;
      final b = g.width - 5.4, zb = b / 7, zh = math.min((unten - h - 2 - oben - kopf - tage - 1.4) / w, zb * 1.3);
      zelle = Size(zb, zh);
      blatt = Rect.fromLTWH(1.6, oben, g.width - 3.2, kopf + tage + zh * w + 1.4);
      haufen = Rect.fromLTRB(-1, blatt.bottom + 2, g.width + 1, unten);
    } else {
      m = math.min(g.width / 122, g.height / 57);
      kopf = 5 * m;
      tage = 2.7 * m;
      final links = g.width * 0.4, oben = g.height > 60 ? 7.0 : 10.4, b = g.width - 10.6 - links;
      zelle = Size((b - 2.2) / 7, math.min((g.height - 1.4 - oben - kopf - tage - 1) / w, 11));
      blatt = Rect.fromLTWH(links, oben, b, kopf + tage + zelle.height * w + 1);
      haufen = Rect.fromLTRB(2.4, 12.4, links - 3, g.height * 0.71);
    }
    netz = Rect.fromLTWH(blatt.center.dx - zelle.width * 3.5, blatt.top + kopf + tage, zelle.width * 7, zelle.height * w);
    ruhe = Offset(blatt.right - 13 * m, blatt.top + kopf * 0.52);
    final unter = [for (final (i, f) in s.funde.indexed) if (f.davor) i], ueber = [for (final (i, f) in s.funde.indexed) if (!f.davor) i];
    schichten = [...unter, -1, ...ueber];
  }

  final Size g;
  final WochenplanSpiel s;
  final bool hoch;
  late final double m, kopf, tage;
  late final Rect blatt, netz, haufen;
  late final Size zelle;

  /// Wo der Bleistift liegt, wenn ihn niemand hat.
  late final Offset ruhe;

  /// Von unten nach oben: welcher Fund in welcher Schicht steckt. Minus eins ist das, worum es geht.
  late final List<int> schichten;

  static const teil = 0.38;

  double get band => (haufen.height - 2.6 * m) / schichten.length;

  /// Wie groß die Dinge im Haufen liegen.
  double get gross => math.min(haufen.width / schichten.length * 0.8, band * (hoch ? 1.9 : 1.25)).clamp(6.0, 13.0);

  /// Wo ein Fund im Haufen steckt. [i] minus eins ist die Mitte.
  Offset ort(int i) {
    final j = schichten.indexOf(i), n = schichten.length;
    return Offset(haufen.left + (haufen.width - (hoch ? 4 : 0)) * (j + 0.5) / n + (hoch ? 2 : 0), math.min(haufen.bottom - band * (j + 0.56), haufen.bottom - gross * 0.5 - 2 * m));
  }

  Rect kasten(Plantag t) => netz.topLeft + Offset(t.x * zelle.width, t.y * zelle.height) & zelle;
  Offset aufNetz(Offset p) => Offset((p.dx - netz.left) / zelle.width, (p.dy - netz.top) / zelle.height);
  Offset vomNetz(Offset q) => netz.topLeft + Offset(q.dx * zelle.width, q.dy * zelle.height);
}

/// Was auf dem Plan geschrieben steht, in der Sprache des Spiels.
typedef Planworte = ({String kopf, List<String> tage, List<String> monate});

class Wochenmaler {
  Wochenmaler(this.p, this.worte, {required double dichte, this.stapel = 'schnee', this.mitte = '', this.mittename = ''}) {
    final s = p.s;
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
      _haufen(c);
      _blatt(c);
    });
    final n = p.netz.inflate(0.4);
    graphit = rastere(n.size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(-n.left, -n.top);
      _graphit(c, n);
    });
    dichteNetz = dichte;
    dinge = {
      for (final (i, f) in [...s.funde.map((f) => f.bild), mitte].indexed)
        if (f.isNotEmpty) (i == s.funde.length ? -1 : i): rastere(Size.square(20 * dichte), (c) {
          c
            ..scale(dichte)
            ..translate(10, 10);
          final d = fundstuecke[f] ?? fundstuecke['knopf']!;
          c.scale(17 / math.max(d.breite, d.hoehe));
          maleFundstueck(c, f, 7 + i);
        }),
    };
    stift = rastere(Size(22 * dichte, 5 * dichte), (c) {
      c
        ..scale(dichte)
        ..translate(11, 2.5);
      final d = fundstuecke['bleistift']!;
      c.scale(20 / math.max(d.breite, d.hoehe));
      maleFundstueck(c, 'bleistift', 3);
    });
  }

  final Wochenbogen p;
  final Planworte worte;
  final String stapel, mitte, mittename;
  late final ui.Image grund, graphit, stift;
  late final double dichteNetz;
  late final Map<int, ui.Image> dinge;

  void dispose() {
    grund.dispose();
    graphit.dispose();
    stift.dispose();
    for (final b in dinge.values) {
      b.dispose();
    }
  }

  static const tinte = Color(0xFF2F3A63), rot = Color(0xFFCC5136), gold = Color(0xFFF2C14E);
  static const _farben = [Color(0xFF7FA6B8), Color(0xFFD9A860), Color(0xFF93B083), Color(0xFFC493A8)];

  static Paint _z(Color f, double b) => Paint()
    ..color = f
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b;

  /// Eine Poststube: warme Bretterwand, Fächer mit Briefen, ein Fenster auf die verschneite Straße.
  void _raum(Canvas c) {
    final s = Stift(c, 88), g = p.g, m = p.m;
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-1, -1, g.width + 1, g.height + 1)), const Color(0xFF8A6238), h: 0);
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0x40201008));
    // Fächer an der Wand.
    final f = p.hoch ? Rect.fromLTRB(-1, -1, g.width + 1, p.blatt.bottom + 1) : Rect.fromLTRB(-1, -1, g.width + 1, g.height + 1);
    c
      ..save()
      ..clipRect(f);
    final w = 9.4 * m, h = 6.4 * m;
    for (var y = f.top; y < f.bottom; y += h) {
      for (var x = f.left; x < f.right; x += w) {
        final r = Rect.fromLTWH(x + 0.5, y + 0.5, w - 1, h - 1);
        c
          ..drawRect(r, Paint()..color = const Color(0xFF3A2616))
          ..drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.top + 1.2 * m), Paint()..color = const Color(0x80140A04));
        for (var i = 0; i < 4; i++) {
          if (s.z.naechste() < 0.42) continue;
          final b = s.z.zwischen(3.4, 6.6) * m, o = r.bottom - (0.5 + i * 0.75) * m, l = r.left + s.z.zwischen(0.3, 1.6) * m;
          c.drawRect(Rect.fromLTWH(l, o - 0.55 * m, b, 0.6 * m), Paint()..color = [const Color(0xFFD9CBA8), const Color(0xFFBFB08E), const Color(0xFFC9B7A2), const Color(0xFF9DB0B4)][(s.z.naechste() * 4).floor() % 4]);
        }
      }
    }
    c
      ..drawRect(f, Paint()..color = const Color(0x73180E08))
      ..restore();
    s.hauch(p.blatt.center, math.max(p.blatt.width, p.blatt.height) * 0.62, const Color(0x40FFD9A0));
  }

  /// Farben einer Schicht, von unten nach oben immer heller.
  List<Color> get _schichtfarben => switch (stapel) {
    'laub' => const [Color(0xFF7A4B24), Color(0xFFA8642A), Color(0xFFC98A34), Color(0xFFDDAE52)],
    'sand' => const [Color(0xFFB0905A), Color(0xFFC8A96E), Color(0xFFDCC189), Color(0xFFEBD7A8)],
    'papier' => const [Color(0xFFB9AE98), Color(0xFFCFC4AC), Color(0xFFDFD6C2), Color(0xFFEFE8D8)],
    _ => const [Color(0xFF9FB6CC), Color(0xFFB9CCDC), Color(0xFFD3E1EB), Color(0xFFEDF4F8)],
  };

  double _welle(int j, double x) => (math.sin(x * 0.16 / p.m + j * 2.1) * 0.9 + math.sin(x * 0.37 / p.m + j * 4.7) * 0.4) * p.m;

  /// Der Haufen im Schnitt: jede Schicht ein Tag, unten der älteste.
  void _haufen(Canvas c) {
    final s = Stift(c, 21), h = p.haufen, n = p.schichten.length, m = p.m, rahmen = p.hoch ? h.inflate(0) : h.inflate(1);
    final nacht = stapel == 'schnee' || stapel == 'laub';
    s.schatten(Path()..addRect(rahmen), h: 0.8);
    c
      ..drawRect(rahmen, Paint()..color = const Color(0xFF4A2F1A))
      ..save()
      ..clipRect(h)
      ..drawRect(h, Paint()..shader = ui.Gradient.linear(h.topCenter, h.bottomCenter, nacht ? const [Color(0xFF27385A), Color(0xFF5B739A)] : const [Color(0xFF4B4038), Color(0xFF2E2621)]));
    if (nacht) {
      for (var i = 0; i < 26; i++) {
        s.kreis(Offset(s.z.zwischen(h.left, h.right), s.z.zwischen(h.top, h.top + h.height * 0.5)), s.z.zwischen(0.1, 0.32) * m, stapel == 'laub' ? const Color(0x66E0A050) : const Color(0xB3FFFFFF));
      }
    }
    for (var j = n - 1; j >= 0; j--) {
      final f = _schichtfarben[(j * 3 / math.max(1, n - 1)).round()], y = h.bottom - p.band * (j + 1), o = Path()..moveTo(h.left, h.bottom);
      for (var x = h.left; x <= h.right + 0.6; x += 0.6) {
        o.lineTo(x, y + _welle(j, x) + (j == n - 1 ? math.pow((x - h.center.dx) / (h.width / 2), 2) * 1.4 * m : 0));
      }
      o
        ..lineTo(h.right, h.bottom)
        ..close();
      c.drawPath(o, Paint()..shader = ui.Gradient.linear(Offset(0, y - m), Offset(0, y + p.band + m), [ton(f, 0.14), ton(f, -0.1)]));
      s.linie(o, ton(f, 0.5).withValues(alpha: 0.8), 0.28 * m);
      for (var i = 0; i < 46; i++) {
        final q = Offset(s.z.zwischen(h.left, h.right), s.z.zwischen(y + 1.6 * m, y + p.band));
        switch (stapel) {
          case 'laub':
            s.koerper(gedreht(Path()..moveTo(-0.9, 0)..quadraticBezierTo(0, -0.7, 0.9, 0)..quadraticBezierTo(0, 0.7, -0.9, 0)..close(), s.z.zwischen(0, 3), q), ton(f, s.z.zwischen(-0.25, 0.25)), h: 0, kante: 0.04);
          case 'papier':
            s.strich(q, q + Offset(s.z.zwischen(1, 4), s.z.zwischen(-0.3, 0.3)) * m, ton(f, s.z.zwischen(-0.24, 0.24)), 0.2);
          case _:
            s.kreis(q, s.z.zwischen(0.06, 0.2) * m, ton(f, s.z.naechste() < 0.5 ? 0.4 : -0.16).withValues(alpha: 0.7));
        }
      }
    }
    c.restore();
  }

  void _blatt(Canvas c) {
    final s = Stift(c, 9), b = p.blatt, m = p.m, sp = p.s, n = p.netz, zb = p.zelle.width, zh = p.zelle.height;
    s.papier(Path()..addRect(b), const Color(0xFFF4EDDA), h: 1.1, fasern: 420);
    for (final (i, x) in [b.left + 1.6 * m, b.right - 1.6 * m].indexed) {
      s.koerper(kreisPfad(Offset(x, b.top + 1.5 * m), 0.8 * m), i == 0 ? const Color(0xFFD9A93C) : const Color(0xFF5E8A9A), h: 0.4);
    }
    maleText(c, worte.kopf, Offset(b.left + 4 * m, b.top + p.kopf * 0.5 - 2.35 * m), 3.6 * m, tinte, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, mittig: false);
    for (var x = 0; x < 7; x++) {
      maleText(c, worte.tage[x], Offset(n.left + (x + 0.5) * zb, n.top - p.tage * 0.5), 1.85 * m, x == 6 ? rot : const Color(0xFF5A5448), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w700);
    }
    final leute = <String>[];
    // Erst der Untergrund, dann das Netz, dann alles Geschriebene.
    for (final t in sp.tage) {
      final k = p.kasten(t);
      if (t.wer != null) continue;
      c.drawRect(k, Paint()..color = const Color(0xFFE3DAC2));
      c
        ..save()
        ..clipRect(k);
      for (var x = -zh; x < zb; x += 1.15 * m) {
        s.strich(k.bottomLeft + Offset(x, 0), k.bottomLeft + Offset(x + zh, -zh), const Color(0x268A7A58), 0.16);
      }
      c.restore();
    }
    for (final t in sp.tage) {
      c.drawRect(p.kasten(t), _z(const Color(0xFF9A8F78), 0.13 * m));
      // Zwischen zwei Monaten ist der Strich dicker.
      if (t.zahl == 1 && t != sp.tage.first) {
        final k = p.kasten(t);
        s.linie(Path()..moveTo(n.right, k.top)..lineTo(k.left, k.top)..lineTo(k.left, k.bottom)..lineTo(n.left, k.bottom), tinte.withValues(alpha: 0.75), 0.34 * m);
      }
    }
    for (final t in sp.tage) {
      final k = p.kasten(t);
      final z = maleText(c, '${t.zahl}', k.topLeft + Offset(0.7 * m, 0.1 * m), 2.6 * m, t.wer == null ? const Color(0xFFA0522F) : const Color(0xFF3B362C), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w600, mittig: false);
      if (t.zahl == 1 || t == sp.tage.first) {
        // Neben der Zahl, wenn da Platz ist, sonst darunter.
        final w = worte.monate[t.monat - 1], neben = (zb - z.width - 1.5 * m) / (w.length * 0.44), daneben = neben > 1.6 * m;
        maleText(c, w, k.topLeft + (daneben ? Offset(z.width + 1.2 * m, 0.7 * m) : Offset(0.7 * m, z.height * 0.82)), math.min(1.9 * m, daneben ? neben : (zb - 1.3 * m) / (w.length * 0.44)), tinte, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, mittig: false);
      }
      // Wer Dienst hat, dessen Strich geht über alle seine Tage, bis zum Ende der Woche.
      final wer = t.wer;
      if (wer == null || (t.x > 0 && sp.tage.any((v) => v.x == t.x - 1 && v.y == t.y && v.wer == wer))) continue;
      if (!leute.contains(wer)) leute.add(wer);
      var e = t;
      for (final v in sp.tage) {
        if (v.y == t.y && v.x == e.x + 1 && v.wer == wer) e = v;
      }
      final r = Rect.fromLTRB(k.left + 0.5 * m, k.bottom - math.min(3.1 * m, zh * 0.4), p.kasten(e).right - 0.5 * m, k.bottom - 0.6 * m), f = _farben[leute.indexOf(wer) % _farben.length];
      final o = s.klecks(Offset.zero, 1, 1), st = Path()
        ..moveTo(r.left, r.top + s.z.zwischen(0, 0.3))
        ..lineTo(r.right, r.top + s.z.zwischen(-0.2, 0.3))
        ..lineTo(r.right - s.z.zwischen(0, 0.4), r.bottom + s.z.zwischen(-0.2, 0.2))
        ..lineTo(r.left + s.z.zwischen(0, 0.4), r.bottom)
        ..close();
      o.reset();
      c.drawPath(st, Paint()..color = f.withValues(alpha: 0.62));
      s.linie(st, ton(f, -0.3).withValues(alpha: 0.6), 0.14 * m);
      maleText(c, wer, Offset(r.left + 0.6 * m, r.center.dy - math.min(2.5 * m, (r.width - 1.2 * m) / (wer.length * 0.46)) * 0.66), math.min(2.5 * m, (r.width - 1.2 * m) / (wer.length * 0.46)), tinte, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, mittig: false);
    }
    // Wo radiert wurde, ist das Papier ein wenig rau. Man ahnt es, lesen kann man es nicht.
    for (final t in sp.tage) {
      if (!t.stern && t.kritzel.isEmpty) continue;
      final o = _platz(t);
      s.hauch(o, math.min(zb, zh) * 0.34, const Color(0x40FFFFFF));
      c.drawPath(_form(t), _z(const Color(0x0A5A4A30), 0.34 * m));
    }
  }

  /// Rechts oben im Kästchen, zwischen Zahl und Namensstrich.
  Offset _platz(Plantag t) => p.kasten(t).topLeft + Offset(p.zelle.width * 0.62, p.zelle.height * (p.hoch ? 0.38 : 0.34));

  Path _form(Plantag t) {
    final r = math.min(p.zelle.width * 0.27, p.zelle.height * 0.27);
    return (t.stern ? stern(1) : kritzel(t.kritzel)).transform((Matrix4.translationValues(_platz(t).dx, _platz(t).dy, 0)..scaleByDouble(r, r, 1, 1)..rotateZ((t.zahl * 37 % 9 - 4) * 0.05)).storage);
  }

  static Path stern(double r) => vieleck([for (var i = 0; i < 10; i++) Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? r : r * 0.44)]);

  /// Kleine Strichzeichnungen, die jemand ausradiert hat. Sie passen in einen Kreis von eins.
  static Path kritzel(String was) => switch (was) {
    'schneemann' => Path()
      ..addOval(Rect.fromCircle(center: const Offset(0, 0.42), radius: 0.56))
      ..addOval(Rect.fromCircle(center: const Offset(0, -0.4), radius: 0.32))
      ..moveTo(-0.42, -0.68)..lineTo(0.42, -0.68)
      ..moveTo(-0.24, -0.7)..lineTo(-0.2, -1.1)..lineTo(0.22, -1.1)..lineTo(0.24, -0.7)
      ..moveTo(0.02, -0.4)..lineTo(0.5, -0.32),
    'dackel' => Path()
      ..moveTo(-1.1, -0.3)..quadraticBezierTo(-0.9, 0, -0.7, 0.05)..lineTo(0.5, 0)..quadraticBezierTo(0.5, -0.5, 0.8, -0.55)..lineTo(1.2, -0.28)..lineTo(0.86, -0.12)..quadraticBezierTo(0.8, 0.5, 0.5, 0.5)..lineTo(0.5, 0.8)..moveTo(0.3, 0.8)..lineTo(0.3, 0.5)..lineTo(-0.5, 0.5)..lineTo(-0.5, 0.8)..moveTo(-0.7, 0.8)..lineTo(-0.7, 0.05)
      ..moveTo(0.7, -0.5)..quadraticBezierTo(0.5, -0.3, 0.64, -0.02),
    'herz' => Path()..moveTo(0, 0.85)..cubicTo(-1.3, -0.1, -0.8, -0.95, 0, -0.3)..cubicTo(0.8, -0.95, 1.3, -0.1, 0, 0.85),
    'mond' => Path()..moveTo(0.35, -0.9)..arcToPoint(const Offset(0.35, 0.9), radius: const Radius.circular(0.95), clockwise: false)..arcToPoint(const Offset(0.35, -0.9), radius: const Radius.circular(1.15)),
    'fisch' => Path()..moveTo(0.95, 0)..quadraticBezierTo(0.2, -0.8, -0.5, 0)..lineTo(-1, -0.45)..lineTo(-1, 0.45)..lineTo(-0.5, 0)..quadraticBezierTo(0.2, 0.8, 0.95, 0)..addOval(Rect.fromCircle(center: const Offset(0.5, -0.12), radius: 0.06)),
    'krone' => Path()..moveTo(-0.9, 0.6)..lineTo(-1, -0.5)..lineTo(-0.45, 0)..lineTo(0, -0.8)..lineTo(0.45, 0)..lineTo(1, -0.5)..lineTo(0.9, 0.6)..close(),
    _ => Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.85))
      ..addOval(Rect.fromCircle(center: const Offset(-0.3, -0.22), radius: 0.07))
      ..addOval(Rect.fromCircle(center: const Offset(0.3, -0.22), radius: 0.07))
      ..moveTo(-0.42, 0.24)..quadraticBezierTo(0, 0.7, 0.42, 0.24),
  };

  /// Alles dunkel, nur die Rillen bleiben hell. Der Bleistift holt davon hervor, wo er war.
  void _graphit(Canvas c, Rect n) {
    final z = MaterialZufall(77), m = p.m;
    c
      ..saveLayer(n, Paint())
      ..drawRect(n, Paint()..color = const Color(0x7A53545E));
    final st = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 2400; i++) {
      final o = Offset(z.zwischen(n.left - 1, n.right + 1), z.zwischen(n.top - 1, n.bottom + 1)), l = z.zwischen(0.5, 2.2) * m;
      c.drawLine(o - const Offset(0.64, -0.77) * l, o + const Offset(0.64, -0.77) * l, st..strokeWidth = z.zwischen(0.06, 0.2)..color = i % 3 == 0 ? const Color(0x33F1EADA) : const Color(0x3D26262E));
    }
    for (final t in p.s.tage) {
      if (t.stern) {
        c
          ..drawPath(_form(t), Paint()..blendMode = BlendMode.dstOut)
          ..drawPath(_form(t), _z(const Color(0xFF000000), 0.3 * m)..blendMode = BlendMode.dstOut);
      } else if (t.kritzel.isNotEmpty) {
        c.drawPath(_form(t), _z(const Color(0xFF000000), 0.34 * m)..blendMode = BlendMode.dstOut);
      }
    }
    c.restore();
  }

  /// Ein Strich mit der flachen Mine, in Kästchen gerechnet: satt in der Mitte, am Rand schräge Striche.
  void zug(Canvas c, List<Offset> zug) {
    if (zug.isEmpty) return;
    final r = WochenplanSpiel.mine * p.zelle.width * 1.12, q = [for (final o in zug) p.vomNetz(o)];
    final weg = Path()..moveTo(q.first.dx, q.first.dy), duenn = Paint()..strokeCap = StrokeCap.round..strokeWidth = 0.34..color = const Color(0xD8000000);
    if (q.length == 1) weg.lineTo(q.first.dx + 0.01, q.first.dy);
    for (var i = 1; i < q.length; i++) {
      final a = q[i - 1], b = q[i], n = math.max(1, ((b - a).distance / 0.42).ceil());
      weg.lineTo(b.dx, b.dy);
      for (var k = 0; k < n; k++) {
        final o = Offset.lerp(a, b, k / n)!, z = MaterialZufall((o.dx * 91).round() * 31 + (o.dy * 77).round());
        c.drawLine(o - const Offset(0.64, -0.77) * r * z.zwischen(0.72, 1.1), o + const Offset(0.64, -0.77) * r * z.zwischen(0.72, 1.1), duenn);
      }
    }
    c.drawPath(weg, _z(const Color(0xFF000000), r * 1.4));
  }

  /// Ein gefundener Stern bekommt einen goldenen Schein, erst hell, dann ruhig.
  void sternAn(Canvas c, Plantag t, double seit) {
    final an = math.max(0.0, 1 - seit / 0.7), o = _platz(t), r = p.zelle.shortestSide;
    if (an > 0) {
      c.drawCircle(o, r * (0.35 + 0.3 * (1 - an)), Paint()..shader = ui.Gradient.radial(o, r * 0.65, [gold.withValues(alpha: 0.7 * an), gold.withValues(alpha: 0)]));
    }
    c
      ..drawPath(_form(t), Paint()..color = gold)
      ..drawPath(_form(t), _z(const Color(0xFFB07A1E), 0.16 * p.m));
  }

  /// Tage, die nicht mehr infrage kommen, verblassen unter schrägen Strichen.
  void weg(Canvas c, Plantag t, double da) {
    final k = p.kasten(t);
    c
      ..drawRect(k, Paint()..color = const Color(0xFFE9E4D6).withValues(alpha: 0.72 * da))
      ..drawLine(k.bottomLeft + Offset(1 * p.m, -1 * p.m), Offset.lerp(k.bottomLeft + Offset(1 * p.m, -1 * p.m), k.topRight + Offset(-1 * p.m, 1 * p.m), da)!, _z(const Color(0xA6857B68), 0.3 * p.m));
  }

  /// Ein Fund, [b] Einheiten groß.
  void ding(Canvas c, int i, Offset o, double b, {double dreh = 0, double deckt = 1}) {
    final d = dinge[i];
    if (d == null) return;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreh)
      ..drawImageRect(d, Rect.fromLTWH(0, 0, d.width.toDouble(), d.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: b * 20 / 17, height: b * 20 / 17), Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(0, 0, 0, deckt))
      ..restore();
  }

  /// Ein Schildchen unter einem Fund.
  void schild(Canvas c, String t, Offset o, {bool dunkel = false}) {
    if (t.isEmpty) return;
    final b = (t.length * 0.86 + 1.8) * p.m, r = Rect.fromCenter(center: o, width: b, height: 2.7 * p.m), rr = RRect.fromRectAndRadius(r, Radius.circular(0.5 * p.m));
    c
      ..drawRRect(rr.shift(Offset(0.15, 0.25) * p.m), Paint()..color = const Color(0x59100804))
      ..drawRRect(rr, Paint()..color = dunkel ? const Color(0xFFF2C14E) : const Color(0xFFFBF4E2));
    maleText(c, t, o, 1.75 * p.m, const Color(0xFF3B2C1C), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w600);
  }

  /// Der Kringel um den Tag, der übrig bleibt, [da] ist, wie weit er gezogen ist.
  void kringel(Canvas c, Plantag t, double da) {
    if (da <= 0) return;
    final k = p.kasten(t), o = k.center, w = Path(), n = (30 * da).ceil();
    for (var i = 0; i <= n; i++) {
      final a = -2.2 + i / 30 * 7.2, g = 0.62 + 0.03 * math.sin(i * 0.6) + i * 0.0016, q = o + Offset(math.cos(a) * g * k.width, math.sin(a) * g * k.height);
      i == 0 ? w.moveTo(q.dx, q.dy) : w.lineTo(q.dx, q.dy);
    }
    c.drawPath(w, _z(rot, 0.7 * p.m));
  }
}
