import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../kantenprobe_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Wo die Leselupe, das Schmierpapier und der Kasten mit den Werkzeugen liegen.
class Kantenplan {
  Kantenplan(Rect frei, this.g, KantenSpiel s) : hoch = g.height > g.width * 0.9 {
    final n = s.werkzeuge.length;
    final Rect feld;
    if (hoch) {
      final oben = frei.top + 1.2, unten = g.height * 0.803;
      m = math.min(g.width / 57, (unten - oben) / 76);
      lupe = Rect.fromLTRB(2.4, oben, g.width - 2.4, oben + 27 * m);
      blatt = Rect.fromLTRB(4.4, lupe.bottom + 3.4 * m, g.width - 4.4, lupe.bottom + 18 * m);
      feld = Rect.fromLTRB(2, blatt.bottom + 3 * m, g.width - 2, unten);
    } else {
      m = math.min(g.width / 122, g.height / 57);
      final oben = math.max(10.8, math.min(frei.top, 11.6)), rechts = g.width - 11;
      lupe = Rect.fromLTRB(2.6, oben, g.width * 0.5, oben + 27.6 * m);
      blatt = Rect.fromLTRB(g.width * 0.5 + 4, oben - 0.4, rechts - 1, oben + 12 * m);
      feld = Rect.fromLTRB(g.width * 0.5 + 2.4, blatt.bottom + 2.6 * m, rechts, math.min(g.height - 1.6, blatt.bottom + 29 * m));
    }
    final spalten = hoch ? 2 : (n < 4 ? n : (n / 2).ceil()), zeilen = (n / spalten).ceil();
    h = math.min(feld.height / zeilen, 12.8 * m);
    kasten = Rect.fromLTWH(feld.left, feld.top + (hoch ? math.max(0, (feld.height - h * zeilen) * 0.35) : 0), feld.width, h * zeilen);
    for (var i = 0; i < n; i++) {
      final zeile = i ~/ spalten, inZeile = math.min(spalten, n - zeile * spalten), b = kasten.width / spalten;
      faecher.add(Rect.fromLTWH(kasten.center.dx - inZeile * b / 2 + (i % spalten) * b, kasten.top + zeile * h, b, h));
    }
    k = (lupe.width - 4 * m) / 26;
  }

  final Size g;
  final bool hoch;
  late final double m, h, k;
  late final Rect lupe, blatt, kasten;
  final faecher = <Rect>[];

  /// So viel der Breite bekommen im Querformat die Meldungen.
  static const teil = 0.36;

  /// Die Bleistiftlinie auf dem Schmierpapier.
  double get linie => blatt.top + blatt.height * 0.6;

  /// Einheiten je Millimeter auf dem Schmierpapier.
  double get mm => blatt.width / Kantenform.breit;
  Offset punkt(double fort) => Offset(blatt.left + fort * blatt.width, linie);

  /// Hochkant liegt die Probe neben dem Werkzeug, quer darunter.
  Rect karte(int i) => hoch
      ? Rect.fromLTRB(faecher[i].center.dx - faecher[i].width * 0.08, faecher[i].top + 1.2 * m, faecher[i].right - 1.6 * m, faecher[i].bottom - 1.2 * m)
      : Rect.fromLTRB(faecher[i].left + 1.4 * m, faecher[i].top + h * 0.46, faecher[i].right - 1.4 * m, faecher[i].bottom - 1.1 * m);
  Offset geraet(int i) => hoch ? Offset(faecher[i].left + faecher[i].width * 0.225, faecher[i].center.dy - h * 0.1) : Offset(faecher[i].left + faecher[i].width * 0.27, faecher[i].top + h * 0.27);
  Offset schild(int i) => hoch ? Offset(geraet(i).dx, faecher[i].bottom - 1.9 * m) : Offset(faecher[i].left + faecher[i].width * 0.72, faecher[i].top + h * 0.27);
  Size get raum => hoch ? Size(faecher[0].width * 0.4, h - 4.4 * m) : Size(faecher[0].width * 0.44, h * 0.36);

  /// Unter der Lupe: das alte Papier oben, die eigene Probe darunter.
  Rect get altes => Rect.fromLTRB(lupe.left + 2 * m, lupe.top + 1.6 * m, lupe.right - 2 * m, lupe.top + 12 * m);
  Rect get neues => Rect.fromLTRB(lupe.left + 2 * m, lupe.top + 16.2 * m, lupe.right - 2 * m, lupe.top + 22.6 * m);
}

