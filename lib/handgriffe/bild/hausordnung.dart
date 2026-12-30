import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../hausordnung_spiel.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Wo das Zimmer liegt, wo die Regeln hängen und was wo im Zimmer steht.
class Ordnungsplan {
  Ordnungsplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      m = math.min(g.width / 57, (g.height * 0.81 - frei.top) / 76.5);
      raum = Rect.fromLTRB(1.4, frei.top + 0.4, g.width - 1.4, frei.top + 0.4 + 50 * m);
      tafel = Rect.fromLTRB(-1, raum.bottom + 1.4 * m, g.width + 1, raum.bottom + 26 * m);
      kb = Size(30 * m, 19.6 * m);
    } else {
      m = math.min(g.width / 122, g.height / 57);
      final kx = g.width - 10.2 - 34 * m, y = math.max(10.8, math.min(frei.top, 11.6));
      raum = Rect.fromLTRB(2, y, kx - 1.6, g.height - 1.8);
      tafel = Rect.fromLTRB(kx, 1.8, kx + 34 * m, g.height - 1.8);
      kb = Size(30.6 * m, 13.6 * m);
    }
    k = raum.height / 50;
    w = raum.width / k;
    final tisch = w * 0.44, fx = math.max(9.6, w * 0.17);
    rahmen = Rect.fromLTWH(fx - 7.6, 7.6, 15.2, 19.4);
    zonen = {
      'fenster': [Rect.fromLTWH(fx - 7.6, 7.6, 8.4, 19.4), Rect.fromLTWH(fx - 7.6, 19, 15.2, 8)],
      'streifen': [Rect.fromLTWH(fx + 0.8, 8, 7, 11)],
      'vorhang': [Rect.fromLTWH(fx + 8.4, 4.6, 7.4, 35)],
      'ofen': [const Rect.fromLTWH(1.6, 30.6, 10, 17)],
      'tisch': [Rect.fromLTWH(tisch - 10.4, 35.4, 20.8, 11)],
      'pflanze': [Rect.fromLTWH(tisch - 9.6, 25, 8.4, 12)],
      'radio': [Rect.fromLTWH(tisch - 0.4, 29.6, 9.8, 7.4)],
      'lampe': [Rect.fromLTWH(w * 0.645 - 6, 3.6, 12, 10.4)],
      'uhr': [Rect.fromCircle(center: Offset(w * 0.845, 7.6), radius: 5)],
      'kalender': [Rect.fromLTWH(w * 0.54 - 3.7, 17.6, 7.4, 8.8)],
      'thermometer': [Rect.fromLTWH(w * 0.655 - 2, 18.6, 4, 13)],
      'decke': [Rect.fromLTWH(w * 0.485 - 4, 0, 8, 6), Rect.fromLTWH(w * 0.485 - 3.6, 42.4, 7.2, 6.6)],
      'person': [Rect.fromLTWH(w - 20.6, 23.4, 18, 26.6)],
    };
    final n = s.regeln.length;
    weit = hoch ? math.max(0, n * (kb.width + 1.4 * m) + 1.4 * m - g.width) : math.max(0, n * (kb.height + 1.2 * m) + 1.2 * m - tafel.height);
  }

  final Size g;
  final HausordnungSpiel s;
  final bool hoch;

  /// [m]: Maßstab der Karten, [k]: Maßstab des Zimmers, das fünfzig Einheiten hoch und [w] breit ist.
  late final double m, k, w, weit;
  late final Rect raum, tafel;

  /// Das ganze Fenster. Der Papierstreifen hängt davor und hat seine eigene Stelle.
  late final Rect rahmen;
  late final Size kb;
  late final Map<String, List<Rect>> zonen;

  static const teil = 0.4;

  Offset ort(Offset p) => raum.topLeft + p * k;
  Offset imRaum(Offset p) => (p - raum.topLeft) / k;
  Offset mitte(String was) => ort(zonen[was]!.last.center);

  /// Wo die Karte [i] hängt, wenn die Tafel um [rollen] weitergeschoben ist.
  Rect karte(int i, double rollen) => hoch
      ? Rect.fromLTWH(1.4 * m + i * (kb.width + 1.4 * m) - rollen + math.max(0, (g.width - s.regeln.length * (kb.width + 1.4 * m) - 1.4 * m) / 2), tafel.top + 1.7 * m, kb.width, kb.height)
      : Rect.fromLTWH(tafel.left + (tafel.width - kb.width) / 2, tafel.top + 1.2 * m + i * (kb.height + 1.2 * m) - rollen + math.max(0, (tafel.height - s.regeln.length * (kb.height + 1.2 * m) - 1.2 * m) / 2), kb.width, kb.height);

  /// So weit muss die Tafel rollen, damit die Karte [i] ganz zu sehen ist.
  double zeigt(int i, double rollen) {
    final r = karte(i, rollen), a = hoch ? r.left : r.top - tafel.top, b = hoch ? r.right : r.bottom - tafel.top, l = hoch ? g.width : tafel.height;
    return (rollen + (a < 1.4 * m ? a - 1.4 * m : (b > l - 1.4 * m ? b - l + 1.4 * m : 0))).clamp(0, weit);
  }

  /// Was bei [p] steht: das Kleinste, das den Finger ganz enthält, sonst das Nächste gleich daneben.
  String? treffer(Offset p) {
    final q = imRaum(p), da = {...s.zimmer.da, ...s.dinge, 'person'};
    String? was;
    var klein = double.infinity;
    for (final n in da) {
      for (final r in zonen[n]!) {
        if (r.contains(q) && r.width * r.height < klein) (was, klein) = (n, r.width * r.height);
      }
    }
    if (was != null) return was;
    klein = 2.2;
    for (final n in da) {
      for (final r in zonen[n]!) {
        final d = Offset(math.max(0, math.max(r.left - q.dx, q.dx - r.right)), math.max(0, math.max(r.top - q.dy, q.dy - r.bottom))).distance;
        if (d < klein) (was, klein) = (n, d);
      }
    }
    return was;
  }

  /// Wo die Genehmigung hängt.
  Offset schein(String ding) => switch (ding) {
    'lampe' => Offset(w * 0.645, 16.2),
    'vorhang' => zonen['vorhang']!.first.topLeft + const Offset(3.7, 15),
    'tisch' => zonen['tisch']!.first.topLeft + const Offset(5.4, 4),
    'radio' => zonen['radio']!.first.center + const Offset(-0.6, 1),
    'fenster' => rahmen.topLeft + const Offset(5.4, 14),
    _ => zonen[ding]!.first.topLeft + const Offset(5, 5.6),
  };

  /// Die Breite des Wachdienstes und wo er steht, dazu die Kante seines Pults.
  double get breit => 25;
  double get px => w - 11.6;
  static const pult = 44.6;
  Offset get ablage => Offset(px - 6.6, pult + 1.6);
}

