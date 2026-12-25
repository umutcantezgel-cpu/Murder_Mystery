import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb, listEquals, visibleForTesting;

import 'package:mordakte_core/mordakte_core.dart';

import '../iso_math.dart';
import 'palette.dart';

enum LightMode { day, council, night }

/// Eine Lichtquelle auf dem Boden der Szene.
class SceneLight {
  final double x, y;
  final double radius;

  /// Taschenlampe in Blickrichtung (Radiant), sonst `null`.
  final double? cone;
  final double strength;
  final Color farbe;

  /// Steht fest im Raum: Sein Schein wird einmal gerastert (siehe [LightingRenderer]).
  final bool fest;

  const SceneLight(this.x, this.y, this.radius, {this.cone, this.strength = 1, this.farbe = const Color(0xFFFFF0D2), this.fest = false});
}

/// Ein Licht-Prop mit warmem Schein.
class GlowLight {
  final double x, y, z;
  final double radius;
  final Color color;
  final double strength;

  /// Radius ohne Flackern: Die Lichtkarte flackert nur in der Stärke.
  final double grundRadius;

  const GlowLight(this.x, this.y, this.z, this.radius, this.color, this.strength, {double? grundRadius}) : grundRadius = grundRadius ?? radius;
}

/// Was an einer Wand leuchtet: ein Fenster, eine Wandlampe oder ein Stück
/// Lichterkette.
enum WandLicht { fenster, lampe, kette }

/// Fenster oder Lampe an der Innenseite einer Wand: Mitte der Unterkante bei
/// ([x], [y]), Blick nach Süden ([sued]) oder Osten.
class FensterLicht {
  final double x, y;
  final bool sued;

  /// Lampenlicht, das aus dem Haus nach draußen fällt; ohne Angabe scheint
  /// Licht von draußen herein.
  final Color? farbe;

  final WandLicht art;

  const FensterLicht(this.x, this.y, {required this.sued, this.farbe, this.art = WandLicht.fenster});
}

/// Alles Licht eines Ausschnitts, das sich nicht bewegt (siehe [LightingRenderer.renderRuhig]).
typedef FestesLicht = ({List<SceneLight> lights, List<RoomDef> litRooms, List<GlowLight> glows, List<FensterLicht> fenster, Color fensterFarbe});

/// Farbiges Licht: Eine Lichtkarte (eine saveLayer pro Frame) sammelt das
/// Umgebungslicht und alle Lampen in ihren Farben und wird mit der Szene
/// multipliziert. Schatten sind dadurch kühl, Lampenlicht ist warm, und die
/// Farben der Räume bleiben satt statt grau. Lampen leuchten vor allem ihren
/// eigenen Raum aus, durch Türen fällt nur wenig.
///
/// Feste Lampen und Fenster ändern nur ihre Stärke, nie ihre Form. Ihr Schein
/// (mehrere große Verläufe, am Raum beschnitten) wird deshalb einmal klein
/// gerastert und danach je Bild als ein einziges Rechteck gezeichnet.
class LightingRenderer {
  final ScenePalette pal;

  LightingRenderer(this.pal);

  final Map<Object, _Schein?> _scheine = {};

  /// Bildpunkte je Welt-Bildpunkt: Licht ist weich, wenig reicht.
  static const _scheinRes = 0.5;

  /// Die ganze Lichtkarte entsteht je Bild klein und wird weich vergrößert. Im
  /// Browser kostet ein Bild je Bild mehr als die Ebene, dort bleibt sie groß.
  static bool kleineKarte = !kIsWeb;
  static const _karteRes = 0.5;

  /// Die letzte Lichtkarte und wofür sie galt: Steht alles still, flackert das
  /// Licht nur, und dafür reichen zwanzig Bilder in der Sekunde.
  Image? _karte;
  List<Object?> _karteFuer = const [];
  double _karteSeit = 0;
  Rect _karteFeld = Rect.zero;
  static const _karteTakt = 0.05;

  /// Im Browser: alles Licht, das steht, als ein Bild.
  Image? _ruhe;
  Rect _ruheFeld = Rect.zero;
  List<Object?> _ruheFuer = const [];


