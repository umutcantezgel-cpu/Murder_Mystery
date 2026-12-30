import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show RoomDef, Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'kulisse_burg.dart' show burgstein;
import 'kulisse_hafen.dart' show Hafen;
import 'palette.dart';
import 'zug.dart';

const double kWallTall = 1.6;
const double kWallLow = 0.25;
const double kDoorTop = 1.22;

/// Bauweise einer Wandseite, abgeleitet aus Akte und Raum ([wandStil]).
enum WandStil { tapete, stein, kacheln, metall, wagen, neon, mauer, zelt, zeltAussen, hecke, glas, waggon, balg, putz, bord }

/// Material der Mauerkrone, also der Oberseite einer Wand ([kronenArt]).
enum KronenArt { ziegel, stein, zelt, dach, blech, glas }

/// Woraus die Oberseite der Wand [w] unter der Kulisse [kulisse] besteht. Eine
/// Wand behält ihr Material über ihre ganze Länge, darum zählt vor allem das Haus.
KronenArt kronenArt(WallInfo w, String kulisse) {
  if (w.glas) return KronenArt.glas;
  final stein = w.southStil == WandStil.stein || w.eastStil == WandStil.stein;
  if (w.southStil == WandStil.bord || w.eastStil == WandStil.bord) return KronenArt.blech;
  return switch (kulisse) {
    'burg' || 'burgsommer' || 'schloss' || 'hoehe' || 'keller' => KronenArt.stein,
    'wueste' => stein ? KronenArt.stein : KronenArt.zelt,
    'motel' => KronenArt.dach,
    'gleis' => KronenArt.blech,
    _ => w.hofmauer ? KronenArt.stein : KronenArt.ziegel,
  };
}

/// Schmuck an einer Wandseite. Nur Darstellung, nie ein Hinweis.
enum WandDekor { keins, bild, wandteppich, nische, wandlampe, regal, plakat, netz, uhr, schild, geweih, leuchter, schlitz, kranz, relief, efeu, ballons }

/// Bauweise der Wand zum Raum [r] unter der Kulisse [kulisse].
WandStil wandStil(RoomDef? r, String kulisse) {
  if (r == null) {
    return switch (kulisse) {
      'keller' => WandStil.stein,
      'gleis' => WandStil.waggon,
      'wueste' => WandStil.zeltAussen,
      'motel' || 'lagune' => WandStil.putz,
      _ => WandStil.mauer,
    };
  }
  if (kulisse == 'see' && r.id.startsWith('schiff')) return WandStil.bord;
  if (r.outdoor) {
    return switch (kulisse) { 'wueste' => WandStil.zeltAussen, 'motel' || 'lagune' => WandStil.putz, _ => WandStil.mauer };
  }
  if (r.floor == 'metal') return WandStil.metall;
  if (_glashaus.hasMatch(r.id)) return WandStil.glas;
  if (kulisse == 'gleis') return WandStil.wagen;
  if (r.floor == 'tiles' || r.floor == 'linoleum' || r.floor == 'schokolade') return WandStil.kacheln;
  if (kulisse == 'motel') return WandStil.neon;
  if (kulisse == 'wueste' && r.floor != 'stone') return WandStil.zelt;
  // Im Haus mit Garten sind nur Keller und Zellen gemauert; eine Halle mit Steinboden
  // ist tapeziert wie die anderen Zimmer.
  if (const {'garten', 'moor', 'kleingarten', 'tannenhoehe', 'freibad', 'lagune'}.contains(kulisse) && !_keller.hasMatch(r.id)) return WandStil.tapete;
  if (kulisse == 'keller' || kulisse == 'burg' || kulisse == 'burgsommer' || kulisse == 'schloss' || kulisse == 'hoehe' || r.floor == 'stone') return WandStil.stein;
  return WandStil.tapete;
}

final _glashaus = RegExp('gew(ae|ä)chshaus|glashaus|wintergarten|greenhouse|conservatory');
final _keller = RegExp('keller|cellar|gruft|crypt|gew(oe|ö)lbe|zelle|gefaengnis');

/// Eine Wandkachel (`#` oder `W`).
class WallInfo {
  final int x, y;
  final bool tall;
  final bool window;

  /// Sichtbare Seiten (kein Wand-Nachbar).
  final bool south, east;

  /// Seite schaut auf eine Bodenfläche (Fenster dort).
  final bool southFloor, eastFloor;

  /// Kein Wandnachbar: Hier endet die Mauerkrone mit einer hellen Kante.
  final bool southKante, eastKante;

  /// Bauweise und Schmuck der beiden Seiten.
  final WandStil southStil, eastStil;
  final WandDekor southDekor, eastDekor;

  /// Schnee auf der Mauerkrone und Raureif an den Außenseiten.
  final bool schnee;

  /// Stoßstelle zweier Eisenbahnwagen: Spalt mit Faltenbalg.
  final bool fuge;

  /// Geländer statt einer Wand: an einer offenen Plattform ([Zug.gelaender])
  /// oder am Kai ([Hafen.gelaender]).
  final int gelaender;

  /// Freistehende Mauer um einen Hof: Ihre niedrige Seite ist nicht
  /// aufgeschnitten, sondern hat eine Abdeckung.
  final bool hofmauer;

  /// Wimpel und Lichterkette unter der Decke (Festsaal).
  final bool girlande;

  /// Zinnen an der Außenkante der Burgmauer (Summe aus [zinneNord] und so weiter).
  final int zinnen;
  static const zinneNord = 1, zinneWest = 2, zinneSued = 4, zinneOst = 8;

  /// Wo die Wand weitergeht: Summe aus 1 (Norden), 2 (Westen), 4 (Süden) und
  /// 8 (Osten). Danach richten sich die Platten der Mauerkrone.
  final int nachbarn;

  const WallInfo({
    required this.x,
    required this.y,
    required this.tall,
    required this.window,
    required this.south,
    required this.east,
    required this.southFloor,
    required this.eastFloor,
    this.southKante = true,
    this.eastKante = true,
    this.southStil = WandStil.tapete,
    this.eastStil = WandStil.tapete,
    this.southDekor = WandDekor.keins,
    this.eastDekor = WandDekor.keins,
    this.schnee = false,
    this.fuge = false,
    this.gelaender = 0,
    this.hofmauer = false,
    this.girlande = false,
    this.zinnen = 0,
    this.nachbarn = 10,
  });

  /// Die Wand läuft entlang x; an Ecken zählt diese Richtung.
  bool get laengsX => nachbarn & 10 == 10 || nachbarn & 5 != 5 && nachbarn & 10 != 0;

  /// Ecke, Abzweig oder freies Ende: Dort liegt eine eigene Platte.
  bool get ecke => nachbarn != 5 && nachbarn != 10;

  WallInfo niedrig() => WallInfo(
        x: x,
        y: y,
        tall: false,
        window: window,
        south: south,
        east: east,
        southFloor: southFloor,
        eastFloor: eastFloor,
        southKante: southKante,
        eastKante: eastKante,
        southStil: southStil,
        eastStil: eastStil,
        fuge: fuge,
        gelaender: gelaender,
        hofmauer: hofmauer,
        nachbarn: nachbarn,
      );

  /// Versatz des Musters entlang der Wand (0 bis 3): Nachbarn passen aneinander.
  int get southLauf => x % 4;
  int get eastLauf => (3 - y % 4) % 4;

  /// Gleicher Schlüssel, gleiches Bild (für den gemeinsamen Bildbogen).
  String get bildSchluessel => [
        tall ? 'h' : 'n',
        if (gelaender != 0) 'g$gelaender',
        if (fuge) 'j',
        if (hofmauer) 'm',
        // Bestimmt das Material der Krone, auch wenn die Seite verdeckt ist.
        if (southStil == WandStil.stein || eastStil == WandStil.stein) 'st',
        if (glas) 'gl',
        if (girlande) 'l',
        if (zinnen != 0) 'z$zinnen',
        if (schnee) 'w${(x * 3 + y * 5) % 4}',
        ecke ? 'e$nachbarn' : laengsX ? 'x${x % 4}' : 'y${y % 4}',
        if (window) 'f${southFloor ? 1 : 0}${eastFloor ? 1 : 0}',
        if (south) 's$southLauf${southStil.name}${southDekor.name}${southKante ? 'k' : ''}',
        if (east) 'o$eastLauf${eastStil.name}${eastDekor.name}${eastKante ? 'k' : ''}',
      ].join('|');

  double get height => gelaender != 0 ? kGelaenderHoch : (tall ? kWallTall : kWallLow);
  bool get hasWindowFace => window && tall && !hecke && (southFloor || eastFloor);

  /// Fenster zum Innenraum: Auf der Scheibe sieht man das Wetter.
  bool get fensterInnen => hasWindowFace && !{WandStil.mauer, WandStil.putz}.contains(southFloor ? southStil : eastStil);

  /// Grenze zwischen zwei Gartenflächen: eine geschnittene Hecke statt Mauer.
  bool get hecke => southStil == WandStil.hecke || eastStil == WandStil.hecke;
  bool get glas => southStil == WandStil.glas || eastStil == WandStil.glas;
}

/// Eine Türkachel (`+` oder `L`).
class DoorInfo {
  final int x, y;

  /// Wandlinie verläuft entlang x (Tür verbindet Nord und Süd).
  final bool alongX;
  final bool tall;
  final bool locked;

  /// Bauweise der Seite zum Raum hin (Sturz).
  final WandStil stil;

  /// Schnee auf dem Sturz (Tür in einer verschneiten Hofmauer).
  final bool schnee;

  /// Tür an der Stoßstelle zweier Eisenbahnwagen.
  final bool fuge;

  /// Wimpel und Lichterkette laufen über den Sturz weiter.
  final bool girlande;

  /// Zinnen über dem Burgtor, siehe [WallInfo.zinnen].
  final int zinnen;

  /// Niedrige Pforte in einem Geländer am Kai statt einer Tür.
  final bool pforte;

  const DoorInfo({required this.x, required this.y, required this.alongX, required this.tall, required this.locked, this.stil = WandStil.tapete, this.schnee = false, this.fuge = false, this.girlande = false, this.zinnen = 0, this.pforte = false});
}

typedef _FaceAt = Offset Function(double u, double z);

class WallPainter {
  final ScenePalette pal;

  WallPainter(this.pal, {this.wetter = 'none', this.schnee = false, this.kulisse = ''});

  /// Umgebung des Hauses, bestimmt das Material der Mauerkronen.
  final String kulisse;

  final String wetter;

  /// Draußen liegt Schnee oder Eis.
  final bool schnee;
  late final ZugMaler _zug = ZugMaler(pal, schnee: schnee);

  static const _black = Color(0xFF000000);
  static const _white = Color(0xFFFFFFFF);

  /// Überstand der Seiten: verdeckt die Haarlinie zwischen zwei Kacheln.
  static const _ueber = 0.012;

  void paintWall(Canvas c, WallInfo w) {
    final h = w.height;
    final x = w.x.toDouble(), y = w.y.toDouble();
    if (w.gelaender != 0) return const {'hafen', 'see', 'altstadt', 'lagune'}.contains(kulisse) ? Hafen.maleGelaender(c, w.x, w.y, w.gelaender) : _zug.gelaender(c, w.x, w.y, w.gelaender);
    if (w.south) {
      _seite(c, Iso.toScreen(x, y + 1), const Offset(Iso.halfW, Iso.halfH), h, 0, w.southStil, w.southDekor, w.southLauf,
          fenster: w.window && w.southFloor, hoch: w.tall, fuge: w.fuge, hofmauer: w.hofmauer, girlande: w.girlande && w.southFloor);
    }
    if (w.east) {
      _seite(c, Iso.toScreen(x + 1, y + 1), const Offset(Iso.halfW, -Iso.halfH), h, 0.24, w.eastStil, w.eastDekor, w.eastLauf,
          fenster: w.window && w.eastFloor, hoch: w.tall, hofmauer: w.hofmauer, girlande: w.girlande && w.eastFloor);
    }
    _krone(c, w, x, y, h);
    if (w.schnee && w.tall) _schneehaube(c, w, x, y, h);
    if (w.zinnen != 0) _zinnenkranz(c, w.x, w.y, h, w.zinnen, w.tall ? 0.42 : 0.27);
    // Lichtkante an der Ecke zwischen beiden Seiten.
    if (w.south && w.east) {
      c.drawLine(
        Iso.toScreen(x + 1, y + 1, 0.02),
        Iso.toScreen(x + 1, y + 1, h),
        Paint()
          ..color = withAlpha(shade(pal.wand, 0.5), 0.35)
          ..strokeWidth = 1.1,
      );
    }
  }

  /// Brustwehr mit einer Zinne je Kachel an der Außenkante der Burgmauer.
  void _zinnenkranz(Canvas c, int wx, int wy, double h, int seiten, double hoch) {
    final pen = IsoPen(c, wx.toDouble(), wy.toDouble());
    final stein = burgstein(pal);
    const dick = 0.3, weiss = Color(0xFFDDE6F2);
    void block(double u0, double v0, double u1, double v1, double z0, double z1, int nr) {
      pen.box(u0, v0, u1, v1, z0, z1, stein, top: shade(stein, 0.16));
      pen.quader(u0, v0, u1, v1, z0, z1, stein, Rng(nr), lage: 0.13, stein: 0.26);
      if (schnee) pen.box(u0 - 0.015, v0 - 0.015, u1 + 0.02, v1 + 0.02, z1, z1 + 0.045, weiss, top: shade(weiss, 0.1), eastC: const Color(0xFF9FB0CC));
    }

    final nr = (wx % 4) * 7 + (wy % 4) * 3 + 11;
    final brust = h + hoch * 0.36, oben = h + hoch;
    for (final (seite, laengs, rand) in const [(WallInfo.zinneNord, true, 0.0), (WallInfo.zinneWest, false, 0.0), (WallInfo.zinneSued, true, 1 - dick), (WallInfo.zinneOst, false, 1 - dick)]) {
      if (seiten & seite == 0) continue;
      laengs ? block(0, rand, 1, rand + dick, h, brust, nr) : block(rand, 0, rand + dick, 1, h, brust, nr + 1);
      laengs ? block(0.22, rand, 0.78, rand + dick, brust, oben, nr + 2) : block(rand, 0.22, rand + dick, 0.78, brust, oben, nr + 3);
    }
  }

  /// Schnittfläche der Mauer: ruhig und dunkel, mit heller Kante zum Raum.
  void _krone(Canvas c, WallInfo w, double x, double y, double h) {
    if (w.hecke) return _heckenkrone(c, w, x, y, h);
    const e = 0.006;
    final o = Iso.toScreen(x - e, y - e, h), r = Iso.toScreen(x + 1 + e, y - e, h);
    final u = Iso.toScreen(x + 1 + e, y + 1 + e, h), l = Iso.toScreen(x - e, y + 1 + e, h);
    c.drawPath(Path()..addPolygon([o, r, u, l], true), Paint()..color = w.tall ? pal.schnitt : shade(pal.schnitt, 0.05));
    if (w.hofmauer && !w.tall) return _abdeckung(c, w, x, y, h);
    if (w.fuge) {
      ZugMaler.fugenkrone(c, x, y, h);
    } else {
      _kronenbelag(c, w, x, y, h);
    }
    final kante = Paint()
      ..color = withAlpha(pal.schnittKante, w.tall ? 0.95 : 0.7)
      ..strokeWidth = w.tall ? 1.5 : 1.1;
    final innen = Paint()
      ..color = withAlpha(pal.schnittKante, 0.2)
      ..strokeWidth = 0.8;
    if (w.south && w.southKante) {
      c.drawLine(l.translate(0, -0.4), u.translate(0, -0.4), kante);
      c.drawLine(Iso.toScreen(x - e, y + 0.88, h), Iso.toScreen(x + 1 + e, y + 0.88, h), innen);
    }
    if (w.east && w.eastKante) {
      c.drawLine(u.translate(0, -0.4), r.translate(0, -0.4), kante);
      c.drawLine(Iso.toScreen(x + 0.88, y - e, h), Iso.toScreen(x + 0.88, y + 1 + e, h), innen);
    }
    if (!w.tall && w.window) {
      final g = [Iso.toScreen(x + 0.2, y + 0.42, h), Iso.toScreen(x + 0.8, y + 0.42, h), Iso.toScreen(x + 0.8, y + 0.58, h), Iso.toScreen(x + 0.2, y + 0.58, h)];
      c.drawPath(Path()..addPolygon(g, true), Paint()..color = withAlpha(mix(pal.glass, _white, 0.3), 0.8));
    }
  }

