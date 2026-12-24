import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../stil/schonung.dart';
import 'nacht.dart';

/// Wo im gezeichneten Haus was liegt. Alles rechnet in einem Blatt von [breite] mal [hoehe] Einheiten.
abstract final class Hausmass {
  static const breite = 360.0, hoehe = 424.0;
  static const _dach = 64.0, raumhoehe = 108.0, _decke = 8.0, _rand = 12.0, _mitte = 8.0;
  static const raumbreite = (breite - 2 * _rand - _mitte) / 2;

  static Rect zimmer(int r) => Rect.fromLTWH(
        r.isEven ? _rand : _rand + raumbreite + _mitte,
        _dach + (r ~/ 2) * (raumhoehe + _decke),
        raumbreite,
        raumhoehe,
      );

  /// Wo die Leiter steht: immer an der Außenwand, damit die Mitte frei bleibt.
  static double leiter(int r) => r.isEven ? _rand + 6 : breite - _rand - 26;
  static const leiterbreite = 20.0;

  /// Wo Puppen stehen dürfen.
  static Rect platz(int r) {
    final z = zimmer(r);
    return r.isEven ? Rect.fromLTRB(z.left + 28, z.top, z.right - 4, z.bottom) : Rect.fromLTRB(z.left + 4, z.top, z.right - 28, z.bottom);
  }

  /// Das Zimmer unter einem Punkt des Blattes; mit etwas Luft nach allen Seiten.
  static int? bei(Offset o) {
    for (var r = 0; r < Haus.zimmer; r++) {
      if (zimmer(r).inflate(_mitte / 2).contains(o)) return r;
    }
    return null;
  }
}

/// Das aufgeschnittene Haus ohne Puppen: Dach, sechs eingerichtete Zimmer, Türen und Leitern.
/// Es ändert sich nie, darum liegt es im Browser als fertiges Bild bereit.
class HausBild extends StatelessWidget {
  const HausBild({super.key, required this.id, required this.arten, required this.tueren, this.klemmt});

  final String id;

  /// Wie jedes Zimmer eingerichtet ist.
  final List<String> arten;
  final int tueren;

  /// Eine Tür, die heute nicht aufgeht.
  final int? klemmt;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _HausMaler(id: id, arten: arten, tueren: tueren, klemmt: klemmt, dichte: MediaQuery.devicePixelRatioOf(context)),
        ),
      );
}

class _HausMaler extends CustomPainter {
  _HausMaler({required this.id, required this.arten, required this.tueren, required this.klemmt, required this.dichte});
  final String id;
  final List<String> arten;
  final int tueren;
  final int? klemmt;
  final double dichte;

  /// Die zuletzt gezeichneten Häuser. In der Übersicht stehen alle zugleich.
  static final _bilder = <Object, ui.Image>{};

