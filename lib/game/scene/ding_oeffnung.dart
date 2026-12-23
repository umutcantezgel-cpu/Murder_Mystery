import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';

/// Was hinter einer Tür, in einer Lade oder unter einem Deckel zu sehen ist.
/// Immer Alltägliches: Nichts davon ist eine Spur oder soll so aussehen.
enum Fuellung { kleider, waesche, geschirr, vorrat, akten, papiere, stoffe, werkzeug, stroh, frost, blech, pendel, wertsachen, saiten, vale, leer }

/// Woraus eine Tür ist.
enum _Blatt { holz, spiegel, blech, glas, bild }

/// Ein beweglicher Teil eines Möbels, in den Maßen der Zeichnung ([IsoPen]).
sealed class _Teil {
  const _Teil();
}

/// Hohlraum hinter der Vorderseite bei [v].
class _Raum extends _Teil {
  const _Raum(this.u0, this.u1, this.z0, this.z1, this.v, this.inhalt, {this.tief = 0.42, this.hell});
  final double u0, u1, z0, z1, v, tief;
  final Fuellung inhalt;

  /// Lampe im Innern (Kühlschrank).
  final Color? hell;
}

/// Türflügel: Das Scharnier sitzt bei [u0] ([links]) oder bei [u1].
class _Fluegel extends _Teil {
  const _Fluegel(this.u0, this.u1, this.z0, this.z1, this.v, {required this.links, this.blatt = _Blatt.holz, this.weit = 2.12});
  final double u0, u1, z0, z1, v;
  final bool links;
  final _Blatt blatt;

  /// So weit (im Bogenmaß) geht er auf, wenn er sonst das Innere verdeckt.
  final double weit;
}

/// Schublade, die um [zug] Kacheln herauskommt.
class _Lade extends _Teil {
  const _Lade(this.u0, this.u1, this.z0, this.z1, this.v, this.inhalt, {this.zug = 0.3});
  final double u0, u1, z0, z1, v, zug;
  final Fuellung inhalt;
}

/// Deckel mit Scharnier an der Hinterkante [v0], Oberkante des Kastens bei [z].
class _Deckel extends _Teil {
  const _Deckel(this.u0, this.v0, this.u1, this.v1, this.z, this.inhalt, {this.tief = 0.26, this.futter});
  final double u0, v0, u1, v1, z, tief;
  final Fuellung inhalt;
  final Color? futter;
}

/// Klappe mit Scharnier unten (Backofen).
class _Klappe extends _Teil {
  const _Klappe(this.u0, this.u1, this.z0, this.z1, this.v);
  final double u0, u1, z0, z1, v;
}

/// Was sich nicht als Tür, Lade oder Deckel beschreiben lässt.
enum _Eigen { buecher, decke, kissen, fass }

class _Sonder extends _Teil {
  const _Sonder(this.art);
  final _Eigen art;
}

/// Möbel, die aufgehen: Türen schwingen, Laden kommen heraus, Deckel klappen
/// hoch. Gezeichnet wird über das geschlossene Möbel, Schritt für Schritt von
/// zu (0) bis offen (1).
class DingOeffnung {
  DingOeffnung(this.pal, {this.kulisse = ''});

  final ScenePalette pal;

  /// Nur im Zug ist `seat` ein Zugsitz, sonst ein Sessel.
  final String kulisse;

  static const _white = Color(0xFFFFFFFF);
  static const _black = Color(0xFF000000);
  static const _brass = Color(0xFFC8A24A);
  static const _papier = Color(0xFFE9E2CF);
  static const _stahl = Color(0xFF7D868D);

  static const _plan = <String, List<_Teil>>{
    'cabinet': [
      _Raum(0.1, 0.9, 0.11, 0.5, 0.6, Fuellung.geschirr),
      _Fluegel(0.1, 0.495, 0.11, 0.5, 0.6, links: true),
      _Fluegel(0.505, 0.9, 0.11, 0.5, 0.6, links: false),
      _Lade(0.1, 0.9, 0.53, 0.62, 0.6, Fuellung.stoffe, zug: 0.22),
    ],
    'wardrobe': [
      _Raum(0.07, 0.93, 0.35, 1.55, 0.66, Fuellung.kleider, tief: 0.5),
      _Fluegel(0.07, 0.495, 0.35, 1.55, 0.66, links: true),
      _Fluegel(0.505, 0.93, 0.35, 1.55, 0.66, links: false, blatt: _Blatt.spiegel),
    ],
    'siegelschrank': [
      _Raum(0.09, 0.91, 0.17, 1.55, 0.66, Fuellung.akten, tief: 0.46),
      _Fluegel(0.09, 0.495, 0.17, 1.55, 0.66, links: true),
      _Fluegel(0.505, 0.91, 0.17, 1.55, 0.66, links: false),
    ],
    'valeschrank': [
      _Raum(0.2, 0.8, 0.18, 1.54, 0.66, Fuellung.vale, tief: 0.2),
      _Fluegel(0.2, 0.498, 0.18, 1.54, 0.66, links: true, weit: 2.6),
      _Fluegel(0.502, 0.8, 0.18, 1.54, 0.66, links: false, weit: 2.6),
    ],
    'seekiste': [_Deckel(0.06, 0.2, 0.94, 0.8, 0.42, Fuellung.stoffe, futter: Color(0xFF7A6A4A))],
    'radiokommode': [
      _Lade(0.09, 0.91, 0.273, 0.418, 0.66, Fuellung.stoffe, zug: 0.14),
      _Lade(0.09, 0.91, 0.436, 0.581, 0.66, Fuellung.papiere, zug: 0.3),
    ],
    'tonbandtisch': _schreibtisch,
    'telefontisch': _schreibtisch,
    'umzugskisten': [_Deckel(0.14, 0.14, 0.7, 0.52, 0.76, Fuellung.papiere)],
    'tassenbord': [
      _Raum(0.06, 0.94, 0.06, 0.5, 0.8, Fuellung.geschirr),
      _Fluegel(0.06, 0.495, 0.06, 0.5, 0.8, links: true),
      _Fluegel(0.505, 0.94, 0.06, 0.5, 0.8, links: false),
    ],
    'zettelkuehlschrank': [
      _Raum(0.13, 0.87, 0.14, 0.97, 0.7, Fuellung.vorrat, hell: Color(0xFFFFF3D0)),
      _Fluegel(0.1, 0.9, 0.12, 1.0, 0.7, links: true, blatt: _Blatt.blech),
    ],
    'desk': _schreibtisch,
    'anrufbeantworter': _schreibtisch,
    'table': _tischlade,
    'lesetisch': _tischlade,
    'chemiekasten': _tischlade,
    'kartentisch': _tischlade,
    'schreibmaschine': _tischlade,
    'counter': _theke,
    'party_theke': _theke,
    'party_anrichte': _theke,
    'party_buffet': _tischlade,
    'party_kaffee': _theke,
    'party_teekocher': _theke,
    'crate': [_Deckel(0.1, 0.1, 0.9, 0.9, 0.6, Fuellung.stroh)],
    'geraetekiste': [_Deckel(0.03, 0.17, 0.97, 0.83, 0.45, Fuellung.werkzeug)],
    'party_truhe': [_Deckel(0.1, 0.23, 0.9, 0.77, 0.44, Fuellung.stoffe, futter: Color(0xFF6E3A44))],
    'teekiste': [_Deckel(0.08, 0.14, 0.92, 0.86, 0.5, Fuellung.stroh)],
    'luggage': [_Deckel(0.2, 0.3, 0.74, 0.7, 0.42, Fuellung.waesche, tief: 0.14, futter: Color(0xFF8C5F63))],
    'ueberseekoffer': [_Deckel(0.04, 0.19, 0.96, 0.83, 0.4, Fuellung.waesche, futter: Color(0xFF8C7A5C))],
    'tiefkuehltruhe': [_Deckel(0.02, 0.11, 0.98, 0.87, 0.57, Fuellung.frost, futter: Color(0xFFE4EAEC))],
    'piano': [_Deckel(0.04, 0.08, 0.96, 0.52, 0.82, Fuellung.saiten, tief: 0.3)],
    'fridge': [
      _Raum(0.13, 0.87, 0.06, 0.96, 0.7, Fuellung.vorrat, hell: Color(0xFFFFF3D0)),
      _Fluegel(0.1, 0.9, 0.02, 0.98, 0.7, links: true, blatt: _Blatt.blech),
    ],
    'eisschrank': [
      _Raum(0.53, 0.87, 0.12, 1.16, 0.68, Fuellung.vorrat),
      _Fluegel(0.53, 0.87, 0.12, 1.16, 0.68, links: true),
    ],
    'aktenschrank': [
      _Lade(0.2, 0.8, 0.62, 0.88, 0.66, Fuellung.akten, zug: 0.36),
      _Lade(0.2, 0.8, 0.905, 1.165, 0.66, Fuellung.akten, zug: 0.1),
    ],
    'tresor': [
      _Raum(0.2, 0.8, 0.12, 0.9, 0.68, Fuellung.wertsachen),
      _Fluegel(0.2, 0.8, 0.12, 0.9, 0.68, links: true, blatt: _Blatt.blech),
    ],
    'waschmaschine': _trommel,
    'trockner': _trommel,
    'nachttisch': [
      _Lade(0.26, 0.74, 0.13, 0.25, 0.78, Fuellung.stoffe, zug: 0.12),
      _Lade(0.26, 0.74, 0.28, 0.4, 0.78, Fuellung.papiere, zug: 0.26),
    ],
    'sekretaer': [
      _Lade(0.13, 0.87, 0.06, 0.18, 0.56, Fuellung.stoffe, zug: 0.14),
      _Lade(0.13, 0.87, 0.2, 0.32, 0.56, Fuellung.papiere, zug: 0.34),
    ],
    'sideboard': [
      _Raum(0.06, 0.32, 0.14, 0.4, 0.7, Fuellung.geschirr),
      _Fluegel(0.06, 0.32, 0.14, 0.4, 0.7, links: true),
      _Raum(0.68, 0.94, 0.14, 0.4, 0.7, Fuellung.geschirr),
      _Fluegel(0.68, 0.94, 0.14, 0.4, 0.7, links: false),
      _Lade(0.37, 0.63, 0.43, 0.53, 0.7, Fuellung.stoffe, zug: 0.24),
    ],
    'gemaelde': [
      _Lade(0.14, 0.86, 0.23, 0.38, 0.5, Fuellung.papiere, zug: 0.24),
      _Raum(0.32, 0.68, 0.72, 1.04, 0.06, Fuellung.leer, tief: 0.2),
      _Fluegel(0.12, 0.88, 0.56, 1.2, 0.08, links: true, blatt: _Blatt.bild),
    ],
    'schrankkoffer': [_Lade(0.53, 0.88, 0.63, 0.87, 0.7, Fuellung.waesche, zug: 0.26)],
    'vitrine': [
      _Fluegel(0.1, 0.9, 0.53, 1.28, 0.74, links: true, blatt: _Blatt.glas),
    ],
    'pokalschrank': [
      _Fluegel(0.08, 0.5, 0.06, 1.42, 0.505, links: true, blatt: _Blatt.glas),
      _Fluegel(0.5, 0.92, 0.06, 1.42, 0.505, links: false, blatt: _Blatt.glas),
    ],
    'stove': [
      _Raum(0.17, 0.83, 0.1, 0.4, 0.86, Fuellung.blech, tief: 0.55),
      _Klappe(0.14, 0.86, 0.08, 0.42, 0.86),
    ],
    'clock': [
      _Raum(0.35, 0.65, 0.42, 1.24, 0.56, Fuellung.pendel, tief: 0.26),
      _Fluegel(0.31, 0.69, 0.38, 1.28, 0.56, links: true, blatt: _Blatt.glas),
    ],
    'barrel': [_Sonder(_Eigen.fass)],
    'bookshelf': [_Sonder(_Eigen.buecher)],
    'bed': [_Sonder(_Eigen.decke)],
    'sofa': [_Sonder(_Eigen.kissen)],
    'armchair': [_Sonder(_Eigen.kissen)],
    'seat': [_Sonder(_Eigen.kissen)],
  };

