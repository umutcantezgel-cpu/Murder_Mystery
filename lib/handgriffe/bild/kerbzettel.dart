import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../kerbzettel_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Ein weißes Tuch auf einem Lesetisch, darauf der Bogen, und darunter oder daneben Platz für lose Stücke und für den Fächer.
class Kerbplan {
  Kerbplan(Rect frei, this.g, this.spiel) {
    hoch = frei.height > frei.width * 0.9;
    final b = g.width, h = g.height, sp = spiel.spalten, z = spiel.zeilen, n = spiel.stuecke.length;
    if (hoch) {
      k = math.min(b / 57, h / 123.5);
      breit = math.min(52.4 * k / sp, 17 * k);
      hoehe = math.min(29 * k, 45 * k / z);
      ecke = Offset(b / 2 - breit * sp / 2, frei.top + 4.5 * k);
      final y = ecke.dy + hoehe * z, unten = h * 0.76;
      ablage = Rect.fromLTRB(3 * k, y + 5 * k, b - 3 * k, unten);
      niet = Offset(b / 2, unten + 2.5 * k);
      blatt = math.min(31 * k, niet.dy - y - 7.5 * k);
    } else {
      k = math.min(b / 123.5, h / 57);
      breit = math.min(58.5 * k / sp, 18 * k);
      hoehe = math.min(29 * k, 46 * k / z);
      ecke = Offset(b / 2 + 20 * k - breit * sp / 2, h / 2 - hoehe * z / 2 - (z == 1 ? 2.5 : 1) * k);
      ablage = Rect.fromLTRB(b / 2 - 59 * k, h / 2 - 17.5 * k, b / 2 - 11.5 * k, h / 2 + 12 * k);
      niet = Offset(ablage.center.dx, h / 2 + 14 * k);
      blatt = 27 * k;
    }
    // Die losen Stücke liegen in höchstens zwei Reihen, und nie in der richtigen Reihenfolge. Quer liegt eines so breit da, wie es hoch ist.
    lose = List.filled(n, ablage.center);
    final wer = spiel.lose.toList();
    if (wer.length > 1) wer.add(wer.removeAt(0));
    double breite(int i) => spiel.stuecke[i].dreh.isOdd ? hoehe : breit;
    double tiefe(int i) => spiel.stuecke[i].dreh.isOdd ? breit : hoehe;
    final luft = 2.4 * k;
    // Ein, zwei oder drei Reihen: wie am meisten davon zu sehen ist.
    var reihen = <List<int>>[], beste = 0.0;
    for (var je = 1; je <= wer.length; je++) {
      final so = [for (var r = 0; r < wer.length; r += je) wer.sublist(r, math.min(wer.length, r + je))];
      final m = [
        0.92,
        for (final r in so) (ablage.width - luft * (r.length - 1)) / r.fold(0.0, (m, i) => m + breite(i)),
        (ablage.height - luft * 0.5 * (so.length - 1)) / so.fold(0.0, (m, r) => m + r.map(tiefe).fold(0.0, math.max)),
      ].reduce(math.min);
      if (m >= beste) (beste, reihen) = (m, so);
    }
    klein = beste;
    var y = ablage.center.dy - reihen.fold(luft * 0.5 * (reihen.length - 1), (m, r) => m + r.map(tiefe).fold(0.0, math.max) * klein) / 2;
    for (final r in reihen) {
      final h = r.map(tiefe).fold(0.0, math.max) * klein, w = r.fold(luft * (r.length - 1), (m, i) => m + breite(i) * klein);
      var x = hoch ? ablage.center.dx - w / 2 : ablage.right - w;
      for (final i in r) {
        lose[i] = Offset(x + breite(i) * klein / 2, y + h / 2);
        x += breite(i) * klein + luft;
      }
      y += h + luft * 0.5;
    }
  }

  final Size g;
  final KerbSpiel spiel;
  late final bool hoch;

