import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'klaenge.dart';
import 'pinsel.dart';

/// Der Rahmen um das, was gerade gewählt ist: nur für Tasten und Controller.
void wahlrahmen(Canvas c, Rect r, double t) => c.drawRRect(RRect.fromRectAndRadius(r.inflate(6 + schwing(t, 1.4) * 2), const Radius.circular(16)), stift(Bunt.goldHell, 5));

/// Unter einer von drei Hauben steht der Pudding. Augen auf.
class Hauben extends Aufgabe with Wahl {
  Hauben(super.los) {
    wo = z.nextInt(3);
    platz = [0, 1, 2];
    var vorher = (-1, -1);
    for (var i = 0; i < je(2, 3, 5); i++) {
      late (int, int) p;
      do {
        final a = z.nextInt(3), b = (a + 1 + z.nextInt(2)) % 3;
        p = (math.min(a, b), math.max(a, b));
      } while (p == vorher);
      tausch.add(vorher = p);
    }
  }
  late final int wo;
  late List<int> platz;
  final tausch = <(int, int)>[];
  int getauscht = 0;
  static const plaetze = [Offset(76, 300), Offset(200, 300), Offset(324, 300)];
  double get takt => je(0.62, 0.48, 0.34);
  static const zeigt = 1.0;
  bool tasten = false;

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => zeigt + tausch.length * takt + 2.6;
  @override
  List<Offset> get orte => plaetze;
  @override
  double get weite => 80;
  @override
  bool get darf => t > zeigt + tausch.length * takt;

  @override
  void waehle(int i) {
    gewaehlt = platz.indexOf(i);
    klang('hand_topfdeckel');
    gewaehlt == wo ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) {
    tasten = h.tasten;
    final soll = ((t - zeigt) / takt).floor().clamp(0, tausch.length);
    while (getauscht < soll) {
      final (a, b) = tausch[getauscht++];
      final i = platz.indexOf(a), j = platz.indexOf(b);
      platz[i] = b;
      platz[j] = a;
      klang('regung_geschirr', 0.35);
    }
  }

  /// Wo Haube [i] gerade ist, auch mitten im Tausch.
  Offset ort(int i) {
    final u = (t - zeigt) / takt - getauscht;
    if (getauscht >= tausch.length || u < 0) return plaetze[platz[i]];
    final (a, b) = tausch[getauscht];
    final p = platz[i];
    if (p != a && p != b) return plaetze[p];
    final v = plaetze[p], n = plaetze[p == a ? b : a], w = weich(u);
    return Offset.lerp(v, n, w)! + Offset(0, math.sin(w * math.pi) * (p == a ? 34 : -34));
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.salon, horizont: 220);
    tisch(c, ganz, 262);
  }

  void _pudding(Canvas c, Offset m) => c.um(m, 0, () {
    c.block(const Rect.fromLTRB(-40, -6, 40, 3), Bunt.porzellan, rund: 5, schatten: Bunt.porzellanDunkel);
    c.form(
      Path()
        ..moveTo(-28, -6)
        ..cubicTo(-26, -34, -20, -52, -14, -54)
        ..lineTo(14, -54)
        ..cubicTo(20, -52, 26, -34, 28, -6)
        ..close(),
      const Color(0xFFF6C65B),
    );
    c.form(
      Path()
        ..moveTo(-16, -56)
        ..lineTo(16, -56)
        ..cubicTo(22, -38, 12, -34, 8, -42)
        ..cubicTo(4, -30, -6, -32, -8, -42)
        ..cubicTo(-14, -34, -22, -40, -16, -56)
        ..close(),
      const Color(0xFF8A3F1E),
    );
  });

  @override
  void male(Canvas c, Rect ganz) {
    final reihe = [0, 1, 2]..sort((a, b) => ort(a).dy.compareTo(ort(b).dy));
    for (final i in reihe) {
      final o = ort(i), auf = i == wo && t < zeigt ? math.sin(math.min(1, t / zeigt) * math.pi) : (!offen && (i == gewaehlt || i == wo) ? weich(danach * 5) : 0.0);
      c.boden(o + const Offset(0, 4), 126);
      if (i == wo) _pudding(c, o);
      if (i == gewaehlt && i != wo && !offen) {
        c.block(Rect.fromCenter(center: o, width: 80, height: 9), Bunt.porzellan, rund: 5, schatten: Bunt.porzellanDunkel);
        c.ball(o - const Offset(0, 9), 7, Bunt.gruen);
      }
      haube(c, o - Offset(0, auf * 74), 116, dreh: auf * 0.16);
    }
    if (darf && offen) {
      if (tasten) {
        wahlrahmen(c, Rect.fromCenter(center: orte[marke] - const Offset(0, 30), width: 124, height: 92), t);
      }
      for (final o in orte) {
        c.form(Path()..addPolygon([o + Offset(-11, -108 + schwing(t, 1.6) * 5), o + Offset(11, -108 + schwing(t, 1.6) * 5), o + Offset(0, -90 + schwing(t, 1.6) * 5)], true), Bunt.gold);
      }
    }
    if (ausgang == true) c.funkel(ort(wo) + const Offset(44, -120), 24 * hoppla(danach * 2));
  }
}

