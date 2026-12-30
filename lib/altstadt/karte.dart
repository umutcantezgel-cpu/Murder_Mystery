import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show Offset;

import 'package:mordakte_core/mordakte_core.dart' hide Abschnitt;

import '../beschattung/auftrag.dart' show Strassenperson;
import '../beschattung/passanten.dart';
import '../beschattung/strassenszene.dart';
import '../game/nebenbei.dart';
import '../game/scene/palette.dart' show parseHex;
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart';
import '../klang/klang.dart';
import '../klang/quellen.dart';
import '../klang/stadtklang.dart';
import '../l10n/sprache.dart';
import 'boule.dart';
import 'kanal.dart';
import 'leben.dart';
import 'stadt.dart';

/// Was der Detektiv gerade tun will. Die Seite macht daraus ein Gespräch, eine
/// Tafel oder einen Handgriff.
sealed class Stadttat {
  const Stadttat();
}

class Anreden extends Stadttat {
  const Anreden(this.wer);
  final String wer;
}

class Ansehen extends Stadttat {
  const Ansehen(this.was);
  final Sehenswertes was;
}

class TierAnsehen extends Stadttat {
  const TierAnsehen(this.tier);
  final Stadttier tier;
}

class Aufheben extends Stadttat {
  const Aufheben(this.id);
  final String id;
}

class Nachsehen extends Stadttat {
  const Nachsehen(this.gefallen, this.schritt, this.ort);
  final Gefallen gefallen;
  final Schritt schritt;
  final String ort;
}

/// Der laufende Schritt ist hier zu Ende: angekommen, gefangen, gebracht, oder
/// der Handgriff kann beginnen.
class Erledigen extends Stadttat {
  const Erledigen(this.gefallen, this.schritt);
  final Gefallen gefallen;
  final Schritt schritt;
}

/// Am Ort eines kleinen Falls nach einer Spur suchen.
class Spurensuche extends Stadttat {
  const Spurensuche();
}

/// Den Magneten ins Wasser lassen, an der so vielten Stelle am Geländer.
class Magnetangeln extends Stadttat {
  const Magnetangeln(this.stelle);
  final int stelle;
}

/// Die Kiste mit den Kugeln am Bouleplatz.
class Boulekiste extends Stadttat {
  const Boulekiste();
}

/// Wandas dreiundzwanzigste Laterne ansehen.
class Laternenblick extends Stadttat {
  const Laternenblick();
}

class Heimgehen extends Stadttat {
  const Heimgehen();
}

/// Die Altstadt ohne Auftrag, zu einer Zeit an einem Tag. Wechselt das Licht,
/// baut die Seite eine neue Karte.
class StadtKarte extends Strassenszene with NebenbeiSzene implements SzenenKleines {
  StadtKarte(super.daten, this.leben, {required this.onTat, Object? bei, double? blick}) : zeit = leben.zeit, regen = leben.wetter == 'rain' {
    welt = bevoelkere([
      for (final m in leben.stadt.leute.values) if (m.plaene.isNotEmpty) m.plaene.first.gang,
      for (final p in _buehnen.values) p,
      ..._passanten,
    ]);
    final (x, y) = platz(bei ?? tuer) ?? (detektivX, detektivY);
    stelleDetektiv(x, y, facing: blick ?? math.pi / 2);
    gang = Beschattung(raster, ziel: Laeufer('niemand', (x, y), const [Station()], erst: '-'), andere: _alle, glas: glas, heimlich: false);
    for (final p in _passanten) {
      _stelleHin(laeufer(p));
    }
    besetze(anfang: true);
    leben.addListener(_neuBesetzen);
    schleiche(gang);
    zeigeFall();
    Klangquellen.instanz.lebendes = _laute;
    szenenSchritt(0);
  }

  final Stadtleben leben;
  final void Function(Stadttat tat) onTat;

  /// Tür der Detektei, in der Färbergasse.
  static const tuer = 'tuer_nord_2';

  @override
  final String zeit;
  final bool regen;
  @override
  late final ScenarioDef welt;
  @override
  late final Beschattung gang;
  @override
  final Map<String, Laeufer> leute = {};
  final List<Laeufer> _alle = [];

  @override
  Map<String, String> get gegenden => leben.stadt.gegenden;

  // --- Wer da ist --------------------------------------------------------------------

