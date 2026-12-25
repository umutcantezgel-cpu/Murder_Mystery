import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import '../kuerzen_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'kuerzen_orte.dart';
import 'mime.dart';
import 'stift.dart';

/// Das geteilte Bild: auf der einen Seite, wer zuhört, etwa jemand im Wohnzimmer mit dem Hörer am Ohr, auf der anderen dein Tisch mit den Zetteln.
class Kuerzplan {
  Kuerzplan(Rect frei, this.g, this.zahl) : oben = math.max(0, frei.top) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final schmal = g.height > g.width * 1.6, y = frei.top + (schmal ? 33 : 26);
      drueben = [Offset(-1, -1), Offset(g.width + 1, -1), Offset(g.width + 1, y - 3), Offset(-1, y + 3)];
      breite = schmal ? 36 : 30;
      steht = Offset(g.width * 0.58, y + 5);
      gross = Rect.fromLTRB(g.width * 0.04, y + 7, g.width * 0.96, g.height * (schmal ? 0.775 : 0.8));
      tisch = Rect.fromLTRB(1.4, y + 5, g.width - 1.4, g.height * (schmal ? 0.8 : 0.82));
      apparat = Offset(g.width / 2, gross.center.dy + 8);
    } else {
      final x = g.width * 0.37;
      drueben = [Offset(-1, -1), Offset(x + 3, -1), Offset(x - 3, g.height + 1), Offset(-1, g.height + 1)];
      breite = math.min(x * 0.92, g.height * 0.66);
      steht = Offset(x * 0.56, g.height * 0.86);
      gross = Rect.fromLTRB(x + 8, frei.top + 1, g.width - 6, g.height * 0.8);
      tisch = Rect.fromLTRB(x + 4.6, frei.top - 1, g.width - 2, g.height * 0.86);
      apparat = Offset(gross.center.dx, gross.center.dy + 9);
    }
  }

  /// Quer bekommen Meldungen diesen Teil der Breite.
  static double teil(Size g) => 0.42;

  final Size g;
  final int zahl;
  late final bool hoch;

  /// Unter der Kopfleiste fängt an, was man sehen soll.
  final double oben;

  /// Der Rand der anderen Bildhälfte.
  late final List<Offset> drueben;

  /// So breit ist, wer dort sitzt, und da ist die Mitte seiner Unterkante.
  late final double breite;
  late final Offset steht;

  /// Wo der Zettel liegt, an dem man streicht, wo alle liegen, und wo das Telefon steht, wenn es gebraucht wird.
  late final Rect gross, tisch;
  late final Offset apparat;

  int get _spalten => hoch ? 2 : math.min(3, (zahl / 2).ceil());

  /// Der [n]te Zettel auf dem Tisch, und wie schief er liegt.
  (Rect, double) zettel(int n) {
    final sp = _spalten, z = (zahl / sp).ceil(), b = tisch.width / sp, h = tisch.height / z;
    return (Rect.fromLTWH(tisch.left + (n % sp) * b, tisch.top + (n ~/ sp) * h, b, h).deflate(0.7), const [-0.022, 0.018, 0.026, -0.016, -0.02, 0.024][n % 6]);
  }
}

/// Wo welches Wort steht.
class Umbruch {
  Umbruch(List<String> worte, Size platz, double groesstens, {double zeile = 1.5}) {
    for (grad = groesstens; ; grad -= 0.08) {
      orte.clear();
      final leer = grad * 0.34;
      hoehe = grad * zeile;
      var x = 0.0, y = 0.0, breit = 0.0;
      for (final w in worte) {
        final t = Kuerzmaler.wort(w, grad), b = t.width;
        t.dispose();
        if (x > 0 && x + b > platz.width) {
          x = 0;
          y += hoehe;
        }
        orte.add(Rect.fromLTWH(x, y, b, hoehe));
        x += b + leer;
        breit = math.max(breit, x - leer);
      }
      if (grad < 1 || y + hoehe <= platz.height && breit <= platz.width) {
        final dy = (platz.height - y - hoehe) / 2;
        for (var i = 0; i < orte.length; i++) {
          orte[i] = orte[i].shift(Offset(0, dy));
        }
        return;
      }
    }
  }

