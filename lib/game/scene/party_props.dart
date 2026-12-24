import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import 'iso_pen.dart';
import 'palette.dart';

/// An welchen Seiten ein Tisch an seinesgleichen stößt, und wie lang die Reihe
/// nach Osten ([breite]) und Süden ([tiefe]) ist.
class Anschluss {
  const Anschluss({this.nord = false, this.ost = false, this.sued = false, this.west = false, this.breite = 1, this.tiefe = 1});

  static const allein = Anschluss();

  final bool nord, ost, sued, west;
  final int breite, tiefe;
}

/// Möbel und Dinge des Partymodus (F4-ORCH-06, E-016, Master 7.15): Tafeln
/// und Buffets ohne Flaschen (Teekanne, Tassen, Wasserkaraffe, Brot,
/// Warmhaltebehälter), Theke mit Teekocher und Kaffeemaschine, kalter Kamin,
/// Wendeltreppe, Ritterrüstung, Jackenständer und der umgestoßene
/// Kerzenständer vor der Vorratstür. Elektrische Teelichter stehen genau dort,
/// wo die Karte ihre warmen Lichtpunkte setzt (PartyKarte.dekoKerzen).
///
/// Für die Ebenen des langen Abends (M7a): Hecke, Brunnen, Bank, Stufen, Tor,
/// Zinne, Laterne und Beet für Hof, Garten, Wehrgang und Außenwelt, dazu
/// Herd und Truhe für Küche, Halle und Turmzimmer.
class PartyProps {
  PartyProps(this.pal, {this.kulisse = ''});

  final ScenePalette pal;

  /// Kulisse der Akte: In der Burg ist der Kerzenständer aus Eisen und trägt Bienenwachs, im
  /// Schlosskeller ist er aus Messing mit roten Kerzen.
  final String kulisse;

  static const _white = Color(0xFFFFFFFF);
  static const _porzellan = Color(0xFFEDE8DF);
  static const _brass = Color(0xFFC8A24A);
  static const _stahl = Color(0xFF9AA0A6);
  static const _wachsRot = Color(0xFFB0283A);
  static const _bienenwachs = Color(0xFFE6C98A);
  static const _teelicht = Color(0xFFFFE2B0);
  static const _schwarz = Color(0xFF000000);
  static const _eisen = Color(0xFF26272B);
  static const _sandstein = Color(0xFFB59A76);

  /// Höhe der Oberkante (Hotspot-Marker auf Props).
  static double? topZ(String type) => switch (type) {
        'party_tafel' || 'party_buffet' => 0.45,
        'party_theke' || 'party_anrichte' || 'party_teekocher' || 'party_kaffee' => 0.61,
        'party_kerzenstaender' => 0.1,
        'party_bank' => 0.31,
        'party_truhe' => 0.44,
        'party_herd' => 0.8,
        'party_beet' => 0.18,
        'party_brunnen' => 0.32,
        _ => null,
      };

  static Rng _wuerfel(PropDef p) => Rng((p.x * 7919 + p.y * 104729 + p.type.hashCode) & 0x7fffffff);

  /// Steht auf dem Tisch [p] eine Kanne Tee (siehe [_tafel])? Dann dampft sie.
  static bool dampft(PropDef p) => p.type == 'party_tafel' && _wuerfel(p).nextInt(3) == 0;

  /// Zeichnet [p], wenn es ein Party-Prop ist; sonst `false`.
  bool paint(IsoPen pen, PropDef p, {Anschluss reihe = Anschluss.allein}) {
    final rng = _wuerfel(p);
    switch (p.type) {
      case 'party_tafel':
        _tafel(pen, rng, reihe, teelicht: p.y.isOdd);
      case 'party_buffet':
        _buffet(pen, rng, reihe, teelicht: p.y.isOdd);
      case 'party_theke':
        _thekeKorpus(pen);
        _thekeOben(pen, rng, teelicht: p.x % 3 == 0);
      case 'party_anrichte':
        _thekeKorpus(pen);
        for (var i = 0; i < 4; i++) {
          pen.cylinder(0.32, 0.45, 0.13, 0.61 + i * 0.015, 0.62 + i * 0.015, _porzellan);
        }
        if (p.x % 3 == 0) _teelichtAuf(pen, 0.72, 0.45, 0.61);
      case 'party_teekocher':
        _thekeKorpus(pen);
        _teekocher(pen);
      case 'party_kaffee':
        _thekeKorpus(pen);
        _kaffeemaschine(pen);
      case 'party_kamin':
        _kaminKalt(pen);
      case 'party_wendeltreppe':
        _wendeltreppe(pen);
      case 'party_ruestung':
        _ruestung(pen);
      case 'party_jackenstaender':
        _jackenstaender(pen, rng);
      case 'party_kerzenstaender':
        _kerzenstaenderLiegt(pen);
      case 'party_hecke':
        _hecke(pen, rng);
      case 'party_brunnen':
        _brunnen(pen);
      case 'party_bank':
        _bank(pen);
      case 'party_stufen':
        _stufen(pen);
      case 'party_tor':
        _tor(pen, reihe);
      case 'party_zinne':
        _zinne(pen);
      case 'party_laterne':
        _laterne(pen);
      case 'party_beet':
        _beet(pen, rng);
      case 'party_herd':
        _herd(pen);
      case 'party_truhe':
        _truhe(pen);
      default:
        return false;
    }
    return true;
  }

  /// Tisch mit Leinenläufer. Steht er in einer Reihe, läuft die Platte ohne
  /// Fuge in die Nachbarn über, Beine gibt es nur an den freien Enden.
  void _tischplatte(IsoPen pen, Anschluss a) {
    // Die Reihe liegt in Weltkoordinaten; Tafeln werden immer nach Süden gezeichnet.
    final l = a.west ? 0.0 : 0.07, r = a.ost ? 1.0 : 0.93, h = a.nord ? 0.0 : 0.11, v = a.sued ? 1.0 : 0.89;
    for (final (u, w, frei) in [
      (0.13, 0.17, !a.west && !a.nord),
      (0.82, 0.17, !a.ost && !a.nord),
      (0.13, 0.78, !a.west && !a.sued),
      (0.82, 0.78, !a.ost && !a.sued),
    ]) {
      if (frei) pen.box(u, w, u + 0.05, w + 0.05, 0, 0.39, pal.darkWood);
    }
    final holz = pal.wood;
    pen.box(l, h, r, v, 0.38, 0.45, holz, edge: a == Anschluss.allein ? withAlpha(shade(holz, 0.35), 0.6) : null);
    // Tischläufer aus hellem Leinen, längs der Tafel
    const leinen = Color(0xFFD9D2C3);
    final laengsX = a.breite > a.tiefe;
    if (laengsX) {
      pen.topRect(l, 0.3, r, 0.7, 0.451, pen.fill(leinen));
    } else {
      pen.topRect(0.3, h, 0.7, v, 0.451, pen.fill(leinen));
    }
    final saum = pen.stroke(withAlpha(pal.trim, 0.6), 0.8);
    for (final k in const [0.33, 0.67]) {
      laengsX ? pen.c.drawLine(pen.p(l, k, 0.452), pen.p(r, k, 0.452), saum) : pen.c.drawLine(pen.p(k, h, 0.452), pen.p(k, v, 0.452), saum);
    }
  }

  void _teelichtAuf(IsoPen pen, double u, double v, double z) {
    pen.cylinder(u, v, 0.05, z, z + 0.04, const Color(0xFFE9E4DA));
    pen.sphere(u, v, z + 0.07, 0.022, _teelicht);
  }

