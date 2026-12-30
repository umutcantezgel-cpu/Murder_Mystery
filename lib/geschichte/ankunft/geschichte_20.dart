import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Ein freier Abend im August: ein schiefes Schild, ein Liegestuhl, drei Sternschnuppen, und ein Mond, der die Uhr ist.
class AnkunftGeduld extends Ankunftsbild {
  AnkunftGeduld(super.look);

  static const _schild = 0, _frei = 1, _steg = 2, _nacht = 3;

  @override
  List<String> get atmo => const ['atmo_haus', 'atmo_see', 'atmo_dampfer', 'atmo_seestill'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _schild,
      nach: 2,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g20_schild, Icons.straighten_rounded, mal: 3, pause: 0.8, ab: 1, klang: (n) => Klang.instanz.spiele(n == 3 ? 'ding_poch' : 'ruettel', varianten: n == 3 ? 3 : 2, laut: 0.5)),
    ),
    Augenblick(
      zeile: _frei,
      nach: 3.2,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g20_nichts, Icons.beach_access_rounded, dauer: 6, ab: 1.2, klang: (z) {
        if (z == 4 || z == 13) Klang.instanz.spiele('sache_vogel', varianten: 3, laut: 0.35, spuerbar: false);
        if (z == 8) Klang.instanz.spiele('regung_glas', varianten: 2, laut: 0.35, spuerbar: false);
        if (z == 20) Klang.instanz.spiele('zettel', varianten: 3, laut: 0.8, nach: const Duration(milliseconds: 700));
      }),
    ),
    Augenblick(
      zeile: _steg,
      nach: 4.2,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g20_wunsch, Icons.auto_awesome_rounded, mal: 3, pause: 1, ab: 1.2, klang: (n) {
        Klang.instanz.spiele('eigen_reif', varianten: 2, laut: 0.5);
        if (n == 3) Klang.instanz.spiele('tisch_glocke', varianten: 2, laut: 0.8, nach: const Duration(milliseconds: 1500));
      }),
    ),
    Augenblick(
      zeile: _nacht,
      nach: 3.4,
      tat: Tat.halten((l) => l.ankunft_g20_weiter, Icons.sailing_rounded, dauer: 9, ab: 0.6, klang: (z) {
        if (z == 10) Klang.instanz.spiele('turmglocke', laut: 0.5);
        if (z % 4 == 1) Klang.instanz.spiele('pass_ruder', varianten: 2, laut: 0.3, spuerbar: false);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), _hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.05, fontWeight: FontWeight.w700);
  static const _papier = Color(0xFFFBF4E2), _rot = Color(0xFFC0503C), _stroh = Color(0xFFE6C67E), _nachtblau = [Color(0xFF111736), Color(0xFF2B3568), Color(0xFF6A5E94)];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _schild:
        _anDerTuer(c, b, a, schmal);
      case _frei:
        _liegestuhl(c, b, a, schmal);
      case _steg:
        _amSteg(c, b, a, schmal);
      default:
        _mondUhr(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  List<String> _zitate(int zeile) => [for (final m in RegExp('[„“](.+?)[“”]').allMatches(saetze[zeile])) m.group(1)!.replaceFirst(RegExp(r'[,.]$'), '')];

  /// Fatmas Sonnenhut. Er gilt auch nachts.
  static void _sonnenhut(Canvas c) => c
    ..drawOval(const Rect.fromLTRB(-6.4, -2.6, 6.8, 0.2), Paint()..color = _stroh)
    ..drawPath(Path()..moveTo(-3, -1.4)..quadraticBezierTo(-3, -5.4, 0.2, -5.4)..quadraticBezierTo(3.4, -5.4, 3.2, -1.4)..close(), Paint()..color = _stroh)
    ..drawRect(const Rect.fromLTRB(-3.1, -2.6, 3.3, -1.5), Paint()..color = _rot);

  static void _badetasche(Canvas c) => c
    ..drawArc(const Rect.fromLTRB(-2, -1.4, 2, 3), math.pi, math.pi, false, strich(const Color(0xFF9A6540), 0.5))
    ..drawPath(Path()..moveTo(-4, 1)..lineTo(4, 1)..lineTo(3.2, 7)..lineTo(-3.2, 7)..close(), Paint()..color = const Color(0xFF5E9CC4))
    ..drawRRect(RRect.fromLTRBR(-3, -1.4, 0.6, 1.2, const Radius.circular(1)), Paint()..color = const Color(0xFFF2A8B8))
    ..drawRect(const Rect.fromLTRB(1.2, -1.8, 2.8, 1.2), Paint()..color = const Color(0xFFE0B22E));

  // ------------------------------------------------------------------ Sind auf dem Wasser

  void _anDerTuer(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.06 : 1.26, () {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal;
    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), Paint()..color = const Color(0xFFD9C49A));
    for (var i = -8; i < b.breit / 9 + 8; i++) {
      c.drawRect(Rect.fromLTRB(i * 9.0, -b.hoch - 1, i * 9 + 4.5, 1), Paint()..color = const Color(0x14A06A30));
    }
    c.drawRect(Rect.fromLTRB(-60, -13, b.breit + 60, 1), Paint()..color = const Color(0xFF8A5A40));
    c.drawRect(Rect.fromLTRB(-60, -13.8, b.breit + 60, -12.6), Paint()..color = const Color(0xFFA8704E));
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFFB08258), Color(0xFF5E4030), Color(0xFF17131A)], const [0, 0.42, 1]);
    // Schräges Augustlicht durchs Treppenhausfenster.
    c.drawPath(Path()..moveTo(m - 60, -b.hoch)..lineTo(m - 34, -b.hoch)..lineTo(m + 20, 6)..lineTo(m - 20, 6)..close(), Paint()..color = const Color(0x33FFF0B0));
    // Die Tür der Detektei, groß genug für alle.
    final r = Rect.fromLTRB(m - 12, -42, m + 12, 0);
    c
      ..drawRect(r.inflate(2), Paint()..color = const Color(0xFF4A2F24))
      ..drawRect(r, Paint()..color = const Color(0xFF7A4632))
      ..drawRect(Rect.fromLTRB(m - 9, -39, m + 9, -15), Paint()..color = const Color(0xFFBFD0C4))
      ..drawPath(Path()..moveTo(m - 9, -20)..lineTo(m + 5, -39)..lineTo(m + 9, -39)..lineTo(m - 9, -15)..close(), Paint()..color = const Color(0x4DFFFFFF))
      ..drawRect(Rect.fromLTRB(m - 9, -39, m + 9, -15), strich(const Color(0xFF54301F), 0.8))
      ..drawRect(Rect.fromLTRB(m - 9, -11, m + 9, -3), strich(const Color(0xFF54301F), 0.7))
      ..drawCircle(Offset(m + 10.4, -14), 0.9, Paint()..color = const Color(0xFFD7AE5C));
    // Das Schild hängt an einer Schnur, und die Schnur hat eine Meinung.
    const lagen = [0.42, -0.3, 0.17, 0.0];
    final ziel = lagen[n.clamp(0, 3)], von = n == 0 ? ziel : lagen[n - 1], v = n == 0 ? 1.0 : sanft(a.seit, 0, 0.22), w = von + (ziel - von) * v + (n == 0 ? 0.02 * math.sin(t * 2) : 0.16 * math.sin(a.seit * 11) * math.exp(-a.seit * 2.6));
    c
      ..drawCircle(Offset(m, -36), 0.7, Paint()..color = const Color(0xFF3A3640))
      ..save()
      ..translate(m, -36)
      ..rotate(w)
      ..drawLine(Offset.zero, const Offset(-6.6, 5), strich(const Color(0xFF9A6540), 0.4))
      ..drawLine(Offset.zero, const Offset(6.6, 5), strich(const Color(0xFF9A6540), 0.4))
      ..drawRect(const Rect.fromLTRB(-10, 5.8, 10.8, 16.8), Paint()..color = const Color(0x40000000))
      ..drawRect(const Rect.fromLTRB(-10.4, 5, 10.4, 16), Paint()..color = _papier)
      ..drawPath(Path()..moveTo(-9.6, 14.6)..quadraticBezierTo(-7, 13.2, -4.8, 14.6)..quadraticBezierTo(-2.4, 16, 0, 14.6)..quadraticBezierTo(2.4, 13.2, 4.8, 14.6)..quadraticBezierTo(7, 16, 9.6, 14.6), strich(const Color(0xFF5E9CC4), 0.6));
    schreibe(c, zitat(_schild), const Offset(0, 9.8), gross: 3.9, farbe: const Color(0xFF2F4A9A), stil: _hand, breite: 19);
    c.restore();
    // Fatma hat schon alles gepackt.
    Leute.fatma.male(c, Offset(m - (schmal ? 19 : 22), 2.6), zeit: t, nickt: -0.06 - 0.06 * stoss(a.seit, 0.6), hand: n < 3 ? const Offset(4, -13) : const Offset(5, -18), andere: const Offset(-2, -10), inDerAnderen: _badetasche, hutDafuer: _sonnenhut);
    final k = n > 0 ? stoss(a.seit, 0.5) : 0.0;
    c
      ..save()
      ..translate(m + (schmal ? 16 : 18), 3.2)
      ..scale(-1, 1);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.1, hand: Offset.lerp(const Offset(4, -14), const Offset(8.4, -24.6), k)!, beugt: 0.05 * k);
    c.restore();
    if (!schmal) {
      // Handtücher auf dem Geländer, alle fremd.
      final gx = m + 40;
      c
        ..drawRect(Rect.fromLTRB(gx - 9, -15, gx + 60, -13.4), Paint()..color = const Color(0xFF5A3A2C))
        ..drawRect(Rect.fromLTRB(gx - 9, -17, gx - 6.4, 2), Paint()..color = const Color(0xFF5A3A2C));
      for (final (i, x) in const [-3.0, 8.0, 19.0].indexed) {
        final f = const [Color(0xFFF2A8B8), Color(0xFF7FD0DE), Color(0xFFF2C230)][i];
        c.drawRect(Rect.fromLTRB(gx + x, -15.6, gx + x + 9, -3 - 2.0 * i), Paint()..color = f);
        for (var k = 0; k < 3; k++) {
          c.drawRect(Rect.fromLTRB(gx + x, -13.0 + k * 3, gx + x + 9, -12.0 + k * 3), Paint()..color = _papier);
        }
      }
    }
  });

  // ------------------------------------------------------------------ So lange hat das gehalten

  void _liegestuhl(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.08 : 1.28, () {
    final t = a.zeit, m = b.breit * 0.5, u = a.weit, f = a.fertigHer(_frei), her = a.her(_frei);
    Jahr.himmel(c, b, const [Color(0xFF4E78AE), Color(0xFFD9A0A0), Color(0xFFF7C88A)]);
    Jahr.sonne(c, Offset(m + (schmal ? 12 : 26), -20 + 5 * u), 5.6, farbe: const Color(0xFFFFC878));
    c.drawPath(huegel(-40, b.breit + 60, 15, 5, 23, 1), Paint()..color = const Color(0xFF8A7A9E));
    c.drawPath(huegel(-40, b.breit + 60, 12, 3, 13, 4), Paint()..color = const Color(0xFF6A6488));
    Jahr.wasser(c, b, -11, t, oben: const Color(0xFFE0A890), unten: const Color(0xFF5A6A92));
    // Die Sonne auf dem Wasser.
    for (var i = 0; i < 6; i++) {
      final w = (7 - i * 0.4) * (0.8 + 0.2 * math.sin(t * 3 + i));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(m + (schmal ? 12 : 26) + math.sin(t * 2 + i), -9.8 + i * 1.6), width: w, height: 0.7), const Radius.circular(0.4)), Paint()..color = const Color(0xB3FFE0A0));
    }
    // Der Steg.
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFFA87A58), Color(0xFF5A3E34), Color(0xFF17131A)], const [0, 0.42, 1]);
    for (var i = -8; i < b.breit / 6 + 8; i++) {
      c.drawLine(Offset(i * 6.0, 0), Offset((i * 6.0 - m) * 1.5 + m, b.tief), strich(const Color(0x33241810), 0.5));
    }
    c.drawRect(Rect.fromLTRB(-60, -0.7, b.breit + 60, 0.7), Paint()..color = const Color(0xFFC49670));
    // Der Schirm, der Stuhl, du, und eine sehr gute Limonade.
    final lx = m - (schmal ? 1 : 3), arbeitet = sanft(f, 0.7, 1.1);
    c
      ..drawLine(Offset(lx - 11, 3), Offset(lx - 8, -40), strich(_papier, 1.1))
      ..save()
      ..translate(lx - 8, -40)
      ..rotate(0.1 + 0.01 * math.sin(t));
    for (var i = 0; i < 6; i++) {
      final l = -19 + i * 6.4, r = l + 6.4;
      c.drawPath(Path()..moveTo(l, 7)..quadraticBezierTo(l * 0.7, -1, 0, -2)..quadraticBezierTo(r * 0.7, -1, r, 7)..quadraticBezierTo((l + r) / 2, 8.6, l, 7)..close(), Paint()..color = i.isEven ? _rot : _papier);
    }
    c.restore();
    final holz = strich(const Color(0xFF9A6540), 1.1);
    c
      ..drawLine(Offset(lx - 9, -15), Offset(lx + 7, 3), holz)
      ..drawLine(Offset(lx + 9, -8), Offset(lx - 6, 3), holz)
      ..drawPath(Path()..moveTo(lx - 9, -15)..quadraticBezierTo(lx - 2, -3.4, lx + 9, -8)..lineTo(lx + 9, -6.8)..quadraticBezierTo(lx - 2, -1.6, lx - 9.6, -13.6)..close(), Paint()..color = const Color(0xFF3F7A56));
    c
      ..save()
      ..translate(lx - 0.6, 3);
    _du.sitze(c, licht: 1, zeit: t, sitz: 6.6, beugt: -0.42 + 0.34 * arbeitet, nickt: arbeitet > 0 ? 0.16 : -0.05 + 0.03 * math.sin(t * 1.1), wippt: 1 - arbeitet, augenZu: u > 0.1 && f < 0.6, hand: Offset.lerp(const Offset(5.4, -13), const Offset(7, -17), arbeitet)!, andere: const Offset(4.4, -12.4), inDerHand: arbeitet > 0.5 ? (c) => _umschlag(c) : _limonade);
    c.restore();
    // Eine Möwe hält dich für ein Möbelstück.
    if (u > 0.35 && f < 0.5) {
      final da = sanft(u, 0.35, 0.5), o = Offset(lx - 11.6 + 10 * (1 - da), -26 - 16 * (1 - da));
      c
        ..drawOval(Rect.fromCenter(center: o, width: 5, height: 2.4), Paint()..color = const Color(0xFFF7F7F2))
        ..drawPath(Path()..moveTo(o.dx + 0.6, o.dy - 0.8)..lineTo(o.dx - 3.6, o.dy - (da < 1 ? 3 * math.sin(t * 14) : 0.2))..lineTo(o.dx - 0.4, o.dy + 0.7)..close(), Paint()..color = const Color(0xFF9AA2AC))
        ..drawCircle(o + Offset(2.3, -1.7 + 0.2 * math.sin(t * 3)), 1.05, Paint()..color = const Color(0xFFF7F7F2))
        ..drawLine(o + const Offset(3.2, -1.6), o + const Offset(4.4, -1.3), strich(const Color(0xFFE0922E), 0.5))
        ..drawLine(o + const Offset(0, 1), o + const Offset(0, 2.4), strich(const Color(0xFFE0922E), 0.3));
    }
    // Fatma kommt mit etwas Flachem zurück.
    final hin = sanft(f, 0, 0.7), start = schmal ? 21.0 : 30.0;
    Leute.fatma.male(c, Offset(m + start - (schmal ? 6 : 14) * hin, 2.6), zeit: t, links: true, weg: 14 * hin, tempo: hin > 0 && hin < 1 ? 0.8 : 0, nickt: 0.08 * hin, hand: Offset.lerp(const Offset(2.4, -11), const Offset(7.6, -17), hin)!, inDerHand: hin > 0.05 && arbeitet < 0.5 ? _umschlag : null, andere: const Offset(-2, -10), inDerAnderen: _badetasche, hutDafuer: _sonnenhut);
    if (_zitate(_frei).firstOrNull case final z?) blase(c, Offset(m + start - 3, -25), z, sanft(her, 0.5, 0.8) * (1 - sanft(u, 0.3, 0.4)), gross: 3, links: true);
  });

  static void _limonade(Canvas c) => c
    ..drawPath(Path()..moveTo(-1.6, -4)..lineTo(1.8, -4)..lineTo(1.4, 1)..lineTo(-1.2, 1)..close(), Paint()..color = const Color(0xCCF7E27A))
    ..drawRect(const Rect.fromLTRB(-1.6, -4.4, 1.8, -3.6), Paint()..color = const Color(0xB3FFFFFF))
    ..drawLine(const Offset(0.2, -1), const Offset(1.6, -7), strich(_rot, 0.4))
    ..drawCircle(const Offset(-1.6, -4.4), 1.2, Paint()..color = const Color(0xFFF2C230))
    ..drawCircle(const Offset(-1.6, -4.4), 0.8, Paint()..color = const Color(0xFFFFF0A0));

  static void _umschlag(Canvas c) => c
    ..drawRect(const Rect.fromLTRB(-2.4, -3.6, 4, 1), Paint()..color = _papier)
    ..drawPath(Path()..moveTo(-2.4, -3.6)..lineTo(0.8, -1)..lineTo(4, -3.6), strich(const Color(0xFFB9A67E), 0.35))
    ..drawCircle(const Offset(0.8, -1), 0.7, Paint()..color = _rot);

  // ------------------------------------------------------------------ Die Nacht, in der die Sterne fallen

  static void _sterne(Canvas c, Buehne b, double t, {double dreh = 0, Offset um = Offset.zero, int zahl = 90}) {
    for (var i = 0; i < zahl; i++) {
      final r = 8 + 90 * math.sqrt(wuerfel(i)), w = wuerfel(i + 200) * math.pi * 2 + dreh, o = um + Offset(math.cos(w), math.sin(w)) * r;
      if (o.dy > -13 || o.dx < -4 || o.dx > b.breit + 4) continue;
      c.drawCircle(o, 0.22 + 0.3 * wuerfel(i + 300) + 0.08 * math.sin(t * 3 + i), Paint()..color = mische(const Color(0xFFFFF4D0), const Color(0xFFBFD8FF), wuerfel(i + 400)));
    }
  }

  /// Eine Sternschnuppe von [von] nach [bis]. [v] läuft von 0 bis 1.
  static void _schnuppe(Canvas c, Offset von, Offset bis, double v) {
    if (v <= 0 || v >= 1) return;
    final kopf = Offset.lerp(von, bis, Curves.easeOut.transform(math.min(1, v * 1.6)))!, ende = Offset.lerp(von, bis, Curves.easeIn.transform(v))!, hell = 1 - sanft(v, 0.6, 1);
    c.drawLine(ende, kopf, Paint()
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(colors: [const Color(0x00FFFFFF), const Color(0xFFFFF8E0).withValues(alpha: hell)], begin: Alignment(ende.dx < kopf.dx ? -1 : 1, -1), end: Alignment(ende.dx < kopf.dx ? 1 : -1, 1)).createShader(Rect.fromPoints(ende, kopf).inflate(0.5)));
    schein(c, kopf, 4, const Color(0xFFFFF4D0), 0.8 * hell);
    c.drawCircle(kopf, 0.8, Paint()..color = Colors.white.withValues(alpha: hell));
  }

  /// Die „Geduld“: weiß, zwei Decks, ein Schornstein, Lichter bis zum Bug. Wasserlinie in [o], [g] die Größe.
  void _geduld(Canvas c, Offset o, double g, double t, {bool leute = true, double fern = 0}) {
    Color ton(Color f) => mische(f, const Color(0xFF2B3568), fern);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.008 * math.sin(t * 0.9))
      ..scale(g);
    final rumpf = Path()..moveTo(-46, -9)..lineTo(40, -9)..quadraticBezierTo(52, -10, 58, -14)..quadraticBezierTo(54, 2, 42, 3)..lineTo(-42, 3)..quadraticBezierTo(-47, -2, -46, -9)..close();
    c
      ..drawPath(rumpf, Paint()..color = ton(const Color(0xFFF1EADA)))
      ..save()
      ..clipPath(rumpf)
      ..drawRect(const Rect.fromLTRB(-60, -1, 60, 6), Paint()..color = ton(const Color(0xFF8A3B34)))
      ..restore()
      ..drawRect(const Rect.fromLTRB(-38, -19, 32, -9), Paint()..color = ton(const Color(0xFFE6DCC6)))
      ..drawRect(const Rect.fromLTRB(-30, -28, 16, -19), Paint()..color = ton(const Color(0xFFF1EADA)))
      ..drawRect(const Rect.fromLTRB(-41, -20, 36, -18.6), Paint()..color = ton(const Color(0xFF9A6540)))
      ..drawRect(const Rect.fromLTRB(-33, -29.4, 19, -28), Paint()..color = ton(const Color(0xFF9A6540)))
      // Schornstein mit rotem Ring.
      ..drawPath(Path()..moveTo(-14, -29)..lineTo(-15, -41)..lineTo(-7, -41)..lineTo(-6, -29)..close(), Paint()..color = ton(const Color(0xFFE0B22E)))
      ..drawRect(const Rect.fromLTRB(-14.8, -38, -6.9, -35), Paint()..color = ton(_rot))
      // Steuerhaus.
      ..drawRect(const Rect.fromLTRB(20, -28, 31, -18.6), Paint()..color = ton(const Color(0xFFF1EADA)))
      ..drawRect(const Rect.fromLTRB(22, -26.4, 30, -22), Paint()..color = ton(const Color(0xFFFFE09A)))
      ..drawRect(const Rect.fromLTRB(18.6, -29.4, 32.6, -28), Paint()..color = ton(const Color(0xFF9A6540)));
    for (var i = 0; i < 9; i++) {
      c.drawRect(Rect.fromLTWH(-35 + i * 7.4, -16.6, 4.8, 4.6), Paint()..color = ton(const Color(0xFFFFE09A)));
    }
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTWH(-27 + i * 7.2, -26, 4.6, 4.4), Paint()..color = ton(const Color(0xFFFFE09A)));
    }
    for (var i = 0; i < 8; i++) {
      c.drawCircle(Offset(-36 + i * 9, -4.6), 1.3, Paint()..color = ton(const Color(0xFFFFD98A)));
    }
    // Die Lichterkette vom Heck über den Mast zum Bug.
    c
      ..drawLine(const Offset(38, -9), const Offset(38, -46), strich(ton(const Color(0xFF5E4636)), 0.8))
      ..drawLine(const Offset(-40, -9), const Offset(-40, -34), strich(ton(const Color(0xFF5E4636)), 0.8));
    void kette(Offset von, Offset bis, double tief, int zahl) {
      final p = Path()..moveTo(von.dx, von.dy)..quadraticBezierTo((von.dx + bis.dx) / 2, (von.dy + bis.dy) / 2 + tief, bis.dx, bis.dy);
      c.drawPath(p, strich(ton(const Color(0xFF3A3640)), 0.25));
      for (var i = 1; i < zahl; i++) {
        final v = i / zahl, z = Offset(von.dx + (bis.dx - von.dx) * v, von.dy + (bis.dy - von.dy) * v + tief * 2 * v * (1 - v));
        c.drawCircle(z, 0.75, Paint()..color = [const Color(0xFFFFE09A), const Color(0xFFF2A07A), const Color(0xFFA8E0C0)][i % 3]);
      }
    }

    kette(const Offset(-40, -34), const Offset(38, -46), 12, 17);
    kette(const Offset(38, -46), const Offset(57, -14), 3, 7);
    if (leute) {
      for (final (i, x) in const [-22.0, -4.0, 2.0, 12.0].indexed) {
        final f = const [Color(0xFF4A3B78), Color(0xFF5E8C6A), Color(0xFF8A5A3C), Color(0xFFB4513A)][i];
        c
          ..drawRRect(RRect.fromLTRBR(x - 1.4, -34.4, x + 1.4, -29, const Radius.circular(1.2)), Paint()..color = f)
          ..drawCircle(Offset(x, -35.8 + 0.2 * math.sin(t * 2 + i)), 1.4, Paint()..color = const Color(0xFFEFC8A8));
      }
    }
    schreibe(c, _zitate(_steg).firstOrNull ?? '', const Offset(44, -8.2), gross: 3.4, farbe: ton(const Color(0xFF2F4A7A)), stil: _titel, breite: 16);
    c.restore();
  }

  /// Das Schiff liegt als Licht noch einmal im Wasser.
  static void _spiegel(Canvas c, double x, double y, double breit, double t) {
    for (var i = 0; i < 22; i++) {
      final dx = (wuerfel(i) - 0.5) * breit, tief = 1 + 9 * wuerfel(i + 30);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x + dx + 0.8 * math.sin(t * 2 + i), y + tief), width: 2.4 + 2 * math.sin(t * 3 + i * 2).abs(), height: 0.5), const Radius.circular(0.3)), Paint()..color = const Color(0xFFFFD98A).withValues(alpha: 0.5 * (1 - tief / 11)));
    }
  }

  void _amSteg(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, f = a.fertigHer(_steg), ab = f < 1.4 ? 0.0 : 3 * (f - 1.4) * (f - 1.4);
    Jahr.himmel(c, b, _nachtblau);
    _sterne(c, b, t, um: Offset(m, 10));
    c.drawPath(huegel(-4, b.breit + 6, 15, 6, 19, 3), Paint()..color = const Color(0xFF1E2650));
    // Drüben die Pensionen mit ihren kleinen Lichtern.
    for (var i = 0; i < 9; i++) {
      c.drawCircle(Offset(b.breit * wuerfel(i + 9), -12.4 - 3 * wuerfel(i)), 0.35, Paint()..color = const Color(0xFFFFD98A));
    }
    // Bei jedem Wunsch eine. Und zwischendurch welche, die niemand gesehen hat.
    for (var i = 0; i < n; i++) {
      final v = (i == n - 1 ? a.seit : 9.0) / 1.5, von = Offset(b.breit * const [0.86, 0.2, 0.7][i % 3], -b.hoch * const [0.95, 0.98, 0.9][i % 3]);
      _schnuppe(c, von, von + Offset(const [-30.0, 26.0, -36.0][i % 3], const [17.0, 14.0, 21.0][i % 3]), v);
    }
    _schnuppe(c, Offset(b.breit * 0.5, -b.hoch * 0.84), Offset(b.breit * 0.5 + 12, -b.hoch * 0.84 + 6), (t % 5.3) / 0.8);
    Jahr.wasser(c, b, -11, t, oben: const Color(0xFF3A4478), unten: const Color(0xFF141C40));
    final sx = m + (schmal ? 22 : 20) + ab, sg = schmal ? 0.72 : 0.86;
    _spiegel(c, sx, 1, 80 * sg, t);
    _geduld(c, Offset(sx, -0.6), sg, t);
    // Der Steg mit der Laterne, und ihr beide darauf, bis es tutet.
    c.drawRect(Rect.fromLTRB(-60, 2.4, schmal ? m - 2 : m - 18, 5), Paint()..color = const Color(0xFF6A4A3A));
    verlauf(c, Rect.fromLTRB(-60, 5, schmal ? m - 2 : m - 18, b.tief + 1), const [Color(0xFF3F2C2A), Color(0xFF17131A)]);
    final lx = schmal ? 4.0 : m - 46;
    schein(c, Offset(lx, -26), 20, const Color(0xFFFFD98A), 0.7);
    c
      ..drawLine(Offset(lx, 3), Offset(lx, -24), strich(const Color(0xFF2B2A38), 0.9))
      ..drawRRect(RRect.fromLTRBR(lx - 1.8, -29, lx + 1.8, -24, const Radius.circular(0.8)), Paint()..color = const Color(0xFFFFE9B8));
    final an = sanft(f, 0.4, 1.3), ziel = schmal ? 9.0 : 18.0;
    if (an < 1) {
      Leute.fatma.male(c, Offset((schmal ? 11 : m - 38) + 3 + ziel * an, 3), zeit: t, weg: ziel * an, tempo: an > 0 ? 0.8 : 0, licht: 0.8, nickt: -0.2 * (1 - an), andere: const Offset(-2, -10), inDerAnderen: _badetasche, hutDafuer: _sonnenhut);
      c
        ..save()
        ..translate((schmal ? 19 : m - 27) + ziel * an, 3.6);
      _du.male(c, weg: ziel * an, tempo: an > 0 ? 0.8 : 0, licht: 0.8, zeit: t, nickt: -0.24 * (1 - an) - 0.08 * stoss(a.seit, 0.8), hand: n > 0 && a.seit < 0.9 ? const Offset(6.6, -25) : null);
      c.restore();
    }
    // Die Fahrkarte, damit man nachher nicht sagen kann, man habe es nicht gewusst.
    final z = _zitate(_steg);
    if (z.length > 1) {
      final o = Offset(schmal ? m : m - 40, schmal ? -b.hoch * 0.56 : -b.hoch * 0.66), auf = sanft(a.her(_steg), 0.3, 0.9), w = schmal ? 19.0 : 20.0;
      c
        ..save()
        ..translate(o.dx, o.dy - 20 * (1 - auf))
        ..rotate(-0.06 + 0.01 * math.sin(t))
        ..drawRRect(RRect.fromLTRBR(-w + 0.8, -6, w + 0.8, 7.4, const Radius.circular(0.8)), Paint()..color = const Color(0x66000000))
        ..drawRRect(RRect.fromLTRBR(-w, -6.8, w, 6.8, const Radius.circular(0.8)), Paint()..color = const Color(0xFFF2D9A0))
        ..drawRRect(RRect.fromLTRBR(-w + 0.8, -6, w - 0.8, 6, const Radius.circular(0.6)), strich(const Color(0xFF9A6540), 0.3));
      schreibe(c, z[0], const Offset(0, -2.8), gross: 3.6, farbe: const Color(0xFF2F4A7A), stil: _titel, breite: w * 1.8);
      schreibe(c, z[1], const Offset(0, 2.4), gross: 2.5, farbe: const Color(0xFF3A2A14), breite: w * 1.8);
      for (var i = 0; i < 9; i++) {
        c.drawCircle(Offset(w, -5.6 + i * 1.4), 0.4, Paint()..color = const Color(0xFF2B3568));
      }
      c.restore();
    }
  }

  // ------------------------------------------------------------------ Ziemlich weit dagegen

  void _mondUhr(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, u = a.weit, stunde = 21.5 + 5.2 * u, spaet = sanft(u, 0.4, 1);
    Jahr.himmel(c, b, [for (var i = 0; i < 3; i++) mische(_nachtblau[i], const [Color(0xFF0B1028), Color(0xFF1B2450), Color(0xFF3A3F70)][i], spaet)]);
    final r = schmal ? 13.0 : 13.6, mond = Offset(m, schmal ? -b.hoch * 0.7 : -b.hoch * 0.66);
    // Der Himmel dreht sich, so lange seid ihr schon unterwegs.
    _sterne(c, b, t, dreh: -1.5 * u, um: mond, zahl: 130);
    _schnuppe(c, Offset(b.breit * 0.12, -b.hoch * 0.96), Offset(b.breit * 0.12 + 20, -b.hoch * 0.96 + 12), (t % 4.1) / 0.9);
    _schnuppe(c, Offset(b.breit * 0.94, -b.hoch * 0.8), Offset(b.breit * 0.94 - 18, -b.hoch * 0.8 + 13), ((t + 2.2) % 5.7) / 0.9);
    schein(c, mond, r * 2.2, const Color(0xFFFFF4D0), 0.55);
    c.drawCircle(mond, r, Paint()..color = const Color(0xFFF7EED2));
    for (final (x, y, g) in const [(-0.4, -0.2, 0.2), (0.35, 0.4, 0.26), (0.2, -0.5, 0.13), (-0.3, 0.5, 0.12)]) {
      c.drawCircle(mond + Offset(x, y) * r, g * r, Paint()..color = const Color(0x4DC9B98A));
    }
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, q = Offset(math.sin(w), -math.cos(w));
      c.drawLine(mond + q * r * 0.9, mond + q * r * (i % 3 == 0 ? 0.74 : 0.82), strich(const Color(0xFF2B2A38), i % 3 == 0 ? 0.9 : 0.5));
    }
    // Mitternacht war dort oben. Der Zeiger ist weitergegangen.
    final h = stunde / 12 * math.pi * 2, min = stunde % 1 * math.pi * 2;
    if (stunde > 24) {
      c.drawPath(Path()..moveTo(mond.dx, mond.dy)..arcTo(Rect.fromCircle(center: mond, radius: r * 0.68), -math.pi / 2, h - math.pi * 4, false)..close(), Paint()..color = const Color(0x40C0503C));
    }
    c
      ..drawLine(mond, mond + Offset(math.sin(h), -math.cos(h)) * r * 0.5, strich(const Color(0xFF2B2A38), 1.3))
      ..drawLine(mond, mond + Offset(math.sin(min), -math.cos(min)) * r * 0.76, strich(const Color(0xFF2B2A38), 0.8))
      ..drawCircle(mond, 0.9, Paint()..color = _rot);
    c.drawPath(huegel(-4, b.breit + 6, 13, 5, 17, 6), Paint()..color = const Color(0xFF141A38));
    Jahr.wasser(c, b, -9, t, oben: const Color(0xFF2B3568), unten: const Color(0xFF0E1430));
    // Der Mond im Wasser.
    for (var i = 0; i < 9; i++) {
      final breit = 16 - i * 0.9;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(m + 1.6 * math.sin(t * 1.7 + i), -7.6 + i * 1.7), width: breit * (0.7 + 0.3 * math.sin(t * 2.3 + i * 1.3)), height: 0.7), const Radius.circular(0.4)), Paint()..color = const Color(0xFFF7EED2).withValues(alpha: 0.4 - 0.03 * i));
    }
    // Und darunter ihr, ganz klein. Das Schiff fährt hin. Und zurück. Und noch einmal hin.
    final weg = math.sin(u * math.pi * 2.5), sx = m + (schmal ? 7 : 32) * weg, links = math.cos(u * math.pi * 2.5) < 0;
    _spiegel(c, sx, 2, 38, t);
    c
      ..save()
      ..translate(sx, 0)
      ..scale(links ? -1 : 1, 1);
    _geduld(c, const Offset(0, 1.6), 0.4, t, fern: 0.16, leute: false);
    c.restore();
    if (a.tempo > 0.1) {
      for (var i = 0; i < 3; i++) {
        c.drawLine(Offset(sx + (links ? 20 : -20) * 1.0 + (links ? 1 : -1) * i * 4, 2.4 + i * 0.5), Offset(sx + (links ? 24 : -24) + (links ? 1 : -1) * i * 5, 2.8 + i * 0.6), strich(Colors.white.withValues(alpha: 0.4 * a.tempo), 0.4));
      }
    }
    // An Bord schlafen schon ein paar.
    if (spaet > 0.3) {
      for (var i = 0; i < 3; i++) {
        final v = (t * 0.28 + i / 3) % 1;
        schreibe(c, 'z', Offset(sx - 4 + 5 * v + math.sin(v * 7), -15 - 13 * v), gross: 2 + 2.4 * v, farbe: _papier, stil: _titel, alpha: (1 - v) * spaet);
      }
    }
  }
}
