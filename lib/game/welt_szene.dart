import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../party/daten.dart';
import '../party/karten_quelle.dart';
import '../session/game_session.dart';
import 'detektiv_look.dart';
import 'scene/ding_oeffnung.dart';
import 'schleichen.dart';
import 'szenen_erweiterung.dart';

/// Gemeinsame Grundlage der Szenen auf der Karte einer Partyakte (M1.5).
///
/// Sie speist den Renderer: den Detektiv und alle Personen an ihren
/// Ermittlungsorten, die Hotspots und Kameraziele der laufenden Entscheidung,
/// das Licht der Ermittlung, die Sicht nach Räumen, den Glanz offener
/// Abstecher und die Wirkung der Detektivklasse ([klasse]). Phase, Runde,
/// Wahl und Zug liest sie nur aus der
/// [KartenQuelle]. Geführte Wege, Vorschläge, Gespräche und die Rückblende
/// gehören den Unterklassen (am Tisch: `PartyKartenSession`).
abstract class WeltSzene implements GameSession, SzenenErweiterung, SzenenMitspieler, SzenenGlanz, SzenenKamera, SzenenKlasse, SzenenWahl, SzenenWegzeichen, SzenenDinge, SzenenSchleichen, SzenenFundort {
  WeltSzene(this.daten, this.quelle, {this.klasse}) {
    final kanon = daten.kanon;
    final d = kanon.figur((kanon.figurenJson['detektiv'] as Map)['id'] as String)!;
    final ort = kanon.graph.orte[d['ermittlungsOrt'] as String]!;
    detektivX = ort.x;
    detektivY = ort.y;
    _offeneTueren = {
      for (final t in kanon.graph.tueren.values)
        if (t.zustand == 'offen') ...[(t.von, t.nach), (t.nach, t.von)],
    };
  }

  final PartyDaten daten;

  /// Woher die Karte Phase, Runde, Wahl, Zug und Abstecher kennt.
  final KartenQuelle quelle;

  /// Wirkung der Detektivklasse dieses Geräts (A-055); `null` ohne Klasse
  /// oder in Akten ohne die Fähigkeit `klassen`: dann bleibt alles wie bisher.
  final SzenenKlasse? klasse;

  /// Detektivin (`w`) oder Detektiv (`m`) an diesem Abend; `null` ohne Abend.
  String? get detektivGeschlecht => null;

  late final LookDef _aussehen =
      detektivLook(daten.kanon.figur((daten.kanon.figurenJson['detektiv'] as Map)['id'] as String)!, detektivGeschlecht);
  late final Set<(String, String)> _offeneTueren;
  final _world = ValueNotifier<WorldSnapshot?>(null);
  final _case = ValueNotifier<CaseView?>(null);
  final _events = StreamController<GameEvent>.broadcast();
  final _connected = ValueNotifier<bool>(true);
  double? _korrekturX, _korrekturY;
  int _t = 0;
  int _version = 0;
  String? _letzterRaum;
  bool _entsorgt = false;

  /// Punkte, die im Bild bleiben sollen; wird mit dem Zustand der Karte neu gesetzt.
  List<Offset> _kameraZiele = const [];

  /// Raster der Karte: Kollision der Wege und freie Plätze zum Beiseiterücken.
  late final TileGrid raster = TileGrid(laufkarte);

  /// Die Karte, nach der man läuft; Vorgabe: die des Schauplatzes.
  @protected
  MapDef get laufkarte => daten.szenario.map;

  /// Pose des eigenen Detektivs in Kachelkoordinaten.
  @protected
  double detektivX = 0, detektivY = 0, detektivBlick = 0.8;

  /// Schon entsorgt? Dann zeigt die Szene nichts mehr.
  bool get entsorgt => _entsorgt;

  /// Bewegung reduziert (Bedienungshilfe): kein Flackern, keine Ruhe-Animation.
  bool bewegungReduziert = false;

