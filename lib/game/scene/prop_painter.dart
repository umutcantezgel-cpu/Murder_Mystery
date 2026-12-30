import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../iso_math.dart';
import 'ding_painter.dart';
import 'iso_pen.dart';
import 'laub.dart';
import 'palette.dart';
import 'party_props.dart';
import 'stadtmoebel.dart';

/// Lichtquelle eines Props.
class PropLight {
  final double z;
  final Color color;
  final double radius;

  /// Flackern 0..1.
  final double flicker;

  const PropLight(this.z, this.color, this.radius, {this.flicker = 0});
}

/// Code-gezeichnete Möbel und Objekte. [paint] erzeugt den statischen Teil
/// (wird als Picture gecacht), [paintDynamic] animierte Teile (Flammen, Neon …).
class PropPainter {
  final ScenePalette pal;
  final String weather;

  /// Kulisse der Akte (`theme.backdrop`): Nur im Zug ist `seat` ein Zugsitz,
  /// sonst ein Sessel.
  final String kulisse;

  PropPainter(this.pal, {this.weather = 'none', this.schnee = false, this.kulisse = 'gleis'}) : _party = PartyProps(pal, kulisse: kulisse), _dinge = DingPainter(pal), _stadt = Stadtmoebel(pal, schnee: schnee);

  /// Draußen liegt Schnee oder Eis.
  final bool schnee;

  /// Im Herbst sind Bäume und Büsche bunt.
  bool get _herbst => weather == 'laub';

  final PartyProps _party;
  final DingPainter _dinge;
  final Stadtmoebel _stadt;

  static const _black = Color(0xFF000000);
  static const _white = Color(0xFFFFFFFF);
  static const _brass = Color(0xFFC8A24A);
  static const _darkMetal = Color(0xFF2B2C31);

  /// Haben animierte Teile.
  static const dynamicTypes = {'fireplace', 'candles', 'tv', 'vending', 'neon_sign', 'clock', 'lamp', 'party_brunnen'};

  /// Was sich an [p] bewegt: die Art, wenn seine Gestalt dieselben Teile hat,
  /// die Gestalt, wenn sie eigene mitbringt, sonst nichts.
  static String? regung(PropDef p) => switch (p.gestalt) {
        null => dynamicTypes.contains(p.type) ? p.type : null,
        'ofen' || 'jukebox' || 'pal_spieluhr' => p.gestalt,
        _ => null,
      };

  /// Bildfeld, in dem sich [p] von selbst regt (Flamme, Flimmern, Pendel);
  /// `null`, wenn das Ding stillsteht.
  static Rect? bewegtesFeld(PropDef? p) {
    final hoehen = switch (p == null ? null : regung(p)) {
      'ofen' => (0.3, 0.7),
      'jukebox' => (0.0, 1.3),
      'pal_spieluhr' => (0.84, 1.4),
      'fireplace' => (0.0, 0.5),
      'candles' => (0.4, 0.8),
      'tv' => (0.26, 0.62),
      'vending' => (0.38, 1.52),
      'neon_sign' => (0.44, 1.26),
      'clock' => (0.54, 1.24),
      'party_brunnen' => (0.1, 0.9),
      _ => null,
    };
    if (p == null || hoehen == null) return null;
    final (unten, oben) = hoehen;
    final t = Iso.tileBounds(p.x, p.y, oben, 3);
    return Rect.fromLTRB(t.left, t.top, t.right, t.bottom - unten * Iso.unitZ);
  }

  /// Höhe des oberen Rands (für Hotspot-Marker auf Props).
  static double topZ(PropDef p) {
    if (p.gestalt != null) return p.hoehe;
    final party = PartyProps.topZ(p.type);
    if (party != null) return party;
    switch (p.type) {
      case 'table':
        return 0.45;
      case 'desk':
        return 0.5;
      case 'counter':
        return 0.61;
      case 'bed':
        return 0.4;
      case 'pool_table':
        return 0.45;
      default:
        return p.spec.height;
    }
  }

  PropLight? light(PropDef p) {
    final custom = parseHex(p.color);
    switch (p.gestalt) {
      case 'kamera' || 'fernrohr' || 'muenzfernrohr' || 'party_kamin':
        return null;
      case 'ofen':
        return const PropLight(0.5, Color(0xFFFF8A3A), 2.6, flicker: 0.4);
      case 'jukebox':
        return const PropLight(0.9, Color(0xFFFF9CCB), 2.4, flicker: 0.12);
      case 'pal_kandelaber':
        return PropLight(1.4, mix(pal.light, const Color(0xFFFFB050), 0.35), 3.6, flicker: 0.16);
      case 'pal_leuchter' || 'pal_stundenkerze' || 'pal_schminke':
        return PropLight(1.0, mix(pal.light, const Color(0xFFFFB050), 0.35), 2.5, flicker: 0.2);
      case 'pal_spieluhr':
        return const PropLight(1.1, Color(0xFFFFD79A), 2.2, flicker: 0.05);
      case 'stadt_kandelaber':
        return PropLight(Stadtmoebel.lampenhoehe, mix(pal.light, const Color(0xFFFFE2A8), 0.4), 4.0, flicker: 0.03);
      case 'scheinwerfer':
        return const PropLight(1.27, Color(0xFFFFF0CC), 3.2, flicker: 0.02);
      case 'brunnen_geleucht':
        return PropLight(1.05, mix(pal.light, const Color(0xFFFFE2A8), 0.3), 3.0, flicker: 0.04);
    }
    switch (p.type) {
      case 'becken':
        // Im Schrebergarten leuchten kleine Lampen am Rand, auch über dem Eis.
        if (p.gestalt != null) return p.x.isOdd && p.y.isEven ? const PropLight(0, Color(0xFF9FDCF6), 2.6, flicker: 0.08) : null;
        // Unterwasserlampen: jede dritte Kachel in jeder zweiten Reihe.
        return p.x % 3 == 1 && p.y.isEven ? const PropLight(0, Color(0xFF6FE6E0), 2.5, flicker: 0.12) : null;
      case 'fireplace':
        return const PropLight(0.3, Color(0xFFFF8A3A), 3.2, flicker: 0.5);
      case 'lamp':
        return PropLight(1.15, pal.light, 2.8, flicker: 0.05);
      case 'candles':
        return PropLight(0.45, mix(pal.light, const Color(0xFFFFB050), 0.4), 2.0, flicker: 0.4);
      case 'tv':
        return const PropLight(0.45, Color(0xFF8FB4FF), 1.8, flicker: 0.6);
      case 'vending':
        return PropLight(0.9, mix(custom ?? const Color(0xFFE8F0FF), _white, 0.5), 2.2, flicker: 0.1);
      case 'neon_sign':
        return PropLight(0.85, custom ?? pal.accent, 2.6, flicker: 0.25);
      case 'party_laterne':
        return PropLight(1.85, mix(pal.light, const Color(0xFFFFE2A8), 0.3), 3.0, flicker: 0.06);
      default:
        return p.spec.light ? PropLight(p.spec.height * 0.7, pal.light, 2.0) : null;
    }
  }

  /// Möbel aus Holz: Ihre Flächen zeigen Maserung.
  static const _holz = {
    'table', 'chair', 'desk', 'bookshelf', 'cabinet', 'wardrobe', 'clock', 'crate', 'counter', 'bed', //
    'party_tafel', 'party_buffet', 'party_theke', 'party_anrichte',
  };

  /// [rueck]: Sitzmöbel von hinten, die Lehne zum Betrachter (Blick nach
  /// Norden, mit [east] nach Westen). [offen]: Unterlage für ein geöffnetes
  /// Möbel (`DingOeffnung`), ohne das, was auf dem Deckel steht.
  /// Siehe [DingPainter.bewegt].
  void paintBewegt(Canvas c, PropDef p, double t, {bool east = false, bool anfang = true, bool ende = true}) =>
      _dinge.bewegt(IsoPen(c, p.x.toDouble(), p.y.toDouble(), east: east), p, t, anfang: anfang, ende: ende);

  void paint(Canvas c, PropDef p, {bool east = false, bool rueck = false, Anschluss reihe = Anschluss.allein, bool offen = false}) {
    final pen = IsoPen(c, p.x.toDouble(), p.y.toDouble(), east: east)..maserung = _holz.contains(p.type);
    final custom = parseHex(p.color);
    final rng = Rng((p.x * 7919 + p.y * 104729 + p.type.hashCode) & 0x7fffffff);
    if (p.gestalt != null && _gestalt(pen, p, custom, rng, rueck: rueck, offen: offen)) return;
    if (p.type.startsWith('party_') && _party.paint(pen, p, reihe: reihe)) return;
    switch (p.type) {
      case 'table':
        _table(pen, custom, rng);
      case 'chair':
        rueck ? _chairRueck(pen, custom) : _chair(pen, custom);
      case 'armchair' when rueck:
        _polsterRueck(pen, custom ?? pal.fabric, 0.12, 0.88, 0.8, 0.52, 0.17);
      case 'armchair':
        _armchair(pen, custom);
      case 'sofa' when rueck:
        _polsterRueck(pen, custom ?? mix(const Color(0xFF2F5A45), pal.fabric, 0.15), 0.03, 0.97, 0.7, 0.46, 0.14);
      case 'sofa':
        _sofa(pen, custom);
      case 'bed':
        _bed(pen, custom);
      case 'desk':
        _desk(pen, custom);
      case 'bookshelf':
        _bookshelf(pen, custom, rng);
      case 'cabinet':
        _cabinet(pen, custom, rng);
      case 'wardrobe':
        _wardrobe(pen, custom);
      case 'piano':
        _piano(pen, custom, kerzen: !offen);
      case 'fireplace':
        _fireplace(pen, custom);
      case 'plant':
        _plant(pen, custom, rng);
      case 'lamp':
        _lamp(pen, custom);
      case 'clock':
        _clock(pen, custom);
      case 'crate':
        _crate(pen, custom, p.spec.height);
      case 'barrel' when kulisse == 'motel':
        _dinge.blechtonne(pen, custom ?? const [Color(0xFF3F6B7C), Color(0xFF8A4A3A), Color(0xFF6B7274)][(p.x * 5 + p.y) % 3]);
      case 'barrel':
        _barrel(pen, custom);
      case 'bathtub':
        _bathtub(pen, custom);
      case 'sink':
        _sink(pen, custom);
      case 'toilet':
        _toilet(pen, custom);
      case 'counter':
        _counter(pen, custom, rng);
      case 'stove':
        _stove(pen, custom);
      case 'fridge':
        _fridge(pen, custom);
      case 'seat' when kulisse != 'gleis':
        rueck ? _polsterRueck(pen, custom ?? pal.fabric, 0.12, 0.88, 0.8, 0.52, 0.17) : _armchair(pen, custom);
      case 'seat' when rueck:
        _seatRueck(pen, custom);
      case 'seat':
        _seat(pen, custom);
      case 'luggage':
        _luggage(pen, custom);
      case 'statue':
        // Auf dem Platz steht Sandstein, kein weißer Marmor.
        _statue(pen, custom ?? (kulisse == 'altstadt' ? const Color(0xFF938F83) : null));
      case 'vending':
        _vending(pen, custom, rng);
      case 'neon_sign':
        _neonBoard(pen);
      case 'pool_table':
        _poolTable(pen, custom, rng);
      case 'bar_stool':
        _barStool(pen, custom);
      case 'tv':
        _tv(pen, custom);
      case 'bush':
        _bush(pen, custom, rng);
      case 'tree':
        _tree(pen, custom, rng);
      case 'car':
        _car(pen, custom ?? _lacke[(p.x ~/ 3 + p.y) % _lacke.length], const [_Wagen.limousine, _Wagen.kombi, _Wagen.kugel, _Wagen.limousine][(p.x * 3 + p.y) % 4]);
      case 'candles':
        _candlesStatic(pen);
      default:
        _crate(pen, custom ?? pal.wood, math.max(0.2, p.spec.height));
    }
  }

  /// Zeichnet [p] so, wie es heißt; `false`, wenn die Art genügt.
  bool _gestalt(IsoPen pen, PropDef p, Color? custom, Rng rng, {bool rueck = false, bool offen = false}) {
    final g = p.gestalt!;
    if (g.startsWith('stadt_')) return _stadt.paint(pen, g, rng);
    if (g.startsWith('party_')) return _party.paint(pen, PropDef(type: g, x: p.x, y: p.y));
    switch (g) {
      case 'rosen':
        _bush(pen, custom, rng, rosen: true);
      case 'buchs':
        _party.paint(pen, PropDef(type: 'party_hecke', x: p.x, y: p.y));
      case 'kahler_baum':
        _kahlerBaum(pen, rng);
      case 'lieferwagen':
        _car(pen, custom ?? const Color(0xFF8FA39A), _Wagen.lieferwagen);
      case 'klavier_rekorder':
        _piano(pen, custom);
        _dinge.rekorder(pen);
      default:
        pen.maserung = !_blech.contains(g);
        return _dinge.paint(pen, p, custom, rueck: rueck, offen: offen);
    }
    return true;
  }

  /// Gestalten aus Blech, Kunststoff oder Stein: ohne Maserung.
  static const _blech = {
    'telefonzelle', 'sonnenliege', 'muellcontainer', 'aktenschrank', 'tresor', 'waschmaschine', 'trockner', 'buegeltisch', //
    'dinertheke', 'ofen', 'schrankkoffer', 'ueberseekoffer', 'tiefkuehltruhe', 'sicherungskasten', 'getraenkekisten', 'kamera', //
    'pult', 'tonband', 'scheinwerfer', 'uebertragungswagen', 'lieferwagen', 'generator', 'wasserkanister', 'feldbett', //
    'bienenkasten', 'drahtbaum', 'deckensessel', 'stuhlstapel', 'plane', 'briefkaesten', 'briefkasten_gelb', 'regentonne', 'dusche', 'lehmofen', 'kuchentisch', //
    'steinkasten', 'steinwaechter', 'steintuer', 'bildwand', 'schubkarre', 'schuttwagen', 'schlaflager', 'zeitungen', 'tuchkasten', //
    'frisierstuhl', 'rasenmaeher', 'bueste', 'bueste_schal', 'bueste_nasenlos', 'kachelofen', 'heizkessel', 'fahrstuhl', 'umzugskisten', 'zettelkuehlschrank', //
    'hebelbank', 'rollenbahn', 'frachtwaage', 'basskasten', 'seilrad', 'gondel', //
    'theatersitze', 'theatervorhang', 'himmelwand', 'pausengong', 'hollebett', 'christbaum', 'skelett', 'werkzeugschrank', 'schliessfaecher', //
    'rettungsring', 'hafenpoller', 'fischkiste', 'teppichstapel', 'schneehaufen', 'fahrrad_montage', 'muenzfernrohr', 'schiffsdiesel', 'schwanenhals', 'sackkarre', 'ladeluke', //
    'maschinenklappe', 'pegeluhr', 'postkartenstaender', 'schiffsschraube', 'positionslampe_gruen', 'positionslampe_rot',
  };

  // --- Möbel ---------------------------------------------------------------

  void _legs(IsoPen pen, double u0, double v0, double u1, double v1, double z, Color col, [double s = 0.05]) {
    for (final (u, v) in [(u0, v0), (u1, v0), (u0, v1), (u1, v1)]) {
      pen.part(u, v, () => pen.box(u, v, u + s, v + s, 0, z, col));
    }
    pen.flush();
  }

