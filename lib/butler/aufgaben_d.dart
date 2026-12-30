import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'pinsel.dart';

/// Etwas wird freigerieben: Flecken auf einem Feld verschwinden, wo die Hand entlangfährt.
abstract class Reiben extends Aufgabe {
  Reiben(super.los) {
    for (var y = feld.top + 14; y < feld.bottom; y += 27) {
      for (var x = feld.left + 14; x < feld.right; x += 27) {
        final p = Offset(x + zahl(-5, 5), y + zahl(-5, 5));
        if (drin(p)) flecken.add(p);
      }
    }
  }
  Rect get feld;
  bool drin(Offset p) => true;
  double get radius => je(46, 40, 35);
  double get reicht => 0.93;
  final flecken = <Offset>[];
  final weg = <int>{};
  late Offset ort = Offset(feld.left, feld.top + 20);
  double wisch_ = 0;
  int _seite = 0, _zeile = 0;

  @override
  Griff get griff => Griff.reiben;

  void _reib(Offset von, Offset bis) {
    if (!offen) return;
    final lang = (bis - von).distance;
    for (var d = 0.0; d <= lang; d += 14) {
      final p = lang == 0 ? bis : Offset.lerp(von, bis, d / lang)!;
      for (final (i, f) in flecken.indexed) {
        if ((f - p).distance < radius) weg.add(i);
      }
    }
    ort = bis;
    wisch_ += lang;
    if (wisch_ > 130) {
      wisch_ = 0;
      klang('hand_tuch', 0.5);
    }
    if (weg.length >= flecken.length * reicht) gut();
  }

  @override
  void druck(Offset? wo) {
    if (wo != null) _reib(wo, wo);
  }

  @override
  void zug(Offset wo, Offset weg) => _reib(wo - weg, wo);

  /// Mit Pfeilen: links, rechts, links. Jeder Zug wischt eine Bahn, nach unten weiter.
  @override
  void wisch(Seite s) {
    if (!offen || s.x == 0 || s.x == _seite) return;
    _seite = s.x.toInt();
    final zeilen = (feld.height / (radius * 1.15)).ceil(), y = feld.top + radius * 0.6 + (_zeile++ % zeilen) * radius * 1.15;
    _reib(Offset(s.x > 0 ? feld.left : feld.right, y), Offset(s.x > 0 ? feld.right : feld.left, y));
  }
}

