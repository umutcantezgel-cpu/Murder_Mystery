import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Woraus ein Schlüssel oder ein Beschlag ist.
enum Schluesselstoff {
  rost(Color(0xFF94603F)),
  eisen(Color(0xFF747A80)),
  messing(Color(0xFFDDAE48)),
  kupfer(Color(0xFFC07A4C)),
  silber(Color(0xFFCDD2D6)),
  grau(Color(0xFF9199A0));

  const Schluesselstoff(this.farbe);
  final Color farbe;
}

/// Wie der Stiel ist: voll, hohl (dann steht im Schloss ein Stift) oder flach für einen Schlitz.
enum Schluesselstiel { voll, hohl, flach }

enum Schluesselgriff { ring, herz, klee, oval, raute, brezel, krone, scheibe }

/// Wo ein Schloss sitzt. Zu jedem gibt es einen Hintergrund in `bild/schluesselbund.dart`.
enum Schlossort { tor, tuer, vitrine, kasten, truhe, schrank, tagebuch, garten }

/// Wie sich ein Schloss dreht.
enum Schlossgang {
  schwer(0.62, 1.15),
  glatt(1, 0.9),
  leise(1.5, 0.75);

  const Schlossgang(this.leicht, this.umdrehung);

  /// Wie viel von der Bewegung des Fingers ankommt, und wie oft man herumdreht.
  final double leicht, umdrehung;
}

class Bundschluessel {
  Bundschluessel(this.nr, Map<String, Object?> j)
    : griff = Schluesselgriff.values.asNameMap()[j.text('griff')] ?? Schluesselgriff.values[nr % 7],
      stoff = Schluesselstoff.values.asNameMap()[j.text('stoff')] ?? Schluesselstoff.eisen,
      stiel = Schluesselstiel.values.asNameMap()[j.text('stiel')] ?? Schluesselstiel.voll,
      bart = j.text('bart', '1'),
      lang = j.zahl('lang', 18),
      blank = j.ja('blank'),
      text = j.text('text');

  final int nr;
  final Schluesselgriff griff;
  final Schluesselstoff stoff;
  final Schluesselstiel stiel;

  /// Von innen nach außen: `1` ist Metall, `0` eine Lücke. Bei flachen Schlüsseln sind es eingeschlagene Punkte.
  final String bart, text;
  final double lang;

  /// Der Bart glänzt vom vielen Drehen.
  final bool blank;

  Schloss? steckt;
  double seitNein = 99;
  bool get fest => steckt?.offen ?? false;
}

class Schloss {
  Schloss(this.nr, Map<String, Object?> j)
    : ort = Schlossort.values.asNameMap()[j.text('ort')] ?? Schlossort.tuer,
      stoff = Schluesselstoff.values.asNameMap()[j.text('stoff')] ?? Schluesselstoff.eisen,
      stiel = Schluesselstiel.values.asNameMap()[j.text('stiel')] ?? Schluesselstiel.voll,
      gang = Schlossgang.values.asNameMap()[j.text('gang')] ?? Schlossgang.glatt,
      bart = j.text('bart', '1'),
      name = j.text('name'),
      text = j.text('text'),
      auf = j.text('auf');

  final int nr;
  final Schlossort ort;
  final Schluesselstoff stoff;
  final Schluesselstiel stiel;
  final Schlossgang gang;

  /// Wo `0` steht, sitzt im Schloss ein Ring, an dem der Bart vorbeimuss. Außen sieht man die Ringe im Blech.
  final String bart, name, text, auf;

  Bundschluessel? drin;

  /// Wie weit gedreht, null bis eins.
  double dreh = 0, seitKlemmt = 99, seitOffen = 99, ruht = 0;
  bool offen = false;
}

enum Bunddings { passt, steckt, rastet, zuDick, zuDuenn, stift, schlitz, rund, klemmt, falschherum, offen, zurueck, geschafft }

/// Ein Bund mit zu vielen Schlüsseln. Man vergleicht den Bart mit den Ringen auf dem Schlossblech, steckt den Schlüssel hinein
/// und dreht ihn mit dem Finger herum. Was nicht passt, klemmt.
class SchluesselbundSpiel extends ChangeNotifier {
  SchluesselbundSpiel(this.szene) {
    schluessel = [for (final (i, j) in szene.liste('schluessel').indexed) Bundschluessel(i, j)];
    schloesser = [for (final (i, j) in szene.liste('schloesser').indexed) Schloss(i, j)];
  }

  final Map<String, Object?> szene;
  late final List<Bundschluessel> schluessel;
  late final List<Schloss> schloesser;

  int irrtum = 0, tipps = 0;
  bool geschafft = false;
  double vorbei = 0, _falsch = 0;
  Schloss? vorgemacht;

  bool get fertig => geschafft && vorbei > 1.3;
  int get offen => schloesser.where((s) => s.offen).length;
  Iterable<Bundschluessel> get amBund => schluessel.where((k) => k.steckt == null);