  void _tasse(IsoPen pen, double u, double v, double z, Color farbe) {
    pen.oval(u, v, z, 0.06, pen.fill(shade(farbe, -0.1)));
    pen.cylinder(u, v, 0.04, z, z + 0.06, farbe);
    pen.oval(u, v, z + 0.061, 0.03, pen.fill(const Color(0xFF6B3F22)));
  }

  void _teekanne(IsoPen pen, double u, double v, double z) {
    pen.sphere(u, v, z + 0.08, 0.075, _porzellan, squash: 0.85);
    pen.c.drawLine(pen.p(u + 0.06, v, z + 0.08), pen.p(u + 0.13, v, z + 0.13), pen.stroke(_porzellan, 2.2));
    pen.sphere(u, v, z + 0.16, 0.025, shade(_porzellan, -0.1));
  }

  void _karaffe(IsoPen pen, double u, double v, double z) {
    pen.cylinder(u, v, 0.045, z, z + 0.16, const Color(0x99CFE6F2), rTop: 0.03, top: const Color(0xAAE8F4FA));
    pen.cylinder(u, v, 0.04, z, z + 0.1, const Color(0x5596C4DE));
  }

  void _brotkorb(IsoPen pen, double u, double v, double z) {
    pen.oval(u, v, z, 0.11, pen.fill(const Color(0xFF8A6238)));
    pen.cylinder(u, v, 0.1, z, z + 0.04, const Color(0xFF9C7344), rTop: 0.11);
    pen.sphere(u - 0.03, v, z + 0.06, 0.045, const Color(0xFFD4A55E), squash: 0.6);
    pen.sphere(u + 0.04, v + 0.01, z + 0.06, 0.04, const Color(0xFFC99449), squash: 0.6);
  }

  void _tafel(IsoPen pen, Rng rng, Anschluss reihe, {required bool teelicht}) {
    _tischplatte(pen, reihe);
    const z = 0.451;
    switch (rng.nextInt(3)) {
      case 0:
        _teekanne(pen, 0.45, 0.5, z);
        _tasse(pen, 0.62, 0.32, z, _porzellan);
        _tasse(pen, 0.62, 0.68, z, const Color(0xFFD7C9A8));
      case 1:
        _karaffe(pen, 0.5, 0.4, z);
        _tasse(pen, 0.4, 0.66, z, _porzellan);
        _tasse(pen, 0.6, 0.7, z, const Color(0xFFC9D6CF));
      default:
        _brotkorb(pen, 0.5, 0.45, z);
        _tasse(pen, 0.58, 0.72, z, _porzellan);
    }
    if (teelicht) _teelichtAuf(pen, 0.38, 0.22, z);
  }

  void _buffet(IsoPen pen, Rng rng, Anschluss reihe, {required bool teelicht}) {
    _tischplatte(pen, reihe);
    const z = 0.451;
    // Warmhaltebehälter mit gewölbtem Deckel
    pen.box(0.3, 0.3, 0.7, 0.62, z, z + 0.06, _stahl, edge: withAlpha(_white, 0.3));
    pen.sphere(0.5, 0.46, z + 0.08, 0.16, shade(_stahl, 0.15), squash: 0.35);
    pen.sphere(0.5, 0.46, z + 0.13, 0.025, const Color(0xFF2B2C31));
    if (rng.nextInt(2) == 0) {
      _brotkorb(pen, 0.5, 0.8, z);
    } else {
      pen.cylinder(0.45, 0.8, 0.07, z, z + 0.04, _porzellan, top: const Color(0xFFE2C26B));
      pen.cylinder(0.6, 0.78, 0.06, z, z + 0.04, _porzellan, top: const Color(0xFFB8463A));
    }
    if (teelicht) _teelichtAuf(pen, 0.38, 0.18, z);
  }

