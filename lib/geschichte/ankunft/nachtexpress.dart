import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Nachtexpress, Dezember 1931: drei Stunden zu früh am Bahnhof von Salzburg, dann ein Zug, ein Schatten im Dampf und
/// dreimal Niesen mit geschlossenen Augen.
class AnkunftNachtexpress extends Ankunftsbild {
  AnkunftNachtexpress(super.look);

  static const _warten = 0, _paris = 1, _zug = 2, _leer = 3;

  @override
  List<String> get atmo => const ['atmo_bahnsteig'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 0.7,
      tat: Tat.halten((l) => l.ankunft_ne_warten, Icons.hourglass_bottom_rounded, dauer: 6.5, klang: (n) => Klang.instanz.spiele('ticken', varianten: 2, laut: 0.4, spuerbar: false)),
    ),
    Augenblick(zeile: 1, nach: 0.5, klang: () => Klang.instanz.spiele('eigen_schnief', varianten: 2, laut: 0.8)),
    Augenblick(
      zeile: 2,
      nach: 0.2,
      klang: () {
        Klang.instanz.spiele('els_pfiff', varianten: 2, laut: 0.7);
        // Steht nach 4,6 Sekunden, wie der Zug im Bild.
        Klang.instanz.spiele('ankunft_lok', laut: 0.9);
        Klang.instanz.spiele('els_klappe', varianten: 3, laut: 0.7, nach: const Duration(milliseconds: 4900));
      },
      tat: Tat.tippen((l) => l.ankunft_ne_niesen, Icons.air_rounded, mal: 3, pause: 1.35, ab: 6.2, klang: (_) => Klang.instanz.einmal('szene_niesen', laut: 0.9)),
    ),
    const Augenblick(zeile: 3, nach: 1.2),
  ];

  late final _du = Fussgaenger(look, karton: false);
  static final _leute = [
    for (final (c, h, f, k) in const [('#6b4f63', 'cloche', '#2b2320', 'dress'), ('#3c4a5a', 'bowler', '#7a736b', 'suit'), ('#5a4a36', 'cap', '#3b2a1e', 'suit'), ('#43553f', 'fedora', '#1f1a18', 'suit'), ('#7a5140', 'cloche', '#a9743f', 'dress')])
      Fussgaenger(LookDef(coat: c, hat: h, hair: f, outfit: k), karton: false),
  ];

  static const _eisen = Color(0xFF1D222C), _lack = Color(0xFF1F3157), _gold = Color(0xFFD7AE5C), _warm = Color(0xFFFFD489), _weiss = Color(0xFFDCE4F0);

  static final _stadt = aufnahme(_maleStadt);
  static final _wagen = aufnahme(_maleWagen);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 66), t = a.zeit;
    _himmel(c, b, t);
    final x0 = b.breit * 0.3, tuer = math.max(x0 + 24, b.breit * 0.6);
    // Der Zug steht auf dem Gleis hinter dem Bahnsteig.
    final da = a.i < _zug ? -1.0 : a.i == _zug ? a.her(_zug) : 99.0;
    if (da >= 0) _maleZug(c, b, tuer, da, a);
    _bahnsteig(c, b, a);
    _uhr(c, Offset(math.max(12, x0 - 15), -47), a);
    _dich(c, x0, a);
    if (a.i == _warten && a.tempo > 0.02) _vorbei(c, b, a);
    if (da >= 0) _dampf(c, b, tuer, da, t);
    if (a.i == _paris) _traum(c, b, Offset(x0 + 3, -28), a.her(_paris), t);
    schnee(c, b, t * (1 + 5 * a.tempo), flocken: 26, wind: 5, farbe: const Color(0xCCFFFFFF));
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
    _lider(c, s, a);
  }

  static void _himmel(Canvas c, Buehne b, double t) {
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, 1), const [Color(0xFF0E1526), Color(0xFF1C2944), Color(0xFF38456A)], const [0, 0.55, 1]);
    c
      ..save()
      ..translate(b.breit * 0.5 - 60, 0)
      ..drawPicture(_stadt)
      ..restore();
    schnee(c, b, t, flocken: 110, wind: 7, farbe: const Color(0xB3DCE4F0));
  }

  /// Die Festung über der Stadt, Türme und Dächer im Schnee.
  static void _maleStadt(Canvas c) {
    c.drawPath(huegel(-140, 300, 12, 16, 37, 2), Paint()..color = const Color(0xFF26314E));
    const fern = Color(0xFF18203A), dach = Color(0xFF7E8DAE);
    c.drawPath(Path()..moveTo(8, 0)..cubicTo(24, -10, 34, -28, 50, -31)..lineTo(92, -31)..cubicTo(104, -26, 116, -12, 134, 0)..close(), Paint()..color = const Color(0xFF1E2843));
    final p = Paint()..color = fern, d = Paint()..color = dach, burg = Paint()..color = const Color(0xFF3A4770);
    for (final (x, y, w, h) in const [(52.0, -40.0, 14.0, 10.0), (66.0, -44.0, 12.0, 14.0), (78.0, -39.0, 13.0, 9.0), (62.0, -48.0, 5.0, 10.0), (90.0, -36.0, 5.0, 7.0)]) {
      c
        ..drawRect(Rect.fromLTWH(x, y, w, h), burg)
        ..drawPath(Path()..moveTo(x - 0.8, y)..lineTo(x + w / 2, y - 3.6)..lineTo(x + w + 0.8, y)..close(), d);
    }
    final an = Paint()..color = _warm;
    for (final (x, y) in const [(56.0, -36.0), (60.0, -36.0), (69.0, -39.0), (73.0, -35.0), (82.0, -35.6), (86.0, -35.6)]) {
      c.drawRect(Rect.fromLTWH(x, y, 0.9, 1.5), an);
    }
    // Häuser unten, dazwischen zwei Kuppeln.
    for (var i = 0; i < 22; i++) {
      final x = -90 + i * 13.0, h = 8 + 7 * wuerfel(i + 2), w = 9 + 5 * wuerfel(i + 8);
      c
        ..drawRect(Rect.fromLTWH(x, -h, w, h + 1), p)
        ..drawPath(Path()..moveTo(x - 1, -h)..lineTo(x + w * 0.3, -h - 4)..lineTo(x + w * 0.7, -h - 4)..lineTo(x + w + 1, -h)..close(), d);
      for (var k = 0; k < 3; k++) {
        if (wuerfel(i * 3 + k) > 0.45) c.drawRect(Rect.fromLTWH(x + 1.6 + k * 2.8, -h + 2.4 + 2.6 * (k % 2), 1.1, 1.7), an);
      }
    }
    for (final x in const [10.0, 128.0]) {
      c
        ..drawRect(Rect.fromLTWH(x, -22, 6, 22), p)
        ..drawPath(Path()..moveTo(x - 0.6, -22)..cubicTo(x - 1.4, -27, x + 2, -28, x + 3, -31)..cubicTo(x + 4, -28, x + 7.4, -27, x + 6.6, -22)..close(), d);
    }
  }

  void _bahnsteig(Canvas c, Buehne b, Ankunftsstand a) {
    final dick = 0.5 + 1.5 * a.anteil(_warten);
    verlauf(c, Rect.fromLTRB(0, 0, b.breit, b.tief + 1), const [Color(0xFF8F9DBC), Color(0xFF4B5879), Color(0xFF161C2C)], const [0, 0.24, 1]);
    // Schneekante, die beim Warten wächst.
    final p = Path()..moveTo(-1, 3);
    for (var x = -1.0; x <= b.breit + 2; x += 3) {
      p.lineTo(x, 1.2 - dick * (0.8 + 0.2 * math.sin(x * 0.7)));
    }
    c.drawPath(p..lineTo(b.breit + 2, 3)..close(), Paint()..color = _weiss);
    // Fußspuren im leeren Schnee.
    if (a.i == _leer || a.i == _zug && a.mal > 0) {
      final x0 = b.breit * 0.3, tuer = math.max(x0 + 24, b.breit * 0.6), bis = a.i == _leer ? 1.0 : a.mal / 3;
      for (var i = 0; i < 16; i++) {
        final w = i / 15;
        if (w > bis) break;
        c.drawOval(Rect.fromCenter(center: Offset(tuer - 2 - w * (tuer + 6), 2.6 + (i.isEven ? 0 : 1.7)), width: 2.8, height: 1), Paint()..color = const Color(0xFF42507A));
      }
    }
    // Dach mit Säulen, Eiszapfen und zwei Lampen.
    final abstand = math.max(44.0, b.breit / (b.breit / 58).ceilToDouble());
    for (var x = abstand * 0.12; x < b.breit + 8; x += abstand) {
      c
        ..drawRect(Rect.fromLTRB(x - 1.1, -54, x + 1.1, 1), Paint()..color = _eisen)
        ..drawRect(Rect.fromLTRB(x - 2, -2, x + 2, 1), Paint()..color = _eisen)
        ..drawRect(Rect.fromLTRB(x - 1.7, -45, x + 1.7, -44), Paint()..color = _eisen)
        ..drawPath(Path()..moveTo(x, -44)..cubicTo(x + 1, -50, x + 7, -52, x + 13, -54)..moveTo(x, -44)..cubicTo(x - 1, -50, x - 7, -52, x - 13, -54), strich(_eisen, 1))
        ..drawCircle(Offset(x + 5.4, -48), 1.9, strich(_eisen, 0.5))
        ..drawCircle(Offset(x - 5.4, -48), 1.9, strich(_eisen, 0.5));
    }
    c
      ..drawRect(Rect.fromLTRB(-1, -58, b.breit + 1, -54), Paint()..color = _eisen)
      ..drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, -58), Paint()..color = const Color(0xFF141822))
      ..drawRect(Rect.fromLTRB(-1, -56.4, b.breit + 1, -55.8), Paint()..color = const Color(0xFF39445C));
    for (var x = 2.0; x < b.breit; x += 3.4) {
      final l = 1 + 2.6 * wuerfel(x * 0.7);
      c.drawPath(Path()..moveTo(x, -54)..lineTo(x + 1, -54)..lineTo(x + 0.5, -54 + l)..close(), Paint()..color = const Color(0xCCB9C9E4));
    }
    for (var x = abstand * 0.62; x < b.breit + 8; x += abstand) {
      final w = 1 + 0.02 * math.sin(a.zeit * 11 + x);
      schein(c, Offset(x, -43), 27, _warm, 0.4 * w);
      c
        ..drawPath(Path()..moveTo(x - 4, -42)..lineTo(x + 4, -42)..lineTo(x + 17, 1)..lineTo(x - 17, 1)..close(), Paint()..shader = ui.Gradient.linear(Offset(x, -42), Offset(x, 1), const [Color(0x40FFD489), Color(0x08FFD489)]))
        ..drawOval(Rect.fromCenter(center: Offset(x, 1.8), width: 36, height: 4), Paint()..color = const Color(0x40FFD489))
        ..drawLine(Offset(x, -54), Offset(x, -46), strich(_eisen, 0.5))
        ..drawPath(Path()..moveTo(x - 4.4, -42)..quadraticBezierTo(x, -48.6, x + 4.4, -42)..close(), Paint()..color = _eisen)
        ..drawOval(Rect.fromCenter(center: Offset(x, -42), width: 5, height: 2.2), Paint()..color = const Color(0xFFFFEFC4));
    }
  }

  /// Die Bahnhofsuhr. Beim Warten laufen ihre Zeiger drei Stunden weit.
  void _uhr(Canvas c, Offset o, Ankunftsstand a) {
    final w = a.anteil(_warten) * 3, stunde = (5.3 + w) / 12 * 2 * math.pi, minute = (0.3 + w) * 2 * math.pi;
    schein(c, o, 15, const Color(0xFFF6EBCB), 0.4);
    c
      ..drawRect(Rect.fromLTRB(o.dx - 0.6, -54, o.dx + 0.6, o.dy - 6), Paint()..color = _eisen)
      ..drawCircle(o, 7.4, Paint()..color = _eisen)
      ..drawCircle(o, 6.4, Paint()..color = const Color(0xFFF6EED8));
    for (var i = 0; i < 12; i++) {
      final v = Offset(math.sin(i * math.pi / 6), -math.cos(i * math.pi / 6));
      c.drawLine(o + v * 5.6, o + v * (i % 3 == 0 ? 4.4 : 5), strich(const Color(0xFF23202A), i % 3 == 0 ? 0.6 : 0.3));
    }
    c
      ..drawLine(o, o + Offset(math.sin(stunde), -math.cos(stunde)) * 3.4, strich(const Color(0xFF23202A), 0.95))
      ..drawLine(o, o + Offset(math.sin(minute), -math.cos(minute)) * 5, strich(const Color(0xFF23202A), 0.55))
      ..drawCircle(o, 0.7, Paint()..color = const Color(0xFFB3202F));
  }

  void _dich(Canvas c, double x, Ankunftsstand a) {
    final kalt = a.anteil(_warten), t = a.zeit;
    // Erst holt man Luft, dann kommt es.
    final n = a.i == _zug && a.mal > 0 ? a.seit : 9.0, holt = sanft(n, 0, 0.3) * (1 - sanft(n, 0.3, 0.42)), hatschi = sanft(n, 0.32, 0.42) * (1 - sanft(n, 0.55, 1.0));
    final zittert = kalt * 0.12 * math.sin(t * 31) * (a.i <= _paris ? 1 : 0.4), kribbelt = a.i == _zug && a.mal == 0 && a.her(_zug) > 5.4 ? 0.05 * math.sin(t * 17) : 0.0;
    c
      ..save()
      ..translate(x + zittert, 0);
    _koffer(c, const Offset(-8.6, 0.6), kalt);
    _du.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.55 + 0.2 * (a.i >= _zug ? 1 : 0),
      zeit: t,
      nickt: -0.32 * holt + 0.5 * hatschi + kribbelt,
      beugt: -0.12 * holt + 0.34 * hatschi,
      augenZu: holt > 0.4 || hatschi > 0.05,
      hand: hatschi > 0.05 || holt > 0.3 ? const Offset(3.6, -22.6) : (kalt > 0.3 && a.i <= _paris ? Offset(3.4, -16.2 + 0.4 * math.sin(t * 13)) : null),
      andere: kalt > 0.3 && a.i <= _paris ? Offset(3.8, -15.4 - 0.4 * math.sin(t * 13)) : null,
      amKopf: (c) {
        // Rote Nase, und auf dem Hut liegt der Schnee.
        c.drawCircle(const Offset(2.75, 0.35), 0.55, Paint()..color = const Color(0xFFD9404A).withValues(alpha: 0.85 * kalt));
      },
    );
    if (kalt > 0.05) {
      c
        ..save()
        ..drawPath(Path()..moveTo(-1.6, -28.4)..quadraticBezierTo(0.6, -28.4 - 3.2 * kalt * (1 - hatschi), 2.4, -28.1)..close(), Paint()..color = _weiss.withValues(alpha: (1 - hatschi) * (a.mal > 0 ? 0 : 1)))
        ..drawPath(Path()..moveTo(-3.2, -20.6)..quadraticBezierTo(-2, -20.8 - 1.2 * kalt, -0.6, -20.8)..close(), Paint()..color = _weiss)
        ..restore();
    }
    if (hatschi > 0) {
      final w = sanft(n, 0.34, 0.8);
      for (var i = 0; i < 12; i++) {
        final r = 4 + 15 * w * (0.4 + 0.6 * wuerfel(i)), v = (wuerfel(i + 9) - 0.5) * 0.9 + 0.12;
        c.drawCircle(Offset(7 + math.cos(v) * r, -19 + math.sin(v) * r), 0.42, Paint()..color = Color.fromRGBO(225, 235, 250, 0.8 * (1 - w)));
      }
    }
    // Der Atem.
    final h = (t * 0.42) % 1;
    schein(c, Offset(4.6 + h * 5, -23 - h * 2), 1.4 + h * 3.4, const Color(0xFFE2E8F4), 0.42 * (1 - h) * (1 - hatschi));
    c.restore();
  }

  static void _koffer(Canvas c, Offset o, double kalt) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRRect(RRect.fromLTRBR(-5.4, -8.4, 5.4, 0, const Radius.circular(0.9)), Paint()..color = const Color(0xFF7A4B2C))
      ..drawRect(const Rect.fromLTRB(-3.4, -8.4, -2.4, 0), Paint()..color = const Color(0xFF52301C))
      ..drawRect(const Rect.fromLTRB(2.4, -8.4, 3.4, 0), Paint()..color = const Color(0xFF52301C))
      ..drawArc(const Rect.fromLTRB(-1.6, -10.2, 1.6, -7.2), math.pi, math.pi, false, strich(const Color(0xFF52301C), 0.7))
      // Ein Aufkleber von einer früheren Reise.
      ..drawCircle(const Offset(0, -4.2), 1.7, Paint()..color = const Color(0xFFE2C46C))
      ..drawPath(Path()..moveTo(-1.1, -3.5)..lineTo(0, -5.4)..lineTo(1.1, -3.5)..close(), Paint()..color = const Color(0xFFB5533C));
    if (kalt > 0.05) c.drawPath(Path()..moveTo(-5.6, -8.2)..quadraticBezierTo(0, -8.6 - 2.2 * kalt, 5.6, -8.2)..close(), Paint()..color = _weiss);
    if (kalt > 0.55) {
      // Eine Taube wartet mit.
      final an = sanft(kalt, 0.55, 0.7);
      c
        ..translate(0.6, -9.6 - 14 * (1 - an))
        ..drawPath(Path()..moveTo(-3.6, -0.4)..quadraticBezierTo(-1, -3.6, 1.4, -2.8)..quadraticBezierTo(2.2, -5, 3.4, -3.6)..lineTo(4.2, -3.2)..lineTo(3.3, -2.8)..quadraticBezierTo(2.8, 0.4, 0, 0.6)..close(), Paint()..color = const Color(0xFF8792A8))
        ..drawCircle(const Offset(2.8, -3.7), 0.22, Paint()..color = const Color(0xFF17131A));
    }
    c.restore();
  }

  /// Beim Warten gehen die anderen im Zeitraffer vorbei.
  void _vorbei(Canvas c, Buehne b, Ankunftsstand a) {
    for (final (i, f) in _leute.indexed) {
      final w = (a.getan * 1.15 - i * 0.19) / 0.2;
      if (w < 0 || w > 1) continue;
      final hin = i.isEven, x = (hin ? w : 1 - w) * (b.breit + 24) - 12;
      c
        ..save()
        ..translate(x, 3.2 + i % 2)
        ..scale(hin ? 1 : -1, 1);
      f.male(c, weg: w * 150, tempo: 1, licht: 0.35, zeit: a.zeit, inDerHand: i % 3 == 0 ? (c) => c.drawRRect(RRect.fromLTRBR(-3, 0, 3, 5, const Radius.circular(0.6)), Paint()..color = const Color(0xFF3E2C22)) : null);
      c.restore();
    }
  }

  // ------------------------------------------------------------------ Der Zug

  static double _fehlt(double da) => da >= 4.6 ? 0 : 330 * math.pow(1 - da / 4.6, 2.2).toDouble();

  void _maleZug(Canvas c, Buehne b, double tuer, double da, Ankunftsstand a) {
    // Die Tür liegt im Wagen bei 84. Davor und danach noch je ein Wagen, ganz vorn die Lokomotive.
    final x = tuer - 84 - _fehlt(da), offen = sanft(da, 4.9, 5.5);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(-1, -54, b.breit + 1, 2))
      ..drawRect(Rect.fromLTRB(-1, -4, b.breit + 1, 1.2), Paint()..color = const Color(0xFF10141F));
    for (final w in const [-226.0, -113.0, 0.0, 113.0]) {
      if (x + w > b.breit + 4 || x + w + 112 < -4) continue;
      c
        ..save()
        ..translate(x + w, 0)
        ..drawPicture(_wagen);
      if (w == 0) _tuerAuf(c, offen, a);
      c.restore();
    }
    if (x + 226 < b.breit + 4) {
      c
        ..save()
        ..translate(x + 226, 0);
      lok(c, x);
      c.restore();
    }
    c.restore();
    // Das Licht aus der Tür fällt auf den Schnee.
    if (offen > 0) {
      c.drawPath(Path()..moveTo(tuer - 3.6, 0.6)..lineTo(tuer + 3.6, 0.6)..lineTo(tuer + 8, 7)..lineTo(tuer - 13, 7)..close(), Paint()..color = _warm.withValues(alpha: 0.42 * offen));
    }
    _schatten(c, b, tuer, da, a);
  }

  static void _maleWagen(Canvas c) {
    c
      ..drawPath(Path()..moveTo(1, -36)..quadraticBezierTo(4, -40.4, 16, -40.8)..lineTo(96, -40.8)..quadraticBezierTo(108, -40.4, 111, -36)..close(), Paint()..color = const Color(0xFF2A3346))
      ..drawPath(Path()..moveTo(3, -38)..quadraticBezierTo(8, -41.4, 16, -41.6)..lineTo(96, -41.6)..quadraticBezierTo(104, -41.4, 109, -38)..quadraticBezierTo(56, -40.6, 3, -38)..close(), Paint()..color = _weiss)
      ..drawRect(const Rect.fromLTRB(1, -36, 111, -3), Paint()..color = _lack)
      ..drawRect(const Rect.fromLTRB(1, -36, 111, -32.6), Paint()..color = const Color(0xFF16233F))
      ..drawRect(const Rect.fromLTRB(1, -32.8, 111, -32.3), Paint()..color = _gold)
      ..drawRect(const Rect.fromLTRB(1, -14.6, 111, -14), Paint()..color = _gold)
      ..drawRect(const Rect.fromLTRB(1, -6.4, 111, -5.9), Paint()..color = _gold)
      ..drawRect(const Rect.fromLTRB(-1.2, -34, 1.2, -4), Paint()..color = const Color(0xFF0D111B));
    for (var i = 0; i < 8; i++) {
      final x = 6.0 + i * 12.8 + (i >= 6 ? 12.4 : 0);
      if (x > 100) continue;
      final r = Rect.fromLTWH(x, -30, 9, 13);
      c
        ..drawRRect(RRect.fromRectAndRadius(r.inflate(0.8), const Radius.circular(1.2)), Paint()..color = _gold)
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)), Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFFFE6B0), Color(0xFFE8A957)]))
        // Vorhang, Tischlampe, manchmal ein Kopf.
        ..drawPath(Path()..moveTo(x, -30)..lineTo(x + 3, -30)..quadraticBezierTo(x + 2.4, -24, x, -21)..close(), Paint()..color = const Color(0xFFA83A3A))
        ..drawPath(Path()..moveTo(x + 9, -30)..lineTo(x + 6, -30)..quadraticBezierTo(x + 6.6, -24, x + 9, -21)..close(), Paint()..color = const Color(0xFFA83A3A))
        ..drawPath(Path()..moveTo(x + 3.2, -19.4)..lineTo(x + 5.8, -19.4)..lineTo(x + 5.2, -21.6)..lineTo(x + 3.8, -21.6)..close(), Paint()..color = const Color(0xFFFFF4D2));
      if (i % 3 == 1) {
        c
          ..drawCircle(Offset(x + 5.6, -23.4), 1.9, Paint()..color = const Color(0xFF5B3426))
          ..drawRRect(RRect.fromLTRBR(x + 3.2, -21.4, x + 8.2, -15, const Radius.circular(1.8)), Paint()..color = const Color(0xFF5B3426))
          ..drawRect(Rect.fromLTRB(x - 0.4, -17, x + 9.4, -16.2), Paint()..color = _gold);
      }
    }
    // Drehgestelle, halb im Dunkeln.
    for (final x in const [14.0, 24.0, 86.0, 96.0]) {
      c.drawCircle(Offset(x, -1.6), 3.4, strich(const Color(0xFF2B3346), 1));
    }
  }

  /// Die Tür liegt bei 84 im Wagen; [offen] zieht sie nach innen auf.
  static void _tuerAuf(Canvas c, double offen, Ankunftsstand a) {
    const r = Rect.fromLTRB(79.6, -31, 88.4, -3);
    c.drawRect(r.inflate(0.7), Paint()..color = _gold);
    if (offen > 0) {
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFFFF0C8), Color(0xFFF0B763)]));
      for (var i = 0; i < 2; i++) {
        c.drawRect(Rect.fromLTWH(80.4, -2.4 + i * 1.6, 7.2, 0.9), Paint()..color = const Color(0xFF454E63));
      }
    }
    final b = 8.8 * (1 - offen * 0.82);
    c
      ..drawRect(Rect.fromLTWH(79.6, -31, b, 28), Paint()..color = mische(const Color(0xFF284070), const Color(0xFF14203B), offen))
      ..drawRect(Rect.fromLTWH(79.6 + b * 0.2, -28.6, b * 0.6, 10), Paint()..color = const Color(0xFFFFE1A3))
      ..drawCircle(Offset(79.6 + b * 0.86, -15.6), 0.6, Paint()..color = _gold);
  }

  /// Die Lokomotive von der Seite, 112 lang, hinten links im Nullpunkt; die Räder drehen sich mit [weg].
  static void lok(Canvas c, double weg) {
    const kessel = Color(0xFF12151D), kante = Color(0xFF39445C);
    // Tender und Führerhaus, dann der lange Kessel mit Dampfdom und Schlot.
    c
      ..drawRRect(RRect.fromLTRBR(1, -29, 34, -5, const Radius.circular(1)), Paint()..color = kessel)
      ..drawPath(Path()..moveTo(3, -29)..quadraticBezierTo(18, -35, 32, -29)..close(), Paint()..color = const Color(0xFF0A0C11))
      ..drawRect(const Rect.fromLTRB(1, -9, 34, -8.4), Paint()..color = const Color(0xFFA3262E))
      ..drawRect(const Rect.fromLTRB(37, -38, 53, -5), Paint()..color = kessel)
      ..drawRRect(RRect.fromLTRBR(35, -40, 55, -37.4, const Radius.circular(1)), Paint()..color = const Color(0xFF0A0C11))
      ..drawRect(const Rect.fromLTRB(41, -33, 49, -24), Paint()..color = const Color(0xFFF4B45C))
      ..drawRRect(RRect.fromLTRBR(52, -30, 106, -12, const Radius.circular(3)), Paint()..color = kessel)
      ..drawRect(const Rect.fromLTRB(52, -29, 106, -27.6), Paint()..color = kante)
      ..drawPath(Path()..moveTo(66, -30)..lineTo(66, -34)..quadraticBezierTo(70, -38, 74, -34)..lineTo(74, -30)..close(), Paint()..color = kessel)
      ..drawPath(Path()..moveTo(94, -30)..lineTo(93.4, -39)..lineTo(101.6, -39)..lineTo(101, -30)..close(), Paint()..color = kessel)
      ..drawRect(const Rect.fromLTRB(92.6, -40.4, 102.4, -38.6), Paint()..color = kante)
      ..drawRect(const Rect.fromLTRB(52, -12.6, 112, -9.8), Paint()..color = const Color(0xFFA3262E));
    schein(c, const Offset(110, -23), 34, const Color(0xFFFFF2CC), 0.7);
    c.drawCircle(const Offset(107, -23), 2.6, Paint()..color = const Color(0xFFFFF8E2));
    for (final x in const [60.0, 74.0, 88.0]) {
      c
        ..save()
        ..translate(x, -6)
        ..rotate(weg / 6.4)
        ..drawCircle(Offset.zero, 6.4, strich(const Color(0xFF8E2129), 1.4));
      for (var i = 0; i < 6; i++) {
        c.drawLine(Offset.zero, Offset(math.cos(i * math.pi / 3), math.sin(i * math.pi / 3)) * 5.8, strich(const Color(0xFF8E2129), 0.7));
      }
      c.restore();
    }
    final k = Offset(math.cos(weg / 6.4), math.sin(weg / 6.4)) * 3.4;
    c.drawLine(const Offset(60, -6) + k, const Offset(88, -6) + k, strich(const Color(0xFFB9C3D6), 1.2));
  }

  /// Wer da aussteigt, sieht man nicht: ein Mantel im Gegenlicht, dann nur noch Dampf.
  static void _schatten(Canvas c, Buehne b, double tuer, double da, Ankunftsstand a) {
    if (a.i != _zug || da < 5.2) return;
    final n = a.mal - (a.mal > 0 && a.seit < 0.55 ? 1 : 0), x0 = b.breit * 0.3;
    if (n >= 3) return;
    final o = switch (n) { 0 => Offset(tuer, -1.6), 1 => Offset(tuer + (x0 - tuer) * 0.42, 0.6), _ => Offset(x0 + 11, 1.4) };
    final g = switch (n) { 0 => 0.92, 1 => 1.0, _ => 1.08 };
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(-g, g)
      ..drawPath(
        Path()
          ..moveTo(-3.6, 0)
          ..cubicTo(-4.6, -8, -4.8, -15, -3.8, -19)
          ..quadraticBezierTo(-2.6, -21.4, -1, -21.6)
          ..quadraticBezierTo(-2.8, -23.6, -1.8, -25.4)
          ..lineTo(-4.2, -25.4)
          ..quadraticBezierTo(-1.8, -26.4, -1.7, -26.8)
          ..quadraticBezierTo(0.2, -30, 2.2, -26.8)
          ..quadraticBezierTo(2.6, -26.2, 4.6, -25.2)
          ..lineTo(2.4, -25.2)
          ..quadraticBezierTo(3, -23.4, 1.4, -21.6)
          ..quadraticBezierTo(3.4, -21, 3.8, -18)
          ..cubicTo(4.4, -12, 4.2, -6, 4, 0)
          ..close(),
        Paint()..color = const Color(0xFF151A28),
      )
      ..restore();
  }

  static void _dampf(Canvas c, Buehne b, double tuer, double da, double t) {
    final stark = sanft(da, 0.4, 3.4) * (1 - 0.45 * sanft(da, 9, 16));
    for (var i = 0; i < 15; i++) {
      final leben = (t * (0.13 + 0.07 * wuerfel(i)) + wuerfel(i + 30)) % 1, x = tuer - 34 + wuerfel(i + 7) * 72 - leben * 16 - _fehlt(da) * 0.35, r = 5 + 11 * leben;
      schein(c, Offset(x, -1 - leben * 19), r * 1.35, const Color(0xFFE4EAF5), stark * 0.62 * math.sin(leben * math.pi));
    }
  }

  // ------------------------------------------------------------------ Gedanken und Augenlider

  /// Paris im Kopf: der Turm, die Sonne, ein Balkon mit Stuhl.
  static void _traum(Canvas c, Buehne b, Offset von, double da, double t) {
    final auf = Curves.easeOutBack.transform((da / 0.7).clamp(0.0, 1.0));
    if (auf <= 0) return;
    final mitte = Offset(math.min(b.breit - 24, von.dx + 27), -39 + 0.7 * math.sin(t * 1.3)), wolke = Paint()..color = const Color(0xFFF4EFE2);
    for (final (w, r) in const [(0.16, 1.0), (0.36, 1.7)]) {
      c.drawCircle(Offset.lerp(von, mitte + const Offset(-13, 7), w * 1.7)!, r * auf, wolke);
    }
    c
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..scale(auf);
    final rand = Path()..fillType = PathFillType.nonZero;
    for (final (x, y, r) in const [(-14.0, 1.0, 7.0), (-8.0, -6.0, 7.6), (1.0, -8.0, 8.4), (10.0, -5.0, 8.0), (15.0, 2.0, 7.0), (8.0, 7.0, 7.4), (-3.0, 8.0, 8.0), (-11.0, 6.0, 6.6), (0.0, 0.0, 11.0)]) {
      rand.addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
    }
    c
      ..drawPath(rand, wolke)
      ..drawCircle(const Offset(8, -6), 3.2, Paint()..color = const Color(0xFFF2B84F));
    const turm = Color(0xFF55627F);
    c
      ..drawPath(
        Path()
          ..moveTo(-7.6, 9)
          ..cubicTo(-4.2, 4, -3.2, -3, -2.6, -11.6)
          ..lineTo(-2, -11.6)
          ..cubicTo(-1.4, -3, -0.4, 4, 3, 9)
          ..lineTo(0.8, 9)
          ..quadraticBezierTo(-2.3, 4.6, -5.4, 9)
          ..close(),
        Paint()..color = turm,
      )
      ..drawRect(const Rect.fromLTRB(-5.2, 2.6, 0.6, 3.6), Paint()..color = turm)
      ..drawRect(const Rect.fromLTRB(-4, -3, -0.6, -2.2), Paint()..color = turm)
      // Balkon mit Gitter, ein Stuhl, eine Tasse, die dampft.
      ..drawRect(const Rect.fromLTRB(4.6, 9.4, 18, 10.4), Paint()..color = const Color(0xFF2B2430))
      ..drawRect(const Rect.fromLTRB(4.6, 4.6, 18, 5.2), Paint()..color = const Color(0xFF2B2430));
    for (var x = 5.0; x < 18; x += 1.6) {
      c.drawLine(Offset(x, 5), Offset(x, 9.6), strich(const Color(0xFF2B2430), 0.3));
    }
    c
      ..drawRect(const Rect.fromLTRB(9.6, 1.6, 10.4, 9), Paint()..color = const Color(0xFFB5533C))
      ..drawRect(const Rect.fromLTRB(9.6, 6, 13.6, 6.8), Paint()..color = const Color(0xFFB5533C))
      ..drawPath(Path()..moveTo(15.4, 3.4)..quadraticBezierTo(16.4, 2.2, 15.4, 1)..quadraticBezierTo(14.4, -0.2, 15.4, -1.4), strich(const Color(0x9955627F), 0.4))
      ..drawRect(const Rect.fromLTRB(14.6, 3.6, 16.4, 4.8), Paint()..color = const Color(0xFF55627F))
      ..restore();
  }

  /// Wie weit die Augen zu sind, 0 bis 1.
  static double _zu(Ankunftsstand a) {
    if (a.i == _zug && a.mal > 0) {
      final n = a.seit;
      return a.mal == 3 ? sanft(n, 0.22, 0.36) : sanft(n, 0.22, 0.36) * (1 - sanft(n, 0.72, 1.0));
    }
    return a.i == _leer ? 1 - sanft(a.her(_leer), 2.5, 3.3) : 0;
  }

  static void _lider(Canvas c, Size s, Ankunftsstand a) {
    final zu = _zu(a);
    if (zu <= 0) return;
    final h = s.height * 0.56 * zu, p = Paint()..color = const Color(0xFF0B0709), bogen = s.height * 0.16 * (1 - zu);
    c
      ..drawPath(Path()..moveTo(0, 0)..lineTo(0, h + bogen)..quadraticBezierTo(s.width / 2, h - bogen, s.width, h + bogen)..lineTo(s.width, 0)..close(), p)
      ..drawPath(Path()..moveTo(0, s.height)..lineTo(0, s.height - h - bogen)..quadraticBezierTo(s.width / 2, s.height - h + bogen, s.width, s.height - h - bogen)..lineTo(s.width, s.height)..close(), p);
  }
}