/// Das Klingelbrett: Welche hat geklingelt?
class Klingeln extends Aufgabe with Wahl {
  Klingeln(super.los) {
    final n = je(1, 2, 3);
    while (folge.length < n) {
      final k = z.nextInt(6);
      if (folge.isEmpty || folge.last != k) folge.add(k);
    }
  }
  final folge = <int>[];
  int bisher = 0;
  bool tasten = false;
  double get takt => je(0.9, 0.7, 0.56);

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => 0.5 + folge.length * takt + folge.length * 0.9 + 1.4;
  @override
  bool get darf => t > 0.45 + folge.length * takt;
  @override
  final List<Offset> orte = [for (var i = 0; i < 6; i++) Offset(80 + (i % 3) * 120, 130 + (i ~/ 3) * 146)];
  @override
  double get weite => 74;
  final gedrueckt = <int, double>{};

  @override
  void waehle(int i) {
    gedrueckt[i] = t;
    klang(zimmerklingel(i), 0.7);
    if (folge[bisher] != i) return schlecht();
    if (++bisher == folge.length) gut();
  }

  int? _laeutet() {
    final u = (t - 0.35) / takt;
    if (u < 0 || u >= folge.length || u % 1 > 0.82) return null;
    return folge[u.floor()];
  }

  int? _zuletzt;

  @override
  void tick(double dt, Hand h) {
    tasten = h.tasten;
    final l = _laeutet();
    if (l != null && l != _zuletzt) klang(zimmerklingel(l), 0.7);
    _zuletzt = l;
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.keller, horizont: 372);
    c.block(const Rect.fromLTRB(14, 38, 386, 356), Bunt.holz, rund: 8);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(24, 48, 376, 346), const Radius.circular(5)), stift(Bunt.holzHell, 3));
  }

  /// Kleine Bilder unter den Klingeln, damit man sich die Zimmer merken kann.
  void _bild(Canvas c, int i, Offset m) => c.um(m, 0, gross: 0.9, () {
    switch (i) {
      case 0:
        tasse(c, const Offset(-3, 14), 0.8, rand: Bunt.rot);
      case 1:
        c.block(const Rect.fromLTRB(-22, -4, 22, 12), Bunt.weiss, rund: 3);
        c.block(const Rect.fromLTRB(-24, -16, -19, 16), Bunt.holzDunkel, rund: 2);
        c.block(const Rect.fromLTRB(-6, 0, 22, 12), Bunt.blau, rund: 3);
      case 2:
        for (final (k, f) in const [Bunt.rot, Bunt.gold, Bunt.gruen, Bunt.blau].indexed) {
          c.block(Rect.fromLTRB(-20 + k * 10.0, -14, -11 + k * 10.0, 14), f, rund: 1, licht: const Offset(-2, -2));
        }
      case 3:
        c.block(const Rect.fromLTRB(-20, -2, 20, 14), Bunt.silberDunkel, rund: 4);
        c.block(const Rect.fromLTRB(-26, -6, 26, 0), Bunt.silber, rund: 3);
      case 4:
        for (var k = 0; k < 5; k++) {
          c.kreis(Offset(math.cos(k * 1.257) * 9, math.sin(k * 1.257) * 9), 7, Bunt.rosa);
        }
        c.kreis(Offset.zero, 6, Bunt.gold);
      case _:
        c.ball(const Offset(0, 2), 14, Bunt.gold);
        c.drawCircle(const Offset(0, 2), 9, stift(Bunt.tinte, 1.5));
        c.strich(const Offset(0, 2), const Offset(0, -5), 2, Bunt.tinte);
        c.strich(const Offset(0, 2), const Offset(5, 4), 2, Bunt.tinte);
    }
  });

  @override
  void male(Canvas c, Rect ganz) {
    final l = _laeutet();
    for (final (i, o) in orte.indexed) {
      final d = t - (gedrueckt[i] ?? -9), an = i == l || d < 0.35;
      if (an) c.schein(o - const Offset(0, 24), 74, const Color(0x99FFE9A8));
      c.zug(Path()
        ..moveTo(o.dx - 26, o.dy - 58)
        ..cubicTo(o.dx - 30, o.dy - 76, o.dx + 6, o.dy - 78, o.dx, o.dy - 52), 5, Bunt.silberDunkel);
      c.um(o - const Offset(0, 54), an ? schwing(t, 7) * 0.42 : 0, () {
        c.ball(const Offset(0, 48), 7, Bunt.goldDunkel);
        c.form(
          Path()
            ..moveTo(-7, 0)
            ..lineTo(7, 0)
            ..cubicTo(20, 10, 18, 32, 28, 44)
            ..lineTo(-28, 44)
            ..cubicTo(-18, 32, -20, 10, -7, 0)
            ..close(),
          Bunt.gold,
          schatten: Bunt.goldDunkel,
        );
      });
      c.block(Rect.fromCenter(center: o + const Offset(0, 28), width: 78, height: 42), Bunt.weiss, rund: 5, schatten: Bunt.porzellanDunkel, licht: const Offset(-3, -3));
      _bild(c, i, o + const Offset(0, 28));
      if (tasten && darf && offen && i == marke) wahlrahmen(c, Rect.fromCenter(center: o - const Offset(0, 6), width: 86, height: 116), t);
    }
    if (ausgang == false) {
      final r = orte[folge[math.min(bisher, folge.length - 1)]];
      c.drawCircle(r - const Offset(0, 26), 44, stift(Bunt.rot, 6));
    }
    if (ausgang == true) c.funkel(orte[folge.last] + const Offset(34, -60), 24 * hoppla(danach * 2));
  }
}

