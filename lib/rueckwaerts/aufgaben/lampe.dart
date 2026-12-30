import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';

enum Kleinkram { murmel, ente }

/// Murmeln liegen im Dunkeln herum. Eine Person hält die Lampe, die andere hebt auf, was in ihr Licht gerät.
///
/// Züge: `heb Nummer`.
class Lampe extends Aufgabe {
  Lampe(super.saat, super.stufe) {
    final z = wuerfel();
    final n = murmeln + 3;
    while (dinge.length < n) {
      final o = Offset(34 + z.nextInt(332).toDouble(), 74 + z.nextInt(290).toDouble());
      if (dinge.any((d) => (d.ort - o).distance < 62) || (o - const Offset(200, 220)).distance < 48) continue;
      dinge.add((was: dinge.length < murmeln ? Kleinkram.murmel : Kleinkram.ente, ort: o, farbe: z.nextInt(5)));
    }
    var wo = const Offset(330, 110);
    for (var i = 0; i < 24; i++) {
      final neu = Offset(50 + z.nextInt(300).toDouble(), 90 + z.nextInt(260).toDouble());
      katzenweg.add((von: wo, nach: neu, ruht: 1.6 + z.nextDouble() * 2.6));
      wo = neu;
    }
  }

  late final int murmeln = 5 + stufe;
  final List<({Kleinkram was, Offset ort, int farbe})> dinge = [];
  final List<({Offset von, Offset nach, double ruht})> katzenweg = [];
  final Set<int> weg = {};

  /// So weit reicht das Licht.
  double get radius => 66 - stufe * 5;

  int get gefunden => weg.where((i) => dinge[i].was == Kleinkram.murmel).length;
  @override
  bool get fertig => gefunden == murmeln;
  @override
  double get anteil => gefunden / murmeln;

  @override
  bool darf(int rolle, List<Object?> was) => switch (was) { ['heb', final int i] => rolle == 1 && i >= 0 && i < dinge.length && !weg.contains(i), _ => false };
  @override
  int tu(int rolle, List<Object?> was) {
    final i = was[1]! as int;
    weg.add(i);
    return dinge[i].was == Kleinkram.ente ? 2 : 0;
  }

  /// Wo die Katze nach so vielen Sekunden ist, und ob sie gerade läuft.
  ({Offset ort, bool laeuft, bool links}) katzeUm(double t) {
    var rest = t;
    for (final w in katzenweg) {
      final links = w.nach.dx < w.von.dx;
      if (rest < w.ruht) return (ort: w.von, laeuft: false, links: links);
      rest -= w.ruht;
      final dauer = (w.nach - w.von).distance / 46;
      if (rest < dauer) return (ort: Offset.lerp(w.von, w.nach, rest / dauer)!, laeuft: true, links: links);
      rest -= dauer;
    }
    return (ort: katzenweg.last.nach, laeuft: false, links: false);
  }
}

const _murmelfarben = [Color(0xFFFF7D6B), Color(0xFF7FD0FF), Color(0xFFFFE07A), Color(0xFF9BEFA9), Color(0xFFE6A6FF)];

/// Der Boden von oben: Dielen, Teppich, ein Bett am Rand.
void _boden(Canvas c, Rect ganz, {required bool plan}) {
  c.kasten(ganz, plan ? Nacht.tief : const Color(0xFF6E5138));
  for (var y = (ganz.top / 34).floor() * 34.0; y < ganz.bottom; y += 34) {
    c.strich(Offset(ganz.left, y), Offset(ganz.right, y), 1.6, plan ? Nacht.himmel : const Color(0xFF563D2A));
    for (var x = (ganz.left / 150).floor() * 150.0 + ((y ~/ 34).isEven ? 0 : 75); x < ganz.right; x += 150) {
      c.strich(Offset(x, y), Offset(x, y + 34), 1.6, plan ? Nacht.himmel : const Color(0xFF563D2A));
    }
  }
  final teppich = plan ? Nacht.himmel : const Color(0xFF8E3F45);
  c.kreis(const Offset(200, 220), 118, teppich);
  c.drawCircle(const Offset(200, 220), 100, stift(plan ? Nacht.wandHell : const Color(0xFFE2B26A), 4));
  c.drawCircle(const Offset(200, 220), 62, stift(plan ? Nacht.wandHell : const Color(0xFFD98A55), 3));
  // Das Bett mit jemandem darin.
  c.kasten(const Rect.fromLTRB(104, -40, 296, 52), plan ? Nacht.moebel : const Color(0xFF7A4B2B), 8);
  c.kasten(const Rect.fromLTRB(112, -40, 288, 44), plan ? Nacht.moebelHell : const Color(0xFFDCE4F2), 10);
  c.kasten(const Rect.fromLTRB(112, 2, 288, 44), plan ? Nacht.kante : const Color(0xFF7FA0C8), 10);
}

