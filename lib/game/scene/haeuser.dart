import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../iso_math.dart';
import 'iso_pen.dart';
import 'kulisse_altstadt.dart';
import 'palette.dart';

/// Ein Haus einer Stadtkarte ([BauDef]) als Bild: einmal ganz und einmal nur
/// der Grundriss, für Leute, die dahinter stehen.
///
/// Damit Figuren richtig davor und dahinter stehen, zerfällt es in senkrechte
/// Streifen von einer Kachelbreite. In jedem Streifen gibt es genau eine
/// vorderste Kante, und deren Tiefe entscheidet.
class Hausbild {
  Hausbild(this.bau, this.stadt, this.pal) : hoehe = Altstadt.hoehe(bau.samen, bau.ost ? bau.l : bau.b);

  final BauDef bau;
  final Altstadt stadt;
  final ScenePalette pal;
  final double hoehe;

  /// Höhe der Mauern, wenn man über das Haus hinwegsieht.
  static const niedrig = 0.34;

  late final Rect rahmen = Rect.fromLTRB(
    (bau.x - bau.y - bau.l) * Iso.halfW - 34,
    (bau.x + bau.y) * Iso.halfH - hoehe * Iso.unitZ - 24,
    (bau.x + bau.b - bau.y) * Iso.halfW + 34,
    (bau.x + bau.b + bau.y + bau.l) * Iso.halfH + 34,
  );

  /// Der Rahmen, wenn nur noch die Mauern bis Kniehöhe stehen.
  late final Rect rahmenTief = Rect.fromLTRB(rahmen.left, (bau.x + bau.y) * Iso.halfH - niedrig * Iso.unitZ - 40, rahmen.right, rahmen.bottom);

  Rng get _rng => Rng(bau.samen * 7919 + 13);

  void male(Canvas c) {
    final pen = bau.ost ? IsoPen(c, bau.x + bau.b - 1.0, bau.y.toDouble(), east: true) : IsoPen(c, bau.x.toDouble(), bau.y + bau.l - 1.0);
    stadt.stadthaus(pen, _rng, bau.samen, breit: bau.ost ? bau.l : bau.b, ecke: bau.ecke, tief: (bau.ost ? bau.b : bau.l).toDouble());
  }

  /// Nur die Mauern bis Kniehöhe, dazwischen sieht man in die Wohnung.
  void maleGrundriss(Canvas c) {
    final pen = IsoPen(c, bau.x.toDouble(), bau.y.toDouble()), rng = Rng(bau.samen * 104729 + 7);
    final b = bau.b.toDouble(), l = bau.l.toDouble();
    Color hier(int farbe) => mix(Color(farbe), pal.fog, 0.22);
    final wand = hier(0xFF9A8B78), tapete = hier(const [0xFFB9A98C, 0xFF9DB0A6, 0xFFB79A92, 0xFFA8A6BC][rng.nextInt(4)]);
    const d = 0.18, tief = 0.03;
    pen.box(0, 0, b, l, 0, niedrig, wand, top: shade(wand, 0.2));

    final laengs = b >= l;
    // Eine Zwischenwand macht zwei Zimmer daraus.
    final mitte = (laengs ? b : l) * (0.46 + rng.nextDouble() * 0.12);
    c.save();
    c.clipPath(Path()..addPolygon(pen.topQuad(d, d, b - d, l - d, niedrig), true));
    void zimmer(double u0, double v0, double u1, double v1, int art) {
      final fliesen = art == 1, boden = hier(fliesen ? 0xFFCFC6B4 : (art == 0 ? 0xFF8C6A48 : 0xFF7A5A40));
      pen.topRect(u0, v0, u1, v1, tief, pen.fill(boden));
      final fuge = pen.stroke(withAlpha(const Color(0xFF000000), 0.2), 0.7);
      if (fliesen) {
        final dunkel = pen.fill(shade(boden, -0.2));
        for (var i = 0; u0 + i * 0.4 < u1; i++) {
          for (var k = i.isEven ? 0 : 1; v0 + k * 0.4 < v1; k += 2) {
            pen.topRect(u0 + i * 0.4, v0 + k * 0.4, math.min(u1, u0 + i * 0.4 + 0.4), math.min(v1, v0 + k * 0.4 + 0.4), tief, dunkel);
          }
        }
      } else {
        for (var v = v0 + 0.25; v < v1; v += 0.25) {
          c.drawLine(pen.p(u0, v, tief), pen.p(u1, v, tief), fuge);
        }
        // Ein Teppich, etwas schief zur Mitte.
        final farbe = hier(const [0xFF9C4A44, 0xFF3F6B74, 0xFFB08A3E, 0xFF5D6E49][rng.nextInt(4)]);
        final tu = (u1 - u0) * 0.2, tv = (v1 - v0) * 0.24;
        pen
          ..topRect(u0 + tu, v0 + tv, u1 - tu, v1 - tv, tief, pen.fill(farbe))
          ..topRect(u0 + tu + 0.12, v0 + tv + 0.12, u1 - tu - 0.12, v1 - tv - 0.12, tief, pen.fill(shade(farbe, 0.22)))
          ..topRect(u0 + tu + 0.2, v0 + tv + 0.2, u1 - tu - 0.2, v1 - tv - 0.2, tief, pen.fill(farbe));
      }
      // Innen sieht man die Nord- und die Westwand.
      pen.poly([pen.p(u0, v0, niedrig), pen.p(u1, v0, niedrig), pen.p(u1, v0, tief), pen.p(u0, v0, tief)], pen.fill(shade(tapete, -0.06)));
      pen.poly([pen.p(u0, v0, niedrig), pen.p(u0, v1, niedrig), pen.p(u0, v1, tief), pen.p(u0, v0, tief)], pen.fill(shade(tapete, -0.24)));
      _moebel(pen, rng, u0, v0, u1, v1, art, hier);
    }

    final erst = rng.nextInt(3), dann = (erst + 1 + rng.nextInt(2)) % 3;
    if (laengs) {
      zimmer(d, d, mitte, l - d, erst);
      zimmer(mitte + 0.12, d, b - d, l - d, dann);
    } else {
      zimmer(d, d, b - d, mitte, erst);
      zimmer(d, mitte + 0.12, b - d, l - d, dann);
    }
    final innen = pen.fill(shade(wand, 0.12));
    laengs ? pen.topRect(mitte, d, mitte + 0.12, l - d, niedrig, innen) : pen.topRect(d, mitte, b - d, mitte + 0.12, niedrig, innen);
    c.restore();
  }

