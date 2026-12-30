import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'klaenge.dart';
import 'pinsel.dart';

/// Der Hauptgang eines Abends: länger als fünf Sekunden, dafür mit einem Zähler und mit drei Fehlern, die das Haus verzeiht.
abstract class Hauptgang extends Aufgabe {
  Hauptgang(super.los);

  /// So viele müssen gelingen.
  int get ziel;
  int geschafft = 0, fehler = 0;
  int get verzeiht => 3;

  void _treffer() {
    geschafft++;
    if (geschafft >= ziel) gut();
  }

  void _patzer() {
    fehler++;
    if (fehler >= verzeiht) schlecht();
  }

  /// Auch mit Zeichen lesbar: weiße Handschuhe für jeden Fehler, der noch geht.
  void _reserve(Canvas c, Rect ganz, [double x = 24]) {
    for (var i = 0; i < verzeiht; i++) {
      final weg = i >= verzeiht - fehler;
      c.saveLayer(null, fuell(Color.fromRGBO(0, 0, 0, weg ? 0.3 : 1)));
      handschuh(c, Offset(x + i * 30, 32), Haltung.offen, gross: 0.3, arm: 0);
      c.restore();
    }
  }
}

/// Die Torte: Stockwerk auf Stockwerk. Was übersteht, fällt ab.
class Torte extends Hauptgang {
  Torte(super.los);
  final lagen = <({double x, double b})>[(x: 200, b: 214)];
  final ab = <({double x, double y, double b, double wann, double weg, int farbe})>[];
  double phase = 0, sicht = 0, plumps = -9, genau = -9;

  @override
  int get ziel => je(6, 8, 10);
  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 40;

  double get breite => lagen.last.b;
  double get lage => 200 + math.sin(phase) * 150;
  static const hoch = 38.0;
  double y(int i) => 334 - i * hoch + sicht;

  @override
  void druck(Offset? wo) {
    if (!offen || t - plumps < 0.25) return;
    final u = lagen.last, um = lage - u.x, i = lagen.length;
    plumps = t;
    if (um.abs() < 8) {
      // Auf den Punkt: Es bleibt nichts liegen, und ein wenig wächst die Torte wieder.
      lagen.add((x: u.x, b: math.min(214, u.b + 8)));
      genau = t;
      klang('erfolg', 0.6);
      return _treffer();
    }
    final b = u.b - um.abs();
    if (b < 16) {
      ab.add((x: lage, y: y(i), b: u.b, wann: t, weg: um.sign, farbe: i));
      klang('poltern');
      return _patzer();
    }
    final mitte = u.x + um / 2;
    ab.add((x: mitte + um.sign * (b / 2 + um.abs() / 2), y: y(i), b: um.abs(), wann: t, weg: um.sign, farbe: i));
    lagen.add((x: mitte, b: b));
    klang('hand_teig', 0.8);
    _treffer();
  }

  @override
  void tick(double dt, Hand h) {
    if (offen) phase += dt * je(2.1, 2.6, 3.1) * (1 + geschafft * 0.05);
    sicht += (math.max(0, (lagen.length - 4) * hoch) - sicht) * math.min(1, dt * 6);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) => zimmer(c, ganz, Zimmer.kueche, horizont: 330);

  static const _farben = [Color(0xFFF6C9D2), Color(0xFFFFF1D8), Color(0xFFB9E2DC), Color(0xFFFFDD8A)];

