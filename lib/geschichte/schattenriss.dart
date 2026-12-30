import 'dart:math';

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import '../ui/als_bild.dart';

/// Ein geschnittenes Profil: der Umriss von Gesicht, Haar und Schultern in einem Feld von
/// 100 × 125, der Blick geht nach rechts. Alle Maße sind Abweichungen vom mittleren Kopf.
class Profil {
  const Profil({
    this.nase = 7,
    this.naseTief = 0,
    this.stirn = 0,
    this.kinn = 0,
    this.fuelle = 0,
    this.schmal = 0,
    this.zusatz = const [],
  });

  /// Länge der Nase und wie weit die Spitze nach unten zeigt.
  final double nase;
  final double naseTief;

  /// Wie weit die Stirn nach vorn steht.
  final double stirn;
  final double kinn;

  /// Rundes Gesicht, breite Brust.
  final double fuelle;

  /// Schmaler, langer Kopf und Hals.
  final double schmal;

  /// Was dazugehört: Hut, Haar, Bart, Kragen. Gezeichnet als Flächen aus demselben Papier.
  final List<Papierstueck> zusatz;
}

/// Ein angeschnittenes Stück: eine Kurve durch [punkte]; mit [strich] nur eine Linie dieser Breite
/// (Brillenbügel, Feder), mit [luft] ein Ausschnitt, durch den das helle Papier scheint.
class Papierstueck {
  const Papierstueck(this.punkte, {this.strich, this.luft = false, this.eckig = false, this.offen = false});

  final List<Offset> punkte;
  final double? strich;
  final bool luft;
  final bool eckig;
  final bool offen;
}

/// Wen ein Fund aus schwarzem Papier zeigt. Die meisten heißen nach ihrer Akte (`riss_ravensmoor`), geschnitten ist
/// immer eine Person aus [schattenrisse].
const _risse = {
  'riss_schlosskeller': 'schneider',
  'riss_gewoelbe': 'burgwart',
  'riss_ravensmoor': 'edmund',
  'riss_siegel': 'morgenroth',
  'riss_nachtexpress': 'lindqvist',
  'riss_sendeschluss': 'quast',
  'riss_blue_palm': 'lucky',
  'riss_abendfrieden': 'halm',
  'a3_brandt_riss': 'brandt',
  'si_brandt_riss': 'brandt',
  'a5_bild': 'morgenroth',
};

/// Die Person auf dem Schattenriss [fakt] oder `null`, wenn der Fund keiner ist.
String? rissZu(String fakt) => _risse[fakt];