  /// Was so in einem Zimmer steht: 0 Schlafzimmer, 1 Küche, 2 Stube.
  void _moebel(IsoPen pen, Rng rng, double u0, double v0, double u1, double v1, int art, Color Function(int) hier) {
    if (u1 - u0 < 1.5 || v1 - v0 < 1.5) return;
    final holz = hier(const [0xFF7B5333, 0xFF93693F, 0xFF5E4330][rng.nextInt(3)]);
    switch (art) {
      case 0:
        // Bett mit Kissen und Decke, daneben ein Schrank.
        final decke = hier(const [0xFF6F8FA8, 0xFFB56B5C, 0xFF7C9A6B][rng.nextInt(3)]);
        pen
          ..box(u0 + 0.08, v0 + 0.1, u0 + 1.0, v0 + 1.6, 0.03, 0.2, holz)
          ..box(u0 + 0.12, v0 + 0.14, u0 + 0.96, v0 + 0.5, 0.2, 0.27, hier(0xFFEFE8DA))
          ..box(u0 + 0.1, v0 + 0.5, u0 + 0.98, v0 + 1.58, 0.2, 0.26, decke);
        if (u1 - u0 > 2) pen.box(u1 - 0.95, v0 + 0.03, u1 - 0.1, v0 + 0.42, 0.03, 0.32, shade(holz, -0.1));
      case 1:
        // Küchenzeile, Herd, Tisch mit zwei Hockern.
        pen
          ..box(u0 + 0.05, v0 + 0.03, u1 - 0.7, v0 + 0.5, 0.03, 0.27, hier(0xFFD9D2C2), top: holz)
          ..box(u1 - 0.66, v0 + 0.03, u1 - 0.12, v0 + 0.5, 0.03, 0.28, hier(0xFFF1EEE6), top: hier(0xFF3A3A3C));
        final mu = (u0 + u1) / 2, mv = v0 + (v1 - v0) * 0.66;
        pen
          ..box(mu - 0.75, mv - 0.14, mu - 0.5, mv + 0.12, 0.03, 0.15, holz)
          ..box(mu - 0.4, mv - 0.3, mu + 0.4, mv + 0.3, 0.2, 0.26, shade(holz, 0.12))
          ..box(mu + 0.5, mv - 0.14, mu + 0.75, mv + 0.12, 0.03, 0.15, holz);
      default:
        // Sofa an der Wand, Tischchen, Bücherbord.
        final stoff = hier(const [0xFF8A4B4F, 0xFF4F7470, 0xFFA07B3F][rng.nextInt(3)]);
        final su = u0 + (u1 - u0) * 0.2;
        pen
          ..box(su, v0 + 0.05, su + 1.2, v0 + 0.25, 0.03, 0.33, shade(stoff, -0.1))
          ..box(su, v0 + 0.25, su + 1.2, v0 + 0.62, 0.03, 0.19, stoff)
          ..box(su + 0.3, v0 + 0.95, su + 0.9, v0 + 1.25, 0.03, 0.15, holz);
        pen.box(u0 + 0.03, v1 - 1.2, u0 + 0.3, v1 - 0.25, 0.03, 0.32, shade(holz, -0.12));
    }
  }

  /// Streifen von links nach rechts: Bildfeld und Tiefe der vordersten Kante.
  List<({Rect feld, double tiefe})> get streifen {
    final x0 = bau.x, y0 = bau.y, x1 = bau.x + bau.b, y1 = bau.y + bau.l;
    // Auf der Senkrechten k = x − y liegt vorn die Süd- oder die Ostwand.
    double vorn(int k) => k <= x1 - y1 ? k + 2.0 * y1 : 2.0 * x1 - k;
    return [
      for (var k = x0 - y1; k < x1 - y0; k++)
        (
          feld: Rect.fromLTRB(
            k == x0 - y1 ? rahmen.left : k * Iso.halfW,
            rahmen.top,
            // Ein Pixel Überlappung, damit zwischen den Streifen keine Fuge blitzt.
            k == x1 - y0 - 1 ? rahmen.right : (k + 1) * Iso.halfW + 1,
            rahmen.bottom,
          ),
          tiefe: math.min(vorn(k), vorn(k + 1)),
        ),
    ];
  }

  /// Steht jemand bei ([x], [y]) hinter dem Haus, sodass es ihn verdeckt?
  bool verdeckt(double x, double y) {
    const rand = 1.6;
    final nah = math.max(bau.x - x, bau.y - y), fern = math.min(bau.x + bau.b - x, bau.y + bau.l - y);
    return fern > 0.2 && nah > -0.5 && nah < hoehe * Iso.unitZ / (2 * Iso.halfH) && nah < fern + rand;
  }
}