  /// Wie [render] bei Nacht, für den Browser: Laternen, Fenster und helle Räume liegen als ein
  /// Bild von [feld] (größer als [view]) bereit, je Bild kommt nur das Licht dazu, das sich bewegt ([lights]).
  /// Die Lampen flackern dort nur noch in ihrem Hof ([glows]), nicht im ganzen Raum.
  ///
  /// [festes] liefert neues Festes samt dem Zustand, für den es gilt; `null` heißt unverändert.
  void renderRuhig(
    Canvas c,
    Rect view, {
    required LightMode mode,
    required double darkness,
    required List<SceneLight> lights,
    required List<GlowLight> glows,
    required List<RoomDef> raeume,
    required Rect feld,
    required FestesLicht? Function() festes,
    double flash = 0,
    void Function(Canvas c)? aussen,
  }) {
    final grund = umgebungslicht(mode, darkness);
    if (festes() case final f?) {
      final fuer = [
        mode, darkness, aussen != null, feld, //
        for (final r in f.litRooms) r.id,
        for (final l in f.lights) ...[l.x, l.y, l.radius, l.farbe],
        for (final g in f.glows) ...[g.x, g.y, g.grundRadius, g.color],
        for (final w in f.fenster) ...[w.x, w.y, w.farbe],
      ];
      if (_ruhe == null || !listEquals(fuer, _ruheFuer)) {
        _ruhe?.dispose();
        _ruheFuer = fuer;
        _ruheFeld = feld;
        _ruhe = rastern(
          feld,
          _karteRes,
          (b) => _lichtkarte(b, feld, mode: mode, grund: grund, lights: f.lights, litRooms: f.litRooms, glows: f.glows, raeume: raeume, fenster: f.fenster, fensterFarbe: f.fensterFarbe, aussen: aussen),
        );
      }
    }
    final ruhe = _ruhe;
    final ziel = ruhe == null ? Rect.zero : Rect.fromLTWH(_ruheFeld.left, _ruheFeld.top, ruhe.width / _karteRes, ruhe.height / _karteRes);
    void legeRuhe(BlendMode wie) => c.drawImageRect(
      ruhe!,
      Rect.fromLTWH(0, 0, ruhe.width.toDouble(), ruhe.height.toDouble()),
      ziel,
      Paint()
        ..blendMode = wie
        ..isAntiAlias = false
        ..filterQuality = FilterQuality.low,
    );
    final reicht = ruhe != null && ziel.contains(view.topLeft) && ziel.contains(view.bottomRight);
    // Eine Ebene über den ganzen Schirm kostet ein Drittel des Bildes. Nötig ist sie nur dort, wo sich ein Licht
    // bewegt; ringsum liegt das Feste gleich auf dem Bild.
    var ebene = view;
    if (reicht && flash <= 0.01) {
      ebene = Rect.zero;
      for (final l in lights) {
        final f = reichweite(l).intersect(view);
        if (f.width > 0 && f.height > 0) ebene = ebene.isEmpty ? f : ebene.expandToInclude(f);
      }
      ebene = Rect.fromLTRB(ebene.left.floorToDouble(), ebene.top.floorToDouble(), ebene.right.ceilToDouble(), ebene.bottom.ceilToDouble());
      final ringsum = ebene.isEmpty
          ? [view]
          : [
              Rect.fromLTRB(view.left, view.top, view.right, ebene.top),
              Rect.fromLTRB(view.left, ebene.bottom, view.right, view.bottom),
              Rect.fromLTRB(view.left, ebene.top, ebene.left, ebene.bottom),
              Rect.fromLTRB(ebene.right, ebene.top, view.right, ebene.bottom),
            ];
      for (final f in ringsum) {
        if (f.width <= 0 || f.height <= 0) continue;
        c
          ..save()
          ..clipRect(f, doAntiAlias: false);
        legeRuhe(_mal);
        c.restore();
      }
    }
    if (ebene.isEmpty) return _glows(c, glows, mode == LightMode.night ? 1.0 : 0.7);
    c
      ..save()
      ..clipRect(ebene, doAntiAlias: false)
      ..saveLayer(ebene, Paint()..blendMode = _mal);
    if (!reicht) c.drawRect(view, Paint()..color = ruhe == null || aussen == null ? grund : const Color(0xFFFFFFFF));
    if (ruhe != null) legeRuhe(BlendMode.src);
    if (flash > 0.01) {
      c.drawRect(
        view,
        Paint()
          ..blendMode = BlendMode.plus
          ..color = withAlpha(const Color(0xFFE6EEFF), flash * 0.75),
      );
    }
    final p = Paint()..blendMode = BlendMode.plus;
    for (final l in lights) {
      if (l.cone != null) _kegel(c, l, p);
      _schein(c, l.x, l.y, 0.7, l.radius, l.farbe, 0.92 * l.strength, _raumVon(raeume, l.x, l.y), p);
    }
    c
      ..restore()
      ..restore();
    _glows(c, glows, mode == LightMode.night ? 1.0 : 0.7);
  }