  /// Zeigt die Karte gerade die Ermittlung? Sonst (Rückblende) gibt es keine
  /// Hotspots, keinen Glanz, keine Sicht nach Räumen und keine kleinen Effekte.
  @protected
  bool get zeigtErmittlung => true;

  /// Ziel des laufenden Wegs (für die Kamera), sonst `null`.
  @protected
  Offset? get laufZiel => null;

  /// Name des Detektivs am Tisch (Namensschild).
  @protected
  String get detektivName;

  /// Läuft der Detektiv gerade?
  @protected
  bool get detektivGeht => false;

  /// Handlung des Detektivs am Ziel (Suchen, Befragen), sonst `null`.
  @protected
  ChannelView? get detektivKanal => null;

  /// Spricht der Detektiv gerade mit der Kanon-Figur [figur]?
  @protected
  bool sprichtMit(String figur) => false;

  /// Wird vor jedem neuen Fall-Stand aufgerufen (etwa um einen Lauf zu planen).
  @protected
  void vorDemZeigen() {}

  // Haken für Szenen mit Ebenen (Langer Abend M7b, `AbendKarte`). Die
  // Vorgaben lassen die Karte am Tisch, wie sie war.

  /// Szenario, das der Fall-Stand nennt; Vorgabe: der Keller der Akte.
  @protected
  String get fallSzenarioId => daten.szenario.id;

  /// Zeigt die Szene den Keller mit der laufenden Entscheidung (Hotspots,
  /// Kameraziele)? Auf einer anderen Ebene nicht.
  @protected
  bool get mitKellerFall => true;

  /// Weitere offene Hotspots (etwa Portale), Kennung → Zustand.
  @protected
  Map<String, String> get zusatzHotspots => const {};

  /// Steckt der Detektiv in einem Versteck? Dann bleibt er dort, bis er wieder
  /// herauskommt (Hotspot der Art `hide`).
  @protected
  bool get detektivVersteckt => false;

  /// So oft darf man noch auf eine Stelle der Karte zeigen (langes Drücken);
  /// die Szene bekommt sie als [Signal]. Vorgabe: einmal, wenn [darfZeigen].
  @protected
  int get zeigenUebrig => darfZeigen ? 1 : 0;

  /// Offene Türkacheln für den Renderer (`[x, y]`); Vorgabe: keine.
  @protected
  List<List<int>> get offeneTuerKacheln => const [];

  // Haken für gemeinsames Ermitteln: weitere Detektive auf derselben Karte.

  /// Detektive der anderen Geräte; Vorgabe: keine.
  @protected
  List<DetectiveView> get mitDetektive => const [];

  /// Zurufe und gezeigte Stellen.
  @protected
  List<SignalView> get zeichen => const [];

  /// Farbe des eigenen Namensschilds und der eigenen Zeichen (Nummer in `detectiveCoats`).
  @protected
  int get detektivFarbe => 0;

  /// Darf man mit langem Druck eine Stelle zeigen?
  @protected
  bool get darfZeigen => false;

  @override
  LookDef? aussehenVon(String detektiv) => null;

  /// Kartenzustand der Ermittlung aus der Quelle (Phase, Runde, Wahl).
  KartenZustand get kartenZustand => daten.karte.zustandBei(quelle.phase, quelle.runde, quelle.gewaehlt);

  // ---------------------------------------------------------------------------
  // Fall und Welt an den Renderer

