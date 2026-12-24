import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show faktZeichen;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'schattenriss.dart';
import 'verhandlung.dart';

/// Der Umriss einer Person, wie ihn eine Schere sieht: aus Hut, Haar und Statur, mit einer eigenen Nase.
Profil umriss(LookDef look, int samen) {
  final w = math.Random(samen);
  double um(double weite) => (w.nextDouble() * 2 - 1) * weite;
  final frau = look.gender == 'w' || look.outfit == 'dress';
  final haar = switch (w.nextInt(3)) {
    0 => const Papierstueck([Offset(24, 24), Offset(44, 12), Offset(65, 18), Offset(67, 29), Offset(50, 26), Offset(36, 36), Offset(28, 58), Offset(19, 46)]),
    1 => const Papierstueck([Offset(22, 44), Offset(20, 28), Offset(38, 14), Offset(60, 16), Offset(68, 27), Offset(54, 23), Offset(38, 30), Offset(30, 56)]),
    _ => const Papierstueck([Offset(26, 30), Offset(17, 36), Offset(15, 50), Offset(21, 63), Offset(31, 66), Offset(34, 48)]),
  };
  final hut = switch (look.hat) {
    'top' => const [Papierstueck([Offset(27, 32), Offset(26, -6), Offset(66, -8), Offset(67, 29), Offset(82, 32), Offset(82, 36), Offset(12, 40), Offset(12, 35)], eckig: true)],
    'bowler' => const [Papierstueck([Offset(26, 34), Offset(27, 14), Offset(45, 5), Offset(64, 12), Offset(68, 30), Offset(84, 34), Offset(83, 38), Offset(46, 37), Offset(12, 42), Offset(12, 37)])],
    'cap' => const [Papierstueck([Offset(20, 34), Offset(22, 19), Offset(44, 11), Offset(66, 17), Offset(71, 29), Offset(86, 33), Offset(87, 36.5), Offset(68, 36), Offset(46, 36), Offset(22, 41)])],
    'fedora' => const [Papierstueck([Offset(24, 33), Offset(27, 13), Offset(42, 8), Offset(60, 11), Offset(68, 29), Offset(90, 34), Offset(90, 38), Offset(66, 37), Offset(26, 39), Offset(7, 42), Offset(6, 38)])],
    'bun' => const [Papierstueck([Offset(24, 24), Offset(44, 12), Offset(66, 20), Offset(66, 30), Offset(48, 28), Offset(34, 44), Offset(22, 48)]), Papierstueck([Offset(8, 34), Offset(16, 24), Offset(26, 32), Offset(24, 46), Offset(12, 48)])],
    'cloche' => const [Papierstueck([Offset(20, 58), Offset(17, 34), Offset(34, 12), Offset(58, 13), Offset(72, 30), Offset(75, 41), Offset(56, 42), Offset(36, 52)])],
    'beret' => const [Papierstueck([Offset(22, 32), Offset(14, 20), Offset(36, 8), Offset(62, 12), Offset(70, 27), Offset(48, 28)])],
    'kopftuch' => const [Papierstueck([Offset(66, 25), Offset(46, 11), Offset(24, 18), Offset(16, 42), Offset(20, 74), Offset(34, 92), Offset(56, 88), Offset(46, 74), Offset(42, 48), Offset(54, 32)])],
    _ => [haar],
  };
  final bart = !frau && w.nextInt(5) < 2;
  return Profil(
    nase: 7.5 + um(3),
    naseTief: um(2.4),
    stirn: um(2),
    kinn: um(2) + (frau ? -1 : 1),
    fuelle: switch (look.build) { 'broad' => 6, 'small' => 1, 'slim' => -1, _ => 2 } + um(1.5),
    schmal: switch (look.build) { 'tall' => 3, 'slim' => 4, _ => 0 } + um(1),
    zusatz: [
      ...hut,
      if (bart) const Papierstueck([Offset(48, 60), Offset(68, 61), Offset(76, 64), Offset(78, 74), Offset(72, 86), Offset(60, 88), Offset(48, 76)]),
      if (!bart && !frau) const Papierstueck([Offset(34, 82), Offset(63, 83), Offset(66, 92), Offset(34, 95)], eckig: true),
    ],
  );
}

String traut(L l, Stuhl s) => switch (s.traut.name) { 'ding' => l.gericht_traut_ding, 'aussage' => l.gericht_traut_aussage, 'schrift' => l.gericht_traut_schrift, _ => l.gericht_traut_gedanke };