/// Die Schattenrisse der Geschichte, nach Personen.
const Map<String, Profil> schattenrisse = {
  // Herr Schneider: Schirmmütze, Schnurrbart, kräftiges Kinn.
  'schneider': Profil(nase: 9, kinn: 2, fuelle: 3, zusatz: [
    Papierstueck([Offset(20, 34), Offset(22, 19), Offset(44, 11), Offset(66, 17), Offset(71, 29), Offset(86, 33), Offset(87, 36.5), Offset(68, 36), Offset(46, 36), Offset(22, 41)]),
    Papierstueck([Offset(69, 57), Offset(77, 59), Offset(82, 64), Offset(75, 64), Offset(68, 62)]),
  ]),
  // Der Burgwart: Brauen wie Besen, voller Bart, Haarkranz.
  'burgwart': Profil(nase: 8, naseTief: 2, zusatz: [
    Papierstueck([Offset(66, 37), Offset(73, 36), Offset(80, 38), Offset(78, 41.5), Offset(70, 42)]),
    Papierstueck([Offset(48, 58), Offset(69, 59), Offset(77, 62), Offset(79, 72), Offset(76, 86), Offset(66, 95), Offset(58, 88), Offset(47, 74)]),
    Papierstueck([Offset(27, 30), Offset(18, 36), Offset(15, 50), Offset(21, 62), Offset(31, 66), Offset(34, 48)]),
  ]),
  // Lord Edmund: breit, Backenbart, hoher Kragen mit Schleife.
  'edmund': Profil(nase: 8, stirn: 1, kinn: 3, fuelle: 7, zusatz: [
    Papierstueck([Offset(24, 24), Offset(44, 13), Offset(64, 19), Offset(67, 29), Offset(52, 26), Offset(36, 34), Offset(25, 58), Offset(18, 46)]),
    Papierstueck([Offset(44, 46), Offset(52, 48), Offset(60, 62), Offset(64, 74), Offset(54, 80), Offset(45, 68)]),
    Papierstueck([Offset(34, 80), Offset(66, 82), Offset(68, 90), Offset(80, 86), Offset(82, 97), Offset(68, 95), Offset(34, 94)], eckig: true),
  ]),
  // Professor Morgenroth: zwei Brillen auf der Stirn, Bart, vorgebeugt.
  'morgenroth': Profil(nase: 11, naseTief: 3, stirn: 3, schmal: 2, zusatz: [
    Papierstueck([Offset(26, 26), Offset(17, 34), Offset(12, 50), Offset(20, 68), Offset(32, 72), Offset(33, 44)]),
    Papierstueck([Offset(64, 24), Offset(72, 22), Offset(79, 26), Offset(76, 32), Offset(68, 32)]),
    Papierstueck([Offset(66, 25), Offset(44, 24), Offset(30, 30)], strich: 1.8, offen: true),
    Papierstueck([Offset(69, 26.5), Offset(75, 26.5), Offset(74, 30), Offset(69, 30)], luft: true),
    Papierstueck([Offset(64, 68), Offset(75, 67), Offset(80, 80), Offset(77, 92), Offset(70, 82), Offset(62, 78)]),
  ]),
  // Lindqvist: gescheitelt, gerade Nase, steifer Kragen, Zwicker.
  'lindqvist': Profil(nase: 8, stirn: 2, kinn: 3, schmal: 1, zusatz: [
    Papierstueck([Offset(22, 44), Offset(20, 28), Offset(38, 14), Offset(60, 16), Offset(68, 27), Offset(54, 23), Offset(38, 30), Offset(30, 56)]),
    Papierstueck([Offset(69, 45), Offset(77, 45), Offset(78, 51), Offset(71, 52)], strich: 1.6),
    Papierstueck([Offset(33, 80), Offset(63, 83), Offset(66, 94), Offset(33, 97)], eckig: true),
    Papierstueck([Offset(60, 95), Offset(66, 95), Offset(68, 106), Offset(62, 108)], luft: true, eckig: true),
  ]),
  // Quast: rund, zerzaust, Bleistift hinter dem Ohr.
  'quast': Profil(nase: 5, fuelle: 9, kinn: -1, zusatz: [
    Papierstueck([
      Offset(28, 66), Offset(15, 60), Offset(18, 52), Offset(9, 46), Offset(17, 40), Offset(10, 30), Offset(21, 28), Offset(20, 15), Offset(32, 19), Offset(38, 7),
      Offset(46, 15), Offset(57, 7), Offset(60, 16), Offset(72, 15), Offset(69, 27), Offset(52, 28), Offset(38, 38),
    ], eckig: true),
    Papierstueck([Offset(34, 40), Offset(74, 26)], strich: 2.4, offen: true),
  ]),
  // Lucky Delgado: Hut mit breiter Krempe, offener Kragen.
  'lucky': Profil(nase: 7, kinn: 4, fuelle: 2, zusatz: [
    Papierstueck([Offset(24, 33), Offset(26, 12), Offset(40, 7), Offset(50, 11), Offset(61, 8), Offset(68, 15), Offset(69, 31), Offset(90, 34), Offset(92, 37), Offset(68, 38), Offset(26, 39), Offset(6, 41), Offset(5, 37)]),
    Papierstueck([Offset(25, 32), Offset(69, 29.5), Offset(69, 31), Offset(25, 34)], luft: true, eckig: true),
    Papierstueck([Offset(34, 88), Offset(58, 88), Offset(76, 100), Offset(62, 104), Offset(34, 98)], eckig: true),
  ]),
  // Halm: lang und dünn, spitze Nase, Strohhut, Zollstock in der Brusttasche.
  'halm': Profil(nase: 13, naseTief: 1, schmal: 6, kinn: 2, zusatz: [
    Papierstueck([Offset(28, 30), Offset(30, 15), Offset(46, 12), Offset(60, 15), Offset(62, 28), Offset(80, 31), Offset(80, 34), Offset(28, 34), Offset(12, 34), Offset(12, 31)], eckig: true),
    Papierstueck([Offset(58, 116), Offset(58, 99), Offset(61, 99), Offset(61, 116)], eckig: true),
    Papierstueck([Offset(62, 118), Offset(62, 95), Offset(65, 95), Offset(65, 118)], eckig: true),
  ]),
  // Brandt: weiter Mantelkragen und Hut, mehr verrät der Schnitt nicht.
  'brandt': Profil(nase: 7, kinn: 1, zusatz: [
    Papierstueck([Offset(23, 35), Offset(27, 14), Offset(44, 9), Offset(62, 13), Offset(68, 31), Offset(84, 38), Offset(83, 41), Offset(64, 38), Offset(24, 41), Offset(9, 43), Offset(10, 39)]),
    Papierstueck([Offset(24, 98), Offset(26, 74), Offset(38, 82), Offset(56, 86), Offset(66, 80), Offset(68, 100)], eckig: true),
  ]),
  // Ferdinand Himmelreich: rund, Backenbart, Fliege, vor dem Mund eine Praline.
  'ferdinand': Profil(nase: 7, naseTief: 2, fuelle: 9, kinn: 1, zusatz: [
    Papierstueck([Offset(38, 52), Offset(54, 60), Offset(66, 72), Offset(77, 80), Offset(78, 90), Offset(69, 91), Offset(64, 98), Offset(54, 93), Offset(40, 90), Offset(34, 70)]),
    Papierstueck([Offset(28, 22), Offset(36, 12), Offset(48, 15), Offset(58, 9), Offset(62, 18), Offset(46, 26)]),
    Papierstueck([Offset(56, 101), Offset(72, 95), Offset(74, 110), Offset(57, 105)], eckig: true),
    Papierstueck([Offset(91, 73), Offset(96, 80), Offset(92, 92), Offset(98, 126), Offset(82, 126), Offset(84, 92), Offset(84, 80)]),
    Papierstueck([Offset(83, 68), Offset(83, 60), Offset(87, 55), Offset(93, 55), Offset(97, 60), Offset(97, 68)]),
    Papierstueck([Offset(81, 68), Offset(99, 68), Offset(96, 74), Offset(84, 74)], eckig: true),
    Papierstueck([Offset(86, 61), Offset(90, 58.5), Offset(94, 61)], strich: 1.4, luft: true, offen: true),
  ]),
  // Marcy Ellison: Kopfhörer, Locken, Mikrofon.
  'marcy': Profil(nase: 6, kinn: -1, schmal: 1, zusatz: [
    Papierstueck([Offset(66, 26), Offset(58, 14), Offset(42, 10), Offset(24, 16), Offset(13, 32), Offset(12, 50), Offset(8, 64), Offset(18, 78), Offset(32, 84), Offset(38, 66), Offset(40, 44), Offset(54, 30)]),
    Papierstueck([Offset(41, 40), Offset(49, 40), Offset(51, 50), Offset(48, 58), Offset(41, 58)], luft: true),
    Papierstueck([Offset(43, 42.5), Offset(47, 42.5), Offset(48.6, 50), Offset(46.6, 55.5), Offset(43, 55.5)]),
    Papierstueck([Offset(82, 62), Offset(88, 60), Offset(93, 64), Offset(91, 71), Offset(85, 71)]),
    Papierstueck([Offset(87, 70), Offset(80, 100), Offset(74, 124)], strich: 3, offen: true),
  ]),
};