class LampePosten extends Posten {
  LampePosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Lampe aufgabe;

  /// Wo die Lampe hier zu sehen ist, und wohin sie will.
  Offset lampe = const Offset(200, 220), ziel = const Offset(200, 220), kreuz = const Offset(200, 220);
  bool _mitTasten = false;
  double _aufKatze = 0, _schont = 0, _zittert = 9;
  Offset? _letztes;
  int _gesehen = 0;

  bool get haelt => rolle == 0;
  ({Offset ort, bool laeuft, bool links}) get katzeJetzt => aufgabe.katzeUm(t);
  double get katzeWach => klemm(_aufKatze / 0.9);

  @override
  List<String> get rufe => haelt ? const ['siehst', 'katze'] : const ['links', 'rechts', 'hoch', 'runter', 'halt'];

  Offset _inBuehne(Offset o) => Offset(klemm(o.dx, 14, 386), klemm(o.dy, 14, 392));

  @override
  void tick(double dt) {
    _zittert += dt;
    if (aufgabe.gefunden != _gesehen) _gesehen = aufgabe.gefunden;
    if (!haelt) {
      lampe += (ziel - lampe) * klemm(dt * 9);
      if (h.x != 0 || h.y != 0) {
        _mitTasten = true;
        kreuz = _inBuehne(kreuz + Offset(h.x, h.y) * 210 * dt);
      }
      return;
    }
    if (h.x != 0 || h.y != 0) ziel = _inBuehne(ziel + Offset(h.x, h.y) * 190 * dt);
    if (h.unten && h.zeiger != null) ziel = _inBuehne(h.zeiger! - const Offset(0, 34));
    final d = ziel - lampe, weit = d.distance, schritt = 330 * dt;
    lampe = weit <= schritt ? ziel : lampe + d / weit * schritt;
    if (_letztes == null || (_letztes! - lampe).distance > 3) {
      _letztes = lampe;
      zeig(['l', lampe.dx.round(), lampe.dy.round()]);
    }
    _schont -= dt;
    if (_schont <= 0 && (katzeJetzt.ort - lampe).distance < aufgabe.radius + 6) {
      _aufKatze += dt;
      if (_aufKatze > 0.9) {
        _aufKatze = 0;
        _schont = 3.2;
        funk.klang('miau', 0.9);
        funk.tu(const ['laut', 2]);
      }
    } else {
      _aufKatze = math.max(0, _aufKatze - dt * 2);
    }
  }

  @override
  void wink(List<Object?> was) {
    if (was case ['l', final num x, final num y]) ziel = Offset(x.toDouble(), y.toDouble());
  }

  @override
  void druck(Offset? wo) {
    if (haelt) return;
    _mitTasten = wo == null;
    final o = wo ?? kreuz;
    if ((o - lampe).distance > aufgabe.radius + 6) return;
    final nah = [for (final (i, d) in aufgabe.dinge.indexed) if (!aufgabe.weg.contains(i) && (d.ort - o).distance < 26) i]..sort((a, b) => (aufgabe.dinge[a].ort - o).distance.compareTo((aufgabe.dinge[b].ort - o).distance));
    if (nah.isEmpty) return;
    final ente = aufgabe.dinge[nah.first].was == Kleinkram.ente;
    if (ente) _zittert = 0;
    funk.klang(ente ? (funk.akte ? 'glocke' : 'ente') : 'murmel', 0.8);
    funk.tu(['heb', nah.first]);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) => _boden(c, ganz, plan: haelt);