class Staub extends Reiben {
  Staub(super.los);
  @override
  Rect get feld => const Rect.fromLTRB(112, 70, 288, 330);
  @override
  bool drin(Offset p) => (Offset((p.dx - 200) / 78, (p.dy - 160) / 92)).distance < 1 || (p.dy > 238 && (p.dx - 200).abs() < 40 + (p.dy - 238) * 0.5);

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.bibliothek, horizont: 350);
    c.block(const Rect.fromLTRB(110, 330, 290, 460), const Color(0xFFB9A79A), rund: 4);
    c.block(const Rect.fromLTRB(96, 322, 304, 342), const Color(0xFFCDBCAE), rund: 4);
  }

  @override
  void male(Canvas c, Rect ganz) {
    const s = Color(0xFFF1ECE4), d = Color(0xFFB7AEBB);
    // Die Büste: der Hausherr, dreimal so vornehm wie im Leben.
    c.form(
      Path()
        ..moveTo(160, 236)
        ..cubicTo(140, 262, 96, 262, 104, 326)
        ..lineTo(296, 326)
        ..cubicTo(304, 262, 260, 262, 240, 236)
        ..close(),
      s,
      schatten: d,
    );
    c.block(const Rect.fromLTRB(176, 206, 224, 262), d, rund: 16);
    c.form(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(134, 76, 266, 232), const Radius.circular(60))), s, schatten: d, licht: const Offset(-14, -8));
    for (final (x, y, r) in const [(140.0, 122.0, 18.0), (260.0, 122.0, 18.0), (146.0, 94.0, 20.0), (254.0, 94.0, 20.0), (172.0, 76.0, 21.0), (228.0, 76.0, 21.0), (200.0, 70.0, 22.0)]) {
      c.ball(Offset(x, y), r, s, schatten: d);
    }
    for (final q in const [-1.0, 1.0]) {
      c.oval(Rect.fromCenter(center: Offset(200 + q * 28, 146), width: 24, height: 15), d);
      c.strich(Offset(200 + q * 14, 128), Offset(200 + q * 42, ausgang == true ? 122 : 130), 7, d);
    }
    c.form(Path()..addPolygon(const [Offset(200, 140), Offset(214, 182), Offset(188, 182)], true), s, schatten: d);
    c.zug(Path()
      ..moveTo(178, 202)
      ..quadraticBezierTo(200, ausgang == true ? 218 : 196, 222, 202), 6, d);
    for (final (i, f) in flecken.indexed) {
      if (!weg.contains(i)) c.kreis(f, 21, const Color(0xB38C8078));
    }
    for (final (i, f) in flecken.indexed) {
      if (!weg.contains(i) && i % 3 == 0) c.kreis(f - const Offset(4, 5), 9, const Color(0x55CFC4B8));
    }
    if (ausgang == false) {
      final u = (danach * 1.4) % 1;
      for (var i = 0; i < 7; i++) {
        c.kreis(Offset(200 + math.cos(i * 0.9) * 120 * u, 160 + math.sin(i * 0.9) * 90 * u), 18 * (1 - u * 0.4), const Color(0x778C8078));
      }
    }
    // Der Staubwedel.
    c.um(ort, 0.5 + math.sin(t * 16) * 0.05, () {
      for (var i = 0; i < 9; i++) {
        final w = i * 2 * math.pi / 9;
        c.ball(Offset(math.cos(w) * 21, math.sin(w) * 21), 15, i.isEven ? const Color(0xFFF0A3A6) : const Color(0xFFE88B92));
      }
      c.ball(Offset.zero, 20, const Color(0xFFF7BDBE));
      c.block(const Rect.fromLTRB(-5, 22, 5, 74), Bunt.holzDunkel, rund: 5);
      handschuh(c, const Offset(4, 100), Haltung.faust, gross: 0.85);
    });
    if (ausgang == true) {
      for (var i = 0; i < 3; i++) {
        c.funkel(Offset(120 + i * 84, 90 + (i % 2) * 60), 24 * hoppla(danach * 2 - i * 0.15));
      }
    }
  }
}

/// Hinter dem beschlagenen Spiegel wartet jemand.
class Spiegel extends Reiben {
  Spiegel(super.los) : wer = gaeste[los.z.nextInt(gaeste.length)];
  final Gast wer;
  @override
  Rect get feld => const Rect.fromLTRB(96, 66, 304, 336);
  @override
  bool drin(Offset p) => (Offset((p.dx - 200) / 104, (p.dy - 200) / 136)).distance < 0.96;
  @override
  double get radius => je(52, 46, 40);
  static final _glas = Path()..addOval(const Rect.fromLTRB(92, 62, 308, 338));

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.kueche, horizont: 372);
    c.form(Path()..addOval(const Rect.fromLTRB(72, 42, 328, 358)), Bunt.gold, schatten: Bunt.goldDunkel);
    for (var i = 0; i < 16; i++) {
      final w = i * math.pi / 8;
      c.ball(Offset(200 + math.cos(w) * 126, 200 + math.sin(w) * 156), 10, Bunt.goldHell, schatten: Bunt.goldDunkel);
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    c.save();
    c.clipPath(_glas);
    c.kasten(const Rect.fromLTRB(80, 50, 320, 350), const Color(0xFF6FA3B5));
    gast(c, wer, const Offset(200, 190), gross: 1.15, miene: ausgang == null ? Miene.streng : (ausgang! ? Miene.froh : Miene.streng), takt: t);
    for (final (i, f) in flecken.indexed) {
      if (!weg.contains(i)) c.kreis(f, 26, const Color(0xDDE4EEF0));
    }
    c.um(const Offset(150, 150), 0.6, () => c.kasten(const Rect.fromLTRB(-8, -120, 8, 120), const Color(0x33FFFFFF), 8));
    c.restore();
    handschuh(c, ort + const Offset(4, 56), Haltung.offen, gross: 0.95, dreh: math.sin(ort.dx * 0.03) * 0.2);
    c.block(Rect.fromCenter(center: ort + const Offset(0, 6), width: 72, height: 54), const Color(0xFFE8685E), rund: 14);
    c.strich(ort + const Offset(-26, 16), ort + const Offset(26, 16), 4, Bunt.weiss);
    if (ausgang == true) {
      c.funkel(const Offset(132, 110), 28 * hoppla(danach * 2));
      c.funkel(const Offset(276, 262), 20 * hoppla(danach * 2 - 0.2));
    }
  }
}

