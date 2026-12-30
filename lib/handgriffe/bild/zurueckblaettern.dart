import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../geschichte/ankunft/leute.dart' show Mensch;
import '../../geschichte/ankunft/motel.dart';
import '../../geschichte/ankunft/pinsel.dart';
import '../../geschichte/auftakt/fussgaenger.dart';
import '../../stil/schriften.dart';
import '../zurueckblaettern_spiel.dart';

/// Ein Notizblock mit Spirale oben. Oben auf der Seite ist das Nachtbild, darunter (quer: daneben) steht die Handschrift.
class Damalsplan {
  Damalsplan(Rect frei, this.g) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      seite = Rect.fromLTRB(2.4, frei.top + 1.6, g.width - 2.4, math.min(g.height * 0.797, g.height - 25));
      bild = Rect.fromLTRB(seite.left + 2, seite.top + 3.4, seite.right - 2, seite.top + 3.4 + seite.height * 0.54);
      text = Rect.fromLTRB(bild.left + 0.6, bild.bottom + 1.6, bild.right - 0.6, seite.bottom - 1.6);
    } else {
      seite = Rect.fromLTRB(math.max(3, g.width / 2 - 62), math.max(12.6, frei.top + 0.6), math.min(g.width - 3, g.width / 2 + 62), g.height * 0.8);
      bild = Rect.fromLTRB(seite.left + 2, seite.top + 3.4, seite.left + 2 + seite.width * 0.52, seite.bottom - 1.6);
      text = Rect.fromLTRB(bild.right + 2.6, bild.top + 0.4, seite.right - 2.4, seite.bottom - 1.4);
    }
    final n = hoch ? 2 : 4, a = hoch ? Rect.fromLTRB(2.4, frei.top + 1, g.width - 2.4, seite.bottom) : Rect.fromLTRB(seite.left, seite.top, seite.right, seite.bottom);
    for (var i = 0; i < 4; i++) {
      final w = a.width / n, h = a.height / (4 / n);
      ende.add(Rect.fromLTWH(a.left + (i % n) * w, a.top + (i ~/ n) * h, w, h).deflate(1));
    }
  }

  final Size g;
  final bool hoch;
  late final Rect seite, bild, text;

  /// Am Ende liegen alle Seiten nebeneinander.
  final ende = <Rect>[];

  /// So viele Einheiten der Bühne müssen immer nebeneinander und übereinander passen.
  static const weit = 56.0, hochGenug = 41.0;

  static Buehne buehneIn(Rect r) {
    final e = math.min(r.width / weit, r.height / hochGenug), h = r.height / e, tief = math.min(h * 0.21, 12.0);
    return (e: e, y0: (h - tief) * e, breit: r.width / e, hoch: h - tief, tief: tief);
  }

  Offset ausBuehne(Offset o) {
    final b = buehneIn(bild);
    return Offset(bild.left + (b.breit / 2 + o.dx) * b.e, bild.top + b.y0 + o.dy * b.e);
  }

  Offset inBuehne(Offset p) {
    final b = buehneIn(bild);
    return Offset((p.dx - bild.left) / b.e - b.breit / 2, (p.dy - bild.top - b.y0) / b.e);
  }

  // Alles von der Mitte des Bilds aus gemessen, der Boden liegt bei null.
  static double du(String bild) => bild == 'theke' ? -7 : -4;
  static double er(String bild) => bild == 'theke' ? 12.4 : 11;
  static const tuer = 21.5;

  /// Die Dinge, die es in jedem Bild gibt, und wie groß sie ungefähr sind.
  static const dinge = <String, Map<String, (Offset, double)>>{
    'theke': {'teller': (Offset(-20, -12), 6), 'fenster': (Offset(-20, -28), 7.5), 'tasse': (Offset(2.6, -17.4), 4)},
    'becken': {'stiefel': (Offset(-20, -3), 6), 'fax': (Offset(3.4, -9.6), 4.4), 'becken': (Offset(3, 6.4), 7)},
    'boe': {'tuer': (Offset(-20.5, -9), 7), 'palme': (Offset(-17, -28), 7.5), 'tasche': (Offset(-4.6, -10), 4.4)},
    'vordach': {'block': (Offset(-9.6, -13.6), 4.6), 'becken': (Offset(-21, -4), 7), 'tassen': (Offset(3.4, -13.6), 4)},
  };

  static Offset kopf(String bild) => Offset(du(bild), bild == 'theke' ? -21.7 : -23.6);
  static (Offset, double) wartet(String bild) => (Offset(er(bild), bild == 'theke' ? -20.5 : -22), 8.5);
}

