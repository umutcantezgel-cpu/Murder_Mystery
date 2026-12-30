import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../app/theme.dart';
import '../../game/scene/figur_rig.dart';
import '../../game/scene/figure_painter.dart' show FigureLook, aussehenAus;
import '../../game/scene/palette.dart' show luminance, mix, shade;
import '../../stil/ruhiger_takt.dart';
import '../../stil/schonung.dart';
import '../pfade.dart';

part 'portrait_fein.dart';
part 'portrait_haar.dart';
part 'portrait_kleidung.dart';
part 'portrait_kopf.dart';
part 'portrait_leben.dart';
part 'portrait_miene.dart';
part 'portrait_standfoto.dart';
part 'portrait_zier.dart';
part 'portrait_rokoko.dart';

/// Code-gezeichnete Büste einer Figur (Verdächtige, Detektive).
class Portrait extends StatelessWidget {
  const Portrait({
    super.key,
    required this.look,
    this.size = 96,
    this.background = true,
    this.accent = Noir.brass,
    this.dead = false,
    this.circle = false,
    this.stimmung = PortraitStimmung.ruhig,
  });

  final LookDef look;
  final double size;
  final bool background;
  final Color accent;
  final bool dead;
  final bool circle;
  final PortraitStimmung stimmung;

  @override
  Widget build(BuildContext context) {
    final maler = PortraitPainter(look: look, background: background, accent: accent, stimmung: stimmung);
    Widget p = CustomPaint(
      size: Size.square(size),
      painter: Schonung.an ? _Fotomaler(maler, MediaQuery.devicePixelRatioOf(context)) : maler,
    );
    if (dead) {
      p = ColorFiltered(
        colorFilter: const ColorFilter.matrix(_grey),
        child: Opacity(opacity: 0.6, child: p),
      );
    }
    if (circle) p = ClipOval(child: p);
    // Große Bilder bestehen aus Tausenden Haaren: nur zeichnen, wenn nötig. Im Browser liegt ohnehin ein fertiges Foto
    // bereit, und in einem `AlsBild` bliebe mit eigener Malebene das alte Gesicht stehen.
    if (size >= 240 && !Schonung.an) p = RepaintBoundary(child: p);
    return SizedBox.square(dimension: size, child: p);
  }
}

const _grey = <double>[
  0.33, 0.33, 0.33, 0, 0, //
  0.33, 0.33, 0.33, 0, 0, //
  0.33, 0.33, 0.33, 0, 0, //
  0, 0, 0, 1, 0,
];

/// Mini-Avatar eines Detektivs (Mantelfarbe + Hut).
class DetectiveAvatar extends StatelessWidget {
  const DetectiveAvatar({
    super.key,
    required this.coat,
    required this.hat,
    this.size = 40,
    this.ring,
    this.ghost = false,
  });

  final int coat;
  final String hat;
  final double size;
  final Color? ring;
  final bool ghost;

  @override
  Widget build(BuildContext context) {
    final c = detectiveCoats[coat.clamp(0, detectiveCoats.length - 1)];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Noir.night3,
        border: Border.all(color: ring ?? hexColor(c).withValues(alpha: 0.8), width: size > 36 ? 2 : 1.5),
      ),
      child: ClipOval(
        child: Opacity(
          opacity: ghost ? 0.45 : 1,
          child: Portrait(
            look: LookDef(coat: c, hat: hat, hair: '#3b2a20'),
            size: size,
            background: false,
          ),
        ),
      ),
    );
  }
}

/// Bildnis einer Figur wie ein Atelierfoto: dieselben Merkmale wie die Figur
/// auf der Karte (Frisur, Brille, Bart, Schal, Augenfarbe aus [FigurAussehen],
/// Kleidung aus [Gewand]), Führungslicht von links oben, Kantenlicht rechts.
/// Der Kopf ist leicht gedreht. Hängt nur vom Aussehen ab (gleich für alle
/// Rollen).
///
/// Gezeichnet wird in Hundertsteln der Bildbreite, nur mit Verläufen und ohne
/// Weichzeichner: billig genug für Listen und für den Druck im Browser.
class PortraitPainter extends CustomPainter {
  PortraitPainter({
    required this.look,
    this.background = true,
    this.accent = Noir.brass,
    this.stimmung = PortraitStimmung.ruhig,
    this.miene,
    this.lid = 0,
    this.mund = 0,
    this.kante,
    this.fein,
  });