/// Der Teppich muss liegen, bevor der erste Schuh kommt.
class Teppich extends Aufgabe {
  Teppich(super.los);
  double weit = 0, dreht = 0;
  int _seite = 0;
  double get gastX => 470 - weich(t / (dauer - 0.5)) * 300;

  @override
  Griff get griff => Griff.wischen;
  @override
  double get dauer => je(4.4, 4.2, 4);

  void _roll(double um) {
    if (!offen) return;
    weit = math.min(1, weit + um);
    dreht += um * 14;
    if (weit >= 1) {
      klang('teppich');
      gut();
    }
  }

  @override
  void zug(Offset wo, Offset weg) {
    if (weg.dx > 0) _roll(weg.dx / je(560, 760, 960));
  }

  @override
  void druck(Offset? wo) {
    if (wo == null) _roll(je(0.12, 0.09, 0.075));
  }

  @override
  void wisch(Seite s) {
    if (s.x == 0 || (s.x == _seite && s == Seite.links)) return;
    _seite = s.x.toInt();
    _roll(je(0.12, 0.09, 0.075));
    if (offen) klang('hand_streichen', 0.5);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) => zimmer(c, ganz, Zimmer.halle, horizont: 270);

  @override
  void male(Canvas c, Rect ganz) {
    final x = 60 + weit * 330, r = 44 - weit * 26, dick = 344.0;
    c.form(Path()..addPolygon([Offset(ganz.left - 10, 320), Offset(x, 320), Offset(x, 370), Offset(ganz.left - 10, 370)], true), Bunt.rot, licht: const Offset(0, -6));
    c.kasten(Rect.fromLTRB(ganz.left, 326, x, 331), Bunt.gold);
    c.kasten(Rect.fromLTRB(ganz.left, 356, x, 361), Bunt.gold);
    // Der Gast tritt auf, ein Bein nach dem anderen.
    final gx = gastX, s = schwing(t, 1.6);
    c.boden(Offset(gx + 30, 360), 120);
    for (final q in const [-1.0, 1.0]) {
      c.um(Offset(gx + 30 + q * 12, 262), s * q * 0.24, () {
        c.block(const Rect.fromLTRB(-13, 0, 13, 84), const Color(0xFF39405E), rund: 8);
        c.block(const Rect.fromLTRB(-30, 78, 13, 96), Bunt.tinte, rund: 9);
      });
    }
    gast(c, gaeste[1], Offset(gx + 30, 118 - s.abs() * 4), gross: 0.8, miene: ausgang == false ? Miene.schreck : (ausgang == true ? Miene.froh : Miene.streng), blick: -1, takt: t, koerper: 70);
    if (weit < 1) {
      c.boden(Offset(x, 368), r * 2.4);
      c.ball(Offset(x, dick - r + 20), r, dunkler(Bunt.rot, 0.12));
      final p = Path();
      for (var i = 0; i < 40; i++) {
        final w = dreht + i * 0.42, q = r * (1 - i / 44);
        final o = Offset(x + math.cos(w) * q, dick - r + 20 + math.sin(w) * q);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      c.zug(p, 3, dunkler(Bunt.rot, 0.45));
      handschuh(c, Offset(x - r - 34, 330 - r * 0.6), Haltung.offen, dreh: 1.2 + math.sin(dreht) * 0.1, gross: 0.85);
    } else {
      for (var i = 0; i < 4; i++) {
        c.strich(Offset(x, 324 + i * 14), Offset(x + 12, 324 + i * 14), 4, Bunt.gold);
      }
      c.funkel(Offset(200, 300), 26 * hoppla(danach * 2));
    }
  }
}

/// Alle Kerzen löschen, mit dem Hütchen und ohne zu pusten.
class Kerzen extends Aufgabe with Wahl {
  Kerzen(super.los) {
    zieht = [for (var i = 0; i < orte.length; i++) z.nextDouble()];
  }
  late final List<double> zieht;
  final aus = <int, double>{};
  bool tasten = false;

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => je(4.4, 4.6, 4.8);
  @override
  late final List<Offset> orte = switch (schwer) {
    0 => const [Offset(80, 214), Offset(160, 178), Offset(240, 178), Offset(320, 214)],
    1 => const [Offset(56, 236), Offset(114, 194), Offset(172, 166), Offset(228, 166), Offset(286, 194), Offset(344, 236)],
    _ => const [Offset(56, 246), Offset(114, 210), Offset(172, 186), Offset(228, 186), Offset(286, 210), Offset(344, 246), Offset(142, 100), Offset(258, 100)],
  };
  @override
  double get weite => 52;

