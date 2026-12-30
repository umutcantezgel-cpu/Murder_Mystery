import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';

/// Was in einem Zimmer herumsteht und etwas über seine Leute erzählt.
enum Wandding { foto, pokal, brief, kalender, schiff, gemaelde, urkunde, buch, hut, instrument, pflanze, spielzeug }

/// Ein Anruf: was im Zimmer zu lesen ist, und was am Telefon gefragt wird. Die erste Antwort ist die richtige.
typedef Gespraech = ({List<({Wandding was, String text})> dinge, List<({String frage, int ding, List<String> antworten})> fragen});

/// Eine Person hält jemanden am Telefon fest, die andere steht derweil in dessen Zimmer und sucht die Antworten.
///
/// Rolle null telefoniert. Züge: `sag Nummer Antwort`, `schweig Nummer Mal`, wenn die Geduld um ist.
class Telefon extends Aufgabe {
  Telefon(super.saat, super.stufe, this.gespraech) {
    final z = wuerfel();
    plaetze = [for (var i = 0; i < gespraech.dinge.length; i++) i]..shuffle(z);
    reihen = [for (final f in gespraech.fragen) [for (var i = 0; i < f.antworten.length; i++) i]..shuffle(z)];
  }

  final Gespraech gespraech;

  /// Welches Ding auf welchem Platz steht, und in welcher Reihenfolge die Antworten kommen.
  late final List<int> plaetze;
  late final List<List<int>> reihen;
  int nr = 0, geschwiegen = 0;
  final Set<int> falsch = {};

  double get geduld => 34.0 - stufe * 4;
  int get _j => math.min(nr, gespraech.fragen.length - 1);
  ({String frage, int ding, List<String> antworten}) get jetzt => gespraech.fragen[_j];
  List<int> get reihe => reihen[_j];

  @override
  bool get fertig => nr >= gespraech.fragen.length;
  @override
  double get anteil => nr / gespraech.fragen.length;
  @override
  bool darf(int rolle, List<Object?> was) => switch (was) {
    ['sag', final int n, final int i] => !fertig && rolle == 0 && n == nr && i >= 0 && i < jetzt.antworten.length && !falsch.contains(i),
    ['schweig', final int n, final int mal] => !fertig && rolle == 0 && n == nr && mal == geschwiegen,
    _ => false,
  };
  @override
  int tu(int rolle, List<Object?> was) {
    if (was.first == 'schweig') {
      geschwiegen++;
      return 1;
    }
    final i = was[2]! as int;
    if (i != 0) {
      falsch.add(i);
      return 2;
    }
    nr++;
    falsch.clear();
    return 0;
  }
}

class TelefonPosten extends Posten {
  TelefonPosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Telefon aufgabe;
  bool get spricht => rolle == 0;

  /// Am Telefon: wie lange schon niemand etwas sagt. Im Zimmer: worauf die Taschenlampe zeigt.
  double seit = 0, _gut = 9, _pech = 9;
  int? offen;
  int stelle = 0;
  bool _mitTasten = false;
  int _nr = 0, _patzer = 0;
  Offset _licht = const Offset(200, 200);

  @override
  List<String> get rufe => spricht ? ['q_${aufgabe._j}'] : [if (offen != null) 'd_${aufgabe.plaetze[offen!]}', 'frag'];
  @override
  String? rufworte(String ruf) => switch (ruf[0]) {
    'q' => aufgabe.gespraech.fragen[int.parse(ruf.substring(2))].frage,
    'd' => aufgabe.gespraech.dinge[int.parse(ruf.substring(2))].text,
    _ => null,
  };
  @override
  String rufknopf(String ruf) => switch (ruf[0]) { 'q' => 'frage_lesen', 'd' => 'ding_lesen', _ => ruf };

  @override
  List<String> get wahl => spricht && !aufgabe.fertig ? [for (final i in aufgabe.reihe) if (!aufgabe.falsch.contains(i)) aufgabe.jetzt.antworten[i]] : const [];
  @override
  void waehle(int i) {
    final da = [for (final x in aufgabe.reihe) if (!aufgabe.falsch.contains(x)) x];
    if (i < da.length) funk.tu(['sag', aufgabe.nr, da[i]]);
  }

  @override
  String? get schild => spricht ? (aufgabe.fertig ? null : aufgabe.jetzt.frage) : (offen == null ? null : aufgabe.gespraech.dinge[aufgabe.plaetze[offen!]].text);

