import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'bahn.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Der Frühzug: ein Bahnsteig, auf dem 66 Jahre lang jemand stand, eine hohe Stufe, eine Zange, eine Mütze, ein
/// Umschlag durchs Fenster, und ein Hafen, in dem etwas fehlt.
class AnkunftFruehzug extends Ankunftsbild {
  AnkunftFruehzug(super.look);

  static const _gleis = 0, _stufe = 1, _zange = 2, _muetze = 3, _brief = 4;

  @override
  List<String> get atmo => const ['atmo_bahnsteig', 'atmo_bahnsteig', 'atmo_wagen', 'atmo_bahnsteig', 'atmo_wagen', 'atmo_hafen'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _gleis,
      nach: 4.4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g16_gleis, Icons.directions_walk_rounded, dauer: 6, ab: 0.6, klang: (z) {
        Klang.instanz.spiele('schritt_stein', varianten: 5, laut: 0.4, spuerbar: false);
        if (z == 20) Klang.instanz.spiele('els_faehrt_weg', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 1300));
      }),
    ),
    Augenblick(
      zeile: _stufe,
      nach: 4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g16_schweigen, Icons.more_horiz_rounded, dauer: 6, ab: 1.4, klang: (z) {
        if (z % 5 == 2) Klang.instanz.spiele('vogel_taube', varianten: 2, laut: 0.3, spuerbar: false);
        if (z == 20) Klang.instanz.spiele('stufe', varianten: 4, laut: 0.7, nach: const Duration(milliseconds: 2500));
      }),
    ),
    Augenblick(
      zeile: _zange,
      nach: 2.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g16_lochen, Icons.compress_rounded, mal: 3, pause: 1, ab: 1, klang: (n) => n < 3 ? Klang.instanz.spiele('eigen_zange', varianten: 2, laut: 0.35) : Klang.instanz.spiele('pass_knips', varianten: 2, laut: 0.9)),
    ),
    Augenblick(
      zeile: _muetze,
      nach: 3,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g16_muetze, Icons.straighten_rounded, mal: 3, pause: 0.8, ab: 1, klang: (_) => Klang.instanz.spiele('hand_tuch', varianten: 3, laut: 0.6)),
    ),
    Augenblick(
      zeile: _brief,
      nach: 4.2,
      schnitt: true,
      klang: () => Klang.instanz.spiele('els_faehrt_an', varianten: 2, laut: 0.6),
      tat: Tat.tippen((l) => l.ankunft_g16_umschlag, Icons.mail_outline_rounded, mal: 2, pause: 0.7, ab: 1.4, klang: (n) => Klang.instanz.spiele(n == 2 ? 'zettel' : 'hand_tuch', varianten: 3, laut: 0.7)),
    ),
    Augenblick(
      zeile: 5,
      nach: 3,
      tat: Tat.halten((l) => l.ankunft_g16_hafen, Icons.directions_walk_rounded, dauer: 7, ab: 0.4, klang: (z) {
        Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.4, spuerbar: false);
        if (z % 7 == 3) Klang.instanz.spiele('sache_vogel', varianten: 3, laut: 0.4, spuerbar: false);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static final _jung = Mensch('#8EC3DC', '#f2d2bd', '#6b4a30', kopf: 'none', kleid: true, breit: 0.92, hoch: 0.93), _brenner = Mensch('#8a4b57', '#efcdb4', '#5b3a22', kleid: true, breit: 0.96, hoch: 0.98);
  static final _schaffner = Mensch('#33466E', '#e6bf9d', '#8d8a86', breit: 1.1, hoch: 1.02);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), _grau = Color(0xFF9AA2AC), _pappe = Color(0xFFB98A5A);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _gleis:
        _amGleis(c, b, a, schmal);
      case _stufe:
        _dieStufe(c, b, a, schmal);
      case _zange:
        _ganzLangsam(c, b, a, schmal);
      case _muetze:
        _gerade(c, b, a, schmal);
      case _brief:
        _durchsFenster(c, b, a, schmal);
      default:
        _amWasser(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Tasche am Arm und Koffer in der Hand, je nachdem, wer verreist.
  static void _koffer(Canvas c, {Color f = const Color(0xFF8C5A3A), double g = 1}) => c
    ..drawArc(Rect.fromLTRB(-1.4 * g, -0.6, 1.4 * g, 1.8 * g), math.pi, math.pi, false, strich(const Color(0xFF3A2620), 0.5))
    ..drawRRect(RRect.fromLTRBR(-4 * g, 0.8 * g, 4 * g, 6.4 * g, const Radius.circular(0.8)), Paint()..color = f)
    ..drawRect(Rect.fromLTRB(-2.6 * g, 0.8 * g, -1.9 * g, 6.4 * g), Paint()..color = const Color(0x40000000))
    ..drawRect(Rect.fromLTRB(1.9 * g, 0.8 * g, 2.6 * g, 6.4 * g), Paint()..color = const Color(0x40000000));

  static void _handtasche(Canvas c) => c
    ..drawArc(const Rect.fromLTRB(-1.5, -1, 1.5, 3), math.pi, math.pi, false, strich(const Color(0xFF5A2338), 0.4))
    ..drawRRect(RRect.fromLTRBR(-2.1, 1, 2.1, 4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF7A2E4A));

  /// Die Schirmmütze der Bahn und die von Milo: Mitte des Kopfs im Nullpunkt.
  static void _schirmmuetze(Canvas c, Color f, {double winkel = 0, Offset schub = Offset.zero, bool bahn = false}) {
    c
      ..save()
      ..translate(schub.dx, schub.dy - 1.2)
      ..rotate(winkel)
      ..drawPath(Path()..moveTo(-3.2, 0)..quadraticBezierTo(-3.6, -3.4, 0, -3.3)..quadraticBezierTo(3.4, -3.2, 3, 0)..close(), Paint()..color = f)
      ..drawPath(Path()..moveTo(1.6, -0.5)..lineTo(5, 0.1)..lineTo(4.8, 0.7)..lineTo(1.2, 0.4)..close(), Paint()..color = mische(f, Colors.black, bahn ? 0.6 : 0.3))
      ..drawRect(const Rect.fromLTRB(-3.2, -0.8, 3, 0.2), Paint()..color = bahn ? const Color(0xFFB2333C) : mische(f, Colors.black, 0.2));
    if (bahn) c.drawCircle(const Offset(1.6, -1.9), 0.5, Paint()..color = const Color(0xFFD7AE5C));
    c.restore();
  }

  // ------------------------------------------------------------------ Gleis zwei, damals und heute

  void _amGleis(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, f = a.fertigHer(_gleis), weit = schmal ? 58.0 : 74.0, weg = weit * u, du = b.breit * (schmal ? 0.26 : 0.34), sie = du + (schmal ? 13 : 15), tuer = weit + sie + 14;
    void bild(Canvas c, bool damals) {
      if (damals) {
        verlauf(c, Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 2), const [Color(0xFF4A3B2C), Color(0xFF9A8058), Color(0xFFD2B684)]);
      } else {
        Jahr.himmel(c, b, Jahr.morgen);
        Jahr.sonne(c, Offset(b.breit * 0.86, -30), 5, farbe: const Color(0xFFFFE0A0));
      }
      final faehrt = damals && f > 0 ? 9 * math.pow(math.max(0, f - 1), 2.1).toDouble() : 0.0;
      Jahr.zeile(c, b, 30 + weg * 0.3, hoch: 30, saat: 12, fern: 0.55, dunst: damals ? const Color(0xFFBFA271) : const Color(0xFFD9C0B4));
      c
        ..save()
        ..translate(-weg, 0);
      for (var i = -1; i <= 1; i++) {
        final x = tuer - 46 + i * 95 + faehrt;
        if (x - weg > b.breit + 10 || x + 95 - weg < -10) continue;
        Bahn.wagen(c, x, tuer: damals ? 1 - sanft(f, 0.7, 1) : 1, farbe: damals ? const Color(0xFF8E6C46) : Bahn.gruen, drin: damals ? null : (c, n, r) {
          if ((n + i) % 3 != 0) return;
          c
            ..drawCircle(r.bottomCenter + const Offset(0, -5), 2.8, Paint()..color = const Color(0xFF8A6A50))
            ..drawOval(Rect.fromCenter(center: r.bottomCenter + const Offset(0, 1.4), width: 10, height: 8), Paint()..color = const Color(0xFF6A7A9A));
        });
      }
      c.restore();
      Bahn.bahnsteig(c, b, weg, stein: damals ? const Color(0xFFA88E64) : const Color(0xFFB9AFA0));
      Bahn.bahndach(c, b, weg + 12);
      // Schild und Uhr hängen am Dach.
      final sx = weit + (schmal ? 26.0 : 50.0) - weg, k = damals ? const Color(0xFF4A3B2C) : const Color(0xFF2F4A7A);
      c
        ..drawLine(Offset(sx - 9, -56), Offset(sx - 9, -53), strich(const Color(0xFF2F443F), 0.6))
        ..drawLine(Offset(sx + 9, -56), Offset(sx + 9, -53), strich(const Color(0xFF2F443F), 0.6))
        ..drawRRect(RRect.fromLTRBR(sx - 15, -53, sx + 15, -44.6, const Radius.circular(0.8)), Paint()..color = k);
      schreibe(c, l.ankunft_g16_tafel, Offset(sx, -48.8), gross: 3.4, farbe: const Color(0xFFF7F0DF), stil: _titel, breite: 28);
      final ux = sx + (schmal ? -42 : 26);
      c
        ..drawLine(Offset(ux, -56), Offset(ux, -52), strich(const Color(0xFF2F443F), 0.8))
        ..drawCircle(Offset(ux, -48), 4.2, Paint()..color = damals ? const Color(0xFFE6D2A4) : const Color(0xFFF7F0DF))
        ..drawCircle(Offset(ux, -48), 4.2, strich(const Color(0xFF2F443F), 0.8))
        ..drawLine(Offset(ux, -48), Offset(ux, -48) + Offset(math.sin(6.97 / 6 * math.pi), -math.cos(6.97 / 6 * math.pi)) * 2.2, strich(const Color(0xFF2A2024), 0.7))
        ..drawLine(Offset(ux, -48), Offset(ux, -48) + Offset(math.sin(58 / 30 * math.pi), -math.cos(58 / 30 * math.pi)) * 3.2, strich(const Color(0xFF2A2024), 0.45));
    }

    bild(c, false);
    final enzo = du + (schmal ? 27.0 : 31.0) + 4 * sanft(u, 0.7, 1);
    if (!schmal) Leute.enzo.male(c, Offset(enzo, 1.8), weg: weg + 4 * sanft(u, 0.7, 1), tempo: a.tempo * 0.7, zeit: t, hand: a.tempo < 0.2 ? null : null, andere: const Offset(-2.4, -9.6), inDerAnderen: (c) => _koffer(c, f: const Color(0xFF3F5A6E)));
    c
      ..save()
      ..translate(du, 3.4);
    _du.male(c, weg: weg, tempo: a.tempo * 0.7, licht: 1, zeit: t);
    c.restore();
    Leute.marlies.male(c, Offset(sie, 2.4), weg: weg, tempo: a.tempo * 0.7, zeit: t, nickt: f > 0.3 ? -0.05 : 0.02, andere: const Offset(-1, -10), inDerAnderen: _handtasche);
    // Ein Loch in der Zeit: derselbe Bahnsteig, dieselbe Marlies, und der Zug fährt ohne sie.
    final auf = sanft(f, 0.35, 0.95) * (1 - sanft(f, 3.7, 4.2));
    if (auf <= 0) return;
    final o = Offset(sie + (schmal ? 2 : 6), -16), r = (schmal ? 25.0 : 31.0) * auf;
    c
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)));
    bild(c, true);
    _jung.male(c, Offset(sie, 2.4), zeit: t, licht: 0.9, nickt: -0.06, hand: Offset(2.6 + 4 * sanft(f, 1.6, 2.4) * (1 - sanft(f, 2.9, 3.5)), -10.2 - 6 * sanft(f, 1.6, 2.4) * (1 - sanft(f, 2.9, 3.5))), andere: const Offset(-1.4, -9.8), inDerAnderen: _koffer);
    for (var i = 0; i < 5; i++) {
      final v = (t * 0.4 + i / 5) % 1;
      c.drawCircle(Offset(sie + 18 + 9 * wuerfel(i) - 8 * v, -1 - 20 * v), 3 + 5 * v, Paint()..color = const Color(0xFFF0E2C0).withValues(alpha: 0.42 * (1 - v)));
    }
    schnee(c, b, t, flocken: 40, wind: 3, tempo: 6, farbe: const Color(0xB3FFF4D8));
    c
      ..drawRect(Rect.fromLTRB(-60, -b.hoch, b.breit + 60, b.tief), Paint()..color = const Color(0x2EC89850))
      ..restore()
      ..drawCircle(o, r, strich(const Color(0xFFF7F0DF), 1.1));
  }

  // ------------------------------------------------------------------ Ziemlich lange

  void _dieStufe(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.06 : 1.32, () {
    final t = a.zeit, m = b.breit * 0.5 + 3, u = a.weit, f = a.fertigHer(_stufe), rein = sanft(f, 1.5, 2.2), hoch = sanft(f, 2.3, 3.2);
    Jahr.himmel(c, b, Jahr.morgen);
    // Drinnen hält Enzo die Tür und sagt nichts, auch das ziemlich lange.
    c.save();
    Bahn.wagen(c, m - 60, lang: 120, tuer: 1);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(m - 8, -37, m + 8, -2.6));
    Leute.enzo.male(c, Offset(m + 4.4 + 9 * rein, -2.8), zeit: t, links: rein == 0, weg: 9 * rein, tempo: rein > 0 && rein < 1 ? 0.7 : 0, nickt: 0.05 + 0.07 * stoss((t + 2) % 6, 1), hand: rein > 0 ? null : const Offset(-4.4, -18), andere: const Offset(2.4, -10.4));
    c
      ..restore()
      ..restore();
    Bahn.bahnsteig(c, b, 5);
    c.drawRect(Rect.fromLTRB(m - 10, -2.6, m + 10, -0.6), Paint()..color = const Color(0xFFA9B4BE));
    // Eine Taube war schneller.
    final tx = m + 21 + 5 * math.sin(t * 0.5), nach = math.cos(t * 0.5) > 0 ? 1.0 : -1.0;
    c
      ..save()
      ..translate(tx, 2.6)
      ..scale(nach, 1)
      ..drawPath(Path()..moveTo(-3.4, -1.8)..quadraticBezierTo(-0.4, -4, 1.6, -3.4)..quadraticBezierTo(2.6, -1.6, 0.4, -1)..close(), Paint()..color = _grau)
      ..drawCircle(Offset(2 + 0.5 * math.sin(t * 7), -4), 0.95, Paint()..color = const Color(0xFF6A7482))
      ..drawLine(const Offset(0, -1), const Offset(0, 0), strich(const Color(0xFFC0503C), 0.3))
      ..drawLine(const Offset(0.8, -1), const Offset(0.8, 0), strich(const Color(0xFFC0503C), 0.3))
      ..restore();
    final dx = m - (schmal ? 26.0 : 30.0);
    c
      ..save()
      ..translate(dx, 3.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.02 - 0.08 * stoss(u, 1), beugt: 0.03 * math.sin(t * 0.9));
    c.restore();
    // Marlies sieht die Stufe an. Ein Fuß geht vor, und wieder zurück.
    final zoegert = u < 1 ? math.sin(u * math.pi * 3).clamp(0.0, 1.0) : 0.0, x = m - 13 + 1.6 * zoegert + 10 * hoch, y = 1.4 - 4.2 * hoch - 2 * math.sin(hoch * math.pi);
    Leute.marlies.male(c, Offset(x, y), zeit: t, weg: 10 * hoch, tempo: hoch > 0 && hoch < 1 ? 0.8 : 0.24 * zoegert, nickt: f > 0 ? -0.1 : 0.3, beugt: 0.05 * zoegert, hand: hoch > 0 && hoch < 1 ? const Offset(5, -16) : null, andere: const Offset(-1, -10), inDerAnderen: _handtasche);
    blase(c, Offset(m - 11, -23), zitat(_stufe), sanft(f, 0.2, 0.5) * (1 - sanft(f, 2.2, 2.4)), gross: schmal ? 2.7 : 2.9, links: !schmal);
  });

  // ------------------------------------------------------------------ So eine hatte er noch nie

  void _ganzLangsam(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, f = a.fertigHer(_zange), zu = n == 0 ? 0.0 : (n - 1 + sanft(a.seit, 0, 0.8)) / 3;
    Bahn.abteil(c, b, m, t, (c, r) => Bahn.land(c, r, t * 34, himmel: Jahr.morgen, blueten: const Color(0xFFF2C4D0), gras: const Color(0xFF94B468), laub: const Color(0xFF86A85C)));
    final ruckt = 0.14 * math.sin(t * 11) * math.sin(t * 2.3), weit = schmal ? 21.0 : 33.0;
    c
      ..save()
      ..translate(0, ruckt);
    Bahn.bank(c, m - weit - 4, links: true);
    Bahn.bank(c, m + weit + 4);
    Leute.marlies.sitze(c, Offset(m + weit, 0.8), zeit: t, links: true, sitz: 6.4, nickt: 0.05, beugt: 0.06 * zu, andere: const Offset(4, -12.6), inDerAnderen: _handtasche);
    Leute.enzo.sitze(c, Offset(m - weit, 0.8), zeit: t, nickt: 0.04 + 0.05 * zu, beugt: 0.05 * zu);
    // Der Schaffner hält die Luft an.
    _schaffner.male(c, Offset(m + (schmal ? 3 : 6), 3), zeit: n > 0 && f < 0 ? 0 : t, nickt: 0.16 + 0.05 * zu, beugt: 0.1 + 0.05 * zu, hand: const Offset(6.4, -16.4), andere: const Offset(7.4, -17.6), hutDafuer: (c) => _schirmmuetze(c, const Color(0xFF33466E), bahn: true), inDerHand: (c) {
      c
        ..drawLine(const Offset(0, 0), const Offset(3, -2.4), strich(const Color(0xFF6A7482), 0.8))
        ..drawLine(const Offset(0.4, 1), const Offset(3.4, -1.6), strich(const Color(0xFF6A7482), 0.8));
    });
    c.restore();
    // Groß im Kreis: Pappe, Zange, Zukunft.
    final o = Offset(m - (schmal ? 6 : 14), schmal ? -b.hoch * 0.64 : -b.hoch * 0.6), r = schmal ? 21.0 : 21.0, knips = f < 0 ? 0.0 : stoss(f, 0.5);
    c
      ..drawPath(Path()..moveTo(m + 11, -17)..lineTo(o.dx + r * 0.5, o.dy + r * 0.8)..lineTo(o.dx + r * 0.84, o.dy + r * 0.46)..close(), Paint()..color = const Color(0xFFF7F0DF))
      ..drawCircle(o, r + 1.2, Paint()..color = const Color(0xFFF7F0DF))
      ..drawCircle(o, r, Paint()..color = const Color(0xFF4A5E78))
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)))
      ..translate(o.dx, o.dy);
    schein(c, Offset.zero, r * 1.3, const Color(0xFFFFE9B8), 0.5);
    c
      ..save()
      ..rotate(-0.08 + 0.02 * math.sin(t * 1.3) * (1 - zu))
      ..drawRRect(RRect.fromLTRBR(-14, -6.4, 13.4, 8.4, const Radius.circular(1)), Paint()..color = const Color(0x4D000000))
      ..drawRRect(RRect.fromLTRBR(-14.6, -7.4, 12.8, 7.4, const Radius.circular(1)), Paint()..color = _pappe)
      ..drawRRect(RRect.fromLTRBR(-13.8, -6.6, 12, 6.6, const Radius.circular(0.6)), strich(const Color(0xFF7A5430), 0.3));
    schreibe(c, l.ankunft_g16_karte, const Offset(-3.4, -2.8), gross: 2.9, farbe: const Color(0xFF3A2414), stil: _titel, breite: 19);
    schreibe(c, l.ankunft_g16_einfach, const Offset(-3.4, 1.6), gross: 1.9, farbe: const Color(0xFF3A2414), breite: 20);
    schreibe(c, '1961', const Offset(-9.6, 5), gross: 1.9, farbe: const Color(0xFF7A2E2A));
    // Der Daumen von Marlies liegt auf dem Rest.
    c.drawOval(const Rect.fromLTRB(-6.6, 3.2, 1.6, 9.4), Paint()..color = const Color(0xFFF2D2BD));
    c.drawOval(const Rect.fromLTRB(-4.6, 3.6, -0.4, 6), Paint()..color = const Color(0xFFF7E0D0));
    if (f >= 0) c.drawCircle(const Offset(8.6, -2.4), 1.5, Paint()..color = const Color(0xFF4A5E78));
    c.restore();
    // Die Zange: zwei Backen um den rechten Rand.
    final spalt = f < 0 ? 5.6 - 4.9 * zu : 0.7 + 5 * sanft(f, 0.5, 1.1), wx = f < 0 ? 0.0 : 3.4 * sanft(f, 0.6, 1.4), stahl = Paint()..color = const Color(0xFFB4BEC8), dunkel = Paint()..color = const Color(0xFF7C8894);
    for (final s in const [-1.0, 1.0]) {
      c
        ..save()
        ..translate(19 + wx, -3.4)
        ..scale(1, s)
        ..rotate(-0.012 * spalt * 4)
        ..drawPath(Path()..moveTo(3, 0)..lineTo(-6, -spalt * 0.9)..lineTo(-11.6, -spalt * 0.9 - 0.4)..lineTo(-11.6, -spalt * 0.9 - 3.4)..quadraticBezierTo(-3, -spalt * 0.9 - 4.6, 4, -2)..close(), s < 0 ? stahl : dunkel)
        ..restore();
    }
    c.drawCircle(Offset(19.6 + wx, -3.4), 1.7, Paint()..color = const Color(0xFF5E6A76));
    if (knips > 0) {
      for (var i = 0; i < 9; i++) {
        final w = i * math.pi * 2 / 9;
        c.drawLine(Offset(8.4, -3.2) + Offset(math.cos(w), math.sin(w)) * (3 + 2 * f * 6), Offset(8.4, -3.2) + Offset(math.cos(w), math.sin(w)) * (5 + 2 * f * 9), strich(const Color(0xFFFFE27A), 0.7 * knips));
      }
    }
    // Der Schnipsel fällt.
    if (f >= 0 && f < 2.4) c.drawCircle(Offset(8.4 + 1.6 * math.sin(f * 5), -2 + 7 * f * f), 1.4, Paint()..color = _pappe);
    c.restore();
  }

  // ------------------------------------------------------------------ Nur nicht aufs Wasser

  void _gerade(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.2 : 1.5, () {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, f = a.fertigHer(_muetze), griff = n > 0 ? stoss(a.seit, 0.7) : 0.0;
    Jahr.himmel(c, b, Jahr.morgen);
    Bahn.wagen(c, m - 60, lang: 120, tuer: 1, drin: (c, i, r) {
      // Am Fenster warten die beiden anderen.
      if (i != (schmal ? 1 : 2)) return;
      Leute.marlies.male(c, Offset(r.center.dx - 2, r.bottom + 13), zeit: t, links: r.center.dx > m, nickt: 0.05);
    });
    Bahn.bahnsteig(c, b, 9);
    // Zweimal rutscht sie wieder. Beim dritten Mal nicht.
    final schief = n >= 3 ? -0.62 * (1 - sanft(a.seit, 0.1, 0.4)) : n == 0 ? -0.62 : -0.62 * sanft(a.seit, 0.5, 0.78) - 0.62 * (1 - sanft(a.seit, 0.08, 0.3)) * (a.seit < 0.3 ? 1 : 0);
    Leute.milo.male(c, Offset(m + 7, 2), zeit: t, links: true, nickt: -0.12 + 0.1 * griff, hand: const Offset(-1.2, -9.4), andere: const Offset(1.8, -10), inDerAnderen: (c) => _koffer(c, f: const Color(0xFFE0B22E), g: 0.7), hutDafuer: (c) => _schirmmuetze(c, const Color(0xFF3F7A56), winkel: schief, schub: Offset(-1.3 * (schief / -0.62), 0.4 * (schief / -0.62))));
    _brenner.male(c, Offset(m - 7, 2.2), zeit: t, beugt: 0.2 + 0.06 * griff, nickt: 0.18 - (f > 0.4 ? 0.05 : 0), hand: Offset.lerp(const Offset(6.4, -15.6), const Offset(10, -20.4), griff)!, andere: Offset.lerp(const Offset(5.4, -14.6), const Offset(8.8, -21.4), griff)!);
    c
      ..save()
      ..translate(m - (schmal ? 20 : 30), 3.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.05);
    c.restore();
    blase(c, Offset(m - 3.6, -26.4), zitat(_muetze), sanft(f, 0.5, 0.8), gross: 2.9, links: schmal);
  });

  // ------------------------------------------------------------------ Buch fünfunddreißig, erste Zeile

  void _durchsFenster(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, her = a.her(_brief), n = a.mal, f = a.fertigHer(_brief);
    // Der Zug steht im Bild still, und der Bahnsteig fährt. Walter läuft, solange er den Umschlag noch hat.
    final weg = 7 * her + 1.1 * her * her, da = f < 0 ? 0.0 : f;
    Jahr.himmel(c, b, Jahr.morgen);
    c.save();
    final mitte = m + (schmal ? 6 : 10), fx = mitte - 20.6;
    c.translate(0, 0.12 * math.sin(t * 13));
    Bahn.wagen(c, mitte - 60, lang: 120, drin: (c, i, r) {
      if (i == (schmal ? 2 : 2)) Leute.marlies.male(c, Offset(r.center.dx, r.bottom + 13.4), zeit: t, links: true, nickt: 0.04);
      if (i == 3) Leute.enzo.male(c, Offset(r.center.dx, r.bottom + 10), zeit: t, links: true);
      if (i == 0) Leute.milo.male(c, Offset(r.center.dx, r.bottom + 9), zeit: t, nickt: -0.05, hutDafuer: (c) => _schirmmuetze(c, const Color(0xFF3F7A56)));
    });
    c.restore();
    Bahn.bahnsteig(c, b, weg);
    // Du lehnst dich aus dem Fenster.
    final reicht = n >= 1 ? sanft(n == 1 ? a.seit : 1, 0, 0.4) : 0.0, zurueck = sanft(da, 1.1, 1.8), lauf = da <= 0 ? 0.0 : 4 * da + 7 * da * da;
    final wx = fx - 12.4 + 2.2 * math.sin(her * 1.4) * (1 - reicht) - 3 * (1 - sanft(her, 0, 1.4)) - lauf, hoch = Offset(5.4 + 1.8 * reicht, -25 - 1.2 * reicht);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(fx - 14, -60, fx + 6.2, -20.8))
      ..translate(fx + 1.4 - 1.4 * reicht * (1 - zurueck), -7.6)
      ..scale(-1, 1);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.34 * reicht * (1 - zurueck), nickt: -0.1, hand: Offset.lerp(const Offset(4, -16), const Offset(8.6, -18.6), reicht * (1 - zurueck))!, inDerHand: n >= 2 ? (c) => _umschlag(c, -0.5) : null);
    c.restore();
    c.drawRect(Rect.fromLTRB(fx - 6.8, -21, fx + 6.8, -19.8), Paint()..color = const Color(0xFF3A3640));
    Leute.walter.male(c, Offset(wx, 2.4), zeit: t, weg: weg - lauf, tempo: da > 0 ? 0.6 * (1 - sanft(da, 0, 0.9)) : 1, beugt: 0.12 * (1 - sanft(da, 0, 0.6)), nickt: -0.22, hand: n >= 2 ? Offset(4.6 + 1.6 * math.sin(da * 9), -26) : hoch, inDerHand: n >= 2 ? null : (c) => _umschlag(c, 0.3));
    if (her < 5) {
      for (var i = 0; i < 4; i++) {
        final v = (t * 0.7 + i / 4) % 1;
        c.drawCircle(Offset(mitte - 48 + 30 * i - 16 * v, 0.4 - 3 * v), 1.4 + 3 * v, Paint()..color = Colors.white.withValues(alpha: 0.3 * (1 - v)));
      }
    }
    Bahn.bahndach(c, b, weg);
    blase(c, Offset(mitte + 17, -31), zitat(_brief), sanft(da, 1.4, 1.7), gross: schmal ? 2.7 : 3, links: schmal);
  }

  static void _umschlag(Canvas c, double winkel) => c
    ..save()
    ..rotate(winkel)
    ..drawRect(const Rect.fromLTRB(-2.4, -4, 3, 0.2), Paint()..color = _grau)
    ..drawPath(Path()..moveTo(-2.4, -4)..lineTo(0.3, -1.6)..lineTo(3, -4), strich(const Color(0xFF6A7482), 0.35))
    ..restore();

  // ------------------------------------------------------------------ Sie ist nur nicht da

  void _amWasser(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, f = a.fertigHer(5), weit = schmal ? 64.0 : 84.0, weg = weit * u, platz = weit + b.breit * (schmal ? 0.66 : 0.72);
    Jahr.himmel(c, b, const [Color(0xFF7FA9C4), Color(0xFFB9D0D6), Color(0xFFEAE6D4)]);
    for (final (x, y, g) in const [(20.0, 0.8, 1.6), (66.0, 0.9, 1.1), (112.0, 0.74, 1.8), (150.0, 0.86, 1.3)]) {
      Jahr.wolke(c, Offset(x - weg * 0.08 + t * 0.4, -b.hoch * y), g);
    }
    const ufer = -13.0;
    // Drüben: Kräne, Schornsteine, ein sehr großes Schiff.
    c
      ..save()
      ..translate(-weg * 0.22, 0);
    c.drawRect(Rect.fromLTRB(-60, ufer - 4, b.breit + 120, ufer + 1), Paint()..color = const Color(0xFF7C96A0));
    for (final (i, x) in const [8.0, 34.0, 78.0, 118.0, 140.0].indexed) {
      _kran(c, Offset(x, ufer - 3), 1 + 0.2 * (i % 3), i.isEven ? const Color(0xFFB2564A) : const Color(0xFF5A7E94), t + i);
    }
    final sx = 52.0 + t * 0.5;
    c.drawPath(Path()..moveTo(sx, ufer - 5)..lineTo(sx + 52, ufer - 5)..lineTo(sx + 48, ufer + 2)..lineTo(sx + 4, ufer + 2)..close(), Paint()..color = const Color(0xFF4A3A44));
    for (var i = 0; i < 9; i++) {
      for (var k = 0; k < 2 + (i * 7 % 3); k++) {
        c.drawRect(Rect.fromLTWH(sx + 11 + i * 4.1, ufer - 7.6 - k * 2.6, 3.9, 2.4), Paint()..color = const [Color(0xFFC0693C), Color(0xFF4C7A9A), Color(0xFFD1A93C), Color(0xFF6A8A5A)][(i * 3 + k) % 4]);
      }
    }
    c
      ..drawRect(Rect.fromLTWH(sx + 4, ufer - 13, 6, 8), Paint()..color = const Color(0xFFF7F0DF))
      ..restore();
    Jahr.wasser(c, b, ufer, t, oben: const Color(0xFFA2C2C6), unten: const Color(0xFF3F6E80), weg: weg * 0.6);
    c
      ..save()
      ..translate(-weg, 0);
    // Zwei andere Barkassen liegen da, wo sie hingehören.
    if (weg < 70) _barkasse(c, Offset(schmal ? 24 : 34, 0.6 * math.sin(t * 1.2)), const Color(0xFF2F5D7C));
    if (!schmal && weg < 120) _barkasse(c, Offset(94, 0.6 * math.sin(t * 1.1 + 2)), const Color(0xFF8A3B34));
    c.restore();
    // Der Kai, und eine Lücke mit Platz für genau ein Schiff.
    final holz = const Color(0xFF9A7A58);
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), [holz, mische(holz, const Color(0xFF2A2430), 0.55), const Color(0xFF17131A)], const [0, 0.42, 1]);
    for (var i = ((weg - 60) / 5.4).floor(); i * 5.4 - weg < b.breit + 60; i++) {
      c.drawLine(Offset(i * 5.4 - weg, 0), Offset((i * 5.4 - weg - b.breit / 2) * 1.5 + b.breit / 2, b.tief), strich(const Color(0x33241810), 0.5));
    }
    c
      ..drawRect(Rect.fromLTRB(-60, -0.8, b.breit + 60, 0.8), Paint()..color = mische(holz, Colors.white, 0.24))
      ..save()
      ..translate(-weg, 0);
    for (var x = -14.0; x < platz + 60; x += 40) {
      if ((x - platz).abs() < 19) continue;
      _poller(c, Offset(x, 1));
    }
    _poller(c, Offset(platz - 18, 1));
    _poller(c, Offset(platz + 18, 1));
    // Das Tau hängt ins Wasser. Daran hängt niemand.
    c
      ..drawPath(Path()..moveTo(platz - 17, -3.4)..quadraticBezierTo(platz - 9, 1.4 + 0.4 * math.sin(t), platz - 8, -3)..quadraticBezierTo(platz - 7.4, -5.4, platz - 7, -6.4), strich(const Color(0xFFD9C08A), 0.9))
      ..drawOval(Rect.fromCenter(center: Offset(platz - 7, -6.4), width: 5 + 2 * math.sin(t * 2), height: 1.4), strich(const Color(0x99FFFFFF), 0.35));
    // Das Schild steht noch da.
    c
      ..drawRect(Rect.fromLTRB(platz - 0.7, -17, platz + 0.7, 1), Paint()..color = const Color(0xFF5E4636))
      ..drawRRect(RRect.fromLTRBR(platz - 12, -28, platz + 12, -14.6, const Radius.circular(0.8)), Paint()..color = const Color(0xFFF7F0DF))
      ..drawRRect(RRect.fromLTRBR(platz - 11.2, -27.2, platz + 11.2, -15.4, const Radius.circular(0.6)), strich(const Color(0xFF2F5D7C), 0.5));
    schreibe(c, l.ankunft_g16_schild, Offset(platz, -22.6), gross: 3, farbe: const Color(0xFF2F5D7C), stil: _titel, breite: 22);
    c
      ..drawPath(Path()..moveTo(platz, -16.2)..lineTo(platz - 1.6, -18.2)..lineTo(platz + 1.6, -18.2)..close(), Paint()..color = const Color(0xFFB2333C))
      ..restore();
    // Möwen: zwei in der Luft, eine auf dem Schild.
    for (var i = 0; i < 3; i++) {
      final w = t * (0.3 + 0.1 * i) + i * 2, o = Offset(b.breit * (0.3 + 0.3 * i) + 16 * math.cos(w), -b.hoch * (0.6 + 0.1 * i) + 5 * math.sin(w * 1.7)), s = 1.8 * math.sin(t * 5 + i * 2);
      c.drawPath(Path()..moveTo(o.dx - 4, o.dy - s)..quadraticBezierTo(o.dx - 2, o.dy - 1.6 - s * 0.4, o.dx, o.dy)..quadraticBezierTo(o.dx + 2, o.dy - 1.6 - s * 0.4, o.dx + 4, o.dy - s), strich(Colors.white, 0.8));
    }
    final mw = Offset(platz - weg + 7, -28);
    c
      ..drawOval(Rect.fromCenter(center: mw + const Offset(0, -1.9), width: 5.4, height: 2.6), Paint()..color = const Color(0xFFF7F7F2))
      ..drawPath(Path()..moveTo(mw.dx - 0.4, mw.dy - 2.4)..lineTo(mw.dx + 4, mw.dy - 2)..lineTo(mw.dx + 0.4, mw.dy - 1.2)..close(), Paint()..color = _grau)
      ..drawCircle(mw + Offset(-2.4, -3.6 + 0.2 * math.sin(t * 3)), 1.1, Paint()..color = const Color(0xFFF7F7F2))
      ..drawLine(mw + const Offset(-3.4, -3.5), mw + const Offset(-4.6, -3.2), strich(const Color(0xFFE0922E), 0.5));
    // Ihr vier.
    final du = b.breit * (schmal ? 0.17 : 0.2), ab = schmal ? 9.4 : 12.0, milo = du + ab * 3 + (schmal ? 0 : 2);
    Leute.enzo.male(c, Offset(du + ab, 2.2), zeit: t, weg: weg, tempo: a.tempo * 0.8, andere: const Offset(-2.4, -9.6), inDerAnderen: (c) => _koffer(c, f: const Color(0xFF3F5A6E)), nickt: f > 0 ? -0.04 : 0);
    Leute.marlies.male(c, Offset(du + ab * 2, 2.8), zeit: t, weg: weg, tempo: a.tempo * 0.8, andere: const Offset(-1, -10), inDerAnderen: _handtasche, nickt: f > 0.8 ? 0.16 : 0);
    Leute.milo.male(c, Offset(milo, 3.4), zeit: t, weg: weg, tempo: a.tempo, hand: f > 0.4 ? const Offset(8.4, -19.6) : null, nickt: f > 0.4 ? -0.08 : 0, hutDafuer: (c) => _schirmmuetze(c, const Color(0xFF3F7A56)));
    c
      ..save()
      ..translate(du, 4.2);
    _du.male(c, weg: weg, tempo: a.tempo * 0.8, licht: 1, zeit: t, nickt: f > 1.2 ? 0.08 * math.sin(t * 2) : 0);
    c.restore();
  }

  static void _kran(Canvas c, Offset o, double g, Color f, double t) {
    final p = strich(f, 0.9 * g), hin = 2 * math.sin(t * 0.3);
    c
      ..drawLine(o + Offset(-3 * g, 0), o + Offset(-1.4 * g, -17 * g), p)
      ..drawLine(o + Offset(3 * g, 0), o + Offset(1.4 * g, -17 * g), p)
      ..drawLine(o + Offset(-2.4 * g, -7 * g), o + Offset(2.4 * g, -7 * g), p)
      ..drawLine(o + Offset(-9 * g, -17 * g), o + Offset(15 * g, -17 * g), p)
      ..drawLine(o + Offset(0, -23 * g), o + Offset(14 * g, -17 * g), strich(f, 0.4 * g))
      ..drawLine(o + Offset(0, -23 * g), o + Offset(-8 * g, -17 * g), strich(f, 0.4 * g))
      ..drawLine(o + Offset(0, -23 * g), o + Offset(0, -17 * g), p)
      ..drawLine(o + Offset((9 + hin) * g, -17 * g), o + Offset((9 + hin) * g, -10 * g), strich(f, 0.3 * g))
      ..drawRect(Rect.fromCenter(center: o + Offset((9 + hin) * g, -9 * g), width: 4 * g, height: 2 * g), Paint()..color = const Color(0xFFD1A93C));
  }

  static void _barkasse(Canvas c, Offset o, Color f) {
    c
      ..drawPath(Path()..moveTo(o.dx - 19, o.dy - 6.4)..quadraticBezierTo(o.dx + 14, o.dy - 5, o.dx + 21, o.dy - 8.6)..quadraticBezierTo(o.dx + 17, o.dy + 1, o.dx + 12, o.dy + 2)..lineTo(o.dx - 17, o.dy + 2)..close(), Paint()..color = f)
      ..drawPath(Path()..moveTo(o.dx - 19, o.dy - 6.4)..quadraticBezierTo(o.dx + 14, o.dy - 5, o.dx + 21, o.dy - 8.6), strich(const Color(0xFFF7F0DF), 0.9))
      ..drawRect(Rect.fromLTRB(o.dx - 13, o.dy - 13.4, o.dx + 9, o.dy - 6), Paint()..color = const Color(0xFFF7F0DF))
      ..drawRect(Rect.fromLTRB(o.dx - 14.4, o.dy - 14.8, o.dx + 11, o.dy - 13.2), Paint()..color = mische(f, Colors.black, 0.3));
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(o.dx - 11.4 + i * 5, o.dy - 12, 3.8, 3.6), Paint()..color = const Color(0xFF6F8EA4));
    }
    c
      ..drawLine(o + const Offset(12, -7), o + const Offset(12, -21), strich(const Color(0xFF5E4636), 0.6))
      ..drawPath(Path()..moveTo(o.dx + 12, o.dy - 21)..lineTo(o.dx + 18, o.dy - 19.4)..lineTo(o.dx + 12, o.dy - 17.6)..close(), Paint()..color = const Color(0xFFB2333C));
  }

  static void _poller(Canvas c, Offset o) => c
    ..drawRect(Rect.fromLTRB(o.dx - 1.5, o.dy - 5, o.dx + 1.5, o.dy + 0.6), Paint()..color = const Color(0xFF3A3640))
    ..drawRRect(RRect.fromLTRBR(o.dx - 2.4, o.dy - 6, o.dx + 2.4, o.dy - 4.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF4E4A56));
}
