import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'laub.dart';
import 'palette.dart';

class _P {
  double x = 0, y = 0, v = 0, s = 0, ph = 0;

  /// Nähe zur Kamera (0 fern bis 1 nah): bestimmt Größe, Tempo und Schärfe.
  double nah = 0;
}

/// Wetter-Partikel in Bildschirmkoordinaten (≤ 200), in der Tiefe gestaffelt:
/// Ferne Flocken und Tropfen sind klein und langsam, nahe groß und schnell.
///
/// [intensity] gilt für das ganze Bild (Detektiv im Freien). Steht er drinnen,
/// fällt das Wetter weiter vor dem Haus: siehe `draussen` in [render].
class WeatherSystem {
  final String kind;
  final ScenePalette pal;
  final math.Random _rnd = math.Random(7);
  final List<_P> _parts = [];
  final List<_P> _splash = [];
  double intensity = 0;
  Size _size = Size.zero;
  double _zeit = 0;

  WeatherSystem(this.kind, this.pal);

  int get _count => switch (kind) {
        'rain' => 190,
        'snow' => 180,
        'dust' => 70,
        'neon' => 90,
        'laub' => 46,
        _ => 0,
      };

  /// Fällt dieses Wetter vom Himmel? Dann gehört es auch vor das Haus.
  bool get faellt => kind == 'rain' || kind == 'snow' || kind == 'neon' || kind == 'laub';

  void _spawn(_P p, {bool anywhere = true}) {
    final w = _size.width, h = _size.height;
    p.x = _rnd.nextDouble() * (w + 240) - 100;
    p.y = anywhere ? _rnd.nextDouble() * h : -20 - _rnd.nextDouble() * 60;
    // Wenige nahe, viele ferne.
    p.nah = math.pow(_rnd.nextDouble(), 2.2).toDouble();
    switch (kind) {
      case 'rain':
      case 'neon':
        p.v = 540 + p.nah * 520;
        p.s = 9 + p.nah * 17;
      case 'snow':
        p.v = 24 + p.nah * 74;
        p.s = 1.7 + p.nah * 5.6;
      case 'laub':
        p.v = 34 + p.nah * 62;
        p.s = 6.5 + p.nah * 9;
      case 'dust':
        p.v = 4 + _rnd.nextDouble() * 10;
        p.s = 1.6 + p.nah * 3.2;
    }
    p.ph = _rnd.nextDouble() * math.pi * 2;
  }

  /// Windstoß: langsam wechselnde Neigung (−1 bis 1).
  double get _wind => math.sin(_zeit * 0.31) * 0.6 + math.sin(_zeit * 0.83 + 1.7) * 0.4;

  /// [pan] = Kamerabewegung in Bildschirm-Pixeln seit dem letzten Frame.
  void update(double dt, Size size, double target, Offset pan) {
    if (_count == 0) return;
    if (size != _size) {
      _size = size;
      _parts.clear();
    }
    _zeit += dt;
    intensity += (target - intensity) * math.min(1.0, dt * 1.5);
    if (_parts.isEmpty) {
      for (var i = 0; i < _count; i++) {
        final p = _P();
        _spawn(p);
        _parts.add(p);
      }
    }
    final w = size.width, h = size.height;
    final wind = _wind;
    for (final p in _parts) {
      // Nahes zieht bei Kamerafahrten schneller vorbei als Fernes.
      p.x -= pan.dx * (0.85 + p.nah * 0.35);
      p.y -= pan.dy * (0.85 + p.nah * 0.35);
      switch (kind) {
        case 'rain':
        case 'neon':
          p.y += p.v * dt;
          p.x -= p.v * _neigung(wind) * dt;
        case 'snow':
          p.y += p.v * dt * (1 - wind.abs() * 0.12);
          p.ph += dt * (0.9 + p.nah * 0.9);
          p.x += (math.sin(p.ph) * 17 - 10 - wind * 26 * (0.5 + p.nah)) * dt;
        case 'laub':
          // Ein Blatt schaukelt: Es gleitet zur Seite, bleibt fast stehen und kippt zurück.
          p.ph += dt * (1.1 + p.nah * 0.7);
          p.x += (math.sin(p.ph) * 62 - 24 - wind * 54) * (0.6 + p.nah * 0.6) * dt;
          p.y += p.v * (0.45 + 0.75 * math.pow(math.sin(p.ph), 2)) * dt;
        case 'dust':
          p.ph += dt * 0.6;
          p.x += math.cos(p.ph) * p.v * dt + 3 * dt;
          p.y += math.sin(p.ph * 0.7) * p.v * dt - 1.5 * dt;
      }
      if (p.y > h + 30 || p.x < -140 || p.x > w + 160 || p.y < -100) {
        _spawn(p, anywhere: kind == 'dust');
      }
    }
    if (kind == 'rain' && _splash.length < 26 && _rnd.nextDouble() < 0.9) {
      _splash.add(_P()
        ..x = _rnd.nextDouble() * w
        ..y = h * 0.12 + _rnd.nextDouble() * h * 0.88
        ..ph = 0);
    }
    for (var i = _splash.length - 1; i >= 0; i--) {
      final s = _splash[i];
      s.ph += dt * 3.5;
      s.x -= pan.dx;
      s.y -= pan.dy;
      if (s.ph >= 1) _splash.removeAt(i);
    }
  }

