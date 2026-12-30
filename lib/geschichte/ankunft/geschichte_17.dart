import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'bahn.dart';
import 'haus.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Ein freier Samstag im Mai: drei Monate vom Kalender, neun Monate auf einer Gartenbank, belegte Brote bis zur letzten
/// Haltestelle, und dann ein Spaten.
class AnkunftArbeitseinsatz extends Ankunftsbild {
  AnkunftArbeitseinsatz(super.look);

  static const _frei = 0, _neun = 1, _bahn = 2, _graben = 3;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_garten', 'atmo_wagen', 'atmo_gartenfrueh'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _frei,
      nach: 2.8,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g17_abreissen, Icons.event_rounded, mal: 3, pause: 0.7, ab: 0.8, klang: (n) {
        Klang.instanz.spiele('kal_abriss', varianten: 3, laut: 0.8);
        if (n == 3) Klang.instanz.spiele('stift', varianten: 4, laut: 0.5, nach: const Duration(milliseconds: 800));
      }),
    ),
    Augenblick(
      zeile: _neun,
      nach: 2.4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g17_sitzen, Icons.chair_alt_rounded, dauer: 9, ab: 0.5, klang: (z) {
        if (z == 2 || z == 5) Klang.instanz.spiele('boden_laub', varianten: 4, laut: 0.5, spuerbar: false);
        if (z == 9 || z == 11) Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.4, spuerbar: false);
        if (z == 15 || z == 18) Klang.instanz.spiele('sache_vogel', varianten: 3, laut: 0.5, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: _bahn,
      nach: 3,
      schnitt: true,
      klang: () => Klang.instanz.spiele('strab_klingel', varianten: 2, laut: 0.6),
      tat: Tat.tippen((l) => l.ankunft_g17_brot, Icons.bakery_dining_rounded, mal: 3, pause: 1, ab: 1, klang: (n) {
        Klang.instanz.spiele('tisch_sellerie', varianten: 3, laut: 0.5);
        if (n == 3) Klang.instanz.spiele('strab_bremse', laut: 0.5, nach: const Duration(milliseconds: 900));
      }),
    ),
    Augenblick(
      zeile: _graben,
      nach: 4,
      tat: Tat.tippen((l) => l.ankunft_g17_graben, Icons.yard_rounded, mal: 4, pause: 0.8, ab: 0.8, klang: (n) {
        Klang.instanz.spiele('schritt_kies', varianten: 5, laut: 0.8);
        Klang.instanz.spiele('hand_koerner', varianten: 3, laut: 0.7, nach: const Duration(milliseconds: 300));
        if (n == 4) Klang.instanz.spiele('eigen_reif', varianten: 2, laut: 0.6, nach: const Duration(milliseconds: 2100));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false), _duWarm = Fussgaenger(look, karton: false);
  static final _swantje = Mensch('#3F6FB0', '#f0cdb6', '#d8b56a', kleid: true, hoch: 1.08), _hannes = Mensch('#E2A21F', '#eec7a8', '#8a4f2a', breit: 1.14), _gisela = Mensch('#C23B66', '#f3d8c6', '#e6e2da', kopf: 'cloche', kleid: true, breit: 0.94);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), _hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.05, fontWeight: FontWeight.w700);
  static const _erde = Color(0xFF6A4A34), _rinde = Color(0xFF5E4636);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _frei:
        _kalender(c, b, a, schmal);
      case _neun:
        _dreizehn(c, b, a, schmal);
      case _bahn:
        _linieVier(c, b, a, schmal);
      default:
        _einsatz(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Außer bei Kuchen

  void _kalender(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, f = a.fertigHer(_frei);
    Haus.buero(c, b, m + (schmal ? 0 : 6), hell: 0.92);
    final o = Offset(m + (schmal ? 0 : 7), schmal ? -b.hoch * 0.55 : -25.5), w = schmal ? 17.6 : 20.0, h = schmal ? 19.0 : 20.4;
    if (!schmal) {
      Haus.fenster(c, Rect.fromLTWH(m - 47, -43, 19, 25), (c, r) {
        verlauf(c, r, Jahr.tag);
        Jahr.baum(c, Offset(r.left + 6, r.bottom + 3), 20, laub: const Color(0xFF8DB85C), blueten: const Color(0xFFF7D6DE), t: t);
        Jahr.wolke(c, Offset(r.right - 4 + 1.5 * math.sin(t * 0.2), r.top + 6), 0.7);
      });
      Haus.schrank(c, Offset(m + 45, 0));
    }
    // Der Monatskalender. Unter jedem Blatt hängt das nächste.
    final namen = [l.kal_mon_2, l.kal_mon_3, l.kal_mon_4, l.kal_mon_5];
    c
      ..drawRect(Rect.fromCenter(center: o + const Offset(1, 1.4), width: w * 2, height: h * 2), Paint()..color = const Color(0x4D000000))
      ..drawCircle(o + Offset(0, -h - 2.4), 0.7, Paint()..color = const Color(0xFFD7AE5C))
      ..drawPath(Path()..moveTo(o.dx - 6, o.dy - h)..lineTo(o.dx, o.dy - h - 2.4)..lineTo(o.dx + 6, o.dy - h), strich(const Color(0xFF3A2620), 0.4));
    _blatt(c, o, w, h, namen[n.clamp(0, 3)], n.clamp(0, 3), n >= 3 ? f : -1);
    // Was abgerissen ist, segelt davon.
    for (var i = math.max(0, n - 2); i < n; i++) {
      final v = i == n - 1 ? a.seit : a.seit + 0.9;
      if (v > 1.8) continue;
      c
        ..save()
        ..translate(o.dx + (i.isEven ? -1 : 1) * 16 * v * v, o.dy - 5 * v + 34 * v * v)
        ..rotate((i.isEven ? -1 : 1) * 0.7 * v);
      _blatt(c, Offset.zero, w, h, namen[i], i, -1);
      c.restore();
    }
    final k = n > 0 ? stoss(a.seit, 0.5) : 0.0, dx = m - (schmal ? 15 : 24);
    c
      ..save()
      ..translate(dx, schmal ? 5 : 3);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.18, hand: Offset.lerp(const Offset(2.4, -12), const Offset(8.4, -25), k)!, andere: const Offset(6.6, -15.4), inDerAnderen: (c) => Haus.tasse(c, const Offset(1, 1.4), const Color(0xFFC0503C), g: 0.7, dampf: 1, zeit: t));
    c.restore();
  }

  /// Ein Monatsblatt um [o]: oben ein Bild, darunter die Tage. [seit] schreibt in den Mai, was Marlies schreibt.
  void _blatt(Canvas c, Offset o, double w, double h, String name, int nr, double seit) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(Rect.fromLTRB(-w, -h, w, h), Paint()..color = const Color(0xFFFBF4E2))
      ..drawRect(Rect.fromLTRB(-w, -h, w, -h + 6.4), Paint()..color = const [Color(0xFF5A6EA8), Color(0xFF5E9CC4), Color(0xFF3F7A56), Color(0xFFC0503C)][nr]);
    schreibe(c, name, Offset(0, -h + 3.3), gross: 4.6, farbe: const Color(0xFFFBF4E2), stil: _titel);
    // Links oben im Kopf ein kleines Andenken an den Monat.
    final z = Offset(-w + 4, -h + 3.3);
    switch (nr) {
      case 0:
        c
          ..drawOval(Rect.fromCenter(center: z, width: 5, height: 2.6), Paint()..color = const Color(0xFF221C1C))
          ..drawCircle(z + const Offset(-1.1, 0), 0.6, Paint()..color = const Color(0xFFFBF4E2))
          ..drawCircle(z + const Offset(1.1, 0), 0.6, Paint()..color = const Color(0xFFFBF4E2));
      case 1:
        c.drawPath(Path()..moveTo(z.dx, z.dy - 2)..quadraticBezierTo(z.dx + 2, z.dy + 0.6, z.dx, z.dy + 1.6)..quadraticBezierTo(z.dx - 2, z.dy + 0.6, z.dx, z.dy - 2)..close(), Paint()..color = const Color(0xFFFBF4E2));
      case 2:
        c
          ..drawRect(Rect.fromCenter(center: z, width: 4.6, height: 2.8), Paint()..color = const Color(0xFFB98A5A))
          ..drawCircle(z + const Offset(1.3, -0.4), 0.45, Paint()..color = const Color(0xFF3F7A56));
      default:
        c
          ..drawLine(z + const Offset(0, 2), z + const Offset(0, -0.4), strich(const Color(0xFFFBF4E2), 0.6))
          ..drawCircle(z + const Offset(0, -1), 1.1, Paint()..color = const Color(0xFFFFE27A));
    }
    // Die Tage. Der erste Mai ist ein Samstag.
    const fest = [0, 0, 3, 5], lang = [28, 31, 30, 31];
    final sw = w * 2 / 7.4, sh = (h * 2 - 9) / 6.1;
    Offset feld(int tag) {
      final p = fest[nr] + tag - 1;
      return Offset(-w + sw * (0.7 + p % 7), -h + 9.6 + sh * (p ~/ 7));
    }

    for (var d = 1; d <= lang[nr]; d++) {
      final frei = (fest[nr] + d - 1) % 7 >= 5;
      schreibe(c, '$d', feld(d), gross: 3, farbe: frei ? const Color(0xFFB2333C) : const Color(0xFF3A3440), stil: _titel);
    }
    if (nr == 3 && seit >= 0) {
      final r = sanft(seit, 0.3, 1), ort = feld(15), mitte = Offset(0, -h + 9.6 + sh * 3.62);
      c.drawArc(Rect.fromCenter(center: ort, width: sw * 1.15, height: sh * 1.02), -1.9, math.pi * 2.15 * r, false, strich(const Color(0xFF2F4A9A), 0.6));
      final auf = sanft(seit, 0.9, 1.6);
      if (auf > 0) {
        c
          ..save()
          ..translate(mitte.dx, mitte.dy)
          ..rotate(-0.045)
          ..drawRect(Rect.fromCenter(center: Offset.zero, width: w * 1.84, height: sh * 2.3), Paint()..color = const Color(0xFFFFF0A8).withValues(alpha: auf));
        schreibe(c, zitat(_frei), Offset.zero, gross: w * 0.225, farbe: const Color(0xFF2F4A9A), stil: _hand, breite: w * 1.74, alpha: auf);
        c.restore();
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Parzelle dreizehn, neun Monate lang

  /// Laube, Zaun, Bank und Apfelbaum. [laub] ist null, wenn er kahl ist, [weiss] deckt alles zu.
  void _parzelle(Canvas c, Buehne b, double m, double t, {required Color gras, Color? laub, double weiss = 0, double bluet = 0, bool schmal = false, bool bank = true}) {
    final schnee = Color.lerp(gras, const Color(0xFFF1F5FA), weiss)!;
    c.drawPath(Path()..moveTo(-60, 2)..lineTo(-60, -9)..quadraticBezierTo(b.breit * 0.3, -15, b.breit * 0.6, -10)..quadraticBezierTo(b.breit * 0.85, -7, b.breit + 60, -12)..lineTo(b.breit + 60, 2)..close(), Paint()..color = mische(mische(gras, const Color(0xFFBFD6DE), 0.5), const Color(0xFFDCE6F0), weiss));
    // Die anderen Lauben, weiter hinten.
    for (final (x, f) in const [(-50.0, Color(0xFFC0693C)), (-8.0, Color(0xFF5A7E94)), (52.0, Color(0xFFB9934E))]) {
      final o = Offset(m + x, -9.6);
      c
        ..drawRect(Rect.fromLTRB(o.dx - 5, o.dy - 6, o.dx + 5, o.dy + 1), Paint()..color = mische(f, const Color(0xFFBFD6DE), 0.4))
        ..drawPath(Path()..moveTo(o.dx - 6.4, o.dy - 6)..lineTo(o.dx, o.dy - 10)..lineTo(o.dx + 6.4, o.dy - 6)..close(), Paint()..color = mische(mische(const Color(0xFF7E4A44), const Color(0xFFBFD6DE), 0.35), Colors.white, weiss));
    }
    final hx = m + (schmal ? 13.0 : 31.0);
    Jahr.baum(c, Offset(m - (schmal ? 15 : 33), 0.6), schmal ? 36 : 40, laub: laub, blueten: bluet > 0.3 ? const Color(0xFFF7D6DE) : null, t: t, saat: 5);
    // Die Laube.
    c
      ..drawRect(Rect.fromLTRB(hx - 13, -24, hx + 13, 1), Paint()..color = const Color(0xFF5E8C7A))
      ..drawRect(Rect.fromLTRB(hx - 13, -2, hx + 13, 1), Paint()..color = const Color(0xFF42665A));
    for (var i = -12; i < 13; i += 3) {
      c.drawLine(Offset(hx + i, -24), Offset(hx + i, 0), strich(const Color(0x2E173028), 0.4));
    }
    c
      ..drawPath(Path()..moveTo(hx - 16, -23)..lineTo(hx, -35)..lineTo(hx + 16, -23)..close(), Paint()..color = const Color(0xFF8A4A3C))
      ..drawPath(Path()..moveTo(hx - 13, -24)..lineTo(hx, -33.4)..lineTo(hx + 13, -24)..close(), Paint()..color = const Color(0xFF527A6A))
      ..drawRRect(RRect.fromLTRBAndCorners(hx - 10, -17, hx - 2, 0.6, topLeft: const Radius.circular(1), topRight: const Radius.circular(1)), Paint()..color = const Color(0xFFE9DDC4))
      ..drawCircle(Offset(hx - 3.6, -8), 0.6, Paint()..color = const Color(0xFFD7AE5C))
      ..drawRect(Rect.fromLTRB(hx + 2, -17, hx + 10, -9.4), Paint()..color = const Color(0xFF6F8EA4))
      ..drawRect(Rect.fromLTRB(hx + 2, -17, hx + 10, -9.4), strich(const Color(0xFFE9DDC4), 0.8))
      ..drawLine(Offset(hx + 6, -17), Offset(hx + 6, -9.4), strich(const Color(0xFFE9DDC4), 0.5));
    if (weiss > 0) {
      c.drawPath(Path()..moveTo(hx - 17, -22.6)..lineTo(hx, -35.4)..lineTo(hx + 17, -22.6)..lineTo(hx + 14, -23.6)..quadraticBezierTo(hx + 8, -27, hx, -32)..quadraticBezierTo(hx - 8, -27, hx - 14, -23.6)..close(), Paint()..color = const Color(0xFFF1F5FA).withValues(alpha: weiss));
    }
    Jahr.wiese(c, b, 0, t, farbe: schnee);
    // Der Zaun mit der Nummer.
    for (var i = -30; i < b.breit / 4 + 6; i++) {
      final x = i * 4.0 + m % 4;
      if (x < -6 || x > b.breit + 6 || (x - m).abs() < (schmal ? 3 : 7) && bank == false) continue;
      c.drawPath(Path()..moveTo(x - 1.2, 0.8)..lineTo(x - 1.2, -6.6)..lineTo(x, -8)..lineTo(x + 1.2, -6.6)..lineTo(x + 1.2, 0.8)..close(), Paint()..color = mische(const Color(0xFFF7F0DF), const Color(0xFF9AB0C4), weiss * 0.2));
    }
    c.drawRect(Rect.fromLTRB(-20, -5, b.breit + 20, -3.8), Paint()..color = const Color(0xFFE6DBC2));
    final so = Offset(m - (schmal ? 13 : 20), -7);
    c
      ..drawCircle(so, 3.4, Paint()..color = const Color(0xFF3F5686))
      ..drawCircle(so, 3.4, strich(const Color(0xFFF7F0DF), 0.5));
    schreibe(c, '13', so, gross: 3.6, farbe: const Color(0xFFF7F0DF), stil: _titel);
  }

  void _dreizehn(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.05 : 1.2, () {
    final t = a.zeit, m = b.breit * 0.5, u = a.weit;
    // August, Herbst, Schnee, Tau, Mai.
    final herbst = sanft(u, 0.08, 0.26), winter = sanft(u, 0.36, 0.46) * (1 - sanft(u, 0.66, 0.76)), mai = sanft(u, 0.72, 0.94);
    Color dreimal(Color a, Color b, Color c) => mische(mische(a, b, herbst), c, mai);
    Jahr.himmel(c, b, [for (var i = 0; i < 3; i++) mische(dreimal(Jahr.hitze[i], const [Color(0xFF8C98B0), Color(0xFFC7BEB4), Color(0xFFE6CBA0)][i], Jahr.tag[i]), const [Color(0xFF93A2B4), Color(0xFFC3CCD4), Color(0xFFE2E6EA)][i], winter)]);
    if (winter < 0.6) Jahr.sonne(c, Offset(m + 30 - 60 * u, -36 - 8 * math.sin(u * math.pi * 2).abs()), 4.6);
    for (final (x, y) in const [(18.0, 41.0), (70.0, 46.0), (100.0, 38.0)]) {
      Jahr.wolke(c, Offset((x + u * 190 + t * 0.6) % (b.breit + 40) - 20, -y), 1.1, farbe: mische(const Color(0xFFFFFFFF), const Color(0xFFB4BEC8), math.max(herbst - mai, winter) * 0.6));
    }
    final kahl = u > 0.33 && u < 0.76;
    _parzelle(c, b, m, t, gras: dreimal(const Color(0xFF8FA24E), const Color(0xFF9A8C50), const Color(0xFF7FB04E)), laub: kahl ? null : dreimal(const Color(0xFF5F8C46), const Color(0xFFD08A3A), const Color(0xFF8DBB5A)), weiss: winter, bluet: mai, schmal: schmal);
    // Die Bank, und du darauf. Neun Monate lang.
    final bx = m - (schmal ? 3 : 5), y = 5.0;
    c
      ..drawRect(Rect.fromLTRB(bx - 9, y - 15, bx + 9, y - 12.6), Paint()..color = const Color(0xFF9A6540))
      ..drawRect(Rect.fromLTRB(bx - 9, y - 11.4, bx + 9, y - 9.2), Paint()..color = const Color(0xFF9A6540))
      ..drawRect(Rect.fromLTRB(bx - 8, y - 15, bx - 6.8, y + 1), Paint()..color = _rinde)
      ..drawRect(Rect.fromLTRB(bx + 6.8, y - 15, bx + 8, y + 1), Paint()..color = _rinde)
      ..drawRect(Rect.fromLTRB(bx - 9.6, y - 7, bx + 9.6, y - 5.4), Paint()..color = const Color(0xFFB57A4E));
    c
      ..save()
      ..translate(bx - 1, y + 1);
    (winter > 0.3 ? _duWarm : _du).sitze(c, licht: 1, zeit: t, nickt: 0.05 + 0.1 * winter + 0.08 * math.sin(u * 30) * (u < 1 ? 1 : 0), wippt: winter > 0.3 ? 0 : 1, hand: const Offset(6.4, -15), andere: const Offset(5.6, -14), inDerHand: winter > 0.4 ? (c) => Haus.tasse(c, const Offset(0.6, 1.4), const Color(0xFFC0503C), g: 0.7, dampf: 1, zeit: t) : _lupe);
    if (winter > 0) {
      c
        ..drawPath(Path()..moveTo(-4.4, -21.5)..quadraticBezierTo(-1, -22 - 5 * winter, 3.8, -23.8 + 1.6 * (1 - winter))..quadraticBezierTo(6, -22.6, 5.6, -21.6)..close(), Paint()..color = const Color(0xFFF1F5FA).withValues(alpha: winter))
        ..drawPath(Path()..moveTo(1, -7.6)..quadraticBezierTo(4, -10.6 * winter - 7 * (1 - winter), 7, -7.4)..close(), Paint()..color = const Color(0xFFF1F5FA).withValues(alpha: winter));
    }
    c.restore();
    if (winter > 0) c.drawPath(Path()..moveTo(-60, 3)..quadraticBezierTo(bx - 20, 3 - 4 * winter, bx - 8, 5)..quadraticBezierTo(bx, 6 - 1.4 * winter, bx + 9, 4.6)..quadraticBezierTo(bx + 30, 3 - 4 * winter, b.breit + 60, 2)..lineTo(b.breit + 60, b.tief)..lineTo(-60, b.tief)..close(), Paint()..color = const Color(0xFFF1F5FA).withValues(alpha: winter));
    // Nur gegärtnert hast du noch nie.
    final kraut = math.max(4 + 5 * sanft(u, 0, 0.2) - 9 * sanft(u, 0.3, 0.42), 15 * mai);
    if (kraut > 0.5) {
      for (var i = 0; i < b.breit / 2.6; i++) {
        final x = i * 2.6 + wuerfel(i), h = kraut * (0.5 + 0.7 * wuerfel(i + 7)), fuss = 6.6 + 3 * wuerfel(i + 31), kopf = Offset(x + 1.2 * math.sin(t * 1.2 + i) + 1, fuss - h);
        c.drawPath(Path()..moveTo(x, fuss)..quadraticBezierTo(x, fuss - h * 0.6, kopf.dx, kopf.dy), strich(mische(const Color(0xFF4E7A34), const Color(0xFFA08A4A), herbst * (1 - mai)), 0.6));
        if (mai > 0.4 && i % 3 != 1) {
          if (i % 3 == 0) {
            c.drawCircle(kopf, 1.3 * mai, Paint()..color = const Color(0xFFF2C230));
          } else {
            c
              ..drawCircle(kopf, 1.7 * mai, Paint()..color = const Color(0x99FFFFFF))
              ..drawCircle(kopf, 0.4, Paint()..color = const Color(0xFF8A7A5A));
          }
        }
      }
    }
    if (herbst > 0.2 && winter < 0.4 && mai < 0.1) Jahr.treiben(c, b, t, const [Color(0xFFD08A3A), Color(0xFFB2564A), Color(0xFFE0B22E)], zahl: 22);
    if (winter > 0.15) schnee(c, b, t, flocken: (70 * winter).round(), wind: 4, tempo: 8);
    if (mai > 0.6) Jahr.treiben(c, b, t, const [Color(0xFFF7D6DE), Color(0xFFFFF4F6)], zahl: 12, tempo: 3, g: 0.6);
  });

  static void _lupe(Canvas c) => c
    ..drawLine(const Offset(0, 0), const Offset(1.6, -2.2), strich(_rinde, 0.7))
    ..drawCircle(const Offset(2.8, -3.8), 1.9, Paint()..color = const Color(0x99CFE6F0))
    ..drawCircle(const Offset(2.8, -3.8), 1.9, strich(const Color(0xFFD7AE5C), 0.5));

  static void _schaufel(Canvas c, {double g = 1}) => c
    ..save()
    ..scale(g)
    ..drawLine(const Offset(0, 0.6), const Offset(0, -5.4), strich(const Color(0xFFD9A41E), 0.9))
    ..drawLine(const Offset(-1.1, 0.6), const Offset(1.1, 0.6), strich(const Color(0xFFD9A41E), 0.9))
    ..drawPath(Path()..moveTo(-1.8, -5)..lineTo(1.8, -5)..lineTo(1.6, -8.4)..quadraticBezierTo(0, -10, -1.6, -8.4)..close(), Paint()..color = const Color(0xFFF2C230))
    ..restore();

  // ------------------------------------------------------------------ Brote für fünf

  void _linieVier(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.12 : 1.34, () {
    final t = a.zeit, m = b.breit * 0.5, her = a.her(_bahn), n = a.mal, f = a.fertigHer(_bahn), stadt = 1 - sanft(her, 1.5, 6), da = sanft(f, 0.8, 2), weg = 24 * her - (f > 0.8 ? 11 * (f - 0.8) * da : 0);
    Bahn.abteil(c, b, m, t, (c, r) {
      Bahn.land(c, r, weg, blueten: const Color(0xFFF7D6DE), laub: const Color(0xFF8DBB5A));
      if (stadt > 0) {
        c
          ..save()
          ..translate(0, r.bottom + 26 * (1 - stadt));
        Jahr.zeile(c, b, weg * 0.8, hoch: 15, saat: 3, nah: false);
        c.restore();
      }
    }, holz: const Color(0xFF3F6E5C), wand: const Color(0xFFEFE6CE));
    // Oben die Linie, Haltestelle für Haltestelle, und die Lampe kommt immer näher.
    final lx = m - 23, breit = 46.0, stand = sanft(her, 0, 7) * 0.9 + 0.1 * da;
    c
      ..drawRRect(RRect.fromLTRBR(lx - 5, -54.6, lx + breit + 4, -48.8, const Radius.circular(1)), Paint()..color = const Color(0xFFF7F0DF))
      ..drawLine(Offset(lx, -51.6), Offset(lx + breit, -51.6), strich(const Color(0xFFC0503C), 0.7));
    for (var i = 0; i < 27; i++) {
      c.drawCircle(Offset(lx + breit * i / 26, -51.6), i == 26 ? 1.1 : 0.55, Paint()..color = i / 26 <= stand ? const Color(0xFFC0503C) : const Color(0xFFC9BDA4));
    }
    c.drawCircle(Offset(lx - 2.6, -51.6), 1.8, Paint()..color = const Color(0xFFC0503C));
    schreibe(c, '4', Offset(lx - 2.6, -51.6), gross: 2.8, farbe: const Color(0xFFF7F0DF), stil: _titel);
    c
      ..save()
      ..translate(0, 0.16 * math.sin(t * 12) * math.sin(t * 2.1) * (1 - da));
    Bahn.bank(c, m - 12, links: true, farbe: const Color(0xFFA8483A));
    Bahn.bank(c, m + 7.6, links: true, farbe: const Color(0xFFA8483A));
    final beisst = n > 0 ? stoss(a.seit, 0.5) : 0.0, kaut = n > 0 && a.seit > 0.4 && a.seit < 2.4 ? 0.04 * math.sin(a.seit * 16) : 0.0;
    c
      ..save()
      ..translate(m - 8, 0.8);
    _du.sitze(c, licht: 1, zeit: t, beugt: 0.05 * da, nickt: 0.04 + kaut, hand: Offset.lerp(const Offset(6, -15), const Offset(3.4, -22), beisst)!, andere: const Offset(5, -13.4), inDerHand: n > 0 && n < 4 && a.seit < 2.4 ? (c) => _brot(c, a.seit < 0.4 ? 1 : 0.6) : null);
    c.restore();
    // Milo hält die Schaufel. Und er isst mit.
    Leute.milo.sitze(c, Offset(m + 11, 0.8), zeit: t, sitz: 6.4, nickt: f > 1 ? -0.12 : 0.03 + (n > 1 ? kaut : 0), wippt: 1, hand: Offset(6.6, -16 - 5 * da), andere: const Offset(4.6, -12.4), inDerHand: (c) => _schaufel(c, g: 1.25));
    // Zwischen euch die Dose.
    final dose = Offset(m + 2.6, -6.6);
    c
      ..drawRRect(RRect.fromLTRBR(dose.dx - 4.6, dose.dy - 3, dose.dx + 4.6, dose.dy + 0.4, const Radius.circular(0.6)), Paint()..color = const Color(0xFF5E9CC4))
      ..drawRect(Rect.fromLTRB(dose.dx - 4.6, dose.dy - 3.2, dose.dx + 4.6, dose.dy - 2.4), Paint()..color = const Color(0xFFBFDCE8));
    for (var i = 0; i < 5 - n; i++) {
      c
        ..save()
        ..translate(dose.dx - 3.4 + i * 1.7, dose.dy - 3.4)
        ..rotate(-0.1 + 0.05 * i);
      _brot(c, 1);
      c.restore();
    }
    for (var i = 0; i < n * 4; i++) {
      c.drawCircle(Offset(m - 5 + 9 * wuerfel(i), 1.6 + 2 * wuerfel(i + 20)), 0.3, Paint()..color = const Color(0xFFD9A45A));
    }
    c.restore();
  });

  static void _brot(Canvas c, double g) => c
    ..drawPath(Path()..moveTo(-2 * g, 0)..lineTo(1.8 * g, 0)..lineTo(1.6 * g, -3.4)..lineTo(-1.8 * g, -3.4)..close(), Paint()..color = const Color(0xFFD9A45A))
    ..drawRect(Rect.fromLTRB(-2.1 * g, -2, 1.9 * g, -1.4), Paint()..color = const Color(0xFF8DBB5A))
    ..drawRect(Rect.fromLTRB(-2.1 * g, -1.4, 1.9 * g, -0.9), Paint()..color = const Color(0xFFF2C230));

  // ------------------------------------------------------------------ Zum letzten Mal Frost

  void _einsatz(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.05 : 1.24, () {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, f = a.fertigHer(_graben), nacht = sanft(f, 1, 2.6), k = n > 0 ? a.seit : 9.0;
    Jahr.himmel(c, b, [for (var i = 0; i < 3; i++) mische(Jahr.tag[i], const [Color(0xFF1B2348), Color(0xFF3A4678), Color(0xFF7A7CA8)][i], nacht)]);
    if (nacht < 1) Jahr.wolke(c, Offset(m + 18 + t, -44), 1.2, farbe: Colors.white.withValues(alpha: 0.9 * (1 - nacht)));
    if (nacht > 0) {
      for (var i = 0; i < 26; i++) {
        c.drawCircle(Offset(b.breit * wuerfel(i), -20 - 40 * wuerfel(i + 40)), 0.3 + 0.2 * math.sin(t * 2 + i), Paint()..color = Colors.white.withValues(alpha: nacht * 0.9));
      }
      c.drawCircle(Offset(m + (schmal ? 14 : 36), -43), 3.8 * nacht, Paint()..color = const Color(0xFFF7F0DF));
    }
    _parzelle(c, b, m, t, gras: const Color(0xFF7FB04E), laub: const Color(0xFF8DBB5A), bluet: 1, schmal: schmal, bank: false);
    // Heute kommen alle.
    if (!schmal) {
      _swantje.male(c, Offset(m - 38, 2.6), zeit: t, nickt: 0.14, hand: const Offset(5.4, -15 ), andere: const Offset(4, -14), inDerAnderen: (c) => c.drawRect(const Rect.fromLTRB(-0.6, -3.4, 3.4, 1.4), Paint()..color = const Color(0xFFF7F0DF)));
      final hx = m + 44 + 8 * math.sin(t * 0.3), nach = math.cos(t * 0.3) < 0;
      _hannes.male(c, Offset(hx, 3), zeit: t, links: nach, weg: 8 * math.sin(t * 0.3) * (nach ? -1 : 1), tempo: 0.6 * math.cos(t * 0.3).abs(), hand: const Offset(6, -11), andere: const Offset(5.4, -11));
      _karre(c, Offset(hx + (nach ? -13 : 13), 3.4), nach);
    } else {
      _gisela.male(c, Offset(m + 19, 2.2), zeit: t, links: true, nickt: 0.1, hand: const Offset(4, -14));
    }
    // Das Beet: Mit jedem Stich wächst der Haufen, und das Loch auch.
    final loch = Offset(m + 4, 6.4), tief = n / 4;
    c
      ..drawOval(Rect.fromCenter(center: loch + const Offset(-1, 0.4), width: 34, height: 5.4), Paint()..color = mische(_erde, Colors.black, 0.1))
      ..drawOval(Rect.fromCenter(center: loch, width: 8 + 9 * tief, height: 1.4 + 2.4 * tief), Paint()..color = const Color(0xFF2E1E16));
    final haufen = Offset(m + 17, 6.8);
    if (n > 0) c.drawPath(Path()..moveTo(haufen.dx - 4 - 3 * tief, haufen.dy)..quadraticBezierTo(haufen.dx, haufen.dy - 3 - 12 * tief, haufen.dx + 5 + 3 * tief, haufen.dy)..close(), Paint()..color = _erde);
    // Ein Regenwurm sieht nach, wer da klopft.
    if (n >= 2) {
      final w = sanft(n == 2 ? a.seit : 9, 0.4, 0.9), o = haufen + Offset(1, -5.4 - 3 * tief);
      c.drawPath(Path()..moveTo(o.dx, o.dy + 2)..quadraticBezierTo(o.dx + 1.4 * math.sin(t * 3), o.dy - 1.4 * w, o.dx + 1.2 + math.sin(t * 3), o.dy - 3 * w), strich(const Color(0xFFD98A8A), 0.9 * w + 0.01));
    }
    final stich = k < 0.25 ? sanft(k, 0, 0.2) : 1 - sanft(k, 0.25, 0.45), wurf = sanft(k, 0.3, 0.5) * (1 - sanft(k, 0.6, 0.85)), dich = Offset(m - 6.6, 6.2);
    c
      ..save()
      ..translate(dich.dx, dich.dy);
    _du.male(c, weg: 0, tempo: 0, licht: 1 - 0.4 * nacht, zeit: t, beugt: 0.14 + 0.24 * stich - 0.1 * wurf - 0.14 * nacht, nickt: 0.1 - 0.24 * nacht, hand: Offset(6.8 + 1.4 * wurf, -14 + 3 * stich - 3.4 * wurf), andere: Offset(4, -16.4 + 2 * stich), inDerHand: (c) {
      c
        ..save()
        ..rotate(-0.5 * wurf + 0.1)
        ..drawLine(const Offset(-2, -6), const Offset(1.4, 6), strich(const Color(0xFF9A6540), 0.9))
        ..drawPath(Path()..moveTo(0, 5.6)..lineTo(3.4, 4.8)..lineTo(4, 9)..quadraticBezierTo(3, 11, 1.4, 9.8)..close(), Paint()..color = const Color(0xFF9AA6B0))
        ..restore();
    });
    c.restore();
    if (k > 0.4 && k < 1) {
      final v = (k - 0.4) / 0.6;
      for (var i = 0; i < 7; i++) {
        final z = Offset.lerp(loch + const Offset(2, -4), haufen + Offset(4 * wuerfel(i) - 2, -4), v)! + Offset(0, -(9 + 5 * wuerfel(i + 3)) * math.sin(v * math.pi));
        c.drawCircle(z, 0.6 + 0.8 * wuerfel(i + 9), Paint()..color = _erde);
      }
    }
    // Milo gräbt auch. Sein Loch ist kleiner, und er ist schneller.
    final milo = Offset(m - (schmal ? 17 : 22), 7.4), g = f > 0 ? 0.0 : math.sin(t * 7).abs();
    c.drawOval(Rect.fromCenter(center: milo + const Offset(8, 0.6), width: 5, height: 1.4), Paint()..color = const Color(0xFF2E1E16));
    c.drawPath(Path()..moveTo(milo.dx + 9, milo.dy + 0.8)..quadraticBezierTo(milo.dx + 12, milo.dy - 3.4, milo.dx + 15, milo.dy + 0.8)..close(), Paint()..color = _erde);
    Leute.milo.male(c, milo, zeit: t, licht: 1 - 0.3 * nacht, beugt: 0.4 * (1 - nacht) + 0.1 * g, nickt: 0.1 - 0.26 * nacht, hand: Offset(6 + g, -9 + 3 * g - 5 * nacht), andere: const Offset(5, -11), inDerHand: (c) {
      c
        ..save()
        ..rotate(math.pi - 0.4 + (math.pi - 0.4) * -nacht);
      _schaufel(c);
      c.restore();
    });
    if (nacht > 0) c.drawRect(Rect.fromLTRB(-60, -b.hoch, b.breit + 60, b.tief), Paint()..color = const Color(0xFF141C40).withValues(alpha: 0.42 * nacht));
    _frost(c, b, sanft(f, 1.8, 3.6), schmal);
  });

  static void _karre(Canvas c, Offset o, bool links) => c
    ..save()
    ..translate(o.dx, o.dy)
    ..scale(links ? -1 : 1, 1)
    ..drawLine(const Offset(-7, -10), const Offset(2, -5), strich(const Color(0xFF9A6540), 0.8))
    ..drawPath(Path()..moveTo(-3, -9.4)..lineTo(8, -9.4)..lineTo(5, -4)..lineTo(-1, -4)..close(), Paint()..color = const Color(0xFF3F7A56))
    ..drawPath(Path()..moveTo(-3, -9.4)..quadraticBezierTo(3, -14, 8, -9.4)..close(), Paint()..color = _erde)
    ..drawCircle(const Offset(6, -2), 2, Paint()..color = const Color(0xFF3A3640))
    ..drawCircle(const Offset(6, -2), 0.8, Paint()..color = const Color(0xFF9AA6B0))
    ..drawLine(const Offset(0, -4), const Offset(-1, 0), strich(const Color(0xFF3A3640), 0.7))
    ..restore();

  /// Eisblumen, die aus den Ecken wachsen.
  static void _frost(Canvas c, Buehne b, double wie, bool schmal) {
    if (wie <= 0) return;
    final p = Path();
    final ecken = [(Offset(b.breit * (schmal ? 0.02 : 0.08), -b.hoch * 0.96), 0.0), (Offset(b.breit * (schmal ? 0.98 : 0.92), -b.hoch * 0.96), math.pi / 2)];
    for (final (o, von) in ecken) {
      for (var i = 0; i < 7; i++) {
        final w = von + math.pi / 2 * (i + 0.5) / 7, lang = (12 + 12 * wuerfel(i + von)) * wie, r = Offset(math.cos(w), math.sin(w)), q = Offset(-r.dy, r.dx);
        p
          ..moveTo(o.dx, o.dy)
          ..lineTo(o.dx + r.dx * lang, o.dy + r.dy * lang);
        for (var k = 2; k < 8; k++) {
          final z = o + r * (lang * k / 8), n = 3.2 * wie * (1 - k / 9);
          for (final s in const [-1.0, 1.0]) {
            final e = z + r * n + q * n * s;
            p
              ..moveTo(z.dx, z.dy)
              ..lineTo(e.dx, e.dy);
          }
        }
      }
    }
    c.drawPath(p, strich(const Color(0xCCEAF6FF), 0.35));
  }
}