  /// Neuer Fall-Stand: Hotspots und Kameraziele der laufenden Entscheidung,
  /// danach ein neues Bild der Welt.
  void zeigeFall() {
    if (_entsorgt) return;
    vorDemZeigen();
    final hotspots = <String, String>{};
    final ziele = <Offset>[];
    final wahl = <String, ZielArt>{};
    _merkeAusgang();
    _durchsucht = const {};
    if (zeigtErmittlung && mitKellerFall) {
      final z = kartenZustand;
      _durchsucht = {for (final h in z.erledigt) ?_dingBei(h)};
      for (final h in z.erledigt) {
        hotspots[h] = HotspotState.searched;
      }
      if (quelle.laufendeEntscheidung != null) {
        for (final h in z.offen.keys) { hotspots[h] = HotspotState.open; }
        if (quelle.zug == null) {
          wahl.addAll(z.offen);
          for (final a in z.ansprechbar.entries) {
            if (daten.npcKennung[a.key] case final id?) wahl[id] = a.value;
          }
          // Die Ziele der laufenden Entscheidung bleiben im Bild.
          for (final h in z.offen.keys) {
            if (daten.szenario.hotspotById[h] case final d?) ziele.add(Offset(d.x + 0.5, d.y + 0.5));
          }
          for (final id in z.ansprechbar.keys) {
            for (final f in daten.karte.figuren) {
              if (f.id == id) ziele.add(Offset(f.x, f.y));
            }
          }
        }
      }
      final lauf = laufZiel;
      if (quelle.zug?.phase == RundenZugPhase.aktion && lauf != null) ziele.add(lauf);
      final ziel = daten.karte.ziele[quelle.zug?.option];
      if (ziel != null && ziel.person == null && quelle.zug?.phase != RundenZugPhase.fund) {
        hotspots[ziel.hotspot] = HotspotState.open;
      }
    }
    hotspots.addAll(zusatzHotspots);
    _kameraZiele = ziele;
    _wahl = wahl;
    _case.value = CaseView(
      version: ++_version,
      roomCode: 'PARTY',
      hostId: 'me',
      scenarioId: fallSzenarioId,
      mode: 'story',
      seed: 0,
      bots: 0,
      lobby: const [],
      phase: Phase.investigation,
      chapter: quelle.runde.clamp(1, 3),
      notebook: const [],
      board: const [],
      deductions: const [],
      contradictions: 0,
      hotspots: hotspots,
      openDoors: offeneTuerKacheln,
      items: const [],
      inventory: const [],
      leadOptions: const [],
      leadVotes: const {},
      chosenLeads: const [],
      accusations: const {},
      heard: const {},
      deadNpcs: const [],
      abilityCooldownMs: 0,
      abilityCharges: 0,
      pingsLeft: zeigenUebrig,
      ending: null,
    );
    zeigeWelt();
  }

  // ---------------------------------------------------------------------------
  // SzenenWahl: was zur Wahl steht und wie die letzte Handlung ausging

  Map<String, ZielArt> _wahl = const {};
  RundenZug? _letzterZug;
  SzenenAusgang? _ausgang;

  @override
  Map<String, ZielArt> get wahl => _wahl;

  @override
  WahlZiele? get wahlZiele => null;

  @override
  String? get vorgemerkt => kennungVon(vorgemerkteOption);

  /// Vorgeschlagene, noch nicht bestätigte Option der laufenden Entscheidung.
  @protected
  String? get vorgemerkteOption => null;

  /// Kennung im Renderer (Figur oder Hotspot) zum Ziel der Option [option].
  String? kennungVon(String? option) {
    final ziel = daten.karte.ziele[option];
    if (ziel == null) return null;
    return ziel.person == null ? ziel.hotspot : daten.npcKennung[ziel.person];
  }

  @override
  SzenenAusgang? get ausgang => _ausgang;

  /// Ein Fund zählt, wenn seine Karte gelesen ist; Pech, wenn der Tisch
  /// weitermacht. Vorher liegt die Karte vor der Szene.
  void _merkeAusgang() {
    final alt = _letzterZug, neu = quelle.zug;
    _letzterZug = neu;
    if (alt == null || !zeigtErmittlung || !mitKellerFall) return;
    final gelungen = alt.phase == RundenZugPhase.fund && alt.aktion != neu?.aktion;
    final pech = alt.phase == RundenZugPhase.tischruf && neu?.phase == RundenZugPhase.aktion;
    if (!gelungen && !pech) return;
    final ziel = daten.karte.ziele[alt.option];
    Offset? ort;
    if (ziel?.person case final person?) {
      for (final f in daten.karte.figuren) {
        if (f.id == person) ort = Offset(f.x, f.y);
      }
    } else if (ziel != null) {
      ort = Offset(ziel.x! + 0.5, ziel.y! + 0.5);
    } else if (alt.istAbstecher) {
      ort = laufZiel;
    }
    if (ort == null) return;
    _ausgang = (nummer: (_ausgang?.nummer ?? 0) + 1, ort: ort, person: ziel?.person != null, gelungen: gelungen, fotos: const []);
  }

