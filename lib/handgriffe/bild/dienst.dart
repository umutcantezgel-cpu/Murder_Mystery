import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import '../dienst_spiel.dart';
import 'geraet.dart' show maleHolz, messing;
import 'mime.dart' show Hand, Mime;
import 'stift.dart';

/// Wo was ist: oben oder links das Zimmer, daneben das Blatt mit den Zeilen.
class Dienstaufteilung {
  Dienstaufteilung(Rect frei, this.g, this.zahl) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final schmal = g.height > g.width * 1.6;
      buehne = Rect.fromLTRB(0, 0, g.width, frei.top + frei.height * (schmal ? 0.42 : 0.5));
      blatt = Rect.fromLTRB(1.4, buehne.bottom + 1.4, g.width - 1.4, math.min(frei.top + frei.height * 0.9, g.height - (schmal ? 22 : 17)));
    } else {
      buehne = Rect.fromLTRB(0, 0, g.width * teil(g), math.min(g.height * 0.86, g.width * teil(g) * 54 / 48));
      blatt = Rect.fromLTRB(buehne.right + 2, math.max(frei.top - 4, 7), g.width - 2.5, g.height - (teil(g) < 0.6 ? 12 : 8.5));
    }
    // Von 6 bis 54 muss alles zu sehen sein, und nichts Wichtiges darf unter die Überschrift.
    final w = buehne.width, h = buehne.height;
    mass = math.max(w / 76, [math.max(w / Dienstgriff.breit, h / Dienstgriff.hoch), w / 48, (h - frei.top) / 33].reduce(math.min));
    ecke = Offset(buehne.center.dx - Dienstgriff.breit / 2 * mass, buehne.bottom - Dienstgriff.hoch * mass);
    kopf = hoch ? 4.6 : math.min(5.4, blatt.height * 0.13);
    zeile = Size(blatt.width - 1.6, (blatt.height - kopf - 1) / zahl);
  }

  /// Liegt das Blatt neben dem Zimmer, bekommt das Zimmer diesen Teil der Breite.
  static double teil(Size g) => g.width > g.height * 1.9 ? 0.52 : 0.55;

  final Size g;
  final int zahl;
  late final bool hoch;
  late final Rect buehne, blatt;

  /// Das Zimmer füllt die Bühne ganz, was übersteht, wird abgeschnitten.
  late final double mass, kopf;
  late final Offset ecke;
  late final Size zeile;

  Offset insZimmer(Offset p) => (p - ecke) / mass;
  Offset ausZimmer(Offset p) => ecke + p * mass;
  Offset platz(double i) => Offset(blatt.center.dx, blatt.top + kopf + (i + 0.5) * zeile.height);
}

/// Was an den Handschuhen schon alles hängt.
class Handschuhe {
  const Handschuhe({this.tee = 0, this.tinte = 0, this.wachs = 0, this.neu = 0});

  final double tee, tinte, wachs, neu;
}

/// Was das Bild vom Spiel wissen muss.
class Dienststand {
  const Dienststand({required this.griff, required this.t, this.zeit = 0, this.ort, this.hand = Offset.zero, this.greift = false, this.brennt = const {}, this.schlaege = 0, this.schlag = 9, this.schwung = 0, this.licht = 0, this.schau = 0, this.schuhe = const Handschuhe()});

  /// Die wievielte Bewegung, wie weit sie ist, und die Uhr.
  final int griff;
  final double t, zeit;
  final Offset? ort;
  final Offset hand;
  final bool greift;
  final Set<int> brennt;
  final int schlaege;

  /// Sekunden seit dem letzten Tipp, wie sehr etwas schwingt, wie hell es irgendwo geworden ist, wie lange man das Fertige ansieht.
  final double schlag, schwung, licht, schau;
  final Handschuhe schuhe;

  bool get fertig => schau > 0;

  /// Wie weit Bewegung [n] ist.
  double bei(int n) => griff > n || fertig ? 1 : (griff == n ? t : 0);
}

double _weich(double t) => t * t * (3 - 2 * t);
double _zw(double t, double a, double b) => _weich(((t - a) / (b - a)).clamp(0.0, 1.0));

abstract final class Dienstmaler {
  static const raum = Rect.fromLTWH(0, 0, Dienstgriff.breit, Dienstgriff.hoch);
  static const _nacht = Color(0xFF17151F), _tapete = Color(0xFF2C3A36), _nuss = Color(0xFF5A3B26), _silber = Color(0xFFC9CDD2), _rock = Color(0xFF23222B);

  // ------------------------------------------------------------------ Hände

  static Paint _strich(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  /// Ein Arm im schwarzen Ärmel, der von unten ins Bild kommt, mit Handschuh. [links]: die Hand, mit der er arbeitet.
  static void arm(Canvas c, Offset o, Hand h, Handschuhe s, {bool links = true, Offset? von, double k = 1.12}) {
    final hand = h.mit(d: links ? 1 : -1), gelenk = o + Offset(-math.sin(h.w), math.cos(h.w)) * 8.4 * k, schulter = von ?? Offset(links ? 15 : 45, 58);
    final knick = Offset.lerp(schulter, gelenk, 0.45)! + Offset(links ? -4 : 4, 1.5);
    final p = Path()
      ..moveTo(schulter.dx, schulter.dy)
      ..quadraticBezierTo(knick.dx, knick.dy, gelenk.dx, gelenk.dy);
    c
      ..drawPath(p.shift(const Offset(1.2, 1.6)), _strich(const Color(0x55000000), 9.6))
      ..drawPath(p, _strich(const Color(0xFF0C0B10), 9.6))
      ..drawPath(p, _strich(_rock, 8.5))
      ..drawPath(p.shift(const Offset(-1.5, -1)), _strich(const Color(0x22FFFFFF), 2.4))
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    Mime.hand(c, Offset.zero, hand);
    c
      ..rotate(hand.w)
      ..scale(1.18 * hand.d, 1.18);
    _spuren(c, hand, s, links);
    c.restore();
  }

  static void _spuren(Canvas c, Hand h, Handschuhe s, bool links) {
    void fleck(Offset o, double r, Color f, double a) {
      if (a > 0) c.drawCircle(o, r, Paint()..color = f.withValues(alpha: f.a * a)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.35));
    }

    // Zwischen gestreckten Fingern sieht man die Naht.
    const wurzel = [Offset(4.2, 1), Offset(3.5, -3.6), Offset(1.2, -4.6), Offset(-1.2, -4.4), Offset(-3.5, -3.2)], lang = [6.6, 8.4, 9.6, 8.8, 6.8];
    for (var i = 1; i < 4; i++) {
      final e = math.min(h.f[i], h.f[i + 1]);
      if (e < 0.4 || h.kneif > 0.5) continue;
      final w = (2 - i) * 0.2 * h.spreiz, r = Offset(math.sin(w), -math.cos(w)), m = Offset.lerp(wurzel[i], wurzel[i + 1], 0.5)!;
      c.drawLine(m + r * 0.4, m + r * (math.min(lang[i], lang[i + 1]) * e * 0.8), _strich(const Color(0xAA6E685C), 0.42));
    }
    if (links) {
      fleck(const Offset(-2.6, 6.4), 1.5, const Color(0xCC8A5A2E), s.tee);
      fleck(const Offset(-0.7, 7.3), 0.8, const Color(0xAA8A5A2E), s.tee);
      // Drei Fingerspitzen, wie auf den Briefen.
      for (var i = 0; i < 3; i++) {
        final e = h.f[i + 1], w = (1 - i + 0.5) * 0.2 * h.spreiz, l = 1.4 + (lang[i + 1] - 1.4) * e;
        final o = i == 0 && h.kneif > 0.5 ? const Offset(6, -8) : e > 0.35 ? wurzel[i + 1] + Offset(math.sin(w), -math.cos(w)) * l : wurzel[i + 1] + const Offset(0, 0.4);
        fleck(o, 1.35, const Color(0xE62F3F85), s.tinte);
        fleck(o + const Offset(0.2, 1.6), 0.9, const Color(0x882F3F85), s.tinte);
      }
    }
    for (final (o, r) in const [(Offset(2.4, 1.6), 0.5), (Offset(-1, 3), 0.4), (Offset(3.4, 3.4), 0.35)]) {
      fleck(o, r, const Color(0xE6D9A63A), s.wachs);
    }
    if (s.neu > 0) {
      // Frisch aus der Schachtel: Man sieht noch, wo sie gefaltet waren.
      final f = _strich(Color.fromRGBO(120, 130, 150, 0.45 * s.neu), 0.3);
      c
        ..drawLine(const Offset(-4.6, 0.8), const Offset(4.4, 0.8), f)
        ..drawLine(const Offset(0, -4), const Offset(0, 5.4), f);
    }
  }

