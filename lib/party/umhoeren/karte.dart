import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../../game/scene/figur_rig.dart' show Taetigkeit, fnv32;
import '../../game/szenen_erweiterung.dart';
import '../../klang/quellen.dart';
import '../../l10n/sprache.dart';
import '../sitzung.dart';
import 'haus_karte.dart';
import 'plan.dart';

/// Die Gespräche einer Runde zum Hingehen: Wer allein ermittelt, läuft durchs Haus und hört zu, wo Leute
/// zusammenstehen. Ist ein Gespräch gehört, gehen die beiden auseinander und zum Nächsten.
///
/// Die Karte ändert nichts am Fall. Was gehört ist, weiß die Sitzung; hier stehen nur die Leute.
class UmhoerKarte extends HausKarte implements SzenenSpurensuche {
  UmhoerKarte(super.sitzung, {required this.onHoeren, super.klasse}) {
    for (final f in daten.karte.figuren) {
      final npc = daten.npcKennung[f.id];
      if (npc != null && !ruhende.containsKey(npc)) _gaeste[f.id] = _Gast(npc, f.x, f.y);
    }
    ordne(sofort: true);
    beginne();
    Klangquellen.instanz.lebendes = _gemurmel;
  }

  /// Der Detektiv stellt sich dazu.
  final void Function(Getuschel g) onHoeren;

  /// Alle, die herumgehen können, nach ihrer Kennung im Fall.
  final Map<String, _Gast> _gaeste = {};
  List<Getuschel> _gerade = const [];

  /// Wer gerade beisammensteht.
  List<Getuschel> get gerade => _gerade;

  /// Kommt man auf dieser Karte an alles heran, was gehört sein will?
  static bool passt(PartySitzung s) {
    final da = {for (final f in s.daten.karte.figuren) if (s.daten.npcKennung[f.id] != null) f.id};
    return s.soloPflicht.isNotEmpty && s.soloPflicht.every((g) => da.contains(g.rolle));
  }

  /// Das Gespräch, bei dem der Detektiv gerade zuhört. Solange läuft er nicht herum.
  Getuschel? get offen => _offen;
  Getuschel? _offen;
  set offen(Getuschel? g) {
    if (g != null) stehAuf();
    if (g == null && _offen != null) lasseLiegen();
    _offen = g;
    zeigeWelt();
  }

  // --- Leute ---------------------------------------------------------------------------

  /// Stellt alle dorthin, wo sie jetzt reden. Wer umziehen muss, geht zu Fuß; [sofort] steht gleich da.
  void ordne({bool sofort = false}) {
    if (entsorgt) return;
    final gehoert = {for (final n in sitzung.soloNotizen) n.id}, vorher = {for (final g in _gerade) g.id};
    _gerade = werGeradeRedet(pflicht: sitzung.soloPflicht, amRande: sitzung.soloAmRande, gehoert: gehoert, imHaus: {..._gaeste.keys}, bisher: vorher);
    final frei = {..._gaeste.keys}, ziele = <String, Offset>{};
    // Wer schon beisammensteht, bleibt stehen.
    for (final g in _gerade.where((g) => vorher.contains(g.id))) {
      for (final id in [g.wer, ?g.partner]) {
        ziele[id] = _gaeste[id]!.ziel;
        frei.remove(id);
      }
    }
    final neu = [for (final g in _gerade) if (!vorher.contains(g.id)) g];
    for (final g in neu) {
      frei.removeAll([g.wer, ?g.partner]);
    }
    // Wer niemanden hat, geht an seinen Platz.
    for (final id in frei) {
      ziele[id] = _gaeste[id]!.heim;
    }
    for (final g in neu) {
      final wer = _gaeste[g.wer]!, partner = g.partner;
      if (partner == null) {
        ziele[g.wer] = wer.heim;
        continue;
      }
      // Mal kommt der eine, mal der andere.
      final (gast, wirt) = fnv32(g.id).isEven ? (g.wer, partner) : (partner, g.wer);
      for (final (kommt, bleibt) in [(gast, wirt), (wirt, gast)]) {
        final platz = _neben(_gaeste[bleibt]!.heim, ziele.values);
        if (platz == null) continue;
        ziele[bleibt] = _gaeste[bleibt]!.heim;
        ziele[kommt] = platz;
        break;
      }
      // Kein Platz zu zweit: Jeder bleibt, wo er ist, und sie rufen sich zu.
      for (final id in [g.wer, partner]) {
        ziele[id] ??= _gaeste[id]!.heim;
      }
    }
    for (final e in ziele.entries) {
      _schicke(_gaeste[e.key]!, e.value, sofort: sofort || bewegungReduziert);
    }
    zeigeWelt();
  }