  /// Belag der Mauerkrone nach [kronenArt]: gedämpft, damit die Räume daneben
  /// leuchten. Fugen liegen auf den Kachelgrenzen, so läuft das Muster durch.
  void _kronenbelag(Canvas c, WallInfo w, double x, double y, double h) {
    final laengs = w.laengsX;
    final nr = w.ecke ? 5 : (laengs ? w.x : w.y) % 4;
    // t läuft entlang der Wand, q quer dazu (1 liegt vorn).
    Offset p(double t, double q) => laengs ? Iso.toScreen(x + t, y + q, h) : Iso.toScreen(x + q, y + t, h);
    final grund = w.tall ? pal.schnitt : shade(pal.schnitt, 0.05);
    void feld(double t0, double q0, double t1, double q1, Color f) =>
        c.drawPath(Path()..addPolygon([p(t0, q0), p(t1, q0), p(t1, q1), p(t0, q1)], true), Paint()..color = f);
    void linie(double t0, double q0, double t1, double q1, Color f, double b) => c.drawLine(
          p(t0, q0),
          p(t1, q1),
          Paint()
            ..color = f
            ..strokeWidth = b,
        );
    final dunkel = withAlpha(shade(grund, -0.55), 0.85);
    switch (kronenArt(w, kulisse)) {
      case KronenArt.stein:
        final stein = mix(grund, _kuehl(mix(pal.wand, const Color(0xFF8D8378), 0.55)), 0.13);
        // Lange Deckplatten; ruhiger als der Steinboden daneben.
        final fugen = nr == 3 ? const [0.0, 0.46, 1.0] : const [0.0, 1.0];
        for (var i = 0; i + 1 < fugen.length; i++) {
          final a = fugen[i], b = fugen[i + 1], ton = shade(stein, (_streu(i + nr * 3, 21) - 0.5) * 0.26);
          feld(a, 0, b, 1, ton);
          // Abgelaufene Fläche und helle Kante nach vorn.
          feld(a + 0.05, 0.16, b - 0.04, 0.82, withAlpha(shade(ton, 0.2), 0.45));
          linie(a + 0.02, 0.9, b - 0.02, 0.9, withAlpha(shade(ton, 0.6), 0.55), 0.9);
          linie(a, 0, a, 1, dunkel, 1.2);
          for (var k = 0; k < 5; k++) {
            final t = a + 0.08 + (b - a - 0.16) * _streu(k + i * 5, nr + 31), q = 0.12 + 0.76 * _streu(k + i * 5, nr + 32);
            c.drawOval(Rect.fromCenter(center: p(t, q), width: 2.0 + 2.6 * _streu(k, 33), height: 1.1), Paint()..color = withAlpha(k.isEven ? shade(ton, -0.4) : shade(ton, 0.35), 0.45));
          }
        }
        // Schatten an der hinteren Kante hebt die Mauer vom Boden ab.
        feld(0, 0, 1, 0.09, withAlpha(shade(grund, -0.6), 0.7));
      case KronenArt.ziegel:
        // Schnitt durch die Mauer: Putz außen, zwei Reihen Ziegel dazwischen.
        final putz = mix(grund, pal.wand, 0.5), ziegel = mix(grund, const Color(0xFF9A5B46), 0.36);
        feld(0, 0, 1, 1, shade(grund, -0.25));
        for (final (q0, q1, versatz) in const [(0.13, 0.485, 0.0), (0.515, 0.87, 0.25)]) {
          for (var i = -1; i < 2; i++) {
            final a = i * 0.5 + versatz, b = a + 0.5;
            if (b <= 0 || a >= 1) continue;
            // Der Stein über der Kachelgrenze hat auf beiden Seiten denselben Ton.
            final wer = versatz == 0 ? nr * 2 + i : (nr * 2 + i + 8) % 8 + 20;
            feld(a <= 0 ? 0 : a + 0.022, q0, b >= 1 ? (versatz == 0 ? 0.978 : 1) : b - 0.022, q1, shade(ziegel, (_streu(wer, 51) - 0.5) * 0.3));
          }
        }
        feld(0, 0, 1, 0.1, putz);
        feld(0, 0.9, 1, 1, putz);
        if (w.ecke) {
          // An der Ecke läuft der Putz ringsum, wo die Wand endet.
          for (final (bit, quer, ende) in const [(1, false, 0.0), (4, false, 0.9), (2, true, 0.0), (8, true, 0.9)]) {
            if (w.nachbarn & bit != 0) continue;
            (quer == laengs) ? feld(ende, 0, ende + 0.1, 1, putz) : feld(0, ende, 1, ende + 0.1, putz);
          }
        }
        linie(0, 0.1, 1, 0.1, dunkel, 0.8);
        linie(0, 0.9, 1, 0.9, dunkel, 0.8);
      case KronenArt.zelt:
        // Zeltbahn über einer Stange: Falten, Naht und Ösen mit Schnur.
        final tuch = mix(grund, const Color(0xFFC2A878), 0.3);
        feld(0, 0, 1, 0.5, shade(tuch, -0.16));
        feld(0, 0.5, 1, 1, shade(tuch, 0.1));
        // Von der Stange fällt das Tuch zu beiden Seiten ab.
        for (final (q, hell) in const [(0.0, -0.35), (1.0, 0.24)]) {
          c.drawPath(
            Path()..addPolygon([p(0, 0.5), p(1, 0.5), p(1, q), p(0, q)], true),
            Paint()..shader = Gradient.linear(p(0.5, 0.5), p(0.5 + (0.5 - q) * 0.6, q), [withAlpha(shade(tuch, hell), 0), withAlpha(shade(tuch, hell), 0.6)]),
          );
        }
        linie(0, 0.5, 1, 0.5, withAlpha(shade(tuch, -0.5), 0.8), 2.6);
        linie(0, 0.47, 1, 0.47, withAlpha(shade(tuch, 0.5), 0.6), 0.9);
        linie(0, 0.02, 0, 0.98, withAlpha(shade(tuch, -0.45), 0.7), 0.9);
        linie(0.03, 0.02, 0.03, 0.98, withAlpha(shade(tuch, 0.4), 0.4), 0.7);
        for (var i = 0; i < 4; i++) {
          final m = p((i + 0.5) / 4, 0.84);
          c.drawOval(Rect.fromCenter(center: m, width: 2.6, height: 1.6), Paint()..color = withAlpha(shade(pal.schnittKante, 0.2), 0.75));
          c.drawOval(Rect.fromCenter(center: m, width: 1.2, height: 0.8), Paint()..color = shade(grund, -0.5));
        }
      case KronenArt.dach:
        // Flachdach mit Kies und einer Abdeckung aus Blech.
        final blech = mix(grund, pal.wand, 0.34);
        for (var i = 0; i < 26; i++) {
          final m = p(_streu(i, nr + 71), 0.2 + 0.6 * _streu(i, nr + 72));
          c.drawOval(Rect.fromCenter(center: m, width: 1.8, height: 1.1), Paint()..color = withAlpha(shade(grund, i % 3 == 0 ? 0.45 : i % 3 == 1 ? 0.2 : -0.4), 0.55));
        }
        feld(0, 0, 1, 0.15, blech);
        feld(0, 0.85, 1, 1, shade(blech, 0.1));
        if (w.ecke) {
          for (final (bit, quer, ende) in const [(1, false, 0.0), (4, false, 0.85), (2, true, 0.0), (8, true, 0.85)]) {
            if (w.nachbarn & bit != 0) continue;
            (quer == laengs) ? feld(ende, 0, ende + 0.15, 1, blech) : feld(0, ende, 1, ende + 0.15, blech);
          }
        }
        linie(0, 0.155, 1, 0.155, dunkel, 0.9);
        linie(0, 0.845, 1, 0.845, dunkel, 0.9);
        for (final (q0, q1) in const [(0.0, 0.15), (0.85, 1.0)]) {
          linie(0, q0, 0, q1, dunkel, 0.9);
          linie(0.03, q0, 0.03, q1, withAlpha(shade(blech, 0.5), 0.5), 0.7);
        }
      case KronenArt.blech:
        // Dachblech mit Falzen und Nieten.
        final blech = mix(grund, const Color(0xFF6C7078), 0.2);
        feld(0, 0, 1, 1, blech);
        feld(0, 0.3, 1, 0.62, withAlpha(shade(blech, 0.3), 0.45));
        for (final t in const [0.0, 0.5]) {
          linie(t, 0, t, 1, dunkel, 1.3);
          linie(t + 0.025, 0.02, t + 0.025, 0.98, withAlpha(shade(blech, 0.5), 0.5), 0.7);
        }
        for (var i = 0; i < 8; i++) {
          for (final q in const [0.12, 0.86]) {
            final m = p((i + 0.5) / 8, q);
            c.drawCircle(m, 0.8, Paint()..color = shade(grund, -0.4));
            c.drawCircle(m.translate(-0.2, -0.25), 0.5, Paint()..color = withAlpha(shade(blech, 0.6), 0.8));
          }
        }
      case KronenArt.glas:
        // Weißer Holm mit einer Nut.
        final holm = mix(grund, const Color(0xFFDDE3DC), 0.42);
        feld(0, 0, 1, 1, shade(holm, -0.12));
        feld(0, 0.16, 1, 0.84, holm);
        linie(0, 0.5, 1, 0.5, withAlpha(shade(holm, -0.5), 0.7), 1.4);
        linie(0, 0, 0, 1, withAlpha(shade(holm, -0.5), 0.6), 0.9);
        linie(0, 0.18, 1, 0.18, withAlpha(shade(holm, 0.5), 0.6), 0.8);
    }
  }

  /// Abdeckplatten auf der niedrigen Mauer um einen Hof, im Winter verschneit.
  void _abdeckung(Canvas c, WallInfo w, double x, double y, double h) {
    final putz = {w.southStil, w.eastStil}.contains(WandStil.putz);
    final stein = putz ? mix(const Color(0xFFE9E2E6), pal.wand, 0.12) : _kuehl(mix(pal.wand, const Color(0xFF8D8378), 0.55));
    const e = 0.006;
    Offset p(double u, double v) => Iso.toScreen(x + u, y + v, h);
    void feld(double u0, double v0, double u1, double v1, Color f) => c.drawPath(Path()..addPolygon([p(u0, v0), p(u1, v0), p(u1, v1), p(u0, v1)], true), Paint()..color = f);
    feld(-e, -e, 1 + e, 1 + e, shade(stein, 0.04));
    final fuge = Paint()
      ..color = withAlpha(shade(stein, -0.5), 0.6)
      ..strokeWidth = 0.9;
    if (w.south) c.drawLine(p(0, 0), p(0, 1), fuge);
    if (w.east && !w.south) c.drawLine(p(0, 1), p(1, 1), fuge);
    if (schnee) {
      feld(w.south ? -e : 0.14, w.south ? 0.14 : -e, w.south ? 1 + e : 0.9, w.south ? 0.9 : 1 + e, const Color(0xFFDDE6F2));
    }
    final licht = Paint()
      ..color = withAlpha(shade(stein, 0.45), 0.9)
      ..strokeWidth = 1.2;
    if (w.south) c.drawLine(p(-e, 1), p(1 + e, 1), licht);
    if (w.east) c.drawLine(p(1, 1 + e), p(1, -e), licht);
  }

  /// Schnee auf der Mauerkrone: eine weiche Decke, die über die Kante zum Hof
  /// hängt. An den Kachelgrenzen gleich dick, damit die Decke durchläuft.
  void _schneehaube(Canvas c, WallInfo w, double x, double y, double h) {
    const weiss = Color(0xFFDDE6F2), schatten = Color(0xFF8FA3C2);
    final nr = (w.x * 3 + w.y * 5) % 4;
    final sued = w.south && w.southKante && w.southStil == WandStil.mauer;
    final ost = w.east && w.eastKante && w.eastStil == WandStil.mauer;
    const e = 0.01, hinten = 0.34;
    Offset p(double u, double v) => Iso.toScreen(x + u, y + v, h + 0.02);
    // Decke auf der Krone: vorn hell, nach hinten verweht. Die Farbe hängt nur
    // vom Abstand zur Kante ab, darum sieht man keine Kachelfugen.
    void decke(List<Offset> f, Offset von, Offset bis) => c.drawPath(
          Path()..addPolygon(f, true),
          Paint()..shader = Gradient.linear(von, bis, [withAlpha(schatten, 0), withAlpha(mix(weiss, schatten, 0.35), 0.8), withAlpha(weiss, 0.95)], const [0, 0.3, 1]),
        );
    // Quer zur Kante zeigt der Verlauf im Bild senkrecht zu ihr.
    Offset lot(Offset a, Offset b, Offset q) {
      final d = b - a;
      return a + d * (((q - a).dx * d.dx + (q - a).dy * d.dy) / d.distanceSquared);
    }

    if (sued || !ost) {
      final v0 = sued ? hinten - 0.2 : 0.55;
      final von = p(0.5, v0);
      decke([p(-e, v0), p(1 + e, v0), p(1 + e, 1 + e), p(-e, 1 + e)], von, von + (von - lot(p(0, 1), p(1, 1), von)) * -1);
    }
    if (ost) {
      const u0 = hinten - 0.2;
      final von = p(u0, 0.5);
      decke([p(u0, -e), p(1 + e, -e), p(1 + e, 1 + e), p(u0, 1 + e)], von, von + (von - lot(p(1, 0), p(1, 1), von)) * -1);
    }
    for (var i = 0; i < 4; i++) {
      final quer = 0.5 + 0.4 * _streu(i + 5, nr), laengs = 0.1 + 0.8 * _streu(i, nr);
      final m = ost && !sued ? p(quer, laengs) : p(laengs, quer);
      c.drawOval(Rect.fromCenter(center: m, width: 6 + 7 * _streu(i + 9, nr), height: 2.6), Paint()..color = withAlpha(_white, 0.28));
    }
    // Überhang: Wellen, am Rand der Kachel immer gleich tief.
    void hang(Offset fuss, Offset laengs, double dunkel) => _ebene(c, fuss, laengs, () {
          final rand = Path()..moveTo(-_ueber, h + 0.03);
          rand.lineTo(-_ueber, h - 0.05);
          const n = 3;
          for (var i = 0; i < n; i++) {
            final tief = 0.05 + 0.13 * _streu(i + 2, nr * 3 + 1);
            rand.quadraticBezierTo((i + 0.5) / n, h - 0.05 - tief, i == n - 1 ? 1 + _ueber : (i + 1) / n, h - 0.05);
          }
          rand
            ..lineTo(1 + _ueber, h + 0.03)
            ..close();
          c.drawPath(rand.shift(const Offset(0.01, -0.025)), Paint()..color = withAlpha(_black, 0.25));
          c.drawPath(rand, Paint()..shader = Gradient.linear(Offset(0, h + 0.03), Offset(0, h - 0.12), [shade(weiss, 0.3 - dunkel), shade(schatten, 0.1 - dunkel)]));
        });
    if (sued) hang(Iso.toScreen(x, y + 1), const Offset(Iso.halfW, Iso.halfH), 0);
    if (ost) hang(Iso.toScreen(x + 1, y + 1), const Offset(Iso.halfW, -Iso.halfH), 0.18);
  }

  /// Spiegelbild der Wandseite im nassen Boden davor: dieselbe Zeichnung, nach
  /// unten geklappt und zum Betrachter hin verblassend.
  void spiegelbild(Canvas c, WallInfo w, {required bool sued}) =>
      _spiegelseite(c, w.x, w.y, sued: sued, stil: sued ? w.southStil : w.eastStil, lauf: sued ? w.southLauf : w.eastLauf, fenster: w.window);

  /// Spiegelbild einer Tür: ihre Wand mit dunkler Öffnung.
  void spiegelbildTuer(Canvas c, DoorInfo d) => _spiegelseite(c, d.x, d.y, sued: d.alongX, stil: d.stil, lauf: d.alongX ? d.x % 4 : (3 - d.y % 4) % 4, tuer: true);

  void _spiegelseite(Canvas c, int wx, int wy, {required bool sued, required WandStil stil, required int lauf, bool fenster = false, bool tuer = false}) {
    final x = wx.toDouble(), y = wy.toDouble();
    final fuss = sued ? Iso.toScreen(x, y + 1) : Iso.toScreen(x + 1, y + 1);
    final laengs = sued ? const Offset(Iso.halfW, Iso.halfH) : const Offset(Iso.halfW, -Iso.halfH);
    c.saveLayer(Iso.tileBounds(wx, wy, 0, 4).expandToInclude(Iso.tileBounds(wx + 2, wy + 2, 0, 4)), Paint());
    _spiegel = true;
    _seite(c, fuss, laengs, kWallTall, sued ? 0 : 0.24, stil, WandDekor.keins, lauf, fenster: fenster, hoch: true);
    _ebene(c, fuss, laengs, () {
      if (tuer) c.drawRect(_r(0.12, 0.88, 0, 1.3), Paint()..color = withAlpha(shade(pal.background, -0.2), 0.75));
      c.drawRect(
        _r(-0.1, 1.1, -0.1, kWallTall + 0.1),
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = Gradient.linear(const Offset(0, 0), const Offset(0, kWallTall), [withAlpha(_black, 0.5), withAlpha(_black, 0.3), withAlpha(_black, 0)], const [0, 0.5, 0.97]),
      );
    });
    _spiegel = false;
    c.restore();
  }

  bool _spiegel = false;

  /// Zeichnet in der Ebene einer Wandseite: (u, z), z nach oben.
  void _ebene(Canvas c, Offset fuss, Offset laengs, void Function() draw) {
    c.save();
    c.transform(Float64List.fromList([laengs.dx, laengs.dy, 0, 0, 0, _spiegel ? Iso.unitZ : -Iso.unitZ, 0, 0, 0, 0, 1, 0, fuss.dx, fuss.dy, 0, 1]));
    draw();
    c.restore();
  }