/// Die zwölf Geschworenen: erst schwarze Umrisse, und wer überzeugt ist, bekommt ein Gesicht.
class Geschworenenbank extends StatelessWidget {
  const Geschworenenbank({super.key, required this.stuehle, required this.gewonnen, this.gewaehlt, required this.breite, required this.spalten, this.onTap});
  final List<Stuhl> stuehle;
  final List<String> gewonnen;
  final String? gewaehlt;
  final double breite;
  final int spalten;
  final ValueChanged<Stuhl>? onTap;

  static const luecke = 6.0;
  static double karte(double breite, int spalten) => (breite - (spalten - 1) * luecke) / spalten;
  static double hoehe(double breite, int spalten) => (12 / spalten).ceil() * (karte(breite, spalten) * 1.32 + luecke + 6);

  @override
  Widget build(BuildContext context) {
    final b = karte(breite, spalten);
    // Abwechselnd sitzen, damit nicht alle derselben Art nebeneinander stehen.
    final reihe = [for (var i = 0; i < 12; i++) stuehle[(i % 4) * 3 + i ~/ 4]];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var z = 0; z < 12 ~/ spalten; z++)
          DecoratedBox(
            // Die Brüstung, hinter der sie sitzen.
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x00000000), Color(0xFF3A2417), Color(0xFF23150D)], stops: [0, 0.8, 0.8, 1])),
            child: Padding(
              padding: const EdgeInsets.only(bottom: luecke + 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < spalten; i++) ...[
                    if (i > 0) const SizedBox(width: luecke),
                    _Karte(reihe[z * spalten + i], samen: z * spalten + i, breite: b, an: gewonnen.contains(reihe[z * spalten + i].id), gewaehlt: gewaehlt == reihe[z * spalten + i].id, onTap: onTap),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Karte extends StatelessWidget {
  const _Karte(this.s, {required this.samen, required this.breite, required this.an, required this.gewaehlt, this.onTap});
  final Stuhl s;
  final int samen;
  final double breite;
  final bool an, gewaehlt;
  final ValueChanged<Stuhl>? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final hoch = breite * 1.32;
    return Semantics(
      button: true,
      label: '${l.gericht_stuhl(s.name, an ? 'ja' : 'nein')}. ${s.text} ${traut(l, s)}',
      excludeSemantics: true,
      onTap: onTap == null ? null : () => onTap!(s),
      child: GestureDetector(
        key: ValueKey('stuhl-${s.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null ? null : () => onTap!(s),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: an ? 1 : 0),
          duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 720),
          curve: Curves.easeInOutCubic,
          builder: (context, t, _) {
            final vorn = t >= 0.5;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.004)
                ..rotateY(math.pi * (vorn ? t - 1 : t)),
              child: SizedBox(
                width: breite,
                height: hoch,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(breite * 0.03),
                    border: gewaehlt ? Border.all(color: f.signal, width: 2.5) : (vorn ? Border.all(color: const Color(0xFFFFD98A), width: 1.5) : null),
                  ),
                  child: vorn ? _gesicht(hoch) : _riss(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _gesicht(double hoch) => ClipRRect(
        borderRadius: BorderRadius.circular(breite * 0.03),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -0.3), radius: 1, colors: [Color(0xFFFFE7B0), Color(0xFFB4793A)])),
          child: OverflowBox(
            minWidth: 0,
            minHeight: 0,
            maxWidth: breite * 1.24,
            maxHeight: breite * 1.24,
            alignment: Alignment.bottomCenter,
            child: RepaintBoundary(child: Portrait(look: s.look, size: breite * 1.24, background: false)),
          ),
        ),
      );

  Widget _riss() => Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: CustomPaint(painter: SchattenrissMaler(umriss(s.look, samen * 37 + 11), samen: samen + 3))),
          // Woran man ihn packt.
          Positioned(
            right: 2,
            bottom: 2,
            child: DecoratedBox(
              decoration: const BoxDecoration(color: Color(0xFF16131A), shape: BoxShape.circle),
              child: Padding(padding: EdgeInsets.all(breite * 0.05), child: Icon(faktZeichen(s.traut), size: breite * 0.2, color: const Color(0xFFF6EFDF))),
            ),
          ),
        ],
      );
}

/// Der halbe Satz der Anklage auf einem sauber beschnittenen Blatt. Ist er ergänzt, liegt die andere Hälfte
/// genau an der Schnittkante, mit der kleinen Scharte der Schere.
class Schnittblatt extends StatelessWidget {
  const Schnittblatt({super.key, required this.satz, this.rest, this.wartet = false, this.getroffen = false, required this.breit});
  final String satz;
  final String? rest;

