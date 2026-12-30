import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Schlosskeller: eine Karte mit dreizehn Ausrufezeichen, ein staubiger Hut, drei Teller und elf Namen. Und gerade als
/// du endlich fragen willst, warum du hier bist, schreit jemand.
class AnkunftSchlosskeller extends Ankunftsbild {
  AnkunftSchlosskeller(super.look);

  static const _karte = 0, _hut = 1, _fest = 2, _schrei = 3;

  /// So lange nach deiner Frage schreit jemand.
  static const _dann = 1.7;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_buero', 'atmo_fest'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 4.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_sk_umschlag, Icons.mail_outline_rounded, mal: 1, ab: 0.8, klang: (_) {
        Klang.instanz.spiele('siegel', laut: 0.6);
        Klang.instanz.spiele('zettel', varianten: 3, laut: 0.7, nach: const Duration(milliseconds: 500));
        for (var i = 0; i < 13; i++) {
          Klang.instanz.spiele('tippen', varianten: 4, laut: 0.5, tonhoehe: 0.8 + i * 0.05, nach: Duration(milliseconds: 1900 + i * 150), spuerbar: false);
        }
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 2.2,
      schnitt: true,
      tat: Tat.wischen((l) => l.ankunft_sk_hut, Icons.cleaning_services_outlined, hin: const Rect.fromLTRB(0.34, 0.2, 0.66, 0.5), klang: (n) {
        if (n.isOdd) Klang.instanz.spiele('hand_streichen', varianten: 3, laut: 0.4, spuerbar: false);
        if (n == 20) Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.5, nach: const Duration(milliseconds: 800));
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 1.4,
      klang: () {
        Klang.instanz.einmal('szene_wind', laut: 0.6);
        Klang.instanz.spiele('ankunft_party', laut: 0.9);
      },
      tat: Tat.tippen((l) => l.ankunft_sk_teller, Icons.restaurant_rounded, mal: 3, pause: 0.95, ab: 4.4, klang: (_) => Klang.instanz.spiele('tisch_besteck', varianten: 3, laut: 0.6)),
    ),
    Augenblick(
      zeile: 3,
      nach: 4.4,
      tat: Tat.tippen((l) => l.ankunft_sk_fragen, Icons.question_answer_outlined, mal: 1, ab: 0.6, klang: (_) {
        Klang.instanz.einmal('szene_schrei', laut: 0.9, nach: const Duration(milliseconds: 1700));
        Klang.instanz.spiele('scheppern', laut: 0.6, nach: const Duration(milliseconds: 2350));
        Klang.instanz.spiele('schalter', varianten: 3, laut: 0.4, nach: const Duration(milliseconds: 2900));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static final _schneider = Fussgaenger(const LookDef(coat: '#5a4a3a', hair: '#9a9a96', skin: '#e6be9e'), karton: false, schal: false);

  /// Zwanzig Gäste: Mantelfarbe, Haar, Haut, Kopf, Kleid. Die ersten elf kennst du nach drei Tellern mit Namen.
  static const _gaeste = [
    ('Selin', '#c2477f', '#7a5638', '#e6be9e', 'none', ''),
    ('Olli', '#3f7ab0', '#7a5639', '#f1d3bc', 'none', ''),
    ('Fatma', '#6B1D2F', '#2b1d14', '#e6be9e', 'kopftuch', '#9A8C98'),
    ('Can', '#e0862e', '#191412', '#d9a983', 'none', ''),
    ('Leyla', '#2f9c84', '#2b1d14', '#e6be9e', 'bun', ''),
    ('Tim', '#5866c0', '#493222', '#e6be9e', 'none', ''),
    ('Emine', '#3c5f86', '#2b1d14', '#d9a983', 'kopftuch', '#d8c6a5'),
    ('Kaan', '#a8483c', '#caa96a', '#e6be9e', 'none', ''),
    ('Zeynep', '#d9b13c', '#2a1c14', '#c69270', 'cap', ''),
    ('Enes', '#4f8a4a', '#4a3222', '#daa983', 'none', ''),
    ('Ahmet', '#7a4aa0', '#1b1212', '#d9aa83', 'none', ''),
    ('', '#2f7fa8', '#c9a76a', '#f1d3bc', 'none', ''),
    ('', '#8c3f5c', '#2a1c14', '#d9a983', 'none', ''),
    ('', '#3a8f7a', '#1a1512', '#a87655', 'none', ''),
    ('', '#d0603a', '#8a3b1e', '#f1d3bc', 'none', ''),
    ('', '#46608c', '#2a1d14', '#c69270', 'cap', ''),
    ('', '#b85a90', '#1a1412', '#d9a983', 'none', ''),
    ('', '#5a8a3c', '#191412', '#c69270', 'none', ''),
    ('', '#c78a2c', '#2a1d14', '#a87655', 'none', ''),
    ('', '#37506e', '#1a1412', '#d9a983', 'kopftuch', '#c9a227'),
  ];

  /// Jeder Gast ist einmal in drei Haltungen aufgenommen. So kostet auch ein voller Keller kaum etwas.
  static final _haltungen = [
    for (final (_, m, h, s, k, t) in _gaeste)
      () {
        final f = Fussgaenger(LookDef(coat: m, hair: h, skin: s, hat: k, headColor: t.isEmpty ? null : t, outfit: k == 'kopftuch' || k == 'bun' ? 'dress' : 'suit'), karton: false, schal: false);
        return [
          for (final (a, b) in const [(Offset(3.6, -28), Offset(-2.6, -28.4)), (Offset(5.4, -17), Offset(-4.4, -14)), (Offset(2.6, -28.6), Offset(4.6, -15)), (null, null)])
            aufnahme((c) => f.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: 0, hand: a, andere: b)),
        ];
      }(),
  ];

  static const _gold = Color(0xFFD7AE5C), _warm = Color(0xFFFFC870);
  static final _schloss = aufnahme(_maleSchloss);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) => switch (a.i) {
    _karte => _maleKarte(c, s, a),
    _hut => _maleHut(c, s, a),
    _ => _maleFest(c, s, a),
  };

  static void _dunkelRand(Canvas c, Size s) => vignette(c, Offset.zero & s);

  // ------------------------------------------------------------------ Mittwoch: die Karte

  static void _holz(Canvas c, Size s, Color hell, Color dunkel) {
    verlauf(c, Offset.zero & s, [hell, dunkel]);
    final k = s.shortestSide / 100;
    for (var i = 0; i < 9; i++) {
      final y = s.height * i / 8;
      c.drawLine(Offset(0, y), Offset(s.width, y + k * 0.6), strich(const Color(0x40140A06), k * 0.5));
      for (var n = 0; n < 5; n++) {
        final x = s.width * wuerfel(i * 7 + n), l = s.width * 0.1 * (0.5 + wuerfel(i + n * 3));
        c.drawLine(Offset(x, y + k * (3 + 6 * wuerfel(n + i))), Offset(x + l, y + k * (3.4 + 6 * wuerfel(n + i))), strich(const Color(0x22F0C090), k * 0.3));
      }
    }
  }

  void _maleKarte(Canvas c, Size s, Ankunftsstand a) {
    final schmal = s.width < s.height, k = (schmal ? s.width * 0.94 : s.height * 1.02) / 100, m = Offset(s.width / 2, s.height * (schmal ? 0.34 : 0.4)), t = a.zeit;
    _holz(c, s, const Color(0xFF7A4B33), const Color(0xFF3A2018));
    schein(c, Offset(s.width * 0.2, 0), s.longestSide * 0.62, const Color(0xFFFFD9A0), 0.5);
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(k);
    // Was auf einem Schreibtisch liegt: Tasse, Bleistift, Kaktus von oben.
    final rand = s.width / k / 2;
    c
      ..save()
      ..translate(schmal ? -30.0 : -math.min(74.0, rand - 14), schmal ? -52 : -24)
      ..drawCircle(const Offset(1.4, 2), 13, Paint()..color = const Color(0x55000000))
      ..drawCircle(Offset.zero, 13, Paint()..color = const Color(0xFFE9E2D2))
      ..drawCircle(Offset.zero, 9, Paint()..color = const Color(0xFFCFC5B0))
      ..drawCircle(Offset.zero, 7.6, Paint()..color = const Color(0xFFF6F0E2))
      ..drawCircle(Offset.zero, 6.2, Paint()..color = const Color(0xFF4A2A1A))
      ..drawArc(const Rect.fromLTRB(-4.6, -4.6, 4.6, 4.6), 3.5, 1.1, false, strich(const Color(0x66FFE0B0), 0.8))
      ..drawArc(const Rect.fromLTRB(5.6, -3, 13, 3), -1.2, 2.4, false, strich(const Color(0xFFF6F0E2), 2));
    for (var i = 0; i < 3; i++) {
      final z = (t * 0.22 + i / 3) % 1;
      schein(c, Offset(-2 + 3 * math.sin(t + i * 2), -4 - z * 12), 4 + z * 6, const Color(0xFFFFFFFF), 0.18 * math.sin(z * math.pi));
    }
    c.restore();
    c
      ..save()
      ..translate(schmal ? 34.0 : math.min(70.0, rand - 14), schmal ? 58.0 : 22.0)
      ..rotate(-0.6)
      ..drawRect(const Rect.fromLTRB(-22, 1, 20, 4), Paint()..color = const Color(0x44000000))
      ..drawRect(const Rect.fromLTRB(-22, -1.6, 16, 1.6), Paint()..color = const Color(0xFFE2B13C))
      ..drawRect(const Rect.fromLTRB(-22, -0.6, 16, 0.6), Paint()..color = const Color(0xFFF3CC66))
      ..drawPath(Path()..moveTo(16, -1.6)..lineTo(22, 0)..lineTo(16, 1.6)..close(), Paint()..color = const Color(0xFFEBD2AE))
      ..drawCircle(const Offset(21.2, 0), 0.6, Paint()..color = const Color(0xFF23202A))
      ..drawRect(const Rect.fromLTRB(-26, -1.6, -22, 1.6), Paint()..color = const Color(0xFFD9737C))
      ..restore();

    final auf = a.mal > 0 ? a.seit : -1.0, kommt = Curves.easeOutBack.transform((a.her(_karte) / 0.7).clamp(0.0, 1.0)), klappe = sanft(auf, 0, 0.45), raus = sanft(auf, 0.4, 1.0), vor = sanft(auf, 0.95, 1.5);
    // Der Umschlag, dahinter kommt die Karte hoch.
    c
      ..save()
      ..translate(0, 70 * (1 - kommt) + 46 * vor)
      ..rotate(-0.05 + 0.03 * (1 - kommt));
    const r = Rect.fromLTRB(-43, -27, 43, 27);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(1.6, 2.6)), const Radius.circular(1.6)), Paint()..color = const Color(0x55000000))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.6)), Paint()..color = const Color(0xFFD9C6A4));
    if (klappe > 0.5) c.drawPath(Path()..moveTo(-43, -26)..lineTo(0, -26 - 30 * (klappe * 2 - 1))..lineTo(43, -26)..close(), Paint()..color = const Color(0xFFE6D5B4));
    if (raus > 0 && vor <= 0) {
      c
        ..save()
        ..clipRect(const Rect.fromLTRB(-60, -90, 60, 6))
        ..translate(0, -34 * raus);
      _dieKarte(c, -1, t);
      c.restore();
    }
    c
      ..drawPath(Path()..moveTo(-43, -26)..lineTo(-2, 4)..lineTo(2, 4)..lineTo(43, -26)..lineTo(43, 25.4)..quadraticBezierTo(43, 27, 41.4, 27)..lineTo(-41.4, 27)..quadraticBezierTo(-43, 27, -43, 25.4)..close(), Paint()..color = const Color(0xFFEFE2C8))
      ..drawPath(Path()..moveTo(-43, 26.4)..lineTo(-3, -1)..quadraticBezierTo(0, -3, 3, -1)..lineTo(43, 26.4), strich(const Color(0x33805A30), 0.6));
    if (klappe <= 0.5) {
      final z = 1 - klappe * 2;
      c.drawPath(Path()..moveTo(-43, -26)..lineTo(-2, -26 + 30 * z)..quadraticBezierTo(0, -26 + 32 * z, 2, -26 + 30 * z)..lineTo(43, -26)..close(), Paint()..color = const Color(0xFFF6EBD2));
      c.drawPath(Path()..moveTo(-43, -26)..lineTo(-2, -26 + 30 * z)..quadraticBezierTo(0, -26 + 32 * z, 2, -26 + 30 * z)..lineTo(43, -26), strich(const Color(0x44805A30), 0.5));
      // Rosa Siegel mit Turm.
      if (klappe < 0.15) {
        c
          ..drawCircle(const Offset(0, 4), 6.6, Paint()..color = const Color(0xFFB4236B))
          ..drawCircle(const Offset(0, 4), 5, Paint()..color = const Color(0xFFD6437F));
        _wappen(c, const Offset(0, 4), 0.62, const Color(0xFF8E1650));
      }
    }
    c.restore();
    if (vor > 0) {
      c
        ..save()
        ..translate(0, -34 + 32 * vor)
        ..rotate(-0.05 + 0.08 * vor)
        ..scale(1 + 0.16 * vor);
      _dieKarte(c, auf - 1.5, t);
      c.restore();
    }
    c.restore();
    _dunkelRand(c, s);
  }

  static void _wappen(Canvas c, Offset o, double g, Color f) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(-4, 5)..lineTo(-4, -3)..lineTo(-5, -3)..lineTo(-5, -6)..lineTo(-3, -6)..lineTo(-3, -4.8)..lineTo(-1, -4.8)..lineTo(-1, -6)..lineTo(1, -6)..lineTo(1, -4.8)..lineTo(3, -4.8)..lineTo(3, -6)..lineTo(5, -6)..lineTo(5, -3)..lineTo(4, -3)..lineTo(4, 5)..lineTo(1.4, 5)..lineTo(1.4, 2)..arcToPoint(const Offset(-1.4, 2), radius: const Radius.circular(1.4), clockwise: false)..lineTo(-1.4, 5)..close(), Paint()..color = f)
      ..restore();
  }

  void _dieKarte(Canvas c, double seit, double t) {
    const r = Rect.fromLTRB(-39, -24, 39, 24);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(1.2, 2)), const Radius.circular(1.2)), Paint()..color = const Color(0x44000000))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.2)), Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFFF7DE98), Color(0xFFC08F38), Color(0xFFF7DE98), Color(0xFFB9862F)], const [0, 0.35, 0.6, 1]))
      ..drawRect(r.deflate(2), Paint()..color = const Color(0xFFFFFBF0))
      ..drawRect(r.deflate(3.2), strich(_gold, 0.4));
    _wappen(c, const Offset(0, -13.6), 0.7, _gold);
    if (seit < 0) return;
    schreibe(c, zitat(0).replaceAll('!', ''), const Offset(0, 3), gross: 6.2, farbe: const Color(0xFF3A2440), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.15), breite: 68, alpha: sanft(seit, 0, 0.5));
    // Eins, zwei, … dreizehn. Ein paar mussten auf den Rand.
    const orte = [(30.0, 4.0, 9.0, 0.1), (-31.0, -8.0, 8.0, -0.2), (25.0, -13.0, 7.0, 0.25), (-22.0, 15.0, 8.0, 0.12), (33.0, -9.0, 11.0, -0.12), (-34.0, 8.0, 11.0, 0.18), (12.0, 16.0, 7.0, -0.1), (-12.0, -14.0, 7.0, -0.28), (22.0, 14.0, 9.0, 0.2), (-5.0, 16.0, 9.0, 0.05), (14.0, -14.0, 9.0, 0.12), (-24.0, -15.0, 9.0, 0.1), (37.0, 18.0, 17.0, 0.22)];
    const farben = [Color(0xFFD6437F), Color(0xFFE0862E), Color(0xFF2F9C84), Color(0xFF7A4AA0)];
    for (final (i, (x, y, g, w)) in orte.indexed) {
      final da = seit - 0.4 - i * 0.15;
      if (da <= 0) continue;
      final auf = Curves.elasticOut.transform((da / 0.9).clamp(0.0, 1.0));
      schreibe(c, '!', Offset(x, y), gross: g * 1.3 * math.max(0.05, auf), farbe: farben[i % 4], stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1), winkel: w + 0.05 * math.sin(t * 3 + i));
    }
  }

  // ------------------------------------------------------------------ Der Hut

  void _maleHut(Canvas c, Size s, Ankunftsstand a) {
    final schmal = s.width < s.height, k = (schmal ? s.width * 1.02 : s.height * 1.1) / 100, m = Offset(s.width / 2, s.height * (schmal ? 0.42 : 0.52)), t = a.zeit, fertig = a.fertigHer(_hut), rand = s.width / k / 2;
    // Diele: gestreifte Tapete, Spiegel, Kommode.
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF2E5A52));
    final breite = k * 7;
    for (var x = s.width / 2 % (breite * 2) - breite * 2; x < s.width; x += breite * 2) {
      c.drawRect(Rect.fromLTWH(x, 0, breite, s.height), Paint()..color = const Color(0xFF356860));
    }
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(k);
    schein(c, Offset(schmal ? -30 : -58, -34), 60, const Color(0xFFFFE0A8), 0.5);
    c
      ..drawOval(const Rect.fromLTRB(-34, -56, 34, 6), Paint()..color = const Color(0xFF8A5A34))
      ..drawOval(const Rect.fromLTRB(-31.4, -53.4, 31.4, 3.4), Paint()..color = const Color(0xFFB98348))
      ..drawOval(const Rect.fromLTRB(-29.6, -51.6, 29.6, 1.6), Paint()..shader = ui.Gradient.linear(const Offset(-20, -50), const Offset(20, 0), const [Color(0xFFBFDCD6), Color(0xFF7FA8A2)]))
      ..drawPath(Path()..moveTo(-20, -34)..lineTo(-6, -49), strich(const Color(0x55FFFFFF), 2.4))
      ..drawPath(Path()..moveTo(-18, -26)..lineTo(2, -48), strich(const Color(0x33FFFFFF), 1.2));
    // Wandlampe.
    final lx = schmal ? -40.0 : -58.0;
    c
      ..drawRect(Rect.fromLTRB(lx - 0.8, -30, lx + 0.8, -16), Paint()..color = _gold)
      ..drawPath(Path()..moveTo(lx - 7, -30)..lineTo(lx + 7, -30)..lineTo(lx + 4, -41)..lineTo(lx - 4, -41)..close(), Paint()..color = const Color(0xFFFFEBC0));
    c
      ..drawRect(Rect.fromLTRB(-rand - 1, 14, rand + 1, 90), Paint()..color = const Color(0xFF6A4028))
      ..drawRect(Rect.fromLTRB(-rand - 1, 14, rand + 1, 18), Paint()..color = const Color(0xFF9A6540))
      ..drawRect(Rect.fromLTRB(-rand - 1, 18, rand + 1, 19.4), Paint()..color = const Color(0x44000000));
    // Der Holzkopf, auf dem der Hut sitzt.
    c
      ..drawOval(const Rect.fromLTRB(-16, 13, 20, 18), Paint()..color = const Color(0x55000000))
      ..drawRRect(RRect.fromLTRBR(-12, 11.6, 12, 16, const Radius.circular(1.4)), Paint()..color = const Color(0xFF7A4B2C))
      ..drawRect(const Rect.fromLTRB(-3, 2, 3, 12), Paint()..color = const Color(0xFF8A5A34))
      ..drawOval(const Rect.fromLTRB(-14, -14, 14, 6), Paint()..color = const Color(0xFFC79A62));
    final farbe = mische(Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), const Color(0xFF0B0A12), 0.42);
    _grosserHut(c, look.hat, farbe);
    // Der Staub darauf geht nur weg, wo gebürstet wird.
    final rest = 1 - sanft(fertig, 0, 0.7);
    if (rest > 0) {
      c.saveLayer(const Rect.fromLTRB(-46, -52, 46, 14), Paint()..color = Color.fromRGBO(0, 0, 0, rest));
      _staub(c, look.hat);
      final weg = Paint()..blendMode = BlendMode.clear;
      for (final (i, o) in a.spuren.indexed) {
        c.drawOval(Rect.fromCenter(center: Offset((o.dx * s.width - m.dx) / k, (o.dy * s.height - m.dy) / k), width: 17 + 4 * wuerfel(i), height: 13 + 3 * wuerfel(i + 4)), weg);
      }
      c.restore();
    }
    // Was abfliegt, tanzt im Licht.
    for (var i = 0; i < 26; i++) {
      final z = ((a.weit - i / 30) * 3.2).clamp(0.0, 1.0);
      if (z <= 0 || z >= 1) continue;
      final o = Offset(-20 + 40 * wuerfel(i), -34 + 30 * wuerfel(i + 9)), v = Offset((wuerfel(i + 3) - 0.5) * 60, -18 * wuerfel(i + 5));
      c.drawCircle(o + v * z + Offset(math.sin(t * 3 + i) * 2, 14 * z * z), 0.5 + 0.9 * wuerfel(i + 1), Paint()..color = Color.fromRGBO(226, 218, 200, 0.8 * (1 - z)));
    }
    // Eine Motte zieht aus.
    final motte = a.i == _hut ? sanft(a.weit, 0.35, 1) + (fertig > 0 ? fertig * 0.5 : 0) : 0.0;
    if (motte > 0 && motte < 1.8) {
      final o = Offset(6 + 34 * motte + 5 * math.sin(motte * 9), -30 - 14 * motte + 6 * math.cos(motte * 11)), f = math.sin(t * 34).abs();
      for (final w in const [-1.0, 1.0]) {
        c.drawPath(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx + w * (1 + 3.4 * f), o.dy - 2.6)..lineTo(o.dx + w * (0.6 + 2.8 * f), o.dy + 1.6)..close(), Paint()..color = const Color(0xFFD9CBAA));
      }
      c.drawLine(o + const Offset(0, -1), o + const Offset(0, 1.6), strich(const Color(0xFF7A6A4C), 0.7));
    }
    // Zum Schluss stellt sie dir flache Schuhe dazu und sagt nichts.
    final schuhe = Curves.easeOutBack.transform(((fertig - 0.7) / 0.5).clamp(0.0, 1.0));
    if (schuhe > 0) {
      for (final (x, y) in const [(26.0, 14.0), (31.0, 17.6)]) {
        c
          ..save()
          ..translate(x + 60 * (1 - schuhe), y)
          ..scale(1.15)
          ..drawOval(const Rect.fromLTRB(-7, -0.8, 11, 1.4), Paint()..color = const Color(0x44000000))
          ..drawPath(Path()..moveTo(-6, 0)..lineTo(-6, -5.4)..quadraticBezierTo(-3, -4, -0.6, -4.4)..quadraticBezierTo(2.6, -3.6, 6, -2.8)..quadraticBezierTo(9.4, -2, 9.4, 0)..close(), Paint()..color = const Color(0xFF2B2430))
          ..drawPath(Path()..moveTo(-5.4, -5)..quadraticBezierTo(-2.8, -3.4, -0.4, -4), strich(const Color(0xFFB87A5A), 0.6))
          ..drawPath(Path()..moveTo(0.4, -4)..lineTo(1.6, -3)..moveTo(1.4, -3.9)..lineTo(2.8, -2.8), strich(const Color(0xFFEDE3CC), 0.4))
          ..drawRect(const Rect.fromLTRB(-6, -0.4, 9.4, 0.5), Paint()..color = const Color(0xFF6A4A34))
          ..restore();
      }
    }
    // Marlies' Hand mit der Bürste.
    final wo = a.hand ?? (a.spuren.isEmpty || fertig >= 0 ? null : a.spuren.last), geht = sanft(fertig, 0.1, 0.7), ziel = wo == null ? const Offset(34, -4) : Offset((wo.dx * s.width - m.dx) / k, (wo.dy * s.height - m.dy) / k);
    if (geht < 1) {
      final o = ziel + Offset(70 * geht, 40 * geht);
      const arm = Offset(60, 52);
      c
        ..drawLine(o + arm * 0.14, o + arm * 1.4, strich(const Color(0xFF8FB3D9), 13))
        ..drawLine(o + arm * 0.12, o + arm * 0.17, strich(const Color(0xFFF7F1E4), 12))
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(-0.12 + 0.04 * math.sin(t * 9));
      for (var i = 0; i < 17; i++) {
        c.drawLine(Offset(-11 + i * 1.4, 1), Offset(-11.4 + i * 1.44, 5.4), strich(i.isEven ? const Color(0xFF3A2A22) : const Color(0xFF55402F), 0.9));
      }
      c
        ..drawRRect(RRect.fromLTRBR(-13, -3.4, 13, 1.6, const Radius.circular(2.4)), Paint()..color = const Color(0xFFA8683C))
        ..drawRRect(RRect.fromLTRBR(-12, -3, 12, -1.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFFC98A55))
        ..drawOval(const Rect.fromLTRB(-3, -7.4, 12, 2), Paint()..color = const Color(0xFFEFD0B4));
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(-1.4 + i * 3.1, -4), Offset(-3.6 + i * 3.1, 1.6), strich(const Color(0xFFF6DCC4), 2.7));
      }
      c.restore();
    }
    c.restore();
    _dunkelRand(c, s);
  }

  static Path _krone(String art) {
    final p = Path()..moveTo(-20, 0);
    return switch (art) {
      'top' => p..lineTo(-22, -42)..quadraticBezierTo(0, -45, 22, -42)..lineTo(20, 0),
      'bowler' || 'cloche' => p..cubicTo(-22, -34, 22, -35, 20, 0),
      'beret' => p..cubicTo(-44, -8, -30, -28, -4, -27)..cubicTo(24, -28, 36, -12, 20, 0),
      'cap' => p..cubicTo(-26, -26, 14, -32, 22, -7)..lineTo(20, 0),
      _ => p..cubicTo(-23, -20, -18, -33, -8, -32)..quadraticBezierTo(1, -26, 10, -31)..cubicTo(19, -29, 21, -14, 20, 0),
    }..close();
  }

  static Path? _krempe(String art) => switch (art) {
    'beret' => null,
    'cap' => Path()..moveTo(16, -9)..quadraticBezierTo(30, -8, 41, 1)..quadraticBezierTo(30, 1.6, 14, 1)..close(),
    'bowler' || 'cloche' => Path()..moveTo(-32, -4)..quadraticBezierTo(-20, 3, 0, 3)..quadraticBezierTo(20, 3, 32, -4)..quadraticBezierTo(26, 7.6, 0, 7.6)..quadraticBezierTo(-26, 7.6, -32, -4)..close(),
    _ => Path()..moveTo(-41, 2)..quadraticBezierTo(-20, -5, 0, -5)..quadraticBezierTo(22, -5, 42, 3)..quadraticBezierTo(24, 7.4, 0, 7)..quadraticBezierTo(-26, 7, -41, 2)..close(),
  };

  static void _grosserHut(Canvas c, String art, Color f) {
    final krone = _krone(art), krempe = _krempe(art), hell = mische(f, const Color(0xFFFFE9B8), 0.2), band = mische(f, const Color(0xFF0B0A12), 0.55);
    c
      ..drawPath(krone, Paint()..color = f)
      ..save()
      ..clipPath(krone)
      ..drawPath(Path()..moveTo(-30, -50)..lineTo(-8, -50)..quadraticBezierTo(-20, -24, -12, 4)..lineTo(-30, 4)..close(), Paint()..color = hell)
      ..drawRect(const Rect.fromLTRB(-30, -11, 30, -3), Paint()..color = art == 'cap' || art == 'beret' ? const Color(0x00000000) : band);
    if (art == 'cap') {
      c
        ..drawPath(Path()..moveTo(-2, -30)..quadraticBezierTo(-8, -14, -4, 2)..moveTo(-2, -30)..quadraticBezierTo(8, -16, 10, 2), strich(band, 0.7))
        ..drawCircle(const Offset(-2, -25), 1.6, Paint()..color = band);
    }
    c.restore();
    if (krempe != null) {
      c
        ..drawPath(krempe, Paint()..color = f)
        ..drawPath(krempe, strich(hell, 0.6));
    }
  }

  static void _staub(Canvas c, String art) {
    final alles = _krone(art);
    if (_krempe(art) case final k?) alles.addPath(k, Offset.zero);
    c
      ..save()
      ..clipPath(alles)
      ..drawRect(const Rect.fromLTRB(-46, -52, 46, 14), Paint()..color = const Color(0xC2A69E90));
    for (var i = 0; i < 90; i++) {
      c.drawCircle(Offset(-42 + 84 * wuerfel(i), -46 + 56 * wuerfel(i + 200)), 0.8 + 2.4 * wuerfel(i + 60), Paint()..color = i.isEven ? const Color(0x66D9D0BE) : const Color(0x55786F60));
    }
    c.restore();
    // Spinnweben zwischen Krone und Krempe.
    final p = strich(const Color(0xD9F0EADC), 0.35);
    for (final (o, w) in const [(Offset(-21, -14), 1.0), (Offset(20, -20), -1.0)]) {
      for (var i = 0; i < 5; i++) {
        c.drawLine(o, o + Offset(-15 * w * math.cos(i * 0.36), 15 * math.sin(i * 0.36)), p);
      }
      for (final r in const [5.0, 9.0, 13.0]) {
        final weg = Path();
        for (var i = 0; i < 5; i++) {
          final q = o + Offset(-r * w * math.cos(i * 0.36), r * math.sin(i * 0.36));
          i == 0 ? weg.moveTo(q.dx, q.dy) : weg.lineTo(q.dx, q.dy);
        }
        c.drawPath(weg, p);
      }
    }
  }

  // ------------------------------------------------------------------ Samstag, neun Uhr am Abend

  static const _hoehe = 108.0, _decke = 56.0;

  void _maleFest(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 74), schmal = s.width < s.height;
    // Erst das Schloss im Wind, dann durch die Erde hinunter in den Keller.
    final runter = a.i == _fest ? sanft(a.her(_fest), 1.5, 4.1) : 1.0, hoch = _hoehe * (1 - runter);
    final schrie = a.i == _schrei && a.mal > 0 ? a.seit - _dann : -1.0, t = schrie > 0 ? a.zeit - schrie : a.zeit;
    // Kurz ruckt alles.
    c.translate(schrie > 0 && schrie < 0.35 ? 0.7 * math.sin(schrie * 90) * (1 - schrie / 0.35) : 0, hoch);
    if (b.hoch + hoch > _hoehe) _draussen(c, b, a.zeit);
    _erde(c, b, a.zeit);
    _keller(c, b, a, t, schrie, schmal);
    c.restore();
    if (schrie > 0) {
      // Das Licht zuckt, bleibt aber noch an.
      final z = schrie > 1.0 && schrie < 2.0 ? (wuerfel((schrie * 14).floor()) > 0.5 ? 0.5 : 0.0) : (schrie > 2 ? 0.22 : 0.0);
      if (z > 0) c.drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(6, 4, 16, z));
    }
    _dunkelRand(c, s);
  }

  static void _draussen(Canvas c, Buehne b, double t) {
    const boden = -_hoehe;
    verlauf(c, Rect.fromLTRB(0, boden - b.hoch - 1, b.breit, boden + 1), const [Color(0xFF0D1230), Color(0xFF232C5E), Color(0xFF4A4680)], const [0, 0.6, 1]);
    final mond = Offset(b.breit * 0.2, boden - b.hoch * 0.76);
    schein(c, mond, 22, const Color(0xFFE8ECFF), 0.45);
    c.drawCircle(mond, 5.4, Paint()..color = const Color(0xFFF6F3E4));
    // Wolkenfetzen jagen darüber.
    for (var i = 0; i < 6; i++) {
      final x = (i * 47.0 + t * (13 + 5 * wuerfel(i))) % (b.breit + 90) - 50, y = boden - b.hoch * (0.62 + 0.3 * wuerfel(i + 3));
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 14, y - 5, x + 26, y - 1)..quadraticBezierTo(x + 38, y - 3, x + 46, y + 1)..quadraticBezierTo(x + 24, y + 3, x, y)..close(), Paint()..color = const Color(0x665A5E96));
    }
    // Unten in der Ferne die Stadt.
    for (var i = 0; i < 70; i++) {
      c.drawRect(Rect.fromLTWH(b.breit * wuerfel(i), boden - 1.6 - 5 * wuerfel(i + 80) * wuerfel(i + 20), 0.5, 0.6), Paint()..color = i % 4 == 0 ? const Color(0xFFFF9E6A) : const Color(0xCCFFE0A0));
    }
    c
      ..save()
      ..translate(b.breit * 0.56, boden)
      ..drawPicture(_schloss)
      ..restore();
    // Bäume biegen sich, Blätter fliegen.
    for (final (x, g) in [(0.05, 1.2), (0.17, 0.8), (0.95, 1.1)]) {
      final biegt = 0.13 + 0.05 * math.sin(t * 2.3 + x * 9);
      c
        ..save()
        ..translate(b.breit * x, boden + 1)
        ..scale(g)
        ..drawPath(Path()..moveTo(-0.8, 0)..quadraticBezierTo(1, -10, 26 * biegt, -20)..lineTo(26 * biegt + 0.8, -20)..quadraticBezierTo(2, -9, 0.9, 0)..close(), Paint()..color = const Color(0xFF171331));
      for (var i = 0; i < 7; i++) {
        final w = -2.5 + i * 0.42 + biegt, von = Offset(18 * biegt + i * 0.2, -12 - i * 1.3), bis = von + Offset(math.cos(w) * 9 + 6 * biegt * 4, math.sin(w) * 8);
        c.drawPath(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo((von.dx + bis.dx) / 2, von.dy - 4, bis.dx, bis.dy), strich(const Color(0xFF171331), 0.7));
      }
      c.restore();
    }
    for (var i = 0; i < 12; i++) {
      final x = (wuerfel(i) * b.breit + t * (30 + 20 * wuerfel(i + 7))) % (b.breit + 20) - 10, y = boden - 4 - 34 * wuerfel(i + 2) + 4 * math.sin(t * 3 + i);
      c
        ..save()
        ..translate(x, y)
        ..rotate(t * 6 + i)
        ..drawOval(const Rect.fromLTRB(-0.9, -0.4, 0.9, 0.4), Paint()..color = const Color(0xFFB0693C))
        ..restore();
    }
  }

  /// Die Erde dazwischen: Steine und ein Maulwurf, der von der Musik wach ist.
  static void _erde(Canvas c, Buehne b, double t) {
    const boden = -_hoehe;
    verlauf(c, Rect.fromLTRB(0, boden, b.breit, -_decke + 2), const [Color(0xFF2B2340), Color(0xFF3E2C38), Color(0xFF2A1D2A)], const [0, 0.3, 1]);
    c.drawRect(Rect.fromLTRB(0, boden, b.breit, boden + 1.6), Paint()..color = const Color(0xFF2F4A46));
    for (var i = 0; i < 46; i++) {
      final o = Offset(b.breit * wuerfel(i + 0.3), boden + 5 + 45 * wuerfel(i + 90)), g = 0.8 + 2.2 * wuerfel(i + 40);
      c.drawOval(Rect.fromCenter(center: o, width: g * 2.2, height: g * 1.5), Paint()..color = i.isEven ? const Color(0xFF574152) : const Color(0xFF4A3646));
    }
    final mx = b.breit * 0.6, wackelt = 0.12 * math.sin(t * math.pi * 4);
    c
      ..drawOval(Rect.fromLTRB(mx - 9, boden + 21, mx + 9, boden + 32), Paint()..color = const Color(0xFF1A1220))
      ..save()
      ..translate(mx, boden + 31)
      ..rotate(wackelt)
      ..drawOval(const Rect.fromLTRB(-5, -7, 5, 0.6), Paint()..color = const Color(0xFF4A4656))
      ..drawOval(const Rect.fromLTRB(3.4, -3.6, 6.4, -1.6), Paint()..color = const Color(0xFFE8A0A0))
      ..drawCircle(const Offset(2.8, -4.6), 0.4, Paint()..color = const Color(0xFFF6F0E2))
      ..restore();
    // Zwei Lichtschächte, durch die der Wind pfeift.
    for (final x in [b.breit * 0.4, b.breit * 0.8]) {
      c
        ..drawPath(Path()..moveTo(x - 3, boden + 1)..lineTo(x + 3, boden + 1)..lineTo(x + 6, -_decke + 16)..lineTo(x - 6, -_decke + 16)..close(), Paint()..shader = ui.Gradient.linear(Offset(0, boden), const Offset(0, -_decke + 10), const [Color(0xFF6A5A6E), Color(0xFFE8A860)]))
        ..drawRect(Rect.fromLTRB(x - 3.6, boden + 0.4, x + 3.6, boden + 1.6), Paint()..color = const Color(0xFF14101E));
      for (var i = 0; i < 4; i++) {
        c.drawRect(Rect.fromLTWH(x - 2.4 + i * 1.5, boden + 0.4, 0.4, 2), Paint()..color = const Color(0xFF14101E));
      }
      for (var i = 0; i < 4; i++) {
        final z = (t * 1.4 + i / 4) % 1, y = boden + z * 50;
        c.drawPath(Path()..moveTo(x - 1.4 + i, y)..quadraticBezierTo(x - 3 + i, y + 3, x - 0.4 + i, y + 6)..quadraticBezierTo(x + 1 + i, y + 8, x - 0.6 + i, y + 9.4), strich(Color.fromRGBO(255, 255, 255, 0.35 * math.sin(z * math.pi)), 0.3));
      }
    }
  }

  static void _maleSchloss(Canvas c) {
    final wand = Paint()..color = const Color(0xFF1C1A3A), dach = Paint()..color = const Color(0xFF2C2A54), an = Paint()..color = _warm;
    c
      ..drawPath(Path()..moveTo(-60, 1)..quadraticBezierTo(-30, -5, 0, -5)..quadraticBezierTo(34, -5, 58, 1)..close(), wand)
      ..drawRect(const Rect.fromLTRB(-32, -22, 30, 0), wand)
      ..drawPath(Path()..moveTo(-34, -22)..lineTo(-26, -33)..lineTo(24, -33)..lineTo(32, -22)..close(), dach);
    // Der dicke Turm.
    c
      ..drawRect(const Rect.fromLTRB(-8, -48, 9, 0), Paint()..color = const Color(0xFF26234A))
      ..drawRect(const Rect.fromLTRB(-10, -51, 11, -47), wand);
    for (var x = -10.0; x < 10; x += 4.4) {
      c.drawRect(Rect.fromLTRB(x, -54, x + 2.6, -51), wand);
    }
    c.drawPath(Path()..moveTo(-7, -52)..lineTo(0.5, -66)..lineTo(8, -52)..close(), dach);
    for (final x in const [-32.0, 24.0]) {
      c
        ..drawRect(Rect.fromLTRB(x - 1, -30, x + 7, 0), wand)
        ..drawPath(Path()..moveTo(x - 2, -30)..lineTo(x + 3, -41)..lineTo(x + 8, -30)..close(), dach);
    }
    // Oben ist fast alles dunkel. Nur unten am Sockel leuchtet es.
    for (final (x, y) in const [(-2.0, -40.0), (18.0, -14.0)]) {
      c.drawRRect(RRect.fromLTRBAndCorners(x, y, x + 3, y + 5, topLeft: const Radius.circular(1.5), topRight: const Radius.circular(1.5)), an);
    }
    for (final (x, y) in const [(-22.0, -15.0), (-15.0, -15.0), (12.0, -15.0), (-2.0, -24.0), (4.0, -30.0)]) {
      c.drawRRect(RRect.fromLTRBAndCorners(x, y, x + 3, y + 5, topLeft: const Radius.circular(1.5), topRight: const Radius.circular(1.5)), Paint()..color = const Color(0xFF343062));
    }
    for (var i = 0; i < 8; i++) {
      c.drawRRect(RRect.fromLTRBAndCorners(-29.0 + i * 7.6, -4, -25.6 + i * 7.6, -1.4, topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6)), an);
    }
  }

  void _keller(Canvas c, Buehne b, Ankunftsstand a, double t, double schrie, bool schmal) {
    // Gewölbe: warmer Stein, breite Bögen, Lichterketten.
    c.drawRect(Rect.fromLTRB(0, -_decke, b.breit, 1), Paint()..color = const Color(0xFF6A4248));
    final bogen = schmal ? 40.0 : 46.0, x0 = b.breit * (schmal ? 0.24 : 0.3), n = (b.breit / bogen).ceil() + 1, ab = x0 - bogen * 1.5;
    for (var i = -1; i <= n; i++) {
      final x = ab + i * bogen;
      final p = Path()..moveTo(x + 3, 1)..lineTo(x + 3, -24)..cubicTo(x + 4, -44, x + bogen - 4, -44, x + bogen - 3, -24)..lineTo(x + bogen - 3, 1)..close();
      c
        ..drawPath(p, Paint()..color = const Color(0xFF8A5550))
        ..drawPath(p, strich(const Color(0xFF4A2C38), 1.4))
        ..drawRect(Rect.fromLTRB(x - 3, -26, x + 3, -23.4), Paint()..color = const Color(0xFFA87066))
        ..drawRect(Rect.fromLTRB(x - 3, -2, x + 3, 1), Paint()..color = const Color(0xFF4A2C38));
      for (var k = 0; k < 7; k++) {
        final w = wuerfel(i * 9 + k);
        c.drawRRect(RRect.fromLTRBR(x + 6 + (bogen - 16) * w, -30 + 26 * wuerfel(i + k * 5), x + 10 + (bogen - 16) * w, -28.2 + 26 * wuerfel(i + k * 5), const Radius.circular(0.5)), Paint()..color = const Color(0xFF9A625A));
      }
      // Lichterkette von Pfeiler zu Pfeiler.
      for (var k = 0; k < 7; k++) {
        final w = (k + 0.5) / 7, o = Offset(x + bogen * w, -40 + 14 * w * (1 - w)), leuchtet = schrie > 0 || math.sin(t * 6 + k * 2 + i) > -0.3;
        if (leuchtet) schein(c, o, 4.6, _bunt[(k + i + 9) % 4], 0.5);
        c.drawCircle(o, 0.8, Paint()..color = leuchtet ? mische(_bunt[(k + i + 9) % 4], Colors.white, 0.5) : const Color(0xFF4A2C38));
      }
    }
    // Bunte Lichtkegel wandern über alles, bis jemand schreit.
    if (schrie < 1) {
      for (var i = 0; i < 3; i++) {
        final x = b.breit * (0.2 + 0.3 * i) + 16 * math.sin(t * 0.9 + i * 2), o = Offset(b.breit * (0.25 + 0.25 * i), -_decke);
        c.drawPath(Path()..moveTo(o.dx - 1, o.dy)..lineTo(o.dx + 1, o.dy)..lineTo(x + 13, 2)..lineTo(x - 13, 2)..close(), Paint()..shader = ui.Gradient.linear(o, Offset(x, 2), [_bunt[i].withValues(alpha: 0.42), _bunt[i].withValues(alpha: 0.04)]));
      }
    }
    verlauf(c, Rect.fromLTRB(0, 0, b.breit, b.tief + 1), const [Color(0xFF7A4A44), Color(0xFF3E242E), Color(0xFF1A1018)], const [0, 0.3, 1]);
    for (var i = 0; i < 9; i++) {
      final x = b.breit / 2 + (i - 4) * b.breit * 0.14;
      c.drawLine(Offset(x, 1), Offset(b.breit / 2 + (x - b.breit / 2) * 1.9, b.tief), strich(const Color(0x33200F18), 0.5));
    }

    _gaesteMalen(c, b, a, t, schrie, x0, schmal);
    _buffet(c, Offset(x0 + 15, 1.6), a, t);
    _herrSchneider(c, Offset(x0 + (schmal ? 38 : 44), 2), a, schrie, t);
    _dich(c, Offset(x0, 2.4), a, schrie, t);
  }

  static const _bunt = [Color(0xFFFF6FA8), Color(0xFF5CC8F0), Color(0xFFFFD35C), Color(0xFF7BE0A0)];

  void _gaesteMalen(Canvas c, Buehne b, Ankunftsstand a, double t, double schrie, double x0, bool schmal) {
    final schlag = t * 2.1, kenntMan = a.i == _schrei ? 11 : const [0, 4, 8, 11][a.mal.clamp(0, 3)], vorher = a.i == _schrei || a.mal == 0 ? kenntMan : const [0, 4, 8, 11][a.mal - 1];
    final schilder = <(String, Offset, double)>[];
    for (var i = 0; i < 20; i++) {
      // Hinten vierzehn dicht an dicht, davor sechs am Rand der Tanzfläche.
      final hinten = i < 14, x = hinten ? b.breit * (i + 0.5) / 14 + 1.4 * (wuerfel(i) - 0.5) : (schmal ? x0 + 12 + (i - 14) * 9.0 : (i < 16 ? x0 - 34 + (i - 14) * 15 : x0 + 62 + (i - 16) * 14.0));
      if (x > b.breit + 6 || x < -6 || !hinten && schmal) continue;
      final takt = schlag + i * 0.37, huepft = schrie > 0 ? 0.0 : (math.sin(takt * math.pi).abs()) * 1.3, haltung = schrie > 0.1 ? 3 : ((takt.floor() + i) * 7 % 3);
      final g = hinten ? 0.9 : 1.02, rechts = schrie > 0.15 ? x < b.breit / 2 : wuerfel(i + 3) > 0.5 != (takt / 4).floor().isEven;
      c
        ..save()
        ..translate(x, (hinten ? -1.6 : 1.8) - huepft)
        ..scale(rechts ? g : -g, g)
        ..drawPicture(_haltungen[i][haltung])
        ..restore();
      if (i < kenntMan) schilder.add((_gaeste[i].$1, Offset(x, -31.4 - (i % 3) * (schmal ? 3.6 : 2.6)), i < vorher || a.i == _schrei ? 9 : a.seit - 0.25 - 0.1 * (i - vorher)));
    }
    if (a.i == _schrei && a.mal > 0) return;
    for (final (name, o, seit) in schilder) {
      final auf = Curves.easeOutBack.transform((seit / 0.4).clamp(0.0, 1.0)), y = o + Offset(0, 0.35 * math.sin(t * 1.6 + o.dx));
      if (auf <= 0) continue;
      final w = name.length * 1.12 + 2.2;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: y, width: w * auf, height: 3.1 * auf), const Radius.circular(1)), Paint()..color = const Color(0xF2FFF6E0));
      if (auf > 0.6) schreibe(c, name, y, gross: 2.2, farbe: const Color(0xFF3A1F30), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1));
    }
  }

  static void _buffet(Canvas c, Offset o, Ankunftsstand a, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawOval(const Rect.fromLTRB(-11, -1, 13, 1.6), Paint()..color = const Color(0x66000000))
      ..drawRect(const Rect.fromLTRB(-10, -11, 12, 0), Paint()..color = const Color(0xFFF1E6D2))
      ..drawRect(const Rect.fromLTRB(-11, -12, 13, -10.4), Paint()..color = const Color(0xFFFFF9EC));
    for (var i = 0; i < 6; i++) {
      c.drawPath(Path()..moveTo(-10 + i * 3.7, -10.4)..quadraticBezierTo(-8.2 + i * 3.7, -7.6, -6.3 + i * 3.7, -10.4), strich(const Color(0xFFD6437F), 0.5));
    }
    // Schüssel, Börek, Trauben.
    c
      ..drawPath(Path()..moveTo(-1.6, -15)..lineTo(5.4, -15)..quadraticBezierTo(4.6, -12, 2, -12)..quadraticBezierTo(-0.8, -12, -1.6, -15)..close(), Paint()..color = const Color(0xFF3F9CB0))
      ..drawOval(const Rect.fromLTRB(-1.2, -16.6, 5, -14), Paint()..color = const Color(0xFF7BB04A));
    for (final (x, y) in const [(0.4, -16.0), (2.4, -16.5), (3.8, -15.7)]) {
      c.drawCircle(Offset(x, y), 0.8, Paint()..color = const Color(0xFFE2553C));
    }
    for (final (x, y) in const [(7.0, -12.8), (9.4, -12.8), (11.6, -12.8), (8.2, -14.4), (10.6, -14.4), (9.4, -16.0)]) {
      c.drawRRect(RRect.fromLTRBR(x - 1.2, y - 0.8, x + 1.2, y + 0.8, const Radius.circular(0.6)), Paint()..color = const Color(0xFFE0A450));
    }
    // Deine leeren Teller, einer nach dem anderen.
    final leer = a.i == _schrei ? 3 : a.mal;
    for (var i = 0; i < leer; i++) {
      final da = i == leer - 1 && a.i == _fest ? sanft(a.seit, 0.55, 0.85) : 1.0, y = -12.4 - i * 0.9 - 4 * (1 - da);
      if (da <= 0) continue;
      c
        ..drawOval(Rect.fromLTRB(-9.8, y - 0.9, -3.4, y + 0.7), Paint()..color = const Color(0xFFBFD2DA))
        ..drawOval(Rect.fromLTRB(-9.8, y - 1.2, -3.4, y + 0.3), Paint()..color = const Color(0xFFF7FBFC));
    }
    c.restore();
  }

  void _dich(Canvas c, Offset o, Ankunftsstand a, double schrie, double t) {
    final isst = a.i == _fest && a.mal > 0 ? stoss(a.seit, 0.7) : 0.0, fragt = a.i == _schrei && a.mal > 0 ? sanft(a.seit, 0, 0.35) : 0.0, erschrickt = sanft(schrie, 0, 0.12);
    if (a.i == _schrei && a.mal > 0 && schrie < 0.5) {
      blase(c, o + const Offset(3.2, -28.2), l.ankunft_sk_frage, sanft(a.seit, 0.1, 0.45) * (1 - sanft(schrie, 0.1, 0.25)), gross: 2.8);
    }
    c
      ..save()
      ..translate(o.dx, o.dy - 1.2 * erschrickt * (1 - sanft(schrie, 0.12, 0.4)));
    // Der Teller: erst in der Hand, dann nicht mehr.
    final faellt = schrie - 0.15;
    void teller(Canvas c) {
      c
        ..drawOval(const Rect.fromLTRB(-3, -1, 3.4, 0.6), Paint()..color = const Color(0xFFF7FBFC))
        ..drawOval(const Rect.fromLTRB(-1.6, -1.8, 1.8, -0.2), Paint()..color = const Color(0xFFE0A450));
    }

    _du.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.95,
      zeit: t,
      nickt: isst > 0 ? 0.12 * isst : -0.1 * erschrickt,
      beugt: -0.08 * erschrickt,
      hand: erschrickt > 0 ? const Offset(2.8, -23.6) : fragt > 0 ? Offset(4.4, -19 - 6.6 * fragt) : Offset(3.6 - 0.8 * isst, -15 - 6.6 * isst),
      andere: erschrickt > 0.5 ? const Offset(5.4, -18) : const Offset(5.2, -15),
      inDerAnderen: faellt > 0 ? null : (a.i == _schrei || a.mal < 3 || a.seit < 0.6) ? teller : null,
      inDerHand: isst > 0.05 ? (c) => c.drawRRect(RRect.fromLTRBR(-0.9, -1.6, 0.9, -0.2, const Radius.circular(0.4)), Paint()..color = const Color(0xFFE0A450)) : null,
    );
    if (faellt > 0) {
      final y = -15 + 60 * faellt * faellt;
      if (y < 0) {
        c
          ..save()
          ..translate(5.6, y)
          ..rotate(faellt * 5);
        teller(c);
        c.restore();
      } else {
        final z = math.min(1.0, (faellt - 0.5) * 2.4);
        for (var i = 0; i < 9; i++) {
          final v = Offset((wuerfel(i) - 0.5) * 16, -4 * math.sin(z * math.pi) * wuerfel(i + 4));
          c
            ..save()
            ..translate(5.6 + v.dx * z, v.dy)
            ..rotate(i + z * 3)
            ..drawPath(Path()..moveTo(-0.9, 0)..lineTo(0.7, -0.5)..lineTo(0.4, 0.6)..close(), Paint()..color = const Color(0xFFF7FBFC))
            ..restore();
        }
      }
    }
    c.restore();
  }

  static void _herrSchneider(Canvas c, Offset o, Ankunftsstand a, double schrie, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(schrie > 0.2 ? 1.08 : -1.08, 1.08);
    _schneider.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: t, nickt: a.i == _schrei && a.mal > 0 && schrie < 0 ? 0.08 * math.sin(a.seit * 7) : 0, hand: const Offset(4.4, -15.6), inDerHand: (c) => c
      ..drawRRect(RRect.fromLTRBR(-0.9, -3, 0.9, 0.2, const Radius.circular(0.3)), Paint()..color = const Color(0xCCFFE8B8))
      ..drawRect(const Rect.fromLTRB(-0.9, -1.9, 0.9, 0.1), Paint()..color = const Color(0xFFE08A3C)));
    c.restore();
  }
}