  late double grad, hoehe;
  final orte = <Rect>[];
}

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Der Hörer klebt am Ohr, die andere Hand hat auch etwas zu sagen.
Haltung amHoerer(Mime m, double t, {required String was}) {
  final s = m.masse.dreh > 0 ? -1.0 : 1.0, h = switch (was) {
    'nein' => nein(m, t),
    'still' => ruhe(m, t)
      ..lid = t % 4 > 3.7 ? 1 : 0
      ..miene = 'traurig'
      ..kopfweg = const Offset(0, 1.4),
    'gut' => ruhe(m, t)
      ..nick = 0.8 * _s(t, 1.3)
      ..mund = 0.25 + 0.25 * _s(t, 3)
      ..miene = 'ruhig',
    'fragt' => ruhe(m, t)
      ..kopf = -0.08
      ..mund = 0.4 + 0.3 * _s(t, 3.4)
      ..miene = 'schief',
    'wartet' => ruhe(m, t)
      ..miene = t % 5 > 3.4 ? 'hoch' : 'schief',
    _ => ruhe(m, t)..miene = 'hin',
  };
  final ohr = Offset(50 + s * (m.masse.kopf + 3), m.masse.auge + 11), hand = Hand.faust.mit(w: -s * 0.35, d: -s);
  final frei = switch (was) {
    'nein' || 'fragt' => (Offset(50 - s * 26, 62 + 3 * _s(t, 1.6)), Hand.offen.mit(w: -s * (0.4 + 0.2 * _s(t, 1.6)))),
    'wartet' => (Offset(50 - s * 22, 82 + (t % 0.8 < 0.2 ? -1.6 : 0)), Hand.flach.mit(w: s * 1.2)),
    _ => (Offset(50 - s * 20, 90), Hand.flach.mit(w: s * 1.2)),
  };
  if (s < 0) {
    h
      ..a = ohr
      ..ha = hand
      ..ea = const Offset(1, 0.5)
      ..b = frei.$1
      ..hb = frei.$2
      ..wischA = 0;
  } else {
    h
      ..b = ohr
      ..hb = hand
      ..eb = const Offset(1, 0.5)
      ..a = frei.$1
      ..ha = frei.$2
      ..wischB = 0;
  }
  return h;
}

abstract final class Kuerzmaler {
  static const _blei = Color(0xFF3A3A40);

