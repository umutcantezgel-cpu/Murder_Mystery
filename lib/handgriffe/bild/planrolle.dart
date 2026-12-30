import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../planrolle_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz, maleSchraube, maleText;
import 'planbilder.dart';
import 'stift.dart';

/// Der Zeichentisch: oben das Blatt, darunter (oder daneben) der Korb mit den Rollen, die Gewichte und die Röhren.
class Rolltisch {
  Rolltisch(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    final n = math.max(1, s.rohre.length), reihen = (n / 2).ceil();
    late final Rect feld;
    if (hoch) {
      final unten = g.height * 0.795, rh = reihen <= 3 ? 7.4 : 6.0;
      regal = Rect.fromLTRB(1.6, unten - reihen * rh - 0.8, g.width - 1.6, unten);
      final k = regal.top - 1;
      korb = Rect.fromLTRB(1.6, k - 10.6, g.width - 20.4, k);
      ablage = Rect.fromLTRB(korb.right + 1, korb.top, g.width - 1.6, k);
      feld = Rect.fromLTRB(3.4, frei.top + 0.6, g.width - 2.2, korb.top - 1.4);
    } else {
      final oben = math.max(10.6, frei.top - 4), unten = g.height * 0.802, links = math.min((unten - oben - 1) / 0.7, g.width * 0.49);
      feld = Rect.fromLTRB(3.6, oben, 3.6 + links, unten);
      final x = feld.right + 3.4, rechts = g.width - 10.6, rh = math.min(8.4, (unten - oben - 12) / reihen);
      regal = Rect.fromLTRB(x, unten - reihen * rh - 0.8, rechts, unten);
      final k = regal.top - 1;
      korb = Rect.fromLTRB(x, math.max(oben, k - 13), rechts - 19, k);
      ablage = Rect.fromLTRB(korb.right + 1, korb.top, rechts, k);
    }
    final b = math.min(feld.width, feld.height / 0.7);
    blatt = Rect.fromCenter(center: Offset(feld.left + b / 2, feld.center.dy), width: b, height: b * 0.7);
    final w = (regal.width - 1.4) / 2, h = (regal.height - 0.8) / reihen;
    for (var i = 0; i < n; i++) {
      final x = i % 2, y = i ~/ 2, allein = i == n - 1 && n.isOdd;
      rohre.add(Rect.fromLTWH(allein ? regal.center.dx - w / 2 + 0.4 : regal.left + 0.7 + x * w + 0.4, regal.top + 0.4 + y * h + 0.45, w - 0.8, h - 0.9));
    }
    laenge = korb.height - 2;
    final m = math.max(1, s.plaene.length), sp = math.min(7.4, korb.width / m);
    dicke = math.min(1.75, sp * 0.36);
    for (var i = 0; i < m; i++) {
      rollen.add(Offset(korb.center.dx + (i - (m - 1) / 2) * sp, korb.center.dy + (i.isEven ? 0.35 : -0.35)));
    }
    for (var i = 0; i < 2; i++) {
      ruhe.add(Offset(ablage.left + ablage.width * (0.27 + 0.47 * i), ablage.center.dy));
    }
    schwer = math.min(ablage.width * 0.46, 8.6);
  }

  static const teil = 0.5;

  final Size g;
  final PlanrolleSpiel s;
  final bool hoch;
  late final Rect blatt, korb, ablage, regal;
  final rohre = <Rect>[];

  /// Mitte jeder Rolle im Korb, ihre Länge und ihr halber Durchmesser.
  final rollen = <Offset>[];
  late final double laenge, dicke;

  /// Wo die Gewichte warten, und wie groß sie sind.
  final ruhe = <Offset>[];
  late final double schwer;

  /// Wo ein Gewicht auf dem Blatt liegt, wenn es so weit offen ist.
  Offset ecke(int e, double offen) => Offset(blatt.left + blatt.width * offen - schwer * 0.42, e == 0 ? blatt.top + schwer * 0.36 : blatt.bottom - schwer * 0.36);
  Offset gewicht(int i) => switch (s.gewichte[i].ecke) { final e? => ecke(e, s.offen), _ => ruhe[i] };