/// Ein Schattenriss aus schwarzem Papier auf einer hellen Karte.
///
/// [offen]: noch nicht gefunden, nur die leere Karte mit einem Fragezeichen aus Bleistift.
/// [halb]: der Schnitt durch die Mitte; die rechte Hälfte fehlt.
class Schattenriss extends StatelessWidget {
  const Schattenriss({super.key, required this.wer, this.breite = 96, this.halb = false, this.offen = false, this.neigung = 0, this.semantik});

  /// Kennung aus [schattenrisse].
  final String wer;
  final double breite;
  final bool halb;
  final bool offen;
  final double neigung;
  final String? semantik;

  @override
  Widget build(BuildContext context) {
    final bild = Semantics(
      image: true,
      label: semantik,
      excludeSemantics: true,
      child: AlsBild(
        feinheit: neigung == 0 ? 1 : 1.5,
        child: SizedBox(
          width: breite,
          height: breite * 1.32,
          child: CustomPaint(painter: SchattenrissMaler(schattenrisse[wer], halb: halb, offen: offen, samen: wer.length * 7 + wer.codeUnitAt(0))),
        ),
      ),
    );
    return neigung == 0 ? bild : Transform.rotate(angle: neigung, child: bild);
  }
}

class SchattenrissMaler extends CustomPainter {
  const SchattenrissMaler(this.profil, {this.halb = false, this.offen = false, this.samen = 1});

  final Profil? profil;
  final bool halb;
  final bool offen;
  final int samen;

  static const _papier = Color(0xFF16131A);

