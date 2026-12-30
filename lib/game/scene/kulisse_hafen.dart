import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show MapDef, Pt, Rng, RoomDef, TileChar;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';
import 'verteiler.dart';

part 'kulisse_kanal.dart';
part 'kulisse_lagune.dart';
part 'kulisse_see.dart';

/// Räume, die schwimmen. Sie liegen im Wasser vor der Kaimauer.
final _schwimmt = RegExp('ponton|barkasse|schlepper|kahn|faehre|boot|schiff');
final _anLand = RegExp('haus|halle|schuppen|laden|bude');
final _mitRumpf = RegExp('barkasse|schlepper|kahn|faehre|boot|schiff');

/// Hafen am Morgen (Kulisse `hafen`): Vor der Karte und rechts davon liegt das
/// Hafenbecken mit Kaimauer, links ein Fleet mit Speichern, die im Wasser
/// stehen. Hinten auf dem Kai arbeiten zwei Kräne an einem Frachtschiff.
///
/// Räume mit „ponton“ oder „barkasse“ in der Kennung schwimmen: Sie bekommen
/// eine Bordwand. Freiflächen enden an einem Geländer statt an einer Mauer.
/// Alles bis auf [leben] liegt im gebackenen Bild der Kulisse.
class Hafen {
  Hafen(this.map, this.reichweite, this.pal, this.deckkraft);

  static Hafen? aus(MapDef map, String kulisse, ScenePalette pal, {int reichweite = 16, double Function(num d)? deckkraft, bool schnee = false}) => switch (kulisse) {
        'hafen' => Hafen(map, reichweite, pal, deckkraft ?? (_) => 1),
        'see' => See(map, reichweite, pal, deckkraft ?? (_) => 1),
        'lagune' => Lagune(map, reichweite, pal, deckkraft ?? (_) => 1),
        'altstadt' when Stadtkanal.passt(map) => Stadtkanal(map, reichweite, pal, deckkraft ?? (_) => 1, schnee: schnee),
        _ => null,
      };

  final MapDef map;
  final int reichweite;
  final ScenePalette pal;

  /// Deckkraft der Kulisse im Abstand d (Kacheln) von der Karte.
  final double Function(num d) deckkraft;

  static const _weiss = Color(0xFFFFFFFF), _schwarz = Color(0xFF000000);
  static const _nah = Color(0xFF1F3C44), _weit = Color(0xFF5F8389), _himmel = Color(0xFFC9B7A6), _gold = Color(0xFFFFD79E);
  static const _granit = Color(0xFF6C6862), _tang = Color(0xFF39492F), _holz = Color(0xFF4B3C30);

  /// So tief liegt der Wasserspiegel unter dem Kai.
  static const tief = 0.72;

  /// Kacheln, um die ein Punkt je Höheneinheit im Bild nach hinten rückt.
  static const _je = Iso.unitZ / (2 * Iso.halfH);

  static bool schwimmt(RoomDef r) => _schwimmt.hasMatch(r.id) && !_anLand.hasMatch(r.id);

  /// Fleet: Die Speicher stehen an seiner Westseite, im Norden quert die Straße.
  static const fleetWest = -8, fleetOst = -4, fleetNord = -3;

  late final int w = map.width, h = map.height;
  /// Steht der Raum nicht auf festem Boden?
  bool _treibt(RoomDef r) => schwimmt(r);
  late final List<RoomDef> _land = [for (final r in map.rooms) if (!_treibt(r)) r];

  /// Draußen auf dem Strom: Alles, was es gerade gibt, schwimmt. Dann ist ringsum nur Wasser.
  bool get offen => _land.isEmpty;

  late final int _landOst = _land.isEmpty ? w : _land.map((r) => r.x + r.w).reduce(math.max) + 1;
  late final int _landSued = _land.isEmpty ? h : _land.map((r) => r.y + r.h).reduce(math.max) + 1;

  /// Bleibt vor Wand oder Geländer ein Streifen Kai frei? Nur wo nichts anlegt.
  late final bool streifenOst = !_schwimmend.any((r) => r.x >= _landOst), streifenSued = !_schwimmend.any((r) => r.y >= _landSued);

  /// Kante der Kaimauer im Osten und im Süden.
  late final int kaiOst = offen ? -400 : _landOst + (streifenOst ? 1 : 0), kaiSued = offen ? -400 : _landSued + (streifenSued ? 1 : 0);

  /// Der Kasten um alles, was schwimmt.
  Rect get flotte => _schwimmend.map(_deck).reduce((a, b) => a.expandToInclude(b));

  /// Bis hierhin reicht die Zeile der Speicher am Fleet.
  late final int zeileBis = kaiSued + 3;

  /// Platz des Frachters: links hinten am Wasserspiegel.
  late final double schiffX = math.max(kaiOst, w).toDouble() + 1.6;
  static const schiffY = -13.0;

  /// Liegt die Kachel im Wasser?
  bool nass(int x, int y) => x >= kaiOst || y >= kaiSued || (x >= fleetWest && x < fleetOst && y >= fleetNord);

  static Offset _g(double x, double y, double z) => Offset(x - z * _je, y - z * _je);

  // --- Geländer ----------------------------------------------------------------

  static const _ringsum = [(0, 1), (1, 0), (0, -1), (-1, 0), (1, 1), (1, -1), (-1, -1), (-1, 1)];