  /// So stehen zwei am liebsten: Auf dem Bild nebeneinander, dann sieht man beide Gesichter.
  static const _daneben = [Offset(0.78, -0.78), Offset(-0.78, 0.78), Offset(1.05, 0), Offset(0, 1.05), Offset(-1.05, 0), Offset(0, -1.05), Offset(1.3, -0.5), Offset(-0.5, 1.3), Offset(1.1, 1.1)];

  Offset? _neben(Offset bei, Iterable<Offset> besetzt) {
    final raum = raster.roomAtPos(bei.dx, bei.dy)?.id;
    for (final d in _daneben) {
      final p = bei + d;
      if (raster.roomAtPos(p.dx, p.dy)?.id == raum && raster.canStand(p.dx, p.dy, Tuning.playerRadius) && besetzt.every((o) => (o - p).distance > 0.7) && _gaeste.values.every((g) => (g.heim - p).distance > 0.6)) return p;
    }
    return null;
  }

  void _schicke(_Gast g, Offset ziel, {required bool sofort}) {
    if ((g.ziel - ziel).distance < 0.01 && !sofort) return;
    g.ziel = ziel;
    if (!sofort) {
      final von = raster.nearestWalkable(g.ort.dx.floor(), g.ort.dy.floor()), nach = raster.nearestWalkable(ziel.dx.floor(), ziel.dy.floor());
      final kacheln = von == null || nach == null ? null : raster.findPath(von, nach);
      if (kacheln != null) {
        g.weg = [for (final p in kacheln.skip(1)) Offset(p.x + 0.5, p.y + 0.5)];
        if (g.weg.isNotEmpty && nach!.x == ziel.dx.floor() && nach.y == ziel.dy.floor()) g.weg.removeLast();
        g.weg.add(ziel);
        return;
      }
    }
    g
      ..ort = ziel
      ..weg = const [];
  }

  /// Kacheln je Sekunde: gemütlicher als der Detektiv, aber niemand trödelt.
  static const _tempo = 2.2;