  static const _ruhtL = Offset(13, 48), _ruhtR = Offset(48, 48);
  static const _lockerL = Hand(w: 0.3, f: [0.6, 0.95, 1, 0.95, 0.9], spreiz: 0.4), _lockerR = Hand(w: -0.35, f: [0.6, 0.95, 1, 0.95, 0.9], spreiz: 0.4);

  static void _andere(Canvas c, Dienststand s, [Offset o = _ruhtR, Hand h = _lockerR]) => arm(c, o, h, s.schuhe, links: false);

  // ------------------------------------------------------------------- Uhr

  /// Die Taschenuhr, die sagt, welche Zeile dran ist, auf einer Hand im Handschuh.
  static void uhrgrund(Canvas c) {
    final s = Stift(c, 311);
    c.drawRect(raum.inflate(8), Paint()..color = _nacht);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-9, -9, 69, 56)), const Color(0xFF3A2A20), h: 0);
    c.drawRect(raum.inflate(9), Paint()..shader = ui.Gradient.radial(const Offset(30, 24), 38, const [Color(0x44FFDF9A), Color(0x00000000), Color(0xAA06050A)], const [0, 0.55, 1]));
  }

  static void uhr(Canvas c, double stunde, Dienststand s) {
    const m = Offset(30, 26.5);
    arm(c, const Offset(30, 35), const Hand(f: [0.9, 1, 1, 1, 1], spreiz: 0.7), s.schuhe, von: const Offset(24, 66), k: 1.75);
    final st = Stift(c, 312), kette = Path()
      ..moveTo(30, 11)
      ..cubicTo(33, 6, 44, 9, 46, 3)
      ..cubicTo(47, 0, 52, 0, 56, -4);
    c.drawPath(kette, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = const Color(0xFF8E9299));
    st
      ..metall(kreisPfad(const Offset(30, 11.6), 1.7), _silber)
      ..metall(kreisPfad(m, 13.4), _silber, h: 1.6)
      ..koerper(kreisPfad(m, 11.6), const Color(0xFFF6F0E0), h: 0, tief: 0.08);
    for (var i = 0; i < 60; i++) {
      final w = i / 30 * math.pi, r = Offset(math.sin(w), -math.cos(w));
      st.strich(m + r * 10.9, m + r * (i % 5 == 0 ? 10 : 10.5), const Color(0xFF3A3630), i % 5 == 0 ? 0.3 : 0.12);
    }
    const zahlen = ['XII', 'I', 'II', 'III', 'IIII', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI'];
    for (final (i, z) in zahlen.indexed) {
      final w = i / 6 * math.pi;
      _text(c, z, m + Offset(math.sin(w), -math.cos(w)) * 8.3, 2.1, const Color(0xFF2B2722), dreh: w);
    }
    void zeiger(double w, double l, double b) {
      c
        ..save()
        ..translate(m.dx, m.dy)
        ..rotate(w)
        ..drawPath(vieleck([Offset(-b, 1.6), Offset(-b * 1.2, -l * 0.62), Offset(0, -l), Offset(b * 1.2, -l * 0.62), Offset(b, 1.6)]).shift(const Offset(0.3, 0.4)), Paint()..color = const Color(0x44000000))
        ..drawPath(vieleck([Offset(-b, 1.6), Offset(-b * 1.2, -l * 0.62), Offset(0, -l), Offset(b * 1.2, -l * 0.62), Offset(b, 1.6)]), Paint()..color = const Color(0xFF26324E))
        ..restore();
    }

    zeiger(stunde / 6 * math.pi, 6, 0.5);
    zeiger((stunde % 1) * 2 * math.pi, 9.4, 0.36);
    st
      ..kreis(m, 0.7, const Color(0xFF26324E))
      ..hauch(m + const Offset(-4.6, -5.4), 5, const Color(0x40FFFFFF));
  }

  static void _text(Canvas c, String t, Offset m, double grad, Color f, {double dreh = 0, String? schrift}) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: schrift ?? MSchriftFamilie.papierHand, fontSize: grad, fontWeight: FontWeight.w700, color: f)), textDirection: TextDirection.ltr)..layout();
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(dreh);
    p
      ..paint(c, Offset(-p.width / 2, -p.height / 2))
      ..dispose();
    c.restore();
  }

  // ------------------------------------------------------------------ Blatt

  /// Das Blatt: mit dem Lineal gezogen, wie alles, was er schreibt.
  static void blatt(Canvas c, Dienstaufteilung a) {
    final s = Stift(c, 320), r = a.blatt;
    maleHolz(s, Path()..addRect(Rect.fromLTRB(a.hoch ? -1 : a.buehne.right, a.hoch ? a.buehne.bottom : -1, a.g.width + 1, a.g.height + 1)), const Color(0xFF3B2B22), h: 0);
    s.papier(eckPfad(r.center, r.width, r.height, 0.4), const Color(0xFFF3ECD8), h: 0.8);
    for (var i = 0; i <= a.zahl; i++) {
      final y = r.top + a.kopf + i * a.zeile.height;
      s.strich(Offset(r.left + 1, y), Offset(r.right - 1, y), const Color(0x556A7A98), 0.12);
    }
    final x = r.left + zeitbreit;
    s
      ..strich(Offset(x, r.top + a.kopf), Offset(x, r.bottom - 0.6), const Color(0x55A06A5A), 0.14)
      ..strich(Offset(r.left + 1, r.top + a.kopf), Offset(r.right - 1, r.top + a.kopf), const Color(0x993A4460), 0.24);
  }

  static const zeitbreit = 8.6;

  static void kopf(Canvas c, Dienstaufteilung a, String text) => _text(c, text, Offset(a.blatt.center.dx, a.blatt.top + a.kopf * 0.54), math.min(3.6, a.kopf * 0.74), const Color(0xFF27304A));

  static TextPainter _schrift(String text, double grad, bool tinte) => TextPainter(
    text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1, fontWeight: tinte ? FontWeight.w700 : FontWeight.w600, color: tinte ? const Color(0xFF1E2A52) : const Color(0xFF6B6A70))),
    textDirection: TextDirection.ltr,
  )..layout();

  /// So groß darf die Schrift sein, damit jede Zeile auf ihren Platz passt. Alle sind gleich groß geschrieben.
  static double schriftgrad(Size g, Iterable<String> texte) {
    var grad = math.min(2.75, g.height * 0.62);
    for (final t in texte) {
      final p = _schrift(t, grad, true);
      grad = math.min(grad, grad * (g.width - zeitbreit - 0.8) / p.width);
      p.dispose();
    }
    return grad;
  }

  /// Eine Zeile. Mit Tinte steht die Uhrzeit davor. [zittert]: Hier wollte die Hand nicht.
  static void zeile(Canvas c, Size g, String um, String text, {required double grad, required bool tinte, bool zittert = false}) {
    final f = tinte ? const Color(0xFF1E2A52) : const Color(0xFF6B6A70);
    if (tinte) {
      final z = _schrift(um, math.min(2.6, grad), true);
      z
        ..paint(c, Offset(-g.width / 2 + zeitbreit / 2 - 0.4 - z.width / 2, -z.height / 2 + 0.1))
        ..dispose();
    }
    final t = _schrift(text, grad, tinte), o = Offset(-g.width / 2 + zeitbreit + 0.2, -t.height / 2 + 0.1);
    if (!zittert) {
      t.paint(c, o);
    } else {
      // Jedes Zeichen für sich, und keins sitzt.
      final z = MaterialZufall(77);
      for (var i = 0; i < text.length; i++) {
        final b = t.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1));
        if (b.isEmpty || text[i] == ' ') continue;
        final m = o + b.first.toRect().center + Offset(z.zwischen(-0.1, 0.1), z.zwischen(-0.42, 0.42)) * (grad / 2.75);
        _text(c, text[i], m, grad, f, dreh: z.zwischen(-0.16, 0.16));
      }
      c.drawPath(Path()
        ..moveTo(o.dx + t.width * 0.6, t.height / 2 + 0.2)
        ..relativeQuadraticBezierTo(3, 0.8, 5, -0.3)
        ..relativeQuadraticBezierTo(2, -0.6, 4, 0.5), _strich(f.withValues(alpha: 0.7), 0.16));
    }
    t.dispose();
  }

  // ----------------------------------------------------------------- Zimmer

  /// Alles, was sich in einem Zimmer nicht rührt.
  static void zimmer(Canvas c, Dienstmotiv m) {
    final s = Stift(c, 330 + m.index);
    c.drawRect(raum.inflate(9), Paint()..color = _nacht);
    switch (m) {
      case Dienstmotiv.tee:
        _teezimmer(s);
      case Dienstmotiv.loeffel:
        _kuechentisch(s);
      case Dienstmotiv.schluessel:
        _halle(s);
      case Dienstmotiv.donner:
        _kaminsims(s);
      case Dienstmotiv.lampen:
        _lampenwand(s);
      case Dienstmotiv.silber:
        _silberkasten(s);
      case Dienstmotiv.kissen:
        _feuerplatz(s);
      case Dienstmotiv.klopfen:
        _tuer(s);
    }
  }

  static void _wand(Stift s, double unten, [Color f = _tapete]) {
    s.c.drawRect(Rect.fromLTRB(-9, -9, 69, unten), Paint()..color = f);
    // Kleine Raben, Reihe für Reihe, wie überall in diesem Haus.
    for (var y = -6.0; y < unten - 1; y += 5) {
      for (var x = -8 + (((y + 6) / 5).round().isOdd ? 2.5 : 0.0); x < 69; x += 5) {
        final p = Path()
          ..moveTo(x - 1.1, y + 0.4)
          ..quadraticBezierTo(x, y - 1.2, x + 0.9, y - 0.3)
          ..lineTo(x + 1.4, y - 0.1)
          ..lineTo(x + 0.8, y + 0.2)
          ..quadraticBezierTo(x + 0.2, y + 0.9, x - 1.1, y + 0.4);
        s.c.drawPath(p, Paint()..color = ton(f, 0.07));
      }
    }
  }

  static void _schein(Canvas c, Offset m, double r, [double a = 1]) => c.drawRect(raum.inflate(9), Paint()..shader = ui.Gradient.radial(m, r, [Color.fromRGBO(255, 214, 140, 0.34 * a), Color.fromRGBO(255, 190, 110, 0.08 * a), const Color(0x8C05040A)], const [0, 0.45, 1]));

  static void _teezimmer(Stift s) {
    final c = s.c;
    _wand(s, 16);
    // Er sitzt mit dem Rücken zu uns und liest. Er sieht nicht auf.
    s
      ..koerper(Path()..addRRect(RRect.fromLTRBAndCorners(33, 1, 53, 22, topLeft: const Radius.circular(8), topRight: const Radius.circular(8))), const Color(0xFF6A4A35), h: 0.8)
      ..linie(Path()..addRRect(RRect.fromLTRBAndCorners(35, 3, 51, 22, topLeft: const Radius.circular(6.4), topRight: const Radius.circular(6.4))), const Color(0x44FFD9A0), 0.3);
    for (final x in [38.5, 43.0, 47.5]) {
      s.kreis(Offset(x, 9 + (x == 43 ? 1.4 : 0)), 0.55, const Color(0xFF4A3020));
    }
    for (var i = 0; i < 16; i++) {
      final x = 38 + i * 0.66;
      s.linie(Path()
        ..moveTo(x, 1.4)
        ..quadraticBezierTo(x + 0.4, -2.2 - (i % 5) * 0.4, x + (i.isEven ? 1.3 : -0.8), -1.8 - (i % 3) * 0.6), const Color(0xFFD8D6D2), 0.5);
    }
    s
      ..koerper(gedreht(eckPfad(Offset.zero, 9, 6, 0.4), 0.16, const Offset(57, 12)), const Color(0xFF3E5560))
      ..koerper(gedreht(eckPfad(Offset.zero, 8, 5, 0.2), 0.16, const Offset(56.8, 11.6)), const Color(0xFFEDE3CC), h: 0);
    // Der Tisch und das Tablett.
    maleHolz(s, ovalPfad(const Offset(30, 38), 84, 52), _nuss, h: 1.2);
    s
      ..metall(ovalPfad(const Offset(31, 31), 53, 27), const Color(0xFFB4B8BE), h: 0.8)
      ..linie(ovalPfad(const Offset(31, 31), 49, 24), const Color(0x66FFFFFF), 0.3)
      ..koerper(ovalPfad(const Offset(31, 31), 48, 23), const Color(0xFFA6ABB2), h: 0, glanz: 0.3);
    // Die Untertasse, die Zuckerdose und das Milchkännchen.
    s.koerper(ovalPfad(const Offset(35, 32), 16, 6.4), const Color(0xFFF2EEE6), h: 0.5);
    s.linie(ovalPfad(const Offset(35, 32), 14.4, 5.4), const Color(0xFF6E86A8), 0.24);
    _milch(s, const Offset(23, 38));
    s
      ..koerper(Path()
        ..moveTo(43, 34)
        ..quadraticBezierTo(43, 41, 49, 41)
        ..quadraticBezierTo(55, 41, 55, 34)
        ..close(), const Color(0xFFF2EEE6), h: 0.6)
      ..koerper(ovalPfad(const Offset(49, 34), 12, 4), const Color(0xFFD9D4C8), h: 0);
    for (final (x, y) in const [(45.6, 34.2), (49.0, 34.6), (52.2, 34.0), (47.4, 33.2)]) {
      s.koerper(gedreht(eckPfad(Offset.zero, 2, 1.8, 0.3), x * 0.7, Offset(x, y)), const Color(0xFFFFFDF6), h: 0.2);
    }
    _schein(c, const Offset(28, 22), 40);
  }

  static void _milch(Stift s, Offset o) {
    s
      ..linie(Path()
        ..moveTo(o.dx - 3, o.dy - 2.6)
        ..cubicTo(o.dx - 7, o.dy - 3, o.dx - 6, o.dy + 3, o.dx - 2.6, o.dy + 2), const Color(0xFFD9D4C8), 0.9)
      ..koerper(Path()
        ..moveTo(o.dx - 3, o.dy - 4)
        ..cubicTo(o.dx - 4.6, o.dy + 1, o.dx - 4, o.dy + 4.4, o.dx, o.dy + 4.4)
        ..cubicTo(o.dx + 4, o.dy + 4.4, o.dx + 4.6, o.dy + 1, o.dx + 3, o.dy - 4)
        ..close(), const Color(0xFFF2EEE6), h: 0.5)
      ..koerper(ovalPfad(o + const Offset(0.4, -4), 7, 2), const Color(0xFFFFFFFF), h: 0);
  }

  static void _kuechentisch(Stift s) {
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-9, -9, 69, 56)), const Color(0xFF6E5138), h: 0);
    // Das Tuch, auf dem die Löffel liegen sollen.
    s.papier(gedreht(eckPfad(Offset.zero, 52, 20, 0.6), 0, const Offset(30, 25)), const Color(0xFFE9E4D8), h: 0.7);
    for (final y in [16.4, 33.6]) {
      s.strich(Offset(5.6, y), Offset(54.4, y), const Color(0xFF6E86A8), 0.4);
    }
    // Zwei Becher, einer mit einem S.
    for (final (x, t) in const [(45.0, 'S'), (54.0, '')]) {
      s
        ..linie(Path()..addArc(Rect.fromCenter(center: Offset(x + 3.4, 8.6), width: 4, height: 5), -1.4, 2.8), const Color(0xFFB9C2CC), 0.9)
        ..koerper(Path()..addRRect(RRect.fromLTRBR(x - 3.2, 4, x + 3.2, 13, const Radius.circular(1))), const Color(0xFFCFD6DC), h: 0.7);
      if (t.isNotEmpty) _text(s.c, t, Offset(x, 8.8), 5, const Color(0xFF4A5C78));
    }
    // Die Dose und der gefaltete Lappen. Beides bleibt zu.
    s
      ..metall(kreisPfad(const Offset(44, 40.4), 3.8), const Color(0xFF7C8A72), h: 0.7)
      ..koerper(kreisPfad(const Offset(44, 40.4), 2.9), const Color(0xFFD8CDA8), h: 0)
      ..koerper(gedreht(eckPfad(Offset.zero, 8, 6.6, 0.7), -0.1, const Offset(51.4, 40.6)), const Color(0xFFB7C0B2), h: 0.6)
      ..strich(const Offset(47.8, 41), const Offset(55, 40.2), const Color(0x66606A5C), 0.3);
    s.koerper(kreisPfad(const Offset(8, 8), 3.6), messing, h: 0.6);
    s.koerper(kreisPfad(const Offset(8, 8), 2), const Color(0xFFF7EFD6), h: 0.2);
    _schein(s.c, const Offset(10, 9), 52, 1.1);
  }

  static void _halle(Stift s) {
    final c = s.c;
    _wand(s, 30, const Color(0xFF26323A));
    // Oben die Galerie mit der Tür von Lady Constance.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(3, -6, 17, 11)), const Color(0xFF3E2C20), h: 0.4)
      ..koerper(Path()..addRect(const Rect.fromLTRB(-9, 11, 28, 13)), const Color(0xFF4A3526), h: 0.6);
    for (var x = -8.0; x < 28; x += 2.6) {
      s.strich(Offset(x, 13), Offset(x, 19.6), const Color(0xFF4A3526), 0.7);
    }
    s.koerper(Path()..addRect(const Rect.fromLTRB(-9, 19.4, 28, 21)), const Color(0xFF5A4030), h: 0.5);
    // Die Standuhr geht noch.
    s
      ..koerper(Path()..addRRect(RRect.fromLTRBR(27, 6, 36, 33, const Radius.circular(1.2))), _nuss, h: 1)
      ..koerper(kreisPfad(const Offset(31.5, 11.6), 3.6), const Color(0xFFEDE4CC), h: 0.2)
      ..koerper(Path()..addRRect(RRect.fromLTRBR(28.8, 17.4, 34.2, 30, const Radius.circular(0.6))), const Color(0xFF2A1C14), h: 0)
      ..strich(const Offset(31.5, 11.6), const Offset(31.7, 8.8), const Color(0xFF222222), 0.3)
      ..strich(const Offset(31.5, 11.6), const Offset(30.6, 10.2), const Color(0xFF222222), 0.4);
    // Rechts das Arbeitszimmer. Unter der Tür ist noch Licht.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(42.4, 0, 57.6, 32.4)), const Color(0xFF3A281C), h: 0.5)
      ..koerper(Path()..addRect(const Rect.fromLTRB(44, 1.6, 56, 32)), const Color(0xFF6A4630), h: 0);
    for (final r in const [Rect.fromLTRB(45.4, 3, 54.6, 14), Rect.fromLTRB(45.4, 17, 54.6, 30)]) {
      s.linie(Path()..addRect(r), const Color(0x88301C10), 0.4);
    }
    s
      ..koerper(kreisPfad(const Offset(45.6, 15.6), 0.9), messing, h: 0.2)
      ..strich(const Offset(44.4, 32), const Offset(55.6, 32), const Color(0xFFFFD98A), 0.5);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-9, 32.4, 69, 56)), const Color(0xFF4A3426), h: 0);
    s
      ..koerper(vieleck(const [Offset(-9, 38), Offset(69, 33.6), Offset(69, 41), Offset(-9, 50)]), const Color(0xFF3F4E66), h: 0.3)
      ..linie(Path()
        ..moveTo(-9, 39)
        ..lineTo(69, 34.4), const Color(0xFFB99A5A), 0.3)
      ..linie(Path()
        ..moveTo(-9, 49)
        ..lineTo(69, 40.2), const Color(0xFFB99A5A), 0.3);
    _schein(c, const Offset(50, 30), 46, 0.6);
  }

  static void _kaminsims(Stift s) {
    _wand(s, 60, const Color(0xFF2E2B33));
    // Ein Fenster, dahinter Regen.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(4, -4, 21, 24)), const Color(0xFF4A3526), h: 0.5)
      ..koerper(Path()..addRect(const Rect.fromLTRB(5.4, -4, 19.6, 22.6)), const Color(0xFF18202E), h: 0)
      ..strich(const Offset(12.5, -4), const Offset(12.5, 22.6), const Color(0xFF4A3526), 0.9)
      ..strich(const Offset(5.4, 9), const Offset(19.6, 9), const Color(0xFF4A3526), 0.9);
    // Der Sims mit den Zinnsoldaten.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(24, 21, 69, 25)), const Color(0xFF7A746C), h: 1)
      ..koerper(Path()..addRect(const Rect.fromLTRB(27, 25, 69, 56)), const Color(0xFF5C5751), h: 0.4)
      ..koerper(Path()..addRRect(RRect.fromLTRBAndCorners(33, 30, 69, 56, topLeft: const Radius.circular(9))), const Color(0xFF17100D), h: 0);
    for (var i = 0; i < 11; i++) {
      _soldat(s, Offset(26.6 + i * 2.9, 21), i.isEven ? const Color(0xFF4F6E94) : const Color(0xFF6E7C4C));
    }
    // Darüber hängt einer seiner Vorfahren und sieht weg.
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(34, -8, 52, 11)), const Color(0xFFA5813E), h: 0.8)
      ..koerper(Path()..addRect(const Rect.fromLTRB(35.6, -8, 50.4, 9.4)), const Color(0xFF3B3630), h: 0)
      ..koerper(ovalPfad(const Offset(43, 1), 6, 8), const Color(0xFFB99B80), h: 0)
      ..koerper(ovalPfad(const Offset(43, 10), 13, 9), const Color(0xFF2A2A38), h: 0);
    s.c.drawRect(const Rect.fromLTRB(30, 9.5, 56, 11), Paint()..color = const Color(0xFFA5813E));
    s.c.drawRect(raum.inflate(9), Paint()..shader = ui.Gradient.radial(const Offset(50, 42), 44, const [Color(0x44FF9A4A), Color(0x11FF9A4A), Color(0x9905040A)], const [0, 0.45, 1]));
  }

  static void _soldat(Stift s, Offset o, Color f) {
    s
      ..koerper(Path()..addRect(Rect.fromLTRB(o.dx - 0.9, o.dy - 0.5, o.dx + 0.9, o.dy)), const Color(0xFF55606A), h: 0)
      ..koerper(Path()..addRRect(RRect.fromLTRBR(o.dx - 0.6, o.dy - 3, o.dx + 0.6, o.dy - 0.5, const Radius.circular(0.3))), f, h: 0.1)
      ..kreis(o + const Offset(0, -3.5), 0.52, const Color(0xFFD9B08C))
      ..koerper(Path()..addRect(Rect.fromLTRB(o.dx - 0.5, o.dy - 5, o.dx + 0.5, o.dy - 3.8)), const Color(0xFF26242C), h: 0);
  }

  static const _tueren = [9.5, 20.0, 30.5, 41.0, 51.5];

  static void _lampenwand(Stift s) {
    final c = s.c;
    _wand(s, 60, const Color(0xFF26323A));
    s.koerper(Path()..addRect(const Rect.fromLTRB(-9, 23, 69, 24)), const Color(0xFF4A3526), h: 0.3);
    for (final (i, x) in _tueren.indexed) {
      final r = Rect.fromLTRB(x - 4.2, 25, x + 4.2, 56);
      s
        ..koerper(Path()..addRect(r.inflate(0.9)), const Color(0xFF33231A), h: 0.4)
        ..koerper(Path()..addRect(r), i == 2 ? const Color(0xFF5A3B28) : const Color(0xFF17130F), h: 0);
      if (i == 2) {
        s
          ..linie(Path()..addRect(const Rect.fromLTRB(27.6, 26.6, 33.4, 37)), const Color(0x88301C10), 0.3)
          ..koerper(kreisPfad(const Offset(33.6, 39), 0.7), messing, h: 0.2);
      }
      // Ein Schild sagt, was dahinter liegt.
      final o = Offset(x, 29.6), f = Paint()..color = const Color(0xFF8E8468);
      final st = _strich(const Color(0xFF8E8468), 0.5);
      switch (i) {
        case 0:
          c
            ..drawCircle(o, 1.9, st)
            ..drawLine(o, o + const Offset(0, -1.3), st)
            ..drawLine(o, o + const Offset(0.9, 0.4), st);
        case 1:
          c
            ..drawOval(Rect.fromCenter(center: o + const Offset(-0.8, 1.5), width: 1.7, height: 1.2), f)
            ..drawLine(o + const Offset(-0.1, 1.4), o + const Offset(-0.1, -2), st)
            ..drawLine(o + const Offset(-0.1, -2), o + const Offset(1.6, -1.2), st);
        case 3:
          c
            ..drawRect(Rect.fromCenter(center: o + const Offset(-1.2, 0), width: 1, height: 3.6), f)
            ..drawRect(Rect.fromCenter(center: o, width: 0.9, height: 3), f)
            ..drawRect(Rect.fromCenter(center: o + const Offset(1.4, 0.1), width: 1, height: 3.4), f);
        case 4:
          c
            ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o + const Offset(0, 0.4), width: 3.6, height: 2.4), const Radius.circular(0.5)), f)
            ..drawLine(o + const Offset(-2.4, -0.4), o + const Offset(2.4, -0.4), st)
            ..drawLine(o + const Offset(0, -1), o + const Offset(0, -1.7), st);
      }
      // Die Gaslampe darüber: ein Arm aus Messing, eine Kugel aus Milchglas.
      s
        ..strang(Path()
          ..moveTo(x - 1.6, 22.6)
          ..quadraticBezierTo(x + 1.8, 23.4, x, 20.6), messing, 0.6)
        ..koerper(kreisPfad(Offset(x, 17.6), 3), const Color(0xFF6E747A), h: 0.4, glanz: 0.35);
    }
    c.drawRect(raum.inflate(9), Paint()..color = const Color(0x9905040C));
  }

  static double _messer(int i) => 30 + (i - 6) * 3.3;

  static void _silberkasten(Stift s) {
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-9, -9, 69, 56)), const Color(0xFF3E2B20), h: 0);
    maleHolz(s, Path()..addRRect(RRect.fromLTRBR(4, 4.6, 56, 29.6, const Radius.circular(1))), const Color(0xFF6A4428), h: 1.2);
    s.koerper(Path()..addRRect(RRect.fromLTRBR(6.4, 6.6, 53.6, 27.6, const Radius.circular(0.7))), const Color(0xFF4A2A3A), h: 0, tief: 0.4);
    s.koernung(Path()..addRect(const Rect.fromLTRB(6.4, 6.6, 53.6, 27.6)), 700, const Color(0x22FFFFFF), const Color(0x33000000));
    for (var i = 0; i < 13; i++) {
      final m = Offset(_messer(i), 17.2);
      s.koerper(eckPfad(m, 2.5, 18, 1.2), const Color(0xFF341C28), h: 0);
      if (i != 6) klinge(s, m, 0, fisch: true);
    }
    // Ein Tuch, auf dem man arbeiten kann.
    s
      ..koerper(gedreht(eckPfad(Offset.zero, 40, 14, 0.8), 0.02, const Offset(30, 38)), const Color(0xFF8D9A8A), h: 0.5)
      ..linie(gedreht(eckPfad(Offset.zero, 38, 12, 0.6), 0.02, const Offset(30, 38)), const Color(0x44FFFFFF), 0.2);
    _schein(s.c, const Offset(16, 30), 44, 0.9);
  }

  /// Ein schmales Messer, Klinge oben. [matt]: wie viel davon noch nicht poliert ist.
  static void klinge(Stift s, Offset m, double w, {bool fisch = false, double matt = 0, double k = 1}) {
    final p = gedreht(
      (Path()
            ..moveTo(-0.7, 7.6)
            ..lineTo(-0.5, 1)
            ..lineTo(-0.95, 0.4)
            ..quadraticBezierTo(-1.1, -5, fisch ? -0.6 : 0, -8.2)
            ..quadraticBezierTo(fisch ? 1.4 : 0.9, -5, 0.95, 0.4)
            ..lineTo(0.5, 1)
            ..lineTo(0.7, 7.6)
            ..quadraticBezierTo(0, 8.6, -0.7, 7.6)
            ..close())
          .transform((Matrix4.identity()..scaleByDouble(k, k, 1, 1)).storage),
      w,
      m,
    );
    s.metall(p, misch(_silber, const Color(0xFF6E6A66), matt), h: 0.3);
  }

  static void _feuerplatz(Stift s) {
    final c = s.c;
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-9, -9, 69, 56)), const Color(0xFF4A3224), h: 0);
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(2, -9, 58, 19)), const Color(0xFF6E6862), h: 1.2)
      ..koerper(Path()..addRect(const Rect.fromLTRB(9, -9, 51, 16)), const Color(0xFF150D0A), h: 0);
    for (final (x, y, w) in const [(24.0, 14.6, 0.08), (37.0, 14.8, -0.1), (30.0, 12.8, 0.03)]) {
      s.koerper(gedreht(Path()..addRRect(RRect.fromLTRBR(-9, -1.3, 9, 1.3, const Radius.circular(1.2))), w, Offset(x, y)), const Color(0xFF3A2218), h: 0.3);
    }
    // Der Teppich vor dem Kamin.
    s.koerper(eckPfad(const Offset(30, 32), 58, 24, 0.8), const Color(0xFF4A5570), h: 0.5);
    for (final (b, h, f) in const [(54.0, 20.0, Color(0xFFB99A5A)), (50.0, 16.0, Color(0xFF7E6A48))]) {
      s.linie(eckPfad(const Offset(30, 32), b, h, 0.6), f, 0.45);
    }
    for (var y = 21.0; y < 43.4; y += 1.2) {
      s
        ..strich(Offset(1, y), Offset(-0.8, y + 0.2), const Color(0xFFCFC2A0), 0.24)
        ..strich(Offset(59, y), Offset(60.8, y + 0.2), const Color(0xFFCFC2A0), 0.24);
    }
    // Unten die Armlehnen des Sessels, aus dem das Kissen kommt.
    s.koerper(Path()..addRRect(RRect.fromLTRBR(4, 42, 56, 62, const Radius.circular(5))), const Color(0xFF6A4A35), h: 1.4);
    s.koerper(Path()..addRRect(RRect.fromLTRBR(11, 39.6, 49, 62, const Radius.circular(3))), const Color(0xFF7C583F), h: 0.6, tief: 0.4);
    c.drawRect(raum.inflate(9), Paint()..shader = ui.Gradient.radial(const Offset(30, 13), 48, const [Color(0x55FF9A4A), Color(0x18FF9A4A), Color(0x9905040A)], const [0, 0.45, 1]));
  }

  static void _tuer(Stift s) {
    _wand(s, 60, const Color(0xFF26323A));
    s
      ..koerper(Path()..addRect(const Rect.fromLTRB(9, -9, 51, 60)), const Color(0xFF33231A), h: 0.8)
      ..koerper(Path()..addRect(const Rect.fromLTRB(12, -9, 48, 60)), const Color(0xFF6A4630), h: 0);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(12, -9, 48, 60)), const Color(0xFF6A4630), h: 0);
    for (final r in const [Rect.fromLTRB(16, -7, 28.6, 20), Rect.fromLTRB(31.4, -7, 44, 20), Rect.fromLTRB(16, 26, 28.6, 60), Rect.fromLTRB(31.4, 26, 44, 60)]) {
      s
        ..koerper(Path()..addRect(r), const Color(0xFF5E3D29), h: 0)
        ..linie(Path()..addRect(r.deflate(1)), const Color(0x66301C10), 0.4)
        ..linie(Path()..addRect(r), const Color(0x44FFD9A0), 0.2);
    }
    // Klinke und Schlüsselloch. Innen brennt nur noch das Feuer.
    s
      ..koerper(eckPfad(const Offset(45.8, 25), 2.6, 9, 1.2), messing, h: 0.4)
      ..metall(eckPfad(const Offset(43.4, 23), 7, 1.7, 0.8), messing)
      ..kreis(const Offset(45.8, 27.4), 0.6, const Color(0xFFFF9A4A));
    _schein(s.c, const Offset(30, 16), 42, 0.7);
  }

  // ------------------------------------------------------------- Bewegliches

  /// Alles, was sich in [m] rührt, und die Hände.
  static void dinge(Canvas c, Dienstmotiv m, Dienststand s) {
    final st = Stift(c, 400 + m.index);
    switch (m) {
      case Dienstmotiv.tee:
        _teeDinge(c, st, s);
      case Dienstmotiv.loeffel:
        _loeffelDinge(c, st, s);
      case Dienstmotiv.schluessel:
        _schluesselDinge(c, st, s);
      case Dienstmotiv.donner:
        _donnerDinge(c, st, s);
      case Dienstmotiv.lampen:
        _lampenDinge(c, st, s);
      case Dienstmotiv.silber:
        _silberDinge(c, st, s);
      case Dienstmotiv.kissen:
        _kissenDinge(c, st, s);
      case Dienstmotiv.klopfen:
        _klopfDinge(c, st, s);
    }
  }

  static void _teeDinge(Canvas c, Stift st, Dienststand s) {
    final voll = s.bei(1), zucker = s.bei(2);
    // Die Tasse.
    st
      ..linie(Path()..addArc(const Rect.fromLTWH(39.4, 25, 5, 5), -1.3, 2.8), const Color(0xFFF2EEE6), 0.9)
      ..koerper(Path()
        ..moveTo(29.6, 25)
        ..cubicTo(29.8, 30, 32, 32, 35, 32)
        ..cubicTo(38, 32, 40.2, 30, 40.4, 25)
        ..close(), const Color(0xFFF7F3EA), h: 0.3)
      ..linie(Path()
        ..moveTo(30, 27.2)
        ..quadraticBezierTo(35, 29, 40, 27.2), const Color(0xFF6E86A8), 0.3)
      ..koerper(ovalPfad(const Offset(35, 25), 10.8, 3.4), const Color(0xFFE6E0D4), h: 0);
    if (voll > 0) st.koerper(ovalPfad(Offset(35, 25.9 - 0.7 * voll), 7.4 + 2.2 * voll, 1.7 + 0.8 * voll), const Color(0xFF7A4520), h: 0, glanz: 0.3);
    if (zucker >= 1) {
      final u = s.fertig ? s.schau : 1.0;
      for (var i = 0; i < 2; i++) {
        c.drawOval(Rect.fromCenter(center: const Offset(35, 25.2), width: 2 + (u * 6 + i * 3) % 7, height: 0.6 + (u * 2 + i) % 2.2), _strich(Color.fromRGBO(255, 220, 170, 0.5 * (1 - u)), 0.2));
      }
    }
    // Die Kanne: Sie steht links, wie seit dreißig Jahren.
    final giesst = s.griff == 1 && !s.fertig, traegt = s.griff == 0 && !s.fertig, o = traegt ? s.ort! : (giesst ? const Offset(28, 17) : const Offset(14, 28));
    final kipp = traegt ? 0.12 * _zw(s.t, 0.4, 1) : (giesst ? 0.12 + 0.36 * _zw(s.t * 1.5, 0, 0.25) : 0.0);
    if (giesst && s.greift) {
      final p = Path()
        ..moveTo(36.4, 21.6)
        ..quadraticBezierTo(37, 23, 36.6, 25.4);
      st
        ..linie(p, const Color(0xFF8A5A2E), 0.7)
        ..linie(p, const Color(0x88FFD9A0), 0.2);
    }
    if (zucker < 1 && s.griff == 2) st.koerper(gedreht(eckPfad(Offset.zero, 2.2, 2, 0.3), 0.3, s.ort!), const Color(0xFFFFFDF6), h: 0.5);
    void kanne() {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(kipp);
      st
        ..linie(Path()
          ..moveTo(-5.6, -3)
          ..cubicTo(-11.6, -5, -11, 4.6, -5, 3.6), const Color(0xFF3A2A20), 1.5)
        ..metall(Path()
          ..moveTo(5, 2)
          ..quadraticBezierTo(8.4, 0, 9, -4.6)
          ..lineTo(10.6, -4.2)
          ..quadraticBezierTo(10.4, 3, 5, 5)
          ..close(), _silber)
        ..metall(Path()
          ..moveTo(-4, -4.6)
          ..cubicTo(-8.4, -2, -8, 6.4, -4, 6.8)
          ..lineTo(4, 6.8)
          ..cubicTo(8, 6.4, 8.4, -2, 4, -4.6)
          ..close(), _silber, h: 0.6)
        ..metall(ovalPfad(const Offset(0, -4.8), 8.6, 2.6), _silber, h: 0)
        ..koerper(kreisPfad(const Offset(0, -6.6), 1), const Color(0xFF3A2A20), h: 0);
      c.restore();
    }

    _andere(c, s, const Offset(52, 54));
    if (traegt || giesst) {
      final fasst = s.greift || giesst || s.t > 0;
      if (!fasst) {
        kanne();
        arm(c, _ruhtL, _lockerL, s.schuhe);
      } else {
        arm(c, o + Offset(-9.6 * math.cos(kipp), -9.6 * math.sin(kipp) + 0.4), const Hand(w: 0.9, f: [0.6, 0, 0, 0, 0], spreiz: 0), s.schuhe, von: const Offset(2, 58));
        kanne();
      }
    } else {
      kanne();
      final z = s.griff == 2 && !s.fertig ? s.ort! : null;
      if (z != null && (s.greift || s.t > 0)) {
        arm(c, z + const Offset(-6.6, 8.6), Hand.spitz.mit(w: 0.08), s.schuhe, von: const Offset(24, 60));
      } else {
        arm(c, _ruhtL, _lockerL, s.schuhe);
      }
    }
  }

  static void _loeffel(Stift s, Offset m, [double w = 0]) => s
    ..metall(gedreht(Path()..addRRect(RRect.fromLTRBR(-0.42, -2, 0.42, 7, const Radius.circular(0.4))), w, m), const Color(0xFFA9ADB2), h: 0.2)
    ..metall(gedreht(ovalPfad(const Offset(0, -4), 2.7, 4.4), w, m), const Color(0xFFA9ADB2), h: 0.25);

  static void _loeffelDinge(Canvas c, Stift st, Dienststand s) {
    final n = s.fertig ? 12 : (s.t * 12).floor();
    for (var i = 0; i < n; i++) {
      final m = Offset(8 + (i + 0.5) * 44 / 12, 25);
      _loeffel(st, m);
      // Der Daumen von Mrs Hobbs ist auch noch da.
      if (i == 3) st.hauch(m + const Offset(0, -4), 1.1, const Color(0xCCFFFFFF));
    }
    if (s.zeit > 0) st.hauch(Offset(8, 7.6 - 0.3 * math.sin(s.zeit * 9)), 2.4, const Color(0xCCFFD27A));
    _andere(c, s, const Offset(50, 52));
    final o = s.fertig ? _ruhtL : (s.greift || s.t > 0 ? s.ort! + const Offset(0.5, 8) : const Offset(9.5, 37));
    final rest = 12 - n;
    for (var i = 0; i < math.min(rest, 6); i++) {
      _loeffel(st, o + Offset(-1.6 + i * 0.7, -8.4), 0.12 * (i - 2.5));
    }
    arm(c, o, s.fertig ? _lockerL : const Hand(w: 0.1, f: [0.5, 0.05, 0, 0, 0], spreiz: 0), s.schuhe);
  }

  static void _schluesselDinge(Canvas c, Stift st, Dienststand s) {
    // Das Pendel der Standuhr.
    final w = 0.16 * math.sin(s.zeit * math.pi);
    st
      ..strich(const Offset(31.5, 18), const Offset(31.5, 18) + Offset(math.sin(w), math.cos(w)) * 8, messing, 0.3)
      ..koerper(kreisPfad(const Offset(31.5, 18) + Offset(math.sin(w), math.cos(w)) * 8.6, 1.4), messing, h: 0.2);
    // Oben geht eine Tür einen Fingerbreit auf.
    if (s.licht > 0.01) {
      final b = 2.6 * s.licht;
      c.drawRect(Rect.fromLTRB(17 - b, -6, 17, 11), Paint()..color = const Color(0xFFFFE2A0));
      c.drawPath(vieleck([Offset(17 - b, 11), const Offset(17, 11), Offset(24 + 3 * b, 30), Offset(13 - 2 * b, 30)]), Paint()..color = Color.fromRGBO(255, 226, 160, 0.16 * s.licht));
    }
    final o = s.fertig ? const Offset(49, 28) : s.ort! + (s.greift || s.t > 0 ? Offset.zero : const Offset(0, 1.5));
    arm(c, o, const Hand(f: [0, 0, 0, 0, 0], spreiz: 0, w: 1.15), s.schuhe, von: Offset(o.dx - 27, 60));
    // Fünf Schlüssel an einem Ring, der kleine klemmt.
    for (var i = 0; i < 5; i++) {
      final a = (i - 2) * 0.24 + s.schwung * (0.9 + 0.2 * i) * math.sin(s.zeit * (13 + i)), lang = i == 3 ? 5.0 : 7.6, v = o + const Offset(1.6, 7.4);
      Offset p(double l, [double q = 0]) => v + Offset(math.sin(a) * l + math.cos(a) * q, math.cos(a) * l - math.sin(a) * q);
      st
        ..strich(p(1), p(lang), const Color(0xFF6E6250), 0.8)
        ..strich(p(1), p(lang), const Color(0xFFB9A67C), 0.45)
        ..linie(Path()..addOval(Rect.fromCircle(center: p(1.4), radius: 1)), const Color(0xFFB9A67C), 0.5)
        ..strich(p(lang - 0.3), p(lang - 0.3, 1.3), const Color(0xFFB9A67C), 0.55)
        ..strich(p(lang - 1.4), p(lang - 1.4, 1), const Color(0xFFB9A67C), 0.45);
    }
    st.linie(Path()..addOval(Rect.fromCenter(center: o + const Offset(1.6, 6), width: 5.4, height: 4.6)), const Color(0xFF8E8468), 0.7);
    if (s.schwung > 0.35) {
      for (final x in const [-1.0, 1.0]) {
        c.drawArc(Rect.fromCircle(center: o + const Offset(0, 9), radius: 7), x > 0 ? -0.5 : math.pi - 0.5, 1, false, _strich(Color.fromRGBO(255, 255, 255, 0.7 * s.schwung), 0.6));
      }
    }
  }

  static void _donnerDinge(Canvas c, Stift st, Dienststand s) {
    final t = s.fertig ? 1.0 : s.t, blitz = s.fertig ? 0.0 : math.max(_zw(t, 0.62, 0.65) * (1 - _zw(t, 0.67, 0.74)) * 0.6, _zw(t, 0.86, 0.88));
    // Regen am Fenster.
    c
      ..save()
      ..clipRect(const Rect.fromLTRB(5.4, -4, 19.6, 22.6));
    if (blitz > 0) c.drawRect(raum, Paint()..color = Color.fromRGBO(210, 224, 255, 0.9 * blitz));
    for (var i = 0; i < 26; i++) {
      final x = 4 + (i * 7.3) % 17, y = (s.zeit * (34 + i % 7 * 4) + i * 11) % 32 - 6;
      st.strich(Offset(x, y), Offset(x - 0.6, y + 2.6), const Color(0x66A9C0E0), 0.16);
    }
    c.restore();
    // Das Feuer.
    for (var i = 0; i < 5; i++) {
      final x = 40 + i * 5.0, h = 6 + 2.4 * math.sin(s.zeit * (5 + i) + i * 2);
      c.drawPath(Path()
        ..moveTo(x - 3, 50)
        ..quadraticBezierTo(x - 2.4, 50 - h * 0.7, x + 0.6 * math.sin(s.zeit * 4 + i), 50 - h * 1.5)
        ..quadraticBezierTo(x + 2.6, 50 - h * 0.6, x + 3, 50), Paint()..color = i.isEven ? const Color(0xAAFF8A3A) : const Color(0x99FFC04A));
    }
    // Zwischen den Soldaten liegt der Brieföffner und glänzt.
    klinge(st, const Offset(45, 22.6), math.pi / 2, k: 0.8);
    if (s.zeit > 0) st.hauch(Offset(40 + 6 * ((s.zeit * 0.4) % 1.6), 22.4), 1.2, Color.fromRGBO(255, 255, 255, 0.55 * math.max(0, 1 - (s.zeit * 0.4) % 1.6)));
    // Beide Hände sind leer. Die linke zittert.
    final z = 0.35 * t * math.sin(s.zeit * 23);
    arm(c, Offset(47, 44 + 1.5 * t), const Hand(w: -0.35, f: [0.6, 0.9, 0.9, 0.9, 0.85], spreiz: 0.15), s.schuhe, links: false);
    arm(c, Offset(17 + 5 * _zw(t, 0.3, 1) + z, 43 - 6 * _zw(t, 0.3, 1)), Hand(w: 0.25 + 0.3 * _zw(t, 0.4, 1), f: [0.7, 0.95, 0.95, 0.9, 0.85], spreiz: 0.25), s.schuhe);
    // Es wird eng, dann hell, dann schwarz.
    final eng = 0.2 + 0.5 * _zw(t, 0.1, 0.8) + 0.05 * math.sin(s.zeit * 7) * t;
    c.drawRect(raum.inflate(9), Paint()..shader = ui.Gradient.radial(const Offset(32, 26), 46, [const Color(0x00000000), Color.fromRGBO(4, 4, 10, eng)], const [0.25, 1]));
    if (blitz > 0) c.drawRect(raum.inflate(9), Paint()..color = Color.fromRGBO(226, 234, 255, 0.72 * blitz));
    if (s.fertig) c.drawRect(raum.inflate(9), Paint()..color = Color.fromRGBO(5, 5, 9, 0.98));
  }

  static void _lampenDinge(Canvas c, Stift st, Dienststand s) {
    final an = [for (var i = 0; i < 4; i++) s.fertig || s.brennt.contains(i)];
    for (var i = 0; i < 4; i++) {
      if (!an[i]) continue;
      final x = _tueren[i < 2 ? i : i + 1], f = 0.95 + 0.05 * math.sin(s.zeit * 11 + i);
      // Hinter der offenen Tür wird es hell.
      c.drawRect(Rect.fromLTRB(x - 4.2, 25, x + 4.2, 56), Paint()..shader = ui.Gradient.linear(Offset(x, 25), Offset(x, 56), const [Color(0xAAFFD27A), Color(0x33FFB84A)]));
      st
        ..hauch(Offset(x, 17.6), 13, Color.fromRGBO(255, 214, 130, 0.62 * f))
        ..kreis(Offset(x, 17.6), 2.9, const Color(0xFFFFF0C4))
        ..hauch(Offset(x, 18), 2, const Color(0xFFFFFFFF));
    }
    // Eine bleibt dunkel. Unter dieser Tür ist nur das Feuer zu sehen.
    st.strich(const Offset(26.6, 45.6), const Offset(34.4, 45.6), Color.fromRGBO(255, 150, 80, 0.5 + 0.12 * math.sin(s.zeit * 6)), 0.5);
    if (s.fertig) {
      _andere(c, s);
      arm(c, _ruhtL, _lockerL, s.schuhe);
      return;
    }
    // Die Kerze, und eine Hand davor, damit niemand sieht, wie sehr sie flackert.
    final o = s.ort!, zug = 0.6 * math.sin(s.zeit * 9);
    st.hauch(o + const Offset(0, 1), 10, const Color(0x66FFC46A));
    arm(c, o + const Offset(9.4, 12), const Hand(w: -0.42, f: [0.7, 1, 1, 1, 1], spreiz: 0.05), s.schuhe, links: false, von: Offset(o.dx + 20, 66), k: 0.86);
    st
      ..koerper(Path()..addRRect(RRect.fromLTRBR(o.dx - 1.2, o.dy + 2.4, o.dx + 1.2, o.dy + 12, const Radius.circular(0.4))), const Color(0xFFF3E9CE), h: 0.3)
      ..strich(o + const Offset(0, 2.6), o + const Offset(0.1, 1.2), const Color(0xFF2A2420), 0.3);
    c.drawPath(Path()
      ..moveTo(o.dx - 1.1, o.dy + 0.8)
      ..quadraticBezierTo(o.dx - 0.9, o.dy - 1.4, o.dx + zug, o.dy - 3.6)
      ..quadraticBezierTo(o.dx + 1.1, o.dy - 1.2, o.dx + 1.1, o.dy + 0.8)
      ..quadraticBezierTo(o.dx, o.dy + 2.2, o.dx - 1.1, o.dy + 0.8), Paint()..color = const Color(0xFFFFC85A));
    st.hauch(o + const Offset(0, 0.2), 1.3, const Color(0xFFFFFFFF));
    arm(c, o + const Offset(-0.4, 14), const Hand(w: 0.05, f: [0.1, 0, 0, 0, 0], spreiz: 0), s.schuhe, von: Offset(o.dx - 8, 66));
  }

  static void _silberDinge(Canvas c, Stift st, Dienststand s) {
    final blank = s.bei(0), reibt = s.griff == 0 && !s.fertig, liegt = s.fertig, o = liegt ? const Offset(30, 17.2) : (reibt ? const Offset(30, 36.5) : s.ort!);
    final w = liegt ? 0.0 : (reibt ? math.pi / 2 : math.pi / 2 * (1 - _zw(s.t, 0.2, 0.9)));
    final hand = reibt && (s.greift || s.t > 0) ? s.hand : const Offset(43, 41);
    _andere(c, s, reibt ? const Offset(18, 44) : _ruhtR, reibt ? const Hand(w: 0.7, f: [0.5, 0.05, 0, 0, 0], spreiz: 0) : _lockerR);
    klinge(st, o, w, matt: 0.9 * (1 - blank), k: reibt ? 1.5 : 1.5 - 0.5 * _zw(s.bei(1), 0, 0.8));
    if (liegt || blank > 0.9 && !reibt) {
      final g = (s.zeit * 0.7) % 1.4;
      if (g < 1) st.hauch(o + Offset(math.sin(w), -math.cos(w)) * (7 - 14 * g), 1.3, Color.fromRGBO(255, 255, 255, 0.9 * math.sin(g * math.pi)));
    }
    if (reibt) {
      final h = Offset(hand.dx.clamp(10, 50), hand.dy.clamp(27, 45));
      st
        ..koerper(st.klecks(h + const Offset(0, -6), 11.5, 7.6, unruhe: 0.16), const Color(0xFFD9DDD0), h: 0.6)
        ..linie(Path()
          ..moveTo(h.dx - 10, h.dy - 6)
          ..quadraticBezierTo(h.dx - 7, h.dy - 3, h.dx - 6, h.dy - 10)
          ..moveTo(h.dx + 9.6, h.dy - 7)
          ..quadraticBezierTo(h.dx + 7.4, h.dy - 4, h.dx + 7, h.dy - 1.6), const Color(0x558A9080), 0.4);
      arm(c, h + const Offset(0, 1), const Hand(w: 0, f: [0.5, 0.75, 0.75, 0.75, 0.7], spreiz: 0.05), s.schuhe, von: Offset(h.dx - 9, 66));
    } else if (!liegt) {
      arm(c, o + const Offset(-5.6, 9), Hand.spitz.mit(w: 0.1), s.schuhe, von: const Offset(16, 62));
    } else {
      arm(c, _ruhtL, _lockerL, s.schuhe);
    }
  }

  static void _kissenDinge(Canvas c, Stift st, Dienststand s) {
    // Das Feuer. Es ist alles, was man hier ansehen muss.
    for (var i = 0; i < 9; i++) {
      final x = 14 + i * 4.0, h = 5.5 + (i % 3) * 1.6 + 1.6 * math.sin(s.zeit * (4 + i % 4) + i * 1.7), z = 0.7 * math.sin(s.zeit * 3.4 + i);
      c.drawPath(Path()
        ..moveTo(x - 2.7, 14.6)
        ..quadraticBezierTo(x - 2.4, 14.6 - h * 0.6, x + z, 14.6 - h * 1.35)
        ..quadraticBezierTo(x + 2.4, 14.6 - h * 0.5, x + 2.7, 14.6), Paint()..color = i.isEven ? const Color(0xB3FF8A3A) : const Color(0xA6FFC04A));
      if (i % 2 == 0) st.hauch(Offset(x, 14.4), 3, Color.fromRGBO(255, 170, 70, 0.55 + 0.1 * math.sin(s.zeit * 5 + i)));
    }
    final da = s.bei(1), kniet = s.bei(2), prall = 0.62 + 0.38 * s.bei(0), schlag = math.max(0.0, 1 - s.schlag * 5);
    final o = s.fertig || da >= 1 ? const Offset(30, 25) : (s.griff == 1 ? s.ort! : const Offset(30, 36));
    void kissen() {
      final b = 25.0 + 2.4 * schlag, h = 15.5 * prall * (1 - 0.18 * schlag);
      Offset p(double x, double y) => o + Offset(x * b / 2, y * h / 2);
      final q = Path()
        ..moveTo(p(-1, -1).dx, p(-1, -1).dy)
        ..quadraticBezierTo(p(0, -0.86 - 0.3 * prall).dx, p(0, -0.86 - 0.3 * prall).dy, p(1, -1).dx, p(1, -1).dy)
        ..quadraticBezierTo(p(0.94, 0).dx, p(0.94, 0).dy, p(1, 1).dx, p(1, 1).dy)
        ..quadraticBezierTo(p(0, 0.86 + 0.3 * prall).dx, p(0, 0.86 + 0.3 * prall).dy, p(-1, 1).dx, p(-1, 1).dy)
        ..quadraticBezierTo(p(-0.94, 0).dx, p(-0.94, 0).dy, p(-1, -1).dx, p(-1, -1).dy);
      st
        ..koerper(q, const Color(0xFF7E8F6A), h: s.griff == 1 && !s.fertig ? 1.6 : 0.7, glanz: 0.24)
        ..linie(q, const Color(0xFFC9B26A), 0.45);
      // Die Mulde, die genau so groß war wie er.
      if (prall < 0.99) st.hauch(o, 6.4 * (2 - prall), Color.fromRGBO(20, 26, 14, 0.8 * (1 - prall) * 2));
      for (final x in [-1.0, 1.0]) {
        for (final y in [-1.0, 1.0]) {
          st.strich(p(x, y), p(x * 1.12, y * 1.2), const Color(0xFFC9B26A), 0.7);
        }
      }
    }

    if (s.fertig || da >= 1) {
      kissen();
      // Er kniet davor, eine ganze Weile, und sieht ins Feuer. Mehr zeigt das Bild nicht.
      arm(c, Offset(12, 45 - 2 * kniet), const Hand(w: 0.5, f: [0.6, 0.9, 0.9, 0.9, 0.85], spreiz: 0.12), s.schuhe);
      arm(c, Offset(48, 45 - 2 * kniet), const Hand(w: -0.5, f: [0.6, 0.9, 0.9, 0.9, 0.85], spreiz: 0.12), s.schuhe, links: false);
      if (kniet > 0) c.drawRect(raum.inflate(9), Paint()..shader = ui.Gradient.radial(const Offset(30, 20), 44, [const Color(0x00000000), Color.fromRGBO(4, 4, 10, 0.55 * _zw(kniet, 0, 1))], const [0.3, 1]));
      return;
    }
    final links = s.schlaege.isOdd, traegt = s.griff == 1, weit = traegt ? 14.4 : 16.4 - 2.6 * schlag;
    void haende() {
      arm(c, o + Offset(-weit, 3 - (links ? 0 : 2 * schlag)), Hand(w: traegt ? 0.95 : 0.6, f: const [0.6, 1, 1, 1, 0.95], spreiz: 0.1), s.schuhe, von: Offset(o.dx - 25, 62));
      arm(c, o + Offset(weit, 3 - (links ? 2 * schlag : 0)), Hand(w: traegt ? -0.95 : -0.6, f: const [0.6, 1, 1, 1, 0.95], spreiz: 0.1), s.schuhe, links: false, von: Offset(o.dx + 25, 62));
    }

    // Beim Tragen liegen die Finger darunter.
    if (traegt) haende();
    kissen();
    if (!traegt) haende();
  }

  static void _klopfDinge(Canvas c, Stift st, Dienststand s) {
    final vor = math.max(0.0, 1 - s.schlag * 6);
    _andere(c, s, const Offset(48, 49));
    const o = Offset(27, 27);
    if (s.schlag < 0.6 && s.schlaege > 0) {
      for (var i = 0; i < 2; i++) {
        c.drawCircle(o + const Offset(1, -7), 5 + s.schlag * 14 + i * 2.6, _strich(Color.fromRGBO(255, 244, 214, 0.6 * (1 - s.schlag / 0.6)), 0.5));
      }
    }
    final weg = s.fertig ? _zw(s.schau, 0.1, 0.5) : 0.0;
    arm(c, Offset.lerp(o + Offset(-1.5 + 1.5 * vor, 6 - 6 * vor), _ruhtL, weg)!, Hand.mische(const Hand(w: 0.12, f: [0.1, 0, 0, 0, 0], spreiz: 0), _lockerL, weg), s.schuhe, k: 1.3);
  }

  /// Wo man anfassen soll.
  static void ring(Canvas c, Offset m, double t, {double r = 6}) {
    final u = (t * 0.8) % 1;
    c
      ..drawCircle(m, r * (0.7 + 0.5 * u), _strich(Color.fromRGBO(150, 240, 165, 0.8 * (1 - u)), 0.7))
      ..drawCircle(m, r * 0.7, _strich(const Color(0xAA96F0A5), 0.5));
  }

  /// Wohin damit.
  static void ziel(Canvas c, Offset m, double t) => c.drawCircle(m, 4.6 + 0.4 * math.sin(t * 4), _strich(const Color(0x9996F0A5), 0.5));
}