  /// Randkachel, die nur an Freiflächen grenzt: Hier steht ein Geländer. Die
  /// Bits nennen die Richtungen, in denen es weitergeht (Süd 1, Ost 2, Nord 4,
  /// West 8, dazu 16 als Kennzeichen); 0 heißt gewöhnliche Wand.
  int gelaender(int x, int y) {
    bool wand(int a, int b) => const {TileChar.wall, TileChar.window}.contains(map.charAt(a, b));
    if (!wand(x, y)) return 0;
    var frei = false;
    for (final (dx, dy) in _ringsum) {
      final r = map.roomAt(x + dx, y + dy);
      if (r == null) continue;
      if (!r.outdoor) return 0;
      frei = true;
    }
    if (!frei) return 0;
    var bits = 16;
    for (final (i, (dx, dy)) in _ringsum.take(4).indexed) {
      final z = map.charAt(x + dx, y + dy);
      if (wand(x + dx, y + dy) || z == TileChar.door || z == TileChar.lockedDoor) bits |= 1 << i;
    }
    return bits;
  }

  /// Zeichnet das Geländer der Kachel ([x], [y]): Pfosten mit Handlauf und zwei
  /// Holmen, weiß gestrichen und an den Füßen rostig.
  static void maleGelaender(Canvas c, int x, int y, int bits) {
    final pen = IsoPen(c, x.toDouble(), y.toDouble());
    if (bits & See.niedrig != 0) return See.maleBordrand(pen, bits);
    if (bits & Stadtkanal.eisen != 0) return Stadtkanal.maleEisen(pen, bits);
    const lack = Color(0xFFD5DAD9), dunkel = Color(0xFF2A3238), rost = Color(0xFF8A5236);
    void lauf(double u0, double v0, double u1, double v1) {
      c.drawLine(pen.p(u0 + 0.12, v0 + 0.2, 0), pen.p(u1 + 0.12, v1 + 0.2, 0), pen.stroke(const Color(0x40000000), 3));
      for (final (z, d) in const [(0.2, 1.5), (0.4, 1.5), (0.62, 2.6)]) {
        c
          ..drawLine(pen.p(u0, v0, z - 0.012), pen.p(u1, v1, z - 0.012), pen.stroke(dunkel, d + 0.9))
          ..drawLine(pen.p(u0, v0, z), pen.p(u1, v1, z), pen.stroke(lack, d));
      }
    }

    void pfosten() {
      final a = pen.p(0.5, 0.5, 0), b = pen.p(0.5, 0.5, 0.68);
      c
        ..drawLine(a, b, pen.stroke(dunkel, 4.4))
        ..drawLine(a, b, pen.stroke(lack, 3.2))
        ..drawLine(a, pen.p(0.5, 0.5, 0.09), pen.stroke(rost, 3.2))
        ..drawCircle(b, 2.5, pen.fill(dunkel))
        ..drawCircle(b.translate(-0.2, -0.3), 2, pen.fill(_weiss));
    }

    pen.oval(0.5, 0.52, 0, 0.13, pen.fill(const Color(0x55000000)));
    if (bits & 4 != 0) lauf(0.5, 0, 0.5, 0.5);
    if (bits & 8 != 0) lauf(0, 0.5, 0.5, 0.5);
    pfosten();
    if (bits & 2 != 0) lauf(0.5, 0.5, 1, 0.5);
    if (bits & 1 != 0) lauf(0.5, 0.5, 0.5, 1);
  }

  /// Verbindet die Tür zwei Freiflächen? Dann ist sie eine Pforte im Geländer.
  bool pforte(int x, int y, {required bool alongX}) {
    final (dx, dy) = alongX ? (0, 1) : (1, 0);
    return [map.roomAt(x - dx, y - dy), map.roomAt(x + dx, y + dy)].every((r) => r?.outdoor ?? false);
  }

  /// Zwei Pfosten und ein Riffelblech als Schwelle.
  static void malePforte(Canvas c, int x, int y, {required bool alongX}) {
    final pen = IsoPen(c, x.toDouble(), y.toDouble());
    Offset p(double u, double v, double z) => alongX ? pen.p(u, v, z) : pen.p(v, u, z);
    pen.poly([p(0.06, 0.1, 0.02), p(0.94, 0.1, 0.02), p(0.94, 0.9, 0.02), p(0.06, 0.9, 0.02)], pen.fill(const Color(0xFF59636A)));
    for (var i = 0; i < 6; i++) {
      final v = 0.18 + i * 0.13;
      c.drawLine(p(0.1, v, 0.02), p(0.9, v, 0.02), pen.stroke(i.isEven ? const Color(0xFF7D8890) : const Color(0xFF444D53), 1));
    }
    for (final u in const [0.02, 0.98]) {
      final a = p(u, 0.5, 0), b = p(u, 0.5, 0.82);
      c
        ..drawLine(a, b, pen.stroke(const Color(0xFF2A3238), 5.6))
        ..drawLine(a, b, pen.stroke(const Color(0xFFD5DAD9), 4.2))
        ..drawLine(Offset.lerp(a, b, 0.62)!, Offset.lerp(a, b, 0.8)!, pen.stroke(const Color(0xFFC94B36), 4.2))
        ..drawCircle(b, 3.2, pen.fill(const Color(0xFF2A3238)))
        ..drawCircle(b.translate(-0.3, -0.4), 2.5, pen.fill(_weiss));
    }
  }

