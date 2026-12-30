import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/schriften.dart';

/// Kleines Handwerkszeug für die Bilder der Ankunft. Überall gilt die Einheit des Auftakts: Ein Mensch ist 26 hoch, der
/// Boden liegt bei null, nach oben wird es negativ.
typedef Buehne = ({double e, double y0, double breit, double hoch, double tief});

/// Rückt die Leinwand zurecht: Nullpunkt unten links auf dem Boden, [sicht] Einheiten sollen auf schmalen Schirmen
/// nebeneinander passen. Danach ist die Seite `breit` weit, geht `hoch` nach oben und `tief` nach unten.
Buehne buehne(Canvas c, Size s, {double sicht = 70, double boden = 0.68, double bodenSchmal = 0.56}) {
  final e = math.min(s.height / 92, s.width / sicht), y0 = s.height * (s.width > s.height ? boden : bodenSchmal);
  c
    ..translate(0, y0)
    ..scale(e);
  return (e: e, y0: y0, breit: s.width / e, hoch: y0 / e, tief: (s.height - y0) / e);
}

ui.Picture aufnahme(void Function(Canvas c) male) {
  final r = ui.PictureRecorder(), schirm = _schirm;
  _schirm = null;
  male(Canvas(r));
  _schirm = schirm;
  return r.endRecording();
}

/// Immer dieselbe Zufallszahl zur selben Stelle, 0 bis 1.
double wuerfel(num n) {
  final x = math.sin(n * 127.1 + 11.7) * 43758.5453;
  return x - x.floorToDouble();
}

Color mische(Color a, Color b, double wie) => Color.lerp(a, b, wie.clamp(0.0, 1.0))!;

void verlauf(Canvas c, Rect r, List<Color> farben, [List<double>? stellen]) => c.drawRect(
  r,
  Paint()
    ..isAntiAlias = false
    ..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, farben, stellen ?? [for (var i = 0; i < farben.length; i++) i / (farben.length - 1)]),
);

/// Ein Lichtschein ohne Weichzeichner.
void schein(Canvas c, Offset o, double r, Color f, double wie) {
  if (wie <= 0.01) return;
  c.drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o, r, [f.withValues(alpha: wie), f.withValues(alpha: wie * 0.35), f.withValues(alpha: 0)], const [0, 0.42, 1]));
}

Paint strich(Color f, double breite) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = breite
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = f;

/// Schwarzweiche Ränder, damit das Bild in den Text übergeht und oben Ruhe ist.
void vignette(Canvas c, Rect r) => c.drawRect(
  r,
  Paint()..shader = ui.Gradient.radial(Offset(r.center.dx, r.top + r.height * 0.42), r.longestSide * 0.72, const [Color(0x00000000), Color(0x00000000), Color(0x99000000)], const [0, 0.55, 1]),
);

final _texte = <(String, double, Color, String?, double, TextAlign), TextPainter>{};

/// Schreibt [text] mit der Mitte in [mitte]. [schrift] ist eine Schriftfamilie, ohne sie die Erzählschrift.
Size schreibe(Canvas c, String text, Offset mitte, {required double gross, required Color farbe, TextStyle? stil, double breite = 400, TextAlign buendig = TextAlign.center, double winkel = 0, double alpha = 1}) {
  final basis = stil ?? const TextStyle(fontFamily: MSchriftFamilie.erzaehlung), schluessel = (text, gross, farbe, basis.fontFamily, breite, buendig);
  if (_texte.length > 60) _texte.clear();
  // Groß gesetzt und klein gezeichnet: So bleiben die Buchstaben bei jeder Einheit scharf.
  const mal = 12.0;
  final p = _texte[schluessel] ??= TextPainter(
    text: TextSpan(text: text, style: basis.copyWith(fontSize: gross * mal, color: farbe, height: basis.height ?? 1.2)),
    textAlign: buendig,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: breite * mal);
  if (alpha <= 0.01) return p.size / mal;
  c
    ..save()
    ..translate(mitte.dx, mitte.dy)
    ..rotate(winkel)
    ..scale(1 / mal);
  if (alpha < 1) c.saveLayer(Rect.fromCenter(center: Offset.zero, width: p.width + 20, height: p.height + 20), Paint()..color = Color.fromRGBO(0, 0, 0, alpha));
  p.paint(c, Offset(-p.width / 2, -p.height / 2));
  if (alpha < 1) c.restore();
  c.restore();
  return p.size / mal;
}

/// Der Bildschirm, wie ihn der Rahmen der Ankunft gerade bemalt: linker und rechter Rand auf der Leinwand.
(double, double)? _schirm;

/// Merkt sich vor jedem Bild, wo der Bildschirm endet. Danach verschieben und vergrößern die Bilder, wie sie wollen.
void merkeSchirm(Canvas c, Size s) {
  final t = c.getTransform();
  _schirm = (t[12], t[12] + s.width * t[0]);
}

/// Wie weit es von [x] bis zu den Rändern ist, in den Einheiten von [c]. `null`, wenn gedreht gemalt wird.
(double, double)? _rand(Canvas c, double x) {
  final schirm = _schirm, t = c.getTransform();
  if (schirm == null || t[1].abs() > 0.001 || t[0] <= 0) return null;
  return ((schirm.$1 - t[12]) / t[0] - x, (schirm.$2 - t[12]) / t[0] - x);
}

