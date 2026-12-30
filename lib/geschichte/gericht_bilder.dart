import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show faktZeichen;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/pfade.dart';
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
      child: MTipp(
        key: ValueKey('stuhl-${s.id}'),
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
  const Schnittblatt({super.key, required this.satz, this.rand = Blattrand.schnitt, this.rest, this.wartet = false, this.getroffen = false, required this.breit});
  final String satz;
  final Blattrand rand;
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
    final innen = EdgeInsets.fromLTRB(breit ? 30 : 20, breit ? 22 : 16, breit ? 30 : 20, rand == Blattrand.biss ? 26 : 18);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          painter: _Blatthaelfte(oben: true, art: rand, rand: getroffen ? f.signal : null),
          child: Padding(padding: innen, child: Text(satz, style: maschine)),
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
                          Icon(switch (rand) { Blattrand.schnitt => Icons.content_cut_rounded, Blattrand.riss => Icons.insert_page_break_rounded, Blattrand.biss => Icons.cookie_rounded }, size: 18, color: wartet ? f.papier : f.papierLeise),
                          const SizedBox(width: 10),
                          Flexible(child: Text(switch (rand) { Blattrand.schnitt => l.gericht_schnitt, Blattrand.riss => l.gericht_riss, Blattrand.biss => l.gericht_biss }, style: MSchrift.von(context).leise.copyWith(fontSize: breit ? 18 : 16, color: wartet ? f.papier : null))),
                        ],
                      ),
                    ),
                  ),
                )
              : CustomPaint(
                  key: ValueKey(rest),
                  painter: _Blatthaelfte(oben: false, art: rand),
                  child: Padding(padding: innen.copyWith(top: 6, bottom: breit ? 20 : 14), child: Semantics(liveRegion: true, child: Text(rest!, style: maschine.copyWith(color: const Color(0xFF9B1C28))))),
                ),
        ),
      ],
    );
  }
}

/// Wo ein Blatt aufhört. Die Schere schneidet fast gerade, mit einem kleinen Hopser an immer derselben
/// Stelle. Von Hand gerissen läuft die Kante in feinen Zacken, und drei runde Bisse stammen von einem
/// Schwein, dessen dritter Zahn ein bisschen schief sitzt.
List<Offset> _kante(double w, Blattrand art) {
  switch (art) {
    case Blattrand.schnitt:
      return [const Offset(0, -2), Offset(w * 0.62, -5), Offset(w * 0.627, -9), Offset(w * 0.636, -5.2), Offset(w, -7)];
    case Blattrand.riss:
      final zufall = math.Random(12), n = math.max(24, w ~/ 9);
      return [for (var i = 0; i <= n; i++) Offset(w * i / n, -5.5 - 2.4 * math.sin(i * 0.23) - zufall.nextDouble() * 3.4)];
    case Blattrand.biss:
      final weit = math.min(30.0, w * 0.07);
      return [
        const Offset(0, -3),
        for (var b = 0; b < 6; b++) ...[
          for (var i = 0; i <= 10; i++)
            Offset(w * 0.5 + weit * ((b - 3) * 2 + 1 - math.cos(math.pi * i / 10)), -3 - (b % 3 == 2 ? 11 : 17) * math.sin(math.pi * math.pow(i / 10, b % 3 == 2 ? 1.7 : 1))),
        ],
        Offset(w, -3),
      ];
  }
}