  /// Das Bild mal dem Licht. Beides deckt, da ist `multiply` dasselbe, müsste das Bild darunter aber erst kopieren.
  static const _mal = BlendMode.modulate;

  /// So weit reicht der Schein von [l] auf dem Bildschirm, mit [_kegel] und [_schein].
  @visibleForTesting
  static Rect reichweite(SceneLight l) {
    final o = Iso.toScreen(l.x, l.y), weit = l.radius * Iso.halfW * math.sqrt2;
    var f = Rect.fromCenter(center: o, width: weit * 2, height: weit).expandToInclude(Rect.fromCircle(center: Iso.toScreen(l.x, l.y, 0.95), radius: l.radius * 30));
    if (l.cone case final richtung?) {
      for (var i = -6; i <= 6; i++) {
        final w = richtung + i * 0.1, len = l.radius * 1.8;
        f = f.expandToInclude(Rect.fromCircle(center: Iso.toScreen(l.x + math.cos(w) * len, l.y + math.sin(w) * len), radius: 1));
      }
    }
    return f;
  }

  void dispose() {
    _ruhe?.dispose();
    _ruhe = null;
    _karte?.dispose();
    _karte = null;
    for (final s in _scheine.values) {
      s?.bild.dispose();
    }
    _scheine.clear();
  }

  /// Der gerasterte Schein zu [schluessel]; `null`, wenn Rastern nicht geht.
  _Schein? _gerastert(Object schluessel, Rect ziel, void Function(Canvas c) malen) {
    if (_scheine.containsKey(schluessel)) return _scheine[schluessel];
    if (_scheine.length > 240) dispose();
    final bild = rastern(ziel, _scheinRes, malen);
    return _scheine[schluessel] = bild == null ? null : _Schein(bild, ziel);
  }

  static void _legen(Canvas c, _Schein s, double staerke, [Offset versatz = Offset.zero]) {
    final b = s.bild;
    c.drawImageRect(
      b,
      Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
      Rect.fromLTWH(s.ziel.left + versatz.dx, s.ziel.top + versatz.dy, b.width / _scheinRes, b.height / _scheinRes),
      Paint()
        ..blendMode = BlendMode.plus
        ..filterQuality = FilterQuality.low
        ..color = Color.fromRGBO(0, 0, 0, staerke.clamp(0.0, 1.0)),
    );
  }

  static const _black = Color(0xFF000000);

  /// Umgebungslicht der Lichtkarte für [dunkel] (0 hell … 1 finster).
  Color umgebungslicht(LightMode mode, double dunkel) {
    final rest = (1 - dunkel).clamp(0.0, 1.0);
    final ton = mode == LightMode.night ? mix(const Color(0xFF8FA4E0), pal.wallTop, 0.16) : mix(const Color(0xFFFFD9A8), pal.light, 0.4);
    // Auf gleiche Helligkeit normiert: dunkle Paletten werden nicht finsterer.
    final k = (mode == LightMode.night ? 0.72 : 0.9) * (0.17 + 0.83 * rest) / math.max(0.05, luminance(ton));
    return Color.from(alpha: 1, red: (ton.r * k).clamp(0.0, 1.0), green: (ton.g * k).clamp(0.0, 1.0), blue: (ton.b * k).clamp(0.0, 1.0));
  }

  /// Was am Tag steht: der Schleier über allem und die Bahnen der Fenster.
  void tageslicht(Canvas c, Rect view, {required double schleier, required List<FensterLicht> fenster, required Color fensterFarbe}) {
    if (schleier > 0.005) c.drawRect(view, Paint()..color = withAlpha(mix(pal.fog, const Color(0xFF0A1020), 0.3), schleier));
    _fensterBahnen(c, fenster, fensterFarbe, 0.2);
  }