  final LookDef look;
  final bool background;
  final Color accent;
  final PortraitStimmung stimmung;

  /// Eine gemischte Miene, geht vor [stimmung].
  final Miene? miene;

  /// 0 offen, 1 geschlossen (Blinzeln).
  final double lid;

  /// 0 zu, 1 weit offen (Sprechen).
  final double mund;

  /// Farbiges Licht von hinten rechts.
  final Color? kante;

  /// Haare, Stoff und Filmlicht im Einzelnen; sonst ab 240 Pixeln von selbst.
  final bool? fein;

  late final Miene _m = switch (miene ?? Miene.fuer(stimmung)) {
    final m when mund > m.offen => m.mit(offen: mund.clamp(0, 1)),
    final m => m,
  };
  double get _zu => math.max(lid, _m.zu).clamp(0.0, 1.0);

  /// Große Bilder bekommen feine Strähnen, Stoff und Schatten.
  bool _fein = false;

  static final Map<int, FigurAussehen> _cache = {};

  static const _tinte = Color(0xFF14101A);
  static const _weiss = Color(0xFFFFFFFF);
  static const _schwarz = Color(0xFF000000);

  FigurAussehen get _a {
    final l = FigureLook.fromLook(look);
    return _cache[Object.hash(l.coat, l.skin, l.hair, l.hatColor, l.hat, l.build, l.dress, l.weiblich, l.kleidung, l.merkmal)] ??= aussehenAus(l);
  }

  /// Wo das vordere Auge sitzt, in Hundertsteln der Bildbreite: für alles, was man jemandem aufsetzt.
  static Offset augeVon(LookDef look) {
    final m = _Masse.fuer(PortraitPainter(look: look)._a);
    return Offset(m.mitte - m.dreh * m.abstand, m.augenY);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (a, m) = _bereit(size);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (background) _hintergrund(canvas, size);
    canvas.scale(size.width / 100);
    if (_fein || kante != null) {
      _imLicht(canvas, size, (c) => _bueste(c, a, m, size));
    } else {
      _bueste(canvas, a, m, size);
    }
    canvas.restore();
  }

  (FigurAussehen, _Masse) _bereit(Size size) {
    final a = _a;
    _fein = fein ?? size.width >= 240;
    final m = _Masse.fuer(a)
      ..fall = _m.offen * 1.7
      ..arme = _fein ? 7 : 0;
    if (_fein && !background) {
      // Ohne Rahmen darf nichts am Bildrand enden: Die Arme passen in die Breite.
      final platz = 50 / _lage(a, size).$2 - 3.4;
      m.schulter = math.min(m.schulter, platz);
      m.arme = ((platz - m.schulter) / 0.6).clamp(0.0, 7.0);
    }
    return (a, m);
  }

  /// Wohin die Mitte der Büste rückt und wie groß sie wird, in Hundertsteln der Bildbreite.
  (double, double) _lage(FigurAussehen a, Size size) {
    // Statur im Bild: Kleine stehen tiefer, Große höher; Hüte brauchen Luft.
    final (faktor, tiefer) = switch (a.statur) { 'small' => (0.95, 4.0), 'child' => (0.94, 8.0), 'tall' => (1.05, -0.5), 'broad' => (1.06, 0.0), _ => (1.06, 0.0) };
    final (hf, ht) = switch (a.hut) { 'top' => (0.9, 6.5), 'fedora' || 'bowler' || 'strohhut' || 'tropenhut' => (0.95, 3.0), 'bun' => (0.98, 1.5), 'dreispitz' || 'pesthut' => (0.94, 4.0), _ when a.frisur == Frisur.peruecke => a.weiblich ? (0.78, 13.5) : (0.96, 3.0), _ => (1.0, 0.0) };
    // Je kleiner das Bild, desto näher rückt die Kamera ans Gesicht: Sonst ist es kaum zu erkennen.
    final klein = _fein ? 0.0 : ((128 - size.width) / 64).clamp(0.0, 1.0) * (hf < 1 ? 0.6 : 1);
    // Große Bilder rücken so nah, dass die Schultern den Rand erreichen.
    final gross = _fein ? ((size.width - 240) / 240).clamp(0.0, 1.0) : 0.0;
    final nah = 1 + 0.3 * klein + (a.hut == 'top' ? 0.0 : (hf < 1 ? 0.07 : 0.13)) * gross;
    return (48 + tiefer + ht + 8 * klein + (a.hut == 'top' ? 0 : 1.5) * gross, faktor * hf * nah);
  }