  /// Leute, die nur für einen Gefallen auftreten.
  late final Map<String, Strassenperson> _buehnen = {
    for (final g in leben.stadt.gefallen)
      if (!leben.stand.erledigt.contains(g.id))
        for (final s in g.schritte)
          for (final p in s.buehne)
            if (!leben.stadt.leute.containsKey(p.id)) p.id: p,
  };

  late final List<Strassenperson> _passanten = Passanten.erzeuge(
    'bummel/${leben.stand.tag}/$zeit',
    anzahl: switch (zeit) { 'abend' => 5, 'daemmerung' => 8, _ => 10 } - (regen ? 2 : 0),
    regen: regen,
    orte: daten.kanon.graph.orte.keys,
  );

  /// Bei Regen hat jeder einen Schirm, der die Hände frei hat.
  @override
  Laeufer laeufer(Strassenperson p, {(double, double)? bei}) {
    final l = super.laeufer(p, bei: bei);
    if (regen) l.traegt ??= 'schirm';
    return l;
  }

  void _stelleHin(Laeufer l) {
    if (leute[l.id] case final alt?) _alle.remove(alt);
    l.da = l.erst == null;
    leute[l.id] = l;
    _alle.add(l);
  }

  /// Wonach jemand gerade unterwegs ist; ändert sich das, bekommt er einen neuen Weg.
  final Map<String, String> _grund = {};

  void _neuBesetzen() {
    if (!entsorgt) besetze();
  }

  /// Wer jetzt wo zu tun hat: erst die Schritte der Gefallen, dann der Alltag.
  void besetze({bool anfang = false}) {
    final soll = <String, (String, Laeufer Function((double, double)? bei))>{};
    for (final (g, s) in leben.laufend) {
      final nr = leben.stand.offen[g.id];
      for (final p in s.buehne) {
        soll.putIfAbsent(p.id, () => ('${g.id}/$nr', (bei) => laeufer(p, bei: bei)));
      }
      if (s.art == SchrittArt.begleite) {
        soll[s.wer!] = (
          '${g.id}/$nr/mit',
          (bei) => Laeufer(s.wer!, bei ?? _neben(), const [Station()], begleitet: true)..folgt = true,
        );
      }
    }
    for (final m in leben.stadt.leute.values) {
      if (leben.planVon(m.id) case final p?) soll.putIfAbsent(m.id, () => ('plan/${m.plaene.indexOf(p)}', (bei) => laeufer(p.gang, bei: bei)));
    }
    for (final MapEntry(key: id, value: (grund, baue)) in soll.entries) {
      if (_grund[id] == grund) continue;
      final alt = leute[id];
      _grund[id] = grund;
      _stelleHin(baue(anfang || alt == null || !alt.zuSehen ? null : (alt.x, alt.y)));
    }
    for (final id in [..._grund.keys]) {
      if (soll.containsKey(id) || _grund[id] == 'geht') continue;
      final alt = leute[id]!;
      _grund[id] = 'geht';
      // Wer nichts mehr zu tun hat, geht in das nächste Haus.
      _stelleHin(Laeufer(id, (alt.x, alt.y), [Station(ort: _naechsteTuer(alt.x, alt.y), drin: 1e9)]));
    }
    for (final t in leben.stadt.tiere) {
      final id = 'tier:${t.id}';
      if (leben.alle(t.wenn)) {
        if (!_tiere.containsKey(id)) _setzeTier(t);
      } else if (_tiere.remove(id) case final weg?) {
        _alle.remove(weg.l);
      }
    }
  }

  (double, double) _naechsteTuer(double x, double y) {
    final tueren = [for (final o in daten.kanon.graph.orte.entries) if (o.key.startsWith('tuer_')) platz(o.key)!];
    return tueren.reduce((a, b) => dist(a.$1, a.$2, x, y) <= dist(b.$1, b.$2, x, y) ? a : b);
  }

  (double, double) _neben() {
    for (final (dx, dy) in const [(0.9, 0.0), (0.0, 0.9), (-0.9, 0.0), (0.0, -0.9)]) {
      if (raster.canStand(detektivX + dx, detektivY + dy, Tuning.playerRadius)) return (detektivX + dx, detektivY + dy);
    }
    return (detektivX, detektivY);
  }

  @override
  String? nameVon(String id) => leben.stadt.leute[id]?.name ?? _buehnen[id]?.name ?? _tiere[id]?.def.name;

  bool istPassant(String id) => id.startsWith('passant_');

  /// Wo der Detektiv steht und wohin er schaut.
  (double, double, double) get standort => (detektivX, detektivY, detektivBlick);