/// Zeichnet Papier mit allen Arten von Kanten und die Werkzeuge, die sie machen.
class Kantenmaler {
  Kantenmaler(this.p, this.s, {required this.dichte, required this.namen}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
      _kasten(c);
    });
  }

  final Kantenplan p;
  final KantenSpiel s;
  final double dichte;
  final Map<Kantenart, String> namen;
  late final ui.Image grund;
  final _bilder = <(Object, int), ui.Image>{};

  void dispose() {
    grund.dispose();
    for (final b in _bilder.values) {
      b.dispose();
    }
  }

  static const papierAlt = Color(0xFFF1E4C4), papierNeu = Color(0xFFEFF0EA), blei = Color(0xFF4A4745), _filz = Color(0xFF27443B), _holz = Color(0xFF8A5C36);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  void _tisch(Canvas c) {
    final r = Offset.zero & p.g, st = Stift(c, 81);
    maleHolz(st, Path()..addRect(r.inflate(1)), const Color(0xFF5B3D28), h: 0);
    for (var y = 11.0; y < r.bottom; y += 21) {
      st
        ..strich(Offset(0, y), Offset(r.right, y), const Color(0x66140A05), 0.3)
        ..strich(Offset(0, y + 0.3), Offset(r.right, y + 0.3), const Color(0x1FFFE2B8), 0.16);
    }
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(p.blatt.center, p.g.longestSide * 0.7, const [Color(0x40FFD9A0), Color(0x00000000), Color(0x99080504)], const [0, 0.5, 1]));
    // Schnipsel, die schon jemand gemacht hat.
    for (var i = 0; i < 16; i++) {
      final o = Offset(st.z.zwischen(2, p.g.width - 2), st.z.zwischen(p.kasten.bottom + 1, math.max(p.kasten.bottom + 2, p.g.height - 2)));
      st.papier(gedreht(st.blatt(st.z.zwischen(1, 3.4), st.z.zwischen(0.5, 1.2), wellig: 0.4), st.z.zwischen(0, 3), o), i.isEven ? papierNeu : papierAlt, h: 0.2, fasern: 6);
    }
    // Die Leselupe: ein Rahmen aus Messing auf grünem Filz.
    final l = p.lupe, m = p.m, rund = RRect.fromRectAndRadius(l, Radius.circular(2.6 * m));
    st
      ..metall(Path()..addRRect(rund), messing, h: 1.2 * m)
      ..linie(Path()..addRRect(rund.deflate(0.5 * m)), const Color(0x66FFF2C8), 0.2 * m);
    final innen = rund.deflate(1.3 * m);
    c
      ..save()
      ..clipRRect(innen)
      ..drawRect(l, Paint()..shader = ui.Gradient.radial(l.center, l.width * 0.6, [ton(_filz, 0.14), _filz, ton(_filz, -0.45)], const [0, 0.5, 1]));
    for (var i = 0; i < 700; i++) {
      final o = Offset(st.z.zwischen(l.left, l.right), st.z.zwischen(l.top, l.bottom)), w = st.z.zwischen(0, math.pi);
      st.strich(o, o + Offset(math.cos(w), math.sin(w)) * 0.7 * m, i.isEven ? const Color(0x14FFFFFF) : const Color(0x1F000000), 0.12 * m);
    }
    c.restore();
  }

  void _kasten(Canvas c) {
    final st = Stift(c, 82), m = p.m, k = p.kasten;
    maleHolz(st, eckPfad(k.center, k.width + 1.4 * m, k.height + 1.4 * m, 1 * m), _holz, h: 1.2 * m);
    final schilder = [for (final w in s.werkzeuge) p.hoch ? namen[w]! : namen[w]!.replaceAll(' ', '\n')];
    final laenge = [for (final n in schilder) ...n.split('\n').map((x) => x.length)].reduce(math.max), schriftgrad = math.min(2.1 * m, p.faecher[0].width * (p.hoch ? 0.39 : 0.46) / math.max(5, laenge) * 1.72);
    for (final i in Iterable<int>.generate(s.werkzeuge.length)) {
      final f = p.faecher[i].deflate(0.55 * m), a = Path()..addRRect(RRect.fromRectAndRadius(f, Radius.circular(0.7 * m)));
      c
        ..save()
        ..clipPath(a)
        ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF39271A), Color(0xFF5A402B)]))
        ..drawRect(Rect.fromLTRB(f.left, f.top, f.right, f.top + 1.4 * m), Paint()..shader = ui.Gradient.linear(f.topCenter, f.topCenter + Offset(0, 1.6 * m), const [Color(0x99000000), Color(0x00000000)]))
        ..restore();
      st.linie(a, const Color(0x40FFDDB0), 0.16 * m);
      // Wo die Probe hinkommt.
      final q = p.karte(i);
      for (final z in (Path()..addRRect(RRect.fromRectAndRadius(q, Radius.circular(0.5 * m)))).computeMetrics()) {
        for (var d = 0.0; d < z.length; d += 1.9 * m) {
          c.drawPath(z.extractPath(d, d + 1.1 * m), _z(const Color(0x4DFFE6C4), 0.2 * m));
        }
      }
      maleText(c, schilder[i], p.schild(i), schriftgrad, const Color(0xFFF0DDBB), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w600, zeile: 1.05);
    }
  }

  // Papier.

  /// Ein Stück Papier in [r], dessen unterer Rand die Kante [f] ab Millimeter [ab] ist, [k] Einheiten je Millimeter.
  static void kante(Canvas c, Kantenform f, Rect r, double k, double ab, Color papier, {double schatten = 0.6, void Function(Canvas c)? drauf}) {
    final a = f.art, z = math.Random(f.art.index * 77 + 5), schritt = a.zaehne || a.scharte || a.boegen ? 0.06 : 0.1, ende = ab + r.width / k;
    double y(double x) => r.bottom + f.tiefe(x.clamp(0, Kantenform.breit)) * k;
    final rand = [for (var x = ab; x <= ende + schritt; x += schritt) Offset(math.min(r.right, r.left + (x - ab) * k), y(x))];
    final form = Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.right, r.top);
    for (final o in rand.reversed) {
      form.lineTo(o.dx, o.dy);
    }
    form.close();
    void pelz(double dunkel) {
      if (a.pelz == 0) return;
      final lang = const [0.0, 0.42, 0.8, 1.7][a.pelz], n = (r.width / k * const [0, 9, 12, 17][a.pelz]).round();
      for (var i = 0; i < n; i++) {
        final x = ab + z.nextDouble() * r.width / k, o = Offset(r.left + (x - ab) * k, y(x) - 0.06 * k), l = lang * (0.35 + 0.65 * z.nextDouble()) * k, w = math.pi / 2 + (z.nextDouble() - 0.5) * (a.pelz == 3 ? 1.1 : 1.7), b = (z.nextDouble() - 0.5) * l * 0.7;
        final e = o + Offset(math.cos(w), math.sin(w)) * l;
        if (e.dx < r.left || e.dx > r.right) continue;
        final faser = Path()
          ..moveTo(o.dx, o.dy)
          ..quadraticBezierTo((o.dx + e.dx) / 2 + b, (o.dy + e.dy) / 2, e.dx, e.dy);
        c.drawPath(dunkel > 0 ? faser.shift(Offset(0.14 * k, 0.2 * k)) : faser, _z(dunkel > 0 ? Color.fromRGBO(0, 0, 0, dunkel) : misch(papier, const Color(0xFFFFFFFF), 0.5 + 0.4 * z.nextDouble()).withValues(alpha: 0.85), (a.pelz == 3 ? 0.07 : 0.085) * k));
      }
    }

    c.drawPath(form.shift(Offset(0.25 * k, 0.4 * k)), Paint()..color = Color.fromRGBO(4, 8, 6, schatten)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.25 * k));
    pelz(0.28);
    c
      ..drawPath(form, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [ton(papier, 0.25), papier, ton(papier, -0.1)], const [0, 0.5, 1]))
      ..save()
      ..clipPath(form);
    for (var i = 0; i < r.width * 5; i++) {
      final o = Offset(r.left + z.nextDouble() * r.width, r.top + z.nextDouble() * (r.height + 2 * k)), w = z.nextDouble() * math.pi;
      c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * 0.4 * k, _z(i.isEven ? const Color(0x12503A20) : const Color(0x22FFFFFF), 0.04 * k));
    }
    drauf?.call(c);
    if (a.pelz > 0) {
      // Wo das Papier auseinandergegangen ist, sieht man sein helles Inneres.
      final tief = const [0.0, 0.5, 1.15, 0.9][a.pelz] * k, band = Path();
      for (final (i, o) in rand.indexed) {
        i == 0 ? band.moveTo(o.dx, o.dy + 0.2 * k) : band.lineTo(o.dx, o.dy + 0.2 * k);
      }
      for (final (i, o) in rand.reversed.indexed) {
        final x = ende - i * schritt;
        band.lineTo(o.dx, o.dy - tief * (0.62 + 0.38 * f.korn((x * 0.8).clamp(0, 60)) + 0.2 * math.sin(x * 2.1)));
      }
      c
        ..drawPath(band..close(), Paint()..color = misch(papier, const Color(0xFFFFFFFF), 0.72))
        ..drawPath(band, _z(ton(papier, -0.3).withValues(alpha: 0.35), 0.05 * k));
    }
    if (a.biss) {
      // Feucht: Das Papier ist dunkler und wellt sich ein wenig.
      final nass = Path()..moveTo(rand.first.dx, rand.first.dy);
      for (final o in rand) {
        nass.lineTo(o.dx, o.dy - 0.9 * k);
      }
      c.drawPath(nass, _z(const Color(0x3D6B5A38), 2.6 * k)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 * k));
      for (var i = 0; i < 5; i++) {
        final o = rand[z.nextInt(rand.length)] - Offset(0, (1.6 + z.nextDouble() * 1.8) * k), q = (0.3 + z.nextDouble() * 0.45) * k;
        c
          ..drawCircle(o, q, Paint()..color = const Color(0x336B5A38))
          ..drawCircle(o - Offset(q * 0.3, q * 0.35), q * 0.28, Paint()..color = const Color(0xB3FFFFFF));
      }
    }
    if (a.falte) {
      final falte = Path()..moveTo(r.left, r.bottom - 1.15 * k);
      for (var x = ab; x <= ende; x += 0.8) {
        falte.lineTo(r.left + (x - ab) * k, r.bottom - 1.15 * k + 0.02 * k * math.sin(x * 3));
      }
      c
        ..drawPath(falte.shift(Offset(0, 0.16 * k)), _z(ton(papier, -0.42).withValues(alpha: 0.7), 0.13 * k))
        ..drawPath(falte, _z(const Color(0xF2FFFFFF), 0.18 * k));
    }
    if (a.punkt) {
      for (final x in f.punkte) {
        final o = Offset(r.left + (x - ab) * k, r.bottom - 1.7 * k);
        if (o.dx < r.left || o.dx > r.right) continue;
        c
          ..drawCircle(o, 0.42 * k, Paint()..color = blei.withValues(alpha: 0.85))
          ..drawLine(o + Offset(0.2 * k, 0.05 * k), o + Offset(1 * k, -0.12 * k), _z(blei.withValues(alpha: 0.22), 0.4 * k));
      }
    }
    c.restore();
    pelz(0);
    if (a.schuppen) {
      for (var i = 0; i < r.width / k * 0.6; i++) {
        final x = z.nextDouble() * r.width / k, o = Offset(r.left + x * k, y(ab + x) - (0.3 + math.pow(z.nextDouble(), 1.6) * 2.4) * k);
        if (o.dx < r.left + k || o.dx > r.right - k || o.dy < r.top + k) continue;
        schuppe(c, o, (0.62 + z.nextDouble() * 0.4) * k, z.nextDouble() * 6);
      }
    }
    if (a.pelz == 0) {
      final linie = Path()..moveTo(rand.first.dx, rand.first.dy);
      for (final o in rand) {
        linie.lineTo(o.dx, o.dy);
      }
      c.drawPath(linie, _z(ton(papier, -0.35).withValues(alpha: 0.6), 0.06 * k));
    }
  }

  /// Eine Fischschuppe: ein durchsichtiges Scheibchen, das in allen Farben glänzt.
  static void schuppe(Canvas c, Offset o, double r, double w) {
    final q = Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 1.62);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..drawOval(q.shift(Offset(r * 0.08, r * 0.1)), Paint()..color = const Color(0x40000000))
      ..drawOval(q, Paint()..shader = ui.Gradient.linear(q.topLeft, q.bottomRight, const [Color(0xE6F2F6F4), Color(0xC7BFD3DA), Color(0xC7CFC4DA), Color(0xD9D3E6DA)], const [0, 0.42, 0.68, 1]));
    for (final t in const [0.3, 0.55, 0.8]) {
      c.drawArc(Rect.fromCircle(center: Offset(-r, 0), radius: r * 2 * t), -0.62, 1.24, false, _z(const Color(0x667791A0), r * 0.09));
    }
    c
      ..drawOval(q, _z(const Color(0x8C5E7683), r * 0.1))
      ..drawArc(q.deflate(r * 0.22), 3.5, 1, false, _z(const Color(0xE6FFFFFF), r * 0.16))
      ..restore();
  }

  ui.Image _raster(Object was, int groesse, Size g, void Function(Canvas c) male) => _bilder[(was, groesse)] ??= rastere(g * dichte, (c) {
    c.scale(dichte);
    male(c);
  });

  static final _pinsel = Paint()..filterQuality = FilterQuality.medium;
  static void _lege(Canvas c, ui.Image b, Rect r, {double alpha = 1}) =>
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, alpha >= 1 ? _pinsel : (Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha)));

  /// Das alte Papier unter der Lupe.
  void altes(Canvas c, Beweiskante b, {double alpha = 1, Offset weg = Offset.zero}) {
    final r = p.altes, luft = 3.8 * p.k, ganz = Rect.fromLTRB(r.left - 0.01, r.top, r.right, r.bottom + luft);
    _lege(
      c,
      _raster(b, 0, ganz.size, (c) {
        final q = Rect.fromLTWH(0, 0, r.width, r.height);
        kante(c, b.form, q, p.k, 2, papierAlt, drauf: (c) {
          for (var i = 1; i < 3; i++) {
            c.drawLine(Offset(0, q.bottom - i * 4.4 * p.k), Offset(q.right, q.bottom - i * 4.4 * p.k), _z(const Color(0x337A93B0), 0.12 * p.k));
          }
          if (b.zeile.isNotEmpty) maleText(c, b.zeile, Offset(q.width * 0.52, q.bottom - 3.6 * p.k), 2.9 * p.k, const Color(0xE63A3F55), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
        });
      }),
      ganz.shift(weg),
      alpha: alpha,
    );
  }

  /// Von hier an ist auf der Karte am meisten zu sehen.
  static double _ab(Kantenform f, double breit) => (switch (f.art) {
    Kantenart.schere => f.schnitte[1].$1 - breit * 0.45,
    Kantenart.lineal => f.punkte.first - breit * 0.4,
    Kantenart.kranich => Kantenform.scharten.first - breit * 0.45,
    _ => 3.0,
  }).clamp(0, 60 - breit).toDouble();

  ui.Image _probe(Kantenform f, Size g, double k, double ab, int nr) => _raster(f, nr, Size(g.width, g.height + 3.8 * k), (c) {
    kante(c, f, Offset.zero & g, k, ab, papierNeu);
  });

  void neues(Canvas c, Kantenform f, Offset von, double t, {double alpha = 1, double wackel = 0}) {
    final r = p.neues, w = Curves.easeOutCubic.transform(t), b = _probe(f, r.size, p.k, 2, 1), ganz = Rect.fromLTWH(r.left, r.top, r.width, r.height + 3.8 * p.k);
    final o = Offset.lerp(von - ganz.center, Offset(wackel, 0), w)!;
    c
      ..save()
      ..translate(ganz.center.dx + o.dx, ganz.center.dy + o.dy)
      ..scale(0.3 + 0.7 * w)
      ..translate(-ganz.center.dx, -ganz.center.dy);
    _lege(c, b, ganz, alpha: alpha);
    c.restore();
  }

  /// Unter der Lupe ist noch Platz für eine Probe.
  void platz(Canvas c, double t) {
    final r = p.neues;
    for (final z in (Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(0.6 * p.m)))).computeMetrics()) {
      for (var d = (t * 1.6) % (2.6 * p.m); d < z.length; d += 2.6 * p.m) {
        c.drawPath(z.extractPath(d, d + 1.5 * p.m), _z(const Color(0x66E8F3E4), 0.26 * p.m));
      }
    }
  }

  /// Das Glas darüber und das Schild am Rahmen.
  void glas(Canvas c, String name) {
    final l = p.lupe, m = p.m, innen = RRect.fromRectAndRadius(l.deflate(1.3 * m), Radius.circular(1.6 * m));
    c
      ..save()
      ..clipRRect(innen)
      ..drawRRect(innen, Paint()..shader = ui.Gradient.linear(l.topLeft, l.bottomRight, const [Color(0x2EFFFFFF), Color(0x05FFFFFF), Color(0x00FFFFFF), Color(0x1F000000)], const [0, 0.24, 0.6, 1]))
      ..drawPath(vieleck([Offset(l.right - 13 * m, l.top), Offset(l.right - 7 * m, l.top), Offset(l.right - 19 * m, l.bottom), Offset(l.right - 25 * m, l.bottom)]), Paint()..color = const Color(0x0FFFFFFF))
      ..restore();
    if (name.isEmpty) return;
    final breit = math.min(l.width * 0.8, 4 * m + name.length * 1.28 * m), st = Stift(c, 83), o = Offset(l.left + 3 * m + breit / 2, l.top + 0.5 * m);
    st.papier(gedreht(eckPfad(Offset.zero, breit, 3.5 * m, 0.3 * m), -0.012, o), const Color(0xFFF6EBCF), h: 0.5 * m, fasern: 12);
    maleText(c, name, o, 2.5 * m, const Color(0xFF3A2E22), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
  }

  /// Die kleine Karte mit der eigenen Probe im Fach.
  void karte(Canvas c, int i, Kantenform f, {double alpha = 1, double gross = 1}) {
    final q = p.karte(i), r = Rect.fromLTRB(q.left, q.top, q.right, q.bottom - 2 * p.k * math.min(1, q.height / (9 * p.m))), k = math.min(p.k, q.height * 0.2);
    final b = _probe(f, r.size, k, _ab(f, r.width / k), 2), ganz = Rect.fromLTWH(r.left, r.top, r.width, r.height + 3.8 * k);
    c
      ..save()
      ..clipRect(p.faecher[i].inflate(gross > 1 ? 9 : -0.3))
      ..translate(ganz.center.dx, ganz.center.dy)
      ..scale(gross)
      ..translate(-ganz.center.dx, -ganz.center.dy);
    _lege(c, b, ganz, alpha: alpha);
    c.restore();
  }

  void leuchte(Canvas c, Rect r, double t) => c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.3), Radius.circular(0.8 * p.m)), _z(Color.fromRGBO(255, 206, 110, 0.5 + 0.3 * math.sin(t * 4)), 0.4 * p.m));

  // Das Schmierpapier.

  /// [text] steht auf dem Teil, der bleibt. [fort]: So weit ist die Kante [f] schon.
  void blatt(Canvas c, Kantenform? f, double fort, {String text = '', double falltSeit = 9, double kommt = 1, Kantenform? gefallen, String gefallenText = '', bool bleibt = false}) {
    final r = p.blatt, k = p.mm, y0 = p.linie, st = Stift(c, 84);
    void inhalt(Canvas c, String text) {
      if (text.isEmpty) {
        for (var i = 0; i < 3; i++) {
          final o = Offset(r.left + (6 + i * 19) * k, r.top + (y0 - r.top) * 0.5);
          c
            ..drawCircle(o, 1.3 * k, _z(const Color(0x9940506A), 0.24 * k))
            ..drawLine(o + Offset(3 * k, -0.7 * k), o + Offset(12.6 * k, -0.7 * k), _z(const Color(0x5540506A), 0.8 * k))
            ..drawLine(o + Offset(3 * k, 1 * k), o + Offset(9 * k, 1 * k), _z(const Color(0x3340506A), 0.6 * k));
        }
      } else {
        maleText(c, text, Offset(r.center.dx, (r.top + y0) / 2), math.min(2.9 * p.m, (y0 - r.top) * 0.36), const Color(0xF23A3F55), breite: r.width * 0.92, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeile: 1.05);
      }
    }

    Path teil(double von, double bis, bool oben, Kantenform? f, [double getrennt = 1]) {
      final w = Path(), ecke = oben ? r.top : r.bottom;
      w
        ..moveTo(r.left + von * r.width, ecke)
        ..lineTo(r.left + bis * r.width, ecke);
      for (var x = bis; x >= von; x -= f != null && (f.art.zaehne || f.art.scharte || f.art.boegen || f.art.biss) ? 0.003 : 0.008) {
        w.lineTo(r.left + x * r.width, y0 + (f == null || x > getrennt ? 0 : f.tiefe(x * Kantenform.breit) * k));
      }
      return w..close();
    }

    void papier(Path w, {double h = 0.5}) {
      st.schatten(w, h: h * p.m, staerke: 0.5);
      c
        ..drawPath(w, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFFFDFDF8), papierNeu, Color(0xFFD8D8CE)], const [0, 0.5, 1]))
        ..drawPath(w, _z(const Color(0x59807A66), 0.12 * p.m));
    }

    // Was eben abgetrennt wurde, fällt herunter, der Rest wandert zur Seite.
    if (falltSeit < 0.7 && gefallen != null) {
      final q = falltSeit / 0.7;
      c
        ..save()
        ..translate(r.left, y0 + q * q * 16 * p.m)
        ..rotate(0.1 + q * 0.5)
        ..translate(-r.left, -y0);
      _mit(c, 1 - q, r.inflate(6), () => papier(teil(0, 1, false, gefallen)));
      c.restore();
      _mit(c, bleibt ? 1 : 1 - math.max(0, (q - 0.5) * 2), r.inflate(6), () {
        papier(teil(0, 1, true, gefallen));
        inhalt(c, gefallenText);
        _rand(c, gefallen, 0, 1);
      });
      return;
    }
    if (bleibt) {
      if (gefallen == null) return;
      papier(teil(0, 1, true, gefallen));
      inhalt(c, gefallenText);
      _rand(c, gefallen, 0, 1);
      return;
    }
    c
      ..save()
      ..translate((1 - Curves.easeOut.transform(kommt)) * -r.width * 1.2, 0);
    if (f == null || fort <= 0) {
      papier(Path()..addRect(r));
      inhalt(c, text);
      _strichel(c, 0);
    } else {
      // Links hinter dem Werkzeug hängt der Streifen schon herunter.
      final o = p.punkt(fort), w = -math.min(0.2, 0.05 + fort * 0.16);
      papier(teil(fort, 1, false, null));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w)
        ..translate(-o.dx, -o.dy);
      papier(teil(0, fort, false, f), h: 1);
      c.restore();
      papier(teil(0, 1, true, f, fort), h: 0.2);
      inhalt(c, text);
      _rand(c, f, 0, fort);
      _strichel(c, fort);
    }
    c.restore();
  }

  void _mit(Canvas c, double alpha, Rect r, void Function() male) {
    if (alpha >= 1) return male();
    c.saveLayer(r.inflate(20), Paint()..color = Color.fromRGBO(255, 255, 255, alpha.clamp(0, 1)));
    male();
    c.restore();
  }

  /// Heller Pelz, Falte oder nasser Streifen entlang der Kante, von oben gesehen.
  void _rand(Canvas c, Kantenform f, double von, double bis) {
    final k = p.mm, r = p.blatt, w = Path();
    for (var x = von; x <= bis; x += 0.008) {
      final o = Offset(r.left + x * r.width, p.linie + f.tiefe(x * Kantenform.breit) * k);
      x == von ? w.moveTo(o.dx, o.dy) : w.lineTo(o.dx, o.dy);
    }
    if (f.art.pelz > 0) c.drawPath(w, _z(const Color(0xFFFFFFFF), (0.5 + 0.35 * f.art.pelz) * k));
    if (f.art.falte) c.drawPath(w.shift(Offset(0, -1.3 * k)), _z(const Color(0x66909088), 0.3 * k));
    if (f.art == Kantenart.wasser || f.art.biss) c.drawPath(w.shift(Offset(0, -0.8 * k)), _z(f.art.biss ? const Color(0x336B5A38) : const Color(0x408FB4C8), 2.4 * k));
    if (f.art.schuppen) {
      final z = math.Random(4);
      for (var x = von + 0.03; x < bis; x += 0.05 + z.nextDouble() * 0.07) {
        schuppe(c, Offset(r.left + x * r.width, p.linie + f.tiefe(x * Kantenform.breit) * k - (0.6 + z.nextDouble() * 2.6) * k), 0.85 * k, z.nextDouble() * 6);
      }
    }
  }

  void _strichel(Canvas c, double ab) {
    final r = p.blatt;
    for (var x = r.left + ab * r.width; x < r.right; x += 2.2 * p.m) {
      c.drawLine(Offset(x, p.linie), Offset(math.min(r.right, x + 1.2 * p.m), p.linie), _z(const Color(0x994A4745), 0.24 * p.m));
    }
  }

  // Die Werkzeuge. Der Punkt, an dem sie arbeiten, liegt im Nullpunkt, es geht nach rechts.

  void ruht(Canvas c, int i, Kantenart w, {double blass = 1}) {
    final f = p.faecher[i], raum = p.raum, k = math.min(raum.width / 13, raum.height / (p.hoch ? 7.6 : 6));
    _mit(c, blass, f, () {
      c
        ..save()
        ..translate(p.geraet(i).dx, p.geraet(i).dy)
        ..scale(k);
      switch (w) {
        case Kantenart.schere:
          c.translate(5.4, 0);
          schere(c, 0.24);
        case Kantenart.messer:
          c.translate(-5, 2.4);
          messer(c, w: 0.18);
        case Kantenart.lineal:
          c.rotate(-0.24);
          lineal(c, 12.4);
        case Kantenart.hand:
          c
            ..translate(0.3, 1.2)
            ..scale(0.33);
          Mime.hand(c, Offset.zero, Hand.spitz.mit(w: 0.2));
        case Kantenart.falz:
          c
            ..rotate(-0.28)
            ..translate(5.4, 0);
          falzbein(c);
        case Kantenart.wasser:
          c.translate(-5.2, 1.6);
          pinsel(c, w: 0.2);
        case Kantenart.zacken:
          c.translate(-4, 1);
          zackenrad(c, 0, w: 0.2);
        case Kantenart.kranich:
          c
            ..rotate(-0.1)
            ..translate(5, 0);
          kranich(c, 0.17);
        case Kantenart.fisch:
          c.translate(5, 0);
          fischschere(c, 0.3);
        case Kantenart.stick:
          c
            ..rotate(-0.2)
            ..scale(0.92)
            ..translate(4.4, 0);
          stickschere(c, 0.24);
        case Kantenart.gebiss:
          c
            ..translate(0, 0.2)
            ..scale(0.92);
          gebiss(c, 0.35);
      }
      c.restore();
    });
  }

  /// Ein Werkzeug bei der Arbeit, [fort] Teile des Blattes weit.
  void arbeitet(Canvas c, Kantenart w, double fort, double t, {required bool zieht, double y = 0}) {
    // Die Scharte hüpft: Da springt die ganze Schere.
    final hopst = w.scharte ? Kantenform.scharten.map((s) => math.exp(-math.pow((fort * Kantenform.breit - s - 0.6) / 1.3, 2))).reduce(math.max).toDouble() : 0.0;
    final o = p.punkt(fort) + Offset(0, y * p.mm - hopst * 1.3 * p.m), k = p.m * 1.05;
    if (w == Kantenart.lineal) {
      c
        ..save()
        ..translate(p.blatt.center.dx, p.linie - 1.45 * p.m);
      lineal(c, p.blatt.width + 4 * p.m, dick: 2.7 * p.m);
      c.restore();
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    switch (w) {
      case Kantenart.schere:
        schere(c, zieht ? 0.12 + 0.26 * math.sin(fort * 6 * math.pi).abs() : 0.34);
      case Kantenart.messer:
        messer(c, w: 0.75);
      case Kantenart.lineal || Kantenart.hand:
        c
          ..translate(1.1, 5 + (zieht ? 0.5 * math.sin(t * 14) : 0))
          ..scale(0.46);
        Mime.hand(c, Offset.zero, Hand.spitz.mit(w: -0.5));
      case Kantenart.falz:
        c.rotate(-0.9);
        falzbein(c);
      case Kantenart.wasser:
        pinsel(c, w: 0.8);
      case Kantenart.zacken:
        zackenrad(c, fort * 40, w: 0.7);
      case Kantenart.kranich:
        kranich(c, zieht ? 0.1 + 0.2 * math.sin(fort * 2 * math.pi).abs() : 0.28);
      case Kantenart.fisch:
        fischschere(c, zieht ? 0.12 + 0.24 * math.sin(fort * 4 * math.pi).abs() : 0.34);
      case Kantenart.stick:
        stickschere(c, zieht ? 0.1 + 0.26 * math.sin(fort * 18 * math.pi).abs() : 0.34);
      case Kantenart.gebiss:
        c.translate(-1.2, 0);
        gebiss(c, zieht ? math.sin((fort * 3 + 0.5) * math.pi).abs() : 0.8);
    }
    c.restore();
  }

  /// Mr Cranes Schere: Der Schnabel schneidet, der Bauch ist das Gelenk, die Beine sind die Griffe.
  static void kranich(Canvas c, double auf) {
    final st = Stift(c, 91);
    const gold = Color(0xFFD0A64C);
    for (final v in const [1.0, -1.0]) {
      c
        ..save()
        ..translate(-5.4, 0)
        ..rotate(auf * v);
      st
        // Das Bein und die Zehen, durch die der Finger geht.
        ..koerper(Path()..moveTo(0.2, 0.25 * v)..quadraticBezierTo(-1.6, 1.15 * v, -3, 0.95 * v)..lineTo(-3, 0.5 * v)..quadraticBezierTo(-1.4, 0.5 * v, 0, -0.35 * v)..close(), ton(gold, -0.16), h: 0.25, glanz: 0.45)
        ..koerper(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addOval(Rect.fromCenter(center: Offset(-4.3, 1.2 * v), width: 3, height: 2.3))
            ..addOval(Rect.fromCenter(center: Offset(-4.3, 1.2 * v), width: 1.9, height: 1.25)),
          gold,
          h: 0.35,
          glanz: 0.5,
        )
        // Eine Hälfte vom Schnabel.
        ..metall(Path()..moveTo(1.4, -0.55 * v)..quadraticBezierTo(4.4, -0.34 * v, 6.8, 0.05 * v)..lineTo(1.2, 0.22 * v)..close(), const Color(0xFFC9CDD0), h: 0.25);
      if (v > 0) {
        // Die Scharte.
        st.strich(const Offset(5.1, -0.24), const Offset(5.25, 0.06), const Color(0xCC2A2A2E), 0.16);
      }
      c.restore();
    }
    st
      ..koerper(Path()..moveTo(-7.8, 0.1)..quadraticBezierTo(-6.9, -1.6, -5.2, -1.15)..quadraticBezierTo(-4.2, -1.1, -3.6, -0.72)..quadraticBezierTo(-3.1, -0.3, -3.6, 0.1)..quadraticBezierTo(-4.6, 0.3, -5, 0.85)..quadraticBezierTo(-6.6, 1.3, -7.8, 0.1)..close(), gold, h: 0.4, glanz: 0.55)
      ..kreis(const Offset(-3.95, -0.42), 0.2, const Color(0xFF3A2412));
    for (var i = 0; i < 3; i++) {
      st.linie(Path()..moveTo(-7.2 + i * 0.55, -0.5 + i * 0.05)..quadraticBezierTo(-6.6 + i * 0.5, 0.1, -6.9 + i * 0.55, 0.65), const Color(0x99704C18), 0.14);
    }
    st.metall(kreisPfad(const Offset(-5.4, 0), 0.32), const Color(0xFF9A7A34), h: 0.08);
  }

  /// Mrs Hobbs’ Schere für den Fisch: dicke Klingen mit Zähnen, dicke Griffe.
  static void fischschere(Canvas c, double auf) {
    final st = Stift(c, 92);
    for (final v in const [1.0, -1.0]) {
      c
        ..save()
        ..translate(-4.6, 0)
        ..rotate(auf * v);
      final klinge = Path()
        ..moveTo(-1, -1.05 * v)
        ..lineTo(1.6, -1.15 * v)
        ..quadraticBezierTo(5, -0.9 * v, 6.1, 0.1 * v);
      for (var i = 9; i >= 0; i--) {
        klinge
          ..lineTo(0.2 + i * 0.58, 0.34 * v)
          ..lineTo(-0.1 + i * 0.58, 0.1 * v);
      }
      st
        ..metall(klinge..close(), const Color(0xFF9FA8AE), h: 0.4)
        ..koerper(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(-4.1, 1.75 * v), width: 5.4, height: 2.9), const Radius.circular(1.45)))
            ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(-4.4, 1.8 * v), width: 3.7, height: 1.4), const Radius.circular(0.7))),
          const Color(0xFF2E6E72),
          h: 0.45,
          glanz: 0.45,
        );
      c.restore();
    }
    st.metall(kreisPfad(const Offset(-4.6, 0), 0.75), const Color(0xFFB9A06A), h: 0.15);
    schuppe(c, const Offset(-1.4, -0.9), 0.42, 1);
    schuppe(c, const Offset(-3, 1.1), 0.36, 3);
  }

  /// Lady Constances Schere: kurze spitze Klingen, viel Schnörkel.
  static void stickschere(Canvas c, double auf) {
    final st = Stift(c, 93);
    const silber = Color(0xFFD5D2C8);
    for (final v in const [1.0, -1.0]) {
      c
        ..save()
        ..translate(-3.6, 0)
        ..rotate(auf * v);
      st
        ..metall(Path()..moveTo(-0.5, -0.5 * v)..quadraticBezierTo(2.4, -0.5 * v, 5, 0.04 * v)..lineTo(-0.4, 0.2 * v)..close(), const Color(0xFFC4CACF), h: 0.22)
        ..linie(Path()..moveTo(0, 0)..cubicTo(-1.4, 0.1 * v, -1.2, 1.5 * v, -2.4, 0.9 * v)..cubicTo(-3.2, 0.4 * v, -2.2, -0.1 * v, -2, 0.6 * v), silber, 0.42)
        ..koerper(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addOval(Rect.fromCenter(center: Offset(-4.1, 1.35 * v), width: 3.2, height: 2.6))
            ..addOval(Rect.fromCenter(center: Offset(-4.1, 1.35 * v), width: 2.3, height: 1.7)),
          silber,
          h: 0.3,
          glanz: 0.5,
        )
        ..kreis(Offset(-5.8, 1.5 * v), 0.3, silber);
      c.restore();
    }
    st.koerper(kreisPfad(const Offset(-3.6, 0), 0.5), const Color(0xFF7FA6B4), h: 0.12, glanz: 0.6);
  }

  /// Zwei Reihen Zähne, [auf] sagt, wie weit der Mund offen ist.
  static void gebiss(Canvas c, double auf) {
    final st = Stift(c, 94);
    for (final v in const [1.0, -1.0]) {
      c
        ..save()
        ..translate(0, v * (0.25 + 1.5 * auf));
      st.koerper(
        Path()
          ..moveTo(-4.4, 0.7 * v)
          ..quadraticBezierTo(-4.3, 2.6 * v, 0, 2.7 * v)
          ..quadraticBezierTo(4.3, 2.6 * v, 4.4, 0.7 * v)
          ..quadraticBezierTo(0, 1.5 * v, -4.4, 0.7 * v)
          ..close(),
        const Color(0xFFDB9A8E),
        h: 0.4,
        glanz: 0.4,
      );
      const breit = [1.15, 1.25, 1.1, 1.35, 1.35, 1.1, 1.25, 1.15];
      var x = -4.35;
      for (final (i, b) in breit.indexed) {
        final mitte = x + b / 2, lang = 1.5 + 0.35 * math.cos(mitte * 0.42) + (i == 2 || i == 5 ? 0.18 : 0), oben = 1.5 - 0.055 * mitte * mitte;
        st.koerper(eckPfad(Offset(mitte, v * (oben - lang / 2)), b * 0.94, lang, 0.34), i == 5 && v < 0 ? const Color(0xFFE0B04A) : const Color(0xFFFAF4E4), h: 0.14, glanz: 0.5);
        x += b;
      }
      c.restore();
    }
  }

  static void schere(Canvas c, double auf) {
    final st = Stift(c, 85);
    for (final v in const [1.0, -1.0]) {
      c
        ..save()
        ..translate(-5, 0)
        ..rotate(auf * v);
      st
        ..metall(Path()..moveTo(-1, -0.7 * v)..lineTo(1, -0.75 * v)..quadraticBezierTo(4.6, -0.5 * v, 6.4, 0.08 * v)..lineTo(-0.6, 0.3 * v)..close(), const Color(0xFFB6BCC2), h: 0.35)
        ..koerper(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addOval(Rect.fromCenter(center: Offset(-4.3, 1.5 * v), width: 4.4, height: 3))
            ..addOval(Rect.fromCenter(center: Offset(-4.3, 1.5 * v), width: 2.9, height: 1.7)),
          const Color(0xFF24262B),
          h: 0.4,
          glanz: 0.4,
        )
        ..koerper(vieleck([Offset(-2.6, 0.9 * v), Offset(-0.6, 0.2 * v), Offset(-0.6, -0.6 * v), Offset(-2.9, 0.1 * v)]), const Color(0xFF24262B), h: 0.2, glanz: 0.4);
      c.restore();
    }
    st.metall(kreisPfad(const Offset(-5, 0), 0.5), messing, h: 0.1);
  }

  static void messer(Canvas c, {required double w}) {
    final st = Stift(c, 86);
    c.rotate(-w);
    st
      ..metall(vieleck(const [Offset(0, 0), Offset(3, -0.9), Offset(3.4, 0.5), Offset(1.4, 0.45)]), const Color(0xFFC6CCD2), h: 0.25)
      ..metall(eckPfad(const Offset(3.9, -0.15), 1.6, 1.5, 0.3), messing, h: 0.3)
      ..koerper(Path()..moveTo(4.6, -0.9)..quadraticBezierTo(8, -1.5, 11.2, -0.8)..quadraticBezierTo(11.9, -0.1, 11.2, 0.6)..quadraticBezierTo(8, 1.1, 4.6, 0.6)..close(), const Color(0xFF7A4A2A), h: 0.5, glanz: 0.4);
  }

  static void lineal(Canvas c, double lang, {double dick = 2.5}) {
    final st = Stift(c, 87);
    st.koerper(eckPfad(Offset.zero, lang, dick, dick * 0.08), const Color(0xFFDDB468), h: dick * 0.18, glanz: 0.3);
    final n = (lang / (dick * 0.26)).floor();
    for (var i = 1; i < n; i++) {
      final x = -lang / 2 + i * lang / n;
      st.strich(Offset(x, dick * 0.48), Offset(x, dick * (i % 5 == 0 ? 0.12 : 0.28)), const Color(0xCC2A1E10), dick * 0.035);
    }
    st.kreis(Offset(lang / 2 - dick * 0.5, -dick * 0.12), dick * 0.12, const Color(0xFF4A3218));
  }

  static void falzbein(Canvas c) {
    final st = Stift(c, 88);
    st
      ..koerper(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-1.4, -1.3, -3.6, -1.35)
          ..lineTo(-10, -1.1)
          ..quadraticBezierTo(-11.6, 0, -10, 1.1)
          ..lineTo(-3.6, 1)
          ..quadraticBezierTo(-1.2, 0.8, 0, 0)
          ..close(),
        const Color(0xFFF2E8D0),
        h: 0.5,
        glanz: 0.5,
      )
      ..strich(const Offset(-9.4, -0.5), const Offset(-3, -0.6), const Color(0x99FFFFFF), 0.25)
      ..linie(kreisPfad(const Offset(-9.7, 0), 0.42), const Color(0x88735A36), 0.2);
  }

  static void pinsel(Canvas c, {required double w}) {
    c
      ..save()
      ..rotate(math.pi - w)
      ..translate(-6.2, 0);
    fundstuecke['pinsel']!.male(Stift(c, 89, farbe: const Color(0xFF3F6E8C)));
    c.restore();
    final st = Stift(c, 89);
    st
      ..kreis(const Offset(-0.9, 0.7), 0.5, const Color(0x8879B7D6))
      ..kreis(const Offset(-1.05, 0.55), 0.16, const Color(0xCCFFFFFF));
  }

  static void zackenrad(Canvas c, double dreh, {required double w}) {
    final st = Stift(c, 90);
    c.rotate(-w);
    st
      ..koerper(Path()..moveTo(3.6, -0.6)..quadraticBezierTo(8, -1.3, 11, -0.7)..quadraticBezierTo(11.8, 0, 11, 0.7)..quadraticBezierTo(8, 1.1, 3.6, 0.6)..close(), const Color(0xFF9A5B33), h: 0.5, glanz: 0.4)
      ..metall(eckPfad(const Offset(2.4, 0), 3, 0.8, 0.3), const Color(0xFFB6BCC2), h: 0.3);
    final rad = Path();
    for (var i = 0; i < 32; i++) {
      final o = Offset.fromDirection(dreh + i / 32 * 2 * math.pi, i.isEven ? 2.1 : 1.6);
      i == 0 ? rad.moveTo(o.dx, o.dy) : rad.lineTo(o.dx, o.dy);
    }
    st
      ..metall(rad..close(), const Color(0xFFC9A24A), h: 0.35)
      ..koerper(kreisPfad(Offset.zero, 0.55), const Color(0xFF5A4A34), h: 0.1);
  }
}
