import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import '../zeitraffer_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz;
import 'mime.dart' show Hand, Mime;
import 'stift.dart';

/// Oben oder links läuft der Film, daneben liegen die Hände zur Auswahl, und in der Mitte steht die Uhr mit der Kurbel.
class Zeitplan {
  Zeitplan(Rect frei, this.g, this.zahl) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final m = math.min(g.width / 60, g.height * 0.4 / 46), b = 60 * m, y = frei.top - 3;
      film = Rect.fromLTWH((g.width - b) / 2, y, b, 46 * m);
      final oben = film.bottom + (seitlich ? 1.4 : 4), unten = g.height * 0.805, h = unten - oben;
      if (h > 32) {
        // Drei Karten oben, je zwei links und rechts der Uhr.
        final z = (h * 0.31).clamp(9.0, 13.0), b = (g.width - 5) / 3;
        uhr = Offset(g.width / 2, oben + z + (h - z) / 2 + 0.6);
        radius = math.min((h - z) / 2 - 1.8, 12);
        final s = g.width / 2 - radius - 4.4, zz = math.min((h - z - 1) / 2, 13.0);
        _karten = [
          for (var i = 0; i < 3; i++) Rect.fromLTWH(1.5 + i * (b + 1), oben, b, z),
          for (var i = 0; i < 4; i++) Rect.fromCenter(center: Offset(i.isEven ? 1.5 + s / 2 : g.width - 1.5 - s / 2, uhr.dy + (i < 2 ? -0.5 : 0.5) * (zz + 1)), width: s, height: zz),
        ];
      } else {
        uhr = Offset(g.width / 2, oben + h / 2);
        radius = math.min(h / 2 - 1.8, 12);
        final s = (g.width / 2 - radius - 6) / 2, zz = (h - 1) / 2;
        _karten = [for (var i = 0; i < 8; i++) Rect.fromLTWH(i % 4 < 2 ? 1.5 + (i % 4) * (s + 1) : g.width - 1.5 - s - (3 - i % 4) * (s + 1), oben + (i ~/ 4) * (zz + 1), s, zz)];
      }
    } else {
      final m = math.min((g.height * 0.81 - 1) / 46, g.width * 0.56 / 60), b = 60 * m;
      film = Rect.fromLTWH(3.4, 1, b, 46 * m);
      final l = film.right + 5, r = g.width - 2, h = g.height - frei.top - 1.5, z = (h * 0.245).clamp(8.0, 12.0), s = (r - l - 3) / 4;
      _karten = [for (var i = 0; i < 8; i++) Rect.fromLTWH(l + (i % 4 + (i > 3 ? 0.5 : 0)) * (s + 1), frei.top - 0.5 + (i ~/ 4) * (z + 1), s, z)];
      final oben = _karten.last.bottom + 1;
      radius = math.min((g.height - oben) / 2 - 2.4, 13);
      uhr = Offset((l + r) / 2, (oben + g.height) / 2);
    }
  }

  /// Quer bekommen Meldungen diesen Teil der Breite.
  static double teil(Size g) => 0.56;

  final Size g;
  final int zahl;
  late final bool hoch;

  /// Wo der Film läuft (60 mal 46), und wo die Uhr steht.
  late final Rect film;
  late final Offset uhr;
  late final double radius;
  late final List<Rect> _karten;

  double get mass => film.width / 60;

  /// Die Löcher am Filmrand laufen links und rechts, sonst oben und unten.
  bool get seitlich => film.left > 2;
  Rect karte(int n) => _karten[n % _karten.length];

  /// Wo der Griff der Kurbel ist, wenn der Film bei [ort] steht.
  Offset griff(double ort) => uhr + Offset(math.sin(ort * 2 * math.pi), -math.cos(ort * 2 * math.pi)) * (radius + 0.2);
}

/// Wem ein Arm gehört.
enum Zeitarm { herr, schatten, diener, gast }