  void _lage(Canvas c, double x, double y, double b, int i) {
    final f = _farben[i % 4], r = Rect.fromCenter(center: Offset(x, y), width: b, height: hoch);
    c.block(r, f, rund: math.min(8, b / 4));
    c.kasten(Rect.fromLTRB(r.left + 1, r.center.dy + 2, r.right - 1, r.center.dy + 8), const Color(0xFFB9553F), 2);
    // Der Guss läuft in Nasen herunter.
    final p = Path()..moveTo(r.left - 2, r.top + 6);
    final n = math.max(1, (b / 22).round()), s = (b + 4) / n;
    p.quadraticBezierTo(r.left - 2, r.top - 5, r.left + 6, r.top - 5);
    p.lineTo(r.right - 6, r.top - 5);
    p.quadraticBezierTo(r.right + 2, r.top - 5, r.right + 2, r.top + 6);
    for (var k = 0; k < n; k++) {
      final a = r.right + 2 - k * s, tief = 9.0 + (k * 5 + i * 3) % 9;
      p.cubicTo(a, r.top + tief, a - s, r.top + tief, a - s, r.top + 5);
    }
    c.flaeche(p..close(), Bunt.weiss);
    for (var k = 0; k < (b / 34).floor(); k++) {
      c.ball(Offset(r.left + 17 + k * 34 + (b % 34) / 2, r.top - 8), 6, i.isEven ? Bunt.rot : Bunt.rosa);
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    c.save();
    c.translate(0, sicht);
    tisch(c, Rect.fromLTRB(ganz.left, ganz.top - sicht, ganz.right, ganz.bottom + sicht), 372, decke: const Color(0xFF59B0A8));
    c.block(const Rect.fromLTRB(70, 352, 330, 364), Bunt.porzellan, rund: 6, schatten: Bunt.porzellanDunkel);
    c.block(const Rect.fromLTRB(160, 362, 240, 384), Bunt.porzellan, rund: 6, schatten: Bunt.porzellanDunkel);
    c.restore();
    final wackel = ausgang == false ? schwing(danach, 3) * 4 : 0.0;
    for (final (i, l) in lagen.indexed) {
      final yy = y(i);
      if (yy > ganz.bottom + 40) continue;
      final neu = i == lagen.length - 1 && i > 0 ? math.max(0.0, 1 - (t - plumps) * 6) : 0.0;
      _lage(c, l.x + wackel * i * 0.3, yy - neu * 10, l.b, i);
    }
    for (final s in ab) {
      final d = t - s.wann;
      if (d > 1.4) continue;
      c.um(Offset(s.x + s.weg * d * 90, s.y + d * d * 620), s.weg * d * 3, () => _lage(c, 0, 0, s.b, s.farbe));
    }
    final oben = y(lagen.length);
    if (offen) {
      final x = lage, hy = oben - 34;
      _lage(c, x, hy, breite, lagen.length);
      for (final q in const [-1.0, 1.0]) {
        c.um(Offset(x + q * (breite / 2 + 6), hy + 12), 0, () => handschuh(c, Offset.zero, Haltung.zange, dreh: q * -1.9, gross: 0.72, links: q > 0, arm: 420));
      }
    }
    if (t - genau < 0.8) {
      final g = lagen.last, d = t - genau;
      c.funkel(Offset(g.x - g.b / 2 - 8, y(lagen.length - 1)), 26 * hoppla(d * 2) * (1 - d));
      c.funkel(Offset(g.x + g.b / 2 + 8, y(lagen.length - 1)), 26 * hoppla(d * 2) * (1 - d));
    }
    if (ausgang == true) {
      // Das Brautpaar obendrauf.
      final g = lagen.last, yy = y(lagen.length - 1) - 24 - 40 * (1 - hoppla(danach * 1.6));
      c.block(Rect.fromLTRB(g.x - 14, yy - 22, g.x - 2, yy + 4), Bunt.frack, rund: 5);
      c.ball(Offset(g.x - 8, yy - 28), 7, const Color(0xFFF2C6A4));
      c.form(Path()..addPolygon([Offset(g.x + 8, yy - 22), Offset(g.x + 18, yy + 4), Offset(g.x, yy + 4)], true), Bunt.weiss);
      c.ball(Offset(g.x + 8, yy - 28), 7, const Color(0xFFC98E66));
      for (var i = 0; i < 4; i++) {
        c.funkel(Offset(80 + i * 80, 90 + (i % 2) * 50), 28 * hoppla(danach * 2 - i * 0.15));
      }
    }
    _reserve(c, ganz);
  }
}

/// Der lange Flur: Das Tablett muss ans andere Ende. Springen und ducken, mehr braucht ein Butler nicht.
class Flur extends Hauptgang {
  Flur(super.los) {
    var w = 1.6;
    for (var i = 0; i < ziel; i++) {
      hindernis.add((wann: w, ducken: i > 1 && z.nextInt(5) < 2, art: z.nextInt(3)));
      w += je(1.35, 1.12, 0.95) + z.nextDouble() * 0.45;
    }
    _ende = w + 0.6;
  }
  final hindernis = <({double wann, bool ducken, int art})>[];
  final _vorbei = <int>{};
  final getroffen = <int, double>{};
  late final double _ende;
  double hoehe = 0, _tempo = 0, duckt = 0, zeigerDuckt = 0, stolpert = -9, _schritt = 0;
  bool _hockt = false;

  @override
  int get ziel => je(14, 18, 22);
  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => _ende + 3;

  /// Bühnenmaße in der Sekunde, mit denen der Flur vorbeizieht.
  double get zieht => je(250, 285, 320);
  static const butler = 110.0;

  void _spring() {
    if (hoehe > 0 || !offen) return;
    _tempo = 620;
    hoehe = 1;
    klang('gang_absatz', 0.7);
  }

  /// Am Bildschirm: links ducken, rechts springen.
  @override
  void druck(Offset? wo) {
    if (wo != null && wo.dx < 200) {
      _hockt = true;
    } else {
      _spring();
    }
  }

  @override
  void los() => _hockt = false;

  @override
  void wisch(Seite s) {
    if (s == Seite.hoch) _spring();
  }