  /// Eine Karte ist in der Hand, [getroffen]: Sie schwebt darüber.
  final bool wartet, getroffen;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final gross = breit ? 25.0 : (satz.length > 80 ? 18.5 : 20.0);
    final maschine = TextStyle(fontFamily: MSchriftFamilie.maschine, fontWeight: FontWeight.w600, fontSize: gross, height: 1.26, color: const Color(0xFF211B17));
    final rand = EdgeInsets.fromLTRB(breit ? 30 : 20, breit ? 22 : 16, breit ? 30 : 20, 18);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          painter: _Blatthaelfte(oben: true, rand: getroffen ? f.signal : null),
          child: Padding(padding: rand, child: Text(satz, style: maschine)),
        ),
        AnimatedSwitcher(
          duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 620),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (kind, an) => FadeTransition(opacity: an, child: SlideTransition(position: Tween(begin: const Offset(0.05, 0.6), end: Offset.zero).animate(an), child: kind)),
          layoutBuilder: (jetzt, _) => jetzt ?? const SizedBox.shrink(),
          child: rest == null
              ? SizedBox(
                  key: const ValueKey('leer'),
                  height: breit ? 62 : 50,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _Fehlt(hell: wartet, an: getroffen ? f.signal : null),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.content_cut_rounded, size: 18, color: wartet ? f.papier : f.papierLeise),
                          const SizedBox(width: 10),
                          Flexible(child: Text(l.gericht_schnitt, style: MSchrift.von(context).leise.copyWith(fontSize: breit ? 18 : 16, color: wartet ? f.papier : null))),
                        ],
                      ),
                    ),
                  ),
                )
              : CustomPaint(
                  key: ValueKey(rest),
                  painter: const _Blatthaelfte(oben: false),
                  child: Padding(padding: rand.copyWith(top: 6, bottom: breit ? 20 : 14), child: Semantics(liveRegion: true, child: Text(rest!, style: maschine.copyWith(color: const Color(0xFF9B1C28))))),
                ),
        ),
      ],
    );
  }
}

/// Fast gerade geschnitten, mit einem kleinen Hopser an immer derselben Stelle.
List<Offset> _kante(double w) => [const Offset(0, -2), Offset(w * 0.62, -5), Offset(w * 0.627, -9), Offset(w * 0.636, -5.2), Offset(w, -7)];

class _Blatthaelfte extends CustomPainter {
  const _Blatthaelfte({required this.oben, this.rand});
  final bool oben;
  final Color? rand;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final kante = [for (final p in _kante(w)) oben ? p.translate(0, h) : p];
    final blatt = Path()..addPolygon(oben ? [Offset.zero, Offset(w, 0), ...kante.reversed] : [...kante, Offset(w, h), Offset(0, h)], true);
    canvas.drawShadow(blatt, Colors.black, oben ? 9 : 5, false);
    if (rand case final r?) canvas.drawPath(blatt, Paint()..color = r..style = PaintingStyle.stroke..strokeWidth = 6);
    canvas.drawPath(blatt, Paint()..color = oben ? const Color(0xFFF3ECDD) : const Color(0xFFFBF6E9));
    if (!oben) {
      canvas.drawPath(Path()..addPolygon(kante, false), Paint()..color = const Color(0xFFD9A63A)..style = PaintingStyle.stroke..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_Blatthaelfte alt) => alt.oben != oben || alt.rand != rand;
}

class _Fehlt extends CustomPainter {
  const _Fehlt({required this.hell, this.an});
  final bool hell;
  final Color? an;

  @override
  void paint(Canvas canvas, Size size) {
    if (an case final a?) canvas.drawRect((Offset.zero & size).deflate(2), Paint()..color = a.withValues(alpha: 0.25));
    final strich = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = an ?? const Color(0xFFF1E9D6).withValues(alpha: hell ? 0.9 : 0.45);
    for (final m in (Path()..moveTo(1, 4)..lineTo(1, size.height - 1)..lineTo(size.width - 1, size.height - 1)..lineTo(size.width - 1, 0)).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, d + 7), strich);
      }
    }
  }

  @override
  bool shouldRepaint(_Fehlt alt) => alt.hell != hell || alt.an != an;
}

/// Wo verhandelt wird. Jede Akte hat ihren eigenen Saal (`saal=` im Drehbuch).
enum Saalart {
  /// Dunkle Täfelung, hohes Fenster mit kaltem Licht.
  fenster(Color(0xFF2B1E17), Color(0xFF1A110D), Color(0xFF0E0908), Color(0xFFBFD6EC)),

  /// Verputzte Wand, Fensterläden und der Schatten eines Deckenventilators.
  ventilator(Color(0xFF5A3D22), Color(0xFF38230F), Color(0xFF160D06), Color(0xFFFFD08A)),

