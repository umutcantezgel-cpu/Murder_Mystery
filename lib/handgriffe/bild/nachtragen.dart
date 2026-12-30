import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/stil.dart';
import '../nachtragen_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Ein Stück Schrift in Einheiten der Szene. Gesetzt wird es groß und dann verkleinert, damit nichts springt.
class Schriftzug {
  Schriftzug(String t, this.hoehe, double breite, String schrift, Color farbe, {FontWeight dick = FontWeight.w600, bool punkte = false})
    : text = t,
      _p = TextPainter(
        text: TextSpan(
          style: TextStyle(fontFamily: schrift, fontSize: _px, height: zeile, fontWeight: dick, color: farbe),
          children: [TextSpan(text: t), if (punkte) const TextSpan(text: '\u00A0…', style: TextStyle(color: Color(0x00000000)))],
        ),
        textDirection: TextDirection.ltr,
      ) {
    _p.layout(maxWidth: breite * _px / hoehe);
    _zeilen = _p.computeLineMetrics();
  }

  static const _px = 30.0, zeile = 1.25;

  final String text;
  final double hoehe;
  final TextPainter _p;
  late final List<ui.LineMetrics> _zeilen;

  int get reihen => _zeilen.length;
  double get _k => hoehe / _px;
  double get _lang => _zeilen.fold(0, (a, z) => a + z.width);

  void dispose() => _p.dispose();

  /// Malt bei [o]. [bis] ist der Teil, der schon geschrieben ist.
  void male(Canvas c, Offset o, {double bis = 1, double alpha = 1}) {
    if (bis <= 0 || alpha <= 0) return;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(_k);
    if (alpha < 1) c.saveLayer((Offset.zero & _p.size).inflate(20), Paint()..color = Color.fromRGBO(0, 0, 0, alpha));
    if (bis < 1) {
      final p = Path();
      var rest = _lang * bis, y = 0.0;
      for (final z in _zeilen) {
        if (rest <= 0) break;
        p.addRect(Rect.fromLTRB(-20, y - 6, z.left + math.min(rest, z.width) + (rest >= z.width ? 20 : 0), y + z.height + 3));
        rest -= z.width;
        y += z.height;
      }
      c.clipPath(p);
    }
    _p.paint(c, Offset.zero);
    if (alpha < 1) c.restore();
    c.restore();
  }

  /// Wo die Spitze des Stifts gerade ist.
  Offset spitze(Offset o, double bis) {
    var rest = _lang * bis;
    for (final z in _zeilen) {
      if (rest <= z.width || z == _zeilen.last) return o + Offset(z.left + math.min(rest, z.width), z.baseline - 3) * _k;
      rest -= z.width;
    }
    return o;
  }

  /// Wo die drei Pünktchen hinkommen.
  List<Offset> puenktchen(Offset o) {
    final n = text.length + 2, b = _p.getBoxesForSelection(TextSelection(baseOffset: n - 1, extentOffset: n));
    if (b.isEmpty) return const [];
    final r = b.last.toRect(), y = _zeilen.last.baseline - 2.5;
    return [for (var i = 0; i < 3; i++) o + Offset(r.left + (i * 7.5) + 5, y) * _k];
  }

  /// Wie breit die breiteste Zeile ist.
  double get breite => _zeilen.fold(0.0, (a, z) => math.max(a, z.width)) * _k;
}

