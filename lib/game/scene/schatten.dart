import 'dart:math' as math;
import 'dart:ui';

import '../iso_math.dart';
import 'palette.dart';

/// Eine Lampe, wie der Schattenwurf sie sieht: Ort auf dem Boden (Kacheln),
/// Reichweite und Stärke.
class Lampe {
  final double x, y;
  final double radius;
  final double staerke;

  const Lampe(this.x, this.y, this.radius, {this.staerke = 1});
}

/// Ein Schatten auf dem Boden: Richtung, Länge in Kacheln, Deckkraft (0 bis 1).
typedef Wurf = ({double dx, double dy, double laenge, double kraft});

/// Wie weit ein Körper der Höhe [hoehe] im Abstand [d] einer Lampe wirft.
double wurfWeite(double hoehe, double d) => math.min(hoehe * (0.34 + 0.3 * d), 1.5);

/// Der Mond steht oben links im Bild: Schatten fallen draußen nach rechts.
Wurf mondWurf(double hoehe) => (dx: 0.96, dy: 0.28, laenge: math.min(hoehe * 0.62, 1.4), kraft: 0.5);

/// Die Morgensonne steht auf derselben Seite, nur tiefer: lange Schatten.
Wurf sonnenWurf(double hoehe) => (dx: 0.96, dy: 0.28, laenge: hoehe * 1.05, kraft: 0.8);

/// Höchstens zwei Schatten für einen Körper bei ([x], [y]).
///
/// Die dritthellste Lampe wird von beiden abgezogen: So wechseln Lampen beim
/// Gehen nicht sprunghaft, sondern blenden über.
List<Wurf> wuerfe(double x, double y, double hoehe, Iterable<Lampe> lampen) {
  final alle = <Wurf>[];
  for (final l in lampen) {
    final dx = x - l.x, dy = y - l.y;
    final d = math.sqrt(dx * dx + dy * dy);
    final weit = l.radius * 1.7;
    if (d >= weit || d < 1e-3) continue;
    final fern = 1 - d / weit;
    // Direkt unter der Lampe hat der Schatten keine Richtung.
    final nah = ((d - 0.25) / 0.6).clamp(0.0, 1.0);
    final kraft = l.staerke * nah * math.min(1.0, fern * 1.6);
    if (kraft > 0.02) alle.add((dx: dx / d, dy: dy / d, laenge: wurfWeite(hoehe, d), kraft: kraft));
  }
  alle.sort((a, b) => b.kraft.compareTo(a.kraft));
  final rest = alle.length > 2 ? alle[2].kraft : 0.0;
  return [
    for (final w in alle.take(2))
      if (w.kraft - rest > 0.02) (dx: w.dx, dy: w.dy, laenge: w.laenge, kraft: w.kraft - rest),
  ];
}

/// Umriss einer stehenden Figur als liegender Schatten: Füße bei 0, Scheitel
/// bei 1, Breite in halben Schulterbreiten.
final Path _figurForm = Path()
  ..moveTo(-0.02, -0.5)
  ..cubicTo(0.2, -0.62, 0.36, -0.7, 0.5, -0.78)
  ..cubicTo(0.62, -0.95, 0.72, -1.02, 0.78, -0.8)
  ..cubicTo(0.8, -0.5, 0.8, -0.42, 0.82, -0.42)
  ..cubicTo(0.88, -0.62, 1.0, -0.5, 1.0, 0)
  ..cubicTo(1.0, 0.5, 0.88, 0.62, 0.82, 0.42)
  ..cubicTo(0.8, 0.42, 0.8, 0.5, 0.78, 0.8)
  ..cubicTo(0.72, 1.02, 0.62, 0.95, 0.5, 0.78)
  ..cubicTo(0.36, 0.7, 0.2, 0.62, -0.02, 0.5)
  ..close();

final Shader _figurVerlauf = Gradient.linear(
  Offset.zero,
  const Offset(1, 0),
  const [Color(0xD805060C), Color(0xA005060C), Color(0x3805060C)],
  const [0, 0.45, 1],
);

void _maleFigurSchatten(Canvas c) {
  final p = Paint()..shader = _figurVerlauf;
  c.drawPath(_figurForm, p);
  // Weicher Rand ohne Weichzeichner: derselbe Umriss etwas größer.
  p.color = const Color.fromRGBO(0, 0, 0, 0.4);
  c.scale(1.05, 1.35);
  c.drawPath(_figurForm, p);
}

const _schattenFeld = Rect.fromLTRB(-0.1, -1.5, 1.14, 1.5);