  /// Wer angesprochen wird, sieht einen an.
  void wendeZu(String id) {
    final l = leute[id];
    if (l != null) l.blick = math.atan2(detektivY - l.y, detektivX - l.x);
  }

  // --- Tiere --------------------------------------------------------------------------

  final Map<String, _Tier> _tiere = {};

  void _setzeTier(Stadttier t) {
    final orte = [for (final o in t.orte) _stelle(o)!];
    final id = 'tier:${t.id}', start = orte[leben.stand.tag % orte.length];
    final streift = t.benimmt == 'streift';
    final l = Laeufer(
      id,
      start,
      streift ? [for (final (i, o) in orte.indexed) Station(ort: o, pause: 4 + (i * 7 % 9).toDouble())] : const [Station(pause: 1e9)],
      kreis: streift,
      tempo: t.art == 'dackel' ? 1.3 : 0.8,
      blick: (leben.stand.tag * 1.7 + t.id.length) % (2 * math.pi) - math.pi,
    );
    _tiere[id] = _Tier(t, l, orte);
    _alle.add(l);
  }

  static const _vogel = {'taube', 'moewe', 'spatz', 'reiher'};

  void _bewegeTiere(double dt) {
    for (final t in _tiere.values) {
      final l = t.l;
      if (t.def.benimmt == 'bei') {
        _gehtMit(t, dt);
        continue;
      }
      if (t.nach case final z?) {
        final d = dist(l.x, l.y, z.$1, z.$2), v = (t.def.benimmt == 'schwimmt' ? 0.32 : (_vogel.contains(t.def.art) ? 4.6 : 3.4)) * dt;
        if (d <= v) {
          l
            ..x = z.$1
            ..y = z.$2;
          t
            ..nach = null
            ..ruht = 5 + t.ziel % 5 * 2.0;
        } else {
          l
            ..blick = math.atan2(z.$2 - l.y, z.$1 - l.x)
            ..x += (z.$1 - l.x) * v / d
            ..y += (z.$2 - l.y) * v / d;
          t.ganz = math.max(t.ganz, d);
        }
        t.schritt += v * 0.9;
        continue;
      }
      if (l.geht) t.schritt += dt * l.tempo * 1.4;
      t.ruht -= dt;
      final weiter = switch (t.def.benimmt) {
        'schwimmt' => t.ruht <= 0,
        'scheu' => dist(l.x, l.y, detektivX, detektivY) < (gang.rennt ? 3.4 : 1.5) && !sucher,
        _ => false,
      };
      if (weiter && t.orte.length > 1) {
        t.ziel = (t.ziel + 1) % t.orte.length;
        if (dist(t.orte[t.ziel].$1, t.orte[t.ziel].$2, detektivX, detektivY) < 3 && t.def.benimmt == 'scheu') t.ziel = (t.ziel + 1) % t.orte.length;
        t
          ..nach = t.orte[t.ziel]
          ..ganz = 0;
        if (t.def.benimmt == 'scheu' && _vogel.contains(t.def.art)) Klang.instanz.spiele('blatt', laut: 0.3, tonhoehe: 1.5);
      }
    }
  }

  /// An der Leine: bleibt in der Nähe von [Stadttier.wer] und ist mit ihm weg.
  void _gehtMit(_Tier t, double dt) {
    final l = t.l, herr = leute[t.def.wer];
    if (herr == null || !herr.zuSehen) {
      l.da = false;
      return;
    }
    if (!l.da) {
      l
        ..da = true
        ..x = herr.x + 0.5
        ..y = herr.y + 0.4;
    }
    final d = dist(l.x, l.y, herr.x, herr.y);
    if (d < 0.75) return t.nach = null;
    final v = math.min(d - 0.7, 2.6 * dt);
    l
      ..blick = math.atan2(herr.y - l.y, herr.x - l.x)
      ..x += (herr.x - l.x) * v / d
      ..y += (herr.y - l.y) * v / d;
    t
      ..nach = (herr.x, herr.y)
      ..ganz = d
      ..schritt += v * 1.5;
  }

  // --- Kleines ------------------------------------------------------------------------

  List<Kleines> _kleines = const [];

  /// Tiere, Verlorenes, Suchplätze, Ziele und die Tür der Detektei.
  @override
  List<Kleines> get kleines => _kleines;