/// Das Papier mit den halben Sätzen und daneben oder darunter, was man gefunden hat.
class Nachtragplan {
  Nachtragplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    karten = '${s.szene['form'] ?? 'heft'}' == 'karten';
    papier = hoch ? Rect.fromLTRB(1.4, frei.top - 1.2, g.width - 1.4, g.height * (karten && s.saetze.length > 4 ? 0.69 : 0.645)) : Rect.fromLTRB(g.width * (teil + 0.02), math.max(9.8, frei.top - 1.4), g.width - 10.8, g.height - 1.6);
    ablage = hoch ? Rect.fromLTRB(1.4, papier.bottom + 2, g.width - 1.4, g.height - 25.6) : Rect.fromLTRB(1.6, 12.4, papier.left - 1.8, g.height - 18.5);
    final wer = s.saetze.any((x) => x.wer.isNotEmpty);
    // Erst mit Platz für ein Bildchen am Rand. Wird die Schrift dabei zu klein, ohne.
    if (!_setze(wer, 6.4) || groesse < 2) _setze(wer, 0);
    final n = s.belege.length;
    var best = 0.0, spalten = 1;
    for (var k = 1; k <= n; k++) {
      final z = (n / k).ceil(), wert = math.min(ablage.width / k / 1.1, ablage.height / z);
      if (wert > best) (best, spalten) = (wert, k);
    }
    final zeilen = (n / spalten).ceil(), w = math.min(ablage.width / spalten, best * 1.6), h = math.min(ablage.height / zeilen, best * 1.25);
    for (var i = 0; i < n; i++) {
      final z = i ~/ spalten, m = z == zeilen - 1 ? n - z * spalten : spalten;
      plaetze.add(Rect.fromLTWH(ablage.center.dx + (i % spalten - m / 2) * w, ablage.center.dy + (z - zeilen / 2) * h, w, h));
    }
  }

  static const teil = 0.36;

  final Size g;
  final NachtragenSpiel s;
  final bool hoch;
  late final Rect papier, ablage;
  late final bool karten;
  late double groesse;

  /// Der Platz für das Bildchen neben jedem Satz.
  double bildchen = 0;
  double kopf = 0;
  final felder = <Rect>[], plaetze = <Rect>[];
  final halb = <Schriftzug>[], rest = <Schriftzug>[];
  final alt = <Schriftzug?>[];

  String get schrift => switch ('${s.szene['schrift'] ?? 'hand'}') { 'maschine' => MSchriftFamilie.papierMaschine, 'druck' => MSchriftFamilie.papierLesen, _ => MSchriftFamilie.papierHand };
  static const blei = Color(0xFF2F2B33), eigen = Color(0xFF274A86), gedacht = Color(0xFF8A4228);

  bool _setze(bool wer, double bildchen_) {
    bildchen = bildchen_;
    final n = s.saetze.length, innen = karten ? papier : Rect.fromLTRB(papier.left + 3.4, papier.top + 2.6, papier.right - 2, papier.bottom - 1.4);
    kopf = wer ? 6.6 : 0;
    List<Schriftzug> bau(double h, double b, Iterable<String> t, Color f, {FontWeight dick = FontWeight.w600}) => [for (final x in t) Schriftzug(Halbsatz.blank(x), h, b, schrift, f, dick: dick)];
    for (final z in [...halb, ...rest, ...alt.nonNulls]) {
      z.dispose();
    }
    for (final l in <List<Object?>>[halb, rest, alt, felder]) {
      l.clear();
    }
    (double, int)? gut;
    for (final spalten in karten ? const [1, 2, 3] : const [1]) {
      final reihen = (n / spalten).ceil(), b = innen.width / spalten - (karten ? 1.2 + 2.4 : 0) - kopf - bildchen_;
      if (b < 13) continue;
      for (var h = 3.0; h > (gut?.$1 ?? 1.3); h -= 0.1) {
        final z = h * Schriftzug.zeile, hr = bau(h, b, s.saetze.map((x) => '${x.halb} …'), blei), rr = bau(h, b, [...s.belege.map((x) => x.text), ...s.saetze.map((x) => x.alt).where((x) => x.isNotEmpty)], blei);
        final unten = rr.fold(1, (a, x) => math.max(a, x.reihen)), oben = hr.map((x) => x.reihen).toList();
        for (final x in [...hr, ...rr]) {
          x.dispose();
        }
        final passt = karten
            ? (oben.reduce(math.max) + unten) * z + 1 <= innen.height / reihen - 1 && kopf <= innen.height / reihen - 1.4
            : oben.fold(0, (a, x) => a + x) * z + n * unten * z + (n - 1) * z * 0.5 <= innen.height;
        if (passt) {
          gut = (h, spalten);
          break;
        }
      }
    }
    final (h, spalten) = gut ?? (1.4, karten ? 2 : 1);
    final reihen = (n / spalten).ceil(), b = innen.width / spalten - (karten ? 1.2 + 2.4 : 0) - kopf - bildchen_, z = h * Schriftzug.zeile;
    groesse = h;
    for (final x in s.saetze) {
      halb.add(Schriftzug(Halbsatz.blank(x.halb), h, b, schrift, blei, punkte: x.offenes, dick: karten && !x.offenes ? FontWeight.w800 : FontWeight.w600));
      alt.add(x.alt.isEmpty ? null : Schriftzug(Halbsatz.blank(x.alt), h, b, schrift, gedacht));
    }
    for (final x in s.belege) {
      rest.add(Schriftzug(Halbsatz.blank(x.text), h, b, schrift, eigen));
    }
    final unten = [...rest, ...alt.nonNulls].fold(1, (a, x) => math.max(a, x.reihen));
    if (karten) {
      for (var i = 0; i < n; i++) {
        final q = i ~/ spalten, m = q == reihen - 1 ? n - q * spalten : spalten, w = innen.width / spalten, ho = innen.height / reihen;
        felder.add(Rect.fromLTWH(innen.center.dx + (i % spalten - m / 2) * w + 0.6, innen.top + q * ho + 0.5, w - 1.2, ho - 1));
      }
    } else {
      final voll = halb.fold(0, (a, x) => a + x.reihen) * z + n * unten * z, luft = math.min(z * 1.4, (innen.height - voll) / math.max(1, n - 1));
      var y = innen.top + (innen.height - voll - luft * (n - 1)) * 0.3;
      for (var i = 0; i < n; i++) {
        final ho = (halb[i].reihen + unten) * z;
        felder.add(Rect.fromLTWH(innen.left, y, innen.width, ho));
        y += ho + luft;
      }
    }
    return gut != null;
  }

  double get zeile => groesse * Schriftzug.zeile;

  /// Wo die Schrift eines Satzes beginnt, und wo es darunter weitergeht.
  Offset anfang(int i) {
    final f = felder[i];
    if (!karten) return f.topLeft + Offset(kopf, 0);
    final hoch_ = (halb[i].reihen + [...rest, ...alt.nonNulls].fold(1, (a, x) => math.max(a, x.reihen))) * zeile;
    return Offset(f.left + 1.2 + kopf, f.center.dy - hoch_ / 2);
  }

  Offset weiter(int i) => anfang(i) + Offset(0, halb[i].reihen * zeile);

  /// Wo es nach dem halben Satz weitergeht: hier wird radiert und geschrieben.
  Rect spur(int i) {
    final o = weiter(i), f = felder[i];
    return Rect.fromLTRB(o.dx, o.dy, f.right - bildchen - (karten ? 1.2 : 0), karten ? f.bottom - 0.6 : f.bottom);
  }

  /// Der dicke Strich: kürzer als die Zeile, und nie ganz gerade.
  (Offset, Offset) strich(int i) {
    final r = spur(i), y = r.top + zeile * 0.42;
    return (Offset(r.left, y), Offset(r.left + math.min(r.width * 0.82, math.max(14, halb[i].breite * 0.9)), y - 0.25));
  }

  Offset kopfOrt(int i) => Offset(felder[i].left + kopf / 2 - (karten ? -0.4 : 0.3), karten ? felder[i].center.dy : felder[i].top + kopf * 0.5);
  Offset bildOrt(int i) => Offset(felder[i].right - bildchen / 2 - (karten ? 0.6 : 0), karten ? felder[i].center.dy : felder[i].center.dy);

  void dispose() {
    for (final z in [...halb, ...rest, ...alt.nonNulls]) {
      z.dispose();
    }
  }
}