/// Handschuhe, Strümpfe, Muster: eins gehört genau zu dem oben.
class Paare extends Aufgabe with Wahl {
  Paare(super.los) {
    richtig = z.nextInt(orte.length);
    vorbild = (z.nextInt(4), z.nextInt(5), z.nextInt(5));
    final (m, a, b) = vorbild;
    final andere = <(int, int, int)>{};
    while (andere.length < orte.length - 1) {
      // Mit der Schwierigkeit sehen sich die falschen ähnlicher.
      final anders = switch (z.nextInt(3)) { 0 => ((m + 1 + z.nextInt(3)) % 4, a, b), 1 => (m, (a + 1 + z.nextInt(4)) % 5, b), _ => (m, a, (b + 1 + z.nextInt(4)) % 5) };
      final w = schwer == 0 ? (z.nextInt(4), (a + 1 + z.nextInt(4)) % 5, z.nextInt(5)) : anders;
      if (w != vorbild && w.$2 != w.$3) andere.add(w);
    }
    final l = andere.toList();
    alle = [for (var i = 0; i < orte.length; i++) i == richtig ? vorbild : l.removeLast()];
  }
  late final int richtig;
  late (int, int, int) vorbild;
  late final List<(int, int, int)> alle;
  bool tasten = false;
  static const farben = [Bunt.rot, Bunt.blau, Bunt.gold, Bunt.gruen, Color(0xFF7B4FA0)];

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => je(4.6, 5, 5);
  @override
  late final List<Offset> orte = switch (schwer) {
    0 => const [Offset(76, 290), Offset(200, 290), Offset(324, 290)],
    1 => const [Offset(60, 290), Offset(153, 290), Offset(247, 290), Offset(340, 290)],
    _ => const [Offset(60, 232), Offset(153, 232), Offset(247, 232), Offset(340, 232), Offset(106, 336), Offset(200, 336), Offset(294, 336)],
  };
  @override
  double get weite => 58;