double _w(double u, double a, double b) => Curves.easeInOut.transform(((u - a) / (b - a)).clamp(0.0, 1.0));
double _zack(double u, double a, double b) => ((u - a) / (b - a)).clamp(0.0, 1.0);
Offset _o(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;

Paint _strich(Color f, double b, [StrokeCap ende = StrokeCap.round]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = ende
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = b
  ..color = f;

/// Wie weit alles auf dem Schreibtisch ist. [n] ist der laufende Schritt, [u] wie weit er ist.
class Filmbild {
  Filmbild(this.spiel, this.n, this.u, this.zeit) : um = spiel.um(n + u);

  final ZeitrafferSpiel spiel;
  final int n;
  final double u, zeit, um;

  double von(Zeitgriff g) {
    final i = spiel.schritte.indexWhere((s) => s.griff == g);
    return i < 0 || i > n ? 0 : (i < n ? 1 : u);
  }

  bool jetzt(Zeitgriff g) => n < spiel.schritte.length && spiel.schritte[n].griff == g && u > 0 && u < 1;
}

abstract final class Zeitmaler {
  static const _mappe = Rect.fromLTRB(16, 27.6, 42, 46), _brief = Offset(29, 36.6), _fach = Offset(45, 14.4), _klappe = Offset(44.5, 21.6), _tinte = Offset(47.6, 32.6), _lampe = Offset(26.4, 8.4);
  static const _bogen = Size(14, 13), _zeilen = [0.5, 0.96, 0.9, 0.84, 0.95, 0.72, 0.4];

  // ------------------------------------------------------------------ Zimmer

  /// Alles, was stillsteht. Das Fenster bleibt ein Loch, dahinter ist das Wetter.
  static void zimmer(Canvas c) {
    final s = Stift(c, 1201), z = MaterialZufall(1202);
    c.saveLayer(const Rect.fromLTWH(-1, -1, 62, 48), Paint());
    // Die Wand mit einem Damastmuster, das schon viele Jahre dort hängt.
    c.drawRect(const Rect.fromLTRB(-1, -1, 61, 28), Paint()..color = const Color(0xFF4C5F4E));
    for (var y = 0.0, i = 0; y < 26; y += 4.2, i++) {
      for (var x = i.isEven ? 0.0 : 2.6; x < 62; x += 5.2) {
        final p = Path()
          ..moveTo(x, y - 1.7)
          ..quadraticBezierTo(x + 1.7, y - 0.6, x, y + 1.7)
          ..quadraticBezierTo(x - 1.7, y - 0.6, x, y - 1.7);
        c
          ..drawPath(p, Paint()..color = const Color(0x1AF2E6B8))
          ..drawPath(p, _strich(const Color(0x22000000), 0.16));
      }
    }
    // Das Fenster.
    const f = Rect.fromLTRB(5, 2.4, 19.6, 21.6);
    s.koerper(Path()..addRect(f.inflate(1.3)), const Color(0xFFD9CFB6), h: 0.6);
    c.drawRect(f, Paint()..blendMode = BlendMode.clear);
    for (final r in const [Rect.fromLTRB(11.9, 2.4, 12.7, 21.6), Rect.fromLTRB(5, 11.4, 19.6, 12.1)]) {
      s.koerper(Path()..addRect(r), const Color(0xFFD9CFB6), h: 0.2);
    }
    s.koerper(Path()..addRect(const Rect.fromLTRB(2.8, 22.8, 21.8, 24.2)), const Color(0xFFD9CFB6), h: 0.8);
    for (final x in const [-1.0, 1.0]) {
      final m = 12.3 + x * 8.8, p = Path()
        ..moveTo(m - x * 3.4, -1)
        ..quadraticBezierTo(m - x * 3.6, 12, m + x * 0.6, 15)
        ..quadraticBezierTo(m - x * 0.6, 20, m - x * 0.8, 26)
        ..lineTo(m + x * 3.4, 26)
        ..lineTo(m + x * 3.6, -1)
        ..close();
      s.koerper(p, const Color(0xFF7A4A34), h: 0.7);
      for (var i = 0; i < 4; i++) {
        final d = x * (i * 1.3 - 1.4);
        c.drawPath(Path()
          ..moveTo(m + d, -1)
          ..quadraticBezierTo(m + d, 12, m + x * 1.4 + d * 0.3, 15)
          ..lineTo(m + d * 0.8 + x * 0.6, 26), _strich(const Color(0x33000000), 0.4));
      }
      s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(m + x * 1.4, 15), width: 4.8, height: 1.4), const Radius.circular(0.7))), const Color(0xFFC49A4A), h: 0.3);
    }
    // Der Sekretär.
    const k = Color(0xFF7A4A2A);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(31.4, 2.6, 58.4, 28)), k, h: 1.2);
    s.koerper(Path()..addRRect(RRect.fromLTRBR(30.4, 1, 59.4, 3, const Radius.circular(0.6))), ton(k, 0.06), h: 0.5);
    const innen = Rect.fromLTRB(32.6, 10, 57.2, 19.4);
    c.drawRect(innen, Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.bottomLeft, const [Color(0xFF1D100A), Color(0xFF3E2415)]));
    for (final x in const [38.4, 51.8]) {
      s.koerper(Path()..addRect(Rect.fromLTRB(x, 10, x + 0.6, 19.4)), ton(k, -0.15), h: 0.3);
    }
    // Zwei Bücher, „Briefe“ und „Geld“.
    for (final (x, h, fa) in const [(33.2, 7.8, Color(0xFF7C2F2A)), (35.6, 7.2, Color(0xFF2F4A5C))]) {
      s.koerper(Path()..addRRect(RRect.fromLTRBR(x, 19.2 - h, x + 2.1, 19.2, const Radius.circular(0.3))), fa, h: 0.3);
      for (final y in const [1.2, 1.8]) {
        c.drawLine(Offset(x + 0.2, 19.2 - h + y), Offset(x + 1.9, 19.2 - h + y), _strich(const Color(0xFFD8B25A), 0.16));
      }
    }
    // Umschläge und eine Siegellackstange rechts.
    for (var i = 0; i < 5; i++) {
      s.koerper(Path()..addRect(Rect.fromLTRB(52.8 + i * 0.75, 12.4 + z.zwischen(-0.4, 0.6), 53.2 + i * 0.75, 19.2)), Color.lerp(const Color(0xFFF3E9D2), const Color(0xFFD9CBAA), i / 5)!, h: 0.15);
    }
    // Die Platte, die man herunterklappt.
    final klappe = Path()
      ..moveTo(32, 19.6)
      ..lineTo(57.8, 19.6)
      ..lineTo(59.6, 25.6)
      ..lineTo(30.2, 25.6)
      ..close();
    maleHolz(s, klappe, ton(k, 0.12), h: 1.4);
    s.koerper(Path()
      ..moveTo(33.6, 20.3)
      ..lineTo(56.2, 20.3)
      ..lineTo(57.4, 24.6)
      ..lineTo(32.4, 24.6)
      ..close(), const Color(0xFF3F5B45), h: 0);
    // Die Gaslampe an der Wand.
    s
      ..strang(Path()
        ..moveTo(_lampe.dx, 15)
        ..quadraticBezierTo(_lampe.dx + 2.4, 13, _lampe.dx, 11.4), const Color(0xFFB58A3C), 0.6)
      ..metall(kreisPfad(Offset(_lampe.dx, 15.2), 1.2), const Color(0xFFC79A48))
      ..glas(_glas, const Color(0xFFE9E2D0), h: 0.2, dichte: 0.34);
    // Der Tisch.
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-1, 26.4, 61, 48)), const Color(0xFF6A3D22), h: 1.6);
    s.strich(const Offset(-1, 26.7), const Offset(61, 26.7), const Color(0x66FFD9A0), 0.3);
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(_mappe, const Radius.circular(0.8))), const Color(0xFF4A2A22), h: 0.6)
      ..koerper(Path()..addRect(Rect.fromLTRB(_mappe.left + 2.2, _mappe.top + 0.9, _mappe.right - 2.2, 47)), const Color(0xFFB9BFA2), h: 0);
    // Flecken vom Löschen, spiegelverkehrt und unlesbar.
    for (var i = 0; i < 26; i++) {
      final o = Offset(z.zwischen(_mappe.left + 3, _mappe.right - 5), z.zwischen(_mappe.top + 2, 45));
      c.drawLine(o, o + Offset(z.zwischen(0.6, 2), z.zwischen(-0.2, 0.2)), _strich(const Color(0x2230406A), 0.3));
    }
    c.restore();
  }

  /// Vor dem Fenster: erst grauer Nachmittag, dann Nacht mit Regen.
  static void _draussen(Canvas c, Filmbild b, double blitz) {
    const f = Rect.fromLTRB(5, 2.4, 19.6, 21.6);
    final daemmert = _w(b.um, 990, 1130), nacht = _w(b.um, 1080, 1200);
    final oben = misch(misch(const Color(0xFF9FB0BA), const Color(0xFF6A6480), daemmert), const Color(0xFF10162C), nacht), unten = misch(misch(const Color(0xFFD9DCD2), const Color(0xFFC98E6E), daemmert), const Color(0xFF1C2440), nacht);
    c
      ..save()
      ..clipRect(f)
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topLeft, f.bottomLeft, [misch(oben, const Color(0xFFE9ECFF), blitz), misch(unten, const Color(0xFFFFFFFF), blitz)]));
    final baum = misch(misch(const Color(0xFF5C6A5A), const Color(0xFF3A3440), daemmert), const Color(0xFF090C18), nacht), wind = math.sin(b.zeit * 1.3) * (0.2 + 0.7 * nacht);
    for (final (x, y, r) in const [(6.4, 16.5, 4.6), (18.4, 15.2, 5.4), (12.6, 19.6, 3.6)]) {
      c
        ..drawCircle(Offset(x + wind, y), r, Paint()..color = baum)
        ..drawRect(Rect.fromLTRB(x - 0.4, y, x + 0.4, 22), Paint()..color = baum);
    }
    c.drawRect(const Rect.fromLTRB(4, 20, 21, 23), Paint()..color = ton(baum, -0.2));
    if (nacht > 0) {
      final p = _strich(Color.fromRGBO(190, 205, 235, 0.32 * nacht), 0.12);
      for (var i = 0; i < 34; i++) {
        final x = 4 + (i * 7.31) % 17, y = 2 + (i * 5.17 + b.zeit * 34) % 21;
        c.drawLine(Offset(x, y), Offset(x - 0.5, y + 1.8), p);
      }
    }
    if (blitz > 0.05) {
      c.drawPath(vieleck(const [Offset(14.6, 2), Offset(12.4, 7.4), Offset(14.2, 7.6), Offset(11.2, 14), Offset(16.2, 6.6), Offset(14.2, 6.4), Offset(16, 2)]), Paint()..color = Color.fromRGBO(255, 255, 240, blitz));
    }
    c.restore();
  }

  // -------------------------------------------------------------------- Brief

  /// Eine Zeile Handschrift, unleserlich, aber mit fester Meinung. Die vierte hat genau fünf Wörter.
  static final _schrift = [
    for (var i = 0; i < _zeilen.length; i++)
      () {
        final z = MaterialZufall(1300 + i), y = 1.9 + i * 1.62, ende = 1 + (_bogen.width - 2) * _zeilen[i], p = Path();
        final worte = i == 3 ? const [1.5, 1.05, 2, 1.7, 2.1] : null;
        for (var x = i == 6 ? 7.0 : 1.0, w = 0; x < (i == 6 ? 12.4 : ende - 0.4); w++) {
          final l = worte == null ? math.min(z.zwischen(0.7, 2.4), ende + (i == 6 ? 6.0 : 0.0) - x) : (w < 5 ? worte[w] : 0.0);
          if (l <= 0) break;
          p.moveTo(x, y);
          final n = math.max(2, (l / 0.42).round());
          for (var k = 0; k < n; k++) {
            final a = x + l * k / n, b = x + l * (k + 1) / n;
            p.quadraticBezierTo((a + b) / 2 + 0.12, y - (k == 0 || z.zwischen(0, 1) > 0.8 ? 1.05 : 0.56), b, y - z.zwischen(0, 0.12));
          }
          x += l + 0.42;
        }
        return p;
      }(),
  ];

  /// Wo die Feder gerade steht, wenn [a] des Briefs geschrieben ist.
  static Offset _spitze(double a) {
    final x = (a * _zeilen.length).clamp(0.0, _zeilen.length - 0.001), i = x.floor(), t = x - i, y = 1.9 + i * 1.62, links = i == 6 ? 7.0 : 1.0, breit = i == 6 ? 5.4 : (_bogen.width - 2) * _zeilen[i];
    // Am Ende der Zeile geht die Hand zurück an den Anfang.
    final o = t < 0.86 ? Offset(links + breit * t / 0.86, y - 0.5 + 0.4 * math.sin(t * 60)) : _o(Offset(links + breit, y), Offset(1, y + 1.62), (t - 0.86) / 0.14) - Offset(0, 1.2 * math.sin((t - 0.86) / 0.14 * math.pi));
    return o - Offset(_bogen.width / 2, _bogen.height / 2);
  }

  /// Der Brief oder ein Stück davon, von der Höhe [von] bis [bis], um seine eigene Mitte. Jeder Schnitt hüpft einmal.
  static void bogen(Canvas c, double geschrieben, {double von = 0, double bis = 13, double schatten = 0.5}) {
    final b = _bogen.width / 2, h = _bogen.height / 2;
    final p = Path()..moveTo(-b, von - h);
    if (von > 0) {
      p
        ..lineTo(-0.5, von - h)
        ..lineTo(0, von - h - 0.28)
        ..lineTo(0.5, von - h);
    }
    p
      ..lineTo(b, von - h)
      ..lineTo(b, bis - h);
    if (bis < 13) {
      p
        ..lineTo(0.5, bis - h)
        ..lineTo(0, bis - h - 0.28)
        ..lineTo(-0.5, bis - h);
    }
    p
      ..lineTo(-b, bis - h)
      ..close();
    Stift(c, 1310).koerper(p, const Color(0xFFF6EBD0), h: schatten, glanz: 0.12, tief: 0.08);
    if (geschrieben <= 0) return;
    c
      ..save()
      ..clipPath(p)
      ..translate(-b, -h);
    final x = geschrieben * _zeilen.length, tinte = _strich(const Color(0xFF27336B), 0.2);
    for (final (i, zeile) in _schrift.indexed) {
      final t = ((x - i) / 0.86).clamp(0.0, 1.0);
      if (t <= 0) break;
      if (t < 1) {
        final links = i == 6 ? 7.0 : 1.0, breit = i == 6 ? 5.4 : (_bogen.width - 2) * _zeilen[i];
        c
          ..save()
          ..clipRect(Rect.fromLTRB(0, 0, links + breit * t, 14));
      }
      c.drawPath(zeile, tinte);
      if (t < 1) c.restore();
    }
    c.restore();
  }

  // --------------------------------------------------------------------- Arme

  /// Ein Arm, der bei [von] ins Bild kommt, mit der Hand bei [o].
  static void arm(Canvas c, Zeitarm wer, Offset o, Hand h, {required Offset von, double k = 0.72, bool links = false, double knick = 1}) {
    if (wer == Zeitarm.schatten) c.saveLayer(const Rect.fromLTWH(-20, -20, 100, 90), Paint()..colorFilter = const ColorFilter.mode(Color(0xF20B0B14), BlendMode.srcIn));
    final hand = h.mit(d: links ? 1 : -1), rueck = Offset(-math.sin(h.w), math.cos(h.w)), gelenk = o + rueck * 9.6 * k, m = _o(von, gelenk, 0.5) + Offset((links ? -3 : 3) * knick, 1);
    final (stoff, saum) = switch (wer) {
      Zeitarm.herr => (const Color(0xFF6E2A3C), const Color(0xFF3B1420)),
      Zeitarm.gast => (const Color(0xFF3A3C46), const Color(0xFFF2EFE6)),
      _ => (const Color(0xFF1C1B22), const Color(0xFFF2EFE6)),
    };
    final p = Path()
      ..moveTo(von.dx, von.dy)
      ..quadraticBezierTo(m.dx, m.dy, gelenk.dx, gelenk.dy);
    final breit = 9.8 * k;
    c
      ..drawPath(p.shift(Offset(0.8 * k, 1.8 * k)), _strich(const Color(0x4D000000), breit + 0.6, StrokeCap.butt))
      ..drawPath(p, _strich(ton(stoff, -0.55), breit + 0.7, StrokeCap.butt))
      ..drawPath(p, _strich(stoff, breit, StrokeCap.butt))
      ..drawPath(p.shift(Offset(-1.8 * k, -1.4 * k)), _strich(const Color(0x1FFFFFFF), breit * 0.3, StrokeCap.butt));
    if (wer == Zeitarm.gast) {
      for (final x in const [-0.3, -0.1, 0.1, 0.3]) {
        c.drawPath(p.shift(Offset(x * breit * math.cos(h.w), x * breit * math.sin(h.w).abs())), _strich(const Color(0x33E8E8F0), 0.14, StrokeCap.butt));
      }
    }
    // Der Saum: bei Lord Edmund abgesteppter Samt, bei den anderen eine Manschette.
    final a = gelenk + rueck * 1.4 * k, e = gelenk - rueck * 1.2 * k;
    c
      ..drawLine(a, e, _strich(ton(saum, -0.5), breit + 1.3, StrokeCap.butt))
      ..drawLine(a, e, _strich(saum, breit + 0.7, StrokeCap.butt));
    if (wer == Zeitarm.gast) c.drawCircle(gelenk + Offset(-math.cos(h.w), -math.sin(h.w)) * 2.6 * k, 0.8 * k, Paint()..color = const Color(0xFFD9B04A));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    Mime.hand(c, Offset.zero, hand, haut: switch (wer) { Zeitarm.herr => const Color(0xFFE6BFA0), Zeitarm.gast => const Color(0xFFDDB79C), _ => null });
    if (wer == Zeitarm.herr) {
      // Der Siegelring am kleinen Finger.
      c
        ..rotate(hand.w)
        ..scale(1.18 * hand.d, 1.18);
      final f = hand.f[4], w = -1.5 * 0.2 * hand.spreiz, r = const Offset(-3.5, -3.2) + Offset(math.sin(w), -math.cos(w)) * (f > 0.35 ? 2.4 * f : -0.4);
      Stift(c, 1320).metall(ovalPfad(r, 1.75, 0.95), const Color(0xFFD9A93A), h: 0.2);
      c.drawCircle(r, 0.62, Paint()..color = const Color(0xFF8E2F2A));
    }
    c.restore();
    if (wer == Zeitarm.schatten) c.restore();
  }

  /// Wo die Hand sein muss, damit Daumen und Zeigefinger bei [p] zusammenkommen.
  static Offset _halt(Offset p, double w, double k, {bool links = false}) {
    final x = (links ? 6.2 : -6.2) * 1.18 * k, y = -8.6 * 1.18 * k;
    return p - Offset(x * math.cos(w) - y * math.sin(w), x * math.sin(w) + y * math.cos(w));
  }

  static void _feder(Canvas c, Offset spitze, double w, [double k = 1]) {
    c
      ..save()
      ..translate(spitze.dx, spitze.dy)
      ..rotate(w)
      ..scale(k);
    final s = Stift(c, 1330);
    s.koerper(Path()
      ..moveTo(0.1, -4)
      ..quadraticBezierTo(3, -8, 1.6, -14.6)
      ..quadraticBezierTo(-1.4, -10, -0.7, -4.4)
      ..close(), const Color(0xFFF4F0E6), h: 0.3);
    s.strang(Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(0.4, -7, 1.5, -14), const Color(0xFFCDBE9C), 0.34, h: 0.15);
    c
      ..drawLine(Offset.zero, const Offset(0.05, -1.4), _strich(const Color(0xFF23306A), 0.36))
      ..restore();
  }

  static void _schere(Canvas c, Offset o, double w, double auf) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final s = Stift(c, 1340);
    for (final v in const [-1.0, 1.0]) {
      c
        ..save()
        ..rotate(v * auf);
      s
        ..metall(Path()
          ..moveTo(-7.4, 0)
          ..lineTo(0.4, -0.7 * v)
          ..lineTo(0.8, 0.4 * v)
          ..close(), const Color(0xFFC9CDD2), h: 0.35)
        ..linie(ovalPfad(Offset(4.2, 1.5 * v), 1.7, 1.15), const Color(0xFFB08A3A), 0.62)
        ..strich(Offset(0.4, 0), Offset(2.6, 1 * v), const Color(0xFFB08A3A), 0.7);
      c.restore();
    }
    s.metall(kreisPfad(Offset.zero, 0.42), const Color(0xFFE2C26A), h: 0.1);
    c.restore();
  }

  // --------------------------------------------------------------- Das Bild

  /// Der ganze Schreibtisch, so wie er in diesem Augenblick aussieht. [streifen]: die fünf Wörter. [heute] holt den nächsten Morgen herein.
  static void bild(Canvas c, ui.Image raum, Filmbild b, {String streifen = '', double heute = 0}) {
    final feder = b.von(Zeitgriff.feder), schere = b.von(Zeitgriff.schere), suche = b.von(Zeitgriff.suche), ordnung = b.von(Zeitgriff.ordnung), tee = b.von(Zeitgriff.tee), donner = b.von(Zeitgriff.donner), besuch = b.von(Zeitgriff.besuch);
    double schlag(double a) => donner > a && donner < 1 ? math.max(0, 1 - (donner - a) / 0.16) : 0;
    final blitz = b.jetzt(Zeitgriff.donner) ? math.max(schlag(0.22), 0.7 * schlag(0.42)) : 0.0, ruettelt = blitz * 0.5 * math.sin(b.zeit * 60);
    c.save();
    if (ruettelt != 0) c.translate(ruettelt, 0);
    if (heute > 0) {
      c.drawRect(const Rect.fromLTRB(5, 2.4, 19.6, 21.6), Paint()..shader = ui.Gradient.linear(const Offset(5, 2), const Offset(5, 22), const [Color(0xFFB9D2E4), Color(0xFFF6EFD8)]));
    } else {
      _draussen(c, b, blitz);
    }
    c.drawImageRect(raum, Rect.fromLTWH(0, 0, raum.width.toDouble(), raum.height.toDouble()), const Rect.fromLTWH(-1, -1, 62, 48), Paint()..filterQuality = FilterQuality.medium);

    // Drei Schubladen.
    for (var i = 0; i < 3; i++) {
      final auf = heute > 0 ? 0.0 : _w(suche, 0.1 + 0.22 * i, 0.22 + 0.22 * i) * (1 - _w(ordnung, 0.06 + 0.1 * i, 0.15 + 0.1 * i));
      _lade(c, i, auf);
    }
    // Das Bündel im Fach, und was obenauf liegt.
    final imFach = feder >= 0.94 && schere < 0.16, schief = heute > 0 ? 0.0 : _w(suche, 0.7, 0.8) * (1 - _w(ordnung, 0.36, 0.46));
    c
      ..save()
      ..translate(_fach.dx, _fach.dy + 0.4);
    final s = Stift(c, 1350);
    for (var i = 0; i < 5; i++) {
      final d = const [-0.5, 0.3, -0.2, 0.45, 0.0][i];
      c
        ..save()
        ..translate(d + schief * const [-3.4, 2.8, -1.6, 3.8, 0.6][i], i * -0.12 + schief * const [1, 0.6, -0.4, 1.4, 0.2][i])
        ..rotate(0.02 * d + schief * const [-0.4, 0.3, 0.16, 0.5, -0.12][i]);
      s.koerper(Path()..addRect(const Rect.fromLTRB(-4.7, -4, 4.7, 4)), Color.lerp(const Color(0xFFD8C8A2), const Color(0xFFEFE3C6), i / 4)!, h: 0.18);
      if (i == 4) {
        for (var y = -2.8; y < 3.4; y += 1.1) {
          c.drawLine(Offset(-3.8, y), Offset(3.4 - (y * 7).abs() % 2, y), _strich(const Color(0x8827336B), 0.16));
        }
      }
      c.restore();
    }
    c.restore();
    if (imFach) _an(c, _fach, 0.64, 0, () => bogen(c, 1, schatten: 0.2));
    // Der Streifen auf dem Bündel, bis Pell ihn nimmt.
    final streifenDa = schere >= 0.82 && ordnung < 0.5;
    if (streifenDa) _an(c, _fach + Offset(0.2 + schief * 1.4, 0.6 + schief), 0.64, -0.05 + 0.1 * schief, () => bogen(c, 1, von: 5.7, bis: 7.5, schatten: 0.3));

    // Auf dem Tisch: Brille, Tintenfass und Tasse.
    _an(c, const Offset(8.6, 41.4), 0.62, -0.2, () => maleFundstueck(c, 'brille', 1360));
    _an(c, _tinte, 0.74, 0, () => maleFundstueck(c, 'tintenfass', 1361));
    final federFrei = !(feder > 0.06 && feder < 0.7) && !(tee > 0.1 && tee < 0.94) && !(schere > 0.04 && schere < 0.96);
    if (federFrei) {
      if (heute > 0 || besuch >= 1 && heute > 0) {
        c
          ..save()
          ..translate(55, 40)
          ..rotate(-1.1);
        _feder(c, Offset.zero, 0, 0.8);
        c.restore();
      } else {
        _feder(c, _tinte + const Offset(0, 0.4), 0.42, 0.8);
      }
    }
    // Der erste Brief liegt auf der Mappe, solange er entsteht.
    if (feder < 0.72) _an(c, _brief, 1, 0.02, () => bogen(c, _zack(feder, 0.09, 0.68)));
    // Der zweite.
    if (tee > 0.05 && besuch < 1 && heute <= 0) _an(c, _brief, 1, -0.025, () => bogen(c, _zack(tee, 0.14, 0.9)));

    if (tee > 0 && heute <= 0) {
      final t = _w(tee, 0.02, 0.24), o = _o(const Offset(74, 40), const Offset(53.4, 40.4), t);
      _an(c, o, 0.86, 0, () => maleFundstueck(c, 'teetasse', 1362));
      if (tee < 0.4 && tee < 1) {
        final weg = _w(tee, 0.26, 0.4);
        arm(c, Zeitarm.diener, o + Offset(1.6 + 18 * weg, 5.6 + 4 * weg), const Hand(w: -0.75, f: [0.8, 1, 1, 0.95, 0.9], spreiz: 0.1), von: Offset(66 + 14 * weg, 50), k: 0.68);
      }
    }
    if (b.jetzt(Zeitgriff.feder)) _schreibt(c, feder, 0.09, 0.68, traegt: true);
    if (b.jetzt(Zeitgriff.tee)) _schreibt(c, tee, 0.14, 0.9);
    if (b.jetzt(Zeitgriff.schere)) _schneidet(c, schere, b.zeit);
    if (b.jetzt(Zeitgriff.suche)) _sucht(c, suche);
    if (b.jetzt(Zeitgriff.ordnung)) _raeumt(c, ordnung, streifen);

    // Das Licht des Zimmers liegt über allem.
    if (heute > 0) {
      c.drawRect(const Rect.fromLTWH(-1, -1, 62, 48), Paint()
        ..blendMode = BlendMode.softLight
        ..shader = ui.Gradient.radial(const Offset(12, 12), 50, const [Color(0x88FFF1CC), Color(0x00FFF1CC)]));
    } else {
      final abend = _w(b.um, 1000, 1180), aus = _w(donner, 0.44, 0.52), hell = misch(misch(const Color(0xFFFFFFFF), const Color(0xFFE2C6A4), abend), const Color(0xFF4A4668), aus);
      c.drawRect(const Rect.fromLTWH(-1, -1, 62, 48), Paint()
        ..blendMode = BlendMode.multiply
        ..color = misch(hell, const Color(0xFFFFFFFF), blitz * 0.8));
      _lampenlicht(c, b, donner);
      if (aus > 0) {
        // Nur noch das Feuer im Kamin, irgendwo links hinter dir.
        final f = aus * (0.8 + 0.12 * math.sin(b.zeit * 7) + 0.08 * math.sin(b.zeit * 13.7));
        c.drawRect(const Rect.fromLTWH(-1, -1, 62, 48), Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(const Offset(6, 52), 56, [Color.fromRGBO(255, 122, 40, 0.5 * f), Color.fromRGBO(255, 100, 30, 0.16 * f), const Color(0x00FF641E)], const [0, 0.5, 1]));
      }
      if (b.jetzt(Zeitgriff.besuch)) {
        c.saveLayer(const Rect.fromLTWH(-1, -1, 62, 48), Paint()..colorFilter = const ColorFilter.mode(Color(0xFFB98468), BlendMode.modulate));
        _besucht(c, besuch, b.zeit);
        c.restore();
      }
    }
    c.restore();
  }

  static void _an(Canvas c, Offset o, double k, double w, VoidCallback male) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    male();
    c.restore();
  }

  static Rect _front(int i) => Rect.fromLTWH(32.7 + 8.25 * i, 4, 7.8, 5.2);

  static void _lade(Canvas c, int i, double auf) {
    final s = Stift(c, 1370 + i), r = _front(i);
    if (auf > 0.02) {
      final tief = Rect.fromLTRB(r.left + 0.2, r.top, r.right - 0.2, r.top + 2.8 * auf + 0.4);
      c.drawRect(tief, Paint()..color = const Color(0xFF1A0E08));
      c
        ..save()
        ..clipRect(Rect.fromLTRB(r.left - 1, r.top - 4, r.right + 1, r.top + 3.2 * auf));
      // In jeder liegt etwas anderes, nur kein Brief.
      final o = Offset(r.center.dx, r.top + 1.6 * auf);
      switch (i) {
        case 0:
          _an(c, o + Offset(0.6, 2.4 - 3.4 * auf), 0.42, 0.2, () => maleFundstueck(c, 'zinnsoldat', 1380));
        case 1:
          for (final (x, f) in const [(-2.0, Color(0xFFD98A3A)), (0.1, Color(0xFF5E9A6A)), (2.1, Color(0xFFD9B84A))]) {
            s.koerper(ovalPfad(o + Offset(x, 1 - 1.6 * auf), 1, 0.7), f, h: 0.2);
          }
        default:
          _an(c, o + Offset(-0.6, 1.4 - 1.8 * auf), 0.4, -0.3, () => maleFundstueck(c, 'kuvert', 1381));
          _an(c, o + Offset(1.6, 1.8 - 1.8 * auf), 0.36, 0.4, () => maleFundstueck(c, 'umschlag', 1382));
      }
      c.restore();
    }
    final v = Rect.fromCenter(center: r.center + Offset(0, 3 * auf), width: r.width + 0.9 * auf, height: r.height + 0.5 * auf);
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(v, const Radius.circular(0.4))), const Color(0xFF8A5630), h: 0.3 + 1.2 * auf);
    s
      ..linie(Path()..addRect(v.deflate(0.8)), const Color(0x44000000), 0.2)
      ..metall(kreisPfad(v.center, 0.7), const Color(0xFFD0A047), h: 0.4);
  }

  static final _glas = Path()
    ..moveTo(_lampe.dx - 1.6, _lampe.dy + 3)
    ..quadraticBezierTo(_lampe.dx - 3.4, _lampe.dy, _lampe.dx - 2, _lampe.dy - 3.4)
    ..lineTo(_lampe.dx + 2, _lampe.dy - 3.4)
    ..quadraticBezierTo(_lampe.dx + 3.4, _lampe.dy, _lampe.dx + 1.6, _lampe.dy + 3)
    ..close();

  static void _lampenlicht(Canvas c, Filmbild b, double donner) {
    final an = _w(b.um, 1010, 1030) * (1 - _w(donner, 0.44, 0.5)), flackert = b.jetzt(Zeitgriff.donner) ? 0.7 + 0.3 * math.sin(b.zeit * 31) : 0.96 + 0.04 * math.sin(b.zeit * 5);
    if (an > 0) {
      final a = an * flackert;
      c
        ..drawCircle(_lampe, 34, Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(_lampe, 34, [Color.fromRGBO(255, 190, 96, 0.42 * a), Color.fromRGBO(255, 180, 90, 0.14 * a), const Color(0x00FFC86E)], const [0, 0.42, 1]))
        ..drawPath(_glas, Paint()..color = Color.fromRGBO(255, 226, 160, 0.92 * a))
        ..drawOval(Rect.fromCenter(center: _lampe + Offset(0, 0.6 - 0.2 * flackert), width: 1.5, height: 3 * flackert), Paint()..color = Color.fromRGBO(255, 255, 240, a));
    }
  }

  /// Die alte Hand mit der Feder. [traegt]: danach nimmt sie den Brief und legt ihn in den Sekretär.
  static void _schreibt(Canvas c, double u, double von, double bis, {bool traegt = false}) {
    const k = 0.74;
    final a = _zack(u, von, bis);
    if (!traegt || u < 0.71) {
      final herein = _w(u, 0, von), hinaus = traegt ? 0.0 : _w(u, bis, 1), spitze = _brief + _spitze(a), p = _o(_o(_tinte + const Offset(4, 8), spitze, herein), const Offset(54, 58), hinaus);
      const w = -0.5;
      final o = _halt(p + const Offset(0.7, -1.5), w, k);
      arm(c, Zeitarm.herr, o, Hand.spitz.mit(w: w), von: Offset(o.dx + 15, 60), k: k);
      _feder(c, p, 0.5, 0.86);
      return;
    }
    final t = _w(u, 0.73, 0.93), ort = _o(_brief, _fach, t) - Offset(0, 3 * math.sin(t * math.pi)), g = 1 - 0.36 * t, weg = _w(u, 0.94, 1);
    if (u < 0.94) _an(c, ort, g, 0.02 + 0.16 * math.sin(t * math.pi), () => bogen(c, 1, schatten: 0.5 + 1.6 * math.sin(t * math.pi)));
    const w = -0.34;
    final p = _o(ort + Offset(5.4, 5) * g, const Offset(60, 52), weg), o = _halt(p, w, k * 0.94);
    arm(c, Zeitarm.herr, o, Hand.spitz.mit(w: w), von: Offset(52 + 6 * weg, 62), k: k * 0.94);
  }

  /// Hinter dem Rücken: zwei Schnitte. Vorn schreibt Lord Edmund weiter und merkt nichts.
  static void _schneidet(Canvas c, double u, double t) {
    // Er beschriftet einen Umschlag.
    final da = _w(u, 0.02, 0.1) * (1 - _w(u, 0.9, 0.98));
    if (da > 0) {
      _an(c, _brief + Offset(0, 1 + 16 * (1 - da)), 0.92, -0.03, () => maleFundstueck(c, 'umschlag', 1391));
      final p = _brief + Offset(-3 + 6 * ((u * 5) % 1), 1.6 + 20 * (1 - da) + 0.3 * math.sin(u * 160)), o = _halt(p + const Offset(0.7, -1.5), -0.5, 0.74);
      arm(c, Zeitarm.herr, o, Hand.spitz.mit(w: -0.5), von: Offset(o.dx + 15, 62), k: 0.74);
      _feder(c, p, 0.5, 0.86);
    }
    final her = _w(u, 0.16, 0.28), ort = _o(_fach, _klappe + const Offset(-1.6, -0.6), her), g = 0.64 + 0.2 * her;
    final eins = _zack(u, 0.34, 0.48), zwei = _zack(u, 0.5, 0.64), fort = _w(u, 0.84, 0.97);
    if (u >= 0.16) {
      // Oben, Mitte, unten.
      final auf1 = _w(u, 0.46, 0.5), auf2 = _w(u, 0.62, 0.66), legt = _w(u, 0.7, 0.8), dort = _fach + const Offset(0.2, 0.6);
      if (u < 0.34) {
        _an(c, ort, g, 0.04, () => bogen(c, 1, schatten: 0.4 + her));
      } else {
        final raus = Offset(26 * fort, 3 * fort);
        _an(c, ort + Offset(0, -0.7 * auf1) + raus, g, 0.04 - 0.05 * auf1, () => bogen(c, 1, bis: 5.7));
        _an(c, ort + Offset(0, 0.7 * auf2) + raus, g, 0.04 + 0.05 * auf2, () => bogen(c, 1, von: 7.5));
        if (u < 0.82) _an(c, _o(ort, dort, legt), _z(g, 0.64, legt), _z(0.04, -0.05, legt), () => bogen(c, 1, von: 5.7, bis: 7.5, schatten: 0.3 + math.sin(legt * math.pi)));
        // Der Schnitt, solange er läuft.
        for (final (a, y) in [(eins, 5.7), (zwei, 7.5)]) {
          if (a > 0 && a < 1) _an(c, ort, g, 0.04, () => c.drawLine(Offset(7, y - 6.5), Offset(7 - 14 * a, y - 6.5), _strich(const Color(0xAA2A1C10), 0.24)));
        }
      }
    }
    // Die Hand, von der man nur einen Schatten sieht.
    const k = 0.62;
    if (u < 0.3) {
      final p = _o(const Offset(70, 20), u < 0.16 ? _fach + const Offset(4, 2) : ort + Offset(6, 2) * g, _w(u, 0.02, 0.15)), o = _halt(p, -1.1, k);
      arm(c, Zeitarm.schatten, o, Hand.spitz.mit(w: -1.1), von: Offset(math.max(66, o.dx + 12), o.dy + 6), k: k);
    } else if (u < 0.69) {
      final a = u < 0.49 ? eins : zwei, y = (u < 0.49 ? 5.7 : 7.5) - 6.5, herein = _w(u, 0.3, 0.34) * (1 - _w(u, 0.65, 0.69)), hopst = (a - 0.5).abs() < 0.05 ? -0.3 : 0.0;
      final p = _o(const Offset(70, 21), ort + Offset(7 - 14 * a, y + hopst) * g + const Offset(4.4, 0.2), herein), o = p + const Offset(8.6, 2.4);
      _schere(c, p, 0.12, 0.09 + 0.16 * (0.5 + 0.5 * math.cos(a * math.pi * 10)));
      arm(c, Zeitarm.schatten, o, const Hand(w: -1.25, f: [0.5, 0.25, 0.2, 0.1, 0], spreiz: 0.2), von: Offset(math.max(68, o.dx + 12), o.dy + 7), k: k);
    } else {
      final legt = _w(u, 0.7, 0.8), dort = _fach + const Offset(0.2, 0.6);
      final p = u < 0.83 ? _o(ort, dort, legt) + const Offset(4, 0.4) : ort + Offset(5 + 26 * fort, 2 + 3 * fort), o = _halt(p, -1.05, k), ho = _o(Offset(72, 22), o, _w(u, 0.69, 0.72));
      arm(c, Zeitarm.schatten, u < 0.72 ? ho : o, Hand.spitz.mit(w: -1.05), von: Offset(math.max(68, o.dx + 12), o.dy + 7), k: k);
    }
  }

  static double _z(double a, double b, double t) => a + (b - a) * t;

  /// Eine Schublade nach der anderen, und am Ende eine Hand, die nichts gefunden hat.
  static void _sucht(Canvas c, double u) {
    const k = 0.7;
    Offset zug(int i, double auf) => _front(i).center + Offset(0, 3 * auf + 0.2);
    late Offset p;
    var hand = Hand.spitz.mit(w: -0.12);
    if (u < 0.1) {
      p = _o(const Offset(56, 60), zug(0, 0), _w(u, 0, 0.09));
    } else if (u < 0.7) {
      final i = ((u - 0.1) / 0.22).floor().clamp(0, 2), t = (u - 0.1 - 0.22 * i) / 0.22;
      p = t < 0.55 ? zug(i, _w(u, 0.1 + 0.22 * i, 0.22 + 0.22 * i)) : (i == 2 ? _o(zug(2, 1), _fach + const Offset(3, 1), _w(t, 0.6, 1)) : _o(zug(i, 1), zug(i + 1, 0), _w(t, 0.6, 1)));
      // Zwischendurch wühlt sie.
      if (t > 0.4 && t < 0.62) p += Offset(math.sin(u * 220) * 0.9, -2.2);
    } else if (u < 0.82) {
      p = _fach + Offset(3 + 3.2 * math.sin(u * 90), 1 + 0.8 * math.cos(u * 70));
    } else {
      final t = _w(u, 0.82, 0.88), weg = _w(u, 0.93, 1);
      hand = Hand.mische(hand, const Hand(w: -0.2, f: [1, 1, 1, 1, 1], spreiz: 1), t);
      p = _o(_o(_fach + const Offset(3, 1), const Offset(43, 26), t), const Offset(56, 64), weg);
    }
    final o = _halt(p, hand.w, k);
    arm(c, Zeitarm.herr, o, hand, von: Offset(_z(54, o.dx + 6, 0.3), 64), k: k, knick: 1.4);
  }

  /// Zu, zu, zu. Dann das Bündel, und dann liegt da etwas.
  static void _raeumt(Canvas c, double u, String streifen) {
    const k = 0.64;
    if (u < 0.5) {
      late Offset p;
      if (u < 0.36) {
        final i = ((u - 0.04) / 0.1).floor().clamp(0, 2), t = ((u - 0.04) / 0.1 - i).clamp(0.0, 1.0), auf = 1 - _w(u, 0.06 + 0.1 * i, 0.15 + 0.1 * i), f = _front(i).center + Offset(1, 3 * auf + 1.4);
        final davor = i == 0 ? const Offset(70, 12) : _front(i - 1).center + const Offset(1, 1.4);
        p = _o(davor, f, _w(t, 0, 0.3));
      } else {
        p = _o(_front(2).center + const Offset(1, 1.4), _fach + const Offset(4.6, 2.2), _w(u, 0.35, 0.4)) + Offset(0.5 * math.sin(u * 120), 0);
      }
      final h = u > 0.46 ? Hand.mische(const Hand(w: -0.8, f: [0.6, 1, 1, 1, 0.9], spreiz: 0), Hand.spitz.mit(w: -0.8), _w(u, 0.46, 0.5)) : const Hand(w: -0.8, f: [0.6, 1, 1, 1, 0.9], spreiz: 0);
      arm(c, Zeitarm.diener, p + const Offset(4.6, 4.4), h, von: Offset(66, math.min(p.dy + 14, 36)), k: k);
      return;
    }
    // Er hält den Streifen ins Licht, so nah, dass man mitlesen kann.
    final t = _w(u, 0.5, 0.6), weg = _w(u, 0.89, 1), ort = _o(_o(_fach, const Offset(28.4, 21), t), const Offset(82, 26), weg), g = _z(0.64, 2.5, t);
    _an(c, ort, g, _z(-0.05, -0.03, t), () {
      Stift(c, 1395).koerper(Path()..addRect(const Rect.fromLTRB(-7, -0.95, 7, 0.95)), const Color(0xFFF6EBD0), h: 0.5, glanz: 0.12, tief: 0.08);
      final worte = streifen.split(' ');
      final satz = [for (final w in worte) TextPainter(text: TextSpan(text: w, style: const TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 1.5, height: 1, fontWeight: FontWeight.w700, color: Color(0xFF27336B))), textDirection: TextDirection.ltr)..layout()];
      const leer = 0.42;
      final breit = satz.fold(0.0, (a, w) => a + w.width) + leer * (satz.length - 1), m = math.min(1.0, 13 / breit);
      c
        ..save()
        ..scale(m);
      var x = -breit / 2;
      for (final (i, w) in satz.indexed) {
        final a = 0.16 + 0.84 * _w(u, 0.6 + 0.05 * i, 0.64 + 0.05 * i);
        c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, a));
        w.paint(c, Offset(x, -w.height / 2));
        c.restore();
        x += w.width + leer;
        w.dispose();
      }
      c.restore();
    });
    final p = ort + const Offset(6.4, 0.6) * g, o = _halt(p, -0.62, 0.8);
    arm(c, Zeitarm.diener, o, Hand.spitz.mit(w: -0.62), von: Offset(math.max(66, o.dx + 10), o.dy + 14), k: 0.8);
  }

  /// Im Feuerschein kommt ein schwarzer Ärmel, sieht auf die Uhr, und dann auf den Brief.
  static void _besucht(Canvas c, double u, double t) {
    const k = 0.78;
    final herein = _w(u, 0.04, 0.3), hin = _w(u, 0.56, 0.86), zittert = Offset(0, 0.2 * math.sin(t * 2));
    if (u < 0.6) {
      // Erst die Taschenuhr.
      final weg = _w(u, 0.48, 0.6), p = _o(const Offset(78, 30), const Offset(47, 25), herein * (1 - weg)) + zittert, o = _halt(p, -0.75, k);
      final s = Stift(c, 1397), schwung = math.sin(t * 2.6) * 0.16 * (1 - 0.6 * herein);
      c
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(schwung);
      s.strang(Path()
        ..moveTo(0, 0)
        ..lineTo(0, 5), const Color(0xFFD9B04A), 0.3);
      c.translate(0, 9.4);
      _an(c, Offset.zero, 0.86, 0, () => maleFundstueck(c, 'uhr', 1398));
      c.restore();
      arm(c, Zeitarm.gast, o, Hand.spitz.mit(w: -0.75), von: Offset(math.max(68, o.dx + 12), o.dy + 16), k: k);
    }
    if (u > 0.5) {
      final p = _o(const Offset(76, 40), const Offset(40.4, 38.4), hin) + zittert;
      arm(c, Zeitarm.gast, p, Hand(w: -1.05, f: [0.7, 1, 1, 0.95, 0.85], spreiz: 0.3 + 0.3 * (1 - hin)), von: Offset(math.max(66, p.dx + 14), p.dy + 12), k: k);
    }
  }

  // --------------------------------------------------------------- Der Film

  /// Der schwarze Rand mit den Löchern, der mitläuft.
  static void rand(Canvas c, Zeitplan p, double ort) {
    final f = p.film, schwarz = Paint()..color = const Color(0xFF14110F), loch = Paint()..color = const Color(0xFFCFC2A4), lauf = (ort * 14) % 1;
    c.save();
    if (p.seitlich) {
      for (final x in [f.left - 3, f.right]) {
        c.drawRect(Rect.fromLTWH(x, f.top - 2, 3, f.height + 4), schwarz);
      }
      c.clipRect(Rect.fromLTRB(f.left - 3, f.top, f.right + 3, f.bottom));
      for (var y = f.top - 3 + 3 * lauf; y < f.bottom + 3; y += 3) {
        for (final x in [f.left - 1.5, f.right + 1.5]) {
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: 1.3, height: 1.5), const Radius.circular(0.35)), loch);
        }
      }
    } else {
      c.drawRect(Rect.fromLTRB(-1, f.bottom, p.g.width + 1, f.bottom + 3), schwarz);
      for (var x = -3 + 3 * lauf; x < p.g.width + 3; x += 3) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, f.bottom + 1.5), width: 1.5, height: 1.3), const Radius.circular(0.35)), loch);
      }
    }
    c.restore();
  }

  /// Kratzer und Staub, wo ein Stück fehlt.
  static void kratzer(Canvas c, Rect f, double t, double a) {
    final z = MaterialZufall((t * 9).floor() + 77);
    c
      ..save()
      ..clipRect(f);
    for (var i = 0; i < 5; i++) {
      final x = z.zwischen(f.left, f.right);
      c.drawLine(Offset(x, f.top), Offset(x + z.zwischen(-1, 1), f.bottom), _strich(Color.fromRGBO(255, 248, 226, 0.3 * a * z.zwischen(0.3, 1)), 0.14));
    }
    for (var i = 0; i < 9; i++) {
      c.drawCircle(Offset(z.zwischen(f.left, f.right), z.zwischen(f.top, f.bottom)), z.zwischen(0.1, 0.4), Paint()..color = Color.fromRGBO(255, 248, 226, 0.5 * a));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Die Uhr

  static void uhr(Canvas c, double r) {
    final s = Stift(c, 1401);
    s
      ..metall(kreisPfad(Offset.zero, r + 1.5), const Color(0xFFB98C3E), h: 1.2)
      ..koerper(kreisPfad(Offset.zero, r - 1.1), const Color(0xFFF7F0DE), h: 0, glanz: 0.1, tief: 0.12);
    c.drawCircle(Offset.zero, r - 1.1, _strich(const Color(0x66301C08), 0.4));
    const roemisch = ['XII', 'I', 'II', 'III', 'IIII', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'];
    for (var i = 0; i < 60; i++) {
      final w = i * math.pi / 30, d = Offset(math.sin(w), -math.cos(w));
      c.drawLine(d * (r - 1.8), d * (r - (i % 5 == 0 ? 2.7 : 2.2)), _strich(const Color(0xFF3A2C1E), i % 5 == 0 ? 0.26 : 0.1));
    }
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      final t = TextPainter(text: TextSpan(text: roemisch[i], style: TextStyle(fontFamily: MSchriftFamilie.papierLesen, fontSize: r * 0.17, height: 1, fontWeight: FontWeight.w700, color: const Color(0xFF3A2C1E))), textDirection: TextDirection.ltr)..layout();
      final o = Offset(math.sin(w), -math.cos(w)) * (r * 0.66);
      t
        ..paint(c, o - Offset(t.width / 2, t.height / 2))
        ..dispose();
    }
  }

  static void zeiger(Canvas c, double r, double um) {
    final s = Stift(c, 1402);
    void z(double w, double l, double b) {
      c
        ..save()
        ..rotate(w);
      s.koerper(vieleck([Offset(-b, 1.4), Offset(-b * 1.3, -l * 0.55), Offset(0, -l), Offset(b * 1.3, -l * 0.55), Offset(b, 1.4)]), const Color(0xFF2B2320), h: 0.35);
      c.restore();
    }

    z(um / 720 * 2 * math.pi, r * 0.44, 0.42);
    z(um / 60 * 2 * math.pi, r * 0.68, 0.28);
    s.metall(kreisPfad(Offset.zero, 0.8), const Color(0xFFD0A047), h: 0.2);
  }

  /// Der Griff, an dem man dreht. [fest]: Die Uhr geht gerade nicht weiter.
  static void griff(Canvas c, Offset o, bool fest) => Stift(c, 1403)
    ..metall(kreisPfad(o, 2.5), const Color(0xFF8C6428), h: 0.8)
    ..koerper(kreisPfad(o, 1.9), fest ? const Color(0xFF7A4A34) : const Color(0xFFB4552A), h: 0.2, glanz: 0.4);

  // ------------------------------------------------------------------- Karten

  /// Eine Karte mit einer Hand darauf und dem, was sie dabeihat.
  static void karte(Canvas c, Size g, Zeitgriff was) {
    final r = Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), s = Stift(c, 1410 + was.index), h = RRect.fromRectAndRadius(r, const Radius.circular(0.9));
    s.koerper(Path()..addRRect(h), const Color(0xFFEADFC4), h: 0.7);
    final innen = r.deflate(0.8);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(innen, const Radius.circular(0.4)))
      ..drawRect(innen, Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.bottomRight, was == Zeitgriff.donner ? const [Color(0xFF1A2342), Color(0xFF3C4A78)] : const [Color(0xFF9DB0A0), Color(0xFF6D8274)]));
    // In der Karte ist Platz für ein Bild, das 15 breit und 11 hoch ist.
    c.scale(math.min(innen.width / 15, innen.height / 11));
    switch (was) {
      case Zeitgriff.feder:
        const p = Offset(-4.4, 3.4);
        for (final (i, l) in const [(0, 8.0), (1, 4.2)]) {
          c.drawLine(Offset(-6.6, 1.6 + i * 1.9), Offset(-6.6 + l * (i == 0 ? 0.4 : 0.44), 1.6 + i * 1.9), _strich(const Color(0xFF27336B), 0.3));
        }
        arm(c, Zeitarm.herr, _halt(p + const Offset(0.6, -1.3), -0.5, 0.62), Hand.spitz.mit(w: -0.5), von: const Offset(14, 14), k: 0.62);
        _feder(c, p, 0.5, 0.72);
      case Zeitgriff.schere:
        _schere(c, const Offset(-1.8, 0.4), 0.1, 0.24);
        arm(c, Zeitarm.schatten, const Offset(5, 1.8), const Hand(w: -1.25, f: [0.5, 0.25, 0.2, 0.1, 0], spreiz: 0.2), von: const Offset(18, 8), k: 0.56);
      case Zeitgriff.suche:
        arm(c, Zeitarm.herr, const Offset(0.6, 1.4), const Hand(w: -0.2, f: [1, 1, 1, 1, 1], spreiz: 1), von: const Offset(6, 16), k: 0.52);
        for (final (x, y, w) in const [(-5.6, -1.6, -0.3), (5.8, -2.6, 0.3)]) {
          final t = TextPainter(text: const TextSpan(text: '?', style: TextStyle(fontFamily: MSchriftFamilie.papierLesen, fontSize: 5, height: 1, fontWeight: FontWeight.w700, color: Color(0xFFF7EFD8))), textDirection: TextDirection.ltr)..layout();
          _an(c, Offset(x, y), 1, w, () => t.paint(c, Offset(-t.width / 2, -t.height / 2)));
          t.dispose();
        }
      case Zeitgriff.ordnung:
        for (var i = 0; i < 4; i++) {
          s.koerper(Path()..addRect(Rect.fromLTWH(-6.6 + 0.12 * i, 2.4 - 0.5 * i, 8, 2)), Color.lerp(const Color(0xFFD9CBAA), const Color(0xFFF6EBD0), i / 3)!, h: 0.15);
        }
        arm(c, Zeitarm.diener, const Offset(3.6, 0.2), const Hand(w: -1, f: [0.6, 1, 1, 1, 0.9], spreiz: 0), von: const Offset(17, 8), k: 0.52);
      case Zeitgriff.tee:
        arm(c, Zeitarm.diener, const Offset(3.6, 3), const Hand(w: -1.2, f: [0.8, 1, 1, 0.95, 0.9], spreiz: 0.1), von: const Offset(17, 8), k: 0.52);
        s.metall(ovalPfad(const Offset(-1.6, 1.6), 4.8, 1.2), const Color(0xFFC9CDD2), h: 0.3);
        _an(c, const Offset(-1.8, -1), 0.8, 0, () => maleFundstueck(c, 'teetasse', 1362));
      case Zeitgriff.donner:
        for (final (x, y, q) in const [(-3.4, -3.0, 2.4), (0.0, -3.8, 2.9), (3.4, -2.8, 2.4)]) {
          c.drawCircle(Offset(x, y), q, Paint()..color = const Color(0xFF8E98B8));
        }
        s.koerper(vieleck(const [Offset(0.8, -2), Offset(-2.4, 2.2), Offset(-0.2, 2.2), Offset(-1.6, 5.4), Offset(3, 0.8), Offset(0.8, 0.8), Offset(2.6, -2)]), const Color(0xFFFFE27A), h: 0.3);
      case Zeitgriff.besuch:
        const p = Offset(-2.2, -3.6);
        s.strang(Path()
          ..moveTo(p.dx, p.dy)
          ..lineTo(p.dx - 0.4, p.dy + 2.6), const Color(0xFFD9B04A), 0.3);
        _an(c, p + const Offset(-0.5, 5.4), 0.62, 0.06, () => maleFundstueck(c, 'uhr', 1398));
        arm(c, Zeitarm.gast, _halt(p, -0.75, 0.56), Hand.spitz.mit(w: -0.75), von: const Offset(15, 9), k: 0.56);
    }
    c.restore();
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(innen, const Radius.circular(0.4))), const Color(0x55301C08), 0.2);
  }
}