  /// Das Opfer, wenn es den Schlag nicht überlebt hat.
  @override
  Map<String, Ruhestatt> get ruhende => {if ((_opfer, daten.fundorte.firstOrNull) case (final id?, final r?)) id: r};

  late final String? _opfer = daten.npcKennung[(daten.kanon.figurenJson['opfer'] as Map?)?['id']];

  /// Wo jemand ruht, der bei ([x], [y]) nicht mehr aufsteht: das Opfer am nächsten
  /// Fundort, jeder andere dort am Boden.
  @protected
  Ruhestatt ruhestattBei(String npcId, double x, double y) =>
      (npcId == _opfer ? daten.fundorte.where((r) => (Offset(r.x, r.y) - Offset(x, y)).distance < 2.2).firstOrNull : null) ?? Ruhestatt(x, y);

  /// Figuren der Szene und wer von ihnen gerade geht. Vorgabe: alle Personen
  /// an ihren Ermittlungsorten, niemand geht.
  @protected
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
        npcs: [
          for (final f in daten.karte.figuren)
            if (ruhende[daten.npcKennung[f.id]] case final r?)
              NpcView(id: daten.npcKennung[f.id]!, x: r.x, y: r.y, alive: false)
            else
              NpcView(id: daten.npcKennung[f.id]!, x: f.x, y: f.y, alive: true, talkingTo: sprichtMit(f.id) ? 'me' : null),
        ],
        gehend: const <String>{},
      );

  /// Neues Bild der Welt: Detektiv und Figuren (nebeneinander gerückt).
  void zeigeWelt() {
    if (_entsorgt) return;
    _t += 100;
    final figuren = figurenAnsicht();
    // Wer belauscht oder verfolgt wird, steht, wo der Gang ihn hinstellt.
    final heimlich = {for (final f in _schleichen?.figuren ?? const <SchleichFigur>[]) f.id: f};
    final npcs = _nebeneinander(
      heimlich.isEmpty
          ? figuren.npcs
          : [
              for (final n in figuren.npcs)
                if (heimlich[n.id] case final f?) NpcView(id: n.id, x: f.x, y: f.y, alive: n.alive) else n,
            ],
      gehend: {...figuren.gehend, ...heimlich.keys},
    );
    _world.value = WorldSnapshot(
      t: _t,
      phase: Phase.investigation,
      chapter: quelle.runde.clamp(1, 3),
      phaseRemainingMs: 0,
      phaseTotalMs: 0,
      detectives: [
        DetectiveView(
          id: 'me', name: detektivName, cls: 'forensic', coat: detektivFarbe, hat: 'fedora', bot: false, connected: true,
          x: detektivX, y: detektivY, facing: detektivBlick, life: LifeState.alive, hp: 3, maxHp: 3, nerves: 100, hidden: detektivVersteckt,
          moving: detektivGeht,
          channel: detektivKanal,
          effects: const [], downedLeftMs: 0,
        ),
        ...mitDetektive,
      ],
      npcs: npcs,
      shadow: null,
      signals: zeichen,
      ackSeq: 0,
      correctX: _korrekturX,
      correctY: _korrekturY,
    );
    _korrekturX = _korrekturY = null;
  }

  /// Detektiv an eine Stelle setzen (Entwickler-Skript, Kamera).
  void setzeDetektiv(double x, double y, {double facing = 0.8}) {
    if (quelle.zug != null || _entsorgt) return;
    stelleDetektiv(x, y, facing: facing);
  }

  /// Setzt den Detektiv sofort an ([x], [y]) und meldet dem Renderer die
  /// Korrektur (kein Weg dorthin), etwa nach einem Wechsel der Ebene.
  @protected
  void stelleDetektiv(double x, double y, {double facing = 0.8}) {
    if (_entsorgt) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
    _korrekturX = x;
    _korrekturY = y;
    zeigeWelt();
  }

  /// Figuren auf demselben Fleck rücken nebeneinander, damit keine eine andere
  /// verdeckt (in der Rückblende stehen manchmal zwei auf einem Platz). Eine
  /// hervorgehobene Figur bleibt stehen; die anderen weichen zur Seite, aber
  /// nur auf freien Boden. Wer gerade geht ([gehend]), bleibt auf seiner Linie,
  /// sonst springt er beim Vorbeigehen.
  List<NpcView> _nebeneinander(List<NpcView> npcs, {Set<String> gehend = const {}}) {
    const versatz = [(0.42, 0.0), (0.0, 0.42), (-0.42, 0.0), (0.0, -0.42), (0.3, 0.3), (-0.3, -0.3)];
    final gruppen = <(int, int), List<int>>{};
    for (var i = 0; i < npcs.length; i++) {
      (gruppen[((npcs[i].x * 4).round(), (npcs[i].y * 4).round())] ??= []).add(i);
    }
    final aus = [...npcs];
    for (final g in gruppen.values.where((g) => g.length > 1)) {
      g.sort((a, b) => (hervorhebung(npcs[b].id) ?? 0).compareTo(hervorhebung(npcs[a].id) ?? 0));
      final vergeben = <int>{};
      for (var k = 1; k < g.length; k++) {
        final n = npcs[g[k]];
        if (gehend.contains(n.id)) continue;
        // Der übliche Platz zuerst, dann der nächste freie, der noch frei ist.
        for (var v = 0; v < versatz.length; v++) {
          final i = (k - 1 + v) % versatz.length;
          final (dx, dy) = versatz[i];
          if (vergeben.contains(i) || !raster.canStand(n.x + dx, n.y + dy, Tuning.playerRadius)) continue;
          vergeben.add(i);
          aus[g[k]] = NpcView(id: n.id, x: n.x + dx, y: n.y + dy, alive: n.alive, talkingTo: n.talkingTo);
          break;
        }
      }
    }
    return aus;
  }

  // ---------------------------------------------------------------------------
  // SzenenDinge: Was durchsucht wurde, bleibt offen stehen

  final Map<String, (int, int)?> _dingAmOrt = {};
  Set<(int, int)> _durchsucht = const {};

  /// Kachel des Möbels, das man an einem Suchort öffnet: das am Ort selbst,
  /// sonst eins direkt daneben, am liebsten das, nach dem der Ort heißt.
  (int, int)? _dingBei(String hotspot) => _dingAmOrt.putIfAbsent(hotspot, () {
        final h = daten.szenario.hotspotById[hotspot];
        if (h == null) return null;
        PropDef? besser;
        var wert = 0;
        for (final p in daten.szenario.map.props) {
          final weit = (p.x - h.x).abs() + (p.y - h.y).abs();
          if (weit > 1 || !DingOeffnung.kann(p)) continue;
          final w = (weit == 0 ? 4 : 1) + (hotspot.contains(p.gestalt ?? '-') ? 2 : 0);
          if (w > wert) {
            wert = w;
            besser = p;
          }
        }
        return besser == null ? null : (besser.x, besser.y);
      });

  @override
  Map<(int, int), DingStand> get dinge {
    if (_entsorgt || !zeigtErmittlung || !mitKellerFall) return const {};
    final aus = {for (final d in _durchsucht) d: DingStand.offen};
    // Beim Suchen geht es auf, sobald der Detektiv davor steht.
    final ich = this;
    if (ich is GefuehrteSzene && (ich as GefuehrteSzene).figurenPose == SzenenPose.suchen) {
      final ziel = daten.karte.ziele[quelle.zug?.option];
      if (ziel != null && ziel.person == null) {
        if (_dingBei(ziel.hotspot) case final d?) aus[d] = DingStand.offen;
      }
    }
    return aus;
  }

  @override
  ({String name, String aktion})? dingAktion(int x, int y) => null;

  @override
  void benutzeDing(int x, int y) {}

  // ---------------------------------------------------------------------------
  // SzenenSchleichen: belauschen und folgen

  Schleichen? _schleichen;

  @override
  Schleichen? get schleichen => _schleichen;

  @override
  String? satzVon(String id) => null;

  /// Beginnt einen heimlichen Gang ([Belauschen], [Verfolgen] auf dem
  /// [raster] der Szene) oder nimmt ihn mit `null` weg. Alle Beteiligten müssen
  /// in [figurenAnsicht] stehen; danach gelten wieder deren Plätze.
  void schleiche(Schleichen? gang) {
    if (_entsorgt) return;
    _schleichen = gang;
    zeigeWelt();
  }

  // ---------------------------------------------------------------------------
  // GameSession

  @override
  String get playerId => 'me';

  @override
  String get roomCode => 'PARTY';

  @override
  bool get isOnline => false;

  @override
  ValueListenable<WorldSnapshot?> get world => _world;

  @override
  ValueListenable<CaseView?> get caseView => _case;

  @override
  Stream<GameEvent> get events => _events.stream;

  @override
  ValueListenable<bool> get connected => _connected;

  @override
  Map<String, ScenarioDef> get scenarios => {daten.szenario.id: daten.szenario};

  @override
  ScenarioDef? get scenario => daten.szenario;

  @override
  @mustCallSuper
  Future<void> dispose() async {
    if (_entsorgt) return;
    _entsorgt = true;
    _world.dispose();
    _case.dispose();
    _connected.dispose();
    await _events.close();
  }

  // ---------------------------------------------------------------------------
  // SzenenKamera: Ziele der Entscheidung und des Wegs bleiben im Bild

  @override
  List<Offset> get kameraZiele => _kameraZiele;

  @override
  Offset? get kameraBlick => null;

  // ---------------------------------------------------------------------------
  // SzenenGlanz: offene Abstecher funkeln an ihrem Ort

  @override
  List<SzenenGlanzPunkt> get glanzpunkte {
    if (!zeigtErmittlung || _entsorgt || quelle.zug != null || quelle.phase != PartyPhase.entscheidungen) return const [];
    final orte = daten.kanon.graph.orte;
    return [
      for (final a in quelle.abstecherOffen)
        if (orte[a.ort] case final o?) SzenenGlanzPunkt(a.id, o.x, o.y),
    ];
  }

  // ---------------------------------------------------------------------------
  // SzenenWegzeichen: offene Abstecher tragen ein leises Auge

  /// Ein offener Abstecher ist in der Szene angetippt (Kennung des Orts).
  void Function(String id)? onAbstecher;

  @override
  List<Wegzeichen> get wegzeichen {
    if (!zeigtErmittlung || !mitKellerFall || _entsorgt || quelle.zug != null || vorgemerkteOption != null || quelle.phase != PartyPhase.entscheidungen) return const [];
    final orte = daten.kanon.graph.orte;
    return [
      for (final a in quelle.abstecherOffen)
        if (orte[a.ort] case final o?) Wegzeichen(a.id, o.x, o.y, Handlungsbild.umsehen, wichtig: false),
    ];
  }

  @override
  bool wegzeichenGewaehlt(String id) {
    final melde = onAbstecher;
    if (melde == null) return false;
    melde(id);
    return true;
  }

  @override
  List<Offset> get laufWeg => const [];

  // ---------------------------------------------------------------------------
  // SzenenKlasse: nur in der Ermittlung, sonst die neutralen Werte

  SzenenKlasse? get _klasse => zeigtErmittlung && !_entsorgt ? klasse : null;

  @override
  double get glanzRadius => _klasse?.glanzRadius ?? 0;

  @override
  double get tempoFaktor => _klasse?.tempoFaktor ?? 1;

  @override
  bool get tuerenZeigen => _klasse?.tuerenZeigen ?? false;

  @override
  String? geruechtFuer(String npcId) => _klasse?.geruechtFuer(npcId);

  @override
  bool gespraechsMarker(String npcId) => _klasse?.gespraechsMarker(npcId) ?? false;

  @override
  bool get stimmungZeigen => _klasse?.stimmungZeigen ?? false;

  // ---------------------------------------------------------------------------
  // SzenenErweiterung: Licht, Sicht und Vorgaben der Darstellung

  static const _warm = Color(0xFFFF9329);

  /// Warme Lichtpunkte der elektrischen Deko-Kerzen (B-04, E-019).
  @protected
  List<SzenenLichtpunkt> get dekoKerzen => [
        for (final (x, y) in daten.karte.dekoKerzen) SzenenLichtpunkt(x, y, z: 0.9, radius: 1.5, farbe: _warm, flackern: bewegungReduziert ? 0 : 0.45),
      ];

  /// Gedämpftes Raumlicht in den Räumen, deren Lampen laut Raumplan später in
  /// der Nacht (wieder) brennen: warm in der Mitte, dämmrig in den Ecken.
  late final List<SzenenLichtpunkt> _raumlicht = () {
    final g = daten.kanon.graph;
    final nachts = Uhrzeit.parse('03:00');
    return [
      for (final id in {for (final l in g.lichtquellen.values) if (l.traeger == null && l.brennt(nachts)) ...l.raeume})
        if (g.raeume[id] case final r?)
          SzenenLichtpunkt(r.x + r.b / 2, r.y + r.l / 2, z: 2.2, radius: math.max(3, math.max(r.b, r.l) * 0.66), farbe: const Color(0xFF4B3925)),
    ];
  }();

  /// Licht der Ermittlung: Raumlicht, Deko-Kerzen und die Lichtquellen, die
  /// nach der Tat noch brennen.
  @override
  SzenenLicht? get licht {
    final g = daten.kanon.graph;
    return SzenenLicht(
      dunkel: 0.58,
      punkte: [
        ..._raumlicht,
        ...dekoKerzen,
        for (final id in daten.karte.ermittlungsLichter)
          if (g.lichtquellen[id] case final l?)
            if (g.orte[l.ort] case final o?) SzenenLichtpunkt(o.x, o.y, z: 1.6, radius: l.radius, farbe: lichtFarbe(l.farbe ?? '#FFF1C9'), flackern: bewegungReduziert ? 0 : l.flackern),
      ],
    );
  }

  /// Farbe aus `#rrggbb`.
  static Color lichtFarbe(String hex) => Color(int.parse(hex.substring(1), radix: 16) | 0xFF000000);

  @override
  Set<String>? sichtbareRaeume(double x, double y) {
    if (!zeigtErmittlung) return null;
    final raum = daten.kanon.graph.raumAn(x, y)?.id ?? _letzterRaum;
    if (raum == null) return null;
    _letzterRaum = raum;
    return {raum, for (final (a, b) in _offeneTueren) if (a == raum) b};
  }

  @override
  double? hervorhebung(String npcId) => null;

  @override
  bool get ruheAnimation => !bewegungReduziert;

  @override
  bool get exakteFiguren => false;

  @override
  bool get kleineEffekte => zeigtErmittlung && !bewegungReduziert;

  /// Das Gesicht aus dem Profil, wo man als man selbst unterwegs ist (Kapitel, Nachteinsätze, Altstadt).
  /// `null` ist die Detektivfigur der Akte, wie am gemeinsamen Abend.
  LookDef? eigenesAussehen;

  @override
  LookDef? get detektivAussehen => eigenesAussehen ?? _aussehen;

  @override
  Offset? get kamera => null;
}