  void _ding(Canvas c, ({Kleinkram was, Offset ort, int farbe}) d) {
    switch (d.was) {
      case Kleinkram.murmel:
        final f = _murmelfarben[d.farbe];
        c.boden(d.ort + const Offset(3, 7), 24, 0.5, 0.4);
        c.ball(d.ort, 10, f);
        c.zug(Path()..addArc(Rect.fromCircle(center: d.ort, radius: 5), 0.4, 2.2), 2.4, const Color(0xCCFFFFFF));
        c.kreis(d.ort - const Offset(4, 4), 2.6, const Color(0xFFFFFFFF));
      case Kleinkram.ente when funk.akte:
        // Statt einer Ente ein Glöckchen vom Schlitten.
        c.boden(d.ort + const Offset(3, 9), 26, 0.5, 0.4);
        c.um(d.ort, (d.farbe - 2) * 0.25, () {
          c.zug(Path()..addArc(Rect.fromCircle(center: const Offset(0, -13), radius: 4), math.pi * 0.8, math.pi * 1.4), 2.6, const Color(0xFFB07A26));
          c.flaeche(
            Path()
              ..moveTo(-13, 10)
              ..quadraticBezierTo(-9, 4, -9, -3)
              ..arcToPoint(const Offset(9, -3), radius: const Radius.circular(9))
              ..quadraticBezierTo(9, 4, 13, 10)
              ..close(),
            const Color(0xFFE9B949),
          );
          c.strich(const Offset(-12, 8), const Offset(12, 8), 3, const Color(0xFFB07A26));
          c.kreis(const Offset(0, 13), 3.4, const Color(0xFF8A5B1C));
          c.zug(Path()..addArc(const Rect.fromLTRB(-6, -8, 4, 6), math.pi, 1.1), 2.2, const Color(0xAAFFFFFF));
        });
      case Kleinkram.ente:
        c.um(d.ort, d.farbe - 2.0, () {
          c.oval(const Rect.fromLTRB(-15, -9, 11, 11), const Color(0xFFFFD23F));
          c.kreis(const Offset(10, -5), 8, const Color(0xFFFFDC63));
          c.flaeche(Path()..addPolygon(const [Offset(16, -8), Offset(25, -4), Offset(16, -1)], true), const Color(0xFFFF8A3C));
          c.kreis(const Offset(12, -7), 1.8, Nacht.tinte);
        });
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    final r = aufgabe.radius, k = katzeJetzt;
    if (haelt) {
      c.schein(lampe, r * 1.5, const Color(0x88FFE08A));
      c.kreis(lampe, r, const Color(0x66FFF0B8));
      c.drawCircle(lampe, r, stift(Nacht.lampe, 3));
      katze(c, k.ort, links: k.links, geht: k.laeuft ? t * 9 : 0, f: const Color(0xFF000414), augen: katzeWach > 0 ? Nacht.rot : Nacht.lampe);
      if (katzeWach > 0) c.drawArc(Rect.fromCircle(center: k.ort, radius: 42), -math.pi / 2, katzeWach * 2 * math.pi, false, stift(Nacht.rot, 6));
      // Der Griff der Lampe: So deckt der Finger das Licht nicht zu.
      c.um(lampe + Offset(0, r + 4), 0, () {
        c.kasten(const Rect.fromLTRB(-11, 0, 11, 40), Nacht.moebelHell, 6);
        c.kasten(const Rect.fromLTRB(-15, -4, 15, 12), Nacht.kante, 5);
      });
      return;
    }
    // Schwarz, und darin ein Loch aus Licht.
    final kreis = Rect.fromCircle(center: lampe, radius: r);
    c.save();
    c.clipPath(Path()..addOval(kreis));
    for (final (i, d) in aufgabe.dinge.indexed) {
      if (!aufgabe.weg.contains(i) && (d.ort - lampe).distance < r + 26) _ding(c, d);
    }
    if ((k.ort - lampe).distance < r + 50) katze(c, k.ort, links: k.links, geht: k.laeuft ? t * 9 : 0, f: const Color(0xFF2A2430));
    c.schein(lampe, r * 1.1, const Color(0x55FFE7A0));
    c.restore();
    final alles = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(ganz.inflate(4))
      ..addOval(kreis);
    c.flaeche(alles, const Color(0xFA070A1C));
    c.drawCircle(lampe, r, stift(const Color(0x88FFD873), 4));
    if (_mitTasten) visier(c, kreuz, 16);
    for (var i = 0; i < aufgabe.murmeln; i++) {
      final m = Offset(200 + (i - (aufgabe.murmeln - 1) / 2) * 26, ganz.bottom - 20);
      i < aufgabe.gefunden ? c.ball(m, 9, _murmelfarben[i % 5]) : c.drawCircle(m, 8, stift(Nacht.kante, 2.4));
    }
    if (_zittert < 0.6) c.drawCircle(lampe, r + _zittert * 90, stift(Nacht.rot.withValues(alpha: 1 - _zittert / 0.6), 6));
  }
}

/// Oma hält die Lampe: Sie leuchtet dahin, wohin man sie ruft, und sonst der Reihe nach.
class LampeHaelt extends Kopf {
  LampeHaelt(this.p, super.saat);
  @override
  final LampePosten p;
  Offset _weg = const Offset(1, 0);
  double _seitRuf = 9, _wende = 1;
  bool _haelt = false;