  @override
  void waehle(int i) {
    gewaehlt = i;
    klang('hand_tuch', 0.7);
    i == richtig ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) => tasten = h.tasten;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.keller, horizont: 380);
    c.zug(Path()
      ..moveTo(ganz.left, 34)
      ..quadraticBezierTo(200, 58, ganz.right, 34), 4, const Color(0xFFE8DCC0));
    if (schwer < 2) c.block(Rect.fromLTRB(ganz.left - 10, 346, ganz.right + 10, 420), Bunt.holz, rund: 4);
  }

  void _strumpf(Canvas c, Offset m, (int, int, int) w, double gross, double dreh) => c.um(m, dreh, gross: gross, () {
    final (muster, a, b) = w;
    final f = farben[a], g = a == b ? Bunt.weiss : farben[b];
    final p = Path()
      ..moveTo(-19, -54)
      ..lineTo(19, -54)
      ..lineTo(19, 10)
      ..cubicTo(26, 18, 50, 18, 50, 36)
      ..cubicTo(50, 48, 40, 50, 30, 50)
      ..lineTo(-4, 50)
      ..cubicTo(-20, 50, -19, 34, -19, 20)
      ..close();
    c.form(p, f, licht: const Offset(-6, -3));
    c.save();
    c.clipPath(p);
    switch (muster) {
      case 0:
        for (var y = -36.0; y < 50; y += 20) {
          c.kasten(Rect.fromLTRB(-30, y, 60, y + 9), g);
        }
      case 1:
        for (var y = -32.0; y < 50; y += 19) {
          for (var x = -12.0; x < 60; x += 19) {
            c.kreis(Offset(x + ((y / 19).round().isEven ? 0 : 9), y), 5, g);
          }
        }
      case 2:
        for (var y = -30.0; y < 60; y += 26) {
          c.flaeche(Path()..addPolygon([Offset(0, y - 13), Offset(12, y), Offset(0, y + 13), Offset(-12, y)], true), g);
        }
      case _:
        for (var x = -14.0; x < 60; x += 14) {
          c.strich(Offset(x, -60), Offset(x, 60), 4.5, g);
        }
    }
    c.restore();
    c.block(const Rect.fromLTRB(-23, -60, 23, -44), Bunt.weiss, rund: 5, schatten: Bunt.porzellanDunkel, licht: const Offset(-3, -3));
  });

  @override
  void male(Canvas c, Rect ganz) {
    final w = schwing(t, 0.6) * 0.06;
    // Das Vorbild hängt an der Leine, wer passt, springt daneben.
    c.block(const Rect.fromLTRB(176, 34, 186, 66), Bunt.holzHell, rund: 3);
    _strumpf(c, const Offset(180, 116), vorbild, 1.05, w);
    for (final (i, o) in orte.indexed) {
      final weg = i == richtig && ausgang == true ? weich(danach * 3) : 0.0;
      if (weg == 0) c.boden(o + const Offset(8, 48), 84, 0.2, 0.22);
      if (tasten && offen && i == marke) wahlrahmen(c, Rect.fromCenter(center: o + const Offset(8, 0), width: 84, height: 108), t);
      _strumpf(c, Offset.lerp(o, const Offset(262, 116), weg)!, alle[i], misch(schwer == 2 ? 0.78 : 0.92, 1.05, weg), weg > 0 ? w : 0);
    }
    if (ausgang == true) c.funkel(const Offset(318, 70), 24 * hoppla(danach * 2 - 0.4));
    if (ausgang == false) c.drawCircle(orte[richtig] + const Offset(8, 0), 58, stift(Bunt.gold, 6));
  }
}

/// Was gehört nicht zum Besteck?
class Besteck extends Aufgabe with Wahl {
  Besteck(super.los) {
    falsch = z.nextInt(orte.length);
    was = z.nextInt(5);
    grund = z.nextInt(3);
  }
  late final int falsch, was, grund;
  bool tasten = false;

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => je(4, 4.2, 4.2);
  @override
  late final List<Offset> orte = [
    for (var i = 0; i < je(4, 6, 10); i++) schwer == 2 ? Offset(52 + (i % 5) * 74, i < 5 ? 132 : 292) : Offset(200 + (i - (je(4, 6, 10) - 1) / 2) * je(84, 60, 74), 214),
  ];
  @override
  double get weite => 70;

