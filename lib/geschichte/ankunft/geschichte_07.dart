import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Zwanzig Minuten Pause: ein zugeklapptes Buch, zwei Tassen, eine Eintrittskarte, hundert Leute und eine Schlange im
/// Schnee.
class AnkunftZwanzigMinuten extends Ankunftsbild {
  AnkunftZwanzigMinuten(super.look);

  static const _buch = 0, _kaffee = 1, _karte = 2, _hundert = 3, _schlange = 4;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_buero', 'atmo_buero', 'atmo_saalstill', 'atmo_altstadt_schnee'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 0.7,
      tat: Tat.tippen((l) => l.ankunft_g7_zuklappen, Icons.menu_book_rounded, mal: 1, ab: 0.8, klang: (_) => Klang.instanz.spiele('ding_buch', laut: 0.9, nach: const Duration(milliseconds: 260))),
    ),
    Augenblick(
      nach: 2.6,
      tat: Tat.tippen((l) => l.ankunft_g7_einschenken, Icons.coffee_outlined, mal: 2, pause: 1.6, ab: 0.4, klang: (_) => Klang.instanz.spiele('ding_tasse', laut: 0.7, nach: const Duration(milliseconds: 1250))),
    ),
    Augenblick(
      zeile: 1,
      nach: 3,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g7_nehmen, Icons.confirmation_number_outlined, mal: 1, ab: 4.2, klang: (_) => Klang.instanz.spiele('karte', varianten: 3, laut: 0.8)),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g7_dazu, Icons.groups_outlined, mal: 3, pause: 0.9, ab: 2, klang: (n) => Klang.instanz.spiele('kino_raunt', laut: 0.3 + 0.2 * n)),
    ),
    Augenblick(
      zeile: 3,
      nach: 1.4,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g7_anstehen, Icons.directions_walk_rounded, dauer: 7, ab: 0.6, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.5, spuerbar: false)),
    ),
    Augenblick(
      zeile: 4,
      nach: 2.8,
      tat: Tat.wischen((l) => l.ankunft_g7_abwischen, Icons.back_hand_outlined, mal: 3, ab: 0.8, hin: const Rect.fromLTRB(0.34, 0.3, 0.66, 0.58), klang: (n) {
        if (n % 5 == 1) Klang.instanz.spiele('hand_streichen', varianten: 2, laut: 0.45, spuerbar: false);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  late final _duDrin = Fussgaenger(look, karton: false, schal: false);
  late final _dein = Color(0xFF000000 | int.parse(look.coat.replaceFirst('#', ''), radix: 16));
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.05);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _buch || _kaffee || _karte:
        _amTisch(c, b, a, schmal);
      case _hundert:
        _publikum(c, b, a, schmal);
      case _schlange:
        _imSchnee(c, b, a, schmal);
      default:
        _schaukasten(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Zwei Tassen

  void _amTisch(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final m = b.breit * 0.5, t = a.zeit;
    final nimmt = a.fertigHer(_karte);
    heran(c, m, schmal ? 1.12 : 1.4, () {
      Haus.buero(c, b, m, hell: 0.5);
      final fenster = Rect.fromLTRB(m - 9, -45, m + 9, -24);
      Haus.fenster(c, fenster, (c, r) => Haus.daecher(c, r, nacht: 1, weiss: true, zeit: t));
      Haus.lampe(c, b, m, -b.hoch * 0.78 / (schmal ? 1.12 : 1.4), an: 0.85);
      _stuhl(c, m - 16);
      _stuhl(c, m + 16, links: true);

      // Zuklappen, einschenken, einmal für dich und einmal hinüber zu ihr.
      final zu = a.i > _buch ? 1.0 : (a.mal > 0 ? sanft(a.seit, 0, 0.32) : 0.0);
      final n = a.i == _kaffee ? a.mal : (a.i > _kaffee ? 2 : 0), g = a.i == _kaffee && n > 0 ? a.seit : 9.0;
      final heber = stoss(g, 1.5) > 0 ? sanft(g, 0, 0.35) * (1 - sanft(g, 1.1, 1.5)) : 0.0, kippt = sanft(g, 0.35, 0.55) * (1 - sanft(g, 0.95, 1.1)), drueben = n == 2 ? heber : 0.0;
      final kanne = Offset.lerp(Offset(m - 9.4, -11.4), Offset(n == 2 ? m - 5.4 : m - 10.2, -18.6), heber)!;
      final fragt = a.i == _kaffee ? sanft(a.fertigHer(_kaffee), 1.7, 1.95) : 0.0;
      final greift = nimmt < 0 ? 0.0 : sanft(nimmt, 0, 0.3);
      c
        ..save()
        ..translate(m - 16.4, 0.6);
      _duDrin.sitze(
        c,
        licht: 1,
        zeit: t,
        nickt: a.i == _buch ? 0.24 * (1 - zu) : -0.02,
        beugt: 0.34 * drueben + 0.14 * greift,
        hand: a.i == _buch && a.mal > 0 && a.seit < 0.5 ? const Offset(8, -17) : (heber > 0 ? Offset(kanne.dx - (m - 16.4) - 3.6 * drueben, kanne.dy - 0.6 - 4.5) : Offset.lerp(const Offset(6.6, -16.6), const Offset(8.8, -17), greift)!),
        andere: const Offset(6, -16.4),
      );
      c.restore();
      // Sie sieht lange in ihre Tasse. Dann schiebt sie dir die Karte hin.
      final her = a.i == _karte ? a.her(_karte) : 0.0, schiebt = sanft(her, 2.8, 3.8);
      Leute.marlies.sitze(
        c,
        Offset(m + 16.4, 0.6),
        zeit: t,
        links: true,
        sitz: 7,
        nickt: a.i == _karte ? 0.34 * (1 - sanft(her, 2.3, 2.8)) : (fragt > 0 ? 0.2 : 0.02),
        beugt: 0.16 * stoss(her - 2.8, 1.8),
        hand: a.i == _karte ? Offset(7 + 2.6 * stoss(her - 2.8, 1.8), -17) : const Offset(6.4, -16.4),
      );
      c
        ..drawRect(Rect.fromLTRB(m - 11, -11.6, m + 11, -10), Paint()..color = const Color(0xFF9A6540))
        ..drawRect(Rect.fromLTRB(m - 9.6, -10, m - 8, 1.4), Paint()..color = const Color(0xFF6E4833))
        ..drawRect(Rect.fromLTRB(m + 8, -10, m + 9.6, 1.4), Paint()..color = const Color(0xFF6E4833));
      if (a.i == _buch) {
        _dienstbuch(c, Offset(m - 4, -11.6), zu);
      } else {
        final weg = a.i == _kaffee ? sanft(a.her(_kaffee), 0, 0.3) : 1.0;
        _dienstbuch(c, Offset(m - 4 + 4.4 * weg, -11.6), 1);
        if (a.i == _karte) {
          final x = m + 5 - 9.4 * schiebt;
          if (greift < 0.5 && her > 2.7) _eintritt(c, Offset(x, -11.9), 0.16, flach: true);
        }
        final da = a.i == _kaffee ? sanft(a.her(_kaffee), 0.1, 0.4) : 1.0;
        final x2 = m + 1.4 + 5.4 * (n < 2 ? 0 : (a.i > _kaffee ? 1 : sanft(g, 1.15, 1.6)));
        if (da > 0) {
          Haus.tasse(c, Offset(m - 5.6, -11.6 - 3 * (1 - da)), const Color(0xFFD6437F), g: 1.15, dampf: n >= 1 && g > 0.9 || n >= 2 ? 0.9 : 0, zeit: t);
          Haus.tasse(c, Offset(x2, -11.6 - 3 * (1 - da)), const Color(0xFF6FA8C6), g: 1.15, dampf: n >= 2 && g > 0.9 ? 0.9 : 0, zeit: t + 1);
        }
        _kanne(c, kanne, kippt * 0.62);
        if (kippt > 0.7) {
          final von = kanne + const Offset(4, 0.6), nach = Offset(n == 1 ? m - 5.6 : m + 1.4, -13);
          c.drawPath(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(nach.dx + 0.4, von.dy + 0.6, nach.dx, nach.dy), strich(const Color(0xFF4A2C1E), 0.6));
        }
      }
      blase(c, Offset(m - 13.6, -23.4), l.ankunft_g7_frage, fragt, gross: 3);
    });
    // Reihe zwei, Mitte.
    if (nimmt > 0.2) {
      final w = sanft(nimmt, 0.2, 0.75), s = schmal ? 1.0 : 1.16;
      c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF120E16).withValues(alpha: 0.5 * w));
      _eintritt(c, Offset.lerp(Offset(m - 6, -14), Offset(m, -30), w)!, 0.2 + 0.8 * w * s, winkel: -0.4 * (1 - w) - 0.05 + 0.012 * math.sin(t * 1.6));
    }
  }

  static void _stuhl(Canvas c, double x, {bool links = false}) {
    const f = Color(0xFF5A3A2C);
    c
      ..save()
      ..translate(x, 0.8)
      ..scale(links ? -1 : 1, 1)
      ..drawRRect(RRect.fromLTRBR(-6, -20, -4.4, 0, const Radius.circular(0.6)), Paint()..color = f)
      ..drawRRect(RRect.fromLTRBR(-6, -7, 6, -5.4, const Radius.circular(0.6)), Paint()..color = f)
      ..drawRect(const Rect.fromLTRB(4, -5.6, 5.4, 0), Paint()..color = f)
      ..restore();
  }

  /// Das Dienstbuch von Lenz. [zu] 0 (offen) bis 1.
  static void _dienstbuch(Canvas c, Offset o, double zu) {
    const deckel = Color(0xFF33475F);
    c
      ..drawRect(Rect.fromLTRB(o.dx, o.dy - 1.5, o.dx + 6, o.dy), Paint()..color = const Color(0xFFE8DCC2))
      ..drawRect(Rect.fromLTRB(o.dx - 0.2, o.dy - 0.4, o.dx + 6.3, o.dy), Paint()..color = deckel);
    final w = math.pi * (1 - zu), e = o + Offset(6.2 * math.cos(w), -1.5 * zu - 6.2 * math.sin(w));
    c.drawLine(o + Offset(0, -0.3 - 1.3 * zu), e, strich(deckel, 0.7));
    if (zu < 1) c.drawLine(o + const Offset(-0.1, -0.9), e + Offset(0.3, -0.5 + 0.3 * math.sin(w)), strich(const Color(0xFFE8DCC2), 0.9));
  }

  static void _kanne(Canvas c, Offset o, double kippt) {
    const f = Color(0xFFB5533C);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(kippt)
      ..drawPath(Path()..moveTo(-2.2, 0)..lineTo(-1.7, -5.4)..lineTo(1.7, -5.4)..lineTo(2.2, 0)..close(), Paint()..color = f)
      ..drawPath(Path()..moveTo(1.6, -2.4)..lineTo(4, -4.8)..lineTo(4.4, -4.2)..lineTo(2, -1)..close(), Paint()..color = f)
      ..drawArc(const Rect.fromLTRB(-4.2, -5, -1, -1), math.pi * 0.5, math.pi, false, strich(const Color(0xFF7E3527), 0.6))
      ..drawRect(const Rect.fromLTRB(-1.9, -6.1, 1.9, -5.3), Paint()..color = const Color(0xFF7E3527))
      ..drawCircle(const Offset(0, -6.5), 0.5, Paint()..color = const Color(0xFF7E3527))
      ..restore();
  }

  /// Die Eintrittskarte, [g] = 1 ist die große zum Lesen.
  void _eintritt(Canvas c, Offset o, double g, {double winkel = 0, bool flach = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(g, flach ? g * 0.22 : g);
    c
      ..drawPath(
        Path()
          ..moveTo(-25, -12.5)
          ..lineTo(25, -12.5)
          ..lineTo(25, -2.2)
          ..arcToPoint(const Offset(25, 2.2), radius: const Radius.circular(2.2), clockwise: false)
          ..lineTo(25, 12.5)
          ..lineTo(-25, 12.5)
          ..lineTo(-25, 2.2)
          ..arcToPoint(const Offset(-25, -2.2), radius: const Radius.circular(2.2), clockwise: false)
          ..close(),
        Paint()..color = const Color(0xFFF0DDB0),
      )
      ..drawRRect(RRect.fromLTRBR(-22, -10.6, 22, 10.6, const Radius.circular(0.6)), strich(const Color(0xFFA3363C), 0.5));
    for (var i = 0; i < 10; i++) {
      c.drawCircle(Offset(12.6, -9.4 + i * 2.1), 0.3, Paint()..color = const Color(0xFFA3363C));
    }
    if (!flach) {
      schreibe(c, l.ankunft_g7_haus, const Offset(-4.6, -5.6), gross: 4.6, farbe: const Color(0xFFA3363C), stil: _titel, breite: 34);
      schreibe(c, l.ankunft_g7_reihe, const Offset(-4.6, 1.4), gross: 3.7, farbe: const Color(0xFF2A2024), breite: 34);
      schreibe(c, l.ankunft_g7_datum, const Offset(-4.6, 7), gross: 2.3, farbe: const Color(0xFF6A5648), breite: 34);
      schreibe(c, '2', const Offset(17.4, 0), gross: 11, farbe: const Color(0xFFA3363C), stil: _titel, breite: 12);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Mindestens hundert

  void _publikum(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, f = a.fertigHer(_hundert), n = a.mal, voll = f < 0 ? 0.0 : sanft(f, 0.3, 1);
    verlauf(c, Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, 1), const [Color(0xFF14101A), Color(0xFF2A1C28)]);
    verlauf(c, Rect.fromLTRB(-1, 0, b.breit + 1, b.tief + 1), const [Color(0xFF8A5E42), Color(0xFF4E3326), Color(0xFF1B1210)], const [0, 0.35, 1]);
    // Der Saal, von der Bühne aus gesehen. Erst sitzt da einer, und der sieht einen an.
    final spalten = schmal ? 10 : 20, reihen = 100 ~/ spalten, breite = schmal ? 4.6 : 5.3, l0 = schmal ? m - 11.5 : m - 27, hoehe = schmal ? 5.7 : 8.4;
    final mitte = Offset(l0 + breite * (spalten - 1) / 2, -4 - hoehe);
    int wieviele(int n) => const [1, 12, 45, 100][math.min(n, 3)];
    final platz = [
      for (var r = 0; r < reihen; r++)
        for (var s = 0; s < spalten; s++) (r: r, s: s, o: Offset(l0 + s * breite + (r.isEven ? 0 : breite * 0.36), -3.6 - r * hoehe)),
    ];
    final folge = [for (var i = 0; i < 100; i++) i]..sort((x, y) => ((platz[x].o - mitte).distance + wuerfel(x) * 5).compareTo((platz[y].o - mitte).distance + wuerfel(y) * 5));
    // Leere Sitze, hinten zuerst.
    final alt = n == 0 ? 1 : wieviele(n - 1), neu = wieviele(n), da = List.filled(100, 0.0);
    for (final (k, i) in folge.indexed) {
      da[i] = k < alt ? 1 : k < neu ? Curves.easeOutBack.transform(((a.seit - (k - alt) / (neu - alt) * 0.6) / 0.25).clamp(0.0, 1.0)) : 0;
    }
    final der = folge.first;
    for (var r = reihen - 1; r >= 0; r--) {
      final sitze = Path(), dunkel = 0.1 + 0.55 * r / reihen;
      for (var s = 0; s < spalten; s++) {
        final o = platz[r * spalten + s].o;
        sitze.addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(o.dx - 2, o.dy - 5.4, o.dx + 2, o.dy + 3.6), topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6)));
      }
      c.drawPath(sitze, Paint()..color = mische(const Color(0xFF8E2F3C), const Color(0xFF14101A), dunkel));
      for (var s = 0; s < spalten; s++) {
        final i = r * spalten + s, w = da[i];
        if (w <= 0) continue;
        final o = platz[i].o + Offset(0, 4 * (1 - w)), allein = i == der, gross = allein ? 1.0 + 0.22 * (n == 0 ? 1 : 1 - voll) : 1.0;
        final stoff = allein ? _dein : mische(const [Color(0xFF4E6A8E), Color(0xFF8A5A3E), Color(0xFF5E7A5A), Color(0xFF7A5A86), Color(0xFFB0863E)][(wuerfel(i + 3) * 5).floor()], const Color(0xFF14101A), dunkel * 0.75);
        final haut = mische(const [Color(0xFFF1CDB0), Color(0xFFD9A983), Color(0xFFB98260), Color(0xFFEFD6C0)][(wuerfel(i + 40) * 4).floor()], const Color(0xFF14101A), allein ? 0 : dunkel * 0.7);
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(gross * w.clamp(0.01, 1.2))
          ..drawRRect(RRect.fromLTRBAndCorners(-2, -2.4, 2, 3, topLeft: const Radius.circular(1.5), topRight: const Radius.circular(1.5)), Paint()..color = stoff)
          ..drawCircle(const Offset(0, -4), 1.7, Paint()..color = haut)
          ..drawArc(const Rect.fromLTRB(-1.8, -6, 1.8, -2.4), math.pi, math.pi, true, Paint()..color = mische(const [Color(0xFF2B1D14), Color(0xFF8A6A45), Color(0xFFCFC6BA), Color(0xFF5E3C23)][(wuerfel(i + 80) * 4).floor()], const Color(0xFF14101A), dunkel * 0.6));
        // Alle Augen auf Marlies.
        final zwinkert = (t * 0.37 + wuerfel(i + 9)) % 1 < 0.03, au = allein && n == 0 ? 0.62 : 0.3;
        if (!zwinkert) {
          for (final x in [-0.75, 0.45]) {
            c.drawCircle(Offset(x, -3.9), au, Paint()..color = Colors.white.withValues(alpha: allein ? 1 : 0.9 - dunkel * 0.5));
            if (allein) c.drawCircle(Offset(x - 0.22, -3.8), au * 0.5, Paint()..color = const Color(0xFF17131A));
          }
        }
        c.restore();
      }
    }
    if (n == 0) schein(c, platz[der].o + const Offset(0, -2), 9, const Color(0xFFFFE9B0), 0.3);
    // Marlies am Mikrofon. Bei einem macht sie sich klein, bei hundert steht sie gerade.
    final mx = schmal ? m - 21.0 : m - 45.0, mut = n / 3;
    c.drawPath(Path()..moveTo(mx - 3, -b.hoch - 1)..lineTo(mx + 6, -b.hoch - 1)..lineTo(mx + 15, 5)..lineTo(mx - 11, 5)..close(), Paint()..color = const Color(0xFFFFE9B0).withValues(alpha: 0.1 + 0.12 * mut));
    c
      ..drawOval(Rect.fromCenter(center: Offset(mx + 2, 4), width: 27, height: 5), Paint()..color = const Color(0xFFFFE9B0).withValues(alpha: 0.12 + 0.12 * mut))
      ..drawLine(Offset(mx + 8, 4.4), Offset(mx + 8, -16), strich(const Color(0xFF17131A), 0.7))
      ..drawOval(Rect.fromLTRB(mx + 5.6, 3.8, mx + 10.4, 5), Paint()..color = const Color(0xFF17131A))
      ..drawRRect(RRect.fromLTRBR(mx + 6.6, -20, mx + 9.4, -15.4, const Radius.circular(1.3)), Paint()..color = const Color(0xFF9AA4B0));
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(mx + 6.8, -19 + i * 1.2), Offset(mx + 9.2, -19 + i * 1.2), strich(const Color(0xFF4A5260), 0.3));
    }
    Leute.marlies.male(
      c,
      Offset(mx, 3.4),
      zeit: t,
      nickt: 0.38 * (1 - mut) - 0.06 * voll,
      beugt: 0.12 * (1 - mut) - 0.02 * voll,
      hand: voll > 0 ? null : Offset(3.4 - mut, -18 + 5 * mut),
      andere: voll > 0 ? null : Offset(3 - mut, -17.4 + 5 * mut),
    );
    schreibe(c, '${wieviele(n)}', Offset(mx + (schmal ? 2 : 1), schmal ? -40 : -44), gross: 9 + 2.4 * stoss(a.seit, 0.35), farbe: const Color(0xFFF1E6D2), stil: _titel, alpha: 0.85);
    blase(c, Offset(mx + 1.6, -20.4), l.ankunft_g7_naalso, sanft(f, 1.2, 1.45), gross: 3.2);
  }

  // ------------------------------------------------------------------ Eine Schlange im Schnee

  static final _andere = [
    Mensch('#5E7A5A', '#eac3a6', '#cfc6ba', kopf: 'cloche'),
    Mensch('#7A5A86', '#d9a983', '#2b1d14', kopf: 'cap', breit: 1.1),
    Mensch('#B0863E', '#efd0b4', '#8a6a45', kopf: 'beret', breit: 0.94, hoch: 0.92),
    Mensch('#4E6A8E', '#f1c9a5', '#6b4a3a', kopf: 'bowler', hoch: 1.05),
    Mensch('#A8483A', '#b98260', '#191412', breit: 0.96),
    Mensch('#3F6A66', '#efd6c0', '#ece8e1', kopf: 'bun', kleid: true, breit: 0.94, hoch: 0.93),
    Mensch('#8A5A3E', '#eac3a6', '#5e3c23', kopf: 'top', hoch: 1.02),
    Mensch('#C8782E', '#efc9a6', '#2b1d14', breit: 0.8, hoch: 0.72),
  ];

  void _imSchnee(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, s6 = a.weit * 6, s = s6.floor() + sanft(s6 - s6.floor(), 0.15, 0.85), abstand = schmal ? 8.2 : 9.4;
    // Null ist die Tür der Kammerspiele. Die Schlange rückt auf, und du mit ihr.
    final ich = -14 - (6 - s) * abstand, versatz = schmal ? m + 52 - 35 * sanft(a.weit, 0, 1) : m + 38 - 14 * sanft(a.weit, 0, 1);
    final geht = a.tempo * (s6 - s6.floor() > 0.1 && s6 - s6.floor() < 0.9 ? 1 : 0.3), x0 = versatz;
    Winter.himmel(c, b);
    Winter.zeile(c, b, 340 - versatz * 0.4, hoch: 42, wand: const Color(0xFF29345A), licht: 0.3, saat: 8);
    c.drawRect(Rect.fromLTRB(-1, -40, b.breit + 1, 1), Paint()..color = const Color(0x4D3B4870));
    Winter.zeile(c, b, 600 - versatz, hoch: 30, wand: const Color(0xFF38436C), licht: 0.5, saat: 2, nah: 1);
    schnee(c, b, t, flocken: 60, wind: -4, tempo: 7);
    _kammerspiele(c, x0, t);
    Winter.boden(c, b, -versatz);
    c.drawPath(Path()..moveTo(x0 - 5, 0.4)..lineTo(x0 + 5, 0.4)..lineTo(x0 + 9, 8)..lineTo(x0 - 17, 8)..close(), Paint()..color = const Color(0x55FFD489));
    if (!schmal) Winter.laterne(c, Offset(x0 - 74, 0.6), zeit: t);
    // Vor dir sechs, hinter dir zwei.
    for (var k = 6; k >= -2; k--) {
      final x = k == 0 ? ich : ich + k * abstand, y = 2.4 + (k % 2 == 0 ? 0.7 : 0);
      if (x > 1 || x + x0 < -8) continue;
      final hinein = sanft(x, -4, 1), warm = 0.62 + 0.38 * sanft(x, -40, -6);
      if (k == 0) {
        c
          ..save()
          ..translate(x + x0, y);
        _du.male(c, weg: x, tempo: geht, licht: warm, zeit: t, nickt: a.weit > 0.95 ? -0.04 : 0.05, hand: Offset(5, -14 + 0.3 * math.sin(t * 2)), inDerHand: (c) => _eintritt(c, const Offset(1.6, -0.6), 0.09, winkel: -0.3));
        c.restore();
      } else {
        _andere[(k + 8) % 8].male(c, Offset(x + x0, y - 2.6 * hinein), zeit: t + k * 3, weg: x, tempo: geht, licht: warm, nickt: 0.05 + 0.05 * math.sin(t * 0.9 + k));
      }
      final w = (t * 0.45 + k * 0.31) % 1;
      if (hinein == 0) c.drawCircle(Offset(x + x0 + 4.6 + 4 * w, y - 22.4 - 2.6 * w), 0.7 + 1.5 * w, Paint()..color = Colors.white.withValues(alpha: 0.26 * (1 - w)));
    }
    schnee(c, b, t + 40, flocken: 36, wind: -7, tempo: 12);
  }

  /// Das kleine Theater am Markt: Glühbirnen, eine Uhr auf zwanzig nach sieben, zwei Schaukästen.
  void _kammerspiele(Canvas c, double x, double t) {
    const wand = Color(0xFF6E3A44), hell = Color(0xFF8C4C54), gold = Color(0xFFD7AE5C);
    c
      ..drawRect(Rect.fromLTRB(x - 27, -47, x + 27, 1), Paint()..color = wand)
      ..drawRect(Rect.fromLTRB(x - 27, -8, x + 27, 1), Paint()..color = const Color(0xFF4E2A34))
      ..drawPath(Path()..moveTo(x - 27, -47)..quadraticBezierTo(x - 14, -49, x - 11, -57)..quadraticBezierTo(x, -64, x + 11, -57)..quadraticBezierTo(x + 14, -49, x + 27, -47)..close(), Paint()..color = hell)
      ..drawPath(Path()..moveTo(x - 28, -46.4)..quadraticBezierTo(x - 14.6, -49.4, x - 11.6, -57.6)..quadraticBezierTo(x, -65.6, x + 11.6, -57.6)..quadraticBezierTo(x + 14.6, -49.4, x + 28, -46.4)..lineTo(x + 28, -47.8)..quadraticBezierTo(x + 16, -50.4, x + 12.8, -59)..quadraticBezierTo(x, -67.4, x - 12.8, -59)..quadraticBezierTo(x - 16, -50.4, x - 28, -47.8)..close(), Paint()..color = Winter.weiss)
      // Sieben Uhr zwanzig.
      ..drawCircle(Offset(x, -54.6), 4, Paint()..color = const Color(0xFFFFE9B8))
      ..drawCircle(Offset(x, -54.6), 4, strich(gold, 0.7))
      ..drawLine(Offset(x, -54.6), Offset(x - 1.3, -53.1), strich(const Color(0xFF2A2024), 0.6))
      ..drawLine(Offset(x, -54.6), Offset(x + 2.6, -53.1), strich(const Color(0xFF2A2024), 0.45));
    for (final f in const [-20.0, 20.0]) {
      c
        ..drawRRect(RRect.fromLTRBAndCorners(x + f - 3, -44, x + f + 3, -36, topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), Paint()..color = const Color(0xFFFFCE7E))
        ..drawRect(Rect.fromLTRB(x + f - 0.3, -44, x + f + 0.3, -36), Paint()..color = wand);
    }
    // Das Vordach mit Glühbirnen, die reihum blinken.
    c
      ..drawRect(Rect.fromLTRB(x - 22, -37, x + 22, -30), Paint()..color = const Color(0xFFF1E6D2))
      ..drawRect(Rect.fromLTRB(x - 22.6, -38.2, x + 22.6, -36.6), Paint()..color = Winter.weiss)
      ..drawRect(Rect.fromLTRB(x - 22, -30.6, x + 22, -29.6), Paint()..color = gold);
    schreibe(c, l.ankunft_g7_haus, Offset(x, -33.4), gross: 4.4, farbe: const Color(0xFFA3363C), stil: _titel, breite: 60);
    for (var i = 0; i < 15; i++) {
      final an = (t * 5 + i) % 4 < 2.6;
      c.drawCircle(Offset(x - 21 + i * 3, -28.8), 0.75, Paint()..color = an ? const Color(0xFFFFF0B8) : const Color(0xFFB98A4A));
    }
    schein(c, Offset(x, -22), 34, const Color(0xFFFFD489), 0.42);
    // Tür und die Kästen daneben.
    c
      ..drawRect(Rect.fromLTRB(x - 6.6, -27.4, x + 6.6, 0), Paint()..color = gold)
      ..drawRect(Rect.fromLTRB(x - 5.6, -26.4, x + 5.6, 0), Paint()..color = const Color(0xFFFFD78C))
      ..drawRect(Rect.fromLTRB(x + 3.6, -26.4, x + 5.6, 0), Paint()..color = const Color(0xFF5A2A30))
      ..drawRect(Rect.fromLTRB(x - 5.6, -26.4, x - 4, 0), Paint()..color = const Color(0xFF5A2A30));
    for (final dx in const [-16.0, 16.0]) {
      final r = Rect.fromLTRB(x + dx - 5.6, -24, x + dx + 5.6, -8.4);
      c
        ..drawRect(r.inflate(0.9), Paint()..color = gold)
        ..drawRect(r, Paint()..color = const Color(0xFF2A3C54))
        ..drawRect(r.deflate(1), Paint()..color = const Color(0xFFF0DDB0))
        ..drawCircle(Offset(x + dx, -18.6), 2.8, Paint()..color = const Color(0xFFA3363C))
        ..drawRect(Rect.fromLTRB(x + dx - 3.4, -13.6, x + dx + 3.4, -12.8), Paint()..color = const Color(0xFF2A2024))
        ..drawRect(Rect.fromLTRB(x + dx - 2.4, -11.8, x + dx + 2.4, -11.3), Paint()..color = const Color(0x992A2024))
        ..drawRect(Rect.fromLTRB(r.left - 1, r.top - 1.8, r.right + 1, r.top - 0.6), Paint()..color = Winter.weiss);
    }
  }

  // ------------------------------------------------------------------ Das Plakat

  void _schaukasten(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, i = _schlange + 1, f = a.fertigHer(i), rutscht = f < 0 ? 0.0 : sanft(f, 0, 1.1);
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF6E3A44));
    for (var r = 0; r < (b.hoch + 14) / 4; r++) {
      for (var k = -1; k < b.breit / 9 + 1; k++) {
        final q = wuerfel(r * 91 + k * 7);
        if (q > 0.55) c.drawRect(Rect.fromLTWH(k * 9.0 + (r.isEven ? 0 : 4.5), 10 - r * 4.0, 8.4, 3.4), Paint()..color = mische(const Color(0xFF733E48), const Color(0xFF86505A), q));
      }
    }
    final br = schmal ? 23.0 : 24.0, ob = schmal ? -58.0 : -56.0, un = schmal ? 6.0 : 4.0, r = Rect.fromLTRB(m - br, ob, m + br, un), g = r.width / 48;
    schein(c, Offset(m, ob + 8), 56, const Color(0xFFFFD489), 0.5);
    c
      ..drawRect(r.inflate(3), Paint()..color = const Color(0xFF8A6432))
      ..drawRect(r.inflate(2), Paint()..color = const Color(0xFFD7AE5C))
      ..drawRect(r, Paint()..color = const Color(0xFF2A3C54))
      ..save()
      ..clipRect(r);
    _plakat(c, r.deflate(2.4), t, g);
    // Der Schnee klebt am Glas, unten am dicksten.
    if (rutscht < 1) {
      final flaeche = Rect.fromLTRB(r.left - 1, r.top, r.right + 1, r.bottom + 1);
      c
        ..saveLayer(flaeche, Paint())
        ..translate(0, 40 * rutscht * rutscht);
      final p = Path()..moveTo(r.left - 1, r.bottom + 1);
      for (var x = r.left - 1; x <= r.right + 2; x += 2) {
        p.lineTo(x, r.bottom - r.height * 0.42 - 2.6 * math.sin(x * 0.21) - 1.4 * math.sin(x * 0.5 + 1));
      }
      p
        ..lineTo(r.right + 2, r.bottom + 1)
        ..close();
      c.drawPath(p, Paint()..color = const Color(0xFFE6EDF8));
      for (var k = 0; k < 34; k++) {
        c.drawCircle(Offset(r.left + r.width * wuerfel(k + 5), r.top + r.height * (0.2 + 0.42 * wuerfel(k + 55))), 0.5 + 1.2 * wuerfel(k + 21), Paint()..color = const Color(0xFFE6EDF8));
      }
      for (var k = 0; k < 14; k++) {
        c.drawOval(Rect.fromCenter(center: Offset(r.left + r.width * wuerfel(k + 15), r.bottom - r.height * 0.36 * wuerfel(k + 75)), width: 7, height: 1.2), Paint()..color = const Color(0xFFC6D2E8));
      }
      c.translate(0, -40 * rutscht * rutscht);
      final weg = Paint()..blendMode = BlendMode.clear, gr = schmal ? 8.0 : 9.0;
      for (final (k, o) in a.spuren.indexed) {
        c.drawOval(Rect.fromCenter(center: _wo(o, b), width: gr * (1.8 + 0.3 * wuerfel(k)), height: gr * (1.4 + 0.3 * wuerfel(k + 5))), weg);
      }
      c.restore();
    }
    c
      ..drawPath(Path()..moveTo(r.left, r.top + 22)..lineTo(r.left + 22, r.top)..lineTo(r.left + 30, r.top)..lineTo(r.left, r.top + 30)..close(), Paint()..color = const Color(0x14FFFFFF))
      ..restore()
      // Obendrauf liegt eine Mütze.
      ..drawPath(Path()..moveTo(r.left - 4, r.top - 2.4)..quadraticBezierTo(r.left + 2, r.top - 7.4, m - 6, r.top - 6.4)..quadraticBezierTo(m + 8, r.top - 8.4, r.right + 4, r.top - 2.4)..close(), Paint()..color = Winter.weiss);
    if (!schmal) {
      c
        ..save()
        ..translate(m - br - 13, 9);
      _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, nickt: -0.05);
      c.restore();
      _andere[4].male(c, Offset(m + br + 15, 9), zeit: t, links: true, licht: 0.8, nickt: 0.04);
      _andere[7].male(c, Offset(m + br + 25, 10), zeit: t, links: true, licht: 0.75, nickt: -0.12);
    }
    // Dein Handschuh.
    final h = a.hand;
    if (h != null && f < 0.25) {
      final o = _wo(h, b);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(-0.32 + 0.1 * math.sin(a.weit * 20))
        ..drawPath(Path()..moveTo(-3, 5)..lineTo(-4.4, 34)..lineTo(5.6, 34)..lineTo(3.6, 5)..close(), Paint()..color = _dein)
        ..drawRRect(RRect.fromLTRBR(-3.8, 3.4, 4.2, 6.6, const Radius.circular(1.2)), Paint()..color = const Color(0xFFEADFC6))
        ..drawRRect(RRect.fromLTRBR(-3.4, -6, 3.8, 4.6, const Radius.circular(3.4)), Paint()..color = const Color(0xFF3B3142))
        ..drawOval(const Rect.fromLTRB(-6.4, -2.4, -1.6, 2.6), Paint()..color = const Color(0xFF3B3142))
        ..restore();
    }
    schnee(c, b, t, flocken: 44, wind: -5, tempo: 11);
  }

  static Offset _wo(Offset o, Buehne b) => Offset(o.dx * b.breit, o.dy * (b.hoch + b.tief) - b.hoch);

  /// „Ein Abend mit Marlies Engel“: ein Telefon, dessen Schnur um den ganzen Satz läuft. Unten steht, wer das Wetter macht.
  void _plakat(Canvas c, Rect r, double t, double g) {
    c
      ..drawRect(r, Paint()..color = const Color(0xFFF0DDB0))
      ..save()
      ..clipRect(r);
    final m = r.center.dx, sonne = Offset(m, r.top + r.height * 0.27);
    for (var i = 0; i < 24; i += 2) {
      final w1 = i * math.pi / 12, w2 = (i + 1) * math.pi / 12;
      c.drawPath(Path()..moveTo(sonne.dx, sonne.dy)..lineTo(sonne.dx + 60 * math.cos(w1), sonne.dy + 60 * math.sin(w1))..lineTo(sonne.dx + 60 * math.cos(w2), sonne.dy + 60 * math.sin(w2))..close(), Paint()..color = const Color(0xFFE8CD94));
    }
    c.drawCircle(sonne, 12.4 * g, Paint()..color = const Color(0xFFA3363C));
    // Das Telefon mit dem Hörer daneben.
    c
      ..save()
      ..translate(sonne.dx, sonne.dy + 1)
      ..scale(g);
    const schwarz = Color(0xFF1E1A22);
    c
      ..drawPath(Path()..moveTo(-8, 7)..quadraticBezierTo(-7, -2, -3.4, -3)..lineTo(3.4, -3)..quadraticBezierTo(7, -2, 8, 7)..close(), Paint()..color = schwarz)
      ..drawCircle(const Offset(0, 2.2), 3.2, Paint()..color = const Color(0xFFF0DDB0));
    for (var i = 0; i < 9; i++) {
      final w = 0.6 + i * 0.62;
      c.drawCircle(const Offset(0, 2.2) + Offset(math.cos(w), math.sin(w)) * 2.2, 0.42, Paint()..color = schwarz);
    }
    c
      ..save()
      ..translate(0, -6.4)
      ..rotate(-0.18 + 0.04 * math.sin(t * 9) * (t % 3 < 1 ? 1 : 0))
      ..drawPath(Path()..moveTo(-7, 0.6)..quadraticBezierTo(0, -4, 7, 0.6), strich(schwarz, 2))
      ..drawCircle(const Offset(-7, 1.4), 2.1, Paint()..color = schwarz)
      ..drawCircle(const Offset(7, 1.4), 2.1, Paint()..color = schwarz)
      ..restore()
      ..restore();
    final satz = zitat(3), i = satz.indexOf('. '), oben = i < 0 ? satz : satz.substring(0, i + 1), unten = i < 0 ? '' : satz.substring(i + 2);
    schreibe(c, oben.toUpperCase(), Offset(m, r.top + r.height * 0.575), gross: 5.3 * g, farbe: const Color(0xFF1E1A22), stil: _titel, breite: r.width - 3);
    schreibe(c, unten, Offset(m, r.top + r.height * 0.745), gross: 2.9 * g, farbe: const Color(0xFFA3363C), breite: r.width - 3);
    c.drawLine(Offset(m - 12 * g, r.top + r.height * 0.8), Offset(m + 12 * g, r.top + r.height * 0.8), strich(const Color(0xFF1E1A22), 0.3));
    schreibe(c, zitat(4), Offset(m, r.top + r.height * 0.885), gross: 2.3 * g, farbe: const Color(0xFF3A2C28), breite: r.width - 5);
    c.restore();
  }
}