  @override
  void waehle(int i) {
    if (aus.containsKey(i)) return;
    aus[i] = t;
    klang('eigen_deckel', 0.6);
    if (aus.length == orte.length) gut();
  }

  @override
  void tick(double dt, Hand h) => tasten = h.tasten;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.schlaf, horizont: 360);
    // Der Leuchter.
    c.block(const Rect.fromLTRB(188, 250, 212, 400), Bunt.gold, rund: 8, schatten: Bunt.goldDunkel);
    c.block(const Rect.fromLTRB(130, 386, 270, 408), Bunt.gold, rund: 10, schatten: Bunt.goldDunkel);
    for (final o in orte) {
      c.zug(Path()
        ..moveTo(200, 330)
        ..cubicTo(200 + (o.dx - 200) * 0.4, 372 - (o.dx - 200).abs() * 0.1, o.dx, 350, o.dx, o.dy + 62), 11, Bunt.goldDunkel);
      c.zug(Path()
        ..moveTo(198, 328)
        ..cubicTo(198 + (o.dx - 200) * 0.4, 370 - (o.dx - 200).abs() * 0.1, o.dx - 2, 348, o.dx - 2, o.dy + 60), 7, Bunt.gold);
      c.block(Rect.fromLTRB(o.dx - 22, o.dy + 54, o.dx + 22, o.dy + 66), Bunt.gold, rund: 6, schatten: Bunt.goldDunkel);
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    for (final (i, o) in orte.indexed) {
      c.block(Rect.fromLTRB(o.dx - 11, o.dy, o.dx + 11, o.dy + 56), const Color(0xFFFFF2D6), rund: 4, schatten: const Color(0xFFE2C79E));
      c.strich(o, o - const Offset(0, 9), 3, Bunt.tinte);
      final seit = aus[i];
      if (seit == null) {
        final f = 1 + schwing(t + zieht[i], 3) * 0.1, neig = schwing(t * 0.6 + zieht[i], 1.4) * 5;
        c.schein(o - const Offset(0, 24), 52, const Color(0x66FFD27A));
        Path flamme(double g) => Path()
          ..moveTo(o.dx - 10 * g, o.dy - 14)
          ..cubicTo(o.dx - 13 * g, o.dy - 30 * f, o.dx + neig - 3, o.dy - 38 * f, o.dx + neig, o.dy - 14 - 38 * g * f)
          ..cubicTo(o.dx + neig + 3, o.dy - 38 * f, o.dx + 13 * g, o.dy - 30 * f, o.dx + 10 * g, o.dy - 14)
          ..quadraticBezierTo(o.dx, o.dy - 4, o.dx - 10 * g, o.dy - 14)
          ..close();
        c.flaeche(flamme(1), const Color(0xFFF28A2E));
        c.flaeche(flamme(0.6), const Color(0xFFFFE08A));
      } else {
        final u = t - seit;
        if (u < 1.4) {
          c.zug(Path()
            ..moveTo(o.dx, o.dy - 14)
            ..cubicTo(o.dx + 10, o.dy - 26 - u * 20, o.dx - 12, o.dy - 40 - u * 26, o.dx + 4, o.dy - 54 - u * 40), 5, Color.fromRGBO(220, 220, 235, 0.6 * (1 - u / 1.4)));
        }
      }
      if (tasten && offen && i == marke) wahlrahmenRund(c, o - const Offset(0, 24), 36, t);
    }
    // Das Hütchen am langen Stiel.
    final letzte = aus.isEmpty ? null : aus.entries.last, u = letzte == null ? 1.0 : math.min(1.0, (t - letzte.value) * 5), o = letzte == null ? const Offset(200, 60) : orte[letzte.key] - Offset(0, 20 + u * 34);
    c.strich(o + const Offset(6, -6), o + const Offset(96, 130), 6, Bunt.goldDunkel);
    c.form(Path()..addPolygon([o + const Offset(-17, 12), o + const Offset(17, 12), o + const Offset(3, -26), o + const Offset(-3, -26)], true), Bunt.gold, schatten: Bunt.goldDunkel);
    handschuh(c, o + const Offset(106, 164), Haltung.faust, dreh: -0.4, gross: 0.8);
    if (ausgang == true) c.kasten(ganz, Color.fromRGBO(14, 10, 44, 0.38 * weich(danach * 3)));
  }
}