  @override
  void tick(double dt, Hand h) {
    if (hoehe > 0) {
      _tempo -= (_hockt || h.y > 0 ? 3400 : 1900) * dt;
      hoehe = math.max(0, hoehe + _tempo * dt);
    }
    duckt += ((_hockt || h.y > 0 ? 1 : 0) - duckt) * math.min(1, dt * 22);
    if (!offen) return;
    if (hoehe == 0) {
      _schritt += dt;
      if (_schritt > 0.27) {
        _schritt = 0;
        klang('gang_leder', 0.35);
      }
    }
    for (final (i, k) in hindernis.indexed) {
      if (_vorbei.contains(i)) continue;
      final x = butler + (k.wann - t) * zieht;
      if (x < butler - 34) {
        _vorbei.add(i);
        _treffer();
        continue;
      }
      if (getroffen.containsKey(i)) continue;
      final trifft = k.ducken ? (x - butler).abs() < 26 && duckt < 0.55 : (x - butler).abs() < 26 && hoehe < 26;
      if (trifft) {
        getroffen[i] = t;
        stolpert = t;
        _vorbei.add(i);
        klang('klirren');
        geschafft++;
        _patzer();
        if (offen && geschafft >= ziel) gut();
      }
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(Rect.fromLTRB(ganz.left, ganz.top, ganz.right, 300), const Color(0xFF2F7F78));
    c.kasten(Rect.fromLTRB(ganz.left, 236, ganz.right, 300), const Color(0xFF20605B));
    c.kasten(Rect.fromLTRB(ganz.left, 230, ganz.right, 238), const Color(0xFF4C9C94));
    c.kasten(Rect.fromLTRB(ganz.left, 300, ganz.right, ganz.bottom), const Color(0xFF9C6237));
    c.kasten(Rect.fromLTRB(ganz.left, 312, ganz.right, 352), Bunt.rot);
    c.kasten(Rect.fromLTRB(ganz.left, 316, ganz.right, 319), Bunt.gold);
    c.kasten(Rect.fromLTRB(ganz.left, 345, ganz.right, 348), Bunt.gold);
  }

  void _wand(Canvas c, Rect ganz) {
    final weg = math.min(t, _ende) * zieht * 0.8;
    for (var i = (weg / 210).floor() - 2; i < (weg + 700) / 210; i++) {
      final x = i * 210 - weg;
      if (x < ganz.left - 140 || x > ganz.right + 140) continue;
      if (i % 3 == 0) {
        // Ein Fenster in die Nacht.
        c.kasten(Rect.fromLTRB(x - 32, 66, x + 32, 212), Bunt.weiss, 32);
        c.kasten(Rect.fromLTRB(x - 25, 73, x + 25, 205), const Color(0xFF26305A), 25);
        c.kreis(Offset(x + 6, 106), 11, const Color(0xFFFFF2C4));
        c.strich(Offset(x, 74), Offset(x, 204), 5, Bunt.weiss);
        c.strich(Offset(x - 24, 146), Offset(x + 24, 146), 5, Bunt.weiss);
      } else {
        final r = Rect.fromCenter(center: Offset(x, 140), width: 74, height: 92);
        rahmen(c, r, () {
          c.kasten(r, i.isEven ? const Color(0xFF6B4058) : const Color(0xFF41518C));
          gast(c, gaeste[i.abs() % gaeste.length], Offset(x, 142), gross: 0.36, blick: ((butler - x) / 160).clamp(-1, 1), miene: t - stolpert < 1 ? Miene.schreck : Miene.ruhig, koerper: 60);
        });
      }
      c.block(Rect.fromLTRB(x + 100, 108, x + 110, 140), Bunt.gold, rund: 4);
      c.schein(Offset(x + 105, 100), 34, const Color(0x66FFD27A));
      c.oval(Rect.fromCenter(center: Offset(x + 105, 98), width: 11, height: 20), const Color(0xFFFFD45E));
    }
  }

  void _ding(Canvas c, ({double wann, bool ducken, int art}) k, double x) {
    if (k.ducken) {
      switch (k.art) {
        case 0:
          // Eine Girlande, zu tief gehängt.
          c.zug(Path()
            ..moveTo(x - 70, 40)
            ..quadraticBezierTo(x, 300, x + 70, 40), 6, Bunt.holzDunkel);
          for (var i = 0; i < 7; i++) {
            final u = (i + 0.5) / 7, px = x - 70 + 140 * u, py = misch(misch(40, 300, u), misch(300, 40, u), u);
            c.flaeche(Path()..addPolygon([Offset(px - 13, py - 2), Offset(px + 13, py - 2), Offset(px, py + 28)], true), const [Bunt.rot, Bunt.gold, Bunt.weiss][i % 3]);
          }
        case 1:
          // Ein Hut mit zu langer Feder, die Dame selbst steht vor der Tür.
          c.strich(Offset(x, 20), Offset(x, 150), 5, Bunt.goldDunkel);
          c.um(Offset(x, 156), schwing(t, 0.6) * 0.1, () {
            c.ball(const Offset(0, 10), 34, Bunt.gold);
            for (var i = 0; i < 6; i++) {
              c.flaeche(Path()..addPolygon([Offset(-30.0 + i * 12, 30), Offset(-24.0 + i * 12, 46), Offset(-30.0 + i * 12, 62), Offset(-36.0 + i * 12, 46)], true), const Color(0xFFD5F1FA));
            }
          });
        case _:
          // Die Leiter der Dekorateure, quer getragen.
          c.block(Rect.fromLTRB(x - 60, 160, x + 60, 172), Bunt.holzHell, rund: 4);
          c.block(Rect.fromLTRB(x - 60, 198, x + 60, 210), Bunt.holzHell, rund: 4);
          for (var i = 0; i < 5; i++) {
            c.kasten(Rect.fromLTRB(x - 48 + i * 23, 166, x - 41 + i * 23, 204), Bunt.holz);
          }
          c.strich(Offset(x - 44, 20), Offset(x - 44, 162), 4, Bunt.silber);
          c.strich(Offset(x + 44, 20), Offset(x + 44, 162), 4, Bunt.silber);
      }
      return;
    }
    c.boden(Offset(x, 338), 84);
    switch (k.art) {
      case 0:
        // Der Dackel des Hauses.
        final w = schwing(t, 3) * 0.25;
        for (final (px, q) in const [(-24.0, 1.0), (-14.0, -1.0), (16.0, 1.0), (26.0, -1.0)]) {
          c.um(Offset(x + px, 324), w * q, () => c.block(const Rect.fromLTRB(-4, 0, 4, 14), const Color(0xFF6E3B1E), rund: 4));
        }
        c.um(Offset(x + 34, 312), -0.6 + schwing(t, 5) * 0.3, () => c.block(const Rect.fromLTRB(0, -4, 22, 3), const Color(0xFF8A4B26), rund: 4));
        c.block(Rect.fromLTRB(x - 32, 302, x + 38, 328), const Color(0xFF8A4B26), rund: 14);
        c.ball(Offset(x - 36, 302), 14, const Color(0xFF8A4B26));
        c.block(Rect.fromLTRB(x - 60, 300, x - 34, 312), const Color(0xFF8A4B26), rund: 6);
        c.kreis(Offset(x - 59, 303), 4, Bunt.tinte);
        c.kreis(Offset(x - 40, 298), 2.4, Bunt.tinte);
        c.form(Path()..addOval(Rect.fromLTRB(x - 36, 296, x - 23, 324)), const Color(0xFF6E3B1E));
      case 1:
        // Ein Putzeimer.
        c.form(Path()..addPolygon([Offset(x - 27, 296), Offset(x + 27, 296), Offset(x + 20, 338), Offset(x - 20, 338)], true), Bunt.silber);
        c.oval(Rect.fromCenter(center: Offset(x, 296), width: 54, height: 13), const Color(0xFF8FC4DE));
        c.drawArc(Rect.fromCenter(center: Offset(x, 296), width: 52, height: 52), math.pi, math.pi, false, stift(Bunt.silberDunkel, 4));
        for (var i = 0; i < 3; i++) {
          c.kreis(Offset(x - 12 + i * 11, 292 - i % 2 * 4), 7, const Color(0xFFEAF7FC));
        }
      case _:
        // Ein Stapel Bücher, den jemand gleich abholt.
        for (var i = 0; i < 3; i++) {
          c.block(Rect.fromLTRB(x - 30 + i * 4 - i % 2 * 5, 324 - i * 14, x + 30 - i * 3, 338 - i * 14), const [Bunt.blau, Bunt.gruen, Bunt.gold][i], rund: 3);
          c.kasten(Rect.fromLTRB(x + 16 - i * 3, 327 - i * 14, x + 28 - i * 3, 335 - i * 14), Bunt.weiss, 1);
        }
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    _wand(c, ganz);
    final zeit = math.min(t, _ende);
    for (final k in hindernis) {
      final x = butler + (k.wann - zeit) * zieht;
      if (x < ganz.left - 120 || x > ganz.right + 120) continue;
      _ding(c, k, x);
    }
    // Der Butler mit Tablett.
    final by = 336 - hoehe, stolper = t - stolpert < 0.7, lauf = hoehe > 0 || !offen ? 0.5 : schwing(t, 1.9), kurz = duckt * 40;
    c.boden(Offset(butler, 340), 96 - hoehe * 0.3);
    final blink = t - stolpert < 1 && (t * 12).floor().isOdd && offen;
    if (!blink) {
      c.um(Offset(butler, by), stolper ? schwing(t, 4) * 0.12 : 0, () {
        for (final q in const [-1.0, 1.0]) {
          c.um(Offset(q * 5, -84 + kurz), lauf * q * 0.62, () {
            c.block(Rect.fromLTRB(-9, 0, 9, 76 - kurz), q < 0 ? Bunt.frackDunkel : Bunt.frack, rund: 7);
            c.block(Rect.fromLTRB(-9, 68 - kurz, 23, 84 - kurz), Bunt.tinte, rund: 7);
          });
        }
        c.um(Offset(0, -84 + kurz), 0.12 + duckt * 0.45, () {
          // Die Frackschöße wehen hinterher.
          c.flaeche(Path()..addPolygon([const Offset(-22, -30), Offset(-56, 14 + schwing(t, 2.4) * 6), Offset(-34, 26 + schwing(t, 2.1) * 5), const Offset(-4, 6)], true), Bunt.frackDunkel);
          c.block(const Rect.fromLTRB(-25, -92, 25, 8), Bunt.frack, rund: 20, schatten: Bunt.frackDunkel);
          c.form(Path()..addPolygon(const [Offset(6, -88), Offset(25, -78), Offset(23, -34), Offset(11, -40)], true), Bunt.weiss);
          c.um(Offset.zero, -0.12 - duckt * 0.45, () {
            c.form(
              Path()
                ..addOval(const Rect.fromLTRB(-20, -150, 32, -94))
                ..addOval(const Rect.fromLTRB(26, -128, 42, -115)),
              const Color(0xFFF2C6A4),
            );
            c.form(Path()..addArc(const Rect.fromLTRB(-24, -154, 34, -98), math.pi * 0.86, math.pi * 0.98), const Color(0xFF3A3340), licht: const Offset(-3, -3));
            stolper ? c.kreis(const Offset(20, -124), 5, Bunt.tinte) : c.strich(const Offset(15, -124), const Offset(24, -124), 4, Bunt.tinte);
          });
          schleife(c, const Offset(16, -88), 0.2, 0.6, Bunt.weiss);
          c.um(const Offset(6, -74), -0.12 - duckt * 0.45, () {
            c.strich(Offset.zero, const Offset(30, 6), 17, heller(Bunt.frack, 0.1));
            c.strich(const Offset(30, 6), const Offset(54, -26), 16, heller(Bunt.frack, 0.1));
            c.ball(const Offset(56, -32), 10, Bunt.handschuh, schatten: Bunt.naht);
            final kipp = stolper ? 0.2 : -_tempo * (hoehe > 0 ? 0.00018 : 0);
            tablett(c, const Offset(58, -42), 104, dreh: kipp);
            for (var i = 0; i < 3 - fehler; i++) {
              tasse(c, Offset(28 + i * 30, -44 - (hoehe > 0 ? math.max(0, -_tempo) * 0.02 : 0)), 0.55, dreh: kipp, rand: const [Bunt.blau, Bunt.rot, Bunt.gold][i]);
            }
          });
        });
      });
    }
    for (final w in getroffen.values) {
      final d = t - w;
      if (d < 0.9) scherben(c, Offset(butler + 60 - d * zieht * 0.6, 320), d, Bunt.porzellan);
    }
    // Wo man hinfasst: links ducken, rechts springen.
    final zeig = math.max(0.0, 1 - math.max(0, t - 3.4));
    if (zeig > 0 && offen) {
      c.saveLayer(null, fuell(Color.fromRGBO(0, 0, 0, zeig * 0.95)));
      for (final (x, hoch) in const [(100.0, false), (300.0, true)]) {
        c.kasten(Rect.fromCenter(center: Offset(x, 60), width: 92, height: 56), const Color(0xCC1A1026), 28);
        final q = hoch ? -1.0 : 1.0, yy = 60 + schwing(t, 1.4) * 4 * q;
        c.flaeche(Path()..addPolygon([Offset(x, yy + 18 * q), Offset(x + 20, yy - 2 * q), Offset(x + 8, yy - 2 * q), Offset(x + 8, yy - 17 * q), Offset(x - 8, yy - 17 * q), Offset(x - 8, yy - 2 * q), Offset(x - 20, yy - 2 * q)], true), Bunt.weiss);
      }
      c.restore();
    }
    if (ausgang == true) {
      for (var i = 0; i < 4; i++) {
        c.funkel(Offset(150 + i * 60, 90 + (i % 2) * 60), 28 * hoppla(danach * 2 - i * 0.15));
      }
    }
  }
}

/// Die Polonaise: Pfeile fallen im Takt, unten fängt die Hand sie auf.
class Polonaise extends Hauptgang {
  Polonaise(super.los) {
    var w = _vorlauf;
    Seite? alt;
    var hopp = false;
    for (var i = 0; i < ziel; i++) {
      var s = eins(Seite.values);
      if (s == alt && z.nextBool()) s = eins(Seite.values);
      noten.add((wann: w, seite: s));
      alt = s;
      // Acht Noten sind drei Takte. Meist ein Schlag, manchmal im zweiten Takt zwei schnelle hintereinander.
      if (i % 8 == 0) hopp = schwer > 0 && z.nextBool();
      w += takt * (hopp ? const [1, 1, 1, 0.5, 0.5, 2, 1, 2] : const [1, 1, 1, 1, 1, 1, 1, 2])[i % 8];
    }
    _ende = w;
  }
  final noten = <({double wann, Seite seite})>[];
  final erledigt = <int, bool>{};
  final druecker = <Seite, double>{};
  late final double _ende;
  double schwung = -9;
  int kette = 0;

  double get takt => je(0.62, 0.54, 0.47);
  double get sturz => je(1.9, 1.6, 1.4);
  static const _vorlauf = 2.4;
  static const fenster = 0.2;
  static const linie = 318.0;
  static const spur = {Seite.links: 74.0, Seite.runter: 158.0, Seite.hoch: 242.0, Seite.rechts: 326.0};

  @override
  int get ziel => je(18, 26, 34);
  @override
  int get verzeiht => 5;
  @override
  Griff get griff => Griff.wischen;
  @override
  double get dauer => _ende + 2;

  @override
  void druck(Offset? wo) {
    if (wo == null) return;
    var s = Seite.links;
    for (final e in spur.entries) {
      if ((e.value - wo.dx).abs() < (spur[s]! - wo.dx).abs()) s = e.key;
    }
    wisch(s);
  }

  @override
  void wisch(Seite s) {
    if (!offen) return;
    druecker[s] = t;
    int? best;
    for (final (i, n) in noten.indexed) {
      if (n.seite != s || erledigt.containsKey(i) || (n.wann - t).abs() > fenster) continue;
      if (best == null || (n.wann - t).abs() < (noten[best].wann - t).abs()) best = i;
    }
    if (best == null) return;
    erledigt[best] = true;
    kette++;
    schwung = t;
    klang(Tanzkapelle.ton(((noten[best].wann - _vorlauf) / takt + 0.01).floor()), 0.9);
    _treffer();
    if (ausgang == true) {
      for (final n in Tanzkapelle.schluss) {
        klang(n, 0.9);
      }
    }
  }

  /// Die Kapelle zählt drei Schläge vor und spielt dann mit, egal wer tanzt.
  void _kapelle(double dt) {
    final jetzt = ((t - _vorlauf) / takt).floor(), eben = ((t - dt - _vorlauf) / takt).floor();
    if (jetzt != eben && jetzt >= -3 && t < _ende) klang(Tanzkapelle.begleitung(jetzt < 0 ? jetzt + 3 : jetzt), jetzt < 0 ? 0.45 : 0.7);
  }

  @override
  void tick(double dt, Hand h) {
    if (!offen) return;
    _kapelle(dt);
    for (final (i, n) in noten.indexed) {
      if (erledigt.containsKey(i) || t < n.wann + fenster) continue;
      erledigt[i] = false;
      kette = 0;
      geschafft++;
      klang('taste_stumm', 0.7);
      _patzer();
      if (offen && geschafft >= ziel) gut();
    }
  }

  /// Auf dem Handy über die ganze Breite, sonst ein Streifen in der Mitte.
  Rect _bahn(Rect ganz) => ganz.width < 480 ? ganz : Rect.fromLTRB(32, ganz.top, 368, ganz.bottom);

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.salon, horizont: 210);
    c.kasten(_bahn(ganz), const Color(0x99201030));
    for (final x in spur.values) {
      c.kasten(Rect.fromLTRB(x - 1.5, ganz.top, x + 1.5, linie), const Color(0x33FFFFFF));
    }
  }

