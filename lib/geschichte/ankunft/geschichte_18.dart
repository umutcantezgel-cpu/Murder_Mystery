import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'bahn.dart';
import 'haus.dart';
import 'jahr.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Eine Karte, die man umdreht und dann quer halten muss, ein Tal voller Heu und ein steiler Rest.
class AnkunftBurgfest extends Ankunftsbild {
  AnkunftBurgfest(super.look);

  static const _um = 0, _quer = 1, _fahrt = 2, _rest = 3;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_buero', 'atmo_wagen', 'atmo_burgjuni'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _um,
      nach: 2.4,
      klang: () => Klang.instanz.spiele('zettel', varianten: 3, laut: 0.6),
      tat: Tat.tippen((l) => l.ankunft_g18_umdrehen, Icons.flip_rounded, ab: 1, klang: (_) => Klang.instanz.spiele('blatt', varianten: 4, laut: 0.8)),
    ),
    Augenblick(
      zeile: _quer,
      nach: 2.8,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g18_quer, Icons.screen_rotation_alt_rounded, ab: 0.6, klang: (_) => Klang.instanz.spiele('karte', varianten: 3, laut: 0.8)),
    ),
    Augenblick(
      zeile: _fahrt,
      nach: 2.4,
      schnitt: true,
      klang: () => Klang.instanz.spiele('els_pfiff', varianten: 2, laut: 0.4),
      tat: Tat.halten((l) => l.ankunft_g18_fahren, Icons.train_rounded, dauer: 8, ab: 0.5, klang: (z) {
        if (z.isOdd) Klang.instanz.spiele('strab_stoss', varianten: 2, laut: 0.35, spuerbar: false);
        if (z == 19) Klang.instanz.spiele('els_bremst', varianten: 2, laut: 0.4);
      }),
    ),
    Augenblick(
      zeile: _rest,
      nach: 3,
      tat: Tat.halten((l) => l.ankunft_g18_hinauf, Icons.hiking_rounded, dauer: 8, ab: 0.5, klang: (z) {
        Klang.instanz.spiele('schritt_kies', varianten: 5, laut: 0.5, spuerbar: false);
        if (z == 12) Klang.instanz.spiele('eigen_seufzt', varianten: 2, laut: 0.4);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.15), _hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.05, fontWeight: FontWeight.w700);
  static const _papier = Color(0xFFFBF4E2), _tinte = Color(0xFF1F5A3A), _stein = Color(0xFFB4A894), _heu = Color(0xFFD9B45A), _holz = Color(0xFF5E4636);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _um || _quer:
        _karte(c, b, a, schmal);
      case _fahrt:
        _durchsTal(c, b, a, schmal);
      default:
        _steil(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Alles, was in einer Zeile zwischen Anführungszeichen steht, der Reihe nach.
  List<String> _zitate(int zeile) => [for (final m in RegExp('[„“](.+?),?[“”]').allMatches(saetze[zeile])) m.group(1)!];

  // ------------------------------------------------------------------ Jetzt weiß er es

  void _karte(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5;
    // Der Flur, unscharf gedacht: Man sieht nur die Karte.
    Haus.buero(c, b, m, hell: 0.72);
    if (!schmal) {
      Haus.fenster(c, Rect.fromLTWH(m - 51, -42, 17, 24), (c, r) {
        verlauf(c, r, Jahr.hitze);
        Jahr.baum(c, Offset(r.left + 5, r.bottom + 4), 22, laub: const Color(0xFF5F9A46), t: t);
      });
      Haus.schrank(c, Offset(m + 45, 0));
    }
    schein(c, Offset(m, -22), 50, const Color(0xFFFFF0C8), 0.4);
    final f0 = a.i > _um ? 9.0 : (a.mal > 0 ? a.seit : -1.0), f1 = a.i == _quer && a.mal > 0 ? a.seit : -1.0;
    final dreh = sanft(f0, 0, 0.6), quer = sanft(f1, 0, 0.7), g = (schmal ? 0.94 : 1.12) * (1 + 0.1 * quer), w = 24.0, h = 15.6;
    final o = Offset(m, schmal ? -b.hoch * 0.44 : -21) + Offset(0, 0.5 * math.sin(t * 1.1));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.03 + 0.012 * math.sin(t * 0.8) + (math.pi / 2 + 0.03) * quer)
      ..scale(g);
    final breit = math.cos(dreh * math.pi).abs(), hinten = dreh > 0.5;
    c
      ..drawRect(Rect.fromLTRB(-w * breit + 1, -h + 1.6, w * breit + 1.4, h + 1.8), Paint()..color = const Color(0x59000000))
      ..scale(math.max(0.02, breit), 1)
      ..drawRect(Rect.fromLTRB(-w, -h, w, h), Paint()..color = _papier);
    hinten ? _rueckseite(c, w, h) : _vorderseite(c, w, h, t);
    c.restore();
    // Dein Daumen, damit man sieht, dass du sie hältst.
    final d = o + Offset(quer > 0 ? 0 : 0, 0) + Offset.lerp(Offset(w * 0.72 * g * (0.4 + 0.6 * breit), h * g + 1.4), Offset(h * 0.5 * g, w * g + 0.4), quer)!;
    c
      ..drawPath(Path()..moveTo(d.dx - 4.4, b.tief + 4)..lineTo(d.dx - 3.4, d.dy + 4)..lineTo(d.dx + 6, d.dy + 4)..lineTo(d.dx + 8, b.tief + 4)..close(), Paint()..color = _mantel)
      ..drawRRect(RRect.fromLTRBR(d.dx - 3.4, d.dy - 0.6, d.dx + 5.4, d.dy + 6.4, const Radius.circular(2.6)), Paint()..color = _haut)
      ..drawRRect(RRect.fromLTRBR(d.dx - 2.4, d.dy - 5, d.dx + 1.4, d.dy + 3, const Radius.circular(1.9)), Paint()..color = _haut)
      ..drawRRect(RRect.fromLTRBR(d.dx - 1.6, d.dy - 4.5, d.dx + 0.6, d.dy - 2.2, const Radius.circular(1)), Paint()..color = mische(_haut, Colors.white, 0.45));
  }

  Color get _haut => farbe(look.skin);
  Color get _mantel => farbe(look.coat);
  static Color farbe(String hex) => Color(0xFF000000 | int.parse(hex.replaceFirst('#', ''), radix: 16));

  void _vorderseite(Canvas c, double w, double h, double t) {
    final r = Rect.fromLTRB(-w + 1.4, -h + 1.4, w - 1.4, h - 1.4);
    c
      ..save()
      ..clipRect(r);
    verlauf(c, r, Jahr.hitze);
    Jahr.sonne(c, Offset(r.right - 7, r.top + 6), 2.4);
    c
      ..drawPath(Path()..moveTo(r.left, r.bottom)..lineTo(r.left, 3)..lineTo(-14, -6)..lineTo(-8, 1)..lineTo(-2, -3)..lineTo(8, -8)..lineTo(16, 0)..lineTo(r.right, -5)..lineTo(r.right, r.bottom)..close(), Paint()..color = const Color(0xFF8FB0B8))
      ..drawPath(Path()..moveTo(r.left, r.bottom + 1)..quadraticBezierTo(-12, 4, 0, 3)..quadraticBezierTo(14, 3.4, r.right, 12)..lineTo(r.right, r.bottom + 1)..close(), Paint()..color = const Color(0xFF6E9A50));
    _burg(c, const Offset(0, 5), 0.42, an: 0.5 + 0.5 * math.sin(t * 2));
    for (final (x, y, g) in const [(-16.0, 11.0, 9.0), (-10.0, 12.6, 7.0), (13.0, 11.0, 8.0), (18.0, 13.4, 9.0)]) {
      c.drawPath(Path()..moveTo(x - g * 0.3, y)..lineTo(x, y - g)..lineTo(x + g * 0.3, y)..close(), Paint()..color = const Color(0xFF3F6E4A));
    }
    c.restore();
    schreibe(c, l.ankunft_g18_gruss, Offset(0, h - 4.6), gross: 4, farbe: _papier, stil: _titel, breite: w * 1.8);
  }

  void _rueckseite(Canvas c, double w, double h) {
    // Links am Rand, wo kein Platz mehr war, von unten nach oben.
    schreibe(c, _zitate(_quer).firstOrNull ?? '', Offset(-w + 4.2, 0), gross: 2.75, farbe: const Color(0xFFB2333C), stil: _hand, breite: h * 1.86, winkel: -math.pi / 2);
    schreibe(c, zitat(_um), Offset(-5.6, -1.4), gross: 3.7, farbe: _tinte, stil: _hand, breite: 23);
    c
      ..drawLine(Offset(7.6, -h + 3), Offset(7.6, h - 3), strich(const Color(0xFFB9A67E), 0.3))
      ..drawRect(Rect.fromLTRB(w - 9, -h + 2, w - 2, -h + 10.4), Paint()..color = const Color(0xFF5E9CC4))
      ..drawRect(Rect.fromLTRB(w - 9, -h + 2, w - 2, -h + 10.4), strich(_papier, 0.9));
    c
      ..save()
      ..clipRect(Rect.fromLTRB(w - 8.4, -h + 2.6, w - 2.6, -h + 9.8));
    _burg(c, Offset(w - 5.5, -h + 9.4), 0.15);
    c.restore();
    for (var i = 0; i < 3; i++) {
      c.drawArc(Rect.fromCircle(center: Offset(w - 11, -h + 7), radius: 3.6 - i * 1.1), 0.4, 5.4, false, strich(const Color(0x733A3440), 0.35));
    }
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(10, 0.4 + i * 3.6), Offset(w - (i == 3 ? 7 : 3), 0.4 + i * 3.6), strich(const Color(0xFFB9A67E), 0.3));
    }
    // Merle unterschreibt mit einer Tanne.
    c.drawPath(Path()..moveTo(-1.4, h - 2.4)..lineTo(0.4, h - 7)..lineTo(2.2, h - 2.4)..close(), strich(_tinte, 0.5));
  }

  /// Die Burg über Silberhau: drei Türme, ein Tor und oben die Lampe, die nie ausgeht. Mitte unten in [o].
  static void _burg(Canvas c, Offset o, double g, {double an = 1, double fern = 0}) {
    Color ton(Color f) => mische(f, const Color(0xFFBFD6DE), fern);
    final w = Paint()..color = ton(_stein), d = Paint()..color = ton(const Color(0xFF8A7E70)), dach = Paint()..color = ton(const Color(0xFF7A3F3A));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    void turm(double x, double b, double h, Paint p, {bool spitz = true}) {
      c.drawRect(Rect.fromLTRB(x - b, -h, x + b, 1), p);
      if (spitz) {
        c.drawPath(Path()..moveTo(x - b - 1.4, -h)..lineTo(x, -h - b * 2.6)..lineTo(x + b + 1.4, -h)..close(), dach);
      } else {
        for (var i = 0; i < 4; i++) {
          c.drawRect(Rect.fromLTWH(x - b + i * b * 0.58, -h - 2, b * 0.34, 2.2), p);
        }
      }
      for (var y = -h + 4; y < -6; y += 8) {
        c.drawRRect(RRect.fromLTRBAndCorners(x - 0.8, y, x + 0.8, y + 3, topLeft: const Radius.circular(0.8), topRight: const Radius.circular(0.8)), Paint()..color = ton(const Color(0xFF3A3440)));
      }
    }

    turm(9, 4, 24, d, spitz: false);
    c.drawRect(const Rect.fromLTRB(-17, -13, 18, 1), w);
    for (var i = 0; i < 9; i++) {
      c.drawRect(Rect.fromLTWH(-17 + i * 4.1, -15, 2.2, 2.4), w);
    }
    turm(-15, 4.4, 26, w);
    turm(18, 3.8, 20, w);
    turm(-3, 5, 34, w);
    c.drawPath(Path()..moveTo(1.6, 1)..lineTo(1.6, -5)..quadraticBezierTo(5, -10, 8.4, -5)..lineTo(8.4, 1)..close(), Paint()..color = ton(const Color(0xFF4A3426)));
    if (an > 0) {
      schein(c, const Offset(-3, -28.4), 9, const Color(0xFFFFD98A), 0.9 * an);
      c.drawCircle(const Offset(-3, -28.4), 1.1, Paint()..color = const Color(0xFFFFE9A8));
    }
    c.restore();
  }

  /// Eine Laterne mit dem Plakat daran.
  void _laterne(Canvas c, Offset o, {bool gross = false, double an = 0}) {
    c
      ..drawRect(Rect.fromLTRB(o.dx - 0.7, o.dy - 36, o.dx + 0.7, o.dy + 0.6), Paint()..color = const Color(0xFF2F3A44))
      ..drawRect(Rect.fromLTRB(o.dx - 1.8, o.dy - 2, o.dx + 1.8, o.dy + 0.6), Paint()..color = const Color(0xFF2F3A44))
      ..drawPath(Path()..moveTo(o.dx - 2.4, o.dy - 36)..lineTo(o.dx - 3.2, o.dy - 41)..lineTo(o.dx + 3.2, o.dy - 41)..lineTo(o.dx + 2.4, o.dy - 36)..close(), Paint()..color = const Color(0xFFF2E6C0))
      ..drawPath(Path()..moveTo(o.dx - 4, o.dy - 41)..lineTo(o.dx, o.dy - 44)..lineTo(o.dx + 4, o.dy - 41)..close(), Paint()..color = const Color(0xFF2F3A44));
    final r = Rect.fromCenter(center: o + const Offset(0, -20), width: 15, height: 21);
    c
      ..drawRect(r.shift(const Offset(0.5, 0.7)), Paint()..color = const Color(0x40000000))
      ..drawRect(r, Paint()..color = const Color(0xFF23344A))
      ..drawRect(r.deflate(0.7), strich(const Color(0xFFD7AE5C), 0.3));
    _grubenlampe(c, r.topCenter + const Offset(0, 6.6), 0.9, an: 0.5 + 0.5 * an);
    if (!gross) {
      for (var i = 0; i < 3; i++) {
        c.drawRect(Rect.fromCenter(center: r.topCenter + Offset(0, 13.4 + i * 2.2), width: i == 0 ? 10 : 7, height: 0.8), Paint()..color = _papier);
      }
      return;
    }
    final z = _zitate(_rest);
    schreibe(c, z.firstOrNull ?? '', r.topCenter + const Offset(0, 13.8), gross: 2.1, farbe: _papier, stil: _titel, breite: 13.4);
    schreibe(c, z.length > 1 ? z[1] : '', r.topCenter + const Offset(0, 18.4), gross: 1.15, farbe: const Color(0xFFD7AE5C), breite: 13);
  }

  static void _grubenlampe(Canvas c, Offset o, double g, {double an = 1}) {
    schein(c, o, 6 * g, const Color(0xFFFFD98A), 0.8 * an);
    c
      ..drawArc(Rect.fromCenter(center: o + Offset(0, -3.6 * g), width: 3.4 * g, height: 4 * g), math.pi, math.pi, false, strich(const Color(0xFFD7AE5C), 0.4 * g))
      ..drawRect(Rect.fromCenter(center: o + Offset(0, -3 * g), width: 4 * g, height: 1.2 * g), Paint()..color = const Color(0xFFD7AE5C))
      ..drawRect(Rect.fromCenter(center: o, width: 3 * g, height: 4.8 * g), Paint()..color = const Color(0x66FFF0C8))
      ..drawPath(Path()..moveTo(o.dx - 0.8 * g, o.dy + 1.4 * g)..quadraticBezierTo(o.dx - 0.9 * g, o.dy - 0.4 * g, o.dx, o.dy - 1.8 * g)..quadraticBezierTo(o.dx + 0.9 * g, o.dy - 0.4 * g, o.dx + 0.8 * g, o.dy + 1.4 * g)..close(), Paint()..color = const Color(0xFFFFC94A))
      ..drawRect(Rect.fromCenter(center: o + Offset(0, 3.2 * g), width: 4.4 * g, height: 2 * g), Paint()..color = const Color(0xFFD7AE5C));
  }

  static void _berge(Canvas c, Buehne b, double weg, double fuss) {
    for (final (i, (tempo, hoch, f)) in const [(0.08, 26.0, Color(0xFFA6C2CC)), (0.18, 17.0, Color(0xFF86AC9C)), (0.34, 9.0, Color(0xFF7CA662))].indexed) {
      final p = Path()..moveTo(-4, fuss + 3);
      for (var x = -4.0; x <= b.breit + 6; x += 3) {
        final z = (x + weg * tempo + i * 37) * (0.05 + 0.012 * i);
        p.lineTo(x, fuss - hoch * (0.62 + 0.26 * math.sin(z) + 0.16 * math.sin(z * 2.3 + i)));
      }
      c.drawPath(
        p
          ..lineTo(b.breit + 6, fuss + 3)
          ..close(),
        Paint()..color = f,
      );
    }
  }

  // ------------------------------------------------------------------ Drei Stunden, und es riecht nach Heu

  void _durchsTal(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, m = b.breit * 0.5, weit = schmal ? 300.0 : 330.0, weg = weit * u, f = a.fertigHer(_fahrt);
    Jahr.himmel(c, b, Jahr.hitze);
    Jahr.sonne(c, Offset(b.breit * (0.2 + 0.1 * u), -b.hoch * 0.82), 5);
    Jahr.wolke(c, Offset(b.breit * 0.72 - weg * 0.03, -b.hoch * 0.8), 1.4);
    Jahr.wolke(c, Offset(b.breit * 1.1 - weg * 0.05, -b.hoch * 0.66), 1);
    _berge(c, b, weg, -10);
    // Ganz hinten kommt die Burg um den Berg.
    if (u > 0.4) _burg(c, Offset(b.breit * (1.24 - 0.5 * sanft(u, 0.4, 1)), -21), schmal ? 0.42 : 0.5, fern: 0.35);
    c.drawPath(Path()..moveTo(-60, -11)..quadraticBezierTo(m, -13, b.breit + 60, -11)..lineTo(b.breit + 60, 2)..lineTo(-60, 2)..close(), Paint()..color = const Color(0xFF9CBB5E));
    // Heu auf Böcken, Heu in Ballen, Heu im Hut.
    for (var i = ((weg * 0.6 - 20) / 21).floor(); i * 21 - weg * 0.6 < b.breit + 20; i++) {
      final x = i * 21 - weg * 0.6 + 8 * wuerfel(i), y = -5 + 3 * wuerfel(i + 3);
      switch (i % 4) {
        case 0:
          c.drawPath(Path()..moveTo(x - 3.6, y)..quadraticBezierTo(x - 3, y - 8, x, y - 9.4)..quadraticBezierTo(x + 3, y - 8, x + 3.6, y)..close(), Paint()..color = _heu);
          for (var k = -2; k < 3; k++) {
            c.drawLine(Offset(x + k * 1.2, y), Offset(x + k * 0.7, y - 7), strich(const Color(0xFFB08A38), 0.3));
          }
        case 1:
          c
            ..drawCircle(Offset(x, y - 3), 3.2, Paint()..color = _heu)
            ..drawCircle(Offset(x, y - 3), 2, strich(const Color(0xFFB08A38), 0.4))
            ..drawCircle(Offset(x, y - 3), 0.9, strich(const Color(0xFFB08A38), 0.4));
        case 2:
          // Jemand winkt mit der Gabel.
          final w = 0.3 * math.sin(t * 5 + i);
          c
            ..drawLine(Offset(x, y), Offset(x, y - 7), strich(const Color(0xFF3F5686), 2))
            ..drawCircle(Offset(x, y - 8.6), 1.5, Paint()..color = const Color(0xFFE9BD98))
            ..drawOval(Rect.fromCenter(center: Offset(x, y - 9.6), width: 5.4, height: 1.2), Paint()..color = const Color(0xFFD9A45A))
            ..drawLine(Offset(x + 0.6, y - 6), Offset(x + 3 + 3 * w, y - 11), strich(_holz, 0.5))
            ..drawLine(Offset(x + 2 + 3 * w, y - 11.6), Offset(x + 4 + 3 * w, y - 11), strich(_holz, 0.5));
        default:
          Jahr.baum(c, Offset(x, y - 2), 16, laub: const Color(0xFF5F8C46), t: t, saat: i);
      }
    }
    // Der Damm, und darauf euer Zug.
    c
      ..drawRect(Rect.fromLTRB(-60, -1.4, b.breit + 60, 6), Paint()..color = const Color(0xFF8A7A62))
      ..drawRect(Rect.fromLTRB(-60, -1.4, b.breit + 60, -0.6), Paint()..color = const Color(0xFF9AA6B0));
    final ruckt = 0.2 * math.sin(weg * 0.9) * a.tempo;
    c
      ..save()
      ..translate(m - (schmal ? 6 : 0), -0.6 + ruckt)
      ..scale(schmal ? 0.46 : 0.52);
    for (var i = 0; i < 3; i++) {
      final x = -46.0 - i * 95;
      if (x * 0.52 + m + 60 < 0) continue;
      Bahn.wagen(c, x, farbe: const Color(0xFFA8483A), drin: (c, n, r) {
        if (i != 0 || n != 2) return;
        c
          ..save()
          ..translate(r.center.dx - 1, r.bottom + 13);
        _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.1, hand: Offset(5.4, -22 + 1.4 * math.sin(t * 6)));
        c.restore();
      });
    }
    // Vorn die kleine Diesellok.
    c
      ..drawRRect(RRect.fromLTRBAndCorners(50, -24, 100, -3, topRight: const Radius.circular(5), topLeft: const Radius.circular(2)), Paint()..color = const Color(0xFF8A3B34))
      ..drawRRect(RRect.fromLTRBR(52, -42, 74, -20, const Radius.circular(2)), Paint()..color = const Color(0xFFA8483A))
      ..drawRect(const Rect.fromLTRB(56, -38, 70, -27), Paint()..color = const Color(0xFFBFD6DE))
      ..drawRect(const Rect.fromLTRB(50, -14, 100, -11.4), Paint()..color = _papier)
      ..drawCircle(const Offset(98, -18), 1.8, Paint()..color = const Color(0xFFFFE9A8));
    for (final x in const [58.0, 68.0, 82.0, 92.0]) {
      c.drawCircle(Offset(x, -2.6), 3.4, Paint()..color = const Color(0xFF24212A));
    }
    c.restore();
    for (var i = 0; i < 6; i++) {
      final v = (t * 0.5 + i / 6) % 1;
      if (a.tempo > 0.1) c.drawCircle(Offset(m + (schmal ? 30 : 42) - 40 * v, -15 - 14 * v), 1 + 4 * v, Paint()..color = Colors.white.withValues(alpha: 0.4 * (1 - v) * a.tempo));
    }
    // Ganz vorn die Straße, und an jeder Laterne dasselbe Plakat.
    Jahr.wiese(c, b, weg * 1.5, t, farbe: const Color(0xFF86A84E), ab: 5);
    final halt = weit * 1.5 + b.breit * (schmal ? 0.8 : 0.84);
    for (var x = halt; x > -20; x -= schmal ? 58 : 74) {
      final o = Offset(x - weg * 1.5, 9);
      if (o.dx < -12 || o.dx > b.breit + 12) continue;
      _laterne(c, o, gross: x == halt && u > 0.9, an: f > 0 ? sanft(f, 0.4, 0.9) : 0);
    }
  }

  // ------------------------------------------------------------------ Ein steiler Rest

  void _steil(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, f = a.fertigHer(_rest), steil = schmal ? 0.34 : 0.3, weit = schmal ? 74.0 : 104.0, weg = weit * u, dx = b.breit * (schmal ? 0.3 : 0.32);
    Jahr.himmel(c, b, Jahr.hitze);
    Jahr.sonne(c, Offset(b.breit * 0.14, -b.hoch * 0.84), 5.4);
    Jahr.wolke(c, Offset(b.breit * 0.4 - weg * 0.05, -b.hoch * 0.76 + weg * 0.03), 1.3);
    // Das Tal bleibt unten, mitsamt Bahnhof und Zug.
    c
      ..save()
      ..translate(0, 10 + weg * 0.12);
    _berge(c, b, weg * 0.4, -6);
    c.drawRect(Rect.fromLTRB(-60, -8, b.breit + 60, 80), Paint()..color = const Color(0xFF9CBB5E));
    for (var i = 0; i < 7; i++) {
      final x = 4.0 + i * 6.4 - weg * 0.1;
      c
        ..drawRect(Rect.fromLTRB(x, -9, x + 4, -5.6), Paint()..color = const [_papier, Color(0xFFE6CFA4), Color(0xFFD9A98C)][i % 3])
        ..drawPath(Path()..moveTo(x - 0.6, -9)..lineTo(x + 2, -11.4)..lineTo(x + 4.6, -9)..close(), Paint()..color = const Color(0xFFA8604A));
    }
    c.restore();
    // Oben die Burg. Sie sieht jedes Mal gleich weit weg aus, und dann ist sie da.
    final nah = Curves.easeIn.transform(u), ziel = Offset(dx + (b.breit - dx) * (schmal ? 0.6 : 0.62), 0);
    final by = -steil * (ziel.dx - dx) - (1 - nah) * (schmal ? 26 : 14) + 1;
    // Der Hang.
    double y(double x) => 1 - (x - dx) * steil;
    c.drawPath(Path()..moveTo(-60, y(-60) - 6)..quadraticBezierTo(b.breit * 0.4, y(b.breit * 0.4) - 10 - 6 * (1 - nah), b.breit + 60, by - 6)..lineTo(b.breit + 60, b.tief + 60)..lineTo(-60, b.tief + 60)..close(), Paint()..color = const Color(0xFF7FA653));
    final bg = 0.42 + (schmal ? 0.56 : 0.72) * nah;
    c.drawPath(Path()..moveTo(ziel.dx - 21 * bg, by - 0.4)..lineTo(ziel.dx + 23 * bg, by - 0.4)..lineTo(ziel.dx + 30 * bg, by + 60)..lineTo(ziel.dx - 44 * bg, by + 60)..lineTo(ziel.dx - 31 * bg, by + 15 * bg)..lineTo(ziel.dx - 27 * bg, by + 11 * bg)..close(), Paint()..color = mische(const Color(0xFF8C8578), const Color(0xFFBFD6DE), 0.3 * (1 - nah)));
    _burg(c, Offset(ziel.dx, by), bg, fern: 0.3 * (1 - nah));
    c.drawPath(Path()..moveTo(-60, y(-60))..lineTo(b.breit + 60, y(b.breit + 60))..lineTo(b.breit + 60, b.tief + 60)..lineTo(-60, b.tief + 60)..close(), Paint()..color = const Color(0xFF6E964A));
    // Der Weg.
    c
      ..save()
      ..translate(dx, 1)
      ..rotate(-math.atan(steil));
    verlauf(c, Rect.fromLTRB(-90, 0, b.breit + 60, 9), const [Color(0xFFD9C49A), Color(0xFFB39A6C)]);
    for (var i = -12; i < b.breit / 6 + 6; i++) {
      final x = i * 7.0 - (weg * 1.04) % 7, z = i + (weg * 1.04 / 7).floor();
      c.drawOval(Rect.fromCenter(center: Offset(x + 3 * wuerfel(z), 2 + 5 * wuerfel(z + 5)), width: 2 + wuerfel(z + 1), height: 0.9), Paint()..color = const Color(0xFF9A8258));
    }
    c.drawRect(Rect.fromLTRB(-90, 9, b.breit + 60, 90), Paint()..color = const Color(0xFF5E8440));
    c.restore();
    void amHang(double welt, void Function(Offset o) male) {
      final x = welt - weg;
      if (x > -20 && x < b.breit + 20) male(Offset(x, y(x)));
    }

    for (var i = 0; i < 9; i++) {
      amHang(-6.0 + i * 23 + 6 * wuerfel(i), (o) => c.drawPath(Path()..moveTo(o.dx - 4.6, o.dy)..lineTo(o.dx, o.dy - 17 - 5 * wuerfel(i + 4))..lineTo(o.dx + 4.6, o.dy - 1)..close(), Paint()..color = i.isEven ? const Color(0xFF3F6E4A) : const Color(0xFF4C7E50)));
    }
    for (var x = dx + 16; x < weit + dx; x += schmal ? 42 : 46) {
      amHang(x, (o) => _laterne(c, o, gross: true, an: 0));
    }
    // Eine Ziege steht schon oben und versteht das Problem nicht.
    amHang(weit + dx + (schmal ? 19 : 25), (o) => _ziege(c, o + const Offset(0, 1), t));
    final muede = sanft(u, 0.25, 0.8), schnauft = math.sin(t * (2 + 3 * muede));
    c
      ..save()
      ..translate(dx, 3.4);
    _du.male(c, weg: weg * 0.9, tempo: a.tempo * (0.8 - 0.25 * muede), licht: 1, zeit: t, beugt: 0.1 + 0.16 * muede + 0.03 * schnauft * muede, nickt: 0.02 - 0.1 * sanft(f, 0.4, 1), hand: a.tempo < 0.2 && muede > 0.3 && f < 0.8 ? const Offset(3.4, -10.6) : null);
    // Etwas Ordentliches: eine Fliege.
    c
      ..translate(0, -11)
      ..rotate(0.1 + 0.16 * muede + 0.03 * schnauft * muede)
      ..translate(0, 11)
      ..drawPath(Path()..moveTo(1.4, -20.6)..lineTo(3.4, -21.6)..lineTo(3.4, -19.6)..close(), Paint()..color = const Color(0xFFD7AE5C))
      ..drawPath(Path()..moveTo(1.4, -20.6)..lineTo(-0.4, -21.4)..lineTo(-0.4, -19.8)..close(), Paint()..color = const Color(0xFFD7AE5C))
      ..restore();
    if (muede > 0.3) {
      for (var i = 0; i < 3; i++) {
        final v = (t * 0.9 + i / 3) % 1;
        c.drawPath(Path()..moveTo(dx - 3 - 6 * v, -23 - 6 * v)..quadraticBezierTo(dx - 2 - 6 * v, -21 - 6 * v, dx - 3 - 6 * v, -20.4 - 6 * v)..quadraticBezierTo(dx - 4 - 6 * v, -21 - 6 * v, dx - 3 - 6 * v, -23 - 6 * v)..close(), Paint()..color = const Color(0xFF9CD0EA).withValues(alpha: (1 - v) * muede));
      }
    }
  }

  static void _ziege(Canvas c, Offset o, double t) {
    final w = Paint()..color = const Color(0xFFF7F0DF), kaut = 0.3 * math.sin(t * 6);
    for (final x in const [-3.4, -2.2, 2.0, 3.2]) {
      c.drawLine(o + Offset(x, -5), o + Offset(x, x > 0 ? -1 : 0.4), strich(const Color(0xFFE0D4BA), 0.9));
    }
    c
      ..drawRRect(RRect.fromLTRBR(o.dx - 4.6, o.dy - 9, o.dx + 4, o.dy - 4.4, const Radius.circular(2)), w)
      ..drawPath(Path()..moveTo(o.dx - 4, o.dy - 8)..lineTo(o.dx - 6.4, o.dy - 13)..lineTo(o.dx - 3.4, o.dy - 13)..lineTo(o.dx - 1.6, o.dy - 8.6)..close(), w)
      ..drawRRect(RRect.fromLTRBR(o.dx - 9.4, o.dy - 14, o.dx - 3.6, o.dy - 11.2, const Radius.circular(1.2)), w)
      ..drawLine(o + Offset(-9, -11.6 + kaut), o + Offset(-6.6, -11 + kaut), strich(const Color(0xFFE0D4BA), 0.8))
      ..drawPath(Path()..moveTo(o.dx - 4.6, o.dy - 13.6)..quadraticBezierTo(o.dx - 4, o.dy - 17, o.dx - 1.6, o.dy - 17.4), strich(const Color(0xFF8A7A5A), 0.7))
      ..drawPath(Path()..moveTo(o.dx - 8, o.dy - 11)..lineTo(o.dx - 7.4, o.dy - 8.4)..lineTo(o.dx - 6.6, o.dy - 11)..close(), w)
      ..drawCircle(o + const Offset(-6.6, -13), 0.35, Paint()..color = const Color(0xFF221C1C))
      ..drawLine(o + const Offset(4, -8), o + Offset(5.4, -9.6 + 0.4 * math.sin(t * 8)), strich(const Color(0xFFF7F0DF), 1));
  }
}