void wahlrahmenRund(Canvas c, Offset m, double r, double t) => c.drawCircle(m, r + schwing(t, 1.4) * 2, stift(Bunt.goldHell, 5));

/// Löwe nach links, Gans nach rechts.
class Post extends Aufgabe {
  Post(super.los) {
    briefe = [for (var i = 0; i < je(3, 5, 7); i++) z.nextBool()];
    if (briefe.every((b) => b == briefe.first)) briefe[1] = !briefe[1];
  }

  /// Wahr: Löwe, gehört nach links.
  late final List<bool> briefe;
  final flug = <({bool links, double seit})>[];
  double wo = 0;

  @override
  Griff get griff => Griff.wischen;
  @override
  double get dauer => je(4.6, 5, 5.2);

  void _wirf(bool links) {
    if (!offen || flug.length >= briefe.length) return;
    final echt = briefe[flug.length];
    flug.add((links: links, seit: t));
    klang('zettel', 0.7);
    if (links != echt) {
      schlecht();
    } else if (flug.length == briefe.length) {
      gut();
    }
  }

  bool _gezogen = false;

  @override
  void druck(Offset? wo) => _gezogen = false;

  @override
  void zug(Offset wo, Offset weg) {
    this.wo += weg.dx;
    if (_gezogen || this.wo.abs() < 44) return;
    _gezogen = true;
    _wirf(this.wo < 0);
    this.wo = 0;
  }

  @override
  void los() {
    wo = 0;
    _gezogen = false;
  }

  @override
  void wisch(Seite s) {
    if (s.x != 0) _wirf(s == Seite.links);
  }

