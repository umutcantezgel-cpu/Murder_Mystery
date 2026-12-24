import 'dart:math' as math;
import 'dart:ui';

import '../stil/mappe/material.dart' show MaterialZufall;
import 'handgriff.dart';

/// Einer aus der Runde. Er verrät sich durch ein Geräusch, durch seine Hand und durch seinen Ärmel.
class KuhGast {
  KuhGast(Map<String, Object?> d, this.nr)
    : id = d.text('id'),
      ruf = d.text('text'),
      klang = d.text('klang'),
      tasten = d.worte('zeilen'),
      pech = d.text('pech'),
      antwort = d.text('antwort');

  final int nr;
  final String id;

  /// Was man hört, als Wort („Bumm, tss“), und der Klang dazu.
  final String ruf, klang;

  /// Horchen, Hand, Ärmel.
  final List<String> tasten;

  /// Was er sagt, wenn man ihn für jemand anderen hält, und wenn man ihn erkennt.
  final String pech, antwort;

  Offset wo = Offset.zero, ziel = Offset.zero;

  /// Wo er zuletzt zu hören war und wie lange das her ist.
  Offset ring = Offset.zero;
  double alt = 99;

  /// So oft weicht er noch aus, und wie lange er dabei schon rennt.
  int weicht = 2;
  double flucht = 9;
  bool lacht = false;
}

enum KuhEreignis { ruf, ausgewichen, gestossen, gefangen }

/// Blinde Kuh: Man geht im Dunkeln umher, hört, wo jemand steht, hält ihn am Ärmel fest und errät ihn.
/// Das Feld misst etwa zwölf mal neun Schritte, hochkant neun mal zwölf.
class BlindeKuhSpiel {
  BlindeKuhSpiel(Map<String, Object?> szene)
    : gaeste = [for (final (i, g) in szene.liste('gaeste').indexed) KuhGast(g, i)],
      auch = szene.worte('auch'),
      _genug = szene.ganz('genug', szene.liste('gaeste').length),
      _z = MaterialZufall(szene.text('id', szene.text('titel')).codeUnits.fold(7, (a, b) => a * 31 + b) & 0xffff) {
    stelleAuf(const Size(9, 12));
  }

  final List<KuhGast> gaeste;

  /// Wer noch zur Wahl steht, aber gar nicht mitspielt.
  final List<String> auch;
  final int _genug;
  final MaterialZufall _z;

  /// Wer schon erkannt ist, in dieser Reihenfolge.
  final erkannt = <String>[];

  /// Namen, die beim Raten schon ausgeschlossen sind, und was man schon ertastet hat.
  final gestrichen = <String>{};
  final ertastet = <int>{};

  KuhGast? gefangen;

  Size feld = const Size(9, 12);
  Offset wo = const Offset(4.5, 6);
  Offset richtung = const Offset(0, -1);
  double gegangen = 0, _bisRuf = 0.6, _stoss = 9;
  int _reihe = 0;

  /// Der bleibt stehen und hält die Luft an.
  KuhGast? fest;

  static const armlaenge = 0.95, _tempo = 2.7, _saeule = 0.62;

  /// Zwei Säulen, damit man nicht einfach geradeaus rennt.
  List<Offset> get saeulen => [Offset(feld.width * 0.27, feld.height * 0.33), Offset(feld.width * 0.74, feld.height * 0.66)];

  List<KuhGast> get frei => [for (final g in gaeste) if (!erkannt.contains(g.id)) g];
  bool get fertig => erkannt.length >= math.min(_genug, gaeste.length);
  int get noetig => math.min(_genug, gaeste.length);

  /// Wer beim Raten zur Wahl steht. Die Reihenfolge verrät nichts.
  List<String> get wahl => [for (final g in frei) g.id, ...auch]..sort();

  /// Das Gerät wurde gedreht: Alle behalten ihren Platz im Verhältnis.
  void stelleAuf(Size neu) {
    if (neu == feld && gaeste.every((g) => g.wo != Offset.zero)) return;
    final kx = neu.width / feld.width, ky = neu.height / feld.height;
    feld = neu;
    wo = Offset(wo.dx * kx, wo.dy * ky);
    for (final g in gaeste) {
      if (g.wo == Offset.zero) {
        final w = (g.nr + 0.35) / gaeste.length * 2 * math.pi;
        g.wo = _hinein(feld.center(Offset.zero) + Offset(math.cos(w) * feld.width * 0.38, math.sin(w) * feld.height * 0.38));
      } else {
        g.wo = _hinein(Offset(g.wo.dx * kx, g.wo.dy * ky));
      }
      g
        ..ziel = g.wo
        ..ring = Offset(g.ring.dx * kx, g.ring.dy * ky);
    }
  }

  Offset _hinein(Offset p) => Offset(p.dx.clamp(0.7, feld.width - 0.7), p.dy.clamp(0.7, feld.height - 0.7));

  /// Schiebt [p] aus den Säulen heraus. Wer genau darauf zugeht ([zug]), rutscht seitlich an ihr vorbei. Die zweite Angabe sagt, ob er eine berührt hat.
  (Offset, bool) _herum(Offset p, [Offset zug = Offset.zero]) {
    for (final s in saeulen) {
      final d = p - s;
      if (d.distance >= _saeule + 0.3) continue;
      final hin = d.distance < 0.01 ? const Offset(1, 0) : d / d.distance, quer = Offset(-hin.dy, hin.dx);
      final seite = zug.dx * quer.dx + zug.dy * quer.dy < 0 ? -1.0 : 1.0;
      final neben = hin * (_saeule + 0.3) + quer * (seite * zug.distance * 0.6);
      return (s + neben / neben.distance * (_saeule + 0.3), true);
    }
    return (p, false);
  }

