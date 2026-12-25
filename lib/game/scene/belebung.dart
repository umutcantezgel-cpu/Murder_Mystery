import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show PropDef;

import '../iso_math.dart';
import 'lighting.dart';
import 'palette.dart';

/// Eine Figur im Freien, deren Atem in der Kälte zu sehen ist: Füße in
/// Weltkoordinaten, Blickrichtung (Radiant) und ein Versatz im Takt.
typedef Atmender = ({double x, double y, double blick, int takt});

/// Was in der Luft um ein Möbel geschieht (siehe [Belebung.rege]).
enum Regsam { dampf, bienen, kerzen }

/// Kleine Bewegungen in der Luft: Staub im Lampen- und Fensterlicht, Funken
/// über Kaminen, Falter an Laternen, Atemwolken im Schnee und Bodennebel.
///
/// Alles hängt nur von der Zeit ab und wird nach dem Licht in
/// Weltkoordinaten gezeichnet; das Standbild bleibt davon unberührt.
class Belebung {
  Belebung(this.pal);

  final ScenePalette pal;

  Image? _schwade;
  bool _schwadeFehlt = false;

  static double _hash(int a, int b) {
    var n = (a * 374761393 + b * 668265263) & 0x7fffffff;
    n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff;
    return (n & 0xffff) / 0xffff;
  }

  static int _kennung(double x, double y) => (x * 97).round() * 31 + (y * 89).round();

  static final Paint _punkt = Paint()..blendMode = BlendMode.plus;

  /// Staubkörnchen, die im Schein einer Lampe treiben.
  void lampenStaub(Canvas c, Rect cull, GlowLight l, double t) {
    final m = Iso.toScreen(l.x, l.y, l.z);
    if (!cull.inflate(60).contains(m)) return;
    final id = _kennung(l.x, l.y);
    final weit = l.grundRadius * Iso.halfW * 0.62;
    for (var i = 0; i < 7; i++) {
      final a = _hash(id, i * 7 + 1), b = _hash(id, i * 7 + 2), e = _hash(id, i * 7 + 3);
      final dauer = 7 + a * 6;
      final k = ((t + b * dauer) / dauer) % 1.0;
      final o = m +
          Offset(
            (a * 2 - 1) * weit + math.sin(t * (0.25 + e * 0.3) + i) * 9,
            (e * 2 - 1) * weit * 0.55 + (0.5 - k) * 22,
          );
      final nah = 1 - ((o - m).distance / (weit * 1.25)).clamp(0.0, 1.0);
      _punkt.color = withAlpha(mix(l.color, const Color(0xFFFFFFFF), 0.35), math.sin(k * math.pi) * nah * 0.75);
      c.drawCircle(o, 0.55 + b * 0.6, _punkt);
    }
  }

  /// Funken steigen aus einem Feuer bei ([x], [y]) auf.
  void funken(Canvas c, Rect cull, double x, double y, double t) {
    final m = Iso.toScreen(x, y, 0.25);
    if (!cull.contains(m)) return;
    final id = _kennung(x, y);
    for (var i = 0; i < 5; i++) {
      final dauer = 1.3 + _hash(id, i) * 1.1;
      final zeit = t / dauer + _hash(id, i + 20);
      final k = zeit % 1.0, lauf = zeit.floor();
      final a = _hash(id + lauf, i + 40);
      if (a > 0.7) continue;
      final o = m + Offset((a - 0.35) * 22 + math.sin(k * 7 + i) * 2.4, -k * (14 + a * 20));
      _punkt.color = withAlpha(Color.lerp(const Color(0xFFFFD27A), const Color(0xFFFF5A1A), k)!, (1 - k) * 0.95);
      c.drawCircle(o, 0.95 - k * 0.45, _punkt);
    }
  }

