import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Ravensmoor, das Tribunal im Salon: Eine Flasche steht auf dem Tisch, und auf einmal reden alle, nur sie nicht. Der ganze
/// Raum ist ein einziges Bild, durch das der Blick wandert.
class AnkunftDieFlasche extends Ankunftsbild {
  AnkunftDieFlasche(super.look);

  static const _alle = 0, _diese = 1, _herz = 2, _steht = 3, _moment = 4, _nur = 5, _kelle = 6, _keller = 7, _hut = 8, _weg = 9;

  /// Wo alle stehen, von der Mitte aus.
  static const _constance = -38.0, _julian = -24.0, _crane = -9.0, _flasche = 2.4, _duDa = 18.6, _marsh = 31.0, _hobbs = 46;

  @override
  List<String> get atmo => const ['atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.8, tat: Tat.tippen((l) => l.ankunft_ra5_leuchter, Icons.local_fire_department_outlined, mal: 3, pause: 0.7, klang: (_) => Klang.instanz.spiele('laterne_an', varianten: 2, laut: 0.5))),
    const Augenblick(zeile: 1, nach: 0.7),
    const Augenblick(zeile: 2, nach: 0.9),
    Augenblick(zeile: 3, nach: 2, tat: Tat.ziehen((l) => l.ankunft_ra5_flasche, Icons.south_rounded, richtung: AxisDirection.down, weg: 0.3, dauer: 1.5, klang: (n) {
      if (n == 19) Klang.instanz.spiele('regung_glas', varianten: 2, laut: 0.9);
    })),
    Augenblick(zeile: 4, nach: 1.1, klang: () => Klang.instanz.spiele('regung_stuhl', varianten: 2, laut: 0.5)),
    const Augenblick(zeile: 5, nach: 0.8),
    Augenblick(zeile: 6, nach: 0.9, klang: () => Klang.instanz.spiele('regung_geschirr', varianten: 2, laut: 0.7)),
    const Augenblick(zeile: 7, nach: 0.9),
    Augenblick(zeile: 8, nach: 1.3, tat: Tat.treffen((l) => l.ankunft_ra5_hut, Icons.straighten_rounded, mal: 1, takt: 1.6, klang: (_) => Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.8))),
    Augenblick(zeile: 9, nach: 2.4, klang: () => Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.5)),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  /// Wohin der Blick gerade geht und wie nah.
  (double, double) _ziel(Ankunftsstand a, int i, double t) => switch (i) {
    _alle => a.fertigHer(_alle) < 0 || i != a.i ? (4, 1) : (-29, 1.12),
    _diese => (-2, 1.2),
    // Die Tasche gehört einer, die am anderen Ende steht.
    _herz => t < 5.4 ? (-2, 1.2) : (27, 1.15),
    _steht => (3, 1.32),
    _moment => (-23, 1.3),
    _nur => (-6, 1.25),
    _kelle => t < 1.9 ? (40, 1.2) : (-36, 1.2),
    _keller => (-36, 1.3),
    _hut => (32, 1.4),
    _ => (38, 1.12),
  };

  double _blick = 4, _nah = 1, _davor = -1;

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), m = b.breit / 2, breit = b.breit > 100, dt = _davor < 0 ? 9.0 : (a.zeit - _davor).clamp(0.0, 9.0);
    final (x, g) = _ziel(a, a.i, a.her(a.i));
    _davor = a.zeit;
    // Der Blick schwenkt weich hinterher, am PC nur ein Stück weit, denn dort sieht man ohnehin fast alle.
    final w = 1 - math.exp(-dt * 2.6);
    _blick += ((breit ? x * 0.62 : x) - _blick) * w;
    _nah += ((breit ? 1 + (g - 1) * 1.3 : 1 + (g - 1) * 0.6) - _nah) * w;
    c
      ..translate(m, 0)
      ..scale(_nah)
      ..translate(-m - _blick, 0);
    _maleSalon(c, b, m, a);
    c
      ..translate(m + _blick, 0)
      ..scale(1 / _nah)
      ..translate(-m, 0);
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Die Herztropfen: braunes Glas, halb leer, mit Etikett. Der Boden im Nullpunkt.
  static void _malFlasche(Canvas c, {double glanz = 0}) {
    final glas = Path()
      ..moveTo(-1.5, 0)
      ..lineTo(-1.5, -4.4)
      ..quadraticBezierTo(-1.5, -5.6, -0.6, -5.9)
      ..lineTo(-0.6, -7)
      ..lineTo(0.6, -7)
      ..lineTo(0.6, -5.9)
      ..quadraticBezierTo(1.5, -5.6, 1.5, -4.4)
      ..lineTo(1.5, 0)
      ..close();
    c
      ..drawPath(glas, Paint()..color = const Color(0xFFB9824A))
      ..drawRect(const Rect.fromLTRB(-1.5, -2.6, 1.5, 0), Paint()..color = const Color(0xFF5E2F1C))
      ..drawRect(const Rect.fromLTRB(-0.8, -8, 0.8, -6.8), Paint()..color = const Color(0xFFC9A878))
      ..drawRect(const Rect.fromLTRB(-1.5, -4.1, 1.5, -1.7), Paint()..color = Villa.papier)
      // Ein Herz darauf, mit Tropfen.
      ..drawCircle(const Offset(-0.32, -3.15), 0.42, Paint()..color = const Color(0xFFB2333C))
      ..drawCircle(const Offset(0.32, -3.15), 0.42, Paint()..color = const Color(0xFFB2333C))
      ..drawPath(Path()..moveTo(-0.72, -3)..lineTo(0.72, -3)..lineTo(0, -2.1)..close(), Paint()..color = const Color(0xFFB2333C))
      ..drawLine(const Offset(-1, -4.4), const Offset(-1, -0.8), strich(Colors.white.withValues(alpha: 0.35 + 0.5 * glanz), 0.3));
    schein(c, const Offset(0, -4), 9, Villa.licht, 0.5 * glanz);
  }

  void _maleSalon(Canvas c, Buehne b, double m, Ankunftsstand a) {
    final t = a.zeit, i = a.i, an = i > _alle ? 3.0 : math.max(0, a.mal - 1).toDouble() + (a.mal > 0 ? sanft(a.seit, 0.1, 0.5) : 0), hell = an / 3;
    Villa.raum(c, b, m, ton: const Color(0xFF7A2E3A), hell: 0.06 + 0.12 * hell);
    Villa.kamin(c, Offset(m - 4, 0), 0.6, t, hell: 0.12, g: 1.15);
    Villa.ahne(c, Offset(m - 4, -45), 0, hell: 0.2, g: 1.2);
    Villa.ahne(c, Offset(m - 50, -38), 1, hell: 0.1, g: 1.2);
    Villa.standuhr(c, Offset(m + 25, 0), 1.62, pendel: math.sin(t * 2.6), hell: 0.1);
    final geht = i == _weg ? sanft(a.her(_weg), 1.6, 5.2) : 0.0, tuer = i == _weg ? sanft(a.her(_weg), 0.9, 2.2) : 0.0;
    Villa.tuer(c, Offset(m + 58, 0), auf: tuer, hell: 0.1, breit: 18, drin: (c, r) => schein(c, r.center, 14, const Color(0xFF5E7A86), 0.5));

    // Hinten links Pell, wie immer an der Wand, wie immer dabei.
    Villa.pell.male(c, Offset(m - 56, 0.2), zeit: t, licht: 0.6, nickt: 0.08, hand: const Offset(2.6, -13), andere: const Offset(1.6, -13));

    _constanceDa(c, m, a, t);
    _julianDa(c, m, a, t);

    // Du stehst hinter dem Tisch und schaust immer dahin, wo gerade geredet wird.
    final rechts = i == _hut || i == _weg || i == _kelle && a.her(_kelle) < 1.9 || i == _herz && a.her(_herz) > 5.4, reicht = i == _alle && a.fertigHer(_alle) < 0 ? 1.0 : 1 - (i == _alle ? sanft(a.fertigHer(_alle), 0.2, 0.9) : 1.0);
    c
      ..save()
      ..translate(m + _duDa, 0.2)
      ..scale(rechts ? 1 : -1, 1);
    _du.male(c, weg: 0, tempo: 0, licht: 0.7 + 0.25 * hell, zeit: t, beugt: 0.12 * reicht, nickt: i == _steht && a.fertigHer(_steht) >= 0 ? 0.2 : 0, hand: Offset(2 + 4.4 * reicht, -11 - 7.8 * reicht - 1.4 * stoss(a.seit, 0.4) * reicht), inDerHand: reicht > 0.4 ? (c) {
      c.drawLine(Offset.zero, const Offset(2.4, 0.6), strich(const Color(0xFFD9B98A), 0.4));
      schein(c, const Offset(2.6, 0.4), 4, Villa.licht, 0.8);
      c.drawCircle(const Offset(2.6, 0.4), 0.5, Paint()..color = const Color(0xFFFFC45A));
    } : null);
    c.restore();

    _craneDa(c, m, a, t);

    // Der Tisch, davor niemand: Alle halten Abstand zu ihm.
    final platte = Paint()..color = Villa.eiche(0.55), bein = Paint()..color = Villa.eiche(0.3);
    c
      ..drawRect(Rect.fromLTRB(m - 5, -10, m + 21, -8.4), platte)
      ..drawRect(Rect.fromLTRB(m - 3.6, -8.4, m - 1.6, 2.6), bein)
      ..drawRect(Rect.fromLTRB(m + 17.6, -8.4, m + 19.6, 2.6), bein)
      ..drawRect(Rect.fromLTRB(m - 3.6, -8.4, m + 19.6, -6.8), bein);
    Villa.leuchter(c, Offset(m + 9.4, -10), t, an: an, hell: 0.6);
    final unten = i > _steht ? 1.0 : i == _steht ? a.weit : 0.0;
    if (unten >= 0.98) {
      c
        ..save()
        ..translate(m + _flasche, -10);
      _malFlasche(c, glanz: i == _steht ? 0.4 + 0.3 * math.sin(t * 3) : 0.15);
      c.restore();
    }
    _hobbsDa(c, m, a, t);
    _marshDa(c, m, a, t, geht);
    Villa.dunkel(c, b, Offset(m + 6, -18), 60 + 34 * hell, 0.86 - 0.24 * hell);
  }

  /// Der Morgenmantel hat Schulterstücke, und sie sitzt darin wie in einer Rüstung.
  void _constanceDa(Canvas c, double m, Ankunftsstand a, double t) {
    final i = a.i, steht = i > _kelle ? 1.0 : i == _kelle ? sanft(a.her(_kelle), 2.6, 3.4) : 0.0, x = m + _constance, redet = i == _keller ? 1.0 : 0.0;
    // Der Ohrensessel.
    const samt = Color(0xFF3F5E55);
    c
      ..drawRRect(RRect.fromLTRBAndCorners(x - 8.4, -22, x - 4.4, 1, topLeft: const Radius.circular(3), topRight: const Radius.circular(1.4)), Paint()..color = samt)
      ..drawRRect(RRect.fromLTRBR(x - 6, -7.4, x + 6, -1, const Radius.circular(1.4)), Paint()..color = mische(samt, Colors.black, 0.2))
      ..drawRect(Rect.fromLTRB(x - 7, -1, x - 5.6, 1), Paint()..color = Villa.eiche(0.3))
      ..drawRect(Rect.fromLTRB(x + 4, -1, x + 5.4, 1), Paint()..color = Villa.eiche(0.3));
    if (steht < 0.5) {
      Villa.constanceNachts.sitze(c, Offset(x, 0.6 - 3 * steht), zeit: t, sitz: 7, licht: 0.85, nickt: -0.08, hand: const Offset(6, -10.4));
    } else {
      Villa.constanceNachts.male(c, Offset(x + 3 + 2 * steht, 0.8), zeit: t, licht: 0.9, nickt: -0.1, hand: Offset(1.4 + 3.4 * redet, -11.4 + 2.4 * redet + 0.5 * redet * math.sin(t * 4)), andere: const Offset(-2, -11));
    }
    // Die Armlehne liegt vor ihr.
    if (steht < 0.5) c.drawRRect(RRect.fromLTRBR(x - 6, -10.6, x + 4.6, -8.4, const Radius.circular(1)), Paint()..color = mische(samt, Colors.white, 0.08));
  }

  /// Die Kreuzsieben klebt an der Backe, bis ihm etwas aufgeht.
  void _julianDa(Canvas c, double m, Ankunftsstand a, double t) {
    final i = a.i, faellt = i > _moment ? 9.0 : i == _moment ? a.her(_moment) - 1.5 : -1.0, zeigt = i == _moment ? sanft(a.her(_moment), 0.1, 0.5) : 0.0, x = m + _julian;
    void karte(Canvas c, double g) {
      c
        ..save()
        ..scale(g)
        ..drawRRect(RRect.fromLTRBR(-1.25, -1.8, 1.25, 1.8, const Radius.circular(0.3)), Paint()..color = const Color(0xFFF7F1E0));
      final p = Paint()..color = const Color(0xFF22202A);
      for (final o in const [Offset(-0.55, -1.1), Offset(0.55, -1.1), Offset(0, -0.55), Offset(-0.55, 0), Offset(0.55, 0), Offset(-0.55, 1.1), Offset(0.55, 1.1)]) {
        c
          ..drawCircle(o + const Offset(0, -0.14), 0.15, p)
          ..drawCircle(o + const Offset(-0.15, 0.06), 0.15, p)
          ..drawCircle(o + const Offset(0.15, 0.06), 0.15, p);
      }
      c.restore();
    }

    Villa.julian.male(
      c,
      Offset(x, 0.8),
      zeit: t,
      licht: 0.88,
      nickt: i == _moment ? -0.08 : 0.06,
      hand: Offset(1 + 5 * zeigt, -10.6 - 7 * zeigt),
      andere: i == _moment ? Offset(-3 - zeigt, -13) : null,
      amKopf: faellt < 0 ? (c) {
        c
          ..save()
          ..translate(0.35, 0.95)
          ..rotate(0.28);
        karte(c, 0.62);
        c.restore();
      } : null,
    );
    // Sie segelt zu Boden und bleibt dort liegen.
    if (faellt >= 0) {
      final f = math.min(1.0, faellt / 1.5), y = -22 + 23.4 * f;
      c
        ..save()
        ..translate(x + 1.6 + 3.2 * math.sin(f * 7) * (1 - f) + 2.4 * f, y);
      f < 1 ? c.rotate(0.9 * math.cos(f * 7)) : c.scale(1, 0.34);
      karte(c, 0.7);
      c.restore();
    }
  }

  /// Der Anwalt hält die Flasche ins Licht, stellt sie hin und will es dann nicht gewesen sein.
  void _craneDa(Canvas c, double m, Ankunftsstand a, double t) {
    final i = a.i, hoch = i == _diese || i == _herz ? 1.0 : 0.0, ab = i == _steht ? a.weit : i > _steht ? 1.0 : 0.0, unschuld = i == _nur ? sanft(a.her(_nur), 0.2, 0.9) : 0.0, redet = i == _diese || i == _herz ? math.sin(t * 3.4) * 0.4 : 0.0;
    // Von der erhobenen Hand hinunter zur Tischplatte, das letzte Stück muss er sich strecken.
    final oben = Offset(4.4 + 1.2 * hoch, -17 - 2.6 * hoch + redet), hin = Offset(_flasche - _crane - 1.6, -12.4), hand = ab >= 0.98 && i > _steht ? Offset(3 + 2.4 * unschuld, -11 - 5.4 * unschuld) : Offset.lerp(oben, hin, ab)!;
    Villa.crane.male(
      c,
      Offset(m + _crane, 0.4),
      zeit: t,
      licht: 0.9,
      beugt: i == _steht ? 0.24 * ab : 0,
      nickt: hoch * 0.05 * math.sin(t * 2) - 0.08 * unschuld,
      hand: i == _steht && ab > 0 ? Offset(hand.dx - 2.6 * ab, hand.dy - 1.6 * ab) : hand,
      andere: Offset(0.6 - 4.4 * unschuld, -10.6 - 5 * unschuld),
    );
    if (i == _alle || ab < 0.98) {
      final o = Offset(m + _crane, 0.4) + (i == _alle ? const Offset(4.4, -17) : hand) + const Offset(1.5, 2.6);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.06 * redet);
      _malFlasche(c, glanz: hoch * 0.5);
      c.restore();
    }
  }

  /// Doktor Marsh rückt sich den Hut gerade und geht von selbst.
  void _marshDa(Canvas c, double m, Ankunftsstand a, double t, double geht) {
    final i = a.i, auf = i > _hut ? 1.0 : i == _hut ? sanft(a.her(_hut), 0.1, 1) : 0.0, gerade = i > _hut ? 1.0 : i == _hut ? sanft(a.fertigHer(_hut), 0, 0.14) : 0.0, schief = 0.4 * a.pendel * (1 - gerade), da = a.i == _weg ? sanft(a.her(_weg), 1.1, 1.6) : 0.0;
    if (geht >= 1) return;
    final griff = i == _hut ? auf * (1 - sanft(a.fertigHer(_hut), 0.5, 1.1)) : 0.0;
    Villa.marsh.male(
      c,
      Offset(m + _marsh + 29.5 * geht, 0.8 - 0.4 * geht),
      zeit: t,
      links: da < 0.5,
      weg: 29.5 * geht,
      tempo: 0.7 * stoss(a.i == _weg ? a.her(_weg) - 1.6 : -1, 3.6),
      licht: 0.92 - 0.3 * geht,
      nickt: -0.06,
      hand: Offset(1.4 + 1.6 * griff, -11.4 - 14 * griff),
      andere: Offset(-0.4 - 2 * griff, -11.4 - 13.4 * griff),
      hutDafuer: auf <= 0
          ? null
          : (c) {
              c
                ..drawPath(Path()..addArc(const Rect.fromLTRB(-2.8, -3.2, 2.3, 1.2), math.pi * 0.95, math.pi)..close(), Paint()..color = const Color(0xFF7A3B1F))
                ..drawCircle(const Offset(-2.8, -1.1), 1.2, Paint()..color = const Color(0xFF7A3B1F))
                ..save()
                ..translate(-0.2, -2.2 - 5 * (1 - auf))
                ..rotate(schief)
                ..drawOval(const Rect.fromLTRB(-4.2, -0.7, 4.2, 0.7), Paint()..color = const Color(0xFF263038))
                ..drawRRect(RRect.fromLTRBAndCorners(-2.4, -3.4, 2.4, 0, topLeft: const Radius.circular(1.2), topRight: const Radius.circular(1.2)), Paint()..color = const Color(0xFF2F3B44))
                ..drawRect(const Rect.fromLTRB(-2.4, -1.3, 2.4, -0.3), Paint()..color = const Color(0xFF8A2F3A))
                ..restore();
            },
    );
    // Sitzt: ein kleines Blitzen an der Krempe.
    final blitz = i == _hut ? stoss(a.fertigHer(_hut), 0.8) : 0.0;
    if (blitz > 0) {
      for (var k = 0; k < 4; k++) {
        final w = k * math.pi / 2 + 0.4, o = Offset(m + _marsh - 5.4, -27.5);
        c.drawLine(o + Offset(math.cos(w), math.sin(w)) * 0.8, o + Offset(math.cos(w), math.sin(w)) * (0.8 + 2.6 * blitz), strich(Villa.licht, 0.5));
      }
    }
  }

  /// Mrs Hobbs hat eine Suppenkelle dabei. Um diese Uhrzeit. In diesem Haus.
  void _hobbsDa(Canvas c, double m, Ankunftsstand a, double t) {
    final i = a.i, hoch = i == _kelle ? sanft(a.her(_kelle), 0.3, 0.9) : i == _keller || i == _hut ? 1.0 : i == _weg ? 1 - sanft(a.her(_weg), 2.4, 3.6) : 0.0, x = m + _hobbs;
    void kelle(Canvas c) => c
      ..save()
      ..rotate(-2.6 + 2.9 * hoch + 0.08 * hoch * math.sin(t * 9))
      ..drawLine(const Offset(0, 1.6), const Offset(0, -7.4), strich(const Color(0xFFC9CDD2), 0.7))
      ..drawPath(Path()..moveTo(-2.3, -8.2)..lineTo(2.3, -8.2)..quadraticBezierTo(2, -5.6, 0, -5.6)..quadraticBezierTo(-2, -5.6, -2.3, -8.2)..close(), Paint()..color = const Color(0xFFAEB4BC))
      ..restore();
    Villa.hobbs.male(c, Offset(x, 0.8), zeit: t, links: true, licht: 0.85, nickt: 0.04 - 0.06 * hoch, beugt: 0.05 * hoch, hand: Offset(2.4 + 2.4 * hoch, -10.6 - 7 * hoch), inDerHand: kelle);
  }
}