/// Wie man in einem Nachtbild gerade dasteht.
class Damalsblick {
  /// Wohin der Kopf zeigt, zu welcher Seite man steht (minus eins ist links), wie hell der Blick ist, wie dunkel alles andere.
  double winkel = math.pi * 0.97, seite = -1, licht = 0, dunkel = 0.6;

  /// Wie weit der Kopf nickt, wenn man dorthin sieht.
  double get nick => math.atan2(math.sin(winkel), math.max(0.25, math.cos(winkel).abs())).clamp(-0.5, 0.72);

  /// Wie weit die Tür offen steht, und ob er den Kopf hebt.
  double tuer = 0, hebt = 1;

  /// Ein Ding, das gerade auf sich aufmerksam macht: es klappert, glänzt, flattert.
  double ruft = 0;

  static Damalsblick get offen => Damalsblick()
    ..winkel = 0
    ..seite = 1
    ..licht = 1
    ..dunkel = 0.34
    ..tuer = 1;
}

class Damalsmaler {
  Damalsmaler(this.p, this.spiel, LookDef du, {required this.zitat}) : _du = Fussgaenger(du, karton: false, schal: false) {
    tisch = aufnahme((c) => _tisch(c));
  }

  final Damalsplan p;
  final DamalsSpiel spiel;

  /// Setzt einen Satz in Anführungszeichen, je nach Sprache.
  final String Function(String text) zitat;
  final Fussgaenger _du;
  late final ui.Picture tisch;
  static final Mensch _er = Motel.frank;
  static const _papier = Color(0xFFF3EAD3), _tinte = Color(0xFF26304E), _blei = Color(0xFF8A4F1C);

  final _texte = <(int, String), TextPainter>{};

  void dispose() {
    tisch.dispose();
    for (final t in _texte.values) {
      t.dispose();
    }
  }

  // -------------------------------------------------------------------- Tisch

  void _tisch(Canvas c) {
    final r = Offset.zero & p.g;
    c.drawRect(r, Paint()..color = const Color(0xFF1B1620));
    for (var i = 0; i < 16; i++) {
      final y = r.height * i / 16;
      c
        ..drawRect(Rect.fromLTWH(0, y, r.width, r.height / 16), Paint()..color = Color.lerp(const Color(0xFF241B24), const Color(0xFF2E222A), wuerfel(i + 3))!)
        ..drawLine(Offset(0, y), Offset(r.width, y), Paint()
          ..color = const Color(0x55000000)
          ..strokeWidth = 0.25);
    }
    schein(c, Offset(p.seite.left, p.seite.top + p.seite.height * 0.3), r.shortestSide * 0.8, Motel.rosa, 0.22);
    schein(c, Offset(p.seite.right, p.seite.bottom), r.shortestSide * 0.9, Motel.tuerkis, 0.24);
  }

  // -------------------------------------------------------------------- Seite