  /// Einheiten der Szene je gezeichneter Einheit, dann Breite und Höhe eines Felds und die Länge eines Blatts im Fächer.
  late final double k, breit, hoehe, blatt;

  /// So viel kleiner liegt da, was noch lose ist.
  late final double klein;

  /// Die linke obere Ecke des Bogens, und woran der Fächer zusammengenietet ist.
  late final Offset ecke, niet;
  late final Rect ablage;

  /// Wo jedes Stück am Anfang liegt.
  late final List<Offset> lose;

  Offset zu(Offset feld) => ecke + Offset(feld.dx * breit, feld.dy * hoehe);
  Offset von(Offset p) => Offset((p.dx - ecke.dx) / breit, (p.dy - ecke.dy) / hoehe);
  Rect feld(int i) => Rect.fromCenter(center: zu(spiel.stuecke[i].platz), width: breit, height: hoehe);

  /// In welche Richtung ein Blatt des Fächers zeigt, und wo sein Loch ist.
  double winkel(int i) => spiel.jahre.length < 2 ? 0 : (i / (spiel.jahre.length - 1) - 0.5) * (spiel.jahre.length > 5 ? 2.2 : 1.8);
  double get lochHoehe => blatt * 0.8;
  double get lochRadius => 2.5 * k;
  double get blattBreite => 8.6 * k;
  Offset loch(int i) => niet + Offset(math.sin(winkel(i)), -math.cos(winkel(i))) * lochHoehe;

  static double teil(Size g) => 0.36;

  /// Der Umriss eines Stücks, vom Feld links oben aus gesehen, in Einheiten der Szene. Zwei Nachbarn haben genau denselben Rand.
  Path stueck(int i, {double weiter = 0}) {
    final sp = spiel.spalten, x = i % sp, y = i ~/ sp, letzte = spiel.stuecke.length, p = <Offset>[];
    final rechts = x + 1 == sp || i + 1 == letzte, unten = i + sp >= letzte, rest = spiel.szene['rest'] == true;
    const n = 44;
    // Oben und links ist ein glatter Rand, außer es kommt noch ein Nachbar.
    for (var j = 0; j < n; j++) {
      final t = j / n;
      p.add(Offset(t * breit, y == 0 ? _glatt(x, t) : _schnitt(100 + (y - 1) * sp + x, t)));
    }
    for (var j = 0; j < n; j++) {
      final t = j / n;
      p.add(Offset(breit + (rechts && !rest ? _glatt(40 + y, t) : _schnitt(y * sp + x + 1, t)), t * hoehe));
    }
    for (var j = n; j > 0; j--) {
      final t = j / n;
      p.add(Offset(t * breit, hoehe + (unten && !rest ? _glatt(60 + x, t) : _schnitt(100 + y * sp + x, t))));
    }
    for (var j = n; j > 0; j--) {
      final t = j / n;
      p.add(Offset(x == 0 ? _glatt(80 + y, t) : _schnitt(y * sp + x, t), t * hoehe));
    }
    return Path()..addPolygon(p, true);
  }

  /// Ein Büttenrand, kaum zu sehen.
  double _glatt(int wo, double t) => 0.06 * k * math.sin(t * 23 + wo) + 0.05 * k * math.sin(t * 41 + wo * 2.3);

  /// In Wellen geschnitten, und an einer Stelle ein Zacken, den es nur hier gibt.
  double _schnitt(int wo, double t) {
    final z = math.Random(wo * 7919 + 17), a = z.nextDouble(), ort = 0.28 + 0.44 * z.nextDouble(), tief = (z.nextBool() ? 1 : -1) * (0.17 + 0.05 * z.nextDouble()) * breit, wellen = 2.5 + (z.nextInt(3)) * 0.5;
    final rand = math.min(1.0, math.min(t, 1 - t) / 0.05), d = (t - ort).abs() / 0.075;
    return rand * (0.045 * breit * math.sin((t * wellen + a) * 2 * math.pi) + (d < 1 ? tief * (1 - d) : 0));
  }
}