  static const _farben = {Seite.links: Bunt.rosa, Seite.runter: Color(0xFF59B0A8), Seite.hoch: Bunt.gold, Seite.rechts: Color(0xFFB79AE0)};

  void _pfeil(Canvas c, Offset m, Seite s, double g, Color f) => c.um(m, math.atan2(s.y, s.x), gross: g, () {
    c.flaeche(
      Path()..addPolygon(const [Offset(22, 0), Offset(0, -22), Offset(0, -9), Offset(-20, -9), Offset(-20, 9), Offset(0, 9), Offset(0, 22)], true),
      f,
    );
  });

  @override
  void male(Canvas c, Rect ganz) {
    // Die Paare schreiten hinten vorbei, im Takt.
    final hopp = (math.cos(t / takt * math.pi)).abs();
    for (var i = 0; i < 9; i++) {
      final x = ((i * 74 + t * 34) % 666) - 130;
      if (x < ganz.left - 60 || x > ganz.right + 60) continue;
      gast(c, gaeste[i % gaeste.length], Offset(x, 96 - (i.isEven ? hopp : 1 - hopp) * 12), gross: 0.5, miene: t - schwung < 0.6 ? Miene.froh : (fehler > 2 ? Miene.streng : Miene.ruhig), blick: 1, takt: t + i, koerper: 190);
    }
    c.kasten(_bahn(ganz), const Color(0x8A201030));
    for (final e in spur.entries) {
      final an = math.max(0.0, 1 - (t - (druecker[e.key] ?? -9)) * 5), m = Offset(e.value, linie);
      c.ball(m, 34 + an * 5, Color.lerp(const Color(0xFF3B2550), _farben[e.key]!, 0.25 + an * 0.6)!);
      _pfeil(c, m, e.key, 0.9, Bunt.weiss.withValues(alpha: 0.75));
    }
    for (final (i, n) in noten.indexed) {
      final u = (t - n.wann) / sturz + 1, e = erledigt[i];
      if (u < 0 || (e == true) || u > 1.3) continue;
      final m = Offset(spur[n.seite]!, misch(-30, linie, u));
      c.saveLayer(Rect.fromCircle(center: m, radius: 44), fuell(Color.fromRGBO(0, 0, 0, e == false ? math.max(0, 1.3 - u) * 2 : 1)));
      c.ball(m, 30, e == false ? const Color(0xFF6D6478) : _farben[n.seite]!);
      _pfeil(c, m, n.seite, 0.85, Bunt.tinte);
      c.restore();
    }
    final d = t - schwung;
    if (d < 0.4 && erledigt.isNotEmpty) {
      final i = erledigt.entries.where((e) => e.value).lastOrNull?.key;
      if (i != null) {
        final m = Offset(spur[noten[i].seite]!, linie);
        c.drawCircle(m, 36 + d * 80, stift(Bunt.weiss.withValues(alpha: 1 - d * 2.5), 6));
      }
    }
    if (kette > 3) schrift(c, '$kette', const Offset(200, 238), 46 + math.max(0, 8 - d * 40), Bunt.weiss.withValues(alpha: 0.5), plakat: true);
    _reserve(c, ganz, 52);
    if (ausgang == true) {
      for (var i = 0; i < 5; i++) {
        c.funkel(Offset(60 + i * 70, 60 + (i % 2) * 60), 28 * hoppla(danach * 2 - i * 0.12));
      }
    }
  }
}

/// Das Menü: Wer hat was in welcher Reihenfolge bestellt? Jede Runde kommt eine Bestellung dazu.
class Menue extends Hauptgang with Wahl {
  Menue(super.los) {
    for (var i = 0; i < ziel; i++) {
      var g = z.nextInt(4);
      if (folge.length > 1 && g == folge.last && g == folge[folge.length - 2]) g = (g + 1 + z.nextInt(3)) % 4;
      folge.add(g);
    }
    wer = ([for (var i = 0; i < gaeste.length; i++) i]..shuffle(z)).take(4).toList();
  }
  final folge = <int>[];
  late final List<int> wer;