class _Blatthaelfte extends CustomPainter {
  const _Blatthaelfte({required this.oben, required this.art, this.rand});
  final bool oben;
  final Blattrand art;
  final Color? rand;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final kante = [for (final p in _kante(w, art)) oben ? p.translate(0, h) : p];
    final blatt = Path()..addPolygon(oben ? [Offset.zero, Offset(w, 0), ...kante.reversed] : [...kante, Offset(w, h), Offset(0, h)], true);
    canvas.drawShadow(blatt, Colors.black, oben ? 9 : 5, false);
    if (rand case final r?) canvas.drawPath(blatt, Paint()..color = r..style = PaintingStyle.stroke..strokeWidth = 6);
    canvas.drawPath(blatt, Paint()..color = oben ? const Color(0xFFF3ECDD) : const Color(0xFFFBF6E9));
    if (!oben) {
      canvas.drawPath(Path()..addPolygon(kante, false), Paint()..color = const Color(0xFFD9A63A)..style = PaintingStyle.stroke..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_Blatthaelfte alt) => alt.oben != oben || alt.art != art || alt.rand != rand;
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
  eisblumen(Color(0xFF2A3A4A), Color(0xFF18232E), Color(0xFF0B1015), Color(0xFFB9D9F2)),

  /// Ein Gewölbekeller aus Ziegeln. Darin hängt eine Lichterkette mit zwölf Lampen, eine für jeden Stuhl.
  lichter(Color(0xFF50301F), Color(0xFF2C1A11), Color(0xFF110A07), Color(0xFFFFC46B)),

  /// Dicke Burgmauern und in der Mitte eine alte Eichentür. Für jeden überzeugten Stuhl geht sie eine
  /// Handbreit weiter auf, und dahinter liegt der Hof in der Sonne.
  eichentuer(Color(0xFF46424A), Color(0xFF28252C), Color(0xFF100E13), Color(0xFFFFE3B0)),

  /// Ein hohes Fenster mit zwölf Scheiben, schwarz vom Ruß. Für jeden überzeugten Stuhl wischt der
  /// Fensterputzer draußen eine davon sauber.
  russfenster(Color(0xFF3A322A), Color(0xFF241F1A), Color(0xFF0E0C0A), Color(0xFFFFEFC8));

  const Saalart(this.oben, this.mitte, this.unten, this.licht);
  final Color oben, mitte, unten, licht;
}

/// Drückt einen runden Verlauf flach, bis er seinen Kasten in beide Richtungen ausfüllt.
class _Flach extends GradientTransform {
  const _Flach();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final m = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(m.dx, m.dy, 0, 1)
      ..scaleByDouble(bounds.width / bounds.shortestSide, bounds.height / bounds.shortestSide, 1, 1)
      ..translateByDouble(-m.dx, -m.dy, 0, 1);
  }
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
      case Saalart.lichter:
        _gewoelbe(canvas, size);
        _lichterkette(canvas, size);
      case Saalart.eichentuer:
        _burgmauer(canvas, size);
        _eichentuer(canvas, size);
      case Saalart.russfenster:
        _russfenster(canvas, size);
    }
  }

  void _russfenster(Canvas canvas, Size size) {
    final w = size.width, h = size.height, boden = h * 0.74, quer = w > h * 0.85, spalten = quer ? 4 : 3, reihen = 12 ~/ spalten;
    final breit = quer ? math.min(w * 0.72, h * 1.02) : w * 0.84, hoch = math.min(h * 0.6, breit * (quer ? 0.6 : 1.42));
    final r = Rect.fromLTWH((w - breit) / 2, h * 0.055, breit, hoch), pw = breit / spalten, ph = hoch / reihen;
    // Er fängt unten an und steigt mit der Leiter höher. Ganz oben wartet der Schornstein.
    Rect scheibe(int i) => Rect.fromLTWH(r.left + (i ~/ spalten % 2 == 0 ? i % spalten : spalten - 1 - i % spalten) * pw, r.bottom - (i ~/ spalten + 1) * ph, pw, ph);

    // Holz bis zur halben Höhe, darüber Putz.
    canvas.drawRect(Rect.fromLTRB(0, boden, w, h), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF2E2119), art.unten]).createShader(Rect.fromLTRB(0, boden, w, h)));
    final fuge = Paint()..color = const Color(0x55000000)..strokeWidth = 2;
    for (var x = w * 0.5 % 64; x < w; x += 64) {
      canvas.drawLine(Offset(x, boden), Offset(x, h), fuge);
    }
    canvas
      ..drawRect(Rect.fromLTWH(0, boden, w, 5), Paint()..color = const Color(0xFF4A382A))
      ..drawRect(r.inflate(breit * 0.03), Paint()..color = const Color(0xFF5A4C3E))
      ..drawRect(r.inflate(breit * 0.012), Paint()..color = const Color(0xFF17120E))
      ..save()
      ..clipRect(r);
    _stadt(canvas, r);
    if (stand < 12) _putzer(canvas, scheibe(stand.floor()), stand - stand.floor(), r.bottom);

    final zufall = math.Random(17);
    for (var i = 0; i < 12; i++) {
      final p = scheibe(i), sauber = (stand - i).clamp(0.0, 1.0), ton = zufall.nextDouble(), saat = zufall.nextInt(1000);
      if (sauber >= 1) {
        // Ein paar Schlieren bleiben immer.
        final schliere = Paint()
          ..color = Colors.white.withValues(alpha: 0.07)
          ..style = PaintingStyle.stroke
          ..strokeWidth = ph * 0.05;
        canvas.drawArc(Rect.fromCenter(center: p.center.translate(-pw * 0.1, ph * 0.5), width: pw * 1.1, height: ph * 1.2), -2.4, 1.3 + ton * 0.4, false, schliere);
        continue;
      }
      canvas
        ..save()
        ..clipRect(p);
      final schmutz = Path()..addRect(p);
      // Woran er gerade wischt, sieht man schon ein rundes Loch. Von dort aus wird es größer.
      final loch = i == stand.floor() ? Path() : null;
      if (loch != null) {
        final weite = 0.16 + 0.95 * sauber;
        loch.addPolygon([for (var k = 0; k < 40; k++) p.center + Offset(math.cos(k * math.pi / 20) * pw * weite, math.sin(k * math.pi / 20) * ph * weite) * (1 + 0.05 * math.sin(k * math.pi * 0.15 + saat) + 0.04 * math.sin(k * math.pi * 0.35))], true);
      }
      canvas.drawPath(loch == null ? schmutz : verschneide(PathOperation.difference, schmutz, loch), Paint()..color = Color.lerp(const Color(0xFF14100D), const Color(0xFF231B15), ton)!);
      _russ(canvas, p, saat, loch);
      canvas.restore();
    }
    // Davor steht viel Schrift, darum bleibt es dämmrig. Erst mit der letzten Scheibe scheint die Sonne herein.
    final daemmer = 1 - 0.75 * (stand - 11).clamp(0.0, 1.0);
    canvas.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: 0.36 * daemmer), const Color(0xFF120C08).withValues(alpha: 0.58 * daemmer)]).createShader(r));

    // Sprossen
    final holz = Paint()..color = const Color(0xFF3B2E24), licht = Paint()..color = const Color(0x3DFFE9C8), dick = math.max(5.0, breit * 0.014);
    for (var i = 1; i < spalten; i++) {
      canvas
        ..drawRect(Rect.fromLTWH(r.left + i * pw - dick / 2, r.top, dick, hoch), holz)
        ..drawRect(Rect.fromLTWH(r.left + i * pw - dick / 2, r.top, 1.2, hoch), licht);
    }
    for (var i = 1; i < reihen; i++) {
      canvas
        ..drawRect(Rect.fromLTWH(r.left, r.top + i * ph - dick / 2, breit, dick), holz)
        ..drawRect(Rect.fromLTWH(r.left, r.top + i * ph - dick / 2, breit, 1.2), licht);
    }
    canvas
      ..restore()
      ..drawRect(Rect.fromLTWH(r.left - breit * 0.05, r.bottom + breit * 0.01, breit * 1.1, h * 0.022), Paint()..color = const Color(0xFF4E3C2D));

    // Jede saubere Scheibe wirft ihr Licht schräg in den Saal.
    for (var i = 0; i < 12; i++) {
      final p = scheibe(i), sauber = (stand - i).clamp(0.0, 1.0);
      if (sauber == 0) continue;
      final weg = Offset(-w * 0.1 - (p.left - r.left) * 0.12, h * 0.34);
      canvas.drawPath(
        Path()..addPolygon([p.bottomLeft + weg * 0.4, p.bottomRight + weg * 0.4, p.bottomRight + weg * 1.6, p.bottomLeft + weg * 1.6], true),
        Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [art.licht.withValues(alpha: 0), art.licht.withValues(alpha: 0.055 * sauber), art.licht.withValues(alpha: 0)], stops: const [0, 0.3, 1]).createShader(Rect.fromLTWH(0, p.bottom + weg.dy * 0.4, w, weg.dy * 1.2)),
      );
    }
  }

  /// Draußen: ein heller Märztag, Dächer und weit hinten der Schornstein mit seiner Wolke.
  void _stadt(Canvas canvas, Rect r) {
    canvas.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF7FA6B8), Color(0xFFBFD0CB), Color(0xFFF1DDB4)], stops: [0, 0.55, 1]).createShader(r));
    final b = r.width, ho = r.height, zufall = math.Random(4);
    final wolke = Paint()..color = const Color(0xFFFBF7EC);
    final schlot = Offset(r.left + b * 0.665, r.top + ho * 0.3);
    for (final (x, y, g) in const [(0.0, -0.03, 0.028), (0.03, -0.08, 0.042), (0.085, -0.115, 0.054), (0.15, -0.14, 0.05), (0.205, -0.13, 0.036)]) {
      canvas.drawCircle(schlot.translate(x * b, y * ho), g * b, wolke);
    }
    // Hinten die Fabrik, davor drei Reihen Dächer.
    canvas
      ..drawRect(Rect.fromLTRB(schlot.dx - b * 0.016, schlot.dy, schlot.dx + b * 0.016, r.bottom), Paint()..color = const Color(0xFF8A5A48))
      ..drawRect(Rect.fromLTWH(schlot.dx - b * 0.021, schlot.dy, b * 0.042, ho * 0.018), Paint()..color = const Color(0xFF6B4336));
    for (final (i, farbe) in const [Color(0xFF86979A), Color(0xFF6A6F72), Color(0xFF4D4A4C)].indexed) {
      final dach = Paint()..color = farbe;
      for (var x = r.left - b * 0.05; x < r.right;) {
        final breit = b * (0.09 + zufall.nextDouble() * 0.09), oben = r.top + ho * (0.68 + i * 0.09 + zufall.nextDouble() * 0.05), first = b * (0.03 + zufall.nextDouble() * 0.03);
        canvas.drawPath(Path()..addPolygon([Offset(x, r.bottom), Offset(x, oben), Offset(x + breit / 2, oben - first), Offset(x + breit, oben), Offset(x + breit, r.bottom)], true), dach);
        if (i == 2) canvas.drawRect(Rect.fromLTWH(x + breit * 0.4, oben + ho * 0.03, breit * 0.16, ho * 0.03), Paint()..color = const Color(0xFFF3CF87));
        x += breit;
      }
    }
  }

  /// Der Mann auf der Leiter, als Umriss vor dem hellen Himmel.
  void _putzer(Canvas canvas, Rect p, double hub, double unten) {
    final farbe = Paint()..color = const Color(0xFF2A2A30), g = p.height, m = p.center.translate(p.width * 0.06, g * 0.18);
    final holm = Paint()
      ..color = const Color(0xFF3A322C)
      ..strokeWidth = math.max(2, g * 0.035);
    for (final x in [-0.17, 0.17]) {
      canvas.drawLine(Offset(m.dx + x * g, p.top + g * 0.55), Offset(m.dx + x * g * 1.3, unten), holm);
    }
    for (var y = p.top + g * 0.7; y < unten; y += g * 0.17) {
      canvas.drawLine(Offset(m.dx - g * 0.19, y), Offset(m.dx + g * 0.19, y), holm);
    }
    final hand = p.center + Offset(math.cos(hub * 12) * 0.16, -0.12 + math.sin(hub * 12) * 0.12) * g;
    canvas
      ..drawCircle(m.translate(0, -g * 0.12), g * 0.1, farbe)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m.translate(0, -g * 0.19), width: g * 0.25, height: g * 0.05), Radius.circular(g * 0.02)), farbe)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(m.dx - g * 0.15, m.dy - g * 0.01, m.dx + g * 0.15, m.dy + g * 0.6), Radius.circular(g * 0.09)), farbe)
      ..drawLine(
        m.translate(-g * 0.11, g * 0.06),
        hand,
        Paint()
          ..color = farbe.color
          ..strokeWidth = g * 0.075
          ..strokeCap = StrokeCap.round,
      )
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: hand, width: g * 0.15, height: g * 0.1), Radius.circular(g * 0.03)), Paint()..color = const Color(0xFFE8DCC4));
  }

  /// Ruß läuft in Bahnen herunter und sammelt sich in den Ecken.
  void _russ(Canvas canvas, Rect p, int saat, Path? loch) {
    final zufall = math.Random(saat);
    for (var i = 0; i < 7; i++) {
      final x = p.left + zufall.nextDouble() * p.width, oben = p.top + zufall.nextDouble() * p.height * 0.4, breit = p.width * (0.012 + zufall.nextDouble() * 0.03);
      if (loch != null && (x - p.center.dx).abs() < p.width * 0.24) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, oben, breit, p.height * (0.3 + zufall.nextDouble() * 0.5)), Radius.circular(breit)),
        Paint()..color = (i.isEven ? const Color(0xFF5A4634) : Colors.black).withValues(alpha: 0.16),
      );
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

  /// Bögen auf breiten Pfeilern: auf dem Handy einer, am großen Bildschirm mehrere nebeneinander.
  void _gewoelbe(Canvas canvas, Size size) {
    final w = size.width, h = size.height, boden = h * 0.7, reihe = h * 0.032, stein = reihe * 2.7;
    final anzahl = math.max(1, (w / (h * 0.55)).round()), feld = w / anzahl, weite = feld * 0.8, radius = weite / 2, oben = h * 0.06;
    final fuge = Paint()
      ..color = const Color(0xFF120A07).withValues(alpha: 0.32)
      ..strokeWidth = 1.4;
    for (var z = 0; z * reihe < boden; z++) {
      final y = z * reihe;
      canvas.drawLine(Offset(0, y), Offset(w, y), fuge);
      for (var x = z.isEven ? 0.0 : stein / 2; x < w; x += stein) {
        canvas.drawLine(Offset(x, y), Offset(x, math.min(boden, y + reihe)), fuge);
      }
    }
    final kante = Paint()
      ..color = const Color(0xFF6B432C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = reihe * 0.95;
    for (var i = 0; i < anzahl; i++) {
      final mitte = feld * (i + 0.5), kaempfer = oben + radius;
      final nische = Path()
        ..moveTo(mitte - radius, boden)
        ..lineTo(mitte - radius, kaempfer)
        ..arcTo(Rect.fromCircle(center: Offset(mitte, kaempfer), radius: radius), math.pi, math.pi, false)
        ..lineTo(mitte + radius, boden);
      canvas
        ..drawPath(nische, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF1E120C), Color.lerp(const Color(0xFF1E120C), art.mitte, 0.7)!]).createShader(Rect.fromLTRB(mitte - radius, oben, mitte + radius, boden)))
        ..drawPath(nische, kante);
      // Die Steine des Bogens stehen quer zur Rundung.
      final aussen = radius + reihe * 0.48, innen = radius - reihe * 0.48, steine = (math.pi * radius / (reihe * 0.62)).round();
      for (var n = 0; n <= steine; n++) {
        final r = Offset.fromDirection(math.pi + math.pi * n / steine);
        canvas.drawLine(Offset(mitte, kaempfer) + r * innen, Offset(mitte, kaempfer) + r * aussen, fuge);
      }
      for (var y = kaempfer; y < boden; y += reihe) {
        for (final x in [mitte - radius, mitte + radius]) {
          canvas.drawLine(Offset(x - reihe * 0.48, y), Offset(x + reihe * 0.48, y), fuge);
        }
      }
    }
    canvas.drawRect(Rect.fromLTRB(0, boden, w, h), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF26170F), art.unten]).createShader(Rect.fromLTRB(0, boden, w, h)));
  }

  void _burgmauer(Canvas canvas, Size size) {
    final w = size.width, h = size.height, boden = h * 0.7, reihe = h * 0.075, zufall = math.Random(9);
    final fuge = Paint()
      ..color = const Color(0xFF0B090D).withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var y = -reihe * 0.3; y < boden; y += reihe) {
      for (var x = -zufall.nextDouble() * reihe; x < w;) {
        final breit = reihe * (1.2 + zufall.nextDouble() * 1.3), stein = Rect.fromLTRB(x, y, x + breit, math.min(boden, y + reihe));
        canvas
          ..drawRect(stein, Paint()..color = (zufall.nextBool() ? Colors.white : Colors.black).withValues(alpha: zufall.nextDouble() * 0.045))
          ..drawRect(stein, fuge);
        x += breit;
      }
    }
    canvas.drawRect(Rect.fromLTRB(0, boden, w, h), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF231F26), art.unten]).createShader(Rect.fromLTRB(0, boden, w, h)));
    // Links brennt der Kamin. Man sieht nur seinen Schein.
    final kamin = Rect.fromCircle(center: Offset(0, h * 0.62), radius: h * 0.42);
    canvas.drawRect(kamin, Paint()..shader = RadialGradient(colors: [const Color(0xFFFF8A3C).withValues(alpha: 0.2), const Color(0x00FF8A3C)]).createShader(kamin));
  }

  void _eichentuer(Canvas canvas, Size size) {
    final w = size.width, h = size.height, auf = (stand / 12).clamp(0.0, 1.0), boden = h * 0.7;
    final breit = math.min(w * 0.7, h * 0.4), links = (w - breit) / 2, rechts = links + breit, oben = h * 0.07;
    final tor = Path()
      ..moveTo(links, boden)
      ..lineTo(links, oben + breit * 0.42)
      ..quadraticBezierTo(links + breit * 0.06, oben + breit * 0.04, w / 2, oben)
      ..quadraticBezierTo(rechts - breit * 0.06, oben + breit * 0.04, rechts, oben + breit * 0.42)
      ..lineTo(rechts, boden)
      ..close();
    canvas
      ..drawPath(
        tor,
        Paint()
          ..color = const Color(0xFF5B555C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = breit * 0.13,
      )
      ..drawPath(
        tor,
        Paint()
          ..color = const Color(0xFF141116)
          ..style = PaintingStyle.stroke
          ..strokeWidth = breit * 0.035,
      )
      ..save()
      ..clipPath(tor);
    _burghof(canvas, Rect.fromLTRB(links, oben, rechts, boden));
    canvas.drawPath(tor, Paint()..color = Colors.black.withValues(alpha: 0.24));
    // Die Tür hängt links in den Angeln und schwingt nach draußen.
    final winkel = 0.05 + 1.22 * auf, mitte = (oben + boden) / 2;
    canvas
      ..save()
      ..translate(links, mitte)
      ..transform((Matrix4.identity()
            ..setEntry(3, 2, 0.55 / h)
            ..rotateY(-winkel))
          .storage)
      ..translate(-links, -mitte)
      ..clipPath(tor);
    _bretter(canvas, Rect.fromLTRB(links, oben, rechts, boden), 0.42 * auf);
    canvas
      ..restore()
      ..restore();
    if (auf <= 0) return;
    // Durch den Spalt fällt Sonne auf die Steine.
    final spalt = links + breit * math.cos(winkel), schein = Rect.fromLTRB(0, boden, w, h);
    canvas.drawPath(
      Path()..addPolygon([Offset(spalt, boden), Offset(rechts, boden), Offset(rechts + breit * 0.55 * auf, h), Offset(spalt - breit * 0.35 * auf, h)], true),
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [art.licht.withValues(alpha: 0.1 + 0.16 * auf), art.licht.withValues(alpha: 0)]).createShader(schein),
    );
    final hof = Rect.fromCircle(center: Offset((spalt + rechts) / 2, h * 0.4), radius: h * (0.2 + 0.3 * auf));
    canvas.drawRect(
      hof,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(colors: [art.licht.withValues(alpha: 0.06 + 0.1 * auf), art.licht.withValues(alpha: 0)]).createShader(hof),
    );
  }

  /// Eichenbretter mit eisernen Bändern. Eine helle Naht zeigt, wo sie geflickt ist.
  void _bretter(Canvas canvas, Rect r, double schatten) {
    canvas.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7A4E2C), Color(0xFF4E2F1A)]).createShader(r));
    final zufall = math.Random(5), brett = r.width / 6;
    final faser = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 6; i++) {
      final x = r.left + i * brett;
      canvas.drawRect(Rect.fromLTWH(x, r.top, brett, r.height), Paint()..color = (i.isEven ? Colors.black : Colors.white).withValues(alpha: 0.05 + zufall.nextDouble() * 0.05));
      for (var n = 0; n < 5; n++) {
        final fx = x + zufall.nextDouble() * brett, biegung = (zufall.nextDouble() - 0.5) * brett * 0.5;
        canvas.drawPath(
          Path()
            ..moveTo(fx, r.top)
            ..quadraticBezierTo(fx + biegung, r.center.dy, fx, r.bottom),
          faser..color = const Color(0xFF24140A).withValues(alpha: 0.25),
        );
      }
      canvas.drawLine(
        Offset(x, r.top),
        Offset(x, r.bottom),
        Paint()
          ..color = const Color(0xFF1B0E07)
          ..strokeWidth = 2.6,
      );
    }
    final eisen = Paint()..color = const Color(0xFF1E1B20), glanz = Paint()..color = const Color(0xFF6A646C);
    for (final y in [0.3, 0.56, 0.82]) {
      final band = Rect.fromLTWH(r.left, r.top + r.height * y, r.width * 0.86, r.height * 0.035);
      canvas
        ..drawRRect(RRect.fromRectAndCorners(band, topRight: Radius.circular(band.height), bottomRight: Radius.circular(band.height)), eisen)
        ..drawRect(Rect.fromLTWH(band.left, band.top, band.width * 0.97, 1.4), glanz);
      for (var n = 0; n < 6; n++) {
        canvas.drawCircle(Offset(band.left + band.width * (0.08 + n * 0.165), band.center.dy), band.height * 0.2, glanz);
      }
    }
    final naht = r.topLeft + Offset(r.width * 0.55, r.height * 0.62);
    canvas
      ..drawPath(
        Path()..addPolygon([naht, naht + Offset(r.width * 0.08, r.height * 0.05), naht + Offset(r.width * 0.05, r.height * 0.09), naht + Offset(r.width * 0.12, r.height * 0.15), naht + Offset(r.width * 0.02, r.height * 0.17), naht + Offset(-r.width * 0.05, r.height * 0.1)], true),
        Paint()
          ..color = const Color(0xFFC89A62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      )
      ..drawCircle(
        Offset(r.right - r.width * 0.1, r.top + r.height * 0.52),
        r.width * 0.045,
        Paint()
          ..color = const Color(0xFF2A262C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r.width * 0.018,
      )
      ..drawRect(r, Paint()..color = Colors.black.withValues(alpha: schatten));
  }

  /// Der Hof im Winter: Berge, eine Zinnenmauer, drei Tannen und der Brunnen.
  void _burghof(Canvas canvas, Rect r) {
    final b = r.width, hoch = r.height, zinne = r.top + hoch * 0.5, schnee = r.top + hoch * 0.66;
    Offset p(double x, double y) => Offset(r.left + b * x, r.top + hoch * y);
    canvas.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5E7C90), Color(0xFFD9B98C), Color(0xFFB98F6C)], stops: [0, 0.52, 1]).createShader(r));
    final sonne = Rect.fromCircle(center: p(0.7, 0.34), radius: b * 0.34);
    canvas
      ..drawRect(sonne, Paint()..shader = RadialGradient(colors: [const Color(0xFFFFF3D2), const Color(0xFFFFE3B0).withValues(alpha: 0.35), const Color(0x00FFE3B0)], stops: const [0.12, 0.3, 1]).createShader(sonne))
      ..drawPath(Path()..addPolygon([p(0, 0.5), p(0.18, 0.38), p(0.34, 0.47), p(0.55, 0.36), p(0.78, 0.46), p(1, 0.4), p(1, 0.7), p(0, 0.7)], true), Paint()..color = const Color(0xFF71808C));
    final mauer = Path()..moveTo(r.left, schnee);
    for (var n = 0; n < 7; n++) {
      final x = r.left + b * n / 7;
      mauer
        ..lineTo(x, zinne)
        ..lineTo(x + b / 14, zinne)
        ..lineTo(x + b / 14, zinne + hoch * 0.035)
        ..lineTo(x + b / 7, zinne + hoch * 0.035);
    }
    mauer.lineTo(r.right, schnee);
    canvas
      ..drawPath(mauer, Paint()..color = const Color(0xFF4F505A))
      ..drawRect(Rect.fromLTRB(r.left, schnee, r.right, r.bottom), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFA9A7AA), Color(0xFF4E5059)]).createShader(Rect.fromLTRB(r.left, schnee, r.right, r.bottom)));
    for (final (x, g) in [(0.4, 0.2), (0.93, 0.27), (0.55, 0.15)]) {
      final fuss = p(x, 0.68);
      for (var s = 0; s < 3; s++) {
        final y = fuss.dy - hoch * g * s * 0.27, weite = b * g * (0.5 - s * 0.12);
        canvas.drawPath(Path()..addPolygon([Offset(fuss.dx - weite, y), Offset(fuss.dx, y - hoch * g * 0.46), Offset(fuss.dx + weite, y)], true), Paint()..color = const Color(0xFF2C3F3B));
      }
    }
    final brunnen = p(0.72, 0.78);
    canvas
      ..drawRect(Rect.fromCenter(center: brunnen, width: b * 0.2, height: hoch * 0.07), Paint()..color = const Color(0xFF3C3B43))
      ..drawOval(Rect.fromCenter(center: brunnen - Offset(0, hoch * 0.035), width: b * 0.2, height: hoch * 0.025), Paint()..color = const Color(0xFFC9C6C6))
      ..drawPath(Path()..addPolygon([brunnen + Offset(-b * 0.13, -hoch * 0.13), brunnen + Offset(0, -hoch * 0.19), brunnen + Offset(b * 0.13, -hoch * 0.13)], true), Paint()..color = const Color(0xFFD8D3CF));
    for (final x in [-0.085, 0.085]) {
      canvas.drawRect(Rect.fromLTWH(brunnen.dx + b * x - b * 0.008, brunnen.dy - hoch * 0.14, b * 0.016, hoch * 0.12), Paint()..color = const Color(0xFF2E2A2E));
    }
  }

  void _lichterkette(Canvas canvas, Size size) {
    const farben = [Color(0xFFFFC46B), Color(0xFFFF8A5C), Color(0xFF8FD9C4), Color(0xFFFFE0A3), Color(0xFFFF9FAE), Color(0xFF9CC4FF)];
    final w = size.width, h = size.height, schwuenge = w > h ? 3 : 2, je = 12 ~/ schwuenge, breit = w / schwuenge, hoch = h * 0.285, tief = h * 0.075;
    final gross = math.min(w * 0.021, h * 0.013), weit = math.min(h * 0.17, w * 0.2);
    // Je enger die Lampen hängen, desto schwächer scheint jede einzelne.
    final kraft = 0.16 + 0.18 * (w / 12 / weit).clamp(0.0, 0.87) / 0.87;
    final kabel = Path()..moveTo(0, hoch);
    for (var s = 0; s < schwuenge; s++) {
      kabel.quadraticBezierTo(breit * (s + 0.5), hoch + tief * 2, breit * (s + 1), hoch);
    }
    canvas.drawPath(
      kabel,
      Paint()
        ..color = const Color(0xFF0C0705)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    for (var i = 0; i < 12; i++) {
      final t = (i % je + 0.5) / je, an = (stand - i).clamp(0.0, 1.0), farbe = farben[i % farben.length];
      final haken = Offset(breit * (i ~/ je + t), hoch + tief * 4 * t * (1 - t)), birne = haken + Offset(0, gross * 2.1);
      if (an > 0) {
        final schein = Rect.fromCircle(center: birne, radius: weit), pfuetze = Rect.fromCenter(center: Offset(haken.dx, h * 0.79), width: weit * 2.2, height: h * 0.1);
        canvas
          ..drawOval(
            schein,
            Paint()
              ..blendMode = BlendMode.plus
              ..shader = RadialGradient(colors: [farbe.withValues(alpha: kraft * an), farbe.withValues(alpha: kraft * 0.3 * an), farbe.withValues(alpha: 0)], stops: const [0, 0.42, 1]).createShader(schein),
          )
          // Unten auf den Steinen liegt derselbe Schein noch einmal, flacher.
          ..drawRect(pfuetze, Paint()..shader = RadialGradient(colors: [farbe.withValues(alpha: 0.11 * an), farbe.withValues(alpha: 0)], transform: const _Flach()).createShader(pfuetze));
      }
      canvas
        ..drawRect(Rect.fromCenter(center: haken + Offset(0, gross * 0.5), width: gross * 0.9, height: gross * 1.2), Paint()..color = const Color(0xFF0C0705))
        ..drawOval(Rect.fromCenter(center: birne, width: gross * 1.7, height: gross * 2.4), Paint()..color = Color.lerp(Color.lerp(farbe, const Color(0xFF2A1A12), 0.72)!, farbe, an)!)
        ..drawOval(Rect.fromCenter(center: birne + Offset(-gross * 0.3, -gross * 0.35), width: gross * 0.45, height: gross * 0.8), Paint()..color = Colors.white.withValues(alpha: 0.18 + 0.55 * an));
    }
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