abstract final class Kerbmaler {
  static const golden = Color(0xFFFFD98A), _tinte = Color(0xFF2A2018), _gold = Color(0xFF8A6428);

  /// Papier vergilbt, sobald Licht und Luft daran kommen.
  static Color papier(double ton) => Color.lerp(const Color(0xFFF6EEDB), const Color(0xFFC4955A), ton)!;

  static void tisch(Canvas c, Kerbplan p) {
    final s = Stift(c, 5501), k = p.k, voll = Offset.zero & p.g, b = p.g.width, h = p.g.height;
    maleHolz(s, Path()..addRect(voll.inflate(3)), const Color(0xFF4A2F20), h: 0);
    // Das Tuch hängt vorn und hinten über, mit einem Hohlsaum.
    final t = p.hoch ? Rect.fromLTRB(-3, p.ecke.dy - 4 * k, b + 3, h * 0.8) : Rect.fromLTRB(p.ablage.left - 2.4 * k, -3, b / 2 + 53 * k, h + 3);
    s.koerper(Path()..addRect(t), const Color(0xFFD5D8DA), h: 1.2 * k, glanz: 0.06, tief: 0.08);
    c
      ..save()
      ..clipRect(t);
    final faden = Paint()..strokeWidth = 0.06 * k;
    for (var x = t.left; x < t.right; x += 0.5 * k) {
      c.drawLine(Offset(x, t.top), Offset(x + s.z.zwischen(-0.1, 0.1) * k, t.bottom), faden..color = Color.fromRGBO(90, 98, 112, s.z.zwischen(0.02, 0.09)));
    }
    for (var y = t.top; y < t.bottom; y += 0.5 * k) {
      c.drawLine(Offset(t.left, y), Offset(t.right, y + s.z.zwischen(-0.1, 0.1) * k), faden..color = Color.fromRGBO(255, 255, 255, s.z.zwischen(0.03, 0.14)));
    }
    // Es lag lange gefaltet im Schrank.
    void falte(Offset a, Offset e) {
      final q = Offset(-(e - a).dy, (e - a).dx) / (e - a).distance;
      for (final (d, f) in const [(-0.5, Color(0x26FFFFFF)), (0.0, Color(0x1F39424F)), (0.5, Color(0x12FFFFFF))]) {
        s.strich(a + q * d * k, e + q * d * k, f, 0.55 * k);
      }
    }

    falte(Offset(t.left, t.top + t.height * 0.36), Offset(t.right, t.top + t.height * 0.362));
    falte(Offset(t.left, t.top + t.height * 0.71), Offset(t.right, t.top + t.height * 0.708));
    falte(Offset(t.left + t.width * 0.34, t.top), Offset(t.left + t.width * 0.342, t.bottom));
    falte(Offset(t.left + t.width * 0.68, t.top), Offset(t.left + t.width * 0.678, t.bottom));
    c.restore();
    for (var i = 0.0; i < (p.hoch ? t.width : t.height); i += 1.1 * k) {
      for (final seite in const [0, 1]) {
        final o = p.hoch ? Offset(t.left + i, seite == 0 ? t.top + 1.5 * k : t.bottom - 1.5 * k) : Offset(seite == 0 ? t.left + 1.2 * k : t.right - 1.2 * k, t.top + i);
        c.drawOval(Rect.fromCenter(center: o, width: (p.hoch ? 0.36 : 0.75) * k, height: (p.hoch ? 0.75 : 0.36) * k), Paint()..color = const Color(0x5A5B6068));
      }
    }
    // Das Licht der Leselampe.
    final licht = p.zu(Offset(p.spiel.spalten / 2, p.spiel.zeilen / 2));
    c.drawRect(voll, Paint()..shader = ui.Gradient.radial(licht, (p.hoch ? 86 : 92) * k, const [Color(0x4DFFE9B8), Color(0x24F4DFB4), Color(0x0F6A6458), Color(0x4D15161E), Color(0xA60A0A12)], const [0, 0.22, 0.4, 0.68, 1]));
    if (p.spiel.szene['rest'] == true) _rest(c, p);
  }

