import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../tischrunde_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Oben der Tisch von oben mit allen Stühlen, darunter zwei Blätter aus der Nähe, unten die, die man noch in der Hand hat.
class Rundenplan {
  Rundenplan(Rect frei, this.g, TischrundeSpiel s) : hoch = g.height > g.width * 0.9 {
    final n = s.blaetter.length, m = s.faecher.length;
    if (hoch) {
      final oben = frei.top + 0.5, unten = g.height * 0.797, h = unten - oben;
      raum = Rect.fromLTRB(1.4, oben, g.width - 1.4, oben + h * 0.36);
      nah = Rect.fromLTRB(1.4, raum.bottom + 1, g.width - 1.4, unten - math.min(h * 0.17, 13) - 0.8);
      hand = Rect.fromLTRB(1.4, nah.bottom + 0.8, g.width - 1.4, unten);
    } else {
      final oben = math.max(11.2, frei.top - 4), unten = g.height * 0.8, h = unten - oben, rechts = g.width - (g.width > 118 ? 11 : 6), mitte = 2 + (rechts - 2) * 0.4;
      raum = Rect.fromLTRB(2, oben, mitte - 0.6, oben + h * 0.66);
      hand = Rect.fromLTRB(2, raum.bottom + 0.8, mitte - 0.6, unten);
      nah = Rect.fromLTRB(mitte + 0.6, oben, rechts, unten);
    }
    // Der Tisch: ein langes Oval, der erste Stuhl steht am linken Ende, dann im Uhrzeigersinn.
    final rand = math.min(7.4, raum.height * 0.25), t = tisch = raum.deflate(rand), r = t.height / 2;
    final weg = Path()
      ..moveTo(t.left, t.center.dy)
      ..arcToPoint(Offset(t.left + r, t.top), radius: Radius.circular(r))
      ..lineTo(t.right - r, t.top)
      ..arcToPoint(Offset(t.right - r, t.bottom), radius: Radius.circular(r))
      ..lineTo(t.left + r, t.bottom)
      ..arcToPoint(Offset(t.left, t.center.dy), radius: Radius.circular(r))
      ..close();
    platte = weg;
    final mass = weg.computeMetrics().first;
    stuhl = math.min(6.2, math.min(rand * 0.86, mass.length / n * 0.8));
    for (var i = 0; i < n; i++) {
      final q = mass.getTangentForOffset(mass.length * i / n)!, aus = Offset(q.vector.dy, -q.vector.dx);
      plaetze.add((q.position, math.atan2(aus.dy, aus.dx)));
    }
    final bw = math.min(nah.width * 0.47, nah.height * 0.92 / form);
    blatt = Size(bw, math.min(bw * form, nah.height * 0.93));
    final luecke = math.min(nah.width * 0.02, 1.4), x = blatt.width / 2 + luecke / 2;
    links = nah.center - Offset(x, 0);
    rechts = nah.center + Offset(x, 0);
    final b = math.min(hand.width / math.max(m, 4), hand.height * 0.92 * blatt.width / blatt.height + 0.8);
    for (var i = 0; i < m; i++) {
      faecher.add(Rect.fromCenter(center: Offset(hand.center.dx + (i - (m - 1) / 2) * b, hand.center.dy), width: b, height: hand.height));
    }
  }

  static const teil = 0.6;

  /// Wie viel höher als breit ein Blatt ist.
  static const form = 1.22;

  final Size g;
  final bool hoch;
  late final Rect raum, nah, hand, tisch;
  late final Path platte;
  late final double stuhl;

  /// Wo jemand sitzt, und in welche Richtung es vom Tisch weg geht.
  final plaetze = <(Offset, double)>[];
  late final Size blatt;
  late final Offset links, rechts;
  final faecher = <Rect>[];

  Rect lage(Offset m, [double k = 1]) => Rect.fromCenter(center: m, width: blatt.width * k, height: blatt.height * k);

  /// Der Weg des Fingers: von der Zeile unten links zu der oben rechts.
  Offset get von => links + Offset(-blatt.width * 0.38, blatt.height * 0.26);
  Offset get nach => rechts + Offset(blatt.width * 0.38, -blatt.height * 0.26);
  double weg(Offset p) {
    final d = nach - von;
    return ((p - von).dx * d.dx + (p - von).dy * d.dy) / d.distanceSquared;
  }

  /// Ein Platz auf dem Tisch: Mitte des kleinen Blattes und seine Drehung. Unten ist da, wo der Stuhl steht.
  (Offset, double) platz(int i) {
    final (o, w) = plaetze[i];
    return (o - Offset.fromDirection(w, stuhl * 0.62), w - math.pi / 2);
  }