  /// Wie hoch im Bild von [breite] Pixeln die Augen sitzen, als Anteil der Breite: Daran lassen sich
  /// Köpfe ausrichten.
  double augenhoehe(double breite) {
    final (a, m) = _bereit(Size.square(breite));
    final (y, mass) = _lage(a, Size.square(breite));
    return (y + (m.augenY - 50) * mass) / 100;
  }

  /// Nur der Rumpf oder nur der Kopf, damit sich beides gegeneinander bewegen lässt. Ist [size] höher als breit, reicht das
  /// Bild bis zur Brust.
  void maleTeil(Canvas canvas, Size size, {required bool kopf}) {
    final (a, m) = _bereit(size);
    canvas
      ..save()
      ..scale(size.width / 100);
    _imLicht(canvas, size, (c) => _bueste(c, a, m, size, kopf ? const {_Teil.kopf, _Teil.vorn} : const {_Teil.hinten}), mitKante: false);
    canvas.restore();
  }

  /// Wo die Teile der Büste liegen, in Hundertsteln der Büste (Kopfmitte bei 50, 41), und wie sie im Bild von [breite] sitzt:
  /// Ein Punkt `p` der Büste kommt nach `(50 + (p.dx - 50) * mass, hoch + (p.dy - 50) * mass)` Hundertstel der Bildbreite.
  /// `dreh` ist die Blickrichtung (1 nach rechts), das andere Ohr ist zu sehen.
  ({double hoch, double mass, double dreh, double kopf, double schulter, double schulterY, double auge, double mund, double kinn, double oben}) masse(double breite) {
    final (a, m) = _bereit(Size.square(breite));
    final (y, mass) = _lage(a, Size.square(breite));
    return (hoch: y, mass: mass, dreh: m.dreh, kopf: m.b, schulter: m.schulter, schulterY: m.schulterY, auge: m.augenY, mund: m.mundY, kinn: m.kinn, oben: m.oben);
  }

  /// Farbe der Ärmel: Unter Weste und Schürze ist es das Hemd.
  Color get aermel => _a.gewand.aermelUnten ? _a.gewand.unter : _a.gewand.farbe;

  /// Die Figur ohne Hintergrund, in Hundertsteln der Bildbreite.
  void _bueste(Canvas canvas, FigurAussehen a, _Masse m, Size size, [Set<_Teil> teile = const {..._Teil.values}]) {
    final (y, mass) = _lage(a, size);
    canvas.translate(50, y);
    canvas.scale(mass);
    canvas.translate(-50, -50);
    if (teile.contains(_Teil.hinten)) {
      _haarHinten(canvas, a, m);
      _zierHinten(canvas, a, m);
      _kleidung(canvas, a, m);
      _zierBrust(canvas, a, m);
    }
    if (teile.contains(_Teil.kopf)) _kopf(canvas, a, m);
    if (teile.contains(_Teil.vorn)) {
      _haarVorn(canvas, a, m);
      _kopfbedeckung(canvas, a, m);
      if (a.brille) _brille(canvas, a, m);
      _zierKopf(canvas, a, m);
    }
  }

  void _hintergrund(Canvas c, Size size) {
    final r = Offset.zero & size;
    final w = size.width, h = size.height;
    c.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          radius: 1.05,
          colors: [Color.lerp(accent, Noir.night3, 0.7)!, Color.lerp(accent, Noir.night2, 0.93)!, const Color(0xFF07080E)],
          stops: const [0, 0.55, 1],
        ).createShader(r),
    );
    // Lichtbahn einer Jalousie auf der Rückwand, sehr zurückhaltend.
    c.save();
    c.translate(w * 0.5, h * 0.42);
    c.rotate(-0.24);
    for (var i = -3; i <= 3; i++) {
      final s = Rect.fromLTWH(-w * 0.8, i * h * 0.13, w * 1.6, h * 0.055);
      c.drawRect(
        s,
        Paint()
          ..shader = ui.Gradient.linear(s.centerLeft, s.centerRight, [
            _weiss.withValues(alpha: 0),
            _weiss.withValues(alpha: 0.04),
            _weiss.withValues(alpha: 0),
          ], const [0, 0.4, 0.85]),
      );
    }
    c.restore();
    c.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.1),
          radius: 0.95,
          colors: [_schwarz.withValues(alpha: 0), _schwarz.withValues(alpha: 0), _schwarz.withValues(alpha: 0.5)],
          stops: const [0, 0.62, 1],
        ).createShader(r),
    );
  }

  @override
  bool shouldRepaint(covariant PortraitPainter old) =>
      old.look.coat != look.coat ||
      old.look.hat != look.hat ||
      old.look.hair != look.hair ||
      old.look.skin != look.skin ||
      old.look.build != look.build ||
      old.look.dress != look.dress ||
      old.look.headColor != look.headColor ||
      old.look.gender != look.gender ||
      old.look.clothing != look.clothing ||
      old.look.feature != look.feature ||
      old.background != background ||
      old._m != _m ||
      old.lid != lid ||
      old.kante != kante ||
      old.fein != fein ||
      old.accent != accent;
}

