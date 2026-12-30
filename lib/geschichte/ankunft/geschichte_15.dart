import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Tauwetter: ein Anruf im Flüsterton, fünf Dachrinnen, eine Tür, an die man laut klopfen soll, und ein Schnee, der
/// alles zurückgibt.
class AnkunftTauwetter extends Ankunftsbild {
  AnkunftTauwetter(super.look);

  static const _anruf = 0, _tropfen = 1, _schild = 2;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_tau', 'atmo_tau'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.8,
      schnitt: true,
      klang: () => Klang.instanz.spiele('telefon', laut: 0.5),
      tat: Tat.tippen((l) => l.ankunft_g15_stiefel, Icons.ice_skating_rounded, mal: 2, pause: 0.8, ab: 2.6, klang: (_) => Klang.instanz.spiele('gang_gummi', varianten: 4, laut: 0.7, nach: const Duration(milliseconds: 320))),
    ),
    Augenblick(
      zeile: 1,
      nach: 1.4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g15_lauschen, Icons.hearing_rounded, dauer: 8, ab: 0.8, klang: (z) => Klang.instanz.spiele('tau', varianten: 3, laut: 0.3 + 0.06 * (z % 5), spuerbar: false)),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.2,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g15_klopfen, Icons.back_hand_outlined, mal: 3, pause: 0.9, ab: 1.6, klang: (n) {
        Klang.instanz.spiele('ding_poch', varianten: 3, laut: 0.3 + 0.25 * n);
        if (n == 3) Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.8, nach: const Duration(milliseconds: 780));
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 2.4,
      tat: Tat.halten((l) => l.ankunft_g15_warten, Icons.wb_sunny_outlined, dauer: 8, ab: 0.6, klang: (z) {
        if (z.isOdd) Klang.instanz.spiele('tau', varianten: 3, laut: 0.35, spuerbar: false);
        if (z == 17) Klang.instanz.spiele('blatt', varianten: 4, laut: 0.6);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false), _duDrin = Fussgaenger(look, karton: false, schal: false);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), _gummi = Color(0xFFE0B22E), _nass = Color(0xFFD5E2EC);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _anruf:
        _telefon(c, b, a, schmal);
      case _tropfen:
        _rinnen(c, b, a, schmal);
      case _schild:
        _tuer(c, b, a, schmal);
      default:
        _schneeGeht(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Ein gelber Gummistiefel, Sohle auf dem Boden, Spitze nach rechts.
  static void _stiefel(Canvas c, Offset o, {double hell = 1}) {
    final f = mische(const Color(0xFF6A5420), _gummi, hell);
    c
      ..drawPath(
        Path()
          ..moveTo(o.dx - 1.7, o.dy - 7.4)
          ..lineTo(o.dx + 1.6, o.dy - 7.4)
          ..lineTo(o.dx + 1.7, o.dy - 3)
          ..quadraticBezierTo(o.dx + 4.6, o.dy - 2.4, o.dx + 4.6, o.dy)
          ..lineTo(o.dx - 1.8, o.dy)
          ..close(),
        Paint()..color = f,
      )
      ..drawRect(Rect.fromLTRB(o.dx - 1.9, o.dy - 0.6, o.dx + 4.8, o.dy + 0.3), Paint()..color = mische(f, Colors.black, 0.4))
      ..drawRect(Rect.fromLTRB(o.dx - 1.9, o.dy - 7.8, o.dx + 1.8, o.dy - 6.8), Paint()..color = mische(f, Colors.white, 0.35));
  }

  // ------------------------------------------------------------------ Zwanzig vor sieben, und er flüstert

  void _telefon(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, ganz = Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), geht = sanft(t, 1.4, 2), n = a.mal;
    // Links du, rechts Walter, dazwischen ein Schnitt wie im Kino. Am Handy liegt er quer.
    final hier = schmal
        ? (Path()..addPolygon([Offset(-1, -b.hoch * 0.4), Offset(b.breit + 1, -b.hoch * 0.52), Offset(b.breit + 1, b.tief + 1), Offset(-1, b.tief + 1)], true))
        : (Path()..addPolygon([ganz.topLeft, Offset(b.breit * 0.56, ganz.top), Offset(b.breit * 0.46, ganz.bottom), ganz.bottomLeft], true));
    // Bei ihm: eine Telefonzelle, Schnee bis an die Knie, und alles tropft.
    final wx = schmal ? b.breit * 0.62 : b.breit * 0.74, wy = schmal ? -b.hoch * 0.52 : 0.0;
    c
      ..save()
      ..translate(0, wy);
    Jahr.himmel(c, (e: b.e, y0: b.y0, breit: b.breit, hoch: b.hoch, tief: b.tief), Jahr.morgen);
    Jahr.zeile(c, b, 40, hoch: 36, saat: 2, licht: 0.18, schnee: 0.8, dunkel: 0.42);
    c.drawRect(Rect.fromLTRB(-1, 0, b.breit + 1, 40), Paint()..color = const Color(0xFFAFC0D6));
    final zelle = Rect.fromLTRB(wx - 9, -36, wx + 9, 1);
    schein(c, zelle.center, 28, const Color(0xFFFFF0B8), 0.34);
    c
      ..drawRect(zelle, Paint()..color = const Color(0xFFE8C22E))
      ..drawRect(Rect.fromLTRB(wx - 7, -31, wx + 7, 0), Paint()..color = const Color(0xFFFFF3C8))
      ..drawRect(Rect.fromLTRB(wx + 3.6, -22, wx + 7, -13), Paint()..color = const Color(0xFF3A3640));
    schreibe(c, l.ankunft_g15_telefon, Offset(wx, -33.6), gross: 2.8, farbe: const Color(0xFF2A2024), stil: _titel, breite: 17);
    Leute.walter.male(c, Offset(wx - 1, 0.4), zeit: t, nickt: 0.16 + 0.03 * math.sin(t * 5), beugt: 0.08, hand: const Offset(0.8, -23.6), andere: const Offset(4, -21), amKopf: _hoerer);
    for (final x in const [-3.4, 3.4]) {
      c.drawRect(Rect.fromLTRB(wx + x - 0.25, -31, wx + x + 0.25, 0), Paint()..color = const Color(0x66C79A2E));
    }
    // Geflüster ist klein geschrieben.
    if (geht > 0) {
      for (var i = 0; i < 3; i++) {
        final v = (t * 0.5 + i / 3) % 1;
        schreibe(c, l.ankunft_g15_psst, Offset(wx - 13 - 9 * v, -24 - 6 * v + 2 * math.sin(i * 2.0)), gross: 2.6 + 0.8 * v, farbe: const Color(0xFF2B3050), alpha: (1 - v) * geht);
      }
    }
    c.drawPath(Path()..moveTo(-1, 0.6)..quadraticBezierTo(wx - 24, -7, wx - 9, -4.6)..quadraticBezierTo(wx, -3.6, wx + 10, -5)..quadraticBezierTo(wx + 26, -8, b.breit + 1, -2)..lineTo(b.breit + 1, 44)..lineTo(-1, 44)..close(), Paint()..color = const Color(0xFFDCE6F4));
    c.restore();

    // Und hier: dein Büro, noch dunkel, du im Mantel, ein Stiefelpaar daneben.
    c
      ..save()
      ..clipPath(hier);
    final m = schmal ? b.breit * 0.46 : b.breit * 0.24;
    Haus.buero(c, b, m, hell: 0.42);
    Haus.fenster(c, Rect.fromLTWH(m - (schmal ? 26 : 32), -42, 17, 23), (c, r) => Haus.daecher(c, r, nacht: 0.55, weiss: true, zeit: t));
    c.drawCircle(Offset(m + 23, -38), 5, Paint()..color = const Color(0xFFF1E6D2));
    c.drawCircle(Offset(m + 23, -38), 5, strich(const Color(0xFF6D4636), 0.9));
    c
      ..drawLine(Offset(m + 23, -38), Offset(m + 23, -38) + const Offset(-1.2, 2.2), strich(const Color(0xFF2A2024), 0.7))
      ..drawLine(Offset(m + 23, -38), Offset(m + 23, -38) + const Offset(-3.2, 1.8), strich(const Color(0xFF2A2024), 0.45));
    Haus.lampe(c, b, m + 2, -b.hoch * (schmal ? 0.3 : 0.78) - (schmal ? 14 : 0), an: 0.8);
    Haus.stuhl(c, m - 8);
    Haus.tisch(c, m + 6, m + 34);
    // Das Telefon hüpft, bis du abhebst.
    final huepft = geht > 0 ? 0.0 : 0.5 * math.sin(t * 40) * ((t % 1) < 0.6 ? 1 : 0), to = Offset(m + 19 + huepft, -11.4 - huepft.abs());
    c
      ..drawPath(Path()..moveTo(to.dx - 4, to.dy)..lineTo(to.dx - 2.4, to.dy - 3)..lineTo(to.dx + 2.4, to.dy - 3)..lineTo(to.dx + 4, to.dy)..close(), Paint()..color = const Color(0xFF17131A))
      ..drawCircle(to + const Offset(0, -1.5), 1.1, Paint()..color = const Color(0xFFD9CFBA));
    if (geht < 0.5) c.drawArc(Rect.fromCenter(center: to + const Offset(0, -2.2), width: 9, height: 5), math.pi * 1.1, math.pi * 0.8, false, strich(const Color(0xFF17131A), 1.3));
    // Die Stiefel springen an ihre Füße.
    void stiefel(int i) {
      final da = n > i, v = da ? (n == i + 1 ? sanft(a.seit, 0, 0.34) : 1.0) : 0.0, von = Offset(m - 20 + i * 5.4, 1.4), nach = Offset(m - 8 + (i == 0 ? 4.4 : 6.0), 0.7);
      _stiefel(c, Offset.lerp(von, nach, v)! + Offset(0, -9 * math.sin(v * math.pi)), hell: 0.8);
    }

    if (n > 0) stiefel(0);
    c
      ..save()
      ..translate(m - 8, 0.6);
    _duDrin.sitze(c, licht: 0.86, zeit: t, nickt: 0.05 + 0.14 * stoss(a.seit, 0.5), beugt: 0.16 * stoss(a.seit, 0.5), hand: geht > 0 ? Offset(1.4 + 0.2 * math.sin(t), -23.4) : const Offset(5.2, -13.4), andere: n > 0 ? Offset(6, -12 + 3 * stoss(a.seit, 0.5)) : const Offset(4.4, -13.2), amKopf: geht > 0 ? _hoerer : null);
    c.restore();
    if (n == 0) stiefel(0);
    stiefel(1);
    c.restore();
    c.drawPath(
      schmal ? (Path()..moveTo(-1, -b.hoch * 0.4)..lineTo(b.breit + 1, -b.hoch * 0.52)) : (Path()..moveTo(b.breit * 0.56, ganz.top)..lineTo(b.breit * 0.46, ganz.bottom)),
      strich(const Color(0xFFF7F0DF), 1.1),
    );
  }

  static void _hoerer(Canvas c) => c
    ..drawLine(const Offset(-0.9, -0.2), const Offset(0.7, 2.9), strich(const Color(0xFF17131A), 0.8))
    ..drawCircle(const Offset(-0.8, -0.2), 0.85, Paint()..color = const Color(0xFF17131A))
    ..drawCircle(const Offset(1, 3), 0.8, Paint()..color = const Color(0xFF17131A));

  // ------------------------------------------------------------------ Jede Dachrinne hat ihren Takt

  void _rinnen(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, weit = schmal ? 118.0 : 66.0, weg = 10 + weit * u;
    Jahr.himmel(c, b, Jahr.morgen);
    Jahr.sonne(c, Offset(b.breit * 0.8 - weg * 0.1, -b.hoch * 0.8), 5, farbe: const Color(0xFFFFE0A0));
    Jahr.zeile(c, b, 60 + weg * 0.4, hoch: 42, saat: 8, fern: 0.55, schnee: 0.8);
    c
      ..save()
      ..translate(-weg, 0);
    // Eine einzige lange Wand mit lauter Rinnen, unter jeder steht etwas anderes.
    final bis = b.breit + weit + 20;
    for (var i = 0; i * 34 - 10 < bis; i++) {
      final x = i * 34.0 - 10, f = const [Color(0xFFD9B98C), Color(0xFFB9C4B0), Color(0xFFD9A08A), Color(0xFFC3C9D2)][i % 4], h = 43.0 + 3 * (i % 3);
      if (x + 34 < weg || x > weg + b.breit) continue;
      c
        ..drawRect(Rect.fromLTRB(x, -h, x + 34.2, 1), Paint()..color = f)
        ..drawRect(Rect.fromLTRB(x, -3, x + 34.2, 1), Paint()..color = mische(f, Colors.black, 0.28))
        ..drawPath(Path()..moveTo(x - 0.6, -h)..lineTo(x + 3, -h - 9)..lineTo(x + 31, -h - 9)..lineTo(x + 34.6, -h)..close(), Paint()..color = const [Color(0xFF9A4F3E), Color(0xFF7E4A44)][i % 2])
        ..drawPath(Path()..moveTo(x + 1.6, -h - 4)..quadraticBezierTo(x + 10, -h - 10.6, x + 17, -h - 9.4)..quadraticBezierTo(x + 26, -h - 11.4, x + 32, -h - 5)..quadraticBezierTo(x + 26, -h - 6.2, x + 20, -h - 4.6)..quadraticBezierTo(x + 12, -h - 6.6, x + 1.6, -h - 4)..close(), Paint()..color = const Color(0xFFF1F5FA))
        ..drawRect(Rect.fromLTRB(x - 0.4, -h - 0.8, x + 34.6, -h + 1.1), Paint()..color = const Color(0xFF8FA0A8));
      for (final dx in const [5.0, 22.0]) {
        final r = Rect.fromLTWH(x + dx, -h + 7, 7.4, 10.4);
        c
          ..drawRect(r, Paint()..color = const Color(0xFF6F8EA4))
          ..drawRect(r, strich(const Color(0xFFF7F0DF), 0.9))
          ..drawLine(r.topCenter, r.bottomCenter, strich(const Color(0xFFF7F0DF), 0.6))
          ..drawRect(Rect.fromLTRB(r.left - 1, r.bottom + 0.4, r.right + 1, r.bottom + 1.6), Paint()..color = const Color(0xFFF7F0DF));
      }
      c.drawRRect(RRect.fromLTRBAndCorners(x + 3.4, -17, x + 11, 0, topLeft: const Radius.circular(3.6), topRight: const Radius.circular(3.6)), Paint()..color = const [Color(0xFF7A3B34), Color(0xFF3B6A58), Color(0xFF3F5686)][i % 3]);
      // Der Tropfen: hängt, wächst, fällt, und klingt, worauf er fällt.
      final takt = const [0.9, 1.35, 0.6, 1.7, 1.1, 0.75][i % 6], v = (t / takt + wuerfel(i)) % 1, tx = x + 27.0, ziel = const [-7.6, -13.4, -4.2, -9.2, -1.2, -6.6][i % 6], oben = -h + 1.6;
      _faenger(c, i % 6, Offset(tx, 1));
      for (final z in const [-3.4, 1.8]) {
        c.drawPath(Path()..moveTo(tx + z - 0.8, oben - 0.4)..lineTo(tx + z, oben + 4 + 2 * wuerfel(i + z))..lineTo(tx + z + 0.8, oben - 0.4)..close(), Paint()..color = const Color(0xCCE8F2FA));
      }
      final f1 = v < 0.45 ? 0.0 : Curves.easeIn.transform((v - 0.45) / 0.55), y = oben + 1.4 + (ziel - oben - 1.4) * f1, gr = v < 0.45 ? 0.5 + 1.2 * v : 1.0;
      c.drawPath(Path()..moveTo(tx, y - 1.9 * gr)..quadraticBezierTo(tx + 1.1 * gr, y - 0.2, tx, y + 0.6 * gr)..quadraticBezierTo(tx - 1.1 * gr, y - 0.2, tx, y - 1.9 * gr)..close(), Paint()..color = const Color(0xFF5E9CC4));
      if (v < 0.4) {
        final w = v / 0.4;
        c.drawArc(Rect.fromCenter(center: Offset(tx, ziel), width: 3 + 9 * w, height: 1.4 + 4 * w), math.pi * 1.1, math.pi * 0.8, false, strich(const Color(0xFFF7FBFF).withValues(alpha: 1 - w), 0.5));
        schreibe(c, const ['♪', '♫', '♩', '♬', '♪', '♩'][i % 6], Offset(tx + 4 + 3 * w, ziel - 5 - 9 * w), gross: 3.6 + 0.5 * (i % 3), farbe: const Color(0xFF3F5686), alpha: 1 - w);
      }
    }
    c.restore();
    Jahr.pflaster(c, b, weg, nass: 1, himmel: const Color(0xFFD9C4C0));
    _matsch(c, b, weg, 0);
    c
      ..save()
      ..translate(b.breit * (schmal ? 0.24 : 0.26), 2.4);
    _du.male(c, weg: weg, tempo: a.tempo * 0.8, licht: 1, zeit: t, nickt: -0.12 + 0.04 * math.sin(t * 4), andere: null, hand: a.tempo < 0.3 ? const Offset(0.4, -23) : null);
    c.restore();
  }

  /// Worauf es tropft: Eimer, Briefkasten, Schüssel, Regenschirm, Pfütze, Gießkanne.
  static void _faenger(Canvas c, int i, Offset o) {
    switch (i) {
      case 0:
        c
          ..drawPath(Path()..moveTo(o.dx - 4, o.dy - 8.4)..lineTo(o.dx + 4, o.dy - 8.4)..lineTo(o.dx + 3, o.dy)..lineTo(o.dx - 3, o.dy)..close(), Paint()..color = const Color(0xFF8FA0A8))
          ..drawOval(Rect.fromCenter(center: o + const Offset(0, -8.4), width: 8, height: 1.6), Paint()..color = const Color(0xFF5E9CC4));
      case 1:
        c
          ..drawRect(Rect.fromLTRB(o.dx - 0.6, o.dy - 8, o.dx + 0.6, o.dy), Paint()..color = const Color(0xFF3A3640))
          ..drawRRect(RRect.fromLTRBR(o.dx - 4.4, o.dy - 14.6, o.dx + 4.4, o.dy - 6.6, const Radius.circular(1.2)), Paint()..color = const Color(0xFFE0B22E))
          ..drawRect(Rect.fromLTRB(o.dx - 2.8, o.dy - 12.6, o.dx + 2.8, o.dy - 11.6), Paint()..color = const Color(0xFF3A3640));
      case 2:
        c
          ..drawPath(Path()..moveTo(o.dx - 5.4, o.dy - 5)..quadraticBezierTo(o.dx, o.dy + 3.4, o.dx + 5.4, o.dy - 5)..close(), Paint()..color = const Color(0xFFF7F0DF))
          ..drawLine(o + const Offset(-5.2, -4.8), o + const Offset(5.2, -4.8), strich(const Color(0xFFC0503C), 0.7));
      case 3:
        c
          ..drawPath(Path()..moveTo(o.dx - 8, o.dy - 2.4)..quadraticBezierTo(o.dx - 6, o.dy - 11, o.dx + 1, o.dy - 10.2)..quadraticBezierTo(o.dx + 8, o.dy - 9, o.dx + 8, o.dy - 1)..quadraticBezierTo(o.dx + 4, o.dy - 3.8, o.dx + 1, o.dy - 2)..quadraticBezierTo(o.dx - 3, o.dy - 4.2, o.dx - 8, o.dy - 2.4)..close(), Paint()..color = const Color(0xFFB2333C))
          ..drawLine(o + const Offset(1, -2), o + const Offset(2, 1), strich(const Color(0xFF3A2620), 0.7));
      case 4:
        c.drawOval(Rect.fromCenter(center: o + const Offset(0, 1), width: 13, height: 2.4), Paint()..color = const Color(0xFF9CC4DA));
      default:
        c
          ..drawRect(Rect.fromLTRB(o.dx - 3.6, o.dy - 7.6, o.dx + 3.6, o.dy), Paint()..color = const Color(0xFF3F7A56))
          ..drawLine(o + const Offset(3.4, -2), o + const Offset(9, -8), strich(const Color(0xFF3F7A56), 1.2))
          ..drawArc(Rect.fromCenter(center: o + const Offset(-1, -8), width: 7, height: 8), math.pi, math.pi, false, strich(const Color(0xFF2F5E42), 0.9));
    }
  }

  /// Schneereste am Straßenrand, unten schon grau.
  static void _matsch(Canvas c, Buehne b, double weg, double saat) {
    for (var i = ((weg - 60) / 38).floor(); i * 38 - weg < b.breit + 60; i++) {
      final x = i * 38 - weg + 16 * wuerfel(i + saat), w = 10 + 10 * wuerfel(i + 3 + saat);
      c
        ..drawPath(Path()..moveTo(x - w, 2)..quadraticBezierTo(x - w * 0.5, -3.4, x, -2.4)..quadraticBezierTo(x + w * 0.6, -3, x + w, 2)..close(), Paint()..color = const Color(0xFFB4BEC8))
        ..drawPath(Path()..moveTo(x - w * 0.86, 0.6)..quadraticBezierTo(x - w * 0.4, -4, x + 1, -3)..quadraticBezierTo(x + w * 0.5, -3, x + w * 0.8, 0.8)..quadraticBezierTo(x, -0.4, x - w * 0.86, 0.6)..close(), Paint()..color = const Color(0xFFF1F5FA));
    }
  }

  // ------------------------------------------------------------------ Bitte laut

  void _tuer(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, k = n > 0 ? stoss(a.seit, 0.26) : 0.0, runter = n >= 3 ? a.seit - 0.35 : -1.0, bebt = n > 0 ? 0.35 * n * math.sin(a.seit * 60) * math.max(0, 1 - a.seit * 3) : 0.0;
    heran(c, m, schmal ? 1 : 1.16, () {
      c.save();
      c.translate(bebt * 0.4, 0);
      c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), Paint()..color = const Color(0xFFC9A98C));
      for (var y = -b.hoch - 1; y < 0; y += 4.4) {
        for (var x = -60 + ((y / 4.4).round().isEven ? 0.0 : 5.0); x < b.breit + 60; x += 10) {
          if (wuerfel(x * 3 + y) > 0.72) c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 9.2, 3.8), const Radius.circular(0.4)), Paint()..color = const Color(0x1F7A3B2A));
        }
      }
      for (final x in schmal ? const [-26.0] : const [-58.0, 42.0]) {
        Haus.fenster(c, Rect.fromLTWH(m + x, -41, 15, 22), (c, r) => verlauf(c, r, const [Color(0xFF52667E), Color(0xFF8FA6B8)]));
      }
      // Nummer fünf, mit einem Schild, das nie jemand abgeschraubt hat.
      final r = Rect.fromLTRB(m - 9, -36, m + 9, 0);
      c
        ..drawRect(r.inflate(2), Paint()..color = const Color(0xFFE9DDC4))
        ..drawRect(r, Paint()..color = const Color(0xFF3B6A58))
        ..drawRect(Rect.fromLTRB(m - 6.6, -33, m + 6.6, -20), strich(const Color(0xFF2A4E40), 0.8))
        ..drawRect(Rect.fromLTRB(m - 6.6, -16, m + 6.6, -3), strich(const Color(0xFF2A4E40), 0.8))
        ..drawCircle(Offset(m + 7, -18), 0.9, Paint()..color = const Color(0xFFD7AE5C))
        ..drawRect(Rect.fromLTRB(m - 13, -0.6, m + 13, 1.6), Paint()..color = const Color(0xFFB9B0A6))
        ..drawCircle(Offset(m + 14.4, -30), 3, Paint()..color = const Color(0xFF3F5686))
        ..drawCircle(Offset(m + 14.4, -30), 3, strich(const Color(0xFFF7F0DF), 0.4));
      schreibe(c, '5', Offset(m + 14.4, -30), gross: 3.6, farbe: const Color(0xFFF7F0DF), stil: _titel);
      final so = Offset(m, -43.6), wackelt = 0.05 * n * math.sin(a.seit * 11) * math.max(0, 1 - a.seit * 0.8);
      c
        ..save()
        ..translate(so.dx, so.dy - 5)
        ..rotate(-0.03 + wackelt)
        ..translate(0, 5)
        ..drawRect(const Rect.fromLTRB(-15.4, -5, 16.6, 6.2), Paint()..color = const Color(0x55000000))
        ..drawRect(const Rect.fromLTRB(-16, -5.6, 16, 5.6), Paint()..color = const Color(0xFFB9934E))
        ..drawRect(const Rect.fromLTRB(-15, -4.6, 15, 4.6), strich(const Color(0xFF7A5A28), 0.4));
      for (final e in const [Offset(-14, -3.8), Offset(14, -3.8), Offset(-14, 3.8), Offset(14, 3.8)]) {
        c.drawCircle(e, 0.5, Paint()..color = const Color(0xFF5E431C));
      }
      schreibe(c, zitat(_schild), Offset.zero, gross: 3.1, farbe: const Color(0xFF3A2A14), stil: _titel, breite: 27);
      c.restore();
      // Der Schnee auf dem Vordach hat auf diesen Tag gewartet.
      final dy = -b.hoch * (schmal ? 0.82 : 0.9) / (schmal ? 1 : 1.16);
      c
        ..drawPath(Path()..moveTo(m - 26, dy + 6)..lineTo(m - 21, dy)..lineTo(m + 21, dy)..lineTo(m + 26, dy + 6)..close(), Paint()..color = const Color(0xFF7E4A44))
        ..drawRect(Rect.fromLTRB(m - 26.6, dy + 5.4, m + 26.6, dy + 7.4), Paint()..color = const Color(0xFF8FA0A8));
      final fall = runter < 0 ? 0.0 : Curves.easeIn.transform((runter / 0.55).clamp(0.0, 1.0)), unten = 3.0 - (dy + 4), schiebt = n == 0 ? 0.0 : 0.6 * n;
      if (fall < 1) {
        c
          ..save()
          ..translate(schiebt, unten * fall + schiebt * 0.6)
          ..drawPath(Path()..moveTo(m - 25, dy + 5.4)..quadraticBezierTo(m - 24, dy - 4, m - 12, dy - 4.4)..quadraticBezierTo(m, dy - 7.4, m + 12, dy - 4.4)..quadraticBezierTo(m + 24, dy - 4, m + 25, dy + 5.4)..quadraticBezierTo(m + 12, dy + 3, m, dy + 5)..quadraticBezierTo(m - 12, dy + 2.8, m - 25, dy + 5.4)..close(), Paint()..color = const Color(0xFFF1F5FA))
          ..restore();
      }
      if (n > 0 && n < 3 && a.seit < 1) {
        for (var i = 0; i < 8 * n; i++) {
          final v = a.seit * (0.8 + 0.6 * wuerfel(i));
          c.drawCircle(Offset(m - 22 + 44 * wuerfel(i + n * 9), dy + 6 + 50 * v * v), 0.5 + 0.6 * wuerfel(i + 4), Paint()..color = const Color(0xFFF1F5FA).withValues(alpha: (1 - a.seit).clamp(0.0, 1.0)));
        }
      }
      c.restore();
      Jahr.pflaster(c, b, 5, nass: 1);
      _matsch(c, b, 8, 40);
      // Du klopfst. Beim dritten Mal hört es sogar der Schnee.
      final zurueck = runter >= 0 ? 4.0 * sanft(runter, 0, 0.3) : 0.0, x = m - 15.6 - zurueck;
      c
        ..save()
        ..translate(x, 2.2);
      _du.male(c, weg: -zurueck, tempo: zurueck > 0 && zurueck < 4 ? 0.7 : 0, licht: 1, zeit: t, nickt: runter > 0 ? -0.2 * (1 - sanft(runter, 1.2, 1.8)) : -0.04, hand: runter > 0.5 ? null : Offset(6.6 + 3.2 * k, -22));
      if (runter > 0.6) {
        c.drawPath(Path()..moveTo(-4.4, -25.6)..quadraticBezierTo(-1, -31, 3.8, -28.2)..quadraticBezierTo(6, -26.6, 5.4, -25.4)..close(), Paint()..color = const Color(0xFFF1F5FA));
      }
      c.restore();
      if (k > 0.3) {
        for (var i = 0; i < 5; i++) {
          final w = -0.9 + i * 0.45;
          c.drawLine(Offset(m - 5.6, -20) + Offset(math.cos(w), math.sin(w)) * 2.4, Offset(m - 5.6, -20) + Offset(math.cos(w), math.sin(w)) * (3.4 + n * 1.2), strich(const Color(0xFFFFE27A), 0.4 + 0.12 * n));
        }
      }
      if (fall >= 1) {
        final auf = sanft(runter, 0.55, 0.75);
        c.drawPath(Path()..moveTo(m - 13, 4.4)..quadraticBezierTo(m - 11, 4.4 - 9 * auf, m - 2, 4.4 - 10.4 * auf)..quadraticBezierTo(m + 11, 4.4 - 12 * auf, m + 17, 4.4)..close(), Paint()..color = const Color(0xFFF1F5FA));
        for (var i = 0; i < 20; i++) {
          final v = ((runter - 0.55) / 0.8).clamp(0.0, 1.0), w = math.pi * (1.1 + 0.8 * wuerfel(i));
          if (v < 1) c.drawCircle(Offset(m + 2 + math.cos(w) * 28 * v, 1 + math.sin(w) * 18 * v + 22 * v * v), 0.8 * (1 - v) + 0.3, Paint()..color = const Color(0xFFF1F5FA));
        }
      }
    });
  }

  // ------------------------------------------------------------------ Der Schnee gibt zurück

  void _schneeGeht(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, u = a.weit, tiefe = 11.5 * (1 - Curves.easeInOut.transform(u)) + 0.6;
    Jahr.himmel(c, b, [for (var i = 0; i < 3; i++) Color.lerp(Jahr.morgen[i], Jahr.tag[i], u)!]);
    Jahr.sonne(c, Offset(m + (schmal ? 14 : 44), -b.hoch * (0.62 + 0.18 * u)), 5.4);
    Jahr.zeile(c, b, 30, hoch: 40, saat: 5, fern: 0.4, schnee: 1 - 0.7 * u);
    Jahr.zeile(c, b, 14, hoch: 34, saat: 6, nah: true, schnee: 1 - 0.8 * u);
    Jahr.pflaster(c, b, 14, nass: u);
    // Ein Stuhl steht da, damit man sieht, wie hoch der Schnee war.
    final sx = m - (schmal ? 20.0 : 34.0);
    c
      ..save()
      ..translate(sx, 1.6);
    Haus.stuhl(c, 0, boden: 0);
    c.restore();
    // Was drei Monate lang darunter lag.
    final sachen = schmal
        ? const [(0, -9.0, 0.24), (1, 6.0, 0.4), (3, 24.0, 0.56), (4, 15.0, 0.7)]
        : const [(5, -56.0, 0.18), (0, -20.0, 0.28), (2, 60.0, 0.36), (1, -4.0, 0.48), (3, 40.0, 0.6), (4, 14.0, 0.7), (1, -66.0, 0.78)];
    for (final (was, x, ab) in sachen) {
      final glanz = u > ab ? stoss((u - ab) * 7, 0.8) : 0.0;
      if (glanz > 0) schein(c, Offset(m + x, -3), 9, const Color(0xFFFFF0B8), 0.7 * glanz);
      _sache(c, was, Offset(m + x, 3), t);
    }
    // Die Schneedecke selbst, mit weichem Rand, unten schon Wasser.
    final p = Path()..moveTo(-2, b.tief + 2)..lineTo(-2, 3 - tiefe);
    for (var x = -2.0; x <= b.breit + 4; x += 3) {
      p.lineTo(x, 3 - tiefe * (0.92 + 0.1 * math.sin(x * 0.21) + 0.07 * math.sin(x * 0.53 + 2) - 0.5 * u * wuerfel((x / 9).floor() + 3)));
    }
    p
      ..lineTo(b.breit + 4, b.tief + 2)
      ..close();
    final decke = (1 - u * 1.02).clamp(0.0, 1.0);
    c.drawPath(p, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFF1F5FA).withValues(alpha: math.min(1, decke * 3)), const Color(0xFFB9C8DC).withValues(alpha: math.min(1, decke * 2.4)), const Color(0xFF3A4458).withValues(alpha: math.min(1, decke * 2))], stops: const [0, 0.4, 1]).createShader(Rect.fromLTRB(0, 3 - tiefe, b.breit, b.tief)));
    if (u > 0.75) _matsch(c, b, 6, 9);
    // Du wartest, mit den Händen in den Ärmeln. Walter bückt sich nach dem Ersten, was ihm gehört.
    final wx = m + (schmal ? 4.0 : 2.0), hebt = sanft(u, 0.84, 1), tief = math.max(0.0, tiefe - 4) * 0.6;
    c
      ..save()
      ..clipRect(Rect.fromLTRB(-2, -b.hoch, b.breit + 2, 4 - math.max(0, tiefe - 1)));
    _stiefel(c, Offset(m - (schmal ? 22 : 45), 3 + tief * 0), hell: 1);
    c
      ..save()
      ..translate(m - (schmal ? 22 : 45), 3);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.1 * u);
    c.restore();
    _stiefel(c, Offset(m - (schmal ? 22 : 45), 3));
    Leute.walter.male(c, Offset(wx, 3.4), zeit: t, links: schmal, beugt: 0.5 * stoss(u * 6.2 - 5.2, 1), nickt: 0.16 - 0.12 * hebt, hand: hebt > 0 ? Offset(5 + 2 * hebt, -9 - 9 * hebt) : const Offset(4, -12), inDerHand: hebt > 0.4 ? (c) => _sache(c, 1, const Offset(1, 2.4), t) : null);
    c.restore();
    // Dampf steigt auf, wo die Sonne hinkommt.
    for (var i = 0; i < 9; i++) {
      final v = (t * 0.14 + i / 9) % 1;
      c.drawCircle(Offset(b.breit * wuerfel(i + 2) + 3 * math.sin(t + i), 2 - 26 * v), 3 + 5 * v, Paint()..color = Colors.white.withValues(alpha: 0.13 * (1 - v) * u));
    }
  }

  /// Handschuh, Brief, Schirm, Schlitten, Thermoskanne, Ball.
  static void _sache(Canvas c, int was, Offset o, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy);
    switch (was) {
      case 0:
        c
          ..rotate(-0.3)
          ..drawRRect(RRect.fromLTRBR(-2, -5, 2, 0, const Radius.circular(1.2)), Paint()..color = const Color(0xFFB2333C))
          ..drawLine(const Offset(2, -2), const Offset(3.6, -3.8), strich(const Color(0xFFB2333C), 1.4))
          ..drawRect(const Rect.fromLTRB(-2.2, -0.8, 2.2, 0.8), Paint()..color = const Color(0xFFF1E6D2));
      case 1:
        c
          ..rotate(0.12)
          ..drawRect(const Rect.fromLTRB(-3.6, -4.8, 3.6, 0), Paint()..color = const Color(0xFFF7F0DF))
          ..drawPath(Path()..moveTo(-3.6, -4.8)..lineTo(0, -2)..lineTo(3.6, -4.8), strich(const Color(0xFFB9A67E), 0.35))
          ..drawCircle(const Offset(0, -2), 0.7, Paint()..color = const Color(0xFFB2333C))
          ..drawRect(const Rect.fromLTRB(-3.6, -0.9, 3.6, 0), Paint()..color = _nass);
      case 2:
        c
          ..rotate(-1.2)
          ..drawPath(Path()..moveTo(-1.6, -13)..lineTo(1.6, -13)..lineTo(0.5, -2)..lineTo(-0.5, -2)..close(), Paint()..color = const Color(0xFF3F5686))
          ..drawLine(const Offset(0, -2), const Offset(0, 0), strich(const Color(0xFF5E4636), 0.6))
          ..drawArc(const Rect.fromLTRB(-2, -1, 0, 1.4), 0, math.pi, false, strich(const Color(0xFF5E4636), 0.6));
      case 3:
        c
          ..drawLine(const Offset(-8, -4.4), const Offset(7, -4.4), strich(const Color(0xFF9A6540), 1.3))
          ..drawLine(const Offset(-5, -4), const Offset(-5, 0), strich(const Color(0xFF7A4A2C), 0.8))
          ..drawLine(const Offset(4, -4), const Offset(4, 0), strich(const Color(0xFF7A4A2C), 0.8))
          ..drawPath(Path()..moveTo(-9, 0)..lineTo(7.4, 0)..quadraticBezierTo(10.6, -0.6, 10, -4.4), strich(const Color(0xFF8C98A2), 0.7));
      case 4:
        c
          ..rotate(1.35)
          ..drawRRect(RRect.fromLTRBR(-1.7, -8, 1.7, 0, const Radius.circular(0.7)), Paint()..color = const Color(0xFF3F7A56))
          ..drawRect(const Rect.fromLTRB(-1.7, -6, 1.7, -5.2), Paint()..color = const Color(0xFFF1E6D2))
          ..drawRect(const Rect.fromLTRB(-1.2, -9.4, 1.2, -8), Paint()..color = const Color(0xFFD7AE5C));
      default:
        c
          ..drawCircle(const Offset(0, -3.2), 3.2, Paint()..color = const Color(0xFFE0B22E))
          ..drawArc(const Rect.fromLTRB(-3.2, -6.4, 3.2, 0), 0.5, 1.4, false, strich(const Color(0xFFB2333C), 0.9))
          ..drawArc(const Rect.fromLTRB(-3.2, -6.4, 3.2, 0), 3.6, 1.4, false, strich(const Color(0xFF3F5686), 0.9));
    }
    c.restore();
  }
}