  void _thekeKorpus(IsoPen pen) {
    final korpus = mix(pal.wood, const Color(0xFF5E4A3A), 0.4);
    pen.box(0.0, 0.1, 1.0, 0.8, 0, 0.55, korpus);
    pen.onFront(0.8, () {
      final c = pen.c;
      final l = Paint()
        ..color = shade(korpus, -0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012;
      c.drawRect(const Rect.fromLTRB(0.06, 0.06, 0.47, 0.46), l);
      c.drawRect(const Rect.fromLTRB(0.53, 0.06, 0.94, 0.46), l);
    });
    pen.box(-0.01, 0.08, 1.01, 0.82, 0.55, 0.61, const Color(0xFF8E7A62), edge: withAlpha(_white, 0.25));
  }

  void _thekeOben(IsoPen pen, Rng rng, {required bool teelicht}) {
    const z = 0.61;
    switch (rng.nextInt(3)) {
      case 0:
        for (var i = 0; i < 3; i++) {
          _tasse(pen, 0.3 + i * 0.16, 0.45, z, i.isEven ? _porzellan : const Color(0xFFD7C9A8));
        }
      case 1:
        pen.box(0.35, 0.3, 0.6, 0.55, z, z + 0.05, const Color(0xFFF1EEE6));
        pen.box(0.37, 0.32, 0.58, 0.53, z + 0.05, z + 0.08, const Color(0xFFE6E1D6));
      default:
        _karaffe(pen, 0.45, 0.45, z);
    }
    if (teelicht) _teelichtAuf(pen, 0.78, 0.45, z);
  }

  void _teekocher(IsoPen pen) {
    const z = 0.61;
    pen.cylinder(0.5, 0.45, 0.17, z, z + 0.42, _stahl, rTop: 0.15, top: shade(_stahl, 0.2));
    pen.sphere(0.5, 0.45, z + 0.45, 0.05, const Color(0xFF2B2C31));
    pen.c.drawLine(pen.p(0.5, 0.62, z + 0.1), pen.p(0.5, 0.72, z + 0.08), pen.stroke(const Color(0xFF2B2C31), 2.4));
    // Schild „Tee“ als Farbfläche, ohne Schrift (Master 7.13: keine Texte im Bild)
    pen.onFront(0.62, () => pen.c.drawRect(Rect.fromLTRB(0.4, z + 0.2, 0.6, z + 0.28), Paint()..color = const Color(0xFF7A4B2A)));
  }

  void _kaffeemaschine(IsoPen pen) {
    const z = 0.61;
    pen.box(0.28, 0.25, 0.72, 0.7, z, z + 0.36, const Color(0xFF26272B), edge: withAlpha(_white, 0.2));
    pen.box(0.34, 0.62, 0.66, 0.72, z + 0.2, z + 0.24, const Color(0xFF3A3B40));
    _tasse(pen, 0.5, 0.67, z, _porzellan);
    pen.sphere(0.4, 0.7, z + 0.31, 0.018, const Color(0xFF4FD07A));
  }

  void _kaminKalt(IsoPen pen) {
    final stein = mix(mix(pal.wall, const Color(0xFF8B8073), 0.6), _white, 0.06);
    final rng = Rng(pen.ox.toInt() * 37 + pen.oy.toInt() * 11 + 3);
    // Zwei Wangen, dazwischen die Feuerstelle.
    pen.box(0.0, 0.04, 1.0, 0.55, 0, 0.8, stein);
    pen.quader(0, 0.04, 1, 0.55, 0, 0.78, stein, rng, lage: 0.155, stein: 0.3);
    pen.box(-0.06, 0.5, 1.06, 0.84, 0, 0.045, shade(stein, -0.1), edge: withAlpha(_white, 0.12));
    pen.onFront(0.55, () {
      final c = pen.c;
      Path bogen(double r, double z) => Path()
        ..moveTo(0.5 - r, 0.045)
        ..lineTo(0.5 - r, z)
        ..quadraticBezierTo(0.5 - r * 0.72, z + 0.15, 0.5, z + 0.17)
        ..quadraticBezierTo(0.5 + r * 0.72, z + 0.15, 0.5 + r, z)
        ..lineTo(0.5 + r, 0.045)
        ..close();
      c.drawPath(bogen(0.37, 0.43), Paint()..color = shade(stein, 0.12));
      // Fugen der Bogensteine
      final fuge = Paint()
        ..color = withAlpha(shade(stein, -0.6), 0.6)
        ..strokeWidth = 0.012;
      for (final z in const [0.15, 0.26, 0.37]) {
        c.drawLine(Offset(0.13, z), Offset(0.21, z), fuge);
        c.drawLine(Offset(0.79, z), Offset(0.87, z), fuge);
      }
      for (final (a0, b0, a1, b1) in const [(0.21, 0.53, 0.25, 0.47), (0.34, 0.6, 0.36, 0.53), (0.66, 0.6, 0.64, 0.53), (0.79, 0.53, 0.75, 0.47)]) {
        c.drawLine(Offset(a0, b0), Offset(a1, b1), fuge);
      }
      c.drawPath(Path()..addPolygon(const [Offset(0.44, 0.64), Offset(0.56, 0.64), Offset(0.54, 0.52), Offset(0.46, 0.52)], true), Paint()..color = shade(stein, 0.26));
      final loch = bogen(0.29, 0.4);
      c.save();
      c.clipPath(loch);
      c.drawRect(const Rect.fromLTRB(0, 0, 1, 1), Paint()..color = const Color(0xFF0F0C0B));
      // Verrußte Rückwand, auf der noch Steine zu ahnen sind.
      final hinten = Paint()
        ..color = const Color(0xFF231D1A)
        ..strokeWidth = 0.012;
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(0.2, 0.2 + i * 0.09), Offset(0.8, 0.2 + i * 0.09), hinten);
        for (var u = 0.26 + (i.isOdd ? 0.08 : 0.0); u < 0.8; u += 0.16) {
          c.drawLine(Offset(u, 0.2 + i * 0.09), Offset(u, 0.29 + i * 0.09), hinten);
        }
      }
      // Kalte Asche und angekohlte Scheite: seit dem Qualm aus.
      c.drawOval(const Rect.fromLTRB(0.2, -0.04, 0.8, 0.13), Paint()..color = const Color(0xFF55504B));
      c.drawOval(const Rect.fromLTRB(0.3, 0.0, 0.66, 0.11), Paint()..color = const Color(0xFF77716A));
      void scheit(Offset a, Offset b) {
        for (final (f, w) in const [(Color(0xFF0B0807), 0.066), (Color(0xFF2E211A), 0.046)]) {
          c.drawLine(a, b, Paint()
            ..color = f
            ..strokeWidth = w
            ..strokeCap = StrokeCap.round);
        }
        c.drawCircle(b, 0.02, Paint()..color = const Color(0xFF6B5442));
      }

      scheit(const Offset(0.68, 0.1), const Offset(0.31, 0.1));
      scheit(const Offset(0.35, 0.15), const Offset(0.67, 0.17));
      c.restore();
      final bock = Paint()
        ..color = const Color(0xFF17181B)
        ..strokeWidth = 0.024;
      for (final u in const [0.27, 0.73]) {
        c.drawLine(Offset(u, 0.045), Offset(u, 0.25), bock);
        c.drawCircle(Offset(u, 0.26), 0.022, Paint()..color = const Color(0xFFB08D45));
      }
      // Ruß über der Öffnung
      weicherFleck(c, const Offset(0.5, 0.64), 0.3, 0.12, 0, const Color(0xFF000000), 0.4);
    });
    // Eichenbalken als Sims auf zwei Kragsteinen, darüber der schräge Rauchfang.
    for (final u in const [0.04, 0.84]) {
      pen.box(u, 0.5, u + 0.12, 0.64, 0.66, 0.8, shade(stein, 0.1));
    }
    final eiche = shade(pal.wood, -0.06);
    pen.box(-0.05, 0.02, 1.05, 0.68, 0.8, 0.9, eiche, edge: withAlpha(_white, 0.14));
    pen.onFront(0.68, () {
      final m = Paint()
        ..color = withAlpha(shade(eiche, -0.5), 0.5)
        ..strokeWidth = 0.008;
      pen.c.drawLine(const Offset(-0.03, 0.83), const Offset(0.6, 0.835), m);
      pen.c.drawLine(const Offset(0.3, 0.865), const Offset(1.03, 0.86), m);
    });
    _rauchfang(pen, stein);
    // Auf dem Sims: Zinnkrug und elektrische Kerze.
    pen.cylinder(0.1, 0.6, 0.045, 0.9, 1.02, const Color(0xFF8E949C), rTop: 0.036);
    pen.cylinder(0.9, 0.6, 0.026, 0.9, 1.05, const Color(0xFFEDE3C8));
    pen.sphere(0.9, 0.6, 1.075, 0.018, const Color(0xFFFFE3A6));
  }

  /// Verputzter Rauchfang, der sich zur Decke hin verjüngt, mit Wappenstein.
  void _rauchfang(IsoPen pen, Color stein) {
    const z0 = 0.9, z1 = 1.48;
    final putz = shade(stein, 0.1);
    // Vorderseite und rechte Seite als schräge Flächen.
    final v0 = 0.54, v1 = 0.36, a0 = 0.05, a1 = 0.2;
    final vorn = [pen.p(a0, v0, z0), pen.p(1 - a0, v0, z0), pen.p(1 - a1, v1, z1), pen.p(a1, v1, z1)];
    final seite = pen.east
        ? [pen.p(a0, v0, z0), pen.p(a0, 0.04, z0), pen.p(a1, 0.04, z1), pen.p(a1, v1, z1)]
        : [pen.p(1 - a0, v0, z0), pen.p(1 - a0, 0.04, z0), pen.p(1 - a1, 0.04, z1), pen.p(1 - a1, v1, z1)];
    final c = pen.c;
    void flaeche(List<Offset> f, double hell) => c.drawPath(
          Path()..addPolygon(f, true),
          Paint()..shader = Gradient.linear(f[3], f[0], [shade(putz, hell + 0.08), shade(putz, hell - 0.12)]),
        );
    flaeche(seite, pen.east ? 0.06 : -0.24);
    flaeche(vorn, pen.east ? -0.22 : 0.06);
    final oben = Path()..addPolygon([pen.p(a1, 0.04, z1), pen.p(1 - a1, 0.04, z1), pen.p(1 - a1, v1, z1), pen.p(a1, v1, z1)], true);
    c.drawPath(oben, Paint()..color = shade(putz, 0.24));
    c.drawLine(vorn[0], vorn[3], pen.stroke(withAlpha(_white, 0.16), 0.9));
    c.drawLine(vorn[1], vorn[2], pen.stroke(withAlpha(_white, 0.12), 0.9));
    // Wappenstein in der Mitte der Schräge.
    Offset q(double u, double t) => Offset.lerp(Offset.lerp(vorn[0], vorn[1], u), Offset.lerp(vorn[3], vorn[2], u), t)!;
    Path schild(double g) => Path()
      ..moveTo(q(0.5 - 0.13 * g, 0.5 + 0.24 * g).dx, q(0.5 - 0.13 * g, 0.5 + 0.24 * g).dy)
      ..lineTo(q(0.5 + 0.13 * g, 0.5 + 0.24 * g).dx, q(0.5 + 0.13 * g, 0.5 + 0.24 * g).dy)
      ..lineTo(q(0.5 + 0.13 * g, 0.5 - 0.04 * g).dx, q(0.5 + 0.13 * g, 0.5 - 0.04 * g).dy)
      ..lineTo(q(0.5, 0.5 - 0.27 * g).dx, q(0.5, 0.5 - 0.27 * g).dy)
      ..lineTo(q(0.5 - 0.13 * g, 0.5 - 0.04 * g).dx, q(0.5 - 0.13 * g, 0.5 - 0.04 * g).dy)
      ..close();
    c.drawPath(schild(1.25), Paint()..color = shade(putz, -0.3));
    c.drawPath(schild(1.05), Paint()..color = shade(putz, 0.2));
    c.drawLine(q(0.4, 0.42), q(0.5, 0.6), pen.stroke(shade(putz, -0.35), 1.4));
    c.drawLine(q(0.5, 0.6), q(0.6, 0.42), pen.stroke(shade(putz, -0.35), 1.4));
  }

  /// Steinerne Wendeltreppe: Keilstufen um eine Spindel, außen ein Geländer.
  void _wendeltreppe(IsoPen pen) {
    final stein = mix(pal.wall, const Color(0xFF8A7F74), 0.5);
    const n = 11, dreh = 0.56, hub = 0.155, r0 = 0.07, r1 = 0.48;
    Offset auf(double a, double r, double z) => pen.p(0.5 + math.cos(a) * r, 0.5 + math.sin(a) * r, z);
    for (var i = 0; i < 4; i++) {
      pen.part(0.5, 0.5 + i * 0.0001, () => pen.cylinder(0.5, 0.5, 0.085, i * 0.45, (i + 1) * 0.45, shade(stein, -0.06)));
    }
    for (var i = 0; i < n; i++) {
      final a0 = i * dreh - 2.2, a1 = a0 + dreh * 1.12, m = (a0 + a1) / 2, z = 0.1 + i * hub;
      pen.part(0.5 + math.cos(m) * 0.3, 0.5 + math.sin(m) * 0.3, () {
        const dick = 0.085;
        final oben = [auf(a0, r0, z), auf(a0, r1, z), auf(m, r1, z), auf(a1, r1, z), auf(a1, r0, z)];
        final unten = [auf(a0, r0, z - dick), auf(a0, r1, z - dick), auf(m, r1, z - dick), auf(a1, r1, z - dick), auf(a1, r0, z - dick)];
        for (final (p, q, t) in [(0, 1, -0.3), (3, 4, -0.2), (1, 2, -0.12), (2, 3, -0.22)]) {
          pen.poly([oben[p], oben[q], unten[q], unten[p]], pen.fill(shade(stein, t)));
        }
        pen.poly(oben, Paint()..shader = Gradient.linear(oben[0], oben[2], [shade(stein, -0.08), shade(stein, 0.22)]));
        final kante = Path()..addPolygon([oben[0], oben[1], oben[2], oben[3]], false);
        pen.c.drawPath(kante, pen.stroke(withAlpha(shade(stein, 0.6), 0.5), 0.8));
        // Ausgetretene Mitte
        pen.c.drawLine(auf(m, 0.2, z), auf(m, 0.38, z), pen.stroke(withAlpha(shade(stein, -0.4), 0.22), 2.4));
        // Geländerstab und Handlauf dieser Stufe
        pen.c.drawLine(auf(m, r1 - 0.03, z), auf(m, r1 - 0.03, z + 0.36), pen.stroke(_eisen, 1.2));
        final lauf = Path()
          ..moveTo(auf(m - dreh / 2, r1 - 0.03, z + 0.36 - hub / 2).dx, auf(m - dreh / 2, r1 - 0.03, z + 0.36 - hub / 2).dy)
          ..lineTo(auf(m, r1 - 0.03, z + 0.36).dx, auf(m, r1 - 0.03, z + 0.36).dy)
          ..lineTo(auf(m + dreh / 2, r1 - 0.03, z + 0.36 + hub / 2).dx, auf(m + dreh / 2, r1 - 0.03, z + 0.36 + hub / 2).dy);
        pen.c.drawPath(lauf, pen.stroke(_eisen, 2.2));
        pen.c.drawPath(lauf.shift(const Offset(-0.3, -0.6)), pen.stroke(withAlpha(_white, 0.22), 0.6));
      });
    }
    pen.flush();
  }

  /// Ritterrüstung auf einem Sockel, die Hellebarde in der Hand.
  void _ruestung(IsoPen pen) {
    const metall = Color(0xFFB4BAC2);
    pen.box(0.18, 0.18, 0.82, 0.82, 0, 0.07, pal.darkWood);
    pen.box(0.22, 0.22, 0.78, 0.78, 0.07, 0.11, shade(pal.wood, -0.1));
    final c = pen.c;
    final f = pen.p(0.5, 0.52, 0.11);
    Paint blech(double l, double r) => Paint()
      ..shader = Gradient.linear(f.translate(l, 0), f.translate(r, 0), [shade(metall, -0.12), shade(metall, 0.42), shade(metall, -0.04), shade(metall, -0.52), shade(metall, -0.3)], const [0, 0.28, 0.5, 0.86, 1]);
    final rand = pen.stroke(withAlpha(const Color(0xFF15161A), 0.75), 0.9);
    final naht = pen.stroke(withAlpha(const Color(0xFF15161A), 0.45), 0.6);
    void teil(Path p, double l, double r) {
      c.drawPath(p, rand);
      c.drawPath(p, blech(l, r));
    }

    Path rund(double l, double t, double r, double b, [double k = 1.6]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(f.dx + l, f.dy + t, f.dx + r, f.dy + b), Radius.circular(k)));
    // Hellebarde hinter der Hand.
    final h = f.translate(12.5, 1);
    c.drawLine(h, h.translate(0, -66), pen.stroke(pal.darkWood, 2));
    c.drawLine(h.translate(-0.5, 0), h.translate(-0.5, -66), pen.stroke(withAlpha(shade(pal.wood, 0.3), 0.6), 0.6));
    final klinge = Path()
      ..moveTo(h.dx, h.dy - 74)
      ..lineTo(h.dx + 1.5, h.dy - 65)
      ..quadraticBezierTo(h.dx + 8, h.dy - 67, h.dx + 8, h.dy - 60)
      ..quadraticBezierTo(h.dx + 8, h.dy - 53, h.dx + 1.2, h.dy - 56)
      ..lineTo(h.dx - 1.2, h.dy - 57)
      ..lineTo(h.dx - 5, h.dy - 61)
      ..lineTo(h.dx - 1.2, h.dy - 63)
      ..close();
    c.drawPath(klinge, rand);
    c.drawPath(klinge, Paint()..shader = Gradient.linear(h.translate(-5, -70), h.translate(8, -54), [shade(metall, 0.3), shade(metall, -0.3)]));
    // Beine mit Kniekacheln und Schuhen.
    for (final s in const [-1.0, 1.0]) {
      final m = s * 3.9;
      teil(rund(m - 2.6, -24, m + 2.6, -2), m - 3, m + 3);
      teil(
        Path()
          ..moveTo(f.dx + m - 2.8, f.dy - 3.5)
          ..lineTo(f.dx + m + 2.8, f.dy - 3.5)
          ..quadraticBezierTo(f.dx + m + 3.6, f.dy + 2.5, f.dx + m, f.dy + 3)
          ..quadraticBezierTo(f.dx + m - 3.8, f.dy + 2.5, f.dx + m - 2.8, f.dy - 3.5)
          ..close(),
        m - 3,
        m + 3,
      );
      teil(rund(m - 3.1, -15.5, m + 3.1, -11, 2.2), m - 3, m + 3);
    }
    // Schurz aus Schienen, Brustpanzer mit Grat.
    for (var i = 2; i >= 0; i--) {
      teil(rund(-7.6 - i * 0.4, -30 + i * 2.8, 7.6 + i * 0.4, -25.5 + i * 2.8, 1.2), -8, 8);
    }
    teil(
      Path()
        ..moveTo(f.dx - 6.4, f.dy - 28)
        ..cubicTo(f.dx - 7.5, f.dy - 34, f.dx - 9.5, f.dy - 39, f.dx - 7.5, f.dy - 45)
        ..quadraticBezierTo(f.dx, f.dy - 48, f.dx + 7.5, f.dy - 45)
        ..cubicTo(f.dx + 9.5, f.dy - 39, f.dx + 7.5, f.dy - 34, f.dx + 6.4, f.dy - 28)
        ..quadraticBezierTo(f.dx, f.dy - 26, f.dx - 6.4, f.dy - 28)
        ..close(),
      -9,
      9,
    );
    c.drawLine(f.translate(-0.5, -45.5), f.translate(-0.5, -28), pen.stroke(withAlpha(_white, 0.45), 0.9));
    c.drawLine(f.translate(0.5, -45.5), f.translate(0.5, -28), naht);
    // Arme: links hängend, rechts an der Stange.
    teil(rund(-12.4, -42, -8.2, -31, 2), -12.5, -8);
    teil(rund(-12.2, -31.5, -8.6, -23, 1.8), -12.5, -8);
    teil(rund(8.2, -42, 12.4, -32, 2), 8, 12.5);
    teil(rund(9.4, -33, 14.8, -28.5, 2), 9, 15);
    for (final s in const [-1.0, 1.0]) {
      final m = s * 9.6;
      teil(Path()..addOval(Rect.fromCenter(center: f.translate(m, -43), width: 8.4, height: 7.4)), m - 4, m + 4);
      c.drawArc(Rect.fromCenter(center: f.translate(m, -41.5), width: 7.6, height: 6), 0.2, math.pi - 0.4, false, naht);
    }
    // Helm mit Visier, Sehschlitz, Atemlöchern und Helmbusch.
    final busch = Path()
      ..moveTo(f.dx - 0.5, f.dy - 60.5)
      ..cubicTo(f.dx + 2, f.dy - 69, f.dx + 9, f.dy - 67, f.dx + 10, f.dy - 57)
      ..cubicTo(f.dx + 7.5, f.dy - 61, f.dx + 4, f.dy - 61, f.dx + 1.5, f.dy - 58.5)
      ..close();
    final rot = shade(pal.danger, -0.2);
    c.drawPath(busch, rand);
    c.drawPath(busch, Paint()..shader = Gradient.linear(f.translate(0, -68), f.translate(9, -57), [shade(rot, 0.2), shade(rot, -0.4)]));
    teil(rund(-4, -49, 4, -45, 1.4), -5, 5);
    teil(
      Path()
        ..moveTo(f.dx - 5, f.dy - 48.5)
        ..cubicTo(f.dx - 6.2, f.dy - 55, f.dx - 5, f.dy - 61, f.dx, f.dy - 61.5)
        ..cubicTo(f.dx + 5, f.dy - 61, f.dx + 6.2, f.dy - 55, f.dx + 5, f.dy - 48.5)
        ..quadraticBezierTo(f.dx, f.dy - 45.8, f.dx - 5, f.dy - 48.5)
        ..close(),
      -5.6,
      5.6,
    );
    c.drawLine(f.translate(-4.6, -55), f.translate(3.6, -55), pen.stroke(const Color(0xFF0C0D10), 1.5));
    c.drawLine(f.translate(-0.4, -53.4), f.translate(-0.4, -47.4), pen.stroke(withAlpha(_white, 0.4), 0.8));
    for (final (x, y) in const [(-3.0, -51.6), (-1.9, -50.0), (1.4, -51.6), (2.6, -50.0)]) {
      c.drawCircle(f.translate(x, y), 0.45, pen.fill(const Color(0xFF15161A)));
    }
  }

  /// Garderobenständer: gedrechselter Stab, Haken und drei Mäntel.
  void _jackenstaender(IsoPen pen, Rng rng) {
    pen.oval(0.5, 0.5, 0.0, 0.2, pen.fill(withAlpha(const Color(0xFF000000), 0.3)));
    for (final (u, v) in const [(0.32, 0.4), (0.68, 0.4), (0.4, 0.68), (0.64, 0.66)]) {
      pen.c.drawLine(pen.p(0.5, 0.5, 0.14), pen.p(u, v, 0.01), pen.stroke(pal.darkWood, 2.2));
    }
    pen.cylinder(0.5, 0.5, 0.032, 0.05, 1.56, pal.darkWood);
    final c = pen.c;
    void mantel(double u, double v, double s, Color f) {
      final o = pen.p(u, v, 1.46);
      // Von der Schulter zum Saum weiter, die Ärmel hängen an der Seite.
      final koerper = Path()
        ..moveTo(o.dx - 1.5, o.dy - 1)
        ..cubicTo(o.dx - 6.5, o.dy + 2, o.dx - 7, o.dy + 8, o.dx - 7.5, o.dy + 34)
        ..quadraticBezierTo(o.dx - 3, o.dy + 37, o.dx + 0.5, o.dy + 34.5)
        ..quadraticBezierTo(o.dx + 4, o.dy + 37.5, o.dx + 7.5, o.dy + 33)
        ..cubicTo(o.dx + 7, o.dy + 8, o.dx + 6, o.dy + 2, o.dx + 1.5, o.dy - 1)
        ..close();
      final rand = pen.stroke(withAlpha(shade(f, -0.7), 0.75), 0.9);
      c.drawPath(koerper, rand);
      c.drawPath(koerper, Paint()..shader = Gradient.linear(o.translate(-7.5, 0), o.translate(7.5, 0), [shade(f, 0.08), shade(f, 0.24), f, shade(f, -0.36)], const [0, 0.25, 0.55, 1]));
      for (final (x, t) in const [(-4.2, 0.4), (3.8, 0.5)]) {
        c.drawPath(
          Path()
            ..moveTo(o.dx + x * 0.7, o.dy + 8)
            ..quadraticBezierTo(o.dx + x * 1.1, o.dy + 20, o.dx + x, o.dy + 34),
          pen.stroke(withAlpha(shade(f, -0.55), t), 0.8),
        );
      }
      final aermel = Path()
        ..moveTo(o.dx + s * 4, o.dy + 3)
        ..cubicTo(o.dx + s * 8.5, o.dy + 8, o.dx + s * 8.5, o.dy + 16, o.dx + s * 7.5, o.dy + 24)
        ..lineTo(o.dx + s * 3.8, o.dy + 23.5)
        ..quadraticBezierTo(o.dx + s * 4.6, o.dy + 13, o.dx + s * 3, o.dy + 7)
        ..close();
      c.drawPath(aermel, rand);
      c.drawPath(aermel, pen.fill(shade(f, s < 0 ? 0.16 : -0.14)));
      // Kragen und Aufhänger
      c.drawPath(
        Path()
          ..moveTo(o.dx - 3.6, o.dy + 1.2)
          ..lineTo(o.dx - 0.5, o.dy + 8)
          ..lineTo(o.dx + 3.4, o.dy + 1.2)
          ..quadraticBezierTo(o.dx, o.dy - 1.8, o.dx - 3.6, o.dy + 1.2)
          ..close(),
        pen.fill(shade(f, -0.4)),
      );
      c.drawLine(o.translate(-0.5, 8), o.translate(-0.3, 34), pen.stroke(withAlpha(shade(f, -0.6), 0.6), 0.8));
      c.drawLine(o.translate(0, -1), pen.p(0.5, 0.5, 1.52), pen.stroke(_brass, 1.2));
    }

    const farben = [Color(0xFF2E2B33), Color(0xFF6A5040), Color(0xFF3B4A5C), Color(0xFF5C3A3A)];
    final ab = rng.nextInt(4);
    for (final (i, u, v, s) in const [(0, 0.42, 0.28, 1.0), (1, 0.32, 0.62, -1.0), (2, 0.68, 0.56, 1.0)]) {
      pen.part(u, v, () => mantel(u, v, s, farben[(i + ab) % farben.length]));
    }
    pen.flush();
    pen.sphere(0.5, 0.5, 1.59, 0.045, _brass);
  }

  void _kerzenstaenderLiegt(IsoPen pen) {
    // Umgestoßen auf dem Steinboden vor der Vorratsraumtür (Kanon: gegenstaende.json, kerzenstaender).
    final burg = kulisse == 'burg', metall = burg ? shade(_eisen, 0.22) : _brass, wachs = burg ? _bienenwachs : _wachsRot;
    pen.c.drawLine(pen.p(0.25, 0.6, 0.04), pen.p(0.75, 0.4, 0.04), pen.stroke(metall, 3.0));
    pen.oval(0.22, 0.62, 0.02, 0.09, pen.fill(shade(metall, -0.15)));
    for (final (u, v) in [(0.62, 0.28), (0.75, 0.42), (0.7, 0.58)]) {
      pen.c.drawLine(pen.p(0.6, 0.44, 0.04), pen.p(u, v, 0.05), pen.stroke(metall, 1.6));
      pen.c.drawLine(pen.p(u, v, 0.05), pen.p(u + 0.12, v - 0.04, 0.05), pen.stroke(wachs, burg ? 3 : 2.4));
    }
    // erstarrte Wachstropfen
    for (final (u, v) in [(0.5, 0.7), (0.58, 0.76), (0.44, 0.78)]) {
      pen.oval(u, v, 0.005, 0.025, pen.fill(wachs));
    }
  }

  // --- Langer Abend (M7a) ----------------------------------------------------

  Color get _stein => mix(pal.wall, const Color(0xFF8A7F74), 0.5);

  /// Geschnittene Hecke: Quader aus Laub, die Kanten leicht ausgefranst.
  void _hecke(IsoPen pen, Rng rng) {
    final gruen = mix(const Color(0xFF2E4A2C), pal.fog, 0.15);
    final c = pen.c;
    pen.oval(0.5, 0.5, 0, 0.5, pen.fill(withAlpha(_schwarz, 0.25)));
    const v0 = 0.14, v1 = 0.86, hoch = 0.76;
    pen.box(0, v0, 1, v1, 0, hoch, shade(gruen, -0.12), top: shade(gruen, 0.1), edge: const Color(0x00000000));
    void blatt(Offset o, Color f, double gr) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(rng.nextDouble() * math.pi);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: gr, height: gr * 0.55), Paint()..color = f);
      c.restore();
    }

    final seite = pen.sideU(0, 1);
    for (var i = 0; i < 150; i++) {
      final a = rng.nextDouble(), z = math.sqrt(rng.nextDouble()) * hoch;
      final hell = (z / hoch - 0.55) * 0.5 + (rng.nextDouble() - 0.5) * 0.5;
      blatt(pen.p(a, v1, z), withAlpha(shade(gruen, hell), 0.85), 2.6 + rng.nextDouble() * 1.6);
      if (i.isEven) blatt(pen.p(seite, v0 + a * (v1 - v0), z), withAlpha(shade(gruen, hell - 0.24), 0.85), 2.6 + rng.nextDouble() * 1.6);
    }
    for (var i = 0; i < 130; i++) {
      blatt(pen.p(rng.nextDouble(), v0 + rng.nextDouble() * (v1 - v0), hoch), withAlpha(shade(gruen, 0.12 + (rng.nextDouble() - 0.4) * 0.5), 0.85), 2.4 + rng.nextDouble() * 1.6);
    }
    // Zweiglein über der Schnittkante.
    for (var i = 0; i < 26; i++) {
      final a = rng.nextDouble(), z = hoch + rng.nextDouble() * 0.025;
      final o = switch (i % 4) { 0 => pen.p(a, v0, z), 1 => pen.p(a, v1, z), 2 => pen.p(seite, v0 + a * (v1 - v0), z), _ => pen.p(1 - seite, v0 + a * (v1 - v0), z) };
      blatt(o, shade(gruen, 0.1 + rng.nextDouble() * 0.3), 3);
    }
  }

  /// Runder Springbrunnen: Becken aus Werkstein, Schale und fallendes Wasser.
  void _brunnen(IsoPen pen) {
    final stein = shade(_stein, 0.08);
    final c = pen.c;
    pen.oval(0.5, 0.5, 0, 0.52, pen.fill(withAlpha(_schwarz, 0.3)));
    pen.cylinder(0.5, 0.5, 0.48, 0, 0.06, shade(stein, -0.1));
    pen.cylinder(0.5, 0.5, 0.44, 0.06, 0.28, stein);
    final fuge = pen.stroke(withAlpha(shade(stein, -0.55), 0.6), 0.8);
    for (var i = 1; i < 9; i++) {
      final a = math.pi * i / 9, k = math.cos(a) * 0.44 * IsoPen.rx, s = math.sin(a) * 0.44 * IsoPen.ry;
      c.drawLine(pen.p(0.5, 0.5, 0.06) + Offset(k, s), pen.p(0.5, 0.5, 0.28) + Offset(k, s), fuge);
    }
    pen.cylinder(0.5, 0.5, 0.48, 0.28, 0.35, shade(stein, 0.05), top: shade(stein, 0.18));
    pen.oval(0.5, 0.5, 0.351, 0.4, pen.fill(shade(stein, -0.4)));
    final wasser = pen.groundOval(0.5, 0.5, 0.325, 0.385);
    c.drawOval(wasser, Paint()..shader = Gradient.linear(wasser.topLeft, wasser.bottomRight, const [Color(0xFF1E3947), Color(0xFF39657A), Color(0xFF284B5C)], const [0, 0.55, 1]));
    for (final r in const [0.2, 0.27, 0.345]) {
      c.drawArc(pen.groundOval(0.5, 0.5, 0.325, r), r * 9, 2.2, false, pen.stroke(withAlpha(_white, 0.22), 0.7));
      c.drawArc(pen.groundOval(0.5, 0.5, 0.325, r), r * 9 + 3.1, 1.5, false, pen.stroke(withAlpha(_white, 0.16), 0.7));
    }
    pen.cylinder(0.5, 0.5, 0.1, 0.32, 0.4, stein, rTop: 0.06);
    pen.cylinder(0.5, 0.5, 0.05, 0.4, 0.7, shade(stein, -0.03));
    pen.sphere(0.5, 0.5, 0.54, 0.07, stein, squash: 0.6);
    pen.cylinder(0.5, 0.5, 0.08, 0.68, 0.8, stein, rTop: 0.21, top: shade(stein, 0.2));
    pen.oval(0.5, 0.5, 0.801, 0.18, pen.fill(const Color(0xFF3B687C)));
    pen.sphere(0.5, 0.5, 0.86, 0.05, shade(stein, 0.1));
  }

  /// Bewegtes Wasser: Strahlen über den Schalenrand, Tropfen und Ringe.
  void brunnenWasser(IsoPen pen, double t) {
    final c = pen.c;
    for (var i = 0; i < 3; i++) {
      final k = (t * 0.45 + i / 3) % 1.0;
      c.drawOval(pen.groundOval(0.5, 0.5, 0.325, 0.28 + k * 0.09), pen.stroke(withAlpha(_white, 0.24 * (1 - k)), 0.7));
    }
    final strahl = pen.stroke(const Color(0x7AC4E4F0), 1.1);
    for (var i = 0; i < 7; i++) {
      final a = math.pi * (0.04 + i * 0.153);
      final von = pen.p(0.5, 0.5, 0.79) + Offset(math.cos(a) * 0.21 * IsoPen.rx, math.sin(a) * 0.21 * IsoPen.ry);
      final bis = pen.p(0.5, 0.5, 0.33) + Offset(math.cos(a) * 0.28 * IsoPen.rx, math.sin(a) * 0.28 * IsoPen.ry);
      final knick = Offset(bis.dx, von.dy + 3);
      c.drawPath(
        Path()
          ..moveTo(von.dx, von.dy)
          ..quadraticBezierTo(knick.dx, knick.dy, bis.dx, bis.dy),
        strahl,
      );
      for (var n = 0; n < 2; n++) {
        final k = (t * 1.5 + i * 0.37 + n * 0.5) % 1.0;
        final o = Offset.lerp(Offset.lerp(von, knick, k), Offset.lerp(knick, bis, k), k)!;
        c.drawCircle(o, 0.85, pen.fill(const Color(0xD9EAF7FC)));
      }
      final r = (t * 1.5 + i * 0.37) % 1.0;
      c.drawOval(Rect.fromCenter(center: bis, width: 2 + r * 5, height: 0.9 + r * 2.2), pen.stroke(withAlpha(const Color(0xFFDDF1F8), 0.6 * (1 - r)), 0.7));
    }
  }

  void _bank(IsoPen pen) {
    for (final u in [0.12, 0.82]) {
      pen.box(u, 0.32, u + 0.06, 0.68, 0, 0.26, _eisen);
    }
    pen.box(0.08, 0.34, 0.92, 0.66, 0.26, 0.31, pal.wood, edge: withAlpha(_white, 0.15));
    pen.box(0.08, 0.3, 0.92, 0.35, 0.31, 0.56, shade(pal.wood, -0.1));
  }

  void _stufen(IsoPen pen) {
    // Begehbar: drei flache Stufen aus Sandstein, nach vorn hinab.
    final rng = Rng(pen.ox.toInt() * 37 + pen.oy.toInt() * 11 + 3);
    const n = 3, hoch = 0.055;
    for (var i = 0; i < n; i++) {
      final v0 = i / n, v1 = (i + 1) / n, z = (n - i) * hoch;
      final f = mix(shade(_sandstein, -0.08 - 0.05 * i), _stein, 0.4);
      pen.box(0, v0, 1, v1, 0, z, f, edge: const Color(0x00000000));
      // Ausgetretene Mitte, helle Kante, Fuge und Moos in der Ecke.
      pen.topRect(0.0, v0, 1.0, v0 + 0.07, z, pen.fill(const Color(0x40000000)));
      weicherFleck(pen.c, pen.p(0.5, (v0 + v1) / 2 + 0.05, z), 13, 3.4, 0.46, const Color(0xFFFFFFFF), 0.14);
      pen.c.drawLine(pen.p(0, v1, z), pen.p(1, v1, z), pen.stroke(withAlpha(shade(f, 0.45), 0.8), 1.1));
      pen.c.drawLine(pen.p(0, v1, 0.006), pen.p(1, v1, 0.006), pen.stroke(const Color(0x73000000), 1.2));
      final fuge = 0.3 + rng.nextDouble() * 0.4;
      pen.c.drawLine(pen.p(fuge, v0 + 0.03, z), pen.p(fuge, v1, z), pen.stroke(withAlpha(shade(f, -0.5), 0.55), 0.8));
      pen.c.drawLine(pen.p(fuge, v1, z), pen.p(fuge, v1, 0.01), pen.stroke(withAlpha(shade(f, -0.5), 0.55), 0.8));
      for (var k = 0; k < 4; k++) {
        pen.c.drawCircle(pen.p(rng.nextDouble(), v0 + 0.05 + rng.nextDouble() * 0.05, z), 0.7 + rng.nextDouble() * 0.7, pen.fill(const Color(0x7356683A)));
      }
    }
  }

  /// Schmiedeeisernes Tor. Stehen zwei nebeneinander, tragen nur die äußeren
  /// Enden einen Pfeiler, und die Flügel treffen sich in der Mitte.
  void _tor(IsoPen pen, Anschluss reihe) {
    final stein = _stein;
    final rng = Rng(pen.ox.toInt() * 29 + pen.oy.toInt() * 13 + 7);
    final links = pen.east ? !reihe.sued : !reihe.west, rechts = pen.east ? !reihe.nord : !reihe.ost;
    final allein = links && rechts;
    void pfeiler(double u) {
      pen.box(u, 0.32, u + 0.26, 0.68, 0, 0.16, shade(stein, -0.1));
      pen.box(u + 0.03, 0.35, u + 0.23, 0.65, 0.16, 1.72, stein, edge: const Color(0x00000000));
      pen.quader(u + 0.03, 0.35, u + 0.23, 0.65, 0.16, 1.72, stein, rng, lage: 0.2, stein: 0.22);
      pen.box(u - 0.01, 0.31, u + 0.27, 0.69, 1.72, 1.8, shade(stein, 0.18), edge: withAlpha(_white, 0.2));
      pen.sphere(u + 0.13, 0.5, 1.93, 0.1, shade(stein, 0.1));
    }

    void fluegel(double u0, double u1) {
      // Obere Kante steigt zur Mitte des Tores an.
      double oben(double u) {
        final t = allein ? 1 - (2 * (u - u0) / (u1 - u0) - 1).abs() : (links ? (u - u0) / (u1 - u0) : 1 - (u - u0) / (u1 - u0));
        return 1.22 + 0.34 * t * t;
      }

      final glanz = pen.stroke(withAlpha(shade(_eisen, 0.7), 0.7), 0.7);
      for (final z in const [0.12, 0.62]) {
        pen.c.drawLine(pen.p(u0, 0.5, z), pen.p(u1, 0.5, z), pen.stroke(_eisen, 2.4));
        pen.c.drawLine(pen.p(u0, 0.5, z + 0.02), pen.p(u1, 0.5, z + 0.02), glanz);
      }
      final bogen = Path();
      for (var i = 0; i <= 12; i++) {
        final u = u0 + (u1 - u0) * i / 12, o = pen.p(u, 0.5, oben(u));
        i == 0 ? bogen.moveTo(o.dx, o.dy) : bogen.lineTo(o.dx, o.dy);
      }
      pen.c.drawPath(bogen, pen.stroke(_eisen, 2.6));
      pen.c.drawPath(bogen.shift(const Offset(0, -0.8)), glanz);
      final n = ((u1 - u0) / 0.115).round();
      for (var i = 0; i <= n; i++) {
        final u = u0 + (u1 - u0) * i / n;
        final spitze = pen.p(u, 0.5, oben(u) + 0.14);
        pen.c.drawLine(pen.p(u, 0.5, 0.04), pen.p(u, 0.5, oben(u) + 0.05), pen.stroke(_eisen, i == 0 || i == n ? 2.6 : 1.5));
        pen.poly([spitze, spitze.translate(1.8, 4.2), spitze.translate(0, 6), spitze.translate(-1.8, 4.2)], pen.fill(i.isEven ? _brass : _eisen));
      }
      // Ringe zwischen den Querstäben.
      for (var i = 0; i < n; i++) {
        final u = u0 + (u1 - u0) * (i + 0.5) / n;
        pen.onFront(0.5, () => pen.c.drawCircle(Offset(u, 0.7), 0.045, Paint()
          ..color = _eisen
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.022));
      }
    }

    if (links && !pen.east || rechts && pen.east) pfeiler(links && !pen.east ? 0.0 : 0.74);
    fluegel(links ? 0.24 : 0.0, rechts ? 0.76 : 1.0);
    if (rechts && !pen.east || links && pen.east) pfeiler(rechts && !pen.east ? 0.74 : 0.0);
    // Schloss, wo die Flügel zusammentreffen.
    if (!allein) {
      final u = links ? 0.93 : 0.0;
      pen.box(u, 0.46, u + 0.07, 0.54, 0.56, 0.72, _brass);
    }
  }

  /// Brustwehr mit einer Zinne in der Mitte: In Reihe entsteht der Zinnenkranz.
  /// Zinne auf der Brüstung: steht vorn auf der Kachel, dicht an der Mauer.
  void _zinne(IsoPen pen) {
    final stein = _stein;
    final rng = Rng(pen.ox.toInt() * 31 + pen.oy.toInt() * 17 + 5);
    const v0 = 0.62;
    pen.box(0, v0, 1, 1, 0, 1.0, stein, edge: const Color(0x00000000));
    pen.quader(0, v0, 1, 1, 0, 1.0, stein, rng, lage: 0.2, stein: 0.4);
    // Schießscharte
    pen.frontRect(0.46, 0.54, 0.4, 0.8, 1, pen.fill(shade(stein, -0.75)));
    // Deckplatten, nach vorn leicht geneigt
    final deck = shade(stein, 0.18);
    pen.box(-0.04, v0 - 0.05, 1.04, 1.05, 1.0, 1.07, deck, edge: withAlpha(_white, 0.2));
    pen.c.drawLine(pen.p(0.5, v0 - 0.05, 1.07), pen.p(0.5, 1.05, 1.07), pen.stroke(withAlpha(shade(deck, -0.5), 0.6), 0.9));
    for (var i = 0; i < 5; i++) {
      final u = rng.nextDouble(), t = rng.nextDouble();
      pen.oval(u, 0.66 + 0.3 * t, 1.07, 0.03 + rng.nextDouble() * 0.04, pen.fill(const Color(0x66647048)));
    }
  }

  void _laterne(IsoPen pen) {
    pen.oval(0.5, 0.5, 0, 0.16, pen.fill(withAlpha(_schwarz, 0.3)));
    pen.cylinder(0.5, 0.5, 0.09, 0, 0.12, _eisen);
    pen.cylinder(0.5, 0.5, 0.035, 0.12, 1.7, _eisen);
    pen.box(0.4, 0.4, 0.6, 0.6, 1.7, 1.96, const Color(0xFFFFE2A8), edge: _eisen);
    pen.cylinder(0.5, 0.5, 0.15, 1.96, 2.04, _eisen, rTop: 0.02);
  }

  /// Blumenbeet im Steinrahmen: Erde, Blätterbüschel und Blüten.
  void _beet(IsoPen pen, Rng rng) {
    final stein = shade(_stein, 0.1);
    pen.box(0.03, 0.03, 0.97, 0.97, 0, 0.14, stein);
    pen.quader(0.03, 0.03, 0.97, 0.97, 0, 0.14, stein, rng, lage: 0.14, stein: 0.24);
    pen.box(0.01, 0.01, 0.99, 0.99, 0.14, 0.18, shade(stein, 0.1));
    pen.topRect(0.11, 0.11, 0.89, 0.89, 0.181, pen.fill(const Color(0xFF2C1F16)));
    for (var i = 0; i < 26; i++) {
      pen.oval(0.15 + rng.nextDouble() * 0.7, 0.15 + rng.nextDouble() * 0.7, 0.182, 0.012 + rng.nextDouble() * 0.014, pen.fill(rng.nextInt(2) == 0 ? const Color(0xFF4A3626) : const Color(0xFF1E140D)));
    }
    const farben = [Color(0xFF9E4460), Color(0xFFD9B44A), Color(0xFF7564A8), Color(0xFFE6E0D2)];
    final c = pen.c;
    for (var i = 0; i < 15; i++) {
      final u = 0.19 + (i % 4) * 0.2 + rng.nextDouble() * 0.06, v = 0.2 + (i ~/ 4) * 0.19 + rng.nextDouble() * 0.06;
      final bluete = farben[rng.nextInt(farben.length)];
      final hoch = 0.12 + rng.nextDouble() * 0.09;
      final gruen = shade(const Color(0xFF3E5A32), (rng.nextDouble() - 0.5) * 0.3);
      pen.part(u, v, () {
        final fuss = pen.p(u, v, 0.18), kopf = pen.p(u, v, 0.18 + hoch);
        for (var k = 0; k < 5; k++) {
          final a = -math.pi * (0.12 + k * 0.19);
          c.drawLine(fuss, fuss + Offset(math.cos(a) * 4.2, math.sin(a) * 4.4), pen.stroke(shade(gruen, k * 0.09 - 0.2), 1.4));
        }
        c.drawLine(fuss, kopf, pen.stroke(gruen, 0.9));
        for (var k = 0; k < 5; k++) {
          final a = k * math.pi * 2 / 5 + u * 9;
          c.drawCircle(kopf + Offset(math.cos(a) * 1.5, math.sin(a) * 1.1), 1.15, pen.fill(shade(bluete, k < 2 ? -0.15 : 0.1)));
        }
        c.drawCircle(kopf, 0.75, pen.fill(bluete == farben[1] ? const Color(0xFF7A4B1E) : const Color(0xFFE8C45A)));
      });
    }
    pen.flush();
  }

  void _herd(IsoPen pen) {
    const eisen = Color(0xFF2A2B2F);
    pen.box(0.04, 0.12, 0.96, 0.85, 0, 0.75, eisen, edge: withAlpha(_white, 0.15));
    pen.onFront(0.85, () {
      pen.c.drawRect(const Rect.fromLTRB(0.15, 0.12, 0.85, 0.42), Paint()..color = const Color(0xFF1A1B1E));
      pen.c.drawRect(const Rect.fromLTRB(0.1, 0.5, 0.9, 0.54), Paint()..color = _brass);
    });
    pen.box(0.02, 0.1, 0.98, 0.87, 0.75, 0.8, const Color(0xFF3A3B40));
    for (final u in [0.3, 0.7]) {
      pen.oval(u, 0.48, 0.801, 0.13, pen.fill(const Color(0xFF16171A)));
    }
    // Kupfertopf
    pen.cylinder(0.7, 0.48, 0.11, 0.8, 0.95, const Color(0xFFB8733F), top: const Color(0xFF8A5530));
  }

  void _truhe(IsoPen pen) {
    final holz = shade(pal.wood, -0.05);
    pen.box(0.12, 0.25, 0.88, 0.75, 0, 0.34, holz, edge: withAlpha(_white, 0.15));
    pen.box(0.1, 0.23, 0.9, 0.77, 0.34, 0.44, shade(holz, 0.1));
    pen.onFront(0.77, () {
      for (final u in [0.25, 0.75]) {
        pen.c.drawRect(Rect.fromLTRB(u - 0.03, 0.0, u + 0.03, 0.44), Paint()..color = const Color(0xFF3A3B40));
      }
      pen.c.drawRect(const Rect.fromLTRB(0.46, 0.22, 0.54, 0.32), Paint()..color = _brass);
    });
  }
}