  static const _schreibtisch = <_Teil>[
    _Lade(0.07, 0.41, 0.01, 0.14, 0.82, Fuellung.stoffe, zug: 0.1),
    _Lade(0.07, 0.41, 0.16, 0.28, 0.82, Fuellung.papiere, zug: 0.2),
    _Lade(0.07, 0.41, 0.3, 0.43, 0.82, Fuellung.papiere, zug: 0.36),
  ];
  static const _tischlade = <_Teil>[_Lade(0.3, 0.7, 0.29, 0.375, 0.82, Fuellung.papiere, zug: 0.3)];
  static const _theke = <_Teil>[
    _Raum(0.05, 0.95, 0.08, 0.38, 0.8, Fuellung.geschirr),
    _Fluegel(0.03, 0.495, 0.07, 0.39, 0.8, links: true),
    _Fluegel(0.505, 0.97, 0.07, 0.39, 0.8, links: false),
    _Lade(0.03, 0.49, 0.41, 0.53, 0.8, Fuellung.stoffe, zug: 0.24),
  ];
  static const _trommel = <_Teil>[
    _Raum(0.29, 0.71, 0.11, 0.53, 0.8, Fuellung.waesche, tief: 0.5),
    _Fluegel(0.27, 0.73, 0.09, 0.55, 0.8, links: true, blatt: _Blatt.blech),
  ];

  static String _art(PropDef p) => p.gestalt ?? p.type;

  /// Alle Arten und Gestalten, die aufgehen (Bildwerkstatt, Tests).
  static Iterable<String> get arten => _plan.keys;

  /// Lässt sich [p] in der Szene öffnen?
  static bool kann(PropDef p) => _plan.containsKey(_art(p));

  /// Bildfeld des Möbels samt aufgeschwungenen Türen und hochgeklapptem Deckel.
  static Rect feld(PropDef p) {
    final zu = Iso.tileBounds(p.x, p.y, p.hoehe + 0.4, 8);
    return Rect.fromLTRB(zu.left - Iso.halfW * 0.6, zu.top - Iso.unitZ * 0.6, zu.right + Iso.halfW * 0.6, zu.bottom + Iso.halfH * 0.7);
  }

  /// Grundfarbe des Möbels, wie es geschlossen gezeichnet ist.
  Color _farbe(PropDef p) {
    final eigen = parseHex(p.color);
    return switch (_art(p)) {
      'bookshelf' => eigen ?? pal.darkWood,
      'counter' => eigen ?? mix(pal.wood, const Color(0xFF6A6F66), 0.35),
      'party_theke' || 'party_anrichte' || 'party_kaffee' || 'party_teekocher' => mix(pal.wood, const Color(0xFF5E4A3A), 0.4),
      'crate' => eigen ?? const Color(0xFF8B6A44),
      'geraetekiste' => const Color(0xFF7D6242),
      'teekiste' => const Color(0xFFA9824E),
      'luggage' => mix(const Color(0xFF3F5A4A), eigen ?? const Color(0xFF7A4B2A), 0.2),
      'ueberseekoffer' => const Color(0xFF3E4F48),
      'tiefkuehltruhe' || 'waschmaschine' || 'trockner' => const Color(0xFFDADCD8),
      'piano' => eigen ?? const Color(0xFF17151A),
      'fridge' => eigen ?? const Color(0xFFD8D2C2),
      'eisschrank' => const Color(0xFFA77B47),
      'siegelschrank' => const Color(0xFF3E2A20),
      'valeschrank' => const Color(0xFF4A2F22),
      'seekiste' => const Color(0xFF4F6A6C),
      'umzugskisten' => const Color(0xFFB58A58),
      'zettelkuehlschrank' => const Color(0xFFCFDCCB),
      'tassenbord' => mix(pal.wood, const Color(0xFFD8C08A), 0.35),
      'radiokommode' => mix(pal.wood, const Color(0xFF7A3E22), 0.35),
      'aktenschrank' => const Color(0xFF75807A),
      'tresor' => eigen ?? const Color(0xFF5C6370),
      'sekretaer' => mix(pal.wood, const Color(0xFF6B2E1C), 0.35),
      'sideboard' => mix(pal.wood, const Color(0xFF6B2E1C), 0.25),
      'schrankkoffer' => const Color(0xFF8C5F63),
      'stove' => eigen ?? const Color(0xFF2A2A2E),
      'clock' => eigen ?? mix(pal.darkWood, const Color(0xFF4A2A18), 0.4),
      'vitrine' => pal.darkWood,
      'barrel' => eigen ?? const Color(0xFF6E4A2C),
      'bed' => eigen ?? mix(pal.fabric, const Color(0xFF3A3F6A), 0.4),
      'sofa' => eigen ?? mix(const Color(0xFF2F5A45), pal.fabric, 0.15),
      'seat' when kulisse == 'gleis' => eigen ?? mix(const Color(0xFF2E3F66), pal.fabric, 0.3),
      'armchair' || 'seat' => eigen ?? pal.fabric,
      _ => eigen ?? pal.wood,
    };
  }

