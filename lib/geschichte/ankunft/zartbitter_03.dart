import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'schokolade.dart';
import 'stand.dart';
import 'villa.dart';
import 'winter.dart';

/// Zartbitter 1908, halb eins: Tassen im Takt, ein Gespräch durchs Schlüsselloch, ein Schlüssel wie ein Mandelsplitter und
/// ein Igel, vor dem man den Hut zieht.
class AnkunftQuitte extends Ankunftsbild {
  AnkunftQuitte(super.look);

  static const _loch = 1, _splitter = 2, _igel = 3;

  @override
  List<String> get atmo => const ['atmo_schokonacht', 'atmo_schnee', 'atmo_schokonacht', 'atmo_schokonacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb3_tassen, Icons.coffee_rounded, mal: 4, ab: 1, pause: 0.8, klang: (n) {
      Klang.instanz.spiele('regung_geschirr', varianten: 2, laut: 0.5, tonhoehe: 0.94 + 0.05 * n);
      Klang.instanz.spiele('ding_tasse', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 330));
    })),
    Augenblick(zeile: _loch, nach: 1.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb3_plaudern, Icons.key_rounded, mal: 3, ab: 1.2, pause: 1, klang: (n) {
      Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.3, tonhoehe: 0.85);
      Klang.instanz.spiele('eigen_kicher', varianten: 2, laut: 0.35, tonhoehe: 0.8, nach: const Duration(milliseconds: 700));
    })),
    Augenblick(zeile: _splitter, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb3_licht, Icons.light_mode_outlined, dauer: 3.4, ab: 0.8, klang: (n) {
      if (n == 4) Klang.instanz.spiele('eigen_schluessel', varianten: 2, laut: 0.35, tonhoehe: 1.5);
      if (n == 14) Klang.instanz.spiele('regung_glas', varianten: 2, laut: 0.4, tonhoehe: 1.4);
    })),
    Augenblick(zeile: _igel, nach: 3, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb3_weitergehen, Icons.meeting_room_outlined, dauer: 5.4, ab: 0.6, klang: (n) {
      if (n.isOdd) Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.5);
      if (n == 20) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 350));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _loch:
        _maleLoch(c, b, a);
      case _splitter:
        _maleSplitter(c, b, a);
      case _igel:
        _maleTueren(c, b, a);
      default:
        _maleTassen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Ab und gleich wieder hoch

  static final _runde = <(Mensch, Color, void Function(Canvas)?)>[
    (Schoko.philippa, Schoko.rot, null),
    (Schoko.florentin, const Color(0xFFE0A93A), Schoko.zwirbel),
    (Schoko.finchen, const Color(0xFF7FB069), Schoko.zoepfe),
    (Schoko.valentin, const Color(0xFFC58A3C), null),
    (Schoko.eugenie, const Color(0xFF8C6BC8), Schoko.brille),
    (Schoko.kaspar, const Color(0xFF6C8096), null),
    (Schoko.rosalie, const Color(0xFFD45C86), null),
  ];

  void _maleTassen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Schoko.saal(c, b, m, an: 0.9);
    final ux = m + (weit ? 0 : 0), schlag = n > 0 ? stoss(da, 0.5) : 0.0;
    Schoko.uhr(c, Offset(ux, weit ? -43 : -50), weit ? 5 : 6, 0.5 + 0.004 * t);
    for (final v in const [-1.0, 1.0]) {
      final lx = m + v * (weit ? 40 : 21), ly = weit ? -40.0 : -47.0;
      schein(c, Offset(lx, ly), 20, const Color(0xFFFFD489), 0.55);
      c
        ..drawPath(Path()..moveTo(lx - 5, ly)..quadraticBezierTo(lx, ly + 6, lx + 5, ly), strich(Schoko.messing, 0.8))
        ..drawLine(Offset(lx, ly + 3), Offset(lx, ly + 7), strich(Schoko.messing, 0.9));
      for (final d in const [-5.0, 0.0, 5.0]) {
        c
          ..drawRect(Rect.fromLTRB(lx + d - 0.7, ly - 3.4 + (d == 0 ? 3 : 0), lx + d + 0.7, ly + (d == 0 ? 3 : 0)), Paint()..color = Schoko.creme)
          ..drawOval(Rect.fromCenter(center: Offset(lx + d, ly - 4.8 + (d == 0 ? 3 : 0)), width: 1.2, height: 2.4 + 0.3 * math.sin(t * 8 + d)), Paint()..color = const Color(0xFFFFF0B0));
      }
    }
    // Sieben Leute, sieben Tassen. Am Handy sitzen vier davon im Bild.
    final wer = weit ? _runde : _runde.sublist(1, 5), abst = weit ? 17.4 : 14.6, x0 = m - abst * (wer.length - 1) / 2;
    for (var i = 0; i < wer.length; i++) {
      final (mensch, f, kopf) = wer[i];
      final x = x0 + i * abst, links = i >= wer.length / 2;
      // Jede Tasse kommt an und fährt gleich wieder los, eine nach der anderen.
      final q = n == 0 ? 1.0 : (da - 0.05 * i).clamp(0.0, 0.9) / 0.9, tief = q < 0.35 ? sanft(q, 0, 0.3) : 1 - sanft(q, 0.42, 0.8), hy = -19.4 + 5.6 * tief + 0.3 * math.sin(t * 1.3 + i * 2);
      mensch.sitze(
        c,
        Offset(x, 4),
        zeit: t + i,
        links: links,
        sitz: 7.4,
        nickt: 0.1 * tief + 0.03 * math.sin(t * 1.1 + i),
        hand: Offset((links ? 6 : 6.4) / mensch.breit, hy / mensch.hoch),
        andere: Offset(3.6 / mensch.breit, -13.8 / mensch.hoch),
        amKopf: kopf,
        inDerHand: (c) => Haus.tasse(c, const Offset(1.2, 1.6), f, dampf: 1, zeit: t + i, g: 1.15),
      );
    }
    Schoko.tafel(c, weit ? m - 70 : -4, weit ? m + 70 : b.breit + 4, y: -9.6, boden: 7);
    for (var i = 0; i < wer.length; i++) {
      final x = x0 + i * abst + (i >= wer.length / 2 ? -7.4 : 7.4);
      c
        ..drawOval(Rect.fromCenter(center: Offset(x, -9.8), width: 5.4, height: 1.4), Paint()..color = Colors.white)
        ..drawOval(Rect.fromCenter(center: Offset(x, -9.9), width: 3, height: 0.7), Paint()..color = const Color(0xFFE3D6C0));
      final klirrt = n == 0 ? 0.0 : (da - 0.05 * i - 0.28);
      if (klirrt > 0 && klirrt < 0.35) {
        for (final v in const [-1.0, 0.0, 1.0]) {
          c.drawLine(Offset(x + v * 3, -12), Offset(x + v * (4 + 5 * klirrt), -13.6 - 5 * klirrt), strich(const Color(0xFFFFF0C0).withValues(alpha: 1 - klirrt / 0.35), 0.5));
        }
      }
    }
    // Etageren mit dem, was vom Abend übrig ist.
    for (final d in weit ? const [-34.0, 0.0, 34.0] : const [0.0]) {
      c
        ..drawLine(Offset(m + d, -10), Offset(m + d, -17 - 0.3 * schlag), strich(Schoko.messing, 0.6))
        ..drawOval(Rect.fromCenter(center: Offset(m + d, -11), width: 9, height: 1.8), Paint()..color = Colors.white)
        ..drawOval(Rect.fromCenter(center: Offset(m + d, -15), width: 6, height: 1.4), Paint()..color = Colors.white);
      for (var i = 0; i < 5; i++) {
        c.drawOval(Rect.fromCenter(center: Offset(m + d + (i < 3 ? (i - 1) * 2.4 : (i - 3.5) * 2.4), i < 3 ? -12 : -15.9), width: 1.9, height: 1.5), Paint()..color = const [Schoko.kakao, Schoko.milch, Schoko.dunkel][i % 3]);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Durch das Schlüsselloch

  void _maleLoch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.06), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, tx = m - (weit ? 8 : 5);
    Winter.himmel(c, b);
    Winter.zeile(c, b, 6, hoch: 26, saat: 5, licht: 0.35);
    Winter.boden(c, b, 3);
    if (weit) Winter.laterne(c, Offset(m + 52, 3), zeit: t);
    // Das Tor im Schnitt: links drinnen, rechts draußen, dazwischen Holz und ein Loch.
    c
      ..drawRect(Rect.fromLTRB(-60, -13, tx - 4, 2), Paint()..color = const Color(0xFF4A3040))
      ..drawRRect(RRect.fromLTRBR(-60, -15, tx - 3, -12.4, const Radius.circular(1.2)), Paint()..color = Winter.weiss);
    schein(c, Offset(tx - 14, -14), 26, const Color(0xFFFFC766), 0.6);
    c
      ..drawRect(Rect.fromLTRB(tx - 4, -36, tx + 4, 3), Paint()..color = const Color(0xFF5E3A2C))
      ..drawRect(Rect.fromLTRB(tx - 4, -36, tx - 2.8, 3), Paint()..color = const Color(0xFF7E5038));
    for (var y = -30.0; y < 2; y += 8) {
      c.drawRect(Rect.fromLTRB(tx - 4.6, y, tx + 4.6, y + 1.8), Paint()..color = Schoko.eisen);
    }
    c
      ..drawRRect(RRect.fromLTRBR(tx - 6, -38.4, tx + 6, -35, const Radius.circular(1.4)), Paint()..color = Winter.weiss)
      ..drawRect(Rect.fromLTRB(tx - 4.2, -18.6, tx + 4.2, -15.6), Paint()..color = const Color(0xFFFFD489))
      ..drawRRect(RRect.fromLTRBR(tx - 5, -20.6, tx - 3.6, -13.6, const Radius.circular(0.6)), Paint()..color = Schoko.messing)
      ..drawRRect(RRect.fromLTRBR(tx + 3.6, -20.6, tx + 5, -13.6, const Radius.circular(0.6)), Paint()..color = Schoko.messing);
    // Balduin bückt sich und erzählt.
    final redet = n > 0 && da < 0.9 ? 0.5 * math.sin(da * 16) : 0.0;
    Schoko.balduin.male(c, Offset(tx - 14, 4), zeit: t, beugt: 0.3, nickt: -0.12 + 0.07 * redet, hand: const Offset(5.4, -15.4), andere: const Offset(6.4, -13), amKopf: Schoko.bart, licht: 0.95);
    c
      ..save()
      ..translate(tx - 25, -8.8);
    Schoko.laterne(c, t: t, g: 1.2);
    c.restore();
    // Draußen hört der Kleine mit einem Ohr am Tor, und der Große stampft sich warm.
    final lacht = n > 0 ? stoss(da - 0.7, 0.8) : 0.0, wackelt = lacht > 0 ? 0.06 * math.sin(t * 26) * lacht : 0.0;
    void rot(Canvas c) => c.drawCircle(const Offset(2.9, 0.5), 0.75, Paint()..color = const Color(0xFFE07A6A));
    Schoko.schutzKlein.male(c, Offset(tx + 13, 4), zeit: t, links: true, beugt: 0.22, nickt: 0.05 + wackelt, hand: const Offset(6, -17.6), andere: const Offset(2, -12), amKopf: rot, licht: 0.8);
    final stampft = (t * 1.6) % 1 < 0.5 ? 0.6 * math.sin(((t * 1.6) % 1) * 2 * math.pi) : 0.0;
    Schoko.schutzGross.male(c, Offset(tx + (weit ? 30 : 25), 4 - stampft), zeit: t, links: true, beugt: 0.05, nickt: wackelt, hand: const Offset(3.4, -16.4), andere: const Offset(4.4, -15.6), amKopf: rot, licht: 0.8);
    for (final (x, y, s) in [(tx + 7.4, -20.0, 0.0), (tx + (weit ? 24 : 19), -26.0, 0.6)]) {
      final q = (t * 0.4 + s) % 1;
      c.drawCircle(Offset(x - 4 * q, y - 3 * q), 1 + 1.6 * q, Paint()..color = Colors.white.withValues(alpha: 0.35 * (1 - q)));
    }
    // Was durch das Loch passt, geht draußen auf.
    if (n > 0) {
      final q = sanft(da, 0, 0.5), o = Offset.lerp(Offset(tx + 2, -17), Offset(tx + (weit ? 15 : 12), weit ? -36 : -45), Curves.easeOut.transform(q))!, auf = sanft(da, 0.05, 0.5), w = 9.0 * auf;
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset.lerp(Offset(tx + 6, -18.5), o + Offset(0, w * 0.8), (i + 0.5) / 3)!, 0.6 + 0.5 * i, Paint()..color = const Color(0xFFF7F0DF).withValues(alpha: auf));
      }
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(auf * (weit ? 1 : 1.15))
        ..drawRRect(RRect.fromLTRBR(-10, -8, 10, 8, const Radius.circular(4)), Paint()..color = const Color(0xFFF7F0DF));
      _geschichte(c, n, t);
      c.restore();
    }
    schnee(c, b, t, flocken: weit ? 130 : 80, wind: -4, tempo: 8);
    c.restore();
  }

  /// Was Balduin so erzählt: vom Kakao, vom Schneemann, vom Schal am Druckmesser.
  void _geschichte(Canvas c, int n, double t) {
    switch (n) {
      case 1:
        Haus.tasse(c, const Offset(-0.8, 5.4), Schoko.rot, g: 2.2, dampf: 0, zeit: t);
        c.drawOval(const Rect.fromLTRB(-3.6, -3.6, 2, -1), Paint()..color = Colors.white);
      case 2:
        c
          ..drawCircle(const Offset(0, 3), 3.6, Paint()..color = const Color(0xFFC6D4EA))
          ..drawCircle(const Offset(0, -2.4), 2.5, Paint()..color = const Color(0xFFC6D4EA))
          ..drawPath(Path()..moveTo(0, -2.4)..lineTo(3.4, -1.8)..lineTo(0, -1.6)..close(), Paint()..color = const Color(0xFFE88F4A))
          ..drawCircle(const Offset(-0.9, -3.1), 0.35, Paint()..color = Schoko.eisen)
          ..drawCircle(const Offset(0.8, -3.1), 0.35, Paint()..color = Schoko.eisen)
          ..drawRect(const Rect.fromLTRB(-1.8, -6.6, 1.8, -4.4), Paint()..color = Schoko.eisen)
          ..drawRect(const Rect.fromLTRB(-2.8, -4.8, 2.8, -4.2), Paint()..color = Schoko.eisen);
      default:
        Schoko.druckmesser(c, const Offset(0, -2.4), 0.52, t, nadel: 0.3);
    }
  }

  // ------------------------------------------------------------------ So klein wie ein Mandelsplitter

  void _maleSplitter(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_splitter), f = a.fertigHer(_splitter), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16));
    // Hinten der Blechkasten auf dem Tisch in der Malstube, vorn deine Hand.
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, -8), const [Color(0xFF7A4A5E), Color(0xFFC98A8E)]);
    for (var i = 0; i < 9; i++) {
      final o = Offset(b.breit * wuerfel(i + 3), -b.hoch + 26 * wuerfel(i + 13));
      c.drawCircle(o, 3 + 3 * wuerfel(i), Paint()..color = const [Color(0xFFE9B7A8), Color(0xFFB9789A), Color(0xFFE0A26A)][i % 3].withValues(alpha: 0.35));
    }
    verlauf(c, Rect.fromLTRB(-2, -8, b.breit + 2, b.tief + 2), const [Color(0xFFA8683E), Color(0xFF4A2818)]);
    final kx = m + (weit ? 40 : 11), ky = weit ? -8.0 : -28.0, kg = weit ? 1.5 : 1.15;
    if (!weit) verlauf(c, Rect.fromLTRB(-2, -29, b.breit + 2, -7), const [Color(0xFFA8683E), Color(0xFFA8683E)]);
    c.drawOval(Rect.fromCenter(center: Offset(kx, ky + 1), width: 38 * kg, height: 5), Paint()..color = const Color(0x55301008));
    kasten(c, Offset(kx, ky), kg);
    final guckt = sanft(p, 0.55, 0.7);
    Schoko.igel(c, Offset(kx - 1, ky - 15 * kg), g: 1.25 * kg, links: true, streng: guckt, stacheln: guckt, lose: 4);
    // Deine Hand mit dem Schlüssel. Er blitzt, wenn man ihn ins Licht hält.
    final o = Offset(m - (weit ? 34 : 9), (weit ? -13 : -8) - 6 * p + 0.4 * math.sin(t * 1.4)), g = weit ? 1.25 : 1.05;
    schein(c, o + const Offset(0, -9), 34, const Color(0xFFFFF0C8), 0.2 + 0.6 * p);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(-15, 7)..lineTo(-11, 60)..lineTo(16, 60)..lineTo(13, 7)..close(), Paint()..color = mantel)
      ..drawPath(Path()..moveTo(-16, 13)..lineTo(-15, 6)..lineTo(14, 6)..lineTo(15, 13)..close(), Paint()..color = const Color(0xFFF1EADC))
      ..drawRRect(RRect.fromLTRBR(-14, -11, 13, 10, const Radius.circular(8)), Paint()..color = haut);
    for (final (x, l, w) in const [(-10.4, 15.0, -0.13), (-3.8, 18.0, -0.04), (2.8, 17.0, 0.05), (9.0, 13.0, 0.16)]) {
      c
        ..save()
        ..translate(x, -7)
        ..rotate(w)
        ..drawRRect(RRect.fromLTRBR(-3.1, -l, 3.1, 6, const Radius.circular(3.1)), Paint()..color = haut)
        ..drawLine(Offset(-2, -l * 0.5), Offset(2, -l * 0.5), strich(mische(haut, const Color(0xFF7A3A30), 0.3), 0.4))
        ..restore();
    }
    c
      ..drawLine(const Offset(11, 4), const Offset(19, -5), strich(haut, 6))
      ..drawPath(Path()..moveTo(-10, -2)..quadraticBezierTo(-2, 1.6, 9, -3), strich(mische(haut, const Color(0xFF7A3A30), 0.28), 0.5))
      ..drawPath(Path()..moveTo(-8, 5)..quadraticBezierTo(0, 0, 3, 8), strich(mische(haut, const Color(0xFF7A3A30), 0.28), 0.5));
    // Er und der Splitter daneben: derselbe Schatten.
    schluessel(c, const Offset(-4, -3), 1);
    if (p > 0.35) {
      final q = Curves.easeOutBack.transform(sanft(p, 0.35, 0.55));
      Schoko.mandel(c, const Offset(4, -0.6), g: 1.5 * q, winkel: 0.1);
      schreibe(c, '=', const Offset(0.2, -3), gross: 4.4 * math.max(0.05, q), farbe: Schoko.dunkel, stil: Schoko.titel);
    }
    final blitz = p > 0 ? math.pow(math.sin(math.min(1, p * 1.6) * math.pi).abs(), 3).toDouble() + (f >= 0 ? stoss(f % 2.4, 0.4) : 0) : 0.0;
    if (blitz > 0.02) {
      for (var i = 0; i < 4; i++) {
        final w = i * math.pi / 4 + 0.2, l = (i.isEven ? 7 : 4) * blitz, d = Offset(math.cos(w), math.sin(w)) * l;
        c.drawLine(const Offset(-4, -5.6) - d, const Offset(-4, -5.6) + d, strich(Colors.white.withValues(alpha: 0.9), 0.5));
      }
    }
    c.restore();
    c.restore();
  }

  /// Der kleine Schlüssel, etwa fünf Einheiten hoch, Mitte in [o].
  static void schluessel(Canvas c, Offset o, double g) => c
    ..save()
    ..translate(o.dx, o.dy)
    ..scale(g)
    ..drawCircle(const Offset(0, -2.4), 1.1, strich(Schoko.messing, 0.6))
    ..drawLine(const Offset(0, -1.3), const Offset(0, 2.6), strich(Schoko.messing, 0.65))
    ..drawLine(const Offset(0, 2.3), const Offset(1.3, 2.3), strich(Schoko.messing, 0.55))
    ..drawLine(const Offset(0, 1.2), const Offset(1, 1.2), strich(Schoko.messing, 0.55))
    ..restore();

  /// Der Blechkasten, Mitte unten in [o]: blau lackiert, mit einem Schloss, das kaum zu sehen ist.
  static void kasten(Canvas c, Offset o, double g) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawRRect(RRect.fromLTRBR(-13, -11, 13, 0, const Radius.circular(1)), Paint()..color = const Color(0xFF3F6A86))
      ..drawRRect(RRect.fromLTRBR(-13.6, -15, 13.6, -10, const Radius.circular(1.2)), Paint()..color = const Color(0xFF4F7E9C))
      ..drawRect(const Rect.fromLTRB(-13, -14.4, 13, -13.8), Paint()..color = const Color(0x55FFFFFF));
    for (var i = 0; i < 3; i++) {
      final x = -8.4 + i * 8.4;
      c
        ..drawCircle(Offset(x, -5), 2.2, Paint()..color = const [Color(0xFFD45C86), Color(0xFFE0A93A), Color(0xFFE9B7A8)][i])
        ..drawCircle(Offset(x, -5), 0.9, Paint()..color = Schoko.creme);
    }
    c
      ..drawRRect(RRect.fromLTRBR(-1.8, -11.6, 1.8, -8, const Radius.circular(0.5)), Paint()..color = Schoko.messing)
      ..drawCircle(const Offset(0, -10.2), 0.45, Paint()..color = Schoko.dunkel)
      ..drawLine(const Offset(0, -10), const Offset(0, -8.8), strich(Schoko.dunkel, 0.35))
      ..restore();
  }

  // ------------------------------------------------------------------ Die erste Tür mit einem Igel

  static void _tuer(Canvas c, double x, int art, double t) {
    switch (art) {
      case 0: // Eine Villa.
        c
          ..drawRRect(RRect.fromLTRBAndCorners(x - 9, -34, x + 9, 1.6, topLeft: const Radius.circular(9), topRight: const Radius.circular(9)), Paint()..color = const Color(0xFFD9CBB0))
          ..drawRRect(RRect.fromLTRBAndCorners(x - 7.4, -32, x + 7.4, 1.6, topLeft: const Radius.circular(7.4), topRight: const Radius.circular(7.4)), Paint()..color = const Color(0xFF2F5A4A))
          ..drawCircle(Offset(x + 4.6, -13), 0.9, Paint()..color = Schoko.messing)
          ..drawCircle(Offset(x, -20), 2, strich(Schoko.messing, 0.8));
      case 1: // Ein Schlafwagen.
        c
          ..drawRRect(RRect.fromLTRBR(x - 8, -32, x + 8, 1.6, const Radius.circular(2)), Paint()..color = const Color(0xFF1F3157))
          ..drawRRect(RRect.fromLTRBR(x - 5, -28, x + 5, -15, const Radius.circular(1.4)), Paint()..color = const Color(0xFFFFD28A))
          ..drawRect(Rect.fromLTRB(x - 5, -28, x + 5, -24), Paint()..color = const Color(0xFF8E2F38))
          ..drawLine(Offset(x + 6, -12), Offset(x + 6, -7), strich(Schoko.messing, 0.9));
      case 2: // Ein Burgtor.
        c.drawPath(Path()..moveTo(x - 10, 1.6)..lineTo(x - 10, -20)..quadraticBezierTo(x, -40, x + 10, -20)..lineTo(x + 10, 1.6)..close(), Paint()..color = const Color(0xFF6B7490));
        c.drawPath(Path()..moveTo(x - 8, 1.6)..lineTo(x - 8, -19)..quadraticBezierTo(x, -35, x + 8, -19)..lineTo(x + 8, 1.6)..close(), Paint()..color = const Color(0xFF6A4030));
        for (final y in const [-20.0, -6.0]) {
          c.drawRect(Rect.fromLTRB(x - 8, y, x + 6, y + 1.6), Paint()..color = Schoko.eisen);
        }
        c.drawCircle(Offset(x + 4, -12), 1.7, strich(Schoko.eisen, 0.8));
      default: // Ein Motelzimmer.
        c
          ..drawRect(Rect.fromLTRB(x - 8, -31, x + 8, 1.6), Paint()..color = const Color(0xFFF7F1E4))
          ..drawRect(Rect.fromLTRB(x - 6.6, -29.6, x + 6.6, 1.6), Paint()..color = const Color(0xFF3FB0A8))
          ..drawCircle(Offset(x + 4.6, -13), 0.9, Paint()..color = Schoko.messing);
        schreibe(c, '7', Offset(x, -22), gross: 5, farbe: const Color(0xFFF7F1E4), stil: Schoko.titel);
    }
  }

  void _maleTueren(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.22 : 1.04), m = b.breit / 2, t = a.zeit, p = a.anteil(_igel), f = a.fertigHer(_igel), weg = 128 * p;
    c
      ..drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, 1.6), Paint()..color = const Color(0xFFB9707E))
      ..drawRect(Rect.fromLTRB(-2, -4, b.breit + 2, 1.6), Paint()..color = const Color(0xFF7A4452));
    for (var x = -(weg % 8) - 4; x < b.breit + 8; x += 8) {
      c.drawRect(Rect.fromLTRB(x, -b.hoch - 2, x + 3, -4), Paint()..color = const Color(0xFFC27C88));
    }
    verlauf(c, Rect.fromLTRB(-2, 1.6, b.breit + 2, b.tief + 2), const [Color(0xFFA8683E), Color(0xFF3E2014)]);
    final x = m - (weit ? 14 : 12);
    for (var i = 0; i < 4; i++) {
      final dx = x + 14 + i * 30 - weg;
      if (dx > -20 && dx < b.breit + 20) _tuer(c, dx, i, t);
    }
    // Und dann ein Tischchen, ein Kasten, ein Igel.
    final ix = x + 128 + (weit ? 23 : 20) - weg;
    if (ix < b.breit + 24) {
      schein(c, Offset(ix, -20), 26, const Color(0xFFFFE2A0), 0.6);
      Haus.tischchen(c, ix - 11, ix + 11);
      kasten(c, Offset(ix, -11.6), 0.62);
      Schoko.igel(c, Offset(ix, -20.8), g: 0.72, links: true, streng: f >= 0 ? 1 - sanft(f, 1.3, 1.8) : 1, zu: f > 2.2 && f < 2.5 ? 1 : 0);
    }
    // Den Hut herunter, und eine Verbeugung.
    final zieht = f < 0 ? 0.0 : sanft(f, 0.1, 0.5), beugt = f < 0 ? 0.0 : 0.42 * sanft(f, 0.4, 0.9) * (1 - 0.7 * sanft(f, 2, 2.6)), geht = p > 0 && f < 0;
    c
      ..save()
      ..translate(x, 4);
    _du.male(
      c,
      weg: weg * 0.9,
      tempo: geht ? 0.8 : 0,
      licht: 1,
      zeit: t,
      beugt: beugt,
      nickt: 0.4 * beugt,
      hand: Offset.lerp(const Offset(0.6, -10.2), const Offset(4.4, -15.6), zieht),
      hutDafuer: zieht > 0.1 ? (_) {} : null,
      inDerHand: zieht > 0.1
          ? (c) => c
            ..drawRRect(RRect.fromLTRBR(-4.4, -0.6, 4.4, 0.5, const Radius.circular(0.5)), Paint()..color = mische(Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), Colors.black, 0.4))
            ..drawPath(Path()..moveTo(-2.5, -0.4)..lineTo(-2.1, -3.2)..quadraticBezierTo(0, -4.2, 2.1, -3.2)..lineTo(2.5, -0.4)..close(), Paint()..color = mische(Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), Colors.black, 0.4))
          : null,
    );
    c.restore();
    if (f >= 0) blase(c, Offset(x + 6, -27), weit ? l.ankunft_zb3_verzeihung : zweizeilig(l.ankunft_zb3_verzeihung), sanft(f, 0.8, 1.1), gross: 3.8);
    c.restore();
  }
}