  /// Mit Bleistift aufs Tuch gezeichnet: So groß war der ganze Bogen.
  static void _rest(Canvas c, Kerbplan p) {
    final k = p.k, r = p.ecke & Size(p.breit * p.spiel.spalten + (p.hoch ? 1.6 : 7) * k, p.hoehe * p.spiel.zeilen + (p.hoch ? 11 : 8) * k);
    final stift = Paint()
      ..color = const Color(0x66434A58)
      ..strokeWidth = 0.22 * k
      ..strokeCap = StrokeCap.round;
    void strichel(Offset a, Offset e) {
      final n = ((e - a).distance / (1.5 * k)).floor();
      for (var i = 0; i < n; i++) {
        c.drawLine(Offset.lerp(a, e, i / n)!, Offset.lerp(a, e, (i + 0.55) / n)!, stift);
      }
    }

    strichel(r.topLeft + Offset(-0.7 * k, p.hoehe), r.bottomLeft + Offset(-0.7 * k, 0));
    strichel(r.bottomLeft + Offset(-0.7 * k, 0), r.bottomRight);
    strichel(r.bottomRight, r.topRight + Offset(0, -0.7 * k));
    strichel(r.topLeft + Offset(-0.7 * k, 0), r.topLeft + Offset(-0.7 * k, p.hoehe));
    strichel(r.topLeft + Offset(-0.7 * k, -0.7 * k), r.topRight + Offset(0, -0.7 * k));
  }

  /// Ein Stück des Bogens. Der Ursprung ist die linke obere Ecke seines Felds.
  static void stueck(Canvas c, Kerbplan p, int i) {
    final s = Stift(c, 5600 + i), k = p.k, sp = p.spiel, st = sp.stuecke[i], pfad = p.stueck(i), farbe = papier(sp.ton(st.jahr)), b = p.breit, h = p.hoehe, x = i % sp.spalten, y = i ~/ sp.spalten;
    c.drawPath(pfad, Paint()..color = farbe);
    c
      ..save()
      ..clipPath(pfad);
    final fein = Paint()..strokeWidth = 0.05 * k;
    for (var j = 0; j < 90; j++) {
      final o = Offset(s.z.zwischen(-0.2, 1.2) * b, s.z.zwischen(-0.2, 1.2) * h), w = s.z.zwischen(0, math.pi);
      c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * s.z.zwischen(0.3, 1.1) * k, fein..color = j.isEven ? const Color(0x18503A20) : const Color(0x2EFFFFFF));
    }
    // Der gedruckte Rahmen des ganzen Bogens läuft über alle Schnitte hinweg.
    final linie = Paint()
      ..color = _gold.withValues(alpha: 0.75)
      ..strokeWidth = 0.28 * k;
    final zweite = Paint()
      ..color = _gold.withValues(alpha: 0.6)
      ..strokeWidth = 0.12 * k;
    void quer(double yy, double richtung) {
      c
        ..drawLine(Offset(x == 0 ? 1.3 * k : -b, yy), Offset(b * 2, yy), linie)
        ..drawLine(Offset(x == 0 ? 2 * k : -b, yy + 0.65 * k * richtung), Offset(b * 2, yy + 0.65 * k * richtung), zweite);
      for (var q = x == 0 ? 3.2 * k : 1.2 * k - 2 * k; q < b * 1.4; q += 2 * k) {
        c.drawCircle(Offset(q, yy + 1.4 * k * richtung), 0.17 * k, Paint()..color = _gold.withValues(alpha: 0.7));
      }
    }

    void hinab(double xx, double richtung) {
      c
        ..drawLine(Offset(xx, y == 0 ? 1.3 * k : -h), Offset(xx, h * 2), linie)
        ..drawLine(Offset(xx + 0.65 * k * richtung, y == 0 ? 2 * k : -h), Offset(xx + 0.65 * k * richtung, h * 2), zweite);
    }