  double get kleinK => stuhl * 0.66 / blatt.width;
  double get handK => math.min((faecher.first.width - 0.7) / blatt.width, (hand.height - 0.8) / blatt.height);
}

class Rundenmaler {
  Rundenmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
    });
    for (final b in s.blaetter) {
      final o = b.zu || b.oben.isEmpty ? null : _setze(b.oben), u = b.zu || b.unten.isEmpty ? null : _setze(b.unten);
      _oben.add(o);
      _unten.add(u);
      blaetter.add(
        rastere(Size(p.blatt.width + 1.6, p.blatt.height + 1.6) * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(0.8, 0.8);
          _maleBlatt(c, b, o, u);
        }),
      );
    }
  }

  final Rundenplan p;
  final TischrundeSpiel s;
  final double dichte;
  late final ui.Image grund;
  final blaetter = <ui.Image>[];
  final _oben = <TextPainter?>[], _unten = <TextPainter?>[];

  void dispose() {
    for (final b in [grund, ...blaetter]) {
      b.dispose();
    }
    for (final t in [..._oben, ..._unten]) {
      t?.dispose();
    }
  }

  static const _tinte = Color(0xFF2B2622), _gold = Color(0xFFFFC95C);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  // ------------------------------------------------------------- Die Blätter

  /// So groß, dass die Zeile in ihre Hälfte passt.
  TextPainter _setze(String zeile) {
    // Eine Unterschrift bleibt beisammen.
    final text = zeile.replaceAllMapped(RegExp(r'\b([A-Z]\.) '), (m) => '${m[1]}\u00A0');
    final b = p.blatt.width * 0.84, h = p.blatt.height * 0.41;
    var g = math.min(3.4, p.blatt.width * 0.11);
    while (true) {
      final t = TextPainter(text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierMaschine, fontSize: g * 10, height: 1.16, color: _tinte)), textDirection: TextDirection.ltr)..layout(maxWidth: b * 10);
      if (t.height <= h * 10 || g < 1) return t;
      t.dispose();
      g *= 0.95;
    }
  }

  Offset _obenOrt() => Offset(p.blatt.width * 0.08, p.blatt.height * 0.05);
  Offset _untenOrt(TextPainter t) => Offset(p.blatt.width * 0.08, p.blatt.height * 0.95 - t.height / 10);

  void _maleBlatt(Canvas c, Rundblatt b, TextPainter? o, TextPainter? u) {
    final g = p.blatt, st = Stift(c, 60 + b.nr), r = Offset.zero & g;
    st.papier(Path()..addRect(r), b.zu ? const Color(0xFFE2D6BC) : const Color(0xFFF4ECD8), h: 0.5, fasern: 40);
    if (b.zu) {
      // Die Schrift scheint durch, spiegelverkehrt und nicht zu lesen.
      for (final y in [0.1, 0.17, 0.78, 0.85]) {
        st.strich(Offset(g.width * 0.14, g.height * y), Offset(g.width * (0.7 + 0.16 * math.sin(y * 40)), g.height * y), const Color(0x14302820), g.height * 0.026);
      }
      st.strich(Offset(0, g.height * 0.5), Offset(g.width, g.height * 0.505), const Color(0x26503C20), 0.24);
      return;
    }
    void schreibe(TextPainter t, Offset ort) {
      c
        ..save()
        ..translate(ort.dx, ort.dy)
        ..scale(0.1);
      t.paint(c, Offset.zero);
      c.restore();
    }

    // Dazwischen bleibt es weiß, nur ein Falz geht hindurch.
    st.strich(Offset(0, g.height * 0.5), Offset(g.width, g.height * 0.5), const Color(0x1F503C20), 0.2);
    if (o != null) schreibe(o, _obenOrt());
    if (u != null) schreibe(u, _untenOrt(u));
    // Eine Zeile, die niemand lesen soll, ist umgeknickt.
    if (o == null || u == null) {
      final h = g.height * 0.2, q = o == null ? (Path()..addRect(Rect.fromLTWH(-0.2, -0.1, g.width + 0.4, h))) : (Path()..addRect(Rect.fromLTWH(-0.2, g.height - h + 0.1, g.width + 0.4, h)));
      st.papier(q, const Color(0xFFDCCFB2), h: 0.6, fasern: 12);
      for (final y in [0.3, 0.6]) {
        final yy = (o == null ? 0 : g.height - h) + h * y;
        st.strich(Offset(g.width * 0.1, yy), Offset(g.width * (0.62 + 0.2 * y), yy), const Color(0x12302820), h * 0.12);
      }
    }
  }

  /// Ein Blatt mit der Mitte [m], [k] mal so groß wie in der Nahaufnahme.
  void blatt(Canvas c, int i, Offset m, {double k = 1, double w = 0, double alpha = 1, double schatten = 0}) {
    final b = blaetter[i];
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(w)
      ..scale(k);
    final r = Rect.fromCenter(center: Offset.zero, width: p.blatt.width + 1.6, height: p.blatt.height + 1.6);
    if (schatten > 0) c.drawRect(r.deflate(1).shift(Offset(schatten * 0.5, schatten)), Paint()..color = Color.fromRGBO(0, 0, 0, 0.28 * alpha));
    c
      ..drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha))
      ..restore();
  }

  /// Ein Leuchtstift über den Wörtern, die schon gelesen sind: [u] von 0 bis 1.
  void strichUeber(Canvas c, int i, Offset m, bool unten, double u, {double w = 0}) {
    final t = unten ? _unten[i] : _oben[i];
    if (t == null || u <= 0) return;
    final text = unten ? s.blaetter[i].unten : s.blaetter[i].oben, bis = (text.length * u).ceil().clamp(1, text.length), ort = unten ? _untenOrt(t) : _obenOrt();
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(w)
      ..translate(-p.blatt.width / 2 + ort.dx, -p.blatt.height / 2 + ort.dy)
      ..scale(0.1);
    for (final b in t.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: bis))) {
      c.drawRRect(RRect.fromRectAndRadius(b.toRect().inflate(1.5), const Radius.circular(4)), Paint()..blendMode = BlendMode.multiply..color = const Color(0xFFFFD873));
    }
    c.restore();
  }

  // ------------------------------------------------------------- Der Tisch

  void _raum(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 977), m = p.raum.center;
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(m, alles.longestSide * 0.75, const [Color(0xFF3A2F3F), Color(0xFF211B27), Color(0xFF0D0B11)], const [0, 0.5, 1]));
    // Ein Teppich mit Rand.
    final tep = RRect.fromRectAndRadius(p.raum, Radius.circular(p.raum.height * 0.2));
    c
      ..drawRRect(tep, Paint()..shader = ui.Gradient.radial(m, p.raum.width * 0.6, const [Color(0xFF5B4668), Color(0xFF3B2D47)]))
      ..drawRRect(tep.deflate(0.8), _z(const Color(0x66E0B878), 0.2))
      ..drawRRect(tep.deflate(1.4), _z(const Color(0x33E0B878), 0.12));
    for (var i = 0; i < p.plaetze.length; i++) {
      _stuhl(st, i);
    }
    c.drawPath(p.platte.shift(const Offset(0.5, 1.1)), Paint()..color = const Color(0x73000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2));
    maleHolz(st, p.platte, const Color(0xFF8A5A34), h: 0.7);
    c
      ..save()
      ..clipPath(p.platte)
      ..drawRect(p.tisch, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(p.tisch.center, p.tisch.width * 0.42, const [Color(0x4DFFD690), Color(0x00FFD690)]))
      ..restore();
    // In der Mitte die Tischglocke und zwei Gläser.
    final gl = p.tisch.center, k = p.tisch.height * 0.1;
    st
      ..koerper(kreisPfad(gl, k * 1.25), const Color(0xFF4A2E1A), h: 0.3)
      ..metall(kreisPfad(gl, k), const Color(0xFFD9AE4E), h: 0.5)
      ..metall(kreisPfad(gl - Offset(0, k * 0.1), k * 0.28), const Color(0xFFEFD08A), h: 0.3);
    for (final v in const [-1.0, 1.0]) {
      final o = gl + Offset(v * p.tisch.width * 0.17, -v * p.tisch.height * 0.06);
      st
        ..kreis(o + const Offset(0.2, 0.3), k * 0.62, const Color(0x40000000))
        ..glas(kreisPfad(o, k * 0.6), const Color(0x66CFE4EE), h: 0.2)
        ..linie(kreisPfad(o, k * 0.6), const Color(0xAAE9F6FF), 0.12);
    }
    // Aus der Nähe: dieselbe Tischplatte im Lampenlicht.
    final n = Path()..addRRect(RRect.fromRectAndRadius(p.nah, const Radius.circular(1.6)));
    maleHolz(st, n, const Color(0xFF7C502E), h: 0.8);
    c
      ..save()
      ..clipPath(n)
      ..drawRect(p.nah, Paint()..shader = ui.Gradient.radial(p.nah.center, p.nah.longestSide * 0.62, const [Color(0x40FFD690), Color(0x00000000), Color(0x80100804)], const [0, 0.5, 1]))
      ..restore();
    // Der Platz für das nächste Blatt.
    final f = p.lage(p.rechts, 0.97), strich = _z(const Color(0x73FFE0A0), 0.22), q = Path()..addRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.8)));
    for (final me in q.computeMetrics()) {
      for (var d = 0.0; d < me.length; d += 2.2) {
        c.drawPath(me.extractPath(d, d + 1.2), strich);
      }
    }
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(alles.center, alles.longestSide * 0.66, const [Color(0x00000000), Color(0x00000000), Color(0x80040208)], const [0, 0.6, 1]));
  }

  void _stuhl(Stift st, int i) {
    final (o, w) = p.plaetze[i];
    final a = p.stuhl, m = o + Offset.fromDirection(w, a * 0.52), c = st.c;
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(w);
    st
      ..koerper(eckPfad(Offset(-a * 0.08, 0), a * 0.78, a * 0.86, a * 0.2), const Color(0xFF6E4327), h: 0.4)
      ..koerper(eckPfad(Offset(-a * 0.1, 0), a * 0.58, a * 0.66, a * 0.16), const Color(0xFFB0624A), h: 0.2, glanz: 0.2)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(a * 0.36, 0), width: a * 0.2, height: a * 0.96), Radius.circular(a * 0.1))), const Color(0xFF8A5530), h: 0.4);
    c.restore();
  }

  /// Ein Schein um einen Stuhl.
  void scheint(Canvas c, int i, double hell) {
    final (o, w) = p.plaetze[i];
    final m = o + Offset.fromDirection(w, p.stuhl * 0.4);
    c.drawCircle(m, p.stuhl * 1.1, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(m, p.stuhl * 1.1, [_gold.withValues(alpha: 0.55 * hell), _gold.withValues(alpha: 0)]));
  }

  /// Der Faden von einem Platz zum nächsten, [bis] von 0 bis 1.
  void faden(Canvas c, int i, double bis, double hell) {
    final n = p.plaetze.length;
    final (a, wa) = p.platz(i);
    final (b, wb) = p.platz((i + 1) % n);
    final h = p.blatt.height * p.kleinK * 0.4, x = a + Offset.fromDirection(wa + math.pi / 2, h), y = b - Offset.fromDirection(wb + math.pi / 2, h);
    final q = Path()..moveTo(x.dx, x.dy)..cubicTo(x.dx + (y.dx - x.dx) * 0.5, x.dy, y.dx - (y.dx - x.dx) * 0.5, y.dy, y.dx, y.dy);
    _glut(c, q, bis, hell, 0.36);
  }

  /// Derselbe Faden in groß, unter dem Finger.
  void grosserFaden(Canvas c, double bis, double hell) {
    final a = p.links + Offset(p.blatt.width * 0.4, p.blatt.height * 0.1), b = p.rechts - Offset(p.blatt.width * 0.4, p.blatt.height * 0.1);
    _glut(c, Path()..moveTo(a.dx, a.dy)..cubicTo(a.dx + p.blatt.width * 0.5, a.dy, b.dx - p.blatt.width * 0.5, b.dy, b.dx, b.dy), bis, hell, 0.6);
  }

  void _glut(Canvas c, Path q, double bis, double hell, double d) {
    if (bis <= 0) return;
    final m = q.computeMetrics().first, t = m.extractPath(0, m.length * math.min(1, bis));
    c
      ..drawPath(t, _z(_gold.withValues(alpha: 0.28 * hell), d * 3.4))
      ..drawPath(t, _z(_gold.withValues(alpha: 0.9 * hell), d))
      ..drawPath(t, _z(const Color(0xFFFFF3CF).withValues(alpha: hell), d * 0.4));
  }

  /// Wo der Finger entlangfahren soll: ein wandernder Punkt auf einer blassen Spur.
  void spur(Canvas c, double zeit) {
    final a = p.von, b = p.nach;
    for (var i = 0; i <= 14; i++) {
      final u = i / 14, d = (zeit * 0.6 % 1.3 - u).abs(), h = math.max(0.0, 1 - d * 5);
      c.drawCircle(Offset.lerp(a, b, u)!, 0.28 + 0.5 * h, Paint()..color = Color.fromRGBO(255, 201, 92, 0.25 + 0.7 * h));
    }
  }
}