/// Malt Tisch, Papier und Fundsachen.
class Nachtragmaler {
  Nachtragmaler(this.p, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
      p.karten ? _karten(c) : _heft(c);
    });
    for (final (i, b) in p.s.belege.indexed) {
      final f = fundstuecke[b.bild] ?? fundstuecke['zettel']!, r = p.plaetze[i];
      final k = math.min(1.35, math.min(r.width * 0.84 / f.breite, r.height * 0.84 / f.hoehe));
      dinge.add(_ding(b.bild, b.farbe, k, i));
    }
    stift = _ding('bleistift', '', 1.05, 3);
    gummi = _ding('radiergummi', '', 0.72, 4);
  }

  final Nachtragplan p;
  final double dichte;
  late final ui.Image grund;
  final dinge = <({ui.Image bild, Size aussen})>[];
  late final ({ui.Image bild, Size aussen}) stift, gummi;

  void dispose() {
    grund.dispose();
    stift.bild.dispose();
    gummi.bild.dispose();
    for (final d in dinge) {
      d.bild.dispose();
    }
  }

  ({ui.Image bild, Size aussen}) _ding(String was, String farbe, double k, int samen) {
    final f = fundstuecke[was] ?? fundstuecke['zettel']!, g = Size(f.breite * k + 3, f.hoehe * k + 3);
    return (
      bild: rastere(g * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(g.width / 2, g.height / 2)
          ..scale(k);
        f.male(Stift(c, 5 + samen, farbe: farbe.isEmpty ? null : parseHex('#$farbe')));
      }),
      aussen: g,
    );
  }

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Offset m, Size g, {double k = 1, double dreh = 0, double alpha = 1}) {
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(dreh)
      ..scale(k)
      ..drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(255, 255, 255, alpha))
      ..restore();
  }

  Color _farbe(String feld, String sonst) => parseHex('#${p.s.szene[feld] ?? sonst}') ?? const Color(0xFF6A452B);

  void _tisch(Canvas c) {
    final r = Offset.zero & p.g, st = Stift(c, 41);
    maleHolz(st, Path()..addRect(r.inflate(1)), _farbe('tisch', '6A4A32'), h: 0);
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(p.papier.center, p.g.longestSide * 0.62, const [Color(0x33FFE2B0), Color(0x00000000), Color(0xAA060308)], const [0, 0.45, 1]));
  }

  void _heft(Canvas c) {
    final r = p.papier, st = Stift(c, 12), f = _farbe('papier', 'F6F0DF'), z = p.zeile / 2;
    // Ein paar Blätter darunter, dann das oberste.
    for (final (d, w) in const [(1.0, 0.012), (0.55, -0.006)]) {
      st.papier(gedreht(eckPfad(Offset.zero, r.width, r.height, 0.6), w, r.center + Offset(d * 0.5, d)), ton(f, -0.08), h: 0.4, fasern: 20);
    }
    st.papier(eckPfad(r.center, r.width, r.height, 0.6), f, h: 0.5, fasern: 90);
    c
      ..save()
      ..clipRect(r.deflate(0.3));
    final o = p.felder.isEmpty ? r.top : p.felder.first.top, liniert = p.s.szene['raster'] == 'liniert';
    for (var y = o - (o - r.top) ~/ z * z; y < r.bottom; y += liniert ? z * 2 : z) {
      c.drawLine(Offset(r.left, y), Offset(r.right, y), Paint()
        ..strokeWidth = 0.09
        ..color = const Color(0x337A93B4));
    }
    if (!liniert) {
      for (var x = r.left + 0.8; x < r.right; x += z) {
        c.drawLine(Offset(x, r.top), Offset(x, r.bottom), Paint()
          ..strokeWidth = 0.09
          ..color = const Color(0x337A93B4));
      }
    }
    c
      ..drawLine(Offset(r.left + 2.6, r.top), Offset(r.left + 2.6, r.bottom), _z(const Color(0x66C0605A), 0.14))
      ..restore();
    // Die Spirale oben.
    for (var x = r.left + 2.4; x < r.right - 1.4; x += 2.9) {
      st.kreis(Offset(x, r.top + 1), 0.46, const Color(0xCC3A2A1E));
      st.metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x - 0.28, r.top - 1.1, x + 0.28, r.top + 1.1), const Radius.circular(0.28))), const Color(0xFFB9BEC6), h: 0.25);
    }
  }

  void _karten(Canvas c) {
    for (final (i, f) in p.felder.indexed) {
      final st = Stift(c, 20 + i), w = 0.008 * math.sin(i * 2.3 + 1);
      st.papier(gedreht(eckPfad(Offset.zero, f.width, f.height, 0.5), w, f.center), ton(_farbe('papier', 'F7F1E2'), 0.02 * math.sin(i * 1.7)), h: 0.6, fasern: 40);
      c.drawPath(gedreht(eckPfad(Offset.zero, f.width - 1.1, f.height - 1.1, 0.3), w, f.center), _z(const Color(0x33806A4A), 0.12));
      // Darunter ist Platz für eine Zeile.
      final r = p.spur(i);
      for (var y = r.top + p.zeile * 0.86; y < f.bottom - 0.8; y += p.zeile) {
        c.drawLine(Offset(r.left, y), Offset(r.right, y), _z(const Color(0x447A93B4), 0.1));
      }
    }
  }

  /// Der dicke Strich unter einem Satz. Je mehr radiert ist, desto löchriger wird er.
  void strich(Canvas c, int i, double weg) {
    final (a, b) = p.strich(i);
    final z = math.Random(i * 7 + 3), n = 26;
    for (final (dy, dick) in const [(0.0, 0.42), (0.62, 0.3)]) {
      for (var k = 0; k < n; k++) {
        final fort = z.nextDouble(), u = Offset.lerp(a, b, k / n)! + Offset(0, dy + (z.nextDouble() - 0.5) * 0.16), v = Offset.lerp(a, b, (k + 1.05) / n)! + Offset(0, dy + (z.nextDouble() - 0.5) * 0.16);
        final da = ((fort - weg * 1.25 + 0.25) / 0.25).clamp(0.0, 1.0);
        if (da > 0) c.drawLine(u, v, _z(Nachtragplan.blei.withValues(alpha: 0.9 * da), dick));
      }
    }
  }

  /// Woran gerieben wurde, da ist das Papier ein wenig grau.
  void wolke(Canvas c, Rect r, double staerke) {
    if (staerke <= 0) return;
    final z = math.Random(5);
    for (var i = 0; i < 9; i++) {
      final o = Offset(r.left + r.width * (i + 0.5) / 9 * 0.86, r.top + r.height * (0.3 + 0.3 * z.nextDouble()));
      c.drawCircle(o, 2.4, Paint()..shader = ui.Gradient.radial(o, 2.4, [Color.fromRGBO(120, 116, 128, 0.16 * staerke), const Color(0x00787480)]));
    }
  }
}