  (double, double)? _stelle(Object? p) => p is List ? ((p[0] as num).toDouble(), (p[1] as num).toDouble()) : platz(p);

  List<Kleines> _sammle() {
    final l = oberflaeche;
    final aus = <Kleines>[];
    for (final t in _tiere.values) {
      if (!t.l.da) continue;
      if (t.def.bis case final bis?) {
        aus.add(Kleines(t.l.id, t.def.art, t.l.x, t.l.y, z: t.def.hoch, bis: bis, tut: _festlicht ? 'an' : 'aus'));
        continue;
      }
      final fliegt = t.nach != null && _vogel.contains(t.def.art);
      final d = t.nach == null || t.ganz <= 0 ? 0.0 : dist(t.l.x, t.l.y, t.nach!.$1, t.nach!.$2) / t.ganz;
      aus.add(
        Kleines(
          t.l.id,
          t.def.art,
          t.l.x,
          t.l.y,
          z: t.def.hoch + (fliegt ? math.sin(d * math.pi) * 1.8 : 0),
          blick: t.l.blick,
          schritt: t.schritt,
          tut: fliegt ? 'fliegt' : (t.nach != null || t.l.geht ? 'laeuft' : (t.def.tut ?? 'sitzt')),
          farbe: _farbe(t.def.farbe),
          name: t.def.name,
          aktion: t.def.texte.isEmpty || fliegt ? null : l.altstadt_ansehen,
        ),
      );
    }
    for (final MapEntry(key: id, value: ort) in leben.liegtHerum.entries) {
      final f = leben.stadt.fundsachen[id]!;
      if (_stelle(ort) case (final x, final y)) {
        final nah = dist(x, y, detektivX, detektivY) < 4;
        aus.add(Kleines('sache:$id', 'ding:${f.was}', x, y, farbe: _farbe(f.farbe), name: l.altstadt_etwas, aktion: l.altstadt_aufheben, funkelt: nah));
      }
    }
    for (final s in leben.stadt.sehenswertes) {
      if (s.ort != null) {
        final (x, y) = _stelle(s.ort)!;
        aus.add(Kleines('sicht:${s.id}', 'stelle', x, y, name: s.name, aktion: s.aktion ?? l.altstadt_ansehen));
      }
    }
    // Die Kiste am Bouleplatz: Von hier aus sucht man sich jemanden zum Spielen.
    aus.add(Kleines('boule', 'kugelkiste', Bouleheft.kistenort.$1, Bouleheft.kistenort.$2, blick: math.pi / 2, name: l.boule_kiste, aktion: l.boule_spielen, funkelt: dist(Bouleheft.kistenort.$1, Bouleheft.kistenort.$2, detektivX, detektivY) < 5));
    if (leben.kanal case final k?) {
      for (final (i, (x, y)) in k.stellen.indexed) {
        aus.add(Kleines('angel:$i', 'angelwinde', x, y, blick: math.pi / 2, name: l.kanal_leine, aktion: l.kanal_angeln, funkelt: !leben.ruhtStelle(i) && dist(x, y, detektivX, detektivY) < 5));
      }
      if (leben.laternenstufe case final stufe when stufe >= 0) {
        final (x, y) = k.reiher;
        aus.add(Kleines('laterne23', 'schrottreiher', x, y, blick: math.pi / 2, schritt: stufe.toDouble(), tut: zeit == 'tag' ? 'aus' : 'an', name: l.kanal_laterne, aktion: l.altstadt_ansehen));
      }
    }
    for (final (g, s) in leben.laufend) {
      final nr = leben.stand.offen[g.id];
      switch (s.art) {
        case SchrittArt.suche:
          for (final o in s.orte.keys) {
            if (leben.stand.nachgesehen.contains('${g.id}:$nr:$o')) continue;
            final (x, y) = _stelle(_ort(o))!;
            aus.add(Kleines('suche:${g.id}:$o', 'stelle', x, y, name: g.titel, aktion: s.aktion ?? l.altstadt_nachsehen, funkelt: dist(x, y, detektivX, detektivY) < 5));
          }
        case SchrittArt.bringe || SchrittArt.handgriff:
          final (x, y) = _stelle(s.hin)!;
          aus.add(Kleines('hin:${g.id}', 'stelle', x, y, name: g.titel, aktion: s.aktion ?? l.altstadt_erledigen, funkelt: true));
        case SchrittArt.fange:
          final j = _jagd['${g.id}/$nr'] ??= _Jagd(g, s, [for (final o in s.stellen) _stelle(o)!]);
          final t = s.tier!;
          aus.add(
            Kleines(
              'fang:${g.id}',
              t['art'] as String,
              j.x,
              j.y,
              z: j.ruht ? 0 : (t['hoch'] as num? ?? 0).toDouble(),
              blick: j.blick,
              schritt: j.schritt,
              grad: j.ruht ? 0 : 1,
              tut: j.ruht ? 'sitzt' : 'laeuft',
              farbe: _farbe(t['farbe'] as String?),
              name: t['name'] as String,
              aktion: j.ruht ? l.altstadt_fangen : null,
            ),
          );
        default:
      }
    }
    if (leben.faelle.spur != null) {
      final (x, y) = _stelle(leben.faelle.vorfall.ort)!;
      aus.add(Kleines('fallspur', 'stelle', x, y, name: leben.faelle.vorfall.titel, aktion: l.altstadt_fall_suchen, funkelt: dist(x, y, detektivX, detektivY) < 7));
    }
    final (tx, ty) = platz(tuer)!;
    aus.add(Kleines('tuer', 'stelle', tx, ty - 0.35, name: l.altstadt_detektei, aktion: l.altstadt_heim));
    return aus;
  }