  /// Der Flügel dazu, ein Stück Geländer an der Angel, um [winkel] geöffnet.
  static void malePfortenblatt(Canvas c, int x, int y, {required bool alongX, required double winkel}) {
    final pen = IsoPen(c, x.toDouble(), y.toDouble());
    final angel = alongX ? const Offset(0.08, 0.5) : const Offset(0.5, 0.08);
    final dir = alongX ? Offset(math.cos(winkel), math.sin(winkel)) : Offset(math.sin(winkel), math.cos(winkel));
    Offset p(double t, double z) => pen.p(angel.dx + dir.dx * 0.84 * t, angel.dy + dir.dy * 0.84 * t, z);
    c.drawLine(p(0, 0).translate(3, 2), p(1, 0).translate(3, 2), pen.stroke(const Color(0x40000000), 3));
    void stab(Offset a, Offset b, double d) => c
      ..drawLine(a, b, pen.stroke(const Color(0xFF2A3238), d + 1))
      ..drawLine(a, b, pen.stroke(const Color(0xFFD5DAD9), d));
    stab(p(0, 0.12), p(1, 0.6), 1.3);
    for (final z in const [0.12, 0.6]) {
      stab(p(0, z), p(1, z), 2);
    }
    for (final t in const [0.0, 0.5, 1.0]) {
      stab(p(t, 0.12), p(t, 0.6), t == 0.5 ? 1.3 : 2.2);
    }
    c.drawCircle(p(0.94, 0.4), 1.9, pen.fill(const Color(0xFFC8A24A)));
  }

  // --- Gebacken ----------------------------------------------------------------

  late final Path _wasser = () {
    final r = reichweite.toDouble();
    Rect feld(num x0, num y0, num x1, num y1) => Rect.fromLTRB(x0.toDouble(), y0.toDouble(), x1.toDouble(), y1.toDouble());
    return Path()
      ..addRect(feld(kaiOst, -r, w + r, h + r))
      ..addRect(feld(-r, kaiSued, w + r, h + r))
      ..addRect(feld(fleetWest, fleetNord, fleetOst, h + r));
  }();

  late final List<RoomDef> _schwimmend = [for (final r in map.rooms) if (_treibt(r)) r];

  /// Umriss eines schwimmenden Raums samt Rand; am Kai endet er an der Mauer.
  Rect _deck(RoomDef r) => Rect.fromLTRB(
        r.x >= _landOst ? math.max(r.x - 1.0, kaiOst.toDouble()) : r.x - 1.0,
        r.y >= _landSued ? math.max(r.y - 1.0, kaiSued.toDouble()) : r.y - 1.0,
        r.x + r.w + 1.0,
        r.y + r.h + 1.0,
      );

  /// Abstand zur nächsten Kaimauer, am Wasserspiegel gemessen.
  double _weg(double x, double y) {
    final a = x - tief * _je, b = y - tief * _je;
    if (a > fleetWest && a < fleetOst && b < kaiSued) return math.min(a - fleetWest, fleetOst - a);
    return math.sqrt(math.pow(math.max(0, a - kaiOst), 2) + math.pow(math.max(0, b - kaiSued), 2));
  }

  /// Spalte (x − y), in der sich die tiefe Sonne spiegelt.
  late final double _bahn = offen ? flotte.right - flotte.top * 0.35 : kaiOst - kaiSued * 0.2;

  double _sonne(double x, double y) {
    final d = (x - y - _bahn) / (1.5 + 0.10 * math.max(0, x + y - (offen ? flotte.right + flotte.top : kaiOst)));
    return _weg(x, y) < 0.4 ? 0 : math.exp(-d * d);
  }

  /// Wasser, Mauern, Ponton und Bordwände; die Leinwand steht in Bodenkoordinaten.
  void male(Canvas c, List<Pt> tiles) {
    final nah = [for (final t in tiles) if (nass(t.x, t.y)) t];
    if (nah.isNotEmpty) {
      c.save();
      c.clipPath(_wasser);
      _flaeche(c, nah);
      for (final t in nah) {
        _streifen(c, t);
      }
      c.restore();
    }
    _mauern(c);
    for (final r in _schwimmend) {
      _mitRumpf.hasMatch(r.id) ? _barkasse(c, r) : _ponton(c, r);
    }
  }

  /// Wasserfarbe: dunkel an den Mauern, draußen spiegelt sich der helle Himmel.
  Color _farbe(double x, double y) {
    final t = (_weg(x, y) / 6.5).clamp(0.0, 1.0);
    final q = x - y, s = x + y;
    final wolke = 0.5 + 0.5 * math.sin(s * 0.62 + 1.3 * math.sin(q * 0.13)) * math.sin(q * 0.21 + s * 0.09);
    var farbe = mix(_nah, _weit, 0.12 + 0.66 * math.sqrt(t));
    farbe = mix(farbe, _himmel, (0.10 + 0.30 * wolke) * t);
    farbe = mix(farbe, _gold, 0.42 * _sonne(x, y));
    return mix(farbe, pal.fog, 0.1);
  }

  /// Malt die Kacheln als Netz in den Farben von [_farbe].
  void _flaeche(Canvas c, List<Pt> alle) => Verteiler.inBloecken(c, alle, (tiles) {
    const n = 2;
    final pos = Float32List(tiles.length * 12 * n * n);
    final farben = Int32List(tiles.length * 6 * n * n);
    var k = 0, f = 0;
    int ecke(double x, double y) => _farbe(x, y).toARGB32();

    for (final t in tiles) {
      for (var j = 0; j < n; j++) {
        for (var i = 0; i < n; i++) {
          final x0 = t.x + i / n, y0 = t.y + j / n, x1 = x0 + 1 / n, y1 = y0 + 1 / n;
          final a = ecke(x0, y0), b = ecke(x1, y0), d = ecke(x1, y1), e = ecke(x0, y1);
          for (final (x, y, col) in [(x0 - 0.02, y0 - 0.02, a), (x1 + 0.02, y0 - 0.02, b), (x1 + 0.02, y1 + 0.02, d), (x0 - 0.02, y0 - 0.02, a), (x1 + 0.02, y1 + 0.02, d), (x0 - 0.02, y1 + 0.02, e)]) {
            pos[k++] = x;
            pos[k++] = y;
            farben[f++] = col;
          }
        }
      }
    }
    final v = Vertices.raw(VertexMode.triangles, pos, colors: farben);
    c.drawVertices(v, BlendMode.dst, Paint());
    v.dispose();
  });