  void render(
    Canvas c,
    Rect view, {
    required LightMode mode,
    required double darkness,
    required List<SceneLight> lights,
    required List<RoomDef> litRooms,
    required List<GlowLight> glows,
    double flash = 0,
    double dayTint = 0.1,
    List<RoomDef> raeume = const [],
    List<FensterLicht> fenster = const [],
    Color fensterFarbe = const Color(0xFF9DB8F2),
    double zeit = 0,
    void Function(Canvas c)? aussen,
  }) {
    if (mode == LightMode.day) {
      tageslicht(c, view, schleier: dayTint, fenster: fenster, fensterFarbe: fensterFarbe);
      _glows(c, glows, 0.35);
      return;
    }
    void licht(Canvas c, Rect feld) => _lichtkarte(
      c,
      feld,
      mode: mode,
      grund: mix(umgebungslicht(mode, darkness), const Color(0xFFE6EEFF), flash * 0.75),
      lights: lights,
      litRooms: litRooms,
      glows: glows,
      raeume: raeume,
      fenster: fenster,
      fensterFarbe: fensterFarbe,
      aussen: aussen,
    );
    final karte = kleineKarte ? _aktuelleKarte(view, zeit, [mode, darkness, flash, fensterFarbe, for (final l in lights) ...[l.x, l.y, l.radius, l.cone, l.farbe], for (final r in litRooms) r.id], licht) : null;
    if (karte != null) {
      c.drawImageRect(
        karte,
        Rect.fromLTWH(0, 0, karte.width.toDouble(), karte.height.toDouble()),
        Rect.fromLTWH(_karteFeld.left, _karteFeld.top, karte.width / _karteRes, karte.height / _karteRes),
        Paint()
          ..blendMode = _mal
          ..filterQuality = FilterQuality.low,
      );
    } else {
      c.saveLayer(view, Paint()..blendMode = _mal);
      licht(c, view);
      c.restore();
    }
    _glows(c, glows, mode == LightMode.night ? 1.0 : 0.7);
  }

  Image? _aktuelleKarte(Rect view, double zeit, List<Object?> fuer, void Function(Canvas c, Rect feld) licht) {
    final alter = zeit - _karteSeit;
    var gleich = _karte != null && _karteFeld.contains(view.topLeft) && _karteFeld.contains(view.bottomRight) && alter >= 0 && alter < _karteTakt && fuer.length == _karteFuer.length;
    for (var i = 0; gleich && i < fuer.length; i++) {
      gleich = fuer[i] == _karteFuer[i];
    }
    if (gleich) return _karte;
    _karte?.dispose();
    _karteFuer = fuer;
    _karteSeit = zeit;
    // Größer als der Ausschnitt: Die Kamera schwenkt meist noch ein Stück.
    final feld = _karteFeld = view.inflate(24);
    return _karte = rastern(feld, _karteRes, (c) => licht(c, feld));
  }

  /// Alles Licht des Ausschnitts [view]; das Spielbild wird damit multipliziert.
  /// [aussen] malt zuletzt, etwa Weiß, wo kein Licht rechnen soll.
  void _lichtkarte(
    Canvas c,
    Rect view, {
    required LightMode mode,
    required Color grund,
    required List<SceneLight> lights,
    required List<RoomDef> litRooms,
    required List<GlowLight> glows,
    required List<RoomDef> raeume,
    required List<FensterLicht> fenster,
    required Color fensterFarbe,
    void Function(Canvas c)? aussen,
  }) {
    c.drawRect(view, Paint()..color = grund);
    final p = Paint()..blendMode = BlendMode.plus;
    for (final r in litRooms) {
      _raumHell(c, r, p);
    }
    _fensterBahnen(c, fenster, fensterFarbe, mode == LightMode.night ? 0.5 : 0.2);
    for (final l in lights) {
      final raum = _raumVon(raeume, l.x, l.y);
      if (l.cone != null) {
        _kegel(c, l, p);
      }
      if (l.fest) {
        _festerSchein(c, l.x, l.y, 0.7, l.radius, l.farbe, 0.92, l.strength, raum, p);
      } else {
        _schein(c, l.x, l.y, 0.7, l.radius, l.farbe, 0.92 * l.strength, raum, p);
      }
    }
    for (final g in glows) {
      final r = g.grundRadius * (mode == LightMode.council ? 1.9 : 1.6);
      _festerSchein(c, g.x, g.y, g.z, r, mix(g.color, const Color(0xFFFFDFC0), 0.45), 0.84, g.strength, _raumVon(raeume, g.x, g.y), p);
    }
    aussen?.call(c);
  }