  @override
  void paint(Canvas canvas, Size size) {
    if (!Schonung.an) return _male(canvas, size);
    final b = (size.width * dichte).ceil(), h = (size.height * dichte).ceil();
    if (b < 1 || h < 1) return;
    final schluessel = (id, tueren, klemmt, b, h);
    var bild = _bilder.remove(schluessel);
    if (bild == null) {
      final r = ui.PictureRecorder();
      _male(Canvas(r)..scale(dichte), size);
      final p = r.endRecording();
      try {
        bild = p.toImageSync(b, h);
        if (_bilder.length > 7) _bilder.remove(_bilder.keys.first)!.dispose();
      } catch (_) {
        return _male(canvas, size);
      } finally {
        p.dispose();
      }
    }
    _bilder[schluessel] = bild;
    canvas.drawImageRect(bild, Rect.fromLTWH(0, 0, b.toDouble(), h.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
  }

  void _male(Canvas c, Size size) {
    c.save();
    c.scale(size.width / Hausmass.breite, size.height / Hausmass.hoehe);
    final aussen = _fassaden[id] ?? _fassaden['villa']!;
    _dachUndMauer(c, aussen);
    for (var r = 0; r < Haus.zimmer; r++) {
      final z = Hausmass.zimmer(r);
      c.save();
      c.clipRect(z);
      final s = _Stube(c, z, links: r.isEven);
      (_einrichtung[arten[r]] ?? _einrichtung['salon']!)(s);
      s.schatten();
      c.restore();
    }
    for (final (i, (a, b)) in Haus.tueren.indexed) {
      if (tueren >> i & 1 == 0) continue;
      b - a == 1 ? _tuer(c, a, aussen, klemmt == i) : _leiter(c, a, b, aussen, klemmt == i);
    }
    c.restore();
  }

  void _dachUndMauer(Canvas c, _Fassade f) {
    const b = Hausmass.breite, h = Hausmass.hoehe, oben = 64.0;
    final wand = Paint()..color = f.wand;
    final rahmen = RRect.fromRectAndCorners(const Rect.fromLTRB(4, oben - 8, b - 4, h - 12), topLeft: const Radius.circular(3), topRight: const Radius.circular(3));
    final dach = Paint()..color = f.dach, dachhell = Paint()..color = Color.lerp(f.dach, Colors.white, 0.12)!, licht = Paint()..color = const Color(0xFFFFD98A);
    switch (f.form) {
      case _Dach.giebel:
        c.drawRect(const Rect.fromLTRB(272, 6, 294, 50), Paint()..color = const Color(0xFF6E3B2E));
        c.drawPath(Path()..addPolygon(const [Offset(0, 58), Offset(70, 8), Offset(290, 8), Offset(b, 58)], true), dach);
        c.drawPath(Path()..addPolygon(const [Offset(70, 8), Offset(290, 8), Offset(294, 14), Offset(64, 14)], true), dachhell);
        for (final x in const [118.0, 226.0]) {
          c.drawPath(Path()..addPolygon([Offset(x - 22, 34), Offset(x, 16), Offset(x + 22, 34)], true), dachhell);
          c.drawRect(Rect.fromLTRB(x - 15, 33, x + 15, 54), wand);
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x - 9, 36, x + 9, 52), const Radius.circular(2)), licht);
          c.drawRect(Rect.fromLTRB(x - 0.8, 36, x + 0.8, 52), wand);
        }
      case _Dach.schild:
        c.drawRect(const Rect.fromLTRB(4, 46, b - 4, 58), dach);
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(92, 8, 268, 44), const Radius.circular(5)), dach);
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(96, 12, 264, 40), const Radius.circular(3)), Paint()..color = f.wand);
        for (var i = 0; i < 13; i++) {
          c.drawCircle(Offset(102 + i * 13.0, 15.5), 1.7, licht);
          c.drawCircle(Offset(102 + i * 13.0, 36.5), 1.7, licht);
        }
        for (var i = 0; i < 5; i++) {
          _stern(c, Offset(140 + i * 20.0, 26), 6, licht);
        }
        for (final x in const [112.0, 248.0]) {
          c.drawRect(Rect.fromLTRB(x - 2, 40, x + 2, 48), dach);
        }
      case _Dach.kuppel:
        c.drawRect(const Rect.fromLTRB(0, 48, b, 60), dachhell);
        c.drawArc(const Rect.fromLTRB(26, 4, 148, 100), math.pi, math.pi, true, dach);
        c.drawPath(Path()..addPolygon(const [Offset(80, 6), Offset(94, 6), Offset(116, 49), Offset(92, 49)], true), Paint()..color = const Color(0xFF16263E));
        c.drawPath(Path()..addPolygon(const [Offset(186, 48), Offset(262, 14), Offset(338, 48)], true), dach);
        c.drawCircle(const Offset(262, 36), 6, licht);
        for (var i = 0; i < 9; i++) {
          c.drawRect(Rect.fromLTRB(8 + i * 42.0, 50, 14 + i * 42.0, 60), wand);
        }
      case _Dach.vorhang:
        c.drawPath(Path()..addPolygon(const [Offset(30, 50), Offset(180, 4), Offset(330, 50)], true), dach);
        c.drawPath(Path()..addPolygon(const [Offset(62, 47), Offset(180, 11), Offset(298, 47)], true), Paint()..color = f.wand);
        // Die lachende und die weinende Maske.
        for (final (x, lacht) in const [(166.0, true), (194.0, false)]) {
          c.drawOval(Rect.fromCenter(center: Offset(x, 33), width: 19, height: 23), licht);
          final strich = Paint()..color = f.wand..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round;
          c.drawArc(Rect.fromCenter(center: Offset(x, lacht ? 36 : 42), width: 10, height: 8), lacht ? 0.3 : math.pi + 0.3, math.pi - 0.6, false, strich);
          c.drawCircle(Offset(x - 4, 30), 1.6, Paint()..color = f.wand);
          c.drawCircle(Offset(x + 4, 30), 1.6, Paint()..color = f.wand);
        }
        c.drawRect(const Rect.fromLTRB(0, 48, b, 60), dach);
        for (var i = 0; i < 24; i++) {
          c.drawCircle(Offset(8 + i * 15.0, 54), 2, licht);
        }
      case _Dach.zinnen:
        for (var i = 0; i < 9; i++) {
          c.drawRect(Rect.fromLTWH(4 + i * 41.0, 34, 24, 24), dach);
        }
        c.drawRect(const Rect.fromLTRB(4, 48, b - 4, 60), dach);
        for (final x in const [46.0, 314.0]) {
          c.drawRect(Rect.fromLTRB(x - 24, 22, x + 24, 58), dachhell);
          c.drawPath(Path()..addPolygon([Offset(x - 30, 24), Offset(x, -6), Offset(x + 30, 24)], true), dach);
          c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x - 5, 32, x + 5, 48), topLeft: const Radius.circular(5), topRight: const Radius.circular(5)), licht);
        }
      case _Dach.schornstein:
        for (final x in const [112.0, 178.0, 244.0]) {
          c.drawRect(Rect.fromLTRB(x - 15, 2, x + 15, 56), dach);
          c.drawRect(Rect.fromLTRB(x - 15, 12, x + 15, 24), Paint()..color = const Color(0xFFF1E6CF));
        }
        c.drawRect(const Rect.fromLTRB(20, 48, b - 20, 60), dachhell);
        c.drawLine(const Offset(40, 50), const Offset(40, 8), Paint()..color = dachhell.color..strokeWidth = 3);
        c.drawPath(Path()..addPolygon(const [Offset(42, 9), Offset(70, 16), Offset(42, 24)], true), Paint()..color = f.dach);
    }
    c.drawRRect(rahmen, wand);
    if (f.form == _Dach.schornstein) {
      // Der Dampfer liegt im Wasser.
      c.drawRect(const Rect.fromLTRB(0, h - 14, b, h), Paint()..color = const Color(0xFF1D4D63));
      final welle = Path()..moveTo(0, h - 14);
      for (var x = 0.0; x < b; x += 24) {
        welle.quadraticBezierTo(x + 12, h - 22, x + 24, h - 14);
      }
      c.drawPath(welle, Paint()..color = const Color(0xFF1D4D63));
    } else {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0, h - 14, b, h - 2), const Radius.circular(3)), Paint()..color = Color.lerp(f.wand, Colors.black, 0.35)!);
    }
  }

  static void _stern(Canvas c, Offset m, double g, Paint p) {
    final w = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5, l = i.isEven ? g : g * 0.45;
      final o = m + Offset(math.cos(a), math.sin(a)) * l;
      i == 0 ? w.moveTo(o.dx, o.dy) : w.lineTo(o.dx, o.dy);
    }
    c.drawPath(w..close(), p);
  }

  /// Ein offener Durchgang in der Mittelwand.
  void _tuer(Canvas c, int a, _Fassade f, bool zu) {
    final z = Hausmass.zimmer(a);
    final loch = Rect.fromLTRB(z.right - 1, z.bottom - 62, z.right + 9, z.bottom);
    c.drawRect(loch.inflate(3).intersect(Rect.fromLTRB(0, 0, Hausmass.breite, z.bottom)), Paint()..color = f.rahmen);
    c.drawRect(loch, Paint()..color = zu ? const Color(0xFF3A2417) : const Color(0xFFF0C883));
    if (zu) return _schloss(c, loch.center);
    // Ein Läufer führt hindurch, so sieht man den Weg auf einen Blick.
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(z.right - 14, z.bottom - 5, z.right + 22, z.bottom - 1), const Radius.circular(2)), Paint()..color = const Color(0xFFC8452F));
  }

  /// Eine Leiter ins Stockwerk darüber.
  void _leiter(Canvas c, int oben, int unten, _Fassade f, bool zu) {
    final u = Hausmass.zimmer(unten), o = Hausmass.zimmer(oben);
    final x = Hausmass.leiter(unten);
    const b = Hausmass.leiterbreite;
    c.drawRect(Rect.fromLTRB(x - 3, o.bottom - 3, x + b + 3, u.top + 3), Paint()..color = f.rahmen);
    c.drawRect(Rect.fromLTRB(x, o.bottom - 3, x + b, u.top + 3), Paint()..color = zu ? const Color(0xFF3A2417) : const Color(0xFF241812));
    final holm = Paint()..color = const Color(0xFFE0A85A)..strokeWidth = 3..strokeCap = StrokeCap.round;
    final tief = Paint()..color = const Color(0x66000000)..strokeWidth = 3;
    final hoch = zu ? u.top + 26 : o.bottom - 12;
    c.drawLine(Offset(x + 5, u.bottom - 1), Offset(x + 5, hoch + 2), tief);
    for (var y = u.bottom - 10; y > hoch + 6; y -= 11) {
      c.drawLine(Offset(x + 3, y), Offset(x + b - 3, y), holm..strokeWidth = 2.4);
    }
    holm.strokeWidth = 3;
    c.drawLine(Offset(x + 3, u.bottom - 1), Offset(x + 3, hoch), holm);
    c.drawLine(Offset(x + b - 3, u.bottom - 1), Offset(x + b - 3, hoch), holm);
    if (zu) _schloss(c, Offset(x + b / 2, (o.bottom + u.top) / 2));
  }

  void _schloss(Canvas c, Offset m) {
    c.drawCircle(m, 11, Paint()..color = const Color(0xFFB3261E));
    c.drawCircle(m, 11, Paint()..color = const Color(0xFFFFE3C2)..style = PaintingStyle.stroke..strokeWidth = 1.6);
    final hell = Paint()..color = const Color(0xFFFFE3C2);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m + const Offset(0, 2.4), width: 10, height: 7.6), const Radius.circular(1.6)), hell);
    c.drawArc(Rect.fromCenter(center: m + const Offset(0, -1.6), width: 6.4, height: 7), math.pi, math.pi, false, hell..style = PaintingStyle.stroke..strokeWidth = 1.7);
  }

  @override
  bool shouldRepaint(_HausMaler alt) => alt.id != id || alt.tueren != tueren || alt.klemmt != klemmt || alt.dichte != dichte;
}

enum _Dach { giebel, schild, kuppel, vorhang, zinnen, schornstein }

typedef _Fassade = ({Color wand, Color dach, Color rahmen, _Dach form});

const _fassaden = <String, _Fassade>{
  'villa': (wand: Color(0xFF7D3F36), dach: Color(0xFF3B4C5E), rahmen: Color(0xFFE8D6B4), form: _Dach.giebel),
  'hotel': (wand: Color(0xFF2F3E63), dach: Color(0xFFC2912F), rahmen: Color(0xFFF0D79B), form: _Dach.schild),
  'museum': (wand: Color(0xFF6E6A5E), dach: Color(0xFF3F7A6C), rahmen: Color(0xFFE3DCC8), form: _Dach.kuppel),
  'theater': (wand: Color(0xFF5B1F2E), dach: Color(0xFFB8862F), rahmen: Color(0xFFF2CF86), form: _Dach.vorhang),
  'burg': (wand: Color(0xFF5A5D68), dach: Color(0xFF3D414D), rahmen: Color(0xFFB9B4A6), form: _Dach.zinnen),
  'dampfer': (wand: Color(0xFF23303F), dach: Color(0xFFB5382B), rahmen: Color(0xFFDADFE2), form: _Dach.schornstein),
};

