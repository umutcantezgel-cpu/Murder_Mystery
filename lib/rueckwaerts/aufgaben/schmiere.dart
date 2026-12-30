import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';

/// Wer da um das Haus kommt. Nur der Nachtwächter leuchtet durchs Fenster.
enum Passant { waechter, igel, zeitung }

typedef Besuch = ({double ab, Passant wer, bool links});

/// Eine Person sucht in einer Kommode, die andere steht draußen Schmiere. Von drinnen ist der Nachtwächter nicht zu sehen.
///
/// Züge: `auf` für jede durchsuchte Schublade.
class Schmiere extends Aufgabe {
  Schmiere(super.saat, super.stufe) {
    final z = wuerfel();
    var t = 4.0 + z.nextDouble() * 2;
    for (var i = 0; i < 40; i++) {
      final echt = i == 0 || z.nextInt(100) < 68;
      besuche.add((ab: t, wer: echt ? Passant.waechter : Passant.values[1 + z.nextInt(2)], links: z.nextBool()));
      t += kommt + (echt ? leuchtet : 0) + 1.6 + z.nextDouble() * (3.4 - stufe * 0.5);
    }
  }

  late final int schubladen = 4 + (stufe + 1) ~/ 2;

  /// So lange dauert eine Schublade, wenn niemand stört.
  double get dauer => 5.2 + stufe * 0.4;

  /// So lange sieht man jemanden kommen, und so lange leuchtet er.
  double get kommt => 3.0 - stufe * 0.35;
  static const leuchtet = 2.4;

  final List<Besuch> besuche = [];
  int offen = 0;
  @override
  bool get fertig => offen >= schubladen;
  @override
  double get anteil => offen / schubladen;
  @override
  bool darf(int rolle, List<Object?> was) => !fertig && rolle == 1 && was.length == 1 && was.first == 'auf';
  @override
  int tu(int rolle, List<Object?> was) {
    offen++;
    return 0;
  }

  /// Wer gerade unterwegs ist und seit wann.
  (Besuch, double)? besuchUm(double t) {
    for (final b in besuche) {
      final seit = t - b.ab;
      if (seit < 0) return null;
      if (seit < kommt + leuchtet + 1.2) return (b, seit);
    }
    return null;
  }

  /// Wie hell es drinnen ist: null oder eins, mit kurzem Anlauf.
  double licht(double t) {
    final b = besuchUm(t);
    if (b == null || b.$1.wer != Passant.waechter) return 0;
    final s = b.$2 - kommt;
    return s < 0 || s > leuchtet ? 0 : klemm(s / 0.2) * klemm((leuchtet - s) / 0.2);
  }
}

class SchmierePosten extends Posten {
  SchmierePosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Schmiere aufgabe;

  bool get sucht => rolle == 1;

  /// Drinnen: wie weit die Schublade ist. Draußen: wohin man gerade schaut, von null (links) bis eins (rechts).
  double weit = 0, blick = 0;
  int seite = 0;
  double _erwischt = 0, _gesperrt = 0, _warnung = 9;
  String? letzterRuf;
  bool _gerufen = false;

  @override
  List<String> get rufe => sucht ? const ['luft'] : const ['psst', 'weiter'];

  @override
  void tick(double dt) {
    _warnung += dt;
    if (!sucht) {
      blick += (seite - blick) * klemm(dt * 7);
      return;
    }
    _gesperrt -= dt;
    final hell = aufgabe.licht(t) > 0.5, wuehlt = h.unten && _gesperrt <= 0;
    if (wuehlt && hell) {
      _erwischt += dt;
      if (_erwischt > 0.35) {
        _erwischt = 0;
        _gesperrt = 1.4;
        weit = 0;
        funk.klang('hoppla', 0.8);
        funk.tu(const ['laut', 2]);
      }
      return;
    }
    if (!hell) _erwischt = 0;
    if (!wuehlt) return;
    weit += dt / aufgabe.dauer;
    if (weit >= 1) {
      weit = 0;
      _gesperrt = 0.5;
      funk.klang('schublade', 0.8);
      funk.tu(const ['auf']);
    }
  }

