import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'wueste.dart';

/// Das rote Siegel, Samstag, kurz vor sechs: ein Grammophon, dem die Luft ausgeht, ein Sonnenbrand mit Abfahrtszeiten,
/// Sand von gestern und drei Jahre Kittel.
class AnkunftNordfluegel extends Ankunftsbild {
  AnkunftNordfluegel(super.look);

  static const _fahrplan = 1, _sieb = 2, _kittel = 3;

  @override
  List<String> get atmo => const ['atmo_sternnacht', 'atmo_wueste', 'atmo_grabung', 'atmo_grabung'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.4, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg7_auslaufen, Icons.album_outlined, dauer: 4.8, ab: 1.6, klang: (n) {
      if (n.isOdd && n < 18) Klang.instanz.spiele('taste_spieluhr_69', varianten: 1, laut: 0.35, tonhoehe: 1.05 - 0.03 * n);
      if (n == 20) Klang.instanz.spiele('spule', varianten: 1, laut: 0.35, tonhoehe: 0.7);
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg7_abziehen, Icons.receipt_long_outlined, mal: 3, ab: 1.6, pause: 0.8, klang: (n) => Klang.instanz.spiele('kal_abriss', varianten: 3, laut: 0.35, tonhoehe: 1.1 + 0.06 * n))),
    Augenblick(zeile: 2, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg7_zusehen, Icons.grain_rounded, dauer: 3.8, ab: 0.8, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('ruettel', varianten: 1, laut: 0.3);
    })),
    Augenblick(zeile: 3, nach: 2.4, tat: Tat.tippen((l) => l.ankunft_sg7_erinnern, Icons.photo_library_outlined, mal: 3, ab: 1.2, pause: 0.9, klang: (n) => Klang.instanz.spiele('foto', varianten: 1, laut: 0.35, tonhoehe: 1 + 0.05 * n))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _fahrplan:
        _maleFahrplan(c, b, a);
      case _sieb || _kittel:
        _maleSieb(c, b, a);
      default:
        _maleGrammophon(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Moooond

  void _maleGrammophon(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.06), m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0), an = 1 - p;
    final sinkt = Curves.easeIn.transform(p), mx = m + (weit ? 34 : 17), mh = (weit ? 34.0 : 52.0) * (1 - sinkt) - 7 * sinkt;
    // Der Mond auf der Platte und der am Himmel gehen zusammen unter.
    Wueste.weite(c, b, 0, t, h: 0.75 * p + (f >= 0 ? 0.2 * sanft(f, 0, 1.4) : 0), mond: 1, mondx: mx, mondhoch: mh);
    if (weit) Wueste.zelt(c, m - 58, t, h: 0.7 * p, offen: 0, farbe: 1, sandhoch: 0.8);
    Wueste.sand(c, b, 0, h: 0.75 * p);
    Wueste.tafel(c, m - (weit ? 44 : 29), m + (weit ? 26 : 29), y: -8, boden: 6, h: 0.5 + 0.4 * p);
    // Das Grammophon: Kasten, Platte, Trichter, Kurbel.
    final gx = m - (weit ? 12 : 8), dreht = 5.2 * (t - 0) - (p > 0 ? 0 : 0), w = dreht * an * an;
    c
      ..save()
      ..translate(gx, -8.6)
      ..drawRRect(RRect.fromLTRBR(-11, -8, 11, 0, const Radius.circular(0.8)), Paint()..color = const Color(0xFF7A4028))
      ..drawRect(const Rect.fromLTRB(-9.6, -6.4, 9.6, -1.4), strich(const Color(0xFFB9774A), 0.5))
      ..drawRRect(RRect.fromLTRBR(-12, -9.2, 12, -7.6, const Radius.circular(0.6)), Paint()..color = const Color(0xFF99552F))
      ..drawOval(const Rect.fromLTRB(-9.4, -11.8, 9.4, -8.6), Paint()..color = const Color(0xFF1C1A26))
      ..drawOval(const Rect.fromLTRB(-6.6, -11.2, 6.6, -9), strich(const Color(0xFF3E3A50), 0.25))
      ..drawOval(const Rect.fromLTRB(-3, -10.7, 3, -9.5), Paint()..color = Wueste.rot);
    // Der Fleck auf dem Etikett zeigt, wie schnell sie sich noch dreht.
    c
      ..drawOval(Rect.fromCenter(center: Offset(math.cos(w) * 2, -10.1 + math.sin(w) * 0.35), width: 1.1, height: 0.5), Paint()..color = Wueste.creme)
      ..drawOval(Rect.fromCenter(center: Offset(math.cos(w) * 7.4, -10.2 + math.sin(w) * 1.2), width: 1.6, height: 0.4), Paint()..color = const Color(0x88FFFFFF))
      // Arm und Trichter.
      ..drawPath(Path()..moveTo(9.6, -9)..lineTo(9.6, -15)..quadraticBezierTo(7, -18, 4.4, -12), strich(Wueste.gold, 1))
      ..drawPath(Path()..moveTo(9, -14)..quadraticBezierTo(9.4, -22, 1, -27)..lineTo(-15, -25)..quadraticBezierTo(-13, -32, -8, -38)..lineTo(9, -31)..quadraticBezierTo(15, -24, 11, -14)..close(), Paint()..color = const Color(0xFFD9A441))
      ..save()
      ..translate(-11.6, -31.6)
      ..rotate(0.46)
      ..drawOval(const Rect.fromLTRB(-4.6, -8.6, 4.6, 8.6), Paint()..color = const Color(0xFFF2C964))
      ..drawOval(const Rect.fromLTRB(-3.4, -7, 3.4, 7), Paint()..color = const Color(0xFF9A6A28))
      ..drawOval(const Rect.fromLTRB(-1.6, -3.4, 2.4, 3.4), Paint()..color = const Color(0xFF5E3C18))
      ..restore();
    final kw = f >= 0 ? 1.8 : t * 0.9 * an;
    c
      ..drawLine(const Offset(12, -4), const Offset(14.4, -4), strich(const Color(0xFF8A92A0), 0.9))
      ..drawLine(const Offset(14.4, -4), Offset(14.4 + math.cos(kw) * 0.8, -4 + math.sin(kw) * 4), strich(const Color(0xFF8A92A0), 0.9))
      ..drawCircle(Offset(14.4 + math.cos(kw) * 0.8, -4 + math.sin(kw) * 4), 1, Paint()..color = const Color(0xFF5E3C18))
      ..restore();
    // Das Wort kommt aus dem Trichter, jedes Mal tiefer und breiter, bis es im Sand landet.
    final wort = RegExp('[„“](.+?)[“”]').firstMatch(saetze[0])?.group(1) ?? '';
    if (wort.length > 2) {
      final vokal = wort[1], n = f >= 0 ? 0 : 3;
      for (var i = 0; i < n; i++) {
        final q = (t * (0.5 - 0.3 * p) + i / 3) % 1, lang = 1 + (p * 7).floor(), text = '${wort[0]}${vokal * lang}${wort.substring(2)}';
        final o = weit ? Offset(gx - 16 - 24 * q, -41 - 6 * q * an + 40 * q * q * p) : Offset(gx - 9 + 5 * q, -43 - 15 * q * an - 4 * q);
        schreibe(c, text, o, gross: 3 + 2.6 * q, farbe: mische(Wueste.creme, const Color(0xFF9FB3FF), p), stil: const TextStyle(fontFamily: MSchriftFamilie.titel), alpha: math.sin(q * math.pi) * (1 - sanft(p, 0.9, 1)));
      }
    }
    // Du liegst unter der Tafel und hörst zu.
    final dx = m + (weit ? 12 : 12);
    c
      ..save()
      ..translate(dx, 7);
    _du.sitze(c, licht: 0.7 + 0.2 * p, zeit: t, sitz: 1.4, beugt: 0.28, nickt: 0.2 + 0.03 * math.sin(t * 1.4), augenZu: p < 0.96, amKopf: Wueste.nase);
    c.restore();
    c.restore();
  }

  // ------------------------------------------------------------------ Wie ein alter Fahrplan

  void _maleFahrplan(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Wueste.weite(c, b, 0, t, h: 1, fels: true);
    Wueste.sand(c, b, 0, h: 1);
    final gx = m - (weit ? 26 : 9), gy = weit ? -26.0 : -40.0, g = weit ? 1.7 : 1.3, zuckt = n > 0 ? stoss(da, 0.4) : 0.0;
    Nachtzug.gesicht(c, Offset(gx, gy - 1.2 * zuckt), look, t, g: g, rot: 0.9 - 0.25 * n, zu: 0.35 * zuckt + ((t % 4) < 0.14 ? 1 : 0), mund: 0.5 * zuckt);
    // Auf Nase und Wangen steht noch, was weg will. Ein Streifen nach dem anderen wird ein Stück Fahrplan.
    const wo = [Offset(-5.4, 4.6), Offset(5.4, 4.6), Offset(0, 3.8)];
    const zeiten = [['06:10', '07:40', '08:15'], ['11:05', '12:30', '—'], ['19:05', '21:50', '23:15']];
    for (var i = 0; i < 3; i++) {
      final von = Offset(gx, gy) + wo[i] * g, z = n > i ? (n == i + 1 ? sanft(da, 0, 0.7) : 1.0) : 0.0;
      if (z <= 0) {
        c
          ..save()
          ..translate(von.dx, von.dy)
          ..rotate(0.3 * (i - 1))
          ..drawRRect(RRect.fromLTRBR(-1.7 * g, -0.7 * g, 1.7 * g, 0.7 * g, const Radius.circular(0.5)), Paint()..color = const Color(0xFFF3B8A6))
          ..drawPath(Path()..moveTo(1.7 * g, -0.6 * g)..quadraticBezierTo(2.6 * g, -1.4 * g - 0.3 * math.sin(t * 3 + i), 2 * g, -1.8 * g), strich(const Color(0xFFFFE3D4), 0.7))
          ..restore();
        continue;
      }
      final nach = weit ? Offset(m + 18 + i * 21.0, -28 + (i == 1 ? 5 : 0)) : Offset(m + 17, -60 + i * 21.0), q = Curves.easeOutBack.transform(z), o = Offset.lerp(von, nach, q)! + Offset(0, 0.5 * math.sin(t * 1.3 + i)), gr = 0.16 + 0.84 * q;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.09 * (i - 1) + 0.05 * math.sin(t + i) + (1 - z) * 0.8)
        ..scale((weit ? 1.24 : 1) * gr);
      final blatt = Path()..moveTo(-7, -10);
      for (var k = 0; k <= 7; k++) {
        blatt.lineTo(-7 + 2.0 * k, -10 + (k.isEven ? 0 : 0.9));
      }
      for (var k = 7; k >= 0; k--) {
        blatt.lineTo(-7 + 2.0 * k, 9.4 + (k.isEven ? 0 : 1.1));
      }
      c
        ..drawPath((blatt..close()).shift(const Offset(0.6, 1)), Paint()..color = const Color(0x44301808))
        ..drawPath(blatt, Paint()..color = const Color(0xFFFFE9D6))
        ..drawRect(const Rect.fromLTRB(-5.6, -7.6, 5.6, -4.6), Paint()..color = const Color(0xFFE2806A));
      for (var k = 0; k < 3; k++) {
        final y = -1.8 + k * 4.0;
        schreibe(c, zeiten[i][k], Offset(-2.4, y), gross: 2.9, farbe: const Color(0xFF8A4234), stil: const TextStyle(fontFamily: MSchriftFamilie.papierMaschine));
        c.drawLine(Offset(2.2, y), Offset(5.4 - k * 0.6, y), strich(const Color(0xFFCB8A78), 0.6));
      }
      c.restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Der Sand von gestern

  /// Das große Sieb an seinen drei Stangen, der Boden im Nullpunkt. [sx] rüttelt, [haufen] ist, was schon durch ist.
  static void _siebBild(Canvas c, double sx, double haufen, double an, double t) {
    const holz = Color(0xFF8A5A40), sand = Color(0xFFE9B98A), hell = Color(0xFFF9D7A8);
    c
      ..drawPath(Path()..moveTo(-12 - 3 * haufen, 1)..quadraticBezierTo(-3, -2 - 9.5 * haufen, 0, -1.6 - 9 * haufen)..quadraticBezierTo(4, -2 - 9 * haufen, 13 + 3 * haufen, 1)..close(), Paint()..color = sand)
      ..drawPath(Path()..moveTo(-12 - 3 * haufen, 1)..quadraticBezierTo(-3, -2 - 9.5 * haufen, 0, -1.6 - 9 * haufen)..quadraticBezierTo(-2, -3 * haufen, -6, 1)..close(), Paint()..color = hell)
      ..drawLine(const Offset(-9, 1), const Offset(0.6, -31), strich(holz, 1))
      ..drawLine(const Offset(11, 1), const Offset(-0.6, -31), strich(holz, 1))
      ..drawLine(const Offset(3, 0), const Offset(0, -31), strich(mische(holz, Colors.black, 0.25), 0.9))
      ..drawLine(const Offset(0, -29), Offset(-7 + sx, -14.6), strich(const Color(0xFFD9C79A), 0.35))
      ..drawLine(const Offset(0, -29), Offset(7 + sx, -14.6), strich(const Color(0xFFD9C79A), 0.35));
    for (var i = 0; i < 40 * an; i++) {
      final f = (t * (1.7 + wuerfel(i)) + wuerfel(i + 60)) % 1;
      c.drawCircle(Offset(-6 + sx + 12 * wuerfel(i + 7), -12 + f * (11 - 8 * haufen)), 0.28, Paint()..color = i.isEven ? hell : sand);
    }
    c
      ..drawPath(Path()..moveTo(-7 + sx, -14.4)..quadraticBezierTo(sx, -14.4 - 6 * (1 - haufen), 7 + sx, -14.4)..close(), Paint()..color = sand)
      ..drawRect(Rect.fromLTRB(-8 + sx, -14.8, 8 + sx, -12), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(-8 + sx, -14.8, 8 + sx, -14.1), Paint()..color = mische(holz, const Color(0xFFFFE0A8), 0.35));
  }

  void _maleSieb(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.16 : 1), m = b.breit / 2, t = a.zeit, kittel = a.i == _kittel, p = kittel ? 1.0 : a.anteil(_sieb), f = a.fertigHer(_sieb), n = kittel ? a.mal : 0, da = kittel ? a.seit : 9.0, an = kittel ? 0.0 : (f >= 0 ? 1 - sanft(f, 0, 0.5) : (p > 0 ? 1.0 : 0.25));
    Wueste.weite(c, b, 0, t, h: 1 + 0.25 * p);
    for (final (i, dx) in (weit ? const [(0, -66.0), (2, 64.0)] : const [(2, 26.0)])) {
      Wueste.zelt(c, m + dx, t, h: 1.1 + 0.2 * p, offen: 0, farbe: i, sandhoch: 0.8);
    }
    Wueste.sand(c, b, 0, h: 1.1 + 0.2 * p);
    final cx = m + (weit ? -6 : -13), ruettelt = an * 0.9 * math.sin(t * 15);
    c
      ..save()
      ..translate(cx + 16, 4);
    _siebBild(c, ruettelt, 0.15 + 0.75 * p, an, t);
    c.restore();
    // Clara, ganz allein. Beim nächsten Satz hält sie kurz an.
    Wueste.clara.male(c, Offset(cx, 5), zeit: t, beugt: 0.06, nickt: kittel ? 0.02 : 0.14, hand: Offset(kittel ? 5.6 : 9 + ruettelt, kittel ? -12 : -13.4), andere: kittel ? const Offset(3, -11.6) : Offset(8.6 + ruettelt, -12.6), amKopf: (c) => c.drawLine(const Offset(2.4, 1.6), const Offset(5.2, 1.2), strich(Wueste.gold, 0.5)));
    if (!kittel) {
      if (weit) {
        final x = m - 44;
        c
          ..save()
          ..translate(x, 6);
        _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, amKopf: (c) => Wueste.nase(c, an: 0.4));
        c.restore();
      }
    } else {
      // Drei Fotos aus drei Jahren: Darauf trägt sie ihn. Heute ist nur der Umriss davon da.
      if (n >= 3) {
        final w = sanft(da, 0.3, 0.8), wo = Offset(cx, 5);
        c
          ..save()
          ..translate(wo.dx, wo.dy)
          ..scale(0.96, 1);
        final umriss = [const Offset(-3.6, -21.4), const Offset(3.4, -21.4), const Offset(5.6, -13), const Offset(5.4, -4.6), const Offset(-5.6, -4.6), const Offset(-5.4, -13), const Offset(-3.6, -21.4)];
        for (var i = 0; i < umriss.length - 1; i++) {
          final l = (umriss[i + 1] - umriss[i]).distance;
          for (var k = 0; k * 1.7 < l; k++) {
            c.drawLine(Offset.lerp(umriss[i], umriss[i + 1], k * 1.7 / l)!, Offset.lerp(umriss[i], umriss[i + 1], math.min(1, (k * 1.7 + 0.9) / l))!, strich(Colors.white.withValues(alpha: 0.95 * w), 0.6));
          }
        }
        c.restore();
        blase(c, weit ? Offset(cx - 5, -19) : Offset(cx + 1, -27), '?', sanft(da, 0.6, 0.9), gross: 5, links: true);
      }
      for (var i = 0; i < 3; i++) {
        if (n <= i) continue;
        final z = n == i + 1 ? Curves.easeOutBack.transform(sanft(da, 0, 0.4)) : 1.0, o = weit ? Offset(m - 48 + i * 48.0 - (i == 1 ? 0 : 0), -34 + (i == 1 ? -2 : 0)) : Offset(m + (i - 1) * 19.5, -56 + (i == 1 ? -3 : 0));
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(0.08 * (i - 1) + (1 - z) * 0.6)
          ..scale(z * (weit ? 1.05 : 0.92))
          ..drawRect(const Rect.fromLTRB(-8.4, -9.4, 9.4, 13), Paint()..color = const Color(0x44301808))
          ..drawRect(const Rect.fromLTRB(-9, -10, 9, 12.4), Paint()..color = const Color(0xFFFFFBEE))
          ..save()
          ..clipRect(const Rect.fromLTRB(-7.6, -8.6, 7.6, 7));
        verlauf(c, const Rect.fromLTRB(-7.6, -8.6, 7.6, 7), const [Color(0xFFD8B98A), Color(0xFFF1DDB4)]);
        c.scale(0.6);
        Wueste.claraKittel.male(c, const Offset(-1, 14), zeit: i.toDouble(), hand: [const Offset(6, -12), const Offset(7.6, -17), const Offset(3, -11.4)][i], links: i == 1, amKopf: (c) => c.drawLine(const Offset(2.4, 1.6), const Offset(5.2, 1.2), strich(Wueste.gold, 0.5)));
        c.restore();
        schreibe(c, '${1925 + i}', const Offset(0, 9.6), gross: 3.4, farbe: const Color(0xFF7A5A3A), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand));
        c.restore();
      }
    }
    c.restore();
  }
}