  /// Falter kreisen um eine Laterne im Freien.
  void falter(Canvas c, Rect cull, GlowLight l, double t) {
    final m = Iso.toScreen(l.x, l.y, l.z);
    if (!cull.contains(m)) return;
    final id = _kennung(l.x, l.y);
    final p = Paint();
    for (var i = 0; i < 3; i++) {
      final a = _hash(id, i + 60), v = 1.1 + a * 1.5;
      final w = t * v + a * 9;
      final r = 7 + 5 * math.sin(t * 0.7 + i * 2.1) + a * 5;
      final o = m + Offset(math.cos(w) * r, math.sin(w * 1.3) * r * 0.6 - 2);
      final schlag = (math.sin(t * 34 + i * 2) * 0.5 + 0.5) * 1.5 + 0.35;
      p.color = withAlpha(mix(l.color, const Color(0xFFEDE3D0), 0.6), 0.85);
      c.drawOval(Rect.fromCenter(center: o.translate(-schlag * 0.55, 0), width: schlag, height: 1.5), p);
      c.drawOval(Rect.fromCenter(center: o.translate(schlag * 0.55, 0), width: schlag, height: 1.5), p);
    }
  }

  /// Warmer Hof um ein erleuchtetes Fenster, von draußen gesehen.
  void fensterHof(Canvas c, Rect cull, FensterLicht f, Color farbe) {
    final m = Iso.toScreen(f.x, f.y, 0.98);
    if (!cull.inflate(40).contains(m)) return;
    _hof.shader = Gradient.radial(m, 38, [withAlpha(farbe, 0.34), withAlpha(farbe, 0.12), withAlpha(farbe, 0)], const [0, 0.45, 1]);
    c.drawCircle(m, 38, _hof);
  }

  /// Kleiner Hof um eine brennende Wandlampe.
  void lampenHof(Canvas c, Rect cull, FensterLicht f) {
    final m = Iso.toScreen(f.x, f.y, 1.08);
    if (!cull.inflate(20).contains(m)) return;
    final farbe = f.farbe ?? const Color(0xFFFFC98A);
    _hof.shader = Gradient.radial(m, 22, [withAlpha(farbe, 0.42), withAlpha(farbe, 0.14), withAlpha(farbe, 0)], const [0, 0.42, 1]);
    c.drawCircle(m, 22, _hof);
  }

  final Paint _hof = Paint()..blendMode = BlendMode.plus;

  /// Staub, der durch die Lichtbahn eines Fensters sinkt.
  void fensterStaub(Canvas c, Rect cull, FensterLicht f, double t, double staerke) {
    final m = Iso.toScreen(f.x, f.y);
    if (!cull.inflate(40).contains(m)) return;
    final id = _kennung(f.x, f.y);
    for (var i = 0; i < 6; i++) {
      final a = _hash(id, i + 80), b = _hash(id, i + 100);
      final dauer = 8 + b * 7;
      final k = (t / dauer + a) % 1.0;
      final tief = 0.4 + b * 1.6, laengs = (a - 0.5) * 0.6 + tief * 0.42 + math.sin(t * 0.3 + i) * 0.06;
      final z = 1.0 - k * 0.9;
      final o = f.sued ? Iso.toScreen(f.x + laengs, f.y + tief, z) : Iso.toScreen(f.x + tief, f.y + laengs, z);
      _punkt.color = withAlpha(const Color(0xFFDCE6FF), math.sin(k * math.pi) * staerke);
      c.drawCircle(o, 0.5 + a * 0.55, _punkt);
    }
  }

  /// Atemwolken der Figuren im Schnee, alle paar Sekunden eine.
  void atem(Canvas c, Rect cull, Atmender f, double t) {
    final o = Iso.toScreen(f.x, f.y);
    if (!cull.contains(o)) return;
    final dauer = 3.1 + f.takt % 5 * 0.22;
    final k = (t / dauer + f.takt % 13 / 13) % 1.0;
    if (k > 0.5) return;
    final s = k * 2;
    final r = Iso.facingToScreen(f.blick);
    final m = o.translate(r.dx * (4 + s * 9), -45 + r.dy * 2 - s * 5);
    final gross = 1.6 + s * 4.6;
    final p = Paint()
      ..shader = Gradient.radial(m, gross, [withAlpha(const Color(0xFFE8EEF8), 0.42 * math.sin(math.min(1, s * 1.6 + 0.15) * math.pi)), const Color(0x00E8EEF8)]);
    c.drawCircle(m, gross, p);
  }