  /// Ruhiges Wasser zeigt waagerechte Streifen: auf dem Boden also schräg.
  void _streifen(Canvas c, Pt t) {
    final rng = Rng((t.x * 73856093) ^ (t.y * 19349663) ^ 0x6861);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void strich(Offset o, double l, double bauch, Color f, double breite) => c.drawPath(
          Path()
            ..moveTo(o.dx - l, o.dy + l)
            ..quadraticBezierTo(o.dx + bauch, o.dy + bauch, o.dx + l, o.dy - l),
          p
            ..color = f
            ..strokeWidth = breite,
        );

    final s = _sonne(t.x + 0.5, t.y + 0.5);
    for (var i = 0; i < 6; i++) {
      final o = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      final l = 0.08 + rng.nextDouble() * 0.26, b = (rng.nextDouble() - 0.35) * 0.1;
      strich(o + const Offset(0.05, 0.05), l, b, withAlpha(const Color(0xFF0E2229), 0.24), 0.05);
      strich(o, l, b, withAlpha(rng.chance(0.4) ? _himmel : const Color(0xFFB9D0D2), 0.12 + rng.nextDouble() * 0.18), 0.022 + rng.nextDouble() * 0.02);
    }
    for (var i = 0; i < 9; i++) {
      if (!rng.chance(s)) continue;
      final o = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      strich(o, 0.08 + rng.nextDouble() * 0.2, 0.02, withAlpha(rng.chance(0.4) ? const Color(0xFFFFF3D8) : _gold, 0.35 + rng.nextDouble() * 0.45), 0.03 + rng.nextDouble() * 0.03);
    }
  }

  /// Stellt die Leinwand auf eine senkrechte Fläche: x entlang der Kante ab
  /// [a], y nach oben. [ost] heißt, die Fläche schaut nach Osten.
  static void _anWand(Canvas c, Offset a, bool ost, void Function() male) {
    c.save();
    c.transform(IsoPen.ebene(a, ost ? const Offset(0, 1) : const Offset(1, 0), const Offset(-_je, -_je)));
    male();
    c.restore();
  }

  void _mauern(Canvas c) {
    if (offen) return;
    final r = reichweite.toDouble();
    // Nordende des Fleets unter der Straße, dann die beiden Kaimauern.
    _bruecke(c);
    _kaimauer(c, Offset(fleetOst.toDouble(), kaiSued.toDouble()), (kaiOst - fleetOst).toDouble(), ost: false);
    _kaimauer(c, Offset(kaiOst.toDouble(), -r), kaiSued + r, ost: true);
    // Deckstein ringsum, auch am Fleet.
    final stein = mix(const Color(0xFF9A958B), pal.fog, 0.1);
    final rng = Rng(0x6b6169);
    _deckstein(c, Rect.fromLTRB(fleetOst.toDouble(), kaiSued - 0.34, kaiOst.toDouble(), kaiSued.toDouble()), true, stein, rng);
    _deckstein(c, Rect.fromLTRB(kaiOst - 0.34, -r, kaiOst.toDouble(), kaiSued.toDouble()), false, stein, rng);
    _deckstein(c, Rect.fromLTRB(fleetOst.toDouble(), fleetNord.toDouble(), fleetOst + 0.34, kaiSued.toDouble()), false, stein, rng);
  }

  static void _deckstein(Canvas c, Rect f, bool laengs, Color stein, Rng rng) {
    c.drawRect(f.shift(laengs ? const Offset(0, -0.06) : const Offset(-0.06, 0)), Paint()..color = withAlpha(_schwarz, 0.3));
    final bis = laengs ? f.width : f.height;
    for (var s = 0.0; s < bis; s += 1.2) {
      final e = math.min(bis, s + 1.17);
      final q = laengs ? Rect.fromLTRB(f.left + s, f.top, f.left + e, f.bottom) : Rect.fromLTRB(f.left, f.top + s, f.right, f.top + e);
      c.drawRect(q, Paint()..color = shade(stein, (rng.nextDouble() - 0.5) * 0.16));
    }
  }