  void _table(IsoPen pen, Color? custom, Rng rng) {
    final wood = custom ?? pal.wood;
    _legs(pen, 0.13, 0.17, 0.82, 0.78, 0.39, pal.darkWood);
    // Zarge unter der Platte
    pen.box(0.14, 0.18, 0.86, 0.82, 0.31, 0.38, shade(pal.darkWood, 0.12), drawTop: false);
    pen.box(0.07, 0.11, 0.93, 0.89, 0.38, 0.45, wood, edge: withAlpha(shade(wood, 0.35), 0.6));
    const z = 0.451;
    final stoff = mix(pal.text, wood, 0.42);
    pen.topRect(0.32, 0.11, 0.68, 0.89, z, pen.fill(stoff));
    for (final u in const [0.345, 0.655]) {
      pen.c.drawLine(pen.p(u, 0.11, z), pen.p(u, 0.89, z), pen.stroke(withAlpha(pal.trim, 0.7), 0.8));
    }
    // Der Läufer hängt vorn über die Kante, mit Fransen.
    pen.frontRect(0.32, 0.68, 0.33, z, 0.895, pen.fill(shade(stoff, -0.16)));
    for (var i = 0; i <= 8; i++) {
      final o = pen.p(0.325 + i * 0.0435, 0.895, 0.33);
      pen.c.drawLine(o, o.translate(0, 1.8), pen.stroke(withAlpha(stoff, 0.9), 0.6));
    }
    switch (rng.nextInt(3)) {
      case 0:
        // Vase mit kleinem Strauß
        pen.cylinder(0.5, 0.5, 0.045, z, 0.56, pal.porcelain, rTop: 0.06);
        pen.cylinder(0.5, 0.5, 0.06, 0.56, 0.61, pal.porcelain, rTop: 0.035);
        final o = pen.p(0.5, 0.5, 0.61);
        for (var i = 0; i < 7; i++) {
          final a = -math.pi * (0.08 + i * 0.14);
          final k = o + Offset(math.cos(a) * 5.4, math.sin(a) * (6.2 + (i.isOdd ? 2 : 0)));
          pen.c.drawLine(o, k, pen.stroke(const Color(0xFF41603A), 1));
          pen.c.drawCircle(k, 1.9, pen.fill(mix(pal.danger, _white, i.isOdd ? 0.45 : 0.12)));
          pen.c.drawCircle(k.translate(-0.4, -0.5), 0.7, pen.fill(withAlpha(_white, 0.45)));
        }
      case 1:
        // Teller mit Tasse, daneben zwei Bücher
        pen.oval(0.44, 0.4, z, 0.1, pen.fill(shade(pal.porcelain, -0.12)));
        pen.oval(0.44, 0.4, z + 0.008, 0.075, pen.fill(pal.porcelain));
        pen.cylinder(0.44, 0.4, 0.034, z + 0.01, z + 0.075, pal.porcelain, rTop: 0.045, top: const Color(0xFF5A3A22));
        pen.box(0.46, 0.6, 0.66, 0.76, z, z + 0.04, shade(pal.danger, -0.2), south: const Color(0xFFD8CDB4), top: shade(pal.danger, -0.1));
        pen.box(0.48, 0.61, 0.65, 0.74, z + 0.04, z + 0.075, const Color(0xFF2F4A5A), south: const Color(0xFFD8CDB4), top: const Color(0xFF3B5C70));
      default:
        // Kerzenleuchter
        pen.cylinder(0.5, 0.5, 0.075, z, z + 0.02, _brass);
        pen.cylinder(0.5, 0.5, 0.022, z + 0.02, z + 0.13, _brass);
        pen.cylinder(0.5, 0.5, 0.045, z + 0.12, z + 0.145, _brass);
        pen.cylinder(0.5, 0.5, 0.024, z + 0.145, z + 0.27, const Color(0xFFEDE3C8));
        pen.c.drawLine(pen.p(0.5, 0.5, z + 0.27), pen.p(0.5, 0.5, z + 0.3), pen.stroke(const Color(0xFF2A211A), 0.8));
    }
  }