  /// Wie viele Bestellungen diese Runde hat und wie viele davon serviert sind.
  int runde = 2, serviert = 0;
  double _seit = 0;
  bool zeigt = true;
  int? leuchtet;
  double wann = -9, ruege = -9;

  @override
  int get ziel => je(5, 6, 7);
  @override
  int get verzeiht => 2;
  @override
  Griff get griff => Griff.waehlen;
  @override
  double get dauer => 60;
  @override
  List<Offset> get orte => const [Offset(104, 104), Offset(296, 104), Offset(104, 290), Offset(296, 290)];
  @override
  double get weite => 110;
  @override
  bool get darf => !zeigt;

  double get schlag => je(0.62, 0.52, 0.44);
  static const _toene = ['butler_gericht_0', 'butler_gericht_1', 'butler_gericht_2', 'butler_gericht_3'];

  @override
  void waehle(int i) {
    leuchtet = i;
    wann = t;
    if (folge[serviert] != i) {
      ruege = t;
      klang('eigen_raeusper');
      _patzer();
      if (offen) _neu();
      return;
    }
    klang(_toene[i]);
    if (++serviert < runde) return;
    if (runde >= ziel) {
      geschafft = ziel;
      return gut();
    }
    geschafft = runde;
    runde++;
    klang('erfolg', 0.4);
    _neu();
  }

