import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'bahn.dart';
import 'burg.dart';
import 'garten.dart';
import 'haus.dart';
import 'leute.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'schokolade.dart';
import 'stand.dart';
import 'villa.dart';
import 'winter.dart';

/// Zartbitter 1908, der sechste Januar: vier Wörter von zehn, eine Träne auf der Briefwaage, eine Antwort, die nicht
/// anfangen will, und eine Wolke, die fehlt.
class AnkunftFuerEineStunde extends Ankunftsbild {
  AnkunftFuerEineStunde(super.look);

  static const _amt = 1, _zug = 2, _wolke = 3;

  @override
  List<String> get atmo => const ['atmo_schneemorgen', 'atmo_buero', 'atmo_schneezug', 'atmo_schokokalt'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 3.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb9_aufmachen, Icons.door_front_door_outlined, mal: 2, ab: 1.6, pause: 1.6, klang: (n) {
      if (n == 1) {
        Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.4);
        Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.3, nach: const Duration(milliseconds: 500));
      } else {
        Klang.instanz.spiele('zettel', varianten: 2, laut: 0.5);
        for (var i = 0; i < 4; i++) {
          Klang.instanz.spiele(i.isEven ? 'morse_kurz' : 'morse_lang', varianten: 1, laut: 0.14, nach: Duration(milliseconds: 700 + 450 * i));
        }
      }
    })),
    Augenblick(zeile: _amt, nach: 3, tat: Tat.halten((l) => l.ankunft_zb9_weiterlesen, Icons.visibility_outlined, dauer: 6, ab: 1.4, klang: (n) {
      if (n == 1) Klang.instanz.spiele('eigen_schnief', varianten: 2, laut: 0.35, tonhoehe: 1.1);
      if (n == 7) Klang.instanz.spiele('regung_glas', varianten: 1, laut: 0.2, tonhoehe: 1.8);
      if (n >= 12 && n.isEven) Klang.instanz.spiele('stift', varianten: 3, laut: 0.25);
    })),
    Augenblick(zeile: _zug, nach: 2.4, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb9_antwort, Icons.psychology_outlined, dauer: 6, ab: 1.6, klang: (n) {
      if (n == 5 || n == 11 || n == 17) Klang.instanz.spiele('hand_kratzen', varianten: 3, laut: 0.25);
      if (n == 20) Klang.instanz.spiele('eigen_seufzt', varianten: 2, laut: 0.35, tonhoehe: 1.2);
    })),
    Augenblick(zeile: _wolke, nach: 4.2, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb9_hinsehen, Icons.cloud_outlined, dauer: 6.5, ab: 1.4, klang: (n) {
      if (n == 1) Klang.instanz.spiele('taste_spieluhr_75', varianten: 1, laut: 0.35);
      if (n == 4) Klang.instanz.spiele('taste_spieluhr_69', varianten: 1, laut: 0.35);
      if (n == 7) Klang.instanz.spiele('taste_spieluhr_63', varianten: 1, laut: 0.35);
      if (n > 9 && n % 3 == 0) Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.08, tonhoehe: 1.6);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: true);
  static final _bote = Mensch('#C9962F', '#f0cdb0', '#a8502a', kopf: 'cap', breit: 0.92, hoch: 0.92), _dame = Mensch('#3F7A5A', '#f1d3bc', '#6a5140', kopf: 'bun', kleid: true, breit: 1.08);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _amt:
        _maleAmt(c, b, a);
      case _zug:
        _maleZug(c, b, a);
      case _wolke:
        _maleWolke(c, b, a);
      default:
        _maleTuer(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Vier Wörter von zehn

  void _maleTuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.24 : 1.08), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, auf = n > 0 ? (n == 1 ? sanft(da, 0, 0.5) : 1.0) : 0.0, laeutet = n == 0 ? 1.0 : 0.0;
    Haus.buero(c, b, m, hell: 0.55 + 0.35 * auf);
    final tx = m + (weit ? 14 : 11);
    // Der Rahmen, dahinter der sechste Januar.
    final r = Rect.fromLTRB(tx - 9, -36, tx + 9, 0);
    c
      ..drawRect(r.inflate(1.8), Paint()..color = const Color(0xFF4A2F24))
      ..save()
      ..clipRect(r);
    Haus.daecher(c, r, weiss: true, zeit: t, nacht: 0.15);
    c.drawPath(Path()..moveTo(r.left, 0)..lineTo(r.left, -5)..quadraticBezierTo(tx, -7.6, r.right, -4.6)..lineTo(r.right, 0)..close(), Paint()..color = Winter.weiss);
    c.restore();
    if (auf > 0) {
      schein(c, Offset(tx, -16), 26, const Color(0xFFE6F0FF), 0.45 * auf);
      _bote.male(c, Offset(tx + 1, 1), zeit: t, links: true, hand: Offset(8 + 0.4 * math.sin(t * 2), -19), nickt: 0.06 * math.sin(t * 3), inDerHand: n == 1 ? (c) => Burg.zettel(c, const Offset(1.6, -0.6), 5.4, 3.8, winkel: 0.15, farbe: const Color(0xFFF3E3B4)) : null);
    }
    if (auf < 1) {
      c
        ..save()
        ..translate(r.left, r.top)
        ..scale((1 - 0.9 * auf) * r.width / 18, 1)
        ..drawRect(const Rect.fromLTWH(0, 0, 18, 36), Paint()..color = const Color(0xFF7A4632));
      for (final f in const [Rect.fromLTWH(2.6, 2.8, 12.8, 13), Rect.fromLTWH(2.6, 19, 12.8, 14)]) {
        c.drawRect(f, strich(const Color(0xFF54301F), 0.7));
      }
      c
        ..drawRect(const Rect.fromLTWH(6, 21.4, 6, 1.6), Paint()..color = Haus.messing)
        ..drawCircle(const Offset(16, 18.6), 0.9, Paint()..color = Haus.messing)
        ..restore();
    }
    // Die Klingel an der Feder. Es ist acht Uhr früh, sie nimmt darauf keine Rücksicht.
    final kx = tx - 14, w = 0.55 * laeutet * math.sin(t * 26) * (0.55 + 0.45 * math.sin(t * 2.4)).clamp(0.0, 1.0);
    c
      ..drawPath(Path()..moveTo(kx - 3, -41)..quadraticBezierTo(kx + 1, -44, kx + 1, -39), strich(Haus.messing, 0.7))
      ..save()
      ..translate(kx + 1, -39)
      ..rotate(w)
      ..drawPath(Path()..moveTo(-0.8, 0)..quadraticBezierTo(-1.2, 3, -3, 4.6)..lineTo(3, 4.6)..quadraticBezierTo(1.2, 3, 0.8, 0)..close(), Paint()..color = Haus.messing)
      ..drawCircle(const Offset(0, 5.2), 0.8, Paint()..color = const Color(0xFF8C6A2C))
      ..restore();
    if (laeutet > 0) {
      for (final v in const [-1.0, 1.0]) {
        for (var i = 0; i < 2; i++) {
          c.drawArc(Rect.fromCircle(center: Offset(kx + 1, -36), radius: 5.0 + 2 * i), v < 0 ? math.pi - 0.5 : -0.5, 1, false, strich(const Color(0xFFFFE6A8).withValues(alpha: 0.7 * w.abs() / 0.55), 0.5));
        }
      }
    }
    final x = tx - (weit ? 34 : 23) + (weit ? 14 : 5) * auf;
    c
      ..save()
      ..translate(x, 2);
    _du.male(c, weg: 14 * auf, tempo: auf > 0 && auf < 1 ? 0.8 : 0, licht: 0.95, zeit: t, hand: n > 0 ? Offset.lerp(const Offset(3, -11), const Offset(9, -18), sanft(da, 0.5, 0.9)) : null);
    c.restore();
    c.restore();
    if (n >= 2) _telegramm(c, b0, sanft(da, 0, 0.6), sanft(da, 0.6, 2.6));
  }

  /// Das Formular mit zehn Kästchen. Bezahlt sind alle, gebraucht wurden vier.
  void _telegramm(Canvas c, Buehne b, double auf, double wort) {
    final weit = b.breit > 100, m = b.breit / 2, w = weit ? 96.0 : 56.0, h = weit ? 44.0 : 60.0, o = Offset(m, (weit ? -31.0 : -33.0) + 80 * (1 - auf));
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF14101C).withValues(alpha: 0.6 * auf));
    Burg.zettel(c, o, w, h, winkel: -0.02, farbe: const Color(0xFFF3E3B4), drauf: (c) {
      c
        ..drawRect(Rect.fromLTRB(-w / 2 + 2, -h / 2 + 2, w / 2 - 2, h / 2 - 2), strich(Schoko.tinte, 0.4))
        ..drawRect(Rect.fromLTRB(-w / 2 + 2, -h / 2 + 2, w / 2 - 2, -h / 2 + 11), Paint()..color = const Color(0xFFE3CC90));
      schreibe(c, l.ankunft_zb9_telegramm, Offset(weit ? -14 : -7, -h / 2 + 6.5), gross: weit ? 6 : 4.8, farbe: Schoko.rot, stil: Schoko.titel);
      // Der Stempel vom Postamt.
      c
        ..save()
        ..translate(w / 2 - 11, -h / 2 + 8)
        ..rotate(0.2)
        ..drawCircle(Offset.zero, 6, strich(Schoko.eisen.withValues(alpha: 0.6), 0.6))
        ..drawCircle(Offset.zero, 4.2, strich(Schoko.eisen.withValues(alpha: 0.6), 0.35));
      schreibe(c, '6. 1.', Offset.zero, gross: 2.7, farbe: Schoko.eisen.withValues(alpha: 0.75), stil: Schoko.maschine);
      c.restore();
      final worte = (Garten.zitate(saetze[0]).firstOrNull ?? '').split(' '), spalten = weit ? 5 : 2, reihen = 10 ~/ spalten, kw = (w - 8) / spalten, kh = (h - 17) / reihen;
      for (var i = 0; i < 10; i++) {
        final k = Rect.fromLTWH(-w / 2 + 4 + kw * (i % spalten), -h / 2 + 13 + kh * (i ~/ spalten), kw, kh).deflate(0.7), an = sanft(wort * 4 - i, 0, 0.5);
        c
          ..drawRect(k, Paint()..color = const Color(0xFFFBF1D2))
          ..drawRect(k, strich(Schoko.tinte.withValues(alpha: 0.55), 0.35));
        schreibe(c, '${i + 1}', k.topLeft + const Offset(1.7, 1.8), gross: 1.9, farbe: Schoko.tinte.withValues(alpha: 0.6), stil: Schoko.maschine);
        if (i < worte.length && an > 0) schreibe(c, worte[i], k.center + const Offset(0.4, 0.4), gross: (worte[i].length > 9 ? (weit ? 2.4 : 2.8) : 4.2) * (1 + 0.3 * (1 - an)), farbe: Schoko.eisen, stil: Schoko.maschine, alpha: an);
      }
    });
  }

  // ------------------------------------------------------------------ Hoffentlich nichts extra

  void _maleAmt(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.06), m = b.breit / 2, t = a.zeit, p = a.anteil(_amt), f = a.fertigHer(_amt);
    // Das Postamt: gelbe Wand, ein Schalter mit Gitterbogen, dahinter Fächer voller Post.
    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 6), Paint()..color = const Color(0xFFCFA35A));
    c.drawRect(Rect.fromLTRB(-60, -14, b.breit + 60, 6), Paint()..color = const Color(0xFF7A4A34));
    for (var x = m % 10 - 70; x < b.breit + 60; x += 10) {
      c.drawRect(Rect.fromLTRB(x + 1, -12, x + 9, 0), strich(const Color(0xFF5E3626), 0.5));
    }
    verlauf(c, Rect.fromLTRB(-60, 3, b.breit + 60, b.tief + 1), const [Color(0xFF8A6A58), Color(0xFF3A2A28), Color(0xFF1B1210)], const [0, 0.4, 1]);
    final sx = m + (weit ? 14 : 11), oben = weit ? -36.0 : -44.0;
    final nische = RRect.fromLTRBAndCorners(sx - 14, oben, sx + 16, -13, topLeft: const Radius.circular(15), topRight: const Radius.circular(15));
    c
      ..drawRRect(nische.inflate(1.8), Paint()..color = const Color(0xFF5E3626))
      ..drawRRect(nische, Paint()..color = const Color(0xFF8E6A3E))
      ..save()
      ..clipRRect(nische);
    for (var y = 0; y < 4; y++) {
      for (var k = 0; k < 5; k++) {
        final z = Rect.fromLTWH(sx - 13 + k * 6, oben + 4 + y * 6, 5.2, 5.2);
        c
          ..drawRect(z, Paint()..color = const Color(0xFF6A4A2A))
          ..drawRect(Rect.fromLTRB(z.left + 0.6, z.bottom - 1.4 - 2.4 * wuerfel(y * 5 + k), z.right - 0.6, z.bottom - 0.3), Paint()..color = const [Color(0xFFF3E9CE), Color(0xFFD9C08C), Color(0xFFC9D3DE)][(y + k) % 3]);
      }
    }
    // Die Dame vom Postamt schreibt mit Bleistift. Und sie hat ein Herz.
    final schreibt = sanft(p, 0.55, 0.62) * (1 - sanft(p, 0.97, 1));
    _dame.male(c, Offset(sx + 6, -2.6), zeit: t, links: true, nickt: 0.05 + 0.1 * schreibt, hand: Offset(6.4 + 0.9 * math.sin(t * 9) * schreibt, -14.4), andere: const Offset(5, -13), inDerHand: (c) => c
      ..drawLine(const Offset(-0.4, 1.4), const Offset(1.4, -4.4), strich(const Color(0xFFE0A93A), 0.9))
      ..drawLine(const Offset(-0.4, 1.4), const Offset(-0.7, 2.2), strich(Schoko.eisen, 0.6)));
    c.restore();
    schreibe(c, l.ankunft_zb9_postamt, Offset(sx + (weit ? 11 : 1), oben - 5.4), gross: 4.2, farbe: const Color(0xFF5E3626), stil: Schoko.titel);
    // Der Tresen. Darauf die Briefwaage, sehr genau.
    c
      ..drawRect(Rect.fromLTRB(sx - 24, -14, b.breit + 60, -11.4), Paint()..color = const Color(0xFFA8683E))
      ..drawRect(Rect.fromLTRB(sx - 24, -14.4, b.breit + 60, -13.4), Paint()..color = const Color(0xFFD09A68))
      ..drawRect(Rect.fromLTRB(sx - 22, -11.4, b.breit + 60, 4), Paint()..color = const Color(0xFF8A5236));
    final faellt = sanft(p, 0.22, 0.36), drauf = p >= 0.36, seit = (p - 0.36) * 6, dip = drauf ? 1.3 * math.exp(-seit * 1.1) * math.cos(seit * 6) + 0.35 : 0.0;
    final wx = sx - 13;
    c
      ..drawPath(Path()..moveTo(wx - 3.4, -14)..lineTo(wx + 3.4, -14)..lineTo(wx + 1.4, -16.4)..lineTo(wx - 1.4, -16.4)..close(), Paint()..color = const Color(0xFF3F6E5C))
      ..drawRect(Rect.fromLTRB(wx - 0.5, -20.6 + dip, wx + 0.5, -16.4), Paint()..color = Haus.messing)
      ..drawRRect(RRect.fromLTRBR(wx - 4.6, -21.6 + dip, wx + 4.6, -20.5 + dip, const Radius.circular(0.5)), Paint()..color = Haus.messing);
    if (drauf) {
      c
        ..drawOval(Rect.fromCenter(center: Offset(wx, -22 + dip), width: 2.6, height: 1.2), Paint()..color = const Color(0xFF7CC4EC))
        ..drawCircle(Offset(wx - 0.5, -22.2 + dip), 0.3, Paint()..color = Colors.white);
    }
    // Eugenie steht sehr gerade. Nur das Gesicht macht nicht mit.
    final ex = sx - (weit ? 24.5 : 22.5), tupft = p > 0.6 ? stoss((t * 0.7) % 1.6, 0.9) : 0.0;
    Schoko.eugenie.male(c, Offset(ex, 5), zeit: t, nickt: 0.1 + 0.03 * math.sin(t * 5), hand: Offset.lerp(const Offset(5.4, -16), const Offset(4.4, -24.4), tupft), amKopf: Schoko.brille, inDerHand: (c) => c.drawPath(Path()..moveTo(-1.4, -1.6)..lineTo(1.8, -1.2)..lineTo(1.4, 2)..lineTo(0.2, 1.2)..lineTo(-1.6, 1.8)..close(), Paint()..color = Colors.white));
    // Eine Träne. Sie nimmt den Umweg über die Waage.
    if (faellt > 0 && !drauf) {
      final o = Offset(ex + 4 + (wx - ex - 4) * faellt, -26.4 - 5 * math.sin(faellt * math.pi) + 4.6 * faellt);
      c.drawPath(Path()..moveTo(o.dx, o.dy - 1.9)..quadraticBezierTo(o.dx + 1.5, o.dy + 0.4, o.dx, o.dy + 1.1)..quadraticBezierTo(o.dx - 1.5, o.dy + 0.4, o.dx, o.dy - 1.9)..close(), Paint()..color = const Color(0xFF7CC4EC));
    }
    blase(c, Offset(ex + 3, -28), zweizeilig(l.ankunft_zb9_extra), sanft(p, 0.42, 0.48), gross: weit ? 3.6 : 3.3);
    c.restore();
    // Was die Dame notiert: eine Zeile mit Bleistift unter dem Telegramm, schräg und eilig.
    final zeigt = sanft(p, 0.58, 0.66);
    if (zeigt > 0) {
      final o = weit ? Offset(b0.breit / 2 - 46, -44 + 20 * (1 - zeigt)) : Offset(b0.breit / 2 - 3, 3.4 + 20 * (1 - zeigt));
      Burg.zettel(c, o, weit ? 44 : 42, 13, winkel: weit ? -0.05 : 0.03, farbe: const Color(0xFFF3E3B4), drauf: (c) {
        final teile = (Garten.zitate(saetze[_amt]).firstOrNull ?? '').split('. '), erster = teile.first.endsWith('.') ? teile.first : '${teile.first}.', geschrieben = f >= 0 ? 1.0 : sanft(p, 0.64, 0.96);
        c
          ..drawLine(const Offset(-19, -3.4), const Offset(19, -3.4), strich(Schoko.tinte.withValues(alpha: 0.3), 0.3))
          ..drawLine(const Offset(-19, 3.4), const Offset(19, 3.4), strich(Schoko.tinte.withValues(alpha: 0.3), 0.3));
        schreibe(c, zweizeilig(erster.substring(0, (erster.length * geschrieben).round())), Offset.zero, gross: 4, farbe: const Color(0xFF5E5E68), stil: Schoko.hand);
      });
    }
  }

  // ------------------------------------------------------------------ Noch eine Antwort schuldig

  void _maleZug(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.08 : 1.06), m = b.breit / 2, t = a.zeit, p = a.anteil(_zug), f = a.fertigHer(_zug);
    Bahn.abteil(c, b, m, t, (c, r) => Nachtzug.winter(c, r, t, tag: 0.95, weg: t * 16), holz: const Color(0xFF6E4638), wand: const Color(0xFFC9B99A));
    final x = m - (weit ? 20 : 13);
    // Der kleine Koffer liegt oben und rutscht in jeder Kurve ein Stück.
    final kx = x + 8 + 1.6 * math.sin(t * 0.7);
    c
      ..drawRRect(RRect.fromLTRBR(kx - 6, -53.6, kx + 6, -47, const Radius.circular(1)), Paint()..color = const Color(0xFF9A5A38))
      ..drawRect(Rect.fromLTRB(kx - 3.6, -53.6, kx - 2.4, -47), Paint()..color = const Color(0xFF6E3C26))
      ..drawRect(Rect.fromLTRB(kx + 2.4, -53.6, kx + 3.6, -47), Paint()..color = const Color(0xFF6E3C26))
      ..drawArc(Rect.fromCenter(center: Offset(kx, -53.4), width: 4, height: 3), math.pi, math.pi, false, strich(const Color(0xFF6E3C26), 0.8));
    Bahn.bank(c, x, links: true, farbe: const Color(0xFF8E2F38));
    c
      ..save()
      ..translate(x + 5, 1 + 0.25 * math.sin(t * 9));
    _du.sitze(c, licht: 1, zeit: t, sitz: 7.4, nickt: f >= 0 ? 0.24 * sanft(f, 0.2, 0.7) : -0.08 + 0.05 * math.sin(t * 1.3), hand: Offset.lerp(const Offset(5.6, -13.4), const Offset(3.6, -21.6), sanft(p, 0.02, 0.12) * (f >= 0 ? 1 - sanft(f, 0.2, 0.6) : 1))!, andere: const Offset(5.4, -13));
    c.restore();
    // Im Abteil gegenüber sitzt niemand. Man kann also üben.
    Bahn.bank(c, x + (weit ? 42 : 33), farbe: const Color(0xFF8E2F38));
    final o = weit ? Offset(x + 32, -31) : Offset(m + 5, -44), g = weit ? 1.0 : 0.94;
    Burg.gedanke(c, o, 40 * g, 23 * g, Offset(x + 9, -26), sanft(p, 0.04, 0.14));
    if (p > 0.1) {
      final versuche = [l.ankunft_zb9_also, l.ankunft_zb9_nun, l.ankunft_zb9_tja];
      for (var i = 0; i < 3; i++) {
        final von = 0.12 + i * 0.28, da = sanft(p, von, von + 0.08), weg = sanft(p, von + 0.13, von + 0.2);
        if (da <= 0) break;
        final y = o.dy + (i - 1) * 6.0 * g, x0 = o.dx + const [-6.0, 4.0, -1.0][i];
        schreibe(c, versuche[i], Offset(x0, y), gross: 5 * g, farbe: mische(Schoko.tinte, const Color(0xFF8C7C6A), weg), stil: Schoko.hand, alpha: da);
        if (weg > 0) c.drawPath(glatt([for (var k = 0; k <= (8 * weg).round(); k++) Offset(x0 - 7 + 14 * k / 8, y + (k.isEven ? 0.9 : -0.9))]), strich(Schoko.rot, 0.7));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Da ist noch nie welcher liegen geblieben

  void _maleWolke(Canvas c, Buehne b0, Ankunftsstand a) {
    final weit = b0.breit > 100, p = a.anteil(_wolke), f = a.fertigHer(_wolke), t = a.zeit;
    c.save();
    final b = Villa.naeher(c, b0, weit ? 0.94 : 0.9), m = b.breit / 2, hx = m + (weit ? 22 : 6);
    Schoko.fabrik(c, b, hx, t, rauch: 0, tor: false);
    // Wo sonst die Wolke steht, ist jetzt nur ihr Platz.
    final platz = Offset(hx + 15, -58), umriss = sanft(p, 0.05, 0.4), blass = f >= 0 ? 1 - 0.6 * sanft(f, 1.4, 3) : 1.0;
    if (umriss > 0) {
      final w = Path()
        ..moveTo(platz.dx - 11, platz.dy + 3)
        ..cubicTo(platz.dx - 16, platz.dy + 2, platz.dx - 15, platz.dy - 4, platz.dx - 9.6, platz.dy - 3)
        ..cubicTo(platz.dx - 8.6, platz.dy - 8, platz.dx - 1, platz.dy - 9, platz.dx + 0.6, platz.dy - 4.6)
        ..cubicTo(platz.dx + 4, platz.dy - 7.6, platz.dx + 9.4, platz.dy - 5, platz.dx + 8, platz.dy - 1)
        ..cubicTo(platz.dx + 13, platz.dy - 0.6, platz.dx + 12, platz.dy + 3.4, platz.dx + 8, platz.dy + 3)
        ..close();
      for (final z in w.computeMetrics()) {
        for (var d = 0.0; d < z.length * umriss; d += 3.4) {
          c.drawPath(z.extractPath(d, math.min(d + 1.9, z.length * umriss)), strich(Colors.white.withValues(alpha: 0.95 * blass), 0.75));
        }
      }
    }
    schnee(c, b, t, flocken: weit ? 90 : 60, wind: -1, tempo: 5);
    // Vorn laufen die Rohre über den Hof, ein dickes und ein dünnes, das hineinmündet. Sonst glühen sie fast.
    const kupfer = Color(0xFFB4683C), schatten = Color(0xFF7E4630), glanz = Color(0xFFE0A070);
    final liegt = sanft(p, 0.42, 1), knick = hx - (weit ? 8 : -2);
    for (var x = hx % 30 - 15; x < b.breit + 6; x += 30) {
      c.drawPath(Path()..moveTo(x - 2.4, 3)..lineTo(x - 1.4, -7)..lineTo(x + 1.4, -7)..lineTo(x + 2.4, 3)..close(), Paint()..color = Schoko.eisen);
    }
    final duenn = Path()..moveTo(-6, -16)..lineTo(knick - 4, -16)..quadraticBezierTo(knick, -16, knick, -12)..lineTo(knick, -8), dick = Path()..moveTo(-6, -7)..lineTo(b.breit + 6, -7);
    for (final (w, d) in [(duenn, 3.4), (dick, 6.0)]) {
      c
        ..drawPath(w, strich(schatten, d)..strokeCap = StrokeCap.butt)
        ..drawPath(w.shift(Offset(0, -d * 0.12)), strich(kupfer, d * 0.7)..strokeCap = StrokeCap.butt)
        ..drawPath(w.shift(Offset(0, -d * 0.24)), strich(glanz, d * 0.12)..strokeCap = StrokeCap.butt);
    }
    void flansch(double x, double y, double d) {
      for (final v in const [-0.9, 0.9]) {
        c.drawRRect(RRect.fromLTRBR(x + v - 0.7, y - d / 2 - 0.9, x + v + 0.7, y + d / 2 + 0.9, const Radius.circular(0.4)), Paint()..color = v < 0 ? const Color(0xFF9A5836) : schatten);
      }
    }

    for (var x = knick - 22; x > -4; x -= 30) {
      flansch(x, -16, 3.4);
    }
    for (var x = hx % 30 - 30; x < b.breit + 6; x += 30) {
      flansch(x, -7, 6);
    }
    c.drawRRect(RRect.fromLTRBR(knick - 3, -11.4, knick + 3, -9.6, const Radius.circular(0.5)), Paint()..color = const Color(0xFF9A5836));
    // Das Handrad. Es steht auf „auf“, und trotzdem kommt nichts.
    final rad = Offset(hx + (weit ? 12 : 14), -16.4);
    c
      ..drawRect(Rect.fromLTRB(rad.dx - 0.7, rad.dy, rad.dx + 0.7, -9.6), Paint()..color = Schoko.eisen)
      ..drawOval(Rect.fromCenter(center: rad, width: 9, height: 3), strich(Schoko.rot, 1.3))
      ..drawLine(rad - const Offset(4.4, 0), rad + const Offset(4.4, 0), strich(Schoko.rot, 0.8));
    // Der Schnee bleibt liegen, erst in Tupfen, dann überall.
    if (liegt > 0) {
      void haube(double l, double r, double y, double dicke, int saat) {
        final d = Path()..moveTo(l, y + 0.6);
        for (var x = l; x <= r; x += 1.5) {
          final an = sanft(liegt * 1.7 - 0.7 * wuerfel(((x - l) / 6).floor() + saat), 0, 1), rand = math.min(1.0, math.min(x - l, r - x) / 2.5);
          d.lineTo(x, y + 0.5 - dicke * an * rand * (0.78 + 0.22 * math.sin(x * 0.55 + saat)));
        }
        c.drawPath(d..lineTo(r, y + 0.6)..close(), Paint()..color = Colors.white);
      }

      haube(-6, knick - 0.6, -17.7, 2.4, 50);
      haube(knick + 3.6, b.breit + 6, -10, 3, 90);
      haube(-6, knick - 3.6, -10, 2.2, 130);
      haube(rad.dx - 4.8, rad.dx + 4.8, -17, 1.6, 170);
    }
    // Du hast noch den Koffer in der Hand.
    final dx = weit ? m - 38 : 13.0, kommt = sanft(a.her(_wolke), 0, 1.6);
    c
      ..save()
      ..translate(dx - 16 * (1 - kommt), 6);
    _du.male(c, weg: 16 * kommt, tempo: kommt < 1 ? 0.7 : 0, licht: 1, zeit: t, nickt: -0.2 * sanft(p, 0, 0.2) * (1 - sanft(p, 0.45, 0.6)) + 0.08 * sanft(p, 0.45, 0.6), hand: const Offset(2.4, -9.6), inDerHand: (c) => c
      ..drawArc(const Rect.fromLTRB(-1.6, -0.6, 1.6, 2), math.pi, math.pi, false, strich(const Color(0xFF6E3C26), 0.7))
      ..drawRRect(RRect.fromLTRBR(-4.4, 0.6, 4.4, 6.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF9A5A38))
      ..drawRect(const Rect.fromLTRB(-2.8, 0.6, -1.9, 6.4), Paint()..color = const Color(0xFF6E3C26))
      ..drawRect(const Rect.fromLTRB(1.9, 0.6, 2.8, 6.4), Paint()..color = const Color(0xFF6E3C26)));
    c.restore();
    c.restore();
  }
}