  @override
  void tick(double dt) {
    _gut += dt;
    _pech += dt;
    final patzer = aufgabe.falsch.length + aufgabe.geschwiegen;
    if (aufgabe.nr != _nr) {
      _nr = aufgabe.nr;
      _patzer = aufgabe.geschwiegen;
      _gut = 0;
      seit = 0;
      funk.klang('ja', 0.6);
    } else if (patzer != _patzer) {
      _patzer = patzer;
      _pech = 0;
      seit = 0;
      funk.klang('nein', 0.6);
    }
    if (!spricht) {
      if (h.zeiger != null && !_mitTasten) _licht += (h.zeiger! - _licht) * klemm(dt * 8);
      if (_mitTasten) _licht += (platz(stelle).center - _licht) * klemm(dt * 10);
      return;
    }
    if (aufgabe.fertig) return;
    seit += dt;
    if (seit > aufgabe.geduld) {
      seit = 0;
      funk.tu(['schweig', aufgabe.nr, aufgabe.geschwiegen]);
    }
  }

  static Rect platz(int i) => Rect.fromLTWH(26 + (i % 3) * 119, 26 + (i ~/ 3) * 168, 110, 128);

  @override
  void druck(Offset? wo) {
    if (spricht) return;
    _mitTasten = wo == null;
    if (wo == null) return schau(stelle);
    for (var i = 0; i < aufgabe.plaetze.length; i++) {
      if (platz(i).inflate(4).contains(wo)) return schau(i);
    }
  }

  void schau(int i) {
    if (offen == i) return;
    offen = i;
    stelle = i;
    funk.klang('nimm', 0.5);
  }

  @override
  void wisch(Seite s) {
    if (spricht) return;
    _mitTasten = true;
    stelle = (stelle ~/ 3 + s.y.round()).clamp(0, 1) * 3 + (stelle % 3 + s.x.round()).clamp(0, 2);
  }

  @override
  Object get hintenVon => 0;
  @override
  void maleHinten(Canvas c, Rect ganz) {
    if (!spricht) {
      zimmer(c, ganz, 366, wand: const Color(0xFF4A3350));
      return;
    }
    // Zwei Hälften: hier die Telefonzelle, dort das Bett, aus dem jemand geklingelt wurde.
    c.verlauf(ganz, const [Color(0xFF3A2247), Color(0xFF21163A)]);
    c.schein(const Offset(200, 180), 300, const Color(0x44FFC58A));
  }

  @override
  void male(Canvas c, Rect ganz) {
    spricht ? _amTelefon(c, ganz) : _imZimmer(c, ganz);
  }

  void _amTelefon(Canvas c, Rect ganz) {
    final rest = 1 - klemm(seit / aufgabe.geduld), miene = _pech < 1.6 ? Miene.streng : (_gut < 1.8 ? Miene.froh : (rest < 0.3 ? Miene.streng : Miene.ruhig));
    c.kreis(const Offset(200, 206), 172, const Color(0xFF52325C));
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: const Offset(200, 206), radius: 172)));
    // Kissen und Bettdecke.
    c.block(const Rect.fromLTRB(40, 90, 360, 330), const Color(0xFFE9E0F2), rund: 60);
    gast(c, funk.wirt, const Offset(196, 200), gross: 1.25, miene: miene, takt: t, nick: math.sin(t * 2.1) * 0.3, hut: false);
    _nachtmuetze(c, const Offset(196, 200), 1.25);
    c.block(const Rect.fromLTRB(0, 330, 400, 460), const Color(0xFF7C9CD0), rund: 30);
    // Der Hörer am Ohr.
    c.um(const Offset(268, 214), 0.18, () {
      c.block(const Rect.fromLTRB(-12, -46, 12, 62), Nacht.tinte, rund: 11);
      c.block(const Rect.fromLTRB(-26, -58, 14, -26), Nacht.tinte, rund: 13);
      c.block(const Rect.fromLTRB(-26, 40, 14, 74), Nacht.tinte, rund: 13);
    });
    c.restore();
    c.drawArc(Rect.fromCircle(center: const Offset(200, 206), radius: 178), -math.pi / 2, 2 * math.pi, false, stift(const Color(0xFF2E1D3E), 12));
    c.drawArc(Rect.fromCircle(center: const Offset(200, 206), radius: 178), -math.pi / 2, rest * 2 * math.pi, false, stift(rest < 0.3 ? Nacht.rot : Nacht.lampe, 12));
    if (_pech < 0.6) c.drawCircle(const Offset(200, 206), 178, stift(Nacht.rot.withValues(alpha: 1 - _pech / 0.6), 20));
  }

  void _imZimmer(Canvas c, Rect ganz) {
    for (final (i, d) in aufgabe.plaetze.indexed) {
      wandding(c, aufgabe.gespraech.dinge[d].was, platz(i).center, offen == i ? 1.12 : 1);
    }
    final kreis = Rect.fromCircle(center: _licht, radius: 96);
    c.flaeche(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(ganz.inflate(4))
        ..addOval(kreis),
      const Color(0x960B1026),
    );
    c.schein(_licht, 120, const Color(0x33FFE7A0));
    if (offen case final i?) c.drawRRect(RRect.fromRectAndRadius(platz(i).inflate(2), const Radius.circular(12)), stift(Nacht.lampe, 5));
    if (_mitTasten && offen != stelle) wahlrahmen(c, platz(stelle).inflate(4), 12);
  }
}