  /// Ein Suchplatz: Ort, oder `x,y`.
  static Object _ort(String o) => o.contains(',') ? [for (final z in o.split(',')) double.parse(z)] : o;

  static ui.Color? _farbe(String? f) => parseHex(f == null || f.startsWith('#') ? f : '#$f');

  final Map<String, _Jagd> _jagd = {};

  void _jage(double dt) {
    final da = {for (final (g, s) in leben.laufend) if (s.art == SchrittArt.fange) '${g.id}/${leben.stand.offen[g.id]}'};
    _jagd.removeWhere((k, _) => !da.contains(k));
    for (final j in _jagd.values) {
      j.schrittWeiter(dt, detektivX, detektivY, rennt: gang.rennt);
    }
  }

  // --- Wegzeichen -----------------------------------------------------------------------

  /// Wohin es im kleinen Fall als Nächstes geht, wenn dort jetzt jemand ist.
  Wegzeichen? get _fallziel {
    final n = leben.faelle.naechster;
    if (n == null) return null;
    if (n.hinweis.von case final wer?) {
      final l = leute[wer];
      return l == null || !l.zuSehen ? null : Wegzeichen(wer, l.x, l.y, Handlungsbild.sprechen, laufen: true);
    }
    final (x, y) = _stelle(leben.faelle.vorfall.ort)!;
    return Wegzeichen('fallspur', x, y, Handlungsbild.suchen, laufen: true);
  }

  /// Wohin der verfolgte Gefallen gerade zeigt.
  Wegzeichen? get _ziel {
    if (leben.besuch case final wer?) {
      if (leute[wer] case final l? when l.zuSehen) return Wegzeichen(wer, l.x, l.y, Handlungsbild.sprechen, laufen: true);
    }
    if (leben.faelle.verfolgt) return _fallziel;
    final g = leben.verfolgt, s = g == null ? null : leben.schrittVon(g);
    if (s == null || s.ohneZeichen || !leben.alle(s.wenn)) return null;
    Wegzeichen? person(String? id, Handlungsbild bild) => switch (leute[id]) { final l? when l.zuSehen => Wegzeichen(id!, l.x, l.y, bild, laufen: true), _ => null };
    Wegzeichen? stelle(Object? o, String id, Handlungsbild bild) => switch (_stelle(o)) { (final x, final y) => Wegzeichen(id, x, y, bild, laufen: true), _ => null };
    switch (s.art) {
      case SchrittArt.sprich:
        return person(s.wer, Handlungsbild.sprechen);
      case SchrittArt.foto:
        final wer = s.was.where((w) => w.startsWith('wer:')).firstOrNull?.substring(4);
        return (s.hin == null ? null : stelle(s.hin, 'foto', Handlungsbild.umsehen)) ?? person(wer, Handlungsbild.umsehen);
      case SchrittArt.suche:
        final offen = [for (final k in _kleines) if (k.id.startsWith('suche:${g!.id}:')) k];
        if (offen.isEmpty) return null;
        final k = offen.reduce((a, b) => dist(a.x, a.y, detektivX, detektivY) <= dist(b.x, b.y, detektivX, detektivY) ? a : b);
        return Wegzeichen(k.id, k.x, k.y, Handlungsbild.suchen, laufen: true);
      case SchrittArt.fange:
        final k = _kleines.where((k) => k.id == 'fang:${g!.id}').firstOrNull;
        return k == null ? null : Wegzeichen(k.id, k.x, k.y, Handlungsbild.umsehen, laufen: true);
      case SchrittArt.bringe || SchrittArt.handgriff:
        return stelle(s.hin, 'hin:${g!.id}', Handlungsbild.suchen);
      case SchrittArt.begleite:
        return stelle(s.hin, 'hin:${g!.id}', Handlungsbild.treppe);
      case SchrittArt.warte:
        return null;
    }
  }