  static double _neigung(double wind) => 0.18 + wind * 0.07;

  /// Zeichnet das Wetter. [draussen] sagt, ob ein Punkt des Bildschirms im Freien
  /// liegt: Dort fällt es auch dann, wenn [intensity] null ist. Gefragt wird je
  /// Flocke; auf eine Fläche zuzuschneiden, kostet im Browser den ganzen Schirm.
  void render(Canvas c, Size size, double t, {bool Function(double x, double y)? draussen}) {
    if (_count == 0) return;
    if (draussen != null && faellt && intensity < 0.98) {
      bool frei(_P p) => draussen(p.x, p.y);
      _zeichne(c, size, t, (1 - intensity) * 0.8, _parts.where(frei).toList(), _splash.where(frei).toList(), dunst: false);
    }
    if (intensity >= 0.01) _zeichne(c, size, t, intensity, _parts, _splash);
  }

  void _zeichne(Canvas c, Size size, double t, double grad, List<_P> teile, List<_P> spritzer, {bool dunst = true}) {
    switch (kind) {
      case 'rain':
        _rain(c, const Color(0xFFA8B8CC), 0.4, grad, teile);
        _splashes(c, grad, spritzer);
      case 'neon':
        if (dunst) _neonHaze(c, size, t, grad);
        _rain(c, const Color(0xFFC8B8E8), 0.26, grad, teile);
      case 'snow':
        _tupfer(c, teile, grad, const Color(0xFFF4F8FF), (p) => (0.62 + 0.3 * (1 - p.nah)) * (p.nah > 0.75 ? 0.6 : 1));
      case 'laub':
        _blaetter(c, teile, grad);
      case 'dust':
        _tupfer(c, teile, grad, mix(pal.light, const Color(0xFFFFFFFF), 0.4), (p) => (0.34 + 0.2 * math.sin(t * 1.3 + p.ph * 3)) * (1 - p.nah * 0.4));
    }
  }

