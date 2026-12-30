import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:mordakte_core/mordakte_core.dart' hide Fakt;
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/iso_math.dart';
import '../game/nebenbei.dart';
import '../game/scene/ding_oeffnung.dart';
import '../game/scene/figur_rig.dart' show fnv32;
import '../game/scene/kleintiere.dart';
import '../game/scene/menge.dart';
import 'mengen.dart';
import '../game/scene/prop_painter.dart';
import '../game/scene/becken.dart';
import '../game/scene/sitze.dart';
import '../game/szenen_erweiterung.dart';
import '../game/tiere.dart';
import '../game/welt_szene.dart';
import '../handgriffe/bild/stift.dart' show farbeAus;
import '../klang/geschichte.dart' show dingKlingt;
import '../l10n/sprache.dart';
import '../party/daten.dart';
import '../party/karten_quelle.dart';
import '../vierhaendig/vorrat.dart' show Handstelle;
import 'bleibt.dart';
import 'fundbilder.dart';
import 'fundfoto.dart';
import 'gemeinsam/runde.dart';
import 'kapitel.dart';
import 'stand.dart';
import 'taten.dart';
import 'unterwegs.dart';
import 'umbau.dart';
import 'wohin.dart';

/// Die Spielwelt eines Ermittlungskapitels: frei begehbar, mit den Stellen und
/// Personen des Kapitels. Laufen, Antippen, Tasten und Controller erledigt der
/// Renderer; wer angesprochen oder untersucht wird, meldet [onZiel].
class ErmittlungsKarte extends WeltSzene with NebenbeiSzene, TiereSzene implements GefuehrteSzene, SzenenEbenen, SzenenMoebelorte, SzenenSpiel, SzenenSpurensuche, SzenenMenge {
  ErmittlungsKarte(PartyDaten daten, this.stand, {required this.onZiel, this.onDing, this.runde, this.haende, this.onHaende}) : super(daten, const _KeinAbend()) {
    _welt = _baue();
    _besiedle();
    // Der Stand kann von einer älteren Karte stammen: Wer jetzt in einer Wand stünde, beginnt am Anfang.
    final alt = switch (stand.stelle) { (final x, final y) when raster.canStand(x, y, Tuning.playerRadius) => (x, y), _ => null };
    final (x, y) = alt != null ? _heraus(alt) : _daneben(_heraus(platz(stand.kapitel.start) ?? (detektivX, detektivY)));
    stelleDetektiv(x, y);
    if (alt == null && !stand.weiss('m_vorspann')) _stelleVorDieTuer();
    stand.addListener(_neu);
    zeigeFall();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => zeigeWelt());
  }

  final ErmittlungsStand stand;

  /// Andere, die dasselbe Kapitel gerade mitspielen.
  final Ermittlungsrunde? runde;

  /// Eine Stelle oder Person ist erreicht (Kennung im Kapitel).
  final void Function({Stelle? stelle, String? person}) onZiel;

  /// Ein Möbel, eine Lampe oder eine Tür wurde benutzt und hat etwas zu sagen.
  final void Function(Ertrag e)? onDing;

  /// Eine Stelle, an der es zwei braucht (`lib/vierhaendig/`), und was geschieht, wenn man dort zupackt.
  final Handstelle? haende;
  final VoidCallback? onHaende;
  static const _haende = 'haende';

  /// Erst wenn man sich ein wenig umgesehen hat: Am Anfang gibt es genug anderes zu lernen.
  static const haendeAb = 7;
  late final (int, int)? haendeKachel = switch (haende) { null => null, final h => switch (daten.kanon.graph.einrichtung[h.ding]) { null => null, final e => (e.x, e.y) } };
  String? get _haendeRaum => switch (haendeKachel) { null => null, (final x, final y) => daten.kanon.graph.raumAn(x + 0.5, y + 0.5)?.id };
  bool get haendeOffen => _haendeRaum != null && !_fort.contains(_haendeRaum) && stand.fortschritt >= haendeAb && !stand.weiss(ErmittlungsStand.haendeMerkmal);

  /// Hat man das Zeichen gerade vor Augen?
  bool get haendeZuSehen => wegzeichen.any((z) => z.id == _haende);

  late final Timer _timer;
  late ScenarioDef _welt;

  /// Räume, die in [_welt] gerade fehlen.
  late Set<String> _fort;

  /// Was in [_welt] gerade anders steht als im Plan.
  Umbau? _umbau;

  /// Wo man geht, richtet sich nach dem Umbau, mit dem das Kapitel beginnt.
  @override
  MapDef get laufkarte => umbauIn(stand.kapitel.id, (_) => false)?.auf(super.laufkarte) ?? super.laufkarte;

  /// Solange ein Fenster offen ist, steht der Detektiv still.
  bool _still = false;
  String? _spricht;
  Stelle? _nah;

  void halte({required bool still, String? spricht, Stelle? stelle}) {
    if (_still == still && _spricht == spricht && _nah == stelle) return;
    _still = still;
    _spricht = spricht;
    _nah = stelle;
    zeigeWelt();
  }

  // --- Wer redet ---------------------------------------------------------------

  /// Wer in der laufenden Szene spricht, wen die Kamera zeigt und wer überhaupt etwas sagt.
  String? _redner, _zuletzt;
  Set<String> _runde = const {};

  /// Reden andere miteinander, fährt die Kamera zu ihnen, und wer spricht, redet mit den Händen.
  /// [unter] sind alle, die in der Szene etwas sagen; leer ist sie vorbei. Erzählt nur jemand
  /// ([wer] ist `null`), bleibt das Bild bei denen, die zuletzt sprachen, oder geht zu dem, von dem
  /// die Zeile handelt ([von]).
  void rede(String? wer, {required Set<String> unter, String? von}) {
    final zeigt = unter.isEmpty || wer == 'ich' ? null : wer ?? von ?? _zuletzt;
    if (_redner == wer && _zuletzt == zeigt && setEquals(_runde, unter)) return;
    _redner = wer;
    _runde = unter;
    _zuletzt = zeigt;
    zeigeWelt();
  }

  /// Eine neue Szene beginnt beim Detektiv, nicht bei dem, der in der letzten zuletzt gesprochen hat.
  void neueSzene() {
    if (_zuletzt == null) return;
    _zuletzt = null;
    zeigeWelt();
  }

  Offset? _ortVon(String person) => switch (stand.personen[person]) {
        null => null,
        final p => switch (_personPlatz(p)) { (final x, final y) => Offset(x, y), null => null },
      };

  /// Die Runde um den Redner: Wer nah genug bei ihm steht, um mitzureden.
  List<Offset> _umRedner(String person) {
    final o = _ortVon(person);
    return [
      if (o != null) ...[
        o,
        for (final p in _runde)
          if (p != person)
            if (_ortVon(p) case final q? when (q - o).distance < _redeweite) q,
      ],
    ];
  }

  static const _redeweite = 4.5;

  @override
  Offset? get kameraBlick {
    final alle = _zuletzt == null ? const <Offset>[] : _umRedner(_zuletzt!);
    if (alle.isEmpty) return super.kameraBlick;
    final mitte = alle.reduce((a, b) => a + b) / alle.length.toDouble();
    // Steht man dabei, bleibt man selbst mit im Bild.
    return (mitte - wo).distance < 3 ? super.kameraBlick : mitte;
  }

  @override
  double? blickVon(String npcId) {
    if (_runde.isEmpty) return null;
    final ich = _person(npcId), o = _runde.contains(ich) ? _ortVon(ich) : null;
    if (o == null) return null;
    Offset? hin;
    if (_redner != null && _redner != ich && _redner != 'ich') {
      hin = _ortVon(_redner!);
    } else if (_redner != 'ich') {
      final andere = [for (final p in _runde) if (p != ich) ?_ortVon(p)]..sort((a, b) => (a - o).distance.compareTo((b - o).distance));
      hin = andere.firstOrNull;
      // Wer beim Detektiv steht, redet mit ihm.
      if (hin != null && (wo - o).distance < (hin - o).distance) return null;
    }
    return hin == null || (hin - o).distance > _redeweite || (hin - o).distance < 0.1 ? null : (hin - o).direction;
  }

  /// Was der Text von der Person erzählt, bis man mit ihr redet.
  Tat? _tat(String person) => _unterwegs.ort(person) != null || _spricht == person && !schlaeftFest(stand, person) ? null : _erzaehlt(person);

  Tat? _erzaehlt(String person) => _seitEreignis(person) ?? taten[stand.kapitel.id]?[stand.gespraechMit(person)?.id];

  /// Was jemand tut, seit etwas geschehen ist (`jutta@ereignis:e_bahnen`). Der letzte Eintrag, der gilt, zählt.
  Tat? _seitEreignis(String person) {
    Tat? t;
    for (final e in (taten[stand.kapitel.id] ?? const <String, Tat>{}).entries) {
      if (e.key.startsWith('$person@') && stand.weiss(e.key.substring(person.length + 1))) t = e.value;
    }
    return t;
  }

  @override
  String? spieltGerade(String npcId) {
    final p = _person(npcId);
    if (_unterwegs.ort(p) != null) return '';
    if (_seitEreignis(p) case final t?) return t.tut ?? '';
    if (_runde.contains(p) && !schlaeftFest(stand, p)) return p == _redner ? 'reden' : 'zuhoeren';
    // Wer nur etwas trägt oder kniet, hat die Hände voll und schaut nicht auch noch auf die Uhr.
    return switch (_tat(p)) { null => null, final t => t.tut ?? '' };
  }

  @override
  String? haelt(String npcId) => _erzaehlt(_person(npcId))?.traegt;

  @override
  bool buecktSich(String npcId) => _tat(_person(npcId))?.kniet ?? false;

  /// Wer an einem Tisch sitzt, sitzt ihm zugewandt. Sonst zeigen die Knie nach vorn, wo Platz ist.
  @override
  ({String auf, double blick})? sitzt(String npcId) {
    final p = _person(npcId), t = _erzaehlt(p), auf = t?.sitzt, o = auf == null ? null : _ortVon(p);
    if (auf == null || o == null || _unterwegs.ort(p) != null) return null;
    final x = o.dx.floor(), y = o.dy.floor();
    PropDef? daneben(int viertel) => _moebelAuf[switch (viertel) { 0 => (x + 1, y), 1 => (x, y + 1), 2 => (x - 1, y), _ => (x, y - 1) }];
    final tisch = auf == 'boden' ? null : [0, 1, 2, 3].where((i) => _tische.contains(daneben(i)?.type)).firstOrNull;
    return (auf: auf, blick: t?.blick ?? (tisch ?? (daneben(1) == null ? 1 : 0)) * math.pi / 2);
  }

  static const _tische = {'table', 'desk', 'piano', 'party_tisch', 'party_tafel', 'counter', 'bar'};

  // --- Plätze ------------------------------------------------------------------

  /// Freie Kachel zu einem Platz: ein Ort liegt schon frei, vor ein Möbelstück
  /// stellt man sich.
  (double, double)? platz(Platz p) {
    if (daten.kanon.graph.tueren[p.ort] case final t?) return _vorTuer(t);
    final z = _punkt(p);
    if (z == null || raster.canStand(z.$1, z.$2, Tuning.playerRadius)) return z;
    (double, double)? best;
    var weit = double.infinity;
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        final x = z.$1.floor() + dx + 0.5, y = z.$2.floor() + dy + 0.5;
        // Vorn (Süden und Osten) steht man im Bild am besten.
        final w = dist(x, y, z.$1, z.$2) - (dx + dy) * 0.05;
        if (w < weit && raster.canStand(x, y, Tuning.playerRadius)) {
          weit = w;
          best = (x, y);
        }
      }
    }
    return best;
  }

  /// Wo eine Person ist: Auf der Kachel eines Stuhls, Sessels oder einer Bank sitzt sie.
  (double, double)? _personPlatz(Platz p) => p.ort == null && _sitze.contains(Pt(p.x.floor(), p.y.floor())) ? (p.x.floor() + 0.5, p.y.floor() + 0.5) : platz(p);

  late final Set<Pt> _sitze = {
    for (final m in laufkarte.props)
      if (Sitzplatz.auf(m, east: false, rueck: false) != null) Pt(m.x, m.y),
  };

  /// Vor einer Tür: auf der Seite, auf der man schon ist, sonst dort, von wo sie aufgeht.
  (double, double)? _vorTuer(Tuer t) {
    final hier = raumHier, seite = hier == t.nach ? t.nach : t.von;
    final k = t.kacheln.first;
    for (final (dx, dy) in const [(0, 1), (1, 0), (-1, 0), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)]) {
      final x = k.x + dx + 0.5, y = k.y + dy + 0.5;
      if (daten.kanon.graph.raumAn(x, y)?.id == seite && raster.canStand(x, y, Tuning.playerRadius)) return (x, y);
    }
    return null;
  }

  (double, double)? _punkt(Platz p) {
    final ort = p.ort;
    if (ort == null) return (p.x, p.y);
    if (daten.kanon.graph.orte[ort] case final o?) return (o.x, o.y);
    if (daten.kanon.graph.tueren[ort] case final t?) return (t.kacheln.first.x + 0.5, t.kacheln.first.y + 0.5);
    return switch (daten.kanon.graph.einrichtung[ort]) { null => null, final e => (e.x + 0.5, e.y + 0.5) };
  }

  /// Raum einer Stelle oder Person, für „Wohin?“.
  String? raumVon(Platz p) {
    final z = platz(p);
    return z == null ? null : daten.kanon.graph.raumAn(z.$1, z.$2)?.id;
  }

  /// Worum es an einer Stelle geht: Oft ist ihr Platz nur der Punkt davor. Dann zählt das Möbel
  /// daneben, am liebsten eines, das im Titel vorkommt.
  Offset? _mitteVon(Stelle s) {
    final p = _punkt(s.platz);
    if (p == null) return null;
    final g = daten.kanon.graph, titel = s.titel.toLowerCase(), raum = g.raumAn(p.$1, p.$2)?.id;
    if (g.einrichtung.containsKey(s.platz.ort) || g.tueren.containsKey(s.platz.ort)) return Offset(p.$1, p.$2);
    Offset? best;
    var wert = double.infinity;
    for (final e in g.einrichtung.values) {
      final x = e.x + 0.5, y = e.y + 0.5, d = dist(x, y, p.$1, p.$2);
      // Das längste gemeinsame Wort zählt am meisten: „Dein Schreibtisch“ meint nicht „Dein Stuhl“.
      final wort = e.name.toLowerCase().split(RegExp('[^a-zäöüß]+')).where((w) => w.length > 3 && titel.contains(w)).fold(0, (l, w) => math.max(l, w.length));
      if (d >= (wort > 0 ? 3.3 : 1.7) || g.raumAn(x, y)?.id != raum) continue;
      // Eine Liste liegt eher auf dem Tisch als auf dem Stuhl davor.
      final w = wort > 0 ? d - 1.6 - wort * 0.1 : (e.name.toLowerCase().contains('stuhl') ? d + 1 : d);
      if (w < wert) (best, wert) = (Offset(x, y), w);
    }
    return best ?? Offset(p.$1, p.$2);
  }

  /// Wer die Briefkästen anklickt, meint den Zettel daran, auch wenn dessen Platz davor liegt und dort jemand steht.
  @override
  String? ortAmMoebel(int x, int y) {
    if (_still || entsorgt) return null;
    final hier = Offset(x + 0.5, y + 0.5);
    for (final s in stand.stellen) {
      if (stand.offen(s) && _mitteVon(s) == hier) return s.id;
    }
    return null;
  }

  /// Wo eine Stelle in einem Fenster dieser Größe liegt, wenn die Kamera auf sie und den Detektiv
  /// herangefahren ist: Der Renderer stellt die Mitte zwischen beiden in den freien Bildteil.
  Offset imBild(Stelle s, Size fenster, SzenenRand rand) {
    final frei = Rect.fromLTRB(rand.links + 8, rand.oben + 8, fenster.width - rand.rechts - 8, fenster.height - rand.unten - 8);
    final ziel = _mitteVon(s);
    if (ziel == null) return frei.center;
    final zoom = math.min((fenster.shortestSide / (7.2 * Iso.tileW)).clamp(0.42, 2.6) * 1.75, 2.6);
    return frei.center + (Iso.toScreen(ziel.dx, ziel.dy, 0.5) - (Iso.toScreen(ziel.dx, ziel.dy, 0.9) + Iso.toScreen(detektivX, detektivY, 0.9)) / 2) * zoom;
  }

  /// Der Plan des Orts, wie er gerade ist: ohne Räume, die noch fehlen.
  RaumGraph get plan => daten.kanon.graph.ohne(_fort);

  /// Wo man steht, in Kacheln: für den Grundriss.
  Offset get wo => Offset(detektivX, detektivY);

  String? get raumHier => daten.kanon.graph.raumAn(detektivX, detektivY)?.id;

  /// Kommt man hinein? Nicht, solange auf jedem Weg dorthin eine verschlossene Tür liegt. Wohin von
  /// hier gar keine Tür führt (ein anderes Haus), zählen nur die eigenen Türen des Raums.
  bool betretbar(String raum) {
    if (_fort.contains(raum)) return false;
    // Wer gerade in einer Tür steht, zählt zu einem der beiden Räume daneben.
    final hier = raumHier ?? daten.kanon.graph.tueren.values.where((t) => t.kacheln.contains(Pt(detektivX.floor(), detektivY.floor())) && !_fort.contains(t.von)).firstOrNull?.von;
    if (raum == hier) return true;
    if (hier != null) {
      if (_verbunden(hier, (t) => !_zu(t)).contains(raum)) return true;
      if (_verbunden(hier, (_) => true).contains(raum)) return false;
    }
    final tueren = daten.kanon.graph.tueren.values.where((t) => t.von == raum || t.nach == raum);
    return tueren.isEmpty || tueren.any((t) => !_zu(t));
  }

  /// Verschließt das Kapitel die Tür, oder kennt der Plan sie nur verschlossen und das Kapitel sagt nichts dazu?
  bool _zu(Tuer t) => stand.verschlossen(t.id) || (_imPlanZu(t.id) && !stand.kapitel.dinge.containsKey(t.id));

  /// Alle Räume, in die man von [raum] aus durch Türen kommt, die [durch] gelten lässt.
  Set<String> _verbunden(String raum, bool Function(Tuer t) durch) {
    final da = {raum}, offen = [raum];
    while (offen.isNotEmpty) {
      final r = offen.removeLast();
      for (final t in daten.kanon.graph.tueren.values) {
        if ((t.von != r && t.nach != r) || _fort.contains(t.von) || _fort.contains(t.nach) || !durch(t)) continue;
        final n = t.von == r ? t.nach : t.von;
        if (da.add(n)) offen.add(n);
      }
    }
    return da;
  }

  /// Geht ohne Weg in einen Raum: an den ersten Ort darin.
  void geheIn(String raum) {
    for (final o in daten.kanon.graph.orte.values) {
      if (o.raum == raum && raster.canStand(o.x, o.y, Tuning.playerRadius) && !_eingeschlossen.contains(Pt(o.x.floor(), o.y.floor()))) return versetze(Platz.kachel(o.x, o.y));
    }
  }

  /// Zeigt den anderen in der Runde, wo man steht, ohne auf den ersten Schritt zu warten.
  void meldePlatz() => runde?.bewegt(detektivX, detektivY, detektivBlick, raumHier);

  void versetze(Platz p) {
    final z = platz(p);
    if (z == null) return;
    final frei = _daneben(_heraus(z));
    if ((wo - Offset(frei.$1, frei.$2)).distance > 4) _unterwegs.zuEnde();
    stelleDetektiv(frei.$1, frei.$2);
    stand.stelle = frei;
    runde?.bewegt(frei.$1, frei.$2, detektivBlick, raumHier);
  }

  /// Der Weg, auf dem man zu Beginn des Kapitels hereinkommt; leer, wenn man schon dasteht.
  List<Offset> _einzug = const [];
  bool _tritt = false;

  /// Ein neues Kapitel beginnt an einer Tür des Raums, ohne passende Tür (unter freiem Himmel) ein paar
  /// Schritte weiter. [trittEin] geht von dort an den Anfangsplatz.
  void _stelleVorDieTuer() {
    final start = wo, von = Pt(start.dx.floor(), start.dy.floor()), raum = raumHier, g = daten.kanon.graph;
    final besetzt = {for (final p in figurenAnsicht().npcs) if (p.alive) Pt(p.x.floor(), p.y.floor())};
    List<Offset>? weg(Pt p) {
      if (besetzt.contains(p)) return null;
      final k = raster.findPath(von, p, extraBlockiert: besetzt);
      if (k == null || k.length < 3 || k.length > 9 || k.any(besetzt.contains)) return null;
      // Nur durch die eine Tür, nicht auf einem Umweg durch eine verschlossene.
      if (k.any((q) => q != p && g.raumAn(q.x + 0.5, q.y + 0.5)?.id != raum)) return null;
      return [for (final q in k.reversed) if (q != von) Offset(q.x + 0.5, q.y + 0.5), start];
    }

    final wege = [
      for (final t in g.tueren.values)
        if ((t.von == raum || t.nach == raum) && !_zu(t) && !_fort.contains(t.von) && !_fort.contains(t.nach)) ?weg(t.kacheln.first),
    ];
    if (wege.isEmpty) {
      for (final (dx, dy) in const [(-5, 0), (0, -5), (5, 0), (0, 5), (-4, 0), (0, -4), (4, 0), (0, 4), (-3, 0), (0, -3)]) {
        final p = Pt(von.x + dx, von.y + dy);
        if (g.raumAn(p.x + 0.5, p.y + 0.5)?.id != raum || !raster.canStand(p.x + 0.5, p.y + 0.5, Tuning.playerRadius)) continue;
        if (weg(p) case final w?) wege.add(w);
        if (wege.isNotEmpty) break;
      }
    }
    if (wege.isEmpty) return;
    // Ein paar Schritte sieht man gern, eine lange Wanderung nicht.
    int wert(List<Offset> w) => (w.length - 5).abs();
    _einzug = wege.reduce((a, b) => wert(b) < wert(a) ? b : a);
    final blick = (_einzug[1] - _einzug.first).direction;
    stelleDetektiv(_einzug.first.dx, _einzug.first.dy);
    detektivBlick = blick;
  }

  /// Der Vorspann beginnt: Man kommt herein.
  void trittEin() => _tritt = true;

  void _gehtHerein(double sekunden) {
    if (_einzug.isEmpty || !_tritt) return;
    // Wer den Vorspann schon weggedrückt hat, geht von hier an selbst.
    if (!_still || bewegungReduziert) {
      if (bewegungReduziert) stelleDetektiv(_einzug.last.dx, _einzug.last.dy);
      _einzug = const [];
      return meldePlatz();
    }
    var rest = sekunden * 2.3;
    while (rest > 0 && _einzug.isNotEmpty) {
      final hin = _einzug.first - wo, weit = hin.distance;
      if (weit > 0.001) detektivBlick = hin.direction;
      if (weit > rest) {
        detektivX += hin.dx / weit * rest;
        detektivY += hin.dy / weit * rest;
        break;
      }
      detektivX = _einzug.first.dx;
      detektivY = _einzug.first.dy;
      rest -= weit;
      _einzug = _einzug.sublist(1);
    }
    if (_einzug.isEmpty) {
      detektivBlick = math.pi / 4;
      meldePlatz();
    }
    zeigeWelt();
  }

  /// Zu Beginn des Kapitels geht man wirklich, sonst läuft der Renderer.
  @override
  bool get detektivGeht => _tritt && _einzug.isNotEmpty;

  /// Kacheln, die ringsum von Möbeln und Wänden eingeschlossen sind: Wer dort hingestellt wird, kommt nicht mehr weg.
  late final Set<Pt> _eingeschlossen = () {
    final aus = <Pt>{}, gesehen = <Pt>{};
    // Verschlossene Türen zählen als Ausgang; sie gehen im Lauf des Kapitels auf.
    bool frei(int x, int y) => !raster.blocked(x, y) || raster.charAt(x, y) == TileChar.lockedDoor;
    for (var y = 0; y < raster.height; y++) {
      for (var x = 0; x < raster.width; x++) {
        if (!frei(x, y) || !gesehen.add(Pt(x, y))) continue;
        final insel = [Pt(x, y)];
        for (var i = 0; i < insel.length; i++) {
          for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
            final n = Pt(insel[i].x + dx, insel[i].y + dy);
            if (frei(n.x, n.y) && gesehen.add(n)) insel.add(n);
          }
        }
        if (insel.length < 6 && insel.every((p) => !raster.isDoor(p.x, p.y))) aus.addAll(insel);
      }
    }
    return aus;
  }();

  /// Aus einer eingeschlossenen Ecke heraus auf die nächste Kachel im selben Raum, von der man weiterkommt.
  (double, double) _heraus((double, double) z) {
    bool fest(double x, double y) => _eingeschlossen.contains(Pt(x.floor(), y.floor()));
    if (!fest(z.$1, z.$2)) return z;
    final raum = daten.kanon.graph.raumAn(z.$1, z.$2)?.id;
    var best = z, weit = double.infinity;
    for (var dy = -3; dy <= 3; dy++) {
      for (var dx = -3; dx <= 3; dx++) {
        final x = z.$1.floor() + dx + 0.5, y = z.$2.floor() + dy + 0.5, w = dist(x, y, z.$1, z.$2);
        if (w < weit && raster.canStand(x, y, Tuning.playerRadius) && !fest(x, y) && daten.kanon.graph.raumAn(x, y)?.id == raum) (best, weit) = ((x, y), w);
      }
    }
    return best;
  }

  static const _ringsum = [(0.0, 1.1), (1.1, 0.0), (0.8, 0.8), (-0.8, 0.8), (0.8, -0.8), (-1.1, 0.0), (0.0, -1.1), (-0.8, -0.8), (0.0, 1.8), (1.8, 0.0)];

  /// Bis drei Kacheln weit, das Nächste zuerst: wo es voll ist.
  static final _weiter = [
    for (var dy = -3; dy <= 3; dy++)
      for (var dx = -3; dx <= 3; dx++)
        if (dx != 0 || dy != 0) (dx.toDouble(), dy.toDouble()),
  ]..sort((a, b) => (a.$1 * a.$1 + a.$2 * a.$2).compareTo(b.$1 * b.$1 + b.$2 * b.$2));

  /// Steht dort schon jemand, stellt man sich davor statt darauf. Auch genau vor jemandem steht man nicht:
  /// Dann sähe es aus, als säße dem Hut ein zweiter Kopf auf.
  (double, double) _daneben((double, double) z) {
    final leute = [
      for (final o in stand.personen.values) ?_personPlatz(o),
    ];
    bool besetzt(double x, double y) => leute.any((p) => dist(x, y, p.$1, p.$2) < 0.8);
    bool verdeckt(double x, double y) => leute.any((p) => x - p.$1 > 0.4 && x - p.$1 < 1.9 && y - p.$2 > 0.4 && y - p.$2 < 1.9 && (x - p.$1 - y + p.$2).abs() < 0.5);
    if (!besetzt(z.$1, z.$2) && !verdeckt(z.$1, z.$2)) return z;
    final raum = daten.kanon.graph.raumAn(z.$1, z.$2)?.id;
    for (final frei in const [true, false]) {
      for (final (dx, dy) in [..._ringsum, if (frei) ..._weiter]) {
        final x = z.$1 + dx, y = z.$2 + dy;
        if (besetzt(x, y) || frei && verdeckt(x, y) || !raster.canStand(x, y, Tuning.playerRadius) || _eingeschlossen.contains(Pt(x.floor(), y.floor()))) continue;
        if (daten.kanon.graph.raumAn(x, y)?.id == raum) return (x, y);
      }
      if (!besetzt(z.$1, z.$2)) return z;
    }
    return z;
  }

  // --- Welt --------------------------------------------------------------------

  static LText _fest(String s) => LText.fromJson({'de': s, 'en': s});

  ScenarioDef _baue() {
    final k = stand.kapitel;
    _fort = stand.verborgen;
    final w = k.wetter || k.ereignisse.any((e) => e.wetter == true) ? daten.szenario : daten.szenario.ohneWetter();
    final ganz = w.ohneRaeume(_fort, moebel: daten.kanon.graph.kacheln(_fort));
    _umbau = umbauIn(k.id, stand.weiss);
    final welt = switch (_umbau) { null => ganz, final u => ganz.umgebaut(u.id, u.auf(ganz.map)) };
    _fassungen.add(welt.id);
    return welt.mit(
      hotspots: [
        for (final s in k.stellen)
          if (_punkt(s.platz) case (final x, final y) when !_fort.contains(daten.kanon.graph.raumAn(x, y)?.id))
            HotspotDef(id: s.id, name: _fest(s.titel), x: x.floor(), y: y.floor(), kind: HotspotKind.search, searchMs: null, requires: Requirement.fromJson(null), fromChapter: 1, ghost: false),
        if (haendeKachel case (final x, final y) when !_fort.contains(_haendeRaum))
          HotspotDef(id: _haende, name: _fest(haende!.name), x: x, y: y, kind: HotspotKind.search, searchMs: null, requires: Requirement.fromJson(null), fromChapter: 1, ghost: false),
      ],
      suspects: [
        ...w.suspects,
        for (final n in k.neue)
          SuspectDef(id: _kennung(n.id), name: _fest(n.name), role: _fest(n.titel), bio: _fest(''), look: LookDef.fromJson(n.look), x: 0, y: 0, traits: const {}, candidate: false, motives: const [], witness: false, lines: const {}),
      ],
    );
  }

  @override
  Map<String, ScenarioDef> get scenarios => {_welt.id: _welt};

  @override
  ScenarioDef? get scenario => _welt;

  /// Mit und ohne den fehlenden Raum ist es derselbe Ort: Der Renderer blendet um, statt neu anzufliegen.
  @override
  Set<String> get ebenenSzenarien => stand.kapitel.verborgen.isEmpty && !umbauten.containsKey(stand.kapitel.id) ? const {} : _fassungen;
  final Set<String> _fassungen = {};

  @override
  String get fallSzenarioId => _welt.id;

  void _neu() {
    if (entsorgt) return;
    _zeichen = null;
    // Ein Raum kommt dazu oder verschwindet, oder die Plane fliegt davon: Die Welt wird neu gebaut, der Renderer blendet hinüber.
    if (!setEquals(_fort, stand.verborgen) || _umbau != umbauIn(stand.kapitel.id, stand.weiss)) {
      _welt = _baue();
      _besiedle();
      _dinge = _alleDinge();
    }
    _machtSichAuf();
    zeigeFall();
  }

  /// Kennung der Person im Renderer.
  String _kennung(String person) => _doppelt.contains(person) ? '$_eigen$person' : daten.npcKennung[person] ?? person;
  String _person(String kennung) => kennung.startsWith(_eigen) ? kennung.substring(_eigen.length) : daten.kanonKennung[kennung] ?? kennung;

  /// Neue Leute des Kapitels, deren Kennung in der Welt schon jemand anderem gehört: Der Neffe bekäme sonst
  /// das Gesicht und die Gespräche des Schließers.
  late final Set<String> _doppelt = {for (final n in stand.kapitel.neue) if (!daten.npcKennung.containsKey(n.id) && daten.kanonKennung.containsKey(n.id)) n.id};
  static const _eigen = 'kapitel:';

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
        npcs: [
          for (final p in {...stand.personen.keys, ..._unterwegs.gehenFort})
            if (_unterwegs.ort(p) ?? _ortVon(p) case final o?) NpcView(id: _kennung(p), x: o.dx, y: o.dy, alive: !stand.kapitel.tot.contains(p), talkingTo: (_spricht == p || _redner == p) && !schlaeftFest(stand, p) ? 'me' : null),
        ],
        gehend: {for (final p in _unterwegs.wer) _kennung(p)},
      );

  // --- Wer woanders hingeht ------------------------------------------------------

  final _unterwegs = Unterwegs();
  late Map<String, Offset> _standAn = _alleOrte();
  late Tageszeit _stundeEben = stand.zeit;
  Map<String, Offset> _alleOrte() => {for (final p in stand.personen.keys) p: ?_ortVon(p)};

  /// Ein Ereignis stellt Leute um: Wer dabei zu sehen ist, geht hin, kommt zur Tür herein oder geht zur Tür hinaus.
  /// Bei einem Schnitt (andere Stunde, anderer Ort, siehe [versetze]) sind alle schon da.
  void _machtSichAuf() {
    final frueher = _standAn, jetzt = _standAn = _alleOrte(), schnitt = _stundeEben != stand.zeit;
    _stundeEben = stand.zeit;
    if (schnitt) _unterwegs.zuEnde();
    if (schnitt || bewegungReduziert || schleichen != null || _tritt && _einzug.isNotEmpty) return;
    bool nah(Offset o) => (o - wo).distance < 11;
    final wege = <(String, List<Offset>, bool)>[];
    for (final p in {...frueher.keys, ...jetzt.keys}) {
      if (stand.kapitel.tot.contains(p) || schlaeftFest(stand, p)) continue;
      final von = _unterwegs.ort(p) ?? frueher[p], nach = jetzt[p];
      if (von == nach || von != null && nach != null && (von - nach).distance < 0.3) continue;
      _unterwegs.zuEnde(p);
      if (![von, nach].nonNulls.any(nah)) continue;
      final weg = von == null
          ? _durchDieTuer(nach!)?.reversed.toList()
          : nach == null
          ? _durchDieTuer(von)
          : _fussweg(von, nach);
      if (weg == null) continue;
      // Von einem langen Weg sieht man nur das Stück beim Detektiv: Jemand geht los, oder jemand kommt.
      wege.add((p, Unterwegs.stueck(weg, 14, vonHinten: von == null || (von - wo).distance > (weg.last - wo).distance), nach == null));
    }
    // Ein ganzer Platz, der auf einmal losläuft, ist zu viel fürs Auge und für den Browser.
    wege.sort((a, b) => a.$2.length.compareTo(b.$2.length));
    for (final (p, weg, fort) in wege.take(6)) {
      _unterwegs.gehe(p, weg, fort: fort);
    }
  }

  /// Von Stuhl zu Stuhl: Auf den Sitzen selbst steht niemand, dorthin ist es vom freien Feld daneben ein Schritt.
  List<Offset>? _fussweg(Offset von, Offset nach) {
    Pt feld(Offset o) => Pt(o.dx.floor(), o.dy.floor());
    Iterable<Pt> frei(Pt p) => raster.blocked(p.x, p.y) ? [for (final (dx, dy) in const [(0, 1), (1, 0), (-1, 0), (0, -1)]) if (!raster.blocked(p.x + dx, p.y + dy)) Pt(p.x + dx, p.y + dy)] : [p];
    List<Offset>? kurz;
    for (final a in frei(feld(von))) {
      for (final b in frei(feld(nach))) {
        final k = raster.findPath(a, b, maxNodes: 900);
        if (k == null) continue;
        final weg = [von, for (final q in [a, ...k]) if (q != feld(von) && q != feld(nach)) Offset(q.x + 0.5, q.y + 0.5), nach];
        if (kurz == null || Unterwegs.laenge(weg) < Unterwegs.laenge(kurz)) kurz = weg;
      }
    }
    return kurz;
  }

  /// Der kürzeste Weg von [platz] zu einer offenen Tür des Raums.
  List<Offset>? _durchDieTuer(Offset platz) {
    final raum = daten.kanon.graph.raumAn(platz.dx, platz.dy)?.id;
    final wege = [
      for (final t in daten.kanon.graph.tueren.values)
        if ((t.von == raum || t.nach == raum) && !_zu(t) && !_fort.contains(t.von) && !_fort.contains(t.nach)) ?_fussweg(platz, Offset(t.kacheln.first.x + 0.5, t.kacheln.first.y + 0.5)),
    ]..sort((a, b) => Unterwegs.laenge(a).compareTo(Unterwegs.laenge(b)));
    return wege.firstOrNull;
  }

  /// Wer in diesem Kapitel nicht mehr lebt, am Platz, den das Kapitel ihm gibt.
  @override
  Map<String, Ruhestatt> get ruhende => {
        for (final p in stand.kapitel.tot)
          if (stand.personen[p] case final platz?)
            if (_personPlatz(platz) case (final x, final y)) _kennung(p): ruhestattBei(_kennung(p), x, y),
      };

  @override
  bool get mitKellerFall => false;

  @override
  Map<String, String> get zusatzHotspots => {
        for (final s in stand.stellen) s.id: stand.offen(s) ? HotspotState.open : HotspotState.searched,
        if (haendeOffen) _haende: HotspotState.open,
      };

  /// Anstecker tragen nur Ziele in Sicht, sonst wäre die Karte eine Einkaufsliste. Nur wovon
  /// das Ziel oben spricht, zeigt sich auch aus der Ferne.
  @override
  Map<String, ZielArt> get wahl => _still || schleichen != null ? const {} : _zeichenJetzt.wahl;

  @override
  WahlZiele get wahlZiele => _zeichenJetzt.ziele;

  /// Lampen und Möbel, die das Ziel braucht. Antippen heißt hingehen und benutzen.
  @override
  List<Wegzeichen> get wegzeichen => _still || schleichen != null ? const [] : _zeichenJetzt.dinge;

  /// Kachel eines Möbels oder einer Tür, an der man es benutzt.
  (int, int)? dingKachel(String id) => _dinge.entries.where((e) => e.value.id == id).firstOrNull?.key;

  /// Fehlt es noch, weil sein Raum oder es selbst erst im Lauf des Kapitels dazukommt?
  bool dingFehlt(String id) {
    final g = daten.kanon.graph, tuer = g.tueren[id], platz = g.einrichtung[id];
    return {id, tuer?.von, tuer?.nach, if (platz != null) g.raumAn(platz.x + 0.5, platz.y + 0.5)?.id}.any(_fort.contains);
  }

  /// Wie es heißt und wo es steht: Vier Gaslampen unterscheidet nur ihr Zimmer.
  String dingName(String id) {
    final k = dingKachel(id);
    if (k == null) return '';
    return [_dinge[k]!.name, ?daten.kanon.graph.raumAn(k.$1 + 0.5, k.$2 + 0.5)?.anzeigename].join(', ');
  }

  /// Der Renderer fragt in jedem Bild danach; neu gerechnet wird nur im nächsten Raum oder wenn etwas geschah.
  ({Map<String, ZielArt> wahl, WahlZiele ziele, List<Wegzeichen> dinge})? _zeichen;
  String? _zeichenRaum;
  ({Map<String, ZielArt> wahl, WahlZiele ziele, List<Wegzeichen> dinge}) get _zeichenJetzt {
    final hier = raumHier;
    if (_zeichen case final z? when hier == _zeichenRaum) return z;
    _zeichenRaum = hier;
    final sicht = sichtbareRaeume(detektivX, detektivY);
    final (:stellen, :personen, dinge: noetig) = wohin(stand, (p) => _welt.suspectById[_kennung(p)]?.name.resolve() ?? '');
    final wahl = <String, ZielArt>{}, fern = <String, ZielArt>{}, genannt = <String>{}, nah = <String>{};
    void setze(String id, ZielArt art, Platz platz, bool istGenannt) {
      final raum = raumVon(platz);
      if (sicht != null && !sicht.contains(raum) && !(istGenannt && raum != null && betretbar(raum))) {
        if (raum != null && betretbar(raum)) fern[id] = art;
        return;
      }
      wahl[id] = art;
      if (istGenannt) genannt.add(id);
      if (raum == hier) nah.add(id);
    }

    for (final s in stand.stellen) {
      if (stand.offen(s)) setze(s.id, ZielArt.gegenstand, s.platz, stellen.contains(s.id));
    }
    for (final MapEntry(key: p, value: platz) in stand.personen.entries) {
      if (stand.hatNeues(p) || personen.contains(p)) setze(_kennung(p), ZielArt.person, platz, personen.contains(p));
    }
    // Ist hier alles getan, zeigen sich die Zeichen hinter den Türen: Sonst stünde man da und wüsste nicht, wohin.
    if (wahl.isEmpty) wahl.addAll(fern);
    final zeichen = [
      for (final d in noetig)
        if (dingKachel(d) case (final x, final y)?)
          // Die Kennung ist die, unter der der Renderer das Möbel selbst kennt: Wer das Zeichen antippt, geht hin und benutzt es.
          if (daten.kanon.graph.raumAn(x + 0.5, y + 0.5)?.id case final r? when betretbar(r)) Wegzeichen('ding:$x,$y', x + 0.5, y + 0.5, Handlungsbild.suchen, laufen: true),
    ];
    // Nennt das Ziel nichts beim Namen, leuchtet, was im selben Raum zu tun ist.
    final sonst = genannt.isEmpty && zeichen.isEmpty;
    // Wo es zwei braucht, steht nur ein kleines Zeichen: Es ist eine Zugabe und führt nicht zum Ziel.
    if (haendeKachel case (final x, final y) when haendeOffen && betretbar(_haendeRaum!) && (sicht == null || sicht.contains(_haendeRaum) || wahl.isEmpty && zeichen.isEmpty)) {
      zeichen.add(Wegzeichen(_haende, x + 0.5, y + 0.5, Handlungsbild.haende, wichtig: false, laufen: true));
    }
    return _zeichen = (wahl: wahl, ziele: (gold: sonst ? nah : genannt, genannt: !sonst), dinge: zeichen);
  }

  @override
  String get detektivName => '';

  @override
  SzenenLicht? get licht => stand.wetter ? _licht : _licht?.still();

  SzenenLicht? get _licht => switch (stand.zeit) {
        Tageszeit.nacht => super.licht,
        Tageszeit.tag => const SzenenLicht(dunkel: 0, tag: true, taschenlampe: false),
        Tageszeit.abend => SzenenLicht(
            dunkel: 0.4,
            taschenlampe: false,
            punkte: [
              ...dekoKerzen,
              for (final r in daten.kanon.graph.raeume.values)
                SzenenLichtpunkt(r.x + r.b / 2, r.y + r.l / 2, z: 2.2, radius: math.max(r.b, r.l) * 0.62, farbe: const Color(0xFF6A5030)),
            ],
          ),
      };

  @override
  List<Offset> get kameraZiele => const [];

  // --- Möbel, Lampen, Türen ----------------------------------------------------

  static const _lichter = {'lamp', 'candles', 'fireplace', 'tv', 'radio'};

  /// Womit man nichts öffnet, sondern nur nachsieht.
  static const _weich = {'sofa', 'armchair', 'seat', 'bed', 'bookshelf'};

  /// Kachel → Kennung und Art aller Dinge, die sich benutzen lassen.
  late Map<(int, int), ({String id, String name, PropDef? moebel})> _dinge = _alleDinge();

  Map<(int, int), ({String id, String name, PropDef? moebel})> _alleDinge() {
    final g = daten.kanon.graph;
    final moebel = {for (final p in _welt.map.props) (p.x, p.y): p};
    final neu = {if (_umbau case final u?) for (final k in {...u.weg, ...u.kacheln}) k};
    return {
      if (_umbau case Umbau(:final name?, :final id, :final kacheln))
        for (final k in kacheln)
          if (moebel[k] case final p? when nebenbei(p) != null) k: (id: 'umbau_$id', name: sprache.value == 'en' ? name.$2 : name.$1, moebel: p),
      for (final e in g.einrichtung.values)
        if (moebel[(e.x, e.y)] case final p? when !neu.contains((e.x, e.y)) && ( DingOeffnung.kann(p) || _lichter.contains(p.type) || stand.kapitel.dinge.containsKey(e.id) || nebenbei(p) != null)) (e.x, e.y): (id: e.id, name: e.name, moebel: p),
      for (final t in g.tueren.values)
        if (stand.kapitel.dinge.containsKey(t.id) && !_fort.contains(t.von) && !_fort.contains(t.nach))
          for (final k in t.kacheln) (k.x, k.y): (id: t.id, name: t.name, moebel: null),
    };
  }

  /// Möbel, an denen etwas untersucht wurde, bleiben offen stehen.
  bool _untersucht(String id) => stand.kapitel.stellen.any((s) => s.platz.ort == id && stand.weiss('stelle:${s.id}'));

  bool _imPlanZu(String tuer) => daten.kanon.graph.tueren[tuer]!.kacheln.any((k) => raster.charAt(k.x, k.y) == TileChar.lockedDoor);

  bool _bleibtOffen(({String id, String name, PropDef? moebel}) d) => d.moebel == null && !stand.verschlossen(d.id) && _imPlanZu(d.id);

  /// Geht weder auf noch an: Man sieht es sich einmal an und weiß dann, was damit ist.
  static bool _nurAnzusehen(PropDef? p) => p != null && !DingOeffnung.kann(p) && !_lichter.contains(p.type);

  /// Gibt es daran noch etwas zu lesen?
  bool _erzaehltNoch(String id) => !stand.weiss('ding:$id') && (stand.kapitel.dinge[id]?.zeilen.isNotEmpty ?? false);

  DingStand? _dingStand(({String id, String name, PropDef? moebel}) d) {
    if (stand.verschlossen(d.id)) return DingStand.verschlossen;
    final anders = stand.umgelegt(d.id);
    final p = d.moebel;
    if (_nurAnzusehen(p)) return null;
    // Eine Tür, die der Plan verschlossen zeichnet und das Kapitel aufschließt, bleibt offen: Sonst käme niemand hindurch.
    if (p == null && _imPlanZu(d.id)) return DingStand.offen;
    if (p == null) return (stand.kapitel.dinge[d.id]?.stand == 'offen') != anders ? DingStand.offen : null;
    if (DingOeffnung.kann(p)) return (stand.kapitel.dinge[d.id]?.stand == 'offen' || _untersucht(d.id)) != anders ? DingStand.offen : null;
    return (stand.kapitel.dinge[d.id]?.stand == 'aus') != anders ? DingStand.aus : null;
  }

  @override
  Map<(int, int), DingStand> get dinge => entsorgt ? const {} : {for (final MapEntry(:key, :value) in _dinge.entries) key: ?_dingStand(value)};

  @override
  ({String name, String aktion})? dingAktion(int x, int y) {
    final d = _still ? null : _dinge[(x, y)];
    if (d == null || _bleibtOffen(d) && !_erzaehltNoch(d.id)) return null;
    final s = _dingStand(d), l = oberflaeche, p = d.moebel;
    if (_antwortet(d) case final n?) return nebenbeiAktion(n, d.name, x, y);
    if (_nurAnzusehen(p) && stand.weiss('ding:${d.id}')) return null;
    return (
      name: d.name,
      aktion: switch (s) {
        DingStand.verschlossen => l.ermittlung_ding_probieren,
        _ when _nurAnzusehen(p) || _bleibtOffen(d) => l.altstadt_ansehen,
        _ when p != null && !DingOeffnung.kann(p) => s == DingStand.aus ? l.ermittlung_ding_licht_an : l.ermittlung_ding_licht_aus,
        DingStand.offen => p != null && _weich.contains(p.type) ? l.ermittlung_ding_aufraeumen : l.ermittlung_ding_schliessen,
        _ => p != null && _weich.contains(p.type) ? l.ermittlung_ding_nachsehen : l.ermittlung_ding_oeffnen,
      },
    );
  }

  @override
  void benutzeDing(int x, int y) {
    final d = _still || entsorgt ? null : _dinge[(x, y)];
    if (d == null || _bleibtOffen(d) && !_erzaehltNoch(d.id)) return;
    if (_antwortet(d) case final n?) return tueNebenbei(n, x, y);
    final e = stand.benutze(d.id);
    if (e.zeilen.isEmpty && e.neu.isEmpty) return;
    if (!stand.verschlossen(d.id)) dingKlingt(stand.kapitel.id, d.id);
    onDing?.call(e);
  }

  // --- Nebenbei ----------------------------------------------------------------

  /// Was das Ding im Vorbeigehen tut. Zuerst kommt, was das Kapitel dazu erzählt, und auf Polstern liegt nichts mehr.
  Nebenbei? _antwortet(({String id, String name, PropDef? moebel}) d) {
    final p = d.moebel, n = p == null || _erzaehltNoch(d.id) || stand.verschlossen(d.id) ? null : nebenbei(p);
    if (n == null) return null;
    if (_lichter.contains(p!.type) || stand.kapitel.dinge.containsKey(d.id) && !_nurAnzusehen(p)) return null;
    // Unter dem Deckel sind erst die Tasten; aufgeräumt wird, bevor man sich setzt.
    if (DingOeffnung.kann(p)) return n == (_dingStand(d) == DingStand.offen ? Nebenbei.klimpern : Nebenbei.hinsetzen) ? n : null;
    return n;
  }

  /// Auf jedem Stuhl sitzt nur einer.
  @override
  bool besetzt(int x, int y) => stand.personen.keys.any((p) => switch (_ortVon(p)) { null => false, final o => o.dx.floor() == x && o.dy.floor() == y });

  // --- Eingabe -----------------------------------------------------------------

  @override
  void move(double x, double y, double facing) {
    if (_still || entsorgt || !x.isFinite || !y.isFinite || !facing.isFinite) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
    if (!sitztAuf(x.floor(), y.floor())) stand.stelle = (x, y);
    runde?.bewegt(x, y, facing, raumHier);
  }

  @override
  void send(Command command) {
    if (command case Signal(kind: 'ping', :final x?, :final y?)) return runde?.zeige(x, y);
    if (_still || entsorgt || schleichen != null || command is! Interact) return;
    if (command.target == _haende) return haendeOffen ? onHaende?.call() : null;
    if (stand.stellen.where((s) => s.id == command.target).firstOrNull case final s?) return onZiel(stelle: s);
    final person = _person(command.target);
    if (stand.personen.containsKey(person)) onZiel(person: person);
  }

  @override
  String? npcAktion(String npcId) => schleichen != null ? null : stand.gespraechMit(_person(npcId)) != null || stand.verhoerMit(_person(npcId)) != null ? oberflaeche.ermittlung_sprechen : null;

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => schleichen != null ? null : (hotspotId == _haende ? oberflaeche.haende_anpacken : oberflaeche.ziel_untersuchen);

  @override
  bool get eingabeGesperrt => _still;

  /// Untersucht man etwas, beugt man sich mit der Lupe darüber. Redet gerade jemand, lässt man sie sinken.
  @override
  SzenenPose? get figurenPose {
    if (!_still || _spricht != null || _redner != null || detektivGeht) return null;
    final ziel = switch (_nah) { null => null, final s => _mitteVon(s) };
    return ziel != null && (ziel - wo).distance < 2.6 ? SzenenPose.suchen : null;
  }

  // --- Was man gefunden hat ------------------------------------------------------

  SzenenAusgang? _fund;

  @override
  SzenenAusgang? get ausgang => _fund;

  /// Zurück auf der Karte steigt auf, was man gerade gefunden hat, und fliegt ins Notizbuch. Der Detektiv freut sich.
  void feiere(List<Fakt> neu, Offset ort) {
    final bilder = [
      for (final f in neu)
        if (f.art == FaktArt.ding || f.art == FaktArt.schrift) (fundbild(f.id, akte: f.akte) ?? (f.art == FaktArt.schrift ? 'zettel' : null), f.id.length),
    ];
    final fotos = [
      for (final (bild, samen) in bilder)
        if (bild != null) _foto(bild, samen),
    ];
    if (entsorgt || neu.isEmpty || fotos.isEmpty && neu.every((f) => f.art != FaktArt.aussage)) return;
    _fund = (nummer: (_fund?.nummer ?? 0) + 1, ort: ort, person: fotos.isEmpty, gelungen: true, fotos: fotos);
    zeigeWelt();
  }

  // --- Was von den Handgriffen bleibt ----------------------------------------------

  void _besiedle() => besiedle(_welt, samen: fnv32(stand.kapitel.id), meiden: [for (final o in stand.personen.values) ?_personPlatz(o)]);

  int _mengenStand = 0;
  List<Mensch> _menge = const [];

  @override
  List<Mensch> get menge {
    final alle = mengen[stand.kapitel.id];
    if (alle == null) return const [];
    final da = [for (final m in alle) if (gilt(m.wenn, stand.weiss)) m], leute = [for (final o in stand.personen.values) ?_personPlatz(o)];
    final neu = Object.hashAll([...da, ...leute]);
    if (neu != _mengenStand) {
      _mengenStand = neu;
      _menge = [
        for (final m in da)
          for (final x in m.leute)
            if (!leute.any((p) => (p.$1 - x.x).abs() < 0.6 && (p.$2 - x.y).abs() < 0.6)) x,
      ];
    }
    return _menge;
  }

  @override
  List<Kleines> get kleines => [
        ...super.kleines,
        for (final b in bleibendes[stand.kapitel.id] ?? const <Bleibt>[])
          if (b.nach.isEmpty || gilt([b.nach], stand.weiss))
            if (_ortZu(b) case final o?)
              for (var i = 0; i < b.zahl; i++) _aufstellen(b, o, i),
        for (final (was, x, y) in _umbau?.treibt ?? const <(String, double, double)>[]) Kleines('umbau/$was', was, x, y, z: Becken.spiegel),
      ];

  Offset? _ortZu(Bleibt b) {
    if (b.wo case (final x, final y)) return Offset(x, y);
    final s = stand.kapitel.stellen.where((s) => s.id == b.stelle).firstOrNull;
    return s == null ? null : _mitteVon(s);
  }

  Kleines _aufstellen(Bleibt b, Offset o, int i) {
    final (dx, dy) = b.versatz(i);
    // Eine lange Reihe reicht über mehrere Möbel.
    final hier = ((o.dx + dx).floor(), (o.dy + dy).floor()), kachel = _moebelAuf.containsKey(hier) ? hier : (o.dx.floor(), o.dy.floor());
    final moebel = _moebelAuf[kachel];
    return Kleines(
      '${b.nach}/${b.was}/$i', Kleintiere.arten.contains(b.was) ? b.was : 'ding:${b.was}', o.dx + dx, o.dy + dy,
      z: b.z ?? (moebel == null ? 0 : PropPainter.topZ(moebel)),
      blick: b.dreh + (b.liegt ? (i * 37 % 5 - 2) * 0.09 : 0),
      tut: b.liegt ? 'liegt' : 'steht',
      farbe: switch (b.farbe) { null => null, final f => farbeAus(f) },
      gross: b.gross,
      stuetze: moebel == null ? null : kachel,
    );
  }

  late final Map<(int, int), PropDef> _moebelAuf = {
    for (final m in laufkarte.props) (m.x, m.y): m,
  };

  /// Einmal aufgezeichnet, dann nur noch abgespielt.
  static void Function(Canvas, Rect) _foto(String bild, int samen) {
    Picture? fertig;
    return (c, feld) {
      if (fertig == null) {
        final auf = PictureRecorder();
        Fundfoto.male(Canvas(auf), feld, bild, samen);
        fertig = auf.endRecording();
      }
      c.drawPicture(fertig!);
    };
  }

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => switch (_spricht) {
        null => switch (_nah) { null => null, final s => _mitteVon(s) },
        final p => switch (stand.personen[p]) {
            null => null,
            final o => switch (_personPlatz(o)) { (final x, final y) => Offset(x, y), null => null },
          },
      };

  /// Die anderen laufen zwischen zwei Meldungen flüssig weiter. Sie melden sich
  /// nur alle paar hundert Millisekunden, damit das Relais wenig zu tun hat.
  @override
  void szenenSchritt(double sekunden) {
    if (entsorgt) return;
    _gehtHerein(sekunden);
    tiereSchritt(sekunden);
    var bewegt = !_unterwegs.leer;
    if (_spricht case final p?) _unterwegs.zuEnde(p);
    if (_unterwegs.schritt(sekunden)) zeigeWelt();
    if (runde == null) return _melde(bewegt, sekunden);
    for (final m in runde!.anwesend) {
      final wo = m.kapitel == null || m.kapitel == stand.kapitel.id ? m.wo : null;
      if (wo == null) {
        bewegt |= _gaenge.remove(m.id) != null;
        continue;
      }
      final g = _gaenge[m.id];
      if (g == null) {
        _gaenge[m.id] = _Gang(wo.$1, wo.$2, wo.$3);
        bewegt = true;
        continue;
      }
      final weit = dist(g.x, g.y, wo.$1, wo.$2), ging = g.geht;
      g.geht = weit > 0.03;
      if (weit > 7) {
        g
          ..x = wo.$1
          ..y = wo.$2;
      } else if (g.geht) {
        final schritt = math.min(1, sekunden * math.max(3.2, weit / 0.6) / weit);
        g
          ..x += (wo.$1 - g.x) * schritt
          ..y += (wo.$2 - g.y) * schritt
          ..blick = math.atan2(wo.$2 - g.y, wo.$1 - g.x);
      } else {
        g.blick = wo.$3;
      }
      bewegt |= g.geht || ging;
    }
    _melde(bewegt, sekunden);
  }

  void _melde(bool bewegt, double sekunden) {
    _seitBild += sekunden;
    if (bewegt && _seitBild >= 0.08) {
      _seitBild = 0;
      zeigeWelt();
    }
  }

  final Map<String, _Gang> _gaenge = {};
  double _seitBild = 0;

  @override
  List<DetectiveView> get mitDetektive => [
        for (final m in runde?.anwesend ?? const <Mitspieler>[])
          if (_gaenge[m.id] case final g?)
            DetectiveView(
              id: m.id, name: m.name, cls: 'forensic', coat: m.farbe, hat: m.look.hat, bot: false, connected: true,
              x: g.x, y: g.y, facing: g.blick, life: LifeState.alive, hp: 3, maxHp: 3, nerves: 100, hidden: false,
              moving: g.geht,
              channel: switch (m.tut) {
                final t? when t.startsWith('verhoer:') || t.startsWith('gespraech:') => const ChannelView(kind: 'talk', target: '', progress: 1),
                final t? when t.startsWith('raetsel:') || t == 'liest' => const ChannelView(kind: 'search', target: '', progress: 1),
                _ => null,
              },
              effects: const [], downedLeftMs: 0,
            ),
      ];

  @override
  LookDef? aussehenVon(String detektiv) => runde?.wer(detektiv)?.look;

  @override
  LookDef? get detektivAussehen => runde?.ichLook ?? super.detektivAussehen;

  @override
  int get detektivFarbe => runde?.farbe ?? 0;

  @override
  bool get darfZeigen => runde != null;

  static const _zurufBild = {Zuruf.schau: 'danger', Zuruf.komm: 'come_here', Zuruf.gefunden: 'found_clue', Zuruf.luegt: 'suspect', Zuruf.warte: 'stay_together', Zuruf.gut: 'thanks'};

  @override
  List<SignalView> get zeichen {
    final r = runde;
    if (r == null) return const [];
    final jetzt = DateTime.now();
    int alter(DateTime t) => jetzt.difference(t).inMilliseconds;
    return [
      for (final z in r.gezeigt)
        if (alter(z.seit) < Tuning.signalLifetimeMs) SignalView(by: z.von == r.ich ? 'me' : z.von, kind: 'ping', value: 'look', x: z.x, y: z.y, ageMs: alter(z.seit)),
      for (final m in r.anwesend)
        if (m.zuruf case final z? when alter(m.zurufSeit) < Tuning.signalLifetimeMs) SignalView(by: m.id, kind: 'quick', value: _zurufBild[z]!, ageMs: alter(m.zurufSeit)),
      if (r.eigenerZuruf case final z? when alter(r.eigenerZurufSeit) < Tuning.signalLifetimeMs) SignalView(by: 'me', kind: 'quick', value: _zurufBild[z]!, ageMs: alter(r.eigenerZurufSeit)),
    ];
  }

  /// Stellt sich neben jemanden aus der Runde.
  void geheZu(Mitspieler m) {
    if (m.wo case (final x, final y, _)?) versetze(_neben(x, y));
  }

  Platz _neben(double x, double y) {
    for (final (dx, dy) in const [(0.9, 0.0), (0.0, 0.9), (-0.9, 0.0), (0.0, -0.9), (0.7, 0.7)]) {
      if (raster.canStand(x + dx, y + dy, Tuning.playerRadius)) return Platz.kachel(x + dx, y + dy);
    }
    return Platz.kachel(x, y);
  }

  @override
  Future<void> dispose() async {
    if (entsorgt) return;
    _timer.cancel();
    stand.removeListener(_neu);
    await super.dispose();
  }
}

/// Wo jemand aus der Runde gerade gezeichnet wird.
class _Gang {
  _Gang(this.x, this.y, this.blick);
  double x, y, blick;
  bool geht = false;
}

/// Kein Abend: keine Runde, keine Entscheidung, kein Zug.
class _KeinAbend implements KartenQuelle {
  const _KeinAbend();

  @override
  PartyPhase get phase => PartyPhase.intro;

  @override
  int get runde => 1;

  @override
  Entscheidung? get laufendeEntscheidung => null;

  @override
  Map<String, String> get gewaehlt => const {};

  @override
  RundenZug? get zug => null;

  @override
  List<AbstecherOrt> get abstecherOffen => const [];
}
