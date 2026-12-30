import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Sendeschluss, Januar 1961: mit einer Seilbahn hinauf, die nur Kulissen befördert, dreimal guter Rat, auf den niemand
/// hört, ein Klappstuhl mit eigenem Willen und ein junger Mann, der das Licht ausmacht.
class AnkunftSendeschluss extends Ankunftsbild {
  AnkunftSendeschluss(super.look);

  static const _tal = 0, _fahrt = 1, _rat = 2, _stuhl = 3;

  @override
  List<String> get atmo => const ['atmo_wind', 'atmo_mast', 'atmo_studio'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.3,
      tat: Tat.tippen((l) => l.ankunft_ss_einsteigen, Icons.login_rounded, mal: 1, ab: 1.2, klang: (_) => Klang.instanz.einmal('szene_gondelan', laut: 0.7, nach: const Duration(milliseconds: 700))),
    ),
    Augenblick(
      zeile: 1,
      nach: 1.2,
      schnitt: true,
      klang: () => Klang.instanz.einmal('ankunft_seilbahn', laut: 0.8),
      tat: Tat.halten((l) => l.ankunft_ss_hinauf, Icons.arrow_upward_rounded, dauer: 8, klang: (n) {
        if (n == 10) Klang.instanz.spiele('ankunft_stuetze', laut: 0.8);
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 2.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_ss_raten, Icons.campaign_outlined, mal: 3, pause: 2.5, ab: 1.8, klang: (n) {
        Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.7);
        Klang.instanz.spiele(const ['tisch_glocke', 'hand_blatt', 'hand_streichen'][n - 1], varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 1500));
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 6.4,
      tat: Tat.tippen((l) => l.ankunft_ss_stuhl, Icons.event_seat_outlined, mal: 3, pause: 1.35, ab: 0.8, klang: (n) {
        Klang.instanz.einmal(n < 3 ? 'szene_klappeinmal' : 'szene_klappstuhl', laut: 0.8);
        if (n == 3) Klang.instanz.einmal('szene_lampenaus28', laut: 0.8, nach: const Duration(milliseconds: 3400));
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  late final _duDrin = Fussgaenger(look, karton: false, schal: false);
  static Fussgaenger _wer(String mantel, String haar, String haut, [String hut = 'none', String kleid = 'suit']) => Fussgaenger(LookDef(coat: mantel, hair: haar, skin: haut, hat: hut, outfit: kleid), karton: false, schal: false);
  static final _regie = _wer('#4c5668', '#6f6a66', '#e9c5a9'), _kamera = _wer('#5c6b4a', '#5a4630', '#e2b893', 'cap'), _inspektor = _wer('#b59a6a', '#3b2a1e', '#ecccae', 'bowler');
  static final _besen = _wer('#6a5a8a', '#dcdcdc', '#eac3a6', 'beret'), _licht = _wer('#c06a3a', '#1f1a17', '#cf9a6c');

  static const _stahl = Color(0xFF39454F), _dunkel = Color(0xFF1B232C), _eis = Color(0xFFDDEFF6), _rot = Color(0xFFE2453C), _warm = Color(0xFFFFE2A0);
  static final _gipfel = aufnahme(_maleGipfel);
  static final _tannen = aufnahme(_maleTannen);
  static final _ladung = aufnahme(_maleLadung);
  static final _kulisse = aufnahme(_maleKulisse);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    if (a.i <= _fahrt) {
      _maleBerg(c, s, a);
    } else {
      _maleStudio(c, s, a);
    }
  }

  // ------------------------------------------------------------------ Die Seilbahn

  /// Steigung des Seils und wie weit die Fahrt geht.
  static const _steigung = 0.7, _strecke = 190.0;

  void _maleBerg(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 72), schmal = s.width < s.height, t = a.zeit, w = a.anteil(_fahrt), px = w * _strecke, py = px * _steigung, xG = b.breit * (schmal ? 0.68 : 0.5);
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, b.tief + 1), [mische(const Color(0xFF6C7F92), const Color(0xFF3C4A60), w), mische(const Color(0xFFA9B8C4), const Color(0xFF76879A), w), const Color(0xFFD3DCE2)], const [0, 0.5, 1]);
    c
      ..save()
      ..translate(b.breit * 0.5 - 130 - w * 16, 6 + w * 30)
      ..drawPicture(_gipfel)
      ..restore()
      ..save()
      ..translate(-((px * 0.42) % 60) - 30, 12 + py * 0.5)
      ..drawPicture(_tannen)
      ..restore();
    // Wolkenbänke ziehen durch.
    for (var i = 0; i < 4; i++) {
      final x = (i * 53.0 - px * 0.7 + t * 2) % (b.breit + 90) - 45, y = -b.hoch * 0.2 + (i * 37.0 + py * 0.8) % (b.hoch + 40) - 40;
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 52, height: 7), Paint()..color = const Color(0x40F4F8FA));
      c.drawOval(Rect.fromCenter(center: Offset(x + 13, y - 3), width: 34, height: 7), Paint()..color = const Color(0x40F4F8FA));
    }

    // Das Seil läuft durch das ganze Bild, daran hängen Zapfen.
    const oben = -52.0;
    final links = Offset(-2, oben + (xG + 2) * _steigung), rechts = Offset(b.breit + 2, oben - (b.breit + 2 - xG) * _steigung);
    _bergstation(c, Offset(xG + 24 + _strecke - px, 0 - _strecke * _steigung + py), t);
    _stuetze(c, Offset(xG + 98 - px, oben - (98 - px) * _steigung));
    c.drawLine(links, rechts, strich(_dunkel, 0.7));
    for (var i = 0; i < 40; i++) {
      final x = ((i * 9.0 - px) % 360) - 8;
      if (x > b.breit) continue;
      final y = oben + (xG - x) * _steigung, l = (0.6 + 2.6 * wuerfel(i)) * (0.25 + 0.75 * w);
      c.drawPath(Path()..moveTo(x - 0.4, y + 0.3)..lineTo(x + 0.4, y + 0.3)..lineTo(x, y + 0.3 + l)..close(), Paint()..color = _eis);
    }
    _talstation(c, b, Offset(xG - px, py), t);

    // Der Einstieg: ein Satz, und du stehst zwischen einem Leuchtturm und zwanzig Mittagessen.
    final drin = a.i == _fahrt ? 1.0 : a.mal > 0 ? sanft(a.seit, 0.1, 0.85) : 0.0;
    final schwingt = 0.018 * math.sin(t * 1.6) + (a.i == _tal && a.mal > 0 ? 0.05 * stoss(a.seit - 0.7, 0.9) * math.sin(a.seit * 9) : 0) + 0.05 * a.tempo * math.sin(t * 2.7) + (w > 0.47 && w < 0.62 ? 0.07 * math.sin(t * 13) : 0);
    c
      ..save()
      ..translate(xG, oben)
      ..rotate(schwingt)
      ..translate(0, -oben)
      ..drawPicture(_ladung);
    if (drin >= 1) _ich(c, const Offset(-7, -1.6), a, w, t);
    _korb(c, w);
    c.restore();
    if (drin < 1) {
      final o = Offset.lerp(Offset(xG - 27, 1.2), Offset(xG - 7, -1.6), drin)!;
      _ich(c, o.translate(0, -7 * math.sin(drin * math.pi)), a, w, t);
    }
    _regen(c, b, t, 0.35 + 0.65 * w);
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  void _ich(Canvas c, Offset o, Ankunftsstand a, double w, double t) {
    final haelt = a.i == _fahrt;
    c
      ..save()
      ..translate(o.dx, o.dy);
    _du.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.75,
      zeit: t,
      nickt: a.i == _tal && a.mal == 0 ? -0.12 : 0.05 * math.sin(t * 2),
      // Mit einer Hand am Geländer, mit der anderen am Hut.
      hand: haelt ? Offset(3.2, -13 + 0.3 * math.sin(t * 9)) : null,
      andere: haelt && (a.tempo > 0.2 || w > 0.45 && w < 0.65) ? const Offset(1.2, -26.6) : null,
      amKopf: (c) => c.drawCircle(const Offset(2.75, 0.35), 0.5, Paint()..color = _rot.withValues(alpha: 0.3 + 0.5 * w)),
    );
    // Eiszapfen an der Krempe.
    if (w > 0.15) {
      for (var i = 0; i < 4; i++) {
        final x = -2.6 + i * 2.1, l = 1.7 * (w - 0.15) * (0.6 + 0.6 * wuerfel(i));
        c.drawPath(Path()..moveTo(x - 0.25, -25)..lineTo(x + 0.25, -25)..lineTo(x, -25 + l)..close(), Paint()..color = _eis);
      }
    }
    final h = (t * 0.45) % 1;
    schein(c, Offset(4.4 + h * 5, -23 - h * 2), 1.3 + h * 3, const Color(0xFFFFFFFF), 0.5 * (1 - h));
    c.restore();
  }

  static void _maleGipfel(Canvas c) {
    const fern = Color(0xFF8C9DAE), nah = Color(0xFF6B7E92), schnee = Color(0xFFEAF1F5);
    void berg(double x, double br, double h, Color f) {
      c
        ..drawPath(Path()..moveTo(x - br, 60)..lineTo(x - br * 0.4, -h * 0.55)..lineTo(x, -h)..lineTo(x + br * 0.34, -h * 0.6)..lineTo(x + br, 60)..close(), Paint()..color = f)
        ..drawPath(Path()..moveTo(x, -h)..lineTo(x - br * 0.4, -h * 0.55)..lineTo(x - br * 0.22, -h * 0.62)..lineTo(x - br * 0.12, -h * 0.5)..lineTo(x + br * 0.02, -h * 0.66)..lineTo(x + br * 0.14, -h * 0.54)..lineTo(x + br * 0.34, -h * 0.6)..close(), Paint()..color = schnee);
    }

    berg(30, 60, 46, fern);
    berg(206, 64, 52, fern);
    c.drawPath(huegel(-40, 330, 4, 7, 23, 2), Paint()..color = nah);
    c.drawRect(const Rect.fromLTRB(-40, 1, 330, 90), Paint()..color = nah);
    berg(96, 74, 62, nah);
    berg(170, 56, 40, nah);
    berg(260, 60, 44, nah);
  }

  static void _maleTannen(Canvas c) {
    for (var i = 0; i < 40; i++) {
      final x = i * 7.5, y = 22 - 16 * wuerfel((i % 8) + 0.4), g = 0.7 + 0.6 * wuerfel(i % 8 + 5);
      for (final (dy, br) in const [(0.0, 4.6), (-5.0, 3.6), (-9.4, 2.4)]) {
        c
          ..drawPath(Path()..moveTo(x - br * g, y + dy * g)..lineTo(x, y + (dy - 7.4) * g)..lineTo(x + br * g, y + dy * g)..close(), Paint()..color = const Color(0xFF3E5560))
          ..drawPath(Path()..moveTo(x - br * g, y + dy * g)..lineTo(x, y + (dy - 7.4) * g)..lineTo(x - br * g * 0.1, y + (dy - 2.4) * g)..close(), Paint()..color = const Color(0xFFC6D6DE));
      }
      c.drawRect(Rect.fromLTRB(x - 9, y + 3, x + 9, y + 90), Paint()..color = const Color(0xFF9FB2BE));
    }
  }

  static void _stuetze(Canvas c, Offset o) {
    if (o.dx < -14 || o.dy > 90) return;
    c
      ..drawPath(Path()..moveTo(o.dx - 1.4, o.dy + 1)..lineTo(o.dx - 7, o.dy + 120)..moveTo(o.dx + 1.4, o.dy + 1)..lineTo(o.dx + 7, o.dy + 120), strich(_stahl, 1.6))
      ..drawRect(Rect.fromLTRB(o.dx - 8, o.dy - 1, o.dx + 8, o.dy + 1.4), Paint()..color = _stahl);
    for (var i = 0; i < 12; i++) {
      final y = o.dy + 8 + i * 9, v = 1.4 + i * 0.48;
      c.drawPath(Path()..moveTo(o.dx - v, y)..lineTo(o.dx + v + 0.4, y + 9)..moveTo(o.dx + v, y)..lineTo(o.dx - v - 0.4, y + 9), strich(_stahl, 0.7));
    }
    for (final x in const [-4.0, 0.0, 4.0]) {
      c.drawCircle(o + Offset(x, -1.2 - x * _steigung * 0.4), 1.3, Paint()..color = _dunkel);
    }
  }

  /// Unten: ein Holzhaus, ein Bahnsteig und ein Schild, das man für einen Scherz halten kann. [o] ist, wo der Korb hing.
  static void _talstation(Canvas c, Buehne b, Offset o, double t) {
    if (o.dy > b.tief + 60) return;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(const Rect.fromLTRB(-160, 1, -13, 80), Paint()..color = const Color(0xFF7D8C97))
      ..drawRect(const Rect.fromLTRB(-160, 0.4, -12, 3), Paint()..color = const Color(0xFFE9F1F5));
    // Haus mit Rad.
    c
      ..drawRect(const Rect.fromLTRB(-116, -34, -52, 1), Paint()..color = const Color(0xFF7A5238))
      ..drawPath(Path()..moveTo(-122, -32)..lineTo(-84, -50)..lineTo(-46, -32)..lineTo(-46, -29.6)..lineTo(-84, -47)..lineTo(-122, -29.6)..close(), Paint()..color = const Color(0xFFE9F1F5))
      ..drawPath(Path()..moveTo(-118, -31)..lineTo(-84, -47)..lineTo(-50, -31)..close(), Paint()..color = const Color(0xFF5C3B28));
    for (var x = -114.0; x < -52; x += 4) {
      c.drawLine(Offset(x, -30), Offset(x, 0), strich(const Color(0x44301A10), 0.4));
    }
    for (final x in const [-104.0, -72.0]) {
      schein(c, Offset(x + 4, -17), 12, _warm, 0.4);
      c
        ..drawRect(Rect.fromLTRB(x - 1, -23, x + 9, -11), Paint()..color = const Color(0xFFF1E9DA))
        ..drawRect(Rect.fromLTRB(x, -22, x + 8, -12), Paint()..color = const Color(0xFFFFDF9A))
        ..drawRect(Rect.fromLTRB(x + 3.7, -22, x + 4.3, -12), Paint()..color = const Color(0xFFF1E9DA));
    }
    // Das Schild: Kiste ja, Lampe ja, Suppe ja. Mensch nein, der nimmt die Straße.
    c
      ..drawRect(const Rect.fromLTRB(-43.6, -10, -42.4, 1), Paint()..color = _stahl)
      ..drawRect(const Rect.fromLTRB(-34.6, -10, -33.4, 1), Paint()..color = _stahl)
      ..drawRRect(RRect.fromLTRBR(-49, -38, -28, -9, const Radius.circular(1.6)), Paint()..color = const Color(0xFFF7F3E6))
      ..drawRRect(RRect.fromLTRBR(-48.2, -37.2, -28.8, -9.8, const Radius.circular(1.2)), strich(_dunkel, 0.5))
      ..drawLine(const Offset(-47.6, -24), const Offset(-29.4, -24), strich(_dunkel, 0.4));
    const gruen = Color(0xFF3F9A5C), schwarz = _dunkel;
    c
      ..drawRect(const Rect.fromLTRB(-46.6, -32, -41.8, -27.4), Paint()..color = const Color(0xFFC08A4E))
      ..drawPath(Path()..moveTo(-46.6, -32)..lineTo(-41.8, -27.4)..moveTo(-41.8, -32)..lineTo(-46.6, -27.4), strich(const Color(0xFF7A5030), 0.4))
      ..drawCircle(const Offset(-37.6, -30.6), 1.9, Paint()..color = const Color(0xFFFFD35C))
      ..drawRect(const Rect.fromLTRB(-38.4, -28.9, -36.8, -27.4), Paint()..color = schwarz)
      ..drawPath(Path()..moveTo(-34.6, -30.4)..lineTo(-29.8, -30.4)..quadraticBezierTo(-30.2, -27.4, -32.2, -27.4)..quadraticBezierTo(-34.2, -27.4, -34.6, -30.4)..close(), Paint()..color = const Color(0xFF4C86B8))
      ..drawPath(Path()..moveTo(-46, -34.8)..lineTo(-44.8, -33.6)..lineTo(-42.6, -36.2), strich(gruen, 0.8))
      ..drawPath(Path()..moveTo(-39.2, -34.8)..lineTo(-38, -33.6)..lineTo(-35.8, -36.2), strich(gruen, 0.8))
      ..drawPath(Path()..moveTo(-33.8, -34.8)..lineTo(-32.6, -33.6)..lineTo(-30.4, -36.2), strich(gruen, 0.8))
      ..drawCircle(const Offset(-43.6, -20.4), 1.5, Paint()..color = schwarz)
      ..drawRRect(RRect.fromLTRBR(-45.3, -18.4, -41.9, -12, const Radius.circular(1.2)), Paint()..color = schwarz)
      ..drawLine(const Offset(-47, -12.4), const Offset(-40.2, -21.6), strich(_rot, 1.1))
      // Pfeil zur Straße in Schlangenlinien.
      ..drawPath(Path()..moveTo(-37, -12.6)..cubicTo(-30, -13.6, -39, -16.6, -33, -18)..cubicTo(-30.6, -18.6, -33, -20.6, -31.4, -21.6), strich(schwarz, 1.3))
      ..drawPath(Path()..moveTo(-33.4, -20.6)..lineTo(-30.8, -22.4)..lineTo(-30.4, -19.2), strich(schwarz, 0.9));
    c.restore();
  }

  /// Oben: das Sendehaus mit Mast. [o] ist die Kante seines Bahnsteigs.
  static void _bergstation(Canvas c, Offset o, double t) {
    if (o.dy < -170) return;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawPath(Path()..moveTo(-4, 2)..lineTo(160, 2)..lineTo(160, 120)..lineTo(22, 120)..lineTo(10, 60)..close(), Paint()..color = const Color(0xFF66788A))
      ..drawRect(const Rect.fromLTRB(-5, 0.4, 160, 3.6), Paint()..color = const Color(0xFFE9F1F5))
      ..drawRect(const Rect.fromLTRB(16, -32, 120, 1), Paint()..color = const Color(0xFF8E9AA0))
      ..drawRect(const Rect.fromLTRB(13, -35, 123, -31.6), Paint()..color = const Color(0xFFE9F1F5));
    for (var i = 0; i < 5; i++) {
      final x = 38.0 + i * 16;
      c
        ..drawRect(Rect.fromLTRB(x, -25, x + 10, -13), Paint()..color = const Color(0xFFFFDF9A))
        ..drawRect(Rect.fromLTRB(x + 4.6, -25, x + 5.4, -13), Paint()..color = const Color(0xFF6C7880));
    }
    c
      ..drawRect(const Rect.fromLTRB(20, -21, 31, 1), Paint()..color = const Color(0xFF3C5A6A))
      ..drawCircle(const Offset(29, -10), 0.7, Paint()..color = const Color(0xFFFFD35C))
      ..drawPath(Path()..moveTo(66, -35)..lineTo(70, -86)..lineTo(74, -35), strich(_rot, 1.1))
      ..drawPath(Path()..moveTo(66.6, -44)..lineTo(72.6, -52)..lineTo(68, -60)..lineTo(71.6, -68)..lineTo(69, -76)..moveTo(73.4, -44)..lineTo(67.4, -52)..lineTo(72, -60)..lineTo(68.6, -68), strich(const Color(0xFFF7F3E6), 0.7));
    final an = math.sin(t * 3) > 0;
    if (an) schein(c, const Offset(70, -87), 9, _rot, 0.7);
    c.drawCircle(const Offset(70, -87), 1.2, Paint()..color = an ? const Color(0xFFFF8A7A) : const Color(0xFF7A2A26));
    for (var i = 0; i < 3; i++) {
      final r = (t * 0.5 + i / 3) % 1;
      c.drawArc(Rect.fromCircle(center: const Offset(70, -87), radius: 6 + r * 20), -2.6, 2.1, false, strich(Color.fromRGBO(255, 255, 255, 0.5 * (1 - r)), 0.6));
    }
    c.restore();
  }

  /// Hinten im Korb: ein Leuchtturm aus Pappe, eine Wolke am Stiel, Glühbirnen und zwanzig Henkelmänner.
  static void _maleLadung(Canvas c) {
    c
      ..drawRect(const Rect.fromLTRB(-16, -38, -14.8, 0), Paint()..color = _stahl)
      ..drawRect(const Rect.fromLTRB(14.8, -38, 16, 0), Paint()..color = _stahl)
      // Leuchtturm.
      ..drawPath(Path()..moveTo(1.4, -1)..lineTo(3, -27)..lineTo(9, -27)..lineTo(10.6, -1)..close(), Paint()..color = const Color(0xFFF7F3E6))
      ..drawPath(Path()..moveTo(1.8, -7)..lineTo(2.2, -13)..lineTo(9.8, -13)..lineTo(10.2, -7)..close(), Paint()..color = _rot)
      ..drawPath(Path()..moveTo(2.6, -19)..lineTo(2.9, -25)..lineTo(9.1, -25)..lineTo(9.4, -19)..close(), Paint()..color = _rot)
      ..drawRect(const Rect.fromLTRB(3.4, -31, 8.6, -27), Paint()..color = const Color(0xFFFFE08A))
      ..drawPath(Path()..moveTo(2.6, -31)..lineTo(6, -34.6)..lineTo(9.4, -31)..close(), Paint()..color = _dunkel)
      // Man sieht die Latte dahinter.
      ..drawLine(const Offset(11, -1), const Offset(8.6, -20), strich(const Color(0xFFC79A62), 0.9))
      // Wolke am Stiel.
      ..drawLine(const Offset(-13, 0), const Offset(-12.4, -26), strich(const Color(0xFFC79A62), 0.7));
    for (final (x, y, r) in const [(-14.4, -28.0, 2.6), (-11.4, -30.0, 3.4), (-8.4, -28.2, 2.6)]) {
      c.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xFFF1F6F8));
    }
    c.drawRect(const Rect.fromLTRB(-14.6, -28.6, -8.2, -25.6), Paint()..color = const Color(0xFFF1F6F8));
    // Dach, Arm, Rolle.
    c
      ..drawRRect(RRect.fromLTRBR(-18, -40, 18, -37.4, const Radius.circular(1)), Paint()..color = const Color(0xFFB8433A))
      ..drawRRect(RRect.fromLTRBR(-18, -41.4, 18, -39.4, const Radius.circular(1)), Paint()..color = const Color(0xFFEFF6F9))
      ..drawLine(const Offset(0, -40), const Offset(0, -51), strich(_stahl, 1.7))
      ..drawCircle(const Offset(0, -52.4), 2.6, Paint()..color = _dunkel)
      ..drawCircle(const Offset(0, -52.4), 1.1, Paint()..color = const Color(0xFFB9C6CC));
  }

  static void _korb(Canvas c, double w) {
    // Vorn: Kiste mit Birnen, Henkelmänner, Geländer.
    c
      ..drawRect(const Rect.fromLTRB(-1.8, -6.6, 5.4, -1), Paint()..color = const Color(0xFFC08A4E))
      ..drawRect(const Rect.fromLTRB(-1.8, -4.4, 5.4, -3.8), Paint()..color = const Color(0xFF8A5C32));
    for (var i = 0; i < 4; i++) {
      c.drawCircle(Offset(-0.6 + i * 1.7, -7.6 - (i % 2) * 0.5), 1, Paint()..color = const Color(0xFFFFE9A6));
    }
    for (var i = 0; i < 10; i++) {
      final x = 7.4 + (i % 3) * 2.8, y = -1.2 - (i ~/ 3) * 2.8;
      c
        ..drawRRect(RRect.fromLTRBR(x - 1.2, y - 2.3, x + 1.2, y, const Radius.circular(0.4)), Paint()..color = i.isEven ? const Color(0xFFC9D5DB) : const Color(0xFFAABAC2))
        ..drawRect(Rect.fromLTRB(x - 1.3, y - 1.4, x + 1.3, y - 1.1), Paint()..color = const Color(0xFF6E7F88));
    }
    c
      ..drawRect(const Rect.fromLTRB(-18, -1.6, 18, 1), Paint()..color = _stahl)
      ..drawRect(const Rect.fromLTRB(-18, -11.4, 18, -10.2), Paint()..color = _stahl);
    for (var i = 0; i < 9; i++) {
      c.drawRect(Rect.fromLTWH(-17.6 + i * 4.3, -11, 0.7, 10), Paint()..color = _stahl);
    }
    for (var i = 0; i < 13; i++) {
      final x = -17 + i * 2.8, l = (0.5 + 3.4 * wuerfel(i + 3)) * w;
      c
        ..drawPath(Path()..moveTo(x - 0.4, 1)..lineTo(x + 0.4, 1)..lineTo(x, 1 + l)..close(), Paint()..color = _eis)
        ..drawPath(Path()..moveTo(x - 0.35, -37.6)..lineTo(x + 0.35, -37.6)..lineTo(x, -37.6 + l * 0.8)..close(), Paint()..color = _eis);
    }
  }

  static void _regen(Canvas c, Buehne b, double t, double wie) {
    final h = b.hoch + b.tief, p = <Offset>[];
    for (var i = 0; i < (110 * wie).round(); i++) {
      final y = (wuerfel(i) * h + t * (70 + 40 * wuerfel(i + 4))) % h - b.hoch, x = (wuerfel(i + 300) * (b.breit + 30) - t * 16 - y * 0.24) % (b.breit + 20) - 10, l = 2 + 1.6 * wuerfel(i + 8);
      p
        ..add(Offset(x, y))
        ..add(Offset(x - l * 0.24, y + l));
    }
    c.drawPoints(ui.PointMode.lines, p, strich(const Color(0x8CF2FAFF), 0.28));
  }

  // ------------------------------------------------------------------ Das Studio

  void _maleStudio(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 72), schmal = s.width < s.height, t = a.zeit, fertig = a.fertigHer(_stuhl), aus = fertig < 0 ? -1.0 : fertig - 3.4;
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, 1), const [Color(0xFF141B24), Color(0xFF2A3743), Color(0xFF3A4A56)], const [0, 0.6, 1]);
    verlauf(c, Rect.fromLTRB(0, 0, b.breit, b.tief + 1), const [Color(0xFF5B6871), Color(0xFF333D46), Color(0xFF141A20)], const [0, 0.35, 1]);
    // Die Kulisse steht rechts, davor wird gedreht. Beim Klappstuhl rückt sie nach links weg.
    final xS = b.breit * (schmal ? 0.62 : 0.6), x0 = b.breit * (schmal ? 0.17 : 0.2);
    c
      ..save()
      ..translate(xS, 0)
      ..drawPicture(_kulisse)
      ..restore();
    // Schiene mit Scheinwerfern. Sie gehen am Ende einer nach dem anderen aus.
    final viele = schmal ? 5 : 9, y0 = -math.min(b.hoch - 7, 60.0);
    c.drawRect(Rect.fromLTRB(-1, y0 - 2, b.breit + 1, y0 - 0.8), Paint()..color = const Color(0xFF0E141A));
    for (var i = 0; i < viele; i++) {
      final an = aus < (i + 1) * 0.3, x = b.breit * (i + 0.5) / viele, ziel = Offset(x + (xS - x) * 0.3, 1);
      if (an) {
        c.drawPath(Path()..moveTo(x - 1.6, y0 + 5)..lineTo(x + 1.6, y0 + 5)..lineTo(ziel.dx + 13, 1)..lineTo(ziel.dx - 13, 1)..close(), Paint()..shader = ui.Gradient.linear(Offset(x, y0 + 4), ziel, const [Color(0x52FFF0C4), Color(0x0AFFF0C4)]));
      }
      c
        ..save()
        ..translate(x, y0)
        ..rotate((x - ziel.dx) * 0.012)
        ..drawRect(const Rect.fromLTRB(-0.4, -1, 0.4, 2), Paint()..color = const Color(0xFF0E141A))
        ..drawPath(Path()..moveTo(-1.9, 1.4)..lineTo(1.9, 1.4)..lineTo(2.7, 5.6)..lineTo(-2.7, 5.6)..close(), Paint()..color = const Color(0xFF1C262F))
        ..drawRect(const Rect.fromLTRB(-2.5, 5, 2.5, 5.9), Paint()..color = an ? const Color(0xFFFFF7DC) : const Color(0xFF2C3740))
        ..restore();
    }
    if (a.i == _rat) {
      _dreh(c, b, a, xS, x0, schmal, t);
    } else {
      _klappstuhl(c, b, a, xS, x0, schmal, t, aus, viele);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Kreidefelsen, Mond und Meer auf Pappe. Hinten sieht man, dass es Latten sind.
  static void _maleKulisse(Canvas c) {
    c
      ..drawLine(const Offset(34, 0), const Offset(30, -34), strich(const Color(0xFFB98A54), 1.2))
      ..drawLine(const Offset(-33, 0), const Offset(-29, -34), strich(const Color(0xFFB98A54), 1.2));
    const r = Rect.fromLTRB(-30, -44, 31, 0);
    c
      ..drawRect(r.inflate(0.8), Paint()..color = const Color(0xFFB98A54))
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF2E4A6B), Color(0xFF6F93A8), Color(0xFFB9CBD0)]);
    c
      ..drawCircle(const Offset(-16, -34), 4.4, Paint()..color = const Color(0xFFF6F0D8))
      ..drawRect(const Rect.fromLTRB(-30, -12, 31, 0), Paint()..color = const Color(0xFF3E6A7E));
    for (var i = 0; i < 9; i++) {
      c.drawPath(Path()..moveTo(-29 + i * 7, -9.4 + (i % 3) * 2.6)..quadraticBezierTo(-27 + i * 7, -10.6 + (i % 3) * 2.6, -25 + i * 7, -9.4 + (i % 3) * 2.6), strich(const Color(0x99DCEBF0), 0.5));
    }
    c
      ..drawPath(Path()..moveTo(31, -34)..lineTo(20, -33)..lineTo(13, -30)..lineTo(11, -24)..lineTo(6, -20)..lineTo(5, -12)..lineTo(1, -8)..lineTo(31, -8)..close(), Paint()..color = const Color(0xFFF1F0E6))
      ..drawPath(Path()..moveTo(31, -34)..lineTo(20, -33)..lineTo(13, -30)..lineTo(15, -28.6)..lineTo(31, -30)..close(), Paint()..color = const Color(0xFF6E8F5C));
    for (final (x, y) in const [(16.0, -24.0), (22.0, -20.0), (12.0, -15.0), (25.0, -14.0)]) {
      c.drawLine(Offset(x, y), Offset(x - 0.8, y + 5), strich(const Color(0xFFC3C6BC), 0.7));
    }
    c
      ..drawRect(const Rect.fromLTRB(23, -42, 27, -33), Paint()..color = const Color(0xFFF7F3E6))
      ..drawRect(const Rect.fromLTRB(23, -39.4, 27, -36.6), Paint()..color = _rot)
      ..drawRect(const Rect.fromLTRB(23.6, -44, 26.4, -42), Paint()..color = const Color(0xFFFFE08A))
      ..restore();
    // Schreibtisch mit Telefon.
    c
      ..drawRect(const Rect.fromLTRB(3, -10, 25, -8.4), Paint()..color = const Color(0xFF8A5A38))
      ..drawRect(const Rect.fromLTRB(4.4, -8.4, 11, 0.8), Paint()..color = const Color(0xFF6E442A))
      ..drawRect(const Rect.fromLTRB(17, -8.4, 23.6, 0.8), Paint()..color = const Color(0xFF6E442A));
    for (final x in const [7.7, 20.3]) {
      c
        ..drawCircle(Offset(x, -6), 0.5, Paint()..color = const Color(0xFFD7AE5C))
        ..drawCircle(Offset(x, -2.6), 0.5, Paint()..color = const Color(0xFFD7AE5C));
    }
  }

  /// Nebel aus der Maschine kriecht über den Boden.
  static void _nebel(Canvas c, Buehne b, double xS, double t, double wie) {
    for (var i = 0; i < 9; i++) {
      final x = xS - 34 + (i * 9.7 + t * (1.4 + wuerfel(i))) % 74, y = 1.4 + 2.4 * wuerfel(i + 3);
      schein(c, Offset(x, y), 9 + 5 * wuerfel(i + 5), const Color(0xFFE6EEF2), 0.3 * wie);
    }
  }

  void _dreh(Canvas c, Buehne b, Ankunftsstand a, double xS, double x0, bool schmal, double t) {
    final n = a.mal, seit = a.seit;
    // Alle nicken. Danach macht man es anders.
    final nickt = n > 0 && seit < 1.5 ? 0.2 * math.max(0.0, math.sin((seit - 0.35) * 11)) * (seit > 0.35 ? 1 : 0) : 0.0;
    // Fußspuren mit Nummern, bis der Besen kommt.
    final fegt = n >= 3 ? sanft(seit, 1.3, 3.0) : 0.0, besenX = xS + 38 - 70 * fegt;
    for (var i = 0; i < 5; i++) {
      final x = xS - 22 + i * 7.6;
      if (n >= 3 && besenX - 5 < x) continue;
      c.drawOval(Rect.fromCenter(center: Offset(x, 4 + (i.isEven ? 0 : 1.8)), width: 3.2, height: 1.3), Paint()..color = const Color(0xFF1E262E));
      if (i.isEven) {
        c.drawPath(Path()..moveTo(x + 2, 5)..lineTo(x + 3.6, 1.8)..lineTo(x + 5.2, 5)..close(), Paint()..color = const Color(0xFFFFD35C));
        schreibe(c, '${i ~/ 2 + 1}', Offset(x + 3.6, 4), gross: 1.7, farbe: _dunkel);
      }
    }
    // Der Inspektor am Tisch: erst der Hörer mit bloßer Hand, dann das Butterbrot.
    final hoerer = n >= 1 ? sanft(seit + (n - 1) * 9, 1.3, 1.7) : 0.0, brot = n >= 2 ? sanft(seit + (n - 2) * 9, 1.3, 1.7) : 0.0, beisst = brot > 0.9 ? stoss((t * 0.8) % 1, 0.5) : 0.0;
    c
      ..save()
      ..translate(xS - 3, 0.8);
    _inspektor.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.95,
      zeit: t,
      nickt: nickt + 0.08 * beisst,
      hand: hoerer > 0.02 ? Offset.lerp(const Offset(5.6, -12.4), const Offset(1.6, -23.4), hoerer) : const Offset(4.4, -11.4),
      inDerHand: hoerer > 0.02 ? (c) => c
        ..save()
        ..rotate(-1.1 * hoerer)
        ..drawRRect(RRect.fromLTRBR(-2.4, -0.7, 2.4, 0.3, const Radius.circular(0.5)), Paint()..color = _dunkel)
        ..drawCircle(const Offset(-2.2, 0.2), 0.9, Paint()..color = _dunkel)
        ..drawCircle(const Offset(2.2, 0.2), 0.9, Paint()..color = _dunkel)
        ..restore() : null,
      andere: brot > 0.02 ? Offset.lerp(const Offset(4, -12), Offset(4.2, -20.6 - 1.2 * beisst), brot) : null,
      inDerAnderen: brot > 0.02 ? (c) => c
        ..drawPath(Path()..moveTo(-0.6, -1.8)..lineTo(3.4, -1.4)..lineTo(3, 0.8)..lineTo(-0.8, 0.4)..close(), Paint()..color = const Color(0xFFE0B878))
        ..drawLine(const Offset(-0.6, -0.6), const Offset(3.2, -0.2), strich(const Color(0xFF6FA84E), 0.5)) : null,
    );
    c.restore();
    // Telefon mit Schnur.
    c
      ..drawPath(Path()..moveTo(xS + 6, -10)..lineTo(xS + 7, -12.6)..lineTo(xS + 11, -12.6)..lineTo(xS + 12, -10)..close(), Paint()..color = _dunkel)
      ..drawCircle(Offset(xS + 9, -11.2), 0.9, Paint()..color = const Color(0xFFB9C6CC));
    if (hoerer < 0.02) {
      c.drawRRect(RRect.fromLTRBR(xS + 5.8, -14, xS + 12.2, -12.8, const Radius.circular(0.6)), Paint()..color = _dunkel);
    } else {
      c.drawPath(Path()..moveTo(xS + 6.4, -10.6)..quadraticBezierTo(xS + 3, -8 + 2 * math.sin(t * 2), xS - 0.8, -20), strich(_dunkel, 0.35));
    }
    // Der Kameramann hinter seiner Kamera, der Regisseur daneben.
    if (!schmal) {
      final kx = b.breit * 0.9;
      c
        ..save()
        ..translate(kx + 7, 2)
        ..scale(-1, 1);
      _kamera.male(c, weg: 0, tempo: 0, licht: 0.7, zeit: t + 2, nickt: nickt, hand: const Offset(6, -18));
      c
        ..restore()
        ..drawPath(Path()..moveTo(kx - 2, -14)..lineTo(kx - 7, 2.4)..moveTo(kx - 2, -14)..lineTo(kx + 3, 2.4)..moveTo(kx - 2, -14)..lineTo(kx - 2, 2.8), strich(const Color(0xFF10171D), 0.9))
        ..drawRRect(RRect.fromLTRBR(kx - 8, -21.6, kx + 2, -14, const Radius.circular(1)), Paint()..color = const Color(0xFF46555F))
        ..drawRect(Rect.fromLTRB(kx - 12, -19.6, kx - 8, -16), Paint()..color = const Color(0xFF10171D))
        ..drawCircle(Offset(kx - 5, -24), 2.7, Paint()..color = const Color(0xFF2C3740))
        ..drawCircle(Offset(kx, -24), 2.7, Paint()..color = const Color(0xFF2C3740))
        ..drawCircle(Offset(kx + 0.6, -20.2), 0.5, Paint()..color = _rot);
    }
    final rx = x0 + (schmal ? 15 : 20);
    c
      ..save()
      ..translate(rx, 2.2)
      ..scale(n > 0 && seit < 1.6 || n == 0 ? -1 : 1, 1);
    _regie.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t + 1, nickt: nickt, hand: const Offset(4.4, -15), inDerHand: (c) => c
      ..drawRect(const Rect.fromLTRB(-1.6, -3.6, 2, 1), Paint()..color = const Color(0xFFF7F3E6))
      ..drawLine(const Offset(-0.9, -2.4), const Offset(1.3, -2.4), strich(_stahl, 0.25))
      ..drawLine(const Offset(-0.9, -1.4), const Offset(1.3, -1.4), strich(_stahl, 0.25)));
    c.restore();
    if (fegt > 0 && fegt < 1) {
      c
        ..save()
        ..translate(besenX + 8, 3.4)
        ..scale(-1, 1);
      _besen.male(c, weg: 70 * fegt, tempo: 0.7, licht: 0.85, zeit: t, beugt: 0.12, hand: Offset(5 + 1.4 * math.sin(t * 9), -13), andere: Offset(4 + 1.4 * math.sin(t * 9), -16.6), inDerHand: (c) => c
        ..drawLine(const Offset(-1.6, -7), const Offset(4.6, 11), strich(const Color(0xFFC79A62), 0.7))
        ..drawPath(Path()..moveTo(3, 10.4)..lineTo(6, 9.6)..lineTo(8.4, 12.8)..lineTo(3.6, 13.6)..close(), Paint()..color = const Color(0xFFD9B35C)));
      c.restore();
    }
    _nebel(c, b, xS, t, 1);
    // Du, mit erhobenem Finger.
    final sagt = n > 0 ? sanft(seit, 0, 0.3) * (1 - sanft(seit, 2.0, 2.4)) : 0.0;
    c
      ..save()
      ..translate(x0, 3);
    _duDrin.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, nickt: n > 0 && seit > 2 ? 0.26 * sanft(seit, 2.0, 2.4) : 0, hand: sagt > 0.03 ? Offset(3 + 1.4 * sagt, -13 - 13 * sagt) : n > 0 && seit > 2 ? Offset.lerp(const Offset(0.6, -10.2), const Offset(2.6, -23), sanft(seit, 2.1, 2.5)) : null);
    c.restore();
    if (sagt > 0) blase(c, Offset(x0 + 3, -26.6), [l.ankunft_ss_rat1, l.ankunft_ss_rat2, l.ankunft_ss_rat3][(n - 1).clamp(0, 2)], sagt, gross: schmal ? 2.4 : 2.9);
  }

  /// Der Stuhl von der Seite, [auf] von 0 (zusammengeklappt) bis 1.
  /// Dein Klappstuhl, die Füße im Nullpunkt; [auf] 0 bis 1 klappt ihn auf.
  static void klappstuhl(Canvas c, double auf) {
    final p = strich(const Color(0xFFC79A62), 0.9), w = 0.12 + 0.88 * auf;
    c
      ..drawLine(Offset(-5 * w, 0), Offset(4.4 * w, -10.6), p)
      ..drawLine(Offset(5 * w, 0), Offset(-4.4 * w, -10.6), p)
      ..drawLine(Offset(-4.4 * w, -10.6), Offset(-6 * w - 0.4, -21), p)
      ..drawPath(Path()..moveTo(-4.8 * w, -10.6)..quadraticBezierTo(0, -9.4, 4.8 * w, -10.6), strich(const Color(0xFF3C7A8A), 1.3))
      ..drawPath(Path()..moveTo(-5.4 * w - 0.2, -16)..lineTo(-6 * w - 0.4, -21), strich(const Color(0xFF3C7A8A), 1.7));
  }

  void _klappstuhl(Canvas c, Buehne b, Ankunftsstand a, double xS, double x0, bool schmal, double t, double aus, int viele) {
    final n = a.mal, seit = a.seit, x = x0 + (schmal ? 2 : 8), fertig = a.fertigHer(_stuhl);
    _nebel(c, b, xS, t, 0.6);
    // Links ein Stuhl, der erst beim dritten Mal will.
    double auf, kippt = 0, hoch = 0;
    switch (n) {
      case 0:
        auf = 0;
      case 1:
        auf = Curves.easeOutBack.transform((seit / 0.3).clamp(0.0, 1.0)) * (1 - sanft(seit, 0.45, 0.6));
        kippt = 1.5 * Curves.bounceOut.transform(((seit - 0.55) / 0.6).clamp(0.0, 1.0));
      case 2:
        auf = sanft(seit, 0.15, 0.4) * (1 - sanft(seit, 0.55, 0.62));
        kippt = 1.5 * (1 - sanft(seit, 0, 0.2));
        hoch = 5 * stoss(seit - 0.55, 0.5);
        if (seit > 1.05) kippt = -1.5 * Curves.bounceOut.transform(((seit - 1.05) / 0.5).clamp(0.0, 1.0));
      default:
        auf = Curves.easeOutBack.transform(((seit - 0.2) / 0.45).clamp(0.0, 1.0));
        kippt = -1.5 * (1 - sanft(seit, 0, 0.25));
    }
    c
      ..drawOval(Rect.fromLTRB(x + 6, 2.2, x + 18, 3.5), Paint()..color = const Color(0x55000000))
      ..save()
      ..translate(x + 12, 2.6 - hoch)
      ..rotate(kippt);
    klappstuhl(c, auf);
    c.restore();
    final schreck = n == 1 ? stoss(seit - 0.5, 0.6) : n == 2 ? stoss(seit - 0.55, 0.7) : 0.0, froh = n == 3 ? sanft(seit, 0.6, 1.0) : 0.0;

    // Rechts das Lichtpult und der junge Mann daran.
    final px = b.breit * (schmal ? 0.74 : 0.72), fragt = fertig < 0 ? 0.0 : sanft(fertig, 1.0, 1.35) * (1 - sanft(fertig, 3.2, 3.5));
    c
      ..save()
      ..translate(px + 9, 2)
      ..scale(-1, 1);
    _licht.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: t, nickt: 0.05 * math.sin(t * 2), hand: Offset(5.6 + (aus > 0 ? 0.8 * math.sin(aus * 20) : 0), -13.4), andere: const Offset(5, -13));
    c.restore();
    _pult(c, Offset(px, 2.6), t, aus, viele);

    c
      ..save()
      ..translate(x, 3 - 1.4 * schreck);
    _duDrin.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.85,
      zeit: t,
      nickt: aus > 0 ? -0.2 : (froh > 0 ? 0 : 0.14 - 0.3 * schreck),
      beugt: froh > 0 ? 0 : 0.1 - 0.2 * schreck,
      hand: froh > 0 ? Offset(5.2, -18 + 2 * froh) : schreck > 0.1 ? const Offset(3.4, -24) : const Offset(5.8, -14.6),
      andere: schreck > 0.1 ? const Offset(5.4, -21) : const Offset(5, -12.6),
    );
    c.restore();
    // Mit jedem Scheinwerfer wird es dunkler. Am Ende leuchten nur noch die Knöpfe am Pult.
    if (aus > 0) {
      final weg = ((aus / 0.3).floorToDouble() / viele).clamp(0.0, 1.0);
      c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = Color.fromRGBO(4, 7, 14, 0.93 * weg));
      if (weg > 0.5) {
        schein(c, Offset(px, -12), 20, const Color(0xFF7FD6CF), 0.4 * weg);
        _pultknoepfe(c, Offset(px, 2.6), t, aus, viele);
      }
      if (weg >= 1) {
        // Zwei Augenpaare im Dunkeln. Eins davon gehört dir.
        for (final (o, zu) in [(Offset(x + 1.7, -20.7), math.sin(t * 1.3) > 0.95), (Offset(px + 7.2, -21.6), math.sin(t * 1.1 + 2) > 0.95)]) {
          if (zu) continue;
          for (final d in const [0.0, 1.9]) {
            c
              ..drawOval(Rect.fromCenter(center: o + Offset(d - 1, 0), width: 1.5, height: 1.9), Paint()..color = const Color(0xFFF7F3E6))
              ..drawCircle(o + Offset(d - 0.9 + 0.2 * math.sin(t), 0.1), 0.42, Paint()..color = _dunkel);
          }
        }
      }
    }
    if (fragt > 0) blase(c, Offset(px + 5, -27), l.ankunft_ss_dunkel, fragt, gross: schmal ? 2.6 : 3, links: true);
  }

  static void _pult(Canvas c, Offset o, double t, double aus, int viele) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawPath(Path()..moveTo(-11, -9.4)..lineTo(6, -13)..lineTo(7.4, -13)..lineTo(7.4, 0)..lineTo(-10, 0)..close(), Paint()..color = const Color(0xFF55656F))
      ..drawPath(Path()..moveTo(-11.6, -9.6)..lineTo(6, -14.2)..lineTo(8, -14.2)..lineTo(8, -12.6)..lineTo(6, -12.6)..lineTo(-11.2, -8)..close(), Paint()..color = const Color(0xFF7C8E99))
      ..drawRect(const Rect.fromLTRB(-8, -5, 5.4, -1.6), Paint()..color = const Color(0xFF3C4A54))
      ..restore();
    _pultknoepfe(c, o, t, aus, viele);
  }

  static void _pultknoepfe(Canvas c, Offset o, double t, double aus, int viele) {
    for (var i = 0; i < viele; i++) {
      final an = aus < (i + 1) * 0.3, m = o + Offset(-7 + 11.4 * i / math.max(1, viele - 1), -3.3), f = an ? const Color(0xFF7FE8A0) : _rot;
      schein(c, m, 2.4, f, 0.5);
      c.drawCircle(m, 0.62, Paint()..color = f);
    }
    // Regler oben auf der Schräge.
    for (var i = 0; i < 6; i++) {
      final p = o + Offset(-9 + i * 2.6, -10.2 - i * 0.68);
      c.drawRect(Rect.fromCenter(center: p.translate(0, -0.9), width: 0.7, height: 1.8), Paint()..color = const Color(0xFFF7F3E6));
    }
  }
}
