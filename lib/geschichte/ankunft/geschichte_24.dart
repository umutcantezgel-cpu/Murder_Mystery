import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'bahn.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Der letzte Fall des Jahres: Milo sucht ein Wort, hält den Daumen darauf, achtundzwanzig Kinder steigen in einen Zug,
/// und in Hamburg beginnt die längste Nacht.
class AnkunftEinWort extends Ankunftsbild {
  AnkunftEinWort(super.look);

  static const _gesucht = 0, _daumen = 1, _klasse = 2, _zaehlen = 3, _bruecken = 4;

  @override
  List<String> get atmo => const ['atmo_wagen', 'atmo_buero', 'atmo_bahnsteig', 'atmo_zug', 'atmo_hafenwinter'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _gesucht,
      nach: 3,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g24_suchen, Icons.search_rounded, mal: 3, pause: 1.5, ab: 1.2, klang: (n) {
        if (n == 1) Klang.instanz.spiele('stift', varianten: 4, laut: 0.7);
        if (n == 2) Klang.instanz.spiele('tisch_wanne', varianten: 3, laut: 0.5);
        if (n == 3) {
          Klang.instanz.spiele('tisch_glocke', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 1500));
        }
      }),
    ),
    Augenblick(
      zeile: _daumen,
      nach: 2.8,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g24_umdrehen, Icons.flip_rounded, mal: 3, pause: 1.1, ab: 1, klang: (n) => Klang.instanz.spiele('karte', varianten: 3, laut: 0.7)),
    ),
    Augenblick(
      zeile: _klasse,
      nach: 2.8,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g24_abzaehlen, Icons.format_list_numbered_rounded, dauer: 8, ab: 0.8, klang: (z) {
        Klang.instanz.spiele(z.isEven ? 'gang_gummi' : 'gang_stiefel', varianten: 4, laut: 0.4, spuerbar: false);
        if (z == 20) Klang.instanz.spiele('ding_koffer', varianten: 2, laut: 0.6);
      }),
    ),
    Augenblick(
      zeile: _zaehlen,
      nach: 3,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g24_finden, Icons.person_search_rounded, mal: 3, pause: 1.2, ab: 1.4, klang: (n) {
        Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.6);
        Klang.instanz.spiele('eigen_kicher', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 380));
      }),
    ),
    Augenblick(
      zeile: _bruecken,
      nach: 4.4,
      schnitt: true,
      klang: () => Klang.instanz.spiele('turmglocke', laut: 0.6),
      tat: Tat.halten((l) => l.ankunft_g24_los, Icons.directions_walk_rounded, dauer: 8, ab: 1, klang: (z) {
        Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.5, spuerbar: false);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: true);
  static final _milo = Mensch('#C8782E', '#efc9a6', '#5e3c23', kopf: 'cap', breit: 0.8, hoch: 0.74), _miloWinter = Mensch('#C8782E', '#efc9a6', '#5e3c23', kopf: 'cap', breit: 0.8, hoch: 0.74, schal: true);
  static final _yildiz = Mensch('#2F8A7A', '#D9A983', '#2B1D14', kleid: true);
  static final _kessler = Mensch('#4A5F86', '#E4B997', '#CFCAC0', hoch: 1.07, schal: true);

  /// Die sieben b. Herr Kessler kennt sie an den Farben, und die Farben stimmen jeden Tag.
  static final _kinder = [
    Mensch('#3D6FB4', '#B67C55', '#17110F', breit: 0.76, hoch: 0.71, schal: true),
    Mensch('#D2482F', '#F4D3B8', '#D9A63F', kleid: true, breit: 0.75, hoch: 0.7, schal: true),
    Mensch('#3C9A5F', '#F1CDB2', '#EFE3C2', kopf: 'cap', breit: 0.76, hoch: 0.66, schal: true),
    Mensch('#E08A3C', '#F3CFB4', '#C0562B', breit: 0.84, hoch: 0.7, schal: true),
    Mensch('#6B5AA8', '#C9946E', '#1E1716', kopf: 'beret', breit: 0.75, hoch: 0.68, schal: true),
    Mensch('#D987A5', '#EFC8A8', '#17110F', kleid: true, breit: 0.73, hoch: 0.67, schal: true),
    Mensch('#B07A2E', '#8A5A3C', '#17110F', breit: 0.76, hoch: 0.72, schal: true),
  ];
  static const _bunt = [Color(0xFF3D6FB4), Color(0xFFD2482F), Color(0xFF3C9A5F), Color(0xFFE08A3C), Color(0xFF6B5AA8), Color(0xFFD987A5), Color(0xFFB07A2E)];

  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), _hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.05, fontWeight: FontWeight.w700);
  static const _papier = Color(0xFFFBF4E2), _tinte = Color(0xFF2F4A7A), _haut = Color(0xFFEFC9A6);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _gesucht:
        _wortsuche(c, b, a, schmal);
      case _daumen:
        _postkarte(c, b, a, schmal);
      case _klasse:
        _bahnsteig(c, b, a, schmal);
      case _zaehlen:
        _imZug(c, b, a, schmal);
      default:
        _landungsbruecken(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  List<String> _zitate(int zeile) => [for (final m in RegExp('[„“](.+?)[“”]').allMatches(saetze[zeile])) m.group(1)!.replaceFirst(RegExp(r'[,.]$'), '')];

  // ------------------------------------------------------------------ In der Straßenbahn, in Mathe, unter der Dusche

  void _wortsuche(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, wo = n == 0 ? 0.0 : n - 1 + Curves.easeInOut.transform((a.seit / 0.6).clamp(0.0, 1.0));
    for (var k = 0; k < 4; k++) {
      final x = (k - wo) * (b.breit + 2);
      if (x.abs() > b.breit + 1) continue;
      c
        ..save()
        ..translate(x, 0)
        ..clipRect(Rect.fromLTRB(0, -b.hoch - 1, b.breit, b.tief + 1));
      final m = b.breit * 0.5;
      final kopf = switch (k) {
        0 => _strassenbahn(c, b, m, t, schmal),
        1 => _mathe(c, b, m, t, schmal),
        2 => _dusche(c, b, m, t, schmal),
        _ => _zaehneputzen(c, b, m, t, schmal, n == 3 ? a.seit : 0),
      };
      // Was er gerade denkt, streicht er gerade durch.
      final auf = k == 0 ? sanft(a.her(_gesucht), 0.5, 0.8) : (n == k ? sanft(a.seit, 0.7, 1) : 0.0);
      if (k < 3) {
        blase(c, kopf, '\u00A0' * 12, auf, gross: 4.6);
        if (auf > 0.5) {
          final o = kopf + const Offset(9.2, -8.1), streicht = k == 0 ? sanft(a.her(_gesucht), 1.1, 1.6) : sanft(a.seit, 1.3, 1.7);
          final w = Path()..moveTo(o.dx - 6, o.dy);
          for (var i = 0; i < 8; i++) {
            final h = 0.8 + 1.4 * wuerfel(i + k * 11);
            w.quadraticBezierTo(o.dx - 5.4 + i * 1.6, o.dy + (i.isEven ? -h : h), o.dx - 4.6 + i * 1.5, o.dy);
          }
          c.drawPath(w, strich(_tinte, 0.55));
          if (streicht > 0) {
            c
              ..drawLine(Offset(o.dx - 7, o.dy + 1), Offset(o.dx - 7 + 14.4 * streicht, o.dy - 1), strich(const Color(0xFFC0503C), 0.7))
              ..drawLine(Offset(o.dx - 7, o.dy - 0.8), Offset(o.dx - 7 + 14.4 * streicht, o.dy + 0.9), strich(const Color(0xFFC0503C), 0.7));
          }
        }
      } else if (n == 3) {
        blase(c, kopf, '!', sanft(a.seit, 1.5, 1.7), gross: 8);
      }
      c.restore();
    }
  }

  Offset _strassenbahn(Canvas c, Buehne b, double m, double t, bool schmal) {
    Bahn.abteil(c, b, m, t, (c, r) {
      c
        ..drawRect(r, Paint()..color = const Color(0xFF8A94B0))
        ..save()
        ..translate(0, r.bottom);
      Jahr.zeile(c, (e: b.e, y0: b.y0, breit: b.breit, hoch: b.hoch, tief: b.tief), t * 12, hoch: 19, saat: 3, fern: 0.2, dunst: const Color(0xFF8A94B0), licht: 0.5, schnee: 0.9);
      c.restore();
    }, holz: const Color(0xFFB8862E), wand: const Color(0xFFE9DCC0));
    Bahn.bank(c, m - 5, links: true);
    _milo.sitze(c, Offset(m - 2, 0.6), zeit: t, sitz: 6.6, nickt: 0.2 + 0.06 * math.sin(t * 0.8), beugt: 0.1, wippt: 1, hand: const Offset(3.2, -18.6), andere: const Offset(4, -13));
    return Offset(m + 1.6, -18.6);
  }

  Offset _mathe(Canvas c, Buehne b, double m, double t, bool schmal) {
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFFDDD6BE));
    final r = Rect.fromLTRB(m - (schmal ? 27 : 44), -50, m + (schmal ? 27 : 44), -21);
    c
      ..drawRect(r.inflate(1.4), Paint()..color = const Color(0xFF9A6540))
      ..drawRect(r, Paint()..color = const Color(0xFF2F5548))
      ..drawRect(Rect.fromLTRB(r.left, r.bottom, r.right, r.bottom + 1.8), Paint()..color = const Color(0xFFB98A5E));
    for (final (i, (s, x, y)) in const [('a² + b²', 0.2, 0.24), ('= c²', 0.42, 0.24), ('28 : 7', 0.8, 0.2), ('x', 0.86, 0.62)].indexed) {
      schreibe(c, s, Offset(r.left + r.width * x, r.top + r.height * y), gross: i == 3 ? 6 : 4.2, farbe: const Color(0xD9F4F0E0), stil: _hand);
    }
    c.drawPath(Path()..moveTo(r.right - r.width * 0.36, r.bottom - 4)..lineTo(r.right - r.width * 0.18, r.bottom - 4)..lineTo(r.right - r.width * 0.36, r.bottom - 13)..close(), strich(const Color(0xCCF4F0E0), 0.5));
    verlauf(c, Rect.fromLTRB(-1, 0, b.breit + 1, b.tief + 1), const [Color(0xFFB08A62), Color(0xFF6A4632), Color(0xFF17131A)], const [0, 0.42, 1]);
    c.drawRect(Rect.fromLTRB(-1, -0.6, b.breit + 1, 0.6), Paint()..color = const Color(0xFF8A6A4A));
    // Er sitzt am Pult, und das Pult weiß es auch nicht.
    _milo.sitze(c, Offset(m - 6, 2), zeit: t, sitz: 6.6, nickt: -0.18, beugt: 0.06, hand: const Offset(2.8, -18.8), andere: const Offset(7.4, -15.4), inDerAnderen: (c) => c
      ..drawLine(const Offset(0, 0.6), const Offset(1.4, -3.6), strich(const Color(0xFFE0B22E), 0.6)));
    c
      ..drawRect(Rect.fromLTRB(m - 3, -11.6, m + 15, -10), Paint()..color = const Color(0xFFC98A4E))
      ..drawRect(Rect.fromLTRB(m - 1.6, -10, m, 2.6), Paint()..color = const Color(0xFF5A6E6A))
      ..drawRect(Rect.fromLTRB(m + 12, -10, m + 13.6, 2.6), Paint()..color = const Color(0xFF5A6E6A))
      ..drawRect(Rect.fromLTRB(m + 2, -12.2, m + 10, -11.6), Paint()..color = _papier);
    return Offset(m - 2.4, -19);
  }

  Offset _dusche(Canvas c, Buehne b, double m, double t, bool schmal) {
    // Ein geschlossener Vorhang. Dahinter wird gedacht und gesummt.
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF9CC9CE));
    for (var i = 0; i < b.breit / 6 + 1; i++) {
      c.drawLine(Offset(i * 6.0, -b.hoch - 1), Offset(i * 6.0, 1), strich(const Color(0x66FFFFFF), 0.4));
    }
    for (var i = 0; i < b.hoch / 6 + 1; i++) {
      c.drawLine(Offset(-1, -i * 6.0), Offset(b.breit + 1, -i * 6.0), strich(const Color(0x66FFFFFF), 0.4));
    }
    verlauf(c, Rect.fromLTRB(-1, 1, b.breit + 1, b.tief + 1), const [Color(0xFF6E8E96), Color(0xFF2A3A44), Color(0xFF12161C)], const [0, 0.5, 1]);
    final l = m - 17, r = m + 15;
    c
      ..drawRect(Rect.fromLTRB(l - 3, -47, r + 3, -46), Paint()..color = const Color(0xFFB9BEC8))
      ..drawRRect(RRect.fromLTRBR(l - 2, -1.4, r + 2, 3, const Radius.circular(1.4)), Paint()..color = Colors.white);
    for (var i = 0; i < 8; i++) {
      final x0 = l + (r - l) * i / 8, x1 = l + (r - l) * (i + 1) / 8, w = 0.5 * math.sin(t * 1.6 + i);
      c
        ..drawPath(Path()..moveTo(x0, -45)..lineTo(x1, -45)..lineTo(x1 + w, -0.6)..quadraticBezierTo((x0 + x1) / 2 + w, 1, x0 + w, -0.6)..close(), Paint()..color = i.isEven ? const Color(0xFFF2C230) : const Color(0xFFE3B026))
        ..drawCircle(Offset((x0 + x1) / 2, -46.4), 0.9, strich(const Color(0xFF8C98A2), 0.4));
    }
    // Enten auf dem Vorhang. Eine schwimmt gegen die anderen.
    for (var i = 0; i < 6; i++) {
      final o = Offset(l + 5 + (i % 3) * 10.6, -34.0 + (i ~/ 3) * 18), s = i == 4 ? -1.0 : 1.0;
      c
        ..drawOval(Rect.fromCenter(center: o, width: 4.4, height: 2.6), Paint()..color = _papier)
        ..drawCircle(o + Offset(1.6 * s, -1.8), 1.2, Paint()..color = _papier)
        ..drawLine(o + Offset(2.6 * s, -1.7), o + Offset(3.6 * s, -1.5), strich(const Color(0xFFD2482F), 0.7));
    }
    for (var i = 0; i < 10; i++) {
      final v = (t * 0.16 + wuerfel(i)) % 1;
      c.drawCircle(Offset(l + (r - l) * wuerfel(i + 30) + 3 * math.sin(v * 5 + i), -44 - 20 * v), 2 + 4 * v, Paint()..color = Colors.white.withValues(alpha: 0.4 * (1 - v)));
    }
    // Davor warten die Hausschuhe und das Handtuch.
    for (final x in [r + 6.0, r + 10.4]) {
      c.drawRRect(RRect.fromLTRBR(x - 1.8, 1.8, x + 1.8, 4, const Radius.circular(1.1)), Paint()..color = const Color(0xFFC8782E));
    }
    c.drawRRect(RRect.fromLTRBR(r + 4.6, -30, r + 11.4, -14, const Radius.circular(0.8)), Paint()..color = const Color(0xFF3D6FB4));
    c.drawRect(Rect.fromLTRB(r + 3.6, -30.8, r + 12.4, -29.6), Paint()..color = const Color(0xFFB9BEC8));
    return Offset(m - 4, -38);
  }

  Offset _zaehneputzen(Canvas c, Buehne b, double m, double t, bool schmal, double seit) {
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFFE6D9C2));
    c.drawRect(Rect.fromLTRB(-1, -20, b.breit + 1, 1), Paint()..color = const Color(0xFF7FB0B4));
    for (var i = 0; i < b.breit / 5 + 1; i++) {
      c.drawLine(Offset(i * 5.0, -20), Offset(i * 5.0, 1), strich(const Color(0x59FFFFFF), 0.4));
    }
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(-1, -i * 5.0), Offset(b.breit + 1, -i * 5.0), strich(const Color(0x59FFFFFF), 0.4));
    }
    verlauf(c, Rect.fromLTRB(-1, 1, b.breit + 1, b.tief + 1), const [Color(0xFF8A7A6A), Color(0xFF3A302E), Color(0xFF17131A)], const [0, 0.5, 1]);
    final hat = seit > 1.5, x = m - 7;
    // Der Spiegel weiß es einen Augenblick früher.
    final r = Rect.fromLTWH(m + 1, -40, 15, 20);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.inflate(1.2), const Radius.circular(2)), Paint()..color = const Color(0xFFD7AE5C))
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.4)))
      ..drawRect(r, Paint()..color = const Color(0xFFC3DCE4))
      ..drawPath(Path()..moveTo(r.left, r.bottom - 5)..lineTo(r.right - 4, r.top)..lineTo(r.right, r.top)..lineTo(r.left, r.bottom)..close(), Paint()..color = const Color(0x40FFFFFF));
    final q = Offset(r.center.dx, r.bottom - 6 + 0.3 * math.sin(t * (hat ? 2 : 14)));
    c
      ..drawRRect(RRect.fromLTRBR(q.dx - 5, q.dy + 3.4, q.dx + 5, q.dy + 12, const Radius.circular(3)), Paint()..color = const Color(0xFFC8782E))
      ..drawCircle(q + const Offset(0, -0.8), 4.4, Paint()..color = const Color(0xFF5E3C23))
      ..drawCircle(q, 4, Paint()..color = _haut)
      ..drawCircle(q + const Offset(-1.5, -0.4), hat ? 0.95 : 0.5, Paint()..color = const Color(0xFF17131A))
      ..drawCircle(q + const Offset(1.5, -0.4), hat ? 0.95 : 0.5, Paint()..color = const Color(0xFF17131A))
      ..drawOval(Rect.fromCenter(center: q + const Offset(0, 2), width: 3.2, height: hat ? 1.8 : 1.4), Paint()..color = Colors.white)
      ..drawLine(q + const Offset(0.8, 2), q + const Offset(5.4, 2.6), strich(const Color(0xFFD2482F), 0.7))
      ..restore();
    // Waschbecken, Becher, Schaum.
    c
      ..drawPath(Path()..moveTo(m + 1, -13)..lineTo(m + 17, -13)..quadraticBezierTo(m + 16, -7, m + 11, -6.4)..lineTo(m + 7, -6.4)..quadraticBezierTo(m + 2, -7, m + 1, -13)..close(), Paint()..color = Colors.white)
      ..drawRect(Rect.fromLTRB(m + 7.6, -6.4, m + 10.4, 1.4), Paint()..color = const Color(0xFFE6EAEE))
      ..drawPath(Path()..moveTo(m + 14, -13)..lineTo(m + 14, -16)..lineTo(m + 11, -16), strich(const Color(0xFF8C98A2), 0.9))
      ..drawRect(Rect.fromLTRB(m + 2, -16, m + 4.4, -13), Paint()..color = const Color(0xFF3D6FB4));
    final putzt = hat ? 0.0 : 0.7 * math.sin(t * 14);
    _milo.male(c, Offset(x, 2), zeit: t, nickt: hat ? -0.12 : 0.05, hand: Offset(4 + putzt, -21.6), andere: hat ? const Offset(5.4, -24) : const Offset(4, -13), inDerHand: (c) => c
      ..drawLine(const Offset(-2, 0), const Offset(2.4, 0), strich(const Color(0xFFD2482F), 0.6))
      ..drawCircle(const Offset(-2, 0.1), 0.8, Paint()..color = Colors.white));
    return Offset(x + 1, -23.4);
  }

  // ------------------------------------------------------------------ Er sagt niemandem, welches

  void _postkarte(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, m = b.breit * 0.5;
    // Milos Schreibtisch am Abend, von oben, mit Lampenlicht.
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF6A4634));
    for (var i = 0; i < 10; i++) {
      final y = -b.hoch + i * 9.0;
      c.drawPath(Path()..moveTo(-1, y)..quadraticBezierTo(m, y + 2 * math.sin(i * 2.4), b.breit + 1, y + 1), strich(const Color(0x33201008), 0.6));
    }
    final o = Offset(m, schmal ? -b.hoch * 0.52 : -b.hoch * 0.5), w = schmal ? 26.0 : 34.0, h = w * 0.64;
    schein(c, o + const Offset(-8, -8), w * 1.9, const Color(0xFFFFE0A0), 0.4);
    // Was sonst auf seinem Tisch liegt: ein Fahrplan, eine Banane, ein Stift ohne Kappe.
    if (!schmal) {
      c
        ..save()
        ..translate(m - 56, -20)
        ..rotate(-0.2)
        ..drawRect(const Rect.fromLTRB(-11, -14, 11, 14), Paint()..color = const Color(0xFFE9DCC0));
      for (var i = 0; i < 8; i++) {
        c.drawLine(Offset(-8, -8 + i * 2.6), Offset(8, -8 + i * 2.6), strich(const Color(0x803A3640), 0.4));
      }
      schreibe(c, 'Hamburg', const Offset(0, -11), gross: 3, farbe: const Color(0xFF3A3640), stil: _titel);
      c
        ..restore()
        ..drawArc(Rect.fromCenter(center: Offset(m + 56, -34), width: 18, height: 18), 0.4, 2.2, false, strich(const Color(0xFFF0C93A), 3.6))
        ..drawLine(Offset(m + 48, -8), Offset(m + 64, -13), strich(const Color(0xFF3D6FB4), 1.3));
    }
    // Die Karte dreht sich. Der Daumen dreht sich mit.
    final v = n == 0 ? 1.0 : Curves.easeInOut.transform((a.seit / 0.6).clamp(0.0, 1.0)), winkel = (n == 0 ? 0.0 : n - 1 + v) * math.pi, vorn = math.cos(winkel) > 0, sx = math.max(0.04, math.cos(winkel).abs());
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.03 + 0.01 * math.sin(t))
      ..scale(sx, 1 + 0.06 * (1 - sx))
      ..drawRect(Rect.fromLTRB(-w + 1, -h + 1.4, w + 1, h + 1.4), Paint()..color = const Color(0x4D000000))
      ..drawRect(Rect.fromLTRB(-w, -h, w, h), Paint()..color = _papier);
    vorn ? _vorderseite(c, w - 1.8, h - 1.8, t) : _rueckseite(c, w, h);
    // Milos Hand. Auf der Rückseite liegt der Daumen immer genau da.
    if (vorn) {
      _griff(c, Offset(w - 1, h * 0.5), 1);
    } else {
      _griff(c, Offset(-w * 0.12, h * 0.46), 1.5 + 0.12 * math.sin(t * 3), breit: true);
    }
    c.restore();
  }

  /// Milos Hand am Kartenrand: Ärmel von rechts unten, der Daumen liegt in [o].
  static void _griff(Canvas c, Offset o, double g, {bool breit = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(9, 5)..lineTo(34, 24)..lineTo(24, 36)..lineTo(3, 14)..close(), Paint()..color = const Color(0xFFC8782E))
      ..drawPath(Path()..moveTo(7.4, 3.4)..lineTo(12.4, 7.6)..lineTo(5.4, 16.6)..lineTo(1, 12)..close(), Paint()..color = const Color(0xFFA8602A))
      ..drawOval(const Rect.fromLTRB(-3, 0.4, 9, 13), Paint()..color = _haut)
      ..save()
      ..rotate(-0.24)
      ..drawRRect(RRect.fromLTRBR(-7.4, -2.6, 6, 3.4, const Radius.circular(3)), Paint()..color = _haut)
      ..drawRRect(RRect.fromLTRBR(-7, -1.6, -3.6, 2.2, const Radius.circular(1.6)), Paint()..color = const Color(0xFFF7E0CC))
      ..restore();
    if (breit) {
      for (var i = 0; i < 3; i++) {
        c.drawRRect(RRect.fromLTRBR(-5.4 + i * 0.6, 3 + i * 2.8, 4, 5.8 + i * 2.8, const Radius.circular(1.4)), Paint()..color = mische(_haut, const Color(0xFFC98A6A), 0.12 * (i + 1)));
      }
    }
    c.restore();
  }

  /// Vorn die Brückenstraße im Schnee, und oben euer Fenster, als einziges hell.
  void _vorderseite(Canvas c, double w, double h, double t) {
    final r = Rect.fromLTRB(-w, -h, w, h);
    c
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF2B3568), Color(0xFF8A6A92), Color(0xFFE9B08A)], const [0, 0.6, 1]);
    const farben = [Color(0xFFC98A6A), Color(0xFFB9A98C), Color(0xFF9A6E7A), Color(0xFFC9A86A), Color(0xFF8A94A0)];
    for (var i = 0; i < 5; i++) {
      final l = -w + i * w * 0.42 - 2, br = w * 0.42, oben = -h * (0.2 + 0.24 * wuerfel(i + 3));
      c
        ..drawRect(Rect.fromLTRB(l, oben, l + br, h * 0.7), Paint()..color = farben[i])
        ..drawPath(Path()..moveTo(l - 0.6, oben)..lineTo(l + br / 2, oben - h * 0.34)..lineTo(l + br + 0.6, oben)..close(), Paint()..color = const Color(0xFFEAF0F8));
      for (var j = 0; j < 4; j++) {
        final q = Rect.fromLTWH(l + br * (0.2 + 0.38 * (j % 2)), oben + 2.4 + (j ~/ 2) * h * 0.3, br * 0.24, h * 0.18), eures = i == 2 && j == 1;
        if (eures) schein(c, q.center, 9, const Color(0xFFFFE09A), 0.9);
        c
          ..drawRect(q, Paint()..color = eures ? const Color(0xFFFFE9A8) : const Color(0xFF4A4A66))
          ..drawLine(q.topCenter, q.bottomCenter, strich(const Color(0xFFF7F0DF), 0.3));
      }
    }
    c.drawPath(Path()..moveTo(-w, h * 0.66)..quadraticBezierTo(0, h * 0.54, w, h * 0.7)..lineTo(w, h)..lineTo(-w, h)..close(), Paint()..color = const Color(0xFFE2EAF5));
    for (var i = 0; i < 40; i++) {
      c.drawCircle(Offset(-w + 2 * w * wuerfel(i + 9), -h + 2 * h * wuerfel(i + 70)), 0.35, Paint()..color = const Color(0xE6FFFFFF));
    }
    schreibe(c, l.ankunft_g24_gruss, Offset(-w * 0.2, h * 0.83), gross: w * 0.13, farbe: const Color(0xFFB4513A), stil: _hand, breite: w * 1.6);
    c.restore();
  }

  /// Hinten: eine Marke, eine Adresse, die man nicht lesen kann, und links dieses eine Wort. Unter dem Daumen.
  static void _rueckseite(Canvas c, double w, double h) {
    c.drawLine(Offset(w * 0.12, -h + 4), Offset(w * 0.12, h - 4), strich(const Color(0xFFC9B88E), 0.5));
    final r = Rect.fromLTWH(w - 11, -h + 3, 8, 9.4);
    c
      ..drawRect(r, Paint()..color = const Color(0xFFD2482F))
      ..drawRect(r, strich(Colors.white, 0.9))
      ..drawCircle(r.center, 2.2, Paint()..color = const Color(0xFFF2D9A0));
    for (var i = 0; i < 4; i++) {
      final y = -h * 0.06 + i * h * 0.24, p = Path()..moveTo(w * 0.22, y - 0.6);
      c.drawLine(Offset(w * 0.2, y + 1), Offset(w - 4, y + 1), strich(const Color(0xFFD9CBA6), 0.3));
      for (var k = 0; k < 6 - i; k++) {
        p.quadraticBezierTo(w * 0.22 + k * w * 0.11 + 1, y - 0.6 + (k.isEven ? -1.8 : 1.4), w * 0.22 + (k + 1) * w * 0.11, y - 0.6);
      }
      c.drawPath(p, strich(_tinte, 0.5));
    }
  }

  // ------------------------------------------------------------------ Achtundzwanzig Kinder, ein Lehrer, viele Rucksäcke

  static void _ranzen(Canvas c, Offset o, Color f, double w, [double g = 1]) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(g)
      ..drawRRect(RRect.fromLTRBR(-3, -5.4, 3, 0, const Radius.circular(1.7)), Paint()..color = f)
      ..drawRRect(RRect.fromLTRBR(-2.2, -2.6, 2.2, -0.4, const Radius.circular(0.8)), Paint()..color = mische(f, Colors.black, 0.2))
      ..drawArc(const Rect.fromLTRB(-1, -6.6, 1, -4.6), math.pi, math.pi, false, strich(mische(f, Colors.black, 0.35), 0.5))
      ..restore();
  }

  /// Walter unter einem Berg von Rucksäcken. [zahl] davon liegen schon oben.
  static void _walterBerg(Canvas c, Offset o, double t, int zahl, {bool links = false, double weg = 0, double tempo = 0}) {
    final kippt = 0.03 * math.sin(t * 1.7) + (tempo > 0 ? 0.03 * math.sin(weg) : 0), knie = math.min(1.0, zahl / 28) * 0.1;
    Leute.walter.male(c, o, zeit: t, links: links, weg: weg, tempo: tempo, beugt: knie, nickt: -0.05, hand: const Offset(5, -17.6), andere: const Offset(4, -17), hutDafuer: (c) => schirmmuetze(c, const Color(0xFF2E4A78)));
    c
      ..save()
      ..translate(o.dx + (links ? -6.4 : 6.4), o.dy - 16.4)
      ..rotate(kippt);
    for (var i = 0; i < zahl; i++) {
      final reihe = i ~/ 3, j = i % 3;
      _ranzen(c, Offset(-4.6 + j * 4.6 + (reihe.isOdd ? 1.4 : 0) + kippt * reihe * 8, -reihe * 3.7), _bunt[(i * 3 + reihe) % 7], 0.18 * (wuerfel(i) - 0.5) * 2, 0.92);
    }
    c.restore();
  }

  void _bahnsteig(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, m = b.breit * 0.5, f = a.fertigHer(_klasse), drin = (u * 28).floor().clamp(0, 28);
    verlauf(c, Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, 1), const [Color(0xFF6E7EA4), Color(0xFFB9BCCB), Color(0xFFE9D9C6)]);
    final tx = schmal ? m - 5 : m + 8;
    Bahn.wagen(c, tx - 46, tuer: 1 - sanft(f, 1.4, 1.9), farbe: const Color(0xFF9A3B34), drin: (c, i, r) {
      // Wer schon drin ist, winkt.
      for (var k = 0; k < math.min(3, (drin - i * 2) ~/ 3); k++) {
        final o = Offset(r.left + 2.6 + k * 3.7, r.bottom - 2.4 + 0.5 * math.sin(t * 4 + k + i)), wer = (i * 3 + k) % 7;
        c
          ..drawRRect(RRect.fromLTRBR(o.dx - 1.9, o.dy + 1.4, o.dx + 1.9, o.dy + 8, const Radius.circular(1.4)), Paint()..color = _bunt[wer])
          ..drawCircle(o, 1.8, Paint()..color = const [Color(0xFFB67C55), Color(0xFFF4D3B8), Color(0xFFF1CDB2), Color(0xFFF3CFB4), Color(0xFFC9946E), Color(0xFFEFC8A8), Color(0xFF8A5A3C)][wer])
          ..drawArc(Rect.fromCircle(center: o + const Offset(0, -0.3), radius: 1.9), math.pi, math.pi, false, strich(const [Color(0xFF17110F), Color(0xFFD9A63F), Color(0xFF3C9A5F), Color(0xFFC0562B), Color(0xFF1E1716), Color(0xFF17110F), Color(0xFF17110F)][wer], 1));
      }
    });
    if (!schmal) {
      Bahn.wagen(c, tx - 46 - 95, farbe: const Color(0xFF9A3B34));
      Bahn.wagen(c, tx - 46 + 95, farbe: const Color(0xFF9A3B34));
    }
    Bahn.bahnsteig(c, b, 10, stein: const Color(0xFFC3C6CE));
    // Die Schlange, eine Farbe nach der anderen.
    for (var i = 27; i >= 0; i--) {
      final x = tx - (i + 1 - u * 28) * 6.6;
      if (x < -8 || x >= tx - 0.4) continue;
      final rein = sanft(x, tx - 5, tx);
      c
        ..save()
        ..translate(x, 2.6 - 4 * rein)
        ..scale(1 - 0.1 * rein);
      _kinder[(i * 3) % 7].male(c, Offset.zero, zeit: t + i, weg: x * 1.5, tempo: a.tempo * 0.8, licht: 1, nickt: 0.08 * math.sin(t * 2 + i * 2));
      c.restore();
    }
    // Herr Kessler hakt Farben ab.
    final kx = tx + (schmal ? 11.5 : 13);
    _kessler.male(c, Offset(kx, 3), zeit: t, links: true, nickt: 0.14 + 0.05 * math.sin(u * 28 * math.pi * 2) * a.tempo, hand: Offset(5 + 0.6 * math.sin(u * 56 * math.pi) * a.tempo, -18.6), andere: const Offset(6, -16), inDerAnderen: (c) {
      c
        ..drawRect(const Rect.fromLTRB(-2, -4.6, 3.4, 2.6), Paint()..color = const Color(0xFF8A5A40))
        ..drawRect(const Rect.fromLTRB(-1.4, -4, 2.8, 2), Paint()..color = _papier);
      for (var i = 0; i < math.min(28, drin); i++) {
        c.drawRect(Rect.fromLTWH(-1.1 + (i % 7) * 0.54, -3.4 + (i ~/ 7) * 1.3, 0.44, 0.9), Paint()..color = _bunt[(i * 3) % 7]);
      }
    });
    // Und Walter stellt zu. Heute: Rucksäcke.
    _walterBerg(c, Offset(schmal ? tx + 27 : tx + 34, 3.4), t, drin, links: true);
    schnee(c, b, t, flocken: 60, wind: 3, tempo: 6);
    Bahn.bahndach(c, b, schmal ? 22 : 6, hoch: 55);
    if (drin > 0) blase(c, Offset(kx - 2, -30), '$drin', 1, gross: 6 + 1.4 * stoss((u * 28) % 1, 0.6) * a.tempo, links: true);
  }

  // ------------------------------------------------------------------ Bisher fehlt noch keiner

  void _imZug(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, m = b.breit * 0.5, f = a.fertigHer(_zaehlen), her = a.her(_zaehlen);
    double seit(int k) => n < k ? 0 : (n == k ? sanft(a.seit, 0, 0.4) : 1);
    Bahn.abteil(c, b, m, t, (c, r) => Bahn.land(c, r, t * 14, himmel: const [Color(0xFF7C8AA8), Color(0xFFB9BCCB), Color(0xFFE6DDD6)], gras: const Color(0xFFE3EAF3), laub: const Color(0xFF8FA0B4), kuehe: false), holz: const Color(0xFF8A3B34));
    final ruck = 0.25 * math.sin(t * 11) * math.sin(t * 1.9);
    c
      ..save()
      ..translate(0, ruck);
    // Oben im Gepäcknetz liegt Oskar zwischen zwei Koffern und isst.
    final nx = schmal ? m + 12 : m + 27, hoch = seit(2);
    c.drawRRect(RRect.fromLTRBR(nx - 17, -53, nx - 6, -46.4, const Radius.circular(1)), Paint()..color = const Color(0xFF6A4634));
    if (hoch > 0) {
      final o = Offset(nx, -48.6 - 1.6 * hoch);
      c
        ..drawRRect(RRect.fromLTRBR(o.dx - 1, o.dy - 0.6, o.dx + 12, o.dy + 4, const Radius.circular(2)), Paint()..color = _bunt[3])
        ..drawCircle(o, 2.5, Paint()..color = const Color(0xFFF3CFB4))
        ..drawArc(Rect.fromCircle(center: o + const Offset(0.3, -0.3), radius: 2.6), math.pi * 0.9, math.pi * 1.2, false, strich(const Color(0xFFC0562B), 1.3))
        ..drawCircle(o + const Offset(-1.1, 0), 0.4, Paint()..color = const Color(0xFF17131A))
        ..drawRRect(RRect.fromLTRBR(o.dx - 5.6, o.dy + 0.6, o.dx - 2.6, o.dy + 2.4, const Radius.circular(0.6)), Paint()..color = const Color(0xFFD9A860));
    }
    c.drawRRect(RRect.fromLTRBR(nx - 3, -51 + 1.6 * hoch, nx + 13, -46.4, const Radius.circular(1.4)), Paint()..color = hoch > 0 ? const Color(0x003D6FB4) : const Color(0xFF5E7A68));
    c.drawRRect(RRect.fromLTRBR(nx + 13.6, -54, nx + 23, -46.4, const Radius.circular(1)), Paint()..color = const Color(0xFF9A5A34));
    c.drawLine(Offset(nx - 20, -46.4), Offset(nx + 26, -46.4), strich(const Color(0xFFD7AE5C), 0.7));
    // Die Bänke, auf denen alle sitzen, die sitzen.
    final bx = schmal ? m - 13 : m - 50;
    for (var i = 0; i < (schmal ? 1 : 4); i++) {
      final x = bx + i * 27.0;
      Bahn.bank(c, x + (i.isEven ? 0 : 15), links: i.isEven, farbe: const Color(0xFF3B5E7E));
      final wer = [0, 4, 5, 6][i];
      _kinder[wer].sitze(c, Offset(x + (i.isEven ? 4 : 11), 0.8), zeit: t, links: i.isOdd, sitz: 6.6, wippt: 1, nickt: 0.05 * math.sin(t * 1.4 + i), hand: Offset(5, -14 - (i == 0 ? 0 : 1)));
    }
    // Hinter dem Vorhang steckt Bo. Grüne Mütze, grüne Jacke, grüner Vorhang. Fast hätte es gereicht.
    final bo = seit(1), gx = schmal ? 1.0 : m - 72, breit = 14.0 - 8.6 * bo;
    if (bo > 0) _kinder[2].male(c, Offset(gx + 9, 1.4), zeit: t, nickt: 0.1, hand: const Offset(5, -13));
    final wellen = Path()..moveTo(gx, -44)..lineTo(gx + breit, -44)..lineTo(gx + breit + 0.4 * math.sin(t * 2), 0);
    for (var i = 0; i < 4; i++) {
      wellen.quadraticBezierTo(gx + breit * (1 - (i + 0.5) / 4), 1.6, gx + breit * (1 - (i + 1) / 4), 0);
    }
    c.drawPath(wellen..close(), Paint()..color = const Color(0xFF3C9A5F));
    for (var i = 1; i < 5; i++) {
      c.drawLine(Offset(gx + breit * i / 5, -44), Offset(gx + breit * i / 5 + 0.3 * math.sin(t * 2 + i), 0.4), strich(i.isEven ? const Color(0x40103020) : const Color(0x33FFFFFF), 0.7));
    }
    c.drawLine(Offset(gx - 1, -44.4), Offset(gx + 15, -44.4), strich(const Color(0xFFD7AE5C), 0.9));
    // Man sieht zwei Schuhe. Auch die sind grün.
    if (bo < 1) {
      for (final x in const [6.4, 9.6]) {
        c.drawRRect(RRect.fromLTRBR(gx + x, 0.4, gx + x + 3, 2, const Radius.circular(0.7)), Paint()..color = const Color(0xFF2F7A4A));
      }
    }
    // Walter und sein Berg. Der Berg kichert.
    final wx = schmal ? m + 15 : m + 60, carla = seit(3);
    _walterBerg(c, Offset(wx, 3), t, 24);
    if (carla > 0) {
      final o = Offset(wx + 12.6 + 1.6 * carla, -27.6);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.1 * math.sin(t * 4))
        ..drawCircle(Offset.zero, 2.6, Paint()..color = const Color(0xFFF4D3B8))
        ..drawArc(Rect.fromCircle(center: const Offset(-0.2, -0.3), radius: 2.7), math.pi * 0.9, math.pi * 1.1, false, strich(const Color(0xFFD9A63F), 1.4))
        ..drawLine(const Offset(-2.4, 0.6), const Offset(-3.4, 4.4), strich(const Color(0xFFD9A63F), 1))
        ..drawLine(const Offset(2.2, 0.8), const Offset(3, 4.6), strich(const Color(0xFFD9A63F), 1))
        ..drawCircle(const Offset(0.9, 0), 0.4, Paint()..color = const Color(0xFF17131A))
        ..drawArc(const Rect.fromLTRB(-0.2, 0.2, 2, 1.8), 0.2, 2.2, false, strich(const Color(0xFF7A2430), 0.4))
        ..restore();
    }
    // Du gehst durch und zeigst.
    final ziele = [schmal ? m + 5 : m - 24, schmal ? m - 8 : m - 46, schmal ? m + 6 : m + 18, schmal ? m + 5 : m + 44], vonX = ziele[n == 0 ? 0 : n - 1], x = vonX + (ziele[n] - vonX) * (n == 0 ? 1 : sanft(a.seit, 0, 0.5)), nachLinks = n == 1;
    c
      ..save()
      ..translate(x, 3.6)
      ..scale(nachLinks ? -1 : 1, 1);
    _du.male(c, weg: x, tempo: n > 0 && a.seit < 0.5 ? 0.9 : 0, licht: 1, zeit: t, nickt: n == 2 ? -0.26 : 0, hand: n == 0 ? null : (n == 2 ? const Offset(5.4, -28) : const Offset(9, -20)));
    c
      ..restore()
      ..restore();
    // Wie viele es gerade sind.
    final zahl = 25 + n;
    if (her > 1) blase(c, Offset(x + (nachLinks ? 6 : 1), nachLinks ? -27 : -30), '$zahl', n == 0 ? sanft(her, 1, 1.3) : 1, gross: 5.4 + 1.6 * stoss(n == 0 ? 9 : a.seit - 0.3, 0.5), links: n == 3);
    // Frau Yildiz liegt mit Fieber im Bett und behält recht.
    final r = schmal ? 12.0 : 15.0, o = Offset(schmal ? 14 : 24, -b.hoch + r + 3), z = _zitate(_zaehlen).firstOrNull;
    c
      ..drawCircle(o, r + 1, Paint()..color = _papier)
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)))
      ..drawRect(Rect.fromCircle(center: o, radius: r), Paint()..color = const Color(0xFF8A7AA8))
      ..drawRRect(RRect.fromLTRBR(o.dx - 16, o.dy - 6, o.dx - 4, o.dy + 8, const Radius.circular(3)), Paint()..color = _papier)
      ..save()
      ..translate(o.dx - 5, o.dy + 21)
      ..scale(schmal ? 0.9 : 1);
    _yildiz.male(c, Offset.zero, zeit: t, nickt: -0.1, hand: const Offset(4.4, -21), inDerHand: (c) => c
      ..drawLine(const Offset(-2.4, 0.4), const Offset(1.6, 0), strich(Colors.white, 0.8))
      ..drawLine(const Offset(-2.4, 0.4), const Offset(-0.4, 0.2), strich(const Color(0xFFD2482F), 0.4)));
    c
      ..restore()
      ..drawPath(Path()..moveTo(o.dx - 18, o.dy + 6)..quadraticBezierTo(o.dx - 2, o.dy + 1.4, o.dx + 18, o.dy + 8)..lineTo(o.dx + 18, o.dy + 18)..lineTo(o.dx - 18, o.dy + 18)..close(), Paint()..color = const Color(0xFFD9695A));
    for (var i = 0; i < 5; i++) {
      c.drawCircle(Offset(o.dx - 10 + i * 5.4, o.dy + 8.6 + (i % 2) * 2), 1, Paint()..color = _papier);
    }
    c
      ..restore()
      ..drawCircle(o, r + 0.4, strich(_papier, 1.2));
    if (z != null) blase(c, Offset(o.dx + (schmal ? 3 : 8), o.dy + (schmal ? 5 : -1)), z.replaceFirst(' findet', '\nfindet'), sanft(her, 0.3, 0.6) * (n == 0 ? 1 : 1 - sanft(n == 1 ? a.seit : 9, 0, 0.3) + (schmal ? 0 : sanft(f, 0.8, 1.1))), gross: schmal ? 2.6 : 3, drunter: schmal);
  }

  // ------------------------------------------------------------------ Die längste Nacht des Jahres

  static void _kran(Canvas c, Offset o, double g, double t) {
    final p = strich(const Color(0xFF1A2244), 1.1 * g);
    c
      ..drawLine(o, o + Offset(3 * g, -24 * g), p)
      ..drawLine(o + Offset(9 * g, 0), o + Offset(6 * g, -24 * g), p)
      ..drawLine(o + Offset(-10 * g, -24 * g), o + Offset(20 * g, -24 * g), p)
      ..drawLine(o + Offset(4.5 * g, -31 * g), o + Offset(-10 * g, -24 * g), strich(const Color(0xFF1A2244), 0.5 * g))
      ..drawLine(o + Offset(4.5 * g, -31 * g), o + Offset(20 * g, -24 * g), strich(const Color(0xFF1A2244), 0.5 * g))
      ..drawLine(o + Offset(4.5 * g, -24 * g), o + Offset(4.5 * g, -31 * g), p)
      ..drawCircle(o + Offset(4.5 * g, -31.6 * g), 0.8 * g, Paint()..color = const Color(0xFFFF7A5A).withValues(alpha: 0.5 + 0.5 * math.sin(t * 2.2 + o.dx)))
      ..drawCircle(o + Offset(-9 * g, -23 * g), 0.5 * g, Paint()..color = const Color(0xFFFFE09A));
  }

  void _landungsbruecken(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, m = b.breit * 0.5, f = a.fertigHer(_bruecken), weg = 74 * u + (f > 0 ? 3 * f : 0.0);
    verlauf(c, Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, 2), const [Color(0xFF0B1028), Color(0xFF1E2852), Color(0xFF54547E)], const [0, 0.6, 1]);
    // Drüben die Kräne. Sie arbeiten auch in der längsten Nacht.
    for (var i = 0; i < 5; i++) {
      _kran(c, Offset(-10 + i * 42 - weg * 0.16, -13), 0.9 + 0.3 * wuerfel(i), t);
    }
    c.drawRect(Rect.fromLTRB(-1, -14, b.breit + 1, -10), Paint()..color = const Color(0xFF141B38));
    for (var i = 0; i < 40; i++) {
      final x = (i * 7.3 - weg * 0.16) % (b.breit + 20) - 10;
      c.drawCircle(Offset(x, -11.4 - 2 * wuerfel(i)), 0.35, Paint()..color = i % 5 == 0 ? const Color(0xFFFF9A6A) : const Color(0xFFFFE09A));
    }
    Jahr.wasser(c, b, -11, t, oben: const Color(0xFF2B3462), unten: const Color(0xFF101734));
    for (var i = 0; i < 24; i++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset((i * 11.7 - weg * 0.2) % (b.breit + 20) - 10 + math.sin(t * 2 + i), -9.6 + 6 * wuerfel(i + 3)), width: 2.4 + 1.6 * math.sin(t * 3 + i).abs(), height: 0.5), const Radius.circular(0.3)), Paint()..color = const Color(0x80FFD98A));
    }
    // Ein Schiff zieht vorbei, größer als alles andere und sehr langsam.
    final s = (schmal ? 66.0 : 150.0) - t * 1.1 - weg * 0.3;
    c
      ..drawPath(Path()..moveTo(s - 38, -17)..lineTo(s + 50, -17)..lineTo(s + 47, -8)..lineTo(s - 30, -8)..close(), Paint()..color = const Color(0xFF2A3050))
      ..drawRect(Rect.fromLTRB(s - 34, -9.6, s + 47.4, -8), Paint()..color = const Color(0xFF7A3038))
      ..drawRect(Rect.fromLTRB(s + 28, -30, s + 44, -17), Paint()..color = const Color(0xFFB9BCCB));
    for (var i = 0; i < 12; i++) {
      c.drawRect(Rect.fromLTWH(s - 24 + (i % 6) * 8.2, -21.4 - (i ~/ 6) * 4.2, 7.8, 4), Paint()..color = _bunt[(i * 2) % 7].withValues(alpha: 0.75));
    }
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTWH(s + 30 + (i % 3) * 4.4, -28 + (i ~/ 3) * 4.6, 2.6, 2), Paint()..color = const Color(0xFFFFE09A));
    }
    // Das lange Haus mit den Bögen, den grünen Kuppeln und dem Turm, der gerade sechs schlägt.
    final hx = (schmal ? -34.0 : -22.0) - weg * 0.55;
    void kuppel(double x, double g) => c
      ..drawRect(Rect.fromLTRB(x - 5 * g, -40, x + 5 * g, -30), Paint()..color = const Color(0xFFA8947A))
      ..drawPath(Path()..moveTo(x - 6 * g, -40)..quadraticBezierTo(x - 5.4 * g, -40 - 8 * g, x, -40 - 9 * g)..quadraticBezierTo(x + 5.4 * g, -40 - 8 * g, x + 6 * g, -40)..close(), Paint()..color = const Color(0xFF5E9A86))
      ..drawPath(Path()..moveTo(x - 4.4 * g, -40 - 5 * g)..quadraticBezierTo(x - 2 * g, -40 - 8.6 * g, x, -40 - 9.4 * g)..quadraticBezierTo(x + 2 * g, -40 - 8.6 * g, x + 4.4 * g, -40 - 5 * g)..quadraticBezierTo(x, -40 - 6.4 * g, x - 4.4 * g, -40 - 5 * g)..close(), Paint()..color = const Color(0xFFE6EDF6))
      ..drawLine(Offset(x, -40 - 9 * g), Offset(x, -40 - 13 * g), strich(const Color(0xFF5E9A86), 0.7));
    c
      ..drawRect(Rect.fromLTRB(hx, -30, hx + 176, 2), Paint()..color = const Color(0xFF9A8870))
      ..drawRect(Rect.fromLTRB(hx - 1, -31.6, hx + 177, -30), Paint()..color = const Color(0xFFE6EDF6));
    for (var i = 0; i < 16; i++) {
      final x = hx + 4 + i * 10.8, an = sanft(weg * 0.62 + b.breit * 0.5 - (x + weg * 0.55 - 40), -6, 6);
      c
        ..drawRRect(RRect.fromLTRBAndCorners(x, -17, x + 7.4, 1, topLeft: const Radius.circular(3.7), topRight: const Radius.circular(3.7)), Paint()..color = mische(const Color(0xFF3A3448), const Color(0xFFFFCF86), 0.25 + 0.75 * an))
        ..drawRect(Rect.fromLTRB(x + 1.4, -27, x + 6, -20.6), Paint()..color = mische(const Color(0xFF3A3448), const Color(0xFFFFE09A), i % 3 == 1 ? 0.1 : an));
      if (an > 0) schein(c, Offset(x + 3.7, -8), 9, const Color(0xFFFFD489), 0.25 * an);
    }
    kuppel(hx + 24, 1);
    kuppel(hx + 78, 1.3);
    final px = hx + (schmal ? 112 : 128);
    c
      ..drawRect(Rect.fromLTRB(px - 7, -58, px + 7, 2), Paint()..color = const Color(0xFFA8947A))
      ..drawRect(Rect.fromLTRB(px - 8, -60, px + 8, -58), Paint()..color = const Color(0xFFE6EDF6))
      ..drawPath(Path()..moveTo(px - 6, -60)..quadraticBezierTo(px - 5, -67, px, -68)..quadraticBezierTo(px + 5, -67, px + 6, -60)..close(), Paint()..color = const Color(0xFF5E9A86));
    final uo = Offset(px, -49);
    schein(c, uo, 12, const Color(0xFFFFE09A), 0.6);
    c
      ..drawCircle(uo, 5, Paint()..color = const Color(0xFFFFF3CF))
      ..drawCircle(uo, 5, strich(const Color(0xFF6A5638), 0.8))
      ..drawLine(uo, uo + const Offset(0, 2.6), strich(const Color(0xFF2A2024), 0.9))
      ..drawLine(uo, uo + const Offset(0, -4), strich(const Color(0xFF2A2024), 0.6));
    // Die Brücke, auf der ihr geht.
    Winter.boden(c, b, weg, ab: 1);
    for (var i = (weg / 44).floor() - 1; i * 44 - weg < b.breit + 44; i++) {
      Winter.laterne(c, Offset(i * 44 - weg + 12, 1.6), zeit: t);
    }
    // Vorn du und Milo, dann alle Farben, dann Herr Kessler, dann ein Berg mit Beinen.
    final vorn = schmal ? m + 13 : m + 40, tempo = 0.8 * math.max(a.tempo, f > 0 ? 0.35 : 0.0);
    _walterBerg(c, Offset(vorn - 24 - 12 * 6.4 - 21, 3), t, 28, weg: weg, tempo: tempo);
    _kessler.male(c, Offset(vorn - 24 - 12 * 6.4 - 5, 3), zeit: t, weg: weg, tempo: tempo, licht: 0.85, nickt: 0.05, hand: const Offset(6, -20));
    for (var i = 12; i >= 0; i--) {
      final x = vorn - 22 - i * 6.4;
      if (x < -8) continue;
      _kinder[(i * 3) % 7].male(c, Offset(x, 3 + 0.8 * (i % 2)), zeit: t + i, weg: weg * 1.3 + i * 2, tempo: tempo, licht: 0.85, nickt: -0.1 + 0.1 * math.sin(t * 1.3 + i * 2.2));
    }
    // Er hat die Hand in der Jacke, wo die Karte steckt.
    _miloWinter.male(c, Offset(vorn - 11, 3.4), zeit: t, weg: weg * 1.3, tempo: tempo, licht: 0.9, nickt: f > 0 ? -0.2 : 0, hand: const Offset(1.8, -14.6), andere: const Offset(-2, -11.6), inDerHand: (c) => c
      ..save()
      ..rotate(0.2)
      ..drawRect(const Rect.fromLTRB(-1.6, -2.4, 2.2, 0.2), Paint()..color = _papier)
      ..restore());
    c
      ..save()
      ..translate(vorn, 3.6);
    _du.male(c, weg: weg, tempo: tempo, licht: 0.9, zeit: t, nickt: f > 0 ? -0.14 : 0);
    c.restore();
    schnee(c, b, t, flocken: 130, wind: 6, tempo: 7);
  }
}