  /// Ein Bild weiter. [zug] ist die Richtung, in die man geht, höchstens eins lang. Mit [ruhig] steht jeder still, bis auf einen selbst.
  List<(KuhEreignis, KuhGast?)> schritt(double dt, Offset zug, {bool ruhig = false}) {
    final los = <(KuhEreignis, KuhGast?)>[];
    if (gefangen != null || fertig) return los;
    _stoss += dt;
    if (zug.distance > 0.05) {
      richtung = zug / zug.distance;
      final weit = zug.distance.clamp(0.0, 1.0) * _tempo * dt, will = wo + richtung * weit;
      final (um, saeule) = _herum(_hinein(will), richtung * weit);
      final wand = (um - will).distance > weit * 0.7;
      gegangen += (um - wo).distance;
      wo = um;
      if ((saeule || wand) && _stoss > 1.4) {
        _stoss = 0;
        los.add((KuhEreignis.gestossen, null));
      }
    }
    for (final g in frei) {
      g
        ..alt += dt
        ..flucht += dt;
      final weg = g.wo - wo, d = weg.distance;
      if (d < armlaenge && (g.flucht > 0.5 || g.weicht == 0)) {
        gefangen = g;
        ertastet.clear();
        gestrichen.clear();
        fest = null;
        los.add((KuhEreignis.gefangen, g));
        return los;
      }
      if (g == fest || ruhig) continue;
      if (d < 1.9 && g.weicht > 0 && g.flucht > 1.6) {
        // Er schlüpft unter den Armen durch und kichert.
        g
          ..weicht -= 1
          ..flucht = 0
          ..lacht = true
          ..alt = 0;
        final hin = weg / math.max(d, 0.01), quer = Offset(-hin.dy, hin.dx) * (_z.naechste() < 0.5 ? -1 : 1);
        g
          ..ziel = _hinein(g.wo + (hin * 0.7 + quer) * _z.zwischen(2.6, 3.4))
          ..ring = g.wo;
        los.add((KuhEreignis.ausgewichen, g));
      }
      // Ist er zweimal entwischt, bleibt er stehen, sobald man näher kommt.
      if (g.weicht == 0 && d < 2.4 && g.flucht > 1) continue;
      final r = g.ziel - g.wo;
      if (r.distance > 0.05) {
        final weit = r / r.distance * math.min(r.distance, (g.flucht < 1 ? 3.6 : 0.9) * dt);
        g.wo = _herum(_hinein(g.wo + weit), weit).$1;
      }
    }
    if ((_bisRuf -= dt) <= 0) {
      final f = frei, g = fest ?? f[_reihe++ % f.length];
      _bisRuf = math.max(0.75, 2.6 / f.length);
      g
        ..lacht = false
        ..alt = 0
        ..ring = g.wo;
      if (!ruhig && g != fest) g.ziel = _hinein(g.wo + Offset(_z.zwischen(-2, 2), _z.zwischen(-2, 2)));
      los.add((KuhEreignis.ruf, g));
    }
    return los;
  }

  /// Nennt einen Namen. Falsch geraten, schlüpft er davon.
  bool rate(String id) {
    final g = gefangen!;
    if (g.id == id) {
      erkannt.add(id);
      gefangen = null;
      return true;
    }
    gefangen = null;
    // Er taucht dort wieder auf, wo man am weitesten weg ist.
    final ecken = [for (final x in const [0.18, 0.82]) for (final y in const [0.2, 0.8]) Offset(feld.width * x, feld.height * y)]
      ..sort((a, b) => (b - wo).distance.compareTo((a - wo).distance));
    g
      ..weicht = 1
      ..flucht = 0
      ..wo = _herum(_hinein(ecken.first + Offset(_z.zwischen(-0.8, 0.8), _z.zwischen(-0.8, 0.8)))).$1
      ..ziel = g.wo;
    return false;
  }

  /// Streicht einen falschen Namen. Bleibt nur der richtige, gibt es nichts mehr zu streichen.
  String? streiche() {
    final g = gefangen;
    if (g == null) return null;
    final falsch = [for (final w in wahl) if (w != g.id && !gestrichen.contains(w)) w];
    if (falsch.isEmpty) return null;
    final weg = falsch[(_z.naechste() * falsch.length).floor()];
    gestrichen.add(weg);
    return weg;
  }

  /// Wer am nächsten steht, rührt sich nicht mehr.
  KuhGast? halteFest() {
    final f = frei..sort((a, b) => (a.wo - wo).distance.compareTo((b.wo - wo).distance));
    if (f.isEmpty) return null;
    return fest = f.first..weicht = 0;
  }

  List<String> get stand => [...erkannt];

  void uebernimm(Object? v) {
    if (v is! List) return;
    final bekannt = [for (final x in v) if (x is String && gaeste.any((g) => g.id == x)) x];
    if (bekannt.length != v.length) return;
    erkannt
      ..clear()
      ..addAll(bekannt.toSet());
    if (gefangen case final g? when erkannt.contains(g.id)) gefangen = null;
  }
}