  void _chair(IsoPen pen, Color? custom) {
    final wood = pal.wood;
    final fab = custom ?? pal.fabric;
    // Hintere Beine laufen als Pfosten in die Lehne, vorne kurze Beine mit Steg.
    for (final (u, v) in const [(0.2, 0.2), (0.74, 0.2), (0.22, 0.74), (0.73, 0.74)]) {
      pen.part(u, v, () => pen.box(u, v, u + 0.055, v + 0.055, 0, 0.27, pal.darkWood));
    }
    pen.flush();
    pen.box(0.26, 0.755, 0.74, 0.785, 0.1, 0.125, pal.darkWood);
    pen.box(0.19, 0.19, 0.25, 0.26, 0.3, 0.84, wood);
    pen.box(0.75, 0.19, 0.81, 0.26, 0.3, 0.84, wood);
    pen.box(0.25, 0.2, 0.75, 0.25, 0.42, 0.78, shade(wood, -0.12));
    pen.onFront(0.255, () {
      final c = pen.c;
      final feld = RRect.fromRectAndRadius(const Rect.fromLTRB(0.29, 0.44, 0.71, 0.73), const Radius.circular(0.05));
      c.drawRRect(feld, Paint()..shader = Gradient.linear(const Offset(0.29, 0.73), const Offset(0.71, 0.44), [shade(fab, 0.14), shade(fab, -0.16), shade(fab, -0.3)], const [0, 0.6, 1]));
      c.drawRRect(feld.deflate(0.02), Paint()
        ..color = withAlpha(pal.trim, 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012);
      for (final (u, z) in const [(0.4, 0.64), (0.6, 0.64), (0.5, 0.54)]) {
        c.drawCircle(Offset(u, z), 0.013, Paint()..color = withAlpha(shade(fab, -0.6), 0.8));
      }
      // Geschwungener Abschluss der Lehne.
      final holm = Path()
        ..moveTo(0.17, 0.78)
        ..quadraticBezierTo(0.2, 0.86, 0.32, 0.85)
        ..quadraticBezierTo(0.5, 0.95, 0.68, 0.85)
        ..quadraticBezierTo(0.8, 0.86, 0.83, 0.78)
        ..close();
      c.drawPath(holm, Paint()..color = shade(wood, 0.1));
      c.drawPath(holm, Paint()
        ..color = withAlpha(shade(wood, 0.5), 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.014);
    });
    pen.box(0.17, 0.24, 0.83, 0.82, 0.25, 0.29, wood);
    pen.box(0.19, 0.26, 0.81, 0.8, 0.29, 0.35, fab, edge: withAlpha(shade(fab, 0.35), 0.55));
    pen.oval(0.48, 0.5, 0.351, 0.2, Paint()..color = withAlpha(shade(fab, 0.5), 0.12));
  }

  /// Stuhl von hinten: Die Lehne steht vorn und zeigt ihre Rückseite.
  void _chairRueck(IsoPen pen, Color? custom) {
    final wood = pal.wood;
    final fab = custom ?? pal.fabric;
    for (final (u, v) in const [(0.22, 0.2), (0.73, 0.2), (0.2, 0.75), (0.745, 0.75)]) {
      pen.part(u, v, () => pen.box(u, v, u + 0.055, v + 0.055, 0, 0.27, pal.darkWood));
    }
    pen.flush();
    pen.box(0.17, 0.2, 0.83, 0.8, 0.25, 0.29, wood);
    pen.box(0.19, 0.22, 0.81, 0.77, 0.29, 0.35, fab, edge: withAlpha(shade(fab, 0.35), 0.55));
    pen.box(0.19, 0.75, 0.25, 0.82, 0.27, 0.84, wood);
    pen.box(0.25, 0.76, 0.75, 0.81, 0.42, 0.78, shade(wood, -0.08));
    pen.box(0.75, 0.75, 0.81, 0.82, 0.27, 0.84, wood);
    pen.onFront(0.82, () {
      final c = pen.c;
      final feld = RRect.fromRectAndRadius(const Rect.fromLTRB(0.29, 0.45, 0.71, 0.73), const Radius.circular(0.05));
      c.drawRRect(feld, Paint()..shader = Gradient.linear(const Offset(0.29, 0.73), const Offset(0.71, 0.45), [shade(wood, -0.18), shade(wood, -0.42)]));
      c.drawRRect(feld, Paint()
        ..color = withAlpha(shade(wood, 0.45), 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012);
      // Drei Zierstäbe
      for (final u in const [0.4, 0.5, 0.6]) {
        c.drawLine(Offset(u, 0.47), Offset(u, 0.71), Paint()
          ..color = shade(wood, 0.06)
          ..strokeWidth = 0.028);
      }
      final holm = Path()
        ..moveTo(0.17, 0.78)
        ..quadraticBezierTo(0.2, 0.86, 0.32, 0.85)
        ..quadraticBezierTo(0.5, 0.95, 0.68, 0.85)
        ..quadraticBezierTo(0.8, 0.86, 0.83, 0.78)
        ..close();
      c.drawPath(holm, Paint()..color = shade(wood, 0.04));
      c.drawPath(holm, Paint()
        ..color = withAlpha(shade(wood, 0.5), 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.014);
    });
  }

  /// Sessel oder Sofa von hinten, zwischen [u0] und [u1].
  void _polsterRueck(IsoPen pen, Color fab, double u0, double u1, double lehne, double arm, double armBreit) {
    pen.box(u0, 0.1, u1, 0.84, 0.04, 0.3, shade(fab, -0.1));
    final a0 = math.max(0.02, u0 - 0.04), a1 = math.min(0.98, u1 + 0.04);
    pen.box(a0, 0.08, a0 + armBreit, 0.74, 0.28, arm, fab);
    pen.box(a0 + armBreit, 0.1, a1 - armBreit, 0.7, 0.28, 0.37, shade(fab, 0.08));
    pen.box(a1 - armBreit, 0.08, a1, 0.74, 0.28, arm, fab);
    pen.box(u0, 0.7, u1, 0.9, 0.05, lehne, shade(fab, -0.04), edge: withAlpha(shade(fab, 0.3), 0.4));
    pen.onFront(0.9, () {
      final c = pen.c;
      final keder = Paint()
        ..color = withAlpha(shade(fab, -0.5), 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(u0 + 0.04, 0.12, u1 - 0.04, lehne - 0.05), const Radius.circular(0.04)), keder);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(u0 + 0.05, 0.11, u1 - 0.03, lehne - 0.06), const Radius.circular(0.04)), keder..color = withAlpha(shade(fab, 0.4), 0.22));
      // Leiste mit Ziernägeln am Boden
      c.drawRect(Rect.fromLTRB(u0, 0.05, u1, 0.085), Paint()..color = pal.darkWood);
      for (var u = u0 + 0.04; u < u1 - 0.02; u += 0.07) {
        c.drawCircle(Offset(u, 0.1), 0.009, Paint()..color = _brass);
      }
    });
  }

  void _armchair(IsoPen pen, Color? custom) {
    final fab = custom ?? pal.fabric;
    pen.box(0.12, 0.16, 0.88, 0.9, 0.04, 0.3, shade(fab, -0.08));
    pen.box(0.12, 0.1, 0.88, 0.3, 0.3, 0.8, shade(fab, -0.04), edge: withAlpha(shade(fab, 0.3), 0.4));
    pen.part(0.17, 0.6, () => pen.box(0.08, 0.24, 0.25, 0.92, 0.3, 0.52, fab));
    pen.part(0.5, 0.6, () => pen.box(0.25, 0.3, 0.75, 0.9, 0.3, 0.38, shade(fab, 0.08)));
    pen.part(0.83, 0.6, () => pen.box(0.75, 0.24, 0.92, 0.92, 0.3, 0.52, fab));
    pen.flush();
    // Knöpfe
    pen.onFront(0.3, () {
      final b = Paint()..color = shade(fab, -0.35);
      for (final u in [0.35, 0.5, 0.65]) {
        pen.c.drawCircle(Offset(u, 0.62), 0.018, b);
      }
    });
  }

  void _sofa(IsoPen pen, Color? custom) {
    final fab = custom ?? mix(const Color(0xFF2F5A45), pal.fabric, 0.15);
    pen.box(0.03, 0.2, 0.97, 0.9, 0.04, 0.28, shade(fab, -0.1));
    pen.box(0.03, 0.12, 0.97, 0.34, 0.28, 0.7, shade(fab, -0.03), edge: withAlpha(shade(fab, 0.3), 0.35));
    pen.part(0.09, 0.6, () => pen.box(0.02, 0.26, 0.16, 0.92, 0.28, 0.46, fab));
    pen.part(0.32, 0.6, () => pen.box(0.16, 0.34, 0.5, 0.88, 0.28, 0.36, shade(fab, 0.08)));
    pen.part(0.67, 0.6, () => pen.box(0.5, 0.34, 0.84, 0.88, 0.28, 0.36, shade(fab, 0.06)));
    pen.part(0.91, 0.6, () => pen.box(0.84, 0.26, 0.98, 0.92, 0.28, 0.46, fab));
    pen.flush();
    pen.onFront(0.34, () {
      final b = Paint()..color = shade(fab, -0.35);
      for (final u in [0.2, 0.4, 0.6, 0.8]) {
        pen.c.drawCircle(Offset(u, 0.56), 0.016, b);
      }
    });
  }

  /// Bett mit gepolstertem Kopfteil, Kissen und zurückgeschlagener Decke.
  void _bed(IsoPen pen, Color? custom) {
    final wood = pal.darkWood;
    final cover = custom ?? mix(pal.fabric, const Color(0xFF3A3F6A), 0.4);
    final c = pen.c;
    pen.box(0.05, 0.0, 0.95, 0.08, 0.04, 0.74, shade(wood, 0.1));
    pen.onFront(0.081, () {
      final holm = Path()
        ..moveTo(0.05, 0.72)
        ..quadraticBezierTo(0.5, 0.94, 0.95, 0.72)
        ..close();
      pen.c.drawPath(holm, Paint()..color = shade(wood, 0.16));
      pen.c.drawPath(holm, Paint()
        ..color = withAlpha(pal.trim, 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012);
      final feld = RRect.fromRectAndRadius(const Rect.fromLTRB(0.13, 0.36, 0.87, 0.72), const Radius.circular(0.05));
      pen.c.drawRRect(feld, Paint()..shader = Gradient.linear(const Offset(0.13, 0.72), const Offset(0.87, 0.36), [shade(cover, 0.1), shade(cover, -0.3)]));
      for (final (u, z) in const [(0.26, 0.62), (0.42, 0.62), (0.58, 0.62), (0.74, 0.62), (0.34, 0.5), (0.5, 0.5), (0.66, 0.5)]) {
        pen.c.drawCircle(Offset(u, z), 0.014, Paint()..color = withAlpha(shade(cover, -0.6), 0.8));
      }
    });
    pen.box(0.05, 0.06, 0.95, 0.98, 0.04, 0.2, wood);
    pen.box(0.07, 0.08, 0.93, 0.95, 0.2, 0.3, pal.porcelain);
    // Zwei Kissen mit Delle
    for (final (a, b) in const [(0.12, 0.49), (0.51, 0.88)]) {
      pen.box(a, 0.11, b, 0.31, 0.3, 0.38, shade(pal.porcelain, 0.05), edge: withAlpha(_white, 0.55));
      final m = pen.p((a + b) / 2, 0.21, 0.381);
      c.drawOval(Rect.fromCenter(center: m, width: 11, height: 5), Paint()..shader = Gradient.radial(m, 5.5, [withAlpha(shade(pal.porcelain, -0.4), 0.35), withAlpha(shade(pal.porcelain, -0.4), 0)]));
    }
    // Decke hängt seitlich über, oben ist das Laken umgeschlagen.
    pen.box(0.055, 0.36, 0.945, 0.965, 0.14, 0.36, cover);
    pen.topRect(0.055, 0.36, 0.945, 0.46, 0.361, pen.fill(shade(pal.porcelain, -0.04)));
    c.drawLine(pen.p(0.055, 0.46, 0.362), pen.p(0.945, 0.46, 0.362), pen.stroke(withAlpha(shade(cover, -0.5), 0.5), 0.8));
    // Steppmuster
    final naht = pen.stroke(withAlpha(shade(cover, -0.45), 0.4), 0.7);
    final glanz = pen.stroke(withAlpha(shade(cover, 0.5), 0.22), 0.6);
    for (var i = 1; i < 5; i++) {
      final u = 0.055 + 0.89 * i / 5;
      c.drawLine(pen.p(u, 0.47, 0.361), pen.p(u, 0.96, 0.361), naht);
      c.drawLine(pen.p(u + 0.015, 0.47, 0.361), pen.p(u + 0.015, 0.96, 0.361), glanz);
    }
    for (final v in const [0.6, 0.73, 0.86]) {
      c.drawLine(pen.p(0.06, v, 0.361), pen.p(0.94, v, 0.361), naht);
      c.drawLine(pen.p(0.06, v + 0.015, 0.361), pen.p(0.94, v + 0.015, 0.361), glanz);
    }
    pen.box(0.05, 0.955, 0.95, 1.0, 0.04, 0.4, shade(wood, 0.05), edge: withAlpha(pal.trim, 0.3));
  }

  void _desk(IsoPen pen, Color? custom) {
    final wood = custom ?? pal.wood;
    pen.part(0.89, 0.23, () => pen.box(0.86, 0.2, 0.92, 0.26, 0, 0.44, pal.darkWood));
    pen.part(0.24, 0.5, () {
      pen.box(0.06, 0.18, 0.42, 0.82, 0, 0.44, shade(wood, -0.06));
      final line = pen.stroke(shade(wood, -0.45), 0.8);
      for (final z in [0.15, 0.29]) {
        pen.c.drawLine(pen.p(0.06, 0.82, z), pen.p(0.42, 0.82, z), line);
      }
      for (final z in [0.08, 0.22, 0.36]) {
        pen.c.drawCircle(pen.p(0.24, 0.821, z), 1.2, pen.fill(_brass));
      }
    });
    pen.part(0.89, 0.79, () => pen.box(0.86, 0.76, 0.92, 0.82, 0, 0.44, pal.darkWood));
    pen.flush();
    pen.box(0.03, 0.13, 0.97, 0.87, 0.44, 0.5, wood, edge: withAlpha(shade(wood, 0.35), 0.6));
    pen.topRect(0.12, 0.5, 0.42, 0.78, 0.501, pen.fill(const Color(0xFF2E5B3E)));
    pen.topRect(0.5, 0.35, 0.8, 0.7, 0.502, pen.fill(const Color(0xFFE9E2CF)));
    pen.box(0.18, 0.22, 0.4, 0.42, 0.5, 0.56, mix(pal.fabric, _black, 0.2));
    pen.cylinder(0.62, 0.25, 0.035, 0.5, 0.55, const Color(0xFF151520));
    pen.cylinder(0.84, 0.28, 0.025, 0.5, 0.66, _brass);
    pen.cylinder(0.84, 0.28, 0.1, 0.66, 0.74, const Color(0xFF2F6B45), rTop: 0.05);
  }

  void _bookshelf(IsoPen pen, Color? custom, Rng rng) {
    final wood = custom ?? pal.darkWood;
    pen.box(0.02, 0.04, 0.98, 0.5, 0, 1.58, wood);
    const books = [
      Color(0xFF7A2430), Color(0xFF2F4A3A), Color(0xFF263A5C), Color(0xFF8C6A2C),
      Color(0xFF5A3A28), Color(0xFFCFC2A2), Color(0xFF4A2A4A), Color(0xFF1F2A2A),
    ];
    pen.onFront(0.5, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.07, 0.06, 0.93, 1.5), Paint()..color = shade(wood, -0.55));
      for (var k = 0; k < 4; k++) {
        final z0 = 0.09 + k * 0.36;
        var u = 0.09;
        while (u < 0.88) {
          final w = 0.035 + rng.nextDouble() * 0.04;
          if (u + w > 0.91) break;
          final h = 0.2 + rng.nextDouble() * 0.11;
          final col = books[rng.nextInt(books.length)];
          if (rng.chance(0.08)) {
            u += 0.05;
            continue;
          }
          c.drawRect(Rect.fromLTRB(u, z0, u + w, z0 + h), Paint()..color = col);
          c.drawRect(Rect.fromLTRB(u, z0 + h * 0.7, u + w, z0 + h * 0.76), Paint()..color = withAlpha(pal.trim, 0.55));
          c.drawRect(Rect.fromLTRB(u, z0, u + w * 0.25, z0 + h), Paint()..color = withAlpha(_white, 0.08));
          u += w + 0.004;
        }
        c.drawRect(Rect.fromLTRB(0.05, z0 - 0.035, 0.95, z0), Paint()..color = shade(wood, 0.12));
      }
    });
    pen.box(0.0, 0.02, 1.0, 0.54, 1.54, 1.62, shade(wood, 0.1), edge: withAlpha(pal.trim, 0.35));
  }

  /// Vitrine: oben Geschirr hinter Glas, unten Türen mit Füllungen.
  void _cabinet(IsoPen pen, Color? custom, Rng rng) {
    final wood = custom ?? pal.wood;
    pen.box(0.04, 0.08, 0.96, 0.62, 0.0, 0.07, shade(wood, -0.25));
    pen.box(0.06, 0.1, 0.94, 0.6, 0.07, 1.27, wood);
    pen.onFront(0.6, () {
      final c = pen.c;
      for (final (a, b) in const [(0.1, 0.485), (0.515, 0.9)]) {
        _fuellung(c, Rect.fromLTRB(a, 0.11, b, 0.5), wood);
      }
      // Schublade
      _fuellung(c, const Rect.fromLTRB(0.1, 0.53, 0.9, 0.62), wood);
      c.drawRect(const Rect.fromLTRB(0.1, 0.68, 0.9, 1.2), Paint()..shader = Gradient.linear(const Offset(0, 1.2), const Offset(0, 0.68), [shade(pal.glass, -0.45), shade(pal.glass, -0.1)]));
      const blau = Color(0xFF4A7AB0);
      c.save();
      c.clipRect(const Rect.fromLTRB(0.1, 0.66, 0.9, 1.2));
      for (final z in const [0.69, 0.865, 1.04]) {
        c.drawRect(Rect.fromLTRB(0.1, z - 0.018, 0.9, z), Paint()..color = shade(wood, 0.12));
        var u = 0.16;
        while (u < 0.84) {
          final art = rng.nextInt(4);
          final hell = Paint()..color = shade(pal.porcelain, -0.06);
          final rand = Paint()
            ..color = withAlpha(rng.chance(0.5) ? blau : pal.trim, 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.009;
          switch (art) {
            case 0:
              // Teller, hochkant angelehnt
              c.drawCircle(Offset(u + 0.05, z + 0.062), 0.06, hell);
              c.drawCircle(Offset(u + 0.05, z + 0.062), 0.042, rand);
              u += 0.14;
            case 1:
              // Tasse
              c.drawPath(
                Path()
                  ..moveTo(u, z + 0.065)
                  ..quadraticBezierTo(u + 0.005, z, u + 0.03, z)
                  ..quadraticBezierTo(u + 0.06, z, u + 0.065, z + 0.065)
                  ..close(),
                hell,
              );
              c.drawArc(Rect.fromCircle(center: Offset(u + 0.07, z + 0.036), radius: 0.018), -1.6, 3.2, false, rand);
              u += 0.12;
            case 2:
              // Kanne
              c.drawOval(Rect.fromLTRB(u, z, u + 0.1, z + 0.085), hell);
              c.drawRect(Rect.fromLTRB(u + 0.035, z + 0.08, u + 0.065, z + 0.1), hell);
              c.drawLine(Offset(u + 0.09, z + 0.03), Offset(u + 0.13, z + 0.08), hell..strokeWidth = 0.018);
              u += 0.17;
            default:
              // Tellerstapel
              for (var i = 0; i < 4; i++) {
                c.drawRect(Rect.fromLTRB(u, z + i * 0.014, u + 0.1, z + i * 0.014 + 0.009), Paint()..color = shade(pal.porcelain, i.isEven ? -0.05 : -0.2));
              }
              u += 0.14;
          }
        }
      }
      c.restore();
      final sprosse = Paint()
        ..color = shade(wood, -0.12)
        ..strokeWidth = 0.026;
      c.drawLine(const Offset(0.5, 0.67), const Offset(0.5, 1.21), sprosse);
      c.drawRect(const Rect.fromLTRB(0.1, 0.67, 0.9, 1.21), Paint()
        ..color = shade(wood, 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.022);
      for (final a in const [0.13, 0.54]) {
        c.drawPath(Path()..addPolygon([Offset(a, 1.18), Offset(a + 0.13, 1.18), Offset(a + 0.04, 0.7), Offset(a, 0.7)], true), Paint()..color = withAlpha(_white, 0.1));
      }
      for (final (u, z) in const [(0.455, 0.32), (0.545, 0.32), (0.32, 0.575), (0.68, 0.575), (0.47, 0.92), (0.53, 0.92)]) {
        c.drawCircle(Offset(u, z), 0.016, Paint()..color = _brass);
      }
    });
    pen.box(0.03, 0.07, 0.97, 0.63, 1.25, 1.29, shade(wood, -0.06));
    pen.box(0.0, 0.04, 1.0, 0.66, 1.29, 1.34, shade(wood, 0.12), edge: withAlpha(pal.trim, 0.35));
  }

  /// Vertiefte Füllung einer Holztür mit Licht- und Schattenkante.
  void _fuellung(Canvas c, Rect r, Color wood) {
    final d = math.min(0.035, r.shortestSide * 0.2);
    c.drawRect(r, Paint()..color = shade(wood, 0.05));
    final innen = r.deflate(d);
    c.drawRect(innen, Paint()..shader = Gradient.linear(innen.bottomLeft, innen.topRight, [shade(wood, -0.26), shade(wood, -0.06)]));
    final dunkel = Paint()
      ..color = withAlpha(shade(wood, -0.7), 0.7)
      ..strokeWidth = 0.012;
    final hell = Paint()
      ..color = withAlpha(shade(wood, 0.55), 0.45)
      ..strokeWidth = 0.01;
    // In der Wandebene zeigt z nach oben: `bottom` ist die Oberkante im Bild.
    c.drawLine(innen.bottomLeft, innen.bottomRight, dunkel);
    c.drawLine(innen.topLeft, innen.bottomLeft, dunkel);
    c.drawLine(innen.topLeft, innen.topRight, hell);
    c.drawLine(innen.topRight, innen.bottomRight, hell);
    c.drawRect(r, Paint()
      ..color = withAlpha(shade(wood, -0.6), 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.009);
  }

  /// Kleiderschrank mit Kranz, Spiegel in der rechten Tür und Messinggriffen.
  void _wardrobe(IsoPen pen, Color? custom) {
    final wood = custom ?? pal.wood;
    _legs(pen, 0.06, 0.1, 0.88, 0.58, 0.05, pal.darkWood, 0.06);
    pen.box(0.03, 0.06, 0.97, 0.66, 0.04, 1.64, wood);
    pen.onFront(0.66, () {
      final c = pen.c;
      // Unten zwei Schubladen, darüber die Türen.
      for (final (a, b) in const [(0.07, 0.485), (0.515, 0.93)]) {
        _fuellung(c, Rect.fromLTRB(a, 0.09, b, 0.3), wood);
        c.drawOval(Rect.fromCenter(center: Offset((a + b) / 2, 0.2), width: 0.09, height: 0.026), Paint()..color = _brass);
      }
      _fuellung(c, const Rect.fromLTRB(0.07, 0.35, 0.485, 0.86), wood);
      _fuellung(c, const Rect.fromLTRB(0.07, 0.9, 0.485, 1.55), wood);
      const tuer = Rect.fromLTRB(0.515, 0.35, 0.93, 1.55);
      _fuellung(c, tuer, wood);
      final spiegel = Path()
        ..moveTo(0.57, 0.42)
        ..lineTo(0.57, 1.36)
        ..quadraticBezierTo(0.7225, 1.6, 0.875, 1.36)
        ..lineTo(0.875, 0.42)
        ..close();
      c.drawPath(spiegel, Paint()..shader = Gradient.linear(const Offset(0.57, 1.5), const Offset(0.875, 0.42), const [Color(0xFFA9B9C4), Color(0xFF55626D), Color(0xFF8595A1), Color(0xFF46525C)], const [0, 0.42, 0.62, 1]));
      c.drawPath(spiegel, Paint()
        ..color = shade(_brass, -0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.02);
      c.save();
      c.clipPath(spiegel);
      final licht = Paint()..color = withAlpha(_white, 0.16);
      c.drawPath(Path()..addPolygon(const [Offset(0.57, 1.3), Offset(0.57, 1.05), Offset(0.88, 1.42), Offset(0.88, 1.6)], true), licht);
      c.drawPath(Path()..addPolygon(const [Offset(0.57, 0.98), Offset(0.57, 0.92), Offset(0.88, 1.28), Offset(0.88, 1.35)], true), licht);
      c.restore();
      c.drawLine(const Offset(0.5, 0.33), const Offset(0.5, 1.58), Paint()
        ..color = shade(wood, -0.6)
        ..strokeWidth = 0.014);
      for (final u in const [0.462, 0.538]) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(u - 0.012, 0.86, u + 0.012, 1.02), const Radius.circular(0.012)), Paint()..color = _brass);
      }
    });
    pen.box(0.015, 0.045, 0.985, 0.675, 1.62, 1.66, shade(wood, -0.08));
    pen.box(-0.01, 0.02, 1.01, 0.7, 1.66, 1.73, shade(wood, 0.12), edge: withAlpha(pal.trim, 0.35));
  }

  void _piano(IsoPen pen, Color? custom, {bool kerzen = true}) {
    final black = custom ?? const Color(0xFF17151A);
    pen.part(0.1, 0.6, () => pen.box(0.08, 0.52, 0.14, 0.7, 0, 0.42, black));
    pen.part(0.9, 0.6, () => pen.box(0.86, 0.52, 0.92, 0.7, 0, 0.42, black));
    pen.flush();
    pen.box(0.04, 0.08, 0.96, 0.52, 0.04, 0.82, black, top: shade(black, 0.15), edge: withAlpha(_white, 0.25));
    pen.onFront(0.52, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.3, 0.56, 0.7, 0.74), Paint()..color = const Color(0xFFE8DFC8));
      final l = Paint()
        ..color = const Color(0x55302010)
        ..strokeWidth = 0.008;
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(0.33, 0.6 + i * 0.035), Offset(0.67, 0.6 + i * 0.035), l);
      }
      c.drawRect(const Rect.fromLTRB(0.1, 0.12, 0.9, 0.36), Paint()
        ..color = withAlpha(_white, 0.06)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.01);
    });
    pen.box(0.05, 0.52, 0.95, 0.74, 0.42, 0.49, black);
    pen.topRect(0.08, 0.54, 0.92, 0.72, 0.491, pen.fill(const Color(0xFFEDE6D4)));
    final k = pen.fill(const Color(0xFF111014));
    for (var i = 0; i < 16; i++) {
      if (i % 7 == 2 || i % 7 == 6) continue;
      final u = 0.1 + i * 0.051;
      pen.topRect(u, 0.54, u + 0.026, 0.63, 0.492, k);
    }
    for (final u in kerzen ? const [0.14, 0.86] : const <double>[]) {
      pen.cylinder(u, 0.3, 0.03, 0.82, 0.86, _brass);
      pen.cylinder(u, 0.3, 0.018, 0.86, 0.98, const Color(0xFFEDE3C8));
    }
  }

  void _fireplace(IsoPen pen, Color? custom) {
    final stone = custom ?? mix(pal.wall, const Color(0xFF6B5E55), 0.55);
    pen.box(0.0, 0.04, 1.0, 0.55, 0, 1.0, stone);
    pen.quader(0, 0.04, 1, 0.55, 0, 0.98, stone, Rng(pen.ox.toInt() * 37 + pen.oy.toInt() * 11 + 3), lage: 0.14, stein: 0.27);
    pen.box(-0.04, 0.5, 1.04, 0.72, 0, 0.035, shade(stone, -0.12));
    pen.onFront(0.55, () {
      final c = pen.c;
      final arch = Path()
        ..moveTo(0.2, 0)
        ..lineTo(0.2, 0.44)
        ..quadraticBezierTo(0.5, 0.66, 0.8, 0.44)
        ..lineTo(0.8, 0)
        ..close();
      c.drawPath(arch, Paint()..color = shade(stone, -0.3));
      final inner = Path()
        ..moveTo(0.25, 0)
        ..lineTo(0.25, 0.42)
        ..quadraticBezierTo(0.5, 0.6, 0.75, 0.42)
        ..lineTo(0.75, 0)
        ..close();
      c.drawPath(inner, Paint()..color = const Color(0xFF0E0806));
      c.drawPath(
        inner,
        Paint()
          ..shader = Gradient.linear(const Offset(0.5, 0), const Offset(0.5, 0.5), [const Color(0xCCB0441A), const Color(0x00B0441A)]),
      );
      // Bogensteine und Schlussstein
      final fuge = Paint()
        ..color = withAlpha(shade(stone, -0.7), 0.7)
        ..strokeWidth = 0.012;
      for (final z in const [0.11, 0.22, 0.33, 0.44]) {
        c.drawLine(Offset(0.2, z), Offset(0.25, z), fuge);
        c.drawLine(Offset(0.75, z), Offset(0.8, z), fuge);
      }
      for (final (x0, z0, x1, z1) in const [(0.32, 0.525, 0.34, 0.475), (0.42, 0.555, 0.43, 0.5), (0.58, 0.555, 0.57, 0.5), (0.68, 0.525, 0.66, 0.475)]) {
        c.drawLine(Offset(x0, z0), Offset(x1, z1), fuge);
      }
      c.drawPath(Path()..addPolygon(const [Offset(0.45, 0.6), Offset(0.55, 0.6), Offset(0.53, 0.5), Offset(0.47, 0.5)], true), Paint()..color = shade(stone, 0.14));
      // Glutbett, Scheite über Kreuz und eiserne Böcke
      c.drawOval(const Rect.fromLTRB(0.28, -0.03, 0.72, 0.08), Paint()..color = const Color(0xFF7A2A10));
      void scheit(Offset a, Offset b) {
        c.drawLine(a, b, Paint()
          ..color = const Color(0xFF1E120B)
          ..strokeWidth = 0.062
          ..strokeCap = StrokeCap.round);
        c.drawLine(a, b, Paint()
          ..color = const Color(0xFF4E3220)
          ..strokeWidth = 0.044
          ..strokeCap = StrokeCap.round);
        c.drawCircle(b, 0.02, Paint()..color = const Color(0xFFB98A5A));
      }

      scheit(const Offset(0.66, 0.05), const Offset(0.33, 0.05));
      scheit(const Offset(0.36, 0.1), const Offset(0.66, 0.12));
      scheit(const Offset(0.62, 0.15), const Offset(0.42, 0.17));
      final bock = Paint()
        ..color = const Color(0xFF17181B)
        ..strokeWidth = 0.022;
      for (final u in const [0.3, 0.7]) {
        c.drawLine(Offset(u, 0), Offset(u, 0.2), bock);
        c.drawCircle(Offset(u, 0.21), 0.02, Paint()..color = _brass);
      }
    });
    pen.box(-0.03, 0.0, 1.03, 0.62, 0.98, 1.08, shade(stone, 0.18), edge: withAlpha(_white, 0.15));
    pen.box(0.12, 0.04, 0.88, 0.42, 1.08, 1.26, shade(stone, -0.06));
    for (final u in [0.12, 0.88]) {
      pen.cylinder(u, 0.35, 0.03, 1.08, 1.12, _brass);
      pen.cylinder(u, 0.35, 0.018, 1.12, 1.24, const Color(0xFFEDE3C8));
    }
    pen.box(0.42, 0.22, 0.58, 0.36, 1.08, 1.24, pal.darkWood);
    pen.onFront(0.36, () => pen.c.drawCircle(const Offset(0.5, 1.17), 0.05, Paint()..color = const Color(0xFFEDE3C8)));
  }

  /// Zimmerpflanze im Tontopf, je Standort eine von drei Arten.
  void _plant(IsoPen pen, Color? custom, Rng rng) {
    final leaf = custom ?? const Color(0xFF3C6B3A);
    const ton = Color(0xFF9A5434);
    pen.cylinder(0.5, 0.5, 0.2, 0, 0.03, shade(ton, -0.15));
    pen.cylinder(0.5, 0.5, 0.14, 0.03, 0.27, ton, rTop: 0.185);
    pen.cylinder(0.5, 0.5, 0.2, 0.25, 0.32, shade(ton, 0.06), top: shade(ton, -0.1));
    pen.oval(0.5, 0.5, 0.321, 0.165, pen.fill(const Color(0xFF2A1A10)));
    final base = pen.p(0.5, 0.5, 0.32);
    final c = pen.c;
    void blatt(Offset von, Offset bis, double breit, double bogen, Color f) {
      final d = bis - von;
      final n = Offset(-d.dy, d.dx) / math.max(1, d.distance);
      final mid = Offset.lerp(von, bis, 0.55)! + Offset(0, -bogen);
      final form = Path()
        ..moveTo(von.dx, von.dy)
        ..quadraticBezierTo(mid.dx + n.dx * breit, mid.dy + n.dy * breit, bis.dx, bis.dy)
        ..quadraticBezierTo(mid.dx - n.dx * breit, mid.dy - n.dy * breit, von.dx, von.dy)
        ..close();
      c.drawPath(form, pen.stroke(withAlpha(shade(f, -0.65), 0.6), 0.8));
      c.drawPath(form, Paint()..shader = Gradient.linear(von, bis, [shade(f, -0.35), f, shade(f, 0.22)], const [0, 0.55, 1]));
      final ader = Path()
        ..moveTo(von.dx, von.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, bis.dx, bis.dy);
      c.drawPath(ader, pen.stroke(withAlpha(shade(f, 0.45), 0.45), 0.5));
    }

    switch (rng.nextInt(3)) {
      case 0:
        // Farn: überhängende Wedel mit Fiedern.
        final wedel = [for (var i = 0; i < 11; i++) (i * math.pi * 2 / 11 + rng.nextDouble() * 0.4, 0.8 + rng.nextDouble() * 0.35)]
          ..sort((a, b) => math.sin(a.$1).compareTo(math.sin(b.$1)));
        for (final (a, l) in wedel) {
          final ende = base + Offset(math.cos(a) * 23 * l, math.sin(a) * 9 * l - 9 * l);
          final hoch = base + Offset(math.cos(a) * 11 * l, math.sin(a) * 4 * l - 27 * l);
          final f = shade(leaf, math.sin(a) * 0.16);
          Offset auf(double t) => Offset.lerp(Offset.lerp(base, hoch, t), Offset.lerp(hoch, ende, t), t)!;
          for (var i = 2; i <= 13; i++) {
            final t = i / 13, o = auf(t), r = auf(math.min(1, t + 0.05)) - auf(t - 0.05);
            final n = Offset(-r.dy, r.dx) / math.max(0.1, r.distance) * (5.2 * (1 - t * 0.75));
            final v = r / math.max(0.1, r.distance) * 2.2;
            c.drawLine(o, o + n + v, pen.stroke(shade(f, -0.12), 1.5));
            c.drawLine(o, o - n + v, pen.stroke(shade(f, 0.14), 1.5));
          }
          final stiel = Path()
            ..moveTo(base.dx, base.dy)
            ..quadraticBezierTo(hoch.dx, hoch.dy, ende.dx, ende.dy);
          c.drawPath(stiel, pen.stroke(shade(f, -0.35), 0.8));
        }
      case 1:
        // Gummibaum: Stamm mit großen, glänzenden Blättern.
        final spitze = base.translate(1.5, -30);
        c.drawLine(base, spitze, pen.stroke(const Color(0xFF4A3524), 2));
        final blaetter = [for (var i = 0; i < 13; i++) (i * 2.4 + rng.nextDouble() * 0.5, i / 12)]
          ..sort((a, b) => (math.sin(a.$1) + a.$2 * 0.4).compareTo(math.sin(b.$1) + b.$2 * 0.4));
        for (final (a, h) in blaetter) {
          final von = Offset.lerp(base.translate(0, -5), spitze, h)!;
          final l = 15.0 - h * 5;
          blatt(von, von + Offset(math.cos(a) * l, math.sin(a) * l * 0.4 - 5 - h * 5), 4.6, 2.5, shade(leaf, math.sin(a) * 0.14 - 0.08));
        }
      default:
        // Schwertförmige Blätter, leicht nach außen gebogen.
        final leaves = [for (var i = 0; i < 12; i++) (i * math.pi * 2 / 12 + rng.nextDouble() * 0.4, 0.75 + rng.nextDouble() * 0.45)]
          ..sort((a, b) => math.sin(a.$1).compareTo(math.sin(b.$1)));
        for (final (a, len) in leaves) {
          final front = math.sin(a);
          blatt(base, base + Offset(math.cos(a) * 20 * len, front * 8 * len - 27 * len + front * 4), 4.6, 5, shade(leaf, front * 0.18));
        }
    }
  }

  void _lamp(IsoPen pen, Color? custom) {
    final c = pen.c;
    pen.oval(0.5, 0.5, 0, 0.17, pen.fill(withAlpha(_black, 0.35)));
    pen.cylinder(0.5, 0.5, 0.14, 0, 0.03, shade(_brass, -0.15));
    pen.cylinder(0.5, 0.5, 0.1, 0.03, 0.07, _brass, rTop: 0.035);
    pen.cylinder(0.5, 0.5, 0.024, 0.07, 1.05, _brass);
    for (final z in const [0.14, 0.52, 0.92]) {
      pen.sphere(0.5, 0.5, z, 0.042, _brass, squash: 0.75);
    }
    final shadeCol = custom ?? mix(pal.light, const Color(0xFFF2E2C0), 0.4);
    const unten = 0.215, oben = 0.105, z0 = 1.0, z1 = 1.36;
    pen.cylinder(0.5, 0.5, unten, z0, z1, shadeCol, rTop: oben, top: shade(shadeCol, -0.2));
    final u = pen.p(0.5, 0.5, z0), o = pen.p(0.5, 0.5, z1);
    // Falten des Schirms, Lichtkern und Borte mit Fransen.
    const rx = IsoPen.rx, ry = IsoPen.ry;
    for (var i = 1; i < 10; i++) {
      final a = math.pi * i / 10;
      c.drawLine(
        o + Offset(math.cos(a) * oben * rx, math.sin(a) * oben * ry),
        u + Offset(math.cos(a) * unten * rx, math.sin(a) * unten * ry),
        pen.stroke(withAlpha(shade(shadeCol, i.isEven ? -0.35 : 0.5), 0.28), 0.7),
      );
    }
    c.drawOval(
      Rect.fromCenter(center: u.translate(-1, -5), width: 13, height: 9),
      Paint()..shader = Gradient.radial(u.translate(-1, -5), 6.5, [withAlpha(_white, 0.55), withAlpha(_white, 0)]),
    );
    c.drawArc(pen.groundOval(0.5, 0.5, z0, unten), 0, math.pi, false, pen.stroke(pal.trim, 1.3));
    c.drawArc(pen.groundOval(0.5, 0.5, z1, oben), 0, math.pi * 2, false, pen.stroke(shade(pal.trim, -0.1), 0.9));
    for (var i = 0; i <= 14; i++) {
      final a = math.pi * i / 14;
      final f = u + Offset(math.cos(a) * unten * rx, math.sin(a) * unten * ry);
      c.drawLine(f, f.translate(0, 2.2), pen.stroke(withAlpha(shade(pal.trim, 0.2), 0.8), 0.6));
    }
  }

  void _clock(IsoPen pen, Color? custom) {
    final wood = custom ?? mix(pal.darkWood, const Color(0xFF4A2A18), 0.4);
    pen.box(0.22, 0.18, 0.78, 0.6, 0, 0.3, wood);
    pen.box(0.27, 0.22, 0.73, 0.56, 0.3, 1.34, shade(wood, -0.06));
    pen.onFront(0.56, () {
      pen.c.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTRB(0.37, 0.5, 0.63, 1.2), const Radius.circular(0.05)),
        Paint()..color = mix(pal.glass, _black, 0.4),
      );
    });
    pen.box(0.19, 0.15, 0.81, 0.63, 1.34, 1.76, wood, edge: withAlpha(pal.trim, 0.35));
    pen.onFront(0.63, () {
      final c = pen.c;
      c.drawCircle(const Offset(0.5, 1.55), 0.17, Paint()..color = _brass);
      c.drawCircle(const Offset(0.5, 1.55), 0.145, Paint()..color = const Color(0xFFEDE3C8));
      final h = Paint()
        ..color = const Color(0xFF1A1410)
        ..strokeWidth = 0.02
        ..strokeCap = StrokeCap.round;
      c.drawLine(const Offset(0.5, 1.55), const Offset(0.5, 1.66), h);
      c.drawLine(const Offset(0.5, 1.55), const Offset(0.58, 1.52), h);
      final top = Path()
        ..moveTo(0.19, 1.76)
        ..quadraticBezierTo(0.5, 1.95, 0.81, 1.76)
        ..close();
      c.drawPath(top, Paint()..color = shade(wood, 0.1));
    });
  }

  void _crate(IsoPen pen, Color? custom, double h) {
    final wood = custom ?? const Color(0xFF8B6A44);
    final z1 = math.min(h, 0.6);
    pen.box(0.1, 0.1, 0.9, 0.9, 0, z1, wood);
    final line = pen.stroke(withAlpha(shade(wood, -0.45), 0.7), 0.8);
    for (final t in [0.33, 0.66]) {
      pen.c.drawLine(pen.p(0.1, 0.9, z1 * t), pen.p(0.9, 0.9, z1 * t), line);
      final su = pen.sideU(0.1, 0.9);
      pen.c.drawLine(pen.p(su, 0.1, z1 * t), pen.p(su, 0.9, z1 * t), line);
      pen.c.drawLine(pen.p(0.1 + 0.8 * t, 0.1, z1), pen.p(0.1 + 0.8 * t, 0.9, z1), line);
    }
    final brace = pen.stroke(shade(wood, -0.25), 2.2);
    pen.c.drawLine(pen.p(0.14, 0.9, 0.04), pen.p(0.86, 0.9, z1 - 0.04), brace);
    pen.frontRect(0.1, 0.17, 0, z1, 0.9, pen.fill(shade(wood, -0.15)));
    pen.frontRect(0.83, 0.9, 0, z1, 0.9, pen.fill(shade(wood, -0.15)));
  }

  /// Fass mit Bauch: Dauben, Eisenreifen und eingelassener Deckel.
  void _barrel(IsoPen pen, Color? custom) {
    final wood = custom ?? const Color(0xFF6E4A2C);
    final c = pen.c;
    const rand = 0.25, bauch = 0.315, hoch = 0.7;
    double r(double z) => rand + (bauch - rand) * math.sin(math.pi * (z / hoch).clamp(0.0, 1.0));
    final u = pen.p(0.5, 0.5, 0), o = pen.p(0.5, 0.5, hoch);
    const rx = IsoPen.rx, ry = IsoPen.ry;
    final m = (bauch * 2 - rand) * rx;
    final form = Path()
      ..moveTo(o.dx - rand * rx, o.dy)
      ..quadraticBezierTo(o.dx - m, (o.dy + u.dy) / 2, u.dx - rand * rx, u.dy)
      ..arcToPoint(Offset(u.dx + rand * rx, u.dy), radius: const Radius.elliptical(rand * rx, rand * ry), clockwise: false)
      ..quadraticBezierTo(o.dx + m, (o.dy + u.dy) / 2, o.dx + rand * rx, o.dy)
      ..close();
    c.drawPath(
      form,
      Paint()
        ..shader = Gradient.linear(Offset(u.dx - bauch * rx, 0), Offset(u.dx + bauch * rx, 0), [shade(wood, -0.1), shade(wood, 0.26), wood, shade(wood, -0.46), shade(wood, -0.32)], const [0, 0.26, 0.52, 0.9, 1]),
    );
    final fuge = pen.stroke(withAlpha(shade(wood, -0.65), 0.55), 0.7);
    for (var i = 1; i < 9; i++) {
      final a = math.pi * i / 9, k = math.cos(a), s = math.sin(a);
      c.drawPath(
        Path()
          ..moveTo(o.dx + k * rand * rx, o.dy + s * rand * ry)
          ..quadraticBezierTo(o.dx + k * m, (o.dy + u.dy) / 2 + s * bauch * ry, u.dx + k * rand * rx, u.dy + s * rand * ry),
        fuge,
      );
    }
    for (final z in const [0.07, 0.22, 0.48, 0.63]) {
      final feld = pen.groundOval(0.5, 0.5, z, r(z) + 0.003);
      c.drawArc(feld, 0, math.pi, false, pen.stroke(const Color(0xFF2A2A2E), 2.4)..strokeCap = StrokeCap.butt);
      c.drawArc(feld.translate(0, -0.7), math.pi * 0.55, math.pi * 0.3, false, pen.stroke(const Color(0x66C8CCD4), 0.7));
    }
    pen.oval(0.5, 0.5, hoch, rand, pen.fill(shade(wood, 0.12)));
    pen.oval(0.5, 0.5, hoch - 0.012, rand - 0.035, pen.fill(shade(wood, -0.18)));
    c.save();
    c.clipPath(Path()..addOval(pen.groundOval(0.5, 0.5, hoch - 0.012, rand - 0.035)));
    for (var i = -2; i <= 2; i++) {
      c.drawLine(pen.p(0.5 + i * 0.085, 0.2, hoch - 0.012), pen.p(0.5 + i * 0.085, 0.8, hoch - 0.012), fuge);
    }
    c.restore();
  }

  /// Freistehende Wanne auf Messingfüßen, mit Wulstrand und Armatur.
  void _bathtub(IsoPen pen, Color? custom) {
    final enamel = custom ?? pal.porcelain;
    for (final (u, v) in const [(0.26, 0.32), (0.74, 0.32), (0.26, 0.72), (0.74, 0.72)]) {
      pen.part(u, v, () {
        pen.sphere(u, v, 0.07, 0.055, _brass);
        pen.sphere(u, v, 0.015, 0.035, shade(_brass, -0.2), squash: 0.6);
      });
    }
    pen.flush();
    final c = pen.c;
    // Grundriss mit runden Ecken, unten schmaler als am Rand.
    Path ring(double z, double ein) {
      const r = 0.2;
      final a = 0.05 + ein, b = 0.95 - ein, d = 0.15 + ein, e = 0.85 - ein;
      final p = Path();
      final ecken = [(b - r, d + r, -math.pi / 2), (b - r, e - r, 0.0), (a + r, e - r, math.pi / 2), (a + r, d + r, math.pi)];
      var erst = true;
      for (final (u, v, w0) in ecken) {
        for (var i = 0; i <= 6; i++) {
          final w = w0 + i / 6 * math.pi / 2;
          final o = pen.p(u + math.cos(w) * r, v + math.sin(w) * r, z);
          erst ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
          erst = false;
        }
      }
      return p..close();
    }

    final links = pen.p(pen.east ? 0.95 : 0.05, 0.85, 0).dx, rechts = pen.p(pen.east ? 0.05 : 0.95, 0.15, 0).dx;
    final koerper = Paint()
      ..shader = Gradient.linear(Offset(math.min(links, rechts) - 6, 0), Offset(math.max(links, rechts) + 6, 0), [shade(enamel, -0.12), shade(enamel, 0.1), shade(enamel, -0.04), shade(enamel, -0.36)], const [0, 0.3, 0.55, 1]);
    for (var i = 0; i <= 12; i++) {
      final k = i / 12;
      c.drawPath(ring(0.09 + k * 0.36, 0.09 * (1 - math.sin(k * math.pi / 2))), koerper);
    }
    c.drawPath(ring(0.47, -0.012), pen.fill(shade(enamel, -0.2)));
    c.drawPath(ring(0.485, -0.012), pen.fill(shade(enamel, 0.1)));
    c.drawPath(ring(0.485, 0.045), pen.fill(shade(enamel, -0.34)));
    c.save();
    c.clipPath(ring(0.485, 0.045));
    final wasser = ring(0.42, 0.05);
    c.drawPath(wasser, Paint()..color = const Color(0xFF7FA8C4));
    c.drawPath(wasser, pen.stroke(withAlpha(_white, 0.45), 0.9));
    for (final (a, b, v) in const [(0.2, 0.5, 0.42), (0.4, 0.78, 0.55), (0.25, 0.42, 0.66)]) {
      c.drawLine(pen.p(a, v, 0.42), pen.p(b, v, 0.42), pen.stroke(withAlpha(_white, 0.4), 0.9));
    }
    c.restore();
    pen.cylinder(0.5, 0.14, 0.022, 0.48, 0.66, _brass);
    c.drawPath(
      Path()
        ..moveTo(pen.p(0.5, 0.14, 0.65).dx, pen.p(0.5, 0.14, 0.65).dy)
        ..quadraticBezierTo(pen.p(0.5, 0.2, 0.72).dx, pen.p(0.5, 0.2, 0.72).dy, pen.p(0.5, 0.29, 0.6).dx, pen.p(0.5, 0.29, 0.6).dy),
      pen.stroke(_brass, 2),
    );
    for (final u in const [0.42, 0.58]) {
      pen.sphere(u, 0.14, 0.56, 0.032, _brass);
    }
  }

  void _sink(IsoPen pen, Color? custom) {
    final por = custom ?? pal.porcelain;
    pen.onFront(0.06, () {
      final c = pen.c;
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.22, 0.72, 0.78, 1.24), const Radius.circular(0.06)), Paint()..color = _brass);
      c.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTRB(0.26, 0.76, 0.74, 1.2), const Radius.circular(0.05)),
        Paint()..shader = Gradient.linear(const Offset(0.26, 1.2), const Offset(0.74, 0.76), [const Color(0xFF9FB0BC), const Color(0xFF4A5560), const Color(0xFF8A9AA6)], const [0, 0.6, 1]),
      );
    });
    pen.cylinder(0.5, 0.5, 0.08, 0, 0.48, por, rTop: 0.06);
    pen.box(0.2, 0.26, 0.8, 0.74, 0.48, 0.62, por, edge: withAlpha(_white, 0.5));
    pen.oval(0.5, 0.52, 0.621, 0.18, pen.fill(shade(por, -0.22)));
    pen.cylinder(0.5, 0.32, 0.025, 0.62, 0.72, pal.metal);
  }

  void _toilet(IsoPen pen, Color? custom) {
    final por = custom ?? pal.porcelain;
    pen.box(0.28, 0.08, 0.72, 0.27, 0.34, 0.7, por, edge: withAlpha(_white, 0.4));
    pen.box(0.26, 0.06, 0.74, 0.29, 0.7, 0.75, shade(por, 0.06), edge: withAlpha(_white, 0.5));
    pen.cylinder(0.5, 0.18, 0.025, 0.75, 0.775, pal.metal);
    pen.box(0.4, 0.2, 0.6, 0.45, 0.05, 0.34, shade(por, -0.08));
    pen.cylinder(0.5, 0.55, 0.13, 0, 0.06, shade(por, -0.06), rTop: 0.12);
    pen.cylinder(0.5, 0.55, 0.11, 0.06, 0.33, por, rTop: 0.2);
    pen.oval(0.5, 0.55, 0.335, 0.215, pen.fill(shade(por, -0.12)));
    final holz = shade(pal.wood, 0.1);
    pen.oval(0.5, 0.55, 0.36, 0.21, pen.fill(holz));
    pen.oval(0.5, 0.55, 0.361, 0.205, pen.stroke(withAlpha(shade(holz, 0.5), 0.5), 0.7));
    pen.oval(0.5, 0.56, 0.361, 0.12, pen.fill(shade(por, -0.42)));
    pen.oval(0.5, 0.575, 0.361, 0.085, pen.fill(const Color(0xFF7F9FAE)));
  }

  void _counter(IsoPen pen, Color? custom, Rng rng) {
    final cab = custom ?? mix(pal.wood, const Color(0xFF6A6F66), 0.35);
    pen.box(0.0, 0.14, 1.0, 0.76, 0, 0.05, shade(cab, -0.5));
    pen.box(0.0, 0.1, 1.0, 0.8, 0.05, 0.55, cab);
    pen.onFront(0.8, () {
      final c = pen.c;
      for (final (a, b) in const [(0.03, 0.49), (0.51, 0.97)]) {
        _fuellung(c, Rect.fromLTRB(a, 0.08, b, 0.38), cab);
        _fuellung(c, Rect.fromLTRB(a, 0.41, b, 0.53), cab);
        final m = (a + b) / 2;
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(m - 0.05, 0.462, m + 0.05, 0.48), const Radius.circular(0.01)), Paint()..color = pal.metal);
      }
      for (final u in const [0.455, 0.545]) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(u - 0.01, 0.25, u + 0.01, 0.35), const Radius.circular(0.01)), Paint()..color = pal.metal);
      }
    });
    const stein = Color(0xFFBDB6A8);
    pen.box(-0.01, 0.08, 1.01, 0.82, 0.55, 0.61, stein, edge: withAlpha(_white, 0.35));
    // Körnung der Steinplatte
    for (var i = 0; i < 22; i++) {
      pen.oval(0.04 + rng.nextDouble() * 0.92, 0.12 + rng.nextDouble() * 0.66, 0.611, 0.006 + rng.nextDouble() * 0.008, pen.fill(withAlpha(rng.chance(0.5) ? shade(stein, -0.4) : _white, 0.35)));
    }
    switch (rng.nextInt(4)) {
      case 0:
        // Vorratsdosen
        for (final (u, h, f) in const [(0.24, 0.2, Color(0xFF8AA0A8)), (0.41, 0.16, Color(0xFFB9A888)), (0.56, 0.12, Color(0xFF9C6A58))]) {
          pen.cylinder(u, 0.36, 0.068, 0.61, 0.61 + h, f);
          pen.cylinder(u, 0.36, 0.072, 0.61 + h, 0.635 + h, const Color(0xFF6A4A2A));
          pen.sphere(u, 0.36, 0.65 + h, 0.018, const Color(0xFF4A3420));
        }
      case 1:
        // Schneidebrett mit Brot
        pen.box(0.42, 0.28, 0.82, 0.62, 0.61, 0.64, const Color(0xFF9A7448));
        pen.sphere(0.58, 0.44, 0.7, 0.1, const Color(0xFFC08A4A), squash: 0.6);
        for (final d in const [-3.0, 0.0, 3.0]) {
          final o = pen.p(0.58, 0.44, 0.74);
          pen.c.drawLine(o.translate(d - 1, -0.6), o.translate(d + 1, 1.4), pen.stroke(const Color(0xFFE9C68E), 0.9));
        }
      case 2:
        // Obstschale
        pen.cylinder(0.6, 0.42, 0.05, 0.61, 0.63, const Color(0xFFD9D2C3));
        pen.cylinder(0.6, 0.42, 0.06, 0.63, 0.7, const Color(0xFFD9D2C3), rTop: 0.15, top: const Color(0xFF8F8878));
        for (final (u, v, z, f) in const [(0.54, 0.38, 0.73, Color(0xFFB23A32)), (0.66, 0.38, 0.73, Color(0xFFD6A53A)), (0.56, 0.48, 0.73, Color(0xFF7E9A3C)), (0.66, 0.47, 0.74, Color(0xFFC2492F)), (0.6, 0.42, 0.79, Color(0xFFD98A2E))]) {
          pen.sphere(u, v, z, 0.05, f);
        }
      default:
        // Topf mit Deckel
        pen.cylinder(0.64, 0.4, 0.12, 0.61, 0.75, const Color(0xFFB8733F));
        pen.cylinder(0.64, 0.4, 0.125, 0.75, 0.77, const Color(0xFFC98450));
        pen.sphere(0.64, 0.4, 0.8, 0.025, const Color(0xFF2A2A2E));
        for (final u in const [0.51, 0.77]) {
          pen.sphere(u, 0.4, 0.71, 0.022, const Color(0xFF8A5530));
        }
    }
  }

  void _stove(IsoPen pen, Color? custom) {
    final iron = custom ?? const Color(0xFF2A2A2E);
    pen.box(0.05, 0.06, 0.95, 0.14, 0.55, 0.78, iron);
    pen.box(0.05, 0.12, 0.95, 0.86, 0, 0.55, iron, edge: withAlpha(_white, 0.18));
    for (final (u, v) in [(0.3, 0.32), (0.7, 0.32), (0.3, 0.66), (0.7, 0.66)]) {
      pen.oval(u, v, 0.551, 0.12, pen.fill(const Color(0xFF111114)));
      pen.oval(u, v, 0.552, 0.08, pen.stroke(const Color(0xFF55555C), 1));
    }
    pen.onFront(0.86, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.14, 0.08, 0.86, 0.42), Paint()..color = shade(iron, 0.1));
      c.drawRect(const Rect.fromLTRB(0.24, 0.16, 0.76, 0.32), Paint()..color = const Color(0xFF0C0C0E));
      c.drawRect(const Rect.fromLTRB(0.2, 0.37, 0.8, 0.39), Paint()..color = pal.metal);
      for (final u in [0.2, 0.4, 0.6, 0.8]) {
        c.drawCircle(Offset(u, 0.48), 0.025, Paint()..color = pal.metal);
      }
    });
  }

  void _fridge(IsoPen pen, Color? custom) {
    final col = custom ?? const Color(0xFFD8D2C2);
    pen.box(0.1, 0.1, 0.9, 0.7, 0, 1.42, col, edge: withAlpha(_white, 0.35));
    pen.box(0.12, 0.12, 0.88, 0.68, 1.42, 1.48, shade(col, 0.05));
    pen.onFront(0.7, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.1, 0.98, 0.9, 1.0), Paint()..color = shade(col, -0.35));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.76, 1.06, 0.8, 1.32), const Radius.circular(0.02)), Paint()..color = pal.metal);
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.76, 0.58, 0.8, 0.9), const Radius.circular(0.02)), Paint()..color = pal.metal);
      c.drawRect(const Rect.fromLTRB(0.4, 1.32, 0.6, 1.36), Paint()..color = _brass);
      c.drawRect(const Rect.fromLTRB(0.08, 0.1, 0.14, 1.38), Paint()..color = withAlpha(_white, 0.12));
    });
  }

  /// Zugsitz von hinten: hohe Lehne mit Holzrahmen.
  void _seatRueck(IsoPen pen, Color? custom) {
    final fab = custom ?? mix(const Color(0xFF2E3F66), pal.fabric, 0.3);
    pen.box(0.12, 0.16, 0.88, 0.74, 0, 0.08, _darkMetal);
    pen.box(0.02, 0.1, 0.1, 0.72, 0.08, 0.5, pal.wood);
    pen.box(0.1, 0.12, 0.9, 0.76, 0.08, 0.38, fab, edge: withAlpha(shade(fab, 0.35), 0.4));
    pen.box(0.9, 0.1, 0.98, 0.72, 0.08, 0.5, pal.wood);
    pen.box(0.06, 0.7, 0.94, 0.88, 0.04, 0.95, shade(fab, -0.06), edge: withAlpha(shade(fab, 0.3), 0.4));
    pen.onFront(0.88, () {
      final c = pen.c;
      _fuellung(c, const Rect.fromLTRB(0.06, 0.04, 0.94, 0.42), pal.wood);
      c.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTRB(0.12, 0.48, 0.88, 0.89), const Radius.circular(0.04)),
        Paint()
          ..color = withAlpha(shade(fab, -0.5), 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.012,
      );
    });
    // Das helle Schontuch hängt über die Kante.
    pen.box(0.22, 0.69, 0.78, 0.885, 0.952, 0.955, const Color(0xFFE6DFCF));
    pen.frontRect(0.22, 0.78, 0.84, 0.955, 0.885, pen.fill(const Color(0xFFD3CBB9)));
  }

  void _seat(IsoPen pen, Color? custom) {
    final fab = custom ?? mix(const Color(0xFF2E3F66), pal.fabric, 0.3);
    pen.box(0.12, 0.26, 0.88, 0.84, 0, 0.08, _darkMetal);
    pen.box(0.06, 0.12, 0.94, 0.3, 0.08, 0.95, shade(fab, -0.06), edge: withAlpha(shade(fab, 0.3), 0.4));
    pen.frontRect(0.2, 0.8, 0.76, 0.92, 0.3, pen.fill(const Color(0xFFE6DFCF)));
    pen.part(0.06, 0.6, () => pen.box(0.02, 0.28, 0.1, 0.9, 0.08, 0.5, pal.wood));
    pen.part(0.5, 0.6, () => pen.box(0.1, 0.24, 0.9, 0.88, 0.08, 0.38, fab, edge: withAlpha(shade(fab, 0.35), 0.4)));
    pen.part(0.94, 0.6, () => pen.box(0.9, 0.28, 0.98, 0.9, 0.08, 0.5, pal.wood));
    pen.flush();
  }

  void _luggage(IsoPen pen, Color? custom) {
    final leather = custom ?? const Color(0xFF7A4B2A);
    pen.box(0.1, 0.2, 0.9, 0.78, 0, 0.26, leather, edge: withAlpha(_brass, 0.6));
    final strap = pen.fill(shade(leather, -0.45));
    pen.frontRect(0.27, 0.33, 0, 0.26, 0.78, strap);
    pen.frontRect(0.67, 0.73, 0, 0.26, 0.78, strap);
    pen.topRect(0.27, 0.2, 0.33, 0.78, 0.261, strap);
    pen.topRect(0.67, 0.2, 0.73, 0.78, 0.261, strap);
    final second = mix(const Color(0xFF3F5A4A), leather, 0.2);
    pen.box(0.2, 0.3, 0.74, 0.7, 0.26, 0.42, second, edge: withAlpha(_brass, 0.5));
    pen.c.drawArc(
      Rect.fromCenter(center: pen.p(0.47, 0.5, 0.46), width: 10, height: 6),
      math.pi,
      math.pi,
      false,
      pen.stroke(shade(leather, -0.4), 1.6),
    );
  }

  /// Marmorfigur im Faltengewand auf profiliertem Sockel.
  void _statue(IsoPen pen, Color? custom) {
    final marble = custom ?? const Color(0xFFCFCBC2);
    pen.box(0.14, 0.14, 0.86, 0.86, 0, 0.08, shade(marble, -0.22));
    pen.box(0.18, 0.18, 0.82, 0.82, 0.08, 0.13, shade(marble, -0.12));
    pen.box(0.23, 0.23, 0.77, 0.77, 0.13, 0.46, shade(marble, -0.1));
    pen.onFront(0.77, () {
      final rahmen = Paint()
        ..color = withAlpha(shade(marble, -0.5), 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012;
      pen.c.drawRect(const Rect.fromLTRB(0.3, 0.19, 0.7, 0.41), rahmen);
      pen.c.drawRect(const Rect.fromLTRB(0.31, 0.18, 0.71, 0.4), rahmen..color = withAlpha(_white, 0.25));
    });
    pen.box(0.19, 0.19, 0.81, 0.81, 0.46, 0.52, shade(marble, -0.04));
    final c = pen.c;
    final f = pen.p(0.5, 0.5, 0.53);
    Paint koerper(double l, double r) => Paint()
      ..shader = Gradient.linear(f.translate(l, 0), f.translate(r, 0), [shade(marble, 0.1), shade(marble, 0.22), shade(marble, -0.08), shade(marble, -0.42)], const [0, 0.3, 0.6, 1]);
    final rand = pen.stroke(withAlpha(shade(marble, -0.6), 0.55), 0.8);
    void form(Path p, Paint paint) {
      c.drawPath(p, rand);
      c.drawPath(p, paint);
    }

    // Gewand: Standbein, Hüfte, Oberkörper.
    form(
      Path()
        ..moveTo(f.dx - 8.5, f.dy + 1)
        ..cubicTo(f.dx - 8, f.dy - 12, f.dx - 6.5, f.dy - 17, f.dx - 5, f.dy - 23)
        ..cubicTo(f.dx - 7, f.dy - 29, f.dx - 7, f.dy - 32, f.dx - 5.5, f.dy - 34)
        ..quadraticBezierTo(f.dx, f.dy - 37, f.dx + 5.5, f.dy - 34)
        ..cubicTo(f.dx + 7, f.dy - 31, f.dx + 6, f.dy - 27, f.dx + 5.5, f.dy - 23)
        ..cubicTo(f.dx + 8, f.dy - 16, f.dx + 8, f.dy - 8, f.dx + 9, f.dy + 1)
        ..quadraticBezierTo(f.dx, f.dy + 5, f.dx - 8.5, f.dy + 1)
        ..close(),
      koerper(-8, 9),
    );
    for (final (x0, x1, y1, t) in const [(-6.0, -3.5, -21.0, 0.5), (-3.2, -1.2, -23.0, 0.4), (0.0, 1.0, -20.0, 0.55), (3.0, 2.6, -23.0, 0.45), (6.2, 4.2, -21.0, 0.5)]) {
      final p = Path()
        ..moveTo(f.dx + x0, f.dy + 2)
        ..quadraticBezierTo(f.dx + x0 + 0.8, f.dy - 10, f.dx + x1, f.dy + y1);
      c.drawPath(p, pen.stroke(withAlpha(shade(marble, -0.5), t), 0.9));
      c.drawPath(p.shift(const Offset(-0.9, 0)), pen.stroke(withAlpha(_white, 0.3), 0.6));
    }
    // Überwurf quer über Brust und Hüfte.
    form(
      Path()
        ..moveTo(f.dx - 6, f.dy - 33)
        ..quadraticBezierTo(f.dx + 1, f.dy - 27, f.dx + 6.5, f.dy - 20)
        ..quadraticBezierTo(f.dx + 6, f.dy - 14, f.dx + 7.5, f.dy - 9)
        ..quadraticBezierTo(f.dx, f.dy - 14, f.dx - 6.5, f.dy - 21)
        ..quadraticBezierTo(f.dx - 4, f.dy - 27, f.dx - 6, f.dy - 33)
        ..close(),
      koerper(-9, 8),
    );
    for (final k in const [0.3, 0.62]) {
      c.drawPath(
        Path()
          ..moveTo(f.dx - 5.2, f.dy - 31 + k * 9)
          ..quadraticBezierTo(f.dx + 1, f.dy - 26 + k * 10, f.dx + 6.6, f.dy - 19 + k * 9),
        pen.stroke(withAlpha(shade(marble, -0.45), 0.5), 0.7),
      );
    }
    // Ein Arm hängt, der andere hält den Überwurf.
    c.drawPath(
      Path()
        ..moveTo(f.dx + 5.6, f.dy - 33)
        ..quadraticBezierTo(f.dx + 10, f.dy - 27, f.dx + 7.5, f.dy - 19),
      pen.stroke(shade(marble, -0.2), 3),
    );
    c.drawPath(
      Path()
        ..moveTo(f.dx - 5.8, f.dy - 32.5)
        ..quadraticBezierTo(f.dx - 10, f.dy - 25, f.dx - 3, f.dy - 24.5),
      pen.stroke(shade(marble, 0.1), 2.9),
    );
    // Hals, Kopf mit gelocktem Haar.
    c.drawLine(f.translate(0, -34), f.translate(0, -39), pen.stroke(shade(marble, -0.12), 3.2));
    final kopf = f.translate(-0.3, -42.2);
    c.drawOval(Rect.fromCenter(center: kopf, width: 7.6, height: 8.8), rand);
    c.drawOval(Rect.fromCenter(center: kopf, width: 7.6, height: 8.8), Paint()..shader = Gradient.radial(kopf.translate(-1.6, -1.8), 6.5, [shade(marble, 0.3), marble, shade(marble, -0.36)], const [0, 0.5, 1]));
    for (var i = 0; i < 7; i++) {
      final a = math.pi * (1.02 + i * 0.16);
      c.drawCircle(kopf + Offset(math.cos(a) * 3.6, math.sin(a) * 4), 1.5, pen.fill(shade(marble, -0.06 - i * 0.045)));
    }
    c.drawLine(kopf.translate(-1.7, 0.6), kopf.translate(-0.7, 0.6), pen.stroke(withAlpha(shade(marble, -0.55), 0.7), 0.6));
    c.drawLine(kopf.translate(1, 0.6), kopf.translate(2, 0.6), pen.stroke(withAlpha(shade(marble, -0.55), 0.7), 0.6));
  }

  void _vending(IsoPen pen, Color? custom, Rng rng) {
    final body = custom ?? const Color(0xFF8C1C2B);
    pen.box(0.06, 0.12, 0.94, 0.68, 0, 1.5, body, edge: withAlpha(_white, 0.25));
    pen.onFront(0.68, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.11, 0.42, 0.65, 1.37), Paint()..color = const Color(0xFF14181E));
      const cols = [Color(0xFFD9473A), Color(0xFF3A7BD9), Color(0xFFE8C04A), Color(0xFF4AB86A), Color(0xFFE8E4D8)];
      for (var r = 0; r < 4; r++) {
        final z = 0.5 + r * 0.22;
        for (var i = 0; i < 4; i++) {
          final u = 0.15 + i * 0.12;
          c.drawRect(Rect.fromLTRB(u, z, u + 0.08, z + 0.13), Paint()..color = cols[rng.nextInt(cols.length)]);
        }
        c.drawRect(Rect.fromLTRB(0.11, z - 0.02, 0.65, z), Paint()..color = pal.metal);
      }
      c.drawRect(const Rect.fromLTRB(0.69, 0.82, 0.89, 1.3), Paint()..color = const Color(0xFF1A1A1E));
      for (var i = 0; i < 6; i++) {
        c.drawCircle(Offset(0.74 + (i % 2) * 0.1, 1.2 - (i ~/ 2) * 0.1), 0.025, Paint()..color = const Color(0xFFCFCFCF));
      }
      c.drawRect(const Rect.fromLTRB(0.15, 0.1, 0.62, 0.28), Paint()..color = const Color(0xFF070708));
    });
  }

  void _neonBoard(IsoPen pen) {
    pen.box(0.44, 0.44, 0.56, 0.52, 0, 0.5, _darkMetal);
    pen.box(0.06, 0.4, 0.94, 0.52, 0.5, 1.2, const Color(0xFF16141B), edge: withAlpha(_white, 0.12));
  }

  void _poolTable(IsoPen pen, Color? custom, Rng rng) {
    final rim = const Color(0xFF4A2A18);
    final felt = custom ?? const Color(0xFF1E6B3E);
    _legs(pen, 0.08, 0.14, 0.86, 0.8, 0.14, shade(rim, -0.2), 0.07);
    pen.box(0.02, 0.1, 0.98, 0.9, 0.12, 0.42, rim, top: shade(rim, 0.15), edge: withAlpha(_brass, 0.4));
    pen.topRect(0.08, 0.16, 0.92, 0.84, 0.421, pen.fill(felt));
    final hole = pen.fill(const Color(0xFF0A0A0A));
    for (final (u, v) in [(0.09, 0.17), (0.5, 0.16), (0.91, 0.17), (0.09, 0.83), (0.5, 0.84), (0.91, 0.83)]) {
      pen.oval(u, v, 0.422, 0.035, hole);
    }
    const balls = [Color(0xFFF2EEE0), Color(0xFFD9B23A), Color(0xFFB8322F), Color(0xFF2F4FA0), Color(0xFF141414)];
    for (var i = 0; i < 5; i++) {
      final u = 0.2 + rng.nextDouble() * 0.6, v = 0.25 + rng.nextDouble() * 0.5;
      final o = pen.p(u, v, 0.45);
      pen.c.drawCircle(o, 2.2, pen.fill(balls[i]));
      pen.c.drawCircle(o.translate(-0.7, -0.7), 0.7, pen.fill(withAlpha(_white, 0.6)));
    }
    pen.c.drawLine(pen.p(0.15, 0.7, 0.44), pen.p(0.8, 0.45, 0.47), pen.stroke(const Color(0xFFC8A272), 1.2));
  }

  void _barStool(IsoPen pen, Color? custom) {
    pen.oval(0.5, 0.5, 0, 0.15, pen.fill(_darkMetal));
    pen.c.drawLine(pen.p(0.5, 0.5, 0), pen.p(0.5, 0.5, 0.46), pen.stroke(pal.metal, 2.4));
    pen.oval(0.5, 0.5, 0.18, 0.11, pen.stroke(pal.metal, 1.2));
    pen.cylinder(0.5, 0.5, 0.18, 0.44, 0.52, custom ?? const Color(0xFF8E2B2B));
  }

  void _tv(IsoPen pen, Color? custom) {
    final wood = pal.wood;
    _legs(pen, 0.16, 0.26, 0.8, 0.7, 0.12, pal.darkWood, 0.04);
    pen.box(0.12, 0.22, 0.88, 0.78, 0.1, 0.25, wood);
    final body = custom ?? const Color(0xFF3B3631);
    pen.box(0.2, 0.28, 0.8, 0.7, 0.25, 0.62, body, edge: withAlpha(_white, 0.2));
    pen.onFront(0.7, () {
      pen.c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.25, 0.3, 0.68, 0.58), const Radius.circular(0.04)), Paint()..color = const Color(0xFF0E1216));
      pen.c.drawCircle(const Offset(0.74, 0.5), 0.025, Paint()..color = _brass);
      pen.c.drawCircle(const Offset(0.74, 0.4), 0.025, Paint()..color = _brass);
    });
    final ant = pen.stroke(pal.metal, 0.9);
    pen.c.drawLine(pen.p(0.5, 0.45, 0.62), pen.p(0.3, 0.35, 0.95), ant);
    pen.c.drawLine(pen.p(0.5, 0.45, 0.62), pen.p(0.72, 0.4, 0.98), ant);
  }

  void _snowCap(IsoPen pen, double u, double v, double z, double r) {
    if (!schnee) return;
    final o = pen.p(u, v, z);
    final rad = r * IsoPen.rx;
    pen.c.drawOval(Rect.fromCenter(center: o.translate(0, -rad * 0.45), width: rad * 1.5, height: rad * 0.7), pen.fill(withAlpha(const Color(0xFFF2F6FA), 0.9)));
  }

  void _bush(IsoPen pen, Color? custom, Rng rng, {bool rosen = false}) {
    final leaf = custom ?? mix(_herbst && !rosen ? shade(Laub.krone(rng), -0.12) : const Color(0xFF2F5A2C), pal.fog, 0.1);
    final blobs = [(0.35, 0.4, 0.35, 0.25), (0.66, 0.42, 0.37, 0.24), (0.5, 0.66, 0.3, 0.26), (0.3, 0.66, 0.27, 0.2), (0.72, 0.68, 0.28, 0.2), (0.5, 0.45, 0.55, 0.23)];
    blobs.sort((a, b) => (a.$1 + a.$2 + a.$3 * 0.5).compareTo(b.$1 + b.$2 + b.$3 * 0.5));
    for (final (u, v, z, r) in blobs) {
      pen.laub(u, v, z, r * 0.95, shade(leaf, (rng.nextDouble() - 0.5) * 0.15), rng);
      _snowCap(pen, u, v, z, r);
    }
    if (rosen) {
      const farben = [Color(0xFFC23A52), Color(0xFFE79AAE), Color(0xFFF1E3DA)];
      final sorte = farben[rng.nextInt(farben.length)];
      for (var i = 0; i < 13; i++) {
        final a = i * 2.4, r = 0.09 + 0.24 * math.sqrt(i / 13);
        final o = pen.p(0.5 + math.cos(a) * r, 0.55 + math.sin(a) * r, 0.5 + 0.24 * (1 - r * 2.4) + rng.nextDouble() * 0.08);
        pen.c.drawCircle(o.translate(0.5, 0.7), 2.7, pen.fill(withAlpha(_black, 0.3)));
        pen.c.drawCircle(o, 2.6, pen.fill(shade(sorte, -0.18)));
        pen.c.drawCircle(o.translate(-0.4, -0.5), 1.9, pen.fill(sorte));
        pen.c.drawArc(Rect.fromCircle(center: o.translate(-0.2, -0.3), radius: 1.1), 0.6, 4.2, false, pen.stroke(withAlpha(shade(sorte, -0.45), 0.8), 0.6));
      }
      return;
    }
    if (rng.chance(0.5)) {
      final berry = pen.fill(mix(pal.danger, _white, 0.15));
      for (var i = 0; i < 5; i++) {
        final o = pen.p(0.25 + rng.nextDouble() * 0.5, 0.45 + rng.nextDouble() * 0.35, 0.3 + rng.nextDouble() * 0.3);
        pen.c.drawCircle(o, 1.3, berry);
        pen.c.drawCircle(o.translate(-0.4, -0.4), 0.4, pen.fill(withAlpha(_white, 0.6)));
      }
    }
  }

  void _tree(IsoPen pen, Color? custom, Rng rng) {
    final leaf = custom ?? mix(_herbst ? Laub.baumkrone(rng) : const Color(0xFF2A4A26), pal.fog, _herbst ? 0.06 : 0.15);
    const rinde = Color(0xFF4A3424);
    final c = pen.c;
    // Stamm mit Wurzelanlauf, Borke und zwei Ästen in die Krone.
    final fuss = pen.p(0.5, 0.5, 0), kopf = pen.p(0.5, 0.5, 1.2);
    final stamm = Path()
      ..moveTo(fuss.dx - 6.4, fuss.dy + 1.6)
      ..quadraticBezierTo(fuss.dx - 2.9, fuss.dy - 5, fuss.dx - 2.6, kopf.dy)
      ..lineTo(fuss.dx + 2.4, kopf.dy)
      ..quadraticBezierTo(fuss.dx + 2.9, fuss.dy - 5, fuss.dx + 6.0, fuss.dy + 1.4)
      ..quadraticBezierTo(fuss.dx, fuss.dy + 3.6, fuss.dx - 6.4, fuss.dy + 1.6)
      ..close();
    c.drawPath(stamm, Paint()..shader = Gradient.linear(fuss.translate(-4, 0), fuss.translate(4, 0), [shade(rinde, 0.24), rinde, shade(rinde, -0.5)], const [0, 0.42, 1]));
    for (var i = 0; i < 4; i++) {
      final x = fuss.dx - 2 + i * 1.4;
      c.drawLine(Offset(x, fuss.dy - 1), Offset(x + 0.4, kopf.dy + 6 + i * 3), pen.stroke(withAlpha(shade(rinde, i.isEven ? -0.5 : 0.35), 0.5), 0.5));
    }
    for (final s in const [-1.0, 1.0]) {
      c.drawLine(kopf.translate(0, 9), kopf.translate(s * 9, -7), pen.stroke(shade(rinde, s < 0 ? 0.05 : -0.3), 2.2));
    }
    final blobs = [(0.5, 0.5, 1.12, 0.42), (0.28, 0.46, 1.34, 0.33), (0.72, 0.44, 1.38, 0.33), (0.46, 0.68, 1.3, 0.34), (0.6, 0.58, 1.62, 0.32), (0.42, 0.4, 1.74, 0.28), (0.52, 0.5, 1.95, 0.22)];
    blobs.sort((a, b) => (a.$1 + a.$2 + a.$3 * 0.6).compareTo(b.$1 + b.$2 + b.$3 * 0.6));
    for (final (u, v, z, r) in blobs) {
      pen.laub(u + (rng.nextDouble() - 0.5) * 0.08, v, z + (rng.nextDouble() - 0.5) * 0.08, r * 0.94, shade(leaf, (rng.nextDouble() - 0.5) * 0.16 + (z - 1.4) * 0.1), rng);
      _snowCap(pen, u, v, z, r);
    }
  }

  /// Ein Baum ohne Laub. Bei Schnee liegt auf jedem Ast ein schmaler Streifen.
  void _kahlerBaum(IsoPen pen, Rng rng) {
    const rinde = Color(0xFF54402F);
    final c = pen.c, fuss = pen.p(0.5, 0.5, 0);
    final aeste = <(Offset, Offset, Offset, double)>[];
    void wachse(Offset von, double winkel, double lang, double dick, int tiefe) {
      final bis = von + Offset(math.sin(winkel), -math.cos(winkel)) * lang;
      final bogen = Offset.lerp(von, bis, 0.5)! + Offset(math.cos(winkel), math.sin(winkel)) * (rng.nextDouble() - 0.5) * lang * 0.3;
      aeste.add((von, bogen, bis, dick));
      if (tiefe == 0) return;
      final n = tiefe > 3 ? 3 : 2;
      for (var i = 0; i < n; i++) {
        final seite = (i / (n - 1) - 0.5) * 2;
        // Nach außen immer flacher, die Spitzen richten sich wieder auf.
        wachse(Offset.lerp(von, bis, 0.72 + rng.nextDouble() * 0.28)!, winkel * 0.82 + seite * (0.42 + rng.nextDouble() * 0.22), lang * (0.62 + rng.nextDouble() * 0.16), dick * 0.6, tiefe - 1);
      }
    }

    final hoehe = fuss.dy - pen.p(0.5, 0.5, 0.78).dy;
    wachse(fuss.translate(0, -2), (rng.nextDouble() - 0.5) * 0.12, hoehe, 5.4, 5);
    // Wurzelanlauf
    c.drawPath(
      Path()
        ..moveTo(fuss.dx - 6.6, fuss.dy + 1.6)
        ..quadraticBezierTo(fuss.dx - 2.8, fuss.dy - 2, fuss.dx - 2.6, fuss.dy - 9)
        ..lineTo(fuss.dx + 2.6, fuss.dy - 9)
        ..quadraticBezierTo(fuss.dx + 2.8, fuss.dy - 2, fuss.dx + 6.2, fuss.dy + 1.4)
        ..quadraticBezierTo(fuss.dx, fuss.dy + 3.8, fuss.dx - 6.6, fuss.dy + 1.6)
        ..close(),
      Paint()..shader = Gradient.linear(fuss.translate(-4, 0), fuss.translate(4, 0), [shade(rinde, 0.24), rinde, shade(rinde, -0.5)], const [0, 0.42, 1]),
    );
    for (final (von, bogen, bis, dick) in aeste.reversed) {
      final ast = Path()
        ..moveTo(von.dx, von.dy)
        ..quadraticBezierTo(bogen.dx, bogen.dy, bis.dx, bis.dy);
      c.drawPath(ast.shift(const Offset(0.5, 0.3)), pen.stroke(shade(rinde, -0.45), dick)..strokeCap = StrokeCap.round);
      c.drawPath(ast, pen.stroke(shade(rinde, dick < 1.2 ? -0.05 : 0.08), dick * 0.82)..strokeCap = StrokeCap.round);
      if (dick > 1.6) c.drawPath(ast.shift(Offset(-dick * 0.22, 0)), pen.stroke(withAlpha(shade(rinde, 0.4), 0.5), dick * 0.2));
      // Auf steilen Ästen hält sich kein Schnee.
      if (schnee && (bis.dx - von.dx).abs() > (bis.dy - von.dy).abs() * 0.45) {
        c.drawPath(ast.shift(Offset(0, -dick * 0.45)), pen.stroke(const Color(0xF0F2F6FA), math.max(0.8, dick * 0.42))..strokeCap = StrokeCap.round);
      }
    }
  }

  static const _lacke = [Color(0xFF9C3B34), Color(0xFF3E5468), Color(0xFFCDBB92), Color(0xFF4F7F7C), Color(0xFF7B7F86), Color(0xFF6A4256)];

  /// Wagen in drei Bauformen, etwas über die Kachel hinaus. Nach Süden sieht
  /// man die Schnauze, nach Osten das Heck.
  void _car(IsoPen pen, Color body, _Wagen form) {
    final riss = form.riss;
    const v0 = 0.17, v1 = 0.83;
    final glas = mix(pal.glass, const Color(0xFF9FC4D4), 0.25);
    final c = pen.c;
    final m = pen.p(0.5, 0.5, 0);
    c.save();
    c.translate(m.dx, m.dy);
    c.scale(wagenMass);
    c.translate(-m.dx, -m.dy);
    // hintere Räder
    for (final u in const [0.13, 0.87]) {
      c.drawOval(Rect.fromCenter(center: pen.p(u, v0, 0.1), width: 9, height: 11), pen.fill(const Color(0xFF0C0C0E)));
    }
    final folge = [for (var i = 0; i < riss.length - 1; i++) i];
    for (final i in pen.east ? folge.reversed : folge) {
      final (u0, z0) = riss[i];
      final (u1, z1) = riss[i + 1];
      final steil = (z1 - z0) / (u1 - u0).abs().clamp(0.02, 1.0);
      // Flächen zum Himmel hell, zur Seite dunkler; Glas vorn und hinten.
      final hell = steil.abs() > 3 ? -0.28 : (steil.abs() > 0.8 ? -0.08 : 0.2);
      List<Offset> feld(double a, double b, double va, double vb) => [
            pen.p(u0 + (u1 - u0) * a, va, z0 + (z1 - z0) * a),
            pen.p(u0 + (u1 - u0) * b, va, z0 + (z1 - z0) * b),
            pen.p(u0 + (u1 - u0) * b, vb, z0 + (z1 - z0) * b),
            pen.p(u0 + (u1 - u0) * a, vb, z0 + (z1 - z0) * a),
          ];
      pen.poly(feld(0, 1, v0, v1), pen.fill(shade(body, hell)));
      if (i == form.heckscheibe || i == form.frontscheibe) {
        pen.poly(feld(0.1, 0.9, v0 + 0.07, v1 - 0.07), pen.fill(shade(glas, 0.08)));
        pen.poly(feld(0.1, 0.9, v0 + 0.12, v0 + 0.24), pen.fill(withAlpha(_white, 0.2)));
      }
      if (i == form.haube) {
        // Mittelgrat und Chromlinie der Haube
        c.drawLine(pen.p(u0, 0.5, z0 + 0.004), pen.p(u1, 0.5, z1 + 0.004), pen.stroke(withAlpha(_white, 0.35), 0.8));
      }
      if (i == form.dach) {
        // Himmelsglanz auf dem Dach, beim Kastenwagen Sicken.
        if (form == _Wagen.lieferwagen) {
          for (var k = 1; k < 6; k++) {
            final u = u0 + (u1 - u0) * k / 6;
            c.drawLine(pen.p(u, v0 + 0.06, z0 + 0.004), pen.p(u, v1 - 0.06, z1 + 0.004), pen.stroke(withAlpha(shade(body, -0.4), 0.4), 0.8));
          }
        }
        pen.poly(feld(0.08, 0.92, v0 + 0.1, v0 + 0.2), pen.fill(withAlpha(_white, 0.16)));
      }
    }
    // Flanke
    pen.onFront(v1, () {
      final flanke = Path()..addPolygon([for (final (u, z) in riss) Offset(u, z)], true);
      final oben = form == _Wagen.lieferwagen ? 0.9 : 0.7;
      c.drawPath(flanke, Paint()..shader = Gradient.linear(Offset(0, oben), const Offset(0, 0.14), [shade(body, 0.12), body, shade(body, -0.35)], const [0, 0.5, 1]));
      for (final f in form.fenster) {
        final weg = Path()..addPolygon([for (final (u, z) in f) Offset(u, z)], true);
        c.drawPath(weg, Paint()..color = glas);
        c.save();
        c.clipPath(weg);
        final x = f.first.$1 + 0.05;
        c.drawPath(Path()..addPolygon([Offset(x, 0.44), Offset(x + 0.05, 0.44), Offset(x + 0.12, 0.9), Offset(x + 0.06, 0.9)], true), Paint()..color = withAlpha(_white, 0.22));
        c.restore();
      }
      final linie = Paint()
        ..color = shade(body, -0.5)
        ..strokeWidth = 0.011;
      for (final (u, bis) in form.tueren) {
        c.drawLine(Offset(u, 0.19), Offset(u, bis), linie);
      }
      final chrom = Paint()
        ..color = pal.metal
        ..strokeWidth = 0.018;
      if (form == _Wagen.lieferwagen) {
        // Unten abgesetzt, darüber eine Zierleiste; Laderaum mit Sicken.
        c.save();
        c.clipPath(flanke);
        c.drawRect(const Rect.fromLTRB(-0.2, 0.1, 1.2, 0.36), Paint()..color = withAlpha(shade(body, -0.55), 0.6));
        c.restore();
        for (var i = 0; i < 3; i++) {
          c.drawLine(Offset(0.0, 0.5 + i * 0.1), Offset(0.5, 0.5 + i * 0.1), Paint()
            ..color = withAlpha(shade(body, -0.4), 0.45)
            ..strokeWidth = 0.012);
        }
        c.drawLine(const Offset(-0.1, 0.36), const Offset(1.1, 0.36), chrom);
        c.drawLine(const Offset(0.62, 0.46), const Offset(0.67, 0.46), chrom);
      } else {
        c.drawLine(const Offset(-0.1, 0.33), const Offset(1.1, 0.31), chrom);
        for (final (u, _) in form.tueren) {
          c.drawLine(Offset(u - 0.075, 0.385), Offset(u - 0.025, 0.385), chrom);
        }
      }
      for (final u in const [0.13, 0.87]) {
        c.drawCircle(Offset(u, 0.14), 0.155, Paint()..color = shade(body, -0.6));
        c.drawCircle(Offset(u, 0.12), 0.13, Paint()..color = const Color(0xFF111113));
        c.drawCircle(Offset(u, 0.12), 0.072, Paint()..color = pal.metal);
        c.drawCircle(Offset(u, 0.12), 0.03, Paint()..color = shade(pal.metal, -0.4));
      }
    });
    // Stoßstange und Leuchten der sichtbaren Stirnseite
    pen.onSide(pen.sideU(-0.11, 1.11), () {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.15, 0.13, 0.85, 0.19), const Radius.circular(0.02)), Paint()..color = pal.metal);
      if (pen.east) {
        for (final v in const [0.25, 0.75]) {
          c.drawRect(Rect.fromLTRB(v - 0.06, 0.24, v + 0.06, 0.31), Paint()..color = const Color(0xFFB02A28));
        }
        if (form == _Wagen.lieferwagen) {
          c.drawLine(const Offset(0.5, 0.2), const Offset(0.5, 0.84), Paint()
            ..color = shade(body, -0.55)
            ..strokeWidth = 0.014);
          for (final v in const [0.24, 0.55]) {
            c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(v, 0.56, 0.2, 0.2), const Radius.circular(0.03)), Paint()..color = glas);
          }
        }
      } else {
        c.drawRect(const Rect.fromLTRB(0.36, 0.22, 0.64, 0.31), Paint()..color = shade(pal.metal, -0.45));
        for (var i = 0; i < 4; i++) {
          c.drawRect(Rect.fromLTRB(0.37, 0.23 + i * 0.02, 0.63, 0.238 + i * 0.02), Paint()..color = pal.metal);
        }
        for (final v in const [0.26, 0.74]) {
          c.drawCircle(Offset(v, 0.265), 0.058, Paint()..color = pal.metal);
          c.drawCircle(Offset(v, 0.265), 0.045, Paint()..color = const Color(0xFFF5E8B4));
        }
      }
      c.drawRect(const Rect.fromLTRB(0.42, 0.135, 0.58, 0.185), Paint()..color = const Color(0xFFE9E2CF));
    });
    c.restore();
  }

  void _candlesStatic(IsoPen pen) {
    pen.cylinder(0.5, 0.5, 0.12, 0, 0.04, _brass);
    pen.c.drawLine(pen.p(0.5, 0.5, 0.04), pen.p(0.5, 0.5, 0.3), pen.stroke(_brass, 2.2));
    pen.c.drawLine(pen.p(0.28, 0.5, 0.3), pen.p(0.72, 0.5, 0.3), pen.stroke(_brass, 1.8));
    for (final u in [0.28, 0.5, 0.72]) {
      pen.cylinder(u, 0.5, 0.035, 0.3, u == 0.5 ? 0.5 : 0.44, const Color(0xFFEDE3C8));
    }
  }

  // --- Animierte Teile -----------------------------------------------------

  void paintDynamic(Canvas c, PropDef p, double t, {bool east = false, double night = 0}) {
    final pen = IsoPen(c, p.x.toDouble(), p.y.toDouble(), east: east);
    final seed = (p.x * 13 + p.y * 7) % 11;
    switch (regung(p)) {
      case 'ofen':
        _dinge.ofenGlut(pen, t, seed);
      case 'jukebox':
        _dinge.jukeboxLicht(pen, t);
      case 'pal_spieluhr':
        _dinge.tanzpaar(pen, t);
      case 'fireplace':
        pen.onFront(0.56, () {
          final cc = pen.c;
          cc.drawOval(
            Rect.fromCenter(center: const Offset(0.5, 0.06), width: 0.5, height: 0.08),
            Paint()..color = withAlpha(const Color(0xFFFF6A1A), 0.75 + 0.2 * math.sin(t * 7)),
          );
          for (var i = 0; i < 4; i++) {
            final u = 0.34 + i * 0.1;
            final h = 0.16 + 0.1 * (0.5 + 0.5 * math.sin(t * (6 + i) + i * 1.7 + seed));
            _flameLocal(cc, Offset(u, 0.06), 0.06, h, math.sin(t * 5 + i) * 0.02);
          }
        });
      case 'candles':
        for (final (u, z) in [(0.28, 0.44), (0.5, 0.5), (0.72, 0.44)]) {
          final b = pen.p(u, 0.5, z);
          _flame(c, b, 2.4, 6 + 1.5 * math.sin(t * 9 + u * 10), math.sin(t * 6 + u * 7) * 0.8);
        }
      case 'lamp':
        final o = pen.p(0.5, 0.5, 1.02);
        c.drawOval(Rect.fromCenter(center: o, width: 15, height: 7), Paint()..color = withAlpha(mix(pal.light, _white, 0.5), 0.9));
      case 'tv':
        final flick = 0.55 + 0.35 * (0.5 + 0.5 * math.sin(t * 13 + seed)) * (0.6 + 0.4 * math.sin(t * 3.1));
        pen.onFront(0.701, () {
          pen.c.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTRB(0.27, 0.32, 0.66, 0.56), const Radius.circular(0.04)),
            Paint()..color = withAlpha(mix(const Color(0xFF8FB4FF), _white, 0.3), flick),
          );
          final scan = Paint()
            ..color = withAlpha(_black, 0.25)
            ..strokeWidth = 0.008;
          for (var z = 0.34; z < 0.56; z += 0.03) {
            pen.c.drawLine(Offset(0.27, z), Offset(0.66, z), scan);
          }
        });
      case 'vending':
        final a = 0.25 + 0.06 * math.sin(t * 2 + seed) + (math.sin(t * 23 + seed) > 0.97 ? -0.15 : 0);
        pen.onFront(0.681, () {
          pen.c.drawRect(const Rect.fromLTRB(0.11, 0.42, 0.65, 1.37), Paint()..color = withAlpha(const Color(0xFFDDEEFF), a));
          pen.c.drawRect(const Rect.fromLTRB(0.08, 1.38, 0.92, 1.47), Paint()..color = withAlpha(mix(parseHex(p.color) ?? const Color(0xFFFF4A5A), _white, 0.4), 0.9));
        });
      case 'party_brunnen':
        _party.brunnenWasser(pen, t);
      case 'neon_sign':
        _neon(pen, p, t, seed);
      case 'clock':
        final sw = math.sin(t * math.pi) * 0.07;
        pen.onFront(0.565, () {
          final cc = pen.c;
          cc.drawLine(const Offset(0.5, 1.18), Offset(0.5 + sw, 0.66), Paint()
            ..color = _brass
            ..strokeWidth = 0.012);
          cc.drawCircle(Offset(0.5 + sw, 0.64), 0.04, Paint()..color = _brass);
        });
    }
  }

  void _neon(IsoPen pen, PropDef p, double t, int seed) {
    final col = parseHex(p.color) ?? pal.accent;
    final second = luminance(col) > 0.5 ? const Color(0xFF44E0FF) : const Color(0xFFFF4FA8);
    final off = math.sin(t * 17 + seed) > 0.985 || (math.sin(t * 0.7 + seed) > 0.96 && math.sin(t * 31) > 0);
    final a = off ? 0.25 : 1.0;
    pen.onFront(0.53, () {
      final c = pen.c;
      final frame = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.12, 0.56, 0.88, 1.14), const Radius.circular(0.06)));
      final glyph = Path();
      switch (seed % 3) {
        case 0: // Pfeil
          glyph
            ..moveTo(0.22, 0.85)
            ..lineTo(0.7, 0.85)
            ..moveTo(0.58, 0.97)
            ..lineTo(0.72, 0.85)
            ..lineTo(0.58, 0.73);
        case 1: // Kaffeetasse mit Dampf
          glyph
            ..moveTo(0.32, 0.9)
            ..lineTo(0.62, 0.9)
            ..lineTo(0.58, 0.68)
            ..lineTo(0.36, 0.68)
            ..close()
            ..moveTo(0.61, 0.86)
            ..cubicTo(0.74, 0.88, 0.72, 0.74, 0.595, 0.75)
            ..moveTo(0.41, 0.97)
            ..quadraticBezierTo(0.37, 1.01, 0.41, 1.06)
            ..moveTo(0.53, 0.97)
            ..quadraticBezierTo(0.49, 1.01, 0.53, 1.06);
        default: // Stern
          for (var i = 0; i <= 5; i++) {
            final a = -math.pi / 2 + i * math.pi * 4 / 5;
            final pt = Offset(0.5 + math.cos(a) * 0.2, 0.85 - math.sin(a) * 0.22);
            if (i == 0) {
              glyph.moveTo(pt.dx, pt.dy);
            } else {
              glyph.lineTo(pt.dx, pt.dy);
            }
          }
      }
      for (final (path, cl) in [(frame, second), (glyph, col)]) {
        c.drawPath(path, Paint()
          ..color = withAlpha(cl, 0.16 * a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.14
          ..strokeCap = StrokeCap.round);
        c.drawPath(path, Paint()
          ..color = withAlpha(cl, 0.4 * a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.065
          ..strokeCap = StrokeCap.round);
        c.drawPath(path, Paint()
          ..color = withAlpha(mix(cl, _white, 0.55), a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.025
          ..strokeCap = StrokeCap.round);
      }
    });
  }

  /// Flamme in der Wandebene (z nach oben): außen Glut, innen heller Kern.
  void _flameLocal(Canvas c, Offset base, double w, double h, double sway) {
    void zunge(double b, double l, List<Color> farben) {
      final path = Path()
        ..moveTo(base.dx, base.dy - b * 0.35)
        ..cubicTo(base.dx - b * 1.5, base.dy, base.dx - b * 0.8, base.dy + l * 0.5, base.dx + sway, base.dy + l)
        ..cubicTo(base.dx + b * 0.5, base.dy + l * 0.5, base.dx + b * 1.5, base.dy + l * 0.2, base.dx, base.dy - b * 0.35)
        ..close();
      c.drawPath(path, Paint()..shader = Gradient.linear(base, base.translate(0, l), farben, const [0, 0.55, 1]));
    }

    zunge(w * 1.15, h, const [Color(0xFFFFB13A), Color(0xE6FF6A1A), Color(0x00D83A0A)]);
    zunge(w * 0.6, h * 0.62, const [Color(0xFFFFF6CC), Color(0xE6FFD060), Color(0x00FFA030)]);
  }

  /// Kerzenflamme mit weichem Hof.
  void _flame(Canvas c, Offset base, double w, double h, double sway) {
    final m = base.translate(0, -h * 0.45);
    c.drawCircle(m, h * 1.5, Paint()..shader = Gradient.radial(m, h * 1.5, const [Color(0x55FFC060), Color(0x1EFFB050), Color(0x00FFB050)], const [0, 0.45, 1]));
    void tropfen(double b, double l, List<Color> farben) {
      final path = Path()
        ..moveTo(base.dx, base.dy + 0.4)
        ..cubicTo(base.dx - b * 1.5, base.dy - l * 0.1, base.dx - b * 0.8, base.dy - l * 0.55, base.dx + sway, base.dy - l)
        ..cubicTo(base.dx + b * 0.8, base.dy - l * 0.55, base.dx + b * 1.5, base.dy - l * 0.1, base.dx, base.dy + 0.4)
        ..close();
      c.drawPath(path, Paint()..shader = Gradient.linear(base, base.translate(0, -l), farben, const [0, 0.5, 1]));
    }

    tropfen(w * 0.85, h * 1.12, const [Color(0xCCFF8A30), Color(0xFFFFB040), Color(0x66FF7020)]);
    tropfen(w * 0.45, h * 0.7, const [Color(0xFFFFFBE6), Color(0xFFFFF0A8), Color(0x66FFD060)]);
  }
}

