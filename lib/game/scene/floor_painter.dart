import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../../ui/pfade.dart';
import 'iso_pen.dart';
import 'laub.dart';
import 'palette.dart';
import 'schatten.dart';
import 'stempel.dart';

/// Eine zusammenhängende Bodenfläche (ein Raum plus zugeordnete Türkacheln).
class FloorGroup {
  final String key;
  final String style;
  final RoomDef? room;
  final List<Pt> tiles;
  final bool outdoor;

  /// Brennende Lampen im Raum: Von ihnen weg fallen die Möbelschatten.
  final List<Lampe> lampen = [];

  FloorGroup({required this.key, required this.style, required this.room, required this.tiles, required this.outdoor});
}

/// Zeichnet Böden prozedural auf der Bodenebene (Canvas bereits mit
/// `Iso.applyGround` transformiert, Einheiten = Kacheln, absolute Welt-Koordinaten).
class FloorPainter {
  final ScenePalette pal;

  /// Kulisse der Akte (`theme.backdrop`): Im Motel ist Steinboden Terrazzo, in
  /// der Wüste Kies draußen Sand.
  final String kulisse;

  /// Wetter der Akte (`theme.weather`): Bei Schnee liegt draußen Raureif.
  final String wetter;

  /// Draußen liegt Schnee oder Eis.
  final bool schnee;

  FloorPainter(this.pal, {this.kulisse = '', this.wetter = '', this.schnee = false, required this.stempel});

  final Stempelkasten stempel;

  static const _black = Color(0xFF000000);
  static const _white = Color(0xFFFFFFFF);

  (Color, Color) colors(String style) {
    final p = pal;
    switch (style) {
      case 'parquet':
        return (p.floor, p.floorAlt);
      case 'planks':
        return (shade(p.floor, -0.04), p.floorAlt);
      case 'carpet':
        return (shade(mix(p.floorAlt, p.danger, 0.42), -0.18), p.trim);
      case 'checker':
        return (mix(p.text, p.floor, 0.38), mix(p.floorAlt, _black, 0.45));
      case 'tiles':
        return (mix(const Color(0xFFB9B4A8), p.floor, 0.22), mix(const Color(0xFF6F6A61), p.floorAlt, 0.2));
      case 'stone' when kulisse == 'motel':
        return (mix(const Color(0xFFB8ACA2), p.floor, 0.14), mix(const Color(0xFF7D6F70), p.floorAlt, 0.2));
      case 'stone':
        return (mix(const Color(0xFF6A665F), p.floor, 0.2), mix(const Color(0xFF3E3A36), p.floorAlt, 0.2));
      case 'metal':
        return (mix(const Color(0xFF515962), p.floor, 0.1), mix(const Color(0xFF353B42), p.floorAlt, 0.1));
      case 'linoleum':
        return (mix(const Color(0xFF6E7A66), p.floor, 0.3), mix(const Color(0xFF545D4D), p.floorAlt, 0.3));
      case 'schokolade':
        return (const Color(0xFF4A2616), const Color(0xFF2C140A));
      case 'grass':
        return (mix(const Color(0xFF34502A), p.floor, 0.12), mix(const Color(0xFF233A1C), p.floorAlt, 0.12));
      case 'gravel' when kulisse == 'wueste':
        return (mix(const Color(0xFFBD9861), p.floor, 0.14), mix(const Color(0xFF9A7544), p.floorAlt, 0.14));
      case 'gravel':
        return (mix(const Color(0xFF79736A), p.floor, 0.2), mix(const Color(0xFF55504A), p.floorAlt, 0.2));
      case 'asphalt':
        return (mix(const Color(0xFF2F3136), p.floor, 0.08), mix(const Color(0xFF222428), p.floorAlt, 0.08));
      case 'gasse':
        return (mix(const Color(0xFF6A6B70), p.fog, 0.12), mix(const Color(0xFF3F4047), p.fog, 0.12));
      case 'snow':
        return (mix(const Color(0xFFDCE4EE), p.floor, 0.05), mix(const Color(0xFFAEBDD0), p.floorAlt, 0.05));
      default:
        return (p.floor, p.floorAlt);
    }
  }

  Path _area(List<Pt> tiles) {
    final path = Path();
    for (final t in tiles) {
      path.addRect(Rect.fromLTWH(t.x - 0.012, t.y - 0.012, 1.024, 1.024));
    }
    return path;
  }

  void paintGroup(Canvas c, FloorGroup g, {required Map<Pt, PropDef> props, required bool Function(int, int) isWall}) {
    if (g.tiles.isEmpty) return;
    final (base, alt) = colors(g.style);
    final rng = Rng(g.key.hashCode & 0x7fffffff);
    final area = _area(g.tiles);
    c.drawPath(area, Paint()..color = base);
    c.save();
    c.clipPath(area);
    switch (g.style) {
      case 'parquet':
        _parquet(c, g, base, alt, rng);
      case 'planks':
        _planks(c, g, base, alt, rng);
      case 'carpet':
        _carpet(c, g, base, alt, rng);
      case 'checker':
        _checker(c, g, base, alt, rng);
      case 'tiles':
        _tiles(c, g, base, alt, rng);
      case 'stone' when kulisse == 'motel':
        _terrazzo(c, g, base, alt, rng);
        if (!g.outdoor) _emblem(c, g, props, base, alt);
      case 'stone':
        _stone(c, g, base, alt, rng);
      case 'metal':
        _metal(c, g, base, alt, rng);
      case 'schokolade':
        _schokolade(c, g, base, alt, rng);
      case 'linoleum':
        _linoleum(c, g, base, alt, rng);
      case 'grass':
        _grass(c, g, base, alt, rng);
      case 'gravel' when kulisse == 'wueste':
        for (final t in g.tiles) {
          wuestenSand(c, t, rng, base, alt, rippen: false, stempel: stempel);
        }
        stempel.setze(c);
      case 'gravel':
        _gravel(c, g, base, alt, rng);
      case 'gasse':
        _gasse(c, g, base, alt, isWall, rng);
      case 'asphalt':
        _asphalt(c, g, base, alt, rng);
      case 'snow':
        _snow(c, g, base, alt, rng);
      default:
        _planks(c, g, base, alt, rng);
    }
    if (g.outdoor && g.style == 'stone') {
      for (final p in props.values) {
        if (p.gestalt == 'brunnen_geleucht' && g.tiles.contains(Pt(p.x, p.y))) _pflasterkreis(c, Offset(p.x + 0.5, p.y + 0.5), base, alt, rng);
      }
    }
    if (schnee && g.outdoor && g.style != 'snow') _raureif(c, g, isWall, rng);
    if (wetter == 'laub' && g.outdoor) _laub(c, g, isWall, rng);
    _ambientOcclusion(c, g, isWall, props);
    c.restore();
  }

  /// Rund um den Brunnen liegen kleine Pflastersteine in Kreisen, außen
  /// schließt ein Band aus langen Steinen ab.
  void _pflasterkreis(Canvas c, Offset m, Color base, Color alt, Rng rng) {
    const aussen = 2.75, reihe = 0.23;
    c.drawCircle(m, aussen, Paint()..color = shade(alt, -0.45));
    final p = Paint();
    for (var r = 0.35; r < aussen - 0.02; r += reihe) {
      final rand = r + reihe * 1.5 > aussen;
      final n = (2 * math.pi * r / (rand ? 0.46 : 0.25)).round();
      final versatz = rng.nextDouble();
      for (var i = 0; i < n; i++) {
        final w0 = (i + versatz) / n * 2 * math.pi, w1 = w0 + 2 * math.pi / n - 0.035 / r;
        final r0 = r + 0.012, r1 = r + reihe - 0.018;
        final stein = Path()
          ..arcTo(Rect.fromCircle(center: m, radius: r1), w0, w1 - w0, true)
          ..arcTo(Rect.fromCircle(center: m, radius: r0), w1, w0 - w1, false)
          ..close();
        final f = mix(base, alt, rng.nextDouble() * 0.8);
        c.drawPath(stein, p..color = shade(f, (rand ? 0.16 : 0.04) + (rng.nextDouble() - 0.5) * 0.2));
        // Licht von oben links auf der Kante jedes Steins.
        if (rng.chance(0.55)) {
          final a = Offset(math.cos(w0), math.sin(w0)) * r1, b = Offset(math.cos(w1), math.sin(w1)) * r1;
          c.drawLine(m + a, m + b, Paint()..color = withAlpha(math.sin(w0) + math.cos(w0) < 0 ? _white : _black, 0.16)..strokeWidth = 0.018);
        }
      }
    }
  }

  /// Herbstlaub: überall einzelne Blätter, zusammengeweht an den Mauern.
  void _laub(Canvas c, FloorGroup g, bool Function(int, int) isWall, Rng rng) {
    for (final t in g.tiles) {
      final x = t.x.toDouble(), y = t.y.toDouble();
      Laub.streue(c, Rect.fromLTWH(x, y, 1, 1), 2 + rng.nextInt(g.style == 'grass' ? 7 : 4), rng);
      for (final (dx, dy) in const [(0, -1), (-1, 0), (0, 1), (1, 0)]) {
        if (!isWall(t.x + dx, t.y + dy) || rng.chance(0.35)) continue;
        final s = 0.25 + rng.nextDouble() * 0.5;
        final m = dx == 0 ? Offset(x + s, dy < 0 ? y + 0.14 : y + 0.86) : Offset(dx < 0 ? x + 0.14 : x + 0.86, y + s);
        final l = 0.5 + rng.nextDouble() * 0.5, tief = 0.2 + rng.nextDouble() * 0.12;
        Laub.wehe(c, m, dx == 0 ? l : tief, dx == 0 ? tief : l, rng);
      }
    }
  }

