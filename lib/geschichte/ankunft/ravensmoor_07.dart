import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Ravensmoor, eine Stunde Abwasch: Pell spült jede Tasse zweimal, das ganze Haus hört zu, und die Katze hat einen blauen Bart.
class AnkunftJedeTasse extends Ankunftsbild {
  AnkunftJedeTasse(super.look);

  static const _spuelen = 0, _loeffel = 1, _kerben = 2, _nein = 3;

  @override
  List<String> get atmo => const ['atmo_salon', 'atmo_salon', 'atmo_moor', 'atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_ra7_spuelen, Icons.water_drop_outlined, mal: 4, pause: 0.95, klang: (n) {
      Klang.instanz.einmal('szene_tassespuelt', laut: 0.9, tonhoehe: 0.92 + 0.045 * n);
    })),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.treffen((l) => l.ankunft_ra7_loeffel, Icons.flatware_rounded, mal: 2, takt: 1.9, klang: (_) => Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.35))),
    const Augenblick(zeile: 2, nach: 2, schnitt: true),
    Augenblick(zeile: 3, nach: 1.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_ra7_notieren, Icons.edit_outlined, mal: 3, ab: 1.4, pause: 0.9, klang: (_) => Klang.instanz.spiele('stift', varianten: 3, laut: 0.7))),
    Augenblick(zeile: 4, nach: 2.4, tat: Tat.tippen((l) => l.ankunft_ra7_katze, Icons.pets_rounded, mal: 2, ab: 0.8, pause: 1, klang: (n) => Klang.instanz.einmal('szene_katzeputzt', laut: 0.9, tonhoehe: n == 1 ? 1 : 0.95))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _spuelen:
        _maleSpuelen(c, b, a);
      case _loeffel:
        _maleLoeffel(c, b, a);
      case _kerben:
        _maleKerben(c, b, a);
      case _nein:
        _maleNein(c, b, a);
      default:
        _maleKatze(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Zweimal

  void _maleSpuelen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.35 : 1.05), m = b.breit / 2, t = a.zeit, u = stoss(a.seit, 0.8), stunde = 7 + (a.mal == 0 ? 0.0 : (a.mal - 1 + sanft(a.seit, 0, 0.8)) / 4);
    // Die Küche: weiße Kacheln, Kupfer an der Wand.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, 1), Paint()..color = const Color(0xFFCFC3A8));
    c.drawRect(Rect.fromLTRB(-2, -30, b.breit + 2, 0.6), Paint()..color = const Color(0xFFEFE8D8));
    final fuge = strich(const Color(0xFFD5CBB6), 0.35);
    for (var y = -30.0; y < 0; y += 5) {
      c.drawLine(Offset(-2, y), Offset(b.breit + 2, y), fuge);
      for (var x = (m % 5) - 5 + (y % 10 == 0 ? 0 : 2.5); x < b.breit + 2; x += 5) {
        c.drawLine(Offset(x, y), Offset(x, y + 5), fuge);
      }
    }
    c.drawRect(Rect.fromLTRB(-2, -31, b.breit + 2, -29.6), Paint()..color = const Color(0xFF3F6A5E));
    Villa.boden(c, b, hell: 0.75);
    // Töpfe an der Stange.
    c.drawLine(Offset(m - 58, -47), Offset(m - 22, -47), strich(const Color(0xFF6E5A4A), 0.7));
    for (final (i, x) in [m - 53, m - 43, m - 33.0].indexed) {
      final r = 3.6 - 0.5 * i;
      c
        ..drawLine(Offset(x, -47), Offset(x, -42), strich(const Color(0xFF8A5A34), 0.8))
        ..drawCircle(Offset(x, -42 + r), r, Paint()..color = const Color(0xFFC57A42))
        ..drawCircle(Offset(x - 0.8, -42.6 + r), r * 0.55, strich(const Color(0xFFE6A56C), 0.5));
    }
    // Die Küchenuhr: Eine Stunde vergeht.
    final uhr = Offset(m + 1, -44);
    c
      ..drawCircle(uhr, 6.4, Paint()..color = const Color(0xFF3F6A5E))
      ..drawCircle(uhr, 5.4, Paint()..color = const Color(0xFFFBF5E6));
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      c.drawLine(uhr + Offset(math.sin(w), -math.cos(w)) * 4.4, uhr + Offset(math.sin(w), -math.cos(w)) * 5, strich(Villa.tinte, 0.4));
    }
    final hw = stunde * math.pi / 6, mw = stunde * 2 * math.pi;
    c
      ..drawLine(uhr, uhr + Offset(math.sin(hw), -math.cos(hw)) * 2.8, strich(Villa.tinte, 0.8))
      ..drawLine(uhr, uhr + Offset(math.sin(mw), -math.cos(mw)) * 4.2, strich(Villa.tinte, 0.5));

    // Die Bank mit der Spülwanne.
    final wanne = Offset(m - 4, -11);
    void tasse(Offset o, double winkel, double nass) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(winkel);
      Haus.tasse(c, const Offset(0, 1.6), const Color(0xFFFBF6E8));
      c.restore();
      for (var i = 0; i < 3 && nass > 0; i++) {
        final h = (t * 1.6 + i / 3) % 1;
        c.drawCircle(o + Offset(-1.6 + 1.6 * i, 2 + 6 * h), 0.35 * nass, Paint()..color = const Color(0xFF8FB9CC).withValues(alpha: 1 - h));
      }
    }

    // Beim Spülen taucht die Hand ein, dazwischen hält er die Tasse gegen das Licht.
    final nr = a.mal == 0 ? 0 : (a.mal - 1) ~/ 2, taucht = u, hand = Offset(7 + 0.5 * math.sin(t * 9) * taucht, -20 + 6.4 * taucht);
    Villa.pell.male(c, Offset(m + 11, 0.4), zeit: t, links: true, licht: 1, beugt: 0.07 + 0.07 * taucht, nickt: 0.1 - 0.16 * (1 - taucht), hand: hand, andere: Offset(5.6, -13.4 + 0.4 * math.sin(t * 9) * taucht), inDerHand: (c) {
      c
        ..save()
        ..scale(-1, 1);
      Haus.tasse(c, const Offset(0, 1), const Color(0xFFFBF6E8));
      c.restore();
    });
    c
      ..drawRect(Rect.fromLTRB(m - 34, -9.4, m + 5, -7.4), Paint()..color = const Color(0xFFB07A4E))
      ..drawRect(Rect.fromLTRB(m - 32, -7.4, m - 29.4, 1.6), Paint()..color = const Color(0xFF8A5C3A))
      ..drawRect(Rect.fromLTRB(m + 0.4, -7.4, m + 3, 1.6), Paint()..color = const Color(0xFF8A5C3A))
      ..drawPath(Path()..moveTo(wanne.dx - 9, wanne.dy - 5)..lineTo(wanne.dx + 8, wanne.dy - 5)..lineTo(wanne.dx + 6.6, wanne.dy + 1.6)..lineTo(wanne.dx - 7.6, wanne.dy + 1.6)..close(), Paint()..color = const Color(0xFF7F98A6))
      ..drawRect(Rect.fromLTRB(wanne.dx - 9.6, wanne.dy - 5.6, wanne.dx + 8.6, wanne.dy - 4.6), Paint()..color = const Color(0xFFA9C0CB));
    // Schaum und Spritzer.
    for (var i = 0; i < 9; i++) {
      c.drawCircle(Offset(wanne.dx - 7.6 + i * 1.9, wanne.dy - 5.7 - 0.6 * wuerfel(i) - 0.3 * math.sin(t * 2 + i)), 0.8 + 0.7 * wuerfel(i + 3), Paint()..color = Colors.white.withValues(alpha: 0.92));
    }
    if (a.seit < 0.7 && a.mal > 0) {
      for (var i = 0; i < 7; i++) {
        final w = -math.pi * (0.15 + 0.7 * i / 6), h = a.seit / 0.7, o = Offset(wanne.dx + 3, wanne.dy - 6) + Offset(math.cos(w) * 11 * h, math.sin(w) * 13 * h + 12 * h * h);
        c.drawCircle(o, 0.55 * (1 - h * 0.6), Paint()..color = const Color(0xFF8FC4DC));
      }
    }
    // Was fertig ist, steht auf dem Tuch.
    c.drawRect(Rect.fromLTRB(m - 32, -10, m - 15, -9.3), Paint()..color = const Color(0xFFE9DDE0));
    for (var i = 0; i < 2; i++) {
      final fertig = a.mal > (i + 1) * 2 || a.mal == (i + 1) * 2 && a.seit > 0.75;
      if (fertig) tasse(Offset(m - 28 + i * 7.4, -11.4), 0, 0.6 * math.max(0, 1 - a.seit / 3));
    }
    // Er zählt mit.
    final wieOft = a.mal == 0 ? 0 : (a.mal - 1) % 2 + 1, schild = sanft(a.seit, 0.1, 0.35);
    if (wieOft > 0 && nr < 2) schreibe(c, '$wieOft×', Offset(m + 19, -36 - 1.6 * schild), gross: 7 + 2 * stoss(a.seit, 0.4), farbe: const Color(0xFF3F6A5E), alpha: schild);
    c.restore();
  }

  // ------------------------------------------------------------------ Das ganze Haus hört zu

  void _maleLoeffel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.2 : 1), m = b.breit / 2, t = a.zeit, offen = a.fertigHer(_loeffel) < 0, daneben = a.danebenSeit < 0.9 ? 1 - a.danebenSeit / 0.9 : 0.0, traf = a.mal > 0 ? stoss(a.seit, 0.6) : 0.0;
    Villa.raum(c, b, m, ton: const Color(0xFF7A2E3A), hell: 0.62);
    Villa.kamin(c, Offset(m + 48, 0), 0.4, t, hell: 0.6);
    Villa.ahne(c, Offset(m + 16, -40), 2, hell: 0.6, g: 1.1);
    Villa.ahne(c, Offset(m - 8, -40), 0, hell: 0.6, g: 1.1);
    // Die Pendeltür zur Küche, dahinter das helle Licht.
    Villa.tuer(c, Offset(m - 44, 0), auf: 0.24 + 0.05 * math.sin(t * 3), hell: 0.6, breit: 17, schein: 0.7, drin: (c, r) => c.drawRect(r, Paint()..color = const Color(0xFFF7ECCB)));
    // Jedes Plätschern läuft als Ring durch das Zimmer. Ist er bei dir, ist der gute Moment.
    final welle = offen ? a.pendel : a.pendel * math.max(0, 1 - a.fertigHer(_loeffel) * 0.5), kopf = Offset(m + 2, -21);
    for (var i = 0; i < 4; i++) {
      final r = 40 + 34 * welle - i * 13;
      if (r > 2) c.drawArc(Rect.fromCircle(center: Offset(m - 40, -12), radius: r), -0.75, 1.35, false, strich(const Color(0xFFA9D8EA).withValues(alpha: (0.62 - 0.13 * i) * (1 + 0.6 * traf)), 0.9 - 0.12 * i));
    }
    final zuckt = daneben * math.sin(t * 40) * 0.4, horcht = -0.12 - 0.04 * math.sin(t * 1.2);
    Villa.tilly.male(c, Offset(m - 24 + zuckt, 0.8), zeit: t, links: true, licht: 1, nickt: horcht, hand: const Offset(4, -14.4), andere: const Offset(4.4, -13.8), inDerHand: (c) {
      for (var i = 0; i < 4; i++) {
        c.drawRRect(RRect.fromLTRBR(-2.6, -1.6 - 1.5 * i, 4.4, -0.3 - 1.5 * i, const Radius.circular(0.5)), Paint()..color = i.isEven ? const Color(0xFFF7F1E4) : const Color(0xFFD9C7CC));
      }
    });
    if (b.breit > 90) {
      Villa.constance.male(c, Offset(m + 33 + zuckt, 0.6), zeit: t, links: true, licht: 1, nickt: horcht, hand: const Offset(2.4, -20.6));
      Villa.hobbs.male(c, Offset(m - 58, 0.8), zeit: t, licht: 0.95, nickt: horcht, hand: const Offset(3.4, -21), andere: const Offset(1, -11));
    }
    // Mr Crane hält die Zeitung, liest aber seit zehn Minuten dieselbe Zeile.
    Haus.stuhl(c, m + 22, links: true);
    Villa.crane.sitze(c, Offset(m + 22 + zuckt, 0.8), zeit: t, links: true, licht: 1, nickt: horcht, hand: const Offset(6, -16.4), andere: const Offset(5.4, -16.4), inDerHand: (c) => c
      ..drawPath(Path()..moveTo(-1.6, -5.6)..lineTo(4.2, -6.4)..lineTo(4.2, 2.4)..lineTo(-1.6, 3.2)..close(), Paint()..color = const Color(0xFFF1EAD6))
      ..drawLine(const Offset(-0.6, -3.6), const Offset(3.4, -4.1), strich(Villa.tinte, 0.7))
      ..drawLine(const Offset(-0.6, -1.4), const Offset(3.4, -1.9), strich(const Color(0x66201820), 0.35))
      ..drawLine(const Offset(-0.6, 0.2), const Offset(3.4, -0.3), strich(const Color(0x66201820), 0.35)));

    // Du, ein Teetisch und ein Löffel, der unendlich langsam zur Untertasse sinkt.
    c
      ..save()
      ..translate(m - 4 + zuckt, 0.8);
    Haus.stuhl(c, 0, boden: 0);
    final tief = offen ? (a.mal + (a.mal > 0 ? sanft(a.seit, 0, 0.4) - 1 : 0)) / 2 : 1.0;
    _du.sitze(c, licht: 1, zeit: 0, nickt: horcht + 0.2 * daneben, beugt: 0.05, hand: Offset(7.2, -18.4 + 4.6 * tief + 0.16 * math.sin(t * 17) * (offen ? 1 : 0)), inDerHand: tief >= 1 ? null : (c) => _malLoeffel(c));
    c.restore();
    Haus.tischchen(c, m + 1.4, m + 13);
    Haus.tasse(c, Offset(m + 9.4, -11.6), const Color(0xFFF7F1E2), dampf: 0.4, zeit: t);
    c.drawOval(Rect.fromLTRB(m + 1.8, -12.4, m + 6.8, -11.4), Paint()..color = Colors.white);
    if (tief >= 1) {
      c
        ..save()
        ..translate(m + 3.6, -12.4)
        ..rotate(-0.1);
      _malLoeffel(c);
      c.restore();
    }
    // Zu früh oder zu spät: Das Haus zuckt zusammen.
    if (daneben > 0) {
      for (var i = 0; i < 6; i++) {
        final w = -math.pi * (0.1 + 0.8 * i / 5), o = Offset(m + 4.6, -13) + Offset(math.cos(w), math.sin(w)) * (3 + 5 * (1 - daneben));
        c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * 2.6, strich(const Color(0xFFFFE29A).withValues(alpha: daneben), 0.7));
      }
    } else if (traf > 0) {
      schein(c, kopf + const Offset(2, 8), 9, const Color(0xFFA9D8EA), 0.5 * traf);
    }
    c.restore();
  }

  static void _malLoeffel(Canvas c) => c
    ..drawLine(const Offset(-0.4, -0.3), const Offset(3.4, 0.4), strich(const Color(0xFFCFD5DB), 0.5))
    ..drawOval(const Rect.fromLTRB(3, -0.3, 5.2, 1), Paint()..color = const Color(0xFFCFD5DB));

  // ------------------------------------------------------------------ Fünf von sechs

  void _maleKerben(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, da = a.her(_kerben), breit = b.breit > 100;
    Villa.flut(c, Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief * 0.6), t, frei: 5, pegel: breit ? 0.64 : 0.82);
    // Ganz hinten, noch kaum größer als eine Fliege: das Boot mit der blauen Laterne.
    final h = -b.hoch - 1 + (b.tief * 0.6 + b.hoch + 1) * 0.5, w = m - (breit ? 34 : 24) + da * 0.4;
    c
      ..save()
      ..translate(w, h + 1.4)
      ..scale(0.22);
    Villa.kahn(c, Offset.zero, t, (c) {
      Villa.silas.male(c, const Offset(-8, -4), zeit: t, hand: const Offset(4, -14));
      Villa.pim.sitze(c, const Offset(10, -2), zeit: t, licht: 1);
      c.drawLine(const Offset(22, -8), const Offset(22, -24), strich(const Color(0xFF3A3038), 1.4));
      schein(c, const Offset(22, -26), 14, const Color(0xFF6AB0F0), 0.7 + 0.3 * math.sin(t * 5));
      c.drawCircle(const Offset(22, -26), 2.4, Paint()..color = const Color(0xFF4A8AD8));
    }, schlag: (t * 0.6) % 1);
    c.restore();
    // Die Stufen vor dem Portal, darauf du.
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTRB(-2, 1.0 + 3.4 * i, b.breit + 2, b.tief + 1), Paint()..color = mische(const Color(0xFFC9BCA6), const Color(0xFF5A4E48), 0.28 * i));
      c.drawRect(Rect.fromLTRB(-2, 1.0 + 3.4 * i, b.breit + 2, 1.7 + 3.4 * i), Paint()..color = mische(const Color(0xFFE6DBC6), const Color(0xFF5A4E48), 0.28 * i));
    }
    c
      ..save()
      ..translate(m - (breit ? 4 : 1), 2.2);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.06, hand: Offset.lerp(const Offset(2, -11), const Offset(3.6, -23.6), sanft(da, 0.6, 1.2)));
    c.restore();
  }

  // ------------------------------------------------------------------ Ein Nein

  void _maleNein(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.3 : 1), m = b.breit / 2, t = a.zeit;
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF5E3B2A));
    for (var y = -b.hoch - 1; y < b.tief; y += 9) {
      c.drawLine(Offset(-2, y), Offset(b.breit + 2, y + 1.5), strich(const Color(0xFF4A2D20), 0.5));
    }
    c
      ..save()
      ..translate(m, -20)
      ..rotate(-0.045)
      ..drawRRect(RRect.fromLTRBR(-26, -23.4, 28, 23.4, const Radius.circular(1.6)), Paint()..color = const Color(0x55000000))
      ..drawRRect(RRect.fromLTRBR(-27, -24.4, 27, 22, const Radius.circular(1.6)), Paint()..color = const Color(0xFF2F4A44))
      ..drawRRect(RRect.fromLTRBR(-26, -23.4, 26, 21, const Radius.circular(1)), Paint()..color = const Color(0xFFF5EEDB));
    for (var y = -14.0; y < 20; y += 5.2) {
      c.drawLine(Offset(-24, y), Offset(24, y), strich(const Color(0xFFD9CDB4), 0.25));
    }
    for (var x = -21.0; x < 24; x += 6) {
      c.drawCircle(Offset(x, -21.4), 0.9, Paint()..color = const Color(0xFF5E3B2A));
      c.drawArc(Rect.fromCircle(center: Offset(x, -23), radius: 1.6), math.pi * 0.6, math.pi * 1.5, false, strich(const Color(0xFFB4BBC4), 0.45));
    }
    final da = sanft(a.her(_nein), 0.3, 1.1);
    schreibe(c, l.ankunft_ra7_nein, const Offset(0, -10.5), gross: 9.5, farbe: Villa.tinte, alpha: da, winkel: -0.03);
    c.drawPath(Path()..moveTo(-12, -4.4)..quadraticBezierTo(0, -2.8, 12 * da, -4.8), strich(const Color(0xFFB2333C).withValues(alpha: da), 0.7));

    // Drei Dinge und drei Fragezeichen, mit dem Bleistift gezeichnet.
    final stift = strich(const Color(0xFF3A3540), 0.55);
    for (final (i, x) in const [-16.0, 0.0, 16.0].indexed) {
      final w = a.mal > i + 1 ? 1.0 : a.mal == i + 1 ? sanft(a.seit, 0, 0.75) : 0.0;
      if (w <= 0) continue;
      c
        ..save()
        ..translate(x, 8);
      final p = switch (i) {
        0 => Path()
          ..addOval(Rect.fromCircle(center: const Offset(0, 1.6), radius: 3.4))
          ..addOval(Rect.fromCircle(center: const Offset(0, 1.6), radius: 2.5))
          ..moveTo(-2, -2.2)
          ..lineTo(0, -5)
          ..lineTo(2, -2.2)
          ..close(),
        1 => Path()
          ..moveTo(-5.4, 4.6)
          ..lineTo(3.4, -3.2)
          ..quadraticBezierTo(5, -4.8, 6, -5.6)
          ..quadraticBezierTo(5.4, -3.6, 4.4, -2)
          ..lineTo(-4.4, 5.6)
          ..close()
          ..moveTo(-4.4, 2.2)
          ..lineTo(-1.6, 5.2),
        _ => Path()
          ..moveTo(-3.4, 5.4)
          ..lineTo(-3.4, 0)
          ..quadraticBezierTo(-6, -2, -4.6, -3)
          ..quadraticBezierTo(-3.6, -3.4, -2.6, -1.6)
          ..lineTo(-2.4, -5)
          ..quadraticBezierTo(-1.4, -6, -0.8, -4.8)
          ..quadraticBezierTo(0.2, -6.4, 0.9, -4.8)
          ..quadraticBezierTo(2, -5.8, 2.4, -4)
          ..lineTo(2.2, 5.4)
          ..close()
          ..moveTo(-3.4, 3.4)
          ..lineTo(2.2, 3.4),
      };
      for (final z in p.computeMetrics()) {
        c.drawPath(z.extractPath(0, z.length * w), stift);
      }
      if (w > 0.7) schreibe(c, '?', const Offset(6.6, -5.4), gross: 6, farbe: const Color(0xFFB2333C), alpha: (w - 0.7) / 0.3, winkel: 0.12);
      c.restore();
    }
    // Der Bleistift wandert mit.
    final ziel = a.mal == 0 ? Offset(14, -6 + 0.4 * math.sin(t * 2)) : Offset(-16.0 + 16 * (a.mal - 1) + 3 * math.cos(a.seit * 14) * (a.seit < 0.75 ? 1 : 0) + 4, 9 + 3 * math.sin(a.seit * 11) * (a.seit < 0.75 ? 1 : 0));
    c
      ..translate(ziel.dx, ziel.dy)
      ..rotate(0.7)
      ..drawPath(Path()..moveTo(0, 0)..lineTo(3, -1.1)..lineTo(3, 1.1)..close(), Paint()..color = const Color(0xFFE6C79A))
      ..drawPath(Path()..moveTo(0, 0)..lineTo(1.2, -0.45)..lineTo(1.2, 0.45)..close(), Paint()..color = Villa.tinte)
      ..drawRect(const Rect.fromLTRB(3, -1.1, 22, 1.1), Paint()..color = const Color(0xFFD9A02C))
      ..drawRect(const Rect.fromLTRB(3, -0.35, 22, 0.35), Paint()..color = const Color(0xFFF0BE54))
      ..drawRect(const Rect.fromLTRB(22, -1.1, 24.6, 1.1), Paint()..color = const Color(0xFFC05A5A))
      ..restore();
    c.restore();
  }

  // ------------------------------------------------------------------ Die Katze

  void _maleKatze(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.5 : 1.15), m = b.breit / 2, t = a.zeit, krault = a.mal > 0 ? 1 - sanft(a.seit, 0.9, 1.6) : 0.0, fuss = m - 6;
    Villa.raum(c, b, m, hell: 0.7);
    Villa.ahne(c, Offset(m - 22, -36), 1, hell: 0.7);
    if (b.breit > 90) Villa.standuhr(c, Offset(m - 38, 0), 8, pendel: math.sin(t * 2.6), hell: 0.75);
    Villa.treppe(c, fuss, 14, hell: 0.75);
    Villa.gelaender(c, fuss + 10, 14, hell: 0.75);
    // Du hockst davor.
    c
      ..save()
      ..translate(m - 14, 1.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.34, nickt: 0.1, hand: Offset(11.4 + 1.4 * math.sin(t * 7) * krault, -13.4 + 2 * krault + 0.8 * math.cos(t * 7) * krault), andere: const Offset(2, -11));
    c.restore();
    _malKatze(c, Offset(fuss + 7, -3), t, krault, putzt: a.mal == 0 ? 1 : sanft(a.seit, 2, 2.6));
    // So klingt eine zufriedene Katze, wenn man sie sehen könnte.
    if (a.mal > 0) {
      for (var i = 0; i < 3; i++) {
        final h = (t * 0.5 + i / 3) % 1, o = Offset(fuss + 13 + 3 * i + 5 * h, -15 - 9 * h), p = Path()..moveTo(o.dx - 2, o.dy);
        for (var k = 0; k <= 8; k++) {
          p.lineTo(o.dx - 2 + k * 0.6, o.dy + 0.7 * math.sin(k * 1.6 + t * 9));
        }
        c.drawPath(p, strich(Villa.papier.withValues(alpha: math.sin(h * math.pi) * (0.35 + 0.6 * krault)), 0.5));
      }
    }
    c.restore();
  }

  /// Grau, sitzend, nach links schauend, mit einem Bart in Tintenblau. [o] ist die Mitte unten.
  static void _malKatze(Canvas c, Offset o, double t, double krault, {double putzt = 0}) {
    const fell = Color(0xFF8D8A94), tief = Color(0xFF6E6B76), hell = Color(0xFFD9D5DC), blau = Color(0xFF2F4FA8);
    final leckt = putzt * (0.5 + 0.5 * math.sin(t * 5));
    c
      ..save()
      ..translate(o.dx, o.dy)
      // Der Schwanz schlägt langsam.
      ..drawPath(Path()..moveTo(3.4, -1)..quadraticBezierTo(8.4, -0.6, 7.6 + 0.8 * math.sin(t * 1.4), -4.4)..quadraticBezierTo(7.4, -6, 8.8 + 1.2 * math.sin(t * 1.4), -6.6), strich(tief, 1.7))
      ..drawPath(Path()..moveTo(-2.6, 0)..cubicTo(-3.4, -4, -2.6, -7, -0.6, -8.2)..cubicTo(3.4, -7.4, 5.2, -3.4, 4.6, 0)..close(), Paint()..color = fell)
      ..drawPath(Path()..moveTo(-2.4, -0.4)..quadraticBezierTo(-2.8, -4, -1.4, -7)..quadraticBezierTo(-0.4, -4, -0.9, -0.2)..close(), Paint()..color = hell)
      ..drawOval(const Rect.fromLTRB(-3.6, -1.2, -0.6, 0.2), Paint()..color = hell);
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(2 + 0.9 * i, -6.4 + 1.6 * i), Offset(3.2 + 0.7 * i, -4.6 + 1.5 * i), strich(tief, 0.5));
    }
    // Kopf: Beim Putzen geht er zur Pfote, beim Kraulen schmiegt er sich an.
    c
      ..translate(-1.8 - 0.6 * krault, -9.4 + 1.1 * leckt - 0.5 * krault)
      ..rotate(-0.16 * leckt + 0.22 * krault * (1 + 0.2 * math.sin(t * 7)))
      ..drawPath(Path()..moveTo(-2.6, -1)..lineTo(-2.4, -4.4)..lineTo(-0.4, -2.6)..close(), Paint()..color = fell)
      ..drawPath(Path()..moveTo(0.4, -2.6)..lineTo(2.2, -4.2)..lineTo(2.6, -1)..close(), Paint()..color = fell)
      ..drawOval(const Rect.fromLTRB(-3.1, -3, 3, 2.2), Paint()..color = fell)
      // Der Bart.
      ..drawPath(Path()..moveTo(-3, 0.2)..quadraticBezierTo(-3.3, 2.6, -2.2, 3.6)..lineTo(-1.6, 2.9)..lineTo(-0.9, 3.9)..lineTo(-0.2, 2.8)..lineTo(0.7, 3.2)..quadraticBezierTo(1.4, 1.6, 0.9, 0.4)..quadraticBezierTo(-1, 1.2, -3, 0.2)..close(), Paint()..color = blau)
      ..drawPath(Path()..moveTo(-2.1, -0.1)..lineTo(-1.1, -0.1)..lineTo(-1.6, 0.6)..close(), Paint()..color = const Color(0xFFE09AA0));
    if (krault > 0.3 || leckt > 0.6) {
      c
        ..drawArc(const Rect.fromLTRB(-2.7, -1.6, -1.5, -0.6), 0.2, 2.7, false, strich(Villa.tinte, 0.3))
        ..drawArc(const Rect.fromLTRB(-0.3, -1.6, 0.9, -0.6), 0.2, 2.7, false, strich(Villa.tinte, 0.3));
    } else {
      for (final x in const [-2.1, 0.3]) {
        c
          ..drawOval(Rect.fromCenter(center: Offset(x, -1), width: 1.1, height: 1.2), Paint()..color = const Color(0xFFE8C84A))
          ..drawOval(Rect.fromCenter(center: Offset(x, -1), width: 0.35, height: 1), Paint()..color = Villa.tinte);
      }
    }
    for (final y in const [0.2, 0.9]) {
      c
        ..drawLine(Offset(-2.6, y), Offset(-5.4, y - 0.4 + y * 0.6), strich(hell, 0.2))
        ..drawLine(Offset(0.4, y), Offset(3.6, y - 0.4 + y * 0.6), strich(hell, 0.2));
    }
    c.restore();
    // Die Pfote, die gerade geputzt wird, auch schon ein wenig blau.
    if (putzt > 0.05) {
      c
        ..drawLine(o + const Offset(-1.6, -4), o + Offset(-4.4, -4.6 - 1.4 * leckt), strich(fell, 1.6))
        ..drawCircle(o + Offset(-4.6, -5.1 - 1.4 * leckt), 0.9, Paint()..color = mische(fell, blau, 0.45));
    }
  }
}