  /// Zeichnet [p] zu [grad] offen (0 zu, 1 offen) über das geschlossene Bild.
  /// [inhalt] ersetzt, was sonst darin liegt.
  void male(Canvas c, PropDef p, double grad, {bool east = false, Fuellung? inhalt}) {
    final plan = _plan[_art(p)];
    if (plan == null || grad <= 0.005) return;
    final pen = IsoPen(c, p.x.toDouble(), p.y.toDouble(), east: east);
    final f = _farbe(p);
    final rng = Rng((p.x * 7919 + p.y * 104729 + 17) & 0x7fffffff);
    final g = grad.clamp(0.0, 1.0);
    var laden = 0;
    final viele = plan.whereType<_Lade>().length;
    for (final t in plan) {
      switch (t) {
        case _Raum():
          _raum(pen, t, inhalt ?? t.inhalt, f, rng, runderRand: _art(p) == 'waschmaschine' || _art(p) == 'trockner');
        case _Fluegel():
          _fluegel(pen, t, f, g);
        case _Lade():
          // Mehrere Laden kommen kurz nacheinander heraus.
          final ab = viele <= 1 ? 0.0 : 0.3 * laden++ / (viele - 1);
          _lade(pen, t, inhalt ?? t.inhalt, f, ((g - ab) / (1 - ab)).clamp(0.0, 1.0), rng);
        case _Deckel():
          _deckel(pen, t, _art(p) == 'crate' ? math.min(p.spec.height, 0.6) : t.z, inhalt ?? t.inhalt, f, g, rng);
        case _Klappe():
          _klappe(pen, t, f, g);
        case _Sonder(:final art):
          switch (art) {
            case _Eigen.fass:
              _fass(pen, f, g);
            case _Eigen.buecher:
              _buecher(pen, f, g, rng);
            case _Eigen.decke:
              _decke(pen, f, g);
            case _Eigen.kissen:
              _kissen(pen, _art(p) == 'seat' && kulisse != 'gleis' ? 'armchair' : _art(p), f, g);
          }
      }
    }
  }

  // --- Bausteine ---------------------------------------------------------------

  Paint _strich(Color col, double w) => Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;

  /// Hohlraum: Rückwand, sichtbare Seitenwand, Boden und Inhalt, beschnitten
  /// auf die Öffnung.
  void _raum(IsoPen pen, _Raum r, Fuellung inhalt, Color f, Rng rng, {bool runderRand = false}) {
    final c = pen.c;
    c.save();
    if (runderRand) {
      final rand = Path();
      final m = Offset((r.u0 + r.u1) / 2, (r.z0 + r.z1) / 2);
      for (var i = 0; i < 28; i++) {
        final a = i / 28 * math.pi * 2;
        final o = pen.p(m.dx + math.cos(a) * (r.u1 - r.u0) / 2, r.v, m.dy + math.sin(a) * (r.z1 - r.z0) / 2);
        i == 0 ? rand.moveTo(o.dx, o.dy) : rand.lineTo(o.dx, o.dy);
      }
      c.clipPath(rand..close());
    } else {
      c.clipPath(Path()..addPolygon(pen.frontQuad(r.u0, r.u1, r.z0, r.z1, r.v), true));
    }
    final h = r.v - r.tief;
    final innen = r.hell == null ? shade(f, -0.62) : shade(f, -0.1);
    pen.frontRect(r.u0, r.u1, r.z0, r.z1, h, pen.fill(innen));
    final s = pen.sideU(r.u1, r.u0);
    pen.poly([pen.p(s, h, r.z0), pen.p(s, r.v, r.z0), pen.p(s, r.v, r.z1), pen.p(s, h, r.z1)], pen.fill(shade(innen, r.hell == null ? 0.12 : -0.14)));
    pen.topRect(r.u0, h, r.u1, r.v, r.z0, pen.fill(shade(innen, r.hell == null ? 0.2 : 0.06)));
    if (r.hell case final hell?) {
      final m = pen.p((r.u0 + r.u1) / 2, h, r.z1 - 0.12);
      c.drawCircle(m, 26, Paint()..shader = Gradient.radial(m, 26, [withAlpha(hell, 0.85), withAlpha(hell, 0)]));
    }
    final mitte = r.v - r.tief * 0.5;
    pen.onFront(mitte, () => _stehend(c, inhalt, Rect.fromLTRB(r.u0, r.z0, r.u1, r.z1), f, rng));
    // Oben fällt Schatten hinein.
    if (r.hell == null) {
      final a = pen.p((r.u0 + r.u1) / 2, r.v, r.z1), b = a.translate(0, (r.z1 - r.z0) * Iso.unitZ * 0.6);
      pen.frontRect(r.u0, r.u1, r.z0, r.z1, r.v, Paint()..shader = Gradient.linear(a, b, [withAlpha(_black, 0.5), withAlpha(_black, 0)]));
    }
    c.restore();
  }

