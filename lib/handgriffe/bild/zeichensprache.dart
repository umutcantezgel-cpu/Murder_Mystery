import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/schriften.dart' show MSchriftFamilie;
import '../zeichensprache_spiel.dart';
import 'geraet.dart' show maleHolz, maleSchraube, maleText;
import 'mime.dart';
import 'stift.dart';

/// Oben oder links steht, wer es vormacht, mit einem Block daneben. Darunter oder rechts die Scheibe, in der man sich selbst sieht, mit den Handformen an den Seiten.
class Zeichenplan {
  Zeichenplan(Rect frei, this.g, int formen) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final h = (g.height * 0.815 - frei.top + 1) / 2;
      breite = math.min(h * 0.99, g.width * 0.72);
      buehne = Rect.fromLTRB(0, 0, g.width, frei.top - 1 + h);
      ecke = Offset(g.width * 0.338 - breite / 2, buehne.bottom - breite * 1.09);
      block = Rect.fromLTRB(g.width * 0.665, frei.top + 1.4, g.width - 2, math.min(buehne.bottom - 2.4, frei.top + 36));
      scheibe = Rect.fromLTRB(11.6, buehne.bottom + 1.6, g.width - 11.6, g.height * 0.815);
      breiteDu = math.min(scheibe.height * 1.02, scheibe.width * 1.14);
      eckeDu = Offset(scheibe.center.dx - breiteDu / 2, scheibe.bottom - breiteDu * 1.13);
      final je = (formen / 2).ceil(), sh = math.min(scheibe.height / je, 12.5);
      for (var i = 0; i < formen; i++) {
        final links = i < je, n = links ? je : formen - je, k = links ? i : i - je;
        karten.add(Rect.fromCenter(center: Offset(links ? 5.9 : g.width - 5.9, scheibe.center.dy + (k - (n - 1) / 2) * sh), width: 9.4, height: math.min(sh - 1, 11)));
      }
    } else {
      final unten = g.height;
      buehne = Rect.fromLTRB(0, 0, g.width * 0.475, unten);
      breite = math.min((unten - 9) * 0.86, g.width * 0.32);
      ecke = Offset(g.width * 0.165 - breite / 2, unten - breite * 1.13);
      block = Rect.fromLTRB(g.width * 0.325, math.max(10.5, frei.top - 1), g.width * 0.465, unten * 0.77);
      scheibe = Rect.fromLTRB(g.width * 0.575, 3.4, g.width * 0.868, unten - 2);
      breiteDu = math.min(scheibe.height * 0.86, scheibe.width * 1.4);
      eckeDu = Offset(scheibe.center.dx - breiteDu / 2, scheibe.bottom - breiteDu * 1.13);
      final je = (formen / 2).ceil(), sh = math.min((unten - 7) / je, 14.5), b = math.min(g.width * 0.076, sh - 1.4);
      for (var i = 0; i < formen; i++) {
        final links = i < je, n = links ? je : formen - je, k = links ? i : i - je;
        // Rechts unten sitzt der Knopf für den Tipp.
        final y = links ? unten / 2 + 0.5 + (k - (n - 1) / 2) * sh : 4.2 + (k + 0.5) * math.min(sh, unten * 0.6 / n);
        karten.add(Rect.fromCenter(center: Offset(links ? g.width * 0.528 : g.width * 0.918, y), width: b, height: math.min(sh - 1.2, links ? 14 : unten * 0.6 / n - 1)));
      }
    }
  }

  final Size g;
  final bool hoch;
  late final Rect buehne, block, scheibe;

  /// Wie breit die beiden Bildnisse sind und wo ihre Ecke liegt.
  late final double breite, breiteDu;
  late final Offset ecke, eckeDu;
  final karten = <Rect>[];

  /// So viel der Breite dürfen die Meldungen quer einnehmen.
  static const teil = 0.47;
}

