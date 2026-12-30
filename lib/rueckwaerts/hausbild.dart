import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../geschichte/auftakt/fussgaenger.dart';
import 'aufgabe.dart' show Art, klemm, weich;
import 'dinge.dart';
import 'farben.dart';
import 'wachbild.dart' show maleOma;
import 'wiege.dart' show nachtmuetzchen;

IconData zeichenFuer(Art a) => switch (a) {
  Art.lampe => Icons.flashlight_on_rounded,
  Art.klopfen => Icons.sensor_door_rounded,
  Art.schmiere => Icons.visibility_rounded,
  Art.tragen => Icons.inventory_2_rounded,
  Art.schluessel => Icons.key_rounded,
  Art.plan => Icons.map_rounded,
  Art.foto => Icons.photo_camera_back_rounded,
  Art.telefon => Icons.call_rounded,
  Art.safe => Icons.lock_rounded,
  Art.seil => Icons.height_rounded,
};

void _icon(Canvas c, IconData i, Offset m, double gross, Color f) {
  final t = TextPainter(
    text: TextSpan(text: String.fromCharCode(i.codePoint), style: TextStyle(fontFamily: i.fontFamily, package: i.fontPackage, fontSize: gross, color: f, height: 1)),
    textDirection: TextDirection.ltr,
  )..layout();
  t.paint(c, m - Offset(t.width / 2, t.height / 2));
  t.dispose();
}

/// Das Haus im Schnitt: unter dem Dach das Schlafzimmer, darunter ein Zimmer je Aufgabe. Wer hineingeht, läuft hinüber.
class Hausbild extends StatelessWidget {
  const Hausbild({super.key, required this.zimmer, required this.station, required this.wirt, required this.leute, required this.drin, this.nr, this.laerm = 0});
  final List<Art> zimmer;

  /// Vor welcher Tür man steht. Alles davor ist schon hell.
  final int station;
  final Gast wirt;
  final List<LookDef> leute;

  /// Wer von [leute] ins Zimmer geht. Die anderen sitzen oben am Bett.
  final Set<int> drin;
  final int? nr;
  final double laerm;

  static const mass = Size(480, 330);

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: mass.width / mass.height,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: MediaQuery.disableAnimationsOf(context) || station == 0 ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, w, _) => RepaintBoundary(child: CustomPaint(painter: _Haus(this, w))),
    ),
  );
}

class _Haus extends CustomPainter {
  _Haus(this.b, this.weg);
  final Hausbild b;
  final double weg;

  int get _spalten => (b.zimmer.length / 2).ceil();

  /// Unten von links nach rechts, oben zurück: ein Weg, den man gehen kann.
  Rect _raum(int i) {
    final n = _spalten, unten = i < n, breit = 372.0 / n, k = unten ? i : 2 * n - 1 - i;
    return Rect.fromLTWH(54 + k * breit, unten ? 224 : 144, breit, 76).deflate(3);
  }

  @override
  void paint(Canvas c, Size g) {
    c.scale(g.width / Hausbild.mass.width);
    const ganz = Rect.fromLTRB(0, 0, 480, 330);
    c.verlauf(ganz, const [Nacht.tief, Color(0xFF22306E)]);
    c.schein(const Offset(420, 52), 90, const Color(0x55F3EBC6));
    c.kreis(const Offset(420, 52), 22, Nacht.mond);
    c.kreis(const Offset(411, 46), 19, const Color(0xFF141C42));
    for (var i = 0; i < 26; i++) {
      c.kreis(Offset((i * 97) % 480.0, (i * 41) % 118.0), i % 5 == 0 ? 1.8 : 1, Nacht.blass);
    }
    c.kasten(const Rect.fromLTRB(0, 302, 480, 330), const Color(0xFF10173A));
    // Mauern und Dach.
    c.kasten(const Rect.fromLTRB(46, 138, 434, 306), const Color(0xFF6D5B72), 3);
    c.form(Path()..addPolygon(const [Offset(22, 142), Offset(458, 142), Offset(346, 44), Offset(134, 44)], true), const Color(0xFF7A3A46), schatten: const Color(0xFF5B2B38));
    c.kasten(const Rect.fromLTRB(352, 22, 380, 76), const Color(0xFF5B2B38), 2);
    // Das Schlafzimmer.
    const bett = Rect.fromLTRB(150, 58, 330, 136);
    c.kasten(bett, Color.lerp(const Color(0xFF26235A), const Color(0xFF7A3A46), b.laerm)!, 4);
    c.save();
    c.clipRect(bett);
    c.block(const Rect.fromLTRB(168, 82, 180, 136), const Color(0xFF6A4A3A), rund: 3);
    c.kasten(const Rect.fromLTRB(176, 104, 292, 122), const Color(0xFFEDE6F6), 5);
    gast(c, b.wirt, const Offset(202, 102), gross: 0.26, miene: Miene.schlaf, hut: false, koerper: 30);
    nachtmuetzchen(c, const Offset(202, 89), 0.26);
    c.block(const Rect.fromLTRB(214, 98, 296, 128), const Color(0xFF5B70BA), rund: 9);
    c.kasten(const Rect.fromLTRB(170, 124, 298, 136), const Color(0xFF4C3329));
    for (final (i, (x, y, s)) in const [(228.0, 84.0, 9.0), (242.0, 74.0, 12.0), (260.0, 66.0, 15.0)].indexed) {
      final f = Nacht.blass.withValues(alpha: 1 - i * 0.22);
      c.zug(Path()..addPolygon([Offset(x, y), Offset(x + s, y), Offset(x, y + s), Offset(x + s, y + s)], false), 2.4, f);
    }
    c.restore();
    for (var i = 0; i < b.zimmer.length; i++) {
      _zimmer(c, i);
    }
    // Wer am Bett sitzt.
    var x = 306.0;
    for (final (i, look) in b.leute.indexed) {
      if (b.drin.contains(i)) continue;
      c.um(Offset(x, 134), 0, gross: 1.55, () => Fussgaenger(look, karton: false).male(c, weg: 0, tempo: 0, licht: 0.4, zeit: 0));
      x += 16;
    }
    _figuren(c);
  }