  /// [malen] im Ausschnitt [ziel] als Bild mit [res] Bildpunkten je
  /// Welt-Bildpunkt; `null`, wenn Rastern nicht geht.
  static Image? rastern(Rect ziel, double res, void Function(Canvas c) malen) {
    final rec = PictureRecorder();
    malen(
      Canvas(rec)
        ..scale(res)
        ..translate(-ziel.left, -ziel.top),
    );
    final pic = rec.endRecording();
    try {
      return pic.toImageSync((ziel.width * res).ceil(), (ziel.height * res).ceil());
    } catch (_) {
      return null;
    } finally {
      pic.dispose();
    }
  }

  RoomDef? _raumVon(List<RoomDef> raeume, double x, double y) {
    for (final r in raeume) {
      if (x >= r.x && x < r.x + r.w && y >= r.y && y < r.y + r.h) return r;
    }
    return null;
  }

  /// [_schein] einer festen Lampe aus dem Speicher, [staerke] mit Flackern.
  void _festerSchein(
    Canvas c,
    double x,
    double y,
    double z,
    double radius,
    Color farbe,
    double k,
    double staerke,
    RoomDef? raum,
    Paint p,
  ) {
    final o = Iso.toScreen(x, y), h = Iso.toScreen(x, y, z + 0.25);
    final ziel = Rect.fromCenter(center: o, width: radius * Iso.groundScale * 2, height: radius * Iso.groundScale)
        .expandToInclude(Rect.fromCircle(center: h, radius: radius * 30))
        .inflate(2);
    final s = _gerastert(
      (x, y, z, radius, farbe.toARGB32(), raum?.id),
      ziel,
      (b) => _schein(b, x, y, z, radius, farbe, k, raum, Paint()..blendMode = BlendMode.plus),
    );
    if (s == null) {
      _schein(c, x, y, z, radius, farbe, k * staerke, raum, p);
    } else {
      _legen(c, s, staerke);
    }
  }

  /// Lichtschein einer Lampe: ein Kreis auf dem Boden und ein Schein in Höhe
  /// der Lampe, der Wände und Figuren trifft. Im Innenraum endet er zum
  /// größten Teil an den eigenen Wänden.
  void _schein(Canvas c, double x, double y, double z, double radius, Color farbe, double k, RoomDef? raum, Paint p) {
    final innen = raum != null && !raum.outdoor;
    void malen(double a) {
      final o = Iso.toScreen(x, y);
      c.save();
      c.translate(o.dx, o.dy);
      Iso.applyGround(c);
      p.shader = Gradient.radial(
        Offset.zero,
        radius,
        [withAlpha(farbe, a), withAlpha(farbe, a * 0.72), withAlpha(farbe, a * 0.26), withAlpha(farbe, 0)],
        const [0.0, 0.34, 0.7, 1.0],
      );
      c.drawCircle(Offset.zero, radius, p);
      c.restore();
      final h = Iso.toScreen(x, y, z + 0.25), rh = radius * 30;
      p.shader = Gradient.radial(h, rh, [withAlpha(farbe, a * 0.55), withAlpha(farbe, a * 0.2), withAlpha(farbe, 0)], const [0.0, 0.5, 1.0]);
      c.drawCircle(h, rh, p);
    }

    if (!innen) {
      malen(k * 0.8);
      return;
    }
    malen(k * 0.2);
    for (final (grow, a) in const [(0.3, 0.2), (0.0, 0.6)]) {
      c.save();
      c.clipPath(_roomPath(raum, grow));
      malen(k * a);
      c.restore();
    }
  }