  void _rain(Canvas c, Color col, double a, double grad, List<_P> teile) {
    final neigung = _neigung(_wind);
    for (final (von, bis, breite, deck) in const [(0.0, 0.2, 0.8, 0.6), (0.2, 0.55, 1.1, 0.95), (0.55, 1.01, 1.6, 1.25)]) {
      final list = [
        for (final p in teile)
          if (p.nah >= von && p.nah < bis) p,
      ];
      if (list.isEmpty) continue;
      final pts = Float32List(list.length * 4);
      var i = 0;
      for (final p in list) {
        pts[i++] = p.x;
        pts[i++] = p.y;
        pts[i++] = p.x + p.s * neigung;
        pts[i++] = p.y - p.s;
      }
      c.drawRawPoints(
        PointMode.lines,
        pts,
        Paint()
          ..color = withAlpha(col, math.min(1, a * deck * grad))
          ..strokeWidth = breite
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _splashes(Canvas c, double grad, List<_P> spritzer) {
    if (spritzer.isEmpty) return;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final tropfen = <double>[];
    for (final s in spritzer) {
      p.color = withAlpha(const Color(0xFFC8D4E4), (1 - s.ph) * 0.45 * grad);
      c.drawOval(Rect.fromCenter(center: Offset(s.x, s.y), width: 3 + s.ph * 10, height: 1.3 + s.ph * 4), p);
      if (s.ph > 0.55) continue;
      // Kleine Krone aus zwei Spritzern.
      final hub = math.sin(s.ph / 0.55 * math.pi) * 4.5;
      tropfen
        ..addAll([s.x - 1.5 - s.ph * 4, s.y - hub])
        ..addAll([s.x + 1.8 + s.ph * 3, s.y - hub * 0.8]);
    }
    if (tropfen.isNotEmpty) {
      c.drawRawPoints(
        PointMode.points,
        Float32List.fromList(tropfen),
        Paint()
          ..color = withAlpha(const Color(0xFFDCE6F2), 0.6 * grad)
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// Weicher runder Tupfer, einmal gerastert und für alle Partikel benutzt.
  static Image? _tupfen;
  static bool _tupfenVersucht = false;
  static const _tupfenGroesse = 32.0;

  static Image? _tupfenBild() {
    if (_tupfenVersucht) return _tupfen;
    _tupfenVersucht = true;
    const m = Offset(_tupfenGroesse / 2, _tupfenGroesse / 2);
    final rec = PictureRecorder();
    Canvas(rec).drawCircle(
      m,
      _tupfenGroesse / 2,
      Paint()
        ..shader = Gradient.radial(m, _tupfenGroesse / 2, const [Color(0xFFFFFFFF), Color(0xF2FFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)], const [0, 0.34, 0.66, 1]),
    );
    final pic = rec.endRecording();
    try {
      _tupfen = pic.toImageSync(_tupfenGroesse.toInt(), _tupfenGroesse.toInt());
    } catch (_) {
      _tupfen = null;
    } finally {
      pic.dispose();
    }
    return _tupfen;
  }

  void _tupfer(Canvas c, List<_P> teile, double grad, Color farbe, double Function(_P p) alpha) {
    final bild = _tupfenBild();
    final n = teile.length;
    if (n == 0) return;
    if (bild == null) {
      final pts = Float32List(n * 2);
      for (var i = 0; i < n; i++) {
        pts[i * 2] = teile[i].x;
        pts[i * 2 + 1] = teile[i].y;
      }
      c.drawRawPoints(
        PointMode.points,
        pts,
        Paint()
          ..color = withAlpha(farbe, 0.6 * grad)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    final lage = Float32List(n * 4), quelle = Float32List(n * 4);
    final farben = Int32List(n);
    for (var i = 0; i < n; i++) {
      final p = teile[i];
      final k = p.s * 1.5 / _tupfenGroesse;
      final o = i * 4;
      lage[o] = k;
      lage[o + 1] = 0;
      lage[o + 2] = p.x - _tupfenGroesse * k / 2;
      lage[o + 3] = p.y - _tupfenGroesse * k / 2;
      quelle[o + 2] = _tupfenGroesse;
      quelle[o + 3] = _tupfenGroesse;
      farben[i] = withAlpha(farbe, (alpha(p) * grad).clamp(0.0, 1.0)).toARGB32();
    }
    c.drawRawAtlas(bild, lage, quelle, farben, BlendMode.modulate, null, Paint()..filterQuality = FilterQuality.low);
  }

  /// Ein helles Blatt, einmal gerastert und beim Zeichnen gefärbt.
  static Image? _blatt;
  static bool _blattVersucht = false;

  static Image? _blattBild() {
    if (_blattVersucht) return _blatt;
    _blattVersucht = true;
    final rec = PictureRecorder();
    Laub.blatt(Canvas(rec), const Offset(_tupfenGroesse / 2, _tupfenGroesse / 2), _tupfenGroesse * 0.72, 0, const Color(0xFFE2E2E2));
    final pic = rec.endRecording();
    try {
      _blatt = pic.toImageSync(_tupfenGroesse.toInt(), _tupfenGroesse.toInt());
    } catch (_) {
      _blatt = null;
    } finally {
      pic.dispose();
    }
    return _blatt;
  }

  void _blaetter(Canvas c, List<_P> teile, double grad) {
    final bild = _blattBild(), n = teile.length;
    if (bild == null || n == 0) return;
    const m = _tupfenGroesse / 2;
    final lage = Float32List(n * 4), quelle = Float32List(n * 4), farben = Int32List(n);
    for (var i = 0; i < n; i++) {
      final p = teile[i], o = i * 4, w = math.sin(p.ph) * 1.1 + i;
      // Beim Schaukeln sieht man das Blatt mal von oben, mal fast von der Seite.
      final k = p.s / _tupfenGroesse * (0.78 + 0.22 * math.cos(p.ph * 2)), cs = math.cos(w) * k, sn = math.sin(w) * k;
      lage[o] = cs;
      lage[o + 1] = sn;
      lage[o + 2] = p.x - cs * m + sn * m;
      lage[o + 3] = p.y - sn * m - cs * m;
      quelle[o + 2] = _tupfenGroesse;
      quelle[o + 3] = _tupfenGroesse;
      farben[i] = withAlpha(Laub.blaetter[i % Laub.blaetter.length], ((p.nah > 0.75 ? 0.7 : 0.92) * grad).clamp(0.0, 1.0)).toARGB32();
    }
    c.drawRawAtlas(bild, lage, quelle, farben, BlendMode.modulate, null, Paint()..filterQuality = FilterQuality.low);
  }

  void _neonHaze(Canvas c, Size size, double t, double grad) {
    final cols = [pal.accent, const Color(0xFFFF3FA0), const Color(0xFF3FD8FF)];
    for (var i = 0; i < 3; i++) {
      final cx = size.width * (0.5 + 0.45 * math.sin(t * 0.07 + i * 2.1));
      final cy = size.height * (0.5 + 0.4 * math.cos(t * 0.05 + i * 1.7));
      final r = size.shortestSide * (0.55 + 0.1 * i);
      final flick = 0.75 + 0.25 * math.sin(t * (1.1 + i) + i) + (math.sin(t * 19 + i * 5) > 0.97 ? -0.4 : 0);
      c.drawCircle(
        Offset(cx, cy),
        r,
        Paint()..shader = Gradient.radial(Offset(cx, cy), r, [withAlpha(cols[i], 0.13 * flick * grad), withAlpha(cols[i], 0)]),
      );
    }
  }
}
