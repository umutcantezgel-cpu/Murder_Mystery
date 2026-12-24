import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../ui/widgets/portrait.dart';
import '../maschine_spiel.dart';
import 'maschinen.dart';
import 'stift.dart';

/// Der Burgwart zwischen Kartoffeln und Konserven, von oben. Um ihn herum drei Leute, die auf eine Ansage warten.
class ErsteHilfe extends Maschinenbild {
  ErsteHilfe(Rect frei, Size g) : super(frei, g, const Size(50, 77), const Size(106, 54));

  /// Ein Punkt am Körper: [u] vom Scheitel zu den Füßen, [v] quer. Hochkant liegt er mit dem Kopf oben, quer links.
  Offset _am(double u, double v) => hoch ? Offset(23 + v, 17 + u) : Offset(21 + u, 24 - v);
  Offset _kopf(int i) => hoch ? Offset(9 + 16 * i.toDouble(), 7) : Offset(97, 8 + 14.6 * i);
  Offset get _tuch => hoch ? const Offset(43.4, 48) : const Offset(82, 38.6);
  Offset get _beutel => hoch ? const Offset(43.4, 32) : const Offset(82, 23);
  Offset get _decke => hoch ? const Offset(43, 65) : const Offset(12, 43.6);

  Maschinenteil _von(Offset a, Offset b, double griff, {double naehe = 9}) => Maschinenteil(a, weg: b - a, griff: griff, naehe: naehe);

  @override
  late final teile = {
    'schulter': Maschinenteil(_am(16.4, 7.6), griff: 6),
    'brust': Maschinenteil(_am(22, -1), griff: 7.5),
    'seite': Maschinenteil(_am(27, 9), weg: _am(27, -7) - _am(27, 9), griff: 7),
    'decke': _von(_decke, _am(36, 0), 7.5, naehe: 11),
    'erbsen': _von(_beutel, _tuch, 6, naehe: 8),
    'wickel': _von(_tuch, _am(1.2, -1), 6.5),
    for (final (i, k) in const ['lampe', 'helfer', 'pfleger'].indexed) k: Maschinenteil(_kopf(i), griff: 7),
    'muetze': Maschinenteil(hoch ? const Offset(6, 27) : const Offset(17, 8), griff: 5),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'schulter' => s.wert('schulter') < 1,
    'brust' => s.wert('brust') < 1,
    'seite' => s.wert('seite') < 1,
    'erbsen' => s.wert('erbsen') < 1,
    'wickel' => s.wert('erbsen') >= 1 && s.wert('wickel') < 1,
    'decke' => s.wert('decke') < 1,
    'helfer' => s.wert('helfer') < 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) {
    'erbsen' => 'reibt',
    'decke' || 'wickel' => 'karte',
    'schulter' || 'helfer' => 'tippen',
    _ => 'stufe',
  };

  @override
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => s.gedrueckt && s.jetzt?.teil == 'brust' ? {'quelle_schlafatem': (laut: 0.7, tonhoehe: 1)} : const {};

  final _bilder = <String, ui.Image>{};

  @override
  void dispose() {
    for (final b in _bilder.values) {
      b.dispose();
    }
    _bilder.clear();
  }