  void _seite(Canvas c, Offset fuss, Offset laengs, double h, double dunkel, WandStil stil, WandDekor dekor, int lauf,
      {required bool fenster, required bool hoch, double ab = 0, bool fuge = false, bool hofmauer = false, bool girlande = false}) {
    Color d(Color col) => shade(col, -dunkel);
    _ebene(c, fuss, laengs, () {
      c.save();
      c.clipRect(Rect.fromLTRB(-_ueber, ab, 1 + _ueber, h));
      if (stil == WandStil.hecke) {
        _hecke(c, d, lauf, h, ab);
        c.restore();
        return;
      }
      if (stil == WandStil.waggon || (stil == WandStil.balg && !hoch)) {
        stil == WandStil.balg ? ZugMaler.balg(c, h, d) : ZugMaler.aussenhaut(c, h, d, fuge: fuge, lauf: lauf, schnitt: hoch ? pal.schnitt : null);
        c.restore();
        return;
      }
      if (!hoch && hofmauer) {
        final f = stil == WandStil.putz ? mix(const Color(0xFFE3A6B4), pal.wand, 0.22) : mix(pal.wand, const Color(0xFF7D6A5C), 0.3);
        _flaeche(c, 0, h, d(f), d(shade(f, -0.35)));
        c.restore();
        return;
      }
      if (!hoch) {
        _flaeche(c, 0, h, d(shade(pal.wand, -0.12)), d(shade(pal.wand, -0.5)));
        _band(c, h - 0.05, h, d(shade(pal.wand, 0.08)));
        c.restore();
        return;
      }
      switch (stil) {
        case WandStil.tapete:
          _tapete(c, d, lauf);
        case WandStil.stein:
          _stein(c, d, lauf);
        case WandStil.kacheln:
          _kacheln(c, d, lauf);
        case WandStil.metall:
          _metall(c, d, lauf);
        case WandStil.wagen:
          _wagen(c, d, lauf);
        case WandStil.neon:
          _neon(c, d, lauf);
        case WandStil.mauer:
          _mauer(c, d, lauf);
        case WandStil.putz:
          kulisse == 'lagune' ? _stuck(c, d, lauf) : _putz(c, d, lauf);
        case WandStil.zelt || WandStil.zeltAussen:
          _zelt(c, d, lauf);
        case WandStil.bord:
          _bord(c, d, lauf);
        case WandStil.glas:
          _glas(c, d, lauf);
        case WandStil.balg:
          ZugMaler.balg(c, h, d);
        case WandStil.hecke || WandStil.waggon:
          break;
      }
      // Umgebungsschatten am Boden und unter der Decke.
      _flaeche(c, 0, 0.3, withAlpha(_black, 0), withAlpha(_black, 0.38));
      _flaeche(c, 1.28, h, withAlpha(_black, stil == WandStil.mauer ? 0.12 : 0.26), withAlpha(_black, 0));
      if (fenster && stil != WandStil.glas) {
        switch (stil) {
          case WandStil.wagen:
            _wagenfenster(c, d, lauf);
          case WandStil.putz:
            kulisse == 'lagune' ? _masswerk(c, d) : _motelfenster(c, d);
          case WandStil.bord:
            _bullauge(c, d);
          default:
            _fenster(c, d, draussen: stil == WandStil.mauer || stil == WandStil.zeltAussen, vorhang: stil == WandStil.tapete || stil == WandStil.neon);
        }
      } else {
        _dekor(c, d, dekor, lauf);
      }
      if (girlande) _wimpelkette(c, d, lauf);
      c.restore();
    });
  }

  // --- Flächenhelfer in der Wandebene ----------------------------------------

  Rect _r(double u0, double u1, double z0, double z1) => Rect.fromLTRB(u0, z0, u1, z1);

  /// Waagerechtes Band über die ganze Kachel, Verlauf von oben nach unten.
  void _flaeche(Canvas c, double z0, double z1, Color oben, Color unten) => c.drawRect(
        _r(-_ueber, 1 + _ueber, z0, z1),
        Paint()..shader = Gradient.linear(Offset(0, z1), Offset(0, z0), [oben, unten]),
      );

  void _band(Canvas c, double z0, double z1, Color col) => c.drawRect(_r(-_ueber, 1 + _ueber, z0, z1), Paint()..color = col);

  /// Profilleiste: Licht oben, Schatten unten.
  void _leiste(Canvas c, double z0, double z1, Color col) {
    _band(c, z0 - 0.045, z0, withAlpha(_black, 0.28));
    _flaeche(c, z0, z1, shade(col, 0.16), shade(col, -0.22));
    _band(c, z1 - 0.014, z1, shade(col, 0.42));
  }

  /// Aufgesetztes Feld mit Licht- und Schattenkante.
  void _feld(Canvas c, Rect r, Color col, {double tiefe = 0.02, bool vertieft = false}) {
    final hell = Paint()
      ..color = withAlpha(shade(col, 0.42), 0.65)
      ..strokeWidth = tiefe;
    final dunkel = Paint()
      ..color = withAlpha(shade(col, -0.6), 0.7)
      ..strokeWidth = tiefe;
    c.drawRect(r, Paint()..shader = Gradient.linear(r.bottomLeft, r.topRight, [shade(col, vertieft ? -0.12 : 0.08), shade(col, vertieft ? 0.02 : -0.1)]));
    // In der Wandebene ist „unten“ im Rect oben im Bild (z nach oben).
    c.drawLine(r.bottomLeft, r.bottomRight, vertieft ? dunkel : hell);
    c.drawLine(r.topLeft, r.bottomLeft, vertieft ? dunkel : hell);
    c.drawLine(r.topLeft, r.topRight, vertieft ? hell : dunkel);
    c.drawLine(r.topRight, r.bottomRight, vertieft ? hell : dunkel);
  }

  // --- Bauweisen -------------------------------------------------------------

  Color get _taefel => mix(pal.wood, pal.wand, 0.3);

  /// Herrenhaus: Holztäfelung unten, gemusterte Tapete, Stuckleiste mit Gold.
  void _tapete(Canvas c, Color Function(Color) d, int lauf) {
    final w = d(pal.wand);
    _flaeche(c, 0.5, kWallTall, shade(w, 0.1), shade(w, -0.08));
    final streifen = Paint()..color = withAlpha(shade(w, 0.5), 0.07);
    c.drawRect(_r(0, 0.25, 0.5, 1.5), streifen);
    c.drawRect(_r(0.5, 0.75, 0.5, 1.5), streifen);
    // Damastmuster, halb versetzt.
    final muster = Paint()..color = withAlpha(mix(shade(w, 0.35), d(pal.trim), 0.45), 0.34);
    for (final (u, z0) in const [(0.125, 0.74), (0.375, 0.9), (0.625, 0.74), (0.875, 0.9)]) {
      for (var z = z0; z < 1.44; z += 0.32) {
        _ornament(c, u, z, muster);
      }
    }
    final holz = d(_taefel);
    _flaeche(c, 0, 0.54, shade(holz, 0.04), shade(holz, -0.2));
    _feld(c, _r(0.07, 0.43, 0.15, 0.44), holz);
    _feld(c, _r(0.57, 0.93, 0.15, 0.44), holz);
    _feld(c, _r(0.13, 0.37, 0.2, 0.39), shade(holz, 0.05), tiefe: 0.012, vertieft: true);
    _feld(c, _r(0.63, 0.87, 0.2, 0.39), shade(holz, 0.05), tiefe: 0.012, vertieft: true);
    _leiste(c, 0.52, 0.58, shade(holz, 0.1));
    _leiste(c, 0, 0.09, shade(holz, -0.12));
    _leiste(c, 1.47, kWallTall, shade(holz, 0.02));
    _band(c, 1.45, 1.47, withAlpha(d(shade(pal.trim, 0.2)), 0.9));
  }

  void _ornament(Canvas c, double u, double z, Paint p) {
    final pfad = Path()
      ..moveTo(u, z + 0.1)
      ..quadraticBezierTo(u + 0.075, z + 0.03, u + 0.02, z - 0.015)
      ..quadraticBezierTo(u + 0.05, z - 0.06, u, z - 0.09)
      ..quadraticBezierTo(u - 0.05, z - 0.06, u - 0.02, z - 0.015)
      ..quadraticBezierTo(u - 0.075, z + 0.03, u, z + 0.1)
      ..close();
    c.drawPath(pfad, p);
    c.drawCircle(Offset(u, z + 0.135), 0.014, p);
  }

  static double _streu(int a, int b) {
    var n = (a * 374761393 + b * 668265263 + 974634777) & 0x7fffffff;
    n = ((n ^ (n >> 13)) * 1274126) & 0x7fffffff;
    return ((n ^ (n >> 9)) & 0xffff) / 0xffff;
  }

  /// Mauerwerk in Lagen; Steine laufen über Kachelgrenzen, das Muster wiederholt
  /// sich alle vier Kacheln.
  void _lagen(Canvas c, Color stein, Color fuge, int lauf, {required double von, required double bis, required double hoehe, required int jeKachel, double fugenBreite = 0.018, double streuung = 0.2}) {
    _band(c, von, bis, fuge);
    final breite = 1 / jeKachel;
    final gesamt = 4 * jeKachel;
    var lage = 0;
    for (var z = von; z < bis - 0.02; z += hoehe) {
      final versatz = lage.isEven ? 0.0 : 0.5;
      final oben = math.min(z + hoehe, bis);
      for (var i = -1; i <= jeKachel; i++) {
        final nr = (lauf * jeKachel + i + gesamt) % gesamt;
        // Fugen leicht verschoben, damit die Mauer nicht wie ein Raster wirkt.
        final j0 = (_streu(nr, lage) - 0.5) * breite * 0.34;
        final j1 = (_streu((nr + 1) % gesamt, lage) - 0.5) * breite * 0.34;
        final u0 = (i + versatz) * breite + j0, u1 = (i + 1 + versatz) * breite + j1;
        if (u1 < -_ueber || u0 > 1 + _ueber) continue;
        final r = Rect.fromLTRB(u0 + fugenBreite, z + fugenBreite, u1 - fugenBreite, oben - fugenBreite);
        final ton = _streu(nr * 7 + 3, lage * 5 + 1);
        final farbe = shade(stein, (ton - 0.5) * streuung * 2);
        final rr = RRect.fromRectAndRadius(r, Radius.circular(math.min(0.035, hoehe * 0.2)));
        c.drawRRect(rr, Paint()..shader = Gradient.linear(Offset(0, r.bottom), Offset(0, r.top), [shade(farbe, 0.1), shade(farbe, -0.12)]));
        final licht = Paint()
          ..color = withAlpha(shade(farbe, 0.45), 0.45)
          ..strokeWidth = 0.014;
        c.drawLine(Offset(r.left + 0.02, r.bottom - 0.008), Offset(r.right - 0.02, r.bottom - 0.008), licht);
        c.drawLine(Offset(r.left + 0.008, r.top + 0.02), Offset(r.left + 0.008, r.bottom - 0.02), licht);
        // Narben und Flecken.
        if (ton > 0.72) {
          c.drawCircle(Offset(r.left + r.width * 0.3, r.top + r.height * 0.45), 0.014, Paint()..color = withAlpha(_black, 0.2));
          c.drawCircle(Offset(r.left + r.width * 0.62, r.top + r.height * 0.6), 0.009, Paint()..color = withAlpha(_black, 0.2));
        } else if (ton < 0.12) {
          c.drawLine(Offset(r.left + r.width * 0.4, r.bottom), Offset(r.left + r.width * 0.52, r.top + r.height * 0.35), Paint()
            ..color = withAlpha(_black, 0.3)
            ..strokeWidth = 0.01);
        }
      }
      lage++;
    }
  }

  Color get _naturstein => mix(pal.wand, const Color(0xFF8B8073), 0.55);

  /// Gewölbe und Burg: Quadermauer mit Sockel und Gesims.
  void _stein(Canvas c, Color Function(Color) d, int lauf) {
    final s = d(_naturstein);
    _lagen(c, s, shade(s, -0.52), lauf, von: 0.24, bis: 1.48, hoehe: 0.2067, jeKachel: 2);
    _lagen(c, shade(s, -0.1), shade(s, -0.58), lauf + 1, von: 0, bis: 0.24, hoehe: 0.24, jeKachel: 1, streuung: 0.12);
    _leiste(c, 0.235, 0.265, shade(s, 0.04));
    _leiste(c, 1.47, kWallTall, shade(s, 0.06));
    // Alle vier Kacheln ein Wandpfeiler, je zur Hälfte auf zwei Nachbarn.
    if (lauf == 0) _pfeiler(c, d, 0);
    if (lauf == 3) _pfeiler(c, d, 1);
  }

  /// Wandpfeiler um [m]: Fuß, Schaft aus Quadern und ausladendes Kapitell.
  void _pfeiler(Canvas c, Color Function(Color) d, double m) {
    final s = d(mix(_naturstein, const Color(0xFFB79F7C), 0.4));
    void block(double halb, double z0, double z1, double ton) {
      final f = shade(s, ton);
      c.drawRect(_r(m - halb, m + halb, z0, z1), Paint()..shader = Gradient.linear(Offset(m - halb, 0), Offset(m + halb, 0), [shade(f, 0.2), shade(f, 0.04), shade(f, -0.3)], const [0, 0.45, 1]));
      c.drawRect(_r(m - halb, m + halb, z1 - 0.014, z1), Paint()..color = withAlpha(shade(f, 0.5), 0.5));
      c.drawRect(_r(m - halb, m + halb, z0, z0 + 0.012), Paint()..color = withAlpha(_black, 0.35));
    }

    c.drawRect(_r(m - 0.11, m + 0.2, 0, 1.5), Paint()..color = withAlpha(_black, 0.3));
    for (var i = 0; i < 4; i++) {
      block(0.12, 0.26 + i * 0.25, 0.51 + i * 0.25, 0.07 * (_streu(i, 3) - 0.5));
    }
    block(0.17, 0, 0.2, -0.06);
    block(0.145, 0.2, 0.27, 0.04);
    block(0.145, 1.24, 1.3, 0.02);
    block(0.17, 1.3, 1.38, 0.06);
    block(0.2, 1.38, 1.5, 0.1);
  }

  /// Küche und Bad: glänzende Kacheln bis Brusthöhe, darüber Putz.
  void _kacheln(Canvas c, Color Function(Color) d, int lauf) {
    final putz = d(mix(pal.wand, const Color(0xFFB9AE9A), 0.42));
    _flaeche(c, 0.9, kWallTall, shade(putz, 0.08), shade(putz, -0.05));
    final kachel = d(mix(const Color(0xFFD8D4C6), pal.wand, 0.2));
    _band(c, 0, 0.98, shade(kachel, -0.42));
    const n = 4;
    for (var j = 0; j < 4; j++) {
      for (var i = 0; i < n; i++) {
        final ton = _streu(lauf * n + i, j + 40);
        final r = _r(i / n + 0.012, (i + 1) / n - 0.012, 0.1 + j * 0.21 + 0.01, 0.1 + (j + 1) * 0.21 - 0.01);
        final f = shade(kachel, (ton - 0.5) * 0.14);
        c.drawRect(r, Paint()..shader = Gradient.linear(r.bottomLeft, r.topRight, [shade(f, 0.2), shade(f, -0.1)]));
        c.drawLine(Offset(r.left + 0.03, r.bottom - 0.035), Offset(r.left + 0.11, r.bottom - 0.035), Paint()
          ..color = withAlpha(_white, 0.35)
          ..strokeWidth = 0.014);
      }
    }
    _leiste(c, 0.94, 1.0, d(mix(pal.trim, pal.wand, 0.3)));
    _leiste(c, 0, 0.1, shade(kachel, -0.45));
    _leiste(c, 1.49, kWallTall, shade(putz, -0.12));
  }

  /// Gepäckwagen und Technik: genietete Bleche mit Rippen.
  void _metall(Canvas c, Color Function(Color) d, int lauf) {
    final b = d(mix(const Color(0xFF6A737D), pal.wand, 0.35));
    _flaeche(c, 0, kWallTall, shade(b, 0.12), shade(b, -0.2));
    for (final (z0, z1) in const [(0.12, 0.72), (0.8, 1.44)]) {
      _feld(c, _r(0.04, 0.96, z0, z1), b, tiefe: 0.018);
      for (var i = 0; i < 3; i++) {
        final u = 0.24 + i * 0.26;
        c.drawRect(_r(u - 0.018, u, z0 + 0.06, z1 - 0.06), Paint()..color = withAlpha(shade(b, 0.4), 0.35));
        c.drawRect(_r(u, u + 0.018, z0 + 0.06, z1 - 0.06), Paint()..color = withAlpha(_black, 0.25));
      }
      for (final u in const [0.09, 0.91]) {
        for (final z in [z0 + 0.05, (z0 + z1) / 2, z1 - 0.05]) {
          c.drawCircle(Offset(u, z), 0.017, Paint()..color = shade(b, -0.35));
          c.drawCircle(Offset(u - 0.004, z + 0.005), 0.011, Paint()..color = shade(b, 0.4));
        }
      }
    }
    _leiste(c, 0, 0.09, shade(b, -0.3));
    _leiste(c, 1.49, kWallTall, shade(b, -0.1));
  }