  @override
  void waehle(int i) {
    gewaehlt = i;
    klang('tisch_besteck');
    i == falsch ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) => tasten = h.tasten;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, const Color(0xFF5C2B3E));
    c.block(Rect.fromLTRB(4, schwer == 2 ? 26 : 76, 396, schwer == 2 ? 388 : 352), const Color(0xFF35406E), rund: 16);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(14, schwer == 2 ? 36 : 86, 386, schwer == 2 ? 378 : 342), const Radius.circular(10)), stift(const Color(0xFF52609A), 3));
  }

  void _stiel(Canvas c, double von) {
    c.block(Rect.fromLTRB(-6, von, 6, 74), Bunt.silber, rund: 6, schatten: Bunt.silberDunkel, licht: const Offset(-4, -2));
    c.block(const Rect.fromLTRB(-9, 46, 9, 78), Bunt.silber, rund: 9, schatten: Bunt.silberDunkel, licht: const Offset(-4, -2));
  }

  void _echt(Canvas c) {
    switch (grund) {
      case 0: // Gabel
        _stiel(c, -30);
        for (var k = 0; k < 4; k++) {
          c.block(Rect.fromLTRB(-16 + k * 8.6, -76, -10 + k * 8.6, -34), Bunt.silber, rund: 3, schatten: Bunt.silberDunkel, licht: const Offset(-2, -1));
        }
        c.block(const Rect.fromLTRB(-16, -42, 16, -22), Bunt.silber, rund: 9, schatten: Bunt.silberDunkel, licht: const Offset(-4, -2));
      case 1: // Löffel
        _stiel(c, -30);
        c.form(Path()..addOval(const Rect.fromLTRB(-18, -78, 18, -22)), Bunt.silber, schatten: Bunt.silberDunkel);
        c.oval(const Rect.fromLTRB(-10, -68, 2, -40), Bunt.silberHell);
      case _: // Messer
        _stiel(c, 0);
        c.form(
          Path()
            ..moveTo(-7, 6)
            ..lineTo(-7, -72)
            ..cubicTo(10, -76, 14, -40, 9, 6)
            ..close(),
          Bunt.silber,
          schatten: Bunt.silberDunkel,
          licht: const Offset(-5, -2),
        );
    }
  }

  void _unecht(Canvas c) {
    switch (was) {
      case 0: // Kamm
        c.block(const Rect.fromLTRB(-15, -76, 1, 76), const Color(0xFFB4502A), rund: 6);
        for (var y = -70.0; y < 72; y += 9) {
          c.block(Rect.fromLTRB(-2, y, 17, y + 5), const Color(0xFFB4502A), rund: 2, licht: const Offset(-2, -1));
        }
      case 1: // Pinsel
        c.block(const Rect.fromLTRB(-6, -26, 6, 76), Bunt.holzHell, rund: 6);
        c.block(const Rect.fromLTRB(-10, -42, 10, -22), Bunt.gold, rund: 3, schatten: Bunt.goldDunkel);
        c.form(
          Path()
            ..moveTo(-10, -42)
            ..cubicTo(-14, -62, -4, -70, 0, -80)
            ..cubicTo(6, -68, 14, -62, 10, -42)
            ..close(),
          Bunt.rot,
        );
      case 2: // Zahnbürste
        c.block(const Rect.fromLTRB(-6, -76, 6, 76), const Color(0xFF59B0A8), rund: 6);
        c.block(const Rect.fromLTRB(4, -74, 18, -34), Bunt.weiss, rund: 3, schatten: Bunt.porzellanDunkel, licht: const Offset(-3, -2));
      case 3: // Schlüssel
        c.block(const Rect.fromLTRB(-5, -40, 5, 74), Bunt.gold, rund: 3, schatten: Bunt.goldDunkel);
        c.drawCircle(const Offset(0, -56), 15, stift(Bunt.gold, 8));
        c.block(const Rect.fromLTRB(3, 48, 19, 57), Bunt.gold, rund: 2, schatten: Bunt.goldDunkel);
        c.block(const Rect.fromLTRB(3, 62, 15, 71), Bunt.gold, rund: 2, schatten: Bunt.goldDunkel);
      case _: // Harke
        c.block(const Rect.fromLTRB(-5, -46, 5, 78), Bunt.holzHell, rund: 4);
        c.block(const Rect.fromLTRB(-22, -54, 22, -44), Bunt.gruen, rund: 3);
        for (var k = 0; k < 5; k++) {
          c.block(Rect.fromLTRB(-22 + k * 9.6, -76, -17 + k * 9.6, -48), Bunt.gruen, rund: 2, licht: const Offset(-2, -1));
        }
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    for (final (i, o) in orte.indexed) {
      final auf = ausgang == true && i == falsch ? weich(danach * 4) : 0.0, g = schwer == 2 ? 0.9 : 1.15;
      if (tasten && offen && i == marke) wahlrahmen(c, Rect.fromCenter(center: o, width: 52, height: 168 * g), t);
      c.um(o - Offset(0, auf * 46), auf * 0.3, gross: g, () => i == falsch ? _unecht(c) : _echt(c));
      if (ausgang == false && i == falsch) c.drawCircle(o, 86, stift(Bunt.gold, 6));
    }
    if (ausgang == true) c.funkel(orte[falsch] + const Offset(30, -120), 22 * hoppla(danach * 2));
  }
}

/// Der richtige Schlüssel zum Schloss.
class Schluessel extends Aufgabe with Wahl {
  Schluessel(super.los) {
    bart = [for (var i = 0; i < 4; i++) z.nextInt(3)];
    if (bart.every((b) => b == bart.first)) bart[z.nextInt(4)] = (bart.first + 1) % 3;
    richtig = z.nextInt(orte.length);
    final gibt = <String>{bart.join()};
    alle = [];
    for (var i = 0; i < orte.length; i++) {
      if (i == richtig) {
        alle.add(bart);
        continue;
      }
      List<int> b;
      do {
        b = [...bart];
        for (var k = 0; k < (schwer == 2 ? 1 : 2); k++) {
          b[z.nextInt(4)] = z.nextInt(3);
        }
      } while (!gibt.add(b.join()));
      alle.add(b);
    }
  }
  late final List<int> bart;
  late final int richtig;
  late final List<List<int>> alle;
  bool tasten = false;

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => je(5.2, 5.4, 5.6);
  @override
  late final List<Offset> orte = [for (var i = 0; i < je(3, 3, 4); i++) Offset(200, 176 + i * je(74.0, 74.0, 60.0))];
  @override
  double get weite => 200;

  @override
  void druck(Offset? wo) {
    // Nur die Höhe zählt: Schlüssel sind breit.
    if (wo != null && (wo.dy < orte.first.dy - 40 || wo.dy > orte.last.dy + 40)) return;
    super.druck(wo == null ? null : Offset(200, wo.dy));
  }

  @override
  void waehle(int i) {
    gewaehlt = i;
    i == richtig ? gut() : schlecht();
    klang(i == richtig ? 'schlossauf' : 'riegel');
  }

