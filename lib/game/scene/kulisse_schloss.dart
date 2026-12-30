import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../../stil/schonung.dart';
import '../iso_math.dart';
import 'iso_pen.dart';
import 'kulisse_burg.dart';
import 'palette.dart';
import 'verteiler.dart';

/// Das Schloss hinter dem Parkplatz (Ebene vor dem Schloss im langen Abend):
/// Seitenflügel mit Treppengiebel, Palas mit Gauben, der hohe Turm in der Ecke
/// und der Ostflügel mit dem Bogen zum Hof. Es steht ganz hinter der Karte
/// (kleineres y), verdeckt also nichts von ihr.
class Schloss {
  Schloss(double x, double y, this.pal) : _x = x, _y = y;

  /// Nullpunkt in Kacheln: linke obere Ecke des Parkplatzes ist (14, 6).
  final double _x, _y;
  final ScenePalette pal;

  static const _licht = Color(0xFFFFC46B), _schiefer = Color(0xFF454E60);

  /// Der hohe Turm: Mitte, Radius, Höhe bis zum Wehrgang.
  static const turmX = 16.6, turmY = -1.3, turmR = 1.45, turmHoch = 8.4;

  /// Bildfläche des ganzen Schlosses in Welt-Bildkoordinaten.
  late final Rect feld = const Rect.fromLTRB(230, -330, 1330, 470).shift(Iso.toScreen(_x, _y));

  /// Steht hier das Schloss, oder läge ein Baum im Bild davor oder dahinter?
  bool verdeckt(int x, int y) {
    final u = x - _x, v = y - _y;
    return v < 5 && u - v >= 6 && u <= 38;
  }

  /// Helle Fenster (Welt-Bildkoordinaten) für den Schein nach dem Nachtlicht.
  final List<({Path form, Offset mitte, double weit})> _fenster = [];
  final List<Offset> _schlote = [];

  late final Picture _bild = () {
    final rec = PictureRecorder();
    _male(Canvas(rec));
    return rec.endRecording();
  }();

  void male(Canvas c) {
    if (c is! Verteiler) return c.drawPicture(_bild);
    // Der Verteiler sucht aus, was hier liegt. Die Fenster zählen nur einmal.
    final fenster = _fenster.length, schlote = _schlote.length;
    _male(c);
    if (fenster > 0) {
      _fenster.length = fenster;
      _schlote.length = schlote;
    }
  }

  void dispose() {
    if (!Schonung.an) _bild.dispose();
  }