  ui.Image _portraet(String k, LookDef look, {PortraitStimmung stimmung = PortraitStimmung.ruhig, double lid = 0}) => _bilder.putIfAbsent('$k${stimmung.name}$lid', () => rastere(const Size.square(230), (c) => PortraitPainter(look: look, background: false, stimmung: stimmung, lid: lid).paint(c, const Size.square(230))));

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 601), z = s.z;
    // Steinplatten in der Speisekammer.
    c.drawRect(alles, Paint()..color = const Color(0xFF4A4038));
    for (var y = alles.top, i = 0; y < alles.bottom; y += 11, i++) {
      for (var x = alles.left - (i.isEven ? 0 : 7); x < alles.right; x += 14) {
        s.koerper(s.blatt(13.5, 10.5, wellig: 0.4, r: 0.6).shift(Offset(x + 7, y + 5.5)), misch(const Color(0xFF8E8070), const Color(0xFF746858), z.naechste()), h: 0, glanz: 0.12, tief: 0.2, kante: 0.2);
      }
    }
    s.koernung(Path()..addRect(alles), 500, const Color(0x22FFFFFF), const Color(0x33000000), r: 0.14);
    // Was aus dem Regal gerollt ist.
    for (final (o, w, f) in hoch
        ? const [(Offset(6, 41), 0.5, Color(0xFFD98A4A)), (Offset(5.6, 58), 1.9, Color(0xFF7A9A5A)), (Offset(8, 71), 0.1, Color(0xFFB8584A)), (Offset(45.6, 20), 2.4, Color(0xFFD98A4A))]
        : const [(Offset(7, 20), 0.5, Color(0xFFD98A4A)), (Offset(34, 6), 1.9, Color(0xFF7A9A5A)), (Offset(48, 7), 0.1, Color(0xFFB8584A)), (Offset(70, 8), 2.4, Color(0xFFD98A4A))]) {
      s
        ..metall(gedreht(eckPfad(Offset.zero, 7.6, 5, 0.5), w, o), const Color(0xFFC3C8CC), h: 0.7)
        ..papier(gedreht(eckPfad(Offset.zero, 5.4, 5, 0), w, o), f, h: 0, fasern: 8)
        ..kreis(o, 1.1, ton(f, 0.3));
    }
    for (var i = 0; i < 5; i++) {
      final o = hoch ? Offset(z.zwischen(2, 9), z.zwischen(47, 53)) : Offset(z.zwischen(56, 64), z.zwischen(4, 9));
      s.koerper(s.klecks(o, 1.5, 1.2), const Color(0xFFB08A5A), h: 0.4);
    }
    // Die Mütze. Sie hat das Schlimmste abgefangen.
    final m = teile['muetze']!.ort;
    s
      ..koerper(s.klecks(m, 4.4, 3.8, unruhe: 0.06), const Color(0xFF5E6B4E), h: 0.8)
      ..koerper(gedreht(Path()..moveTo(-3.6, 2.4)..quadraticBezierTo(0, 5.8, 3.6, 2.4)..quadraticBezierTo(0, 3.6, -3.6, 2.4)..close(), 0.4, m), const Color(0xFF44503A), h: 0.4)
      ..linie(gedreht(Path()..moveTo(-1.8, -1.4)..quadraticBezierTo(0, 0.4, 1.8, -1), 0.4, m), const Color(0x66202818), 0.6)
      ..kreis(m, 0.5, const Color(0xFF44503A));
    // Adnans Lampe hält einen Kreis hell.
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(_am(20, 0), hoch ? 46 : 60, const [Color(0x33FFE8B0), Color(0x00000000), Color(0xAA0C0806)], const [0, 0.55, 1]));
  }

  /// Der Burgwart. [w] ist, wie weit er auf der Seite liegt, [atem] hebt die Brust.
  void _burgwart(Canvas c, LookDef? wer, double w, double atem, bool wach) {
    c
      ..save()
      ..translate(_am(0, 0).dx, _am(0, 0).dy);
    if (!hoch) c.rotate(-math.pi / 2);
    final s = Stift(c, 602), dx = -2.6 * w, b = (1 - 0.26 * w) * (1 + 0.022 * atem);
    const cord = Color(0xFF6A5238), weste = Color(0xFF7A6A55), hemd = Color(0xFFD8CDB8), stiefel = Color(0xFF3A2C22);
    // Beine: Auf der Seite sind die Knie angewinkelt, damit er nicht zurückrollt.
    for (final d in const [1.0, -1.0]) {
      final huefte = Offset(dx + d * 3.6 * b, 31), knie = Offset(dx + d * 4.2 - 7.4 * w * (d < 0 ? 1 : 0.7), 41 - 2 * w * (d < 0 ? 1 : 0)), fuss = Offset(dx + d * 4.4 + 0.6 * w, 51 - 1.4 * w * (d < 0 ? 1 : 0));
      final p = Path()..moveTo(huefte.dx, huefte.dy)..quadraticBezierTo(knie.dx, knie.dy, fuss.dx, fuss.dy);
      s
        ..strang(p, cord, 6.2, h: 0.8, glanz: false)
        ..linie(p.shift(const Offset(-1, 0)), const Color(0x33FFE0B0), 0.3)
        ..linie(p.shift(const Offset(1, 0)), const Color(0x44180C04), 0.3)
        ..koerper(gedreht(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2.8, -1.4, 2.8, 5), const Radius.circular(2.4))), d * -0.3 + 0.3 * w, fuss), stiefel, h: 0.8);
    }
    // Arme: einer liegt neben ihm, der andere kommt auf der Seite unter die Wange.
    final hand1 = Offset.lerp(const Offset(-11.4, 29), const Offset(-7.6, 9.6), w)!, hand2 = Offset.lerp(const Offset(11.4, 28), const Offset(-6.4, 25), w)!;
    void arm(Offset schulter, Offset beuge, Offset hand) {
      s
        ..strang(Path()..moveTo(schulter.dx, schulter.dy)..quadraticBezierTo(beuge.dx, beuge.dy, hand.dx, hand.dy), hemd, 4.6, h: 0.7, glanz: false)
        ..koerper(kreisPfad(hand, 2.1), wer == null ? const Color(0xFFE0B79A) : _haut(wer), h: 0.4);
    }

    arm(Offset(dx - 7.6 * b, 17.4), Offset.lerp(const Offset(-12.4, 23), const Offset(-13, 15), w)!, hand1);
    // Der Rumpf in der Strickweste mit den vielen Taschen.
    final rumpf = Path()
      ..moveTo(dx - 7.4 * b, 14.4)
      ..cubicTo(dx - 10.6 * b, 17, dx - 9.8 * b, 27, dx - 8.4 * b, 33)
      ..quadraticBezierTo(dx, 35.4, dx + 8.4 * b, 33)
      ..cubicTo(dx + 9.8 * b, 27, dx + 10.6 * b, 17, dx + 7.4 * b, 14.4)
      ..quadraticBezierTo(dx, 11.6, dx - 7.4 * b, 14.4)
      ..close();
    s.koerper(rumpf, weste, h: 1, glanz: 0.14, tief: 0.26);
    c
      ..save()
      ..clipPath(rumpf);
    for (var y = 13.0; y < 34; y += 1.1) {
      s.linie(Path()..moveTo(dx - 11, y)..quadraticBezierTo(dx, y + 1.4, dx + 11, y), const Color(0x22201408), 0.3);
    }
    s.linie(Path()..moveTo(dx - 2 * w, 12)..lineTo(dx - 2.4 * w, 34), const Color(0x88302418), 0.4);
    for (var i = 0; i < 5; i++) {
      s.kreis(Offset(dx - 2 * w + 0.9, 16 + i * 3.4), 0.55, const Color(0xFF3A2C20));
    }
    for (final (x, y) in const [(-5.6, 20.0), (5.2, 20.0), (-5.6, 27.4), (5.2, 27.4)]) {
      s
        ..koerper(eckPfad(Offset(dx + x * b, y), 4.2 * b, 3.8, 0.5), ton(weste, 0.06), h: 0.3)
        ..strich(Offset(dx + (x - 2) * b, y - 1), Offset(dx + (x + 2) * b, y - 1), const Color(0x66302418), 0.24);
    }
    // Der Gürtel mit dem leeren Karabiner.
    s
      ..koerper(Path()..addRect(Rect.fromLTRB(dx - 11, 31, dx + 11, 32.9)), const Color(0xFF3A2A1C), h: 0)
      ..metall(eckPfad(Offset(dx, 32), 2.6, 2.3, 0.4), const Color(0xFFC9A85C), h: 0.2)
      ..linie(ovalPfad(Offset(dx + 5.4 * b, 33), 1.6, 2.4), const Color(0xFFC9CDD0), 0.4);
    c.restore();
    arm(Offset(dx + 7.6 * b, 17.4), Offset.lerp(const Offset(12.6, 22), const Offset(6, 24), w)!, hand2);
    // Der Kopf, von oben gesehen und sehr friedlich.
    if (wer != null) {
      const g = 21.0;
      c
        ..save()
        ..translate(dx * 1.2, 11)
        ..rotate(-0.3 * w)
        ..drawImageRect(_portraet('burgwart', wer, lid: wach ? 0 : 1), const Rect.fromLTWH(0, 0, 230, 178), Rect.fromLTWH(-g / 2, -12.4, g, g * 178 / 230), Paint()..filterQuality = FilterQuality.medium);
      // Eine Beule wie ein Hühnerei.
      s
        ..koerper(gedreht(ovalPfad(Offset.zero, 4, 3), 0.5, const Offset(3.9, -9)), const Color(0xFFEFC2A8), h: 0.4, glanz: 0.45, tief: 0.12)
        ..linie(Path()..addArc(const Rect.fromLTRB(1.6, -11.2, 6.4, -7), -0.9, 1.6), const Color(0x66C08870), 0.3);
      c.restore();
    }
    c.restore();
  }

  Color _haut(LookDef l) => Color(int.parse(l.skin.substring(1), radix: 16) | 0xFF000000);

  void _deckeMalen(Canvas c, Offset o, double auf, double atem) {
    final s = Stift(c, 603);
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (!hoch) c.rotate(-math.pi / 2);
    final b = ui.lerpDouble(10, 26, auf)! * (1 + 0.012 * atem * auf), h = ui.lerpDouble(9, 34, auf)!, p = s.blatt(b, h, wellig: 0.5 * auf + 0.1, r: 1.6);
    s.koerper(p, const Color(0xFF8C4A44), h: 1.1, glanz: 0.14, tief: 0.22);
    c
      ..save()
      ..clipPath(p);
    final n = auf > 0.5 ? 7 : 3;
    for (var i = 0; i <= n; i++) {
      s
        ..strich(Offset(-b / 2 + b * i / n, -h), Offset(-b / 2 + b * i / n, h), const Color(0x55F6E2B8), 0.9)
        ..strich(Offset(-b, -h / 2 + h * i / n), Offset(b, -h / 2 + h * i / n), const Color(0x55304A5A), 1.1);
    }
    // Darunter zeichnen sich die Beine ab.
    if (auf > 0.5) {
      s
        ..linie(Path()..moveTo(-3, -h / 2)..cubicTo(-6, -4, -9, 2, -1, h / 2), const Color(0x44200C08), 2)
        ..linie(Path()..moveTo(-5, -h / 2)..cubicTo(-8, -4, -11, 2, -3, h / 2), const Color(0x33FFE8D0), 1.2)
        ..koerper(Path()..addRect(Rect.fromLTRB(-b, -h / 2, b, -h / 2 + 3)), const Color(0xFFE9DEC6), h: 0.3);
    } else {
      s.strich(Offset(-b, 0.6), Offset(b, 0.6), const Color(0x66200C08), 0.3);
    }
    c
      ..restore()
      ..restore();
  }

  void _handtuch(Canvas c) {
    final s = Stift(c, 606);
    final t = s.blatt(12, 11, wellig: 0.4).shift(_tuch);
    s.koerper(t, const Color(0xFFEFE6D4), h: 0.4, glanz: 0.14);
    c
      ..save()
      ..clipPath(t);
    for (final d in const [-4.0, -2.8, 2.8, 4.0]) {
      s.strich(_tuch + Offset(d, -8), _tuch + Offset(d, 8), const Color(0xFF5F86A8), 0.6);
    }
    c.restore();
  }

  void _erbsen(Canvas c, Offset o, {bool gewickelt = false, bool hand = false}) {
    final s = Stift(c, 604);
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (gewickelt) {
      final p = s.klecks(Offset.zero, 4.6, 3.6, unruhe: 0.07);
      s.koerper(p, const Color(0xFFEFE6D4), h: hand ? 1.6 : 0.7, glanz: 0.16);
      c
        ..save()
        ..clipPath(p);
      for (final d in const [-2.0, -1.0, 2.2, 3.2]) {
        s.strich(Offset(d - 1, -5), Offset(d + 1, 5), const Color(0xFF5F86A8), 0.5);
      }
      c.restore();
      s
        ..koerper(vieleck(const [Offset(3.6, -1.6), Offset(6.4, -3), Offset(6, 0), Offset(3.8, 0.6)]), const Color(0xFFE4D9C4), h: 0.3)
        ..hauch(const Offset(-1, -1), 6, const Color(0x55D8F0FF));
    } else {
      final p = s.blatt(8.4, 9.6, wellig: 0.5, r: 0.8);
      s
        ..koerper(p, const Color(0xFF6FA84E), h: hand ? 1.6 : 0.7, glanz: 0.34)
        ..papier(eckPfad(const Offset(0, -1), 6.4, 3.4, 0.6), const Color(0xFFF2F0DC), h: 0, fasern: 5);
      for (var i = 0; i < 9; i++) {
        s.koerper(kreisPfad(Offset(-2.4 + 2.4 * (i % 3), i < 3 ? -1 : 2 + (i ~/ 6) * 1.4), 0.7), const Color(0xFF8CC860), h: 0.1, glanz: 0.4);
      }
      s.strich(const Offset(-4, -4), const Offset(4, -4), const Color(0x88FFFFFF), 0.4);
    }
    c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 605), t = l.ruhig ? 0.0 : l.t, atem = math.sin(t * 1.7), w = spiel.wert('seite'), wach = spiel.geschafft;
    final ruck = math.exp(-l.runde * 6) * math.sin(l.runde * 30) * 0.4;
    if (spiel.wert('erbsen') < 1) _handtuch(c);
    c
      ..save()
      ..translate(ruck + 0.3 * math.sin(l.t * 40) * (l.wackelt['seite'] ?? 0), 0);
    _burgwart(c, l.wer, w, atem, wach);
    if (spiel.wert('decke') >= 1) _deckeMalen(c, wo('decke', spiel, l), l.frei['decke'] == null ? 1 : 0.7, atem);
    c.restore();
    if (spiel.wert('decke') < 1) _deckeMalen(c, wo('decke', spiel, l), 0, 0);
    // Wer die Hand auf die Brust legt, fühlt ihn atmen.
    if (spiel.gedrueckt && spiel.jetzt?.teil == 'brust') {
      final o = teile['brust']!.ort, u = (t * 0.27) % 1;
      for (final v in [u, (u + 0.5) % 1]) {
        s.linie(kreisPfad(o, 4 + 9 * v), Color.fromRGBO(255, 240, 200, 0.7 * (1 - v)), 0.4);
      }
      s.linie(Path()..addArc(Rect.fromCircle(center: o, radius: 6.4), -math.pi / 2, 2 * math.pi * spiel.wert('brust')), const Color(0xFFFFE08A), 0.9);
    }
    if (spiel.wert('erbsen') >= 1) {
      _erbsen(c, wo('wickel', spiel, l), gewickelt: true, hand: l.hand == 'wickel');
    } else {
      _erbsen(c, wo('erbsen', spiel, l) + Offset(0.3 * math.sin(l.t * 40) * (l.wackelt['erbsen'] ?? 0), 0), hand: l.hand == 'erbsen');
    }
    // Drei Gesichter im Lampenlicht. Einer rennt los.
    for (var i = 0; i < math.min(3, l.gaeste.length); i++) {
      final fort = i == 1 ? spiel.wert('helfer') : 0.0, k = _bilderNamen[i], o = _kopf(i) + Offset(0, 0.4 * math.sin(l.t * 36) * (l.wackelt[k] ?? 0)), r = 6.4;
      if (fort >= 1) {
        s
          ..koerper(kreisPfad(o, r), const Color(0xFF2A2420), h: 0, glanz: 0.1)
          ..linie(kreisPfad(o, r), const Color(0x66C9A85C), 0.5);
        for (var j = 0; j < 3; j++) {
          s.strich(o + Offset(-3 + j * 1.2, -2 + j * 2.0), o + Offset(1.6 + j * 1.2, -2 + j * 2.0), const Color(0x99F6E2B8), 0.4);
        }
        continue;
      }
      s
        ..schatten(kreisPfad(o, r), h: 0.8)
        ..koerper(kreisPfad(o, r), const Color(0xFF5A4A3A), h: 0, glanz: 0.2);
      c
        ..save()
        ..clipPath(kreisPfad(o, r))
        ..drawImageRect(_portraet(k, l.gaeste[i], stimmung: wach ? PortraitStimmung.freundlich : PortraitStimmung.ruhig), const Rect.fromLTWH(0, 0, 230, 230), Rect.fromCircle(center: o + const Offset(0, 0.8), radius: r), Paint()..filterQuality = FilterQuality.medium)
        ..restore();
      s.linie(kreisPfad(o, r), const Color(0xFFC9A85C), 0.7);
    }
  }

  static const _bilderNamen = ['lampe', 'helfer', 'pfleger'];
}