  void _kegel(Canvas c, SceneLight l, Paint p) {
    final o = Iso.toScreen(l.x, l.y);
    c.save();
    c.translate(o.dx, o.dy);
    Iso.applyGround(c);
    final len = l.radius * 1.75;
    // Drei Kegel ineinander: weicher Rand ohne Weichzeichner.
    for (final (halb, a) in const [(0.56, 0.2), (0.46, 0.26), (0.34, 0.32)]) {
      final path = Path()..moveTo(0, 0);
      for (var i = 0; i <= 10; i++) {
        final ang = l.cone! - halb + i * (halb * 2 / 10);
        path.lineTo(math.cos(ang) * len, math.sin(ang) * len);
      }
      path.close();
      p.shader = Gradient.radial(
        Offset.zero,
        len,
        [withAlpha(l.farbe, a * l.strength), withAlpha(l.farbe, a * 0.8 * l.strength), withAlpha(l.farbe, 0)],
        const [0.0, 0.55, 1.0],
      );
      c.drawPath(path, p);
    }
    c.restore();
  }

  /// Platz eines Fensters bei (0, 0) samt Bahn auf dem Boden, für beide Richtungen.
  static final _fensterZiel = Rect.fromCircle(center: Iso.toScreen(0, 0, 1.1), radius: 72)
      .expandToInclude(Rect.fromCenter(center: Iso.toScreen(0, 0.75), width: 126, height: 64))
      .expandToInclude(Rect.fromCenter(center: Iso.toScreen(0.75, 0), width: 126, height: 64))
      .expandToInclude(Rect.fromPoints(Iso.toScreen(-0.4, 2.6), Iso.toScreen(2.6, -0.4)))
      .expandToInclude(Rect.fromPoints(Iso.toScreen(0, 0), Iso.toScreen(2.6, 2.6)));

  /// Licht von draußen: schräge Bahnen mit dem Schatten des Fensterkreuzes.
  void _fensterBahnen(Canvas c, List<FensterLicht> fenster, Color farbe, double k) {
    for (final f in fenster) {
      final licht = f.farbe ?? farbe;
      // Lampenlicht aus dem Haus ist kräftiger als der Mond.
      final staerke = switch (f.art) { WandLicht.lampe => k * 1.8, WandLicht.kette => k * 0.85, _ => f.farbe == null ? k : k * 1.7 };
      // Alle Fenster einer Richtung werfen dasselbe Muster.
      final s = _gerastert(
        (f.sued, f.art, licht.toARGB32(), staerke),
        _fensterZiel,
        (b) => _fensterBahn(b, FensterLicht(0, 0, sued: f.sued, art: f.art), licht, staerke),
      );
      if (s == null) {
        _fensterBahn(c, f, licht, staerke);
      } else {
        _legen(c, s, 1, Iso.toScreen(f.x, f.y));
      }
    }
  }

  void _fensterBahn(Canvas c, FensterLicht f, Color farbe, double k) {
    final p = Paint()..blendMode = BlendMode.plus;
    if (f.art != WandLicht.fenster) {
      // Hof an der Wand, darunter ein weicher Fleck auf dem Boden.
      final lampe = f.art == WandLicht.lampe;
      final m = Iso.toScreen(f.x, f.y, lampe ? 1.06 : 1.34), r = lampe ? 66.0 : 50.0;
      p.shader = Gradient.radial(m, r, [withAlpha(farbe, k), withAlpha(farbe, k * 0.42), withAlpha(farbe, k * 0.1), withAlpha(farbe, 0)], const [0, 0.35, 0.72, 1]);
      c.drawCircle(m, r, p);
      final b = f.sued ? Iso.toScreen(f.x, f.y + 0.75) : Iso.toScreen(f.x + 0.75, f.y), rb = lampe ? 62.0 : 48.0;
      c.save();
      c.translate(b.dx, b.dy);
      c.scale(1, 0.5);
      p.shader = Gradient.radial(Offset.zero, rb, [withAlpha(farbe, k * 0.62), withAlpha(farbe, k * 0.26), withAlpha(farbe, 0)], const [0, 0.5, 1]);
      c.drawCircle(Offset.zero, rb, p);
      c.restore();
      return;
    }
    Offset s(double laengs, double tief) =>
        f.sued ? Iso.toScreen(f.x + laengs + tief * 0.42, f.y + tief) : Iso.toScreen(f.x + tief, f.y + laengs + tief * 0.42);
    p.shader = Gradient.linear(
      s(0, 0.2),
      s(0, 2.5),
      [withAlpha(farbe, k), withAlpha(farbe, k * 0.55), withAlpha(farbe, 0)],
      const [0, 0.5, 1],
    );
    for (final (a, b) in const [(-0.3, -0.03), (0.03, 0.3)]) {
      for (final (t0, t1) in const [(0.35, 0.95), (1.02, 1.62), (1.69, 2.4)]) {
        c.drawPath(Path()..addPolygon([s(a, t0), s(b, t0), s(b, t1), s(a, t1)], true), p);
      }
    }
    // Das Fenster selbst leuchtet leicht in den Raum.
    final m = Iso.toScreen(f.x, f.y, 0.98);
    p.shader = Gradient.radial(
      m,
      54,
      [withAlpha(farbe, k * 0.8), withAlpha(farbe, k * 0.22), withAlpha(farbe, 0)],
      const [0, 0.5, 1],
    );
    c.drawCircle(m, 54, p);
  }