  /// Wer tippt statt zu wischen, tippt auf das Fach.
  void tippe(Offset p) => _wirf(p.dx < 200);

  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, Bunt.holz);
    for (var y = (ganz.top / 64).floor() * 64.0; y < ganz.bottom; y += 64) {
      c.kasten(Rect.fromLTRB(ganz.left, y, ganz.right, y + 3), Bunt.holzDunkel);
    }
    for (final links in const [true, false]) {
      final m = links ? 62.0 : 338.0;
      c.block(Rect.fromLTRB(m - 58, 96, m + 58, 330), Bunt.holzHell, rund: 10, schatten: Bunt.holzDunkel);
      c.kasten(Rect.fromLTRB(m - 46, 150, m + 46, 318), const Color(0xFF3A2130), 6);
      _wappen(c, Offset(m, 122), links, 0.86);
      c.form(Path()..addPolygon([Offset(m + (links ? 12 : -12), 344), Offset(m + (links ? 12 : -12), 380), Offset(m + (links ? -22 : 22), 362)], true), Bunt.gold);
    }
  }

  void _wappen(Canvas c, Offset m, bool loewe, double g) => c.um(m, 0, gross: g, () {
    c.ball(Offset.zero, 26, loewe ? Bunt.rot : Bunt.blau);
    if (loewe) {
      for (var i = 0; i < 9; i++) {
        final w = i * 2 * math.pi / 9;
        c.kreis(Offset(math.cos(w) * 13, math.sin(w) * 13), 6, Bunt.goldDunkel);
      }
      c.kreis(Offset.zero, 12, Bunt.gold);
      c.kreis(const Offset(-4, -2), 1.8, Bunt.tinte);
      c.kreis(const Offset(4, -2), 1.8, Bunt.tinte);
      c.flaeche(Path()..addPolygon(const [Offset(-3, 2), Offset(3, 2), Offset(0, 6)], true), Bunt.tinte);
    } else {
      c.oval(const Rect.fromLTRB(-15, 0, 9, 16), Bunt.weiss);
      c.strich(const Offset(4, 8), const Offset(7, -10), 7, Bunt.weiss);
      c.kreis(const Offset(7, -12), 6, Bunt.weiss);
      c.flaeche(Path()..addPolygon(const [Offset(12, -15), Offset(22, -11), Offset(12, -8)], true), Bunt.gold);
      c.kreis(const Offset(8, -13), 1.6, Bunt.tinte);
    }
  });

  void _brief(Canvas c, bool loewe, Offset m, double dreh, double g) => c.um(m, dreh, gross: g, () {
    c.boden(const Offset(4, 62), 150, 0.2, 0.2);
    c.block(const Rect.fromLTRB(-78, -54, 78, 54), const Color(0xFFFFF4DC), rund: 5, schatten: const Color(0xFFDCC8A4));
    c.zug(Path()
      ..moveTo(-76, -52)
      ..lineTo(0, 10)
      ..lineTo(76, -52), 3, const Color(0xFFDCC8A4));
    _wappen(c, const Offset(0, 8), loewe, 1.05);
  });

  @override
  void male(Canvas c, Rect ganz) {
    for (final (i, f) in flug.indexed) {
      final u = math.min(1.0, (t - f.seit) * 4.4);
      if (i < flug.length - 3 && u >= 1) continue;
      _brief(c, briefe[i], Offset(misch(200, f.links ? 62 : 338, u), misch(210, 236 + (i % 3) * 10, u) - math.sin(u * math.pi) * 40), (f.links ? -1 : 1) * u * 0.3 + i * 0.05, misch(1, 0.52, u));
    }
    for (var i = math.min(briefe.length, flug.length + 3) - 1; i >= flug.length; i--) {
      final n = i - flug.length;
      if (offen) _brief(c, briefe[i], Offset(200 + (n == 0 ? wo * 0.5 : 0) + n * 3, 210 + n * 5), n * 0.05 + (n == 0 ? wo * 0.002 : 0), 1 - n * 0.03);
    }
    if (offen) handschuh(c, Offset(212 + wo * 0.5, 330), Haltung.zange, gross: 0.95);
    if (ausgang == false) {
      c.strich(const Offset(160, 170), const Offset(240, 250), 12, Bunt.rot);
      c.strich(const Offset(240, 170), const Offset(160, 250), 12, Bunt.rot);
    }
    if (ausgang == true) c.funkel(const Offset(200, 200), 40 * hoppla(danach * 2));
  }
}

/// Eine Serviette falten: vier Handgriffe, dann ist es ein Schwan.
class Serviette extends Aufgabe {
  Serviette(super.los) {
    while (folge.length < je(3, 4, 6)) {
      final s = eins(Seite.values);
      if (folge.isEmpty || folge.last != s) folge.add(s);
    }
  }
  final folge = <Seite>[];
  int bisher = 0;
  double seitZug = 9;

  @override
  Griff get griff => Griff.wischen;
  @override
  double get dauer => je(4.4, 4.6, 5);

  @override
  void wisch(Seite s) {
    if (!offen) return;
    if (s != folge[bisher]) return schlecht();
    klang('regung_seide', 0.7);
    seitZug = 0;
    if (++bisher == folge.length) gut();
  }

  Offset _zug = Offset.zero;
  bool _fertig = false;
  @override
  void druck(Offset? wo) {
    _zug = Offset.zero;
    _fertig = false;
  }

  @override
  void zug(Offset wo, Offset weg) {
    _zug += weg;
    if (_fertig || _zug.distance < 42) return;
    _fertig = true;
    wisch(_zug.dx.abs() > _zug.dy.abs() ? (_zug.dx > 0 ? Seite.rechts : Seite.links) : (_zug.dy > 0 ? Seite.runter : Seite.hoch));
  }