  /// Eine weiche Kurve durch alle Punkte (Catmull-Rom).
  static Path kurve(List<Offset> p, {bool zu = true}) {
    final n = p.length;
    final weg = Path()..moveTo(p.first.dx, p.first.dy);
    Offset at(int i) => zu ? p[(i + n) % n] : p[i.clamp(0, n - 1)];
    for (var i = 0; i < (zu ? n : n - 1); i++) {
      final a = at(i - 1), b = at(i), c = at(i + 1), d = at(i + 2);
      final k1 = b + (c - a) / 6, k2 = c - (d - b) / 6;
      weg.cubicTo(k1.dx, k1.dy, k2.dx, k2.dy, c.dx, c.dy);
    }
    if (zu) weg.close();
    return weg;
  }

  /// Kopf, Hals und Brust des Profils.
  static Path kopf(Profil p) {
    final s = p.schmal, f = p.fuelle;
    final vorn = <Offset>[
      Offset(45, 17 - s * 0.4),
      Offset(61 + p.stirn - s, 23),
      Offset(68 + p.stirn - s * 0.8, 33),
      Offset(70 + p.stirn * 0.7 - s * 0.6, 40),
      Offset(68.5 - s * 0.6, 44.5),
      Offset(70 + p.nase * 0.45 - s * 0.6, 51),
      Offset(71 + p.nase - s * 0.6, 56 + p.naseTief),
      Offset(70.5 - s * 0.6, 59.2 + p.naseTief * 0.4),
      Offset(73.2 - s * 0.6, 62),
      Offset(70.6 - s * 0.6, 64.2),
      Offset(72.4 - s * 0.6, 67),
      Offset(69.4 - s * 0.6, 70.4),
      Offset(71.5 + p.kinn - s * 0.6, 75.5),
      Offset(66 + p.kinn * 0.5 + f * 0.2 - s * 0.6, 80.5 + s * 0.3),
      Offset(58 + f * 0.9 - s * 0.4, 83 + f * 0.25 + s * 0.4),
      Offset(56.5 + f * 0.7 - s * 0.6, 91),
      Offset(66 + f * 0.9 - s, 103),
      Offset(76 + f - s * 1.4, 114),
      Offset(80 + f - s * 1.6, 127),
    ];
    final hinten = <Offset>[
      Offset(8 - f * 0.5 + s * 1.4, 127),
      Offset(13 - f * 0.5 + s * 1.2, 109),
      Offset(28 - f * 0.3 + s * 0.5, 96),
      Offset(33 - f * 0.4 + s * 0.4, 84),
      Offset(30 - f * 0.4 + s * 0.4, 71),
      Offset(22 - f * 0.5 + s * 0.8, 56),
      Offset(21 - f * 0.4 + s * 0.8, 39),
      Offset(29 + s * 0.5, 24),
    ];
    return kurve([...vorn, ...hinten]);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final zufall = Random(samen);
    // Die Karte: gerundet, mit Passepartout-Linie.
    final karte = RRect.fromRectAndRadius(r, Radius.circular(size.width * 0.03));
    canvas.drawRRect(karte.shift(Offset(0, size.width * 0.03)), Paint()..color = const Color(0x66000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.05));
    canvas.drawRRect(
      karte,
      Paint()
        ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF6EFDF), Color(0xFFE6D9BD)]).createShader(r),
    );
    for (var i = 0; i < 9; i++) {
      canvas.drawCircle(
        Offset(zufall.nextDouble() * size.width, zufall.nextDouble() * size.height),
        size.width * (0.004 + zufall.nextDouble() * 0.012),
        Paint()..color = const Color(0xFFB89A66).withValues(alpha: 0.10 + zufall.nextDouble() * 0.10),
      );
    }
    final oval = Rect.fromLTWH(size.width * 0.08, size.height * 0.06, size.width * 0.84, size.height * 0.88);
    final linie = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.8, size.width * 0.009)
      ..color = const Color(0xFF9A7B45).withValues(alpha: 0.75);
    canvas.drawOval(oval, linie);
    canvas.drawOval(oval.deflate(size.width * 0.022), linie..strokeWidth = max(0.5, size.width * 0.004));

    final p = profil;
    if (offen || p == null) {
      _fragezeichen(canvas, size);
      return;
    }
    canvas.save();
    canvas.clipPath(Path()..addOval(oval.deflate(size.width * 0.03)));
    final m = size.width * 0.80 / 100;
    canvas.translate(size.width * 0.105, size.height * 0.075);
    canvas.scale(m);

    if (halb) {
      // Der gerade Schnitt: links liegt das Papier, rechts bleibt nur die Bleistiftlinie.
      canvas.save();
      canvas.clipPath(Path()..addPolygon(const [Offset(49, -10), Offset(130, -10), Offset(130, 140), Offset(43, 140)], true));
      canvas.drawPath(
        kopf(p),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = const Color(0xFF7A6B57).withValues(alpha: 0.55),
      );
      canvas.restore();
      canvas.clipPath(Path()..addPolygon(const [Offset(-20, -10), Offset(48, -10), Offset(42, 140), Offset(-20, 140)], true));
    }
    void papier(Path weg) {
      canvas.drawPath(weg.shift(const Offset(0.9, 1.3)), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1));
      canvas.drawPath(weg, Paint()..color = _papier);
    }

    papier(kopf(p));
    for (final z in p.zusatz) {
      final weg = z.eckig ? (Path()..addPolygon(z.punkte, !z.offen)) : kurve(z.punkte, zu: !z.offen);
      if (z.strich case final b?) {
        canvas.drawPath(
          weg,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = b
            ..color = _papier,
        );
      } else if (z.luft) {
        canvas.drawPath(weg, Paint()..color = const Color(0xFFEDE3CC));
      } else {
        canvas.drawPath(weg, Paint()..color = _papier);
      }
    }
    // Ein Hauch Licht auf dem Papier, damit es Papier bleibt und kein Loch.
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 130),
      Paint()
        ..blendMode = BlendMode.softLight
        ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)]).createShader(const Rect.fromLTWH(0, 0, 100, 130)),
    );
    canvas.restore();
  }

  void _fragezeichen(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(text: '?', style: MPapierSchrift.hand.copyWith(fontSize: size.width * 0.62, height: 1, color: const Color(0xFF8D7B62).withValues(alpha: 0.7))),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(covariant SchattenrissMaler alt) => alt.profil != profil || alt.halb != halb || alt.offen != offen;
}