  Path _roomPath(RoomDef r, double grow) {
    final x0 = r.x - 1 - grow, y0 = r.y - 1 - grow;
    final x1 = r.x + r.w + grow, y1 = r.y + r.h + grow;
    final h = 1.6 + grow * 0.5;
    // Die hinteren Mauern samt Ecksteinen, davor der Boden.
    return Path()
      ..addPolygon([
        Iso.toScreen(x0, y1, 0),
        Iso.toScreen(x0, y1 + 1, h),
        Iso.toScreen(x0, y0, h),
        Iso.toScreen(x1 + 1, y0, h),
        Iso.toScreen(x1, y0, 0),
        Iso.toScreen(x1, y1, 0),
      ], true);
  }

  /// Hell erleuchteter Raum: Boden und hintere Wände, weich auslaufend.
  void _raumHell(Canvas c, RoomDef r, Paint p) {
    final farbe = mix(pal.light, const Color(0xFFFFF4E0), 0.45);
    p.shader = null;
    for (final (grow, a) in const [(0.6, 0.08), (0.3, 0.12), (0.0, 0.62)]) {
      p.color = withAlpha(farbe, a);
      c.drawPath(_roomPath(r, grow), p);
    }
    p.color = _black;
  }

  /// Ein Hof für alle Lampen, einmal gemalt.
  static const _hofRadius = 64.0;
  static final Image? _hof = rastern(
    Rect.fromCircle(center: Offset.zero, radius: _hofRadius),
    1,
    (c) => c.drawCircle(
      Offset.zero,
      _hofRadius,
      Paint()
        ..shader = Gradient.radial(
          Offset.zero,
          _hofRadius,
          const [Color(0xFFFFFFFF), Color.fromRGBO(255, 255, 255, 0.15 / 0.42), Color.fromRGBO(255, 255, 255, 0.04 / 0.42), Color(0x00FFFFFF)],
          const [0, 0.22, 0.55, 1],
        ),
    ),
  );

  /// Alle Höfe zusammen sind ein einziger Zeichenbefehl.
  void _glows(Canvas c, List<GlowLight> glows, double k) {
    final hof = _hof;
    if (glows.isEmpty || hof == null) return;
    const ganz = Rect.fromLTWH(0, 0, _hofRadius * 2, _hofRadius * 2);
    c.drawAtlas(
      hof,
      [
        for (final g in glows)
          if (Iso.toScreen(g.x, g.y, g.z) case final o)
            RSTransform.fromComponents(rotation: 0, scale: g.radius * 26 / _hofRadius, anchorX: _hofRadius, anchorY: _hofRadius, translateX: o.dx, translateY: o.dy),
      ],
      [for (final _ in glows) ganz],
      [for (final g in glows) withAlpha(g.color, (0.42 * k * g.strength).clamp(0.0, 1.0))],
      BlendMode.modulate,
      null,
      Paint()
        ..blendMode = BlendMode.plus
        ..filterQuality = FilterQuality.low,
    );
  }
}

class _Schein {
  final Image bild;

  /// Lage in Welt-Bildkoordinaten.
  final Rect ziel;

  _Schein(this.bild, this.ziel);
}