  /// Dampf kringelt sich aus der Tülle einer Teekanne bei ([x], [y], [z]).
  void dampf(Canvas c, Rect cull, double x, double y, double z, double t) {
    final m = Iso.toScreen(x, y, z);
    if (!cull.contains(m)) return;
    final id = _kennung(x, y);
    for (var i = 0; i < 4; i++) {
      final k = (t / 3.4 + _hash(id, 3) + i / 4) % 1.0;
      final o = m + Offset(math.sin(k * 5.5 + t * 0.5 + id % 7) * (0.8 + k * 2.6), -k * 15);
      final gross = 1.3 + k * 3.2;
      final p = Paint()
        ..shader = Gradient.radial(o, gross, [withAlpha(const Color(0xFFF2EDE4), 0.34 * math.sin(math.min(1, k * 1.25 + 0.05) * math.pi)), const Color(0x00F2EDE4)]);
      c.drawCircle(o, gross, p);
    }
  }

  /// Was an Möbeln dampft, summt oder funkelt: Stelle auf der Kachel (u quer, v nach vorn, z hoch).
  static const _rege = <String, ({Regsam art, double u, double v, double z})>{
    'party_teekocher': (art: Regsam.dampf, u: 0.5, v: 0.45, z: 1.08),
    'party_kaffee': (art: Regsam.dampf, u: 0.5, v: 0.72, z: 0.7),
    'party_herd': (art: Regsam.dampf, u: 0.7, v: 0.48, z: 0.96),
    'punschkessel': (art: Regsam.dampf, u: 0.48, v: 0.48, z: 0.82),
    'ofen': (art: Regsam.dampf, u: 0.74, v: 0.56, z: 1.0),
    'bienenkasten': (art: Regsam.bienen, u: 0.5, v: 0.95, z: 0.42),
    'christbaum': (art: Regsam.kerzen, u: 0.5, v: 0.5, z: 0.28),
  };

  /// `null`, wenn sich an [p] in der Luft nichts regt. Im Schnee fliegt keine Biene.
  static ({Regsam art, double x, double y, double z})? rege(PropDef p, {required bool east, bool schnee = false}) {
    final r = _rege[p.gestalt ?? p.type];
    if (r == null || schnee && r.art == Regsam.bienen) return null;
    return (art: r.art, x: p.x + (east ? r.v : r.u), y: p.y + (east ? 1 - r.u : r.v), z: r.z);
  }

  /// Bienen vor dem Flugloch: Schleifen in der Luft, jede in ihrem eigenen Takt.
  void bienen(Canvas c, Rect cull, double x, double y, double z, double t) {
    final m = Iso.toScreen(x, y, z);
    if (!cull.inflate(20).contains(m)) return;
    final id = _kennung(x, y);
    for (var i = 0; i < 5; i++) {
      final a = _hash(id, i * 5 + 1), b = _hash(id, i * 5 + 2), w = t * (1.1 + a * 0.9) + b * 6.28;
      final weit = 9 + a * 15;
      final o = m + Offset(math.cos(w) * weit + math.sin(w * 3.1 + i) * 3, math.sin(w * 2) * (5 + b * 6) - b * 12 + math.sin(t * 11 + i) * 0.7);
      final schlag = math.sin(t * 60 + i) > 0 ? 1.5 : 0.8;
      c
        ..drawOval(Rect.fromCenter(center: o.translate(-0.2, -1.2), width: 2.2, height: schlag), Paint()..color = const Color(0x99EAF4F8))
        ..drawOval(Rect.fromCenter(center: o, width: 2.8, height: 1.8), Paint()..color = const Color(0xFFE8B030))
        ..drawCircle(o.translate(math.sin(w) > 0 ? -1 : 1, 0), 0.75, Paint()..color = const Color(0xFF241A12));
    }
  }

