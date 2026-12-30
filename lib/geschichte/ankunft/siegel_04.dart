import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'wueste.dart';

/// Das rote Siegel, Freitag früh: ein ganz gewöhnlicher Knopf, der zurückschaut, eine Spur, ein Koffer mit goldenen
/// Buchstaben und viel zu wenige Hände.
class AnkunftKnoepfeAllerArt extends Ankunftsbild {
  AnkunftKnoepfeAllerArt(super.look);

  static const _spur = 1, _koffer = 2, _haende = 3;

  @override
  List<String> get atmo => const ['atmo_wueste', 'atmo_wueste', 'atmo_wueste', 'atmo_wueste'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg4_zwinkern, Icons.visibility_outlined, mal: 2, ab: 1.4, pause: 1.1, klang: (_) => Klang.instanz.einmal('szene_knopfblick', laut: 0.8))),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg4_aufheben, Icons.volunteer_activism_outlined, dauer: 5, ab: 0.6, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('schritt_sand', varianten: 5, laut: 0.45);
      if (n % 6 == 2) Klang.instanz.einmal('szene_knopfheben', laut: 0.8);
    })),
    Augenblick(zeile: 2, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg4_deckel, Icons.vertical_align_bottom_rounded, mal: 3, ab: 1.4, pause: 1, klang: (n) {
      Klang.instanz.spiele('ding_koffer', varianten: 1, laut: 0.5);
      if (n < 3) Klang.instanz.spiele('hand_koerner', varianten: 1, laut: 0.3 + 0.1 * n);
      if (n == 3) Klang.instanz.einmal('szene_knoepfe', laut: 0.8);
    })),
    Augenblick(zeile: 3, nach: 2.4, tat: Tat.halten((l) => l.ankunft_sg4_mithelfen, Icons.front_hand_outlined, dauer: 3.6, ab: 1, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('hand_koerner', varianten: 1, laut: 0.4, tonhoehe: 1 + 0.01 * n);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  static const _farben = [Color(0xFFC93A2E), Color(0xFF2E6FB3), Color(0xFFA9D8D2), Color(0xFFB07A45), Color(0xFFE9BE5A), Color(0xFF3F8A6A), Color(0xFFF7EFD9), Color(0xFF7E4A8E)];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _spur:
        _maleSpur(c, b, a);
      case _koffer || _haende:
        _maleKoffer(c, b, a);
      default:
        _maleKnopf(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Er sieht dich an

  void _maleKnopf(Canvas c, Buehne b, Ankunftsstand a) {
    final weit = b.breit > 100, m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, o = Offset(m + (weit ? 14 : 5), weit ? -23 : -30);
    // Sand von oben, frische Wellen vom Sturm.
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), const [Color(0xFFF9DCA4), Color(0xFFE9BC78), Color(0xFFC98F52)]);
    for (var i = 0; i < 13; i++) {
      final y = -b.hoch + 4 + i * 7.4, p = Path()..moveTo(-4, y);
      for (var x = -4.0; x < b.breit + 8; x += 6) {
        p.quadraticBezierTo(x + 3, y - 2.6 + 1.6 * math.sin(x * 0.07 + i), x + 6, y + 0.8 * math.sin(x * 0.05 + i * 1.7));
      }
      c.drawPath(p, strich(i.isEven ? const Color(0xFFFFEBC0) : const Color(0xFFD9A565), 0.8));
    }
    // Deine Stiefelspitze.
    final sx = o.dx - (weit ? 40 : 25), sy = o.dy + (weit ? 5 : 20);
    c
      ..drawPath(Path()..moveTo(sx - 30, sy - 10)..lineTo(sx - 4, sy - 10)..cubicTo(sx + 9, sy - 9, sx + 12, sy + 9, sx - 2, sy + 11)..lineTo(sx - 30, sy + 12)..close(), Paint()..color = const Color(0x44000000))
      ..drawPath(Path()..moveTo(sx - 32, sy - 12)..lineTo(sx - 6, sy - 12)..cubicTo(sx + 8, sy - 11, sx + 10, sy + 7, sx - 4, sy + 9)..lineTo(sx - 32, sy + 10)..close(), Paint()..color = const Color(0xFF6E4630))
      ..drawPath(Path()..moveTo(sx - 6, sy - 11)..quadraticBezierTo(sx - 9, sy - 1, sx - 5, sy + 8), strich(const Color(0xFF4A2C1E), 0.8));
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(sx - 14 - i * 6, sy - 6), Offset(sx - 11 - i * 6, sy + 5), strich(const Color(0xFFE6C592), 0.9));
    }
    // Erst nur ein Knopf. Dann zwinkerst du, und er auch.
    final wach = sanft(a.her(0), 1.6, 2.2), zu = n > 0 && da > 0.45 && da < 0.75 ? 1.0 : ((t % 4.2) < 0.13 ? 1.0 : 0.0), hupft = n >= 2 ? stoss(da - 0.8, 0.4) * 2 : 0.0;
    schein(c, o, 26, Colors.white, 0.35);
    c.drawOval(Rect.fromCenter(center: o + const Offset(1.4, 3), width: 27, height: 25), Paint()..color = const Color(0x55825024));
    Wueste.knopf(c, o + Offset(0, -hupft), weit ? 13 : 12, const Color(0xFF8A5A36), augen: wach, zu: zu, winkel: 0.12 + 0.03 * math.sin(t), blick: Offset(-1.0, weit ? 0 : 0.5 * math.sin(t * 0.8)));
    for (var i = 0; i < 5; i++) {
      final w = 2.6 + i * 0.12;
      c.drawLine(o + Offset(math.cos(w) * 9, math.sin(w) * 9 + 1), o + Offset(math.cos(w) * 11, math.sin(w) * 11 + 1), strich(const Color(0xFF6A4226), 0.4));
    }
    // Dein Zwinkern: zwei Lider von oben und unten.
    final lid = n > 0 ? stoss(da, 0.32) : 0.0;
    if (lid > 0) {
      final h = (b.hoch + b.tief) / 2 * lid, haut = mische(Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), const Color(0xFF2A1420), 0.6);
      c
        ..drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, -b.hoch + h), Paint()..color = haut)
        ..drawRect(Rect.fromLTRB(-2, b.tief - h, b.breit + 2, b.tief + 2), Paint()..color = haut);
    }
  }

  // ------------------------------------------------------------------ Eine Spur

  void _maleSpur(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(_spur), f = a.fertigHer(_spur), lang = weit ? 104.0 : 84.0, weg = lang * p, x = m - (weit ? 30 : 13);
    Wueste.weite(c, b, weg, t, h: 1.7);
    for (final (i, zx) in const [(0, 14.0), (1, 58.0), (2, 106.0), (0, 156.0)]) {
      Wueste.zelt(c, x + zx - weg * 0.7 - 20, t, h: 1.8, offen: 0.3, farbe: i, sandhoch: 1);
    }
    Wueste.sand(c, b, weg, h: 1.8);
    // Knopf, Knopf, Knopf. Was vor dir liegt, liegt noch da. Was hinter dir lag, steckt in deiner Tasche.
    const abstand = 11.0;
    for (var i = 0; i < 12; i++) {
      final kx = x + 8 + i * abstand - weg;
      if (kx > x + 6 && kx < x + lang - weg + 2) {
        Wueste.knopf(c, Offset(kx, 5.6 + 0.8 * math.sin(i * 2.0)), 1.5, _farben[i % 8]);
      } else if (kx > x - 6 && kx <= x + 6) {
        final z = (x + 6 - kx) / 12, o = Offset.lerp(Offset(x + 6, 5), Offset(x + 2, -10), z)! + Offset(0, -8 * math.sin(z * math.pi));
        Wueste.knopf(c, o, 1.5, _farben[i % 8], winkel: z * 5);
      }
    }
    final kx = x + lang + 14 - weg;
    schein(c, Offset(kx, -4), 24, const Color(0xFFFFE9A8), 0.6 * sanft(p, 0.6, 1));
    Wueste.koffer(c, Offset(kx, 6), g: 1.2, auf: 0.1, schild: Garten.zitate(saetze[2]).firstOrNull);
    for (var i = 0; i < 9; i++) {
      Wueste.knopf(c, Offset(kx - 16 + 5 * wuerfel(i + 3), 6 + 2 * wuerfel(i + 9)), 1.1 + 0.5 * wuerfel(i), _farben[i % 8]);
    }
    final buckt = p > 0 && f < 0 ? 0.5 + 0.5 * math.sin(weg / abstand * 2 * math.pi) : 0.0;
    c
      ..save()
      ..translate(x, 5);
    _du.male(c, weg: weg, tempo: p > 0 && f < 0 ? 0.6 : 0, licht: 1, zeit: t, beugt: 0.5 * buckt, nickt: f >= 0 ? 0.1 : 0.12, hand: Offset.lerp(const Offset(3, -11), const Offset(7.4, -8.4), buckt), amKopf: Wueste.nase);
    c.restore();
    if (f >= 0) blase(c, Offset(x + 3, -27), '…?', sanft(f, 0.4, 0.7), gross: 5, links: false);
    c.restore();
  }

  // ------------------------------------------------------------------ Tausende

  void _maleKoffer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, haende = a.i == _haende, z = haende ? a.her(_haende) : 0.0, nah = haende ? 1.36 - 0.24 * sanft(z, 0, 1) : 1.36, b = Villa.naeher(c, b0, weit ? nah : nah * 0.86), m = b.breit / 2, t = a.zeit, n = haende ? 3 : a.mal, da = haende ? 9.0 : a.seit, p = haende ? a.anteil(_haende) : 0.0, f = a.fertigHer(_haende);
    Wueste.weite(c, b, 60, t, h: 1.8);
    Wueste.zelt(c, m - (weit ? 34 : 18), t, h: 1.8, offen: 0.5, farbe: 1, sandhoch: 1, g: 1.2);
    Wueste.zelt(c, m + (weit ? 44 : 26), t, h: 1.8, offen: 0.2, farbe: 2, sandhoch: 1, g: 1.1);
    Wueste.sand(c, b, 60, h: 1.8);
    final kx = m + (weit ? 6 : 6 + 10 * sanft(z, 0, 1)), g = weit ? 1.9 : 1.7 - 0.2 * sanft(z, 0, 1), druck = n > 0 && !haende ? stoss(da, 0.5) : 0.0, menge = haende ? 1.0 : 0.3 + 0.23 * n - (n > 0 ? 0 : 0), platzt = n > 0 && !haende ? stoss(da - 0.45, 0.9) : 0.0;
    // Aus dem Spalt rieselt es, nach links hinunter, und der Haufen wächst.
    Wueste.koffer(c, Offset(kx, 4), g: g, auf: (0.32 + 0.12 * n) * (1 - 0.9 * druck) + 0.3 * platzt, schild: Garten.zitate(saetze[2]).firstOrNull);
    final quell = Offset(kx - 11 * g, 4 - 10 * g), hx = kx - 11 * g - 7;
    // Der Haufen: Knöpfe über Knöpfe.
    final hoch = 3 + 7 * menge - 2.4 * p, br = 9 + 9 * menge;
    for (var reihe = 5; reihe >= 0; reihe--) {
      final y = 6 - hoch * reihe / 6, w = br * (1 - reihe / 6.6), k = (w / 1.5).floor();
      for (var i = 0; i < k; i++) {
        Wueste.knopf(c, Offset(hx - w + 2 * w * (i + 0.5) / k + 0.8 * (wuerfel(i + reihe * 17) - 0.5), y + 0.8 * wuerfel(i + reihe * 5)), 1.3 + 0.6 * wuerfel(i + reihe * 11), _farben[(i * 3 + reihe * 5) % 8], winkel: i.toDouble());
      }
    }
    final strom = (haende ? 1 - 0.75 * p : (0.4 + 0.2 * n) * (1 - druck) + platzt) * (f >= 0 ? 1 - 0.8 * sanft(f, 0, 0.4) : 1);
    for (var i = 0; i < 40 * strom; i++) {
      final q = (t * (0.9 + 0.3 * wuerfel(i)) + wuerfel(i + 50)) % 1, von = quell + Offset(4 * wuerfel(i + 7), 1.6 * wuerfel(i + 2));
      Wueste.knopf(c, von + Offset((hx - von.dx) * q * (0.5 + 0.9 * wuerfel(i + 9)), -5 * q * (1 + platzt * 2) + (6 - von.dy + 4) * q * q), 1 + 0.6 * wuerfel(i + 4), _farben[i % 8], winkel: q * 6 + i);
    }
    if (platzt > 0) {
      for (var i = 0; i < 14; i++) {
        final w = -math.pi * (0.2 + 0.6 * i / 14), q = (da - 0.45) / 0.9;
        if (q > 0 && q < 1) Wueste.knopf(c, Offset(kx + math.cos(w) * 34 * q, 4 - 11 * g + math.sin(w) * 30 * q + 30 * q * q), 1.3, _farben[i % 8], winkel: q * 9);
      }
    }
    if (haende) {
      // Die Baronin auf den Knien. Und dann du, mit dem Eimer.
      final bx = hx - (weit ? 15 : 13), zittert = 0.3 * math.sin(t * 13) * (1 - p);
      Wueste.adelheid.sitze(c, Offset(bx + 2 - 14 * (1 - Curves.easeOut.transform(sanft(z, 0, 0.6))), 7), zeit: t, sitz: 2.4, beugt: 0.22, nickt: 0.12, hand: Offset(8.6, -9.4 + zittert), andere: Offset(8, -12 - zittert), amKopf: (c) => c.drawPath(Path()..moveTo(-3, -2)..quadraticBezierTo(-6, 3 + math.sin(t), -5, 9 + math.sin(t * 1.3))..quadraticBezierTo(-2, 6, -1.6, 1)..close(), Paint()..color = const Color(0x99F7EFD9)));
      if (p > 0) {
        final dx = kx - 2 + 30 * (1 - sanft(p, 0, 0.3));
        c
          ..save()
          ..translate(dx + (weit ? 6 : 4), 8.4)
          ..scale(-1, 1);
        if (p < 0.3) {
          _du.male(c, weg: 30 * p / 0.3, tempo: 0.8, licht: 1, zeit: t, amKopf: Wueste.nase);
        } else {
          _du.sitze(c, licht: 1, zeit: t, sitz: 2.4, beugt: 0.2, nickt: 0.14, hand: const Offset(9, -8), andere: const Offset(8.4, -7), amKopf: Wueste.nase, inDerHand: (c) {
            // Der Eimer vom Donnerstag wird voller und voller.
            for (var i = 0; i < 16 * sanft(p, 0.35, 1); i++) {
              Wueste.knopf(c, Offset(-1.6 + 4.6 * wuerfel(i + 2), -1.6 - 2.6 * wuerfel(i + 8) * p), 1, _farben[i % 8]);
            }
            c
              ..drawPath(Path()..moveTo(-3, -1)..lineTo(4.8, -1)..lineTo(3.9, 5)..lineTo(-2.1, 5)..close(), Paint()..color = const Color(0xFF8A9AA6))
              ..drawRect(const Rect.fromLTRB(-3.4, -1.6, 5.2, -0.6), Paint()..color = const Color(0xFFB4C2CC));
          });
        }
        c.restore();
      }
      if (f >= 0) blase(c, Offset(bx + 2, -18), '!', sanft(f, 0.4, 0.7), gross: 5, links: true);
    }
    c.restore();
  }
}
