import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'garten.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'schokolade.dart';
import 'stand.dart';
import 'villa.dart';

/// Zartbitter 1908, sieben Uhr früh: sechzig kleine Hände an einer warmen Wand, zwei Schutzleute in Socken und ein Platz,
/// an dem jemand noch vorlesen wollte.
class AnkunftWieSchmecktSie extends Ankunftsbild {
  AnkunftWieSchmecktSie(super.look);

  static const _socken = 1, _platz = 2;

  @override
  List<String> get atmo => const ['atmo_schokofrueh', 'atmo_schokotag', 'atmo_schokotag'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb8_zaehlen, Icons.back_hand_outlined, dauer: 7, ab: 1.4, klang: (n) {
      Klang.instanz.spiele('hand_teig', varianten: 3, laut: 0.18, tonhoehe: 1.3 + 0.02 * n);
      if (n == 6 || n == 13) Klang.instanz.spiele('eigen_kicher', varianten: 2, laut: 0.25, tonhoehe: 1.6);
      if (n == 20) Klang.instanz.spiele('tisch_lineal', varianten: 1, laut: 0.35);
    })),
    Augenblick(zeile: _socken, nach: 2.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb8_nachschenken, Icons.coffee_maker_outlined, mal: 2, ab: 2.4, pause: 1.2, klang: (n) {
      Klang.instanz.spiele('butler_tee', varianten: 2, laut: 0.5);
      Klang.instanz.spiele('eigen_seufzt', varianten: 2, laut: 0.3, tonhoehe: 0.8, nach: const Duration(milliseconds: 1100));
    })),
    Augenblick(zeile: _platz, nach: 4.4, tat: Tat.halten((l) => l.ankunft_zb8_licht, Icons.local_fire_department_outlined, dauer: 5, ab: 1.4, klang: (n) {
      if (n == 1) Klang.instanz.spiele('streichholz', varianten: 1, laut: 0.4);
      if (n % 5 == 0) Klang.instanz.spiele('taste_spieluhr_${const [63, 69, 75, 81][n ~/ 5 - 1]}', varianten: 1, laut: 0.4);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static final _kinder = [Mensch('#C8483A', '#f1cfb4', '#8a5a34', breit: 0.76, hoch: 0.6, schal: true), Mensch('#3F6A9A', '#e2b594', '#2a1c14', kopf: 'cap', breit: 0.74, hoch: 0.64), Mensch('#C9962F', '#f3d0bb', '#c98a3e', kleid: true, breit: 0.72, hoch: 0.56), Mensch('#4F7F4A', '#efc4a6', '#6b4226', breit: 0.76, hoch: 0.62, schal: true)];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _socken:
        _maleSocken(c, b, a);
      case _platz:
        _malePlatz(c, b, a);
      default:
        _maleHaende(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Sechzig kleine Hände

  static void _hand(Canvas c, Offset o, double g, double winkel, Color f, {bool links = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(links ? -g : g, g)
      ..drawOval(const Rect.fromLTRB(-1.2, -1.2, 1.2, 1.4), Paint()..color = f);
    for (final (x, y) in const [(-1.1, -2.4), (-0.35, -2.9), (0.45, -2.8), (1.15, -2.2)]) {
      c.drawLine(Offset(x * 0.7, -0.6), Offset(x, y), strich(f, 0.62));
    }
    c
      ..drawLine(const Offset(0.9, 0.4), const Offset(2.1, -0.5), strich(f, 0.66))
      ..restore();
  }

  void _maleHaende(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0), zahl = (60 * p + 0.01).floor();
    Schoko.flur(c, b, m, t, an: 1, hoch: 9);
    // Die Abdrücke kommen in der Reihenfolge, in der die Kinder drangekommen sind: von unten nach oben und durcheinander.
    final l = weit ? m - 26 : 5.0, breite = weit ? 78.0 : 52.0, spalten = weit ? 15 : 10, reihen = 60 ~/ spalten, unten = -13.0, hoehe = weit ? 21.0 : 34.0;
    schein(c, Offset(l + breite / 2, unten - hoehe / 2), 50, const Color(0xFFFFE6B0), 0.4 + 0.2 * p);
    for (var i = 0; i < zahl; i++) {
      final k = (i * 37) % 60, s = k % spalten, r = k ~/ spalten, frisch = p < 1 ? 1 - sanft((60 * p - i) / 5, 0, 1) : 0.0;
      final o = Offset(l + breite * (s + 0.5) / spalten + 1.6 * (wuerfel(i) - 0.5), unten - 1 - hoehe * (r + 0.4) / reihen + 2.4 * (wuerfel(i + 60) - 0.5));
      _hand(c, o, (0.86 + 0.3 * wuerfel(i + 7)) * (1 + 0.5 * frisch), 0.7 * (wuerfel(i + 30) - 0.5), const [Schoko.kakao, Schoko.milch, Schoko.dunkel, Color(0xFF94583A)][i % 4], links: i.isOdd);
    }
    // Vier von sechzig Kindern sind noch da. Dann geht die Tür, und es sind keine mehr da.
    if (p < 1) {
      for (var i = 0; i < 4; i++) {
        final an = 1 - sanft(p, 0.62 + 0.08 * i, 0.8 + 0.05 * i), kx = l + 6 + (breite - 14) * i / 3 + (weit ? 70 : 60) * (1 - an), rennt = an < 1, reckt = stoss((t * 1.2 + i * 0.4) % 1.4, 0.6);
        if (kx < b.breit + 12) {
          _kinder[i].male(c, Offset(kx, 6 - (rennt ? 0 : 2 * reckt)), zeit: t + i, weg: t * 26, tempo: rennt ? 1 : 0, hand: rennt ? null : Offset(4, -22 - 4 * reckt), andere: rennt ? null : const Offset(5, -18), nickt: rennt ? 0 : -0.24);
        }
      }
    }
    // Eugenie misst nach. Sie hat etwas beschlossen.
    final ex = weit ? m - 42 : 13.0, kommt = weit ? 1.0 : sanft(p, 0.8, 1), z = f >= 0 ? sanft(f, 0.2, 0.5) : 0.0;
    if (kommt > 0) {
      Schoko.eugenie.male(c, Offset(ex - 24 * (1 - kommt), 6), zeit: t, weg: 24 * kommt, tempo: kommt < 1 ? 0.7 : 0, nickt: 0.06 * math.sin(t) - 0.05, hand: Offset.lerp(const Offset(4, -13), const Offset(7, -17), z), inDerHand: (c) => c
        ..save()
        ..rotate(-0.5 - 0.7 * z)
        ..drawRect(const Rect.fromLTRB(-3, -0.6, 13, 0.7), Paint()..color = const Color(0xFFD9A868))
        ..drawRect(const Rect.fromLTRB(-3, 0.3, 13, 0.7), Paint()..color = const Color(0xFFB07A3E))
        ..restore(), amKopf: Schoko.brille);
    }
    // Der Zähler steht auf einem Schild, damit Ordnung ist.
    if (p > 0.02) {
      final o = weit ? Offset(m - 42, -43) : Offset(m, -56);
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 15, height: 9), const Radius.circular(1)), Paint()..color = Schoko.tinte)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 13.6, height: 7.6), const Radius.circular(0.7)), Paint()..color = Schoko.creme);
      schreibe(c, '$zahl', o, gross: 6 + (zahl == 60 ? 1.2 : 0), farbe: zahl == 60 ? Schoko.rot : Schoko.tinte, stil: Schoko.titel);
    }
    if (f >= 0) blase(c, Offset(ex + 3, -27), this.l.ankunft_zb8_bleiben, sanft(f, 0.6, 0.9), gross: 4);
    c.restore();
  }

  // ------------------------------------------------------------------ Eine zweite Tasse

  /// Ein Fuß in Strickstrumpf, die Ferse in [o], die Zehen nach links. [hebt] lässt sie wippen.
  static void _socke(Canvas c, Offset o, Color f, double hebt, {bool loch = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(hebt)
      ..drawPath(Path()..moveTo(-3, -7.6)..lineTo(0.7, -7.6)..lineTo(1, -1.4)..quadraticBezierTo(1.1, 0, -0.4, 0)..lineTo(-6, 0)..quadraticBezierTo(-8.4, -0.2, -7.8, -2)..quadraticBezierTo(-7, -3.4, -3.3, -3.6)..close(), Paint()..color = f)
      ..drawLine(const Offset(-3, -7), const Offset(0.7, -7), strich(Schoko.creme, 0.9))
      ..drawLine(const Offset(-3.1, -5.4), const Offset(0.8, -5.4), strich(Schoko.creme, 0.5))
      ..drawLine(const Offset(-5.9, -0.2), const Offset(-6.2, -3), strich(Schoko.creme, 0.5));
    if (loch) c.drawCircle(const Offset(-7.2, -1.5), 0.9, Paint()..color = const Color(0xFFE8B89A));
    c.restore();
  }

  void _maleSocken(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.34 : 1.06), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, z = a.her(_socken);
    Schoko.flur(c, b, m, t, an: 1);
    final gx = m + (weit ? 8 : 6), kx = gx + (weit ? 20 : 16);
    // Die Bank, darunter zwei Paar Stiefel in Reih und Glied, denn Dienst ist Dienst.
    c
      ..drawRect(Rect.fromLTRB(gx - 11, -15, kx + 11, -13), Paint()..color = const Color(0xFFA8683E))
      ..drawRect(Rect.fromLTRB(gx - 11, -11.6, kx + 11, -9.6), Paint()..color = const Color(0xFFA8683E))
      ..drawRect(Rect.fromLTRB(gx - 11, -3.4, kx + 11, -1.6), Paint()..color = const Color(0xFFC98A58));
    for (final x in [gx - 10.0, kx + 8.6]) {
      c.drawRect(Rect.fromLTRB(x, -15, x + 1.6, 4), Paint()..color = const Color(0xFF7A4A30));
    }
    for (final x in [gx + 2.0, gx + 5.4, kx + 1.0, kx + 4.4]) {
      c
        ..drawPath(Path()..moveTo(x - 1.6, 4)..lineTo(x - 1.6, -1)..lineTo(x + 1.2, -1)..lineTo(x + 1.4, 1.8)..quadraticBezierTo(x + 4, 1.8, x + 4, 4)..close(), Paint()..color = const Color(0xFF1C1A24))
        ..drawPath(Path()..moveTo(x + 1.6, 2.4)..quadraticBezierTo(x + 3, 2.4, x + 3.4, 3), strich(const Color(0x88FFFFFF), 0.35));
    }
    // Zwei Schutzleute, zwei Tassen. Sie haben es nicht eilig.
    double voll(int k) => n >= k ? (n == k ? sanft(da, 0.3, 1) : 1.0) : 0.35;
    double selig(int k) => n == k ? sanft(da, 0.9, 1.3) : (n > k ? 1.0 : 0.0);
    for (final (x, wer, k, tasse, socke) in [(gx, Schoko.schutzGross, 1, const Color(0xFFE0A93A), const Color(0xFF7A3E3A)), (kx, Schoko.schutzKlein, 2, const Color(0xFF6FA3B8), const Color(0xFF3F7A6A))]) {
      final gluecklich = selig(k), wackelt = 0.3 * math.sin(t * (gluecklich > 0 ? 7 : 2.4) + k), hin = n == k && da < 1.1 ? 1.0 - sanft(da, 0.95, 1.1) : 0.0;
      wer.sitze(c, Offset(x, 4), zeit: t + k, links: true, sitz: 7.4, nickt: 0.06 * math.sin(t * 1.2 + k) - 0.1 * gluecklich, augenZu: gluecklich > 0.4, hand: Offset(6.2 + 1.2 * hin, -14.6 - 0.6 * gluecklich), andere: const Offset(5.4, -13.6), inDerHand: (c) => Haus.tasse(c, const Offset(0.8, 1.6), tasse, dampf: voll(k), zeit: t, g: 1.45));
      _socke(c, Offset(x - 2.2, 4.1), mische(socke, Colors.black, 0.18), math.max(0, -wackelt));
      _socke(c, Offset(x - 3.4, 4.3), socke, math.max(0, wackelt) + 0.12 * gluecklich, loch: k == 2);
    }
    // Du gehst mit der Kanne herum.
    final x = m - (weit ? 25 : 19) + (n >= 2 ? (weit ? 13 : 9) * sanft(da, 0, 0.3) : 0), giesst = n > 0 ? sanft(da, 0.15, 0.35) * (1 - sanft(da, 0.95, 1.2)) : 0.0;
    c
      ..save()
      ..translate(x, 6);
    _du.male(c, weg: n >= 2 ? 10 * sanft(da, 0, 0.3) : 0, tempo: n == 2 && da < 0.3 ? 0.7 : 0, licht: 1, zeit: t, beugt: 0.08 * giesst, hand: Offset(7.4, -15 - 4 * giesst), inDerHand: (c) {
      c
        ..save()
        ..rotate(0.75 * giesst)
        ..drawPath(Path()..moveTo(-1, 1)..lineTo(0.4, -7)..lineTo(6.4, -7)..lineTo(8, 1)..quadraticBezierTo(3.4, 2.4, -1, 1)..close(), Paint()..color = const Color(0xFFF4F0E8))
        ..drawPath(Path()..moveTo(7, -2.6)..quadraticBezierTo(9.4, -3.6, 10.4, -7)..lineTo(11.4, -6.4)..quadraticBezierTo(10.4, -1.6, 7.4, -0.4)..close(), Paint()..color = const Color(0xFFF4F0E8))
        ..drawArc(const Rect.fromLTRB(-4, -6.4, 1, -0.6), 1.2, 3.8, false, strich(const Color(0xFFF4F0E8), 1))
        ..drawOval(const Rect.fromLTRB(0.4, -8, 6.4, -6.2), Paint()..color = const Color(0xFFD9CBB0))
        ..drawCircle(const Offset(3.4, -8.4), 0.8, Paint()..color = Schoko.rot)
        ..drawLine(const Offset(0, -2.4), const Offset(7.2, -2.4), strich(const Color(0xFF6FA3B8), 0.7))
        ..restore();
    });
    c.restore();
    if (giesst > 0.5) {
      final von = Offset(x + 16, -11.4), bis = Offset((n == 1 ? gx : kx) - 8.4, -11);
      c.drawPath(Path()..moveTo(von.dx, von.dy - 1)..quadraticBezierTo((von.dx + bis.dx) / 2, von.dy - 2, bis.dx, bis.dy), strich(Schoko.kakao, 1.1));
    }
    // Der Kleine fragt. Sehr leise.
    if (n < 2) blase(c, Offset(kx - 3, -23), l.ankunft_zb8_nocheine, sanft(z, 1, 1.4), gross: 2.6, links: true);
    c.restore();
  }

  // ------------------------------------------------------------------ Er ist nur ein bisschen spät dran

  void _malePlatz(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.16 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_platz), f = a.fertigHer(_platz), hell = 0.3 + 0.6 * p;
    Schoko.saal(c, b, m, an: hell);
    // Draußen wird es blau. Ein Fenster, zwei Streifen Schnee.
    final fx = weit ? m - 46 : 14.0, fy = weit ? -44.0 : -60.0;
    final r = Rect.fromLTWH(fx - 9, fy, 18, 24);
    c.drawRect(r.inflate(1.4), Paint()..color = mische(const Color(0xFF2A1C20), Schoko.creme, hell));
    verlauf(c, r, const [Color(0xFF3B5688), Color(0xFF9AA6C6)]);
    c
      ..drawLine(r.topCenter, r.bottomCenter, strich(mische(const Color(0xFF2A1C20), Schoko.creme, hell), 0.9))
      ..drawLine(r.centerLeft, r.centerRight, strich(mische(const Color(0xFF2A1C20), Schoko.creme, hell), 0.9))
      ..drawPath(Path()..moveTo(r.left, r.bottom)..quadraticBezierTo(r.center.dx, r.bottom - 4, r.right, r.bottom - 1)..lineTo(r.right, r.bottom)..close(), Paint()..color = Schoko.flocke);
    // Ganz rechts sein Stuhl, mit der höchsten Lehne. Er ist zurückgeschoben, als käme gleich jemand wieder.
    final sx = m + (weit ? 47 : 17), rot = mische(const Color(0xFF1C1626), const Color(0xFFB23A44), hell);
    schein(c, Offset(sx, -22), 30, const Color(0xFFFFD489), 0.6 * sanft(p, 0.7, 1));
    c
      ..drawRRect(RRect.fromLTRBR(sx + 4, -36, sx + 9, 0, const Radius.circular(2)), Paint()..color = mische(const Color(0xFF1C1626), const Color(0xFF8A5C44), hell))
      ..drawRRect(RRect.fromLTRBR(sx + 3, -33, sx + 6.4, -9, const Radius.circular(1.6)), Paint()..color = rot)
      ..drawRRect(RRect.fromLTRBR(sx - 9, -9, sx + 8, -5.6, const Radius.circular(1.4)), Paint()..color = rot)
      ..drawCircle(Offset(sx + 6.5, -37.4), 1.7, Paint()..color = Schoko.messing)
      ..drawRect(Rect.fromLTRB(sx - 8, -5.6, sx - 6.2, 5), Paint()..color = mische(const Color(0xFF1C1626), const Color(0xFF8A5C44), hell))
      ..drawRect(Rect.fromLTRB(sx + 6, -5.6, sx + 8, 5), Paint()..color = mische(const Color(0xFF1C1626), const Color(0xFF8A5C44), hell));
    // Wer hier saß, ist einen Augenblick lang aus Licht.
    final da = f >= 0 ? sanft(f, 0.4, 1.4) : 0.0;
    if (da > 0) {
      c.saveLayer(Rect.fromLTRB(sx - 24, -44, sx + 24, 10), Paint()
        ..color = Colors.white.withValues(alpha: 0.5 * da)
        ..colorFilter = const ColorFilter.mode(Color(0xFFFFE2A8), BlendMode.srcATop));
      Schoko.ferdinand.sitze(c, Offset(sx, 5), zeit: t, links: true, sitz: 9, nickt: 0.05 * math.sin(t * 1.4), hand: Offset(5.4, -19 + 0.6 * math.sin(t * 2)), andere: const Offset(6.4, -13.4), amKopf: Schoko.backenbart);
      c.restore();
    }
    final l0 = weit ? -10.0 : -6.0, r0 = sx - (weit ? 6 : 7);
    Schoko.tafel(c, l0, r0, y: -10, boden: 7);
    if (hell < 0.9) c.drawRect(Rect.fromLTRB(l0, -10.4, r0, 7), Paint()..color = const Color(0xFF1C1626).withValues(alpha: 0.6 * (1 - hell)));
    // Alles steht noch da: Teller, Gläser mit Milch, Etageren. Und Kerzen, die du eine nach der anderen anzündest.
    final kerzen = weit ? 6 : 3, abst = (r0 - (weit ? 22 : 4) - 4) / kerzen;
    for (var i = 0; i < kerzen; i++) {
      final x = (weit ? 22 : 4) + abst * (i + 0.5), an = sanft(p, i / kerzen * 0.9, i / kerzen * 0.9 + 0.12);
      if (an > 0) schein(c, Offset(x, -21), 17, const Color(0xFFFFC766), 0.6 * an);
      c
        ..drawRect(Rect.fromLTRB(x - 1.8, -11.2, x + 1.8, -10), Paint()..color = Schoko.messing)
        ..drawRect(Rect.fromLTRB(x - 0.8, -18, x + 0.8, -11.2), Paint()..color = mische(const Color(0xFF6A6478), Schoko.creme, math.max(hell, an)));
      if (an > 0) {
        c
          ..drawOval(Rect.fromCenter(center: Offset(x, -20), width: 1.7 * an, height: (3.4 + 0.3 * math.sin(t * 9 + i)) * an), Paint()..color = const Color(0xFFFFB84A))
          ..drawOval(Rect.fromCenter(center: Offset(x, -19.6), width: 0.8 * an, height: 1.8 * an), Paint()..color = const Color(0xFFFFF6D0));
      }
      final tx = x + abst * 0.45;
      if (tx < r0 - 6) {
        c
          ..drawOval(Rect.fromCenter(center: Offset(tx, -10.4), width: 6, height: 1.5), Paint()..color = mische(const Color(0xFF6A6478), Colors.white, hell))
          ..drawCircle(Offset(tx - 1, -11.2), 0.9, Paint()..color = Schoko.kakao)
          ..drawCircle(Offset(tx + 1.2, -11.1), 0.8, Paint()..color = Schoko.milch);
      }
    }
    // An seinem Platz liegt nur seine Serviette, und daneben ist genug Raum für ein Buch.
    c.drawPath(Path()..moveTo(r0 - 5.4, -10.4)..lineTo(r0 - 3.2, -15)..lineTo(r0 - 1, -10.4)..close(), Paint()..color = mische(const Color(0xFF6A6478), Colors.white, hell));
    final x = weit ? m - 62 + 0.0 : 9.0;
    if (weit) {
      final geht = 34 * p;
      c
        ..save()
        ..translate(x + geht, 8);
      _du.male(c, weg: geht, tempo: p > 0 && f < 0 ? 0.35 : 0, licht: 0.6 + 0.4 * hell, zeit: t, nickt: f >= 0 ? 0.1 * sanft(f, 1, 1.6) : 0, hand: Offset.lerp(const Offset(7, -19), const Offset(1, -10.6), f >= 0 ? sanft(f, 0.2, 0.6) : 0), hutDafuer: f > 1 ? (_) {} : null);
      c.restore();
    }
    if (f >= 0) blase(c, Offset(sx - 5, weit ? -29 : -28), zweizeilig(Garten.zitate(saetze[_platz]).firstOrNull ?? ''), sanft(f, 1.2, 1.6), gross: weit ? 3.8 : 3.3, links: true);
    c.restore();
  }
}