/// Ebenen der Büste. Lebendige Bilder zeichnen nur den Kopf jedes Mal neu.
enum _Teil { hinten, kopf, vorn }

/// Trägt die Figur eine Krawatte? Nur zum Anzug, nie zur Fliege, und jede
/// vierte trägt den Kragen offen.
bool traegtKrawatte(FigurAussehen a) =>
    !a.weiblich && !a.kleid && !a.gewand.fliege && a.variante % 4 != 1 && a.gewand.unterteil == Unterteil.hemd && a.gewand.schnitt == Schnitt.anzug;

/// Stift für Linien mit runden Enden.
Paint _stift(Color f, double w) => Paint()
  ..color = f
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Weicher Fleck: nach außen auslaufende Ellipse (Schatten, Röte, Glanz).
void _fleck(Canvas c, Offset m, double rx, double ry, Color f, double alpha) {
  c.save();
  c.translate(m.dx, m.dy);
  c.scale(1, ry / rx);
  c.drawCircle(
    Offset.zero,
    rx,
    Paint()
      ..shader = ui.Gradient.radial(Offset.zero, rx, [
        f.withValues(alpha: alpha),
        f.withValues(alpha: alpha * 0.55),
        f.withValues(alpha: 0),
      ], const [0, 0.5, 1]),
  );
  c.restore();
}

/// Falte im Stoff: läuft an beiden Enden spitz aus, die Mitte ist [breite] dick.
void _falte(Canvas c, Offset a, Offset b, Offset e, double breite, Color f) {
  final n = e - a;
  final l = n.distance;
  if (l < 0.01) return;
  final q = Offset(-n.dy / l, n.dx / l) * breite;
  c.drawPath(
    Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(b.dx + q.dx, b.dy + q.dy, e.dx, e.dy)
      ..quadraticBezierTo(b.dx - q.dx, b.dy - q.dy, a.dx, a.dy)
      ..close(),
    Paint()..color = f,
  );
}

/// Punkt auf der quadratischen Kurve a–b–c.
Offset _aufKurve(Offset a, Offset b, Offset c, double t) => a * ((1 - t) * (1 - t)) + b * (2 * t * (1 - t)) + c * (t * t);

/// Maße der Büste (Einheiten: Hundertstel der Bildbreite) und kleine
/// Eigenheiten des Gesichts, fest aus dem Aussehen abgeleitet.
class _Masse {
  _Masse({
    required this.b,
    required this.kiefer,
    required this.kinnBreite,
    required this.hals,
    required this.schulter,
    required this.dreh,
    required this.nase,
    required this.auge,
    required this.mund,
    required this.braue,
    required this.falten,
    this.kind = false,
  });