/// So viel größer als seine Kachel ist ein Wagen gezeichnet.
const wagenMass = 1.36;

/// Bauform eines Wagens. Der Seitenriss (u, z) läuft vom Heck zur Schnauze.
enum _Wagen {
  limousine(
    riss: [(-0.1, 0.15), (-0.11, 0.33), (-0.08, 0.41), (0.13, 0.43), (0.25, 0.68), (0.6, 0.7), (0.77, 0.43), (1.07, 0.39), (1.11, 0.3), (1.1, 0.15)],
    heckscheibe: 3,
    dach: 4,
    frontscheibe: 5,
    haube: 6,
    fenster: [
      [(0.185, 0.45), (0.275, 0.65), (0.42, 0.66), (0.42, 0.45)],
      [(0.45, 0.45), (0.45, 0.66), (0.585, 0.665), (0.715, 0.45)],
    ],
    tueren: [(0.435, 0.45), (0.73, 0.43)],
  ),
  kombi(
    riss: [(-0.1, 0.15), (-0.11, 0.33), (-0.1, 0.42), (-0.01, 0.69), (0.05, 0.71), (0.6, 0.71), (0.77, 0.43), (1.07, 0.39), (1.11, 0.3), (1.1, 0.15)],
    heckscheibe: 2,
    dach: 4,
    frontscheibe: 5,
    haube: 6,
    fenster: [
      [(-0.05, 0.46), (0.02, 0.66), (0.17, 0.665), (0.17, 0.46)],
      [(0.2, 0.46), (0.2, 0.665), (0.42, 0.67), (0.42, 0.46)],
      [(0.45, 0.46), (0.45, 0.67), (0.585, 0.67), (0.715, 0.46)],
    ],
    tueren: [(0.435, 0.45), (0.73, 0.43)],
  ),
  kugel(
    riss: [(-0.05, 0.15), (-0.08, 0.27), (-0.02, 0.4), (0.1, 0.52), (0.26, 0.69), (0.54, 0.72), (0.63, 0.68), (0.74, 0.45), (0.96, 0.41), (1.06, 0.31), (1.07, 0.15)],
    heckscheibe: 3,
    dach: 4,
    frontscheibe: 6,
    haube: 7,
    fenster: [
      [(0.18, 0.47), (0.29, 0.65), (0.42, 0.67), (0.42, 0.47)],
      [(0.45, 0.47), (0.45, 0.67), (0.57, 0.67), (0.68, 0.47)],
    ],
    tueren: [(0.435, 0.46), (0.71, 0.43)],
  ),
  lieferwagen(
    riss: [(-0.1, 0.15), (-0.11, 0.8), (-0.07, 0.88), (0.0, 0.9), (0.84, 0.9), (0.91, 0.86), (1.03, 0.52), (1.1, 0.46), (1.11, 0.3), (1.1, 0.15)],
    heckscheibe: -1,
    dach: 3,
    frontscheibe: 5,
    haube: 6,
    fenster: [
      [(0.64, 0.52), (0.64, 0.79), (0.86, 0.79), (0.96, 0.52)],
    ],
    tueren: [(0.56, 0.84), (0.6, 0.84), (0.98, 0.5)],
  );

  const _Wagen({required this.riss, required this.heckscheibe, required this.dach, required this.frontscheibe, required this.haube, required this.fenster, required this.tueren});

  final List<(double, double)> riss;

  /// Nummer der Fläche im Riss; `-1` = gibt es nicht.
  final int heckscheibe, dach, frontscheibe, haube;
  final List<List<(double, double)>> fenster;

  /// Türfugen: Lage und Oberkante.
  final List<(double, double)> tueren;
}