  void _zimmer(Canvas c, int i) {
    final r = _raum(i), da = i < b.station, hier = i == b.station;
    c.kasten(r, da ? const Color(0xFFE9C98A) : (hier ? const Color(0xFF46589E) : const Color(0xFF1C2550)), 3);
    if (hier) c.schein(r.center, r.height * 0.9, const Color(0x55FFD873));
    c.kasten(Rect.fromLTRB(r.left, r.bottom - 7, r.right, r.bottom), da ? const Color(0xFFB98A4A) : (hier ? const Color(0xFF2B3A78) : const Color(0xFF141B40)), 2);
    // Ein Durchgang zum nächsten Zimmer.
    final m = Offset(r.center.dx, r.top + 22);
    if (da) {
      c.kreis(m, 11, const Color(0xFF6E9A62));
      c.zug(Path()..addPolygon([m + const Offset(-5, 0), m + const Offset(-1, 4.5), m + const Offset(6, -4.5)], false), 3, Bunt.weiss);
    } else {
      _icon(c, zeichenFuer(b.zimmer[i]), m, 24, hier ? Nacht.lampe : const Color(0xFF6577BE));
    }
    if (hier) c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), stift(Nacht.lampe, 3));
  }

  void _figuren(Canvas c) {
    final ziel = _raum(b.station), start = b.station == 0 ? ziel : _raum(b.station - 1);
    final w = weich(weg), hinauf = start.top != ziel.top, drin = b.drin.toList();
    for (final (k, i) in drin.indexed) {
      final versatz = (k - (drin.length - 1) / 2) * math.min(26, ziel.width * 0.3), a = Offset(start.center.dx + versatz, start.bottom - 5), e = Offset(ziel.center.dx + versatz, ziel.bottom - 5);
      final p = Offset.lerp(a, e, w)!, geht = weg < 1 ? 1.0 : 0.0, links = e.dx < a.dx;
      c.um(p, 0, gross: 1.62, spiegel: links && !hinauf, () => Fussgaenger(b.leute[i], karton: false).male(c, weg: w * 60, tempo: geht, licht: 0.7, zeit: weg));
    }
    // Was sie dabeihaben, tragen sie zusammen.
    if (drin.isNotEmpty) maleDing(c, b.nr, Offset.lerp(Offset(start.center.dx, start.bottom - 5), Offset(ziel.center.dx, ziel.bottom - 5), w)! + Offset(0, -klemm(math.sin(w * math.pi)) * 3), 0.2);
  }

  @override
  bool shouldRepaint(_Haus old) => old.weg != weg || old.b.station != b.station || old.b.wirt != b.wirt;
}

/// Oma an ihrem Küchentisch: Funkgerät, Tee, und das, was heute zurückmuss.
class Kuechenbild extends StatelessWidget {
  const Kuechenbild({super.key, this.nr, this.leer = false, this.ende = false});
  final int? nr;

  /// Heute steht nichts auf dem Tisch.
  final bool leer;

  /// Alles ist zurück, jetzt stehen dort achtzig Kerzen.
  final bool ende;

  static const mass = Size(480, 300);