  void _neu() {
    zeigt = true;
    serviert = 0;
    _seit = -0.75;
  }

  @override
  void tick(double dt, Hand h) {
    if (!offen || !zeigt) return;
    final vorher = _seit;
    _seit += dt;
    final i = (_seit / schlag).floor();
    if (_seit > 0 && (vorher <= 0 || (vorher / schlag).floor() != i)) {
      if (i >= runde) {
        zeigt = false;
        return;
      }
      leuchtet = folge[i];
      wann = t;
      klang(_toene[folge[i]]);
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.garten, horizont: 200);
    // Die Tafel von oben, gedeckt für vier.
    c.block(Rect.fromLTRB(-20, 176, 420, 216), const Color(0xFF9C6237), rund: 0);
    c.block(Rect.fromLTRB(-20, 366, 420, 600), const Color(0xFF9C6237), rund: 0);
    c.kasten(const Rect.fromLTRB(-20, 176, 420, 186), Bunt.weiss);
    c.kasten(const Rect.fromLTRB(-20, 366, 420, 376), Bunt.weiss);
  }

  void _gericht(Canvas c, int i, Offset m, double g) => c.um(m, 0, gross: g, () {
    c.block(const Rect.fromLTRB(-34, 10, 34, 20), Bunt.porzellan, rund: 6, schatten: Bunt.porzellanDunkel);
    switch (i) {
      case 0:
        c.block(const Rect.fromLTRB(-26, -8, 26, 12), Bunt.rot, rund: 12);
        c.oval(const Rect.fromLTRB(-24, -13, 24, -1), const Color(0xFF8FC46A));
      case 1:
        c.form(
          Path()
            ..addOval(const Rect.fromLTRB(-26, -8, 16, 11))
            ..addPolygon(const [Offset(12, 1), Offset(30, -10), Offset(30, 12)], true),
          const Color(0xFF7FB1D6),
        );
        c.kreis(const Offset(-16, 0), 2.6, Bunt.tinte);
      case 2:
        c.form(Path()..addArc(const Rect.fromLTRB(-24, -24, 24, 34), math.pi, math.pi), const Color(0xFFF2B04C));
        c.ball(const Offset(0, -24), 6, Bunt.rot);
      case _:
        c.form(Path()..addPolygon(const [Offset(-28, 10), Offset(26, 10), Offset(26, -16)], true), const Color(0xFFFFE9B0));
        c.kasten(const Rect.fromLTRB(-10, 2, 26, 6), const Color(0xFFC4263C));
    }
  });