/// Ein Schatten für alle, einmal gemalt: Je Figur und Lampe zwei Pfade in jedem Bild sind im Browser zu viel.
final Image? _schattenBild = () {
  const px = Size(248, 150);
  final aufnahme = PictureRecorder();
  _maleFigurSchatten(
    Canvas(aufnahme)
      ..scale(px.width / _schattenFeld.width, px.height / _schattenFeld.height)
      ..translate(-_schattenFeld.left, -_schattenFeld.top),
  );
  final p = aufnahme.endRecording();
  try {
    return p.toImageSync(px.width.round(), px.height.round());
  } catch (_) {
    return null;
  } finally {
    p.dispose();
  }
}();

/// Legt den Schatten einer Figur bei ([x], [y]) auf den Boden (Canvas mit
/// `Iso.applyGround`). [breite] ist die halbe Schulterbreite in Kacheln.
void figurSchatten(Canvas c, double x, double y, Wurf w, double breite) {
  final bild = _schattenBild, deckung = Color.fromRGBO(0, 0, 0, w.kraft.clamp(0.0, 1.0));
  c.save();
  c.translate(x, y);
  c.rotate(math.atan2(w.dy, w.dx));
  c.scale(w.laenge, breite);
  if (bild == null) {
    c.saveLayer(_schattenFeld, Paint()..color = deckung);
    _maleFigurSchatten(c);
    c.restore();
  } else {
    c.drawImageRect(
      bild,
      Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()),
      _schattenFeld,
      Paint()
        ..color = deckung
        ..filterQuality = FilterQuality.low,
    );
  }
  c.restore();
}

/// Bildschirmrechtecke, die [figurSchatten] zusammen ganz bedecken: drei kurze
/// Stücke statt eines großen, denn der Schatten liegt meist schräg.
Iterable<Rect> wurfFelder(double x, double y, Wurf w, double breite) sync* {
  const stuecke = 3;
  final quer = Offset(-w.dy, w.dx) * (breite * 1.4), laengs = Offset(w.dx, w.dy) * w.laenge;
  final fuss = Offset(x, y);
  Offset s(Offset p) => Iso.toScreen(p.dx, p.dy);
  for (var i = 0; i < stuecke; i++) {
    final a = fuss + laengs * (-0.08 + 1.16 * i / stuecke), b = fuss + laengs * (-0.08 + 1.16 * (i + 1) / stuecke);
    yield Rect.fromPoints(s(a - quer), s(a + quer)).expandToInclude(Rect.fromPoints(s(b - quer), s(b + quer))).inflate(2);
  }
}

/// Ein stehender Kasten, der Schatten wirft (Grundfläche und Höhe).
typedef Kasten = ({Rect flaeche, double hoehe});

/// Schatten aller [kaesten] im Licht von [l], als eine Fläche: Wo sich
/// Schatten überlagern, werden sie nicht dunkler.
void moebelSchatten(Canvas c, List<Kasten> kaesten, Lampe l, double deckung) {
  final weit = l.radius * 1.9;
  final path = Path();
  for (final k in kaesten) {
    final m = k.flaeche.center;
    final v = Offset(m.dx - l.x, m.dy - l.y);
    final d = v.distance;
    if (d < 0.5 || d > weit) continue;
    path.addPolygon(schattenHuelle(k.flaeche, v / d * wurfWeite(k.hoehe, d)), true);
  }
  final mitte = Offset(l.x, l.y);
  c.drawPath(
    path,
    Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.06)
      ..shader = Gradient.radial(mitte, weit, [
        withAlpha(const Color(0xFF05060C), deckung),
        withAlpha(const Color(0xFF05060C), deckung * 0.8),
        withAlpha(const Color(0xFF05060C), 0),
      ], const [0, 0.45, 1]),
  );
}

/// Schatten aller [kaesten] im Mondlicht.
void moebelMondSchatten(Canvas c, List<Kasten> kaesten, double deckung) {
  final path = Path();
  for (final k in kaesten) {
    final w = mondWurf(k.hoehe);
    path.addPolygon(schattenHuelle(k.flaeche, Offset(w.dx, w.dy) * w.laenge), true);
  }
  c.drawPath(
    path,
    Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.07)
      ..color = withAlpha(const Color(0xFF05060C), deckung),
  );
}

/// Konvexe Hülle aus Grundfläche und der um [v] verschobenen, etwas kleineren
/// Oberkante.
List<Offset> schattenHuelle(Rect r, Offset v) {
  final oben = r.deflate(r.shortestSide * 0.06).shift(v);
  final p = [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft, oben.topLeft, oben.topRight, oben.bottomRight, oben.bottomLeft]
    ..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
  double kreuz(Offset o, Offset a, Offset b) => (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
  List<Offset> haelfte(Iterable<Offset> punkte) {
    final h = <Offset>[];
    for (final q in punkte) {
      while (h.length >= 2 && kreuz(h[h.length - 2], h.last, q) <= 0) {
        h.removeLast();
      }
      h.add(q);
    }
    return h..removeLast();
  }

  return [...haelfte(p), ...haelfte(p.reversed)];
}
