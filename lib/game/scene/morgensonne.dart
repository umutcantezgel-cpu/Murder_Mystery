import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../../stil/schonung.dart';
import '../../ui/pfade.dart';
import '../iso_math.dart';
import 'lighting.dart' show LightingRenderer;
import 'palette.dart';
import 'schatten.dart';
import 'static_scene.dart';
import 'wall_painter.dart' show kWallTall;

/// Morgen draußen: Die Sonne steht tief links im Bild. Sie wirft lange, kühle
/// Schatten, hellt die nachtdunklen Farben der Karte auf und zeichnet Bahnen
/// in den Dunst.
class Morgensonne {
  Morgensonne(this.scene) : _schatten = _bauen(scene), _innen = _innenFlaeche(scene.map);

  final StaticScene scene;

  /// Zwischen hellen Hauswänden reicht weniger Licht, und bei Nebel, Regen und
  /// Schnee kommt die Sonne in der Stadt gar nicht durch.
  late final bool _stadt = scene.map.bauten.isNotEmpty;
  late final bool _truebe = _stadt && const {'fog', 'rain', 'snow'}.contains(scene.scenario.theme.weather);

  /// Liegt Schnee, ist die Karte schon hell: Dann nimmt [_schneelicht] erst zurück, was die Sonne
  /// danach aufhellt. Die Stadt hat dafür ihr eigenes, trübes Licht.
  late final bool _schnee = !_stadt && scene.scenario.theme.verschneit;

  /// Schattenfläche in Bodenkoordinaten (Kacheln), alles in einem Stück.
  final Path _schatten;
  final Path _innen;

  /// Himmel jenseits der Karte: Morgendunst statt der dunklen Aktenfarbe.
  static const dunstMitte = Color(0xFF93A09B), dunstRand = Color(0xFF55636C);

  static Path _bauen(StaticScene scene) {
    final weg = Path();
    void kasten(Rect f, double hoehe) => weg.addPolygon(schattenHuelle(f, _versatz(hoehe)), true);
    void rund(Offset m, double r, double z, {double laengs = 1.25}) {
      weg.addPath(
        Path()..addOval(Rect.fromCenter(center: Offset.zero, width: r * 2 * laengs, height: r * 2)),
        m + _versatz(z),
        matrix4: _drehung,
      );
    }

    void baum(double x, double y, double g) {
      kasten(Rect.fromCenter(center: Offset(x, y), width: 0.12 * g, height: 0.12 * g), 1.1 * g);
      rund(Offset(x, y), 0.46 * g, 1.15 * g);
      rund(Offset(x, y), 0.36 * g, 1.75 * g);
    }

    for (final d in scene.drawables) {
      final x = d.x.toDouble(), y = d.y.toDouble();
      final p = d.prop;
      if (d.kind == StaticKind.wall) {
        // Abgesenkte Wände werfen, was man von ihnen sieht.
        kasten(Rect.fromLTWH(x, y, 1, 1), d.lowPicture != null || d.height < 1 ? 0.55 : d.height);
      } else if (p != null && (scene.map.roomAt(d.x, d.y)?.outdoor ?? false)) {
        switch (p.type) {
          case 'tree':
            baum(x + 0.5, y + 0.5, 1);
          case 'bush':
            rund(Offset(x + 0.5, y + 0.5), 0.36, 0.3);
          case 'party_laterne':
            kasten(Rect.fromLTWH(x + 0.46, y + 0.46, 0.08, 0.08), 1.9);
            rund(Offset(x + 0.5, y + 0.5), 0.1, 1.8);
          case 'car':
            kasten(Rect.fromLTRB(x - 0.24, y + 0.08, x + 1.24, y + 0.92), 0.8);
          case _ when p.spec.blocks:
            kasten(Rect.fromLTRB(x + 0.06, y + 0.12, x + 0.94, y + 0.88), math.min(d.height, 1.6));
        }
      }
    }
    // Die Bäume der Kulisse sind mit dem Gelände gemalt: Nur wer auf freie
    // Wiese wirft, wirft überhaupt, sonst läge der Schatten auf dem Nachbarn.
    final baeume = scene.kulisse?.baeume ?? const <({double x, double y, double groesse})>[];
    for (final b in baeume) {
      final m = Offset(b.x, b.y), v = _versatz(1.5 * b.groesse);
      final trifft = baeume.any((a) => a != b && [1.0, 0.5].any((k) => (Offset(a.x, a.y) - m - v * k - const Offset(0.5, 0.5)).distance < 1.3));
      if (!trifft) baum(b.x, b.y, b.groesse);
    }
    return weg;
  }