    final rest = sp.szene['rest'] == true;
    if (y == 0) quer(1.3 * k, 1);
    if (x == 0) hinab(1.3 * k, 1);
    if (!rest && (x + 1 == sp.spalten || i + 1 == sp.stuecke.length)) hinab(b - 1.3 * k, -1);
    if (!rest && y + 1 == sp.zeilen) quer(h - 1.3 * k, -1);
    final wappen = i == 0 && sp.szene['wappen'] == true;
    if (wappen) _wappen(c, Offset(b * 0.54, h * 0.32), k * b / (13 * k));
    _worte(c, st.worte, Rect.fromLTRB(b * 0.15, wappen ? h * 0.6 : h * 0.13, b * 0.87, h * 0.9), b);
    c.restore();
    c.drawPath(
      pfad,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.16 * k
        ..color = Color.lerp(farbe, const Color(0xFF5A3A1A), 0.45)!,
    );
  }

  /// Ein Wort unter das andere, so groß es geht.
  static void _worte(Canvas c, String text, Rect r, double b) {
    TextPainter satz(double grad) => TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: 'Alegreya', fontStyle: FontStyle.italic, fontWeight: FontWeight.w700, fontSize: grad, height: 1.12, color: _tinte.withValues(alpha: 0.9))),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width);
    var grad = b * 0.255, t = satz(grad);
    final wort = text.split(' ').fold(0, (m, w) => math.max(m, w.length));
    while (grad > b * 0.1 && (t.height > r.height || t.maxIntrinsicWidth > 0 && wort * grad * 0.47 > r.width)) {
      t.dispose();
      t = satz(grad *= 0.94);
    }
    t
      ..paint(c, Offset(r.left + (r.width - t.width) / 2, r.top + (r.height - t.height) / 2))
      ..dispose();
  }

  /// Ein Schild, darin eine offene Schere, und darunter ein Jahr.
  static void _wappen(Canvas c, Offset o, double m) {
    final s = Stift(c, 5577);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(m);
    final schild = Path()
      ..moveTo(-3.2, -4.4)
      ..quadraticBezierTo(0, -3.6, 3.2, -4.4)
      ..lineTo(3.2, -0.8)
      ..quadraticBezierTo(3, 2.4, 0, 3.6)
      ..quadraticBezierTo(-3, 2.4, -3.2, -0.8)
      ..close();
    c.drawPath(schild, Paint()..color = const Color(0x2E8A6428));
    s.linie(schild, _gold, 0.3);
    for (final v in const [-1.0, 1.0]) {
      s
        ..linie(vieleck([Offset(0, 0.2), Offset(1.7 * v, -3), Offset(1.3 * v, -3.1)]), _tinte.withValues(alpha: 0.85), 0.2)
        ..strich(const Offset(0, 0.2), Offset(-0.8 * v, 1.2), _tinte.withValues(alpha: 0.85), 0.26)
        ..linie(ovalPfad(Offset(-1.05 * v, 1.75), 0.62, 0.72), _tinte.withValues(alpha: 0.85), 0.24);
    }
    s.kreis(const Offset(0, 0.2), 0.25, _gold);
    maleText(c, '1891', const Offset(0, 5.4), 2, _tinte.withValues(alpha: 0.85), schrift: 'Alegreya', dick: FontWeight.w700);
    c.restore();
  }

  /// Ein Blatt des Fächers, aufrecht, der Ursprung ist die Niete. [weg] geht gegen 1, wenn man das Loch nicht mehr sieht.
  static void blatt(Canvas c, Kerbplan p, int i, String jahr, {double weg = 0, double hebt = 0}) {
    final k = p.k, l = p.blatt, b = p.blattBreite / 2, s = Stift(c, 5700 + i), farbe = papier(p.spiel.ton(p.spiel.jahre[i])), loch = Offset(0, -p.lochHoehe), r = p.lochRadius;
    final aussen = Path()
      ..moveTo(-b * 0.42, 1.6 * k)
      ..quadraticBezierTo(0, 2.6 * k, b * 0.42, 1.6 * k)
      ..lineTo(b, -l + 2 * k)
      ..quadraticBezierTo(b, -l, b - 2 * k, -l)
      ..lineTo(-b + 2 * k, -l)
      ..quadraticBezierTo(-b, -l, -b, -l + 2 * k)
      ..close();
    final mit = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(aussen, Offset.zero)
      ..addOval(Rect.fromCircle(center: loch, radius: r));
    c.drawPath(
      mit.shift(Offset(0.35 + 0.9 * hebt, 0.5 + 1.5 * hebt) * k),
      Paint()
        ..color = Color.fromRGBO(16, 12, 10, 0.34 * (1 - 0.7 * weg))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, (0.35 + 0.8 * hebt) * k),
    );
    c.drawPath(mit, Paint()..color = farbe);
    c.drawPath(
      aussen,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.14 * k
        ..color = Color.lerp(farbe, const Color(0xFF4A3018), 0.5)!,
    );
    if (weg < 1) {
      c.drawCircle(
        loch,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.2 * k
          ..color = Color.fromRGBO(70, 44, 20, 0.6 * (1 - weg)),
      );
    }
    c
      ..save()
      ..translate(0, -l * 0.59);
    maleText(c, jahr, Offset.zero, (jahr.length > 4 ? 2.4 : 2.9) * k, const Color(0xFF4A3420), schrift: 'Alegreya', dick: FontWeight.w700);
    s.strich(Offset(-1.9 * k, 2.3 * k), Offset(1.9 * k, 2.3 * k), _gold.withValues(alpha: 0.7), 0.14 * k);
    c.restore();
  }

  static void niete(Canvas c, Kerbplan p) => Stift(c, 5790)
    ..metall(kreisPfad(p.niet, 1.35 * p.k), const Color(0xFFC79A4A), h: 0.5 * p.k)
    ..kreis(p.niet, 0.45 * p.k, const Color(0xFF6E4E1E));

  /// Ein kleiner Zettel mit dem Jahr, an einem Faden unter dem Stück.
  static void schild(Canvas c, Offset o, String text, double da, double k, int i, {bool hell = false}) {
    if (da < 0.01) return;
    final s = Stift(c, 5800 + i);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate((i.isEven ? 0.05 : -0.04) + 0.5 * (1 - da));
    s.strich(Offset.zero, Offset(0, 2 * k), const Color(0xFFA33B2C), 0.2 * k);
    final w = math.max(8.4, text.length * 1.75) * k, r = Rect.fromCenter(center: Offset(0, 4 * k), width: w * da, height: 4.3 * k);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(0.5 * k))), hell ? const Color(0xFFFFE7AE) : const Color(0xFFF3EAD6), h: 0.5 * k, tief: 0.08);
    s.kreis(Offset(0, 2.6 * k), 0.32 * k, const Color(0xFF7A5A3A));
    if (da > 0.6) maleText(c, text, Offset(0, 4.4 * k), 2.6 * k, const Color(0xFF2F4A7A), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
    c.restore();
  }

  /// Ein emailliertes Schild, auf dem die Jahre vergehen.
  static void zaehler(Canvas c, Offset o, String text, double k, double da) {
    if (da <= 0) return;
    final s = Stift(c, 5890), r = Rect.fromCenter(center: o, width: 27 * k, height: 11 * k);
    c.saveLayer(r.inflate(4 * k), Paint()..color = Color.fromRGBO(255, 255, 255, da));
    s
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(2 * k))), const Color(0xFFB88A3E), h: 0.8 * k)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.9 * k), Radius.circular(1.3 * k))), const Color(0xFF1C2A3E), h: 0.2 * k, glanz: 0.18);
    maleText(c, text, o + Offset(0, 0.1 * k), (text.length > 4 ? 6 : 7.4) * k, const Color(0xFFFFE6B0), schrift: 'Alegreya', dick: FontWeight.w700);
    c.restore();
  }
}