  /// Die Kerzen am Baum flackern nicht alle zugleich, und hier und da blitzt eine Kugel auf.
  void kerzen(Canvas c, Rect cull, double x, double y, double z, double t) {
    final m = Iso.toScreen(x, y, z);
    if (!cull.inflate(60).contains(m)) return;
    for (var i = 0; i < 9; i++) {
      final hoch = (i + 0.5) / 9, breit = 24.0 * (1 - hoch) + 4;
      final o = m.translate((_hash(i, 3) * 2 - 1) * breit, -hoch * 60 - 2);
      final an = math.sin(t * (1.3 + _hash(i, 7) * 1.4) + i * 2.1);
      if (an < 0.35) continue;
      final k = (an - 0.35) / 0.65, r = 1.2 + k * 2.6;
      _punkt.color = withAlpha(i.isEven ? const Color(0xFFFFD98A) : const Color(0xFFFFF3D8), k * 0.8);
      c
        ..drawPath(Path()..moveTo(o.dx - r, o.dy)..lineTo(o.dx, o.dy - 0.5)..lineTo(o.dx + r, o.dy)..lineTo(o.dx, o.dy + 0.5)..close(), _punkt)
        ..drawPath(Path()..moveTo(o.dx, o.dy - r)..lineTo(o.dx - 0.5, o.dy)..lineTo(o.dx, o.dy + r)..lineTo(o.dx + 0.5, o.dy)..close(), _punkt);
    }
  }

  /// Bodennebel zieht langsam über das Gelände. Der Aufrufer schneidet auf die
  /// Fläche im Freien zu; [welt] ist die Karte, weiter draußen läuft er aus.
  void bodennebel(Canvas c, Rect cull, Rect welt, double t, double staerke) {
    final bild = _schwadenBild();
    if (bild == null) return;
    const bx = 250.0, by = 96.0;
    final quelle = Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble());
    final p = Paint()..filterQuality = FilterQuality.low;
    final zug = t * 7;
    final j0 = ((cull.top - 60) / by).floor(), j1 = ((cull.bottom + 60) / by).ceil();
    for (var j = j0; j <= j1; j++) {
      final zeile = zug * (0.7 + _hash(j, 3) * 0.6);
      final i0 = ((cull.left - 180 - zeile) / bx).floor(), i1 = ((cull.right + 180 - zeile) / bx).ceil();
      for (var i = i0; i <= i1; i++) {
        final a = _hash(i, j * 5 + 1), b = _hash(i, j * 5 + 2);
        if (a < 0.3) continue;
        final m = Offset(i * bx + zeile + b * 110, j * by + a * 50);
        final dx = math.max(0.0, math.max(welt.left - m.dx, m.dx - welt.right));
        final dy = math.max(0.0, math.max(welt.top - m.dy, m.dy - welt.bottom));
        final rand = 1 - (math.max(dx, dy * 1.6) / 260).clamp(0.0, 1.0);
        final k = staerke * rand * (0.55 + 0.45 * math.sin(t * 0.17 + a * 20));
        if (k < 0.01) continue;
        p.color = Color.fromRGBO(0, 0, 0, k);
        c.drawImageRect(bild, quelle, Rect.fromCenter(center: m, width: 300 + b * 160, height: 84 + a * 46), p);
      }
    }
  }

  /// Eine weiche Nebelschwade, einmal gerastert.
  Image? _schwadenBild() {
    if (_schwade != null || _schwadeFehlt) return _schwade;
    const w = 128.0, h = 64.0;
    final rec = PictureRecorder();
    final c = Canvas(rec);
    final farbe = mix(pal.fog, const Color(0xFFAEBBD0), 0.62);
    for (final (x, y, r, a) in const [(0.5, 0.52, 0.48, 0.5), (0.3, 0.56, 0.28, 0.45), (0.7, 0.46, 0.29, 0.45), (0.48, 0.4, 0.22, 0.3)]) {
      c.save();
      c.translate(x * w, y * h);
      c.scale(1, 0.5);
      c.drawCircle(Offset.zero, r * w, Paint()..shader = Gradient.radial(Offset.zero, r * w, [withAlpha(farbe, a), withAlpha(farbe, a * 0.45), withAlpha(farbe, 0)], const [0, 0.5, 1]));
      c.restore();
    }
    final bild = rec.endRecording();
    try {
      _schwade = bild.toImageSync(w.toInt(), h.toInt());
    } catch (_) {
      _schwadeFehlt = true;
    }
    bild.dispose();
    return _schwade;
  }

  void dispose() {
    _schwade?.dispose();
    _schwade = null;
  }
}