  static Offset _versatz(double hoehe) {
    final w = sonnenWurf(hoehe);
    return Offset(w.dx, w.dy) * w.laenge;
  }

  /// Drehung in die Richtung des Lichts (Laub wirft längliche Schatten).
  static Float64List get _drehung {
    final w = sonnenWurf(1), n = math.sqrt(w.dx * w.dx + w.dy * w.dy), c = w.dx / n, s = w.dy / n;
    return Float64List.fromList([c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  }

  /// Alles außer den Innenräumen, in Bodenkoordinaten.
  static Path _innenFlaeche(MapDef m) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(-60, -60, m.width + 120, m.height + 120));
    for (final r in m.rooms) {
      if (!r.outdoor) p.addRect(Rect.fromLTWH(r.x.toDouble(), r.y.toDouble(), r.w.toDouble(), r.h.toDouble()));
    }
    return p;
  }

  /// Bildpunkte je Welt-Bildpunkt, sodass ein Bild höchstens eine Million Punkte hat.
  static double _res(Rect feld, double hoechstens) => math.min(hoechstens, math.sqrt(1e6 / math.max(1, feld.width * feld.height)));

  static void _legen(Canvas c, (Image, Rect, double) b, BlendMode art) => c.drawImageRect(
    b.$1,
    Rect.fromLTWH(0, 0, b.$1.width.toDouble(), b.$1.height.toDouble()),
    Rect.fromLTWH(b.$2.left, b.$2.top, b.$1.width / b.$3, b.$1.height / b.$3),
    Paint()
      ..blendMode = art
      ..filterQuality = FilterQuality.low
      ..isAntiAlias = false,
  );

  final List<Image> _bilder = [];

  (Image, Rect, double)? _alsBild(Rect feld, double aufloesung, void Function(Canvas c) malen) {
    final res = _res(feld, aufloesung), bild = LightingRenderer.rastern(feld, res, malen);
    if (bild == null) return null;
    _bilder.add(bild);
    return (bild, feld, res);
  }

  /// Im Browser liegen Schatten und Sonnenfläche als Bild bereit: Den Weichzeichner und die
  /// vielen Ecken des Zuschnitts in jedem Bild neu zu rechnen, kostete dort ein Drittel der Zeit.
  late final (Image, Rect, double)? _bodenBild = () {
    final r = _schatten.getBounds();
    final feld = Rect.fromPoints(Iso.toScreen(r.left, r.bottom), Iso.toScreen(r.right, r.top))
        .expandToInclude(Rect.fromPoints(Iso.toScreen(r.left, r.top), Iso.toScreen(r.right, r.bottom)))
        .inflate(6);
    // Der Schatten ist ohnehin weich.
    return _alsBild(feld, 0.6, _maleBoden);
  }();
  late final _freiBild = _flaeche(_dodge), _deckelBild = _flaeche(_schneeHell);
  (Image, Rect, double)? _flaeche(Color farbe) => _alsBild(_hausFeld, 1, (c) => c.drawPath(_frei, Paint()..color = farbe));

  /// Die Bilder nacheinander, für den Aufbau in Schritten.
  Iterable<Image?> get bilder sync* {
    yield _bodenBild?.$1;
    yield _freiBild?.$1;
    if (_schnee) yield _deckelBild?.$1;
  }

  void dispose() {
    for (final b in _bilder) {
      b.dispose();
    }
  }

  /// Schatten auf dem Boden, unter allen Dingen (Welt-Bildkoordinaten).
  void boden(Canvas c) {
    if (_schnee) _schneelicht(c);
    if (Schonung.an) {
      if (_bodenBild case final b?) return _legen(c, b, BlendMode.multiply);
    }
    _maleBoden(c);
  }

