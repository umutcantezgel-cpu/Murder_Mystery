import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../stil/tokens.dart' show MSchriftFamilie;
import 'geraet.dart' show maleHolz;
import 'geraeuschecke.dart';
import 'stift.dart';

/// Wo jemand mit der Faust nach vorn sitzt und wo das Tuch mit den Dingen liegt. Hochkant zieht man nach unten, quer nach rechts.
class Faustplan {
  Faustplan(this.frei, this.g, this.anzahl) {
    hoch = frei.height > frei.width * 0.9;
    final f = Rect.fromLTRB(frei.left, frei.top, frei.right, math.max(frei.bottom, g.height - (hoch ? 17 : 10)));
    buehne = hoch ? Rect.fromLTRB(0, f.top - 4, g.width, f.top + f.height * 0.46) : Rect.fromLTRB(0, f.top - 4, g.width * 0.46, g.height * 0.77);
    breite = math.min(buehne.height / 1.12, buehne.width / (hoch ? 1.16 : 1.3));
    ecke = Offset(buehne.center.dx - breite / 2 + (hoch ? 0 : 1), buehne.bottom - breite * 1.12);
    tisch = buehne.bottom;
    tuch = hoch ? Rect.fromLTRB(f.left, tisch + 7.5, f.right, math.max(f.bottom - 8, tisch + 32)) : Rect.fromLTRB(g.width * 0.49, f.top + 1, f.right, math.min(f.bottom + 3, g.height - 9));
    spalten = anzahl <= 4 ? 2 : 3;
    zeilen = (anzahl / spalten).ceil();
    final b = (tuch.width - 3) / spalten, h = (tuch.height - 3) / zeilen;
    mass = math.min(math.min(b / stueck.width, h / stueck.height), 1.5);
    schritt = Offset(math.min(b, stueck.width * mass + 4), math.min(h, stueck.height * mass + 3));
    if (hoch) tuch = Rect.fromLTWH(tuch.left, tuch.top, tuch.width, zeilen * schritt.dy + 2.4);
  }

  /// So viel Platz braucht ein zusammengelegtes Ding samt Namen.
  static const stueck = Size(17, 15.5);

  final Rect frei;
  final Size g;
  final int anzahl;
  late final bool hoch;
  late final Rect buehne;
  late Rect tuch;
  late final double breite, tisch, mass;
  late final Offset ecke, schritt;
  late final int spalten, zeilen;

  /// Die Mitte des Dings [i].
  Offset platz(int i) {
    final z = i ~/ spalten, inZeile = z == zeilen - 1 ? anzahl - z * spalten : spalten;
    return tuch.center + Offset((i % spalten - (inZeile - 1) / 2) * schritt.dx, (z - (zeilen - 1) / 2) * schritt.dy - 1.4 * mass);
  }

  /// Wohin man zieht, und wo die Faust in der Büste liegt, wenn niemand zieht.
  Offset get richtung => hoch ? const Offset(0, 1) : const Offset(1, 0);
  Offset get faust => hoch ? const Offset(55, 99) : const Offset(92, 88);

  /// So weit hängt das Band durch, und so weit geht es, bis der Zug eins ist.
  double get schlaff => hoch ? 14 : 16;
  double get weg => hoch ? 15 : 17;
}

/// Bänder, Schnüre und Riemen, wie sie auf dem Tuch liegen und wie sie sich spannen, dazu der Platz, an dem man daran zieht.
abstract final class Faustbank {
  /// So breit ist ein Band.
  static const breit = {'kordel': 1.2, 'leder': 2.7, 'gurt': 3.4, 'band': 1.9, 'wimpel': 0.6, 'seil': 2.4, 'schal': 4.6, 'gummi': 1.5, 'samt': 3.4, 'kette': 1.7, 'boa': 4.4};
  static const _farben = {'kordel': 0xFFE8DFC8, 'leder': 0xFF7A4526, 'gurt': 0xFF3E5C77, 'band': 0xFFF1ECE0, 'wimpel': 0xFFE7DCC2, 'seil': 0xFFC4A46C, 'schal': 0xFF3F7D6B, 'gummi': 0xFFD9A441, 'samt': 0xFF6A4C93, 'kette': 0xFFC9CDD3, 'boa': 0xFFC86FA0};
  static const _wimpel = [Color(0xFFE0B040), Color(0xFF3F7FA6), Color(0xFF5E9A5A), Color(0xFFE58A3C), Color(0xFF8A6BB0)];