  void _fluegel(IsoPen pen, _Fluegel t, Color f, double g) {
    final c = pen.c;
    final w = t.u1 - t.u0;
    // Der Flügel, der dem Betrachter das Innere verdecken würde, geht weiter auf.
    final fern = t.links == pen.east;
    final a = g * (fern ? t.weit : 1.86);
    final s = t.links ? 1.0 : -1.0;
    final uh = t.links ? t.u0 : t.u1;
    final du = s * math.cos(a), dv = math.sin(a);
    final o = pen.p(uh, t.v, 0), e = pen.p(uh + du, t.v + dv, 0), z = pen.p(uh, t.v, 1);
    final ua = e - o, za = z - o;
    // Zeigt die Außenseite zum Betrachter? Beim geschlossenen Flügel ja.
    final vorn = pen.p(1, 0, 0) - pen.p(0, 0, 0);
    final aussen = (ua.dx * za.dy - ua.dy * za.dx) * s * (vorn.dx * za.dy - vorn.dy * za.dx) > 0;
    // Schatten auf dem Boden
    if (t.z0 < 0.2 && g > 0.1) {
      pen.poly([pen.p(uh, t.v, 0), pen.p(uh + du * w, t.v + dv * w, 0), pen.p(uh + du * w * 0.9 + 0.08, t.v + dv * w + 0.1, 0), pen.p(uh + 0.1, t.v + 0.06, 0)], pen.fill(withAlpha(_black, 0.22 * g)));
    }
    // Licht: Je mehr sich der Flügel aus der Vorderseite dreht, desto dunkler.
    final licht = (aussen ? -0.2 : -0.12) * dv.abs();
    c.save();
    c.transform(IsoPen.ebene(o, ua, za));
    final r = Rect.fromLTRB(0, t.z0, w, t.z1);
    switch (t.blatt) {
      case _Blatt.glas:
        c.drawRect(r, Paint()..color = withAlpha(const Color(0xFFCDE9EE), 0.2));
        c.drawPath(Path()..addPolygon([Offset(w * 0.15, t.z1 - 0.03), Offset(w * 0.45, t.z1 - 0.03), Offset(w * 0.25, t.z0 + 0.04), Offset(w * 0.12, t.z0 + 0.04)], true), Paint()..color = withAlpha(_white, 0.22));
        c.drawRect(r.deflate(0.014), _strich(shade(f, 0.12 + licht), 0.034));
      case _Blatt.bild:
        if (aussen) {
          c.drawRect(r, Paint()..color = shade(_brass, licht));
          c.drawRect(r.deflate(0.07), Paint()..shader = Gradient.linear(r.bottomLeft, r.topLeft, const [Color(0xFF7FA3B8), Color(0xFF58703F)]));
        } else {
          c.drawRect(r, Paint()..color = shade(const Color(0xFF8A7352), licht));
          c.drawRect(r.deflate(0.08), Paint()..color = shade(const Color(0xFFB7A582), licht - 0.1));
          c.drawLine(Offset(w * 0.5, t.z0 + 0.04), Offset(w * 0.5, t.z1 - 0.04), _strich(shade(const Color(0xFF8A7352), -0.2), 0.03));
        }
      case _Blatt.blech:
        c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.03)), Paint()..shader = Gradient.linear(r.bottomLeft, r.topRight, [shade(f, 0.12 + licht), shade(f, -0.12 + licht)]));
        if (!aussen) {
          c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.06), const Radius.circular(0.03)), Paint()..color = shade(f, -0.22 + licht));
          c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.05), const Radius.circular(0.03)), _strich(shade(f, 0.25), 0.012));
          if (r.height > 0.6) {
            // Fächer in der Tür
            for (final k in const [0.2, 0.52]) {
              final zz = t.z0 + r.height * k;
              c.drawRect(Rect.fromLTRB(0.08, zz, w - 0.08, zz + 0.07), Paint()..color = shade(f, 0.06));
              c.drawRect(Rect.fromLTRB(0.08, zz, w - 0.08, zz + 0.012), Paint()..color = shade(f, -0.35));
            }
          }
        }
      case _Blatt.holz || _Blatt.spiegel:
        final col = shade(f, (aussen ? 0.02 : -0.1) + licht);
        c.drawRect(r, Paint()..color = col);
        final innen = r.deflate(math.min(0.045, r.shortestSide * 0.16));
        if (aussen && t.blatt == _Blatt.spiegel) {
          c.drawRRect(RRect.fromRectAndRadius(innen, const Radius.circular(0.05)), Paint()..shader = Gradient.linear(innen.bottomLeft, innen.topRight, const [Color(0xFFA9B9C4), Color(0xFF55626D), Color(0xFF8595A1)], const [0, 0.5, 1]));
          c.drawRRect(RRect.fromRectAndRadius(innen, const Radius.circular(0.05)), _strich(_brass, 0.016));
        } else {
          c.drawRect(innen, Paint()..shader = Gradient.linear(innen.bottomLeft, innen.topRight, [shade(col, -0.22), shade(col, -0.04)]));
          c.drawRect(innen, _strich(withAlpha(shade(col, -0.6), 0.6), 0.01));
          if (!aussen && r.height > 0.8) {
            // Leiste mit Haken auf der Innenseite
            c.drawRect(Rect.fromLTRB(0.05, t.z1 - 0.3, w - 0.05, t.z1 - 0.25), Paint()..color = shade(col, 0.2));
            for (final k in const [0.3, 0.7]) {
              c.drawCircle(Offset(w * k, t.z1 - 0.28), 0.014, Paint()..color = _brass);
            }
          }
        }
        if (aussen) c.drawCircle(Offset(w - 0.05, (t.z0 + t.z1) / 2), 0.018, Paint()..color = _brass);
    }
    // Stirnkante des Blatts
    c.drawLine(Offset(w, t.z0), Offset(w, t.z1), _strich(shade(t.blatt == _Blatt.bild ? _brass : f, 0.3), 0.022));
    c.restore();
  }

  void _lade(IsoPen pen, _Lade t, Fuellung inhalt, Color f, double g, Rng rng) {
    if (g <= 0.01) return;
    final zug = t.zug * g, v1 = t.v + zug;
    final hoch = t.z1 - t.z0;
    // Dunkler Schlitz im Möbel
    pen.frontRect(t.u0, t.u1, t.z0, t.z1, t.v, pen.fill(shade(f, -0.75)));
    // Schatten der Lade auf dem, was darunter liegt
    pen.poly([pen.p(t.u0, t.v, t.z0), pen.p(t.u1, t.v, t.z0), pen.p(t.u1, v1, t.z0), pen.p(t.u0, v1, t.z0)].map((o) => o.translate(0, 2.4)).toList(), pen.fill(withAlpha(_black, 0.26)));
    final u0 = t.u0 + 0.015, u1 = t.u1 - 0.015;
    // Boden, ferne Innenwand, Inhalt, nahe Außenwand, Blende
    pen.topRect(u0, t.v, u1, v1, t.z0 + 0.015, pen.fill(shade(f, -0.5)));
    final fern = pen.sideU(u1, u0), nah = pen.sideU(u0, u1);
    final zo = t.z1 - hoch * 0.12;
    pen.poly([pen.p(fern, t.v, t.z0), pen.p(fern, v1, t.z0), pen.p(fern, v1, zo), pen.p(fern, t.v, zo)], pen.fill(shade(f, -0.32)));
    if (zug > 0.07) {
      final c = pen.c;
      c.save();
      c.clipPath(Path()..addPolygon([pen.p(u0, t.v, zo + 0.08), pen.p(u1, t.v, zo + 0.08), pen.p(u1, v1, zo + 0.08), pen.p(u1, v1, t.z0), pen.p(u0, v1, t.z0), pen.p(u0, v1, zo)], true));
      _liegend(pen, inhalt, u0 + 0.02, t.v + 0.01, u1 - 0.02, v1 - 0.02, t.z0 + hoch * 0.45, f, rng);
      c.restore();
    }
    pen.poly([pen.p(nah, t.v, t.z0), pen.p(nah, v1, t.z0), pen.p(nah, v1, zo), pen.p(nah, t.v, zo)], pen.fill(shade(f, -0.2)));
    pen.c.drawLine(pen.p(nah, t.v, zo), pen.p(nah, v1, zo), pen.stroke(withAlpha(shade(f, 0.4), 0.5), 0.7));
    pen.box(t.u0, v1 - 0.012, t.u1, v1 + 0.018, t.z0, t.z1, shade(f, 0.05), edge: withAlpha(shade(f, 0.5), 0.6));
    pen.onFront(v1 + 0.018, () {
      final c = pen.c;
      final r = Rect.fromLTRB(t.u0, t.z0, t.u1, t.z1).deflate(math.min(0.018, hoch * 0.16));
      c.drawRect(r, _strich(withAlpha(shade(f, -0.55), 0.7), 0.01));
      final m = r.center;
      if (r.width > 0.5) {
        for (final d in const [-0.22, 0.22]) {
          c.drawCircle(m.translate(r.width * d, 0), 0.018, Paint()..color = _brass);
        }
      } else {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 0.11, height: 0.024), const Radius.circular(0.012)), Paint()..color = _brass);
      }
    });
  }

  void _deckel(IsoPen pen, _Deckel t, double z, Fuellung inhalt, Color f, double g, Rng rng) {
    final c = pen.c;
    final a = g * 1.78;
    final l = t.v1 - t.v0;
    final v1 = t.v0 + math.cos(a) * l, z1 = z + math.sin(a) * l;
    // Innenraum
    c.save();
    c.clipPath(Path()..addPolygon(pen.topQuad(t.u0, t.v0, t.u1, t.v1, z), true));
    final innen = t.futter ?? shade(f, -0.45);
    pen.topRect(t.u0, t.v0, t.u1, t.v1, z, pen.fill(shade(innen, -0.45)));
    pen.frontRect(t.u0, t.u1, z - t.tief, z, t.v0 + 0.02, pen.fill(shade(innen, -0.12)));
    final s = pen.sideU(t.u1, t.u0);
    pen.poly([pen.p(s, t.v0, z - t.tief), pen.p(s, t.v1, z - t.tief), pen.p(s, t.v1, z), pen.p(s, t.v0, z)], pen.fill(shade(innen, -0.28)));
    c.restore();
    c.save();
    // Der Inhalt darf ein wenig herausschauen, aber nicht nach vorn.
    c.clipPath(Path()..addPolygon([pen.p(t.u0, t.v0, z + 0.3), pen.p(t.u1, t.v0, z + 0.3), pen.p(t.u1, t.v0, z), pen.p(t.u1, t.v1, z), pen.p(t.u0, t.v1, z), pen.p(t.u0, t.v0, z)], true));
    _liegend(pen, inhalt, t.u0 + 0.05, t.v0 + 0.05, t.u1 - 0.05, t.v1 - 0.03, z - t.tief * 0.45, f, rng);
    c.restore();
    // Rand des Kastens
    final rand = pen.stroke(shade(f, 0.25), 1.6)..strokeCap = StrokeCap.butt;
    c.drawPath(Path()..addPolygon(pen.topQuad(t.u0 + 0.01, t.v0 + 0.01, t.u1 - 0.01, t.v1 - 0.01, z), true), rand);
    // Deckel: erst sieht man die Oberseite, dann das Futter
    final innenSeite = a > 0.95;
    final q = [pen.p(t.u0, t.v0, z), pen.p(t.u1, t.v0, z), pen.p(t.u1, v1, z1), pen.p(t.u0, v1, z1)];
    pen.poly(q, Paint()..shader = Gradient.linear(q[0], q[3], innenSeite ? [shade(innen, -0.2), shade(innen, 0.16)] : [shade(f, 0.05), shade(f, 0.2)]));
    if (innenSeite) {
      Offset i(double k, double j) => Offset.lerp(Offset.lerp(q[0], q[1], k)!, Offset.lerp(q[3], q[2], k)!, j)!;
      c.drawPath(Path()..addPolygon([i(0.07, 0.1), i(0.93, 0.1), i(0.93, 0.9), i(0.07, 0.9)], true), pen.stroke(withAlpha(shade(innen, 0.5), 0.5), 0.8));
      if (t.futter == null) {
        for (final k in const [0.33, 0.66]) {
          c.drawLine(i(k, 0.06), i(k, 0.94), pen.stroke(withAlpha(shade(innen, -0.5), 0.6), 0.8));
        }
      } else {
        // Tasche im Futter
        c.drawPath(Path()..addPolygon([i(0.16, 0.2), i(0.84, 0.2), i(0.84, 0.52), i(0.16, 0.52)], true), pen.fill(withAlpha(shade(innen, -0.35), 0.6)));
        c.drawLine(i(0.16, 0.52), i(0.84, 0.52), pen.stroke(withAlpha(shade(innen, 0.45), 0.7), 0.9));
      }
    }
    // Stärke des Deckels an der Vorderkante
    c.drawLine(q[3], q[2], pen.stroke(shade(f, 0.32), 2.2));
    c.drawLine(q[1], q[2], pen.stroke(shade(f, -0.1), 1.6));
    c.drawLine(q[0], q[3], pen.stroke(shade(f, 0.12), 1.4));
  }

  void _klappe(IsoPen pen, _Klappe t, Color f, double g) {
    final h = t.z1 - t.z0, a = g * math.pi / 2;
    final v = t.v + math.sin(a) * h * 0.9, z = t.z0 + math.cos(a) * h;
    final q = [pen.p(t.u0, t.v, t.z0), pen.p(t.u1, t.v, t.z0), pen.p(t.u1, v, z), pen.p(t.u0, v, z)];
    pen.poly([for (final o in q) o.translate(0, 5 * g)], pen.fill(withAlpha(_black, 0.3 * g)));
    pen.poly(q, Paint()..shader = Gradient.linear(q[0], q[3], [shade(f, 0.05), shade(f, 0.28)]));
    Offset i(double k, double j) => Offset.lerp(Offset.lerp(q[0], q[1], k)!, Offset.lerp(q[3], q[2], k)!, j)!;
    pen.poly([i(0.12, 0.2), i(0.88, 0.2), i(0.88, 0.8), i(0.12, 0.8)], pen.fill(const Color(0xFF15161A)));
    pen.c.drawLine(q[3], q[2], pen.stroke(pal.metal, 2));
  }

  // --- Einzelne Möbel ------------------------------------------------------------

  /// Offenes Fass: der Deckel lehnt daneben.
  void _fass(IsoPen pen, Color f, double g) {
    const hoch = 0.7, r = 0.215;
    pen.oval(0.5, 0.5, hoch - 0.005, r, pen.fill(shade(f, -0.78)));
    final c = pen.c;
    c.save();
    c.clipPath(Path()..addOval(pen.groundOval(0.5, 0.5, hoch - 0.005, r)));
    pen.oval(0.5, 0.5, hoch - 0.14, r, pen.fill(shade(const Color(0xFFB79A5E), -0.2)));
    for (var i = 0; i < 9; i++) {
      final a = i * 0.7;
      pen.oval(0.5 + math.cos(a) * 0.1, 0.5 + math.sin(a) * 0.1, hoch - 0.12, 0.045, pen.fill(shade(const Color(0xFFC4A768), i.isEven ? 0.1 : -0.12)));
    }
    c.restore();
    // Der Deckel gleitet an die Seite und lehnt sich an.
    final m = Offset.lerp(pen.p(0.5, 0.5, hoch), pen.p(0.62, 0.92, 0.2), _Kurve.weich(g))!;
    final schief = _Kurve.weich(g);
    c.save();
    c.translate(m.dx, m.dy);
    c.rotate(-0.5 * schief);
    final rw = 0.25 * IsoPen.rx, rh = lerpDouble(0.25 * IsoPen.ry, rw * 0.86, schief)!;
    final o = Rect.fromCenter(center: Offset.zero, width: rw * 2, height: rh * 2);
    c.drawOval(o.translate(1.4, 1.4), Paint()..color = shade(f, -0.5));
    c.drawOval(o, Paint()..color = shade(f, 0.1));
    c.save();
    c.clipPath(Path()..addOval(o));
    for (final k in const [-0.5, 0.0, 0.5]) {
      c.drawLine(Offset(rw * k, -rh), Offset(rw * k, rh), _strich(withAlpha(shade(f, -0.6), 0.6), 0.8));
    }
    c.restore();
    c.drawOval(o, _strich(shade(f, 0.35), 0.8));
    c.restore();
  }

  /// Durchgesehenes Regal: Bücher vorgezogen und schräg, ein Stapel am Boden.
  void _buecher(IsoPen pen, Color f, double g, Rng rng) {
    const farben = [Color(0xFF7A2430), Color(0xFF2F4A3A), Color(0xFF263A5C), Color(0xFF8C6A2C), Color(0xFFCFC2A2)];
    // Lücke im zweiten Fach von oben
    pen.onFront(0.5, () {
      final c = pen.c;
      c.drawRect(Rect.fromLTRB(0.3, 0.81, 0.3 + 0.36 * g, 1.1), Paint()..color = shade(f, -0.72));
      if (g > 0.5) {
        c.save();
        c.translate(0.56, 0.815);
        c.rotate(-0.42);
        c.drawRect(const Rect.fromLTRB(0, 0, 0.05, 0.25), Paint()..color = farben[1]);
        c.drawRect(const Rect.fromLTRB(0, 0.17, 0.05, 0.19), Paint()..color = withAlpha(pal.trim, 0.6));
        c.restore();
      }
    });
    // Zwei Bücher stehen vor
    for (final (u, z, k) in const [(0.16, 0.45, 0), (0.74, 0.45, 2)]) {
      pen.box(u, 0.5, u + 0.055, 0.5 + 0.13 * g, z, z + 0.24, farben[k], top: _papier, edge: withAlpha(_white, 0.2));
    }
    // Stapel auf dem Boden, das oberste Buch liegt offen
    final fallen = ((g - 0.35) / 0.65).clamp(0.0, 1.0);
    if (fallen <= 0) return;
    for (var i = 0; i < 3; i++) {
      final z = i * 0.055 + (1 - fallen) * 0.35;
      pen.box(0.2 + i * 0.02, 0.64 + (i % 2) * 0.03, 0.46 + i * 0.01, 0.84, z, z + 0.05, farben[(i + 1) % 5], south: _papier, edge: withAlpha(_white, 0.15));
    }
    final zz = 0.17 + (1 - fallen) * 0.35;
    pen.poly([pen.p(0.18, 0.66, zz + 0.03), pen.p(0.34, 0.66, zz), pen.p(0.34, 0.88, zz), pen.p(0.18, 0.88, zz + 0.03)], pen.fill(_papier));
    pen.poly([pen.p(0.34, 0.66, zz), pen.p(0.5, 0.66, zz + 0.03), pen.p(0.5, 0.88, zz + 0.03), pen.p(0.34, 0.88, zz)], pen.fill(shade(_papier, -0.1)));
    for (var i = 0; i < 3; i++) {
      final v = 0.71 + i * 0.05;
      pen.c.drawLine(pen.p(0.21, v, zz + 0.028), pen.p(0.31, v, zz + 0.008), pen.stroke(const Color(0x66302010), 0.6));
      pen.c.drawLine(pen.p(0.37, v, zz + 0.008), pen.p(0.47, v, zz + 0.028), pen.stroke(const Color(0x66302010), 0.6));
    }
  }

  /// Zurückgeschlagene Bettdecke, das Kissen verschoben.
  void _decke(IsoPen pen, Color f, double g) {
    final k = _Kurve.weich(g);
    final laken = pal.porcelain;
    final kante = lerpDouble(0.95, 0.42, k)!;
    // Freies Laken rechts der Falte
    pen.topRect(kante, 0.36, 0.945, 0.95, 0.362, pen.fill(shade(laken, -0.03)));
    pen.frontRect(kante, 0.945, 0.2, 0.362, 0.956, pen.fill(shade(laken, -0.18)));
    final c = pen.c;
    for (final (a, b) in const [(0.5, 0.62), (0.66, 0.8), (0.8, 0.9)]) {
      if (a < kante) continue;
      c.drawLine(pen.p(a, 0.44, 0.363), pen.p(b, 0.9, 0.363), pen.stroke(withAlpha(shade(laken, -0.4), 0.35), 0.8));
    }
    // Die umgeschlagene Decke wirft einen dicken Wulst.
    final wulst = [pen.p(kante - 0.02, 0.35, 0.36), pen.p(kante - 0.02, 0.97, 0.36), pen.p(kante - 0.3 * k, 0.97, 0.47), pen.p(kante - 0.3 * k, 0.35, 0.47)];
    pen.poly([for (final o in wulst) o.translate(2, 2)], pen.fill(withAlpha(_black, 0.2 * k)));
    pen.poly(wulst, Paint()..shader = Gradient.linear(wulst[0], wulst[3], [shade(f, 0.32), shade(f, 0.05)]));
    pen.poly([pen.p(kante - 0.02, 0.97, 0.36), pen.p(kante - 0.3 * k, 0.97, 0.47), pen.p(kante - 0.36 * k, 0.97, 0.36)], pen.fill(shade(f, -0.25)));
    // Kissen hochkant gelehnt
    if (k > 0.3) {
      final h = (k - 0.3) / 0.7;
      pen.box(0.53, 0.09, 0.9, 0.09 + 0.2 - 0.08 * h, 0.37, 0.4 + 0.2 * h, shade(laken, 0.06), edge: withAlpha(_white, 0.6));
    }
  }

  /// Angehobenes Sitzpolster.
  void _kissen(IsoPen pen, String art, Color f, double g) {
    final (u0, u1, v0, v1, z) = switch (art) {
      'sofa' => (0.5, 0.84, 0.34, 0.88, 0.36),
      'armchair' => (0.25, 0.75, 0.3, 0.9, 0.38),
      _ => (0.1, 0.9, 0.3, 0.88, 0.38),
    };
    final a = _Kurve.weich(g) * 0.85, l = v1 - v0;
    final v = v0 + math.cos(a) * l, zo = z + math.sin(a) * l;
    // Darunter: dunkles Gurtgeflecht
    pen.topRect(u0, v0, u1, v1, z - 0.02, pen.fill(shade(f, -0.6)));
    final gurt = pen.stroke(shade(const Color(0xFFA38B62), -0.15), 1.6);
    for (final k in const [0.25, 0.5, 0.75]) {
      pen.c.drawLine(pen.p(u0 + (u1 - u0) * k, v0, z - 0.018), pen.p(u0 + (u1 - u0) * k, v1, z - 0.018), gurt);
      pen.c.drawLine(pen.p(u0, v0 + l * k, z - 0.018), pen.p(u1, v0 + l * k, z - 0.018), gurt);
    }
    // Das Polster kippt nach hinten: Unterseite, Vorderkante, Seite
    final s = pen.sideU(u0, u1);
    pen.poly([pen.p(u0, v0, z), pen.p(u1, v0, z), pen.p(u1, v, zo), pen.p(u0, v, zo)], pen.fill(shade(f, a > 0.5 ? -0.3 : 0.08)));
    pen.poly([pen.p(u0, v, zo), pen.p(u1, v, zo), pen.p(u1, v - 0.03, zo + 0.09), pen.p(u0, v - 0.03, zo + 0.09)], pen.fill(shade(f, 0.12)));
    pen.poly([pen.p(s, v0, z), pen.p(s, v, zo), pen.p(s, v - 0.03, zo + 0.09), pen.p(s, v0, z + 0.09)], pen.fill(shade(f, -0.12)));
  }

  // --- Inhalt --------------------------------------------------------------------

  /// Dinge, die in der Ebene der Vorderseite stehen oder hängen (u, z).
  void _stehend(Canvas c, Fuellung art, Rect r, Color f, Rng rng) {
    // `top` ist unten im Bild, weil z nach oben zeigt.
    final b = r.width, h = r.height;
    void brett(double z) => c.drawRect(Rect.fromLTRB(r.left, z - 0.016, r.right, z), Paint()..color = shade(f, -0.12));
    switch (art) {
      case Fuellung.kleider:
        final z = r.bottom - 0.14;
        c.drawLine(Offset(r.left, z), Offset(r.right, z), _strich(_brass, 0.02));
        const stoffe = [Color(0xFF3E4F66), Color(0xFF7A2F38), Color(0xFFC9B489), Color(0xFF3D3A4A), Color(0xFF5E6E4B), Color(0xFF8A7A8E)];
        final los = rng.nextInt(6);
        for (var i = 0; i < 6; i++) {
          final u = r.left + b * (0.06 + 0.15 * i), w = b * 0.15, lang = h * (0.42 + rng.nextDouble() * 0.26);
          final col = stoffe[(i * 5 + los) % 6];
          // Zwischen zwei Kleidern ist Platz: Jemand hat sie auseinandergeschoben.
          final x = u + (i > 2 ? b * 0.06 : -b * 0.02);
          final form = Path()
            ..moveTo(x + w * 0.5, z)
            ..lineTo(x + w, z - 0.07)
            ..lineTo(x + w * 1.05, z - lang)
            ..lineTo(x - w * 0.05, z - lang)
            ..lineTo(x, z - 0.07)
            ..close();
          c.drawPath(form, Paint()..shader = Gradient.linear(Offset(x, 0), Offset(x + w, 0), [shade(col, 0.16), shade(col, -0.28)]));
          c.drawLine(Offset(x + w * 0.5, z - 0.08), Offset(x + w * 0.45, z - lang + 0.03), _strich(withAlpha(_black, 0.3), 0.01));
        }
        // Schuhe und eine Schachtel
        for (final k in const [0.12, 0.26]) {
          c.drawOval(Rect.fromLTWH(r.left + b * k, r.top + 0.01, 0.11, 0.05), Paint()..color = const Color(0xFF3A2A20));
        }
        c.drawRect(Rect.fromLTRB(r.left + b * 0.6, r.top, r.left + b * 0.88, r.top + 0.13), Paint()..color = const Color(0xFFB9A888));
      case Fuellung.geschirr:
        brett(r.top + h * 0.52);
        for (var i = 0; i < 4; i++) {
          final u = r.left + b * (0.08 + i * 0.235);
          for (final z in [r.top, r.top + h * 0.52]) {
            if (rng.chance(0.18)) continue;
            if (rng.chance(0.55)) {
              for (var k = 0; k < 4; k++) {
                c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(u, z + k * 0.022, u + b * 0.17, z + k * 0.022 + 0.016), const Radius.circular(0.008)), Paint()..color = shade(pal.porcelain, k.isEven ? -0.05 : -0.2));
              }
            } else {
              c.drawPath(
                Path()
                  ..moveTo(u, z + h * 0.24)
                  ..quadraticBezierTo(u + b * 0.01, z, u + b * 0.07, z)
                  ..quadraticBezierTo(u + b * 0.14, z, u + b * 0.15, z + h * 0.24)
                  ..close(),
                Paint()..color = [const Color(0xFFB8733F), const Color(0xFF7E95A0), shade(pal.porcelain, -0.08)][rng.nextInt(3)],
              );
            }
          }
        }
      case Fuellung.vorrat:
        for (final k in const [0.3, 0.62]) {
          c.drawRect(Rect.fromLTRB(r.left, r.top + h * k - 0.012, r.right, r.top + h * k), Paint()..color = withAlpha(const Color(0xFFB9C6C8), 0.9));
        }
        void glas(double u, double z, double w, double hh, Color col) {
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(u, z, u + w, z + hh), const Radius.circular(0.02)), Paint()..color = col);
          c.drawRect(Rect.fromLTRB(u - 0.005, z + hh - 0.02, u + w + 0.005, z + hh + 0.01), Paint()..color = shade(col, 0.35));
          c.drawRect(Rect.fromLTRB(u + w * 0.15, z + 0.02, u + w * 0.3, z + hh - 0.04), Paint()..color = withAlpha(_white, 0.4));
        }
        // Milchkrug, Butter, Eier, Gemüse, Marmelade
        glas(r.left + b * 0.08, r.top + h * 0.62, b * 0.16, h * 0.2, const Color(0xFFF1EDE2));
        glas(r.left + b * 0.3, r.top + h * 0.62, b * 0.12, h * 0.13, const Color(0xFFB2443A));
        glas(r.left + b * 0.46, r.top + h * 0.62, b * 0.12, h * 0.13, const Color(0xFFD39A3A));
        c.drawRect(Rect.fromLTRB(r.left + b * 0.66, r.top + h * 0.62, r.left + b * 0.92, r.top + h * 0.7), Paint()..color = const Color(0xFFE9D27A));
        for (var i = 0; i < 5; i++) {
          c.drawOval(Rect.fromLTWH(r.left + b * (0.08 + i * 0.09), r.top + h * 0.3, b * 0.08, h * 0.09), Paint()..color = i.isEven ? const Color(0xFFEADBC4) : const Color(0xFFD9BE9C));
        }
        c.drawArc(Rect.fromLTWH(r.left + b * 0.58, r.top + h * 0.18, b * 0.34, h * 0.24), 0, math.pi, true, Paint()..color = const Color(0xFFD9A441));
        for (final (k, col) in const [(0.1, Color(0xFF5F8A3E)), (0.32, Color(0xFFC9562F)), (0.52, Color(0xFF5F8A3E)), (0.7, Color(0xFFA63A36))]) {
          c.drawCircle(Offset(r.left + b * (k + 0.08), r.top + h * 0.09), math.min(b * 0.1, 0.06), Paint()..color = col);
        }
      case Fuellung.waesche:
        for (var i = 0; i < 9; i++) {
          final u = r.left + b * (0.1 + 0.8 * rng.nextDouble()), z = r.top + h * (0.08 + 0.34 * rng.nextDouble());
          c.drawOval(Rect.fromCenter(center: Offset(u, z), width: b * 0.36, height: h * 0.2), Paint()..color = const [Color(0xFFE9E4D8), Color(0xFFB9D5D3), Color(0xFFD9B8A4), Color(0xFF8FA0B4)][i % 4]);
        }
      case Fuellung.wertsachen:
        brett(r.top + h * 0.5);
        // Mappen oben, Kassette und Schmuckkästchen unten
        for (var i = 0; i < 6; i++) {
          c.drawRect(Rect.fromLTRB(r.left + b * (0.1 + i * 0.075), r.top + h * 0.5, r.left + b * (0.165 + i * 0.075), r.top + h * (0.8 + 0.03 * (i % 3))), Paint()..color = shade(const Color(0xFFC9B27A), i.isEven ? 0 : -0.16));
        }
        c.drawRect(Rect.fromLTRB(r.left + b * 0.64, r.top + h * 0.5, r.left + b * 0.92, r.top + h * 0.6), Paint()..color = _papier);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left + b * 0.1, r.top, r.left + b * 0.5, r.top + h * 0.26), const Radius.circular(0.015)), Paint()..color = const Color(0xFF3F5648));
        c.drawCircle(Offset(r.left + b * 0.3, r.top + h * 0.13), 0.018, Paint()..color = _brass);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left + b * 0.6, r.top, r.left + b * 0.9, r.top + h * 0.18), const Radius.circular(0.02)), Paint()..color = const Color(0xFF7A2430));
      case Fuellung.blech:
        for (final k in const [0.36, 0.68]) {
          c.drawLine(Offset(r.left, r.top + h * k), Offset(r.right, r.top + h * k), _strich(_stahl, 0.012));
        }
        c.drawRect(Rect.fromLTRB(r.left + b * 0.12, r.top + h * 0.37, r.right - b * 0.12, r.top + h * 0.45), Paint()..color = const Color(0xFF50545A));
        for (var i = 0; i < 4; i++) {
          c.drawOval(Rect.fromLTWH(r.left + b * (0.17 + i * 0.17), r.top + h * 0.44, b * 0.14, h * 0.17), Paint()..color = const Color(0xFFC08A4A));
        }
      case Fuellung.pendel:
        // Pendel und Gewichte der Standuhr
        final m = r.left + b * 0.5;
        c.drawLine(Offset(m, r.bottom), Offset(m, r.top + h * 0.3), _strich(_brass, 0.014));
        c.drawCircle(Offset(m, r.top + h * 0.28), b * 0.2, Paint()..color = _brass);
        c.drawCircle(Offset(m - 0.012, r.top + h * 0.29), b * 0.12, Paint()..color = shade(_brass, 0.3));
        for (final (k, z) in const [(0.2, 0.42), (0.8, 0.55)]) {
          final u = r.left + b * k;
          c.drawLine(Offset(u, r.bottom), Offset(u, r.top + h * z), _strich(withAlpha(_brass, 0.7), 0.008));
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(u - 0.022, r.top + h * (z - 0.2), u + 0.022, r.top + h * z), const Radius.circular(0.01)), Paint()..color = shade(_brass, -0.15));
        }
      case Fuellung.akten || Fuellung.papiere:
        for (var i = 0; i < 8; i++) {
          final u = r.left + b * (0.06 + i * 0.112);
          c.drawRect(Rect.fromLTRB(u, r.top, u + b * 0.09, r.top + h * (0.5 + 0.12 * (i % 3))), Paint()..color = shade(const Color(0xFFC9B27A), i.isEven ? 0 : -0.18));
        }
      case Fuellung.stoffe || Fuellung.stroh || Fuellung.werkzeug || Fuellung.frost || Fuellung.saiten:
        _stehend(c, Fuellung.waesche, r, f, rng);
      case Fuellung.vale:
        // Oben fünf dicke Mappen, darunter fünf schmale Bücher, unten Galoschen.
        final oben = r.top + h * 0.66, mitte = r.top + h * 0.33;
        brett(oben);
        brett(mitte);
        const mappen = [Color(0xFFB98F52), Color(0xFF8C6A4A), Color(0xFFC7A469), Color(0xFF7E7A5A), Color(0xFFA87C4E)];
        for (final (i, col) in mappen.indexed) {
          final m = Rect.fromLTWH(r.left + b * (0.045 + i * 0.186), oben, b * 0.166, h * (0.235 + (i % 3) * 0.012));
          c
            ..drawRect(m, Paint()..shader = Gradient.linear(m.centerLeft, m.centerRight, [shade(col, 0.2), shade(col, -0.25)]))
            ..drawRect(Rect.fromLTRB(m.left + m.width * 0.2, m.bottom - 0.13, m.right - m.width * 0.2, m.bottom - 0.06), Paint()..color = _papier)
            ..drawLine(Offset(m.left, m.top + m.height * 0.3), Offset(m.right, m.top + m.height * 0.3), _strich(const Color(0xFF7C2F36), 0.012));
          for (var k = 0; k < 3; k++) {
            c.drawLine(Offset(m.left + m.width * (0.25 + k * 0.22), m.bottom), Offset(m.left + m.width * (0.3 + k * 0.22), m.bottom + 0.012 + k % 2 * 0.008), _strich(_papier, 0.012));
          }
        }
        const buecher = [Color(0xFF2F4A5E), Color(0xFF7A2F38), Color(0xFF3F5A44), Color(0xFF5A3F5E), Color(0xFF9A7A3A)];
        for (final (i, col) in buecher.indexed) {
          final m = Rect.fromLTWH(0, 0, b * 0.082, h * (0.2 + (i * 2 % 3) * 0.012));
          c.save();
          c.translate(r.left + b * (0.1 + i * 0.1), mitte);
          // Das letzte lehnt sich an.
          if (i == 4) c.rotate(0.24);
          c
            ..drawRect(m, Paint()..shader = Gradient.linear(m.centerLeft, m.centerRight, [shade(col, 0.22), shade(col, -0.2)]))
            ..drawLine(Offset(0.004, m.bottom - 0.05), Offset(m.right - 0.004, m.bottom - 0.05), _strich(_brass, 0.009))
            ..drawLine(Offset(0.004, 0.045), Offset(m.right - 0.004, 0.045), _strich(_brass, 0.009))
            ..restore();
        }
        for (final (i, u) in const [0.2, 0.52].indexed) {
          final x = r.left + b * u, w = b * 0.3;
          final schuh = Path()
            ..moveTo(x, r.top)
            ..lineTo(x + w, r.top)
            ..quadraticBezierTo(x + w * 1.05, r.top + 0.07, x + w * 0.72, r.top + 0.085)
            ..quadraticBezierTo(x + w * 0.5, r.top + 0.09, x + w * 0.42, r.top + 0.15)
            ..lineTo(x + w * 0.02, r.top + 0.14)
            ..close();
          c
            ..drawPath(schuh, Paint()..color = shade(const Color(0xFF2A2D31), i == 0 ? 0 : 0.08))
            ..drawPath(Path()..moveTo(x + w * 0.5, r.top + 0.088)..quadraticBezierTo(x + w * 0.8, r.top + 0.085, x + w * 0.94, r.top + 0.045), _strich(const Color(0xAADCE6EC), 0.012))
            ..drawLine(Offset(x + w * 0.05, r.top + 0.135), Offset(x + w * 0.38, r.top + 0.143), _strich(const Color(0xFF8E3A34), 0.018));
        }
      case Fuellung.leer:
        break;
    }
  }

  /// Dinge, die in einer Lade oder Kiste liegen, ab der Höhe [z].
  void _liegend(IsoPen pen, Fuellung art, double u0, double v0, double u1, double v1, double z, Color f, Rng rng) {
    final du = u1 - u0, dv = v1 - v0;
    if (du <= 0.02 || dv <= 0.02) return;
    double u(double k) => u0 + du * k;
    double v(double k) => v0 + dv * k;
    switch (art) {
      case Fuellung.papiere:
        pen.topRect(u(0.04), v(0.1), u(0.62), v(0.96), z, pen.fill(shade(_papier, -0.12)));
        pen.topRect(u(0.1), v(0.04), u(0.66), v(0.86), z + 0.012, pen.fill(_papier));
        for (var i = 0; i < 3; i++) {
          pen.c.drawLine(pen.p(u(0.16), v(0.22 + i * 0.2), z + 0.013), pen.p(u(0.56), v(0.22 + i * 0.2), z + 0.013), pen.stroke(const Color(0x55302010), 0.6));
        }
        pen.box(u(0.72), v(0.15), u(0.94), v(0.8), z, z + 0.04, const Color(0xFF7A2430), top: const Color(0xFF8E3440));
      case Fuellung.akten:
        final n = (dv / 0.045).floor().clamp(2, 12);
        for (var i = 0; i < n; i++) {
          final vv = v((i + 0.5) / n), col = shade(const [Color(0xFFC9B27A), Color(0xFFD8C795), Color(0xFFB59D6A)][i % 3], 0);
          final hoch = i == n ~/ 2 ? 0.12 : 0.06 + 0.012 * (i % 3);
          pen.frontRect(u(0.03), u(0.97), z - 0.05, z + hoch, vv, pen.fill(shade(col, -0.05 * (i % 2))));
          // Reiter
          final a = 0.1 + 0.27 * (i % 3);
          pen.frontRect(u(a), u(a + 0.2), z + hoch, z + hoch + 0.03, vv, pen.fill(shade(col, 0.2)));
          pen.c.drawLine(pen.p(u(0.03), vv, z + hoch), pen.p(u(0.97), vv, z + hoch), pen.stroke(withAlpha(shade(col, -0.5), 0.5), 0.5));
        }
      case Fuellung.stoffe || Fuellung.waesche:
        const farben = [Color(0xFFE6DFCF), Color(0xFF9FB0B8), Color(0xFFC79A86), Color(0xFFEFEAE0), Color(0xFF8E9B7A)];
        final n = du > 0.6 ? 3 : 2;
        for (var r = 0; r < (dv > 0.3 ? 2 : 1); r++) {
          final v2 = dv > 0.3 ? r * 0.5 : 0.0, v3 = dv > 0.3 ? 0.44 : 0.92;
          for (var i = 0; i < n; i++) {
            final a = i / n + 0.02, e = (i + 1) / n - 0.02;
            final lagen = 1 + rng.nextInt(art == Fuellung.waesche ? 3 : 2);
            for (var k = 0; k < lagen; k++) {
              pen.box(u(a), v(v2 + 0.04), u(e), v(v2 + v3), z + k * 0.034, z + k * 0.034 + 0.03, farben[(i * 2 + k + r) % 5], edge: withAlpha(_white, 0.35));
            }
          }
        }
        // Ein Ärmel hängt heraus, jemand hat gewühlt.
        if (art == Fuellung.waesche) {
          pen.poly([pen.p(u(0.55), v(0.55), z + 0.1), pen.p(u(0.75), v(0.5), z + 0.12), pen.p(u(0.9), v(1), z + 0.05), pen.p(u(0.7), v(1), z + 0.04)], pen.fill(const Color(0xFFB9C7CF)));
        }
      case Fuellung.werkzeug:
        pen.topRect(u0, v0, u1, v1, z - 0.04, pen.fill(shade(f, -0.5)));
        final griff = pen.stroke(const Color(0xFFB07A42), 2.6), eisen = pen.stroke(const Color(0xFF9AA3A8), 2.2);
        pen.c.drawLine(pen.p(u(0.1), v(0.3), z), pen.p(u(0.52), v(0.72), z + 0.03), griff);
        pen.c.drawLine(pen.p(u(0.5), v(0.6), z + 0.03), pen.p(u(0.6), v(0.82), z + 0.03), eisen..strokeWidth = 4);
        pen.c.drawLine(pen.p(u(0.35), v(0.12), z), pen.p(u(0.86), v(0.36), z), eisen..strokeWidth = 2);
        pen.c.drawLine(pen.p(u(0.62), v(0.24), z + 0.01), pen.p(u(0.88), v(0.36), z + 0.01), griff);
        pen.cylinder(u(0.78), v(0.7), 0.06, z, z + 0.08, const Color(0xFF7E8C84), top: const Color(0xFF3A3F42));
        pen.oval(u(0.2), v(0.78), z, 0.08, pen.stroke(const Color(0xFFC9B48C), 2));
      case Fuellung.stroh:
        pen.topRect(u0, v0, u1, v1, z, pen.fill(const Color(0xFFB7984F)));
        for (var i = 0; i < 46; i++) {
          final a = pen.p(u(rng.nextDouble()), v(rng.nextDouble()), z + rng.nextDouble() * 0.05);
          final w = rng.nextDouble() * math.pi, l = 3 + rng.nextDouble() * 5;
          pen.c.drawLine(a, a + Offset(math.cos(w) * l, math.sin(w) * l * 0.5), pen.stroke(shade(const Color(0xFFD6B766), (rng.nextDouble() - 0.5) * 0.5), 0.9));
        }
        pen.sphere(u(0.36), v(0.5), z + 0.03, 0.09, shade(pal.porcelain, -0.05), squash: 0.8);
        pen.sphere(u(0.66), v(0.56), z + 0.02, 0.07, const Color(0xFF7E95A0), squash: 0.8);
      case Fuellung.frost:
        pen.topRect(u0, v0, u1, v1, z, pen.fill(const Color(0xFFCFDDE2)));
        for (final (a, b, w, col) in const [(0.05, 0.1, 0.26, Color(0xFFE7E3D4)), (0.36, 0.08, 0.24, Color(0xFF9CC0CF)), (0.66, 0.14, 0.28, Color(0xFFD9C3B4)), (0.1, 0.54, 0.3, Color(0xFF8FB08C)), (0.48, 0.52, 0.34, Color(0xFFEDEDE6))]) {
          pen.box(u(a), v(b), u(a + w), v(b + 0.36), z, z + 0.06, col, edge: withAlpha(_white, 0.8));
        }
      case Fuellung.saiten:
        pen.topRect(u0, v0, u1, v1, z, pen.fill(const Color(0xFF8A5F2C)));
        for (var i = 0; i < 16; i++) {
          final k = (i + 0.5) / 16;
          pen.c.drawLine(pen.p(u(k), v0, z + 0.02), pen.p(u(k * 0.9 + 0.05), v1, z + 0.02), pen.stroke(withAlpha(const Color(0xFFE6D7A8), 0.8), 0.6));
        }
        for (var i = 0; i < 12; i++) {
          pen.box(u(i / 12 + 0.02), v(0.42), u(i / 12 + 0.055), v(0.56), z + 0.02, z + 0.06, const Color(0xFFEDE6D4));
        }
      case Fuellung.geschirr || Fuellung.kleider || Fuellung.vorrat || Fuellung.blech || Fuellung.pendel || Fuellung.wertsachen || Fuellung.vale:
        _liegend(pen, Fuellung.stoffe, u0, v0, u1, v1, z, f, rng);
      case Fuellung.leer:
        pen.topRect(u0, v0, u1, v1, z - 0.05, pen.fill(shade(f, -0.55)));
    }
  }
}

/// Weicher Anlauf und Auslauf.
abstract final class _Kurve {
  static double weich(double t) => t * t * (3 - 2 * t);
}