  void _male(Canvas c) {
    final rng = Rng(0x7363686c);
    final pen = IsoPen(c, _x, _y);
    final stein = mix(burgstein(pal), const Color(0xFFA08F78), 0.35);
    void turm(double x, double y, double r, double hoch, double dach) {
      final hell = <Offset>[];
      maleRundturm(IsoPen(c, _x + x - 0.5, _y + y - 0.5), pal, rng, r: r, hoch: hoch, schnee: false, dach: dach, helle: hell);
      for (final m in hell) {
        _fenster.add((form: Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 6, height: 19), const Radius.circular(3))), mitte: m, weit: 26));
      }
    }

    // Von hinten nach vorn: schlanker Turm, Seitenflügel, Palas, hoher Turm, Ostflügel.
    turm(23.6, -7.6, 0.95, 8.6, 2.6);
    _fluegel(pen, stein, rng);
    _palas(pen, stein, rng, 18.3, -6.2, 27.4, -1.7, 4.3, 2.5, fenster: 7, reihen: 3, gauben: 4);
    turm(turmX, turmY, turmR, turmHoch, 3.4);
    _palas(pen, stein, rng, 27.6, -5.6, 36.0, -1.7, 2.9, 2.1, fenster: 6, reihen: 2, gauben: 3, bogen: 30.95);
    turm(36.7, -2.2, 1.0, 4.3, 2.2);
  }

  /// Bruchsteinmauer von [x0], [y0] bis [x1], [y1] mit Sockel und Gesims.
  void _mauer(IsoPen pen, Color stein, Rng rng, double x0, double y0, double x1, double y1, double h) {
    pen.box(x0, y0, x1, y1, 0, h, stein, drawTop: false, eastC: shade(stein, -0.38));
    pen.quader(x0, y0, x1, y1, 0, h, stein, rng, lage: 0.24, stein: 0.55);
    pen.box(x0 - 0.06, y0, x1 + 0.08, y1 + 0.1, 0, 0.32, shade(stein, -0.16));
    pen.box(x0 - 0.05, y0, x1 + 0.1, y1 + 0.12, h - 0.16, h, shade(stein, 0.14), eastC: shade(stein, -0.25));
  }

  /// Rundbogenfenster auf der Südseite [v] oder (mit [ost]) der Ostseite.
  void _bogenfenster(IsoPen pen, Color stein, double u, double v, double z, {double b = 0.42, double hoch = 0.78, bool hell = true, bool ost = false}) {
    void auf(void Function() f) => ost ? pen.onSide(v, f) : pen.onFront(v, f);
    Path bogen(double r) => Path()
      ..moveTo(u - b / 2 - r, z - r)
      ..lineTo(u - b / 2 - r, z + hoch - b / 2)
      ..arcTo(Rect.fromCircle(center: Offset(u, z + hoch - b / 2), radius: b / 2 + r), math.pi, -math.pi, false)
      ..lineTo(u + b / 2 + r, z - r)
      ..close();
    auf(() {
      final c = pen.c;
      c.drawPath(bogen(0.09), Paint()..color = shade(stein, ost ? -0.1 : 0.26));
      c.drawPath(bogen(0), Paint()..color = hell ? mix(_licht, const Color(0xFFB9783A), ost ? 0.45 : 0.2) : const Color(0xFF1B2130));
      if (!hell) c.drawPath(bogen(-0.05), Paint()..color = const Color(0xFF2B3650));
      final sprosse = Paint()
        ..color = hell ? const Color(0xCC4A3420) : const Color(0xCC12161F)
        ..strokeWidth = 0.035;
      c.drawLine(Offset(u, z), Offset(u, z + hoch), sprosse);
      c.drawLine(Offset(u - b / 2, z + hoch * 0.52), Offset(u + b / 2, z + hoch * 0.52), sprosse);
      c.drawRect(Rect.fromLTRB(u - b / 2 - 0.14, z - 0.13, u + b / 2 + 0.14, z - 0.05), Paint()..color = shade(stein, ost ? 0 : 0.34));
    });
    if (!hell) return;
    Offset o(double a, double zz) => ost ? pen.p(v, a, zz) : pen.p(a, v, zz);
    final form = Path()..moveTo(o(u - b / 2, z).dx, o(u - b / 2, z).dy);
    for (final (a, zz) in [(u - b / 2, z + hoch - b / 2), (u - b * 0.35, z + hoch - b * 0.14), (u, z + hoch), (u + b * 0.35, z + hoch - b * 0.14), (u + b / 2, z + hoch - b / 2), (u + b / 2, z)]) {
      form.lineTo(o(a, zz).dx, o(a, zz).dy);
    }
    _fenster.add((form: form..close(), mitte: o(u, z + hoch / 2), weit: ost ? 24 : 32));
  }

  /// Dachfläche a–b (Traufe), d–e (First) mit Schieferreihen.
  void _dach(Canvas c, Offset a, Offset b, Offset e, Offset d, Rng rng, {double dunkel = 0}) {
    final form = Path()..addPolygon([a, b, e, d], true);
    final quer = d - a, laengs = b - a;
    final k = (quer.dx * laengs.dx + quer.dy * laengs.dy) / laengs.distanceSquared;
    final f = shade(_schiefer, dunkel);
    c.drawPath(form, Paint()..shader = Gradient.linear(a, a + quer - laengs * k, [shade(f, -0.3), f, shade(f, 0.2)], const [0, 0.55, 1]));
    c.save();
    c.clipPath(form);
    final n = (quer.distance / 6.5).round();
    final fuge = Paint()
      ..color = withAlpha(shade(f, -0.6), 0.55)
      ..strokeWidth = 0.8;
    final platten = (laengs.distance / 8).round();
    for (var i = 0; i < n; i++) {
      final l = a + quer * (i / n), l2 = a + quer * ((i + 1) / n);
      c.drawLine(l, l + laengs, fuge);
      for (var j = 0; j < platten; j++) {
        final t = (j + (i.isOdd ? 0.5 : 0) + rng.nextDouble() * 0.25) / platten;
        c.drawLine(l + laengs * t, l2 + laengs * t, fuge);
        if (rng.chance(0.16)) {
          final t2 = t + 1 / platten;
          c.drawPath(Path()..addPolygon([l + laengs * t, l + laengs * t2, l2 + laengs * t2, l2 + laengs * t], true),
              Paint()..color = rng.chance(0.5) ? const Color(0x22C9D6EA) : const Color(0x33000000));
        }
      }
    }
    c.restore();
    // First und Traufe.
    c.drawLine(d, e, Paint()..color = shade(f, 0.45)..strokeWidth = 2.4..strokeCap = StrokeCap.round);
    c.drawLine(a, b, Paint()..color = shade(f, -0.55)..strokeWidth = 2.2);
  }

  /// Treppengiebel als Scheibe aus Stufen; [ost]: an der Ostseite bei [k], sonst
  /// an der Südseite.
  void _giebel(IsoPen pen, Color stein, double k, double von, double bis, double h, double g, {required bool ost}) {
    const n = 6;
    final schritt = (bis - von) / 2 / (n + 0.6), hoch = (g + 0.35) / n;
    for (var i = 0; i < n; i++) {
      final a = von - 0.1 + i * schritt, b = bis + 0.1 - i * schritt, z0 = h + i * hoch, z1 = z0 + hoch;
      if (ost) {
        pen.box(k - 0.16, a, k + 0.12, b, z0, z1, stein, eastC: shade(stein, -0.36), top: shade(stein, 0.2));
      } else {
        pen.box(a, k - 0.16, b, k + 0.12, z0, z1, stein, eastC: shade(stein, -0.36), top: shade(stein, 0.2));
      }
    }
  }

  /// Seitenflügel im Westen: Der Giebel mit den großen Saalfenstern schaut zum
  /// Parkplatz.
  void _fluegel(IsoPen pen, Color stein, Rng rng) {
    const x0 = 9.8, x1 = 14.9, y0 = -7.0, y1 = 1.4, h = 3.5, g = 3.0, m = (x0 + x1) / 2;
    _mauer(pen, stein, rng, x0, y0, x1, y1, h);
    for (final (i, y) in const [-5.6, -3.9, -2.2, -0.5].indexed) {
      _bogenfenster(pen, stein, y, x1, 2.0, ost: true, hell: i != 1);
      _bogenfenster(pen, stein, y, x1, 0.65, ost: true, hell: i == 2);
    }
    _dach(pen.c, pen.p(x1 + 0.25, y1, h), pen.p(x1 + 0.25, y0, h), pen.p(m, y0, h + g), pen.p(m, y1, h + g), rng, dunkel: -0.22);
    _giebel(pen, stein, y1, x0, x1, h, g, ost: false);
    for (final (i, x) in const [10.75, 12.35, 13.95].indexed) {
      _bogenfenster(pen, stein, x, y1, 1.75, b: 0.72, hoch: 1.4);
      _bogenfenster(pen, stein, x, y1, 0.55, b: 0.46, hoch: 0.7, hell: i == 0);
    }
    _bogenfenster(pen, stein, m - 0.62, y1 + 0.12, h + 0.45, b: 0.4, hoch: 0.8);
    _bogenfenster(pen, stein, m + 0.62, y1 + 0.12, h + 0.45, b: 0.4, hoch: 0.8, hell: false);
    // Rundfenster oben im Giebel.
    pen.onFront(y1 + 0.12, () {
      final o = Offset(m, h + 1.85);
      pen.c.drawCircle(o, 0.3, Paint()..color = shade(stein, 0.28));
      pen.c.drawCircle(o, 0.22, Paint()..color = const Color(0xFF2B3650));
      for (var i = 0; i < 4; i++) {
        final d = Offset(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)) * 0.22;
        pen.c.drawLine(o - d, o + d, Paint()..color = const Color(0xCC12161F)..strokeWidth = 0.03);
      }
    });
  }

  /// Haus mit First von West nach Ost, Fensterreihen, Gauben und Schornsteinen;
  /// [bogen] ist die Mitte einer Durchfahrt.
  void _palas(IsoPen pen, Color stein, Rng rng, double x0, double y0, double x1, double y1, double h, double g,
      {required int fenster, required int reihen, required int gauben, double? bogen}) {
    final m = (y0 + y1) / 2;
    _mauer(pen, stein, rng, x0, y0, x1, y1, h);
    final weit = (x1 - x0) / fenster, stock = (h - 0.45) / reihen;
    for (var r = 0; r < reihen; r++) {
      for (var i = 0; i < fenster; i++) {
        final x = x0 + (i + 0.5) * weit;
        if (bogen != null && r == 0 && (x - bogen).abs() < 1.3) continue;
        _bogenfenster(pen, stein, x, y1, 0.5 + r * stock, hoch: math.min(0.86, stock * 0.66), hell: r == reihen - 1 ? !rng.chance(0.3) : rng.chance(0.4));
      }
    }
    if (bogen != null) _durchfahrt(pen, stein, bogen, y1);
    _dach(pen.c, pen.p(x0 - 0.1, y1 + 0.3, h), pen.p(x1, y1 + 0.3, h), pen.p(x1, m, h + g), pen.p(x0 - 0.1, m, h + g), rng);
    _giebel(pen, stein, x1, y0, y1, h, g, ost: true);
    for (var i = 0; i < gauben; i++) {
      _gaube(pen, x0 + (i + 0.5) * (x1 - x0) / gauben, y1, m, h, g, hell: i != 1);
    }
    for (final t in const [0.2, 0.78]) {
      final x = x0 + (x1 - x0) * t;
      pen.box(x - 0.22, m - 0.2, x + 0.22, m + 0.2, h + g - 0.4, h + g + 0.75, mix(stein, const Color(0xFF7A4636), 0.55));
      pen.box(x - 0.28, m - 0.26, x + 0.28, m + 0.26, h + g + 0.75, h + g + 0.86, shade(stein, -0.1));
      if (t < 0.5) _schlote.add(pen.p(x, m, h + g + 0.95));
    }
  }

  /// Dachgaube mit Satteldach und kleinem Fenster.
  void _gaube(IsoPen pen, double x, double y1, double m, double h, double g, {required bool hell}) {
    const b = 0.42, hoch = 0.72;
    final t = 0.2, v = y1 + 0.3 + (m - y1 - 0.3) * t, z = h + g * t;
    // So weit hinten trifft das Gaubendach auf das Hauptdach.
    double hinten(double zz) => y1 + 0.3 + (m - y1 - 0.3) * ((zz - h) / g);
    final c = pen.c;
    pen.poly([pen.p(x + b, v, z), pen.p(x + b, v, z + hoch), pen.p(x + b, hinten(z + hoch), z + hoch)], pen.fill(shade(_schiefer, -0.4)));
    pen.poly([pen.p(x - b, v, z), pen.p(x + b, v, z), pen.p(x + b, v, z + hoch), pen.p(x, v, z + hoch + 0.5), pen.p(x - b, v, z + hoch)], pen.fill(const Color(0xFF6E6353)));
    _bogenfenster(pen, const Color(0xFF85775F), x, v, z + 0.12, b: 0.4, hoch: 0.6, hell: hell);
    pen.poly([
      pen.p(x + b + 0.1, v + 0.12, z + hoch - 0.1),
      pen.p(x, v + 0.12, z + hoch + 0.56),
      pen.p(x, hinten(z + hoch + 0.56), z + hoch + 0.56),
      pen.p(x + b + 0.1, hinten(z + hoch - 0.1), z + hoch - 0.1),
    ], pen.fill(shade(_schiefer, -0.18)));
    final kante = pen.stroke(shade(_schiefer, 0.35), 2);
    c.drawLine(pen.p(x - b - 0.1, v + 0.12, z + hoch - 0.1), pen.p(x, v + 0.12, z + hoch + 0.56), kante);
    c.drawLine(pen.p(x, v + 0.12, z + hoch + 0.56), pen.p(x + b + 0.1, v + 0.12, z + hoch - 0.1), kante);
  }

  /// Bogen zum inneren Hof: Licht fällt aus der Durchfahrt auf die Zufahrt.
  void _durchfahrt(IsoPen pen, Color stein, double x, double v) {
    Path bogen(double r) => Path()
      ..moveTo(x - 0.85 - r, 0)
      ..lineTo(x - 0.85 - r, 0.95)
      ..arcTo(Rect.fromCircle(center: Offset(x, 0.95), radius: 0.85 + r), math.pi, -math.pi, false)
      ..lineTo(x + 0.85 + r, 0)
      ..close();
    pen.onFront(v + 0.1, () {
      final c = pen.c;
      c.drawPath(bogen(0.2), Paint()..color = shade(stein, 0.24));
      for (var i = 0; i <= 10; i++) {
        final w = i / 10 * math.pi, d = Offset(math.cos(w), math.sin(w));
        c.drawLine(Offset(x, 0.95) + d * 0.85, Offset(x, 0.95) + d * 1.05, Paint()..color = shade(stein, -0.35)..strokeWidth = 0.025);
      }
      c.drawPath(bogen(0), Paint()..color = const Color(0xFF3A2A1C));
      c.save();
      c.clipPath(bogen(0));
      c.drawCircle(Offset(x + 0.1, 0.7), 1.1, Paint()..shader = Gradient.radial(Offset(x + 0.1, 0.7), 1.1, const [Color(0xFFE2A65A), Color(0x00E2A65A)]));
      c.restore();
    });
    final m = pen.p(x, v + 0.1, 0.8);
    _fenster.add((form: Path()..addOval(Rect.fromCenter(center: m, width: 30, height: 44)), mitte: m, weit: 70));
  }

  /// Schein der Fenster über dem Nachtlicht und Rauch aus den Schornsteinen.
  void leben(Canvas c, Rect cull, double t, {required bool nacht}) {
    if (!cull.overlaps(feld)) return;
    // Erst das Bild entstehen lassen: Dabei sammelt sich, wo Fenster leuchten.
    _bild;
    if (nacht) {
      for (final (i, f) in _fenster.indexed) {
        if (!cull.inflate(f.weit).contains(f.mitte)) continue;
        // Einzelne Fenster flackern leise wie bei Kaminfeuer.
        final k = i % 5 == 2 ? 0.9 + 0.1 * math.sin(t * 5.3 + i) * math.sin(t * 2.1 + i * 2) : 1.0;
        weicherFleck(c, f.mitte, f.weit, f.weit * 0.9, 0, const Color(0xFFFFA94D), 0.3 * k);
        if (f.weit < 60) c.drawPath(f.form, Paint()..color = withAlpha(_licht, 0.78 * k));
      }
    }
    for (final (i, o) in _schlote.indexed) {
      if (!cull.inflate(90).contains(o)) continue;
      for (var k = 0; k < 6; k++) {
        final a = (t * 0.11 + k / 6 + i * 0.13) % 1.0;
        weicherFleck(c, o.translate(a * 34 + math.sin(t * 0.7 + k * 2 + i) * 4 * a, -a * 78), 7 + a * 17, 6 + a * 13, 0, const Color(0xFFAEB6C6), (nacht ? 0.13 : 0.3) * math.sin(a * math.pi));
      }
    }
  }
}