  @override
  Widget build(BuildContext context) => AspectRatio(aspectRatio: mass.width / mass.height, child: RepaintBoundary(child: CustomPaint(painter: _Kueche(nr, leer, ende))));
}

class _Kueche extends CustomPainter {
  const _Kueche(this.nr, this.leer, this.ende);
  final int? nr;
  final bool leer, ende;

  @override
  void paint(Canvas c, Size g) {
    c.scale(g.width / Kuechenbild.mass.width);
    const ganz = Rect.fromLTRB(0, 0, 480, 300);
    c.verlauf(ganz, const [Color(0xFF3A2F66), Color(0xFF5A4480)]);
    // Tapete, Fenster, Regal.
    for (var i = 0; i < 9; i++) {
      for (var k = 0; k < 5; k++) {
        c.kreis(Offset(24 + i * 56 + (k.isOdd ? 28 : 0), 22 + k * 44), 4, const Color(0x22FFFFFF));
      }
    }
    nachtfenster(c, const Rect.fromLTRB(28, 34, 118, 138));
    c.flaeche(Path()..addPolygon(const [Offset(16, 22), Offset(52, 22), Offset(20, 128)], true), const Color(0xFFD06A8C));
    c.flaeche(Path()..addPolygon(const [Offset(130, 22), Offset(94, 22), Offset(126, 128)], true), const Color(0xFFD06A8C));
    c.kasten(const Rect.fromLTRB(332, 82, 466, 92), const Color(0xFF9A5F3A), 2);
    for (final (i, z) in const [Zierrat.krug, Zierrat.dose, Zierrat.figur].indexed) {
      maleZierrat(c, z, Muster.values[i], Offset(356 + i * 43, 82), 0.72);
    }
    // Die Lampe über dem Tisch.
    c.schein(const Offset(236, 74), 240, const Color(0x88FFD98A));
    c.strich(const Offset(236, -4), const Offset(236, 14), 3, const Color(0xFF2A1F44));
    c.flaeche(Path()..addPolygon(const [Offset(214, 14), Offset(258, 14), Offset(278, 34), Offset(194, 34)], true), const Color(0xFFD9483B));
    maleOma(c, const Offset(236, 138), 0.98, miene: Miene.froh, blick: ende ? 0 : -0.3);
    // Der Tisch mit Wachstuch.
    c.kasten(const Rect.fromLTRB(-10, 232, 490, 310), const Color(0xFFF2E6D2));
    for (var i = 0; i < 25; i++) {
      c.kasten(Rect.fromLTWH(i * 40.0 - (i ~/ 13) * 500 + (i > 12 ? 0 : -10), i > 12 ? 258 : 238, 20, 20), const Color(0x44D9483B));
    }
    c.kasten(const Rect.fromLTRB(-10, 228, 490, 238), const Color(0xFFFFFBF0));
    // Funkgerät.
    c.block(const Rect.fromLTRB(30, 178, 144, 244), const Color(0xFF3F4C8E), rund: 8, schatten: const Color(0xFF2C3566));
    c.kasten(const Rect.fromLTRB(42, 190, 92, 214), Nacht.lampe, 3);
    c.strich(const Offset(66, 212), const Offset(76, 193), 2.4, Nacht.tinte);
    c.kreis(const Offset(116, 202), 12, const Color(0xFFC9D3F7));
    c.strich(const Offset(116, 202), const Offset(122, 194), 3, Nacht.tinte);
    for (var i = 0; i < 4; i++) {
      c.strich(Offset(46 + i * 12, 224), Offset(46 + i * 12, 236), 4, const Color(0xFF2C3566));
    }
    c.strich(const Offset(132, 178), const Offset(150, 108), 3, const Color(0xFFC9D3F7));
    c.kreis(const Offset(150, 106), 4, Nacht.rot);
    tasse(c, const Offset(184, 246), 0.62);
    if (ende) {
      c.block(const Rect.fromLTRB(300, 214, 440, 258), const Color(0xFFFDF0F4), rund: 8, schatten: const Color(0xFFE6C6D2));
      c.block(const Rect.fromLTRB(322, 180, 418, 218), const Color(0xFFF7D6DF), rund: 8, schatten: const Color(0xFFE2B0C0));
      for (var i = 0; i < 9; i++) {
        c.kasten(Rect.fromLTWH(328 + i * 10, 162, 4, 20), const Color(0xFF5B9BD0));
        c.oval(Rect.fromLTWH(327 + i * 10, 150, 6, 12), Nacht.lampe);
      }
    } else if (!leer) {
      maleDing(c, nr, const Offset(368, 254), 1.18);
    }
  }

  @override
  bool shouldRepaint(_Kueche old) => old.nr != nr || old.leer != leer || old.ende != ende;
}