  @override
  void tick(double dt, Hand h) => seitZug += dt;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, const Color(0xFF2F6F68));
    for (var y = (ganz.top / 50).floor() * 50.0; y < ganz.bottom; y += 50) {
      for (var x = (ganz.left / 50).floor() * 50.0; x < ganz.right; x += 50) {
        if (((x + y) / 50).round().isEven) c.kasten(Rect.fromLTWH(x, y, 50, 50), const Color(0xFF357A72));
      }
    }
    c.boden(const Offset(206, 244), 290, 0.92, 0.2);
    c.kreis(const Offset(200, 232), 140, Bunt.porzellanDunkel);
    c.kreis(const Offset(197, 229), 138, Bunt.porzellan);
    c.drawCircle(const Offset(200, 232), 122, stift(Bunt.gold, 5));
  }

  @override
  void male(Canvas c, Rect ganz) {
    final fertig = ausgang == true ? hoppla(danach * 2.4) : 0.0, u = weich(seitZug * 6);
    if (fertig > 0) {
      // Der Schwan.
      c.um(const Offset(200, 252), 0, gross: fertig, () {
        c.form(Path()..addPolygon(const [Offset(-74, 6), Offset(74, -44), Offset(60, 30), Offset(-30, 44)], true), Bunt.weiss, schatten: Bunt.porzellanDunkel);
        c.form(Path()..addPolygon(const [Offset(-20, 10), Offset(84, -84), Offset(66, 10)], true), Bunt.weiss, schatten: Bunt.porzellanDunkel);
        c.zug(Path()
          ..moveTo(-52, 14)
          ..cubicTo(-96, -30, -20, -60, -52, -100), 22, Bunt.porzellanDunkel);
        c.zug(Path()
          ..moveTo(-55, 11)
          ..cubicTo(-99, -33, -23, -63, -55, -103), 20, Bunt.weiss);
        c.form(Path()..addPolygon(const [Offset(-60, -112), Offset(-90, -92), Offset(-52, -92)], true), Bunt.gold);
        c.kreis(const Offset(-50, -106), 3.4, Bunt.tinte);
      });
      c.funkel(const Offset(290, 140), 26 * hoppla(danach * 2 - 0.3));
    } else {
      // Mit jedem Griff ein Stück kleiner und spitzer.
      final n = bisher / folge.length, b = misch(104, 60, n), h = misch(104, 74, n), letzte = bisher > 0 ? folge[bisher - 1].weg : Offset.zero;
      c.um(const Offset(200, 232), 0.785 * (1 - n) + (ausgang == false ? danach * 2 : 0), () {
        c.block(Rect.fromLTRB(-b, -h, b, h), Bunt.weiss, rund: 4, schatten: Bunt.porzellanDunkel);
        for (var i = 1; i <= bisher; i++) {
          c.strich(Offset(-b, -h + i * h * 1.7 / folge.length), Offset(b, -h + i * h * 1.7 / folge.length), 2.4, Bunt.porzellanDunkel);
        }
        c.drawRect(Rect.fromLTRB(-b + 10, -h + 10, b - 10, h - 10), stift(Bunt.blau.withValues(alpha: 0.6), 3));
      });
      if (u < 1 && bisher > 0) {
        c.um(const Offset(200, 232) + letzte * (u * 70), 0, () => c.form(Path()..addPolygon([Offset(-46 * (1 - u), -46), Offset(46, 0), Offset(-46 * (1 - u), 46)], true), Bunt.weiss, schatten: Bunt.porzellanDunkel));
      }
    }
    // Die Pfeile, der nächste groß.
    final l = folge.length;
    for (final (i, s) in folge.indexed) {
      final dran = i == bisher && offen, m = Offset(200 + (i - (l - 1) / 2) * 58, 44), f = i < bisher ? Bunt.gruen : (dran ? Bunt.gold : const Color(0xFFCFE0DC));
      c.um(m, s.weg.direction, gross: dran ? 1.2 + schwing(t, 1.6) * 0.06 : 0.85, () {
        c.kreis(Offset.zero, 24, const Color(0xFF1D4843));
        c.flaeche(Path()..addPolygon(const [Offset(-14, -6), Offset(2, -6), Offset(2, -15), Offset(17, 0), Offset(2, 15), Offset(2, 6), Offset(-14, 6)], true), f);
      });
    }
    if (offen) {
      final s = folge[bisher].weg, w = (t * 1.3) % 1;
      handschuh(c, const Offset(214, 330) + s * (w * 46 - 23), Haltung.zeig, gross: 0.95);
    }
  }
}

/// Dreimal kräftig an der Schnur, dann ist es Tag.
class Vorhang extends Aufgabe {
  Vorhang(super.los) : soll = los.schwer + 3;
  final int soll;
  int zuege = 0;
  double offenWeit = 0, zieh = 0, _weg = 0;
  bool _unten = false;

  @override
  Griff get griff => Griff.wischen;
  @override
  double get dauer => je(4, 4, 4.2);