  @override
  void druck(Offset? wo) {
    if (sucht) return;
    // Mit der Taste ruft man, was gerade passt.
    if (wo == null) return ruf(_gerufen ? 'weiter' : 'psst');
    schau(wo.dx < 200 ? 0 : 1);
  }

  void ruf(String was) {
    _gerufen = was == 'psst';
    funk.rufe(was);
  }

  @override
  void wisch(Seite s) {
    if (!sucht && s.x != 0) schau(s.x < 0 ? 0 : 1);
  }

  void schau(int wohin) {
    if (seite == wohin) return;
    seite = wohin;
    funk.klang('rascheln', 0.4);
  }

  @override
  void gerufen(String ruf) {
    if (!sucht) return;
    letzterRuf = ruf;
    _warnung = 0;
  }

  /// Was gerade draußen zu sehen ist, wenn man in die richtige Richtung schaut.
  Besuch? get zuSehen => switch (aufgabe.besuchUm(t)) { (final b, _) when (b.links ? 0 : 1) == seite => b, _ => null };

  @override
  Object get hintenVon => sucht;
  @override
  void maleHinten(Canvas c, Rect ganz) {
    if (sucht) {
      zimmer(c, ganz, 356);
      nachtfenster(c, const Rect.fromLTRB(36, 6, 136, 136));
    } else {
      c.verlauf(ganz, const [Nacht.tief, Color(0xFF2B3A78)]);
    }
  }

  @override
  void male(Canvas c, Rect ganz) => sucht ? _drinnen(c, ganz) : _draussen(c, ganz);