  /// Ein Glasdach auf eisernen Rippen. Es regnet, und mit jedem überzeugten Stuhl ein wenig weniger.
  regen(Color(0xFF3F5358), Color(0xFF1D292D), Color(0xFF0A1013), Color(0xFFC9ECEE)),

  /// Frisch gestrichen für das Fernsehen: Lamellen an der Wand und zwei Scheinwerfer, die sich treffen,
  /// sobald alle zuhören.
  studio(Color(0xFF3A4644), Color(0xFF232B2B), Color(0xFF0D1011), Color(0xFFFFF1D0)),

  /// Türkis und Lachs wie ein altes Motel: Sonne durch ein breites Fenster, davor eine Palme. Ihr Schatten
  /// wandert über die Wand, je länger zugehört wird.
  palme(Color(0xFF2F6460), Color(0xFF1C3A3B), Color(0xFF0D1717), Color(0xFFFFB58A)),

  /// Die Heizung ist aus. Hohe Fenster voller Eisblumen, die mit jedem überzeugten Stuhl weiter abtauen,
  /// bis man den Baum im Hof sieht.
  eisblumen(Color(0xFF2A3A4A), Color(0xFF18232E), Color(0xFF0B1015), Color(0xFFB9D9F2));

  const Saalart(this.oben, this.mitte, this.unten, this.licht);
  final Color oben, mitte, unten, licht;
}