  factory _Masse.fuer(FigurAussehen a) {
    final v = a.variante;
    double zug(int bit, int n) => ((v >> bit) % n) / (n - 1) * 2 - 1;
    if (a.kind) {
      return _Masse(
        b: 15.2,
        kiefer: 14.2 + zug(2, 5) * 0.3,
        kinnBreite: 4.9 + zug(4, 4) * 0.3,
        hals: 4.9,
        schulter: 23,
        dreh: v.isEven ? 1.0 : -1.0,
        nase: 0.6 + zug(6, 5) * 0.05,
        auge: 1.36 + zug(8, 4) * 0.05,
        mund: 0.8 + zug(10, 5) * 0.06,
        braue: zug(12, 5),
        falten: false,
        kind: true,
      );
    }
    final w = a.weiblich || a.kleid;
    final breit = switch (a.statur) { 'slim' => -1.0, 'broad' => 1.4, 'small' => 0.2, _ => 0.0 };
    final b = (w ? 13.7 : 14.4) + breit * 0.75;
    return _Masse(
      b: b,
      kiefer: b * (w ? 0.735 : 0.835) + zug(2, 5) * 0.45,
      kinnBreite: (w ? 3.5 : 5.0) + breit * 0.5 + zug(4, 4) * 0.5,
      hals: (w ? 6.6 : 9.0) + breit * (w ? 0.5 : 0.9),
      schulter: (w ? 32.0 : 38.0) + breit * (w ? 2.6 : 3.8),
      dreh: v.isEven ? 1.0 : -1.0,
      nase: (w ? 0.86 : 1.06) + zug(6, 5) * 0.12,
      auge: (w ? 1.1 : 0.98) + zug(8, 4) * 0.06,
      mund: (w ? 0.96 : 1.04) + zug(10, 5) * 0.09,
      braue: zug(12, 5),
      falten: a.grau,
    );
  }

  /// Halbe Kopfbreite, Kiefer, Kinn, halbe Halsbreite, halbe Schulterbreite.
  final double b, kiefer, kinnBreite, hals;
  double schulter;

  /// Blickrichtung: +1 nach rechts im Bild, −1 nach links.
  final double dreh;
  final double nase, auge, mund, braue;
  final bool falten, kind;

  double get oben => 20;
  double get kinn => kind ? 60 : 62;

  /// So weit sinkt der Unterkiefer beim Sprechen.
  double fall = 0;
  double get kiefernrand => kinn + fall;
  double get augenY => kind ? 45 : 41.6;
  double get nasenY => kind ? 50.9 : 50.6;
  double get mundY => kind ? 54.7 : 55.0;

  /// Große Bilder zeigen die Oberarme bis zum Rand.
  double arme = 0;
  double get schulterY => kind ? 75 : 78;

  /// Mitte des Gesichts (Nase, Mund), leicht zur Blickrichtung verschoben.
  double get mitte => 50 + dreh * 1.5;
  double get abstand => b * 0.445;

  /// Umriss des Gesichts ohne Ohren.
  Path get gesicht {
    final o = oben, k = kiefernrand, v = dreh * 0.9;
    return Path()
      ..moveTo(50, o)
      ..cubicTo(50 + b * 0.62, o, 50 + b, o + 7, 50 + b, o + 18)
      ..cubicTo(50 + b, o + 25, 50 + b * 0.97 + v * 0.3, k - 13.5, 50 + kiefer + v * 0.6, k - 8)
      ..cubicTo(50 + kiefer * 0.86 + v, k - 3.8, 50 + kinnBreite * 1.6 + v, k - 0.9, 50 + kinnBreite * 0.75 + v, k)
      ..quadraticBezierTo(50 + v, k + 0.9, 50 - kinnBreite * 0.75 + v, k)
      ..cubicTo(50 - kinnBreite * 1.6 + v, k - 0.9, 50 - kiefer * 0.86 + v, k - 3.8, 50 - kiefer + v * 0.6, k - 8)
      ..cubicTo(50 - b * 0.97 + v * 0.3, k - 13.5, 50 - b, o + 25, 50 - b, o + 18)
      ..cubicTo(50 - b, o + 7, 50 - b * 0.62, o, 50, o)
      ..close();
  }

  /// Schulterpartie bis unter den Bildrand; [weit] und [hoch] tragen auf.
  Path rumpf({double weit = 0, double hoch = 0}) {
    final s = schulter + weit, y = schulterY - hoch, h = hals + math.min(weit, 1.5);
    return Path()
      ..moveTo(50 - s - 4 - arme, 118)
      ..cubicTo(50 - s - 3.4 - arme * 0.8, 102, 50 - s - 2 - arme * 0.3, y + 8.5, 50 - s + 5.5, y + 3.6)
      ..cubicTo(50 - s * 0.62, y - 0.4, 50 - h - 5.5, y - 2.4, 50 - h - 0.4, y - 8.5)
      ..lineTo(50 + h + 0.4, y - 8.5)
      ..cubicTo(50 + h + 5.5, y - 2.4, 50 + s * 0.62, y - 0.4, 50 + s - 5.5, y + 3.6)
      ..cubicTo(50 + s + 2 + arme * 0.3, y + 8.5, 50 + s + 3.4 + arme * 0.8, 102, 50 + s + 4 + arme, 118)
      ..close();
  }
}
