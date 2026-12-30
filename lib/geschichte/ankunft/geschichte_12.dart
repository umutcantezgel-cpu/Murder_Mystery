import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/kapitelstimme.dart';
import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Die andere Hälfte: ein Jahr ist noch da, das nächste steht schon in der Tür. Eine Stadt zählt mit, und in der Mitte
/// steht eine kleine Glocke.
class AnkunftAndereHaelfte extends Ankunftsbild {
  AnkunftAndereHaelfte(super.look);

  static const _blicke = 0, _tal = 1;

  @override
  List<String> get atmo => const ['atmo_hundert', 'atmo_rotlicht', 'atmo_hundert'];

  /// Die Stadt, die mitzählt (`werkstatt/menge.py`). Beim ersten Bild geholt, beim zweiten gebraucht.
  late final _menge = Kapitelstimme.laden('menge');

  void _ruft(String text, double laut) => unawaited(_menge.then((m) => switch (m.daten('menge', text)) {
        final ton? => Klang.instanz.ruf('menge/$text', ton, laut: laut),
        null => Klang.instanz.spiele('kino_raunt', varianten: 2, laut: 0.5),
      }));

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 2.2,
      schnitt: true,
      klang: () => _menge,
      tat: Tat.tippen((l) => l.ankunft_g12_ansehen, Icons.people_outline_rounded, mal: 3, pause: 0.9, ab: 2.4, klang: (_) => Klang.instanz.einmal('szene_aufblicken', laut: 0.7)),
    ),
    Augenblick(
      zeile: 1,
      nach: 1.8,
      schnitt: true,
      klang: () => Klang.instanz.einmal('szene_allemikrofone', laut: 0.6),
      tat: Tat.halten((l) => l.ankunft_g12_horchen, Icons.hearing_rounded, dauer: 8, ab: 1.2, klang: (z) {
        if (z == 9 || z == 12 || z == 14) Klang.instanz.spiele('laterne_an', varianten: 3, laut: 0.35, spuerbar: false);
        // Genau dann, wenn die Rufe auch zu lesen sind.
        switch (z) {
          case 13:
            _ruft(l.ankunft_g12_zwoelf, 0.55);
          case 16:
            _ruft(l.ankunft_g12_elf, 0.75);
          case 19:
            _ruft(l.ankunft_g12_zehn, 1);
        }
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.4,
      tat: Tat.tippen((l) => l.ankunft_g12_glocke, Icons.notifications_none_rounded, mal: 1, ab: 2, klang: (_) => Klang.instanz.einmal('szene_glockegreifen', laut: 0.8)),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  late final _dein = Color(0xFF000000 | int.parse(look.coat.replaceFirst('#', ''), radix: 16));
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.05);
  static const _holz = Color(0xFF8A5C42), _rot = Color(0xFFE2453C), _gold = Color(0xFFD7AE5C);
  static final _schneider = Mensch('#2E473B', '#e8c9b0', '#9a9a9a', breit: 1.12, hoch: 1.02);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _blicke:
        _zwischenDenJahren(c, b, a, schmal);
      case _tal:
        _insTal(c, b, a, schmal);
      default:
        _langerTisch(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Ein Jahr ist noch da

  void _zwischenDenJahren(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, her = a.her(_blicke), g = schmal ? 1.0 : 1.12, oben = -b.hoch / g - 4;
    heran(c, m, g, () {
      c.drawRect(Rect.fromLTRB(-60, oben, b.breit + 60, 1), Paint()..color = const Color(0xFF5E3944));
      for (var x = m - 126.0; x < b.breit + 60; x += 14) {
        c
          ..drawRect(Rect.fromLTRB(x, oben, x + 7, -14), Paint()..color = const Color(0x1AFFD9A0))
          ..drawRect(Rect.fromLTRB(x + 1, -11, x + 13, -2), strich(const Color(0xFF6E4552), 0.6));
      }
      c.drawRect(Rect.fromLTRB(-60, -14.6, b.breit + 60, -13), Paint()..color = const Color(0xFF7A4A3C));
      verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFF7A5444), Color(0xFF3A2622), Color(0xFF17100F)], const [0, 0.35, 1]);
      // Lampions und Luftschlangen.
      for (var i = 0; i < (schmal ? 5 : 11); i++) {
        final x = m + (i - (schmal ? 2 : 5)) * 14.5, y = -57.0 + 3.4 * (i % 2) + 0.4 * math.sin(t + i), f = const [Color(0xFFE2756C), Color(0xFFFFD35C), Color(0xFF8EC3DC), Color(0xFF8CC08A)][i % 4];
        if ((x - m).abs() < 13) continue;
        c.drawLine(Offset(x, oben), Offset(x, y - 3), strich(const Color(0xFF2A1B22), 0.3));
        schein(c, Offset(x, y), 9, f, 0.4);
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 6.4, height: 5.4), Paint()..color = f);
        for (final k in const [-1.4, 0.0, 1.4]) {
          c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 0.4 + k.abs() * 2.6, height: 5.4), strich(const Color(0x55402020), 0.25));
        }
      }
      // Die Uhr, auf die sonst alle sehen. Sie hat es heute nicht eilig.
      final o = Offset(m, -45), r = schmal ? 10.0 : 11.0;
      schein(c, o, 30, const Color(0xFFFFE9B0), 0.42);
      c
        ..drawCircle(o, r, Paint()..color = _gold)
        ..drawCircle(o, r * 0.89, Paint()..color = const Color(0xFFF7F0DF));
      Offset zu(double teil, double weit) => o + Offset(math.sin(teil * 2 * math.pi), -math.cos(teil * 2 * math.pi)) * r * weit;
      for (var i = 0; i < 60; i++) {
        c.drawLine(zu(i / 60, i % 5 == 0 ? 0.68 : 0.77), zu(i / 60, 0.82), strich(const Color(0xFF2A2024), i % 15 == 0 ? 0.7 : (i % 5 == 0 ? 0.45 : 0.2)));
      }
      final sek = 45 + math.min(3, (her * 0.32).floorToDouble() + Curves.elasticOut.transform((her * 0.32) % 1 < 0.2 ? ((her * 0.32) % 1) / 0.2 : 1) - 1).clamp(0, 3);
      c
        ..drawLine(o, zu(11.995 / 12, 0.44), strich(const Color(0xFF2A2024), 1))
        ..drawLine(o, zu(59.78 / 60, 0.7), strich(const Color(0xFF2A2024), 0.7))
        ..drawLine(zu(sek / 60, -0.16), zu(sek / 60, 0.74), strich(const Color(0xFFB2333C), 0.4))
        ..drawCircle(o, 0.8, Paint()..color = const Color(0xFFB2333C));
      // Das alte Jahr hängt noch an einer Ecke.
      final kx = m - (schmal ? 23.0 : 27.0);
      c
        ..save()
        ..translate(kx - 4.5, -41)
        ..rotate(0.09 + 0.05 * math.sin(t * 1.6))
        ..translate(4.5, 5.5);
      Haus.kalender(c, Offset.zero, '31');
      c.restore();
      // Und das nächste steht schon in der Tür.
      final auf = 0.24 + 0.09 * n + 0.02 * math.sin(t * 1.2), tx = m + (schmal ? 22.0 : 58.0);
      _tuer(c, Offset(tx, 0.4), auf, t);
      // Drei Paare, die auf die Uhr sehen, bis sie es lassen.
      final orte = schmal ? const [-22.0, -4.0, 10.0] : const [-47.0, -20.0, 18.0], leute = [(Leute.fatma, _schneider), (Leute.can, Leute.marlies), (Leute.walter, Leute.merle)];
      for (final (k, x0) in orte.indexed) {
        final (eins, zwei) = leute[k];
        final weg = k < n, seit = k == n - 1 ? a.seit : 9.0, dreht = weg && seit > 0.18, naeher = weg ? sanft(seit, 0.1, 0.5) : 0.0, ab = schmal ? 4.2 : 6.0, x = m + x0, rechts = x0 < 0;
        final hebt = dreht ? sanft(seit, 0.4, 0.8) : 0.0;
        eins.male(c, Offset(x - ab + 0.7 * naeher, 1.6), zeit: t + k, links: !dreht && !rechts, licht: 1, nickt: dreht ? 0.04 + 0.03 * math.sin(t * 2 + k) : -0.24, hand: hebt > 0 && k != 1 ? Offset(4 + 3.6 * hebt, -13 - 2 * hebt) : null);
        zwei.male(c, Offset(x + ab - 0.7 * naeher, 2.2), zeit: t + k + 5, links: dreht || !rechts, licht: 1, nickt: dreht ? 0.03 - 0.03 * math.sin(t * 2 + k) : -0.24, hand: hebt > 0 && k == 1 ? Offset(4 + 3 * hebt, -13 - 2 * hebt) : null);
      }
      // Nur Kubin sieht weiter auf die Uhr. Auf seine.
      if (!schmal) {
        Leute.kubin.male(c, Offset(m + 38, 2), zeit: t, links: true, licht: 1, nickt: 0.2, hand: const Offset(4.4, -17), andere: const Offset(4, -14), inDerHand: (c) {
          c
            ..drawCircle(const Offset(0.8, -0.4), 1.5, Paint()..color = _gold)
            ..drawCircle(const Offset(0.8, -0.4), 1, Paint()..color = const Color(0xFFF7F0DF));
        });
      }
      c
        ..save()
        ..translate(m - (schmal ? 13 : 1), 6.4);
      _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: n < 3 ? -0.2 + 0.1 * n : 0.02);
      c.restore();
      // Konfetti, das schon einmal vorgeht.
      for (var i = 0; i < 26; i++) {
        final y = -58 + (wuerfel(i) * 62 + t * (2.4 + 2 * wuerfel(i + 9))) % 62, x = m + (wuerfel(i + 40) - 0.5) * math.min(b.breit, 140) + 2 * math.sin(t * 1.4 + i);
        c
          ..save()
          ..translate(x, y)
          ..rotate(t * 1.8 + i)
          ..drawRect(Rect.fromCenter(center: Offset.zero, width: 1.3, height: 0.7), Paint()..color = const [Color(0xFFE2756C), Color(0xFFFFD35C), Color(0xFF8EC3DC), Color(0xFF8CC08A)][i % 4])
          ..restore();
      }
    });
  }

  /// Die Tür steht einen Spalt offen. Dahinter ist es sehr hell, und jemand wartet höflich mit einem Koffer.
  static void _tuer(Canvas c, Offset o, double auf, double t) {
    final r = Rect.fromLTRB(o.dx - 9, o.dy - 36, o.dx + 9, o.dy);
    c
      ..drawPath(Path()..moveTo(r.left, o.dy)..lineTo(r.left + 18 * auf + 2, o.dy)..lineTo(r.left - 10 + 18 * auf, o.dy + 14)..lineTo(r.left - 22, o.dy + 14)..close(), Paint()..color = const Color(0x55FFF3C8))
      ..drawRect(r.inflate(1.8), Paint()..color = const Color(0xFF3E2620))
      ..drawRect(r, Paint()..color = const Color(0xFFFFF6DC))
      ..save()
      ..clipRect(r);
    const f = Color(0xFFD9B878);
    c
      ..drawCircle(Offset(r.left + 5, -22), 2.6, Paint()..color = f)
      ..drawRRect(RRect.fromLTRBR(r.left + 1.8, -19, r.left + 8.2, 2, const Radius.circular(2)), Paint()..color = f)
      ..drawRect(Rect.fromLTRB(r.left + 1.4, -25, r.left + 8.6, -23.8), Paint()..color = f)
      ..drawRect(Rect.fromLTRB(r.left + 2.8, -28, r.left + 7.2, -24), Paint()..color = f)
      ..drawRect(Rect.fromLTRB(r.left + 7.4, -8, r.left + 13, -1), Paint()..color = const Color(0xFFC9A05E))
      ..restore();
    schein(c, Offset(r.left + 9 * auf, -18), 28, const Color(0xFFFFF0C0), 0.5);
    // Das Türblatt, nach rechts aufgeschwungen.
    final l = r.left + 18 * auf * 1.5;
    c
      ..drawPath(Path()..moveTo(l, r.top - 0.6)..lineTo(r.right, r.top)..lineTo(r.right, r.bottom)..lineTo(l, r.bottom + 1.4)..close(), Paint()..color = const Color(0xFF7A4632))
      ..drawPath(Path()..moveTo(l + 1.8, r.top + 3)..lineTo(r.right - 1.6, r.top + 3.4)..lineTo(r.right - 1.6, r.top + 16)..lineTo(l + 1.8, r.top + 16.4)..close(), strich(const Color(0xFF54301F), 0.6))
      ..drawPath(Path()..moveTo(l + 1.8, r.top + 20)..lineTo(r.right - 1.6, r.top + 19.6)..lineTo(r.right - 1.6, r.bottom - 3)..lineTo(l + 1.8, r.bottom - 2.4)..close(), strich(const Color(0xFF54301F), 0.6))
      ..drawCircle(Offset(l + 1.6, r.top + 18.2), 0.8, Paint()..color = _gold);
  }

  // ------------------------------------------------------------------ Unten zählt eine Stadt mit

  static const _tief = 190.0;

  void _insTal(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.anteil(_tal), pan = _tief * Curves.easeInOut.transform((u / 0.62).clamp(0.0, 1.0)), m = b.breit * 0.5;
    Winter.himmel(c, b);
    c.drawRect(Rect.fromLTRB(-1, 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF3B4870));
    for (var i = 0; i < 60; i++) {
      c.drawCircle(Offset(b.breit * wuerfel(i + 9), -b.hoch * (0.1 + 0.9 * wuerfel(i + 33)) - pan * 0.08), 0.16 + 0.24 * wuerfel(i), Paint()..color = Colors.white.withValues(alpha: 0.45 + 0.3 * math.sin(t * 2 + i)));
    }
    // Hügel hinter der Stadt, sie steigen herauf, wenn man hinuntersieht.
    c.drawPath(huegel(-4, b.breit + 4, 34, 8, 28, 1).shift(Offset(0, 0.5 * (_tief - pan))), Paint()..color = const Color(0xFF26325A));
    c
      ..save()
      ..translate(0, -pan);
    // Der Berg unter dem Haus.
    final berg = Path()..moveTo(m - (schmal ? 34 : 62), 1);
    for (var y = 0.0; y <= _tief + 6; y += 6) {
      berg.lineTo(m - (schmal ? 34 : 62) - y * 0.42 - 3 * math.sin(y * 0.14), y);
    }
    for (var y = _tief + 6; y >= 0; y -= 6) {
      berg.lineTo(m + (schmal ? 34 : 62) + y * 0.42 + 3 * math.sin(y * 0.12 + 1), y);
    }
    c.drawPath(berg..close(), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: const [Color(0xFFA9B8D8), Color(0xFF56658F), Color(0xFF38446E)]).createShader(Rect.fromLTRB(0, 0, b.breit, _tief)));
    for (var i = 0; i < 44; i++) {
      final y = 16.0 + i * 3.7, x = m + (wuerfel(i + 3) - 0.5) * (schmal ? 70 : 130 + y * 0.8);
      Winter.tanne(c, Offset(x, y), 11 + 8 * wuerfel(i + 60) + y * 0.05);
    }
    // Vier Wellen gehen vom Haus aus hinunter ins Tal.
    for (var i = 0; i < 5; i++) {
      final w = (t * 0.16 + i / 5) % 1;
      c.drawArc(Rect.fromCircle(center: Offset(m, -30), radius: 30 + 200 * w), math.pi * 0.22, math.pi * 0.56, false, strich(const Color(0xFFFFE9B0).withValues(alpha: 0.5 * (1 - w)), 0.8));
    }
    if (pan < 90) _studio(c, b, a, m, t, schmal);
    // Die Stadt. Erst schläft sie nicht, dann hört sie zu, dann zählt sie.
    if (pan > 40) {
      c.save();
      c.translate(0, _tief);
      Winter.zeile(c, b, 150, hoch: 40, wand: const Color(0xFF2B365E), licht: 0.3 + 0.35 * sanft(u, 0.4, 0.9), saat: 3);
      c.drawRect(Rect.fromLTRB(-1, -40, b.breit + 1, 1), Paint()..color = const Color(0x3D3B4870));
      Winter.zeile(c, b, 420, hoch: 28, wand: const Color(0xFF3B466F), licht: 0.35 + 0.6 * sanft(u, 0.42, 0.95), saat: 6, nah: 1);
      Winter.boden(c, b, 40);
      // Leute auf der Straße, mit einem Radio im Schnee.
      final wer = schmal ? const [(-17.0, false), (-9.0, true), (12.0, false), (20.0, true)] : const [(-52.0, false), (-43.0, true), (-14.0, false), (-5.0, true), (26.0, false), (35.0, true), (58.0, true)];
      for (final (i, (x, links)) in wer.indexed) {
        _nachbarn[i % 4].male(c, Offset(m + x, 2.6 + (i % 3)), zeit: t + i * 2, links: links, licht: 0.74, nickt: -0.12, hand: i % 3 == 0 ? Offset(5, -19 + 0.6 * math.sin(t * 3 + i)) : null);
        final w = (t * 0.45 + i * 0.31) % 1;
        c.drawCircle(Offset(m + x + (links ? -4 - 3 * w : 4 + 3 * w), -20 - 2.4 * w), 0.7 + 1.4 * w, Paint()..color = Colors.white.withValues(alpha: 0.26 * (1 - w)));
      }
      final rx = m + (schmal ? 1.5 : 7);
      Haus.radio(c, Offset(rx, 3.4), g: 0.9);
      for (final x in schmal ? const [30.0] : const [-70.0, 76.0]) {
        Winter.laterne(c, Offset(m + x, 0.6), zeit: t);
      }
      // Zwölf, elf, zehn. Gerufen wird aus allen Fenstern.
      for (final (von, text, x, y, links) in [
        (0.64, l.ankunft_g12_zwoelf, schmal ? -26.0 : -46.0, schmal ? -41.0 : -31.0, false),
        (0.78, l.ankunft_g12_elf, schmal ? 24.0 : -4.0, schmal ? -45.0 : -27.0, schmal),
        (0.92, l.ankunft_g12_zehn, schmal ? -9.0 : 48.0, schmal ? -29.0 : -36.0, !schmal),
      ]) {
        blase(c, Offset(m + x, y), text, sanft(u, von, von + 0.05), gross: schmal ? 4.2 : 5, links: links);
      }
      c.restore();
    }
    c.restore();
    schnee(c, b, t, flocken: 70, wind: -4, tempo: 8);
  }

  static final _nachbarn = [
    Mensch('#7A5A86', '#d9a983', '#2b1d14', kopf: 'cap', breit: 1.1, schal: true),
    Mensch('#5E7A5A', '#eac3a6', '#cfc6ba', kopf: 'cloche', schal: true),
    Mensch('#A8483A', '#b98260', '#191412', breit: 0.96, schal: true),
    Mensch('#C8782E', '#efc9a6', '#2b1d14', breit: 0.8, hoch: 0.72, schal: true),
  ];

  /// Das Haus auf dem Berg, vorn offen wie ein Puppenhaus: eine Tür, ein rotes Licht, drei Mikrofone.
  void _studio(Canvas c, Buehne b, Ankunftsstand a, double m, double t, bool schmal) {
    final br = schmal ? 30.0 : 56.0;
    c
      ..drawRect(Rect.fromLTRB(m - br - 3, -52, m + br + 3, 3), Paint()..color = const Color(0xFF6E7898))
      ..drawPath(Path()..moveTo(m - br - 7, -51)..lineTo(m - br + 4, -59)..lineTo(m + br - 4, -59)..lineTo(m + br + 7, -51)..close(), Paint()..color = Winter.weiss)
      ..drawRect(Rect.fromLTRB(m - br, -49, m + br, 0), Paint()..color = const Color(0xFF5E3944))
      ..drawLine(Offset(m + br * 0.7, -59), Offset(m + br * 0.7, -90), strich(const Color(0xFFB2333C), 1));
    c
      ..save()
      ..clipRect(Rect.fromLTRB(m - br, -49, m + br, 3));
    for (var x = -br; x < br; x += 9) {
      c.drawRect(Rect.fromLTRB(m + x, -49, m + x + 4.5, 0), Paint()..color = const Color(0x1AFFD9A0));
    }
    c.drawRect(Rect.fromLTRB(m - br, -1, m + br, 3), Paint()..color = _holz);
    // Die Studiotür, gepolstert, und darüber leuchtet es.
    c
      ..drawRect(Rect.fromLTRB(m - 8.6, -31, m + 8.6, 0), Paint()..color = _holz)
      ..drawRect(Rect.fromLTRB(m - 7, -29.4, m + 7, 0), Paint()..color = const Color(0xFF3E5A58));
    for (var y = 0; y < 5; y++) {
      for (var x = 0; x < 3; x++) {
        c.drawCircle(Offset(m - 4.4 + x * 4.4, -26 + y * 5.6), 0.5, Paint()..color = _gold);
      }
    }
    final puls = 0.85 + 0.15 * math.sin(t * 2.2), lampe = Offset(m, -38);
    schein(c, lampe, 34, _rot, 0.75 * puls);
    c
      ..drawRRect(RRect.fromLTRBR(m - 11, lampe.dy - 3.8, m + 11, lampe.dy + 3.8, const Radius.circular(1)), Paint()..color = const Color(0xFF17131A))
      ..drawRRect(RRect.fromLTRBR(m - 10.2, lampe.dy - 3, m + 10.2, lampe.dy + 3, const Radius.circular(0.7)), Paint()..color = mische(const Color(0xFFB02A2A), const Color(0xFFFF6A56), puls));
    schreibe(c, l.ankunft_g11_sendung.toUpperCase(), lampe, gross: 4, farbe: const Color(0xFFFFF0E0), stil: _titel, breite: 21);
    // Alle Mikrofone sind offen.
    for (final (i, x) in (schmal ? const [-21.0, 21.0] : const [-42.0, -23.0, 23.0, 42.0]).indexed) {
      final hoch = 17.0 + 4 * (i % 2);
      c
        ..drawLine(Offset(m + x, 0), Offset(m + x, -hoch), strich(const Color(0xFF17131A), 0.7))
        ..drawLine(Offset(m + x - 3, 0), Offset(m + x + 3, 0), strich(const Color(0xFF17131A), 0.9))
        ..drawRRect(RRect.fromLTRBR(m + x - 1.7, -hoch - 5.8, m + x + 1.7, -hoch, const Radius.circular(1.6)), Paint()..color = const Color(0xFFB9C1C9))
        ..drawCircle(Offset(m + x, -hoch + 1.4), 0.6, Paint()..color = _rot);
      for (var k = 0; k < 3; k++) {
        final w = (t * 0.7 + k / 3 + i * 0.2) % 1;
        c.drawCircle(Offset(m + x, -hoch - 3), 3 + 7 * w, strich(const Color(0xFFFFE9B0).withValues(alpha: 0.5 * (1 - w)), 0.4));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Zehn Stühle und eine Glocke

  static const _runde = [
    // Haar, Mantel, Haut. Oben von links, dann unten; du sitzt unten in der Mitte.
    (Color(0xFFF1EDE6), Color(0xFFD09A2C), Color(0xFFECD0BA)),
    (Color(0xFF5E3C23), Color(0xFFC8782E), Color(0xFFEFC9A6)),
    (Color(0xFFCFC6BA), Color(0xFFA8483A), Color(0xFFF1C9A5)),
    (Color(0xFFE9E4DC), Color(0xFF8EC3DC), Color(0xFFF2D2BD)),
    (Color(0xFF191412), Color(0xFFF5C400), Color(0xFFD9A983)),
    (Color(0xFF9A8C98), Color(0xFF6B1D2F), Color(0xFFE6BE9E)),
    (Color(0xFFE8C9B0), Color(0xFF2E473B), Color(0xFFE8C9B0)),
    (Color(0xFF000000), Color(0xFF000000), Color(0xFFF1CDB0)),
    (Color(0xFF8A6A45), Color(0xFF1F5A3A), Color(0xFFEFD0B4)),
    (Color(0xFFECE8E1), Color(0xFF2F6DA3), Color(0xFFCF9A6C)),
  ];

  void _langerTisch(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, griff = a.mal > 0 ? a.seit : -1.0, hin = sanft(griff, 0.1, 1.1), m = Offset(b.breit * 0.5, schmal ? -28.0 : -27.0), nah = sanft(griff, 0.3, 2.2);
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF4A332E));
    for (var i = -2; i < 30; i++) {
      c.drawLine(Offset(-1, -b.hoch + i * 5.0), Offset(b.breit + 1, -b.hoch + i * 5.0), strich(const Color(0xFF38261F), 0.5));
    }
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale((schmal ? 0.92 : 1.16) * (1 + 0.32 * nah));
    // Am Handy steht der Tisch hochkant, und du sitzt rechts.
    if (schmal) c.rotate(-math.pi / 2);
    schein(c, Offset.zero, 74, const Color(0xFFFFE0A0), 0.4);
    // Rot kommt es von der Tür herüber.
    schein(c, const Offset(-64, -20), 40, _rot, 0.3 + 0.06 * math.sin(t * 2.2));
    const schritt = 16.6;
    for (var i = 0; i < 10; i++) {
      final oben = i < 5, x = (i % 5 - 2) * schritt, o = Offset(x, oben ? -13.6 : 13.6), farbe = const [Color(0xFFB98A5C), Color(0xFF7E3A44), Color(0xFF3F8A5A), Color(0xFF8C98A2), Color(0xFFE6DCC6), Color(0xFFC79A3C), Color(0xFF5E4636), Color(0xFFB96A7C), Color(0xFF3F6B8A), Color(0xFF8A7A4C)][i];
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(1, oben ? 1 : -1)
        ..drawRRect(RRect.fromLTRBR(-5, -7, 5, 3, const Radius.circular(1.4)), Paint()..color = mische(farbe, Colors.black, 0.2))
        ..drawRRect(RRect.fromLTRBR(-5.4, -8.6, 5.4, -6.4, const Radius.circular(1)), Paint()..color = farbe)
        ..restore();
    }
    c
      ..drawRRect(RRect.fromLTRBR(-43, -8.4, 45, 11.6, const Radius.circular(3)), Paint()..color = const Color(0x66000000))
      ..drawRRect(RRect.fromLTRBR(-44, -10, 44, 10, const Radius.circular(3)), Paint()..color = const Color(0xFF9A6540))
      ..drawRRect(RRect.fromLTRBR(-43, -9, 43, 9, const Radius.circular(2.4)), strich(const Color(0xFFB5794E), 0.5));
    for (final y in const [-4.0, 1.0, 5.6]) {
      c.drawLine(Offset(-42, y), Offset(42, y + 0.6), strich(const Color(0x40603018), 0.4));
    }
    // Tassen, Kekse, Wunderkerzen, die noch keiner angezündet hat.
    for (final (x, y, f) in const [(-36.0, -5.0, Color(0xFFD6437F)), (-20.0, 5.0, Color(0xFF6FA8C6)), (-13.0, -5.4, Color(0xFFF1E6D2)), (13.0, -5.0, Color(0xFFD7AE5C)), (20.0, 5.4, Color(0xFF8CC08A)), (36.0, 4.6, Color(0xFFE2756C)), (30.0, -5.2, Color(0xFFF1E6D2))]) {
      c
        ..drawCircle(Offset(x, y), 2.1, Paint()..color = f)
        ..drawCircle(Offset(x, y), 1.5, Paint()..color = const Color(0xFF4A2C1E))
        ..drawArc(Rect.fromCircle(center: Offset(x + 2.3, y), radius: 0.9), -1.6, 3.2, false, strich(f, 0.5));
    }
    c.drawCircle(const Offset(-28, 0.6), 4, Paint()..color = const Color(0xFFF7F0DF));
    for (var i = 0; i < 5; i++) {
      final w = i * 2 * math.pi / 5;
      c.drawCircle(Offset(-28 + 2 * math.cos(w), 0.6 + 2 * math.sin(w)), 1.1, Paint()..color = const Color(0xFFC08A4E));
    }
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(23 + i * 0.8, 0.6 - i * 0.4), Offset(32 + i * 0.5, 2.4 - i * 1.1), strich(const Color(0xFF8C98A2), 0.35));
    }
    // Die Glocke, von oben ein kleiner goldener Kreis mit Griff.
    final glanz = 0.5 + 0.5 * math.sin(t * 2.4);
    schein(c, Offset.zero, 12, const Color(0xFFFFF0B8), 0.4 + 0.35 * glanz * (1 - hin) + 0.3 * hin);
    c
      ..drawCircle(const Offset(0.4, 0.7), 3.4, Paint()..color = const Color(0x55000000))
      ..drawCircle(Offset.zero, 3.4, Paint()..color = const Color(0xFFB98A3C))
      ..drawCircle(Offset.zero, 2.7, Paint()..color = const Color(0xFFE3BE6A))
      ..drawCircle(const Offset(-0.8, -0.8), 0.8, Paint()..color = const Color(0xFFFFF0C8))
      ..drawCircle(Offset.zero, 1.1, Paint()..color = const Color(0xFF5E3A28));
    for (var i = 0; i < 10; i++) {
      final oben = i < 5, x = (i % 5 - 2) * schritt, du = i == 7, o = Offset(x, oben ? -14.4 : 14.4);
      final (haar, stoff, haut) = _runde[i];
      // Alle sehen zu dir. Oder zur Glocke, das liegt in derselben Richtung.
      final ziel = du ? Offset.zero : Offset.lerp(Offset(x * 0.4, 0), const Offset(0, 10), sanft(a.her(2) + a.mal * 9, 1.2 + i * 0.12, 1.7 + i * 0.12))!, w = (ziel - o).direction + math.pi / 2;
      _vonOben(c, o, w, oben: oben, mantel: du ? _dein : stoff, haar: du ? null : haar, haut: haut, atmet: 0.25 * math.sin(t * 1.2 + i), greift: du ? hin : 0);
    }
    c.restore();
  }

  /// Ein Mensch von oben am Tisch, Schultern quer, die Nase zeigt nach [blick]. Mit [greift] geht ein Arm bis kurz vor die
  /// Glocke. Ohne [haar] trägt er deinen Hut.
  void _vonOben(Canvas c, Offset o, double blick, {required bool oben, required Color mantel, required Color? haar, required Color haut, double atmet = 0, double greift = 0}) {
    final vor = oben ? 1.0 : -1.0;
    c
      ..save()
      ..translate(o.dx, o.dy);
    final hand = Offset(0.2, vor * (7 + 3.4 * greift + 0.12 * math.sin(blick)));
    c
      ..drawLine(Offset(-4.6, vor * 0.6), Offset(-3.2, vor * 5), strich(mantel, 2.3))
      ..drawCircle(Offset(-3, vor * 5.8), 1.1, Paint()..color = haut)
      ..drawLine(Offset(4.6, vor * 0.6), greift > 0 ? Offset.lerp(Offset(3.2, vor * 5), hand, greift)! : Offset(3.2, vor * 5), strich(mantel, 2.3))
      ..drawCircle(greift > 0 ? Offset.lerp(Offset(3, vor * 5.8), hand + Offset(0, vor * 0.9), greift)! : Offset(3, vor * 5.8), 1.1, Paint()..color = haut)
      ..drawOval(Rect.fromCenter(center: const Offset(0, 0), width: 12 + atmet, height: 5.8), Paint()..color = mantel)
      ..drawOval(Rect.fromCenter(center: Offset(0, -vor * 0.8), width: 9, height: 2.6), Paint()..color = mische(mantel, Colors.black, 0.14))
      ..rotate(blick);
    if (haar != null) {
      c
        ..drawPath(Path()..moveTo(-0.8, -2.4)..lineTo(0, -3.7)..lineTo(0.8, -2.4)..close(), Paint()..color = haut)
        ..drawCircle(const Offset(0, -0.6), 2.5, Paint()..color = haut)
        ..drawCircle(const Offset(0, 0.2), 2.8, Paint()..color = haar);
    } else {
      c
        ..drawPath(Path()..moveTo(-0.8, -3.8)..lineTo(0, -5)..lineTo(0.8, -3.8)..close(), Paint()..color = haut)
        ..drawOval(const Rect.fromLTRB(-4.2, -4.4, 4.2, 3.8), Paint()..color = mische(_dein, Colors.black, 0.35))
        ..drawOval(const Rect.fromLTRB(-2.4, -2.6, 2.4, 2.4), Paint()..color = mische(_dein, Colors.black, 0.2));
    }
    c.restore();
  }
}