  /// Luxuszug: lackiertes Holz mit Einlagen, Stoffbespannung und Messingstange.
  void _wagen(Canvas c, Color Function(Color) d, int lauf) {
    final lack = d(mix(const Color(0xFF7A4526), pal.wood, 0.35));
    final stoff = d(pal.wand);
    _flaeche(c, 0.6, kWallTall, shade(stoff, 0.14), shade(stoff, -0.06));
    final naht = Paint()..color = withAlpha(shade(stoff, 0.4), 0.13);
    for (var i = 0; i < 8; i++) {
      c.drawRect(_r(i / 8, i / 8 + 0.028, 0.6, 1.4), naht);
    }
    _flaeche(c, 0, 0.64, shade(lack, 0.1), shade(lack, -0.25));
    final messing = d(const Color(0xFFD9B45A));
    for (final u in const [0.05, 0.55]) {
      final r = _r(u, u + 0.4, 0.15, 0.53);
      _feld(c, r, shade(lack, 0.06), tiefe: 0.014);
      c.drawRRect(
        RRect.fromRectAndRadius(r.deflate(0.045), const Radius.circular(0.05)),
        Paint()
          ..color = withAlpha(messing, 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.012,
      );
      // Wurzelholz in der Mitte.
      c.drawOval(Rect.fromCenter(center: r.center, width: 0.17, height: 0.12), Paint()..color = withAlpha(shade(lack, 0.3), 0.6));
      c.drawOval(Rect.fromCenter(center: r.center, width: 0.09, height: 0.06), Paint()..color = withAlpha(shade(lack, -0.3), 0.5));
    }
    _leiste(c, 0.6, 0.66, lack);
    _band(c, 0.655, 0.67, messing);
    _leiste(c, 0, 0.09, shade(lack, -0.3));
    _leiste(c, 1.4, kWallTall, shade(lack, 0.02));
    // Messingstange unter der Decke.
    _band(c, 1.33, 1.355, withAlpha(_black, 0.3));
    _flaeche(c, 1.35, 1.38, shade(messing, 0.45), shade(messing, -0.3));
  }

  /// Motel: Putz mit zwei Leuchtstreifen und gepolstertem Sockel.
  void _neon(Canvas c, Color Function(Color) d, int lauf) {
    final w = d(pal.wand);
    _flaeche(c, 0, kWallTall, shade(w, 0.12), shade(w, -0.12));
    // Geometrische Tapete der Achtziger: Dreiecke und Bögen, sehr leise.
    final p = Paint()..color = withAlpha(d(pal.accent), 0.13);
    final q = Paint()..color = withAlpha(d(pal.trim), 0.12);
    for (var i = 0; i < 2; i++) {
      final u = 0.25 + i * 0.5, z = (lauf + i).isEven ? 1.12 : 0.98;
      c.drawPath(Path()..addPolygon([Offset(u - 0.08, z - 0.05), Offset(u + 0.08, z - 0.05), Offset(u, z + 0.09)], true), (lauf + i).isEven ? p : q);
    }
    for (final (z, col) in [(0.66, pal.accent), (0.73, pal.trim)]) {
      _band(c, z - 0.03, z + 0.045, withAlpha(d(col), 0.16));
      _band(c, z, z + 0.022, withAlpha(d(shade(col, 0.2)), 0.92));
    }
    final polster = d(mix(pal.wall, pal.accent, 0.16));
    _flaeche(c, 0, 0.56, shade(polster, 0.16), shade(polster, -0.2));
    for (var i = 0; i < 4; i++) {
      final r = _r(i / 4 + 0.008, (i + 1) / 4 - 0.008, 0.1, 0.54);
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(0.05)),
        Paint()..shader = Gradient.linear(r.centerLeft, r.centerRight, [shade(polster, -0.12), shade(polster, 0.2), shade(polster, -0.2)], const [0, 0.4, 1]),
      );
    }
    _leiste(c, 0.54, 0.58, d(mix(pal.metal, pal.wand, 0.2)));
    _leiste(c, 0, 0.08, shade(polster, -0.4));
    _leiste(c, 1.5, kWallTall, shade(w, -0.1));
  }

  /// Fassade: Ziegel mit Sockel und Traufe.
  void _mauer(Canvas c, Color Function(Color) d, int lauf) {
    final z = d(mix(pal.wand, const Color(0xFF7D6A5C), 0.3));
    _lagen(c, z, shade(z, -0.4), lauf, von: 0.2, bis: 1.5, hoehe: 0.13, jeKachel: 3, fugenBreite: 0.01, streuung: 0.16);
    _lagen(c, shade(_kuehl(z), -0.05), shade(z, -0.55), lauf, von: 0, bis: 0.2, hoehe: 0.2, jeKachel: 1, streuung: 0.1);
    _leiste(c, 0.19, 0.225, shade(z, 0.1));
    _leiste(c, 1.49, kWallTall, shade(z, 0.05));
  }

  static const _laub = Color(0xFF35562F);

  /// Motel an der Landstraße: heller Rauputz über einem Sockel in Türkis,
  /// oben ein weißes Gesims mit einer Leuchtröhre.
  void _putz(Canvas c, Color Function(Color) d, int lauf) {
    final putz = d(mix(const Color(0xFFE3A6B4), pal.wand, 0.22));
    final sockel = d(mix(const Color(0xFF2FA3A6), pal.wand, 0.15));
    final gesims = d(const Color(0xFFE9E2E6));
    _flaeche(c, 0.3, 1.42, shade(putz, 0.08), shade(putz, -0.1));
    // Rauputz: kurze, helle und dunkle Striche.
    for (var i = 0; i < 26; i++) {
      final u = _streu(i, lauf * 7 + 1), z = 0.38 + 0.98 * _streu(i + 40, lauf * 5 + 2);
      c.drawRect(_r(u, math.min(1, u + 0.05), z, z + 0.012), Paint()..color = withAlpha(i.isEven ? shade(putz, 0.35) : shade(putz, -0.35), 0.35));
    }
    _flaeche(c, 0, 0.32, shade(sockel, 0.06), shade(sockel, -0.25));
    if (lauf.isEven) c.drawRect(_r(0, 0.014, 0, 0.32), Paint()..color = withAlpha(_black, 0.25));
    _leiste(c, 0.3, 0.335, gesims);
    _leiste(c, 1.44, kWallTall, shade(gesims, -0.06));
    // Leuchtröhre mit Hof auf dem Putz.
    final neon = pal.accent;
    _flaeche(c, 1.16, 1.4, withAlpha(neon, 0.5), withAlpha(neon, 0));
    _band(c, 1.385, 1.43, withAlpha(_black, 0.4));
    _band(c, 1.392, 1.422, shade(neon, 0.25));
    _band(c, 1.402, 1.412, mix(neon, _white, 0.8));
  }

  /// Venezianischer Palast: alter Putz in Rosa über einem Sockel aus hellem Stein,
  /// am Wasser schaut der Backstein heraus.
  void _stuck(Canvas c, Color Function(Color) d, int lauf) {
    final putz = d(mix(const Color(0xFFDB9A8C), pal.wand, 0.2)), stein = d(const Color(0xFFD9CFBC)), ziegel = d(const Color(0xFFA2614C));
    _flaeche(c, 0.3, 1.42, shade(putz, 0.1), shade(putz, -0.12));
    // Wo der Putz fehlt, liegen drei, vier Steine frei.
    for (var i = 0; i < 3; i++) {
      if (_streu(i + 3, lauf * 11 + 4) > 0.14) continue;
      final u = 0.06 + 0.62 * _streu(i, lauf * 7 + 1), z = 0.36 + 0.5 * _streu(i + 9, lauf * 5 + 2);
      c.drawOval(Rect.fromLTWH(u - 0.05, z - 0.04, 0.36, 0.25), Paint()..color = shade(putz, -0.13));
      for (var r = 0; r < 3; r++) {
        for (var k = 0; k < 2; k++) {
          c.drawRect(Rect.fromLTWH(u + k * 0.13 + (r.isOdd ? 0.04 : 0), z + r * 0.06, 0.115, 0.048), Paint()..color = shade(ziegel, (_streu(r * 2 + k, lauf + i) - 0.5) * 0.3));
        }
      }
    }
    for (var i = 0; i < 9; i++) {
      final u = _streu(i + 20, lauf * 3 + 1), z = 0.4 + 0.9 * _streu(i + 50, lauf * 5 + 3);
      c.drawOval(Rect.fromCenter(center: Offset(u, z), width: 0.22, height: 0.1), Paint()..color = withAlpha(shade(putz, i.isEven ? 0.3 : -0.25), 0.22));
    }
    _flaeche(c, 0, 0.32, shade(stein, 0.02), shade(stein, -0.34));
    c.drawRect(_r(0, 0.014, 0, 0.32), Paint()..color = withAlpha(_black, 0.24));
    _band(c, 0.155, 0.168, withAlpha(_black, 0.2));
    _leiste(c, 0.3, 0.345, stein);
    _leiste(c, 1.42, kWallTall, stein);
    // Zahnschnitt unter dem Gesims.
    for (var i = 0; i < 6; i++) {
      final u = (i + 0.2) / 6;
      c
        ..drawRect(_r(u, u + 0.09, 1.335, 1.4), Paint()..color = shade(stein, -0.12))
        ..drawRect(_r(u + 0.09, u + 0.11, 1.335, 1.4), Paint()..color = withAlpha(_black, 0.3));
    }
  }

  /// Zwei Spitzbögen mit Vierpass darüber, dahinter Kerzenlicht.
  void _masswerk(Canvas c, Color Function(Color) d) {
    final stein = d(const Color(0xFFE2D9C7));
    Path bogen(double m, double b, double z0, double z1) => Path()
      ..moveTo(m - b, z0)
      ..lineTo(m - b, z0 + (z1 - z0) * 0.6)
      ..cubicTo(m - b, z0 + (z1 - z0) * 0.8, m - b * 0.2, z0 + (z1 - z0) * 0.8, m, z1)
      ..cubicTo(m + b * 0.2, z0 + (z1 - z0) * 0.8, m + b, z0 + (z1 - z0) * 0.8, m + b, z0 + (z1 - z0) * 0.6)
      ..lineTo(m + b, z0)
      ..close();
    c
      ..drawRect(_r(0.05, 0.99, 0.44, 0.5), Paint()..color = withAlpha(_black, 0.34))
      ..drawRect(_r(0.06, 0.94, 0.48, 1.3), Paint()..color = shade(stein, -0.06));
    final licht = Paint()..shader = Gradient.linear(const Offset(0, 1.3), const Offset(0, 0.5), [d(mix(pal.light, const Color(0xFFFFE8B8), 0.6)), d(const Color(0xFFE39A4E))]);
    for (final m in const [0.29, 0.71]) {
      final f = bogen(m, 0.155, 0.54, 1.12);
      c
        ..drawPath(f, Paint()..color = shade(stein, -0.42)..style = PaintingStyle.stroke..strokeWidth = 0.05)
        ..drawPath(f, licht)
        ..drawLine(Offset(m, 0.54), Offset(m, 1.0), Paint()..color = shade(stein, -0.3)..strokeWidth = 0.018)
        ..drawLine(Offset(m - 0.155, 0.76), Offset(m + 0.155, 0.76), Paint()..color = shade(stein, -0.3)..strokeWidth = 0.018);
    }
    for (final (u, r) in const [(0.5, 0.05), (0.1, 0.028), (0.9, 0.028)]) {
      for (final (x, y) in const [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
        c.drawCircle(Offset(u + x * r * 0.8, 1.19 + y * r * 0.8), r * 0.72, licht);
      }
    }
    _feld(c, _r(0.02, 0.98, 0.44, 0.5), stein, tiefe: 0.014);
  }

  /// Aufbau eines Schiffs: weiße Bretter, unten ein blauer Streifen, darüber
  /// eine Scheuerleiste aus Holz.
  void _bord(Canvas c, Color Function(Color) d, int lauf) {
    final weiss = d(const Color(0xFFEDE8DB)), blau = d(const Color(0xFF26506B)), holz = d(const Color(0xFF9A6B3F));
    _flaeche(c, 0.3, 1.46, shade(weiss, 0.04), shade(weiss, -0.12));
    for (var z = 0.36; z < 1.42; z += 0.118) {
      _band(c, z, z + 0.012, withAlpha(_black, 0.16));
      _band(c, z + 0.012, z + 0.02, withAlpha(_white, 0.35));
    }
    if (lauf % 3 == 0) c.drawRect(_r(0, 0.012, 0.36, 1.42), Paint()..color = withAlpha(_black, 0.14));
    _flaeche(c, 0, 0.32, shade(blau, 0.08), shade(blau, -0.25));
    _band(c, 0.225, 0.245, withAlpha(d(const Color(0xFFEFEADC)), 0.8));
    _leiste(c, 0.3, 0.355, holz);
    _leiste(c, 1.44, kWallTall, holz);
  }

  /// Bullauge mit Messingring und Schrauben, dahinter Lampenlicht.
  void _bullauge(Canvas c, Color Function(Color) d) {
    const m = Offset(0.5, 0.86), r = 0.25;
    final messing = d(const Color(0xFFC9A24B));
    c
      ..drawCircle(m.translate(0.02, -0.025), r + 0.055, Paint()..color = withAlpha(_black, 0.35))
      ..drawCircle(m, r + 0.05, Paint()..shader = Gradient.linear(const Offset(0, 1.16), const Offset(0, 0.56), [shade(messing, 0.35), shade(messing, -0.35)]))
      ..drawCircle(m, r, Paint()..color = d(const Color(0xFF2B2118)))
      ..drawCircle(m, r - 0.02, Paint()..shader = Gradient.radial(m.translate(0, 0.04), r, [d(mix(pal.light, _white, 0.35)), d(const Color(0xFFD9853F))]))
      ..drawPath(Path()..addPolygon([m.translate(-0.17, 0.02), m.translate(-0.02, 0.17), m.translate(0.05, 0.13), m.translate(-0.13, -0.06)], true), Paint()..color = withAlpha(_white, 0.28));
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + 0.5;
      c.drawCircle(m + Offset(math.cos(a), math.sin(a)) * (r + 0.026), 0.013, Paint()..color = shade(messing, -0.45));
    }
  }

  /// Breites Motelfenster mit Aluminiumrahmen, dahinter Lampenlicht und eine
  /// halb geöffnete Jalousie.
  void _motelfenster(Canvas c, Color Function(Color) d) {
    const u0 = 0.06, u1 = 0.94, z0 = 0.52, z1 = 1.22;
    final alu = d(const Color(0xFFD8DEE2));
    c.drawRect(_r(u0 - 0.04, u1 + 0.05, z0 - 0.07, z1 + 0.03), Paint()..color = withAlpha(_black, 0.3));
    _feld(c, _r(u0 - 0.035, u1 + 0.035, z0 - 0.035, z1 + 0.035), alu, tiefe: 0.016);
    c.drawRect(
      _r(u0, u1, z0, z1),
      Paint()..shader = Gradient.linear(const Offset(0, z1), const Offset(0, z0), [d(mix(pal.light, const Color(0xFFFFE3B0), 0.6)), d(const Color(0xFFE08A5A))]),
    );
    final lamelle = Paint()..color = withAlpha(d(const Color(0xFF6B4A52)), 0.75);
    for (var z = 0.86; z < z1; z += 0.052) {
      c.drawRect(_r(u0, u1, z, z + 0.017), lamelle);
    }
    c.drawRect(_r(u0, u1, 0.84, 0.866), Paint()..color = alu);
    for (final u in const [0.2, 0.8]) {
      c.drawRect(_r(u, u + 0.012, 0.86, z1), lamelle);
    }
    // Vorhangschals links und rechts, in der Mitte ein Steg.
    for (final (a, b) in const [(u0, u0 + 0.1), (u1 - 0.1, u1)]) {
      c.drawRect(_r(a, b, z0, z1), Paint()..color = withAlpha(d(pal.fabric), 0.75));
    }
    c.drawRect(_r(0.485, 0.515, z0, z1), Paint()..color = alu);
    _leiste(c, z0 - 0.08, z0 - 0.035, shade(alu, -0.05));
  }

  /// Wagenfenster: eine große Scheibe mit runden Ecken im Messingrahmen,
  /// draußen verschneite Tannen, davor geraffte Vorhänge.
  void _wagenfenster(Canvas c, Color Function(Color) d, int lauf) {
    const u0 = 0.1, u1 = 0.9, z0 = 0.72, z1 = 1.3;
    final messing = d(const Color(0xFFD9B45A));
    final lack = d(mix(const Color(0xFF7A4526), pal.wood, 0.35));
    RRect form(double w) => RRect.fromRectAndRadius(_r(u0 - w, u1 + w, z0 - w, z1 + w), Radius.circular(0.07 + w));
    c.drawRRect(form(0.075), Paint()..color = withAlpha(_black, 0.3));
    c.drawRRect(form(0.06), Paint()..color = shade(lack, 0.08));
    c.drawRRect(form(0.024), Paint()..color = messing);
    c.drawRRect(form(0.01), Paint()..color = shade(messing, -0.45));
    c.save();
    c.clipRRect(form(0));
    c.drawRect(_r(u0, u1, z0, z1), Paint()..shader = Gradient.linear(const Offset(0, z1), const Offset(0, z0), const [Color(0xFF223A66), Color(0xFF6D8CBD)]));
    // Berghang und Tannen als Schattenrisse.
    c.drawPath(
      Path()
        ..moveTo(0, 0.9)
        ..quadraticBezierTo(0.3 + lauf * 0.1, 1.08, 0.62, 0.95)
        ..quadraticBezierTo(0.85, 0.88, 1, 0.97)
        ..lineTo(1, 0.6)
        ..lineTo(0, 0.6)
        ..close(),
      Paint()..color = const Color(0xFF9DB3D3),
    );
    for (var i = 0; i < 4; i++) {
      final u = 0.14 + i * 0.22 + 0.1 * _streu(i, lauf + 3), h = 0.2 + 0.16 * _streu(i + 5, lauf + 3);
      const fuss = z0 - 0.02;
      for (var k = 0; k < 3; k++) {
        final z = fuss + h * k * 0.27, b = 0.075 * (1 - k * 0.24);
        c.drawPath(Path()..addPolygon([Offset(u - b, z), Offset(u + b, z), Offset(u, z + h * 0.48)], true), Paint()..color = const Color(0xFF1B2B45));
        c.drawPath(Path()..addPolygon([Offset(u - b * 0.5, z + h * 0.2), Offset(u + b * 0.25, z + h * 0.26), Offset(u, z + h * 0.48)], true), Paint()..color = const Color(0xFFC9D8EC));
      }
    }
    c.drawRect(_r(u0, u1, z0 - 0.02, z0 + 0.05), Paint()..color = const Color(0xFFDCE6F4));
    final spiegel = Paint()..color = withAlpha(_white, 0.12);
    c.drawPath(Path()..addPolygon(const [Offset(0.2, z1), Offset(0.36, z1), Offset(0.14, 0.8), Offset(0.1, 0.8), Offset(0.1, 1.0)], true), spiegel);
    c.restore();
    // Geraffte Vorhänge.
    final stoff = d(mix(pal.fabric, const Color(0xFF8C2A30), 0.5));
    for (final links in [true, false]) {
      final a = links ? 0.05 : 0.95, s = links ? 1.0 : -1.0;
      final schal = Path()
        ..moveTo(a, 1.35)
        ..lineTo(a + s * 0.25, 1.35)
        ..quadraticBezierTo(a + s * 0.23, 1.08, a + s * 0.08, 0.98)
        ..quadraticBezierTo(a + s * 0.14, 0.86, a + s * 0.12, 0.7)
        ..lineTo(a, 0.7)
        ..close();
      c.drawPath(schal, Paint()..shader = Gradient.linear(Offset(a, 0), Offset(a + s * 0.25, 0), [shade(stoff, 0.14), shade(stoff, -0.14), shade(stoff, 0.2)], const [0, 0.5, 1]));
      c.drawRect(Rect.fromLTRB(math.min(a, a + s * 0.1), 0.965, math.max(a, a + s * 0.1), 0.995), Paint()..color = messing);
    }
  }

  void _blatt(Canvas c, Offset o, double w, double g, Color f) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(w);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: g, height: g * 0.55), Paint()..color = f);
    c.restore();
  }

  /// Geschnittene Hecke: dichtes Laub, unten Schatten und Stämmchen. Die
  /// Blätter zählen über die Kachelgrenzen weiter, das Muster läuft durch.
  void _hecke(Canvas c, Color Function(Color) d, int lauf, double h, double ab) {
    final g = d(mix(_laub, pal.fog, 0.12));
    _flaeche(c, ab, h, shade(g, 0.04), shade(g, -0.55));
    if (ab == 0 && h > 1) {
      final stamm = Paint()
        ..color = withAlpha(d(const Color(0xFF3A2B1E)), 0.8)
        ..strokeWidth = 0.03;
      for (final u in const [0.18, 0.5, 0.82]) {
        c.drawLine(Offset(u, 0), Offset(u + 0.03, 0.16), stamm);
      }
    }
    const n = 84;
    for (var lage = 0; lage < 2; lage++) {
      for (var i = -8; i < n + 8; i++) {
        final nr = (lauf * n + i + 4 * n) % (4 * n);
        final u = (i + 0.5) / n + (_streu(nr, 11 + lage) - 0.5) * 0.12, t = _streu(nr, 23 + lage);
        final z = 0.05 + t * (h - 0.05);
        if (z < ab - 0.05) continue;
        final hell = (z / h - 0.62) * 0.55 + (_streu(nr, 31 + lage) - 0.5) * 0.55;
        _blatt(c, Offset(u, z), _streu(nr, 41 + lage) * math.pi, 0.075 + 0.05 * _streu(nr, 51 + lage), withAlpha(shade(g, hell), 0.9));
      }
    }
    // Weiche Buckel, damit die Fläche nicht wie ein Brett steht.
    for (var i = -1; i <= 3; i++) {
      final nr = (lauf * 3 + i + 12) % 12;
      final m = Offset((i + 0.5) / 3 + (_streu(nr, 61) - 0.5) * 0.12, h * (0.35 + 0.45 * _streu(nr, 63)));
      weicherFleck(c, m, 0.24, 0.3, 0, _white, 0.075);
      weicherFleck(c, m.translate(0.14, -0.26), 0.2, 0.24, 0, _black, 0.2);
    }
  }

  void _heckenkrone(Canvas c, WallInfo w, double x, double y, double h) {
    final g = mix(_laub, pal.fog, 0.12);
    const e = 0.008;
    Offset p(double u, double v, [double dz = 0]) => Iso.toScreen(x + u, y + v, h + dz);
    c.drawPath(Path()..addPolygon([p(-e, -e), p(1 + e, -e), p(1 + e, 1 + e), p(-e, 1 + e)], true), Paint()..color = shade(g, 0.12));
    final nr = (w.x * 3 + w.y * 5) % 4;
    for (var i = 0; i < 90; i++) {
      final u = 0.03 + 0.94 * _streu(i, nr * 7 + 1), v = 0.03 + 0.94 * _streu(i, nr * 7 + 2);
      _blatt(c, p(u, v), _streu(i, 3) * math.pi, 2.6 + 1.6 * _streu(i, 4), withAlpha(shade(g, 0.16 + (_streu(i, 5) - 0.45) * 0.6), 0.9));
    }
    // Triebe über den Schnittkanten.
    for (var i = 0; i < 12; i++) {
      final a = (i + 0.5) / 12, dz = 0.03 * _streu(i, nr + 9);
      if (w.south && w.southKante) _blatt(c, p(a, 1, dz), _streu(i, 6) * math.pi, 3, shade(g, 0.18 + 0.3 * _streu(i, 7)));
      if (w.east && w.eastKante) _blatt(c, p(1, a, dz), _streu(i, 8) * math.pi, 3, shade(g, 0.05 + 0.3 * _streu(i, 9)));
    }
  }

  /// Gewächshaus: weißes Sprossenwerk auf niedrigem Sockel, beschlagene Scheiben.
  void _glas(Canvas c, Color Function(Color) d, int lauf) {
    final sockel = d(mix(const Color(0xFF9A6A52), pal.wand, 0.25));
    final rahmen = d(const Color(0xFFDDE3DC));
    _lagen(c, sockel, shade(sockel, -0.45), lauf, von: 0, bis: 0.34, hoehe: 0.113, jeKachel: 3, fugenBreite: 0.01, streuung: 0.14);
    _flaeche(c, 0.34, kWallTall, d(const Color(0xFF5E8791)), d(const Color(0xFF2C4B4A)));
    // Dahinter schemenhaft Grün, davor Beschlag und Spiegelung.
    for (var i = -1; i < 5; i++) {
      final nr = (lauf * 4 + i + 16) % 16;
      weicherFleck(c, Offset((i + 0.5) / 4, 0.42 + 0.3 * _streu(nr, 71)), 0.2, 0.26, 0, d(const Color(0xFF3F7A48)), 0.5);
    }
    _flaeche(c, 0.34, 0.75, withAlpha(_white, 0), withAlpha(d(const Color(0xFFD8EAE6)), 0.3));
    final glanz = Paint()..color = withAlpha(_white, 0.13);
    for (final (u, b) in const [(0.08, 0.13), (0.27, 0.05), (0.58, 0.16)]) {
      c.drawPath(Path()..addPolygon([Offset(u, 0.4), Offset(u + b, 0.4), Offset(u + b + 0.16, 1.5), Offset(u + 0.16, 1.5)], true), glanz);
    }
    for (final z in const [0.34, 0.9, 1.44]) {
      _band(c, z - 0.03, z, withAlpha(_black, 0.28));
      _band(c, z, z + 0.045, rahmen);
      _band(c, z + 0.033, z + 0.045, shade(rahmen, 0.4));
    }
    for (final u in const [0.0, 0.5, 1.0]) {
      final b = u == 0.5 ? 0.018 : 0.032;
      c.drawRect(_r(u + b, u + b + 0.02, 0.38, kWallTall), Paint()..color = withAlpha(_black, 0.22));
      c.drawRect(_r(u - b, u + b, 0.34, kWallTall), Paint()..shader = Gradient.linear(Offset(u - b, 0), Offset(u + b, 0), [shade(rahmen, 0.25), shade(rahmen, -0.2)]));
    }
    _leiste(c, 1.52, kWallTall, rahmen);
  }

  /// Zelt im Wüstenlager: Leinwandbahnen an Holzstangen, unten im Sand.
  void _zelt(Canvas c, Color Function(Color) d, int lauf) {
    final tuch = d(mix(const Color(0xFFCDB68C), pal.wand, 0.34));
    _flaeche(c, 0, kWallTall, shade(tuch, 0.1), shade(tuch, -0.16));
    // Bahnen: weiche Falten, je Bahn etwas anders gespannt.
    for (var i = 0; i < 4; i++) {
      final u = i / 4, k = 0.05 + 0.1 * _streu(lauf * 4 + i, 5);
      c.drawRect(
        _r(u, u + 0.25, 0.06, 1.44),
        Paint()
          ..shader = Gradient.linear(
            Offset(u, 0),
            Offset(u + 0.25, 0),
            [withAlpha(_black, k), withAlpha(_white, k * 0.9), withAlpha(_black, k * 0.3), withAlpha(_black, k * 1.3)],
            const [0, 0.35, 0.75, 1],
          ),
      );
    }
    final naht = Paint()
      ..color = withAlpha(shade(tuch, -0.5), 0.55)
      ..strokeWidth = 0.01;
    c.drawLine(const Offset(0.5, 0.06), const Offset(0.5, 1.44), naht);
    for (var z = 0.12; z < 1.42; z += 0.075) {
      c.drawLine(Offset(0.485, z), Offset(0.515, z + 0.02), naht);
    }
    // Durchhängende Kante unter der Dachstange, dazu Schnüre.
    final kante = Path()..moveTo(-_ueber, 1.52);
    for (var i = 0; i < 2; i++) {
      kante.quadraticBezierTo(i * 0.5 + 0.25, 1.28, (i + 1) * 0.5, 1.46);
    }
    kante
      ..lineTo(1 + _ueber, 1.6)
      ..lineTo(-_ueber, 1.6)
      ..close();
    c.drawPath(kante.shift(const Offset(0, -0.03)), Paint()..color = withAlpha(_black, 0.25));
    c.drawPath(kante, Paint()..color = shade(tuch, 0.14));
    c.drawPath(
      kante,
      Paint()
        ..color = withAlpha(d(mix(pal.trim, const Color(0xFF8A3B24), 0.4)), 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.022,
    );
    // Stange an jeder Kachelgrenze, oben quer.
    final holz = d(pal.wood);
    for (final u in const [0.0, 1.0]) {
      c.drawRect(_r(u - 0.05, u + 0.05, 0, kWallTall), Paint()..color = withAlpha(_black, 0.2));
      final r = _r(u - 0.03, u + 0.03, 0, kWallTall);
      c.drawRect(r, Paint()..shader = Gradient.linear(r.centerLeft, r.centerRight, [shade(holz, 0.05), shade(holz, 0.34), shade(holz, -0.3)], const [0, 0.35, 1]));
      for (final z in const [0.4, 1.3]) {
        c.drawRect(_r(u - 0.036, u + 0.036, z, z + 0.05), Paint()..color = shade(tuch, 0.25));
      }
    }
    _leiste(c, 1.5, kWallTall, holz);
    // Unten liegt Sand auf dem Saum.
    final sand = Path()..moveTo(-_ueber, 0);
    for (var i = 0; i <= 6; i++) {
      sand.lineTo(i / 6, 0.05 + 0.05 * _streu((lauf * 6 + i) % 24, 9));
    }
    sand
      ..lineTo(1 + _ueber, 0)
      ..close();
    c.drawPath(sand, Paint()..color = d(mix(const Color(0xFFB9935E), pal.wand, 0.25)));
  }

  Color _kuehl(Color c) => mix(c, const Color(0xFF7C7F86), 0.4);

  // --- Fenster ---------------------------------------------------------------

  void _fenster(Canvas c, Color Function(Color) d, {required bool draussen, required bool vorhang}) {
    const u0 = 0.2, u1 = 0.8, z0 = 0.6, z1 = 1.36;
    final rahmen = d(mix(pal.wood, pal.trim, 0.3));
    c.drawRect(_r(u0 - 0.075, u1 + 0.075, z0 - 0.07, z1 + 0.075), Paint()..color = withAlpha(_black, 0.35));
    _feld(c, _r(u0 - 0.055, u1 + 0.055, z0 - 0.05, z1 + 0.055), rahmen, tiefe: 0.018);
    final glas = _r(u0, u1, z0, z1);
    final farben = draussen
        ? [d(mix(pal.light, _white, 0.25)), d(mix(pal.light, const Color(0xFFB0641E), 0.45))]
        : [mix(pal.glass, const Color(0xFF8FB0DC), 0.55), mix(pal.glass, const Color(0xFF1B2A44), 0.5)];
    c.drawRect(glas, Paint()..shader = Gradient.linear(const Offset(0, z1), const Offset(0, z0), farben));
    // Spiegelung quer über die Scheibe.
    final spiegel = Paint()..color = withAlpha(_white, draussen ? 0.16 : 0.13);
    c.drawPath(Path()..addPolygon(const [Offset(0.24, 1.33), Offset(0.38, 1.33), Offset(0.24, 0.92)], true), spiegel);
    c.drawPath(Path()..addPolygon(const [Offset(0.43, 1.33), Offset(0.47, 1.33), Offset(0.24, 0.72), Offset(0.24, 0.82)], true), spiegel);
    final sprosse = Paint()
      ..color = shade(rahmen, 0.12)
      ..strokeWidth = 0.032;
    final schatten = Paint()
      ..color = withAlpha(_black, 0.35)
      ..strokeWidth = 0.014;
    c.drawLine(const Offset(0.5, z0), const Offset(0.5, z1), sprosse);
    c.drawLine(const Offset(0.52, z0), const Offset(0.52, z1), schatten);
    for (final z in const [0.86, 1.12]) {
      c.drawLine(Offset(u0, z), Offset(u1, z), sprosse);
      c.drawLine(Offset(u0, z - 0.02), Offset(u1, z - 0.02), schatten);
    }
    if (draussen) {
      _leiste(c, z0 - 0.1, z0 - 0.05, shade(rahmen, 0.05));
      return;
    }
    // Fensterbank.
    c.drawRect(_r(u0 - 0.1, u1 + 0.1, z0 - 0.115, z0 - 0.05), Paint()..shader = Gradient.linear(const Offset(0, z0 - 0.05), const Offset(0, z0 - 0.115), [shade(rahmen, 0.35), shade(rahmen, -0.2)]));
    if (!vorhang) return;
    final stoff = d(pal.fabric);
    for (final links in [true, false]) {
      final a = links ? 0.05 : 0.95, s = links ? 1.0 : -1.0;
      final schal = Path()
        ..moveTo(a, 1.45)
        ..lineTo(a + s * 0.27, 1.45)
        ..quadraticBezierTo(a + s * 0.26, 1.05, a + s * 0.1, 0.92)
        ..quadraticBezierTo(a + s * 0.17, 0.74, a + s * 0.15, 0.5)
        ..lineTo(a, 0.5)
        ..close();
      c.drawPath(schal, Paint()..shader = Gradient.linear(Offset(a, 0), Offset(a + s * 0.27, 0), [shade(stoff, 0.12), shade(stoff, -0.12), shade(stoff, 0.2)], const [0, 0.5, 1]));
      final falte = Paint()
        ..color = withAlpha(_black, 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012;
      for (final k in const [0.06, 0.12, 0.19]) {
        c.drawPath(
          Path()
            ..moveTo(a + s * k, 1.45)
            ..quadraticBezierTo(a + s * k * 0.98, 1.1, a + s * k * 0.45, 0.93)
            ..quadraticBezierTo(a + s * k * 0.7, 0.75, a + s * k * 0.62, 0.5),
          falte,
        );
      }
      c.drawRect(Rect.fromLTRB(math.min(a, a + s * 0.12), 0.9, math.max(a, a + s * 0.12), 0.935), Paint()..color = d(shade(pal.trim, 0.15)));
    }
    c.drawRect(_r(0.0, 1.0, 1.43, 1.465), Paint()..shader = Gradient.linear(const Offset(0, 1.465), const Offset(0, 1.43), [d(shade(pal.trim, 0.4)), d(shade(pal.trim, -0.3))]));
  }

  // --- Wandschmuck -------------------------------------------------------------

  void _dekor(Canvas c, Color Function(Color) d, WandDekor dekor, int lauf) {
    switch (dekor) {
      case WandDekor.keins:
        return;
      case WandDekor.bild:
        _gemaelde(c, d, lauf);
      case WandDekor.plakat:
        _plakat(c, d, lauf);
      case WandDekor.wandteppich:
        _wandteppich(c, d, lauf);
      case WandDekor.nische:
        _nische(c, d);
      case WandDekor.wandlampe:
        _wandlampe(c, d);
      case WandDekor.regal:
        _regal(c, d, lauf);
      case WandDekor.netz:
        _gepaecknetz(c, d);
      case WandDekor.uhr:
        _wanduhr(c, d);
      case WandDekor.schild:
        _wappenschild(c, d, lauf);
      case WandDekor.geweih:
        _geweih(c, d);
      case WandDekor.leuchter:
        _eisenleuchter(c, d);
      case WandDekor.schlitz:
        _lichtschlitz(c, d);
      case WandDekor.kranz:
        _tannenkranz(c, d);
      case WandDekor.relief:
        _relief(c, d, lauf);
      case WandDekor.efeu:
        _efeu(c, d, lauf);
      case WandDekor.ballons:
        _ballons(c, d, lauf);
    }
  }

  /// Traube aus Luftballons für das Fest, mit gekräuselten Bändern.
  void _ballons(Canvas c, Color Function(Color) d, int lauf) {
    const farben = [Color(0xFFC4473F), Color(0xFFE3B24A), Color(0xFF3F8F88), Color(0xFF7A62AE), Color(0xFFE9DCC2)];
    const knoten = Offset(0.5, 0.74);
    const orte = [(0.31, 1.13, 0.125), (0.69, 1.12, 0.125), (0.5, 1.21, 0.13), (0.4, 0.98, 0.115), (0.61, 0.97, 0.115)];
    final faden = Paint()
      ..color = d(const Color(0xFFD8CDB8))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.009;
    for (final (u, z, r) in orte) {
      c.drawLine(Offset(u, z - r * 1.2), knoten, faden);
    }
    for (final (i, s) in const [(0, -1.0), (1, 1.0)]) {
      final band = Path()..moveTo(knoten.dx, knoten.dy);
      for (var k = 1; k <= 3; k++) {
        band.quadraticBezierTo(0.5 + s * (k.isOdd ? 0.12 : -0.01), 0.74 - k * 0.09 + 0.05, 0.5 + s * 0.05, 0.74 - k * 0.09);
      }
      c.drawPath(band, Paint()
        ..color = d(farben[(lauf + i * 2) % farben.length])
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.022);
    }
    for (final (i, (u, z, r)) in orte.indexed) {
      final f = d(farben[(lauf + i) % farben.length]);
      Rect oval(double du, double dz) => Rect.fromCenter(center: Offset(u + du, z + dz), width: r * 2, height: r * 2.35);
      c.drawOval(oval(0.03, -0.035), Paint()..color = withAlpha(_black, 0.28));
      c.drawPath(Path()..addPolygon([Offset(u - 0.022, z - r * 1.27), Offset(u + 0.022, z - r * 1.27), Offset(u, z - r * 1.1)], true), Paint()..color = shade(f, -0.25));
      c.drawOval(oval(0, 0), Paint()..shader = Gradient.radial(Offset(u - r * 0.35, z + r * 0.5), r * 1.9, [shade(f, 0.3), f, shade(f, -0.38)], const [0, 0.45, 1]));
      c.drawOval(Rect.fromCenter(center: Offset(u - r * 0.38, z + r * 0.55), width: r * 0.42, height: r * 0.62), Paint()..color = withAlpha(_white, 0.5));
    }
    c.drawCircle(knoten, 0.03, Paint()..color = d(const Color(0xFFD9B45A)));
  }

  /// Bunte Papierwimpel und kleine Birnen an einer Schnur, ein Bogen je
  /// Kachel, an den Rändern gleich hoch.
  void _wimpelkette(Canvas c, Color Function(Color) d, int lauf) {
    const farben = [Color(0xFFB8453F), Color(0xFFE0B04C), Color(0xFF3F8C86), Color(0xFFEFE4CC), Color(0xFF6D5AA0)];
    double z(double u) => 1.49 - 0.13 * math.sin(u * math.pi);
    Path schnur(double tiefer) {
      final p = Path()..moveTo(-_ueber, z(0) - tiefer);
      for (var i = 1; i <= 10; i++) {
        p.lineTo(i / 10, z(i / 10) - tiefer);
      }
      return p;
    }

    final faden = Paint()
      ..color = d(const Color(0xFF2A2322))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.013;
    for (var i = 0; i < 4; i++) {
      final u = (i + 0.5) / 4, o = z(u), f = d(farben[(lauf * 4 + i) % farben.length]);
      final w = [Offset(u - 0.075, z(u - 0.075)), Offset(u + 0.075, z(u + 0.075)), Offset(u, o - 0.17)];
      c.drawPath(Path()..addPolygon([for (final p in w) p.translate(0.018, -0.022)], true), Paint()..color = withAlpha(_black, 0.3));
      c.drawPath(Path()..addPolygon(w, true), Paint()..shader = Gradient.linear(Offset(u - 0.07, 0), Offset(u + 0.07, 0), [shade(f, 0.18), shade(f, -0.16)]));
    }
    c.drawPath(schnur(0), faden);
    // Lichterkette darüber: warme Birnchen mit kleinem Hof.
    for (var i = 0; i < 5; i++) {
      final u = i / 5 + 0.02;
      final o = Offset(u, z(u) + 0.022);
      c.drawCircle(o, 0.05, Paint()..color = withAlpha(const Color(0xFFFFC670), 0.28));
      c.drawCircle(o, 0.022, Paint()..color = const Color(0xFFFFF0CC));
    }
  }

  /// Efeu klettert an der Hauswand hoch: Ranken, darüber dichtes Laub.
  void _efeu(Canvas c, Color Function(Color) d, int lauf) {
    final gruen = d(mix(_laub, pal.fog, 0.1));
    final ranke = Paint()
      ..color = d(const Color(0xFF3D3022))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.018;
    final n = lauf * 11;
    for (var i = 0; i < 4; i++) {
      final fuss = 0.36 + i * 0.09, ziel = 0.16 + i * 0.22 + 0.06 * _streu(i, n), hoch = 0.75 + 0.6 * _streu(i + 3, n);
      c.drawPath(
        Path()
          ..moveTo(fuss, 0)
          ..quadraticBezierTo(fuss + 0.04, hoch * 0.5, ziel, hoch),
        ranke,
      );
    }
    for (var lage = 0; lage < 3; lage++) {
      for (var i = 0; i < 46; i++) {
        final a = _streu(i + lage * 50, n + 5), b = _streu(i + lage * 50, n + 9);
        // Unten schmal, nach oben breiter, der Rand franst aus.
        final z = 0.04 + 1.36 * b * b * 0.55 + 1.36 * b * 0.45;
        final breit = 0.22 + 0.24 * math.sin(math.min(1, z / 1.1) * math.pi * 0.62);
        final u = 0.5 + (a - 0.5) * 2 * breit;
        final f = shade(gruen, [-0.42, -0.12, 0.16][lage] + 0.12 * (_streu(i, n + lage) - 0.5));
        final g = 0.09 + 0.04 * _streu(i + 7, n);
        final o = Offset(u.clamp(0.05, 0.95), z);
        _blatt(c, o, a * 6, g, f);
        _blatt(c, o.translate(0.018, 0.012), a * 6 + 1.9, g * 0.8, shade(f, 0.06));
      }
    }
  }

  /// Bemalter Holzschild mit Eisenrand, geviert in den Farben des Hauses.
  void _wappenschild(Canvas c, Color Function(Color) d, int lauf) {
    final a = d(lauf.isEven ? const Color(0xFF7C2A33) : const Color(0xFF2C4A66)), b = d(const Color(0xFFD9CDB0));
    final eisen = d(const Color(0xFF8E949C));
    final form = Path()
      ..moveTo(0.29, 1.3)
      ..quadraticBezierTo(0.4, 1.26, 0.5, 1.33)
      ..quadraticBezierTo(0.6, 1.26, 0.71, 1.3)
      ..lineTo(0.71, 1.04)
      ..quadraticBezierTo(0.69, 0.8, 0.5, 0.68)
      ..quadraticBezierTo(0.31, 0.8, 0.29, 1.04)
      ..close();
    c.drawPath(form.shift(const Offset(0.035, -0.04)), Paint()..color = withAlpha(_black, 0.42));
    c.save();
    c.clipPath(form);
    c.drawRect(_r(0.2, 0.5, 1.02, 1.4), Paint()..color = a);
    c.drawRect(_r(0.5, 0.8, 1.02, 1.4), Paint()..color = b);
    c.drawRect(_r(0.2, 0.5, 0.6, 1.02), Paint()..color = b);
    c.drawRect(_r(0.5, 0.8, 0.6, 1.02), Paint()..color = a);
    // Tanne und Stern, je einmal auf Hell und Dunkel.
    void tanne(double u, double z, Color f) => c.drawPath(
          Path()..addPolygon([Offset(u, z + 0.13), Offset(u + 0.055, z + 0.03), Offset(u + 0.03, z + 0.03), Offset(u + 0.07, z - 0.06), Offset(u - 0.07, z - 0.06), Offset(u - 0.03, z + 0.03), Offset(u - 0.055, z + 0.03)], true),
          Paint()..color = f,
        );
    tanne(0.6, 1.13, a);
    tanne(0.41, 0.9, a);
    for (final (u, z) in const [(0.4, 1.15), (0.58, 0.9)]) {
      final stern = Path();
      for (var i = 0; i < 10; i++) {
        final w = i * math.pi / 5 + math.pi / 2, r = i.isEven ? 0.058 : 0.024;
        final p = Offset(u + math.cos(w) * r, z + math.sin(w) * r);
        i == 0 ? stern.moveTo(p.dx, p.dy) : stern.lineTo(p.dx, p.dy);
      }
      c.drawPath(stern..close(), Paint()..color = d(const Color(0xFFD9B45A)));
    }
    c.drawPath(Path()..addPolygon(const [Offset(0.2, 1.4), Offset(0.52, 1.4), Offset(0.36, 0.6), Offset(0.2, 0.6)], true), Paint()..color = withAlpha(_white, 0.1));
    c.restore();
    c.drawPath(form, Paint()
      ..color = eisen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.028);
    for (final o in const [Offset(0.33, 1.25), Offset(0.67, 1.25), Offset(0.5, 0.74)]) {
      c.drawCircle(o, 0.015, Paint()..color = shade(eisen, 0.35));
    }
  }

  /// Hirschgeweih auf einem Holzbrett.
  void _geweih(Canvas c, Color Function(Color) d) {
    final horn = d(const Color(0xFFD2BE97));
    final brett = d(shade(pal.wood, 0.02));
    final form = Path()
      ..moveTo(0.42, 1.06)
      ..lineTo(0.58, 1.06)
      ..quadraticBezierTo(0.61, 0.88, 0.5, 0.79)
      ..quadraticBezierTo(0.39, 0.88, 0.42, 1.06)
      ..close();
    final stange = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void geweih(Offset v, Color f, double dicke) {
      for (final s in const [-1.0, 1.0]) {
        Offset o(double u, double z) => Offset(0.5 + s * u, z) + v;
        final ast = Path()
          ..moveTo(o(0.025, 0.97).dx, o(0.025, 0.97).dy)
          ..quadraticBezierTo(o(0.2, 0.99).dx, o(0.2, 0.99).dy, o(0.23, 1.17).dx, o(0.23, 1.17).dy)
          ..quadraticBezierTo(o(0.235, 1.28).dx, o(0.235, 1.28).dy, o(0.16, 1.38).dx, o(0.16, 1.38).dy);
        c.drawPath(ast, stange
          ..color = f
          ..strokeWidth = dicke);
        stange.strokeWidth = dicke * 0.75;
        for (final (u0, z0, u1, z1) in const [(0.12, 0.99, 0.09, 1.13), (0.205, 1.07, 0.32, 1.17), (0.23, 1.2, 0.33, 1.33), (0.225, 1.26, 0.12, 1.29)]) {
          c.drawLine(o(u0, z0), o(u1, z1), stange);
        }
      }
    }

    geweih(const Offset(0.03, -0.035), withAlpha(_black, 0.35), 0.034);
    c.drawPath(form.shift(const Offset(0.02, -0.03)), Paint()..color = withAlpha(_black, 0.4));
    c.drawPath(form, Paint()..shader = Gradient.linear(const Offset(0.4, 0), const Offset(0.6, 0), [shade(brett, 0.22), shade(brett, -0.15)]));
    c.drawPath(form, Paint()
      ..color = shade(brett, -0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.014);
    geweih(Offset.zero, horn, 0.034);
    geweih(const Offset(-0.004, 0.006), withAlpha(shade(horn, 0.5), 0.6), 0.012);
    c.drawOval(Rect.fromCenter(center: const Offset(0.5, 0.96), width: 0.085, height: 0.06), Paint()..color = shade(horn, -0.1));
  }

  /// Schmiedeeiserner Wandleuchter mit zwei elektrischen Kerzen (aus; das Licht
  /// setzt allein die Szene).
  void _eisenleuchter(Canvas c, Color Function(Color) d) {
    final eisen = d(const Color(0xFF2B2C31));
    final glanz = d(const Color(0xFF7D838C));
    final s = Paint()
      ..color = eisen
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.028;
    c.drawPath(Path()..addPolygon(const [Offset(0.5, 1.16), Offset(0.55, 1.0), Offset(0.5, 0.78), Offset(0.45, 1.0)], true), Paint()..color = eisen);
    for (final v in const [-1.0, 1.0]) {
      final arm = Path()
        ..moveTo(0.5, 0.9)
        ..cubicTo(0.5 + v * 0.05, 0.76, 0.5 + v * 0.2, 0.8, 0.5 + v * 0.18, 0.98);
      c.drawPath(arm.shift(const Offset(0.02, -0.03)), s..color = withAlpha(_black, 0.3));
      c.drawPath(arm, s..color = eisen);
      final u = 0.5 + v * 0.18;
      c.drawRect(_r(u - 0.055, u + 0.055, 0.975, 1.0), Paint()..color = glanz);
      c.drawRect(_r(u - 0.026, u + 0.026, 1.0, 1.15), Paint()..shader = Gradient.linear(Offset(u - 0.026, 0), Offset(u + 0.026, 0), [d(const Color(0xFFF4EBD2)), d(const Color(0xFFB9AC8C))]));
      c.drawOval(Rect.fromCenter(center: Offset(u, 1.18), width: 0.036, height: 0.07), Paint()..color = d(const Color(0xFFFFE3A6)));
    }
    c.drawCircle(const Offset(0.5, 1.04), 0.018, Paint()..color = glanz);
  }

  /// Schmaler Lichtschlitz in der dicken Mauer, vergittert, dahinter die Nacht.
  void _lichtschlitz(Canvas c, Color Function(Color) d) {
    final s = d(_naturstein);
    Path form(double r, double u) => Path()
      ..moveTo(0.5 - r, u)
      ..lineTo(0.5 - r, 1.24)
      ..arcToPoint(Offset(0.5 + r, 1.24), radius: Radius.circular(r), clockwise: false)
      ..lineTo(0.5 + r, u)
      ..close();
    c.drawPath(form(0.17, 0.72), Paint()..color = shade(s, 0.16));
    c.drawPath(form(0.125, 0.77), Paint()..shader = Gradient.linear(const Offset(0.375, 0), const Offset(0.625, 0), [shade(s, -0.6), shade(s, -0.2)]));
    c.drawPath(form(0.065, 0.83), Paint()..shader = Gradient.linear(const Offset(0, 1.3), const Offset(0, 0.83), [d(const Color(0xFF7088B4)), d(const Color(0xFF2B3A5C))]));
    final gitter = Paint()
      ..color = d(const Color(0xFF1C1D22))
      ..strokeWidth = 0.018;
    c.drawLine(const Offset(0.5, 0.83), const Offset(0.5, 1.3), gitter);
    for (final z in const [0.94, 1.07, 1.2]) {
      c.drawLine(Offset(0.435, z), Offset(0.565, z), gitter);
    }
    c.drawRect(_r(0.3, 0.7, 0.69, 0.735), Paint()..color = shade(s, 0.28));
  }

  /// Verblasstes Wandbild im Grab: eine Barke unter der Sonne oder drei
  /// Schilfstauden mit Vögeln. Bilder, keine Schriftzeichen.
  void _relief(Canvas c, Color Function(Color) d, int lauf) {
    final grund = d(const Color(0xFFC9AE7E));
    final ocker = d(const Color(0xFFB4622F)), blau = d(const Color(0xFF2F6F7A)), dunkel = d(const Color(0xFF4A3524));
    final feld = _r(0.06, 0.94, 0.62, 1.34);
    c.drawRect(feld.inflate(0.025), Paint()..color = shade(grund, -0.4));
    c.drawRect(feld, Paint()..shader = Gradient.linear(feld.bottomLeft, feld.topRight, [shade(grund, 0.12), shade(grund, -0.16)]));
    // Farbband oben und unten
    for (final z in const [0.645, 1.275]) {
      for (var i = 0; i < 8; i++) {
        c.drawRect(_r(0.08 + i * 0.105, 0.17 + i * 0.105, z, z + 0.04), Paint()..color = withAlpha(i.isEven ? ocker : blau, 0.75));
      }
    }
    final linie = Paint()
      ..color = dunkel
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.016;
    if (lauf.isEven) {
      c.drawCircle(const Offset(0.5, 1.15), 0.075, Paint()..color = ocker);
      final barke = Path()
        ..moveTo(0.16, 0.98)
        ..quadraticBezierTo(0.22, 0.8, 0.5, 0.79)
        ..quadraticBezierTo(0.78, 0.8, 0.84, 0.98)
        ..quadraticBezierTo(0.74, 0.88, 0.5, 0.87)
        ..quadraticBezierTo(0.26, 0.88, 0.16, 0.98)
        ..close();
      c.drawPath(barke, Paint()..color = blau);
      c.drawPath(barke, linie);
      for (final u in const [0.36, 0.5, 0.64]) {
        c.drawLine(Offset(u, 0.87), Offset(u, 0.99), linie);
        c.drawCircle(Offset(u, 1.02), 0.026, Paint()..color = dunkel);
      }
      for (var i = 0; i < 6; i++) {
        c.drawArc(Rect.fromCenter(center: Offset(0.17 + i * 0.13, 0.725), width: 0.12, height: 0.05), 0, math.pi, false, linie..color = blau);
      }
    } else {
      for (final (u, h) in const [(0.24, 0.42), (0.5, 0.5), (0.76, 0.4)]) {
        c.drawLine(Offset(u, 0.7), Offset(u, 0.7 + h), linie..color = blau);
        for (final s in const [-1.0, 1.0]) {
          c.drawPath(
              Path()
                ..moveTo(u, 0.7 + h * 0.3)
                ..quadraticBezierTo(u + s * 0.05, 0.7 + h * 0.7, u + s * 0.085, 0.7 + h * 0.8),
              linie);
        }
        c.drawPath(Path()..addPolygon([Offset(u - 0.045, 0.7 + h + 0.05), Offset(u + 0.045, 0.7 + h + 0.05), Offset(u, 0.7 + h - 0.03)], true), Paint()..color = ocker);
      }
      for (final (u, z) in const [(0.37, 0.98), (0.64, 1.04)]) {
        c.drawOval(Rect.fromCenter(center: Offset(u, z), width: 0.12, height: 0.05), Paint()..color = dunkel);
        c.drawLine(Offset(u + 0.05, z + 0.01), Offset(u + 0.075, z + 0.06), linie..color = dunkel);
        c.drawLine(Offset(u, z), Offset(u - 0.02, z - 0.07), linie);
      }
    }
    // Abgeplatzter Putz
    for (var i = 0; i < 5; i++) {
      final o = Offset(0.1 + 0.8 * _streu(i, lauf + 81), 0.64 + 0.68 * _streu(i, lauf + 85));
      c.drawOval(Rect.fromCenter(center: o, width: 0.05 + 0.09 * _streu(i, 87), height: 0.03 + 0.05 * _streu(i, 88)), Paint()..color = withAlpha(shade(grund, -0.32), 0.75));
    }
  }

  /// Tannenkranz mit roter Schleife.
  void _tannenkranz(Canvas c, Color Function(Color) d) {
    const m = Offset(0.5, 1.06);
    final gruen = d(const Color(0xFF35583A));
    c.drawCircle(m.translate(0.03, -0.035), 0.17, Paint()
      ..color = withAlpha(_black, 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.11);
    final zweig = Paint()
      ..strokeWidth = 0.02
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 54; i++) {
      final w = i * math.pi * 2 / 54, r = 0.13 + 0.08 * _streu(i, 3);
      final p = m + Offset(math.cos(w), math.sin(w)) * r;
      final w2 = w + 0.9 + 0.7 * _streu(i, 8);
      c.drawLine(p, p + Offset(math.cos(w2), math.sin(w2)) * 0.075, zweig..color = shade(gruen, (_streu(i, 5) - 0.4) * 0.6));
    }
    for (var i = 0; i < 7; i++) {
      final w = i * math.pi * 2 / 7 + 0.3;
      c.drawCircle(m + Offset(math.cos(w), math.sin(w)) * 0.17, 0.017, Paint()..color = d(const Color(0xFFB5322F)));
    }
    final band = Paint()..color = d(const Color(0xFFA5282C));
    c.drawPath(Path()..addPolygon(const [Offset(0.5, 0.9), Offset(0.42, 0.95), Offset(0.42, 0.85)], true), band);
    c.drawPath(Path()..addPolygon(const [Offset(0.5, 0.9), Offset(0.58, 0.95), Offset(0.58, 0.85)], true), band);
    c.drawPath(Path()..addPolygon(const [Offset(0.49, 0.9), Offset(0.44, 0.75), Offset(0.48, 0.77)], true), band);
    c.drawPath(Path()..addPolygon(const [Offset(0.51, 0.9), Offset(0.56, 0.75), Offset(0.52, 0.77)], true), band);
    c.drawCircle(const Offset(0.5, 0.9), 0.022, Paint()..color = d(const Color(0xFFC94443)));
  }

  /// Landschaft oder Ahnenbild im Goldrahmen.
  void _gemaelde(Canvas c, Color Function(Color) d, int lauf) {
    final hoch = lauf.isOdd;
    final r = hoch ? _r(0.3, 0.7, 0.74, 1.32) : _r(0.2, 0.8, 0.82, 1.26);
    final gold = d(mix(const Color(0xFFC49A45), pal.trim, 0.3));
    c.drawRect(r.shift(const Offset(0.03, -0.035)), Paint()..color = withAlpha(_black, 0.4));
    _feld(c, r, gold, tiefe: 0.02);
    final bild = r.deflate(0.05);
    c.drawRect(bild.inflate(0.012), Paint()..color = shade(gold, -0.5));
    c.save();
    c.clipRect(bild);
    if (hoch) {
      // Porträt: dunkler Grund, Büste.
      c.drawRect(bild, Paint()..shader = Gradient.radial(Offset(bild.center.dx - 0.05, bild.center.dy + 0.1), 0.35, [d(const Color(0xFF6A5236)), d(const Color(0xFF241A14))]));
      final m = bild.center;
      c.drawOval(Rect.fromCenter(center: m.translate(0, -0.2), width: 0.3, height: 0.3), Paint()..color = d(mix(const Color(0xFF2B2430), pal.fabric, 0.35)));
      c.drawPath(Path()..addPolygon([m.translate(-0.035, -0.06), m.translate(0.035, -0.06), m.translate(0, -0.16)], true), Paint()..color = d(const Color(0xFFD9D0BC)));
      c.drawOval(Rect.fromCenter(center: m.translate(0, 0.045), width: 0.115, height: 0.16), Paint()..color = d(const Color(0xFFCDA282)));
      c.drawArc(Rect.fromCenter(center: m.translate(0, 0.07), width: 0.14, height: 0.16), 0, math.pi, true, Paint()..color = d(const Color(0xFF4A3524)));
    } else {
      // Abendlandschaft mit See.
      c.drawRect(bild, Paint()..shader = Gradient.linear(Offset(0, bild.bottom), Offset(0, bild.top), [d(const Color(0xFF3F5872)), d(const Color(0xFFD59A5C)), d(const Color(0xFF4C4A3A))], const [0, 0.55, 0.56]));
      final berg = Path()
        ..moveTo(bild.left, bild.top + 0.16)
        ..lineTo(bild.left + 0.16, bild.top + 0.28)
        ..lineTo(bild.left + 0.28, bild.top + 0.19)
        ..lineTo(bild.left + 0.38, bild.top + 0.25)
        ..lineTo(bild.right, bild.top + 0.15)
        ..close();
      c.drawPath(berg, Paint()..color = d(const Color(0xFF3B4250)));
      c.drawRect(Rect.fromLTRB(bild.left, bild.top + 0.05, bild.right, bild.top + 0.1), Paint()..color = d(const Color(0xFF8A7A5E)));
      c.drawCircle(Offset(bild.right - 0.13, bild.top + 0.27), 0.028, Paint()..color = d(const Color(0xFFF6D9A0)));
    }
    c.restore();
    c.drawPath(Path()..addPolygon([bild.bottomLeft, bild.bottomLeft.translate(0.12, 0), bild.topLeft.translate(0, 0.1)], true), Paint()..color = withAlpha(_white, 0.09));
  }

  /// Gerahmtes Reise- oder Barplakat ohne Schrift.
  void _plakat(Canvas c, Color Function(Color) d, int lauf) {
    final r = _r(0.27, 0.73, 0.78, 1.36);
    c.drawRect(r.shift(const Offset(0.025, -0.03)), Paint()..color = withAlpha(_black, 0.38));
    c.drawRect(r, Paint()..color = d(const Color(0xFF17151C)));
    final b = r.deflate(0.028);
    c.save();
    c.clipRect(b);
    final warm = lauf.isEven;
    c.drawRect(b, Paint()..shader = Gradient.linear(Offset(0, b.bottom), Offset(0, b.top), warm
        ? [d(const Color(0xFF2B2E6A)), d(const Color(0xFFE0557E)), d(const Color(0xFFF3B45A))]
        : [d(const Color(0xFF12384A)), d(const Color(0xFF2F8C94)), d(const Color(0xFFE9D9A8))], const [0, 0.6, 1]));
    c.drawCircle(Offset(b.center.dx, b.top + 0.24), 0.11, Paint()..color = d(warm ? const Color(0xFFFFE0A0) : const Color(0xFFF6EFD8)));
    final sil = Paint()..color = d(const Color(0xFF17142A));
    if (warm) {
      c.drawRect(Rect.fromLTRB(b.left + 0.09, b.top, b.left + 0.115, b.top + 0.34), sil);
      for (final (dx, dz) in const [(-0.1, 0.0), (-0.06, 0.07), (0.06, 0.07), (0.1, 0.0), (0.0, 0.09)]) {
        c.drawLine(Offset(b.left + 0.102, b.top + 0.34), Offset(b.left + 0.102 + dx, b.top + 0.34 + dz), Paint()
          ..color = sil.color
          ..strokeWidth = 0.026
          ..strokeCap = StrokeCap.round);
      }
    } else {
      c.drawPath(Path()..addPolygon([Offset(b.left, b.top), Offset(b.left + 0.15, b.top + 0.26), Offset(b.left + 0.24, b.top + 0.14), Offset(b.left + 0.32, b.top + 0.22), Offset(b.right, b.top)], true), sil);
    }
    c.drawRect(Rect.fromLTRB(b.left, b.top, b.right, b.top + 0.07), sil);
    c.restore();
    c.drawPath(Path()..addPolygon([b.bottomLeft, b.bottomLeft.translate(0.16, 0), b.topLeft.translate(0, 0.16)], true), Paint()..color = withAlpha(_white, 0.1));
  }

  /// Wandteppich mit Wappen an einer Stange.
  void _wandteppich(Canvas c, Color Function(Color) d, int lauf) {
    // Vier Tücher im Wechsel: Grund, zweite Farbe, Stickerei.
    final (grund, zweit, garn) = const [
      (Color(0xFF8E2A33), Color(0xFF5E1822), Color(0xFFDDB65C)),
      (Color(0xFF2B4F78), Color(0xFF1B3352), Color(0xFFE3D9BE)),
      (Color(0xFF2F6149), Color(0xFF1D4232), Color(0xFFDDB65C)),
      (Color(0xFFB07A2C), Color(0xFF7C2A2C), Color(0xFFF0E2BE)),
    ][lauf];
    final tuch = d(grund), dunkel = d(zweit), gold = d(garn);
    const l = 0.14, r = 0.86, oben = 1.4, unten = 0.44, spitze = 0.3;
    Path form(double rand) => Path()
      ..moveTo(l + rand, oben - rand)
      ..lineTo(r - rand, oben - rand)
      ..lineTo(r - rand, unten + rand * 0.4)
      ..lineTo(0.68, spitze + rand * 1.3)
      ..lineTo(0.5, unten + rand * 0.4)
      ..lineTo(0.32, spitze + rand * 1.3)
      ..lineTo(l + rand, unten + rand * 0.4)
      ..close();
    c.drawPath(form(0).shift(const Offset(0.035, -0.035)), Paint()..color = withAlpha(_black, 0.42));
    c.drawPath(form(0), Paint()..color = dunkel);
    c.save();
    c.clipPath(form(0.045));
    c.drawRect(_r(l, r, spitze, oben), Paint()..color = tuch);
    final hell = Paint()..color = gold, tief = Paint()..color = dunkel;
    switch (lauf) {
      case 0: // Geviert mit Tanne
        c.drawRect(_r(l, 0.5, 0.9, oben), tief);
        c.drawRect(_r(0.5, r, spitze, 0.9), tief);
      case 1: // Balken
        for (final z in const [0.58, 1.18]) {
          c.drawRect(_r(l, r, z, z + 0.07), hell);
        }
      case 2: // Rautenmuster
        for (var i = 0; i < 5; i++) {
          for (var k = 0; k < 7; k++) {
            final m = Offset(l + 0.06 + i * 0.15 + (k.isOdd ? 0.075 : 0), 0.4 + k * 0.155);
            c.drawPath(Path()..addPolygon([m.translate(0, 0.055), m.translate(0.04, 0), m.translate(0, -0.055), m.translate(-0.04, 0)], true), tief);
          }
        }
      default: // Sparren
        for (final z in const [0.5, 0.84, 1.18]) {
          c.drawPath(Path()..addPolygon([Offset(l, z - 0.12), Offset(0.5, z + 0.1), Offset(r, z - 0.12), Offset(r, z - 0.01), Offset(0.5, z + 0.21), Offset(l, z - 0.01)], true), tief);
        }
    }
    // Großes Motiv in der Mitte: Turm, Sonne, Baum oder Stern.
    switch (lauf) {
      case 0:
        c.drawRect(_r(0.36, 0.64, 0.7, 1.02), hell);
        c.drawRect(_r(0.32, 0.68, 0.64, 0.7), hell);
        for (final u in const [0.33, 0.46, 0.59]) {
          c.drawRect(_r(u, u + 0.08, 1.02, 1.13), hell);
        }
        c.drawPath(Path()..addRRect(RRect.fromRectAndCorners(_r(0.455, 0.545, 0.7, 0.88), bottomLeft: const Radius.circular(0.045), bottomRight: const Radius.circular(0.045))), Paint()..color = tuch);
      case 1:
        for (var i = 0; i < 12; i++) {
          final w = i * math.pi / 6, q = Offset(math.cos(w), math.sin(w)), n = Offset(-q.dy, q.dx) * 0.034;
          const m = Offset(0.5, 0.915);
          c.drawPath(Path()..addPolygon([m + q * 0.12 + n, m + q * (i.isEven ? 0.225 : 0.18), m + q * 0.12 - n], true), hell);
        }
        c.drawCircle(const Offset(0.5, 0.915), 0.11, hell);
        c.drawCircle(const Offset(0.5, 0.915), 0.07, Paint()..color = tuch);
      case 2:
        c.drawRect(_r(0.47, 0.53, 0.58, 0.9), hell);
        for (final (u, z, g) in const [(0.5, 1.12, 0.12), (0.37, 0.98, 0.1), (0.63, 0.98, 0.1), (0.5, 0.94, 0.1)]) {
          c.drawCircle(Offset(u, z), g, hell);
          c.drawCircle(Offset(u, z), g * 0.5, Paint()..color = withAlpha(dunkel, 0.45));
        }
      default:
        final stern = Path();
        for (var i = 0; i < 16; i++) {
          final w = i * math.pi / 8 + math.pi / 2, q = i.isEven ? (i % 4 == 0 ? 0.24 : 0.16) : 0.075;
          final o = Offset(0.5 + math.cos(w) * q, 0.9 + math.sin(w) * q * 1.15);
          i == 0 ? stern.moveTo(o.dx, o.dy) : stern.lineTo(o.dx, o.dy);
        }
        c.drawPath(stern..close(), hell);
        c.drawCircle(const Offset(0.5, 0.9), 0.05, Paint()..color = dunkel);
    }
    c.restore();
    c.drawPath(form(0.045), Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.016);
    // Falten: Das Tuch hängt in leichten Wellen.
    c.drawPath(form(0), Paint()
      ..shader = Gradient.linear(const Offset(l, 0), const Offset(r, 0), [withAlpha(_white, 0.16), withAlpha(_black, 0.2), withAlpha(_white, 0.12), withAlpha(_black, 0.16), withAlpha(_white, 0.1), withAlpha(_black, 0.34)],
          const [0.05, 0.24, 0.42, 0.62, 0.78, 1]));
    for (final u in const [0.32, 0.68]) {
      c.drawCircle(Offset(u, spitze - 0.02), 0.026, Paint()..color = gold);
      c.drawRect(_r(u - 0.014, u + 0.014, spitze - 0.09, spitze - 0.03), Paint()..color = gold);
    }
    c.drawRect(_r(l - 0.05, r + 0.05, oben - 0.02, oben + 0.015), Paint()..color = d(shade(pal.wood, 0.15)));
    for (final u in const [l - 0.06, r + 0.06]) {
      c.drawCircle(Offset(u, oben - 0.002), 0.028, Paint()..color = gold);
    }
  }

  /// Rundbogennische mit Krug.
  void _nische(Canvas c, Color Function(Color) d) {
    final s = d(_naturstein);
    Path bogen(double r) => Path()
      ..moveTo(0.5 - r, 0.66)
      ..lineTo(0.5 - r, 1.06)
      ..arcToPoint(Offset(0.5 + r, 1.06), radius: Radius.circular(r), clockwise: false)
      ..lineTo(0.5 + r, 0.66)
      ..close();
    c.drawPath(bogen(0.27), Paint()..color = shade(s, 0.14));
    c.drawPath(bogen(0.2), Paint()..shader = Gradient.linear(const Offset(0.3, 0), const Offset(0.7, 0), [shade(s, -0.72), shade(s, -0.45)]));
    c.drawRect(_r(0.21, 0.79, 0.61, 0.67), Paint()..color = shade(s, 0.22));
    final ton = d(const Color(0xFFA5683E));
    c.drawOval(Rect.fromCenter(center: const Offset(0.5, 0.79), width: 0.19, height: 0.21), Paint()..shader = Gradient.linear(const Offset(0.41, 0), const Offset(0.6, 0), [shade(ton, 0.2), shade(ton, -0.4)]));
    c.drawRect(_r(0.465, 0.535, 0.87, 0.96), Paint()..color = shade(ton, -0.05));
    c.drawRect(_r(0.445, 0.555, 0.95, 0.975), Paint()..color = shade(ton, 0.15));
  }

  /// Zweiarmige Wandlampe (aus; das Licht setzt allein die Szene).
  void _wandlampe(Canvas c, Color Function(Color) d) {
    final messing = d(const Color(0xFFC49A45));
    final arm = Paint()
      ..color = messing
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.022;
    c.drawOval(Rect.fromCenter(center: const Offset(0.5, 0.96), width: 0.09, height: 0.18), Paint()..color = shade(messing, -0.1));
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(0.5, 0.94)
          ..quadraticBezierTo(0.5 + s * 0.11, 0.84, 0.5 + s * 0.14, 1.0),
        arm,
      );
      final schirm = Path()..addPolygon([Offset(0.5 + s * 0.14 - 0.075, 1.0), Offset(0.5 + s * 0.14 + 0.075, 1.0), Offset(0.5 + s * 0.14 + 0.04, 1.14), Offset(0.5 + s * 0.14 - 0.04, 1.14)], true);
      c.drawPath(schirm, Paint()..shader = Gradient.linear(const Offset(0, 1.14), const Offset(0, 1.0), [d(mix(pal.light, _white, 0.2)), d(mix(pal.light, const Color(0xFF9A7A4A), 0.4))]));
    }
  }

  /// Küchenbord mit Töpfen und Haken.
  void _regal(Canvas c, Color Function(Color) d, int lauf) {
    final holz = d(shade(pal.wood, 0.1));
    c.drawRect(_r(0.08, 0.92, 1.12, 1.155), Paint()..color = withAlpha(_black, 0.35));
    c.drawRect(_r(0.08, 0.92, 1.15, 1.2), Paint()..color = holz);
    const toepfe = [Color(0xFFB8733F), Color(0xFFD9D2C3), Color(0xFF5F7F78), Color(0xFFC9A24C)];
    for (var i = 0; i < 4; i++) {
      final u = 0.2 + i * 0.2, b = 0.12 + 0.03 * _streu(i, lauf), h = 0.1 + 0.07 * _streu(i + 9, lauf);
      final f = d(toepfe[(i + lauf) % toepfe.length]);
      c.drawRRect(RRect.fromRectAndRadius(_r(u - b / 2, u + b / 2, 1.2, 1.2 + h), const Radius.circular(0.02)), Paint()..shader = Gradient.linear(Offset(u - b / 2, 0), Offset(u + b / 2, 0), [shade(f, 0.2), shade(f, -0.3)]));
    }
  }

  /// Gepäcknetz mit Koffer.
  void _gepaecknetz(Canvas c, Color Function(Color) d) {
    final messing = d(const Color(0xFFD9B45A));
    final koffer = d(const Color(0xFF7A4B2A));
    c.drawRRect(RRect.fromRectAndRadius(_r(0.2, 0.62, 1.08, 1.28), const Radius.circular(0.03)), Paint()..shader = Gradient.linear(const Offset(0, 1.28), const Offset(0, 1.08), [shade(koffer, 0.2), shade(koffer, -0.25)]));
    for (final u in const [0.29, 0.53]) {
      c.drawRect(_r(u - 0.014, u + 0.014, 1.08, 1.28), Paint()..color = shade(koffer, -0.45));
    }
    c.drawRRect(RRect.fromRectAndRadius(_r(0.66, 0.86, 1.08, 1.2), const Radius.circular(0.04)), Paint()..color = d(const Color(0xFF3F5A4A)));
    final draht = Paint()
      ..color = withAlpha(messing, 0.75)
      ..strokeWidth = 0.01;
    for (var i = 0; i < 9; i++) {
      c.drawLine(Offset(0.08 + i * 0.105, 1.02), Offset(0.08 + i * 0.105, 1.14), draht);
    }
    c.drawRect(_r(0.05, 0.95, 1.05, 1.08), Paint()..shader = Gradient.linear(const Offset(0, 1.08), const Offset(0, 1.05), [shade(messing, 0.4), shade(messing, -0.3)]));
    c.drawRect(_r(0.05, 0.95, 1.13, 1.15), Paint()..color = messing);
  }

  void _wanduhr(Canvas c, Color Function(Color) d) {
    const m = Offset(0.5, 1.12);
    c.drawCircle(m.translate(0.02, -0.025), 0.17, Paint()..color = withAlpha(_black, 0.35));
    c.drawCircle(m, 0.165, Paint()..color = d(pal.accent));
    c.drawCircle(m, 0.14, Paint()..color = d(const Color(0xFFF1EBDD)));
    final strich = Paint()
      ..color = const Color(0xFF2A2430)
      ..strokeWidth = 0.014;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      c.drawLine(m + Offset(math.cos(a), math.sin(a)) * 0.11, m + Offset(math.cos(a), math.sin(a)) * 0.128, strich);
    }
    c.drawLine(m, m.translate(0.0, 0.09), strich..strokeWidth = 0.02);
    c.drawLine(m, m.translate(0.06, -0.03), strich);
  }

  /// Bildfeld der Scheiben, auf denen [paintWindowWeather] zeichnet.
  static Rect fensterFeld(WallInfo w) {
    final t = Iso.tileBounds(w.x, w.y, 1.4, 3);
    return Rect.fromLTRB(t.left, t.top, t.right, t.bottom - 0.5 * Iso.unitZ);
  }

  /// Animierter Fenster-Effekt (Regen/Schnee/Blitz), pro Frame.
  void paintWindowWeather(Canvas c, WallInfo w, String weather, double t, double flash) {
    if (!w.fensterInnen) return;
    final x = w.x.toDouble(), y = w.y.toDouble();
    final faces = <_FaceAt>[
      if (w.south && w.southFloor) (u, z) => Iso.toScreen(x + u, y + 1, z),
      if (w.east && w.eastFloor) (u, z) => Iso.toScreen(x + 1, y + 1 - u, z),
    ];
    final seed = (w.x * 31 + w.y * 17) % 97;
    for (final at in faces) {
      if (flash > 0.01) {
        final pts = [at(0.2, 0.6), at(0.8, 0.6), at(0.8, 1.36), at(0.2, 1.36)];
        c.drawPath(Path()..addPolygon(pts, true), Paint()..color = withAlpha(const Color(0xFFE8F0FF), 0.85 * flash));
      }
      if (weather == 'rain' || weather == 'neon') {
        final p = Paint()
          ..color = withAlpha(const Color(0xFFB8C8DC), 0.34)
          ..strokeWidth = 0.9;
        for (var i = 0; i < 4; i++) {
          final u = 0.25 + ((seed * (i + 3)) % 50) / 100;
          final ph = ((t * (0.55 + i * 0.13) + i * 0.37 + seed * 0.01) % 1.0);
          final z = 1.32 - ph * 0.68;
          c.drawLine(at(u, z), at(u + 0.01, z - 0.09), p);
        }
      } else if (weather == 'snow') {
        final p = Paint()..color = withAlpha(_white, 0.5);
        for (var i = 0; i < 4; i++) {
          final ph = ((t * (0.18 + i * 0.05) + i * 0.29 + seed * 0.01) % 1.0);
          final u = 0.26 + ((seed * (i + 5)) % 48) / 100 + 0.04 * math.sin(t * 1.5 + i);
          c.drawCircle(at(u, 1.32 - ph * 0.68), 1.1, p);
        }
      }
    }
  }

  // --- Türen ---------------------------------------------------------------

  void paintDoor(Canvas c, DoorInfo d, {required bool open}) {
    if (d.pforte) {
      Hafen.malePforte(c, d.x, d.y, alongX: d.alongX);
      if (d.locked) Hafen.malePfortenblatt(c, d.x, d.y, alongX: d.alongX, winkel: open ? 1.3 : 0);
      return;
    }
    final pen = IsoPen(c, d.x.toDouble(), d.y.toDouble());
    final x0 = d.alongX ? 0.0 : 0.0, x1 = 1.0, y0 = 0.0, y1 = 1.0;
    final wood = mix(pal.wood, pal.trim, 0.08);
    // Schwelle
    if (d.alongX) {
      pen.worldBox(x0, 0.38, x1, 0.62, 0, 0.025, shade(pal.darkWood, 0.1));
    } else {
      pen.worldBox(0.38, y0, 0.62, y1, 0, 0.025, shade(pal.darkWood, 0.1));
    }
    if (d.locked && !open) {
      // Geschlossene Tür mit Schloss.
      final zTop = d.tall ? kDoorTop : 0.6;
      if (d.alongX) {
        pen.worldBox(0.05, 0.44, 0.95, 0.56, 0, zTop, wood);
        Offset at(double u, double z) => pen.w(u, 0.56, z);
        _tuerblatt(c, at, zTop, 0.05, 0.95, wood, d);
        _lock(c, at, 0.8, zTop * 0.48);
      } else {
        pen.worldBox(0.44, 0.05, 0.56, 0.95, 0, zTop, wood);
        Offset at(double u, double z) => pen.w(0.56, 1 - u, z);
        _tuerblatt(c, at, zTop, 0.05, 0.95, shade(wood, -0.2), d);
        _lock(c, at, 0.8, zTop * 0.48);
      }
    } else if (d.locked && open) {
      // Aufgeschwungenes Türblatt an der Angel.
      final zTop = d.tall ? kDoorTop : 0.6;
      if (d.alongX) {
        pen.worldBox(0.04, 0.5, 0.13, 1.0, 0, zTop, wood);
      } else {
        pen.worldBox(0.5, 0.04, 1.0, 0.13, 0, zTop, wood);
      }
    }
    if (d.tall) {
      // Sturz über der Tür.
      final fx = d.x.toDouble(), fy = d.y.toDouble();
      _seite(c, Iso.toScreen(fx, fy + 1), const Offset(Iso.halfW, Iso.halfH), kWallTall, 0, d.stil, WandDekor.keins, d.x % 4, fenster: false, hoch: true, ab: kDoorTop, girlande: d.girlande && d.alongX);
      _seite(c, Iso.toScreen(fx + 1, fy + 1), const Offset(Iso.halfW, -Iso.halfH), kWallTall, 0.24, d.stil, WandDekor.keins, (3 - d.y % 4) % 4, fenster: false, hoch: true, ab: kDoorTop, girlande: d.girlande && !d.alongX);
      final sturz = WallInfo(x: d.x, y: d.y, tall: true, window: false, south: d.alongX, east: !d.alongX, southFloor: false, eastFloor: false, southStil: d.stil, eastStil: d.stil, fuge: d.fuge, nachbarn: d.alongX ? 10 : 5);
      _krone(c, sturz, fx, fy, kWallTall);
      if (d.schnee) _schneehaube(c, sturz, fx, fy, kWallTall);
      if (d.zinnen != 0) _zinnenkranz(c, d.x, d.y, kWallTall, d.zinnen, 0.42);
      // In der Hecke ein weißes Gartentor, sonst Holzzarge.
      final trim = d.stil == WandStil.hecke || d.stil == WandStil.glas ? const Color(0xFFC9CEC2) : mix(pal.trim, pal.darkWood, 0.5);
      if (d.alongX) {
        pen.worldBox(0, 0.9, 0.08, 1.0, 0, kDoorTop, trim, top: shade(trim, 0.1));
        pen.worldBox(0.92, 0.9, 1.0, 1.0, 0, kDoorTop, trim, top: shade(trim, 0.1));
        pen.worldBox(0, 0.9, 1.0, 1.0, kDoorTop - 0.06, kDoorTop + 0.02, trim);
      } else {
        pen.worldBox(0.9, 0, 1.0, 0.08, 0, kDoorTop, trim, top: shade(trim, 0.1));
        pen.worldBox(0.9, 0.92, 1.0, 1.0, 0, kDoorTop, trim, top: shade(trim, 0.1));
        pen.worldBox(0.9, 0, 1.0, 1.0, kDoorTop - 0.06, kDoorTop + 0.02, trim);
      }
    } else {
      // Niedrige Pfosten in der Stumpfwand.
      final col = shade(pal.wand, -0.1);
      final top = mix(pal.trim, pal.darkWood, 0.55);
      if (d.alongX) {
        pen.worldBox(0, 0.25, 0.1, 0.75, 0, kWallLow + 0.04, col, top: top);
        pen.worldBox(0.9, 0.25, 1, 0.75, 0, kWallLow + 0.04, col, top: top);
      } else {
        pen.worldBox(0.25, 0, 0.75, 0.1, 0, kWallLow + 0.04, col, top: top);
        pen.worldBox(0.25, 0.9, 0.75, 1, 0, kWallLow + 0.04, col, top: top);
      }
    }
  }

  /// Türblatt einer unverschlossenen Tür, um die Angel gedreht ([winkel] 0 =
  /// geschlossen, π/2 = ganz offen nach Süden bzw. Osten). Höhe [hoehe].
  /// Mit [schloss] hängt ein Schloss daran: abgeschlossen.
  void paintDoorLeaf(Canvas c, DoorInfo d, double winkel, double hoehe, {bool schloss = false}) {
    if (d.pforte) return Hafen.malePfortenblatt(c, d.x, d.y, alongX: d.alongX, winkel: winkel);
    final ox = d.x.toDouble(), oy = d.y.toDouble();
    Offset w(double x, double y, double z) => Iso.toScreen(ox + x, oy + y, z);
    final angel = d.alongX ? const Offset(0.08, 0.5) : const Offset(0.5, 0.08);
    final dir = d.alongX ? Offset(math.cos(winkel), math.sin(winkel)) : Offset(math.sin(winkel), math.cos(winkel));
    const laenge = 0.84, dicke = 0.05;
    final n = Offset(-dir.dy, dir.dx) * (dicke / 2);
    final a = angel - n, b = angel + n;
    final ae = a + dir * laenge, be = b + dir * laenge;
    final holz = mix(pal.wood, pal.trim, 0.08);
    // Sichtbar ist die Seite, deren Normale zur Kamera (+x +y) zeigt.
    final vorn = (n.dx + n.dy) > 0;
    final (f0, f1) = vorn ? (b, be) : (a, ae);
    final licht = ((vorn ? n : -n).dx * -1 + (vorn ? n : -n).dy) / (dicke / 2) * 0.08;
    final flaeche = shade(holz, licht.clamp(-0.25, 0.15));
    List<Offset> quad(Offset p, Offset q) => [w(p.dx, p.dy, 0), w(q.dx, q.dy, 0), w(q.dx, q.dy, hoehe), w(p.dx, p.dy, hoehe)];
    final schatten = Paint()..color = withAlpha(const Color(0xFF000000), 0.18);
    c.drawPath(Path()..addPolygon([w(a.dx, a.dy, 0), w(ae.dx, ae.dy, 0), w(be.dx + 0.06, be.dy + 0.06, 0), w(b.dx + 0.06, b.dy + 0.06, 0)], true), schatten);
    // Stirnkante am freien Ende, große Fläche, Oberkante.
    c.drawPath(Path()..addPolygon(quad(ae, be), true), Paint()..color = shade(holz, -0.3));
    c.drawPath(Path()..addPolygon(quad(f0, f1), true), Paint()..color = flaeche);
    c.drawPath(Path()..addPolygon([w(a.dx, a.dy, hoehe), w(ae.dx, ae.dy, hoehe), w(be.dx, be.dy, hoehe), w(b.dx, b.dy, hoehe)], true), Paint()..color = shade(holz, 0.12));
    Offset at(double u, double z) {
      final p = Offset.lerp(f0, f1, u)!;
      return w(p.dx, p.dy, z);
    }

    if (hoehe > 0.5) _tuerblatt(c, at, hoehe, 0.0, 1.0, flaeche, d);
    if (schloss) return _lock(c, at, 0.8, hoehe * 0.48);
    final knauf = at(0.86, hoehe * 0.48);
    c.drawCircle(knauf, 1.6, Paint()..color = const Color(0xFFC8A24A));
    c.drawCircle(knauf.translate(-0.4, -0.4), 0.6, Paint()..color = withAlpha(const Color(0xFFFFFFFF), 0.6));
  }

  /// Türblatt: Füllungen im Haus, in Mauern aus Bruchstein schwere Bohlen mit
  /// Eisenbändern und Nägeln.
  void _tuerblatt(Canvas c, _FaceAt at, double h, double u0, double u1, Color wood, DoorInfo d) {
    if (d.zinnen == 0 && d.stil != WandStil.stein) return _doorPanels(c, at, h, u0, u1, wood);
    final b = u1 - u0;
    void bohle(int von, int bis, double k) =>
        c.drawPath(Path()..addPolygon([at(u0 + b * von / 5, 0.01), at(u0 + b * bis / 5, 0.01), at(u0 + b * bis / 5, h), at(u0 + b * von / 5, h)], true), Paint()..color = shade(wood, k));
    bohle(0, 5, -0.08);
    bohle(1, 2, 0.05);
    bohle(3, 4, 0.08);
    c.drawPoints(PointMode.lines, [for (var i = 1; i < 5; i++) for (final z in [0.02, h]) at(u0 + b * i / 5, z)], Paint()..color = withAlpha(shade(wood, -0.7), 0.8)..strokeWidth = 0.9);
    final baender = Path(), naegel = <Offset>[];
    for (final z in [h * 0.2, h * 0.52, h * 0.84]) {
      baender.addPolygon([at(u0, z - 0.035), at(u0 + b * 0.94, z - 0.02), at(u0 + b * 0.94, z + 0.02), at(u0, z + 0.035)], true);
      naegel.addAll([for (var i = 0; i < 5; i++) at(u0 + b * (i + 0.5) / 5, z)]);
    }
    c.drawPath(baender, Paint()..color = const Color(0xFF2B2D33));
    c.drawPoints(PointMode.points, naegel, Paint()..color = const Color(0xFF858C98)..strokeWidth = 1.6..strokeCap = StrokeCap.round);
  }

  void _doorPanels(Canvas c, _FaceAt at, double h, double u0, double u1, Color wood) {
    final p = Paint()
      ..color = withAlpha(shade(wood, -0.45), 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final m = (u1 - u0) * 0.14;
    for (final (a, b) in [(0.08, 0.45), (0.55, 0.92)]) {
      final pts = [at(u0 + m, h * a), at(u1 - m, h * a), at(u1 - m, h * b), at(u0 + m, h * b)];
      c.drawPath(Path()..addPolygon(pts, true), p);
    }
  }

  void _lock(Canvas c, _FaceAt at, double u, double z) {
    final gold = mix(pal.trim, const Color(0xFFE8C860), 0.4);
    final plate = [at(u - 0.05, z - 0.08), at(u + 0.05, z - 0.08), at(u + 0.05, z + 0.08), at(u - 0.05, z + 0.08)];
    c.drawPath(Path()..addPolygon(plate, true), Paint()..color = gold);
    final ctr = at(u, z + 0.01);
    c.drawCircle(ctr, 1.4, Paint()..color = const Color(0xFF120C08));
    // Vorhängeschloss
    final pl = at(u - 0.2, z - 0.05);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: pl, width: 7, height: 6), const Radius.circular(1.5)), Paint()..color = gold);
    c.drawArc(
      Rect.fromCenter(center: pl.translate(0, -3), width: 5, height: 6),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = shade(gold, -0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }
}