  /// Raureif auf Pflaster und Dielen: weiße Schleier, Schnee an den Mauern und
  /// in den Ecken, in der Mitte freigetreten.
  void _raureif(Canvas c, FloorGroup g, bool Function(int, int) isWall, Rng rng) {
    const reif = Color(0xFFDCE7F5);
    final korn = Paint();
    if (kulisse == 'altstadt') _schneedecke(c, g, rng);
    for (final t in g.tiles) {
      final x = t.x.toDouble(), y = t.y.toDouble();
      Offset ort() => Offset(x + rng.nextDouble(), y + rng.nextDouble());
      if (rng.chance(0.85)) weicherFleck(c, ort(), 0.45 + rng.nextDouble() * 0.75, 0.2 + rng.nextDouble() * 0.3, -0.6 + rng.nextDouble() * 0.5, reif, 0.16 + rng.nextDouble() * 0.26);
      // Eisregen: glatte, spiegelnde Platten mit hellem Rand.
      if (wetter == 'rain' && rng.chance(0.6)) {
        final m = ort(), l = 0.3 + rng.nextDouble() * 0.4, b = 0.16 + rng.nextDouble() * 0.16;
        weicherFleck(c, m, l * 1.3, b * 1.4, -0.4, const Color(0xFF9CC0DA), 0.5);
        c.drawOval(Rect.fromCenter(center: m, width: l * 1.5, height: b * 1.6), korn..color = const Color(0x33CFE6F5));
        c.drawLine(m + Offset(-l * 0.4, -b * 0.2), m + Offset(l * 0.3, -b * 0.5), Paint()
          ..color = withAlpha(_white, 0.6)
          ..strokeWidth = 0.025
          ..strokeCap = StrokeCap.round);
      }
      for (var i = 0; i < 10; i++) {
        korn.color = withAlpha(_white, 0.2 + rng.nextDouble() * 0.4);
        c.drawCircle(ort(), 0.006 + rng.nextDouble() * 0.009, korn);
      }
      // Angewehter Schnee entlang der Mauern, hinten dicker als vorn.
      for (final (dx, dy, dick) in const [(0, -1, 1.0), (-1, 0, 1.0), (0, 1, 0.7), (1, 0, 0.7)]) {
        if (!isWall(t.x + dx, t.y + dy)) continue;
        _schneewehe(c, x, y, dx, dy, dick);
        for (var i = 0; i < 3; i++) {
          final s = (i + rng.nextDouble()) / 3, tief = (0.14 + rng.nextDouble() * 0.2) * dick;
          final m = dx == 0 ? Offset(x + s, dy < 0 ? y : y + 1) : Offset(dx < 0 ? x : x + 1, y + s);
          final l = 0.3 + rng.nextDouble() * 0.25;
          weicherFleck(c, m, dx == 0 ? l : tief, dx == 0 ? tief : l, 0, const Color(0xFFE9F0FA), 0.85);
        }
      }
    }
  }