/// Die Farben, aus denen alle Möbel bestehen.
const _holz = Color(0xFF7A4A2A), _dunkel = Color(0xFF4A2B1A), _hellholz = Color(0xFFB98350), _messing = Color(0xFFD5A544), _creme = Color(0xFFF1E4C8), _weiss = Color(0xFFF7F2E8);
const _rot = Color(0xFFB23A35), _gruen = Color(0xFF4E7F55), _blau = Color(0xFF3B6187), _stahl = Color(0xFF8D979F), _nacht = Color(0xFF16263E), _glut = Color(0xFFFFB650);

/// Malt in ein Zimmer. `x` zählt von der Außenwand zur Mittelwand, `y` vom Boden nach oben.
class _Stube {
  _Stube(this.c, this.z, {required this.links});
  final Canvas c;
  final Rect z;

  /// Im linken Zimmer steht die Leiter links; rechts ist alles gespiegelt.
  final bool links;

  static const _dielen = 12.0;

  Rect _r(double x, double y, double b, double h) => links ? Rect.fromLTWH(z.left + x, z.bottom - y - h, b, h) : Rect.fromLTWH(z.right - x - b, z.bottom - y - h, b, h);
  Offset _o(double x, double y) => Offset(links ? z.left + x : z.right - x, z.bottom - y);

  void kasten(double x, double y, double b, double h, Color f, [double rund = 1.5]) => c.drawRRect(RRect.fromRectAndRadius(_r(x, y, b, h), Radius.circular(rund)), Paint()..color = f);
  void rund(double x, double y, double g, Color f) => c.drawCircle(_o(x, y), g, Paint()..color = f);
  void oval(double x, double y, double b, double h, Color f) => c.drawOval(_r(x, y, b, h), Paint()..color = f);
  void linie(double x, double y, double x2, double y2, Color f, [double dick = 2]) => c.drawLine(_o(x, y), _o(x2, y2), Paint()..color = f..strokeWidth = dick..strokeCap = StrokeCap.round);
  void ring(double x, double y, double g, Color f, [double dick = 2]) => c.drawCircle(_o(x, y), g, Paint()..color = f..style = PaintingStyle.stroke..strokeWidth = dick);
  void eck(List<(double, double)> p, Color f) => c.drawPath(Path()..addPolygon([for (final (x, y) in p) _o(x, y)], true), Paint()..color = f);
  void bogen(double x, double y, double b, double h, Color f) => c.drawPath(Path()..addRRect(RRect.fromRectAndCorners(_r(x, y, b, h), topLeft: Radius.circular(b / 2), topRight: Radius.circular(b / 2))), Paint()..color = f);

  /// Tapete, Fußleiste und Dielen. [muster]: Streifen, Punkte, Ziegel, Tafeln, Himmel.
  void wand(Color f, {String muster = '', Color? boden, Color? zweit}) {
    c.drawRect(z, Paint()..color = f);
    final m = Paint()..color = zweit ?? Color.lerp(f, Colors.white, 0.09)!;
    switch (muster) {
      case 'streifen':
        for (var x = 0.0; x < z.width; x += 16) {
          c.drawRect(Rect.fromLTWH(z.left + x, z.top, 8, z.height), m);
        }
      case 'punkte':
        for (var y = 8.0; y < z.height; y += 13) {
          for (var x = (y ~/ 13).isEven ? 6.0 : 13.0; x < z.width; x += 14) {
            c.drawCircle(Offset(z.left + x, z.top + y), 1.7, m);
          }
        }
      case 'ziegel':
        final fuge = Paint()..color = Color.lerp(f, Colors.black, 0.22)!..strokeWidth = 1.2;
        for (var y = 0; y * 12 < z.height; y++) {
          final oben = z.top + y * 12.0;
          c.drawLine(Offset(z.left, oben), Offset(z.right, oben), fuge);
          for (var x = y.isEven ? 12.0 : 0.0; x < z.width; x += 24) {
            c.drawLine(Offset(z.left + x, oben), Offset(z.left + x, oben + 12), fuge);
          }
        }
      case 'tafeln':
        c.drawRect(Rect.fromLTRB(z.left, z.bottom - 46, z.right, z.bottom), m);
        for (var x = 4.0; x < z.width; x += 27) {
          c.drawRect(Rect.fromLTWH(z.left + x, z.bottom - 41, 21, 25), Paint()..color = Color.lerp(m.color, Colors.black, 0.12)!);
        }
        c.drawRect(Rect.fromLTRB(z.left, z.bottom - 48, z.right, z.bottom - 45), Paint()..color = Color.lerp(m.color, Colors.white, 0.18)!);
      case 'himmel':
        for (final (x, y, g) in const [(18.0, 14.0, 1.2), (44.0, 30.0, 0.9), (66.0, 11.0, 1.4), (92.0, 26.0, 1.0), (118.0, 13.0, 1.3), (142.0, 34.0, 1.0), (30.0, 48.0, 1.0), (104.0, 46.0, 1.1), (152.0, 10.0, 0.9)]) {
          c.drawCircle(Offset(z.left + x, z.top + y), g, Paint()..color = const Color(0xFFF7E7B8));
        }
    }
    final b = boden ?? _holz;
    c.drawRect(Rect.fromLTRB(z.left, z.bottom - _dielen, z.right, z.bottom), Paint()..color = b);
    c.drawRect(Rect.fromLTRB(z.left, z.bottom - _dielen, z.right, z.bottom - _dielen + 2), Paint()..color = Color.lerp(b, Colors.white, 0.18)!);
    final ritze = Paint()..color = Color.lerp(b, Colors.black, 0.25)!..strokeWidth = 1;
    for (var x = 14.0; x < z.width; x += 30) {
      c.drawLine(Offset(z.left + x, z.bottom - _dielen + 2), Offset(z.left + x - 7, z.bottom), ritze);
    }
  }

  /// Lampenlicht aus der Mitte und dunkle Ecken: So wirkt das Zimmer tief.
  void schatten() {
    c.drawRect(z, Paint()..shader = ui.Gradient.radial(z.center + const Offset(0, -10), z.width * 0.62, const [Color(0x30FFE2A0), Color(0x00FFE2A0), Color(0x66000000)], const [0, 0.55, 1]));
    c.drawRect(Rect.fromLTRB(z.left, z.top, z.right, z.top + 9), Paint()..shader = ui.Gradient.linear(z.topLeft, z.topLeft + const Offset(0, 9), const [Color(0x73000000), Color(0x00000000)]));
  }

  // Möbel, die in mehreren Häusern stehen.

  void fenster(double x, double y, {double b = 26, double h = 34, Color rahmen = _creme}) {
    kasten(x - 2.5, y - 2.5, b + 5, h + 5, rahmen);
    kasten(x, y, b, h, _nacht);
    rund(x + b * 0.7, y + h * 0.72, 3.6, const Color(0xFFF7E7B8));
    linie(x + b / 2, y, x + b / 2, y + h, rahmen, 1.8);
    linie(x, y + h / 2, x + b, y + h / 2, rahmen, 1.8);
  }