/// Eine Hand, wie [f] sie formt. [zu] ist, wie weit sie gerade zugeht. [w] zeigt nach oben, wenn es null ist.
Hand handBild(Handform f, {double w = 0, double zu = 0, bool rechts = true, double t = 0, bool lebt = false}) {
  final h = switch (f) {
    Handform.schnabel => Hand(f: const [1, 0.85, 0.05, 0.03, 0], spreiz: 0.1, kneif: 0.1 + 0.9 * zu, d: -1),
    Handform.zwei => Hand(f: const [0.05, 1, 1, 0, 0], spreiz: 2.0 * (1 - zu), d: -1),
    Handform.finger => const Hand(f: [0.1, 1, 0, 0, 0], spreiz: 0, d: -1),
    Handform.flach => const Hand(f: [0.45, 1, 1, 1, 1], spreiz: 0, d: -1),
    Handform.offen => Hand(f: [for (var i = 0; i < 5; i++) (i == 0 ? 0.9 : 1.0) - (lebt ? 0.16 + 0.16 * math.sin(t * 15 + i * 1.7) : 0)], spreiz: 1, d: -1),
    Handform.faust => const Hand(f: [0, 0, 0, 0, 0], spreiz: 0, d: -1),
    Handform.daumen => const Hand(f: [1, 0, 0, 0, 0], spreiz: 0),
    Handform.hoerer => const Hand(f: [1, 0, 0, 0, 1], spreiz: 1.2),
  };
  return h.mit(w: w, d: rechts ? h.d : -h.d);
}

/// Wie sie frei in der Luft gehalten wird.
double freierWinkel(Handform f, bool rechts) => switch (f) { Handform.daumen => -1.45, Handform.hoerer => -0.5, _ => 0.1 } * (rechts ? 1 : -1);

Koerper koerperVon(Mime m) => Koerper(auge: m.masse.auge, mund: m.masse.mund, kinn: m.masse.kinn, kopf: m.masse.kopf, schulter: m.masse.schulterY);