  @override
  void tick(double dt, Hand h) => tasten = h.tasten;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, Bunt.holz);
    for (var x = (ganz.left / 90).floor() * 90.0; x < ganz.right; x += 90) {
      c.kasten(Rect.fromLTRB(x, ganz.top, x + 3, ganz.bottom), Bunt.holzDunkel);
      c.zug(Path()
        ..moveTo(x + 40, ganz.top)
        ..cubicTo(x + 20, 120, x + 66, 240, x + 40, ganz.bottom), 2, Bunt.holzDunkel.withValues(alpha: 0.4));
    }
    // Die Schablone: so sieht das Schloss von innen aus.
    c.block(const Rect.fromLTRB(40, 14, 360, 124), Bunt.gold, rund: 12, schatten: Bunt.goldDunkel);
    for (final o in const [Offset(56, 30), Offset(344, 30), Offset(56, 108), Offset(344, 108)]) {
      c.kreis(o, 5, Bunt.goldDunkel);
    }
    c.save();
    c.translate(200, 60);
    _form(c, bart, null);
    c.restore();
  }

  void _form(Canvas c, List<int> b, Color? f) {
    void teil(Rect r, double rund) => f == null ? c.kasten(r, const Color(0xFF3A2113), rund) : c.block(r, f, rund: rund, licht: const Offset(-2, -4));
    f == null ? c.kreis(const Offset(-104, 0), 25, const Color(0xFF3A2113)) : c.drawCircle(const Offset(-104, 0), 18, stift(f, 13));
    teil(const Rect.fromLTRB(-84, -7, 116, 7), 4);
    for (var i = 0; i < 4; i++) {
      teil(Rect.fromLTRB(18 + i * 24.0, 0, 35 + i * 24.0, 15 + b[i] * 12), 3);
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    for (final (i, o) in orte.indexed) {
      final weg = ausgang == true && i == richtig ? weich(danach * 3.4) : 0.0, wackel = ausgang == false && i == gewaehlt ? schwing(danach, 9) * 5 * math.max(0, 1 - danach * 2) : 0.0;
      if (tasten && offen && i == marke) wahlrahmen(c, Rect.fromCenter(center: o + const Offset(0, 12), width: 300, height: 54), t);
      c.um(Offset.lerp(o, const Offset(200, 60), weg)! + Offset(wackel, 0), 0, () => _form(c, alle[i], weg > 0.9 ? Bunt.goldHell : const [Color(0xFFD9DEEA), Color(0xFFE3B36A), Color(0xFFC98E7A), Color(0xFFB8CBB0)][i % 4]));
      if (ausgang == false && i == richtig) c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o + const Offset(0, 12), width: 296, height: 52), const Radius.circular(14)), stift(Bunt.gold, 5));
    }
    if (ausgang == true) c.funkel(const Offset(330, 28), 26 * hoppla(danach * 2 - 0.4));
  }
}

/// In einer Rüstung steckt jemand.
class Ruestungen extends Aufgabe with Wahl {
  Ruestungen(super.los) {
    wer = z.nextInt(orte.length);
    phase = z.nextDouble();
  }
  late final int wer;
  late final double phase;
  bool tasten = false;

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => 5;
  @override
  late final List<Offset> orte = [for (var i = 0; i < je(3, 4, 5); i++) Offset(200 + (i - (je(3, 4, 5) - 1) / 2) * je(124, 96, 78), 226)];
  @override
  double get weite => 110;

  @override
  void waehle(int i) {
    gewaehlt = i;
    klang(i == wer ? 'eigen_kicher' : 'hand_ruestung');
    i == wer ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) => tasten = h.tasten;

  @override
  void maleHinten(Canvas c, Rect ganz) => zimmer(c, ganz, Zimmer.halle, horizont: 340);