  /// Schnee am Morgen: kühles Blaugrau, in das die tiefe Sonne breite Streifen von Rosa bis Gold
  /// legt. Ohne das brennt [belichten] ihn zu einer weißen Fläche aus.
  void _schneelicht(Canvas c) {
    const kuehl = Color(0xFFA8B4CC), warm = Color(0xFFD6BBB0);
    c.save();
    Iso.applyGround(c);
    c.drawPath(
      _innen,
      Paint()
        ..blendMode = BlendMode.multiply
        ..shader = Gradient.linear(Offset.zero, const Offset(5, -7), const [kuehl, warm, kuehl], const [0, 0.5, 1], TileMode.mirror),
    );
    c.restore();
  }

  void _maleBoden(Canvas c) {
    c.save();
    Iso.applyGround(c);
    c.clipPath(_innen);
    c.drawPath(
      _schatten,
      Paint()
        ..blendMode = BlendMode.multiply
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.05)
        ..color = _truebe
            ? const Color(0xFFBAC0CE)
            : _schnee
            ? const Color(0xFF8A96C6)
            : const Color(0xFF6C7596),
    );
    c.restore();
  }

  /// Umriss der Innenräume, gefüllt von [_frei].
  final Path _haus = Path();
  late final Rect _hausFeld = () {
    _frei;
    return _haus.getBounds().inflate(4);
  }();

  Color get _dodge => _truebe
      ? const Color(0xFF2E3033)
      : _stadt
      ? const Color(0xFF453C2B)
      : _schnee
      ? const Color(0xFF3E352B)
      : const Color(0xFF685D47);

  /// Steht jemand mit den Füßen bei [o] (Welt-Bildkoordinaten) im Freien?
  bool scheintAuf(Offset o) {
    _frei;
    return !_haus.contains(o);
  }

  /// Figuren werden vorab so weit abgedunkelt, dass sie nach [belichten] nur wenig heller sind als
  /// drinnen. Haut, weißes Haar und helle Mäntel wären sonst eine einzige weiße Fläche.
  late final ColorFilter figurenfarbe = () {
    double k(double d) => math.min(1, (1 - d) * 1.12);
    return ColorFilter.mode(Color.from(alpha: 1, red: k(_dodge.r), green: k(_dodge.g), blue: k(_dodge.b)), BlendMode.modulate);
  }();

  /// Heller wird im Schnee nichts: So behalten auch verschneite Mauern und Büsche ihre Zeichnung.
  static const _schneeHell = Color(0xFFECE6EA);

  /// Alles außer den Innenräumen samt ihren hinteren Wänden, in Welt-
  /// Bildkoordinaten: Drinnen kommt die Sonne nicht an.
  late final Path _frei = () {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(scene.worldBounds.inflate(4000));
    // Abgesenkte Wände verdecken nichts: Dahinter liegt wieder Sonne.
    final flach = {for (final d in scene.drawables) if (d.kind == StaticKind.wall && (d.lowPicture != null || d.height < 1)) Pt(d.x, d.y)};
    final innen = _haus;
    for (final r in scene.map.rooms) {
      if (r.outdoor) continue;
      final x0 = r.x.toDouble(), y0 = r.y.toDouble(), x1 = x0 + r.w, y1 = y0 + r.h;
      final nord = flach.contains(Pt(r.x, r.y - 1)) ? 0.55 : kWallTall, west = flach.contains(Pt(r.x - 1, r.y)) ? 0.55 : kWallTall;
      final ecken = [
        Iso.toScreen(x0, y1),
        Iso.toScreen(x0, y1, west),
        Iso.toScreen(x0, y0, west),
        Iso.toScreen(x0, y0, nord),
        Iso.toScreen(x1, y0, nord),
        Iso.toScreen(x1, y0),
        Iso.toScreen(x1, y1),
      ];
      innen.addPolygon(ecken, true);
      _hausFelder.add(ecken.fold(ecken.first & Size.zero, (r, p) => r.expandToInclude(p & Size.zero)));
    }
    return verschneide(PathOperation.difference, p, innen);
  }();

  /// Belichtung im Freien: hebt die dunklen Farben der Karte an, die Lichter
  /// wärmer.
  void belichten(Canvas c, Rect view) {
    _imFreien(c, view, BlendMode.colorDodge, _dodge, () => _freiBild);
    if (_schnee) _imFreien(c, view, BlendMode.darken, _schneeHell, () => _deckelBild);
  }

  void _imFreien(Canvas c, Rect view, BlendMode art, Color farbe, (Image, Rect, double)? Function() alsBild) {
    if (Schonung.an) {
      if (alsBild() case final b?) {
        final innen = Rect.fromLTWH(b.$2.left, b.$2.top, b.$1.width / b.$3, b.$1.height / b.$3);
        if (innen.overlaps(view)) _legen(c, b, art);
        final p = Paint()
          ..blendMode = art
          ..isAntiAlias = false
          ..color = farbe;
        for (final r in [
          Rect.fromLTRB(view.left, view.top, view.right, math.min(view.bottom, innen.top)),
          Rect.fromLTRB(view.left, math.max(view.top, innen.bottom), view.right, view.bottom),
          Rect.fromLTRB(view.left, math.max(view.top, innen.top), math.min(view.right, innen.left), math.min(view.bottom, innen.bottom)),
          Rect.fromLTRB(math.max(view.left, innen.right), math.max(view.top, innen.top), view.right, math.min(view.bottom, innen.bottom)),
        ]) {
          if (r.width > 0 && r.height > 0) c.drawRect(r, p);
        }
        return;
      }
    }
    c.save();
    c.clipPath(_frei);
    c.drawRect(
      view,
      Paint()
        ..blendMode = art
        ..color = farbe,
    );
    c.restore();
  }

  final List<Rect> _hausFelder = [];

  /// Scheint sie auf Schnee?
  bool get amSchnee => _schnee;

  /// Im Schnee nimmt das Licht hellen Farben etwas weg ([_schneeHell]). Das kann eine Farbe allein nicht vorwegnehmen
  /// ([licht]): Was mit den Füßen bei [fuss] in der Sonne steht, bekommt dort diesen Filter. `null`, wo [licht] genügt.
  ImageFilter? schneelicht(Offset fuss, double schleier, Color schleierfarbe) {
    if (!_schnee || !scheintAuf(fuss)) return null;
    // Erst so weit aufgehellt, dass die hellste erlaubte Farbe gerade noch in den Bereich passt, dann wieder zurück: Alles darüber ist abgeschnitten.
    final b = _bahn(fuss.translate(0, -32)) * 255, w = _bahnFarbe;
    return ImageFilter.compose(
      outer: ColorFilter.matrix([_schneeHell.r, 0, 0, 0, b * w.r, 0, _schneeHell.g, 0, 0, b * w.g, 0, 0, _schneeHell.b, 0, b * w.b, 0, 0, 0, 1, 0]),
      inner: tageslicht(schleier, schleierfarbe, sonne: _dodge, bis: _schneeHell),
    );
  }

  /// Liegt über ganz [feld] dieselbe Sonne? Wer vor einem Haus steht, ragt mit dem Kopf in dessen Schatten.
  bool gleichmaessig(Rect feld) {
    _frei;
    return !_hausFelder.any((r) => r.overlaps(feld));
  }

  /// Schleier, Sonne und Lichtbahnen, wie sie auf jemandem mit den Füßen bei [fuss] liegen, als Farbe. So sieht, was oben auf
  /// das fertige Bild kommt, genauso aus, als stünde es darunter.
  ColorFilter licht(Offset fuss, double schleier, Color schleierfarbe) =>
      tageslicht(schleier, schleierfarbe, sonne: scheintAuf(fuss) ? _dodge : const Color(0xFF000000), dazu: _bahn(fuss.translate(0, -32)), warm: _bahnFarbe);

  /// Dasselbe ohne Sonne: nur der [schleier]. Was am Ende so hell wie [bis] wäre, wird weiß.
  static ColorFilter tageslicht(double schleier, Color schleierfarbe, {Color sonne = const Color(0xFF000000), double dazu = 0, Color warm = const Color(0xFF000000), Color bis = const Color(0xFFFFFFFF)}) {
    final v = schleier > 0.005 ? schleier : 0.0;
    List<double> zeile(int nr, double s, double nebel, double w, double hell) {
      final k = 1 / (1 - s) / hell;
      return [for (var i = 0; i < 4; i++) i == nr ? (1 - v) * k : 0, (v * nebel * k + dazu * w) * 255];
    }

    return ColorFilter.matrix([
      ...zeile(0, sonne.r, schleierfarbe.r, warm.r, bis.r),
      ...zeile(1, sonne.g, schleierfarbe.g, warm.g, bis.g),
      ...zeile(2, sonne.b, schleierfarbe.b, warm.b, bis.b),
      ...const [0, 0, 0, 1, 0],
    ]);
  }

  static const _bahnAbstand = 300.0, _bahnNeigung = 0.62;
  Color get _bahnFarbe => _schnee ? const Color(0xFFFFC080) : const Color(0xFFFFDFA0);

  /// Verlauf der Lichtbahn [i]: wo sie beginnt, wie breit und wie hell sie bei [t] ist.
  static ({double y, double breit, double hell}) _bahnNr(int i, double t) {
    final h = ((i * 7919) & 0xff) / 255;
    return (y: i * _bahnAbstand + h * 120, breit: 46 + h * 70, hell: (0.11 + 0.06 * h) * (0.75 + 0.25 * math.sin(t * 0.23 + i * 1.7)));
  }

  /// Wie hell eine ruhende Lichtbahn bei [o] ist.
  double _bahn(Offset o) {
    if (_truebe) return 0;
    final ort = o.dy - o.dx * _bahnNeigung, nr = (ort / _bahnAbstand).floor();
    var hell = 0.0;
    for (var i = nr - 1; i <= nr; i++) {
      final b = _bahnNr(i, 0), u = (ort - b.y) / math.sqrt(1 + _bahnNeigung * _bahnNeigung) / b.breit;
      if (u <= 0 || u >= 1) continue;
      hell += b.hell * (u < 0.3 ? u / 0.3 : u < 0.62 ? 1 - 0.2 * (u - 0.3) / 0.32 : 0.8 * (1 - u) / 0.38);
    }
    return hell;
  }

  /// Schräge Lichtbahnen im Dunst; sie atmen langsam mit der Zeit [t].
  void bahnen(Canvas c, Rect view, double t) {
    if (_truebe) return;
    const abstand = _bahnAbstand, neigung = _bahnNeigung;
    final p = Paint()..blendMode = BlendMode.plus;
    // Jede Bahn läuft von links oben nach rechts unten und liegt fest in der Welt.
    double ort(Offset o) => o.dy - o.dx * neigung;
    final ecken = [view.topLeft, view.topRight, view.bottomLeft, view.bottomRight].map(ort);
    final von = (ecken.reduce(math.min) / abstand).floor() - 1, bis = (ecken.reduce(math.max) / abstand).ceil() + 1;
    for (var i = von; i <= bis; i++) {
      final (y: y0, :breit, hell: k) = _bahnNr(i, t);
      final q = breit * math.sqrt(1 + neigung * neigung);
      if (y0 + q < ecken.reduce(math.min) || y0 > ecken.reduce(math.max)) continue;
      final a = Offset(view.left, view.left * neigung + y0), b = Offset(view.right, view.right * neigung + y0);
      final sonne = _bahnFarbe;
      p.shader = Gradient.linear(
        a,
        a + Offset(-neigung, 1) / math.sqrt(1 + neigung * neigung) * breit,
        [withAlpha(sonne, 0), withAlpha(sonne, k), withAlpha(sonne, k * 0.8), withAlpha(sonne, 0)],
        const [0, 0.3, 0.62, 1],
      );
      c.drawPath(Path()..addPolygon([a, b, b.translate(0, q), a.translate(0, q)], true), p);
    }
  }
}