double _weich(double t, double a, double b) {
  final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

/// So lange dauert ein Wort, wenn man es langsam zeigt.
const zeichendauer = 2.8;

/// Wie jemand nach [t] Sekunden [z] zeigt.
Haltung zeichenhaltung(Zeichen z, double t, Mime m) {
  final k = koerperVon(m), da = _weich(t, 0, 0.5), u = t - 0.5, h = ruhe(m, t)..lid = 0;
  final links = Offset(40, k.schulter + 17);
  final (ziel, w0) = k.griff(z.form, z.ort, true, links);
  var o = ziel, w = w0, zu = 0.0, klein = 0.0;
  if (u > 0) {
    switch (z.zug) {
      case Handzug.tippen:
        final x = math.sin(u * 2 * math.pi * 1.5), auf = x > 0 ? x : 0.0;
        zu = z.form == Handform.schnabel || z.form == Handform.zwei ? 0.5 - 0.5 * math.cos(u * 2 * math.pi * 1.5) : 0;
        if (zu == 0) o += switch (z.ort) { Handort.hand => Offset(0, -5 * auf), Handort.oben => Offset(4 * auf, 2 * auf), _ => Offset(5 * auf, 0) };
      case Handzug.huepfen:
        final p = _weich(u, 0.2, 1.7);
        o += Offset(27 * p, -9 * math.sin(p * 3 * math.pi).abs());
        zu = 0.5 * math.sin(p * 3 * math.pi).abs();
      case Handzug.still:
        klein = 1;
      case Handzug.wackeln:
        final x = math.sin(u * 2 * math.pi * (z.form == Handform.faust ? 5.5 : 2.3));
        if (z.form == Handform.faust) {
          o += Offset(1.3 * x, 0);
        } else {
          w += 0.3 * x;
        }
      case Handzug.weg:
        final p = _weich(u, 0.25, 1.0);
        o += Offset(13, 21) * p;
        w += 0.55 * p;
      case Handzug.hoch:
        o += Offset(3, -23) * _weich(u, 0.25, 1.0);
      case Handzug.kreis:
        final p = u * 2 * math.pi * 0.95;
        o += Offset(math.cos(p) - 1, math.sin(p)) * 7;
    }
  }
  h
    ..b = Offset.lerp(h.b, o, da)!
    ..hb = Hand.mische(h.hb, handBild(z.form, w: w, zu: zu, t: t, lebt: z.zug == Handzug.wackeln && z.beide && z.form == Handform.offen), da)
    ..eb = Offset.lerp(h.eb, z.ort == Handort.oben ? const Offset(0.95, 0.35) : const Offset(0.85, 0.5), da)!
    ..kopf = 0.05 * klein
    ..nick = z.zug == Handzug.weg ? 0.9 * _weich(u, 0.2, 0.9) : 0
    ..miene = switch (z.zug) { Handzug.weg || Handzug.wackeln => 'froh', Handzug.huepfen => 'runter', Handzug.still => z.ort == Handort.ohr ? 'froh' : 'ruhig', _ => 'ruhig' };
  if (z.beide) {
    h
      ..a = Offset(100 - h.b.dx, h.b.dy)
      ..ha = h.hb.mit(w: -h.hb.w, d: -h.hb.d)
      ..ea = h.eb;
  } else if (z.unter case final f?) {
    h
      ..a = Offset.lerp(h.a, links, da)!
      ..ha = Hand.mische(h.ha, f == Handform.flach ? Hand.flach.mit(w: 1.5, d: -1) : handBild(f, w: 1.2, rechts: false), da);
  }
  return h;
}

/// Alles, was sich nicht bewegt, und die Figuren.
class Zeichenmaler {
  Zeichenmaler(this.p, this.s, LookDef look, {required this.dichte, required this.ort}) {
    wer = Mime(look, p.breite, dichte, haut: parseHex(look.skin) ?? const Color(0xFFE0B89A));
    du = Mime(ort == 'palazzo' ? spiegelbildAlt : spiegelbild, p.breiteDu, dichte, haut: _duHaut);
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
      _scheibe(c);
    });
    glanz = rastere(p.scheibe.size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(-p.scheibe.left, -p.scheibe.top);
      _glanz(c);
    });
    for (final (i, f) in s.formen.indexed) {
      karten.add(rastere(Size(p.karten[i].width + 2, p.karten[i].height + 2) * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(1 - p.karten[i].left, 1 - p.karten[i].top);
        _karte(c, p.karten[i], f, i);
      }));
    }
  }

  final Zeichenplan p;
  final ZeichenspracheSpiel s;
  final double dichte;
  final String ort;
  late final Mime wer, du;
  late final ui.Image grund, glanz;
  final karten = <ui.Image>[];
  ui.Image? _block;
  String _blockstand = '';

  static const _duHaut = Color(0xFFDCE9EC);

  /// Man selbst, wie man in einer Scheibe aussieht: ein Hut, ein Mantel und wenig Farbe.
  static const spiegelbild = LookDef(coat: '#56788a', skin: '#a9c3cc', hair: '#5d7d8b', hat: 'fedora', headColor: '#44626f', gender: 'd', feature: 'glatt rasiert', clothing: 'Mantel');

  /// Dasselbe im Jahr 1764.
  static const spiegelbildAlt = LookDef(coat: '#56788a', skin: '#a9c3cc', hair: '#5d7d8b', hat: 'dreispitz', headColor: '#44626f', gender: 'd', feature: 'glatt rasiert', clothing: 'Kniehose,Reiserock,Spitzenjabot');

  void dispose() {
    wer.dispose();
    du.dispose();
    grund.dispose();
    glanz.dispose();
    _block?.dispose();
    for (final k in karten) {
      k.dispose();
    }
  }

  static void bild(Canvas c, ui.Image i, Rect r, [Paint? f]) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), r, (f ?? Paint())..filterQuality = FilterQuality.medium);

  /// Vom Bildschirm in Hundertstel der eigenen Büste und zurück.
  Offset zuDir(Offset o) => ((o - p.eckeDu) * (100 / p.breiteDu) - Offset(50, du.masse.hoch)) / du.masse.mass + const Offset(50, 50);
  Offset vonDir(Offset o) => du.imBild(o, p.eckeDu, p.breiteDu);

  // -------------------------------------------------------------------- Räume

  void _raum(Canvas c) {
    final s = Stift(c, 31), alles = Offset.zero & p.g, b = p.buehne;
    if (ort == 'freibad') return _freibad(c, s, alles, b);
    final studio = ort == 'studio';
    final wand = studio ? const Color(0xFF2C3B45) : (ort == 'palazzo' ? const Color(0xFF5E2B36) : const Color(0xFF5B4A46));
    c.drawRect(alles, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(wand, -0.45), wand, ton(wand, -0.5)], stops: const [0, 0.4, 1]).createShader(alles));
    // Tapete in Streifen, im Studio Filz in Bahnen.
    for (var x = -1.0, i = 0; x < p.g.width; x += studio ? 8 : 4.4, i++) {
      if (i.isEven || studio) c.drawRect(Rect.fromLTWH(x, 0, studio ? 7.6 : 2.2, p.g.height), Paint()..color = Color.fromRGBO(255, 236, 210, studio ? 0.03 : 0.045));
      if (ort == 'palazzo') {
        // Damast: Palmetten statt Kringel.
        for (var y = (i % 2) * 5.0; y < p.g.height + 6; y += 10) {
          for (final w in const [-0.8, -0.4, 0.0, 0.4, 0.8]) {
            s.linie(gedreht(ovalPfad(const Offset(0, -2.2), 1, 3.2), w, Offset(x + 1.1, y)), const Color(0x26FFCDB8), 0.16);
          }
        }
        continue;
      }
      if (!studio && i.isEven) {
        for (var y = 3.0 + (i % 4) * 2; y < p.g.height; y += 8) {
          s.linie(kreisPfad(Offset(x + 1.1, y), 0.55), const Color(0x33FFE6C0), 0.16);
        }
      }
    }
    s.hauch(Offset(p.ecke.dx + p.breite / 2, p.ecke.dy + p.breite * 0.4), p.breite * 0.85, const Color(0x73FFDFA8));
  }

  void _freibad(Canvas c, Stift s, Rect alles, Rect b) {
    final z = s.z, horizont = p.hoch ? b.top + b.height * 0.56 : b.height * 0.5;
    c.drawRect(alles, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, horizont), const [Color(0xFF2F6E96), Color(0xFF7FB6CC), Color(0xFFE9E0BE)], const [0, 0.6, 1]));
    s.hauch(Offset(b.width * 0.8, horizont * 0.55), b.width * 0.7, const Color(0x66FFF3C8));
    // Pappeln und die große Kastanie.
    for (var x = -3.0; x < b.width + 6; x += z.zwischen(2.6, 4.4)) {
      final h = z.zwischen(5, 10.5), f = misch(const Color(0xFF3F6B45), const Color(0xFF6C8F4E), z.naechste());
      s.koerper(s.klecks(Offset(x, horizont - h * 0.42), z.zwischen(2, 3.2), h * 0.6, unruhe: 0.16), f, h: 0, kante: 0, glanz: 0.14, tief: 0.3);
    }
    final krone = Offset(b.width * (p.hoch ? 0.94 : 0.98), horizont - 13);
    for (var i = 0; i < 16; i++) {
      final o = krone + Offset(z.zwischen(-10, 9), z.zwischen(-8, 8));
      s.koerper(s.klecks(o, z.zwischen(3, 5), z.zwischen(2.6, 4), unruhe: 0.2), misch(const Color(0xFF2F5A38), const Color(0xFF5E8A45), z.naechste()), h: 0, kante: 0);
    }
    // Die Wiese, voller Handtücher.
    final wiese = Rect.fromLTRB(-1, horizont, alles.right + 1, alles.bottom + 1);
    c.drawRect(wiese, Paint()..shader = ui.Gradient.linear(wiese.topCenter, wiese.bottomCenter, const [Color(0xFF9DB760), Color(0xFF5F8A46), Color(0xFF33542F)], const [0, 0.4, 1]));
    const tuecher = [Color(0xFFD9614C), Color(0xFFF0C24B), Color(0xFF4E8FB8), Color(0xFFF2EBDD), Color(0xFFC777A0), Color(0xFF58A68C)];
    for (var i = 0; i < 26; i++) {
      final t = math.pow(z.naechste(), 1.5).toDouble(), y = horizont + 0.8 + t * (b.bottom - horizont), k = 0.5 + 1.7 * t, x = z.zwischen(-2, b.width + 2), f = tuecher[i % tuecher.length];
      final tuch = vieleck([Offset(x - 1.9 * k, y), Offset(x + 1.5 * k, y - 0.1 * k), Offset(x + 2.2 * k, y + 0.95 * k), Offset(x - 1.5 * k, y + 1.05 * k)]);
      s
        ..koerper(tuch, f, h: 0.1, kante: 0)
        ..linie(vieleck([Offset(x - 1.75 * k, y + 0.3 * k), Offset(x + 1.7 * k, y + 0.2 * k)]), ton(f, 0.5).withValues(alpha: 0.7), 0.14 * k);
      if (i.isEven) {
        final haut = misch(const Color(0xFFF0C8A6), const Color(0xFF7A4C30), z.naechste());
        s
          ..koerper(ovalPfad(Offset(x, y - 0.5 * k), 1.0 * k, 1.5 * k), tuecher[(i + 3) % tuecher.length], h: 0, kante: 0)
          ..kreis(Offset(x, y - 1.7 * k), 0.48 * k, haut)
          ..kreis(Offset(x, y - 1.9 * k), 0.42 * k, misch(const Color(0xFF3A2A20), const Color(0xFFC9A05A), z.naechste()));
      }
    }
    // Ein Streifen Wasser, der blinkt.
    final wasser = Rect.fromLTRB(-1, horizont + 2.2, b.width * 0.34, horizont + 5.4);
    c.drawRect(wasser, Paint()..shader = ui.Gradient.linear(wasser.topCenter, wasser.bottomCenter, const [Color(0xFF9FE0E2), Color(0xFF3FA6BC)]));
    for (var i = 0; i < 16; i++) {
      final o = Offset(z.zwischen(0, wasser.right - 2), z.zwischen(wasser.top + 0.4, wasser.bottom - 0.3));
      s.strich(o, o + Offset(z.zwischen(0.8, 2.4), 0), const Color(0xB3FFFFFF), 0.16);
    }
    s.strich(wasser.bottomLeft, wasser.bottomRight, const Color(0xFFE9E2CF), 0.7);
    // Der Kiosk: gestrichene Bretter um die Scheibe.
    final k = p.hoch ? Rect.fromLTRB(-1, b.bottom, alles.right + 1, alles.bottom + 1) : Rect.fromLTRB(p.g.width * 0.482, -1, alles.right + 1, alles.bottom + 1);
    s.schatten(Path()..addRect(k), h: 1.2);
    for (var y = k.top, i = 0; y < k.bottom; y += 4.6, i++) {
      final r = Rect.fromLTWH(k.left, y, k.width, 4.6), f = misch(const Color(0xFF3E7F86), const Color(0xFF4A8E92), z.naechste());
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [ton(f, 0.16), f, ton(f, -0.34)], const [0, 0.25, 1]));
      for (var n = 0; n < 6; n++) {
        final x = z.zwischen(k.left, k.right), yy = z.zwischen(y + 0.8, y + 4);
        s.strich(Offset(x, yy), Offset(x + z.zwischen(2, 9), yy + z.zwischen(-0.1, 0.1)), const Color(0x1AFFFFFF), 0.12);
      }
    }
    if (p.hoch) {
      // Die Markise trennt oben und unten.
      for (var x = -1.0, i = 0; x < alles.right + 1; x += 4.2, i++) {
        final f = i.isEven ? const Color(0xFFE8574A) : const Color(0xFFF6EFDF), r = Rect.fromLTWH(x, b.bottom - 1.7, 4.2, 2.2);
        s.koerper(Path()..addRRect(RRect.fromRectAndCorners(r, bottomLeft: const Radius.circular(1.6), bottomRight: const Radius.circular(1.6))), f, h: 0.4, kante: 0);
      }
    }
    c.drawRect(k, Paint()..shader = RadialGradient(colors: const [Color(0x00000000), Color(0x660A1A1C)], stops: const [0.5, 1], center: Alignment(p.hoch ? 0 : -0.1, p.hoch ? -0.2 : 0)).createShader(k));
  }

  /// Fensterrahmen, Scheibe und was sich darin spiegelt.
  void _scheibe(Canvas c) {
    final s = Stift(c, 12), r = p.scheibe, z = s.z, bad = ort == 'freibad';
    final rahmen = RRect.fromRectAndRadius(r.inflate(1.3), const Radius.circular(1.2));
    maleHolz(s, Path()..addRRect(rahmen), bad ? const Color(0xFFF0E7D2) : const Color(0xFF6E4B2C), h: 1);
    if (ort == 'palazzo') {
      s.metall(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRRect(rahmen)
          ..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6))),
        const Color(0xFFC79B45),
        h: 0.4,
      );
    }
    for (final e in [r.topLeft + const Offset(-0.6, -0.6), r.topRight + const Offset(0.6, -0.6), r.bottomLeft + const Offset(-0.6, 0.6), r.bottomRight + const Offset(0.6, 0.6)]) {
      ort == 'palazzo' ? s.metall(kreisPfad(e, 0.9), const Color(0xFFE2BC62), h: 0.2) : maleSchraube(s, e, 0.42);
    }
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6)))
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, bad ? const [Color(0xFF3B6576), Color(0xFF26454F), Color(0xFF16292F)] : const [Color(0xFF34424C), Color(0xFF222D35), Color(0xFF141B20)], const [0, 0.55, 1]));
    if (bad) {
      // Weit hinten in der Scheibe: Himmel, Bäume, Schirme.
      final y = r.top + r.height * 0.42;
      for (var x = r.left - 2; x < r.right + 2; x += z.zwischen(2.4, 4)) {
        s.koerper(s.klecks(Offset(x, y), z.zwischen(1.6, 3), z.zwischen(2, 4.6)), const Color(0x40597F6A), h: 0, kante: 0);
      }
      c.drawRect(Rect.fromLTRB(r.left, y + 2, r.right, r.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, y + 2), r.bottomCenter, const [Color(0x4D7FA06A), Color(0x00304A30)]));
    }
    s.hauch(Offset(r.center.dx, r.top + r.height * 0.36), r.width * 0.75, const Color(0x40CDEBF2));
    c.restore();
  }

  void _glanz(Canvas c) {
    final r = p.scheibe;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.6)));
    for (final (x, b, a) in const [(0.1, 0.09, 0.13), (0.24, 0.03, 0.1), (0.82, 0.06, 0.07)]) {
      final l = r.left + r.width * x, w = r.width * b;
      c.drawPath(vieleck([Offset(l + r.height * 0.3, r.top), Offset(l + w + r.height * 0.3, r.top), Offset(l + w - r.height * 0.1, r.bottom), Offset(l - r.height * 0.1, r.bottom)]), Paint()..color = Color.fromRGBO(235, 250, 255, a));
    }
    c
      ..drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0x40061014),
      )
      ..restore();
  }

  void _karte(Canvas c, Rect r, Handform f, int i) {
    final s = Stift(c, 60 + i), pf = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.6)));
    s.koerper(pf, const Color(0xFF20404A), h: 0.5, glanz: 0.12, tief: 0.3);
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.55), const Radius.circular(1.2))), const Color(0x59BFE3EA), 0.16);
    final m = math.min(r.width / 27, r.height / 29), w = switch (f) { Handform.daumen => -1.45, Handform.hoerer => -0.35, Handform.schnabel => -0.5, _ => 0.0 };
    final (dx, dy) = switch (f) { Handform.daumen => (-1.0, 1.0), Handform.hoerer => (0.0, 2.0), Handform.faust => (0.0, 0.0), Handform.schnabel => (2.5, 3.0), _ => (0.0, 4.6) };
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..scale(m);
    Mime.hand(c, Offset(dx, dy), handBild(f, w: w), haut: _duHaut);
    c.restore();
  }

  // --------------------------------------------------------------------- Block

  /// Der Block: Beim Lernen kommt Wort für Wort dazu, beim Sprechen steht alles da und wird durchgestrichen.
  void block(Canvas c, double t, int stempel) {
    final n = s.spricht ? s.satz.length : s.worte.length;
    final stand = '${s.spricht} ${s.stelle} ${s.pause > 0} ${s.geschafft} $stempel';
    if (_blockstand != stand) {
      _blockstand = stand;
      _block?.dispose();
      _block = rastere(Size(p.block.width + 3, p.block.height + 3) * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(1 - p.block.left, 1 - p.block.top);
        _maleBlock(c, n, stempel);
      });
    }
    c
      ..save()
      ..translate(p.block.center.dx, p.block.top)
      ..rotate(0.025)
      ..translate(-p.block.center.dx, -p.block.top);
    bild(c, _block!, Rect.fromLTWH(p.block.left - 1, p.block.top - 1, p.block.width + 3, p.block.height + 3));
    c.restore();
  }

  void _maleBlock(Canvas c, int n, int stempel) {
    final s = Stift(c, 77), r = p.block, z = s.z;
    final pf = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.7)));
    s.koerper(pf, const Color(0xFFF7F1DF), h: 1, glanz: 0.3, tief: 0.08);
    c
      ..save()
      ..clipPath(pf);
    for (var y = r.top + 6.2; y < r.bottom && ort != 'palazzo'; y += 1.6) {
      s.strich(Offset(r.left, y), Offset(r.right, y), const Color(0x26406A9A), 0.1);
    }
    c.restore();
    if (ort == 'palazzo') {
      // Ein Blatt aus einem Notenheft, mit einem Band an die Wand gehängt.
      for (var i = 0; i < 5; i++) {
        s.strich(Offset(r.left + 1, r.top + 0.9 + i * 0.36), Offset(r.right - 1, r.top + 0.9 + i * 0.36), const Color(0x55403020), 0.08);
      }
      for (final k in const [-1.0, 1.0]) {
        s.koerper(Path()..moveTo(r.center.dx, r.top + 0.2)..quadraticBezierTo(r.center.dx + k * 1.6, r.top - 1.4, r.center.dx + k * 2.4, r.top + 0.1)..quadraticBezierTo(r.center.dx + k * 1.6, r.top + 0.9, r.center.dx, r.top + 0.2)..close(), const Color(0xFFA5303A), h: 0.2, kante: 0.06);
      }
      s.metall(kreisPfad(Offset(r.center.dx, r.top + 0.2), 0.6), const Color(0xFFD9A93C), h: 0.2);
    } else {
      s.koerper(Path()..addRect(Rect.fromLTWH(r.left, r.top, r.width, 1.7)), const Color(0xFF8A3A34), h: 0.2, kante: 0);
    }
    for (var x = r.left + 1; x < r.right - 0.4 && ort != 'palazzo'; x += 1.5) {
      s
        ..kreis(Offset(x, r.top + 1.1), 0.34, const Color(0xFF2A1614))
        ..strang(Path()..addArc(Rect.fromCenter(center: Offset(x, r.top + 0.3), width: 0.8, height: 2), math.pi * 0.6, math.pi * 1.5), const Color(0xFFC9CED2), 0.24, h: 0.1);
    }
    final unten = this.s.spricht ? r.bottom - 1 : r.bottom - 6, zeile = math.min((unten - r.top - 2.6) / n, 5.4), hoehe = math.min(zeile * 0.66, r.width * 0.19);
    const tinte = Color(0xFF26365E);
    for (var i = 0; i < n; i++) {
      final w = this.s.spricht ? this.s.satz[i] : i, fertig = this.s.erledigt(i) || this.s.spricht && i == this.s.stelle && this.s.pause > 0, dran = i == this.s.stelle && !this.s.geschafft;
      final y = r.top + 2.6 + zeile * (i + 0.5), x = r.left + r.width * 0.5;
      if (!this.s.spricht && !fertig) {
        if (dran) maleText(c, '?', Offset(x, y), hoehe * 1.1, tinte.withValues(alpha: 0.75), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
        s.strich(Offset(r.left + r.width * 0.2, y + hoehe * 0.55), Offset(r.right - r.width * 0.2, y + hoehe * 0.55), tinte.withValues(alpha: dran ? 0.5 : 0.18), 0.14);
        continue;
      }
      if (dran && this.s.spricht) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: r.width - 1.6, height: zeile * 0.9), const Radius.circular(0.8)), Paint()..color = const Color(0x66FFD45E));
      }
      final weg = fertig && this.s.spricht, name = this.s.worte[w].name;
      final voll = maleText(c, name, const Offset(-999, -999), hoehe, tinte, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700).width, kl = math.min(1.0, (r.width - 1.8) / voll);
      maleText(c, name, Offset(x, y), hoehe * kl, tinte.withValues(alpha: weg ? 0.45 : 1), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
      if (weg) {
        final b = voll * kl / 2 + 0.6;
        s.linie(
          Path()
            ..moveTo(x - b, y + 0.3)
            ..quadraticBezierTo(x, y - 0.5 + z.zwischen(-0.2, 0.2), x + b, y - 0.1),
          const Color(0xFFB4472F),
          0.32,
        );
      }
    }
    if (this.s.spricht) return;
    // Drei Stempel: Finger, Stelle, Bewegung.
    final d = r.width / 3.6;
    for (var i = 0; i < 3; i++) {
      final o = Offset(r.center.dx + (i - 1) * d, r.bottom - 3.1), an = stempel >> i & 1 == 1, f = an ? const Color(0xFF3F8F5A) : const Color(0xFFB9AF98), k = math.min(1.9, d * 0.46);
      if (an) s.kreis(o, k, const Color(0x333F8F5A));
      s.linie(kreisPfad(o, k), f, 0.26);
      switch (i) {
        case 0:
          for (final (x, h) in const [(-0.5, 0.45), (-0.17, 0.62), (0.17, 0.6), (0.5, 0.42)]) {
            s.strich(o + Offset(x * k, 0.12 * k), o + Offset(x * k * 1.15, -h * k), f, 0.32);
          }
          s.kreis(o + Offset(0, 0.3 * k), 0.46 * k, f);
        case 1:
          s
            ..linie(kreisPfad(o, 0.5 * k), f, 0.22)
            ..kreis(o, 0.2 * k, f);
        case 2:
          s
            ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: 0.52 * k), -2.6, 4.2), f, 0.26)
            ..linie(vieleck([o + Offset(-0.1 * k, 0.2 * k), o + Offset(0.02 * k, 0.55 * k), o + Offset(0.4 * k, 0.5 * k)]), f, 0.2);
      }
    }
  }
}
