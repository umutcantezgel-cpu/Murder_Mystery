import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'pinsel.dart';
import 'sender.dart';
import 'sendeschluss.dart';
import 'stand.dart';
import 'villa.dart';

/// Sendeschluss, fünf vor zehn: sechs Striche auf einer Zeitung, sechs Schritte auf Holz, ein Wunschzettel und ein Schrank, in
/// dem zwölf Teller fehlen.
class AnkunftSechsStriche extends Ankunftsbild {
  AnkunftSechsStriche(super.look);

  static const _schritte = 1, _wuensche = 2, _teller = 3;

  @override
  List<String> get atmo => const ['atmo_sendepause', 'atmo_studio', 'atmo_sendepause'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, schnitt: true, klang: () => Klang.instanz.einmal('szene_heizluefter', laut: 0.8), tat: Tat.tippen((l) => l.ankunft_s3_strich, Icons.edit_outlined, mal: 6, ab: 0.8, pause: 0.32, klang: (_) => Klang.instanz.spiele('stift', varianten: 3, laut: 0.7))),
    Augenblick(zeile: 1, nach: 2, schnitt: true, klang: () => Klang.instanz.einmal('szene_sechsschritte', laut: 0.9, nach: const Duration(milliseconds: 1500)), tat: Tat.halten((l) => l.ankunft_s3_hoeren, Icons.hearing_rounded, dauer: 4.8, ab: 1.6)),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_s3_wuenschen, Icons.cloud_outlined, mal: 3, ab: 0.8, pause: 0.8, klang: (n) {
      const was = ['bandtaste', 'ding_tasse', 'regung_geschirr'];
      Klang.instanz.spiele(was[n - 1], varianten: 2, laut: 0.6);
    })),
    Augenblick(zeile: 3, nach: 2.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_s3_schrank, Icons.door_sliding_outlined, dauer: 1.6, weg: 0.45, ab: 1, klang: (n) {
      if (n == 6) Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.5);
      if (n == 14) Klang.instanz.einmal('szene_tellerlos', laut: 0.9);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _schritte:
        _maleSchritte(c, b, a);
      case _wuensche:
        _maleWuensche(c, b, a);
      case _teller:
        _maleTeller(c, b, a);
      default:
        _maleZeitung(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Sechs Striche

  void _maleZeitung(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.25 : 1), m = b.breit / 2, n = a.mal, zieht = n > 0 ? sanft(a.seit, 0, 0.24) : 1.0;
    // Von oben auf Herrn Knopps Tisch: grüner Filz, seine Zeitung, seine Lampe.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF2E4A40));
    schein(c, Offset(m + 4, -26), 62, Sender.warm, 0.5);
    c
      ..drawCircle(Offset(m + 38, -38), 8, Paint()..color = const Color(0xFF8D949E))
      ..drawCircle(Offset(m + 38, -38), 6.6, Paint()..color = Sender.creme);
    for (var i = 0; i < 12; i++) {
      final k = i * math.pi / 6;
      c.drawLine(Offset(m + 38 + 5.8 * math.sin(k), -38 - 5.8 * math.cos(k)), Offset(m + 38 + 4.8 * math.sin(k), -38 - 4.8 * math.cos(k)), strich(Sender.tinte, 0.4));
    }
    // Fünf vor zehn.
    c
      ..drawLine(Offset(m + 38, -38), Offset(m + 38, -38) + Offset(math.sin(-61 / 57.3), -math.cos(-61 / 57.3)) * 3.2, strich(Sender.tinte, 0.9))
      ..drawLine(Offset(m + 38, -38), Offset(m + 38, -38) + Offset(math.sin(-30 / 57.3), -math.cos(-30 / 57.3)) * 4.9, strich(Sender.tinte, 0.6))
      ..save()
      ..translate(m - 2, -23)
      ..rotate(-0.05);
    const w = 24.0, h = 18.6;
    c
      ..drawRect(const Rect.fromLTRB(-w + 0.8, -h + 1, w + 0.8, h + 1), Paint()..color = const Color(0x55000000))
      ..drawRect(const Rect.fromLTRB(-w, -h, w, h), Paint()..color = const Color(0xFFE9E3D2))
      ..drawLine(const Offset(0, -h), const Offset(0, h), strich(const Color(0xFFCBC3AC), 0.5))
      ..drawRect(const Rect.fromLTRB(-w + 2.4, -h + 2, w - 2.4, -h + 6.4), Paint()..color = const Color(0xFF3A3A40))
      ..drawRect(const Rect.fromLTRB(-w + 2.4, -h + 7.4, w - 2.4, -h + 7.9), Paint()..color = const Color(0xFF3A3A40));
    for (var s = 0; s < 4; s++) {
      for (var z = 0; z < 13; z++) {
        final x = -w + 2.6 + 11.2 * s, y = -h + 10 + 2.0 * z;
        if (s == 3 && z < 7) continue;
        c.drawLine(Offset(x, y), Offset(x + 9.6 - (z % 5 == 4 ? 4 : 0), y), strich(const Color(0xFF9A9482), 0.5));
      }
    }
    // Das Kreuzworträtsel hat er schon gelöst.
    for (var i = 0; i < 36; i++) {
      final r = Rect.fromLTWH(11.4 + 1.7 * (i % 6), -h + 9.4 + 1.7 * (i ~/ 6), 1.6, 1.6);
      c.drawRect(r, Paint()..color = wuerfel(i + 3) > 0.7 ? const Color(0xFF3A3A40) : Colors.white);
    }
    // Deine Striche: fünf nebeneinander, der sechste quer darüber wäre falsch gezählt.
    for (var i = 0; i < n && i < 6; i++) {
      final x = -17.0 + 5.4 * i, bis = i == n - 1 ? zieht : 1.0;
      c.drawLine(Offset(x + 1, -6), Offset(x + 1 - 1.6 * bis, -6 + 16 * bis), strich(const Color(0xFF2F4F9A), 1.5));
    }
    // Die Hand mit dem Bleistift wartet beim nächsten Strich.
    final k = math.min(n, 6), sx = -17.0 + 5.4 * (n > 0 && zieht < 1 ? k - 1 : math.min(k, 5)), spitze = n > 0 && zieht < 1 ? Offset(sx + 1 - 1.6 * zieht, -6 + 16 * zieht) : Offset(sx + 1.4, -7.4 + (n >= 6 ? 20 : 0)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));
    c
      ..translate(spitze.dx, spitze.dy)
      ..drawLine(const Offset(12, 14), const Offset(40, 48), strich(mische(mantel, Colors.black, 0.1), 12))
      ..drawLine(const Offset(10.6, 12.4), const Offset(12.6, 14.8), strich(Sender.creme, 9))
      ..drawLine(const Offset(0.6, 0.8), const Offset(9.6, 0.4), strich(const Color(0xFFE0A04A), 1.7))
      ..drawPath(Path()..moveTo(0, 0)..lineTo(2.4, -0.4)..lineTo(2, 1.6)..close(), Paint()..color = const Color(0xFF2B2430))
      ..drawOval(const Rect.fromLTRB(4, 0.6, 14, 11), Paint()..color = haut);
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(5.4 + 0.6 * i, 3.4 + 2.2 * i), Offset(3.2 + 0.9 * i, 1.4 + 2.1 * i), strich(mische(haut, const Color(0xFF7A3A30), 0.1 + 0.06 * i), 2.1));
    }
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Zwölf Meter entfernt

  void _maleSchritte(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1 : 0.62), m = b.breit / 2, t = a.zeit, p = a.anteil(_schritte);
    Sender.studio(c, b, t, an: 0);
    c.drawRect(Rect.fromLTRB(-70, -b.hoch - 1, b.breit + 70, b.tief + 1), Paint()..color = const Color(0x880A1117));
    final sx = m - 36;
    c
      ..save()
      ..translate(sx, 2.4);
    AnkunftSendeschluss.klappstuhl(c, 1);
    _du.sitze(c, licht: 0.45, zeit: t, sitz: 10.2, nickt: -0.05, hand: Offset.lerp(const Offset(5.2, -13.4), const Offset(1.6, -23), sanft(p, 0, 0.12))!);
    c.restore();
    // Zwei Ohren, und beide zeigen in die falsche Richtung.
    for (var i = 0; i < 3; i++) {
      final h = (t * 0.4 + i / 3) % 1;
      c.drawArc(Rect.fromCircle(center: Offset(sx + 1, -23), radius: 5 + 9 * h), -0.6, 1.2, false, strich(Sender.glas.withValues(alpha: 0.7 * (1 - h) * sanft(p, 0.02, 0.15)), 0.6));
    }
    // Ein Streifen blankes Parkett, und darauf sechs Schritte, die niemand gehört hat.
    final l = m + 4, r = m + 44;
    c.drawPath(Path()..moveTo(l, 0.6)..lineTo(r, 0.6)..lineTo(r + 7, 9)..lineTo(l - 7, 9)..close(), Paint()..color = const Color(0xFF7A5436));
    for (var i = 0; i <= 8; i++) {
      c.drawLine(Offset(l + 5.0 * i, 0.6), Offset(l - 7 + 6.75 * i, 9), strich(const Color(0xFF5E3E28), 0.4));
    }
    for (var i = 0; i < 6; i++) {
      final an = sanft(p, 0.06 + 0.15 * i, 0.12 + 0.15 * i), o = Offset(l + 3.4 + 6.6 * i, i.isEven ? 3.6 : 6);
      if (an <= 0) continue;
      schein(c, o, 6, Sender.warm, 0.7 * an);
      c
        ..drawOval(Rect.fromCenter(center: o + const Offset(0.6, 0), width: 3, height: 1.4), Paint()..color = Sender.creme.withValues(alpha: an))
        ..drawOval(Rect.fromCenter(center: o + const Offset(-1.7, 0), width: 1.3, height: 1.1), Paint()..color = Sender.creme.withValues(alpha: an));
      final seit = (p - 0.06 - 0.15 * i) / 0.15;
      if (seit > 0 && seit < 1) c.drawOval(Rect.fromCenter(center: o, width: 5 + 12 * seit, height: 2 + 5 * seit), strich(Sender.warm.withValues(alpha: 1 - seit), 0.5));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Ein paar Dinge, die du gern hättest

  void _maleWuensche(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1), m = b.breit / 2, t = a.zeit, n = a.mal;
    Sender.flur(c, b, m, an: 0.55);
    _pforte(c, m, t);
    c
      ..save()
      ..translate(m - 2, 2);
    _du.sitze(c, licht: 0.95, zeit: t, sitz: 7, nickt: -0.2, hand: const Offset(1.2, -20.2), andere: const Offset(5.4, -13));
    c.restore();
    _tresen(c, m);
    // Drei Wolken. In der dritten steht ein Stapel Teller, der gar nicht da ist.
    final orte = weit ? const [Offset(-27, -36), Offset(0, -45), Offset(27, -36)] : const [Offset(-18, -42), Offset(2, -56), Offset(19, -42)];
    for (var i = 0; i < n && i < 3; i++) {
      final an = i == n - 1 ? Curves.easeOutBack.transform((a.seit / 0.4).clamp(0, 1)) : 1.0, o = Offset(m, 0) + orte[i] + Offset(0, 0.6 * math.sin(t * 1.4 + i * 2));
      for (var k = 1; k < 4; k++) {
        c.drawCircle(Offset.lerp(Offset(m - 1, -27), o, 0.14 + 0.15 * k)!, (0.5 + 0.35 * k) * an, Paint()..color = Sender.creme);
      }
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(an);
      for (final (dx, dy, r) in const [(-6.0, 1.0, 5.0), (0.0, -2.4, 6.4), (6.0, 0.6, 5.2), (0.0, 3.0, 5.4)]) {
        c.drawCircle(Offset(dx, dy), r, Paint()..color = Sender.creme);
      }
      switch (i) {
        case 0:
          c
            ..drawCircle(Offset.zero, 5.4, Paint()..color = const Color(0xFF55656F))
            ..drawCircle(Offset.zero, 3.4, Paint()..color = const Color(0xFF6A3A24))
            ..drawCircle(Offset.zero, 1.5, Paint()..color = Sender.creme);
          for (var k = 0; k < 3; k++) {
            final w = t * 1.6 + k * 2 * math.pi / 3;
            c.drawLine(Offset(math.cos(w), math.sin(w)) * 1.6, Offset(math.cos(w), math.sin(w)) * 5, strich(Sender.creme, 0.8));
          }
        case 1:
          Haus.tasse(c, const Offset(-0.6, 4), const Color(0xFFBFDCE4), dampf: 0.8, zeit: t, g: 1.4);
        default:
          for (var k = 0; k < 6; k++) {
            c.drawOval(Rect.fromCenter(center: Offset(0, 4 - 1.3 * k), width: 11, height: 2.4), strich(const Color(0xFF7C8E99), 0.5));
          }
          schreibe(c, '?', const Offset(0, -5), gross: 5.4, farbe: Sender.rot);
      }
      c.restore();
    }
    c.restore();
  }

  /// Die Pförtnerloge von innen: Schlüsselbrett, Gästebuch, ein Heizlüfter.
  static void _pforte(Canvas c, double m, double t) {
    c
      ..drawRect(Rect.fromLTRB(m - 32, -44, m - 12, -26), Paint()..color = const Color(0xFF6E442A))
      ..drawRect(Rect.fromLTRB(m - 31, -43, m - 13, -27), Paint()..color = const Color(0xFF8A5A38));
    for (var i = 0; i < 12; i++) {
      final o = Offset(m - 29 + 4.6 * (i % 4), -40.6 + 5.2 * (i ~/ 4));
      c.drawCircle(o, 0.5, Paint()..color = Sender.gelb);
      if (i != 6) {
        c
          ..drawCircle(o + const Offset(0, 1.6), 0.8, strich(const Color(0xFFC9CED6), 0.4))
          ..drawLine(o + const Offset(0, 2.4), o + const Offset(0, 4), strich(const Color(0xFFC9CED6), 0.5));
      }
    }
  }

  static void _tresen(Canvas c, double m) => c
    ..drawRect(Rect.fromLTRB(m + 4, -12.6, m + 26, -11), Paint()..color = const Color(0xFF9A6540))
    ..drawRect(Rect.fromLTRB(m + 5.4, -11, m + 24.6, 2), Paint()..color = const Color(0xFF6E442A))
    ..drawRect(Rect.fromLTRB(m + 7, -13.4, m + 15, -12.6), Paint()..color = const Color(0xFFE9E3D2))
    ..drawLine(Offset(m + 21, -12.6), Offset(m + 21, -18), strich(Sender.stahl, 0.7))
    ..drawPath(Path()..moveTo(m + 17, -17)..lineTo(m + 25, -17)..lineTo(m + 23, -20.6)..lineTo(m + 19, -20.6)..close(), Paint()..color = const Color(0xFF2F6A5A));

  // ------------------------------------------------------------------ Vermutlich unwichtig

  void _maleTeller(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.25 : 1), m = b.breit / 2 + (weit ? 6 : 4), t = a.zeit, p = a.anteil(_teller), f = a.fertigHer(_teller);
    Sender.flur(c, b, m, an: 0.8);
    // Der Geschirrschrank der Kantine. Für jeden Teller ein Platz, und die obersten zwei Reihen sind leer.
    final r = Rect.fromLTRB(m - 17, -45, m + 17, 1);
    c
      ..drawRect(r.inflate(1.2), Paint()..color = const Color(0xFF6E442A))
      ..drawRect(r, Paint()..color = const Color(0xFF3A241A));
    if (p > 0.02) schein(c, Offset(m, -32), 26, Sender.warm, 0.5 * p);
    for (var z = 0; z < 4; z++) {
      final y = -34.6 + 11.2 * z;
      c.drawRect(Rect.fromLTRB(r.left, y, r.right, y + 1), Paint()..color = const Color(0xFF9A6540));
      for (var i = 0; i < 6; i++) {
        final o = Offset(r.left + 3.4 + 5.45 * i, y - 4.4);
        if (z < 2) {
          c.drawOval(Rect.fromCenter(center: o, width: 4.4, height: 8), strich(Sender.creme.withValues(alpha: 0.16 + 0.5 * stoss((f - 0.12 * (i + 6 * z)), 0.6)), 0.35));
        } else {
          c
            ..drawOval(Rect.fromCenter(center: o, width: 4.4, height: 8), Paint()..color = Sender.creme)
            ..drawOval(Rect.fromCenter(center: o, width: 2.8, height: 5.4), strich(const Color(0xFF6FA0A2), 0.4));
        }
      }
    }
    // Die Türen gehen zur Seite auf.
    for (final s in const [-1.0, 1.0]) {
      final w = 17 * (1 - 0.86 * p), x = m + s * 17;
      c
        ..drawPath(Path()..moveTo(x, r.top)..lineTo(x - s * w, r.top - 1.6 * p)..lineTo(x - s * w, r.bottom + 1.8 * p)..lineTo(x, r.bottom)..close(), Paint()..color = mische(const Color(0xFF8A5A38), Colors.black, 0.2 * p))
        ..drawCircle(Offset(x - s * w * 0.88, -21), 0.8, Paint()..color = Sender.gelb);
      if (p < 0.6) c.drawRect(Rect.fromLTRB(math.min(x - s * 2.4, x - s * (w - 3)), -41, math.max(x - s * 2.4, x - s * (w - 3)), -4), strich(const Color(0xFF6E442A), 0.7));
    }
    c
      ..save()
      ..translate(m - (weit ? 31 : 25), 2.4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: -0.12 - 0.05 * p, hand: Offset.lerp(const Offset(3, -12), const Offset(1.4, -21), sanft(f, 0.4, 1)), andere: const Offset(2, -12));
    c
      ..restore()
      ..restore();
  }
}