/// Das Zeichen der Sendung und des Kontors: ein Vogel im Kreis, und sein Schnabel ist eine Schere.
/// Klein sieht es wie eine Eule mit gespreiztem Schnabel aus. Wer hinschaut, sieht zwei Klingen.
class EulenZeichen extends StatelessWidget {
  const EulenZeichen({super.key, this.groesse = 56, this.farbe = const Color(0xFFF3D58C), this.grund = const Color(0xFF1A1730)});

  final double groesse;
  final Color farbe;
  final Color grund;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox.square(dimension: groesse, child: CustomPaint(painter: _EulenMaler(farbe, grund))),
      );
}

class _EulenMaler extends CustomPainter {
  const _EulenMaler(this.farbe, this.grund);

  final Color farbe;
  final Color grund;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.drawCircle(const Offset(50, 50), 49, Paint()..color = grund);
    final linie = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = farbe;
    canvas.drawCircle(const Offset(50, 50), 45, linie);
    final fuell = Paint()..color = farbe;
    // Körper mit Federohren.
    canvas.drawPath(
      SchattenrissMaler.kurve(const [
        Offset(24, 20), Offset(36, 27), Offset(50, 29), Offset(64, 27), Offset(76, 20), Offset(76, 40), Offset(75, 62), Offset(64, 80), Offset(50, 85), Offset(36, 80), Offset(25, 62), Offset(24, 40),
      ]),
      fuell,
    );
    final loch = Paint()..color = grund;
    for (final x in const [38.0, 62.0]) {
      canvas.drawCircle(Offset(x, 43), 10.5, loch);
      canvas.drawCircle(Offset(x, 43), 5.4, fuell);
      canvas.drawCircle(Offset(x, 43), 2.4, loch);
    }
    // Der Schnabel: zwei Klingen, am Niet gekreuzt, die Griffe sind die Ringe um die Augen.
    final klinge = Paint()..color = grund;
    canvas.drawPath(Path()..addPolygon(const [Offset(46.4, 50), Offset(50.6, 51), Offset(57, 72), Offset(54.6, 70.5)], true), klinge);
    canvas.drawPath(Path()..addPolygon(const [Offset(53.6, 50), Offset(49.4, 51), Offset(43, 72), Offset(45.4, 70.5)], true), klinge);
    canvas.drawCircle(const Offset(50, 56), 1.3, fuell);
  }

  @override
  bool shouldRepaint(covariant _EulenMaler alt) => alt.farbe != farbe || alt.grund != grund;
}