/// Eine Schlafmütze über jedem Haar.
void nachtmuetze(Canvas c, Offset m, double gross) => _nachtmuetze(c, m, gross);
void _nachtmuetze(Canvas c, Offset m, double gross) => c.um(m, 0, gross: gross, () {
  c.form(
    Path()
      ..moveTo(-54, -26)
      ..cubicTo(-50, -92, 26, -116, 74, -58)
      ..cubicTo(82, -40, 84, -20, 80, -2)
      ..cubicTo(66, -34, 56, -40, 52, -26)
      ..close(),
    const Color(0xFF6C86D6),
  );
  c.block(const Rect.fromLTRB(-60, -38, 60, -18), Nacht.papier, rund: 10);
  c.ball(const Offset(80, 6), 12, Nacht.papier);
});

/// Ein Ding an der Wand oder auf einem Brettchen, rund 100 mal 110.
void wandding(Canvas c, Wandding was, Offset m, double gross) => c.um(m, 0, gross: gross, () {
  const gold = Color(0xFFD9A54A), goldD = Color(0xFF9A6E28), rahmen = Color(0xFF8A5A34);
  void brett() {
    c.block(const Rect.fromLTRB(-48, 38, 48, 47), rahmen, rund: 2);
  }

  void rahme(Rect r, Color innen) {
    c.kasten(r.shift(const Offset(3, 5)), const Color(0x66000000), 4);
    c.block(r, gold, rund: 4, schatten: goldD);
    c.kasten(r.deflate(8), innen, 2);
  }

  switch (was) {
    case Wandding.foto:
      rahme(const Rect.fromLTRB(-40, -48, 40, 46), const Color(0xFFCDBB98));
      c.kreis(const Offset(-10, -12), 11, const Color(0xFF6B5B48));
      c.kreis(const Offset(14, -8), 9, const Color(0xFF7D6B55));
      c.kasten(const Rect.fromLTRB(-26, 0, 6, 38), const Color(0xFF6B5B48), 8);
      c.kasten(const Rect.fromLTRB(4, 3, 26, 38), const Color(0xFF7D6B55), 8);
    case Wandding.pokal:
      brett();
      c.drawCircle(const Offset(-25, -20), 12, stift(goldD, 5));
      c.drawCircle(const Offset(25, -20), 12, stift(goldD, 5));
      c.form(
        Path()
          ..moveTo(-26, -44)
          ..lineTo(26, -44)
          ..quadraticBezierTo(24, 4, 5, 8)
          ..lineTo(6, 22)
          ..lineTo(18, 28)
          ..lineTo(18, 38)
          ..lineTo(-18, 38)
          ..lineTo(-18, 28)
          ..lineTo(-6, 22)
          ..lineTo(-5, 8)
          ..quadraticBezierTo(-24, 4, -26, -44)
          ..close(),
        gold,
        schatten: goldD,
      );
      c.funkel(const Offset(-8, -26), 9);
    case Wandding.brief:
      zettel(c, const Rect.fromLTRB(-36, -44, 34, 42), dreh: -0.06);
      for (var i = 0; i < 6; i++) {
        c.strich(Offset(-26, -28 + i * 10.0), Offset(i == 5 ? 0 : 24, -30 + i * 10.0), 2.4, const Color(0xFF6A7AA8));
      }
      c.ball(const Offset(18, 32), 8, Nacht.rot);
    case Wandding.kalender:
      c.kasten(const Rect.fromLTRB(-33, -42, 39, 48), const Color(0x66000000), 4);
      c.kasten(const Rect.fromLTRB(-36, -46, 36, 44), Nacht.papier, 4);
      c.kasten(const Rect.fromLTRB(-36, -46, 36, -24), Nacht.rot, 4);
      for (var i = 0; i < 20; i++) {
        c.kasten(Rect.fromLTWH(-29 + (i % 5) * 12.4, -16 + (i ~/ 5) * 14.0, 8, 8), i == 12 ? Nacht.rot : const Color(0xFFC9B48C), 2);
      }
    case Wandding.schiff:
      brett();
      c.block(const Rect.fromLTRB(-46, -8, 40, 36), const Color(0x8895C7E8), rund: 20);
      c.kasten(const Rect.fromLTRB(38, 6, 52, 20), const Color(0x8895C7E8), 3);
      c.flaeche(Path()..addPolygon(const [Offset(-30, 18), Offset(26, 18), Offset(18, 30), Offset(-22, 30)], true), rahmen);
      c.strich(const Offset(-4, 18), const Offset(-4, -5), 2.4, rahmen);
      c.flaeche(Path()..addPolygon(const [Offset(-2, -4), Offset(18, 14), Offset(-2, 14)], true), Nacht.papier);
      c.flaeche(Path()..addPolygon(const [Offset(-6, -2), Offset(-22, 14), Offset(-6, 14)], true), Nacht.papier);
    case Wandding.gemaelde:
      rahme(const Rect.fromLTRB(-48, -38, 48, 38), const Color(0xFF86B7D9));
      c.flaeche(Path()..addPolygon(const [Offset(-40, 30), Offset(-14, -16), Offset(8, 14), Offset(20, -4), Offset(40, 30)], true), const Color(0xFF5B8A5E));
      c.kreis(const Offset(24, -18), 7, Nacht.lampe);
    case Wandding.urkunde:
      rahme(const Rect.fromLTRB(-46, -36, 46, 36), Nacht.papier);
      c.kasten(const Rect.fromLTRB(-22, -20, 22, -14), Nacht.tinte, 2);
      for (var i = 0; i < 3; i++) {
        c.strich(Offset(-30, -4 + i * 8.0), Offset(30, -4 + i * 8.0), 1.8, const Color(0xFFA8957A));
      }
      c.ball(const Offset(24, 20), 7, Nacht.rot);
    case Wandding.buch:
      brett();
      for (final (x, h, f) in const [(-34.0, 58.0, Color(0xFF8E3F45)), (-20.0, 66.0, Color(0xFF3F6A8E)), (-5.0, 54.0, Color(0xFF5B8A5E)), (9.0, 70.0, Color(0xFFB98A34))]) {
        c.block(Rect.fromLTRB(x, 38 - h, x + 13, 38), f, rund: 2);
        c.kasten(Rect.fromLTRB(x + 2, 46 - h, x + 11, 50 - h), gold);
      }
      c.um(const Offset(34, 10), 0.24, () => c.block(const Rect.fromLTRB(-6, -30, 7, 28), const Color(0xFF7B4FA0), rund: 2));
    case Wandding.hut:
      c.ball(const Offset(0, -34), 5, goldD);
      c.oval(const Rect.fromLTRB(-46, 4, 46, 28), const Color(0xFF3F4A6E));
      c.form(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-28, -34, 28, 16), topLeft: const Radius.circular(20), topRight: const Radius.circular(20))), const Color(0xFF55639A));
      c.kasten(const Rect.fromLTRB(-28, 2, 28, 13), Nacht.rot);
    case Wandding.instrument:
      c.um(const Offset(0, 6), 0.35, () {
        c.block(const Rect.fromLTRB(-4, -62, 4, 4), const Color(0xFF4A2C1A), rund: 2);
        c.ball(const Offset(0, -2), 20, const Color(0xFFC9783B));
        c.ball(const Offset(0, 24), 26, const Color(0xFFC9783B));
        c.kreis(const Offset(0, 6), 7, Nacht.tinte);
        for (final x in const [-2.0, 2.0]) {
          c.strich(Offset(x, -58), Offset(x, 30), 1, Nacht.papier);
        }
      });
    case Wandding.pflanze:
      brett();
      for (final w in const [-0.9, -0.45, 0.0, 0.45, 0.9]) {
        c.um(const Offset(0, 14), w, () => c.flaeche(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(-12, -30, 0, -56)
            ..quadraticBezierTo(12, -30, 0, 0),
          w == 0 ? const Color(0xFF7CC08C) : const Color(0xFF5BA06E),
        ));
      }
      c.form(Path()..addPolygon(const [Offset(-20, 10), Offset(20, 10), Offset(14, 38), Offset(-14, 38)], true), const Color(0xFFC96F4A));
    case Wandding.spielzeug:
      brett();
      // Ein Schaukelpferd.
      c.zug(Path()..addArc(const Rect.fromLTRB(-44, -30, 44, 38), 0.5, 2.1), 6, Nacht.rot);
      c.strich(const Offset(-18, 4), const Offset(-24, 32), 6, const Color(0xFFD8C2A0));
      c.strich(const Offset(14, 4), const Offset(20, 32), 6, const Color(0xFFD8C2A0));
      c.block(const Rect.fromLTRB(-26, -14, 22, 10), const Color(0xFFEBD8B8), rund: 11);
      c.um(const Offset(22, -12), 0.5, () {
        c.block(const Rect.fromLTRB(-8, -30, 8, 8), const Color(0xFFEBD8B8), rund: 7);
        c.block(const Rect.fromLTRB(-8, -34, 20, -18), const Color(0xFFEBD8B8), rund: 7);
        c.strich(const Offset(-8, -30), const Offset(-10, 2), 6, rahmen);
      });
      c.kasten(const Rect.fromLTRB(-12, -18, 8, -6), Nacht.rot, 4);
  }
});