  @override
  List<Wegzeichen> get wegzeichen {
    if (still || entsorgt || sucher) return const [];
    final ziel = _ziel, b = leben.faelle;
    Wegzeichen neben(String id, Object? ort, Handlungsbild bild) {
      final (x, y) = _stelle(ort)!;
      return Wegzeichen(id, x, y, bild, wichtig: false, laufen: true);
    }

    final wartende = [
      for (final l in leute.values)
        if (l.zuSehen && l.id != ziel?.id && !istPassant(l.id) && leben.wartet(l.id)) l,
    ];
    // Wer gerade nichts vorhat, wird zu dem geführt, der am nächsten wartet, und
    // bleibt bei ihm, auch wenn unterwegs ein anderer näher steht.
    if (ziel != null || wartende.isEmpty) {
      _naechster = null;
    } else if (!wartende.any((l) => l.id == _naechster)) {
      _naechster = wartende.reduce((a, b) => dist(a.x, a.y, detektivX, detektivY) <= dist(b.x, b.y, detektivX, detektivY) ? a : b).id;
    }

    return [
      ?ziel,
      if (b.wartetJemand) neben('tuer', tuer, Handlungsbild.sprechen),
      if (b.spur != null && ziel?.id != 'fallspur') neben('fallspur', b.vorfall.ort, Handlungsbild.suchen),
      for (final l in wartende) Wegzeichen(l.id, l.x, l.y, Handlungsbild.sprechen, wichtig: l.id == _naechster, laufen: true),
    ];
  }

  String? _naechster;

  // --- Was man tun kann -------------------------------------------------------------------

  /// Kachel → was dort zu sehen ist.
  late final Map<(int, int), Sehenswertes> _sehenswert = {
    for (final e in daten.kanon.graph.einrichtung.values)
      for (final s in leben.stadt.sehenswertes)
        if (s.dinge.any((d) => d.endsWith('*') ? e.id.startsWith(d.substring(0, d.length - 1)) : e.id == d)) (e.x, e.y): s,
  };

  /// Kachel → alles andere, was antwortet, wenn man es anfasst.
  late final Map<(int, int), ({String name, Nebenbei tut})> _nebenbei = {
    for (final e in daten.kanon.graph.einrichtung.values)
      if (!_sehenswert.containsKey((e.x, e.y)))
        if (_moebel[(e.x, e.y)] case final p?)
          if (nebenbei(p) case final n?) (e.x, e.y): (name: e.name, tut: n),
  };
  late final _moebel = {for (final p in daten.szenario.map.props) (p.x, p.y): p};

  @override
  bool besetzt(int x, int y) => leute.values.any((l) => l.zuSehen && l.x.floor() == x && l.y.floor() == y);

  @override
  ({String name, String aktion})? dingAktion(int x, int y) => still || sucher ? null : switch (_sehenswert[(x, y)]) {
    null => switch (_nebenbei[(x, y)]) { null => null, final d => nebenbeiAktion(d.tut, d.name, x, y) },
    final s => (name: s.name, aktion: s.aktion ?? oberflaeche.altstadt_ansehen),
  };

  @override
  void benutzeDing(int x, int y) {
    if (still || entsorgt || sucher) return;
    if (_sehenswert[(x, y)] case final s?) {
      if (s.sitz) tarne('zeitung');
      onTat(Ansehen(s));
    } else if (_nebenbei[(x, y)] case final d?) {
      tueNebenbei(d.tut, x, y);
    }
  }

  @override
  String? npcAktion(String npcId) => leute[npcId]?.zuSehen ?? false ? oberflaeche.altstadt_ansprechen : null;