  void _ruestung(Canvas c, Offset m, double g, double atem, bool augen, double auf) => c.um(m, 0, gross: g, () {
    const s = Bunt.silber, d = Bunt.silberDunkel;
    c.boden(const Offset(0, 146), 116);
    c.block(const Rect.fromLTRB(-28, 40, -4, 140), s, rund: 9, schatten: d);
    c.block(const Rect.fromLTRB(4, 40, 28, 140), s, rund: 9, schatten: d);
    c.block(const Rect.fromLTRB(-38, 130, -2, 146), s, rund: 7, schatten: d);
    c.block(const Rect.fromLTRB(2, 130, 38, 146), s, rund: 7, schatten: d);
    c.um(Offset.zero, 0, gross: 1 + atem * 0.05, () {
      c.block(const Rect.fromLTRB(-54, -40, -36, 44), s, rund: 9, schatten: d);
      c.block(const Rect.fromLTRB(36, -40, 54, 44), s, rund: 9, schatten: d);
      c.form(
        Path()
          ..moveTo(-38, -48)
          ..cubicTo(-46, 10, -30, 46, 0, 54)
          ..cubicTo(30, 46, 46, 10, 38, -48)
          ..close(),
        s,
        schatten: d,
      );
      c.strich(const Offset(0, -40), const Offset(0, 48), 3, d);
      c.ball(const Offset(-44, -44), 15, s, schatten: d);
      c.ball(const Offset(44, -44), 15, s, schatten: d);
    });
    c.um(Offset(0, -64 - atem * 3), 0, () {
      c.form(
        Path()
          ..moveTo(4, -40)
          ..cubicTo(10, -74, 44, -70, 48, -44)
          ..cubicTo(34, -56, 20, -50, 12, -34)
          ..close(),
        Bunt.rot,
      );
      if (auf > 0) {
        c.ball(const Offset(0, -10), 27, const Color(0xFFF2C6A4));
        for (final q in const [-1.0, 1.0]) {
          c.kreis(Offset(q * 9, -13), 3.6, Bunt.tinte);
        }
        c.zug(Path()
          ..moveTo(-9, 0)
          ..quadraticBezierTo(0, 9, 9, 0), 3.4, const Color(0xFF9A5C48));
      }
      c.form(Path()..addArc(const Rect.fromLTRB(-32, -44, 32, 24), math.pi, math.pi), s, schatten: d);
      c.um(Offset(0, -auf * 26), 0, () {
        c.block(const Rect.fromLTRB(-32, -14, 32, 22), s, rund: 9, schatten: d);
        c.kasten(const Rect.fromLTRB(-23, -8, 23, 1), Bunt.tinte, 3);
        if (augen) {
          c.kreis(const Offset(-10, -3.5), 3.4, Bunt.weiss);
          c.kreis(const Offset(10, -3.5), 3.4, Bunt.weiss);
        }
        for (var i = -2; i <= 2; i++) {
          c.strich(Offset(i * 8.0, 8), Offset(i * 8.0, 15), 2.6, d);
        }
      });
    });
  });

  @override
  void male(Canvas c, Rect ganz) {
    for (final (i, o) in orte.indexed) {
      final lebt = i == wer, u = t * je(0.9, 0.75, 0.6) + phase, augen = lebt && u % 1 < je(0.55, 0.4, 0.26), auf = lebt && !offen ? weich(danach * 5) : 0.0;
      if (tasten && offen && i == marke) wahlrahmen(c, Rect.fromCenter(center: o, width: je(110, 90, 74), height: 250), t);
      _ruestung(c, o, je(1.06, 0.9, 0.76), lebt ? 0.5 + 0.5 * math.sin(u * 2 * math.pi) * je(1, 0.9, 0.7) : 0.5, augen && offen, auf);
    }
    if (ausgang == true) c.funkel(orte[wer] + const Offset(42, -120), 24 * hoppla(danach * 2));
  }
}

/// Folge dem Kabel: Welcher Schalter gehört zur Lampe?
class Schalter extends Aufgabe with Wahl {
  Schalter(super.los) {
    final n = orte.length;
    ziel = [for (var i = 0; i < n; i++) i]..shuffle(z);
    lampe = z.nextInt(n);
    bauch = [for (var i = 0; i < n; i++) zahl(-60, 60)];
  }

  /// Schalter i führt zu Lampe ziel[i].
  late final List<int> ziel;
  late final int lampe;
  late final List<double> bauch;
  bool tasten = false;
  static const kabel = [Color(0xFFE8685E), Color(0xFF59B0A8), Color(0xFFF2C14E), Color(0xFFB79AE0)];

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => je(4.8, 5.2, 5);
  @override
  late final List<Offset> orte = [for (var i = 0; i < je(3, 4, 4); i++) Offset(200 + (i - (je(3, 4, 4) - 1) / 2) * je(116, 92, 92), 330)];
  @override
  double get weite => 60;