/// Oma telefoniert: Sie gibt die Frage weiter und sagt, was man ihr vorliest.
class TelefonSpricht extends Kopf {
  TelefonSpricht(this.p, super.saat);
  @override
  final TelefonPosten p;
  int _nr = -1;
  double _wann = 1.4, _sagt = -1;
  int _antwort = 0;

  @override
  void gerufen(String ruf) {
    final a = p.aufgabe;
    if (a.fertig) return;
    if (ruf == 'frag') _wann = math.min(_wann, t + 0.5);
    if (!ruf.startsWith('d_')) return;
    // Passt es zur Frage, weiß sie Bescheid. Sonst sagt sie eben irgendetwas.
    final passt = int.parse(ruf.substring(2)) == a.jetzt.ding, falsche = [for (final i in a.reihe) if (i != 0 && !a.falsch.contains(i)) i];
    if (!passt && (falsche.isEmpty || z.nextInt(6) > 0)) return sagBald('telefon_hilft_nicht', 2);
    _antwort = passt ? 0 : falsche[z.nextInt(falsche.length)];
    _sagt = t + 1.1;
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.fertig) return;
    if (_nr != a.nr) {
      _nr = a.nr;
      _wann = t + 1.3;
      _sagt = -1;
    }
    if (_sagt >= 0 && t > _sagt) {
      _sagt = -1;
      final da = [for (final x in a.reihe) if (!a.falsch.contains(x)) x], i = da.indexOf(_antwort);
      if (i >= 0) p.waehle(i);
      return;
    }
    if (t < _wann) return;
    _wann = t + 12;
    p.funk.rufe('q_${a._j}');
  }
}

/// Oma schaut sich im Zimmer um und liest vor.
class TelefonSchaut extends Kopf {
  TelefonSchaut(this.p, super.saat);
  @override
  final TelefonPosten p;
  double _wann = 2;
  bool _weiss = false;
  final List<int> _reihe = [];

  @override
  void gerufen(String ruf) {
    if (!ruf.startsWith('q_')) return;
    _weiss = true;
    _wann = t + 0.9;
    _reihe.clear();
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.fertig || t < _wann) return;
    if (!_weiss) {
      _wann = t + 6;
      return sag('telefon_was');
    }
    if (_reihe.isEmpty) {
      _reihe.addAll([for (var i = 0; i < a.plaetze.length; i++) i]..shuffle(z));
      // Ganz planlos ist sie nicht: Das Richtige ist nie das letzte.
      final gut = a.plaetze.indexOf(a.jetzt.ding), bei = _reihe.indexOf(gut);
      if (bei > 3) {
        _reihe
          ..removeAt(bei)
          ..insert(z.nextInt(3), gut);
      }
    }
    final i = _reihe.removeAt(0);
    p.schau(i);
    p.funk.rufe('d_${a.plaetze[i]}');
    _wann = t + 3.6;
  }
}