  static Color farbe(String form, String wunsch) => farbeAus(wunsch) ?? Color(_farben[form] ?? 0xFFE8DFC8);

  static Paint _linie(Color f, double b, [StrokeCap ende = StrokeCap.butt]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = ende
    ..strokeJoin = StrokeJoin.round
    ..color = f;

  /// Ein Band durch die Punkte [p], [m] vergrößert es, [ab] ist die Länge, die davor schon liegt (damit Muster weiterlaufen).
  static double strang(Canvas c, List<Offset> p, String form, Color f, {double m = 1, double ab = 0, double schatten = 0.5}) {
    final b = (breit[form] ?? 1.2) * m, n = p.length;
    final quer = <Offset>[
      for (var i = 0; i < n; i++)
        () {
          final d = p[math.min(i + 1, n - 1)] - p[math.max(i - 1, 0)], l = math.max(d.distance, 0.001);
          return Offset(-d.dy, d.dx) / l;
        }(),
    ];
    Path bahn(double q) {
      final w = Path()..moveTo(p[0].dx + quer[0].dx * q, p[0].dy + quer[0].dy * q);
      for (var i = 1; i < n; i++) {
        w.lineTo(p[i].dx + quer[i].dx * q, p[i].dy + quer[i].dy * q);
      }
      return w;
    }

    // Alle [schritt] Einheiten eine Stelle auf dem Band: Ort, Richtung quer und die wievielte es ist.
    var ende = ab;
    void jede(double schritt, void Function(Offset o, Offset q, int i) male) {
      var bis = ab;
      for (var i = 1; i < n; i++) {
        final l = (p[i] - p[i - 1]).distance;
        for (var k = (bis / schritt).ceil(); k * schritt < bis + l; k++) {
          final t = l == 0 ? 0.0 : (k * schritt - bis) / l;
          male(Offset.lerp(p[i - 1], p[i], t)!, Offset.lerp(quer[i - 1], quer[i], t)!, k);
        }
        bis += l;
      }
      ende = bis;
    }

    Offset laengs(Offset q) => Offset(q.dy, -q.dx);
    final mitte = bahn(0);
    if (schatten > 0 && form != 'boa') c.drawPath(mitte.shift(Offset(schatten * 0.7, schatten)), _linie(const Color(0x59080504), b * 1.08));
    if (form != 'kette' && form != 'boa') {
      c
        ..drawPath(mitte, _linie(ton(f, -0.55), b + 0.24 * m))
        ..drawPath(mitte, _linie(f, b));
    }
    switch (form) {
      case 'kordel' || 'seil':
        final w = Path(), s = form == 'seil' ? 1.1 * m : 0.7 * m;
        jede(s, (o, q, _) {
          final a = o - q * b * 0.46 - laengs(q) * s * 0.55, e = o + q * b * 0.46 + laengs(q) * s * 0.55;
          w
            ..moveTo(a.dx, a.dy)
            ..lineTo(e.dx, e.dy);
        });
        c
          ..drawPath(w, _linie(ton(f, -0.42).withValues(alpha: 0.75), 0.2 * m))
          ..drawPath(bahn(-b * 0.2), _linie(ton(f, 0.5).withValues(alpha: 0.4), b * 0.24))
          ..drawPath(bahn(b * 0.34), _linie(ton(f, -0.5).withValues(alpha: 0.35), b * 0.3));
      case 'leder':
        c
          ..drawPath(bahn(-b * 0.22), _linie(ton(f, 0.5).withValues(alpha: 0.4), b * 0.2))
          ..drawPath(bahn(b * 0.36), _linie(ton(f, -0.5).withValues(alpha: 0.4), b * 0.26));
        final w = Path();
        jede(0.9 * m, (o, q, _) {
          for (final x in const [-0.38, 0.38]) {
            final a = o + q * b * x;
            w
              ..moveTo(a.dx, a.dy)
              ..lineTo(a.dx + laengs(q).dx * 0.5 * m, a.dy + laengs(q).dy * 0.5 * m);
          }
        });
        c.drawPath(w, _linie(const Color(0xCCE9D3A6), 0.16 * m));
      case 'gurt':
        for (final x in const [-0.3, 0.3]) {
          c.drawPath(bahn(b * x), _linie(ton(f, 0.42), b * 0.12));
        }
        final hell = Path(), dunkel = Path();
        jede(0.42 * m, (o, q, i) {
          final a = o - q * b * 0.48, e = o + q * b * 0.48;
          (i.isEven ? hell : dunkel)
            ..moveTo(a.dx, a.dy)
            ..lineTo(e.dx, e.dy);
        });
        c
          ..drawPath(dunkel, _linie(const Color(0x4D000000), 0.18 * m))
          ..drawPath(hell, _linie(const Color(0x2EFFFFFF), 0.16 * m))
          ..drawPath(bahn(b * 0.42), _linie(const Color(0x33000000), b * 0.16));
      case 'band':
        for (final x in const [-0.36, 0.36]) {
          c.drawPath(bahn(b * x), _linie(ton(f, -0.3).withValues(alpha: 0.8), 0.1 * m));
        }
        final w = Path();
        jede(2.3 * m, (o, q, i) {
          final a = o - q * b * 0.4, e = o + q * b * (i.isEven ? 0.1 : 0.4) + laengs(q) * 0.5 * m;
          w
            ..moveTo(a.dx, a.dy)
            ..lineTo(e.dx, e.dy);
        });
        c.drawPath(w, _linie(ton(f, -0.35).withValues(alpha: 0.5), 0.14 * m));
      case 'wimpel':
        jede(3.4 * m, (o, q, i) {
          final l = laengs(q) * 1.25 * m, h = (q.dy > 0 ? q : -q) * 3.1 * m, w = vieleck([o - l, o + l, o + h]), x = _wimpel[i % _wimpel.length];
          c
            ..drawPath(w.shift(Offset(0.3 * m, 0.4 * m)), Paint()..color = const Color(0x40080504))
            ..drawPath(w, Paint()..color = x)
            ..drawPath(w, _linie(ton(x, -0.45), 0.14 * m))
            ..drawLine(o - l * 0.8 + h * 0.1, o + l * 0.8 + h * 0.1, _linie(ton(x, 0.45), 0.2 * m));
        });
      case 'schal':
        jede(1.8 * m, (o, q, i) {
          if (i % 4 > 1) return;
          final a = o - q * b * 0.48, e = o + q * b * 0.48;
          c.drawLine(a, e, _linie(ton(f, 0.62), 1.8 * m));
        });
        final w = Path();
        jede(0.7 * m, (o, q, _) {
          for (var x = -0.4; x < 0.45; x += 0.2) {
            final u = o + q * b * x, l = laengs(q) * 0.36 * m;
            w
              ..moveTo(u.dx - q.dx * b * 0.09, u.dy - q.dy * b * 0.09)
              ..lineTo(u.dx + l.dx, u.dy + l.dy)
              ..lineTo(u.dx + q.dx * b * 0.09, u.dy + q.dy * b * 0.09);
          }
        });
        c
          ..drawPath(w, _linie(const Color(0x4D101418), 0.15 * m))
          ..drawPath(bahn(b * 0.4), _linie(const Color(0x33000000), b * 0.2));
      case 'gummi':
        c
          ..drawPath(bahn(-b * 0.2), _linie(ton(f, 0.7).withValues(alpha: 0.75), b * 0.18))
          ..drawPath(bahn(b * 0.3), _linie(ton(f, -0.4).withValues(alpha: 0.5), b * 0.26));
      case 'samt':
        c
          ..drawPath(bahn(-b * 0.12), _linie(ton(f, 0.5).withValues(alpha: 0.45), b * 0.4))
          ..drawPath(bahn(-b * 0.16), _linie(ton(f, 0.75).withValues(alpha: 0.4), b * 0.14))
          ..drawPath(bahn(b * 0.4), _linie(ton(f, -0.5).withValues(alpha: 0.4), b * 0.2))
          ..drawPath(bahn(-b * 0.43), _linie(ton(f, -0.4).withValues(alpha: 0.4), b * 0.1));
      case 'kette':
        jede(1.15 * m, (o, q, i) {
          final w = math.atan2(laengs(q).dy, laengs(q).dx), flach = i.isEven;
          final g = gedreht(ovalPfad(Offset.zero, 1.9 * m, (flach ? 1.35 : 0.5) * m), w, o);
          c
            ..drawPath(g, _linie(ton(f, -0.6), 0.52 * m))
            ..drawPath(g, _linie(f, 0.34 * m))
            ..drawPath(g.shift(Offset(-0.06 * m, -0.08 * m)), _linie(ton(f, 0.6).withValues(alpha: 0.7), 0.12 * m));
        });
      case 'boa':
        c
          ..drawPath(mitte.shift(Offset(0.2 * m, 0.3 * m)), _linie(ton(f, -0.45), b * 0.62, StrokeCap.round))
          ..drawPath(mitte, _linie(ton(f, -0.25), b * 0.55, StrokeCap.round));
        final lagen = [Path(), Path(), Path()];
        jede(0.11 * m, (o, q, i) {
          // Jede Feder steht anders, aber immer gleich, sonst flimmert es.
          final h = math.sin(i * 78.233 + 1.7) * 43758.5453, z = h - h.floorToDouble(), w = (z - 0.5) * 2.4 + (i * 7 % 13 < 6 ? 0 : math.pi), r = Offset(q.dx * math.cos(w) - q.dy * math.sin(w), q.dx * math.sin(w) + q.dy * math.cos(w)) * b * (0.36 + 0.24 * (z * 7 % 1));
          lagen[i % 3]
            ..moveTo(o.dx, o.dy)
            ..quadraticBezierTo(o.dx + r.dx * 0.6 + r.dy * 0.2, o.dy + r.dy * 0.6 - r.dx * 0.2, o.dx + r.dx, o.dy + r.dy);
        });
        for (final (i, t) in const [-0.18, 0.12, 0.4].indexed) {
          c.drawPath(lagen[i], _linie(ton(f, t), 0.24 * m, StrokeCap.round));
        }
    }
    if (ende == ab) {
      for (var i = 1; i < n; i++) {
        ende += (p[i] - p[i - 1]).distance;
      }
    }
    return ende;
  }

  /// Was am Ende eines Bandes sitzt: eine Schnalle, ein Haken, Fransen. [w] ist die Richtung, in die es zeigt.
  static void ende(Canvas c, Offset o, double w, String form, Color f, {double m = 1}) {
    final s = Stift(c, 9);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(m);
    switch (form) {
      case 'leder':
        s
          ..linie(eckPfad(const Offset(1.4, 0), 3, 3.8, 0.7), const Color(0xFF5E431C), 0.95)
          ..linie(eckPfad(const Offset(1.4, 0), 3, 3.8, 0.7), const Color(0xFFD9B25C), 0.6)
          ..strich(const Offset(0, 0), const Offset(2.8, 0.2), const Color(0xFFE9CF8C), 0.45);
      case 'gurt':
        s
          ..linie(eckPfad(const Offset(0.5, 0), 1.5, 4.2, 0.5), const Color(0xFF23262A), 0.75)
          ..linie(ovalPfad(const Offset(2.6, 0), 3.4, 1.9), const Color(0xFF3A3F45), 0.8)
          ..linie(ovalPfad(const Offset(2.6, 0), 3.4, 1.9), const Color(0xFF9BA3AB), 0.4);
      case 'schal':
        for (var y = -2.0; y <= 2.0; y += 0.5) {
          s.strich(Offset(-0.1, y), Offset(1.7, y * 1.12 + (y * 7 % 1 - 0.5) * 0.3), ton(f, y * 2 % 2 == 0 ? 0.3 : -0.2), 0.26);
        }
      case 'kordel':
        s
          ..koerper(eckPfad(const Offset(0.7, 0), 1.7, 1.2, 0.3), const Color(0xFFB9BEC4), h: 0.2)
          ..strich(const Offset(0.2, -0.3), const Offset(1.3, -0.3), const Color(0xCCFFFFFF), 0.14);
      case 'seil':
        s.koerper(eckPfad(const Offset(0.4, 0), 1.2, 2.7, 0.4), const Color(0xFF8A6B3C), h: 0.2);
      case 'band' || 'samt':
        final b = breit[form]! / 2;
        c.drawPath(vieleck([Offset(-0.2, -b), Offset(1.4, -b), Offset(0.6, 0), Offset(1.4, b), Offset(-0.2, b)]), Paint()..color = f);
      case 'wimpel':
        s.linie(ovalPfad(const Offset(0.9, 0), 1.8, 1.2), ton(f, -0.1), 0.5);
      case 'kette':
        s.metall(kreisPfad(const Offset(1.2, 0), 1), const Color(0xFFD9B25C), h: 0.2);
      case _:
    }
    c.restore();
  }

  /// Ein Ding, wie es zusammengelegt auf dem Tuch liegt, um den Nullpunkt, siebzehn breit und zwölf hoch.
  static void gelegt(Canvas c, String form, Color f, int samen) {
    final punkte = <Offset>[];
    if (const {'leder', 'gurt', 'samt', 'schal', 'boa'}.contains(form)) {
      // Breites legt man in Falten.
      final h = form == 'schal' || form == 'boa' ? 3.6 : 3.1, x0 = 5.2 + samen % 3 * 0.3;
      for (var z = 0; z < 3; z++) {
        final y = (z - 1) * h, r = z.isEven ? 1.0 : -1.0;
        for (var i = 0; i <= 8; i++) {
          punkte.add(Offset((-x0 + 2 * x0 * i / 8) * r, y + (i / 8 - 0.5) * 0.7 * r));
        }
        if (z == 2) break;
        for (var i = 1; i < 7; i++) {
          final w = i / 7 * math.pi;
          punkte.add(Offset((x0 + math.sin(w) * h * 0.5) * r, y + h / 2 - math.cos(w) * h / 2));
        }
      }
      if (form == 'leder' || form == 'gurt') punkte.removeRange(0, 2);
    } else if (form == 'wimpel') {
      for (var i = 0; i <= 40; i++) {
        final t = i / 40;
        punkte.add(Offset(-7 + 14 * t, -2.6 + math.sin(t * math.pi * 2 + 0.4) * 2.6 + t * 1.2));
      }
    } else {
      for (var i = 0; i <= 72; i++) {
        final t = i / 72, w = -0.5 + t * (2.35 + samen % 3 * 0.1) * 2 * math.pi, r = 5.4 - 1.9 * t + (t > 0.93 ? (t - 0.93) * 34 : 0);
        punkte.add(Offset(math.cos(w) * r * 1.2, math.sin(w) * r * 0.82));
      }
    }
    // Stück für Stück, damit sich das Band über sich selbst legt.
    var ab = 0.0;
    if (form != 'boa' && form != 'wimpel') c.drawPath((Path()..addPolygon(punkte, false)).shift(const Offset(0.32, 0.45)), _linie(const Color(0x59080504), (breit[form] ?? 1.2) * 1.08));
    // Gefaltetes liegt nebeneinander, das geht in einem Zug.
    final stueck = punkte.length < 40 ? punkte.length : 6;
    for (var i = 0; i < punkte.length - 1; i += stueck) {
      ab = strang(c, punkte.sublist(math.max(0, i - 1), math.min(punkte.length, i + stueck + 1)), form, f, ab: ab, schatten: 0);
      if (i > 0) ab -= (punkte[i] - punkte[i - 1]).distance;
    }
    final e = punkte.last - punkte[punkte.length - 2];
    ende(c, punkte.last, math.atan2(e.dy, e.dx), form, f);
  }

  static void wort(Canvas c, String t, Offset o, double breite, double hoch, Color f) => Geraeuschecke.wort(c, t, o, breite, hoch, f, MSchriftFamilie.papierHand, FontWeight.w600);

  /// Ein Keller mit dicken Steinen und einer Laterne. Sehen kann ihn hier nur einer von beiden.
  static void raum(Canvas c, Faustplan p) {
    final s = Stift(c, 61), z = s.z, alles = Offset.zero & p.g, k = p.breite / 46, mitte = Offset(p.ecke.dx + p.breite / 2, p.ecke.dy + p.breite * 0.44);
    c.drawRect(alles, Paint()..color = const Color(0xFF17181D));
    for (var y = -1.0, i = 0; y < p.g.height; y += 6 * k, i++) {
      for (var x = -9.0 * k + (i % 2) * 5 * k; x < p.g.width; x += 11 * k) {
        final b = 10.4 * k, f = misch(const Color(0xFF3B3D45), const Color(0xFF4A4741), z.naechste());
        s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + z.naechste() * 0.4, y, b, 5.4 * k), Radius.circular(0.7 * k))), f, h: 0, glanz: 0.1, tief: 0.3, kante: 0.16 * k);
      }
    }
    c.drawRect(alles, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB30B0C12), Color(0x730B0C12), Color(0xCC0B0C12)], stops: [0, 0.45, 1]).createShader(alles));
    // Die Laterne hängt neben ihm.
    final o = Offset(p.hoch ? p.g.width - 7.5 * k : p.buehne.left + 6.5 * k, p.ecke.dy + 12 * k);
    s
      ..strich(Offset(o.dx, -1), o - Offset(0, 4 * k), const Color(0xFF15120E), 0.4 * k)
      ..hauch(o, 26 * k, const Color(0x59FFB85C))
      ..koerper(eckPfad(o - Offset(0, 3.4 * k), 4.4 * k, 1.1 * k, 0.4 * k), const Color(0xFF3A3129), h: 0)
      ..koerper(eckPfad(o, 3.6 * k, 5.6 * k, 0.6 * k), const Color(0xFFFFD583), h: 0, glanz: 0.5, tief: 0.1)
      ..koerper(eckPfad(o + Offset(0, 3.2 * k), 4.6 * k, 1.1 * k, 0.4 * k), const Color(0xFF3A3129), h: 0);
    for (final x in const [-1.8, 0.0, 1.8]) {
      s.strich(o + Offset(x * k, -3 * k), o + Offset(x * k, 3 * k), const Color(0xFF3A3129), 0.34 * k);
    }
    s
      ..hauch(mitte, p.breite * 0.8, const Color(0x4DFFD9A0))
      ..hauch(mitte, p.breite * 0.44, const Color(0x33FFEBCB));
  }

  /// Der Tisch mit dem Geschirrtuch.
  static void tisch(Canvas c, Faustplan p) {
    final s = Stift(c, 62), rechts = p.g.width + 1;
    if (!p.hoch) {
      // Quer liegt das Tuch auf einem Tisch neben ihm, davor ist eine Kante.
      final kante = p.buehne.right + 1.5;
      maleHolz(s, Path()..addRect(Rect.fromLTRB(kante, p.tuch.top - 4, rechts, p.g.height + 1)), const Color(0xFF5F3F27), h: 0);
      s.strich(Offset(kante, p.tuch.top - 4), Offset(rechts, p.tuch.top - 4), const Color(0x59FFE2B0), 0.3);
    }
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-1, p.tisch, p.hoch ? rechts : p.buehne.right + 1.6, p.g.height + 1)), const Color(0xFF6B4529), h: 0);
    s.koerper(eckPfad(Offset((p.hoch ? rechts : p.buehne.right + 1.6) / 2 - 0.5, p.tisch), (p.hoch ? rechts : p.buehne.right + 1.6) + 2, 1.6, 0.4), const Color(0xFF8C6039), h: 0.6, glanz: 0.3);
    final t = Path()..addRRect(RRect.fromRectAndRadius(p.tuch, const Radius.circular(0.8)));
    s.koerper(t, const Color(0xFFEDE6D6), h: 0.7, glanz: 0.1, tief: 0.14);
    c
      ..save()
      ..clipPath(t);
    for (final (x, b) in const [(2.2, 1.0), (4.0, 0.5)]) {
      c.drawRect(p.tuch.deflate(x), _linie(const Color(0x7A4E7FA8), b));
    }
    s.koernung(t, 380, const Color(0x1FFFFFFF), const Color(0x1A5A4A30));
    c.restore();
  }
}