  @override
  void send(Command command) {
    if (still || entsorgt || command is! Interact) return;
    final id = command.target;
    if (leute.containsKey(id)) {
      wendeZu(id);
      return onTat(Anreden(id));
    }
    if (_tiere[id] case final t?) return onTat(TierAnsehen(t.def));
    if (id == 'tuer') return onTat(const Heimgehen());
    if (id.startsWith('angel:')) return onTat(Magnetangeln(int.parse(id.substring(6))));
    if (id == 'boule') return onTat(const Boulekiste());
    if (id == 'laterne23') return onTat(const Laternenblick());
    if (id == 'fallspur') return onTat(const Spurensuche());
    if (id.startsWith('sache:')) return onTat(Aufheben(id.substring(6)));
    if (id.startsWith('sicht:')) return onTat(Ansehen(leben.stadt.sehenswertes.firstWhere((s) => s.id == id.substring(6))));
    for (final (g, s) in leben.laufend) {
      if (id == 'hin:${g.id}' || id == 'fang:${g.id}') return onTat(Erledigen(g, s));
      if (id.startsWith('suche:${g.id}:')) return onTat(Nachsehen(g, s, id.substring('suche:${g.id}:'.length)));
    }
  }

  @override
  void szenenSchritt(double sekunden) {
    if (entsorgt) return;
    if (!still) {
      final dt = sekunden * gang.zeitlupe;
      _bewegeTiere(dt);
      _jage(dt);
      gang.blickDetektiv = detektivBlick;
      for (final (g, s) in leben.laufend) {
        if (s.art != SchrittArt.begleite) continue;
        final l = leute[s.wer], h = _stelle(s.hin)!;
        if (l != null && dist(h.$1, h.$2, detektivX, detektivY) < 1.9 && dist(l.x, l.y, detektivX, detektivY) < 2.4) {
          onTat(Erledigen(g, s));
          break;
        }
      }
    }
    _kleines = _sammle();
    ({String wer, String text})? neu;
    var nah = 7.0;
    for (final l in leute.values) {
      if (l.sagt case final s? when l.zuSehen) {
        final d = dist(l.x, l.y, detektivX, detektivY);
        if (d < nah) {
          nah = d;
          neu = (wer: nameVon(l.id) ?? '', text: s);
        }
      }
    }
    if (neu != rede.value) rede.value = neu;
  }

  // --- Kamera -------------------------------------------------------------------------------

  @override
  int? get film => null;

  @override
  Offset? get zielImBild {
    final g = leben.faelle.verfolgt ? null : leben.verfolgt, s = g == null ? null : leben.schrittVon(g);
    if (s?.art == SchrittArt.foto) {
      final wer = s!.was.where((w) => w.startsWith('wer:') || w.startsWith('tier:')).firstOrNull;
      final l = wer == null ? null : (leute[wer.replaceFirst('wer:', '')] ?? _tiere[wer]?.l);
      if (l != null && l.zuSehen && dist(l.x, l.y, detektivX, detektivY) < 10) return imBild(l);
    }
    return null;
  }

  @override
  int vorschau(ui.Rect rahmen) {
    final leuteImBild = super.vorschau(rahmen);
    return leuteImBild > 0 ? leuteImBild : (_stellenIm(rahmen).isEmpty ? 0 : 2);
  }

  /// Motive, deren Stelle ganz im Ausschnitt und nah genug ist.
  Set<String> _stellenIm(ui.Rect rahmen) => {
    for (final m in leben.stadt.motive)
      if (m.punkt case final p?)
        if (_motivStelle(p) case (final x, final y, final z) when dist(x, y, detektivX, detektivY) < 9.5)
          if (stelleImBild(x, y, z) case final o? when rahmen.contains(o)) m.id,
  };

  (double, double, double)? _motivStelle(List<Object?> p) {
    if (p.first is num) return ((p[0] as num).toDouble(), (p[1] as num).toDouble(), p.length > 2 ? (p[2] as num).toDouble() : 0.6);
    final o = platz(p.first);
    return o == null ? null : (o.$1, o.$2, p.length > 1 ? (p[1] as num).toDouble() : 0.6);
  }

  /// Was das letzte Bild Neues brachte.
  ({List<Motiv> motive, List<Gefallen> gefallen}) letztes = (motive: const [], gefallen: const []);
  int _nr = 0;