  void _drinnen(Canvas c, Rect ganz) {
    final hell = aufgabe.licht(t), n = aufgabe.schubladen, hoch = 252.0 / n, wuehlt = h.unten && _gesperrt <= 0;
    c.boden(const Offset(238, 384), 300, 0.12);
    c.block(const Rect.fromLTRB(110, 92, 366, 382), Nacht.moebel, rund: 8);
    for (var i = 0; i < n; i++) {
      final auf = i < aufgabe.offen ? 16.0 : (i == aufgabe.offen ? 14 * weit + (wuehlt ? math.sin(t * 26) * 2 : 0) : 0.0);
      final r = Rect.fromLTWH(124 - auf * 0.3, 108 + i * hoch + auf * 0.35, 228 + auf * 0.6, hoch - 10);
      if (auf > 1) c.kasten(r.translate(0, -6), Nacht.tief, 5);
      c.block(r, i < aufgabe.offen ? Nacht.moebelHell : Color.lerp(Nacht.moebel, Nacht.moebelHell, 0.45)!, rund: 5);
      for (final x in const [0.27, 0.73]) {
        c.ball(Offset(r.left + r.width * x, r.center.dy), 7, Nacht.lampe);
      }
      if (i < aufgabe.offen) {
        // Was man beim Suchen so findet.
        final z = aufgabe.wuerfel(i + 1), art = z.nextInt(3), m = r.topCenter + Offset(z.nextInt(100) - 50, -3);
        switch (art) {
          case 0:
            c.zug(Path()..addArc(Rect.fromCenter(center: m, width: 34, height: 26), 0.2, 3), 9, Nacht.rot);
          case 1:
            c.strich(m - const Offset(18, 6), m + const Offset(18, -10), 5, Nacht.blass);
          case _:
            c.ball(m - const Offset(0, 4), 12, Nacht.gruen);
        }
      }
    }
    if (weit > 0) c.drawArc(Rect.fromCircle(center: const Offset(62, 262), radius: 34), -math.pi / 2, weit * 2 * math.pi, false, stift(Nacht.lampe, 11));
    handschuh(c, Offset(wuehlt ? 246 + math.sin(t * 13) * 26 : 62, wuehlt ? 118 + aufgabe.offen * hoch + hoch * 0.6 : 278), wuehlt ? Haltung.zange : Haltung.offen, gross: 0.62, arm: 500);
    if (hell > 0) {
      // Der Kegel der Laterne wandert durchs Zimmer.
      final s = math.sin((t - (aufgabe.besuchUm(t)?.$2 ?? 0)) * 3 + t * 1.4) * 40;
      c.flaeche(Path()..addPolygon([const Offset(40, 10), const Offset(132, 132), Offset(420 + s, ganz.bottom), Offset(-60 + s, ganz.bottom)], true), const Color(0xFFFFF0B0).withValues(alpha: 0.42 * hell));
      c.kasten(const Rect.fromLTRB(36, 6, 136, 136), const Color(0xFFFFF6D2).withValues(alpha: 0.7 * hell));
      if (wuehlt) c.drawRect(ganz.deflate(6), stift(Nacht.rot, 12));
    }
    if (letzterRuf == 'psst' && _warnung < 5) {
      final a = 0.55 + 0.45 * math.cos(math.min(_warnung, 1) * math.pi * 4).abs();
      c.drawRect(ganz.deflate(8), stift(Nacht.glut.withValues(alpha: a), 16));
      // Ein Finger vor dem Mund sagt mehr als ein Wort.
      c.kreis(const Offset(300, 50), 46, Nacht.lampe);
      c.kreis(const Offset(300, 50), 40, const Color(0xFFF3CBB0));
      for (final q in const [-1.0, 1.0]) {
        c.oval(Rect.fromCenter(center: Offset(300 + q * 15, 42), width: 9, height: 12), Nacht.tinte);
        c.drawArc(Rect.fromCenter(center: Offset(300 + q * 15, 30), width: 18, height: 10), math.pi, math.pi, false, stift(Nacht.tinte, 3.5));
      }
      c.oval(const Rect.fromLTRB(289, 58, 311, 74), const Color(0xFFB4505A));
      final hand = Path()
        ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(293, 50, 307, 104), const Radius.circular(7)))
        ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(282, 86, 322, 116), const Radius.circular(13)));
      c.drawPath(hand, stift(Nacht.tinte, 5));
      c.flaeche(hand, Bunt.handschuh);
    }
  }

  void _draussen(Canvas c, Rect ganz) {
    c.save();
    c.translate(-blick * 400 + 0, 0);
    // Links die Gasse, rechts der Garten; das Haus steht dazwischen.
    c.kreis(const Offset(92, 20), 26, Nacht.mond);
    c.kreis(const Offset(82, 15), 22, const Color(0xFF151E46));
    for (var i = 0; i < 26; i++) {
      c.kreis(Offset(-220 + i * 47.0, 6 + (i * 53) % 150), 1.7, Nacht.blass.withValues(alpha: 0.7));
    }
    void haus(double x, double b, double h, Color f) {
      c.kasten(Rect.fromLTRB(x, 330 - h, x + b, 334), f);
      c.flaeche(Path()..addPolygon([Offset(x - 8, 330 - h), Offset(x + b / 2, 280 - h), Offset(x + b + 8, 330 - h)], true), Color.lerp(f, Nacht.tief, 0.35)!);
    }

    haus(-230, 130, 150, const Color(0xFF1C2654));
    haus(-90, 104, 190, const Color(0xFF202B5F));
    haus(30, 96, 130, const Color(0xFF1C2654));
    haus(620, 120, 140, const Color(0xFF1C2654));
    haus(760, 170, 190, const Color(0xFF202B5F));
    c.verlauf(Rect.fromLTRB(-400, 330, 1200, ganz.bottom + 4), const [Color(0xFF26346E), Nacht.tief]);
    // Das Haus, in dem gerade gesucht wird.
    c.block(const Rect.fromLTRB(268, 60, 534, 336), Nacht.wandHell, rund: 2);
    c.flaeche(Path()..addPolygon(const [Offset(250, 64), Offset(401, -40), Offset(552, 64)], true), Nacht.moebel);
    nachtfenster(c, const Rect.fromLTRB(352, 130, 450, 236), hell: 0.18);
    // Laternen.
    for (final x in const [-26.0, 700.0]) {
      c.strich(Offset(x, 330), Offset(x, 150), 7, Nacht.tief);
      c.schein(Offset(x, 138), 90, const Color(0x55FFD873));
      c.kasten(Rect.fromCenter(center: Offset(x, 138), width: 24, height: 30), Nacht.lampe, 5);
    }
    if (aufgabe.besuchUm(t) case (final b, final seit)) {
      final weg = klemm(seit / aufgabe.kommt), geht = weg < 1, danach = klemm((seit - aufgabe.kommt - (b.wer == Passant.waechter ? Schmiere.leuchtet : 0)) / 1.2);
      final x = b.links ? -170 + weg * 360 - danach * 260 : 970 - weg * 360 + danach * 260, zeigt = b.links ? 1.0 : -1.0;
      _passant(c, b.wer, Offset(x, 352), zeigt * (danach > 0 ? -1 : 1), geht || danach > 0, leuchtet: !geht && danach == 0);
    }
    // Der Busch, hinter dem man sitzt.
    c.restore();
    for (final (x, r) in const [(-10.0, 66.0), (70.0, 52.0), (150.0, 44.0), (236.0, 46.0), (318.0, 54.0), (404.0, 68.0)]) {
      c.kreis(Offset(x, ganz.bottom + 20 - math.sin(t * 0.8 + x) * 2), r, const Color(0xFF0C1230));
    }
    for (final s in const [0, 1]) {
      final an = seite != s;
      c.kreis(Offset(s == 0 ? 30 : 370, 200), 25, Nacht.tief.withValues(alpha: an ? 0.85 : 0.3));
      pfeil(c, Offset(s == 0 ? 29 : 371, 200), s == 0 ? math.pi : 0, 0.6, an ? Nacht.lampe : Nacht.kante.withValues(alpha: 0.4));
    }
  }

  void _passant(Canvas c, Passant wer, Offset fuss, double richtung, bool geht, {required bool leuchtet}) => c.um(fuss, 0, spiegel: richtung < 0, () {
    final s = geht ? math.sin(t * 8) : 0.0;
    switch (wer) {
      case Passant.waechter:
        c.boden(Offset.zero, 70, 0.2);
        c.strich(const Offset(-5, -46), Offset(-5 + s * 13, 0), 11, Nacht.tief);
        c.strich(const Offset(6, -46), Offset(6 - s * 13, 0), 11, Nacht.tief);
        c.block(const Rect.fromLTRB(-20, -110, 20, -38), const Color(0xFF3A3F63), rund: 13);
        c.kreis(const Offset(3, -126), 17, const Color(0xFFE8B48F));
        c.kasten(const Rect.fromLTRB(-16, -146, 18, -132), const Color(0xFF20243F), 5);
        c.kasten(const Rect.fromLTRB(8, -135, 28, -130), const Color(0xFF20243F), 3);
        c.strich(const Offset(4, -98), const Offset(34, -84), 10, const Color(0xFF3A3F63));
        c.schein(const Offset(40, -72), leuchtet ? 150 : 70, const Color(0x88FFE08A));
        c.kasten(const Rect.fromLTRB(32, -86, 48, -60), Nacht.lampe, 4);
        if (leuchtet) c.flaeche(Path()..addPolygon(const [Offset(46, -76), Offset(230, -240), Offset(250, -90)], true), const Color(0x44FFF0B0));
      case Passant.igel:
        c.boden(Offset.zero, 46, 0.2);
        for (var i = -5; i <= 5; i++) {
          c.strich(Offset(i * 3.4, -8), Offset(i * 5.6, -26 + (i * i) * 0.6), 4, const Color(0xFF6B5A4B));
        }
        c.oval(const Rect.fromLTRB(-20, -20, 18, 0), const Color(0xFF8A7461));
        c.flaeche(Path()..addPolygon(const [Offset(12, -14), Offset(30, -5), Offset(12, -1)], true), const Color(0xFFCDB197));
        c.kreis(const Offset(30, -5), 2.6, Nacht.tief);
        c.kreis(const Offset(17, -9), 1.8, Nacht.tief);
      case Passant.zeitung:
        c.boden(Offset.zero, 60, 0.2);
        c.strich(const Offset(-4, -36), Offset(-4 + s * 14, 0), 9, const Color(0xFF7C5A3A));
        c.strich(const Offset(5, -36), Offset(5 - s * 14, 0), 9, const Color(0xFF7C5A3A));
        c.block(const Rect.fromLTRB(-15, -84, 15, -30), const Color(0xFFB4553F), rund: 10);
        c.kreis(const Offset(2, -97), 14, const Color(0xFFF0C5A2));
        c.oval(const Rect.fromLTRB(-14, -114, 20, -99), const Color(0xFF55606E));
        c.kasten(const Rect.fromLTRB(-28, -66, -4, -36), const Color(0xFF93714C), 4);
        c.kasten(const Rect.fromLTRB(-25, -76, -8, -58), Nacht.papier, 2);
    }
  });
}