  @override
  void waehle(int i) {
    gewaehlt = i;
    klang('schalter');
    ziel[i] == lampe ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) => tasten = h.tasten;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.bibliothek, horizont: 420, taefelung: false);
    // Bei schweren Kabeln sind alle gleich.
    for (final (i, o) in orte.indexed) {
      final f = schwer == 2 ? const Color(0xFF3B2A33) : kabel[i], a = orte[ziel[i]].dx;
      final p = Path()
        ..moveTo(o.dx, o.dy - 26)
        ..cubicTo(o.dx + bauch[i], 232, a - bauch[i], 206, a, 112);
      c.zug(p, 11, const Color(0x55140A12));
      c.zug(p, 7, f);
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    for (final (i, o) in orte.indexed) {
      final an = i == lampe && ausgang != true;
      if (an) c.schein(Offset(o.dx, 78), 96, const Color(0xAAFFE9A8));
      c.block(Rect.fromLTRB(o.dx - 8, 88, o.dx + 8, 118), Bunt.goldDunkel, rund: 4);
      c.form(
        Path()
          ..moveTo(o.dx - 20, 42)
          ..lineTo(o.dx + 20, 42)
          ..lineTo(o.dx + 38, 94)
          ..lineTo(o.dx - 38, 94)
          ..close(),
        an ? const Color(0xFFFFE08A) : const Color(0xFF6E5560),
        schatten: an ? const Color(0xFFF2B34E) : const Color(0xFF54404B),
      );
    }
    for (final (i, o) in orte.indexed) {
      final um = i == gewaehlt;
      if (tasten && offen && i == marke) wahlrahmen(c, Rect.fromCenter(center: o, width: 62, height: 74), t);
      c.block(Rect.fromCenter(center: o, width: 58, height: 70), Bunt.gold, rund: 10, schatten: Bunt.goldDunkel);
      c.kreis(o, 17, Bunt.goldDunkel);
      c.strich(o, o + Offset(0, um ? 20 : -20), 12, Bunt.weiss);
      c.ball(o + Offset(0, um ? 20 : -20), 9, Bunt.weiss, schatten: Bunt.porzellanDunkel);
    }
    if (gewaehlt case final g?) handschuh(c, orte[g] + const Offset(10, 92), Haltung.zeig, gross: 0.8, dreh: -0.05);
    if (ausgang == true) c.kasten(ganz, Color.fromRGBO(16, 10, 40, 0.34 * weich(danach * 4)));
  }
}

/// Auf der Karte stand ein Name. Welcher?
class Ankuendigung extends Aufgabe with Wahl {
  Ankuendigung(super.los) {
    final n = [...worte('namen')]..shuffle(z);
    namen = n.take(orte.length).toList();
    richtig = z.nextInt(orte.length);
    wer = z.nextInt(gaeste.length);
  }
  late final List<String> namen;
  late final int richtig, wer;
  bool tasten = false;
  double get zeigt => je(1.6, 1.25, 0.95);

  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => zeigt + je(3.4, 3.4, 3.2);
  @override
  bool get darf => t > zeigt;
  @override
  late final List<Offset> orte = [for (var i = 0; i < je(2, 3, 3); i++) Offset(200, je(296.0, 266.0, 266.0) + i * 58)];

  @override
  void druck(Offset? wo) {
    if (wo != null && (wo.dy < orte.first.dy - 29 || wo.dy > orte.last.dy + 40)) return;
    super.druck(wo == null ? null : Offset(200, wo.dy));
  }

  @override
  void waehle(int i) {
    gewaehlt = i;
    klang(i == richtig ? 'tisch_stock' : 'regung_ring');
    i == richtig ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) => tasten = h.tasten;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.treppe, horizont: 250);
    c.block(const Rect.fromLTRB(96, -40, 304, 254), Bunt.weiss, rund: 4, schatten: Bunt.porzellanDunkel);
    c.kasten(const Rect.fromLTRB(110, -40, 290, 250), const Color(0xFF3E2540));
  }

  @override
  void male(Canvas c, Rect ganz) {
    c.save();
    c.clipRect(Rect.fromLTRB(110, ganz.top, 290, 250));
    gast(c, gaeste[wer], Offset(200, 134 + (1 - weich(t * 3)) * 160), gross: 0.86, miene: ausgang == null ? Miene.ruhig : (ausgang! ? Miene.froh : Miene.streng), takt: t);
    c.restore();
    if (t < zeigt + 0.25) {
      final u = weich(t * 5) * (1 - weich((t - zeigt) * 5));
      c.um(Offset(200, 296 + (1 - u) * 200), -0.03, () {
        handschuh(c, const Offset(118, 70), Haltung.zange, dreh: -0.5);
        c.block(const Rect.fromLTRB(-150, -46, 150, 46), Bunt.weiss, rund: 6, schatten: Bunt.porzellanDunkel, licht: const Offset(-4, -5));
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-140, -37, 138, 35), const Radius.circular(4)), stift(Bunt.goldDunkel, 2));
        schrift(c, namen[richtig], Offset.zero, 27, Bunt.tinte, breit: 260);
      });
    }
    if (darf) {
      for (final (i, o) in orte.indexed) {
        final u = hoppla((t - zeigt - i * 0.06) * 3), da = ausgang == false && i == richtig;
        final f = gewaehlt == i ? (ausgang! ? Bunt.gruen : Bunt.rot) : (da ? Bunt.gruen : const Color(0xFF35406E));
        c.um(o + Offset((1 - u) * 260, 0), 0, () {
          if (tasten && offen && i == marke) wahlrahmen(c, const Rect.fromLTRB(-160, -23, 160, 23), t);
          c.block(const Rect.fromLTRB(-162, -25, 162, 25), f, rund: 12, licht: const Offset(-3, -5));
          schrift(c, namen[i], const Offset(0, -2), 23, Bunt.weiss, breit: 300);
        });
      }
    }
  }
}