  /// Quadermauer mit Reibhölzern, Leitern, Ringen und einem Streifen Tang.
  void _kaimauer(Canvas c, Offset a, double lang, {required bool ost}) {
    final stein = shade(mix(_granit, pal.fog, 0.12), ost ? 0.1 : -0.1);
    _anWand(c, a, ost, () {
      final rng = Rng((lang * 31).round() ^ (ost ? 7 : 3));
      final f = Rect.fromLTRB(0, -tief, lang, 0);
      // Spiegelbild der Mauer.
      c.drawRect(Rect.fromLTRB(0, -tief - 0.75, lang, -tief), Paint()..shader = Gradient.linear(const Offset(0, -tief), const Offset(0, -tief - 0.75), const [Color(0xA0101C20), Color(0x00101C20)]));
      c.drawRect(f, Paint()..color = stein);
      const lagen = 4;
      final fuge = Paint()
        ..color = withAlpha(_schwarz, 0.42)
        ..strokeWidth = 0.018;
      for (var i = 0; i < lagen; i++) {
        final z1 = -tief * i / lagen, z0 = -tief * (i + 1) / lagen;
        for (var x = i.isOdd ? -0.45 : 0.0; x < lang; x += 0.9) {
          final l = math.max(0.0, x), e = math.min(lang, x + 0.9);
          c.drawRect(Rect.fromLTRB(l, z0, e, z1), Paint()..color = withAlpha(rng.chance(0.5) ? _weiss : _schwarz, rng.nextDouble() * 0.12));
          c.drawLine(Offset(l, z0), Offset(l, z1), fuge);
        }
        c.drawLine(Offset(0, z0), Offset(lang, z0), fuge);
      }
      c.drawRect(f, Paint()..shader = Gradient.linear(Offset.zero, const Offset(0, -tief), const [Color(0x00000000), Color(0x8A0A1214)]));
      // Tang bis zur Hochwasserlinie, unten nass.
      final gruen = Path()..moveTo(0, -tief);
      for (var x = 0.0; x <= lang; x += 0.22) {
        gruen.lineTo(x, -tief + 0.17 + rng.nextDouble() * 0.1);
      }
      gruen
        ..lineTo(lang, -tief)
        ..close();
      c.drawPath(gruen, Paint()..color = withAlpha(_tang, 0.72));
      for (var x = 1.7; x < lang - 0.4; x += 3.4) {
        if (((x - 1.7) / 3.4).round() % 4 == 2) {
          _leiter(c, x);
          continue;
        }
        final balken = Rect.fromLTRB(x - 0.1, -tief - 0.06, x + 0.1, 0.02);
        c
          ..drawRect(balken.shift(const Offset(0.05, 0)), Paint()..color = withAlpha(_schwarz, 0.35))
          ..drawRect(balken, Paint()..shader = Gradient.linear(balken.topRight, balken.topLeft, [shade(_holz, -0.3), shade(_holz, 0.14)]))
          ..drawRect(Rect.fromLTRB(x - 0.1, -tief - 0.06, x + 0.1, -tief + 0.16), Paint()..color = withAlpha(_tang, 0.8));
        final ring = Offset(x + 1.7, -0.22);
        c
          ..drawCircle(ring, 0.085, Paint()..color = const Color(0xFF241E1A)..style = PaintingStyle.stroke..strokeWidth = 0.04)
          ..drawRect(Rect.fromCenter(center: ring.translate(0, 0.09), width: 0.09, height: 0.06), Paint()..color = const Color(0xFF7C4C34));
      }
      _wasserlinie(c, lang, rng);
    });
  }