/// Eine Sprechblase mit der Spitze in [spitze]; [auf] 0 bis 1 lässt sie aufspringen.
///
/// Ragt sie über den Rand des Bildschirms, rückt sie herein, und was dann noch zu breit ist, bekommt zwei Zeilen. Auf
/// Englisch sind Sätze oft länger als auf Deutsch.
void blase(Canvas c, Offset spitze, String text, double auf, {double gross = 3.4, bool links = false, bool drunter = false}) {
  if (auf <= 0) return;
  final platz = _rand(c, spitze.dx);
  final w = Curves.easeOutBack.transform(auf.clamp(0.0, 1.0)), seite = links ? -1.0 : 1.0, hin = drunter ? 4.6 : -4.6;
  c
    ..save()
    ..translate(spitze.dx, spitze.dy)
    ..scale(w);
  TextPainter setze(String text) => TextPainter(text: TextSpan(text: text, style: const TextStyle(fontFamily: MSchriftFamilie.erzaehlung).copyWith(fontSize: gross * 12)), textDirection: TextDirection.ltr)..layout();
  var p = setze(text);
  if (platz != null && !text.contains('\n') && p.width / 12 + 7 > platz.$2 - platz.$1) p = setze(text = zweizeilig(text));
  final b = p.width / 12 + 5, h = p.height / 12 + 2.6, x0 = links ? -b - 1 : 1.0;
  // Der Zipfel bleibt an der Blase: Weiter als bis zu ihrer Ecke rückt sie nicht.
  final x = platz == null ? x0 : links ? math.min(math.max(x0, platz.$1 + 1), -10.0) : math.max(math.min(x0, platz.$2 - b - 1), 10.0 - b), r = Rect.fromLTWH(x, drunter ? 4 : -h - 4, b, h);
  c
    ..drawPath(
      Path()
        ..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(2.2)))
        ..moveTo(0, 0)
        ..lineTo(seite * 4, hin)
        ..lineTo(seite * 7.5, hin)
        ..close(),
      Paint()..color = const Color(0xFFF7F0DF),
    )
    ..restore();
  schreibe(c, text, spitze + r.center * w, gross: gross * math.max(0.01, w), farbe: const Color(0xFF221C1C));
}

/// Schnee oder Regen über der ganzen Bühne, ohne dass sich jemand die Flocken merken muss.
void schnee(Canvas c, Buehne b, double zeit, {int flocken = 90, double wind = 6, double tempo = 9, Color farbe = const Color(0xE6FFFFFF)}) {
  final h = b.hoch + 8, klein = <Offset>[], gross = <Offset>[];
  for (var i = 0; i < flocken; i++) {
    final z = 0.6 + 0.8 * wuerfel(i + 0.5), y = (wuerfel(i) * h + zeit * tempo * z) % h, x = (wuerfel(i + 400) * (b.breit + 20) + zeit * wind * z + math.sin(zeit * 0.9 + i) * 2.4) % (b.breit + 20) - 10;
    (z > 1.05 ? gross : klein).add(Offset(x, y - b.hoch - 4));
  }
  c
    ..drawPoints(ui.PointMode.points, klein, strich(farbe.withValues(alpha: farbe.a * 0.6), 0.55))
    ..drawPoints(ui.PointMode.points, gross, strich(farbe, 0.95));
}

/// Rückt eine kleine Szene am PC [g]-mal näher heran, um [m] auf dem Boden.
void heran(Canvas c, double m, double g, void Function() male) {
  c
    ..save()
    ..translate(m, 1)
    ..scale(g)
    ..translate(-m, 0);
  male();
  c.restore();
}

/// Ein Bein mit zwei gleich langen Knochen von [huefte] nach [fuss]; [vor] sagt, ob das Knie nach vorn zeigt.
void bein(Canvas c, Offset huefte, Offset fuss, double knochen, Paint p, {bool vor = true}) {
  final d = fuss - huefte, l = math.min(d.distance, knochen * 1.99), raus = math.sqrt(math.max(0, knochen * knochen - l * l / 4)), quer = Offset(-d.dy, d.dx) / math.max(0.01, d.distance);
  final nachVorn = quer.dx > 0 == vor ? quer : -quer, knie = huefte + d * 0.5 + nachVorn * raus;
  c.drawPath(
    Path()
      ..moveTo(huefte.dx, huefte.dy)
      ..lineTo(knie.dx, knie.dy)
      ..lineTo(fuss.dx, fuss.dy),
    p,
  );
}

/// Eine sanfte Hügelkette von [von] bis [bis], [hoch] über dem Boden. Sie wiederholt sich alle 2π mal [laenge].
Path huegel(double von, double bis, double hoch, double welle, double laenge, [double saat = 0]) {
  final p = Path()..moveTo(von, 2);
  for (var x = von; x <= bis; x += 4) {
    p.lineTo(x, -hoch - welle * (math.sin(x / laenge + saat) * 0.6 + math.sin(x / laenge * 2 + saat * 3) * 0.28 + math.sin(x / laenge * 5 + saat) * 0.12));
  }
  return p
    ..lineTo(bis, 2)
    ..close();
}

/// Eine weiche Linie durch [punkte], ohne Ecken: für Dampf, Bänder und Schnüre.
Path glatt(List<Offset> punkte) {
  final p = Path()..moveTo(punkte.first.dx, punkte.first.dy);
  for (var i = 1; i < punkte.length - 1; i++) {
    final mitte = Offset.lerp(punkte[i], punkte[i + 1], 0.5)!;
    p.quadraticBezierTo(punkte[i].dx, punkte[i].dy, mitte.dx, mitte.dy);
  }
  return p..lineTo(punkte.last.dx, punkte.last.dy);
}

/// Bricht einen Satz etwa in der Mitte um, damit eine Sprechblase auch am Handy ganz ins Bild passt.
String zweizeilig(String text) {
  var wo = -1;
  for (var i = 0; i < text.length; i++) {
    if (text[i] == ' ' && (i - text.length / 2).abs() < (wo - text.length / 2).abs()) wo = i;
  }
  return wo < 0 ? text : '${text.substring(0, wo)}\n${text.substring(wo + 1)}';
}