/// Oma steht Schmiere: Sie sieht jeden, verwechselt aber im Dunkeln schon einmal einen Igel mit einem Schutzmann.
class SchmiereSteht extends Kopf {
  SchmiereSteht(this.p, super.saat);
  @override
  final SchmierePosten p;
  double? _gewarnt;
  double _verzug = 0.6;
  bool _echt = false;

  @override
  void denke(double dt) {
    final b = p.aufgabe.besuchUm(p.t);
    if (b case (final wer, final seit)) {
      p.schau(wer.links ? 0 : 1);
      if (_gewarnt != wer.ab) {
        if (seit < _verzug) return;
        _gewarnt = wer.ab;
        _echt = wer.wer == Passant.waechter;
        _verzug = 0.35 + z.nextDouble() * 0.8;
        if (!_echt && z.nextBool()) return sagBald(wer.wer == Passant.igel ? 'schmiere_igel' : 'schmiere_zeitung', 4);
        p.ruf('psst');
        if (!_echt) {
          p.nach(1.5, () {
            sag(wer.wer == Passant.igel ? 'schmiere_igel' : 'schmiere_zeitung');
            p.ruf('weiter');
          });
        }
      }
      return;
    }
    if (_gewarnt != null && _echt) {
      _echt = false;
      p.ruf('weiter');
    }
  }
}

class SchmiereSucht extends Kopf {
  SchmiereSucht(this.p, super.saat);
  @override
  final SchmierePosten p;
  bool _still = false;
  double _seit = 0, _los = 1.4;
  int _offen = 0;

  @override
  void gerufen(String ruf) {
    _los = t + 0.25 + z.nextDouble() * 0.35;
    _still = ruf == 'psst';
    _seit = 0;
    if (_still) sagBald('schmiere_still', 9);
  }

  @override
  void denke(double dt) {
    _seit += dt;
    if (p.aufgabe.offen != _offen) {
      _offen = p.aufgabe.offen;
      sagBald('schmiere_fund', 4);
    }
    if (t < _los) return;
    // Ruft niemand „Weiter“, wird sie nach einer Weile ungeduldig.
    if (_still && _seit > 8) {
      _still = false;
      sag('schmiere_ungeduld');
    }
    p.h.unten = !_still;
  }
}