  void blatt(Canvas c, Rect r, {double schatten = 1}) {
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(1.1));
    c
      ..drawRRect(rr.shift(const Offset(0.5, 0.9)), Paint()
        ..color = Color.fromRGBO(0, 0, 0, 0.42 * schatten)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9))
      ..drawRRect(rr, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFFF8F1DE), _papier, Color(0xFFE6DABD)], const [0, 0.55, 1]));
  }

  void linien(Canvas c, {bool ganz = false}) {
    final q = Paint()
      ..color = const Color(0x2E5B7FA6)
      ..strokeWidth = 0.14;
    final t = p.text;
    for (var y = t.top + 3.2; y < p.seite.bottom - 1; y += 3.7) {
      c.drawLine(Offset(ganz ? p.seite.left + 1.4 : t.left - 1.4, y), Offset(t.right + 1.2, y), q);
    }
  }

  void spirale(Canvas c) {
    final s = p.seite, n = (s.width / 3.1).floor(), schritt = (s.width - 4) / n;
    for (var i = 0; i <= n; i++) {
      final x = s.left + 2 + i * schritt;
      c
        ..drawCircle(Offset(x, s.top + 1.5), 0.55, Paint()..color = const Color(0xFF2A2329))
        ..drawPath(
          Path()
            ..moveTo(x, s.top + 1.5)
            ..cubicTo(x - 0.9, s.top - 0.2, x - 0.6, s.top - 1.7, x + 0.35, s.top - 1.5)
            ..cubicTo(x + 1, s.top - 1.3, x + 0.8, s.top - 0.3, x + 0.6, s.top + 0.1),
          strich(const Color(0xFF7D8590), 0.42),
        )
        ..drawPath(
          Path()
            ..moveTo(x - 0.35, s.top + 0.4)
            ..cubicTo(x - 0.7, s.top - 0.5, x - 0.5, s.top - 1.3, x + 0.1, s.top - 1.35),
          strich(const Color(0xCCE8EEF4), 0.16),
        );
    }
  }

  /// Die Schriftgröße, bei der alles auf die Seite passt.
  final _gross = <int, double>{};

  TextPainter _satz(String t, double gross, Color f, double breite) => TextPainter(
    text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontVariations: const [FontVariation('wght', 600)], fontSize: gross * 10, color: f, height: 1.0)),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: breite * 10);

  double _groesse(Damalsblatt b) => _gross[b.nr] ??= () {
    for (var g = p.hoch ? 4.3 : 4.0; g > 2.2; g -= 0.1) {
      var h = 0.0;
      for (final t in [zitat(b.sagt), b.notiz, b.dort]) {
        final s = _satz(t, g, _tinte, p.text.width);
        h += s.height / 10 + g * 0.42;
        s.dispose();
      }
      if (h - g * 0.42 <= p.text.height) return g;
    }
    return 2.2;
  }();

  /// Schreibt [t] bis [da] (0 bis 1), Zeile für Zeile. Gibt zurück, wo der nächste Satz anfängt, und wo der Stift gerade ist.
  (double, Offset?) _schreibe(Canvas c, int nr, String was, String t, double y, Color f, double da) {
    final g = _groesse(spiel.blaetter[nr]), s = _texte[(nr, was)] ??= _satz(t, g, f, p.text.width), h = s.height / 10;
    Offset? stift;
    if (da > 0) {
      c
        ..save()
        ..translate(p.text.left, y)
        ..scale(0.1);
      if (da < 1) {
        final z = s.computeLineMetrics();
        var rest = da * z.fold(0.0, (a, l) => a + l.width), oben = 0.0;
        final weg = Path();
        for (final l in z) {
          final w = math.min(rest, l.width);
          weg.addRect(Rect.fromLTWH(-4, oben - 4, w + 4, l.height + (l == z.last ? 12 : 5)));
          if (w < l.width || l == z.last) {
            stift = Offset(p.text.left + w / 10, y + (oben + l.height * 0.75) / 10);
            break;
          }
          rest -= w;
          oben += l.height;
        }
        c.clipPath(weg);
      }
      s.paint(c, Offset.zero);
      c.restore();
    }
    return (y + h + g * 0.42, stift);
  }

  /// Was auf der Seite steht. Gibt zurück, wo gerade geschrieben wird.
  Offset? schrift(Canvas c, Damalsblatt b) {
    var y = p.text.top;
    Offset? stift, s;
    (y, _) = _schreibe(c, b.nr, 'sagt', zitat(b.sagt), y, const Color(0xFF3B3440), 1);
    (y, s) = _schreibe(c, b.nr, 'notiz', b.notiz, y, _tinte, b.notizDa);
    if (b.notizDa < 1) stift = s;
    (_, s) = _schreibe(c, b.nr, 'dort', b.dort, y, _blei, b.dortDa);
    if (b.dortDa > 0 && b.dortDa < 1) stift = s;
    return stift;
  }

  void feder(Canvas c, Offset o, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy + 0.3 * math.sin(t * 23))
      ..rotate(-0.62 + 0.03 * math.sin(t * 17))
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(1.7, -0.55)
          ..lineTo(1.7, 0.55)
          ..close(),
        Paint()..color = const Color(0xFFE7C99A),
      )
      ..drawRRect(RRect.fromLTRBR(1.6, -0.6, 13, 0.6, const Radius.circular(0.3)), Paint()..color = const Color(0xFF2C7F7A))
      ..drawRect(const Rect.fromLTRB(1.6, -0.24, 13, 0.05), Paint()..color = const Color(0x44FFFFFF))
      ..restore();
  }

  /// Die Seite von heute, ehe man zurückblättert.
  void heute(Canvas c, String text) {
    blatt(c, p.seite);
    linien(c, ganz: true);
    schreibe(c, text, p.seite.center + Offset(0, p.seite.height * (p.hoch ? -0.08 : 0.14)), gross: p.hoch ? 6.4 : 6, farbe: _tinte, breite: p.seite.width * 0.82, winkel: -0.03, stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontVariations: [FontVariation('wght', 600)], height: 1.05));
  }

  /// Eine ganze Seite.
  Offset? seite(Canvas c, Damalsblatt b, Damalsblick v, double t, double nacht) {
    blatt(c, p.seite);
    linien(c);
    nachtbild(c, p.bild, b, v, t, nacht);
    return schrift(c, b);
  }

  /// Schlägt eine Seite über die Spirale nach vorn, [wie] 0 bis 1.
  void herum(Canvas c, double wie, void Function(Canvas c) male) {
    final s = p.seite, w = Curves.easeInOut.transform(wie.clamp(0.0, 1.0)), k = -math.cos(w * math.pi);
    if (k <= 0) {
      // Sie kommt von hinten herauf: Man sieht nur ihre Rückseite.
      final h = 9 * math.sin(w * math.pi);
      if (h > 0.2) c.drawRRect(RRect.fromLTRBR(s.left + 0.6, s.top - h, s.right - 0.6, s.top + 1, const Radius.circular(0.8)), Paint()..color = Color.lerp(const Color(0xFF9B8F76), const Color(0xFFD9CDAF), w * 2)!);
      return;
    }
    c
      ..save()
      ..translate(0, s.top)
      ..scale(1, math.max(0.02, k))
      ..translate(0, -s.top);
    male(c);
    c
      ..drawRRect(RRect.fromRectAndRadius(s, const Radius.circular(1.1)), Paint()..color = Color.fromRGBO(20, 12, 24, 0.55 * (1 - k)))
      ..restore();
  }

  // --------------------------------------------------------------- Nachtbilder

  void nachtbild(Canvas c, Rect r, Damalsblatt blatt, Damalsblick v, double t, double nacht) {
    final b = Damalsplan.buehneIn(r), m = b.breit / 2;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)))
      ..translate(r.left, r.top + b.y0)
      ..scale(b.e);
    final ruft = v.ruft;
    switch (blatt.bild) {
      case 'becken':
        _becken(c, b, m, nacht, ruft);
      case 'boe':
        _boe(c, b, m, nacht);
      case 'vordach':
        _vordach(c, b, m, nacht);
      default:
        _theke(c, b, m, nacht, t, ruft);
    }
    _frank(c, m + Damalsplan.er(blatt.bild), blatt.bild, v, t);
    _ich(c, m + Damalsplan.du(blatt.bild), blatt.bild, v, t, ruft);
    if (blatt.bild == 'becken') Motel.regen(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), nacht, wind: 0.35, zahl: 44, wie: 0.3);
    if (blatt.bild == 'boe') Motel.regen(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), nacht, wind: 1, zahl: 56, wie: 0.34);
    // Der Kopf dreht sich um den Hals, das Licht mit ihm.
    _dunkel(c, b, Offset(m, 2) + Damalsplan.kopf(blatt.bild) + Offset(v.seite * (0.8 + 2.4 * math.sin(v.nick)), -2.4 * math.cos(v.nick)), v);
    _lichttuer(c, b, m + Damalsplan.tuer, v.tuer, t);
    c.restore();
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)), strich(const Color(0xFF2A2329), 0.4));
  }

  /// Alles ist dunkel, nur dort nicht, wohin man sieht.
  void _dunkel(Canvas c, Buehne b, Offset auge, Damalsblick v) {
    final alles = Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2);
    Paint nacht(double a) => Paint()..color = const Color(0xFF060914).withValues(alpha: a.clamp(0.0, 1.0));
    if (v.licht < 0.99) c.drawRect(alles, nacht(v.dunkel * (1 - v.licht)));
    if (v.licht < 0.01) return;
    const n = 4;
    final je = 1 - math.pow(1 - v.dunkel * v.licht, 1 / n).toDouble();
    for (var i = 0; i < n; i++) {
      final w = 0.2 + 0.055 * i, nah = 1.9 + 0.5 * i;
      final loch = Path()
        ..arcTo(Rect.fromCircle(center: auge, radius: nah), v.winkel + w * 1.6, 2 * math.pi - w * 3.2, true)
        ..arcTo(Rect.fromCircle(center: auge, radius: 90), v.winkel - w, 2 * w, false)
        ..close();
      c.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(alles)
          ..addPath(loch, Offset.zero),
        nacht(je),
      );
    }
    // Ein Hauch Licht im Blick, damit er auch im Regen zu sehen ist.
    final kegel = Path()
      ..moveTo(auge.dx, auge.dy)
      ..arcTo(Rect.fromCircle(center: auge, radius: 60), v.winkel - 0.2, 0.4, false)
      ..close();
    c.drawPath(kegel, Paint()..shader = ui.Gradient.radial(auge, 42, [const Color(0xFFFFE9B0).withValues(alpha: 0.2 * v.licht), const Color(0x00FFE9B0)]));
  }

  /// Neben ihm geht eine Tür auf, die es so nie gab.
  void _lichttuer(Canvas c, Buehne b, double x, double auf, double t) {
    if (auf <= 0.01) return;
    final a = Curves.easeOut.transform(auf.clamp(0.0, 1.0)), r = Rect.fromLTRB(x - 5, -21.5, x + 5, 0.4);
    schein(c, Offset(x, -10), 26, Motel.warm, 0.55 * a);
    c.drawPath(
      Path()
        ..moveTo(x - 5, 0.4)
        ..lineTo(x + 5, 0.4)
        ..lineTo(x + 3, b.tief + 2)
        ..lineTo(x - 5 - 30 * a, b.tief + 2)
        ..close(),
      Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x - 8, b.tief + 2), [const Color(0xFFFFE7A8).withValues(alpha: 0.62 * a), const Color(0xFFFFE7A8).withValues(alpha: 0.05 * a)]),
    );
    c
      ..drawRect(r.inflate(0.8).intersect(Rect.fromLTRB(x - 9, -40, x + 9, 0.4)), Paint()..color = const Color(0xFF3A2C22))
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFFFF7DC), Color(0xFFFFE3A0), Color(0xFFFFC978)], const [0, 0.6, 1]));
    // Staub im Licht.
    for (var i = 0; i < 9; i++) {
      final h = (wuerfel(i) + t * 0.05) % 1;
      c.drawCircle(Offset(x - 4 + 8 * wuerfel(i + 5) - 3 * h, -20 * h), 0.16, Paint()..color = Colors.white.withValues(alpha: 0.9 * math.sin(h * math.pi) * a));
    }
    final w = 10 * (1 - 0.86 * a);
    c
      ..drawPath(
        Path()
          ..moveTo(r.right, r.top)
          ..lineTo(r.right - w, r.top + 1.8 * a)
          ..lineTo(r.right - w, r.bottom - 1.2 * a)
          ..lineTo(r.right, r.bottom)
          ..close(),
        Paint()..color = const Color(0xFF6B4630),
      )
      ..drawCircle(Offset(r.right - w + math.min(1, w * 0.2), -9.6), 0.5, Paint()..color = Motel.gelb);
  }

  void _ich(Canvas c, double x, String bild, Damalsblick v, double t, double ruft) {
    final nick = v.nick, s = v.seite.abs() < 0.12 ? (v.seite < 0 ? -0.12 : 0.12) : v.seite;
    void block(Canvas c) => c
      ..save()
      ..rotate(-0.35)
      ..drawRect(const Rect.fromLTRB(-1.4, -3.4, 2, 1), Paint()..color = const Color(0xFFF6EFDC))
      ..drawRect(const Rect.fromLTRB(-1.4, -3.4, 2, -2.8), Paint()..color = const Color(0xFF6A7480))
      ..drawLine(const Offset(-0.8, -1.9), const Offset(1.4, -1.9), strich(_tinte, 0.2))
      ..drawLine(const Offset(-0.8, -1.1), const Offset(1.1, -1.1), strich(_tinte, 0.2))
      ..drawLine(const Offset(-0.8, -0.3), const Offset(1.3, -0.3), strich(_tinte, 0.2))
      ..restore();
    c
      ..save()
      ..translate(x, 0)
      ..scale(s, 1);
    if (bild == 'theke') {
      _du.sitze(c, licht: 0.9, zeit: t, sitz: 9, nickt: nick, hand: const Offset(5.6, -13.8), andere: const Offset(4.6, -13));
    } else {
      final schreibt = bild == 'vordach' ? 0.25 * math.sin(t * 9) * (v.seite < 0 ? 1 : 0) : 0.0;
      _du.male(
        c,
        weg: 0,
        tempo: 0,
        licht: 0.9,
        zeit: t,
        nickt: nick,
        hand: switch (bild) {
          'vordach' => v.seite < 0 ? const Offset(5.4, -13.2) : const Offset(3, -11.4),
          'boe' => const Offset(1.6, -10.4),
          _ => const Offset(2.4, -11),
        },
        andere: bild == 'vordach' ? Offset((v.seite < 0 ? 6.2 : 1.2) + schreibt, v.seite < 0 ? -14.6 : -11) : const Offset(1.2, -11),
        inDerHand: bild == 'vordach' ? block : null,
      );
    }
    if (bild == 'boe') {
      // Die Spule schaut aus der Manteltasche.
      final o = Offset(0.5, -10.6 - 0.9 * ruft);
      if (ruft > 0.02) schein(c, o, 6, Motel.gelb, 0.7 * ruft);
      c
        ..save()
        ..clipRect(const Rect.fromLTRB(-3, -16, 4, -10.3))
        ..drawCircle(o, 1.25, Paint()..color = const Color(0xFFD0A254))
        ..drawCircle(o, 1.25, strich(const Color(0xFFF6E2B0), 0.22));
      for (var i = 0; i < 3; i++) {
        c.drawCircle(o + Offset.fromDirection(i * 2.1 + t * ruft * 3, 0.68), 0.28, Paint()..color = const Color(0xFF3A2A1C));
      }
      c
        ..restore()
        ..drawRRect(RRect.fromLTRBR(-1.3, -10.4, 2.3, -9.4, const Radius.circular(0.3)), Paint()..color = const Color(0x66000000))
        ..drawPath(Path()..moveTo(-1.1, -9.4)..lineTo(-1.1, -7.9)..quadraticBezierTo(-1, -7.5, -0.6, -7.5)..lineTo(1.6, -7.5)..quadraticBezierTo(2, -7.5, 2.1, -7.9)..lineTo(2.1, -9.4), strich(const Color(0x55000000), 0.26));
    }
    c.restore();
  }

  void _frank(Canvas c, double x, String bild, Damalsblick v, double t) {
    // Er sieht zu einem hin. Sieht man zu lange weg, sieht er auf seine Tasse.
    final nick = 0.05 + 0.42 * (1 - v.hebt), auf = v.tuer.clamp(0.0, 1.0);
    void tasse(Canvas c) => Motel.tasse(c, const Offset(1.4, 1.8), g: 0.85);
    if (bild == 'theke') {
      return _er.sitze(c, Offset(x, 0), zeit: t, links: true, licht: 0.62 + 0.38 * v.hebt, sitz: 9, nickt: nick, hand: Offset(5.6 + 1.6 * auf, -14.4 - 1.4 * auf), andere: Offset.lerp(const Offset(4.4, -13.2), const Offset(-7.4, -13), auf)!);
    }
    _er.male(
      c,
      Offset(x, 0),
      zeit: t,
      links: true,
      licht: 0.62 + 0.38 * v.hebt,
      nickt: nick,
      schatten: true,
      hand: Offset(4.8 + 1.4 * auf, -13.4 - 1.2 * auf),
      andere: Offset.lerp(const Offset(1, -10.4), const Offset(-8, -11.6), auf)!,
      inDerHand: bild == 'becken' ? tasse : null,
    );
  }

  /// Ein Geländer hinter den Leuten, oben bei -11.
  static void _gelaender(Canvas c, double l, double r, {Color farbe = const Color(0xFF9DB4B4)}) {
    final f = mische(Motel.nacht, farbe, 0.7);
    for (var x = l; x <= r + 0.1; x += (r - l) / ((r - l) / 6).round()) {
      c.drawLine(Offset(x, -11), Offset(x, 0.4), strich(f, 0.7));
    }
    for (final (y, d) in const [(-11.0, 1.1), (-7.4, 0.5), (-3.8, 0.5)]) {
      c.drawLine(Offset(l, y), Offset(r, y), strich(f, d));
    }
  }

  static void _theke(Canvas c, Buehne b, double m, double nacht, double t, double ruft) {
    Motel.diner(c, b, m, t, an: 0.85);
    Motel.fenster(c, Rect.fromLTRB(m - 27, -34, m - 13, -21), nacht);
    if (b.breit > 74) Motel.fenster(c, Rect.fromLTRB(m - 45, -34, m - 31, -21), nacht);
    Motel.theke(c, m - 7, b.breit + 6);
    Motel.tasse(c, Offset(m + 2.6, -15.4), t: t);
    Motel.hocker(c, m + Damalsplan.du('theke'));
    Motel.hocker(c, m + Damalsplan.er('theke'));
    // Ein Tisch hinter dir, mit einem Stapel, der sich nicht entscheiden kann.
    final x = m - 20;
    c
      ..drawLine(Offset(x, -8), Offset(x, 1), strich(Motel.chrom, 1.1))
      ..drawOval(Rect.fromLTRB(x - 4, 0.2, x + 4, 1.8), Paint()..color = const Color(0xFF8893A0))
      ..drawRRect(RRect.fromLTRBR(x - 7.4, -9.4, x + 7.4, -8, const Radius.circular(0.7)), Paint()..color = Motel.creme);
    for (var i = 0; i < 4; i++) {
      final oben = i == 3, w = oben ? ruft * 0.34 * math.sin(t * 26) : 0.0;
      c
        ..save()
        ..translate(x + 0.4 * math.sin(i * 2.0), -9.7 - i * 1.0 - (oben ? 0.5 * ruft : 0))
        ..rotate(w)
        ..drawOval(const Rect.fromLTRB(-4.4, -0.8, 4.4, 0.6), Paint()..color = i.isEven ? const Color(0xFFF6F1E8) : const Color(0xFFDCEBE8))
        ..drawOval(const Rect.fromLTRB(-4.4, -0.8, 4.4, 0.6), strich(Motel.tuerkis, 0.24))
        ..restore();
    }
    if (ruft > 0.02) {
      for (var i = 0; i < 5; i++) {
        final w = -2.6 + i * 0.52;
        c.drawLine(Offset(x, -14) + Offset.fromDirection(w, 5.4), Offset(x, -14) + Offset.fromDirection(w, 5.4 + 2.6 * ruft), strich(Motel.gelb.withValues(alpha: ruft), 0.5));
      }
    }
  }

  static void _becken(Canvas c, Buehne b, double m, double nacht, double ruft) {
    Motel.deck(c, b, m, nacht);
    Motel.palme(c, Offset(m - 9.5, 0), 0.98, 0.16, nacht);
    Motel.tuer(c, m - 20, '7', licht: 0.12);
    if (b.breit > 74) Motel.tuer(c, m - 38, '6');
    _gelaender(c, m - 1, m + 17);
    // Das ganze Fax hängt über dem Geländer.
    final w = 0.7 * math.sin(nacht * 9);
    c
      ..drawPath(
        Path()
          ..moveTo(m + 1.2, -11.7)
          ..lineTo(m + 5.8, -11.7)
          ..quadraticBezierTo(m + 5.6 + w, -8, m + 5.9 + w * 1.4, -4.4)
          ..lineTo(m + 1.3 + w * 1.4, -4.6)
          ..quadraticBezierTo(m + 1 + w, -8, m + 1.2, -11.7)
          ..close(),
        Paint()..color = const Color(0xFFF1EEE6),
      )
      ..drawLine(Offset(m + 1.2, -11.8), Offset(m + 5.8, -11.8), strich(const Color(0xFFFFFFFF), 0.4));
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(m + 2, -10.4 + i * 1.1), Offset(m + 5 - (i == 4 ? 1.4 : 0), -10.4 + i * 1.1), strich(const Color(0xFF6B6A78), 0.22));
    }
    Motel.pool(c, Rect.fromLTRB(m - 14, 2.8, m + 22, b.tief - 0.6), nacht, hell: 0.62, wild: 0.4);
    // Zwei nasse Stiefel mit schrägem Absatz.
    c.drawOval(Rect.fromLTRB(m - 26, 0.1, m - 14, 2), Paint()..color = const Color(0x5590B6D0));
    for (final (i, x) in [m - 22.4, m - 18.6].indexed) {
      c
        ..save()
        ..translate(x, 1.1 - 0.7 * ruft * math.sin(nacht * 14 + i * 3).abs())
        ..drawPath(
          Path()
            ..moveTo(-1.6, -8)
            ..quadraticBezierTo(-0.2, -7.2, 1.3, -8.2)
            ..lineTo(1.1, -3.4)
            ..quadraticBezierTo(3.6, -2.8, 4.2, -0.8)
            ..lineTo(4.1, -0.2)
            ..lineTo(0.8, -0.5)
            ..lineTo(-0.6, 0)
            ..lineTo(-1.7, 0)
            ..lineTo(-1.4, -3.2)
            ..close(),
          Paint()..color = const Color(0xFF1C1620),
        )
        ..drawPath(Path()..moveTo(-0.9, -7)..quadraticBezierTo(-0.5, -4.6, 0.2, -3.2), strich(const Color(0xFFBFD8EA), 0.36))
        ..drawPath(Path()..moveTo(1.6, -2.6)..quadraticBezierTo(3, -2.2, 3.6, -1), strich(const Color(0xAABFD8EA), 0.3))
        ..restore();
    }
    if (ruft > 0.02) schein(c, Offset(m - 20, -4), 10, Motel.neon, 0.5 * ruft);
  }

  static void _boe(Canvas c, Buehne b, double m, double nacht) {
    Motel.deck(c, b, m, nacht);
    if (b.breit > 74) Motel.tuer(c, m - 38, '6');
    Motel.tuer(c, m - 20.5, '7', licht: 0.2);
    Motel.palme(c, Offset(m - 10.5, 0.4), 0.98, 0.52, nacht, stamm: const Color(0xFF1D1828), blatt: const Color(0xFF1F5450));
    _gelaender(c, m + 1, m + 17);
  }

  static void _vordach(Canvas c, Buehne b, double m, double nacht) {
    verlauf(c, Rect.fromLTRB(-4, -b.hoch - 2, b.breit + 4, 0), const [Color(0xFF0B1226), Color(0xFF1D2A48), Color(0xFF3A4766)]);
    Motel.schild(c, Offset(m - 15, -9), nacht, g: 0.52);
    Motel.palme(c, Offset(m - 30, -7), 0.5, 0.14, nacht);
    Motel.palme(c, Offset(m + 9, -7), 0.6, 0.12, nacht + 3);
    c.drawRect(Rect.fromLTRB(-4, -8.4, b.breit + 4, b.tief + 2), Paint()..color = const Color(0xFF2B3550));
    Motel.pool(c, Rect.fromLTRB(m - 36, -7.4, m - 6, -0.8), nacht, hell: 0.72, wild: 0.2);
    // Der Regen klatscht auf das Becken.
    for (var i = 0; i < 14; i++) {
      final h = (nacht * 1.6 + wuerfel(i)) % 1, o = Offset(m - 32 + 24 * wuerfel(i + 20), -6.6 + 5 * wuerfel(i + 40));
      c.drawOval(Rect.fromCenter(center: o, width: 0.6 + 2.6 * h, height: 0.2 + 0.7 * h), strich(Colors.white.withValues(alpha: 0.55 * (1 - h)), 0.2));
    }
    Motel.regen(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, -0.5), nacht, wind: 0.15, zahl: 46, wie: 0.34);
    c.drawRect(Rect.fromLTRB(-4, 0, b.breit + 4, b.tief + 2), Paint()..color = const Color(0xFF474F63));
    for (var i = 0; i < 14; i++) {
      final x = -10 + i * (b.breit + 20) / 13;
      c.drawLine(Offset(x, 0), Offset(m + (x - m) * 1.6, b.tief + 2), strich(const Color(0x33101A30), 0.5));
    }
    _gelaender(c, m - 34, m + 16);
    Motel.tasse(c, Offset(m + 2.2, -11.5), g: 0.86);
    Motel.tasse(c, Offset(m + 5.6, -11.5), g: 0.86, links: true);
    // Das Vordach selbst, mit einer Lampe.
    final y = math.max(-b.hoch - 1, -45.0);
    c
      ..drawRect(Rect.fromLTRB(-4, y, b.breit + 4, y + 5), Paint()..color = const Color(0xFF1B5A58))
      ..drawRect(Rect.fromLTRB(-4, y + 5, b.breit + 4, y + 6.2), Paint()..color = const Color(0xFF8FC7BF));
    for (final x in [m - 27.0, m + 27.0]) {
      c.drawRect(Rect.fromLTRB(x - 0.8, y + 6, x + 0.8, 0.6), Paint()..color = const Color(0xFF7FA6A2));
    }
    for (var i = 0; i < 9; i++) {
      final x = b.breit * (i + wuerfel(i + 60)) / 9, h = (nacht * 0.9 + wuerfel(i + 70)) % 1;
      c.drawLine(Offset(x, y + 6.4 + h * h * 30), Offset(x, y + 7.6 + h * h * 30), strich(const Color(0xAABFD8EA), 0.3));
    }
    schein(c, Offset(m + 3, y + 8), 26, Motel.warm, 0.24);
  }

  /// Der Umschlag am oberen Rand: Hier fasst man die nächste Seite an.
  void lasche(Canvas c, double t) {
    final s = p.seite, h = 1.6 + 0.7 * math.sin(t * 3), x = s.center.dx;
    c.drawPath(
      Path()
        ..moveTo(s.left + 1.4, s.top - 0.4)
        ..quadraticBezierTo(x, s.top - 2.6 - h, s.right - 1.4, s.top - 0.4)
        ..close(),
      Paint()..color = const Color(0xFFD9CDAF),
    );
    for (var i = 0; i < 3; i++) {
      final y = s.top + 4.6 + i * 1.9 + h * 0.8;
      c.drawPath(Path()..moveTo(x - 2.4, y)..lineTo(x, y + 1.6)..lineTo(x + 2.4, y), strich(const Color(0xFFC98A2B).withValues(alpha: 0.85 - 0.25 * i), 0.7));
    }
  }

  /// Zum Schluss: viermal dieselbe Nacht, viermal eine offene Tür.
  void alleVier(Canvas c, double seit, double t, double nacht) {
    final n = spiel.blaetter.length;
    for (var i = 0; i < n; i++) {
      final b = spiel.blaetter[n - 1 - i], ziel = p.ende[i], da = Curves.easeOutCubic.transform(((seit - 0.12 * i) / 0.8).clamp(0.0, 1.0));
      final r = Rect.lerp(p.seite, ziel, da)!, bild = Rect.fromLTRB(r.left + 1, r.top + 1, r.right - 1, r.bottom - (p.hoch ? 5.6 : 5.2));
      blatt(c, r);
      nachtbild(c, bild, b, _fertig, t, nacht + i * 3);
      schreibe(c, b.titel, Offset(r.center.dx, (bild.bottom + r.bottom) / 2), gross: math.min(3.7, r.width / 7.6), farbe: _tinte, breite: r.width - 1, stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontVariations: [FontVariation('wght', 600)], height: 1));
    }
  }

  static final _fertig = Damalsblick.offen;
}