/// Der Saal hinter allem. [stand] zählt die überzeugten Stühle: Damit wandert das Licht.
class Gerichtssaal extends CustomPainter {
  const Gerichtssaal({this.art = Saalart.fenster, this.stand = 0});
  final Saalart art;
  final double stand;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [art.oben, art.mitte, art.unten]).createShader(r));
    switch (art) {
      case Saalart.fenster:
        _taefelung(canvas, size);
        _bahnen(canvas, size);
      case Saalart.ventilator:
        _laeden(canvas, size);
        _ventilator(canvas, size);
        _sockel(canvas, size);
      case Saalart.regen:
        _glasdach(canvas, size);
        _regen(canvas, size);
      case Saalart.studio:
        _lamellen(canvas, size);
        _scheinwerfer(canvas, size);
      case Saalart.palme:
        _abendfenster(canvas, size);
        _sockel(canvas, size);
      case Saalart.eisblumen:
        _winterfenster(canvas, size);
        _sockel(canvas, size);
    }
  }

  void _taefelung(Canvas canvas, Size size) {
    final w = size.width, h = size.height, feld = math.max(74.0, w / 11);
    final fuge = Paint()..color = const Color(0x66000000)..strokeWidth = 2;
    final kante = Paint()..color = const Color(0x14FFDFAE)..strokeWidth = 1;
    for (var x = feld / 2; x < w; x += feld) {
      canvas
        ..drawLine(Offset(x, 0), Offset(x, h), fuge)
        ..drawLine(Offset(x + 2, 0), Offset(x + 2, h), kante);
    }
    for (final y in [h * 0.36, h * 0.72]) {
      canvas
        ..drawRect(Rect.fromLTWH(0, y, w, 7), Paint()..color = const Color(0x4D000000))
        ..drawLine(Offset(0, y + 8), Offset(w, y + 8), kante);
    }
  }

  /// Drei schräge Bahnen aus dem hohen Fenster links oben.
  void _bahnen(Canvas canvas, Size size) {
    final w = size.width, h = size.height, weiter = w * 0.012 * stand;
    for (var i = 0; i < 3; i++) {
      final x = w * (0.02 + i * 0.19) + weiter;
      final bahn = Path()..addPolygon([Offset(x, 0), Offset(x + w * 0.1, 0), Offset(x + w * 0.46 - weiter, h), Offset(x + w * 0.24 - weiter, h)], true);
      canvas.drawPath(bahn, _schein(size, 0.14));
    }
  }

  Paint _schein(Size size, double staerke) => Paint()
    ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [art.licht.withValues(alpha: staerke), art.licht.withValues(alpha: 0)]).createShader(Offset.zero & size);

  /// Sonne durch Fensterläden: ein schräges Feld aus schmalen Streifen, das langsam die Wand hinunterzieht.
  void _laeden(Canvas canvas, Size size) {
    final w = size.width, h = size.height, breit = math.min(w * 0.62, 620.0), hoch = h * 0.03;
    canvas
      ..save()
      ..translate(w * 0.06, h * (0.3 + 0.012 * stand))
      ..skew(0, 0.2);
    final farbe = Paint()..shader = LinearGradient(colors: [art.licht.withValues(alpha: 0.2), art.licht.withValues(alpha: 0.05)]).createShader(Rect.fromLTWH(0, 0, breit, h));
    for (var i = 0; i < 11; i++) {
      for (final x in [0.0, breit * 0.52]) {
        canvas.drawRect(Rect.fromLTWH(x, i * hoch * 1.7, breit * 0.48, hoch), farbe);
      }
    }
    canvas.restore();
  }

  /// Er dreht sich nur, wenn sich im Saal etwas bewegt.
  void _ventilator(Canvas canvas, Size size) {
    final w = size.width, h = size.height, lang = math.min(w * 0.5, h * 0.42);
    final schatten = Paint()..color = const Color(0x38000000);
    canvas
      ..save()
      ..translate(w * 0.62, h * 0.42)
      ..scale(1, 0.5)
      ..rotate(0.4 + stand * math.pi / 3)
      ..drawCircle(Offset.zero, lang * 0.11, schatten);
    for (var i = 0; i < 4; i++) {
      canvas
        ..rotate(math.pi / 2)
        ..drawPath(Path()..addPolygon([Offset(lang * 0.1, -lang * 0.035), Offset(lang * 0.92, -lang * 0.11), Offset(lang, lang * 0.02), Offset(lang * 0.92, lang * 0.11), Offset(lang * 0.1, lang * 0.05)], true), schatten);
    }
    canvas.restore();
  }

  /// Unten ist die Wand mit dunkler Ölfarbe gestrichen, wie in jedem Amt.
  void _sockel(Canvas canvas, Size size) {
    final w = size.width, h = size.height, y = h * 0.7;
    canvas
      ..drawRect(Rect.fromLTRB(0, y, w, h), Paint()..color = const Color(0x59101E1B))
      ..drawRect(Rect.fromLTWH(0, y, w, 3), Paint()..color = art.licht.withValues(alpha: 0.16));
  }

  void _glasdach(Canvas canvas, Size size) {
    final w = size.width, h = size.height, traufe = h * 0.5, mitte = Offset(w / 2, -h * 0.5);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, traufe), _schein(Size(w, traufe), 0.16 + 0.012 * stand));
    final rippe = Paint()
      ..color = const Color(0x4D0A1013)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, w, traufe));
    for (var i = -7; i <= 7; i++) {
      canvas.drawLine(mitte, Offset(w / 2 + i * math.max(w, h) * 0.17, traufe), rippe);
    }
    for (var i = 0; i < 3; i++) {
      canvas.drawOval(Rect.fromCenter(center: mitte, width: w * (1.6 + i * 0.5), height: h * (1.42 + i * 0.26)), rippe);
    }
    canvas
      ..restore()
      ..drawRect(Rect.fromLTWH(0, traufe, w, 6), Paint()..color = const Color(0x66070B0D))
      ..drawRect(Rect.fromLTWH(0, traufe + 6, w, 1.5), Paint()..color = art.licht.withValues(alpha: 0.16));
  }

  /// Oben Striche auf dem Glas, unten die Schatten der Rinnsale an der Wand.
  void _regen(Canvas canvas, Size size) {
    final w = size.width, h = size.height, zufall = math.Random(7);
    final nass = 1 - 0.8 * (stand / 12).clamp(0.0, 1.0);
    final strich = Paint()
      ..color = art.licht.withValues(alpha: 0.2)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final striche = w * h ~/ 5200;
    for (var i = 0; i < striche; i++) {
      final x = zufall.nextDouble() * w, y = zufall.nextDouble() * h * 0.48, lang = 9 + zufall.nextDouble() * 16;
      if (i < striche * nass) canvas.drawLine(Offset(x, y), Offset(x - lang * 0.28, y + lang), strich);
    }
    final bahnen = math.max(9, w ~/ 60);
    for (var i = 0; i < bahnen; i++) {
      var x = (i + zufall.nextDouble()) * w / bahnen, y = h * 0.51;
      final weg = Path()..moveTo(x, y), breit = 3 + zufall.nextDouble() * 6, ende = h * (0.62 + zufall.nextDouble() * 0.36);
      while (y < ende) {
        final nx = x + (zufall.nextDouble() - 0.5) * 22;
        weg.quadraticBezierTo(x, y + 18, nx, y += 36);
        x = nx;
      }
      if (i.isEven || i < bahnen * nass) {
        canvas.drawPath(
          weg,
          Paint()
            ..color = art.licht.withValues(alpha: 0.055)
            ..style = PaintingStyle.stroke
            ..strokeWidth = breit
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void _lamellen(Canvas canvas, Size size) {
    final w = size.width, h = size.height, unten = h * 0.78;
    final hell = Paint()..color = const Color(0x12FFFFFF);
    final dunkel = Paint()..color = const Color(0x26000000);
    for (var x = 0.0; x < w; x += 22) {
      canvas
        ..drawRect(Rect.fromLTWH(x, 0, 2, unten), hell)
        ..drawRect(Rect.fromLTWH(x + 14, 0, 8, unten), dunkel);
    }
    canvas
      ..drawRect(Rect.fromLTWH(0, unten, w, h - unten), Paint()..color = const Color(0x59000000))
      ..drawRect(Rect.fromLTWH(0, unten, w, 2), Paint()..color = art.licht.withValues(alpha: 0.14));
    // Kabel auf dem Boden.
    final kabel = Paint()
      ..color = const Color(0x80060808)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final (i, y) in [h * 0.84, h * 0.93].indexed) {
      canvas.drawPath(Path()..moveTo(-10, y)..cubicTo(w * 0.3, y - 34 + i * 60, w * 0.55, y + 46 - i * 70, w + 10, y - 8), kabel);
    }
  }

  void _scheinwerfer(Canvas canvas, Size size) {
    final w = size.width, h = size.height, treffen = (stand / 12).clamp(0.0, 1.0), fuss = Offset(w / 2, h * 0.86);
    for (final seite in const [-1, 1]) {
      final oben = Offset(w / 2 + seite * w * 0.52, -h * 0.06);
      final unten = Offset(fuss.dx + seite * w * 0.3 * (1 - treffen), fuss.dy), breit = math.min(w * 0.34, h * 0.4);
      final kegel = Path()..addPolygon([oben.translate(-w * 0.03, 0), oben.translate(w * 0.03, 0), unten.translate(breit / 2, 0), unten.translate(-breit / 2, 0)], true);
      canvas
        ..drawPath(kegel, _schein(Size(w, h * 0.9), 0.17))
        ..drawOval(Rect.fromCenter(center: unten, width: breit, height: breit * 0.22), Paint()..color = art.licht.withValues(alpha: 0.07 + 0.05 * treffen));
    }
  }

  /// Das Fenster selbst sieht man nicht, nur sein Licht: ein schräges Feld mit Sprossen und dem Schatten
  /// der Palme. Es rückt mit jedem überzeugten Stuhl weiter in den Saal.
  void _abendfenster(Canvas canvas, Size size) {
    final w = size.width, h = size.height, breit = math.min(w * 0.86, h * 0.95), hoch = math.min(h * 0.6, breit * 0.92);
    final feld = Rect.fromLTWH(0, 0, breit, hoch);
    canvas
      ..save()
      ..translate(w * 0.5 - breit * 0.62 + w * 0.014 * stand, h * 0.05)
      ..skew(0.14, 0.1);
    final licht = Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [art.licht.withValues(alpha: 0.52), art.licht.withValues(alpha: 0.2)]).createShader(feld);
    canvas.drawRect(feld, licht);
    final schatten = Paint()..color = const Color(0x660B1616);
    for (var i = 1; i < 3; i++) {
      canvas.drawRect(Rect.fromLTWH(breit * i / 3 - 4, 0, 8, hoch), schatten);
    }
    canvas
      ..drawRect(Rect.fromLTWH(0, hoch * 0.3 - 3, breit, 6), schatten)
      ..clipRect(feld);
    final fuss = Offset(breit * 0.7, hoch * 1.05), krone = Offset(breit * (0.52 + 0.008 * stand), hoch * 0.34), dick = breit * 0.022;
    canvas.drawPath(
      Path()
        ..moveTo(fuss.dx - dick * 1.4, fuss.dy)
        ..quadraticBezierTo(breit * 0.68, hoch * 0.66, krone.dx - dick * 0.7, krone.dy)
        ..lineTo(krone.dx + dick * 0.7, krone.dy)
        ..quadraticBezierTo(breit * 0.72, hoch * 0.66, fuss.dx + dick * 1.4, fuss.dy)
        ..close(),
      schatten,
    );
    for (final (winkel, lang) in const [(-2.95, 0.36), (-2.35, 0.34), (-1.75, 0.28), (-1.15, 0.31), (-0.5, 0.37), (0.12, 0.34), (2.75, 0.31)]) {
      _wedel(canvas, krone, winkel + 0.012 * stand, lang * breit, schatten);
    }
    canvas.restore();
  }

  /// Ein Palmwedel: eine hängende Rippe, von der auf beiden Seiten schmale Blätter fallen.
  void _wedel(Canvas canvas, Offset von, double winkel, double lang, Paint farbe) {
    final ende = von + Offset(math.cos(winkel), math.sin(winkel)) * lang + Offset(0, lang * 0.42);
    final bug = von + Offset(math.cos(winkel), math.sin(winkel)) * lang * 0.72 - Offset(0, lang * 0.1);
    Offset auf(double t) => von * ((1 - t) * (1 - t)) + bug * (2 * t * (1 - t)) + ende * (t * t);
    final blatt = Path();
    const teile = 11;
    for (var i = 1; i <= teile; i++) {
      final t = i / teile, p = auf(t), q = auf(math.max(0, t - 0.1)), weg = (p - q) / math.max(1, (p - q).distance);
      final weit = lang * 0.3 * math.sin(math.pi * (0.16 + 0.8 * t)), quer = Offset(-weg.dy, weg.dx);
      for (final seite in const [-1.0, 1.0]) {
        final spitze = p + weg * weit * 0.7 + quer * seite * weit * 0.62 + Offset(0, weit * 0.28);
        blatt.addPolygon([p - weg * lang * 0.035, spitze, p + weg * lang * 0.035], true);
      }
    }
    canvas
      ..drawPath(blatt, farbe)
      ..drawPath(
        Path()
          ..moveTo(von.dx, von.dy)
          ..quadraticBezierTo(bug.dx, bug.dy, ende.dx, ende.dy),
        Paint()
          ..color = farbe.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2, lang * 0.016),
      );
  }

  void _winterfenster(Canvas canvas, Size size) {
    final w = size.width, h = size.height, warm = (stand / 12).clamp(0.0, 1.0);
    final breit = math.min(w * 0.42, h * 0.3), hoch = h * 0.6, anzahl = math.max(2, (w / (breit * 1.25)).floor()), luecke = (w - anzahl * breit) / (anzahl + 1);
    final licht = Color.lerp(art.licht, const Color(0xFFFFE2B0), warm)!;
    final rahmen = Paint()..color = const Color(0xFF131A20);
    final ast = Paint()
      ..color = const Color(0xFF16202A).withValues(alpha: 0.2 + 0.5 * warm)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final eis = Paint()
      ..color = art.licht.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < anzahl; i++) {
      final feld = Rect.fromLTWH(luecke + i * (breit + luecke), h * 0.05, breit, hoch);
      canvas
        ..drawRect(feld.inflate(7), rahmen)
        ..drawRect(feld, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [licht.withValues(alpha: 0.3 + 0.12 * warm), licht.withValues(alpha: 0.12 + 0.08 * warm)]).createShader(feld))
        ..save()
        ..clipRect(feld);
      // Ein einziger Baum steht hinter allen Fenstern.
      _ast(canvas, Offset(w * 0.5, h * 0.72), -math.pi / 2, h * 0.17, math.min(w, h) * 0.03, 0, ast, math.Random(4));
      final zufall = math.Random(31 + i), blumen = Path();
      const zahl = 26;
      for (var n = 0; n < zahl; n++) {
        final unten = zufall.nextDouble() < 0.6, seite = zufall.nextBool();
        final von = unten ? Offset(feld.left + zufall.nextDouble() * breit, feld.bottom) : Offset(seite ? feld.left : feld.right, feld.top + zufall.nextDouble() * hoch);
        final winkel = (unten ? -math.pi / 2 : (seite ? -0.5 : math.pi + 0.5)) + (zufall.nextDouble() - 0.5) * 1.3;
        final lang = breit * (0.4 + zufall.nextDouble() * 0.75), biegung = (zufall.nextDouble() - 0.5) * 0.12;
        // Vom Rand her taut es zuletzt: Jede Blume schrumpft, die letzten verschwinden ganz.
        final rest = (1.25 - 1.3 * warm - 0.25 * n / zahl).clamp(0.0, 1.0);
        if (rest > 0.04) _eisblume(blumen, von, winkel, lang * rest, biegung);
      }
      canvas
        ..drawPath(blumen, eis)
        ..restore()
        ..drawRect(Rect.fromLTWH(feld.center.dx - 3, feld.top, 6, hoch), rahmen)
        ..drawRect(Rect.fromLTWH(feld.left, feld.top + hoch * 0.34, breit, 6), rahmen);
      // Der Schein auf dem Boden davor.
      final boden = Path()..addPolygon([Offset(feld.left, h * 0.7), Offset(feld.right, h * 0.7), Offset(feld.right + breit * 0.3, h), Offset(feld.left + breit * 0.1, h)], true);
      canvas.drawPath(boden, Paint()..color = licht.withValues(alpha: 0.03 + 0.05 * warm));
    }
  }

  void _ast(Canvas canvas, Offset von, double winkel, double lang, double dick, int tiefe, Paint farbe, math.Random zufall) {
    final bis = von + Offset(math.cos(winkel), math.sin(winkel)) * lang;
    canvas.drawLine(von, bis, farbe..strokeWidth = math.max(1.2, dick));
    if (tiefe == 6) return;
    for (final seite in const [-1, 1]) {
      _ast(canvas, bis, winkel + seite * (0.3 + zufall.nextDouble() * 0.32), lang * (0.72 + zufall.nextDouble() * 0.14), dick * 0.62, tiefe + 1, farbe, zufall);
    }
  }

  /// Ein Farnwedel aus Eis: ein gebogener Stiel, links und rechts Nadeln, die zur Spitze hin kürzer werden.
  void _eisblume(Path weg, Offset von, double winkel, double lang, double biegung) {
    const glieder = 13;
    var p = von, w = winkel;
    weg.moveTo(p.dx, p.dy);
    for (var i = 1; i <= glieder; i++) {
      w += biegung;
      p += Offset(math.cos(w), math.sin(w)) * (lang / glieder);
      weg.lineTo(p.dx, p.dy);
      final nadel = lang * 0.3 * (1 - i / (glieder + 1));
      for (final seite in const [-1, 1]) {
        final q = p + Offset(math.cos(w + seite * 0.95), math.sin(w + seite * 0.95)) * nadel;
        final mitte = Offset.lerp(p, q, 0.55)!, kurz = nadel * 0.34;
        weg
          ..moveTo(p.dx, p.dy)
          ..lineTo(q.dx, q.dy)
          ..moveTo(mitte.dx, mitte.dy)
          ..lineTo(mitte.dx + math.cos(w) * kurz, mitte.dy + math.sin(w) * kurz);
      }
      weg.moveTo(p.dx, p.dy);
    }
  }

  @override
  bool shouldRepaint(Gerichtssaal alt) => alt.art != art || alt.stand != stand;
}