  static void _wasserlinie(Canvas c, double lang, Rng rng) {
    final p = Paint()
      ..strokeWidth = 0.028
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < lang; x += 0.5) {
      if (rng.chance(0.25)) continue;
      c.drawLine(Offset(x, -tief - 0.01), Offset(math.min(lang, x + 0.2 + rng.nextDouble() * 0.3), -tief - 0.01), p..color = withAlpha(const Color(0xFFDCEBEA), 0.3 + rng.nextDouble() * 0.35));
    }
  }

  static void _leiter(Canvas c, double x) {
    final p = Paint()
      ..strokeWidth = 0.045
      ..strokeCap = StrokeCap.round;
    for (final (o, f) in const [(0.03, Color(0x80000000)), (0.0, Color(0xFFC9A23C))]) {
      p.color = f;
      for (final s in const [-0.13, 0.13]) {
        c.drawLine(Offset(x + s + o, 0.1), Offset(x + s + o, -tief - 0.05), p);
      }
      for (var z = 0.0; z > -tief; z -= 0.14) {
        c.drawLine(Offset(x - 0.13 + o, z), Offset(x + 0.13 + o, z), p);
      }
    }
  }

  /// Hier läuft die Straße über das Fleet: ein flacher Bogen aus Backstein.
  void _bruecke(Canvas c) {
    const lang = (fleetOst - fleetWest) * 1.0;
    _anWand(c, Offset(fleetWest.toDouble(), fleetNord.toDouble()), false, () {
      final ziegel = mix(const Color(0xFF7F4436), pal.fog, 0.12);
      c.drawRect(const Rect.fromLTRB(0, -tief, lang, 0.02), Paint()..color = ziegel);
      final loch = Path()
        ..moveTo(0.55, -tief - 0.1)
        ..lineTo(0.55, -tief + 0.12)
        ..quadraticBezierTo(lang / 2, -0.02, lang - 0.55, -tief + 0.12)
        ..lineTo(lang - 0.55, -tief - 0.1)
        ..close();
      c
        ..drawPath(loch, Paint()..color = shade(ziegel, 0.24)..style = PaintingStyle.stroke..strokeWidth = 0.12)
        ..drawPath(loch, Paint()..color = const Color(0xFF0C1518))
        ..drawRect(const Rect.fromLTRB(0, -0.06, lang, 0.03), Paint()..color = const Color(0xFF8F8A80));
    });
    // Stahlgeländer der Brücke.
    final stahl = Paint()..strokeCap = StrokeCap.round;
    final y = fleetNord - 0.12;
    for (var x = fleetWest.toDouble(); x <= fleetOst; x += 0.5) {
      c.drawLine(_g(x, y, 0), _g(x, y, 0.6), stahl..color = const Color(0xFF2D5F58)..strokeWidth = 0.05);
    }
    for (final (z, b) in const [(0.3, 0.04), (0.6, 0.075)]) {
      c.drawLine(_g(fleetWest.toDouble(), y, z), _g(fleetOst.toDouble(), y, z), stahl..color = const Color(0xFF3F8278)..strokeWidth = b);
    }
  }

  /// Schwimmender Anleger: Bohlendeck auf einem Kasten aus Stahl, Reifen als Fender.
  void _ponton(Canvas c, RoomDef r) {
    final d = _deck(r);
    final stahl = mix(const Color(0xFF3D4A50), pal.fog, 0.1);
    c.drawRect(d.shift(const Offset(tief * _je + 0.25, tief * _je + 0.25)), Paint()..color = withAlpha(_schwarz, 0.28));
    void seite(Offset a, double lang, bool ost) => _anWand(c, a, ost, () {
          c
            ..drawRect(Rect.fromLTRB(0, -tief - 0.6, lang, -tief), Paint()..shader = Gradient.linear(const Offset(0, -tief), const Offset(0, -tief - 0.6), const [Color(0xB0101C20), Color(0x00101C20)]))
            ..drawRect(Rect.fromLTRB(0, -tief, lang, 0), Paint()..shader = Gradient.linear(Offset.zero, const Offset(0, -tief), [shade(stahl, ost ? 0.12 : 0), shade(stahl, -0.5)]))
            ..drawRect(Rect.fromLTRB(0, -0.12, lang, 0), Paint()..color = shade(stahl, ost ? 0.3 : 0.18));
          for (var x = 0.8; x < lang; x += 1.6) {
            final o = Offset(x, -0.36);
            c
              ..drawLine(Offset(x, -0.05), o, Paint()..color = const Color(0xFF8E8A7E)..strokeWidth = 0.03)
              ..drawCircle(o, 0.2, Paint()..color = const Color(0xFF14181A))
              ..drawCircle(o, 0.16, Paint()..color = const Color(0xFF33393B)..style = PaintingStyle.stroke..strokeWidth = 0.03)
              ..drawCircle(o, 0.09, Paint()..color = shade(stahl, -0.45));
          }
          _wasserlinie(c, lang, Rng((lang * 17).round()));
        });

    seite(d.bottomLeft, d.width, false);
    seite(d.topRight, d.height, true);
    _bohlen(c, Path()..addRect(d), d, const Color(0xFF7D7164));
    c.drawRect(d.deflate(0.05), Paint()..color = const Color(0xFF4A555A)..style = PaintingStyle.stroke..strokeWidth = 0.1);
  }

  static void _bohlen(Canvas c, Path form, Rect feld, Color holz) {
    c.save();
    c.clipPath(form);
    final laengs = feld.width >= feld.height;
    final bis = laengs ? feld.height : feld.width;
    for (var s = 0.0; s < bis; s += 0.2) {
      final rng = Rng((s * 97).round() ^ 0x426f);
      final q = laengs ? Rect.fromLTRB(feld.left, feld.top + s, feld.right, feld.top + s + 0.18) : Rect.fromLTRB(feld.left + s, feld.top, feld.left + s + 0.18, feld.bottom);
      c.drawRect(q.inflate(0.02), Paint()..color = shade(holz, -0.5));
      c.drawRect(q, Paint()..color = shade(holz, (rng.nextDouble() - 0.55) * 0.22));
    }
    c.restore();
  }

  /// Frei vor der Karte? Danach zeigt der Bug in die Richtung mit Platz.
  bool _leer(Rect f) {
    for (var y = f.top.floor(); y < f.bottom.ceil(); y++) {
      for (var x = f.left.floor(); x < f.right.ceil(); x++) {
        if (map.charAt(x, y) != TileChar.void_) return false;
      }
    }
    return true;
  }

  /// Rumpf rund um einen Raum, der ein Boot ist. Der Bug ragt über die Karte hinaus.
  void _barkasse(Canvas c, RoomDef r) => _rumpf(c, _deck(r));

  /// Rumpf um das Deck [d] in der Farbe [lack]; [schlank] streckt den Bug.
  void _rumpf(Canvas c, Rect d, {Color lack = const Color(0xFF1F5A4C), double schlank = 1.25, bool ausruestung = true}) {
    final quer = d.width >= d.height;
    final halb = (quer ? d.height : d.width) / 2, bug = halb * schlank;
    final vorn = quer ? _leer(Rect.fromLTRB(d.right, d.top, d.right + bug, d.bottom)) : _leer(Rect.fromLTRB(d.left, d.bottom, d.right, d.bottom + bug));
    final heck = !vorn && (quer ? _leer(Rect.fromLTRB(d.left - bug, d.top, d.left, d.bottom)) : _leer(Rect.fromLTRB(d.left, d.top - bug, d.right, d.top)));
    List<Offset> umriss(double t) {
      // Unten schmaler: Die Bordwand fällt nach innen.
      final ein = 0.16 * (1 - t), lang = (quer ? d.width : d.height) - ein * 2, b = halb - ein;
      final spitze = vorn || heck ? bug - 0.7 * (1 - t) : 0.0;
      final punkte = <Offset>[
        Offset(-0.18 * t, -b * 0.82),
        Offset(0.35, -b),
        Offset(lang, -b),
        if (spitze > 0)
          for (var i = 1; i <= 14; i++) Offset(lang + spitze * i / 14, -b * (1 - math.pow(i / 14, 1.9))),
        if (spitze > 0)
          for (var i = 13; i >= 1; i--) Offset(lang + spitze * i / 14, b * (1 - math.pow(i / 14, 1.9))),
        Offset(lang, b),
        Offset(0.35, b),
        Offset(-0.18 * t, b * 0.82),
      ];
      final m = d.center;
      final von = (quer ? d.width : d.height) / 2 - ein;
      return [
        for (final p in punkte)
          switch ((quer, heck)) {
            (true, false) => Offset(m.dx - von + p.dx, m.dy + p.dy),
            (true, true) => Offset(m.dx + von - p.dx, m.dy - p.dy),
            (false, false) => Offset(m.dx - p.dy, m.dy - von + p.dx),
            (false, true) => Offset(m.dx + p.dy, m.dy + von - p.dx),
          },
      ];
    }

    Path weg(List<Offset> l, double z) => Path()..addPolygon([for (final o in l) _g(o.dx, o.dy, z)], true);
    final unten = umriss(0);
    for (var i = 8; i > 0; i--) {
      c.drawPath(weg(unten, -tief - i * 0.09), Paint()..color = const Color(0x1A0A1417));
    }
    void band(double t0, double t1, Color f) => bordwand(c, _g, umriss(t0), umriss(t1), -tief * (1 - t0), -tief * (1 - t1), f);
    band(0, 0.2, const Color(0xFF7D3B30));
    band(0.2, 0.8, lack);
    band(0.8, 1, const Color(0xFFE6E1D3));
    final deck = weg(umriss(1), 0);
    _bohlen(c, deck, deck.getBounds(), const Color(0xFF9C7D5A));
    c
      ..drawPath(deck, Paint()..color = const Color(0xFF3A2B20)..style = PaintingStyle.stroke..strokeWidth = 0.2)
      ..drawPath(deck, Paint()..color = const Color(0xFFEFEADC)..style = PaintingStyle.stroke..strokeWidth = 0.11);
    if (!ausruestung || !vorn && !heck) return;
    // Bugpoller mit Tau und eine Messingglocke an Deck.
    final richtung = (quer ? const Offset(1, 0) : const Offset(0, 1)) * (heck ? -1 : 1);
    final p = d.center + richtung * ((quer ? d.width : d.height) / 2 + bug * 0.36);
    for (var i = 4; i > 0; i--) {
      c.drawOval(Rect.fromCenter(center: _g(p.dx, p.dy, 0.03 * (4 - i)), width: 0.22 + i * 0.13, height: 0.22 + i * 0.13), Paint()..color = i.isEven ? const Color(0xFFB99B66) : const Color(0xFF8D7347));
    }
    c
      ..drawLine(_g(p.dx, p.dy, 0), _g(p.dx, p.dy, 0.3), Paint()..color = const Color(0xFF20262A)..strokeWidth = 0.17..strokeCap = StrokeCap.round)
      ..drawCircle(_g(p.dx, p.dy, 0.32), 0.12, Paint()..color = const Color(0xFF4A555C));
  }

  /// Bordwand zwischen dem Umriss [unten] in Höhe [z0] und [oben] in Höhe [z1],
  /// beide im Uhrzeigersinn. Jedes Stück bekommt seine Helligkeit danach, wohin
  /// es schaut; [ort] rechnet Punkte in die Leinwand um.
  static void bordwand(Canvas c, Offset Function(double, double, double) ort, List<Offset> unten, List<Offset> oben, double z0, double z1, Color farbe) {
    for (var i = 0; i < oben.length; i++) {
      final k = (i + 1) % oben.length;
      final d = oben[k] - oben[i];
      if (d.distance < 1e-6) continue;
      final nx = d.dy / d.distance, ny = -d.dx / d.distance;
      if (nx + ny <= -0.02) continue;
      // Die Sonne steht im Osten: Diese Seite ist heller.
      final f = shade(farbe, (0.1 * nx * nx.abs() - 0.2 * ny * ny.abs()).clamp(-0.4, 0.3));
      final weg = Path()
        ..addPolygon([ort(oben[i].dx, oben[i].dy, z1), ort(oben[k].dx, oben[k].dy, z1), ort(unten[k].dx, unten[k].dy, z0), ort(unten[i].dx, unten[i].dy, z0)], true);
      c
        ..drawPath(weg, Paint()..color = f)
        ..drawPath(weg, Paint()..color = f..style = PaintingStyle.stroke..strokeWidth = 0.6 * (ort(1, 0, 0) - ort(0, 0, 0)).distance / 36);
    }
  }

  // --- Bewegt ------------------------------------------------------------------

  double _abstand(double x, double y) => math.max(math.max(x - w, y - h), math.max(-x, -y)) + 0.5;

  late final List<(Offset, double, double, bool)> _glitzer = () {
    final rng = Rng(0x68616665);
    final liste = <(Offset, double, double, bool)>[];
    for (var i = 0; i < 4000 && liste.length < 260; i++) {
      final x = rng.nextDouble() * (w + 2 * reichweite) - reichweite, y = rng.nextDouble() * (h + 2 * reichweite) - reichweite;
      final sonne = _sonne(x, y), k = deckkraft(_abstand(x, y));
      if (!nass((x - 1).floor(), (y - 1).floor()) || k < 0.35 || _weg(x, y) < 0.5 || !rng.chance(0.14 + sonne)) continue;
      // Hinter der Karte und unter Bordwänden glitzert nichts.
      if (map.charAt(x.floor(), y.floor()) != TileChar.void_ || _schwimmend.any((r) => _deck(r).inflate(2.6).contains(Offset(x, y)))) continue;
      if (x > schiffX - 1 && x < schiffX + 6.5 && y < schiffY + 20) continue;
      if (!offen && x < fleetWest + 1) continue;
      liste.add((Iso.toScreen(x, y), k, rng.nextDouble() * 6.28, sonne > 0.35));
    }
    return liste;
  }();

  /// Möwen: Mitte und Radius der Runde im Bild, in Kacheln, dazu Umlaufzeit und Phase.
  late final List<(double, double, double, double, double)> _moewen = [
    if (offen) ...[
      (flotte.right + 3.6, flotte.center.dy, 2.4, 19, 0.0),
      (flotte.center.dx, flotte.bottom + 4.4, 3.4, 23, 4.0),
    ] else ...[
    (math.max(kaiOst, w) + 3.6, kaiSued * 0.55, 2.4, 19, 0.0),
    (math.max(kaiOst, w) + 6.5, kaiSued * 0.8, 3.2, -26, 2.1),
    (kaiOst * 0.3, math.max(kaiSued, h) + 5.0, 3.4, 23, 4.0),
    (kaiOst * 0.75, math.max(kaiSued, h) + 4.4, 2.4, -17, 5.2),
    ((fleetWest + fleetOst) / 2, kaiSued * 0.5, 1.5, 15, 1.0),
    ],
  ];

  /// Sonne auf dem Wasser, leises Schwappen an der Mauer und Möwen darüber.
  void leben(Canvas c, Rect cull, double t, {bool nacht = false}) {
    _glitzern(c, cull, t, nacht);
    for (var i = 0; i < kaiOst - fleetOst; i++) {
      _schwapp(c, cull, t, fleetOst + i + 0.6, kaiSued.toDouble(), false, i, nacht);
    }
    for (var i = -reichweite; i < kaiSued; i++) {
      _schwapp(c, cull, t, kaiOst.toDouble(), i + 0.4, true, i, nacht);
    }
    _kreisen(c, cull, t, nacht);
  }

  void _glitzern(Canvas c, Rect cull, double t, bool nacht) {
    final p = Paint();
    for (final (o, k, ph, gold) in _glitzer) {
      if (!cull.contains(o)) continue;
      final a = math.sin(t * (gold ? 1.9 : 1.2) + ph);
      if (a < 0.35) continue;
      p.color = withAlpha(gold ? const Color(0xFFFFE9BE) : const Color(0xFFD5EBEE), (a - 0.35) * k * (nacht ? 0.5 : 1.1));
      c.drawOval(Rect.fromCenter(center: o, width: gold ? 9 : 7, height: gold ? 1.9 : 1.4), p);
    }
  }

  void _schwapp(Canvas c, Rect cull, double t, double x, double y, bool ost, int i, bool nacht) {
    final a = math.sin(t * 1.1 + i * 1.7), k = deckkraft(_abstand(x, y));
    if (a <= 0.1 || k < 0.2) return;
    final o = Iso.toScreen(x, y, -tief - 0.03 - 0.05 * a);
    if (!cull.contains(o)) return;
    final l = 6 + 7 * a;
    c.drawLine(
      o - Offset(l, ost ? -l / 2 : l / 2),
      o + Offset(l, ost ? -l / 2 : l / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = withAlpha(const Color(0xFFE6F2F1), 0.32 * a * k * (nacht ? 0.5 : 1)),
    );
  }

  void _kreisen(Canvas c, Rect cull, double t, bool nacht) {
    for (final (i, (x, y, r, um, ph)) in _moewen.indexed) {
      final w = t * 2 * math.pi / um + ph;
      final o = Iso.toScreen(x + r * math.cos(w), y + r * math.sin(w), 0.3 * math.sin(t * 0.5 + i));
      if (!cull.inflate(30).contains(o)) continue;
      // Geschlagen wird nur ab und zu, sonst segeln sie.
      final schlag = math.sin(t * 0.37 + i * 2) > 0.1 ? math.sin(t * 9 + i) : 0.3;
      _moewe(c, o, w + math.pi / 2 * um.sign, schlag, nacht ? 0.4 : 0.95);
    }
  }

  /// Eine Möwe von schräg oben; [kurs] ist die Flugrichtung auf dem Boden,
  /// [schlag] (−1..1) hebt und senkt die Flügel.
  static void _moewe(Canvas c, Offset o, double kurs, double schlag, double kraft) {
    Offset p(double vor, double quer, double hoch) =>
        o + Iso.worldDirToScreen(vor * math.cos(kurs) - quer * math.sin(kurs), vor * math.sin(kurs) + quer * math.cos(kurs)) + Offset(0, -hoch);
    final p1 = Paint();
    for (final s in const [-1.0, 1.0]) {
      final knick = 2.0 + 2.4 * schlag, spitze = 1.0 + 6.5 * schlag;
      final fluegel = Path()
        ..addPolygon([p(0.12, 0.03 * s, 1), p(0.17, 0.24 * s, knick), p(0.0, 0.58 * s, spitze), p(-0.04, 0.25 * s, knick), p(-0.08, 0.03 * s, 1)], true);
      c
        ..drawPath(fluegel, p1..color = withAlpha(const Color(0xFFE9EEF0), kraft))
        ..drawPath(Path()..addPolygon([p(0.075, 0.43 * s, (knick + spitze) / 2), p(0.0, 0.58 * s, spitze), p(-0.02, 0.42 * s, (knick + spitze) / 2)], true), p1..color = withAlpha(const Color(0xFF7F8B92), kraft));
    }
    final strich = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c
      ..drawLine(p(-0.2, 0, 0.6), p(0.2, 0, 1.4), strich..color = withAlpha(_weiss, kraft)..strokeWidth = 3)
      ..drawLine(p(0.23, 0, 1.4), p(0.29, 0, 1.2), strich..color = withAlpha(const Color(0xFFE9B44C), kraft)..strokeWidth = 1.4);
  }
}