  void _reiss() {
    if (!offen) return;
    zieh = 1;
    klang('vorhang', 0.7);
    if (++zuege == soll) gut();
  }

  @override
  void druck(Offset? wo) {
    _weg = 0;
    _unten = false;
  }

  @override
  void zug(Offset wo, Offset weg) {
    if (weg.dy < -1) druck(wo);
    _weg += weg.dy;
    if (!_unten && _weg > 56) {
      _unten = true;
      _reiss();
    }
  }

  @override
  void wisch(Seite s) {
    if (s == Seite.runter) _reiss();
  }

  @override
  void tick(double dt, Hand h) {
    zieh = math.max(0, zieh - dt * 4);
    offenWeit += (zuege / soll - offenWeit) * math.min(1, dt * 10);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.schlaf, horizont: 330);
  }

  @override
  void male(Canvas c, Rect ganz) {
    const f = Rect.fromLTRB(56, 40, 300, 250);
    c.verlauf(f, [Color.lerp(const Color(0xFF26305A), const Color(0xFF8FD0EE), offenWeit)!, Color.lerp(const Color(0xFF3E4A7C), const Color(0xFFFFF0C2), offenWeit)!]);
    c.kreis(const Offset(180, 150), 40, Color.lerp(const Color(0xFF3E4A7C), const Color(0xFFFFD45E), offenWeit)!);
    c.strich(const Offset(178, 40), const Offset(178, 250), 7, Bunt.weiss);
    c.strich(const Offset(56, 140), const Offset(300, 140), 7, Bunt.weiss);
    c.drawRect(f, stift(Bunt.weiss, 12, rund: false));
    for (final q in const [true, false]) {
      final b = misch(134, 34, offenWeit), l = q ? 44.0 : 312 - b;
      final p = Path()..moveTo(l, 24);
      p.lineTo(l + b, 24);
      p.quadraticBezierTo(l + b * (q ? 0.86 : 1.04), 150, l + b, 268);
      p.lineTo(l, 268);
      c.form(p..close(), const Color(0xFFB03A6A), schatten: const Color(0xFF7C2650));
      for (var i = 1; i < 5; i++) {
        c.strich(Offset(l + b * i / 5, 30), Offset(l + b * i / 5, 262), 3, const Color(0xFF93305A));
      }
    }
    c.block(const Rect.fromLTRB(30, 14, 326, 30), Bunt.gold, rund: 8, schatten: Bunt.goldDunkel);
    // Das Bett und ein Morgenmuffel.
    c.block(const Rect.fromLTRB(-20, 290, 40, 420), Bunt.holzDunkel, rund: 12);
    c.block(const Rect.fromLTRB(16, 318, 150, 372), Bunt.weiss, rund: 20, schatten: Bunt.porzellanDunkel);
    final wach = ausgang == true ? hoppla(danach * 2) : 0.0;
    c.um(Offset(misch(86, 96, wach), misch(322, 262, wach)), misch(-1.1, 0, wach), () => gast(c, gaeste[7], Offset.zero, gross: 0.62, miene: wach > 0 ? Miene.schreck : Miene.schlaf, koerper: 40));
    c.block(const Rect.fromLTRB(70, 346, 420, 440), const Color(0xFF6C86C9), rund: 26);
    for (var i = 0; i < 4; i++) {
      c.strich(Offset(130 + i * 66, 352), Offset(120 + i * 66, 420), 4, const Color(0xFF5B74B4));
    }
    if (wach == 0) schrift(c, 'Z', Offset(150 + schwing(t, 0.4) * 6, 268 - (t * 22) % 40), 26, Bunt.weiss, plakat: true);
    // Die Schnur.
    final y = 176 + zieh * 80;
    c.strich(const Offset(350, 20), Offset(350, y), 5, Bunt.goldDunkel);
    c.ball(Offset(350, y + 8), 13, Bunt.gold, schatten: Bunt.goldDunkel);
    for (var i = -2; i <= 2; i++) {
      c.strich(Offset(350 + i * 4, y + 18), Offset(350 + i * 6, y + 42), 4, Bunt.gold);
    }
    handschuh(c, Offset(352, y + 44), Haltung.faust, gross: 0.9);
    if (ausgang == true) c.funkel(const Offset(240, 90), 28 * hoppla(danach * 2));
  }
}