  @override
  void gerufen(String ruf) {
    _seitRuf = 0;
    _haelt = ruf == 'halt';
    _weg = switch (ruf) { 'links' => const Offset(-1, 0), 'rechts' => const Offset(1, 0), 'hoch' => const Offset(0, -1), 'runter' => const Offset(0, 1), _ => Offset.zero };
    if (_haelt) sagBald('lampe_halt', 6);
  }

  @override
  void denke(double dt) {
    _seitRuf += dt;
    p.h.unten = false;
    final k = p.katzeJetzt.ort, nah = (k - p.lampe).distance < p.aufgabe.radius + 26;
    if (nah && !_haelt) {
      final w = p.lampe - k, d = w.distance;
      p.ziel = p._inBuehne(p.lampe + (d < 1 ? const Offset(60, 0) : w / d * 60));
      sagBald('lampe_katze', 7);
      return;
    }
    if (_haelt && _seitRuf < 4) return;
    if (_seitRuf < 1.5) {
      p.ziel = p._inBuehne(p.ziel + _weg * 80 * dt);
      return;
    }
    if (_seitRuf < 5) return;
    // Niemand sagt etwas, also Zeile für Zeile.
    _haelt = false;
    if (p.ziel.dx > 350) _wende = -1;
    if (p.ziel.dx < 50) _wende = 1;
    p.ziel = p._inBuehne(Offset(p.ziel.dx + _wende * 58 * dt, p.ziel.dy + 9 * dt));
    if (p.ziel.dy > 370) p.ziel = Offset(p.ziel.dx, 90);
  }
}

/// Oma sucht: Sie hebt auf, was still im Licht liegt, und sagt, wo es eben noch geblitzt hat.
class LampeSucht extends Kopf {
  LampeSucht(this.p, super.saat);
  @override
  final LampePosten p;
  final Map<int, double> _imLicht = {};

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    int? nah;
    var weit = 190.0;
    for (final (i, d) in a.dinge.indexed) {
      if (d.was != Kleinkram.murmel || a.weg.contains(i)) continue;
      final w = (d.ort - p.lampe).distance;
      if (w < a.radius - 6) {
        final seit = _imLicht[i] = (_imLicht[i] ?? 0) + dt;
        if (seit < 0.1) rufBald('halt', 1.4);
        if (seit > 0.75) {
          _imLicht.remove(i);
          p.druck(d.ort);
          return sagBald(a.gefunden + 1 >= a.murmeln ? 'lampe_alle' : 'lampe_hab', 2.5);
        }
        return;
      }
      _imLicht.remove(i);
      if (w < weit) (nah, weit) = (i, w);
    }
    if (t < 2.4 || z.nextDouble() > dt * 0.7) return;
    if (nah case final i?) {
      final d = a.dinge[i].ort - p.lampe;
      rufBald(d.dx.abs() > d.dy.abs() ? (d.dx < 0 ? 'links' : 'rechts') : (d.dy < 0 ? 'hoch' : 'runter'), 1.7);
    } else {
      sagBald('lampe_nichts', 5);
    }
  }
}