  @override
  void szenenSchritt(double sekunden) {
    super.szenenSchritt(sekunden);
    if (entsorgt) return;
    final dt = math.min(sekunden, 0.1);
    for (final g in _gaeste.values) {
      var rest = _tempo * dt;
      while (rest > 0 && g.weg.isNotEmpty) {
        final hin = g.weg.first - g.ort, d = hin.distance;
        if (d <= rest) {
          g.ort = g.weg.first;
          g.weg = g.weg.sublist(1);
          rest -= d;
        } else {
          g.ort += hin * (rest / d);
          rest = 0;
        }
      }
    }
  }

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [
      for (final MapEntry(key: npc, value: r) in ruhende.entries) NpcView(id: npc, x: r.x, y: r.y, alive: false),
      for (final e in _gaeste.entries) NpcView(id: e.value.npc, x: e.value.ort.dx, y: e.value.ort.dy, alive: true, talkingTo: sprichtMit(e.key) ? 'me' : null),
    ],
    gehend: {for (final g in _gaeste.values) if (g.weg.isNotEmpty) g.npc},
  );

  Getuschel? _bei(String npc) {
    final id = kennung(npc);
    return _gerade.where((g) => g.mit(id)).firstOrNull;
  }

  bool _angekommen(Getuschel g) => _gaeste[g.wer]!.weg.isEmpty && (g.partner == null || _gaeste[g.partner]!.weg.isEmpty);

  Offset _mitte(Getuschel g) {
    final a = _gaeste[g.wer]!.ort, b = _gaeste[g.partner]?.ort;
    return b == null || (a - b).distance > 3 ? a : Offset.lerp(a, b, 0.5)!;
  }

  @override
  bool sprichtMit(String figur) => _offen != null && _offen!.wer == figur;

  // --- SzenenWahl: Gold heißt, es geht um die Nacht --------------------------------------

  @override
  Map<String, ZielArt> get wahl => eingabeGesperrt ? const {} : {for (final g in _gerade) _gaeste[g.wer]!.npc: ZielArt.person};

  @override
  WahlZiele get wahlZiele {
    final gold = {for (final g in _gerade) if (g.pflicht) _gaeste[g.wer]!.npc};
    return (gold: gold, genannt: gold.isNotEmpty);
  }

  @override
  Offset? get kameraBlick => _offen == null ? null : _mitte(_offen!);

  // --- SzenenSpiel: Der eine redet, der andere hört zu -------------------------------------

  @override
  double? blickVon(String npcId) {
    final g = _bei(npcId), id = kennung(npcId);
    if (g == null && sagtEtwas(id)) return (standort - _gaeste[id]!.ort).direction;
    if (g == null || !_angekommen(g) || g.partner == null) return null;
    final a = _gaeste[id]!.ort, b = _gaeste[id == g.wer ? g.partner : g.wer]!.ort;
    return (b - a).distance > 3 ? null : (b - a).direction;
  }

  @override
  String? spieltGerade(String npcId) {
    final g = _bei(npcId);
    if (g == null && sagtEtwas(kennung(npcId)) && !bewegungReduziert) return Taetigkeit.reden.name;
    if (g == null || !_angekommen(g) || g.partner == null || bewegungReduziert) return null;
    // Zwischendurch antwortet auch der andere.
    final antwort = (zeit + fnv32(g.id) % 7) % 7 > 5.2, wer = kennung(npcId) == g.wer;
    return (wer != antwort ? Taetigkeit.reden : Taetigkeit.zuhoeren).name;
  }

  // --- SzenenGetuschel: Fetzen im Vorbeigehen --------------------------------------------

  /// So nah muss man sein, um etwas aufzuschnappen.
  static const _hoerweite = 4.2;
  final Map<String, List<String>> _fetzen = {};

  @override
  String? getuschelVon(String npcId) {
    if (eingabeGesperrt) return null;
    if (super.getuschelVon(npcId) case final satz?) return satz;
    // Stehen mehrere in der Nähe, versteht man nur die Nächsten.
    double weit(Getuschel g) => (_mitte(g) - standort).distance;
    Getuschel? g;
    for (final x in _gerade) {
      if (_angekommen(x) && weit(x) <= _hoerweite && (g == null || weit(x) < weit(g))) g = x;
    }
    if (g == null || kennung(npcId) != g.wer) return null;
    final teile = _fetzen[g.id] ??= fetzen(g.gespraech.text), t = zeit + fnv32(g.id) % 5;
    if (teile.isEmpty || t % 3 > 2.4) return null;
    return teile[(t ~/ 3) % teile.length];
  }

  /// Leises Gemurmel dort, wo zwei zusammenstehen: Man kann ihm nachgehen. Wem man zuhört, der spricht selbst.
  Iterable<(String, double, double)> _gemurmel() sync* {
    if (eingabeGesperrt) return;
    for (final g in _gerade) {
      if (g.partner == null || !_angekommen(g)) continue;
      final ort = _mitte(g), frauen = [g.wer, g.partner!].where((id) => daten.kanon.figur(id)?['geschlecht'] == 'w').length;
      yield (const ['quelle_gemurmel_maenner', 'quelle_gemurmel_paar', 'quelle_gemurmel_frauen'][frauen], ort.dx, ort.dy);
    }
  }

  // --- Eingabe ---------------------------------------------------------------------------

  @override
  bool get eingabeGesperrt => _offen != null || super.eingabeGesperrt;

  @override
  bool besetzt(int x, int y) => _gaeste.values.any((g) => g.ort.dx.floor() == x && g.ort.dy.floor() == y);

  /// Reden zwei ein paar Schritte weiter über die Nacht, geht das vor.
  @override
  bool get jemandWichtigesNebenan => _gerade.any((g) => g.pflicht && _angekommen(g) && (_mitte(g) - standort).distance < 2.8);

  /// Wer gerade mit niemandem redet, antwortet auf ein Hallo.
  bool _stehtHerum(String figur) => _gaeste[figur] != null && _gaeste[figur]!.weg.isEmpty && !sagtEtwas(figur) && satzVonGast(figur) != null;

  @override
  String? npcAktion(String npcId) {
    if (eingabeGesperrt) return null;
    if (_bei(npcId) case final g?) return g.partner == null ? oberflaeche.gespraech_ansprechen : oberflaeche.umhoeren_zuhoeren;
    return _stehtHerum(kennung(npcId)) && !eben && !jemandWichtigesNebenan ? oberflaeche.begruessen_hallo : null;
  }

  @override
  void send(Command command) {
    if (eingabeGesperrt || command is! Interact) return;
    final g = _bei(command.target);
    if (g == null) {
      final id = kennung(command.target);
      if (_stehtHerum(id)) gruesst(id);
      return;
    }
    final hin = _mitte(g) - standort;
    if (hin.distance > 0.1) detektivBlick = hin.direction;
    onHoeren(g);
  }

  @override
  Future<void> dispose() async {
    if (entsorgt) return;
    if (Klangquellen.instanz.lebendes == _gemurmel) Klangquellen.instanz.lebendes = null;
    await super.dispose();
  }
}

/// Jemand aus dem Haus: wo er steht, wohin er will und wo er hingehört.
class _Gast {
  _Gast(this.npc, double x, double y) : heim = Offset(x, y), ort = Offset(x, y), ziel = Offset(x, y);

  final String npc;
  final Offset heim;
  Offset ort, ziel;
  List<Offset> weg = const [];
}
