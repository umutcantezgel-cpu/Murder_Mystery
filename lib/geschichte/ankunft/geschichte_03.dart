import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Drei Schlösser: Merle zählt sich die Treppe hinauf bis zur Büste, dann ihre erste Tür, das Nachtradio, zwei
/// Schattenrisse nebeneinander und Bleistifte, die nicht mehr spitzer werden können.
class AnkunftDreiSchloesser extends Ankunftsbild {
  AnkunftDreiSchloesser(super.look);

  static const _treppe = 0, _tuer = 1, _radio = 2, _risse = 3, _stifte = 4;

  @override
  List<String> get atmo => const ['atmo_haus', 'atmo_haus', 'atmo_buero'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 3.2,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g3_zaehlen, Icons.stairs_rounded, dauer: 7, ab: 0.8, klang: (n) {
        if (n < 20) return Klang.instanz.spiele('stufe', varianten: 4, laut: 0.5, spuerbar: false);
        Klang.instanz.spiele('ding_poch', varianten: 3, laut: 0.9, nach: const Duration(milliseconds: 420));
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 2.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g3_oeffnen, Icons.door_front_door_outlined, mal: 1, ab: 1.4, klang: (_) => Klang.instanz.spiele('tuer', varianten: 3, laut: 0.7)),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.2,
      schnitt: true,
      tat: Tat.wischen((l) => l.ankunft_g3_sender, Icons.radio_rounded, mal: 3, ab: 1.2, hin: const Rect.fromLTRB(0.3, 0.3, 0.7, 0.5), klang: (n) {
        if (n % 4 == 1 && n < 20) Klang.instanz.spiele('regung_taste', varianten: 2, laut: 0.35, spuerbar: false);
        if (n == 20) Klang.instanz.einmal('szene_klick', laut: 0.9, nach: const Duration(milliseconds: 1900));
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 2,
      schnitt: true,
      tat: Tat.wischen((l) => l.ankunft_g3_legen, Icons.compare_arrows_rounded, mal: 2, ab: 1.6, hin: const Rect.fromLTRB(0.3, 0.2, 0.7, 0.55), klang: (n) {
        if (n == 2 || n == 12) Klang.instanz.spiele('blatt', varianten: 4, laut: 0.5, spuerbar: false);
        if (n == 20) Klang.instanz.spiele('stempel', varianten: 3, laut: 0.4);
      }),
    ),
    Augenblick(
      zeile: 4,
      nach: 2.6,
      tat: Tat.tippen((l) => l.ankunft_g3_spitzen, Icons.edit_rounded, mal: 4, pause: 0.95, ab: 1, klang: (n) {
        Klang.instanz.spiele('hand_spaene', varianten: 2, laut: 0.7);
        Klang.instanz.spiele('stiftfall', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 700));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: a.i == _treppe ? 58 : 62), schmal = s.width < s.height;
    switch (a.i) {
      case _treppe:
        _hinauf(c, b, a, schmal);
      case _tuer:
        _ersterTag(c, b, a, schmal);
      case _radio:
        _nacht(c, b, a, schmal);
      case _risse:
        _zweimal(c, b, a, schmal);
      default:
        _bleistifte(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Siebenunddreißig Stufen

  static const _stufen = 37;

  void _hinauf(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    // Sie ist schon bei neunzehn, wenn man sie hört.
    final n = 19 + (_stufen - 19) * a.weit, ganz = n.floor(), f = a.fertigHer(_treppe), t = a.zeit;
    final anstoss = f < 0 ? 0.0 : sanft(f, 0.1, 0.45), zurueck = f < 0 ? 0.0 : sanft(f, 0.55, 0.95);
    final x = n * 5 - 2.5 + 5.6 * anstoss - 3.4 * zurueck, y = -3.0 * math.min(ganz + sanft(n - ganz, 0.45, 1), _stufen);
    // Das Bild steigt mit ihr und schaut ein wenig voraus.
    final kx = b.breit * (schmal ? 0.4 : 0.42) - x, ky = (schmal ? 2.0 : 3.0) - y;
    c
      ..save()
      ..translate(kx, ky);
    final li = -kx - 4, r = b.breit - kx + 4, o = -b.hoch - ky - 2, u = b.tief - ky + 2;
    const oben = -3.0 * _stufen, ende = _stufen * 5.0;
    c.drawRect(Rect.fromLTRB(li, o, r, u), Paint()..color = const Color(0xFFD9C9A9));
    // Hohe Fenster, durch die der Montag kommt.
    for (var i = (li / 46).floor(); i <= (r / 46).ceil(); i++) {
      final fx = i * 46.0 + 14, fy = math.max(oben, -0.6 * fx) - 30;
      if (fx > ende - 10) continue;
      c.drawPath(Path()..moveTo(fx - 6, fy + 2)..lineTo(fx + 6, fy + 2)..lineTo(fx - 16, fy + 60)..lineTo(fx - 34, fy + 60)..close(), Paint()..color = const Color(0x2EFFF6D8));
      Haus.fenster(c, Rect.fromLTRB(fx - 6, fy - 20, fx + 6, fy), (c, r) => Haus.daecher(c, r, nacht: 0.12));
    }
    // Die Kacheln steigen neben den Stufen mit.
    double linie(double x) => x < ende ? -0.6 * x : oben;
    final wand = Path()
      ..moveTo(li, linie(li) - 14)
      ..lineTo(ende, oben - 14)
      ..lineTo(r, oben - 14)
      ..lineTo(r, u)
      ..lineTo(li, u)
      ..close();
    c
      ..drawPath(wand, Paint()..color = const Color(0xFF5F9A8E))
      ..drawPath(Path()..moveTo(li, linie(li) - 14)..lineTo(ende, oben - 14)..lineTo(r, oben - 14), strich(const Color(0xFF2F5A54), 1.1));
    for (final h in const [9.6, 5.2]) {
      c.drawPath(Path()..moveTo(li, linie(li) - h)..lineTo(ende, oben - h)..lineTo(r, oben - h), strich(const Color(0xFF4C8278), 0.3));
    }
    for (var f6 = (li / 6).floor() * 6.0; f6 < r; f6 += 6) {
      c
        ..drawLine(Offset(f6, linie(f6) - 13.6), Offset(f6, linie(f6) - 9.6), strich(const Color(0xFF4C8278), 0.3))
        ..drawLine(Offset(f6 + 3, linie(f6 + 3) - 9.6), Offset(f6 + 3, linie(f6 + 3) - 5.2), strich(const Color(0xFF4C8278), 0.3))
        ..drawLine(Offset(f6, linie(f6) - 5.2), Offset(f6, linie(f6)), strich(const Color(0xFF4C8278), 0.3));
    }
    // Oben auf dem Absatz stehen eine Tür und die Büste.
    Haus.tuer(c, const Offset(ende + 34, oben), licht: 0.6, schild: _schild);
    final wackelt = f < 0.3 ? 0.0 : 0.3 * math.sin((f - 0.3) * 11) * math.exp(-(f - 0.3) * 1.9);
    Haus.bueste(c, const Offset(ende + 9.5, oben + 0.4), wackelt: wackelt);
    // Stufen.
    final von = math.max((li / 5).floor(), -40), stein = Path()..moveTo(von * 5.0, u);
    for (var i = von; i < _stufen; i++) {
      stein
        ..lineTo(i * 5.0, -3.0 * (i + 1))
        ..lineTo((i + 1) * 5.0, -3.0 * (i + 1));
    }
    stein
      ..lineTo(math.max(r, ende), oben)
      ..lineTo(math.max(r, ende), u)
      ..close();
    c.drawPath(stein, Paint()..color = const Color(0xFFCFC2A8));
    for (var i = von; i < _stufen; i++) {
      final jetzt = i + 1 == ganz && f < 0;
      c.drawRect(Rect.fromLTRB(i * 5.0 - 0.5, -3.0 * (i + 1) - 0.1, i * 5.0 + 5, -3.0 * (i + 1) + 0.7), Paint()..color = jetzt ? const Color(0xFFFFD98A) : const Color(0xFFA6977E));
      if (i > _stufen - 26) schreibe(c, '${i + 1}', Offset(i * 5 + 2.5, -3.0 * (i + 1) + 2.1), gross: 1.5, farbe: i + 1 <= ganz ? const Color(0xFF7A3B2A) : const Color(0x407A6A54));
    }
    if (r > ende) c.drawRect(Rect.fromLTRB(ende, oben - 0.1, r, oben + 0.7), Paint()..color = const Color(0xFFA6977E));

    // Merle, mit einem Becherkarton voller Büro unter dem Arm und den Augen bei den Stufen.
    final entschuldigt = f < 0 ? 0.0 : sanft(f, 1.1, 1.5) - 0.65 * sanft(f, 2.1, 2.5);
    Leute.merle.male(
      c,
      Offset(x, y),
      zeit: t,
      weg: n * Fussgaenger.schritt / 2,
      tempo: f > 0 ? 0 : 0.35 + 0.65 * a.tempo,
      nickt: f < 0 ? 0.2 : 0.2 - 0.36 * stoss(f - 0.3, 0.5) + 0.2 * entschuldigt,
      beugt: 0.34 * entschuldigt - 0.12 * stoss(f - 0.32, 0.4),
      hand: const Offset(3.4, -12.6),
      andere: const Offset(4.6, -12),
      inDerHand: _mappe,
    );
    if (f < 0) {
      // Sie zählt halblaut mit.
      final frisch = 1 - 0.18 * (n - ganz);
      blase(c, Offset(x + 3.4, y - 27), '$ganz', a.weit > 0 || a.her(0) > 0.6 ? frisch : 0, gross: 4.2);
    } else {
      if (f > 0.3) {
        final p = strich(const Color(0xFFFFE27A), 0.7), w = f - 0.3;
        if (w < 0.5) {
          for (var i = 0; i < 7; i++) {
            final d = Offset(math.cos(i * 0.9 + 2.2), math.sin(i * 0.9 + 2.2)), m = Offset(ende + 5, oben - 17);
            c.drawLine(m + d * (3 + 7 * w), m + d * (4.6 + 12 * w), p);
          }
        }
      }
      blase(c, Offset(x + 3.4, y - 27), l.ankunft_g3_verzeihung, sanft(f, 1.2, 1.6), gross: 3.4, links: schmal);
    }
    c.restore();
  }

  static void _mappe(Canvas c) => c
    ..drawRRect(RRect.fromLTRBR(-4.4, -3.4, 3.4, 2.4, const Radius.circular(0.5)), Paint()..color = const Color(0xFFB9803F))
    ..drawRect(const Rect.fromLTRB(-3.6, -4.2, 2.6, -3.2), Paint()..color = Haus.creme)
    ..drawLine(const Offset(-4.4, -0.4), const Offset(3.4, -0.4), strich(const Color(0xFF7A4E22), 0.4));

  String get _schild => l.ankunft_g3_schild;

  // ------------------------------------------------------------------ Merles erster Tag

  void _ersterTag(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * (schmal ? 0.62 : 0.56), her = a.her(_tuer), f = a.fertigHer(_tuer), auf = f < 0 ? 0.0 : sanft(f, 0, 0.7);
    // Von innen gesehen: Hinter dem Milchglas steht jemand und traut sich nicht.
    Haus.buero(c, b, m, hell: 0.85);
    final r = Rect.fromLTRB(m - 9, -38, m + 9, 0);
    c
      ..drawRect(r.inflate(1.8), Paint()..color = const Color(0xFF4A2F24))
      ..drawRect(r, Paint()..color = const Color(0xFFE9DCC2))
      ..save()
      ..clipRect(r)
      ..drawRect(Rect.fromLTRB(m - 9, -17, m + 9, 0), Paint()..color = const Color(0xFF5F9A8E))
      ..drawRect(Rect.fromLTRB(m - 9, -18, m + 9, -16.8), Paint()..color = const Color(0xFF2F5A54))
      ..restore();
    final klopft = auf > 0 || her < 0.5 ? 0.0 : math.max(0.0, math.sin((her - 0.5) * 9)) * (her < 1.6 ? 1 : 0);
    final herein = f < 0 ? 0.0 : sanft(f, 0.7, 1.7), verbeugt = f < 0 ? 0.0 : stoss(f - 1.8, 0.9);
    void merle() => Leute.merle.male(
      c,
      Offset(m + 1 - 11 * herein, 1.6 * herein),
      zeit: t,
      links: true,
      weg: 11 * herein,
      tempo: herein > 0 && herein < 1 ? 0.8 : 0,
      nickt: 0.1 + 0.16 * verbeugt - 0.12 * herein,
      beugt: 0.26 * verbeugt,
      hand: auf > 0.2 ? const Offset(3.4, -12.6) : Offset(5 + 1.2 * klopft, -19),
      andere: const Offset(4.6, -12),
      inDerHand: auf > 0.2 ? _mappe : null,
    );
    if (herein < 0.15) merle();
    // Das Türblatt schwingt zum Zimmer hin auf.
    c
      ..save()
      ..translate(m + 9, 0)
      ..scale(1 - 1.42 * auf, 1);
    final blatt = mische(const Color(0xFF7A4632), Colors.black, 0.2 * auf), glas = Color.lerp(const Color(0xD9DCE6DC), const Color(0x66DCE6DC), auf)!;
    c
      ..drawPath(Path()..fillType = PathFillType.evenOdd..addRect(const Rect.fromLTRB(-18, -38, 0, 0))..addRect(const Rect.fromLTRB(-15.4, -35, -2.6, -16)), Paint()..color = blatt)
      ..drawRect(const Rect.fromLTRB(-15.4, -35, -2.6, -16), Paint()..color = glas)
      ..drawRect(const Rect.fromLTRB(-15.4, -12.6, -2.6, -3), strich(const Color(0xFF54301F), 0.6))
      ..drawCircle(const Offset(-16.6, -14.4), 0.9, Paint()..color = Haus.messing)
      ..restore();
    if (herein >= 0.15) merle();

    // Neunzehn Haken, und der letzte ist noch frei. Daneben die Uhr: eine Minute vor neun.
    final uhr = Offset(m - (schmal ? 0 : 26), schmal ? -52 : -36);
    c
      ..drawCircle(uhr, 5.4, Paint()..color = const Color(0xFF4A2F24))
      ..drawCircle(uhr, 4.6, Paint()..color = Haus.creme);
    for (var i = 0; i < 12; i++) {
      final d = Offset(math.sin(i * math.pi / 6), -math.cos(i * math.pi / 6));
      c.drawLine(uhr + d * 3.7, uhr + d * 4.2, strich(const Color(0xFF3A2620), 0.3));
    }
    final min = (f < 0 ? -0.1 : -0.1 + 0.105 * sanft(f, 2.2, 2.35)) * 1.0;
    c
      ..drawLine(uhr, uhr + Offset(math.sin(-math.pi / 2), -math.cos(-math.pi / 2)) * 2.4, strich(const Color(0xFF3A2620), 0.6))
      ..drawLine(uhr, uhr + Offset(math.sin(min), -math.cos(min)) * 3.6, strich(const Color(0xFF3A2620), 0.4));

    // Du stehst auf, um ihr aufzumachen, mit einer Tasse in der Hand.
    final dx = m - (schmal ? 26 : 34), hin = sanft(her, 0, 1);
    c
      ..save()
      ..translate(dx - 14 + 14 * hin, 2);
    _du.male(c, weg: 14 * hin, tempo: hin < 1 ? 0.8 : 0, licht: 1, zeit: t, nickt: f < 0 ? 0 : 0.14 * stoss(f - 2, 0.7), hand: const Offset(6, -14.4), inDerHand: (c) => Haus.tasse(c, const Offset(1.4, 1.4), const Color(0xFF3F7A56), nummer: '19', g: 1.3, dampf: 1, zeit: t));
    c.restore();
  }

  // ------------------------------------------------------------------ Gestern um Mitternacht

  void _nacht(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, f = a.fertigHer(_radio), aus = f < 0 ? 0.0 : sanft(f, 1.9, 1.98), auge = a.weit < 1 ? (0.1 + 0.5 * a.weit + 0.12 * math.sin(t * 7)).clamp(0.0, 1.0) : 1 - aus;
    Haus.buero(c, b, m, hell: 0.06);
    Haus.fenster(c, Rect.fromLTRB(m + (schmal ? 8 : 20), -50, m + (schmal ? 26 : 42), -22), (c, r) {
      Haus.daecher(c, r, nacht: 1);
      c.drawCircle(Offset(r.left + 6, r.top + 7), 2.6, Paint()..color = const Color(0xFFF2EBD0));
    });
    Haus.tisch(c, m - 22, m + 22, farbe: const Color(0xFF4A3230));
    // Das einzige Licht im Zimmer kommt aus dem Radio.
    schein(c, Offset(m, -20), 34, const Color(0xFFFFC46A), 0.3 * (1 - aus));
    Haus.radio(c, Offset(m, -11.4), sender: 0.12 + 0.62 * a.weit, auge: auge, an: 1 - aus, g: 1.5);
    // Wer mithört: Marlies mit gefalteten Händen und du, halb im Schlaf.
    Leute.marlies.male(c, Offset(m + (schmal ? 21 : 26), 1.6), zeit: t, links: true, licht: 0.5 - 0.3 * aus, nickt: f > 0 ? -0.12 : 0.04, hand: const Offset(5, -12.4), andere: const Offset(5.2, -12));
    final muede = f < 0 ? 0.5 + 0.5 * math.sin(t * 0.9) : 1 - sanft(f, 0.2, 0.5);
    c
      ..save()
      ..translate(m - (schmal ? 21 : 27), 1.8);
    _du.male(c, weg: 0, tempo: 0, licht: 0.5 - 0.3 * aus, zeit: t, nickt: 0.22 * muede - 0.06, augenZu: muede > 0.8, hand: const Offset(4.6, -12.6));
    c.restore();
    // Rauschen, solange der Sender nicht steht, dann ihre fünf Wörter.
    if (f < 0) {
      for (var i = 0; i < 3; i++) {
        final w = (t * 0.7 + i / 3) % 1, p = Path();
        for (var k = 0; k <= 16; k++) {
          final x = m - 12 + k * 1.5, y = -30 - 14 * w + math.sin(k * 1.9 + t * 13 + i) * 1.6 * (1 - a.weit) + math.sin(k * 0.8 + t * 5) * 0.8;
          k == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
        }
        c.drawPath(p, strich(const Color(0xFFFFE3A0).withValues(alpha: 0.5 * math.sin(w * math.pi)), 0.4));
      }
    } else {
      final wort = '„${zitat(_radio)}“', auf = sanft(f, 0.15, 0.4) * (1 - aus);
      blase(c, Offset(m - 2, -30), wort, auf, gross: schmal ? 3.2 : 4);
      if (f > 1.9 && f < 2.5) {
        for (var i = 0; i < 5; i++) {
          final d = Offset(math.cos(-math.pi * (i + 0.5) / 5), math.sin(-math.pi * (i + 0.5) / 5));
          c.drawLine(Offset(m, -30) + d * (3 + 8 * (f - 1.9)), Offset(m, -30) + d * (5 + 14 * (f - 1.9)), strich(const Color(0xCCFFE3A0), 0.5));
        }
      }
    }
  }

  // ------------------------------------------------------------------ Zweimal ist ein Muster

  void _zweimal(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    // Von oben auf den Schreibtisch.
    final t = a.zeit, m = b.breit / 2, mitte = Offset(m, -b.hoch * (schmal ? 0.5 : 0.46)), g = schmal ? 0.78 : 1.0, zu = Curves.easeInOut.transform(a.weit), f = a.fertigHer(_risse);
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF8A5A3A));
    for (var i = 0; i < 26; i++) {
      final y = -b.hoch + i * (b.hoch + b.tief) / 26, p = Path()..moveTo(-1, y);
      for (var x = 0.0; x <= b.breit + 8; x += 8) {
        p.lineTo(x, y + math.sin(x * 0.05 + i * 1.7) * 1.1 + wuerfel(i) * 1.5);
      }
      c.drawPath(p, strich(i % 5 == 0 ? const Color(0x55402414) : const Color(0x2E402414), i % 5 == 0 ? 0.5 : 0.3));
    }
    schein(c, mitte, 46, const Color(0xFFFFE9B8), 0.34);
    c
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..scale(g);
    // Was sonst auf dem Tisch liegt: Kaffeeringe, ein Zettel, der Bleistift.
    c
      ..drawCircle(const Offset(-34, 14), 4.4, strich(const Color(0x66482A16), 0.7))
      ..drawCircle(const Offset(-31, 17), 4.4, strich(const Color(0x33482A16), 0.6))
      ..drawCircle(const Offset(36, -12), 5.2, Paint()..color = const Color(0xFF3F7A56))
      ..drawCircle(const Offset(36, -12), 4.2, Paint()..color = const Color(0xFF3A2216));
    _riss(c, Offset(-10.5 - 13 * (1 - zu), 1 - 5 * (1 - zu)), -0.3 * (1 - zu), 0);
    _riss(c, Offset(10.5 + 15 * (1 - zu), 1 + 6 * (1 - zu)), 0.42 * (1 - zu), 1);
    // Liegen sie nebeneinander, sieht man es: derselbe Schnitt, dieselbe Schere.
    if (f > 0) {
      final w = sanft(f, 0.1, 0.9), p = strich(const Color(0xFFD9403C).withValues(alpha: 0.9), 0.7);
      c
        ..drawArc(Rect.fromCenter(center: const Offset(0, 1), width: 48, height: 35), -2.6, 6.6 * w, false, p)
        ..drawLine(const Offset(-6, 21), Offset(-6 + 12 * sanft(f, 0.9, 1.2), 21), p);
      schreibe(c, '1', const Offset(-10.5, -19.6), gross: 4.4, farbe: const Color(0xFFFFF1CE), alpha: sanft(f, 0.8, 1));
      schreibe(c, '2', const Offset(10.5, -19.6), gross: 4.4, farbe: const Color(0xFFFFF1CE), alpha: sanft(f, 1.1, 1.3));
    } else if (a.weit == 0) {
      schein(c, const Offset(25.5, 7), 12, const Color(0xFFFFE27A), 0.2 + 0.14 * math.sin(t * 3));
    }
    c
      ..restore()
      ..drawOval(Rect.fromCenter(center: Offset(m, b.tief), width: b.breit * 1.1, height: 20), Paint()..color = const Color(0x33000000));
  }

  /// Ein Schattenriss auf hellem Karton: 0 mit Brille und beleidigtem Kinn, 1 mit einer Nase wie ein Felsvorsprung.
  static void _riss(Canvas c, Offset o, double winkel, int wer) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..drawRect(const Rect.fromLTRB(-9.4, -12.4, 9.8, 13), Paint()..color = const Color(0x40000000))
      ..drawRect(const Rect.fromLTRB(-9.8, -13, 9.4, 12.4), Paint()..color = const Color(0xFFF3E9D3));
    final p = Path()..moveTo(-6.4, 10.4);
    if (wer == 0) {
      p
        ..quadraticBezierTo(-6, 5.6, -2.6, 4.6)
        ..lineTo(-2.8, 1.6)
        ..cubicTo(-7, -1.6, -5.4, -9.6, 0.4, -9.8)
        ..cubicTo(3.4, -9.8, 4.6, -7.4, 4.4, -5)
        ..lineTo(6.6, -1.6)
        ..lineTo(4.6, -1)
        ..lineTo(5, 0.4)
        ..lineTo(4.3, 1)
        ..lineTo(5, 1.6)
        ..quadraticBezierTo(6.8, 2.2, 6.2, 4)
        ..quadraticBezierTo(4, 5, 2, 3.8)
        ..lineTo(2, 5)
        ..quadraticBezierTo(5.6, 5.8, 6, 10.4);
    } else {
      p
        ..quadraticBezierTo(-6, 5.4, -3, 4.4)
        ..lineTo(-3.2, 1.8)
        ..cubicTo(-7.4, -2, -5.6, -9.8, 0.2, -9.6)
        ..cubicTo(3, -9.6, 4, -8, 3.9, -6.4)
        ..lineTo(6.4, -6.8)
        ..lineTo(5, -5.6)
        ..lineTo(6.6, -5.2)
        ..lineTo(4.4, -4.4)
        ..cubicTo(6.4, -4, 9, -2.6, 8.4, -0.4)
        ..cubicTo(7.4, 0.8, 5.6, 0.2, 4.8, 0.2)
        ..lineTo(5, 1.4)
        ..lineTo(4.2, 2)
        ..lineTo(4.6, 3)
        ..quadraticBezierTo(4, 5, 1.8, 4)
        ..lineTo(1.8, 5)
        ..quadraticBezierTo(5.6, 5.8, 6, 10.4);
    }
    c.drawPath(p..close(), Paint()..color = const Color(0xFF17131B));
    if (wer == 0) {
      c
        ..drawCircle(const Offset(3, -4), 1.7, strich(const Color(0xFFF3E9D3), 0.45))
        ..drawLine(const Offset(1.4, -4.2), const Offset(-2.6, -4.8), strich(const Color(0xFFF3E9D3), 0.45));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Seit acht Uhr

  static const _farben = [Color(0xFFD9483C), Color(0xFFE2A93A), Color(0xFF3F7A9A), Color(0xFF5B8A4A)];

  void _bleistifte(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, her = a.her(_stifte), f = a.fertigHer(_stifte), dreht = a.mal > 0 && a.seit < 0.62 ? a.seit : -1.0;
    Haus.buero(c, b, m, hell: 0.8);
    Haus.fenster(c, Rect.fromLTRB(m - (schmal ? 27 : 44), -48, m - (schmal ? 9 : 20), -20), (c, r) => Haus.daecher(c, r, nacht: 0.1));
    // Vales Schrank mit den drei Schlössern steht im Hintergrund und wartet.
    final sx = m + (schmal ? 14 : 34);
    c
      ..drawRect(Rect.fromLTRB(sx - 11, -44, sx + 11, 0.6), Paint()..color = const Color(0xFF3F2A2A))
      ..drawRect(Rect.fromLTRB(sx - 12, -45.6, sx + 12, -43.4), Paint()..color = const Color(0xFF573A34))
      ..drawRect(Rect.fromLTRB(sx - 9.6, -41, sx - 0.4, -2), strich(const Color(0xFF2A1C1E), 0.6))
      ..drawRect(Rect.fromLTRB(sx + 0.4, -41, sx + 9.6, -2), strich(const Color(0xFF2A1C1E), 0.6));
    for (var i = 0; i < 3; i++) {
      final o = Offset(sx, -30 + i * 8.0);
      c
        ..drawCircle(o, 1.9, Paint()..color = Haus.messing)
        ..drawCircle(o, 1.1, Paint()..color = mische(Haus.messing, Colors.black, 0.3));
      schein(c, o, 5, const Color(0xFFFFE27A), 0.25 * (0.5 + 0.5 * math.sin(t * 1.6 - i)));
    }
    Haus.tisch(c, m - (schmal ? 20 : 22), m + 18);
    // Spitze Stifte im Becher, stumpfe davor, und ein kleiner Berg Späne.
    final becher = Offset(m - 9, -11.4), n = a.mal, liegt = 4 - n;
    for (var i = 0; i < 9 + n; i++) {
      final neu = i >= 9, kommt = neu && i == 9 + n - 1 ? sanft(a.seit, 0.55, 0.8) : 1.0;
      if (kommt < 1) continue;
      final w = (wuerfel(i + 2) - 0.5) * 0.7;
      c
        ..save()
        ..translate(becher.dx + w * 3, becher.dy - 3)
        ..rotate(w);
      _stift(c, _farben[i % 4], 9 + 1.6 * wuerfel(i + 30), 1);
      c.restore();
    }
    c.drawRRect(RRect.fromLTRBR(becher.dx - 3.2, becher.dy - 6, becher.dx + 3.2, becher.dy, const Radius.circular(0.6)), Paint()..color = const Color(0xFF6B8FA8));
    for (var i = 0; i < liegt; i++) {
      c
        ..save()
        ..translate(m - 2.4 + i * 0.6, -12 - i * 1.0)
        ..rotate(-math.pi / 2);
      _stift(c, _farben[(i + n) % 4], 9, 0);
      c.restore();
    }
    final berg = 14 + n * 9;
    for (var i = 0; i < berg; i++) {
      final d = wuerfel(i + 50), h = (1 - (d - 0.5).abs() * 2) * (1.2 + 0.5 * n) * wuerfel(i + 90), o = Offset(m + 6 + (d - 0.5) * 12, -11.7 - h);
      c.drawArc(Rect.fromCircle(center: o, radius: 0.9), i * 1.3, 2.4, false, strich(i % 3 == 0 ? _farben[i % 4] : const Color(0xFFE6C38E), 0.35));
    }
    // Marlies dreht. Danach prüft sie die Spitze.
    final kurbel = dreht < 0 ? 0.0 : math.sin(dreht * 30), prueft = f > 0.9 ? sanft(f, 0.9, 1.3) : 0.0;
    Leute.marlies.male(
      c,
      Offset(m + 13, 1.6),
      zeit: t,
      links: true,
      nickt: 0.2 - 0.26 * prueft + 0.05 * kurbel,
      beugt: 0.08 + 0.02 * kurbel,
      hand: Offset(6.6 + 0.6 * kurbel - 1.4 * prueft, -15.6 + 0.5 * kurbel - 6 * prueft),
      andere: Offset(8.4, -15.6 - (prueft > 0 ? 0 : 0.4 * kurbel)),
      inDerHand: (c) {
        c
          ..save()
          ..rotate(prueft > 0 ? 0.3 : 1.35);
        _stift(c, _farben[(n + (f > 0 ? 3 : 0)) % 4], 8, f > 0 ? 1 : (dreht < 0 ? 0 : dreht / 0.62));
        c.restore();
      },
      inDerAnderen: prueft > 0 ? null : (c) => c.drawRRect(RRect.fromLTRBR(-1.2, -1, 1.2, 1, const Radius.circular(0.3)), Paint()..color = const Color(0xFF9AA6AE)),
    );
    if (dreht >= 0) {
      for (var i = 0; i < 8; i++) {
        final w = dreht * 1.8 - i * 0.05;
        if (w <= 0) continue;
        c.drawCircle(Offset(m + 5 + (wuerfel(i) - 0.5) * 12 * w, -15.6 - 7 * w + 16 * w * w), 0.4, Paint()..color = const Color(0xFFE6C38E));
      }
    }
    if (prueft > 0) {
      final o = Offset(m + 8.4, -30), g = stoss(f - 1.3, 0.8);
      for (var i = 0; i < 4; i++) {
        final d = Offset(math.cos(i * math.pi / 2), math.sin(i * math.pi / 2));
        c.drawLine(o + d * 0.6, o + d * (0.6 + 2.6 * g), strich(const Color(0xFFFFF1CE), 0.5 * g + 0.01));
      }
    }
    // Du schaust ihr zu und sagst lieber nichts.
    c
      ..save()
      ..translate(m - (schmal ? 23 : 31), 2);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: her > 1 ? 0.05 : 0, hand: const Offset(6, -14.4), inDerHand: (c) => Haus.tasse(c, const Offset(1.4, 1.4), const Color(0xFFB5533C), g: 1.3, dampf: 1, zeit: t));
    c.restore();
  }

  /// Ein Bleistift, der von (0,0) nach oben zeigt. [spitz] 0 (stumpf) bis 1.
  static void _stift(Canvas c, Color f, double lang, double spitz) {
    c
      ..drawRect(Rect.fromLTRB(-0.55, -lang + 2, 0.55, 0), Paint()..color = f)
      ..drawRect(Rect.fromLTRB(-0.55, -lang + 2, -0.1, 0), Paint()..color = mische(f, Colors.white, 0.25))
      ..drawPath(Path()..moveTo(-0.55, -lang + 2)..lineTo(-0.3 * (1 - spitz), -lang + 0.9 * (1 - spitz))..lineTo(0.3 * (1 - spitz), -lang + 0.9 * (1 - spitz))..lineTo(0.55, -lang + 2)..close(), Paint()..color = const Color(0xFFE9CFA0));
    if (spitz > 0.4) c.drawPath(Path()..moveTo(-0.18, -lang + 0.66)..lineTo(0, -lang)..lineTo(0.18, -lang + 0.66)..close(), Paint()..color = const Color(0xFF2B2430));
  }
}