/// Wie der Wachdienst dabei dasteht. [seit]: Sekunden seit dem letzten Stempel.
Haltung wacht(Mime m, double t, {required String was, double seit = 9, bool redet = false}) {
  final y = m.masse.schulterY + 27, h = ruhe(m, t)
    ..a = Offset(33, y)
    ..b = Offset(63, y)
    ..hb = Hand.flach.mit(w: -1.25, d: -1);
  double s(double hz) => math.sin(t * hz * 2 * math.pi);
  if (redet) h.mund = (0.35 + 0.35 * s(3.1)).clamp(0, 1);
  switch (was) {
    case 'frage':
      return h
        ..b = Offset(83 + 0.5 * s(0.9), y - 27 + 0.7 * s(1.3))
        ..hb = Hand.zeigt.mit(w: 0.12 + 0.05 * s(1.3), d: -1)
        ..eb = const Offset(0.7, 0.8)
        ..kopf = 0.05
        ..miene = 'schief';
    case 'nein':
      return h
        ..a = Offset(58, y - 9)
        ..ha = Hand.flach.mit(w: 1.4)
        ..b = Offset(42, y - 6)
        ..hb = Hand.flach.mit(w: -1.4, d: -1)
        ..kopf = 0.07 * s(1.6)
        ..miene = 'boese';
    case 'stempelt':
      // Ausholen, zuschlagen, kurz liegen lassen.
      final auf = seit < 0.22 ? Curves.easeOut.transform(seit / 0.22) : (seit < 0.32 ? 1 - Curves.easeIn.transform((seit - 0.22) / 0.1) : 0.0);
      return h
        ..b = Offset(37 + 9 * auf, y - 17 - 26 * auf)
        ..hb = Hand.faust.mit(w: -1.5 + 0.3 * auf, d: -1)
        ..eb = const Offset(0.9, 0.2)
        ..a = Offset(20, y)
        ..nick = seit > 0.3 && seit < 0.5 ? 1 : 0
        ..miene = 'runter';
    case 'froh':
      return h
        ..kopf = 0.03 * s(0.5)
        ..miene = 'froh';
    default:
      return h
        ..kopf = 0.03 * s(0.21)
        ..miene = t % 7 > 5.4 ? 'hoch' : 'ruhig';
  }
}