/// Die Vorladung auf dem Tisch der gelösten Akte: amtliches Papier, unten die zwölf Stühle.
class Vorladungsblatt extends StatefulWidget {
  const Vorladungsblatt(this.g, {super.key, this.beste, required this.laeuft, required this.onTap});
  final Vorladung g;
  final int? beste;
  final bool laeuft;
  final VoidCallback onTap;

  @override
  State<Vorladungsblatt> createState() => _VorladungsblattState();
}

class _VorladungsblattState extends State<Vorladungsblatt> {
  bool _an = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = widget.g, n = widget.beste ?? 0;
    const tinte = Color(0xFF211B17), blass = Color(0xFF6A5D50);
    final knopf = widget.laeuft ? l.gericht_weiter : (widget.beste == null ? l.gericht_betreten : l.gericht_nochmal);
    return Semantics(
      button: true,
      label: '${l.gericht_vorladung}. ${g.titel}. ${g.untertitel} ${widget.beste == null ? '' : l.gericht_beste(n)} $knopf',
      excludeSemantics: true,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _an ? 1.015 : 1,
        duration: MBewegung.schnell(context),
        child: Transform.rotate(
          angle: -0.008,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF7F0DF), Color(0xFFE6DAC0)]),
              border: _an ? Border.all(color: MFarben.von(context).signal, width: 3) : Border.all(color: Colors.transparent, width: 3),
              boxShadow: const [BoxShadow(color: Color(0x8C000000), blurRadius: 18, offset: Offset(0, 8))],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: ValueKey('gericht-${g.akte}'),
                onTap: widget.onTap,
                onHover: (x) => setState(() => _an = x),
                onFocusChange: (x) => setState(() => _an = x),
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.balance_rounded, size: 22, color: Color(0xFF9B1C28)),
                          const SizedBox(width: 10),
                          Expanded(child: Text('${l.gericht_vorladung} · ${g.wann}', style: MPapierSchrift.maschine.copyWith(fontSize: 15, color: blass))),
                        ],
                      ),
                      const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1, thickness: 1, color: Color(0x55211B17))),
                      Text(g.titel, style: MPapierSchrift.ueberschrift.copyWith(color: tinte, height: 1.08)),
                      const SizedBox(height: 6),
                      Text(widget.beste == null ? l.gericht_vorladung_text : g.untertitel, style: MPapierSchrift.text.copyWith(fontSize: 17, height: 1.3, color: tinte)),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 3,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (var i = 0; i < 12; i++) Icon(Icons.person_rounded, size: 20, color: i < n ? const Color(0xFFB07A1C) : const Color(0xFF2A2320)),
                          if (widget.beste != null) Padding(padding: const EdgeInsets.only(left: 8), child: Text(l.gericht_stuehle(n), style: MPapierSchrift.leise.copyWith(fontSize: 15, color: blass))),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: Text(knopf, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 20, color: const Color(0xFF9B1C28)))),
                          const Icon(Icons.chevron_right_rounded, color: Color(0xFF9B1C28)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