  void bullauge(double x, double y) {
    rund(x, y, 13, _messing);
    rund(x, y, 9.5, _nacht);
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: _o(x, y), radius: 9.5)));
    kasten(x - 10, y - 10, 20, 8, const Color(0xFF2B6E88), 0);
    c.restore();
  }

  void haengelampe(double x, {Color schirm = _messing}) {
    linie(x, 108, x, 92, _dunkel, 1.4);
    c.drawCircle(_o(x, 84), 26, Paint()..shader = ui.Gradient.radial(_o(x, 84), 26, const [Color(0x66FFD98A), Color(0x00FFD98A)]));
    eck([(x - 11, 83), (x - 5, 93), (x + 5, 93), (x + 11, 83)], schirm);
    rund(x, 82, 3, const Color(0xFFFFEBB5));
  }

  void stehlampe(double x) {
    linie(x, 12, x, 60, _dunkel, 2);
    kasten(x - 6, 11, 12, 3, _dunkel);
    c.drawCircle(_o(x, 62), 24, Paint()..shader = ui.Gradient.radial(_o(x, 62), 24, const [Color(0x66FFD98A), Color(0x00FFD98A)]));
    eck([(x - 10, 56), (x - 6, 70), (x + 6, 70), (x + 10, 56)], _glut);
  }

  void bild(double x, double y, double b, double h, Color grund, {Color rahmen = _messing, int motiv = 0}) {
    kasten(x - 2.5, y - 2.5, b + 5, h + 5, rahmen);
    kasten(x, y, b, h, grund, 0);
    switch (motiv) {
      case 1: // Berge
        eck([(x, y), (x + b * 0.4, y + h * 0.7), (x + b * 0.75, y)], const Color(0xFF5F7F6A));
        eck([(x + b * 0.4, y), (x + b * 0.75, y + h * 0.5), (x + b, y)], const Color(0xFF45624F));
        rund(x + b * 0.78, y + h * 0.78, h * 0.09, const Color(0xFFF6DFA0));
      case 2: // Kopf
        rund(x + b / 2, y + h * 0.6, h * 0.17, const Color(0xFFE3B48C));
        bogen(x + b * 0.22, y, b * 0.56, h * 0.38, _dunkel);
      case 3: // Schiff
        kasten(x, y, b, h * 0.35, const Color(0xFF2E6078), 0);
        eck([(x + b * 0.25, y + h * 0.38), (x + b * 0.32, y + h * 0.26), (x + b * 0.68, y + h * 0.26), (x + b * 0.75, y + h * 0.38)], _dunkel);
        eck([(x + b * 0.5, y + h * 0.42), (x + b * 0.5, y + h * 0.88), (x + b * 0.72, y + h * 0.42)], _weiss);
      default:
        rund(x + b * 0.35, y + h * 0.5, h * 0.18, _rot);
        rund(x + b * 0.62, y + h * 0.6, h * 0.14, _messing);
    }
  }

  void regal(double x, double b, {double h = 78, Color f = _dunkel, int faecher = 4, bool buecher = true}) {
    kasten(x, 11, b, h, f);
    final hoch = (h - 6) / faecher;
    const farben = [_rot, _gruen, _blau, _messing, _creme, Color(0xFF7A5470)];
    for (var i = 0; i < faecher; i++) {
      final y = 14 + i * hoch;
      kasten(x + 3, y, b - 6, hoch - 3, Color.lerp(f, Colors.black, 0.4)!, 0);
      if (!buecher) continue;
      var xx = x + 4.0, n = i * 5 + b ~/ 3;
      while (xx < x + b - 8) {
        final dick = 3.0 + n % 3, hh = (hoch - 5) * (0.68 + (n * 7 % 5) * 0.07);
        if (n % 7 != 3) kasten(xx, y, dick, hh, farben[n % farben.length], 0.5);
        xx += dick + 0.7;
        n += 3;
      }
    }
  }

  void sofa(double x, double b, Color f) {
    kasten(x, 16, b, 32, f, 7);
    kasten(x + 5, 15, b - 10, 15, Color.lerp(f, Colors.white, 0.14)!, 4);
    kasten(x - 4, 13, 10, 24, Color.lerp(f, Colors.black, 0.14)!, 4);
    kasten(x + b - 6, 13, 10, 24, Color.lerp(f, Colors.black, 0.14)!, 4);
  }

  void tisch(double x, double b, {double h = 26, Color f = _holz, bool decke = false}) {
    kasten(x + 4, 11, 3.5, h, Color.lerp(f, Colors.black, 0.2)!);
    kasten(x + b - 7.5, 11, 3.5, h, Color.lerp(f, Colors.black, 0.2)!);
    if (decke) eck([(x + 1, h + 12), (x + 4, h - 2), (x + b - 4, h - 2), (x + b - 1, h + 12)], _weiss);
    kasten(x, h + 10, b, 4, decke ? _weiss : f);
  }

  void stuhl(double x, Color f, {bool gedreht = false}) {
    kasten(x, 11, 2.4, gedreht ? 16 : 36, _dunkel);
    kasten(x + 13, 11, 2.4, gedreht ? 36 : 16, _dunkel);
    kasten(x, 26, 15.4, 4.5, f);
  }

  void palme(double x) {
    eck([(x - 8, 24), (x - 6, 11), (x + 6, 11), (x + 8, 24)], const Color(0xFFA9552F));
    for (final (dx, dy) in const [(-17.0, 14.0), (-11.0, 26.0), (0.0, 31.0), (11.0, 26.0), (17.0, 14.0)]) {
      c.drawPath(
        Path()
          ..moveTo(_o(x, 22).dx, _o(x, 22).dy)
          ..quadraticBezierTo(_o(x + dx * 0.3, 26 + dy).dx, _o(x, 26 + dy).dy, _o(x + dx, 22 + dy * 0.9).dx, _o(x, 22 + dy * 0.9).dy)
          ..quadraticBezierTo(_o(x + dx * 0.7, 24 + dy * 0.4).dx, _o(x, 22 + dy * 0.5).dy, _o(x, 22).dx, _o(x, 22).dy),
        Paint()..color = dx.abs() > 12 ? _gruen : const Color(0xFF5F9563),
      );
    }
  }

  void standuhr(double x) {
    kasten(x, 11, 20, 74, _dunkel, 2);
    eck([(x - 3, 85), (x + 10, 95), (x + 23, 85)], _dunkel);
    rund(x + 10, 72, 7.5, _creme);
    linie(x + 10, 72, x + 10, 77, _dunkel, 1.2);
    linie(x + 10, 72, x + 13, 70, _dunkel, 1.2);
    kasten(x + 5, 20, 10, 36, const Color(0xFF241208));
    linie(x + 10, 54, x + 10, 30, _messing, 1.4);
    rund(x + 10, 29, 3.6, _messing);
  }

  void kiste(double x, double y, double b, double h, {Color f = _hellholz}) {
    kasten(x, y, b, h, f, 1);
    ring(x + b / 2, y + h / 2, 0.1, f, 0);
    final d = Color.lerp(f, Colors.black, 0.28)!;
    linie(x + 2, y + 2, x + b - 2, y + h - 2, d, 1.8);
    linie(x + 1.5, y + h - 1.5, x + b - 1.5, y + h - 1.5, d, 1.8);
    linie(x + 1.5, y + 1.5, x + b - 1.5, y + 1.5, d, 1.8);
  }

  void herd(double x, {Color f = const Color(0xFF39414A), double b = 40}) {
    kasten(x, 11, b, 32, f, 2);
    kasten(x - 1.5, 42, b + 3, 4, Color.lerp(f, Colors.white, 0.25)!);
    kasten(x + 5, 15, b - 18, 18, const Color(0xFF1C1210), 2);
    kasten(x + 7, 16, b - 22, 9, _glut, 2);
    for (var i = 0; i < 3; i++) {
      rund(x + b - 7, 18 + i * 8, 1.8, _messing);
    }
    kasten(x + 5, 46, 17, 12, _rot, 2);
    kasten(x + 3, 57, 21, 2.6, Color.lerp(_rot, Colors.white, 0.25)!);
    rund(x + 13.5, 61, 1.8, _messing);
  }

  void kerzen(double x, double y) {
    for (var i = 0; i < 3; i++) {
      kasten(x + i * 7, y, 3.4, 10 + (i == 1 ? 4 : 0), _creme);
      oval(x + i * 7 + 0.4, y + 11 + (i == 1 ? 4 : 0), 2.8, 5.5, _glut);
    }
  }

  void truhe(double x, {double b = 34}) {
    kasten(x, 11, b, 16, _holz, 1);
    c.drawPath(Path()..addRRect(RRect.fromRectAndCorners(_r(x, 27, b, 9), topLeft: const Radius.circular(8), topRight: const Radius.circular(8))), Paint()..color = _hellholz);
    kasten(x, 25, b, 2.4, _messing, 0);
    kasten(x + b / 2 - 3, 20, 6, 8, _messing);
  }
}