  /// In der Altstadt bleibt er liegen: auf dem Rasen dick, auf dem Pflaster
  /// dünn und zertreten, mit dunklen Stellen, wo viele gegangen sind.
  void _schneedecke(Canvas c, FloorGroup g, Rng rng) {
    final rasen = g.style == 'grass' || g.style == 'gravel', wasser = g.style == 'water';
    if (wasser) return;
    final decke = Paint()..color = withAlpha(const Color(0xFFDDE7F3), rasen ? 0.7 : 0.3);
    for (final t in g.tiles) {
      c.drawRect(Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 1, 1), decke);
    }
    for (final t in g.tiles) {
      final x = t.x + 0.5, y = t.y + 0.5;
      // Große, ruhige Flächen: Die Welle hängt am Ort, nicht an der Kachel.
      final w = math.sin(x * 0.47 + y * 0.21) + math.sin(y * 0.39 - x * 0.17 + 2);
      if (w > -0.5) weicherFleck(c, Offset(x + rng.nextDouble() * 0.4, y), 1.1, 0.8, -0.3, const Color(0xFFE8EFF9), (rasen ? 0.5 : 0.42) * ((w + 0.5) / 2).clamp(0.2, 1.0));
      if (!rasen && rng.chance(0.3)) {
        // Fußspuren, immer zu zweit.
        final m = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble()), r = rng.nextDouble() * math.pi;
        final spur = Paint()..color = const Color(0x4D44566C);
        for (final s in const [-1.0, 1.0]) {
          c.save();
          c.translate(m.dx + math.cos(r) * 0.12 * s - math.sin(r) * 0.05 * s, m.dy + math.sin(r) * 0.12 * s + math.cos(r) * 0.05 * s);
          c.rotate(r);
          c.drawOval(Rect.fromCenter(center: Offset.zero, width: 0.16, height: 0.07), spur);
          c.restore();
        }
      }
    }
  }

  /// Geschlossene Wehe am Fuß der Mauer mit weicher Kante zum Hof und blauem
  /// Schatten davor. Die Tiefe hängt am Ort, damit Nachbarkacheln anschließen.
  void _schneewehe(Canvas c, double x, double y, int dx, int dy, double dick) {
    final laengs = dx == 0;
    double tief(double s) {
      final o = laengs ? x + s : y + s, q = laengs ? y : x;
      return dick * (0.24 + 0.09 * math.sin(o * 1.7 + q) + 0.06 * math.sin(o * 4.3 + q * 2.1));
    }

    Offset p(double s, double t) => laengs ? Offset(x + s, dy < 0 ? y + t : y + 1 - t) : Offset(dx < 0 ? x + t : x + 1 - t, y + s);
    Path wehe(double mehr) {
      final w = Path()..moveTo(p(-0.02, -0.02).dx, p(-0.02, -0.02).dy);
      for (var i = 0; i <= 8; i++) {
        final s = i / 8, q = p(s * 1.04 - 0.02, tief(s) + mehr);
        w.lineTo(q.dx, q.dy);
      }
      final e = p(1.02, -0.02);
      return w
        ..lineTo(e.dx, e.dy)
        ..close();
    }

    c.drawPath(wehe(0.07), Paint()..color = withAlpha(const Color(0xFF2A3B5A), 0.3));
    c.drawPath(wehe(0.02), Paint()..color = const Color(0xFFB4C4DC));
    c.drawPath(wehe(-0.05), Paint()..color = const Color(0xFFE6EEF9));
  }

  // --- Stile ---------------------------------------------------------------

  /// Fase: helle Kante zum Licht (oben links), dunkle Kante gegenüber.
  void _fase(Canvas c, Rect r, double hell, double dunkel, [double w = 0.014]) {
    final l = Paint()
      ..color = withAlpha(_white, hell)
      ..strokeWidth = w
      ..style = PaintingStyle.stroke;
    c.drawPath(
      Path()
        ..moveTo(r.left, r.bottom)
        ..lineTo(r.left, r.top)
        ..lineTo(r.right, r.top),
      l,
    );
    c.drawPath(
      Path()
        ..moveTo(r.right, r.top)
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.left, r.bottom),
      l..color = withAlpha(_black, dunkel),
    );
  }

  /// Holzmaserung in einem Brett: zwei, drei feine Linien, selten ein Ast.
  void _maserung(Canvas c, Rect r, Color dunkel, Rng rng, {required bool quer}) {
    final p = Paint()
      ..color = withAlpha(dunkel, 0.3)
      ..strokeWidth = 0.007
      ..style = PaintingStyle.stroke;
    final n = 2 + rng.nextInt(2);
    for (var i = 0; i < n; i++) {
      final t = (i + 0.3 + rng.nextDouble() * 0.5) / n;
      final bauch = (rng.nextDouble() - 0.5) * 0.05;
      final path = Path();
      if (quer) {
        final y = r.top + r.height * t;
        path
          ..moveTo(r.left, y)
          ..quadraticBezierTo(r.center.dx, y + bauch, r.right, y + bauch * 0.3);
      } else {
        final x = r.left + r.width * t;
        path
          ..moveTo(x, r.top)
          ..quadraticBezierTo(x + bauch, r.center.dy, x + bauch * 0.3, r.bottom);
      }
      c.drawPath(path, p);
    }
    if (rng.chance(0.05)) {
      c.drawOval(
        Rect.fromCenter(center: Offset(r.left + r.width * (0.3 + rng.nextDouble() * 0.4), r.top + r.height * (0.3 + rng.nextDouble() * 0.4)), width: quer ? 0.06 : 0.035, height: quer ? 0.035 : 0.06),
        Paint()..color = withAlpha(dunkel, 0.45),
      );
    }
  }

  /// Fischgrät-Würfel: je drei Stäbe quer und längs, jeder mit eigener Maserung.
  void _parquet(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final tief = shade(alt, -0.55);
    final fill = Paint();
    for (final t in g.tiles) {
      for (var j = 0; j < 2; j++) {
        for (var i = 0; i < 2; i++) {
          final bx = t.x + i * 0.5, by = t.y + j * 0.5;
          final horiz = (t.x * 2 + i + t.y * 2 + j).isEven;
          for (var k = 0; k < 3; k++) {
            final ton = mix(base, alt, 0.05 + rng.nextDouble() * 0.6);
            final r = horiz ? Rect.fromLTWH(bx, by + k / 6, 0.5, 1 / 6) : Rect.fromLTWH(bx + k / 6, by, 1 / 6, 0.5);
            fill.shader = Gradient.linear(horiz ? r.centerLeft : r.topCenter, horiz ? r.centerRight : r.bottomCenter, [shade(ton, horiz ? 0.07 : 0.0), shade(ton, horiz ? -0.05 : -0.12)]);
            c.drawRect(r, fill);
            _maserung(c, r.deflate(0.01), tief, rng, quer: horiz);
            _fase(c, r.deflate(0.006), 0.07, 0.42, 0.011);
          }
        }
      }
    }
    _sheen(c, g, 0.07);
  }

  void _planks(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final b = _bounds(g);
    final tief = shade(alt, -0.55);
    final fill = Paint();
    final nagel = Paint()..color = withAlpha(_black, 0.5);
    const pw = 0.25;
    for (var ry = b.top; ry < b.bottom - 1e-6; ry += pw) {
      var xs = b.left - rng.nextDouble() * 1.6;
      while (xs < b.right) {
        final len = 1.1 + rng.nextDouble() * 1.6;
        final ton = mix(base, alt, rng.nextDouble() * 0.7);
        final r = Rect.fromLTWH(xs, ry, len, pw);
        fill.shader = Gradient.linear(r.topCenter, r.bottomCenter, [shade(ton, 0.06), shade(ton, -0.08)]);
        c.drawRect(r, fill);
        _maserung(c, r.deflate(0.012), tief, rng, quer: true);
        _fase(c, r.deflate(0.006), 0.08, 0.5, 0.013);
        for (final nx in [xs + 0.05, xs + len - 0.05]) {
          c.drawCircle(Offset(nx, ry + 0.06), 0.012, nagel);
          c.drawCircle(Offset(nx, ry + pw - 0.06), 0.012, nagel);
        }
        xs += len;
      }
    }
    _sheen(c, g, 0.05);
  }

  void _carpet(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    // Großzügiges Muster: Rauten mit Blüte im Wechsel mit kleinen Sternen.
    final motiv = Paint()..color = withAlpha(alt, 0.15);
    final linie = Paint()
      ..color = withAlpha(alt, 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.02;
    final tief = Paint()..color = withAlpha(shade(base, -0.45), 0.5);
    for (final t in g.tiles) {
      final cx = t.x + 0.5, cy = t.y + 0.5;
      Path raute(double r) => Path()
        ..moveTo(cx, cy - r)
        ..lineTo(cx + r, cy)
        ..lineTo(cx, cy + r)
        ..lineTo(cx - r, cy)
        ..close();
      if ((t.x + t.y).isEven) {
        c.drawPath(raute(0.42), tief);
        c.drawPath(raute(0.42), linie);
        c.drawPath(raute(0.32), motiv);
        for (var i = 0; i < 4; i++) {
          final w = i * math.pi / 2;
          c.drawOval(Rect.fromCenter(center: Offset(cx + math.cos(w) * 0.12, cy + math.sin(w) * 0.12), width: i.isEven ? 0.16 : 0.09, height: i.isEven ? 0.09 : 0.16), motiv..color = withAlpha(alt, 0.3));
        }
        motiv.color = withAlpha(alt, 0.15);
        c.drawCircle(Offset(cx, cy), 0.045, Paint()..color = withAlpha(alt, 0.5));
      } else {
        c.drawPath(raute(0.14), motiv);
        c.drawPath(raute(0.2), linie);
      }
      c.drawCircle(Offset(t.x.toDouble(), t.y.toDouble()), 0.03, Paint()..color = withAlpha(alt, 0.32));
    }
    final room = g.room;
    if (room != null && room.w >= 2 && room.h >= 2) {
      final r = Rect.fromLTWH(room.x.toDouble(), room.y.toDouble(), room.w.toDouble(), room.h.toDouble());
      Paint rand(Color f, double a, double w) => Paint()
        ..color = withAlpha(f, a)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w;
      c.drawRect(r.deflate(0.12), rand(shade(base, -0.5), 0.8, 0.44));
      c.drawRect(r.deflate(0.32), rand(alt, 0.55, 0.035));
      c.drawRect(r.deflate(0.06), rand(alt, 0.35, 0.025));
      // Perlen in der Bordüre.
      final perle = Paint()..color = withAlpha(alt, 0.42);
      for (var x = r.left + 0.5; x < r.right; x += 0.5) {
        c.drawCircle(Offset(x, r.top + 0.19), 0.035, perle);
        c.drawCircle(Offset(x, r.bottom - 0.19), 0.035, perle);
      }
      for (var y = r.top + 0.5; y < r.bottom; y += 0.5) {
        c.drawCircle(Offset(r.left + 0.19, y), 0.035, perle);
        c.drawCircle(Offset(r.right - 0.19, y), 0.035, perle);
      }
    }
    // Flor: feine Striche in Laufrichtung.
    final flor = Paint()
      ..strokeWidth = 0.012
      ..style = PaintingStyle.stroke;
    for (final t in g.tiles) {
      for (var i = 0; i < 26; i++) {
        final x = t.x + rng.nextDouble(), y = t.y + rng.nextDouble();
        flor.color = withAlpha(rng.chance(0.5) ? _white : _black, 0.045);
        c.drawLine(Offset(x, y), Offset(x + 0.06, y + 0.02), flor);
      }
    }
  }

  /// Ein Boden aus fest gewordener Schokolade: glatt, dunkel und an einigen Stellen noch in Wellen gelaufen.
  void _schokolade(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    var feld = Rect.fromLTWH(g.tiles.first.x.toDouble(), g.tiles.first.y.toDouble(), 1, 1);
    for (final t in g.tiles) {
      feld = feld.expandToInclude(Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 1, 1));
    }
    c.drawRect(feld, Paint()..shader = Gradient.linear(feld.topLeft, feld.bottomRight, [shade(base, 0.16), base, alt], const [0, 0.5, 1]));
    // Wellen, die beim Laufen stehen geblieben sind: Ringe um den Hahn hinten rechts, je ferner, desto flacher.
    final quelle = feld.topRight + const Offset(-1.2, 0.4);
    final weit = feld.longestSide;
    for (var r = 0.7; r < weit; r += 0.42 + r * 0.05) {
      final o = Rect.fromCenter(center: quelle, width: r * 2.2, height: r * 1.9);
      final kraft = 0.2 * (1 - r / weit) + 0.03;
      c.drawArc(
        o,
        rng.nextDouble() * 0.6 + 1.2,
        1.4 + rng.nextDouble() * 0.9,
        false,
        Paint()
          ..color = withAlpha(shade(base, 0.5), kraft)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.05,
      );
      c.drawArc(
        o.inflate(0.05),
        rng.nextDouble() * 0.6 + 1.2,
        1.2 + rng.nextDouble() * 0.8,
        false,
        Paint()
          ..color = withAlpha(_black, kraft * 0.9)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.05,
      );
    }
    // Zwei breite Glanzstreifen wie auf einer Tafel.
    for (final (d, b, k) in const [(0.34, 0.5, 0.13), (0.62, 0.22, 0.1)]) {
      final x = feld.left + feld.width * d;
      c.drawPath(
        Path()..addPolygon([Offset(x, feld.top), Offset(x + b, feld.top), Offset(x + b - feld.height * 0.7, feld.bottom), Offset(x - feld.height * 0.7, feld.bottom)], true),
        Paint()..color = withAlpha(const Color(0xFFFFE3C4), k),
      );
    }
  }

  void _checker(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final fill = Paint();
    for (final t in g.tiles) {
      final r = Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 1, 1);
      final dunkel = (t.x + t.y).isOdd;
      final f = dunkel ? alt : base;
      fill.shader = Gradient.linear(r.topLeft, r.bottomRight, [shade(f, dunkel ? 0.12 : 0.06), f, shade(f, -0.14)], const [0, 0.5, 1]);
      c.drawRect(r, fill);
      // Marmoradern, je Platte anders.
      final ader = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 3; i++) {
        ader
          ..color = withAlpha(dunkel ? _white : shade(base, -0.55), dunkel ? 0.1 : 0.2)
          ..strokeWidth = 0.008 + rng.nextDouble() * 0.014;
        final x = t.x + rng.nextDouble(), y = t.y + rng.nextDouble() * 0.6;
        c.save();
        c.clipRect(r);
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..cubicTo(x + 0.2, y + 0.1, x - 0.15 + rng.nextDouble() * 0.3, y + 0.3, x + 0.3 * (rng.nextDouble() - 0.3), y + 0.6),
          ader,
        );
        c.restore();
      }
      _fase(c, r.deflate(0.014), dunkel ? 0.12 : 0.3, 0.35, 0.018);
    }
    _sheen(c, g, 0.12);
  }

  void _tiles(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final groutCol = mix(base, alt, 0.75);
    c.drawPath(_area(g.tiles), Paint()..color = groutCol);
    final fill = Paint();
    const n = 3;
    const s = 1 / n;
    for (final t in g.tiles) {
      for (var j = 0; j < n; j++) {
        for (var i = 0; i < n; i++) {
          final eck = (t.x * n + i + t.y * n + j).isEven;
          final f = mix(mix(base, _white, rng.nextDouble() * 0.09), alt, eck ? 0.0 : 0.1 + rng.nextDouble() * 0.06);
          final r = Rect.fromLTWH(t.x + i * s + 0.016, t.y + j * s + 0.016, s - 0.032, s - 0.032);
          fill.shader = Gradient.linear(r.topLeft, r.bottomRight, [shade(f, 0.08), shade(f, -0.06)]);
          c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.025)), fill);
          _fase(c, r.deflate(0.008), 0.28, 0.16, 0.012);
        }
      }
    }
    _sheen(c, g, 0.1);
  }

  /// Gasse oder Markt: Kopfstein, an den Häusern entlang ein Gehweg mit Bordstein.
  void _gasse(Canvas c, FloorGroup g, Color base, Color alt, bool Function(int, int) isWall, Rng rng) {
    c.drawPath(_area(g.tiles), Paint()..color = shade(alt, -0.4));
    final a = mix(const Color(0xFF7F7B74), pal.fog, 0.14), b = mix(const Color(0xFF5F5C58), pal.fog, 0.14);
    bool weg(int x, int y) {
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          if (isWall(x + dx, y + dy)) return true;
        }
      }
      return false;
    }

    for (final t in g.tiles) {
      if (weg(t.x, t.y)) {
        c.drawRect(Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 1, 1), Paint()..color = b);
        stempel.platten(t, rng, a, b);
      } else {
        stempel.kopfstein(t, rng, base, alt);
      }
    }
    stempel.setze(c);
    // Bordsteine dort, wo Gehweg und Pflaster aneinanderstoßen, davor die Rinne.
    final stein = Paint()..color = mix(const Color(0xFF97938B), pal.fog, 0.12), rinne = Paint()..color = withAlpha(_black, 0.34);
    for (final t in g.tiles) {
      if (!weg(t.x, t.y)) continue;
      final x = t.x.toDouble(), y = t.y.toDouble();
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final nx = t.x + dx, ny = t.y + dy;
        if (isWall(nx, ny) || weg(nx, ny)) continue;
        final kante = switch ((dx, dy)) {
          (1, 0) => Rect.fromLTRB(x + 0.88, y, x + 1, y + 1),
          (-1, 0) => Rect.fromLTRB(x, y, x + 0.12, y + 1),
          (0, 1) => Rect.fromLTRB(x, y + 0.88, x + 1, y + 1),
          _ => Rect.fromLTRB(x, y, x + 1, y + 0.12),
        };
        c
          ..drawRect(kante.shift(Offset(dx * 0.1, dy * 0.1)), rinne)
          ..drawRect(kante, stein);
      }
    }
    // Pfützen, wenn es regnet.
    if (wetter != 'rain') return;
    for (final t in g.tiles) {
      if (weg(t.x, t.y) || !rng.chance(0.07)) continue;
      final rx = 0.3 + rng.nextDouble() * 0.45, ry = rx * (0.4 + rng.nextDouble() * 0.3);
      c.save();
      c.translate(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      c.rotate(rng.nextDouble() * 0.9 - 0.45);
      final rand = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
      c
        ..drawOval(rand.inflate(0.05), Paint()..color = withAlpha(_black, 0.2))
        ..drawOval(rand, Paint()..shader = Gradient.linear(rand.topLeft, rand.bottomRight, const [Color(0xB3657C90), Color(0xA62E3A48)]))
        ..drawOval(Rect.fromCenter(center: Offset(-rx * 0.25, -ry * 0.3), width: rx * 0.9, height: ry * 0.34), Paint()..color = const Color(0x66D3E1EC));
      c.restore();
    }
  }

  void _stone(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    c.drawPath(_area(g.tiles), Paint()..color = shade(alt, -0.45));
    final fill = Paint();
    final korn = Paint();
    for (final t in g.tiles) {
      final rects = <Rect>[];
      final r = Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 1, 1);
      final k = rng.nextInt(4);
      final s = 0.36 + rng.nextDouble() * 0.28;
      if (k == 0) {
        rects.add(r);
      } else if (k == 1) {
        rects
          ..add(Rect.fromLTWH(r.left, r.top, 1, s))
          ..add(Rect.fromLTWH(r.left, r.top + s, 1, 1 - s));
      } else if (k == 2) {
        rects
          ..add(Rect.fromLTWH(r.left, r.top, s, 1))
          ..add(Rect.fromLTWH(r.left + s, r.top, 1 - s, 1));
      } else {
        rects
          ..add(Rect.fromLTWH(r.left, r.top, 1, s))
          ..add(Rect.fromLTWH(r.left, r.top + s, s, 1 - s))
          ..add(Rect.fromLTWH(r.left + s, r.top + s, 1 - s, 1 - s));
      }
      for (final q in rects) {
        final f = mix(shade(base, 0.04), alt, rng.nextDouble() * 0.5);
        final p = q.deflate(0.026);
        final form = RRect.fromRectAndRadius(p, Radius.circular(0.05 + rng.nextDouble() * 0.05));
        fill.shader = Gradient.linear(p.topLeft, p.bottomRight, [shade(f, 0.1), f, shade(f, -0.16)], const [0, 0.45, 1]);
        c.drawRRect(form, fill);
        c.save();
        c.clipRRect(form);
        // Flecken und Körnung, ausgetretene Mitte.
        for (var i = 0; i < 3; i++) {
          korn.color = withAlpha(rng.chance(0.5) ? _white : _black, 0.045);
          c.drawOval(Rect.fromCenter(center: Offset(p.left + p.width * rng.nextDouble(), p.top + p.height * rng.nextDouble()), width: 0.2 + rng.nextDouble() * 0.3, height: 0.12 + rng.nextDouble() * 0.2), korn);
        }
        for (var i = 0; i < 9; i++) {
          korn.color = withAlpha(rng.chance(0.4) ? _white : _black, 0.16);
          c.drawCircle(Offset(p.left + p.width * rng.nextDouble(), p.top + p.height * rng.nextDouble()), 0.007 + rng.nextDouble() * 0.01, korn);
        }
        if (rng.chance(0.18)) {
          final x = p.left + p.width * rng.nextDouble(), y = p.top;
          final riss = Path()
            ..moveTo(x, y)
            ..lineTo(x + (rng.nextDouble() - 0.5) * 0.2, y + p.height * 0.4)
            ..lineTo(x + (rng.nextDouble() - 0.5) * 0.35, y + p.height * 0.75);
          final rp = Paint()
            ..color = withAlpha(_black, 0.4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.012;
          c.drawPath(riss, rp);
          c.drawPath(riss.shift(const Offset(0.012, 0.012)), rp..color = withAlpha(_white, 0.1));
        }
        c.restore();
        _fase(c, p.deflate(0.012), 0.13, 0.3, 0.022);
      }
    }
    _sheen(c, g, 0.03);
  }

  /// Geschliffener Terrazzo mit bunten Splittern und Messingfugen.
  void _terrazzo(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final splitter = [shade(base, 0.32), shade(alt, -0.25), mix(base, pal.accent, 0.4), mix(base, pal.trim, 0.34), shade(alt, 0.1)];
    final fill = Paint();
    final fuge = Paint()
      ..color = withAlpha(mix(const Color(0xFFC9A25A), alt, 0.25), 0.75)
      ..strokeWidth = 0.022;
    for (final t in g.tiles) {
      final o = Offset(t.x.toDouble(), t.y.toDouble());
      // Platten aus zwei mal zwei Kacheln, leicht verschieden getönt.
      final hell = (t.x ~/ 2 + t.y ~/ 2).isEven;
      c.drawRect(o & const Size(1, 1), fill..color = hell ? shade(base, 0.05) : shade(base, -0.05));
      for (var i = 0; i < 46; i++) {
        final m = o + Offset(rng.nextDouble(), rng.nextDouble());
        final r = 0.008 + rng.nextDouble() * rng.nextDouble() * 0.034;
        final w = rng.nextDouble() * math.pi;
        final stein = Path();
        for (var e = 0; e < 4; e++) {
          final q = m + Offset(math.cos(w + e * 1.57), math.sin(w + e * 1.57)) * (r * (0.7 + rng.nextDouble() * 0.6));
          e == 0 ? stein.moveTo(q.dx, q.dy) : stein.lineTo(q.dx, q.dy);
        }
        c.drawPath(stein..close(), fill..color = withAlpha(splitter[rng.nextInt(splitter.length)], 0.72));
      }
      if (t.x.isEven) c.drawLine(o, o + const Offset(0, 1), fuge);
      if (t.y.isEven) c.drawLine(o, o + const Offset(1, 0), fuge);
    }
    _sheen(c, g, 0.09);
  }

  /// Eingelegtes Sonnenbild mit Palme und Wellen, wo im Raum am meisten Platz
  /// ist: das Zeichen des Hauses in Messing und buntem Stein.
  void _emblem(Canvas c, FloorGroup g, Map<Pt, PropDef> props, Color base, Color alt) {
    final kacheln = g.tiles.toSet();
    var m = Offset.zero, r = 0.0;
    for (final t in g.tiles) {
      for (final mitte in [Offset(t.x + 0.5, t.y + 0.5), Offset(t.x + 1.0, t.y + 1.0)]) {
        var frei = 2.2;
        for (var y = t.y - 3; y <= t.y + 4; y++) {
          for (var x = t.x - 3; x <= t.x + 4; x++) {
            if (kacheln.contains(Pt(x, y)) && !props.containsKey(Pt(x, y))) continue;
            final dx = math.max(0.0, math.max(x - mitte.dx, mitte.dx - x - 1)), dy = math.max(0.0, math.max(y - mitte.dy, mitte.dy - y - 1));
            frei = math.min(frei, math.sqrt(dx * dx + dy * dy));
          }
        }
        if (frei > r + 0.01) (m, r) = (mitte, frei);
      }
    }
    r -= 0.12;
    if (r < 1.2) return;
    final messing = mix(const Color(0xFFD0A65A), alt, 0.12);
    final p = Paint(), linie = Paint()
      ..color = messing
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.05;
    c.save();
    c.translate(m.dx, m.dy);
    // „Oben“ ist auf dem Bildschirm die Diagonale der Bodenebene.
    c.rotate(-math.pi / 4);
    c.drawCircle(Offset.zero, r, p..color = shade(mix(pal.accent, alt, 0.55), -0.2));
    for (var i = 0; i < 24; i++) {
      final a = i * math.pi / 12;
      c.drawPath(
        Path()
          ..moveTo(math.cos(a) * r * 0.82, math.sin(a) * r * 0.82)
          ..lineTo(math.cos(a + 0.09) * r * 0.97, math.sin(a + 0.09) * r * 0.97)
          ..lineTo(math.cos(a + 0.18) * r * 0.82, math.sin(a + 0.18) * r * 0.82)
          ..close(),
        p..color = i.isEven ? messing : shade(base, 0.2),
      );
    }
    final innen = r * 0.8;
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: innen)));
    c.drawCircle(Offset.zero, innen, p..color = mix(const Color(0xFF3A2A5C), alt, 0.2));
    // Sonne in Streifen, wie auf dem Schild am Haus.
    final sonne = Offset(innen * 0.1, innen * 0.12);
    for (final (k, f) in const [(0.66, Color(0xFFE2708A)), (0.52, Color(0xFFEE9A6C)), (0.37, Color(0xFFF6C978))]) {
      c.drawCircle(sonne, innen * k, p..color = mix(f, alt, 0.14));
    }
    c.drawRect(Rect.fromLTRB(-innen, innen * 0.34, innen, innen), p..color = mix(const Color(0xFF2C8E96), alt, 0.18));
    for (var i = 0; i < 3; i++) {
      final y = innen * (0.42 + i * 0.17);
      final welle = Path()..moveTo(-innen, y);
      for (var k = 0; k < 8; k++) {
        final x = -innen + (k + 1) * innen / 4;
        welle.quadraticBezierTo(x - innen / 8, y + (k.isEven ? -0.09 : 0.09), x, y);
      }
      c.drawPath(welle, linie..color = mix(const Color(0xFFBFE6DF), alt, 0.1));
    }
    linie.color = messing;
    // Palme: gebogener Stamm und sechs Wedel.
    final krone = Offset(-innen * 0.26, -innen * 0.42);
    final dunkel = p..color = mix(const Color(0xFF17323A), alt, 0.08);
    c.drawPath(
      Path()
        ..moveTo(-innen * 0.5, innen * 0.48)
        ..quadraticBezierTo(-innen * 0.44, 0, krone.dx - 0.03, krone.dy)
        ..lineTo(krone.dx + 0.05, krone.dy)
        ..quadraticBezierTo(-innen * 0.34, 0, -innen * 0.36, innen * 0.48)
        ..close(),
      dunkel,
    );
    for (final (dx, dy) in const [(-0.52, 0.12), (-0.42, -0.24), (-0.06, -0.42), (0.36, -0.3), (0.52, 0.06), (0.26, 0.3)]) {
      final e = krone + Offset(dx, dy) * innen, q = krone + Offset(dx * 0.5, dy * 0.5 - 0.22) * innen;
      c.drawPath(
        Path()
          ..moveTo(krone.dx, krone.dy)
          ..quadraticBezierTo(q.dx, q.dy, e.dx, e.dy)
          ..quadraticBezierTo(q.dx, q.dy + innen * 0.2, krone.dx, krone.dy)
          ..close(),
        dunkel,
      );
    }
    c.restore();
    c.drawCircle(Offset.zero, innen, linie);
    c.drawCircle(Offset.zero, r, linie..strokeWidth = 0.07);
    c.restore();
  }

  /// Fußmatte hinter einer Haustür, quer vor der Schwelle bei ([dx], [dy]).
  void fussmatte(Canvas c, Pt t, int dx, int dy) {
    final m = Offset(t.x + 0.5 + dx * 0.14, t.y + 0.5 + dy * 0.14);
    final r = Rect.fromCenter(center: m, width: dx == 0 ? 0.84 : 0.54, height: dx == 0 ? 0.54 : 0.84);
    const kokos = Color(0xFF8A6A42);
    c.drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.03, 0.03)), const Radius.circular(0.03)), Paint()..color = withAlpha(_black, 0.4));
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.03)), Paint()..color = const Color(0xFF3B2C22));
    c.drawRect(r.deflate(0.05), Paint()..color = kokos);
    final faser = Paint()..strokeWidth = 0.012;
    final rng = Rng(t.x * 53 + t.y * 17 + 3);
    for (var i = 0; i < 70; i++) {
      final o = Offset(r.left + 0.06 + rng.nextDouble() * (r.width - 0.12), r.top + 0.06 + rng.nextDouble() * (r.height - 0.12));
      c.drawLine(o, o.translate(0.03, 0.012), faser..color = withAlpha(shade(kokos, rng.chance(0.5) ? 0.3 : -0.35), 0.7));
    }
  }

  void _metal(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final tread = Paint()..color = shade(base, 0.12);
    final tread2 = Paint()..color = withAlpha(_black, 0.25);
    for (final t in g.tiles) {
      for (var j = 0; j < 4; j++) {
        for (var i = 0; i < 4; i++) {
          final cx = t.x + (i + 0.5) / 4, cy = t.y + (j + 0.5) / 4;
          c.save();
          c.translate(cx, cy);
          c.rotate((i + j).isEven ? math.pi / 4 : -math.pi / 4);
          final r = Rect.fromCenter(center: Offset.zero, width: 0.15, height: 0.04);
          c.drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.01, 0.012)), const Radius.circular(0.02)), tread2);
          c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.02)), tread);
          c.restore();
        }
      }
    }
    final seam = Paint()
      ..color = withAlpha(_black, 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.02;
    final rivet = Paint()..color = shade(base, 0.25);
    for (final t in g.tiles) {
      if (t.x.isEven && t.y.isEven) {
        final r = Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 2, 2);
        c.drawRect(r, seam);
        for (final o in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight]) {
          c.drawCircle(o + const Offset(0.08, 0.08), 0.025, rivet);
        }
      }
    }
    _sheen(c, g, 0.06);
  }

  void _linoleum(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final altPaint = Paint()..color = mix(base, alt, 0.5);
    final speck = Paint();
    final line = Paint()
      ..color = withAlpha(_black, 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.012;
    for (final t in g.tiles) {
      final r = Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 1, 1);
      if ((t.x + t.y).isOdd) c.drawRect(r, altPaint);
      c.drawRect(r, line);
      for (var i = 0; i < 7; i++) {
        speck.color = withAlpha(rng.chance(0.5) ? _white : _black, 0.12);
        c.drawCircle(Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble()), 0.012 + rng.nextDouble() * 0.015, speck);
      }
    }
    _sheen(c, g, 0.05);
  }

  void _grass(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    for (final t in g.tiles) {
      if (!rng.chance(0.55)) continue;
      weicherFleck(
        c,
        Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble()),
        0.5 + rng.nextDouble() * 0.7,
        0.4 + rng.nextDouble() * 0.4,
        rng.nextDouble(),
        rng.chance(0.5) ? shade(base, 0.2) : shade(alt, -0.1),
        0.42,
      );
    }
    final blade = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.018
      ..strokeCap = StrokeCap.round;
    for (final t in g.tiles) {
      for (var i = 0; i < 22; i++) {
        final x = t.x + rng.nextDouble(), y = t.y + rng.nextDouble();
        final l = 0.05 + rng.nextDouble() * 0.07;
        blade.color = withAlpha(rng.chance(0.5) ? shade(base, 0.28) : shade(alt, -0.2), 0.6);
        // „Nach oben“ auf dem Bildschirm = Welt-Richtung (−1, −1).
        c.drawLine(Offset(x, y), Offset(x - l + rng.nextDouble() * 0.03, y - l), blade);
      }
      if (rng.chance(0.12)) {
        final fl = Paint()..color = rng.chance(0.5) ? const Color(0xCCE8E0C8) : const Color(0xCCD9B44A);
        c.drawCircle(Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble()), 0.03, fl);
      }
    }
  }

  void _gravel(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final p = Paint();
    for (final t in g.tiles) {
      for (var i = 0; i < 34; i++) {
        final r = 0.018 + rng.nextDouble() * 0.03;
        p.color = withAlpha(rng.chance(0.5) ? shade(base, 0.25) : shade(alt, -0.2), 0.75);
        c.drawOval(Rect.fromCenter(center: Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble()), width: r * 2, height: r * 1.5), p);
      }
    }
  }

  void _asphalt(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final p = Paint();
    for (final t in g.tiles) {
      for (var i = 0; i < 20; i++) {
        p.color = withAlpha(rng.chance(0.5) ? _white : _black, 0.08 + rng.nextDouble() * 0.08);
        c.drawCircle(Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble()), 0.01 + rng.nextDouble() * 0.012, p);
      }
      if (rng.chance(0.08)) {
        p.color = withAlpha(_black, 0.22);
        c.drawOval(Rect.fromCenter(center: Offset(t.x + 0.5, t.y + 0.5), width: 0.7, height: 0.45), p);
      }
      if (rng.chance(0.1)) {
        final crack = Paint()
          ..color = withAlpha(_black, 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.015;
        final path = Path()..moveTo(t.x + rng.nextDouble(), t.y.toDouble());
        for (var k = 1; k <= 3; k++) {
          path.lineTo(t.x + rng.nextDouble(), t.y + k / 3);
        }
        c.drawPath(path, crack);
      }
    }
    final room = g.room;
    if (room != null && room.outdoor && room.w >= 4 && room.h >= 3) {
      final line = Paint()
        ..color = withAlpha(const Color(0xFFE8E4D6), 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.06;
      for (var x = room.x + 1; x < room.x + room.w; x += 2) {
        c.drawLine(Offset(x.toDouble(), room.y + 0.15), Offset(x.toDouble(), room.y + 1.7), line);
      }
    }
  }

  void _snow(Canvas c, FloorGroup g, Color base, Color alt, Rng rng) {
    final p = Paint()..color = const Color(0xE6FFFFFF);
    for (final t in g.tiles) {
      Offset ort() => Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      // Verwehungen wie in der Kulisse: heller Rücken, blauer Schatten dahinter.
      if (rng.chance(0.45)) {
        final m = ort();
        final l = 0.6 + rng.nextDouble() * 0.9, b = 0.15 + rng.nextDouble() * 0.18;
        final wind = -0.62 + rng.nextDouble() * 0.3;
        weicherFleck(c, m + const Offset(0.12, 0.14), l, b, wind, const Color(0xFF7088AE), 0.32);
        weicherFleck(c, m, l * 0.94, b * 0.85, wind, _white, 0.6);
      }
      for (var i = 0; i < 4; i++) {
        c.drawCircle(ort(), 0.008 + rng.nextDouble() * 0.008, p);
      }
    }
  }

  // --- Licht & Schatten -----------------------------------------------------

  Rect _bounds(FloorGroup g) {
    var l = double.infinity, t = double.infinity, r = -double.infinity, b = -double.infinity;
    for (final p in g.tiles) {
      l = math.min(l, p.x.toDouble());
      t = math.min(t, p.y.toDouble());
      r = math.max(r, p.x + 1.0);
      b = math.max(b, p.y + 1.0);
    }
    return Rect.fromLTRB(l, t, r, b);
  }

  void _sheen(Canvas c, FloorGroup g, double a) {
    final b = _bounds(g);
    c.drawRect(
      b,
      Paint()
        ..shader = Gradient.linear(
          b.topLeft,
          b.bottomRight,
          [withAlpha(_white, a), withAlpha(_white, 0), withAlpha(_white, a * 0.6), withAlpha(_white, 0)],
          const [0.0, 0.35, 0.6, 1.0],
        ),
    );
  }

  static const _duenne = {'schildchen', 'drahtbaum'};

  void _ambientOcclusion(Canvas c, FloorGroup g, bool Function(int, int) isWall, Map<Pt, PropDef> props) {
    final tileSet = g.tiles.toSet();
    final aoCol = g.style == 'snow' ? const Color(0xFF2A3B5A) : _black;
    final strong = g.outdoor ? 0.22 : 0.42;
    final gerichtet = g.outdoor || g.lampen.isNotEmpty;
    final kaesten = <Kasten>[];
    for (final t in g.tiles) {
      final x = t.x.toDouble(), y = t.y.toDouble();
      if (isWall(t.x, t.y - 1) && !tileSet.contains(Pt(t.x, t.y - 1))) {
        c.drawRect(
          Rect.fromLTWH(x, y, 1, 0.5),
          Paint()..shader = Gradient.linear(Offset(x, y), Offset(x, y + 0.5), [withAlpha(aoCol, strong), withAlpha(aoCol, 0)]),
        );
      }
      if (isWall(t.x - 1, t.y) && !tileSet.contains(Pt(t.x - 1, t.y))) {
        c.drawRect(
          Rect.fromLTWH(x, y, 0.5, 1),
          Paint()..shader = Gradient.linear(Offset(x, y), Offset(x + 0.5, y), [withAlpha(aoCol, strong), withAlpha(aoCol, 0)]),
        );
      }
      if (isWall(t.x, t.y + 1)) {
        c.drawRect(
          Rect.fromLTWH(x, y + 0.75, 1, 0.25),
          Paint()..shader = Gradient.linear(Offset(x, y + 1), Offset(x, y + 0.75), [withAlpha(aoCol, strong * 0.45), withAlpha(aoCol, 0)]),
        );
      }
      if (isWall(t.x + 1, t.y)) {
        c.drawRect(
          Rect.fromLTWH(x + 0.75, y, 0.25, 1),
          Paint()..shader = Gradient.linear(Offset(x + 1, y), Offset(x + 0.75, y), [withAlpha(aoCol, strong * 0.45), withAlpha(aoCol, 0)]),
        );
      }
      final prop = props[t];
      if (prop != null && prop.spec.blocks && !(prop.gestalt?.startsWith('stadt_') ?? false)) {
        // Weicher Kontaktschatten; mit Lampen kommt ihr Schlagschatten dazu.
        final h = prop.hoehe;
        final weit = gerichtet ? 0.03 : (0.05 + h * 0.09).clamp(0.05, 0.22);
        // Ein Pfosten mit einem Schild oder ein Baum aus Draht wirft keinen Schatten wie eine Kiste.
        final duenn = _duenne.contains(prop.gestalt);
        if (!prop.spec.light && !duenn) kaesten.add((flaeche: Rect.fromLTRB(x + 0.12, y + 0.12, x + 0.88, y + 0.88), hoehe: h));
        final form = duenn ? RRect.fromRectAndRadius(Rect.fromLTRB(x + 0.34, y + 0.4, x + 0.72, y + 0.72), const Radius.circular(0.14)) : RRect.fromRectAndRadius(Rect.fromLTRB(x + 0.06, y + 0.06, x + 0.94 + weit, y + 0.94 + weit), const Radius.circular(0.12));
        c.drawRRect(
          form,
          Paint()
            ..color = withAlpha(_black, h >= 1.2 ? 0.46 : 0.38)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.09),
        );
      }
    }
    if (kaesten.isEmpty) return;
    if (g.outdoor) moebelMondSchatten(c, kaesten, 0.34);
    for (final l in g.lampen) {
      moebelSchatten(c, kaesten, l, 0.74 / (0.7 + 0.3 * g.lampen.length));
    }
  }

  // --- Dekor (begehbar) -----------------------------------------------------

  /// Flache Natursteine im Rasen entlang der [wege], an den Ecken abgerundet.
  /// Wo Wege zusammenlaufen, liegt nur ein Stein.
  void trittsteine(Canvas c, Iterable<List<Offset>> wege) {
    final linien = Path();
    for (final weg in wege) {
      linien.moveTo(weg.first.dx, weg.first.dy);
      for (var i = 1; i < weg.length - 1; i++) {
        final a = weg[i], b = (a + weg[i + 1]) / 2;
        linien.quadraticBezierTo(a.dx, a.dy, b.dx, b.dy);
      }
      linien.lineTo(weg.last.dx, weg.last.dy);
    }
    final rng = Rng(7919);
    final liegt = <Offset>[];
    final halm = Paint()
      ..strokeWidth = 0.018
      ..strokeCap = StrokeCap.round;
    for (final m in linien.computeMetrics()) {
      for (var s = 0.05; s < m.length; s += 0.52 + rng.nextDouble() * 0.12) {
        final t = m.getTangentForOffset(s)!;
        final quer = Offset(-t.vector.dy, t.vector.dx) * ((rng.nextDouble() - 0.5) * 0.18);
        final o = t.position + quer;
        if (liegt.any((l) => (l - o).distance < 0.4)) continue;
        liegt.add(o);
        final breit = 0.19 + rng.nextDouble() * 0.07, dreh = rng.nextDouble() * 6.28;
        final ecken = [
          for (var k = 0; k < 8; k++)
            Offset.fromDirection(dreh + k * 0.785, breit * (0.84 + rng.nextDouble() * 0.26)),
        ];
        Path stein(double f, Offset v) {
          final p = Path();
          for (var k = 0; k < 8; k++) {
            final a = o + v + ecken[k] * f, b = o + v + ecken[(k + 1) % 8] * f;
            final mitte = (a + b) / 2;
            k == 0 ? p.moveTo(mitte.dx, mitte.dy) : null;
            final d = o + v + ecken[(k + 2) % 8] * f;
            p.quadraticBezierTo(b.dx, b.dy, (b.dx + d.dx) / 2, (b.dy + d.dy) / 2);
          }
          return p..close();
        }

        final grau = mix(mix(const Color(0xFF8C877C), pal.fog, 0.12), rng.chance(0.5) ? const Color(0xFF6F6B66) : const Color(0xFF9A9178), rng.nextDouble() * 0.5);
        c.drawPath(stein(1.14, const Offset(0.035, 0.035)), Paint()..color = withAlpha(_black, 0.34));
        c.drawPath(stein(1, Offset.zero), Paint()..color = shade(grau, -0.3));
        c.drawPath(stein(0.93, const Offset(-0.018, -0.018)), Paint()..color = grau);
        c.drawPath(stein(0.6, const Offset(-0.04, -0.04)), Paint()..color = withAlpha(shade(grau, 0.22), 0.5));
        for (var k = 0; k < 4; k++) {
          final h = o + Offset.fromDirection(rng.nextDouble() * 6.28, breit * 1.02);
          halm.color = withAlpha(rng.chance(0.5) ? const Color(0xFF4E7A3C) : const Color(0xFF2C4A22), 0.85);
          c.drawLine(h, h + Offset(-0.05 - rng.nextDouble() * 0.04, -0.07 - rng.nextDouble() * 0.03), halm);
        }
      }
    }
  }

  /// Konfetti und ein paar Luftschlangen auf dem Boden eines Festsaals.
  void konfetti(Canvas c, List<Pt> kacheln, Rng rng) {
    const farben = [Color(0xFFD9564C), Color(0xFFEBC05A), Color(0xFF58B0A6), Color(0xFF9A80CC), Color(0xFFF1E6CC)];
    final p = Paint();
    for (final t in kacheln) {
      final dicht = rng.chance(0.3) ? 11 : 4;
      for (var i = 0; i < dicht; i++) {
        final m = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble());
        p.color = withAlpha(farben[rng.nextInt(farben.length)], 0.85);
        c.save();
        c.translate(m.dx, m.dy);
        c.rotate(rng.nextDouble() * math.pi);
        c.drawRect(Rect.fromCenter(center: Offset.zero, width: 0.05, height: 0.03), p);
        c.restore();
      }
      if (!rng.chance(0.1)) continue;
      // Luftschlange: eine lose Spirale aus Papier.
      final m = Offset(t.x + 0.3 + rng.nextDouble() * 0.4, t.y + 0.3 + rng.nextDouble() * 0.4);
      final w = rng.nextDouble() * math.pi, zug = Offset(math.cos(w), math.sin(w)) * 0.5;
      final linie = Path();
      for (var i = 0; i <= 40; i++) {
        final a = i * 0.5, q = m + zug * (i / 40 - 0.5) + Offset(math.cos(a), math.sin(a)) * 0.09;
        i == 0 ? linie.moveTo(q.dx, q.dy) : linie.lineTo(q.dx, q.dy);
      }
      c.drawPath(linie.shift(const Offset(0.02, 0.02)), Paint()
        ..color = withAlpha(_black, 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.03);
      c.drawPath(linie, Paint()
        ..color = farben[rng.nextInt(farben.length)]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.028);
    }
  }

  /// Borte aus Rauten und ein Feld aus kleinen Blüten für die großen Teppiche
  /// der Festsäle: Von ihnen sieht man vor allem den Rand.
  void _teppichmuster(Canvas c, Rect r, Color col) {
    const gold = Color(0xFFC9A24C), hell = Color(0xFFE6D5AE);
    final innen = r.deflate(0.52);
    c.drawPath(
      verschneide(PathOperation.difference, Path()..addRect(r.deflate(0.26)), Path()..addRect(innen)),
      Paint()..color = shade(col, -0.34),
    );
    c.drawRect(innen, Paint()
      ..color = withAlpha(gold, 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.025);
    final p = Paint();
    void raute(Offset m, double g, Color f) => c.drawPath(Path()..addPolygon([m.translate(0, -g), m.translate(g, 0), m.translate(0, g), m.translate(-g, 0)], true), p..color = f);
    final band = r.deflate(0.39);
    void borte(Offset a, Offset b) {
      final n = ((b - a).distance / 0.34).round();
      for (var i = 0; i < n; i++) {
        final m = Offset.lerp(a, b, i / n)!;
        raute(m, 0.095, withAlpha(i.isEven ? gold : hell, 0.85));
        raute(m, 0.045, shade(col, i.isEven ? -0.3 : 0.05));
      }
    }

    borte(band.topLeft, band.topRight);
    borte(band.topRight, band.bottomRight);
    borte(band.bottomRight, band.bottomLeft);
    borte(band.bottomLeft, band.topLeft);
    // Feld: versetzte Blüten aus vier Blättern.
    final feld = innen.deflate(0.2);
    final nx = math.max(1, (feld.width / 0.5).round()), ny = math.max(1, (feld.height / 0.5).round());
    for (var y = 0; y <= ny; y++) {
      for (var x = 0; x <= nx; x++) {
        final m = Offset(feld.left + feld.width * x / nx, feld.top + feld.height * y / ny);
        if ((x + y).isEven) {
          for (final o in const [Offset(0.055, 0), Offset(-0.055, 0), Offset(0, 0.055), Offset(0, -0.055)]) {
            c.drawCircle(m + o, 0.04, p..color = withAlpha(hell, 0.5));
          }
          c.drawCircle(m, 0.026, p..color = gold);
        } else {
          raute(m, 0.05, withAlpha(gold, 0.45));
        }
      }
    }
  }

  /// Teppich über [feld] (ganze Kacheln): einzeln eine Brücke, in Reihe ein
  /// durchgehender Läufer mit Medaillons.
  void teppich(Canvas c, Rect feld, [Color? farbe]) {
    final col = farbe ?? mix(pal.danger, const Color(0xFF5A1E26), 0.55);
    final garn = farbe == null ? pal.trim : const Color(0xFFC9A24C);
    final laengs = feld.width >= feld.height;
    final schmal = math.min(feld.width, feld.height) <= 1;
    final lang = math.max(feld.width, feld.height) > 1;
    final r = lang
        ? Rect.fromLTRB(feld.left - (laengs ? 0.1 : (schmal ? 0.02 : 0.1)), feld.top - (laengs ? (schmal ? 0.02 : 0.1) : 0.1), feld.right + (laengs ? 0.1 : (schmal ? 0.02 : 0.1)),
            feld.bottom + (laengs ? (schmal ? 0.02 : 0.1) : 0.1))
        : Rect.fromLTRB(feld.left - 0.35, feld.top - 0.15, feld.right + 0.35, feld.bottom + 0.15);
    c.drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.04, 0.04)), const Radius.circular(0.04)), Paint()..color = withAlpha(_black, 0.35));
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.04)), Paint()..color = shade(col, -0.25));
    c.drawRect(r.deflate(0.1), Paint()..color = col);
    final gold = Paint()
      ..color = withAlpha(garn, 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.035;
    c.drawRect(r.deflate(0.14), gold);
    c.drawRect(r.deflate(0.24), gold..strokeWidth = 0.015);
    if (farbe != null) _teppichmuster(c, r, col);
    // Medaillons längs der Mitte, dazwischen kleine Blüten
    final strecke = (laengs ? r.width : r.height) - 0.6, quer = (laengs ? r.height : r.width) / 2 - 0.3;
    final n = math.max(1, (strecke / 1.25).floor());
    final hl = math.min(0.42, strecke / n / 2 - 0.04), hq = math.min(math.min(0.32, quer), hl * 0.8);
    for (var i = 0; i < n; i++) {
      final s = (laengs ? r.left : r.top) + 0.3 + strecke * (i + 0.5) / n;
      final m = laengs ? Offset(s, r.center.dy) : Offset(r.center.dx, s);
      final (dx, dy) = laengs ? (hl, hq) : (hq, hl);
      final med = Path()..addPolygon([m.translate(0, -dy), m.translate(dx, 0), m.translate(0, dy), m.translate(-dx, 0)], true);
      c.drawPath(med, Paint()..color = withAlpha(garn, 0.35));
      c.drawPath(med, gold..strokeWidth = 0.02);
      c.drawPath(Path()..addPolygon([m.translate(0, -dy * 0.55), m.translate(dx * 0.55, 0), m.translate(0, dy * 0.55), m.translate(-dx * 0.55, 0)], true), Paint()..color = shade(col, -0.3));
      c.drawCircle(m, 0.08, Paint()..color = withAlpha(garn, 0.6));
      if (i > 0) {
        final z = laengs ? m.translate(-strecke / n / 2, 0) : m.translate(0, -strecke / n / 2);
        c.drawCircle(z, 0.05, Paint()..color = withAlpha(garn, 0.45));
      }
    }
    // Fransen an den Enden
    final fr = Paint()
      ..color = withAlpha(const Color(0xFFE8DCC0), 0.7)
      ..strokeWidth = 0.012;
    final anzahl = ((laengs ? r.height : r.width) / 0.11).round();
    for (var i = 0; i <= anzahl; i++) {
      if (laengs) {
        final y = r.top + r.height * i / anzahl;
        c.drawLine(Offset(r.left, y), Offset(r.left - 0.07, y), fr);
        c.drawLine(Offset(r.right, y), Offset(r.right + 0.07, y), fr);
      } else {
        final x = r.left + r.width * i / anzahl;
        c.drawLine(Offset(x, r.top), Offset(x, r.top - 0.07), fr);
        c.drawLine(Offset(x, r.bottom), Offset(x, r.bottom + 0.07), fr);
      }
    }
  }

  /// Der Bouleplatz im Stadtpark: geharkter Kies zwischen Eichenbalken, der Wurfkreis, vom letzten Spiel noch ein paar Spuren.
  void _bouleplatz(Canvas c, double mx, double my, Rng rng) {
    final feld = Rect.fromCenter(center: Offset(mx, my), width: 5.5, height: 1.7);
    final kies = mix(const Color(0xFFC4AA80), pal.fog, 0.12), holz = mix(const Color(0xFF7C5634), pal.fog, 0.1);
    c
      ..drawRect(feld.inflate(0.11).shift(const Offset(0.05, 0.05)), Paint()..color = withAlpha(_black, 0.35))
      ..drawRect(feld.inflate(0.11), Paint()..color = shade(holz, -0.2))
      ..drawRect(feld.inflate(0.09), Paint()..color = holz)
      ..drawRect(feld, Paint()..color = shade(kies, -0.25))
      ..drawRect(Rect.fromLTRB(feld.left + 0.05, feld.top + 0.05, feld.right, feld.bottom), Paint()..color = kies)
      ..save()
      ..clipRect(feld);
    for (var i = 0; i < 260; i++) {
      final o = Offset(feld.left + rng.nextDouble() * feld.width, feld.top + rng.nextDouble() * feld.height);
      c.drawCircle(o, 0.008 + rng.nextDouble() * 0.017, Paint()..color = i.isEven ? shade(kies, -0.28) : shade(kies, 0.3));
    }
    // Der Rechen zieht seine Linien immer gleich, die Kugeln ihre nicht.
    for (var i = 0; i < 9; i++) {
      final y = feld.top + 0.12 + i * 0.18;
      c.drawLine(Offset(feld.left, y), Offset(feld.right, y), Paint()..color = withAlpha(shade(kies, -0.3), 0.22)..strokeWidth = 0.02);
    }
    final spur = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.035
      ..strokeCap = StrokeCap.round
      ..color = withAlpha(shade(kies, -0.42), 0.5);
    for (final (ab, bis, hoch) in const [(1.4, 4.1, 0.5), (1.9, 4.5, 0.95), (1.6, 3.7, 1.2)]) {
      c.drawPath(Path()..moveTo(feld.left + ab, feld.top + 0.85)..quadraticBezierTo(feld.left + (ab + bis) / 2, feld.top + hoch, feld.left + bis, feld.top + hoch + 0.12), spur);
    }
    c
      ..drawCircle(Offset(feld.left + 0.55, my), 0.26, spur..strokeWidth = 0.045)
      ..restore();
    // Fünf Kugeln und das Schweinchen liegen noch da.
    for (final (u, v, f, r) in const [(4.1, 0.62, Color(0xFFD9A441), 0.075), (4.5, 1.07, Color(0xFF6D8296), 0.075), (3.7, 1.32, Color(0xFFD9A441), 0.075), (4.24, 0.98, Color(0xFFF28DA0), 0.045)]) {
      final o = Offset(feld.left + u, feld.top + v);
      c
        ..drawCircle(o.translate(0.03, 0.03), r, Paint()..color = withAlpha(_black, 0.4))
        ..drawCircle(o, r, Paint()..color = f)
        ..drawCircle(o.translate(-r * 0.3, -r * 0.3), r * 0.35, Paint()..color = withAlpha(_white, 0.7));
    }
  }

  void paintDecor(Canvas c, PropDef p, Rng rng) {
    final x = p.x.toDouble(), y = p.y.toDouble();
    final custom = parseHex(p.color);
    switch (p.type) {
      case 'bloodstain':
        final col = custom ?? shade(pal.danger, -0.45);
        final paint = Paint()..color = withAlpha(col, 0.88);
        c.drawOval(Rect.fromCenter(center: Offset(x + 0.5, y + 0.5), width: 0.55, height: 0.42), paint);
        for (var i = 0; i < 9; i++) {
          final a = rng.nextDouble() * math.pi * 2;
          final d = 0.25 + rng.nextDouble() * 0.25;
          final rr = 0.02 + rng.nextDouble() * 0.06;
          c.drawCircle(Offset(x + 0.5 + math.cos(a) * d, y + 0.5 + math.sin(a) * d), rr, paint);
        }
        c.drawOval(
          Rect.fromCenter(center: Offset(x + 0.45, y + 0.45), width: 0.18, height: 0.1),
          Paint()..color = withAlpha(_white, 0.12),
        );
      case 'puddle' when p.gestalt == 'vier_loecher':
        // Ein helles Quadrat, auf das nie Schnee fiel, und vier leere Dübel.
        final feld = Rect.fromLTRB(x + 0.16, y + 0.16, x + 0.84, y + 0.84);
        c
          ..drawRRect(RRect.fromRectAndRadius(feld.inflate(0.08), const Radius.circular(0.1)), Paint()..color = withAlpha(_white, 0.55))
          ..drawRect(feld, Paint()..color = const Color(0xFF6D6A66));
        for (final (u, v) in const [(0.27, 0.27), (0.73, 0.27), (0.27, 0.73), (0.73, 0.73)]) {
          final m = Offset(x + u, y + v);
          c
            ..drawCircle(m, 0.075, Paint()..color = const Color(0xFFB08A3C))
            ..drawCircle(m, 0.05, Paint()..color = const Color(0xFF15161A));
        }
      case 'puddle' when p.gestalt == 'stadt_boule':
        _bouleplatz(c, x + 0.5, y + 1, rng);
      case 'papers':
        for (var i = 0; i < 4; i++) {
          c.save();
          c.translate(x + 0.25 + rng.nextDouble() * 0.5, y + 0.25 + rng.nextDouble() * 0.5);
          c.rotate(rng.nextDouble() * math.pi);
          final r = Rect.fromCenter(center: Offset.zero, width: 0.26, height: 0.34);
          c.drawRect(r.shift(const Offset(0.015, 0.015)), Paint()..color = withAlpha(_black, 0.3));
          c.drawRect(r, Paint()..color = custom ?? const Color(0xFFE9E2CF));
          final ln = Paint()
            ..color = withAlpha(const Color(0xFF3A3A48), 0.45)
            ..strokeWidth = 0.01;
          for (var k = 0; k < 5; k++) {
            final ly = r.top + 0.06 + k * 0.05;
            c.drawLine(Offset(r.left + 0.04, ly), Offset(r.right - 0.04 - (k == 4 ? 0.08 : 0), ly), ln);
          }
          c.restore();
        }
      case 'party_ascheneimer':
        // Von oben: Blechrand, graue Asche und der umgelegte Henkel, alles flach.
        final ctr = Offset(x + 0.5, y + 0.5);
        c.drawCircle(ctr.translate(0.03, 0.03), 0.22, Paint()..color = withAlpha(_black, 0.3));
        c.drawCircle(ctr, 0.2, Paint()..color = const Color(0xFF55575C));
        c.drawCircle(ctr, 0.16, Paint()..color = const Color(0xFF8C8A86));
        for (var i = 0; i < 5; i++) {
          final a = rng.nextDouble() * math.pi * 2;
          final d = rng.nextDouble() * 0.1;
          c.drawCircle(ctr.translate(math.cos(a) * d, math.sin(a) * d), 0.02 + rng.nextDouble() * 0.02, Paint()..color = const Color(0xFF6E6C69));
        }
        c.drawArc(
          Rect.fromCircle(center: ctr, radius: 0.26),
          math.pi * 0.15,
          math.pi * 0.7,
          false,
          Paint()
            ..color = const Color(0xFF3A3B3F)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.025,
        );
      case 'puddle':
        final col = custom ?? mix(const Color(0xFF243246), pal.fog, 0.3);
        final path = Path()
          ..addOval(Rect.fromCenter(center: Offset(x + 0.45, y + 0.5), width: 0.8, height: 0.55))
          ..addOval(Rect.fromCenter(center: Offset(x + 0.68, y + 0.62), width: 0.45, height: 0.4))
          ..addOval(Rect.fromCenter(center: Offset(x + 0.3, y + 0.3), width: 0.35, height: 0.3));
        c.drawPath(path, Paint()..color = withAlpha(col, 0.85));
        c.drawPath(
          path,
          Paint()
            ..shader = Gradient.linear(Offset(x, y), Offset(x + 1, y + 1), [withAlpha(_white, 0.22), withAlpha(_white, 0), withAlpha(_white, 0.12)], const [0, 0.5, 1]),
        );
        c.drawLine(
          Offset(x + 0.2, y + 0.45),
          Offset(x + 0.55, y + 0.3),
          Paint()
            ..color = withAlpha(_white, 0.3)
            ..strokeWidth = 0.02
            ..strokeCap = StrokeCap.round,
        );
    }
  }
}