  static TextPainter wort(String t, double grad, {Color farbe = _blei}) =>
      TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1, fontWeight: FontWeight.w600, color: farbe)), textDirection: TextDirection.ltr)..layout();

  /// Beide Hälften ohne alles, was sich bewegt.
  static void raum(Canvas c, Kuerzplan p, [Kuerzort ort = Kuerzort.telefon]) {
    if (ort != Kuerzort.telefon) return Kuerzorte.raum(c, p, ort);
    final g = p.g, s = Stift(c, 911), z = MaterialZufall(912), alles = Rect.fromLTRB(-1, -1, g.width + 1, g.height + 1);
    maleHolz(s, Path()..addRect(alles), const Color(0xFF5E3D26), h: 0);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.gross.center, math.max(g.width, g.height) * 0.62, const [Color(0x00000000), Color(0xB0100804)]));
    // Die Salzstange, die jemand vergessen hat.
    final st = p.hoch ? Offset(g.width * 0.1, p.tisch.bottom + 4) : Offset(p.tisch.right - 16, g.height * 0.94);
    s.strang(Path()
      ..moveTo(st.dx, st.dy)
      ..lineTo(st.dx + 11, st.dy - 1.4), const Color(0xFFB8732E), 0.9);
    for (var i = 0; i < 12; i++) {
      final a = z.zwischen(0.05, 0.95);
      c.drawCircle(Offset(st.dx + 11 * a, st.dy - 1.4 * a + z.zwischen(-0.3, 0.2)), 0.13, Paint()..color = const Color(0xFFFFF6E4));
    }

    final d = vieleck(p.drueben), r = d.getBounds();
    c
      ..save()
      ..clipPath(d)
      ..drawRect(r, Paint()..color = const Color(0xFF8C7A4E));
    // Tapete, wie man sie damals schön fand.
    for (var y = r.top, i = 0; y < r.bottom + 6; y += 5.4, i++) {
      for (var x = r.left + (i.isEven ? 0 : 3.4); x < r.right + 6; x += 6.8) {
        c
          ..drawOval(Rect.fromCenter(center: Offset(x, y), width: 4.6, height: 6.4), Paint()..color = const Color(0x33402A12))
          ..drawOval(Rect.fromCenter(center: Offset(x, y), width: 3, height: 4.6), Paint()..color = const Color(0x55D9A94C))
          ..drawOval(Rect.fromCenter(center: Offset(x, y), width: 1.2, height: 2), Paint()..color = const Color(0x55743C1E));
      }
    }
    // Eine Stehlampe mit Tütenschirm.
    final l = Offset(p.hoch ? g.width * 0.9 : r.width * 0.13, p.steht.dy - p.breite * 0.98);
    s.strang(Path()
      ..moveTo(l.dx, l.dy)
      ..lineTo(l.dx + 0.6, r.bottom), const Color(0xFF3A3026), 0.6);
    s.koerper(Path()
      ..moveTo(l.dx - 4.4, l.dy + 2)
      ..lineTo(l.dx - 1.6, l.dy - 5)
      ..lineTo(l.dx + 2.2, l.dy - 5)
      ..lineTo(l.dx + 5, l.dy + 2)
      ..close(), const Color(0xFFF0D79A), h: 0.4);
    c.drawCircle(l + const Offset(0, 1), 16, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(l + const Offset(0, 1), 16, const [Color(0x66FFCB70), Color(0x00FFCB70)]));
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, const [Color(0x99100A04), Color(0x22100A04), Color(0x66100A04)], const [0, 0.45, 1]))
      ..restore();
  }

  /// Die helle Kante zwischen beiden Hälften.
  static void kante(Canvas c, Kuerzplan p, [Kuerzort ort = Kuerzort.telefon]) {
    final (a, b) = p.hoch ? (p.drueben[3], p.drueben[2]) : (p.drueben[1], p.drueben[2]);
    if (ort != Kuerzort.telefon) return Kuerzorte.kante(c, a, b, ort);
    c
      ..drawLine(a + const Offset(0.4, 0.7), b + const Offset(0.4, 0.7), Paint()
        ..strokeWidth = 1.5
        ..color = const Color(0x77000000))
      ..drawLine(a, b, Paint()
        ..strokeWidth = 1.1
        ..color = const Color(0xFFF3EAD2));
  }

  /// Der Hörer am Ohr, in Hundertsteln der Büste.
  static void hoerer(Canvas c, Mime m, Offset kopfweg) {
    final s = m.masse.dreh > 0 ? -1.0 : 1.0, x = m.masse.kopf, st = Stift(c, 921), oben = Offset(50 + s * (x + 0.5), m.masse.auge + 2) + kopfweg, unten = Offset(50 + s * (x * 0.62), m.masse.mund + 9) + kopfweg, d = unten - oben, n = Offset(-d.dy, d.dx) / d.distance * -s;
    st.strang(Path()
      ..moveTo(unten.dx, unten.dy + 2)
      ..quadraticBezierTo(unten.dx + s * 9, unten.dy + 26, 50 + s * 34, 110), const Color(0xFF241F1C), 1.3);
    st.strang(Path()
      ..moveTo(oben.dx, oben.dy)
      ..quadraticBezierTo((oben.dx + unten.dx) / 2 + n.dx * 7, (oben.dy + unten.dy) / 2 + n.dy * 7, unten.dx, unten.dy), const Color(0xFF2B2624), 4.6);
    st
      ..koerper(ovalPfad(oben - n * 1.2, 6.4, 8), const Color(0xFF2B2624), h: 0.6)
      ..koerper(ovalPfad(unten - n * 1.2, 7, 6.4), const Color(0xFF2B2624), h: 0.6);
  }

  /// Das Licht vom Fernseher, der dort noch läuft.
  static void flimmern(Canvas c, Kuerzplan p, double t) {
    final d = vieleck(p.drueben), r = d.getBounds(), a = 0.10 + 0.05 * math.sin(t * 9) * math.sin(t * 3.7) + (t % 2.3 < 0.08 ? 0.08 : 0);
    c.drawPath(d, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [Color.fromRGBO(120, 170, 255, a * 2.2), Color.fromRGBO(120, 170, 255, a * 0.4)]));
  }

  /// Nichts mehr in der Leitung.
  static void schnee(Canvas c, Kuerzplan p, double t, double a) {
    if (a <= 0.01) return;
    final d = vieleck(p.drueben), r = d.getBounds(), z = math.Random((t * 24).floor());
    c
      ..save()
      ..clipPath(d)
      ..drawRect(r, Paint()..color = Color.fromRGBO(28, 30, 34, 0.86 * a));
    for (var y = r.top; y < r.bottom; y += 0.8) {
      var x = r.left - z.nextDouble() * 6;
      while (x < r.right) {
        final l = 0.6 + z.nextDouble() * 5, h = z.nextDouble();
        if (h > 0.45) c.drawLine(Offset(x, y), Offset(x + l, y), Paint()..strokeWidth = 0.46..color = Color.fromRGBO(214, 222, 230, (h - 0.4) * 0.8 * a));
        x += l + z.nextDouble() * 7;
      }
    }
    c.restore();
  }

  /// Ein Blatt aus dem Notizbuch: Karos und oben die Löcher.
  static void blatt(Canvas c, Rect r, int nr, {double masch = 1.7, Kuerzort ort = Kuerzort.telefon}) {
    if (ort != Kuerzort.telefon) return Kuerzorte.blatt(c, r, nr, masch, ort);
    final s = Stift(c, 930 + nr);
    s.papier(Path()..addRect(r), const Color(0xFFF7F3E6), h: 0.5);
    final p = Paint()
      ..strokeWidth = 0.1
      ..color = const Color(0x4A6E96BE);
    for (var x = r.left + masch; x < r.right; x += masch) {
      c.drawLine(Offset(x, r.top), Offset(x, r.bottom), p);
    }
    for (var y = r.top + masch; y < r.bottom; y += masch) {
      c.drawLine(Offset(r.left, y), Offset(r.right, y), p);
    }
    for (var x = r.left + masch * 0.9; x < r.right - masch * 0.4; x += masch * 1.24) {
      c.drawCircle(Offset(x, r.top + masch * 0.6), masch * 0.27, Paint()..color = const Color(0xCC3A2616));
    }
  }

  static const _oben = 2.2, _rand = 1.8;

  /// Wo auf dem Blatt [r] geschrieben wird.
  static Rect feld(Rect r, {bool klein = false}) => klein ? Rect.fromLTRB(r.left + 0.9, r.top + 1.7, r.right - 0.9, r.bottom - 0.5) : Rect.fromLTRB(r.left + _rand, r.top + _oben, r.right - _rand, r.bottom - 1.2);

  /// Ein kleiner Zettel mit dem ganzen langen Satz. Null ist seine Mitte.
  static void zettel(Canvas c, Size g, Meldesatz satz, int nr, [Kuerzort ort = Kuerzort.telefon]) {
    final r = Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), f = feld(r, klein: true);
    blatt(c, r, nr, masch: 1.3, ort: ort);
    final u = Umbruch([for (final w in satz.worte) w.wort], f.size, 2.7, zeile: 1.12);
    for (final (i, w) in satz.worte.indexed) {
      final t = wort(w.wort, u.grad);
      t
        ..paint(c, f.topLeft + u.orte[i].topLeft)
        ..dispose();
    }
  }

  /// Ein Bleistiftstrich durch ein Wort, bis [a] gezogen, freihändig.
  static void strich(Canvas c, Rect r, int samen, double a, {double alpha = 1}) {
    if (a <= 0) return;
    final z = math.Random(samen * 77 + 5), p = Path(), y = r.center.dy + 0.1, l = r.left - 0.4, b = r.width + 0.8;
    for (var i = 0; i <= 12 * a; i++) {
      final o = Offset(l + b * i / 12, y + (z.nextDouble() - 0.5) * 0.55 + (i / 12 - 0.5) * (samen.isEven ? 0.5 : -0.5));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    final f = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c
      ..drawPath(p, f
        ..strokeWidth = 0.75
        ..color = Color.fromRGBO(50, 50, 56, 0.35 * alpha))
      ..drawPath(p, f
        ..strokeWidth = 0.4
        ..color = Color.fromRGBO(42, 42, 48, 0.9 * alpha));
  }

  /// Der Bleistift. Null ist die Spitze.
  static void bleistift(Canvas c) {
    c
      ..save()
      ..rotate(-0.86);
    final s = Stift(c, 951);
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(3, -0.9, 21, 0.9)), const Color(0xFFD9A22E), h: 0.8)
      ..koerper(vieleck(const [Offset(0, 0), Offset(3, -0.9), Offset(3, 0.9)]), const Color(0xFFE9C99A), h: 0.5)
      ..koerper(vieleck(const [Offset(0, 0), Offset(1, -0.3), Offset(1, 0.3)]), _blei, h: 0.1)
      ..metall(Path()..addRect(const Rect.fromLTRB(21, -0.95, 22.6, 0.95)), const Color(0xFFB9BCC0), h: 0.3)
      ..koerper(Path()..addRRect(RRect.fromLTRBR(22.6, -0.9, 25, 0.9, const Radius.circular(0.7))), const Color(0xFFD98A7C), h: 0.4);
    c
      ..drawLine(const Offset(3.2, -0.25), const Offset(20.8, -0.25), Paint()
        ..strokeWidth = 0.2
        ..color = const Color(0x88FFF0C0))
      ..restore();
  }

  /// Das Telefon des Pförtners, ohne Hörer. [druck]: Die Gabel ist unten. Null ist die Mitte.
  static void telefon(Canvas c, double druck) {
    final s = Stift(c, 960);
    const schwarz = Color(0xFF2C2826);
    s.koerper(Path()
      ..moveTo(-13, 9)
      ..quadraticBezierTo(-13.4, 3, -8.4, -3)
      ..quadraticBezierTo(-6, -6.6, -5, -7)
      ..lineTo(5, -7)
      ..quadraticBezierTo(6, -6.6, 8.4, -3)
      ..quadraticBezierTo(13.4, 3, 13, 9)
      ..quadraticBezierTo(0, 11.4, -13, 9)
      ..close(), schwarz, h: 1.2, glanz: 0.3);
    // Die Gabel: zwei Hörner und dazwischen, was man herunterdrückt.
    for (final x in const [-1.0, 1.0]) {
      s.koerper(Path()
        ..moveTo(x * 4, -6.6)
        ..lineTo(x * 8.6, -9.4)
        ..quadraticBezierTo(x * 9.4, -11.6, x * 8.4, -12.2)
        ..quadraticBezierTo(x * 7.6, -11, x * 7, -10)
        ..lineTo(x * 2.6, -8)
        ..close(), schwarz, h: 0.5, glanz: 0.3);
    }
    s.metall(Path()..addRRect(RRect.fromLTRBR(-3.6, -9.6 + 1.9 * druck, 3.6, -7.4 + 1.9 * druck, const Radius.circular(0.7))), const Color(0xFFC9CBCD), h: 0.5);
    s
      ..koerper(kreisPfad(const Offset(0, 1.4), 6), const Color(0xFF1D1A18), h: 0.4)
      ..metall(kreisPfad(const Offset(0, 1.4), 5.2), const Color(0xFFAFB3B6), h: 0.3)
      ..koerper(kreisPfad(const Offset(0, 1.4), 2), const Color(0xFFF1E7CC), h: 0.2);
    for (var i = 0; i < 10; i++) {
      final w = (i * 30 - 60) * math.pi / 180;
      c.drawCircle(const Offset(0, 1.4) + Offset(math.cos(w), math.sin(w)) * 3.6, 0.72, Paint()..color = const Color(0xFF1A1715));
    }
  }
}