  /// Was geschieht, wenn man [k] in [s] steckt. `passt` heißt, er lässt sich ganz herumdrehen.
  static Bunddings probe(Bundschluessel k, Schloss s) {
    final flach = s.stiel == Schluesselstiel.flach;
    if (k.stiel == Schluesselstiel.flach) return !flach ? Bunddings.rund : (k.bart == s.bart ? Bunddings.passt : Bunddings.klemmt);
    if (flach) return Bunddings.schlitz;
    if (s.stiel == Schluesselstiel.hohl && k.stiel == Schluesselstiel.voll) return Bunddings.stift;
    if (k.bart.length > s.bart.length) return Bunddings.zuDick;
    if (k.bart.length < s.bart.length || k.stiel == Schluesselstiel.hohl && s.stiel == Schluesselstiel.voll) return Bunddings.zuDuenn;
    for (var i = 0; i < s.bart.length; i++) {
      if (s.bart[i] == '0' && k.bart[i] == '1') return Bunddings.klemmt;
    }
    return k.bart.endsWith('1') ? Bunddings.passt : Bunddings.zuDuenn;
  }

  Bundschluessel? richtiger(Schloss s) => schluessel.where((k) => probe(k, s) == Bunddings.passt).firstOrNull;

  /// Steckt [k] in [s]. Was gar nicht erst hineingeht, bleibt am Bund und sagt, warum.
  Bunddings? stecke(Bundschluessel k, Schloss s) {
    if (geschafft || s.offen || k.fest) return null;
    final was = probe(k, s);
    if (was != Bunddings.passt && was != Bunddings.klemmt) {
      irrtum++;
      k.seitNein = 0;
      notifyListeners();
      return was;
    }
    if (s.drin case final alt? when alt != k) alt.steckt = null;
    k.steckt?.drin = null;
    k.steckt = s;
    s
      ..drin = k
      ..dreh = 0
      ..ruht = 0;
    notifyListeners();
    return Bunddings.steckt;
  }

  void _heraus(Schloss s) {
    s.drin?.steckt = null;
    s
      ..drin = null
      ..dreh = 0;
  }

  /// So weit kommt der falsche Bart, bis er an den Ring stößt.
  static const anschlag = 0.16;

  void drehe(Schloss s, double w, void Function(Bunddings was, Schloss s) melde) {
    final k = s.drin;
    if (k == null || s.offen || geschafft || s.seitKlemmt < 90) return;
    s.ruht = 0;
    if (w < 0 && s.dreh <= 0) {
      _falsch -= w;
      if (_falsch > 2.4) {
        _falsch = -9;
        melde(Bunddings.falschherum, s);
      }
      return;
    }
    final vorher = s.dreh, voll = 2 * math.pi * s.gang.umdrehung;
    s.dreh = (s.dreh + w * s.gang.leicht / voll).clamp(0.0, 1.0);
    if (probe(k, s) != Bunddings.passt) {
      if (s.dreh >= anschlag) {
        s
          ..dreh = anschlag
          ..seitKlemmt = 0;
        irrtum++;
        melde(Bunddings.klemmt, s);
      }
    } else {
      if ((vorher * 10).floor() != (s.dreh * 10).floor()) melde(Bunddings.rastet, s);
      if (s.dreh >= 1) {
        s
          ..offen = true
          ..seitOffen = 0;
        melde(Bunddings.offen, s);
        if (schloesser.every((s) => s.offen)) {
          geschafft = true;
          melde(Bunddings.geschafft, s);
        }
      }
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  /// Erst steckt der richtige Schlüssel, dann dreht er sich.
  Schloss? tipp() {
    if (geschafft || vorgemacht != null) return null;
    final s = schloesser.where((s) => !s.offen && s.drin != null && probe(s.drin!, s) == Bunddings.passt).firstOrNull ?? schloesser.firstWhere((s) => !s.offen), k = richtiger(s);
    tipps++;
    if (k == null) return null;
    if (s.drin == k) {
      vorgemacht = s;
    } else {
      stecke(k, s);
    }
    notifyListeners();
    return s;
  }

  void schritt(double dt, void Function(Bunddings was, Schloss s) melde, {Schloss? gefasst}) {
    if (geschafft) vorbei += dt;
    if (vorgemacht case final v?) {
      drehe(v, dt * 5.5 / v.gang.leicht, melde);
      if (v.offen) vorgemacht = null;
    }
    for (final k in schluessel) {
      k.seitNein += dt;
    }
    for (final s in schloesser) {
      s
        ..seitOffen += dt
        ..ruht += dt;
      if (s.seitKlemmt < 90) {
        s.seitKlemmt += dt;
        // Was klemmt, federt zurück und geht wieder an den Bund.
        if (s.seitKlemmt < 1) {
          s.dreh = anschlag * math.max(0, 1 - s.seitKlemmt * 1.4) + 0.012 * math.sin(s.seitKlemmt * 50) * math.exp(-5 * s.seitKlemmt);
        } else {
          s.seitKlemmt = 99;
          _heraus(s);
          melde(Bunddings.zurueck, s);
          notifyListeners();
        }
      }
    }
  }

  /// Zieht den Schlüssel wieder aus [s].
  Bundschluessel? zieheAus(Schloss s) {
    if (s.offen || s.drin == null || s.seitKlemmt < 90 || vorgemacht == s) return null;
    final k = s.drin;
    _heraus(s);
    notifyListeners();
    return k;
  }
}