typedef _Einrichten = void Function(_Stube s);

final _einrichtung = <String, _Einrichten>{
  // Villa
  'schlafzimmer': (s) => s
    ..wand(const Color(0xFF5E6E93), muster: 'streifen')
    ..fenster(40, 48)
    ..bild(84, 62, 20, 24, const Color(0xFFD8C7A2), motiv: 2)
    ..kasten(82, 11, 62, 12, _dunkel)
    ..kasten(138, 11, 6, 44, _dunkel, 3)
    ..kasten(80, 11, 5, 26, _dunkel, 3)
    ..kasten(84, 22, 55, 11, _weiss, 4)
    ..kasten(84, 22, 36, 13, _rot, 4)
    ..kasten(121, 31, 17, 9, _weiss, 4)
    ..haengelampe(116, schirm: _creme),
  'bibliothek': (s) => s
    ..wand(const Color(0xFF4C5A46), muster: 'tafeln')
    ..regal(34, 40)
    ..regal(78, 40)
    ..sofa(126, 24, _rot)
    ..bild(127, 58, 22, 26, const Color(0xFFBFD0C4), motiv: 1),
  'salon': (s) => s
    ..wand(const Color(0xFF8C5A3C), muster: 'punkte')
    ..bild(62, 58, 40, 28, const Color(0xFFCFE0E0), motiv: 1)
    ..sofa(54, 58, _gruen)
    ..stehlampe(130)
    ..palme(150),
  'musikzimmer': (s) {
    s
      ..wand(const Color(0xFF7B4B66), muster: 'streifen')
      ..fenster(36, 50)
      // Der Flügel.
      ..kasten(78, 11, 3.5, 22, _dunkel)
      ..kasten(128, 11, 3.5, 22, _dunkel)
      ..kasten(72, 32, 64, 13, const Color(0xFF1B1416), 3)
      ..eck([(84, 45), (138, 82), (138, 78), (92, 45)], const Color(0xFF2A1F22))
      ..linie(118, 45, 122, 68, _messing, 1.4)
      ..kasten(68, 36, 16, 3, _weiss, 0);
    for (var i = 0; i < 4; i++) {
      s.kasten(70.0 + i * 4, 37, 1.6, 2, const Color(0xFF1B1416), 0);
    }
    s
      ..kasten(46, 22, 17, 5, _rot, 2)
      ..kasten(53, 11, 3, 11, _dunkel);
  },
  'kueche': (s) => s
    ..wand(const Color(0xFFB9A46C), muster: 'punkte', boden: const Color(0xFF9C6B4A))
    ..herd(38)
    ..kasten(48, 59, 8, 49, const Color(0xFF39414A), 0)
    ..kasten(86, 11, 60, 30, _creme, 1)
    ..kasten(84, 40, 64, 4, _holz)
    ..linie(116, 12, 116, 39, _hellholz, 1.4)
    ..rund(111, 26, 1.8, _messing)
    ..rund(121, 26, 1.8, _messing)
    ..kasten(86, 70, 58, 3, _holz)
    ..kasten(90, 73, 9, 12, _blau, 2)
    ..kasten(103, 73, 9, 9, _rot, 2)
    ..kasten(116, 73, 9, 14, _creme, 2)
    ..oval(128, 73, 12, 9, _gruen),
  'halle': (s) => s
    ..wand(const Color(0xFF6C7A6A), muster: 'tafeln', boden: const Color(0xFFB9B1A0))
    ..standuhr(42)
    ..kasten(84, 11, 34, 66, _dunkel, 2)
    ..kasten(87, 11, 28, 62, _rot)
    ..kasten(91, 44, 20, 22, const Color(0xFFE9C77A), 1)
    ..rund(111, 36, 2, _messing)
    ..palme(142)
    ..haengelampe(76),
  // Grandhotel
  'suite': (s) => s
    ..wand(const Color(0xFF9A6A74), muster: 'streifen')
    ..eck([(88, 86), (112, 98), (146, 86), (146, 78), (88, 78)], _messing)
    ..kasten(88, 11, 5, 70, _rot, 2)
    ..kasten(141, 11, 5, 70, _rot, 2)
    ..kasten(90, 11, 54, 14, _creme, 3)
    ..kasten(92, 24, 50, 10, _weiss, 4)
    ..kasten(92, 24, 30, 11, _messing, 4)
    ..kasten(40, 11, 30, 26, _weiss, 2)
    ..kasten(43, 14, 24, 8, _creme)
    ..kasten(43, 24, 24, 8, _creme)
    ..oval(43, 44, 24, 34, _messing)
    ..oval(46, 47, 18, 28, const Color(0xFFBFD6DD)),
  'waesche': (s) {
    s
      ..wand(const Color(0xFF7C99A0), muster: 'punkte', boden: const Color(0xFF8A8F8C))
      ..linie(32, 84, 158, 80, _creme, 1.6);
    for (final (x, b, h, f) in const [(40.0, 24.0, 28.0, _weiss), (68.0, 14.0, 22.0, _rot), (86.0, 26.0, 30.0, _weiss), (117.0, 12.0, 18.0, _blau), (133.0, 20.0, 26.0, _creme)]) {
      s.kasten(x, 82 - h, b, h, f, 1);
    }
    s
      ..kasten(44, 11, 34, 28, _weiss, 4)
      ..ring(61, 25, 9, _stahl, 3)
      ..rund(61, 25, 7, const Color(0xFF7FB1C2))
      ..eck([(98, 32), (102, 11), (138, 11), (142, 32)], _hellholz)
      ..oval(98, 27, 44, 12, _weiss);
  },
  'speisesaal': (s) => s
    ..wand(const Color(0xFF7E3B3B), muster: 'tafeln')
    ..haengelampe(94)
    ..tisch(52, 84, decke: true)
    ..stuhl(34, _messing)
    ..stuhl(138, _messing, gedreht: true)
    ..kerzen(84, 40)
    ..oval(58, 40, 16, 4, _creme)
    ..oval(112, 40, 16, 4, _creme),
  'zimmer': (s) => s
    ..wand(const Color(0xFF50708A), muster: 'streifen')
    ..fenster(76, 48, b: 34)
    ..kasten(34, 11, 34, 66, _dunkel, 2)
    ..linie(51, 13, 51, 75, _hellholz, 1.4)
    ..rund(47, 42, 1.8, _messing)
    ..rund(55, 42, 1.8, _messing)
    ..kasten(86, 11, 60, 12, _holz)
    ..kasten(88, 22, 56, 10, _weiss, 4)
    ..kasten(88, 22, 36, 12, _blau, 4)
    ..bild(124, 60, 20, 20, _creme, motiv: 3),
  'empfang': (s) {
    s
      ..wand(const Color(0xFF4F7A6D), muster: 'streifen', boden: const Color(0xFFB39B77))
      ..kasten(66, 52, 60, 36, _dunkel);
    for (var i = 0; i < 12; i++) {
      s
        ..kasten(70.0 + i % 4 * 14, 56.0 + i ~/ 4 * 11, 10, 8, const Color(0xFF24140C), 0)
        ..rund(75.0 + i % 4 * 14, 61.0 + i ~/ 4 * 11, i % 5 == 2 ? 0 : 2, _messing);
    }
    s
      ..kasten(52, 11, 86, 30, _holz, 2)
      ..kasten(49, 40, 92, 5, _messing, 2)
      ..kasten(60, 16, 32, 19, _hellholz)
      ..kasten(98, 16, 32, 19, _hellholz)
      ..eck([(114, 45), (117, 51), (125, 51), (128, 45)], _messing)
      ..rund(121, 52, 1.6, _messing);
  },
  'hotelkueche': (s) {
    s
      ..wand(const Color(0xFF8FA3A6), boden: const Color(0xFF777C7E), muster: 'ziegel')
      ..herd(36, b: 48, f: _stahl)
      ..kasten(94, 11, 54, 30, const Color(0xFFB9C1C4), 1)
      ..kasten(92, 40, 58, 4, _weiss)
      ..linie(84, 84, 150, 84, _dunkel, 2);
    for (final (x, g) in const [(94.0, 7.0), (112.0, 5.5), (128.0, 8.0), (145.0, 5.0)]) {
      s
        ..linie(x, 84, x, 74, _dunkel, 1.4)
        ..rund(x, 74 - g, g, const Color(0xFFC77B46));
    }
    s.oval(104, 44, 20, 12, _creme);
  },
  // Museum
  'sternwarte': (s) => s
    ..wand(_nacht, muster: 'himmel', boden: const Color(0xFF6B5A48))
    ..linie(84, 12, 98, 42, _dunkel, 3)
    ..linie(112, 12, 98, 42, _dunkel, 3)
    ..linie(98, 12, 98, 42, _dunkel, 3)
    ..eck([(72, 36), (76, 28), (138, 74), (131, 84)], _messing)
    ..eck([(131, 86), (139, 72), (146, 77), (138, 91)], _dunkel)
    ..eck([(62, 30), (66, 24), (76, 30), (72, 37)], _dunkel)
    ..rund(44, 34, 12, _blau)
    ..rund(41, 37, 5, _gruen)
    ..ring(44, 34, 14, _messing, 1.8)
    ..kasten(42.5, 11, 3, 10, _messing),
  'archiv': (s) {
    s.wand(const Color(0xFF8A7F5E), boden: const Color(0xFF5F5140));
    for (var y = 0; y < 5; y++) {
      for (var x = 0; x < 5; x++) {
        s
          ..kasten(36.0 + x * 17, 13.0 + y * 14, 15.5, 12.5, y.isEven == x.isEven ? _hellholz : const Color(0xFFA5743F), 1)
          ..kasten(41.0 + x * 17, 19.0 + y * 14, 6, 2.4, _creme, 0.5);
      }
    }
    s
      ..kiste(128, 11, 22, 18)
      ..kasten(130, 29, 18, 5, _creme, 0)
      ..kasten(132, 34, 15, 4, _rot, 0)
      ..kasten(130, 38, 18, 5, _creme, 0);
  },
  'bildersaal': (s) => s
    ..wand(const Color(0xFF6B2F38), muster: 'tafeln', boden: const Color(0xFF8E6A46))
    ..bild(40, 54, 26, 34, const Color(0xFFCDBE9A), motiv: 2)
    ..bild(76, 58, 42, 28, const Color(0xFFBBD2DB), motiv: 3)
    ..bild(128, 54, 22, 32, const Color(0xFFE0CFA2))
    ..kasten(70, 21, 46, 6, _rot, 2)
    ..kasten(74, 11, 4, 10, _dunkel)
    ..kasten(108, 11, 4, 10, _dunkel),
  'saurier': (s) {
    s.wand(const Color(0xFF5E7E78), boden: const Color(0xFFA89878));
    const k = _creme;
    // Rücken, Hals, Schwanz, Rippen, Beine und ein freundlicher Kopf.
    s
      ..linie(56, 40, 72, 52, k, 4)
      ..linie(72, 52, 104, 52, k, 4.5)
      ..linie(104, 52, 122, 74, k, 4)
      ..linie(36, 24, 56, 40, k, 3)
      ..eck([(118, 72), (120, 86), (134, 86), (146, 78), (146, 74), (132, 72)], k)
      ..rund(127, 80, 2, _dunkel)
      ..linie(132, 74, 145, 75, _dunkel, 1);
    for (var i = 0; i < 5; i++) {
      s.linie(76.0 + i * 6, 52, 75.0 + i * 6, 36.0 - (i == 0 || i == 4 ? -4 : 0), k, 2);
    }
    s
      ..linie(74, 50, 70, 30, k, 3.4)
      ..linie(70, 30, 74, 13, k, 3.4)
      ..linie(102, 50, 106, 30, k, 3.4)
      ..linie(106, 30, 102, 13, k, 3.4)
      ..linie(34, 26, 34, 13, _rot, 1.4)
      ..linie(140, 32, 140, 13, _messing, 2.4)
      ..linie(140, 30, 112, 26, _rot, 1.8);
  },
  'eingang': (s) {
    s
      ..wand(const Color(0xFF9B927C), boden: const Color(0xFFC9C0AC))
      ..bogen(70, 11, 40, 72, _dunkel)
      ..bogen(74, 11, 32, 67, _nacht);
    for (final x in const [40.0, 124.0]) {
      s
        ..kasten(x, 16, 15, 70, _creme, 1)
        ..kasten(x - 3, 11, 21, 6, _weiss)
        ..kasten(x - 3, 84, 21, 6, _weiss)
        ..linie(x + 5, 18, x + 5, 82, const Color(0xFFCDBFA0), 1.4)
        ..linie(x + 10, 18, x + 10, 82, const Color(0xFFCDBFA0), 1.4);
    }
    s
      ..rund(90, 62, 4, const Color(0xFFF7E7B8))
      ..kasten(80, 11, 20, 20, _holz)
      ..kasten(78, 30, 24, 4, _messing);
  },
  'werkstatt': (s) => s
    ..wand(const Color(0xFF6A6F72), muster: 'ziegel', boden: const Color(0xFF6B5A48))
    ..kasten(58, 58, 74, 28, _hellholz)
    ..linie(68, 82, 68, 64, _dunkel, 2.4)
    ..kasten(63, 76, 11, 6, _stahl)
    ..linie(84, 82, 84, 64, _rot, 3)
    ..ring(100, 70, 6, _stahl, 2.6)
    ..linie(116, 82, 124, 64, _stahl, 2.6)
    ..tisch(48, 92, h: 28, f: _hellholz)
    ..kasten(62, 42, 14, 16, const Color(0xFFB5693F), 6)
    ..kasten(100, 42, 20, 5, _stahl)
    ..kiste(112, 11, 18, 14),
  // Theater
  'schnuerboden': (s) {
    s
      ..wand(const Color(0xFF33262C), boden: const Color(0xFF5A4636))
      ..kasten(28, 84, 132, 5, _holz);
    for (final (x, y) in const [(44.0, 44.0), (66.0, 30.0), (90.0, 50.0), (134.0, 38.0)]) {
      s
        ..linie(x, 84, x, y, _hellholz, 1.6)
        ..kasten(x - 6, y - 14, 12, 15, const Color(0xFF7B6A55), 3);
    }
    s
      ..eck([(104, 78), (118, 78), (124, 62), (98, 62)], const Color(0xFF1B1416))
      ..eck([(98, 62), (124, 62), (134, 14), (88, 14)], const Color(0x40FFE2A0))
      ..kasten(98, 60, 26, 3, _glut);
  },
  'loge': (s) {
    s
      ..wand(const Color(0xFF7C2734), muster: 'streifen')
      ..stuhl(58, _messing)
      ..stuhl(82, _messing)
      ..stuhl(106, _messing)
      ..kasten(38, 11, 110, 18, _messing, 3);
    for (var i = 0; i < 6; i++) {
      s.rund(48.0 + i * 18, 20, 5, _creme);
    }
    for (final x in const [30.0, 138.0]) {
      s
        ..eck([(x, 108), (x + 20, 108), (x + (x < 80 ? 6 : 20), 34), (x + (x < 80 ? 0 : 14), 34)], _rot)
        ..kasten(x + (x < 80 ? -1 : 13), 50, 9, 3.4, _messing);
    }
  },
  'buehne': (s) {
    s
      ..wand(const Color(0xFF2B3A5A), boden: _hellholz)
      ..eck([(28, 12), (58, 58), (88, 12)], const Color(0xFF4F7A6D))
      ..eck([(66, 12), (100, 72), (136, 12)], const Color(0xFF3C6459))
      ..rund(128, 80, 9, const Color(0xFFF7E7B8))
      ..kasten(74, 12, 20, 24, _creme, 0)
      ..eck([(70, 36), (84, 50), (98, 36)], _rot);
    for (var i = 0; i < 7; i++) {
      s.eck([(18.0 + i * 21, 108), (39.0 + i * 21, 108), (28.5 + i * 21, 92)], _rot);
    }
    s
      ..kasten(18, 98, 150, 10, _rot, 0)
      ..eck([(150, 108), (168, 108), (168, 12), (158, 12)], _rot);
  },
  'garderobe': (s) {
    s
      ..wand(const Color(0xFF8E6E7E), muster: 'punkte')
      ..kasten(38, 44, 46, 40, _messing, 2)
      ..kasten(42, 48, 38, 32, const Color(0xFFBFD6DD), 1);
    for (var i = 0; i < 4; i++) {
      s
        ..rund(40, 50 + i * 9, 2.2, const Color(0xFFFFEBB5))
        ..rund(82, 50 + i * 9, 2.2, const Color(0xFFFFEBB5));
    }
    s
      ..tisch(36, 50, h: 26, f: _creme)
      ..linie(100, 70, 150, 70, _dunkel, 2.4)
      ..linie(102, 12, 102, 70, _dunkel, 2.4)
      ..linie(148, 12, 148, 70, _dunkel, 2.4);
    for (final (x, f) in const [(106.0, _rot), (116.0, _gruen), (126.0, _messing), (136.0, _blau)]) {
      s.eck([(x + 1, 68), (x + 8, 68), (x + 11, 26), (x - 2, 26)], f);
    }
  },
  'fundus': (s) => s
    ..wand(const Color(0xFF5E5348), muster: 'ziegel', boden: const Color(0xFF4F4032))
    ..kiste(36, 11, 28, 24)
    ..kiste(40, 35, 22, 18, f: const Color(0xFFA5743F))
    ..rund(78, 70, 13, const Color(0xFFF1E4C8))
    ..eck([(66, 78), (72, 92), (78, 82), (84, 92), (90, 78)], _messing)
    ..truhe(74)
    ..kasten(122, 11, 24, 40, _creme, 0)
    ..eck([(118, 51), (134, 68), (150, 51)], _rot)
    ..kasten(130, 11, 9, 20, _dunkel, 0)
    ..rund(134, 42, 4, _blau),
  'foyer': (s) => s
    ..wand(const Color(0xFF9C7A45), muster: 'tafeln', boden: const Color(0xFF8E3B3B))
    ..haengelampe(90)
    ..kasten(38, 54, 22, 30, _rot, 1)
    ..rund(49, 71, 5, _creme)
    ..kasten(42, 58, 14, 4, _creme, 0)
    ..kasten(122, 54, 22, 30, _blau, 1)
    ..eck([(126, 60), (133, 78), (140, 60)], _messing)
    ..sofa(66, 48, _rot)
    ..palme(140),
  // Burg
  'turmzimmer': (s) => s
    ..wand(const Color(0xFF7D7F88), muster: 'ziegel')
    ..bogen(44, 46, 24, 40, _nacht)
    ..rund(60, 74, 4, const Color(0xFFF7E7B8))
    ..eck([(84, 90), (148, 90), (152, 60), (80, 60)], const Color(0xFF6C4A86))
    ..kasten(82, 11, 4, 74, _dunkel)
    ..kasten(146, 11, 4, 74, _dunkel)
    ..kasten(82, 11, 68, 13, _dunkel)
    ..kasten(86, 23, 60, 11, _creme, 4)
    ..kasten(86, 23, 40, 12, const Color(0xFF6C4A86), 4),
  'ruestkammer': (s) {
    s
      ..wand(const Color(0xFF6E6A66), muster: 'ziegel', boden: const Color(0xFF6A625A))
      // Eine Rüstung, die sehr gerade steht.
      ..kasten(44, 11, 7, 24, _stahl, 2)
      ..kasten(55, 11, 7, 24, _stahl, 2)
      ..kasten(41, 34, 24, 26, const Color(0xFFA6B0B7), 6)
      ..kasten(35, 36, 6, 22, _stahl, 3)
      ..kasten(65, 36, 6, 22, _stahl, 3)
      ..bogen(46, 60, 14, 17, const Color(0xFFA6B0B7))
      ..kasten(48, 66, 10, 2.2, _dunkel, 0)
      ..linie(53, 77, 53, 85, _rot, 4)
      ..linie(36, 12, 36, 84, _dunkel, 2)
      ..eck([(33, 82), (36, 94), (39, 82)], _stahl);
    for (final (x, f) in const [(94.0, _rot), (124.0, _blau)]) {
      s
        ..eck([(x - 12, 82), (x + 12, 82), (x + 11, 62), (x, 50), (x - 11, 62)], _messing)
        ..eck([(x - 9, 79), (x + 9, 79), (x + 8, 63), (x, 54), (x - 8, 63)], f)
        ..rund(x, 69, 4, _creme);
    }
    s
      ..linie(86, 12, 98, 42, _hellholz, 2.4)
      ..linie(98, 12, 86, 42, _hellholz, 2.4)
      ..truhe(112);
  },
  'rittersaal': (s) => s
    ..wand(const Color(0xFF7A6A58), muster: 'ziegel')
    ..eck([(40, 100), (58, 100), (58, 56), (49, 48), (40, 56)], _rot)
    ..rund(49, 78, 5, _messing)
    ..eck([(132, 100), (150, 100), (150, 56), (141, 48), (132, 56)], _blau)
    ..rund(141, 78, 5, _messing)
    ..linie(94, 108, 94, 90, _dunkel, 1.6)
    ..kasten(74, 87, 40, 4, _dunkel)
    ..kerzen(78, 91)
    ..kerzen(96, 91)
    ..tisch(44, 96, h: 24, f: _dunkel)
    ..oval(56, 38, 16, 8, _messing)
    ..kasten(88, 38, 8, 12, _stahl, 2)
    ..oval(110, 38, 20, 5, _creme),
  'kapelle': (s) {
    s
      ..wand(const Color(0xFF8C8794), boden: const Color(0xFFA49C8E))
      ..bogen(80, 40, 30, 58, _dunkel);
    const farben = [_rot, _messing, _blau, _gruen, Color(0xFF6C4A86), _glut];
    for (var y = 0; y < 5; y++) {
      for (var x = 0; x < 2; x++) {
        s.kasten(83.0 + x * 12.5, 43.0 + y * 9.4, 11, 8, farben[(x + y * 2) % 6], y == 4 ? 4 : 0.5);
      }
    }
    s
      ..kasten(78, 11, 34, 20, _creme, 1)
      ..kasten(75, 30, 40, 4, _weiss)
      ..kerzen(38, 34)
      ..kasten(37, 32, 18, 3, _messing)
      ..kasten(45, 11, 3, 22, _messing);
    for (final x in const [122.0, 138.0]) {
      s
        ..kasten(x, 11, 14, 14, _dunkel, 1)
        ..kasten(x + 10, 11, 4, 28, _dunkel, 1);
    }
  },
  'burgkueche': (s) => s
    ..wand(const Color(0xFF8B6F57), muster: 'ziegel', boden: const Color(0xFF7C7266))
    ..bogen(44, 11, 50, 56, const Color(0xFF3B2A22))
    ..kasten(40, 64, 58, 6, _stahl)
    ..eck([(54, 12), (62, 34), (69, 20), (76, 36), (84, 12)], _glut)
    ..eck([(62, 12), (69, 24), (76, 12)], const Color(0xFFFFE9A8))
    ..linie(69, 64, 69, 50, _dunkel, 1.6)
    ..oval(57, 32, 24, 20, const Color(0xFF241812))
    ..tisch(104, 46, f: _hellholz)
    ..oval(110, 40, 15, 10, const Color(0xFFC98B4B))
    ..kasten(130, 40, 9, 13, _blau, 3)
    ..linie(106, 88, 148, 88, _dunkel, 2)
    ..oval(110, 68, 8, 18, _gruen)
    ..oval(124, 72, 8, 14, _messing)
    ..oval(138, 66, 8, 20, _gruen),
  'verlies': (s) {
    s
      ..wand(const Color(0xFF4E525C), muster: 'ziegel', boden: const Color(0xFF45443F))
      ..kasten(84, 62, 34, 24, _nacht);
    for (var i = 0; i < 5; i++) {
      s.linie(88.0 + i * 6.5, 62, 88.0 + i * 6.5, 86, _stahl, 2);
    }
    for (final x in const [44.0, 60.0]) {
      for (var i = 0; i < 5; i++) {
        s.ring(x, 84.0 - i * 6, 3, _stahl, 1.6);
      }
      s.ring(x, 50, 5.5, _stahl, 2.4);
    }
    s
      ..eck([(110, 12), (116, 26), (142, 26), (150, 12)], const Color(0xFFC9A24B))
      ..linie(118, 26, 112, 31, const Color(0xFFC9A24B), 1.6)
      ..linie(136, 26, 144, 32, const Color(0xFFC9A24B), 1.6)
      ..kasten(66, 11, 14, 14, _holz, 2)
      ..kasten(65, 20, 16, 2, _stahl, 0);
  },
  // Dampfer
  'bruecke': (s) {
    s
      ..wand(const Color(0xFF6D8590), boden: _hellholz)
      ..kasten(34, 50, 116, 36, _creme)
      ..kasten(37, 53, 34, 30, _nacht, 1)
      ..kasten(75, 53, 34, 30, _nacht, 1)
      ..kasten(113, 53, 34, 30, _nacht, 1)
      ..rund(130, 74, 4.5, const Color(0xFFF7E7B8))
      ..kasten(87, 11, 10, 22, _dunkel);
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 4;
      s.linie(92 + math.cos(a) * 21, 40 + math.sin(a) * 21, 92 - math.cos(a) * 21, 40 - math.sin(a) * 21, _holz, 3.4);
    }
    s
      ..ring(92, 40, 14, _hellholz, 5)
      ..rund(92, 40, 4, _messing)
      ..kasten(126, 11, 16, 26, _messing, 3)
      ..rund(134, 40, 9, _weiss)
      ..linie(134, 40, 139, 45, _rot, 2);
  },
  'sonnendeck': (s) {
    s
      ..wand(_nacht, muster: 'himmel', boden: _hellholz)
      ..kasten(18, 11, 150, 18, const Color(0xFF24506A), 0)
      ..linie(28, 40, 164, 40, _weiss, 2.4);
    for (var i = 0; i < 6; i++) {
      s.linie(34.0 + i * 24, 12, 34.0 + i * 24, 40, _weiss, 2);
    }
    for (final x in const [50.0, 98.0]) {
      s
        ..linie(x, 12, x + 28, 34, _holz, 2.6)
        ..linie(x + 24, 12, x + 6, 24, _holz, 2.6)
        ..eck([(x + 4, 17), (x + 30, 38), (x + 33, 34), (x + 8, 13)], x < 80 ? _rot : _messing);
    }
    s
      ..ring(144, 58, 9, _weiss, 6)
      ..ring(144, 58, 9, const Color(0x00000000), 0);
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2 + math.pi / 4;
      s.linie(144 + math.cos(a) * 7, 58 + math.sin(a) * 7, 144 + math.cos(a) * 11, 58 + math.sin(a) * 11, _rot, 4);
    }
  },
  'kajuete': (s) => s
    ..wand(const Color(0xFF8A6844), muster: 'streifen')
    ..bullauge(52, 68)
    ..bullauge(86, 68)
    ..kasten(74, 11, 74, 14, _dunkel, 2)
    ..kasten(78, 24, 66, 9, _weiss, 4)
    ..kasten(78, 24, 44, 11, _blau, 4)
    ..bild(112, 56, 32, 24, const Color(0xFFBBD2DB), motiv: 3)
    ..kasten(36, 11, 26, 18, const Color(0xFFA5743F), 3)
    ..kasten(44, 28, 10, 4, _dunkel, 2)
    ..kasten(41, 11, 3, 18, _messing, 0)
    ..kasten(54, 11, 3, 18, _messing, 0),
  'bordkueche': (s) => s
    ..wand(const Color(0xFFA8B7B0), boden: const Color(0xFF6E7776), muster: 'punkte')
    ..bullauge(120, 70)
    ..herd(38, f: const Color(0xFF2D3942))
    ..kasten(88, 11, 58, 30, _hellholz, 1)
    ..kasten(86, 40, 62, 4, _weiss)
    ..kasten(94, 44, 13, 16, const Color(0xFFC98B4B), 4)
    ..oval(112, 44, 14, 9, _rot)
    ..linie(36, 86, 82, 86, _dunkel, 2)
    ..linie(46, 86, 46, 74, _stahl, 2)
    ..rund(46, 72, 4, _stahl)
    ..linie(60, 86, 60, 72, _stahl, 2)
    ..kasten(56, 64, 8, 9, _stahl, 2)
    ..linie(74, 86, 74, 70, _hellholz, 2.6),
  'maschinenraum': (s) {
    s
      ..wand(const Color(0xFF55504E), boden: const Color(0xFF6B7074), muster: 'ziegel')
      ..kasten(36, 11, 52, 60, const Color(0xFF7A3A2A), 8)
      ..kasten(40, 66, 44, 5, _messing)
      ..rund(62, 32, 13, const Color(0xFF2A1A16))
      ..rund(62, 32, 9.5, _glut)
      ..rund(62, 32, 5, const Color(0xFFFFE9A8))
      ..kasten(56, 71, 12, 37, const Color(0xFF7A3A2A), 0);
    void rad(double x, double y, double g, Color f) {
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        s.linie(x, y, x + math.cos(a) * (g + 3.4), y + math.sin(a) * (g + 3.4), f, 5);
      }
      s
        ..rund(x, y, g, f)
        ..rund(x, y, g * 0.45, const Color(0xFF33302F));
    }

    rad(116, 40, 17, _stahl);
    rad(141, 65, 9, _messing);
    s
      ..linie(88, 58, 104, 80, _messing, 4)
      ..linie(104, 80, 160, 80, _messing, 4)
      ..rund(104, 80, 5, _weiss);
  },
  'laderaum': (s) => s
    ..wand(const Color(0xFF4A4F55), boden: const Color(0xFF5A4636))
    ..linie(18, 92, 168, 92, const Color(0xFF6D747A), 3)
    ..kiste(36, 11, 32, 28)
    ..kiste(42, 39, 24, 20, f: const Color(0xFFA5743F))
    ..kasten(74, 11, 24, 32, const Color(0xFF7F6A4A), 9)
    ..kasten(82, 41, 8, 5, _dunkel, 1)
    ..kiste(104, 11, 40, 22, f: const Color(0xFFA5743F))
    ..kiste(110, 33, 28, 24)
    ..linie(124, 108, 124, 74, _hellholz, 1.8)
    ..ring(124, 70, 4, _stahl, 2.4),
};