  int? rolleBei(Offset p) {
    int? nr;
    var nah = dicke + 1.5;
    for (final q in s.plaene) {
      if (q.ort != Rollort.korb) continue;
      final o = rollen[q.nr];
      if ((p.dy - o.dy).abs() < laenge / 2 + 1 && (p.dx - o.dx).abs() < nah) {
        nah = (p.dx - o.dx).abs();
        nr = q.nr;
      }
    }
    return nr;
  }

  int? rohrBei(Offset p, [double rand = 0.4]) => [for (var i = 0; i < rohre.length; i++) i].where((i) => rohre[i].inflate(rand).contains(p)).firstOrNull;
  int? gewichtBei(Offset p) => [for (var i = 0; i < s.gewichte.length; i++) i].where((i) => (gewicht(i) - p).distance < schwer * 0.55).firstOrNull;

  /// Die Rolle am rechten Rand des Blatts, die man packt und zieht.
  double get rand => blatt.left + blatt.width * s.offen;
  bool aufBlatt(Offset p) => s.tisch != null && p.dy > blatt.top - 1.5 && p.dy < blatt.bottom + 1.5 && p.dx > blatt.left - 2 && p.dx < rand + 7;
}

class Rollmaler {
  Rollmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
    });
    for (final q in s.plaene) {
      blaetter.add(
        rastere(p.blatt.size * dichte, (c) {
          c.scale(dichte);
          _blatt(c, q);
        }),
      );
    }
    for (final (i, r) in s.rohre.indexed) {
      rohre.add(
        rastere((p.rohre[i].size + const Offset(4, 4)) * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(2, 2);
          _rohr(c, p.rohre[i].size, r);
        }),
      );
    }
    final gd = math.min(dichte * 1.1, 26.0);
    for (final (i, x) in s.gewichte.indexed) {
      schweres.add(
        rastere(Size.square(p.schwer * 1.5) * gd, (c) {
          c
            ..scale(gd)
            ..translate(p.schwer * 0.75, p.schwer * 0.75);
          final f = fundstuecke[x.was];
          final k = f == null ? 1.0 : p.schwer / math.max(f.breite, f.hoehe);
          c.scale(k);
          maleFundstueck(c, x.was, 11 + i);
        }),
      );
    }
  }

  final Rolltisch p;
  final PlanrolleSpiel s;
  final double dichte;
  late final ui.Image grund;
  final blaetter = <ui.Image>[], rohre = <ui.Image>[], schweres = <ui.Image>[];

  /// Jede Rolle hat ein Band in ihrer eigenen Farbe.
  static const baender = [Color(0xFFB5482E), Color(0xFF3F6F8A), Color(0xFF7E8F3C), Color(0xFFD29A34), Color(0xFF7A4E78), Color(0xFF3C8071), Color(0xFFC46F7E), Color(0xFF6B5A4A)];
  static const _gelb = Color(0xFFF1E3C6), _blaupause = Color(0xFF2C5588);

  static Color papier(Rollplan q) => planBlau(q.bild) ? _blaupause : _gelb;

  /// Die Rückseite, die man an der Rolle sieht.
  static Color hinten(Rollplan q) => planBlau(q.bild) ? const Color(0xFFDCE4EA) : const Color(0xFFE6D3AC);

  void dispose() {
    grund.dispose();
    for (final b in [...blaetter, ...rohre, ...schweres]) {
      b.dispose();
    }
  }

  // ---------------------------------------------------------------- Untergrund

  void _tisch(Canvas c) {
    final r = Offset.zero & p.g, st = Stift(c, 41), z = st.z;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF6E5136), Color(0xFF54391F), Color(0xFF35230F)], const [0, 0.5, 1]));
    maleHolz(st, Path()..addRect(r), const Color(0xFF6B4A2C), h: 0);
    // Das Zeichenbrett, heller als der Tisch, mit einer Messingleiste links.
    final b = Rect.fromLTRB(math.max(0.8, p.blatt.left - 2.8), p.blatt.top - 1.2, p.hoch ? p.g.width - 0.8 : p.blatt.right + 2, p.blatt.bottom + 1.2);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8))), const Color(0xFFC29A66), h: 0.9, glanz: 0.12, tief: 0.16);
    c
      ..save()
      ..clipRect(b.deflate(0.3));
    for (var y = b.top; y < b.bottom; y += z.zwischen(0.9, 2.2)) {
      final w = z.zwischen(-0.5, 0.5);
      st.linie(
        Path()
          ..moveTo(b.left, y)
          ..cubicTo(b.left + b.width * 0.3, y + w, b.left + b.width * 0.6, y - w, b.right, y + w * 0.6),
        const Color(0x2E6B4420),
        z.zwischen(0.08, 0.24),
      );
    }
    // Wo ein Blatt hingehört, ist das Holz ein wenig blasser.
    c.drawRect(p.blatt, Paint()..color = const Color(0x1FFFF1D0));
    // Alte Tintenkleckse und Sand.
    for (var i = 0; i < 5; i++) {
      c.drawPath(st.klecks(Offset(z.zwischen(b.left, b.right), z.zwischen(b.top, b.bottom)), z.zwischen(0.2, 0.7), z.zwischen(0.2, 0.6)), Paint()..color = const Color(0x55262A48));
    }
    for (var i = 0; i < 90; i++) {
      st.kreis(Offset(z.zwischen(b.left, b.right), z.zwischen(b.top, b.bottom)), z.zwischen(0.05, 0.13), const Color(0x88EBCB90));
    }
    c.restore();
    // Der Korb und die Ablage für die Gewichte: zwei flache Mulden.
    for (final (q, f) in [(p.korb, const Color(0xFF4A3220)), (p.ablage, const Color(0xFF3F4C40))]) {
      final rr = RRect.fromRectAndRadius(q, const Radius.circular(1.4));
      c
        ..drawRRect(rr.inflate(0.35), Paint()..color = const Color(0xFF8A6238))
        ..drawRRect(rr, Paint()..color = f)
        ..drawRRect(rr, Paint()..shader = ui.Gradient.linear(q.topCenter, q.bottomCenter, const [Color(0x8A000000), Color(0x00000000), Color(0x1AFFFFFF)], const [0, 0.3, 1]));
    }
    // Das Regal mit den Fächern für die Röhren.
    final rr = RRect.fromRectAndRadius(p.regal, const Radius.circular(0.9));
    st.schatten(Path()..addRRect(rr), h: 0.6);
    c
      ..drawRRect(rr, Paint()..color = const Color(0xFF7B5733))
      ..save()
      ..clipRRect(rr);
    for (final f in p.rohre) {
      final h = RRect.fromRectAndRadius(f.inflate(0.32), const Radius.circular(0.8));
      c
        ..drawRRect(h, Paint()..color = const Color(0xFF2C1C10))
        ..drawRRect(h, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xAA000000), Color(0x22000000)]));
    }
    c.restore();
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.width * 0.42, r.height * 0.4), r.longestSide * 0.72, const [Color(0x00000000), Color(0x80160C04)], const [0.42, 1]));
  }

  /// Die Leiste, unter der das linke Ende klemmt. Sie liegt über dem Papier.
  void leiste(Canvas c) {
    final st = Stift(c, 5), r = Rect.fromLTRB(p.blatt.left - 1.7, p.blatt.top - 0.7, p.blatt.left + 0.5, p.blatt.bottom + 0.7);
    st.metall(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5))), const Color(0xFFB98F45), h: 0.35);
    for (final y in [r.top + 1.5, r.bottom - 1.5]) {
      maleSchraube(st, Offset(r.center.dx, y), 0.55);
    }
  }

  void _blatt(Canvas c, Rollplan q) {
    final g = p.blatt.size, st = Stift(c, 60 + q.nr), blau = planBlau(q.bild), r = Offset.zero & g;
    c.drawRect(r, Paint()..color = papier(q));
    st.koernung(Path()..addRect(r), 160, Color(blau ? 0x26FFFFFF : 0x40FFFFFF), Color(blau ? 0x26001028 : 0x26806030), r: 0.07);
    final k = (g.width - 3.4) / Planfeder.g.width;
    c
      ..save()
      ..translate(1.7, (g.height - Planfeder.g.height * k) / 2)
      ..scale(k)
      ..clipRect(Offset.zero & Planfeder.g);
    planbilder[q.bild]?.call(Planfeder(c, 7 + q.nr, blau: blau), q.schrift);
    c.restore();
    // Vom langen Rollen: feine helle und dunkle Bänder.
    for (var x = g.width * 0.12; x < g.width; x += g.width * 0.11) {
      c.drawRect(Rect.fromLTWH(x, 0, 1.6, g.height), Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x + 1.6, 0), const [Color(0x00000000), Color(0x12000000), Color(0x14FFFFFF), Color(0x00FFFFFF)], const [0, 0.4, 0.6, 1]));
    }
    c.drawRect(r.deflate(0.1), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.2..color = Color(blau ? 0x55FFFFFF : 0x55806030));
  }

  /// Eine Röhre liegt im Fach: links der Boden aus Blech, rechts die Öffnung.
  void _rohr(Canvas c, Size g, Rollrohr r) {
    final st = Stift(c, 80 + r.nr), koerper = Rect.fromLTWH(0, 0, g.width - g.height * 0.16, g.height);
    final q = Path()..addRRect(RRect.fromRectAndCorners(koerper, topLeft: const Radius.circular(0.7), bottomLeft: const Radius.circular(0.7)));
    c
      ..drawPath(q, Paint()..shader = ui.Gradient.linear(koerper.topCenter, koerper.bottomCenter, const [Color(0xFF8C6A42), Color(0xFFD9B582), Color(0xFFB98F5C), Color(0xFF6B4C2B)], const [0, 0.28, 0.6, 1]))
      ..save()
      ..clipPath(q);
    // Die Naht läuft schräg um die Pappe.
    for (var x = -g.height; x < g.width; x += 5.4) {
      st.linie(
        Path()
          ..moveTo(x, g.height)
          ..quadraticBezierTo(x + g.height * 0.35, g.height * 0.5, x + g.height * 0.9, 0),
        const Color(0x40503418),
        0.16,
      );
    }
    c.restore();
    for (final x in [0.0, koerper.right - 1.1]) {
      final m = Rect.fromLTWH(x, -0.15, 1.3, g.height + 0.3);
      c.drawRRect(RRect.fromRectAndRadius(m, const Radius.circular(0.4)), Paint()..shader = ui.Gradient.linear(m.topCenter, m.bottomCenter, const [Color(0xFF6E5520), Color(0xFFF0D48A), Color(0xFFB68B3A), Color(0xFF5C4415)], const [0, 0.26, 0.62, 1]));
    }
    // Die Öffnung, leicht schräg gesehen.
    final o = Rect.fromCenter(center: Offset(koerper.right + 0.1, g.height / 2), width: g.height * 0.34, height: g.height);
    c
      ..drawOval(o, Paint()..color = const Color(0xFFD8B368))
      ..drawOval(o.deflate(0.32), Paint()..color = const Color(0xFF1B110A));
    // Das Schildchen.
    final s = Rect.fromLTRB(2.2, g.height * 0.15, koerper.right - 2, g.height * 0.85);
    st.papier(st.blatt(s.width, s.height, wellig: 0.03).shift(s.center), const Color(0xFFF8F0DC), h: 0.12, fasern: 14);
    final h = math.min(3.0, s.height * 0.62), lang = r.name.length * h * 0.52;
    maleText(c, r.name, s.center, lang > s.width - 1.2 ? h * (s.width - 1.2) / lang : h, const Color(0xFF2F2620), breite: s.width - 0.6, dick: FontWeight.w700, zeilen: 1);
  }

  // --------------------------------------------------------------------- Laufend

  static void _bild(Canvas c, ui.Image b, Rect r, [double deckt = 1]) => c.drawImageRect(
    b,
    Offset.zero & Size(b.width.toDouble(), b.height.toDouble()),
    r,
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, deckt),
  );

  void boden(Canvas c) => _bild(c, grund, Offset.zero & p.g);

  void rohr(Canvas c, int i, {double hell = 0, double winkel = 0, Offset? mitte, double gross = 1}) {
    final r = p.rohre[i];
    c
      ..save()
      ..translate((mitte ?? r.center).dx, (mitte ?? r.center).dy)
      ..rotate(winkel)
      ..scale(gross);
    _bild(c, rohre[i], Rect.fromCenter(center: Offset.zero, width: r.width + 4, height: r.height + 4));
    if (hell > 0) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: r.width + 0.5, height: r.height + 0.5), const Radius.circular(1)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.42
          ..color = Color.fromRGBO(255, 214, 120, hell.clamp(0.0, 1.0)),
      );
    }
    c.restore();
  }

  /// Was von einem Plan aus der Röhre [i] schaut, oder ihr Deckel ([zu] von 0 bis 1).
  void inhalt(Canvas c, int i, Rollplan q, double tief, double zu) {
    final r = p.rohre[i], x = r.right - r.height * 0.16, h = r.height * 0.6, raus = 1.9 * (1 - zu) + (1 - tief) * r.width * 0.8;
    if (raus > 0.05) {
      c
        ..save()
        ..clipRect(Rect.fromLTRB(x, r.top - 3, p.g.width + 40, r.bottom + 3));
      _walze(c, Offset(x + raus / 2, r.center.dy), raus, h / 2, hinten(q), liegt: true, band: tief < 1 ? baender[q.nr % baender.length] : null);
      c.restore();
    }
    if (zu > 0) {
      final o = Offset(x + 0.3 + (1 - zu) * 4, r.center.dy);
      final d = Rect.fromCenter(center: o, width: 2.3, height: r.height + 0.4);
      c.drawRRect(RRect.fromRectAndRadius(d, const Radius.circular(0.7)), Paint()..shader = ui.Gradient.linear(d.topCenter, d.bottomCenter, const [Color(0xFF5E4A1C), Color(0xFFF5DC98), Color(0xFFBE9443), Color(0xFF54400F)], const [0, 0.26, 0.62, 1]));
    }
  }

  /// Eine Papierrolle um [m]: aufrecht oder [liegt] sie quer.
  void _walze(Canvas c, Offset m, double lang, double r, Color f, {bool liegt = false, Color? band, double drehung = 0}) {
    c
      ..save()
      ..translate(m.dx, m.dy);
    if (liegt) c.rotate(-math.pi / 2);
    final q = Rect.fromCenter(center: Offset.zero, width: r * 2, height: lang);
    c.drawRRect(
      RRect.fromRectAndRadius(q, Radius.circular(math.min(0.3, lang / 2))),
      Paint()..shader = ui.Gradient.linear(q.centerLeft, q.centerRight, [ton(f, -0.32), ton(f, 0.3), f, ton(f, -0.16), ton(f, -0.45)], const [0, 0.26, 0.5, 0.76, 1]),
    );
    // Der äußere Rand des Papiers läuft einmal die Rolle entlang.
    final kx = r * (0.35 + 0.4 * math.sin(drehung));
    c.drawLine(
      Offset(kx, -lang / 2),
      Offset(kx, lang / 2),
      Paint()
        ..strokeWidth = 0.14
        ..color = const Color(0x66402A10),
    );
    if (band != null && lang > 3) {
      final b = Rect.fromCenter(center: Offset.zero, width: r * 2 + 0.24, height: 1.15);
      c.drawRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.3)), Paint()..shader = ui.Gradient.linear(b.centerLeft, b.centerRight, [ton(band, -0.4), ton(band, 0.25), band, ton(band, -0.5)], const [0, 0.28, 0.6, 1]));
    }
    // Unten sieht man in die Rolle hinein.
    final e = Rect.fromCenter(center: Offset(0, lang / 2), width: r * 2, height: r * 0.62);
    c
      ..drawOval(e, Paint()..color = ton(f, -0.12))
      ..drawOval(e.deflate(r * 0.18), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.12..color = const Color(0x88402A10))
      ..drawOval(Rect.fromCenter(center: e.center, width: r * 0.8, height: r * 0.24), Paint()..color = const Color(0xFF2A1C10))
      ..restore();
  }

  void rolle(Canvas c, Rollplan q, Offset o, double lang, double r, {double neig = 0, bool band = true, double hell = 0, bool liegt = false, double hub = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(neig);
    final w = liegt ? lang : r * 2, h = liegt ? r * 2 : lang;
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(0.5 + hub * 0.6, 0.6 + hub), width: w, height: h), const Radius.circular(0.6)),
      Paint()
        ..color = const Color(0x6B000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.35 + hub * 0.3),
    );
    if (hell > 0) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w + 1.1, height: h + 1.5), const Radius.circular(1)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = Color.fromRGBO(255, 214, 120, hell.clamp(0.0, 1.0)),
      );
    }
    _walze(c, Offset.zero, lang, r, hinten(q), liegt: liegt, band: band ? baender[q.nr % baender.length] : null);
    c.restore();
  }

  /// Halber Durchmesser der Rolle am Rand, je nachdem, wie viel Papier noch darauf ist.
  double rest(double offen) => 0.55 + (p.blatt.height * 0.075 - 0.55) * math.sqrt(math.max(0, 1 - offen));

  /// Das Blatt auf dem Tisch, bis [offen] aufgezogen, rechts die Rolle.
  void blatt(Canvas c, Rollplan q, double offen, {double hell = 0, double deckt = 1}) {
    final b = p.blatt, x = b.left + b.width * offen, r = rest(offen), bild = blaetter[q.nr];
    if (offen > 0.005) {
      final teil = Rect.fromLTRB(b.left, b.top, x, b.bottom);
      c
        ..drawRect(
          teil.shift(const Offset(0.3, 0.5)),
          Paint()
            ..color = const Color(0x66000000)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.4),
        )
        ..drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width * offen, bild.height.toDouble()), teil, Paint()..filterQuality = FilterQuality.medium);
      // Vor der Rolle wölbt sich das Papier.
      final w = math.min(teil.width, 3 + r * 3), s = Rect.fromLTRB(x - w, b.top, x, b.bottom);
      c.drawRect(s, Paint()..shader = ui.Gradient.linear(s.centerLeft, s.centerRight, const [Color(0x00000000), Color(0x1FFFFFFF), Color(0x5C000000)], const [0, 0.55, 1]));
    }
    rolle(c, q, Offset(x + r * 0.55, b.center.dy), b.height + 0.3, r, band: false, hell: hell);
  }

  void gewicht(Canvas c, int i, Offset o, {double hell = 0, double hub = 0}) {
    final d = p.schwer * 1.5 * (1 + hub * 0.05);
    if (hell > 0) {
      c.drawCircle(
        o,
        p.schwer * 0.56,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = Color.fromRGBO(255, 214, 120, hell.clamp(0.0, 1.0)),
      );
    }
    if (hub > 0) {
      c.drawOval(
        Rect.fromCenter(center: o + Offset(hub * 0.6, hub + p.schwer * 0.2), width: p.schwer * 0.8, height: p.schwer * 0.6),
        Paint()
          ..color = const Color(0x55000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
      );
    }
    _bild(c, schweres[i], Rect.fromCenter(center: o, width: d, height: d));
  }

  /// Ein Pfeil zeigt, wohin man zieht.
  void pfeil(Canvas c, Offset o, double t, double hell) {
    if (hell <= 0.02) return;
    for (var i = 0; i < 3; i++) {
      final a = (math.sin(t * 5 - i * 0.9) * 0.5 + 0.5) * hell, x = o.dx + i * 1.7;
      c.drawPath(
        Path()
          ..moveTo(x, o.dy - 1.5)
          ..lineTo(x + 1.3, o.dy)
          ..lineTo(x, o.dy + 1.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.55
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Color.fromRGBO(255, 222, 140, a),
      );
    }
  }
}