/// Zeichnet das Besuchszimmer, die Regeln und die Genehmigungen.
class Ordnungsmaler {
  Ordnungsmaler(this.p, {required this.dichte, required this.stempel, required this.tage}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tafel(c);
      final r = p.raum;
      Stift(c, 1).schatten(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(p.k))), h: 0.8);
      c
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(r, Radius.circular(p.k)))
        ..translate(r.left, r.top)
        ..scale(p.k);
      _zimmer(c);
      c.restore();
    });
    vorn = rastere(p.raum.size * dichte, (c) {
      c.scale(dichte * p.k);
      final st = Stift(c, 32), da = {...z.da, ...p.s.dinge};
      _tisch(c, st);
      if (da.contains('radio')) _radio(c, st);
      if (da.contains('pflanze')) _pflanze(c, st);
      if (da.contains('decke')) _eimer(c, st);
    });
    karten = [
      for (final r in p.s.regeln)
        rastere((p.kb + const Offset(1, 1.4)) * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(0.4, 0.4);
          _karte(c, r);
        }),
    ];
  }

  final Ordnungsplan p;
  final double dichte;
  final String stempel;
  final List<String> tage;
  late final ui.Image grund, vorn;
  late final List<ui.Image> karten;

  void dispose() {
    grund.dispose();
    vorn.dispose();
    for (final b in karten) {
      b.dispose();
    }
  }

  Zimmer get z => p.s.zimmer;

  static const _wand = Color(0xFFD6CFB6), _oel = Color(0xFF7D9C88), _samt = Color(0xFF9E2F45), _druck = Color(0xFF26332C), _gruen = Color(0xFF2F6B4C), _papier = Color(0xFFF6EFDB), _schein = Color(0xFFCFE3C2);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void _bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(
    b,
    Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
    r,
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(255, 255, 255, alpha),
  );

  // ----------------------------------------------------------------- Tafel

  void _tafel(Canvas c) {
    final st = Stift(c, 11), g = p.g, r = p.tafel, m = p.m;
    maleHolz(st, Path()..addRect((Offset.zero & g).inflate(1)), const Color(0xFF3A3129), h: 0);
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(p.raum.center, g.longestSide * 0.75, const [Color(0x26FFDFA6), Color(0x00000000), Color(0x99060403)], const [0, 0.5, 1]));
    final a = Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.2 * m)));
    st
      ..koerper(a, const Color(0xFF6B4A2E), h: 0.8 * m)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.8 * m), Radius.circular(0.7 * m))), const Color(0xFF3F5A4A), h: 0, glanz: 0.04, tief: 0.2)
      ..koernung(Path()..addRect(r.deflate(0.8 * m)), 900, const Color(0x14FFFFFF), const Color(0x1E000000), r: 0.12 * m);
  }

  void _karte(Canvas c, Paragraf r) {
    final m = p.m, b = p.kb, st = Stift(c, 200 + r.nr), hoch = p.hoch;
    st.papier(Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & b, Radius.circular(0.5 * m))), _papier, h: 0.4 * m, fasern: 50);
    final nr = '§ ${r.nr}';
    final feld = hoch ? Rect.fromLTRB(1.5 * m, 5.8 * m, b.width - 1.5 * m, b.height - 1 * m) : Rect.fromLTRB(7.6 * m, 1 * m, b.width - 1.2 * m, b.height - 1 * m);
    maleText(c, nr, hoch ? Offset(1.5 * m + nr.length * 1.05 * m, 3.4 * m) : Offset(4 * m, b.height * 0.4), hoch ? 4 * m : 3 * m, _gruen, schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w800);
    if (hoch) {
      st.strich(Offset(1.5 * m, 5.6 * m), Offset(b.width - 1.5 * m, 5.6 * m), _gruen.withValues(alpha: 0.4), 0.16 * m);
    } else {
      st.strich(Offset(7 * m, 1.6 * m), Offset(7 * m, b.height - 1.6 * m), _gruen.withValues(alpha: 0.4), 0.16 * m);
    }
    for (var grad = 2.6 * m; ; grad *= 0.95) {
      final t = TextPainter(
        text: TextSpan(text: r.satz, style: TextStyle(fontFamily: MSchriftFamilie.papierLesen, fontSize: grad, height: 1.22, color: _druck, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: feld.width);
      // Kein Wort und kein Punkt rutscht allein in die nächste Zeile.
      final wort = TextPainter(
        text: TextSpan(text: r.satz.split(' ').reduce((a, b) => a.length >= b.length ? a : b), style: t.text!.style),
        textDirection: TextDirection.ltr,
      )..layout();
      final passt = wort.width < feld.width;
      wort.dispose();
      if (t.height <= feld.height && passt || grad < 1.2 * m) {
        t.paint(c, Offset(feld.left, feld.top + (feld.height - t.height) / 2));
        t.dispose();
        break;
      }
      t.dispose();
    }
    // Eine Reißzwecke.
    st.koerper(kreisPfad(Offset(b.width - (hoch ? 2.4 : 1.6) * m, (hoch ? 2.4 : 1.5) * m), 0.75 * m), const Color(0xFFC9973E), h: 0.3 * m);
  }

  // ---------------------------------------------------------------- Zimmer

  void _zimmer(Canvas c) {
    final st = Stift(c, 31), w = p.w, da = {...z.da, ...p.s.dinge};
    c
      ..drawRect(Rect.fromLTRB(0, 0, w, 40), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 40), const [Color(0xFFBDB69E), _wand, _wand], const [0, 0.16, 1]))
      ..drawRect(Rect.fromLTRB(0, 21, w, 40), Paint()..shader = ui.Gradient.linear(const Offset(0, 21), const Offset(0, 40), [ton(_oel, 0.08), ton(_oel, -0.14)]))
      ..drawRect(Rect.fromLTRB(0, 20.6, w, 21.1), Paint()..color = const Color(0xFF3F5A4A));
    st.koernung(Path()..addRect(Rect.fromLTRB(0, 0, w, 40)), 700, const Color(0x22FFFFFF), const Color(0x18000000), r: 0.12);
    // Alte Risse und Schrammen von Stuhllehnen.
    for (var i = 0; i < 7; i++) {
      final o = Offset(st.z.zwischen(0, w), st.z.zwischen(26, 37));
      st.strich(o, o + Offset(st.z.zwischen(-3, 3), st.z.zwischen(-0.6, 0.6)), const Color(0x2EFFFFFF), 0.24);
    }
    // Boden aus Linoleum.
    final boden = Rect.fromLTRB(0, 39.4, w, 50);
    c.drawRect(boden, Paint()..shader = ui.Gradient.linear(boden.topCenter, boden.bottomCenter, const [Color(0xFF6E6552), Color(0xFF948870)]));
    for (var y = 0; y < 4; y++) {
      final a = 39.4 + 10.6 * math.pow(y / 4, 1.3), b = 39.4 + 10.6 * math.pow((y + 1) / 4, 1.3);
      for (var x = -12; x < 12; x++) {
        if ((x + y).isEven) continue;
        double nach(double v, double yy) => w / 2 + v * (5.4 + (yy - 39.4) * 0.5);
        c.drawPath(vieleck([Offset(nach(x.toDouble(), a), a), Offset(nach(x + 1.0, a), a), Offset(nach(x + 1.0, b), b), Offset(nach(x.toDouble(), b), b)]), Paint()..color = const Color(0x24241C10));
      }
    }
    st.koerper(Path()..addRect(Rect.fromLTRB(-1, 38, w + 1, 39.6)), const Color(0xFF4A5E50), h: 0.3);
    _tuer(c, st);
    _fenster(c, st);
    if (da.contains('kalender')) _kalender(c, st);
    if (da.contains('uhr')) _uhr(c, st);
    if (da.contains('thermometer')) _thermometer(c, st);
    if (da.contains('ofen')) _ofen(c, st);
    if (da.contains('decke')) _fleck(c, st);
    // Oben hinten wird es dunkler.
    c.drawRect(Rect.fromLTRB(0, 0, w, 50), Paint()..shader = ui.Gradient.radial(Offset(w * 0.5, 24), w * 0.74, const [Color(0x00000000), Color(0x00000000), Color(0x66070A08)], const [0, 0.55, 1]));
    if (z.himmel == 'sonne') {
      // Ein Streifen Tag auf dem Boden.
      final f = p.rahmen;
      c.drawPath(vieleck([Offset(f.left + 5, 40.4), Offset(f.right + 5, 40.4), Offset(f.right + 13, 50), Offset(f.left + 10, 50)]), Paint()
        ..color = const Color(0x5CFFE9A8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
    }
  }

  void _tuer(Canvas c, Stift st) {
    final x = p.px, r = Rect.fromLTRB(x - 9.4, 14.6, x + 9.4, 51);
    st.koerper(Path()..addRect(r.inflate(1.2)), const Color(0xFF55695B), h: 0.5);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFF4ECCB), Color(0xFFCFC39C)]));
    // Der Flur dahinter ist sehr hell und sehr lang.
    c.drawPath(vieleck([Offset(r.left, 51), Offset(x - 3.4, 36), Offset(x + 3.4, 36), Offset(r.right, 51)]), Paint()..color = const Color(0x40806A40));
    for (final f in const [-1.0, 1.0]) {
      st.strich(Offset(x + f * 9.4, 14.6), Offset(x + f * 3.4, 22), const Color(0x40806A40), 0.2);
    }
    c.drawRect(Rect.fromLTRB(x - 3.4, 22, x + 3.4, 36), Paint()..color = const Color(0x24806A40));
    for (final y in const [16.4, 19.0, 20.8]) {
      final b = (24 - y) * 0.34;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: b * 2, height: b * 0.24), const Radius.circular(0.3)), Paint()..color = const Color(0xFFFFFDF0));
    }
  }

  void _fenster(Canvas c, Stift st) {
    final r = p.rahmen, i = r.deflate(1.1), nacht = z.himmel == 'mond', regen = z.himmel == 'regen';
    st.koerper(Path()..addRect(r.inflate(0.7)), const Color(0xFFA9A48E), h: 0.3, glanz: 0, tief: 0.1);
    c
      ..save()
      ..clipRect(i)
      ..drawRect(
        i,
        Paint()
          ..shader = ui.Gradient.linear(i.topCenter, i.bottomCenter, switch (z.himmel) {
            'mond' => const [Color(0xFF101A38), Color(0xFF34456E)],
            'regen' => const [Color(0xFF76838D), Color(0xFFA9B3B5)],
            _ => const [Color(0xFF6FB3DD), Color(0xFFD9EEF2)],
          }),
      );
    final hell = i.topLeft + const Offset(3.6, 4.4);
    if (nacht) {
      st
        ..hauch(hell, 5, const Color(0x55DCE6FF))
        ..kreis(hell, 1.9, const Color(0xFFF3EBC8))
        ..kreis(hell + const Offset(0.9, -0.5), 1.6, const Color(0xFF182448));
      for (final (x, y) in const [(8.0, 2.0), (6.2, 7.4), (10.4, 6.0), (2.0, 9.6)]) {
        st.kreis(i.topLeft + Offset(x, y), 0.2, const Color(0xE6FFFFFF));
      }
    } else if (!regen) {
      st.hauch(hell, 7, const Color(0xB3FFF3B0));
      for (var n = 0; n < 12; n++) {
        final w = n * math.pi / 6, o = Offset(math.cos(w), math.sin(w));
        st.strich(hell + o * 2.7, hell + o * (n.isEven ? 4 : 3.5), const Color(0xCCFFE27A), 0.34);
      }
      st.koerper(kreisPfad(hell, 2.1), const Color(0xFFFFD34D), h: 0, kante: 0);
    } else {
      for (final (x, y, b) in const [(3.0, 2.6, 4.0), (8.6, 1.8, 5.0), (12.0, 4.4, 4.0)]) {
        st.kreis(i.topLeft + Offset(x, y), b * 0.5, const Color(0x8C56626B));
        st.kreis(i.topLeft + Offset(x + b * 0.4, y + 0.5), b * 0.4, const Color(0x8C56626B));
      }
    }
    // Das Dach gegenüber.
    final dach = Path()..moveTo(i.left, i.bottom - 4.6)..lineTo(i.left + 5, i.bottom - 7.4)..lineTo(i.left + 11, i.bottom - 4.4)..lineTo(i.right, i.bottom - 5.6)..lineTo(i.right, i.bottom)..lineTo(i.left, i.bottom)..close();
    c.drawPath(dach, Paint()..color = nacht ? const Color(0xFF1C2338) : const Color(0xFF7A5444));
    st
      ..koerper(Path()..addRect(Rect.fromLTWH(i.left + 6.6, i.bottom - 8.6, 1.5, 3.4)), nacht ? const Color(0xFF252C42) : const Color(0xFF8E6450), h: 0)
      ..koerper(Path()..addRect(Rect.fromLTWH(i.left + 2.2, i.bottom - 3.4, 1.7, 2)), nacht ? const Color(0xFFFFD98A) : const Color(0xFF4A5660), h: 0);
    // Gitter davor.
    for (var x = i.left + 1.6; x < i.right; x += 2.45) {
      st.strich(Offset(x, i.top), Offset(x, i.bottom), const Color(0xFF3A4046), 0.42);
      st.strich(Offset(x - 0.1, i.top), Offset(x - 0.1, i.bottom), const Color(0x59FFFFFF), 0.1);
    }
    c.restore();
    // Der Rahmen mit Kreuz, die obere Klappe steht offen.
    const rahmen = Color(0xFFEDE6CF);
    st
      ..linie(Path()..addRect(i), rahmen, 1.1, rund: false)
      ..strich(Offset(i.left, i.top + 6), Offset(i.right, i.top + 6), rahmen, 0.9)
      ..koerper(Path()..addRect(Rect.fromLTRB(r.left - 1.2, r.bottom - 0.2, r.right + 1.2, r.bottom + 1.2)), rahmen, h: 0.6);
    st.kreis(Offset(i.center.dx, i.top + 7.2), 0.4, const Color(0xFFB08B4C));
    if (!p.s.dinge.contains('vorhang')) return;
    // Die Schiene für den Vorhang.
    final v = p.zonen['vorhang']!.first;
    st.metall(Path()..addRRect(RRect.fromLTRBR(r.left - 1.4, 4.2, v.right + 0.6, 5, const Radius.circular(0.4))), const Color(0xFFC7A254), h: 0.6);
    for (final x in [r.left - 1.4, v.right + 0.6]) {
      st.koerper(kreisPfad(Offset(x, 4.6), 0.8), const Color(0xFFC7A254), h: 0.3);
    }
  }

  void _kalender(Canvas c, Stift st) {
    final r = p.zonen['kalender']!.first.deflate(0.4), t = z.tag!, fest = t == 7, f = fest ? const Color(0xFFC8452F) : _druck;
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.4))), const Color(0xFF7A5232), h: 0.5);
    final b = r.deflate(0.6);
    st
      ..papier(Path()..addRect(b.translate(0, 0.2)), _papier, h: 0.2, fasern: 10)
      ..koerper(Path()..addRect(Rect.fromLTRB(b.left, b.top, b.right, b.top + 1.5)), const Color(0xFF3F5A4A), h: 0);
    maleText(c, tage[t - 1], Offset(b.center.dx, b.top + 3.5), 2.9, f, schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w800);
    maleText(c, '${t + 5}', Offset(b.center.dx, b.top + 6.1), 1.9, f, schrift: MSchriftFamilie.papierLesen);
  }

  void _uhr(Canvas c, Stift st) {
    final r = p.zonen['uhr']!.first, o = r.center, g = r.width / 2 - 0.4;
    st
      ..koerper(kreisPfad(o, g), const Color(0xFF3B4A42), h: 0.6)
      ..koerper(kreisPfad(o, g - 0.6), const Color(0xFFF7F3E4), h: 0, tief: 0.06);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, n = Offset(math.sin(w), -math.cos(w));
      st.strich(o + n * (g - 1.1), o + n * (g - (i % 3 == 0 ? 1.9 : 1.5)), _druck, i % 3 == 0 ? 0.34 : 0.18);
    }
    final mi = z.minute / 60, h = (z.stunde % 12 + mi) / 12;
    for (final (v, l, b) in [(h, 2.0, 0.56), (mi, 3.0, 0.36)]) {
      st.strich(o, o + Offset(math.sin(v * 2 * math.pi), -math.cos(v * 2 * math.pi)) * l * (g / 4.6), _druck, b);
    }
    st.kreis(o, 0.4, _druck);
  }

  void _thermometer(Canvas c, Stift st) {
    final r = p.zonen['thermometer']!.first.deflate(0.3), x = r.center.dx, kalt = z.grad! < 10, f = kalt ? const Color(0xFF3B7FB5) : const Color(0xFFE07B2C);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8))), const Color(0xFFEFE4C6), h: 0.4);
    final unten = r.bottom - 2, oben = r.top + 1.6, y = unten - (unten - oben) * (z.grad! / 34).clamp(0.06, 1);
    for (var i = 0; i <= 8; i++) {
      final v = unten - 1 - (unten - oben - 1) * i / 8;
      st.strich(Offset(x + 0.7, v), Offset(x + (i.isEven ? 1.4 : 1.1), v), const Color(0x99403020), 0.14);
    }
    st
      ..linie(Path()..moveTo(x, oben)..lineTo(x, unten), const Color(0xFFFDFDFB), 0.9)
      ..linie(Path()..moveTo(x, y)..lineTo(x, unten), f, 0.6)
      ..koerper(kreisPfad(Offset(x, unten), 0.9), f, h: 0.1);
  }

  void _ofen(Canvas c, Stift st) {
    final r = p.zonen['ofen']!.first, x = r.center.dx;
    const eisen = Color(0xFF45484B);
    // Das Rohr geht gleich in die Wand.
    st
      ..koerper(Path()..addRect(Rect.fromLTRB(-1, r.top + 2.2, r.left + 2, r.top + 4.2)), eisen, h: 0.4)
      ..koerper(Path()..addRect(Rect.fromLTRB(-0.4, r.top + 1.8, 0.5, r.top + 4.6)), ton(eisen, 0.12), h: 0.2)
      ..koerper(eckPfad(Offset(x, r.top + 0.5), 8.6, 1.4, 0.5), ton(eisen, 0.1), h: 0.6)
      ..koerper(Path()..addRRect(RRect.fromLTRBR(r.left + 1, r.top + 1, r.right - 1, r.bottom - 2, const Radius.circular(1.2))), eisen, h: 0.8);
    for (final f in const [-1.0, 1.0]) {
      st.strich(Offset(x + f * 2.8, r.bottom - 2), Offset(x + f * 3.4, r.bottom), const Color(0xFF2C2E30), 0.8);
    }
    st
      ..koerper(eckPfad(Offset(x, r.top + 8.6), 5.4, 5, 0.5), ton(eisen, 0.14), h: 0.3)
      ..koerper(eckPfad(Offset(x, r.top + 8.4), 3.8, 2.8, 0.4), const Color(0xFF191615), h: 0)
      ..kreis(Offset(x + 2.2, r.top + 10.4), 0.4, const Color(0xFFC7A254));
  }

  void _tisch(Canvas c, Stift st) {
    final z = p.zonen['tisch']!.first, r = Rect.fromLTRB(z.left, z.top + 1, z.right, z.bottom);
    c.drawOval(Rect.fromCenter(center: Offset(r.center.dx, 47.4), width: r.width + 3, height: 3), Paint()..color = const Color(0x4D000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
    const holz = Color(0xFF96704A);
    for (final x in [r.left + 1.6, r.right - 1.6]) {
      st.koerper(Path()..addRect(Rect.fromLTRB(x - 0.6, r.top + 1.4, x + 0.6, r.bottom + 1)), ton(holz, -0.2), h: 0.3);
    }
    st
      ..koerper(Path()..addRect(Rect.fromLTRB(r.left + 0.8, r.top + 1.6, r.right - 0.8, r.top + 3.4)), ton(holz, -0.12), h: 0.4)
      ..koerper(Path()..addRRect(RRect.fromLTRBR(r.left, r.top, r.right, r.top + 1.8, const Radius.circular(0.4))), holz, h: 0.5);
  }

  void _radio(Canvas c, Stift st) {
    final r = p.zonen['radio']!.first.deflate(0.3), k = Path()..addRRect(RRect.fromRectAndCorners(r, topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6), bottomLeft: const Radius.circular(0.4), bottomRight: const Radius.circular(0.4)));
    st.koerper(k, const Color(0xFF8A4F2A), h: 0.5, glanz: 0.26);
    st.koerper(Path()..addRRect(RRect.fromLTRBR(r.left + 0.8, r.top + 0.9, r.right - 3.2, r.bottom - 1, const Radius.circular(0.5))), const Color(0xFFD9C48F), h: 0);
    for (var x = r.left + 1.3; x < r.right - 3.4; x += 0.6) {
      st.strich(Offset(x, r.top + 1.2), Offset(x, r.bottom - 1.3), const Color(0x59503010), 0.14);
    }
    st
      ..koerper(eckPfad(Offset(r.right - 1.7, r.top + 1.8), 2.2, 1.2, 0.2), const Color(0xFFFFE9A6), h: 0)
      ..koerper(kreisPfad(Offset(r.right - 1.7, r.bottom - 2), 0.9), const Color(0xFFEBDDB4), h: 0.2);
  }

  void _pflanze(Canvas c, Stift st) {
    final r = p.zonen['pflanze']!.first, u = Offset(r.center.dx, r.bottom), durst = z.durst!, f = durst ? const Color(0xFF9BA04E) : const Color(0xFF3F8A4C);
    st.koerper(vieleck([u + const Offset(-2.2, -3.6), u + const Offset(2.2, -3.6), u + const Offset(1.6, 0), u + const Offset(-1.6, 0)]), const Color(0xFFC0693C), h: 0.4);
    st
      ..koerper(eckPfad(u + const Offset(0, -3.8), 5, 1, 0.3), const Color(0xFFCC7848), h: 0.2)
      ..strang(Path()..moveTo(u.dx, u.dy - 4)..quadraticBezierTo(u.dx + (durst ? 1.6 : 0.2), u.dy - 8, u.dx + (durst ? 2 : 0), u.dy - (durst ? 9 : 11)), const Color(0xFF6B5A34), 0.5, h: 0.2);
    for (final (y, s) in const [(5.6, -1.0), (6.8, 1.0), (8.2, -1.0), (9.4, 1.0), (10.6, -0.3)]) {
      final an = u + Offset(durst ? 0.8 : 0.1, -math.min(y, durst ? 8.8 : 11.0)), w = durst ? s * 2.5 : s * 1.0;
      final blatt = Path()..moveTo(0, 0)..quadraticBezierTo(1.5, -2, 0, -4.4)..quadraticBezierTo(-1.5, -2, 0, 0)..close();
      final b = gedreht(blatt, w, an);
      st.koerper(b, st.z.naechste() > 0.5 ? f : ton(f, 0.1), h: 0.2, glanz: 0.3);
      st.linie(gedreht(Path()..moveTo(0, -0.2)..lineTo(0, -4), w, an), ton(f, 0.35), 0.14);
    }
  }

  void _fleck(Canvas c, Stift st) {
    final x = p.zonen['decke']!.first.center.dx, nass = z.tropft!;
    // Ein Fleck an der Decke hat Ringe wie ein Baum.
    for (final (b, f) in nass ? const [(7.4, Color(0x66806A3A)), (5.4, Color(0x73705A30)), (3.0, Color(0x805A4826))] : const [(7.0, Color(0x33806A3A)), (6.2, Color(0x40CFC9B4))]) {
      c.drawPath(st.klecks(Offset(x, 1.4), b * 0.5, b * 0.34, unruhe: 0.12), Paint()..color = f);
    }
  }

  void _eimer(Canvas c, Stift st) {
    final nass = z.tropft!, u = p.zonen['decke']!.last;
    const blech = Color(0xFF9BA6AB);
    if (nass) {
      st
        ..koerper(vieleck([u.topLeft + const Offset(0.6, 1), u.topRight + const Offset(-0.6, 1), u.bottomRight + const Offset(-1.4, -0.4), u.bottomLeft + const Offset(1.4, -0.4)]), blech, h: 0.5)
        ..koerper(ovalPfad(u.topCenter + const Offset(0, 1), 6, 1.5), ton(blech, -0.4), h: 0)
        ..koerper(ovalPfad(u.topCenter + const Offset(0, 1.3), 5.2, 1), const Color(0xFF7FB4CC), h: 0);
    } else {
      // Der Eimer steht kopf, wenn er nichts zu tun hat.
      st
        ..koerper(vieleck([u.topLeft + const Offset(1.4, 0.8), u.topRight + const Offset(-1.4, 0.8), u.bottomRight + const Offset(-0.6, -0.4), u.bottomLeft + const Offset(0.6, -0.4)]), blech, h: 0.5)
        ..koerper(ovalPfad(u.topCenter + const Offset(0, 0.8), 4.4, 1), ton(blech, 0.14), h: 0);
    }
  }

  // ------------------------------------------------------------- Bewegtes

  /// Alles im Zimmer, was sich rührt, hinter dem Wachdienst. [wirkt] sagt je Ding, wie weit die Genehmigung schon wirkt.
  void lebendes(Canvas c, double t, double Function(String ding) wirkt) {
    final w = p.w, da = {...z.da, ...p.s.dinge}, st = Stift(c, 5);
    final f = p.rahmen, i = f.deflate(1.4);
    if (z.himmel == 'regen') {
      final pt = _z(const Color(0xB3E4F0F6), 0.2);
      for (var n = 0; n < 15; n++) {
        final x = i.left + (n * 5.37) % i.width, y = (t * 17 + n * 7.3) % (i.height + 3) - 2;
        final a = Offset(x, i.top + math.max(0, y)), b = Offset(x - 0.5, i.top + math.min(i.height, y + 2));
        if (b.dy > a.dy) c.drawLine(a, b, pt);
      }
    }
    // Das aufgemachte Fenster.
    final auf = wirkt('fenster');
    if (auf > 0) {
      final b = i.width * (1 - 0.72 * auf), r = Rect.fromLTRB(i.left, i.top + 6.4, i.left + b, i.bottom);
      c.drawRect(r, _z(const Color(0xFFEDE6CF), 1));
      c.drawRect(r, Paint()..color = const Color(0x33FFFFFF));
    }
    if (da.contains('streifen')) {
      // Ein Streifen Papier, an der Klappe festgeklebt.
      final o = Offset(p.zonen['streifen']!.first.left + 1.6, f.top + 1.8), weht = z.zug! ? 1.0 : 0.0;
      final m = <Offset>[], l = <Offset>[];
      for (var n = 0; n <= 10; n++) {
        final v = n / 10, x = weht * (v * (4.2 + 1.3 * math.sin(t * 2.3)) + v * 1.2 * math.sin(t * 13 - n * 0.9)), y = v * (weht > 0 ? 7.6 - 1.4 * math.sin(t * 2.3) : 9.6);
        m.add(o + Offset(x - 0.65, y));
        l.add(o + Offset(x + 0.65, y - weht * 0.35 * v));
      }
      final s = vieleck([...m, ...l.reversed]);
      c
        ..drawPath(s.shift(const Offset(0.4, 0.5)), Paint()..color = const Color(0x40000000))
        ..drawPath(s, Paint()..color = const Color(0xFFFFFBEB))
        ..drawPath(s, _z(const Color(0xFFB9A878), 0.18));
      st.koerper(eckPfad(o, 1.9, 0.9, 0.2), const Color(0xFFD9C27A), h: 0.1);
    }
    if (da.contains('vorhang')) _vorhang(c, t, wirkt('vorhang'));
    _bild(c, vorn, Rect.fromLTWH(0, 0, p.w, 50));
    if (da.contains('ofen')) {
      final g = wirkt('ofen'), o = p.zonen['ofen']!.first.topLeft + const Offset(5, 8.4);
      if (g > 0) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 3.6, height: 2.6), const Radius.circular(0.4)), Paint()..color = Color.fromRGBO(255, 150, 50, 0.9 * g));
        st.hauch(o, 9 + math.sin(t * 9) * 0.5 + math.sin(t * 5.3) * 0.6, Color.fromRGBO(255, 170, 70, 0.5 * g));
        for (final (n, x) in const [-1.0, 0.0, 1.0].indexed) {
          final h = 1.6 + 0.5 * math.sin(t * (8 + n) + n * 2);
          c.drawPath(Path()..moveTo(o.dx + x - 0.6, o.dy + 1.2)..quadraticBezierTo(o.dx + x - 0.2, o.dy + 0.4 - h * 0.5, o.dx + x, o.dy + 1.2 - h)..quadraticBezierTo(o.dx + x + 0.5, o.dy + 0.3, o.dx + x + 0.6, o.dy + 1.2)..close(), Paint()..color = Color.fromRGBO(255, 228, 130, g));
        }
      }
    }
    if (da.contains('decke') && z.tropft!) {
      final x = p.zonen['decke']!.first.center.dx, u = p.zonen['decke']!.last.top + 1.4, v = t % 1.5;
      if (v < 0.5) {
        st.kreis(Offset(x, 2.2 + v), 0.3 + v * 0.7, const Color(0xFF8FC1D8));
      } else if (v < 1.05) {
        final f = (v - 0.5) / 0.55, y = 2.8 + (u - 2.8) * f * f;
        c.drawPath(Path()..moveTo(x, y - 1.6)..quadraticBezierTo(x + 0.8, y + 0.1, x, y + 0.5)..quadraticBezierTo(x - 0.8, y + 0.1, x, y - 1.6)..close(), Paint()..color = const Color(0xFF8FC1D8));
      } else {
        final a = (v - 1.05) / 0.45;
        c.drawOval(Rect.fromCenter(center: Offset(x, u), width: 1 + 3.6 * a, height: 0.3 + 0.7 * a), _z(Color.fromRGBO(255, 255, 255, 0.8 * (1 - a)), 0.16));
      }
    }
    if (da.contains('radio')) {
      final leise = 1 - wirkt('radio'), r = p.zonen['radio']!.first;
      if (leise > 0) {
        for (var n = 0; n < 3; n++) {
          final v = (t * 0.32 + n / 3) % 1, o = Offset(r.left + 3 + 2 * math.sin(t * 1.4 + n * 2) + n * 1.6, r.top - 1 - v * 7), a = math.sin(v * math.pi) * leise;
          final f = Color.fromRGBO(60, 44, 24, 0.9 * a), hals = o + const Offset(0.62, -2.6);
          c.drawPath(gedreht(ovalPfad(Offset.zero, 1.5, 1.05), -0.4, o), Paint()..color = f);
          st.linie(Path()..moveTo(o.dx + 0.62, o.dy - 0.2)..lineTo(hals.dx, hals.dy)..quadraticBezierTo(hals.dx + 0.3, hals.dy + 0.8, hals.dx + 1.2, hals.dy + 1.1), f, 0.26);
        }
      }
    }
    if (da.contains('tisch')) {
      // Darf man, liegen Karten da.
      final k = wirkt('tisch'), r = p.zonen['tisch']!.first.translate(0, 1);
      for (var n = 0; n < 4 && k > 0; n++) {
        final o = Offset(r.left + 11 + n * 2.2, r.top - 0.3 - 3 * (1 - k));
        c.drawPath(gedreht(eckPfad(Offset.zero, 1.9, 2.8, 0.3), -0.3 + n * 0.2, o - const Offset(0, 1.1)), Paint()..color = Color.fromRGBO(255, 252, 240, k));
        c.drawPath(gedreht(vieleck(const [Offset(0, -0.8), Offset(0.6, 0), Offset(0, 0.8), Offset(-0.6, 0)]), -0.3 + n * 0.2, o - const Offset(0, 1.1)), Paint()..color = (n.isEven ? const Color(0xFFD0542F) : _druck).withValues(alpha: k));
      }
    }
    if (da.contains('lampe')) {
      final an = 1 - wirkt('lampe'), flackert = an * (math.sin(t * 41) > 0.93 ? 0.8 : 1), x = w * 0.645, wippt = 0.02 * math.sin(t * 0.9) * (1 + (z.zug ?? false ? 1.6 : 0));
      c
        ..save()
        ..translate(x, -1)
        ..rotate(wippt);
      if (flackert > 0) {
        c.drawPath(
          vieleck(const [Offset(-5, 13), Offset(5, 13), Offset(17, 48), Offset(-17, 48)]),
          Paint()..shader = ui.Gradient.linear(const Offset(0, 12), const Offset(0, 47), [Color.fromRGBO(255, 246, 200, 0.5 * flackert), const Color(0x00FFF6C8)]),
        );
        st.hauch(const Offset(0, 13.4), 11, Color.fromRGBO(255, 244, 190, 0.8 * flackert));
      }
      st
        ..strich(Offset.zero, const Offset(0, 8), const Color(0xFF2B2B2B), 0.34)
        ..kreis(const Offset(0, 13.4), 1.9, Color.lerp(const Color(0xFF6E6A58), const Color(0xFFFFFBE0), flackert)!)
        ..koerper(Path()..moveTo(-1.2, 8)..lineTo(1.2, 8)..quadraticBezierTo(2.2, 9.6, 5.8, 13)..quadraticBezierTo(0, 14.4, -5.8, 13)..quadraticBezierTo(-2.2, 9.6, -1.2, 8)..close(), const Color(0xFF4F7360), h: 0.5, glanz: 0.35);
      // Sie summt.
      if (an > 0.5) {
        for (final s in const [-1.0, 1.0]) {
          for (var n = 0; n < 2; n++) {
            final a = 0.35 + 0.35 * math.sin(t * 11 + n * 1.6);
            c.drawArc(Rect.fromCircle(center: const Offset(0, 11.4), radius: 7.4 + n * 1.3), s > 0 ? -0.3 : math.pi - 0.3, 0.6, false, _z(Color.fromRGBO(255, 250, 220, a), 0.24));
          }
        }
      }
      c.restore();
    }
  }

  /// Er stammt aus einem Theater und weiß, wie man fällt.
  void _vorhang(Canvas c, double t, double zu) {
    final v = p.zonen['vorhang']!.first, f = p.rahmen, links = ui.lerpDouble(v.left, f.left - 1, zu)!, rechts = v.right, weht = z.zug ?? false ? 1.0 : 0.25;
    const n = 7;
    final b = (rechts - links) / n;
    c.drawRect(Rect.fromLTRB(links + 0.8, 6, rechts + 1, 38.6), Paint()..color = const Color(0x2E000000));
    for (var i = 0; i < n; i++) {
      final a = links + i * b, um = weht * 0.5 * math.sin(t * 2.1 + i * 0.9), unten = 39.2 + 0.3 * math.sin(i * 2.0);
      final w = Path()
        ..moveTo(a - 0.1, 5.2)
        ..lineTo(a + b + 0.1, 5.2)
        ..quadraticBezierTo(a + b + 0.1, 24, a + b + um + 0.2, unten)
        ..lineTo(a + um - 0.2, unten)
        ..quadraticBezierTo(a - 0.1, 24, a - 0.1, 5.2)
        ..close();
      c.drawPath(w, Paint()..shader = ui.Gradient.linear(Offset(a, 0), Offset(a + b, 0), [ton(_samt, -0.42), ton(_samt, 0.12), ton(_samt, -0.1), ton(_samt, -0.46)], const [0, 0.38, 0.62, 1]));
      c.drawLine(Offset(a + um, unten - 1), Offset(a + b + um, unten - 1), _z(const Color(0xCCD9AE4E), 0.4));
      c.drawCircle(Offset(a + b / 2, 5), 0.42, _z(const Color(0xFFD9B565), 0.2));
    }
    if (zu < 0.5) {
      final y = 25.0, m = (links + rechts) / 2;
      c.drawPath(Path()..moveTo(links - 0.3, y)..quadraticBezierTo(m, y + 2.2, rechts + 0.3, y)..lineTo(rechts + 0.3, y + 1.2)..quadraticBezierTo(m, y + 3.4, links - 0.3, y + 1.2)..close(), Paint()..color = Color.fromRGBO(217, 174, 78, 1 - 2 * zu));
    }
  }

  /// Dunkel wird es erst, wenn das Licht aus und der Vorhang zu ist.
  void dunkel(Canvas c, double wieviel) {
    if (wieviel > 0) c.drawRect(Rect.fromLTRB(0, 0, p.w, 50), Paint()..color = Color.fromRGBO(12, 16, 34, 0.5 * wieviel));
  }

  /// Das Pult zwischen Leib und Händen, auf dem gestempelt wird.
  void pult(Canvas c, {required bool stempel}) {
    final x = p.px, st = Stift(c, 8), r = Rect.fromLTRB(x - 12.4, Ordnungsplan.pult, p.w + 1, 51);
    st
      ..koerper(Path()..addRect(r), const Color(0xFF7A5636), h: 0.6)
      ..koerper(Path()..addRect(Rect.fromLTRB(r.left - 0.6, r.top, r.right, r.top + 1.5)), const Color(0xFFA27A4E), h: 0.4)
      ..koerper(eckPfad(Offset(x + 8.6, r.top + 0.2), 4.6, 1.3, 0.3), const Color(0xFF2E3A35), h: 0.3)
      ..koerper(eckPfad(Offset(x + 8.6, r.top - 0.3), 3.8, 0.6, 0.2), const Color(0xFF3E8A62), h: 0);
    if (!stempel) return;
    c
      ..save()
      ..translate(x + 8.6, r.top - 3.9);
    stempelding(c, 0.34);
    c.restore();
  }

  /// Der Stempel in der Faust, der Nullpunkt liegt in der Hand.
  static void stempelding(Canvas c, double g) {
    final st = Stift(c, 9);
    c
      ..save()
      ..scale(g);
    st
      ..koerper(kreisPfad(const Offset(0, -4.6), 3), const Color(0xFFB5763C), h: 0.3)
      ..koerper(Path()..addRect(const Rect.fromLTRB(-1.2, -3, 1.2, 6)), const Color(0xFF9A6230), h: 0.3)
      ..koerper(eckPfad(const Offset(0, 7.6), 10, 3.4, 0.6), const Color(0xFFB5763C), h: 0.4)
      ..koerper(eckPfad(const Offset(0, 9.6), 9.4, 1, 0.2), const Color(0xFF3E8A62), h: 0);
    c.restore();
  }

  /// Eine Genehmigung: ein grüner Zettel mit Nummer und Stempel.
  void schein(Canvas c, Offset o, int nr, {double g = 1, double dreh = 0, double tinte = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreh)
      ..scale(g);
    final st = Stift(c, nr), b = eckPfad(Offset.zero, 9.6, 6, 0.4);
    c
      ..drawPath(b.shift(const Offset(0.4, 0.6)), Paint()..color = const Color(0x59000000))
      ..drawPath(b, Paint()..color = _schein)
      ..drawPath(b, _z(const Color(0xFF7E9A74), 0.18));
    maleText(c, '§ $nr', const Offset(0, -1.5), 2.3, _druck, schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w800);
    if (tinte > 0) {
      c
        ..save()
        ..translate(0, 1.3)
        ..rotate(-0.07);
      final h = math.min(1.7, 13.4 / math.max(6, stempel.length));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 8.6, height: 2.3), const Radius.circular(0.4)), _z(_gruen.withValues(alpha: 0.9 * tinte), 0.26));
      maleText(c, stempel, Offset.zero, h, _gruen.withValues(alpha: tinte), dick: FontWeight.w800);
      c.restore();
    }
    st.koerper(kreisPfad(const Offset(0, -2.8), 0.5), const Color(0xFFC9973E), h: 0.1);
    c.restore();
  }

  /// Hier wird noch eine Genehmigung gebraucht.
  void anhaenger(Canvas c, Offset o, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy - 2)
      ..rotate(0.12 * math.sin(t * 1.9 + o.dx));
    final b = Path()..moveTo(-1.2, 0)..lineTo(1.2, 0)..lineTo(2.3, 1.2)..lineTo(2.3, 5)..lineTo(-2.3, 5)..lineTo(-2.3, 1.2)..close();
    c
      ..drawPath(b.shift(const Offset(0.3, 0.5)), Paint()..color = const Color(0x4D000000))
      ..drawPath(b, Paint()..color = const Color(0xFFF2D58E))
      ..drawPath(b, _z(const Color(0xFF8A6A30), 0.18))
      ..drawCircle(const Offset(0, 0.9), 0.36, Paint()..color = const Color(0xFF8A6A30));
    maleText(c, '?', const Offset(0, 3.2), 3, const Color(0xFF6B4A1C), dick: FontWeight.w800);
    c.restore();
  }

  /// Ein Leuchten um etwas im Zimmer, worauf man gerade zielt.
  void schimmer(Canvas c, String was, double t, {Color farbe = const Color(0xFFFFE08A)}) {
    for (final r in p.zonen[was]!) {
      final a = 0.65 + 0.35 * math.sin(t * 5), f = RRect.fromRectAndRadius(r.inflate(0.6), const Radius.circular(1.4));
      c
        ..drawRRect(f, Paint()..color = farbe.withValues(alpha: 0.14 * a))
        ..drawRRect(f, _z(farbe.withValues(alpha: a), 0.5));
    }
  }

  /// Die Karten an der Tafel. [ohne] ist gerade in der Hand oder liegt auf dem Pult.
  void regeln(Canvas c, double rollen, {int? ohne, int? gewaehlt, int? leuchtet, double t = 0}) {
    final m = p.m, innen = p.tafel.deflate(0.8 * m);
    c
      ..save()
      ..clipRect(innen);
    for (final (i, r) in p.s.regeln.indexed) {
      final k = p.karte(i, rollen);
      if (!k.overlaps(innen)) continue;
      if (i == ohne) {
        c.drawRRect(RRect.fromRectAndRadius(k.deflate(0.4 * m), Radius.circular(0.6 * m)), _z(const Color(0x66E8DDBB), 0.24 * m));
        continue;
      }
      karte(c, i, k, blass: r.erlaubt || r.abgelehnt);
      if (r.erlaubt) schein(c, k.center + Offset(p.hoch ? 0 : 5 * m, p.hoch ? 2 * m : 0), r.nr, g: 1.25 * m, dreh: -0.12);
      if (r.abgelehnt) c.drawLine(k.topLeft + Offset(k.width * 0.08, k.height * 0.86), k.topLeft + Offset(k.width * 0.92, k.height * 0.14), _z(const Color(0x8C5A4A3A), 0.4 * m));
      if (i == gewaehlt || i == leuchtet) c.drawRRect(RRect.fromRectAndRadius(k.inflate(0.2 * m), Radius.circular(0.8 * m)), _z(const Color(0xFFFFE08A).withValues(alpha: i == leuchtet ? 0.6 + 0.4 * math.sin(t * 5) : 1), 0.6 * m));
    }
    c.restore();
    if (p.weit > 0) {
      // Wie weit die Tafel noch geht.
      final a = p.hoch ? Rect.fromLTRB(p.g.width * 0.3, p.tafel.bottom - 2.2 * m, p.g.width * 0.7, p.tafel.bottom - 1.5 * m) : Rect.fromLTRB(p.tafel.right - 0.75 * m, p.tafel.top + 6 * m, p.tafel.right - 0.15 * m, p.tafel.bottom - 6 * m);
      final l = p.hoch ? a.width : a.height, s = l * (p.hoch ? p.g.width / (p.g.width + p.weit) : p.tafel.height / (p.tafel.height + p.weit)), o = (l - s) * rollen / p.weit;
      c
        ..drawRRect(RRect.fromRectAndRadius(a, Radius.circular(0.35 * m)), Paint()..color = const Color(0x40000000))
        ..drawRRect(RRect.fromRectAndRadius(p.hoch ? Rect.fromLTWH(a.left + o, a.top, s, a.height) : Rect.fromLTWH(a.left, a.top + o, a.width, s), Radius.circular(0.35 * m)), Paint()..color = const Color(0xCCE8DDBB));
    }
  }

  void karte(Canvas c, int i, Rect r, {bool blass = false, double dreh = 0}) {
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(dreh);
    final k = r.width / p.kb.width, b = Rect.fromLTWH(-r.width / 2 - 0.4 * k, -r.height / 2 - 0.4 * k, r.width + 1 * k, r.height + 1.4 * k);
    _bild(c, karten[i], b, blass ? 0.55 : 1);
    c.restore();
  }
}