  static const _farben = [Bunt.rot, Color(0xFF41518C), Bunt.gold, Bunt.gruen];

  @override
  void male(Canvas c, Rect ganz) {
    for (var i = 0; i < 4; i++) {
      final o = orte[i], an = leuchtet == i ? math.max(0.0, 1 - (t - wann) / (schlag * 0.9)) : 0.0, boese = leuchtet == i && t - ruege < 0.7;
      final r = Rect.fromCenter(center: o, width: 176, height: 166);
      c.kasten(r, Color.lerp(_farben[i].withValues(alpha: 0.55), _farben[i], an)!, 26);
      if (an > 0) c.drawRRect(RRect.fromRectAndRadius(r.inflate(an * 5), const Radius.circular(30)), stift(Bunt.weiss, 6));
      c.save();
      c.clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(26)));
      gast(c, gaeste[wer[i]], o + Offset(-24, 14 - an * 12), gross: 0.62, miene: boese ? Miene.streng : (ausgang == true || an > 0 ? Miene.froh : (ausgang == false ? Miene.schreck : Miene.ruhig)), blick: zeigt ? 0.6 : 0, takt: t + i, koerper: 120);
      c.restore();
      // Die Blase mit dem Gericht.
      final g = zeigt && an > 0 ? hoppla((t - wann) * 5) : (!zeigt && an > 0 ? 0.9 : 0.62);
      final m = o + Offset(48, -34 - an * 6);
      c.kreis(m, 38 * g, Bunt.weiss);
      c.flaeche(Path()..addPolygon([m + Offset(-26 * g, 22 * g), m + Offset(-4 * g, 34 * g), m + Offset(-38 * g, 46 * g)], true), Bunt.weiss);
      _gericht(c, i, m, g * 0.92);
    }
    // In der Mitte: wessen Zug gerade ist, und wie viele Bestellungen offen sind.
    c.ball(const Offset(200, 197), 33, Bunt.frack);
    if (zeigt) {
      for (final q in const [-1.0, 1.0]) {
        c.oval(Rect.fromCenter(center: Offset(200 + q * 11, 197), width: 17, height: 13), Bunt.weiss);
        c.kreis(Offset(200 + q * 11, 197), 4, Bunt.tinte);
      }
    } else {
      schrift(c, '${runde - serviert}', const Offset(200, 197), 40, Bunt.weiss, plakat: true);
    }
    for (var i = 0; i < ziel; i++) {
      c.kreis(Offset(200 + (i - (ziel - 1) / 2) * 17, 388), 6, i < geschafft ? Bunt.gold : const Color(0x66FFFFFF));
    }
    if (ausgang == true) {
      for (var i = 0; i < 4; i++) {
        c.funkel(orte[i] + const Offset(-60, -50), 26 * hoppla(danach * 2 - i * 0.12));
      }
    }
    if (tastenrahmen && offen && !zeigt) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: orte[marke], width: 188, height: 178), const Radius.circular(32)), stift(Bunt.goldHell, 6));
    }
  }

  bool tastenrahmen = false;
  @override
  void vergeht(double dt, Hand h) {
    tastenrahmen = h.tasten;
    super.vergeht(dt, h);
  }
}