  @override
  Aufnahme? loeseAus(ui.Rect rahmen) {
    if (!sucher) return null;
    final drauf = imRahmen(rahmen);
    final augenblicke = {for (final MapEntry(key: id, value: g) in drauf.entries) ?leute[id]?.moment: g};
    final a = Aufnahme(nr: ++_nr, ort: gegend((detektivX, detektivY)), leute: drauf, augenblicke: augenblicke, sekunde: gang.zeit, abschnitt: 0);
    letztes = leben.werteBild({
      for (final MapEntry(key: id, value: g) in drauf.entries)
        if (g >= 2) id.startsWith('tier:') ? id : 'wer:$id',
      for (final m in augenblicke.keys) 'moment:$m',
    }, _stellenIm(rahmen));
    melde();
    return a;
  }

  // --- Aussehen und Licht ---------------------------------------------------------------------

  @override
  LookDef? get detektivAussehen => leben.kleid?.look ?? super.detektivAussehen;

  @override
  SzenenLicht? get licht {
    final l = super.licht!;
    if (l.tag) return l;
    return SzenenLicht(
      dunkel: l.dunkel,
      taschenlampe: false,
      helleRaeume: l.helleRaeume,
      punkte: [
        for (final k in _kleines)
          if (k.bis case (final x, final y, _)) ...[
            if (k.tut == 'an') SzenenLichtpunkt((k.x + x) / 2, (k.y + y) / 2, z: 1.6, radius: 3.4, farbe: const ui.Color(0xFFFFC26A)),
          ] else if (k.art == 'schrottreiher') ...[
            if (k.schritt > 3) SzenenLichtpunkt(k.x - 0.4, k.y + 0.2, z: 1.7, radius: 4.4, farbe: const ui.Color(0xFFFFC26A)),
          ] else if (_leuchtet[k.art] case (final radius, final z))
            SzenenLichtpunkt(k.x, k.y, z: k.z + z, radius: radius, farbe: k.farbe ?? const ui.Color(0xFFFFB45A), flackern: bewegungReduziert ? 0 : 0.2),
      ],
    );
  }

  /// Die Ketten hängen, sobald jemand sie aufgehängt hat. Brennen tun sie erst,
  /// wenn die erste Laterne brennt.
  bool get _festlicht => zeit != 'tag' && leben.gilt('lichterfest|offen:fest_abend');

  static const _leuchtet = {'laterne': (1.9, 0.5), 'lichterbaum': (4.2, 1.6), 'buehne': (2.6, 1.2)};

  @override
  Future<void> dispose() {
    leben.removeListener(_neuBesetzen);
    // Beim Wechsel des Lichts steht die nächste Karte schon.
    if (Klangquellen.instanz.lebendes == _laute) Klangquellen.instanz.lebendes = null;
    return super.dispose();
  }

  // --- Was man hört ---------------------------------------------------------------------

  /// Brunnen, Kanal und Stände, dazu Leute, denen man nachhören kann.
  Iterable<(String, double, double)> _laute() => Stadtklang.laute(
    [
      for (final l in leute.values)
        if (l.zuSehen) (id: l.id, x: l.x, y: l.y, geht: l.geht, tut: l.tut, moment: l.moment),
    ],
    x: detektivX,
    lage: leben.lage,
  );
}

class _Tier {
  _Tier(this.def, this.l, this.orte);
  final Stadttier def;
  final Laeufer l;
  final List<(double, double)> orte;
  (double, double)? nach;
  int ziel = 0;
  double schritt = 0, ruht = 3, ganz = 0;
}

/// Etwas läuft davon, von Stelle zu Stelle. An der letzten bekommt man es.
class _Jagd {
  _Jagd(this.gefallen, this.schritt_, this.stellen) : x = stellen.first.$1, y = stellen.first.$2;
  final Gefallen gefallen;
  final Schritt schritt_;
  final List<(double, double)> stellen;
  double x, y, blick = 0, schritt = 0;
  int _bei = 0;

  /// Es rührt sich nicht und lässt einen heran.
  bool get ruht => _bei == stellen.length - 1 && dist(x, y, stellen[_bei].$1, stellen[_bei].$2) < 0.05;

  void schrittWeiter(double dt, double px, double py, {required bool rennt}) {
    final (zx, zy) = stellen[_bei];
    final d = dist(x, y, zx, zy);
    if (d < 0.05) {
      if (_bei < stellen.length - 1 && dist(x, y, px, py) < 2) _bei++;
      return;
    }
    final v = math.min(d, 3.1 * dt);
    blick = math.atan2(zy - y, zx - x);
    x += (zx - x) * v / d;
    y += (zy - y) * v / d;
    schritt += v * 0.8;
  }
}
