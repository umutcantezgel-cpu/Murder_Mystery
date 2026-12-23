import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import '../l10n/sprache.dart';
import '../party/daten.dart';
import '../party/karten_quelle.dart';
import 'kapitel.dart';
import 'stand.dart';

/// Die Spielwelt eines Ermittlungskapitels: frei begehbar, mit den Stellen und
/// Personen des Kapitels. Laufen, Antippen, Tasten und Controller erledigt der
/// Renderer; wer angesprochen oder untersucht wird, meldet [onZiel].
class ErmittlungsKarte extends WeltSzene implements GefuehrteSzene {
  ErmittlungsKarte(PartyDaten daten, this.stand, {required this.onZiel}) : super(daten, const _KeinAbend()) {
    _welt = _baue();
    final (x, y) = stand.stelle ?? platz(stand.kapitel.start) ?? (detektivX, detektivY);
    stelleDetektiv(x, y);
    stand.addListener(_neu);
    zeigeFall();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => zeigeWelt());
  }

  final ErmittlungsStand stand;

  /// Eine Stelle oder Person ist erreicht (Kennung im Kapitel).
  final void Function({Stelle? stelle, String? person}) onZiel;

  late final Timer _timer;
  late final ScenarioDef _welt;

  /// Solange ein Fenster offen ist, steht der Detektiv still.
  bool _still = false;
  String? _spricht;

  void halte({required bool still, String? spricht}) {
    if (_still == still && _spricht == spricht) return;
    _still = still;
    _spricht = spricht;
    zeigeWelt();
  }

  // --- Plätze ------------------------------------------------------------------

  /// Freie Kachel zu einem Platz: ein Ort liegt schon frei, vor ein Möbelstück
  /// stellt man sich.
  (double, double)? platz(Platz p) {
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

  (double, double)? _punkt(Platz p) {
    final ort = p.ort;
    if (ort == null) return (p.x, p.y);
    if (daten.kanon.graph.orte[ort] case final o?) return (o.x, o.y);
    return switch (daten.kanon.graph.einrichtung[ort]) { null => null, final e => (e.x + 0.5, e.y + 0.5) };
  }

  /// Raum einer Stelle oder Person, für „Wohin?“.
  String? raumVon(Platz p) {
    final z = platz(p);
    return z == null ? null : daten.kanon.graph.raumAn(z.$1, z.$2)?.id;
  }

  String? get raumHier => daten.kanon.graph.raumAn(detektivX, detektivY)?.id;

  /// Geht ohne Weg in einen Raum: an den ersten Ort darin.
  void geheIn(String raum) {
    for (final o in daten.kanon.graph.orte.values) {
      if (o.raum == raum && raster.canStand(o.x, o.y, Tuning.playerRadius)) return versetze(Platz.kachel(o.x, o.y));
    }
  }

  void versetze(Platz p) {
    final z = platz(p);
    if (z == null) return;
    final frei = _daneben(z);
    stelleDetektiv(frei.$1, frei.$2);
    stand.stelle = frei;
  }

  /// Steht dort schon jemand, stellt man sich davor statt darauf.
  (double, double) _daneben((double, double) z) {
    final leute = [
      for (final o in stand.personen.values) ?platz(o),
    ];
    bool besetzt(double x, double y) => leute.any((p) => dist(x, y, p.$1, p.$2) < 0.8);
    if (!besetzt(z.$1, z.$2)) return z;
    final raum = daten.kanon.graph.raumAn(z.$1, z.$2)?.id;
    for (final (dx, dy) in const [(0.0, 1.1), (1.1, 0.0), (0.8, 0.8), (-0.8, 0.8), (0.8, -0.8), (-1.1, 0.0), (0.0, -1.1), (-0.8, -0.8), (0.0, 1.8), (1.8, 0.0)]) {
      final x = z.$1 + dx, y = z.$2 + dy;
      if (raster.canStand(x, y, Tuning.playerRadius) && !besetzt(x, y) && daten.kanon.graph.raumAn(x, y)?.id == raum) return (x, y);
    }
    return z;
  }

  // --- Welt --------------------------------------------------------------------

  static LText _fest(String s) => LText.fromJson({'de': s, 'en': s});

  ScenarioDef _baue() {
    final k = stand.kapitel;
    final w = k.wetter ? daten.szenario : daten.szenario.ohneWetter();
    return w.mit(
      hotspots: [
        for (final s in k.stellen)
          if (_punkt(s.platz) case (final x, final y))
            HotspotDef(id: s.id, name: _fest(s.titel), x: x.floor(), y: y.floor(), kind: HotspotKind.search, searchMs: null, requires: Requirement.fromJson(null), fromChapter: 1, ghost: false),
      ],
      suspects: [
        ...w.suspects,
        for (final n in k.neue)
          SuspectDef(id: n.id, name: _fest(n.name), role: _fest(n.titel), bio: _fest(''), look: LookDef.fromJson(n.look), x: 0, y: 0, traits: const {}, candidate: false, motives: const [], witness: false, lines: const {}),
      ],
    );
  }

  @override
  Map<String, ScenarioDef> get scenarios => {_welt.id: _welt};

  @override
  ScenarioDef? get scenario => _welt;

  void _neu() {
    if (!entsorgt) zeigeFall();
  }

  /// Kennung der Person im Renderer.
  String _kennung(String person) => daten.npcKennung[person] ?? person;
  String _person(String kennung) => daten.kanonKennung[kennung] ?? kennung;

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
        npcs: [
          for (final e in stand.personen.entries)
            if (platz(e.value) case (final x, final y)) NpcView(id: _kennung(e.key), x: x, y: y, alive: !stand.kapitel.tot.contains(e.key), talkingTo: _spricht == e.key ? 'me' : null),
        ],
        gehend: const {},
      );

  @override
  bool get mitKellerFall => false;

  @override
  Map<String, String> get zusatzHotspots => {for (final s in stand.stellen) s.id: stand.offen(s) ? HotspotState.open : HotspotState.searched};

  /// Anstecker tragen nur Ziele in Sicht, sonst wäre die Karte eine Einkaufsliste.
  @override
  Map<String, ZielArt> get wahl {
    if (_still) return const {};
    final sicht = sichtbareRaeume(detektivX, detektivY);
    bool da(Platz p) => sicht == null || sicht.contains(raumVon(p));
    return {
      for (final s in stand.stellen)
        if (stand.offen(s) && da(s.platz)) s.id: ZielArt.gegenstand,
      for (final e in stand.personen.entries)
        if (stand.hatNeues(e.key) && da(e.value)) _kennung(e.key): ZielArt.person,
    };
  }

  @override
  String get detektivName => '';

  @override
  SzenenLicht? get licht => switch (stand.zeit) {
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

  // --- Eingabe -----------------------------------------------------------------

  @override
  void move(double x, double y, double facing) {
    if (_still || entsorgt || !x.isFinite || !y.isFinite || !facing.isFinite) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
    stand.stelle = (x, y);
  }

  @override
  void send(Command command) {
    if (_still || entsorgt || command is! Interact) return;
    if (stand.stellen.where((s) => s.id == command.target).firstOrNull case final s?) return onZiel(stelle: s);
    final person = _person(command.target);
    if (stand.personen.containsKey(person)) onZiel(person: person);
  }

  @override
  String? npcAktion(String npcId) => stand.kapitel.gespraechMit.containsKey(_person(npcId)) || stand.verhoerMit(_person(npcId)) != null ? oberflaeche.ermittlung_sprechen : null;

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => oberflaeche.ziel_untersuchen;

  @override
  bool get eingabeGesperrt => _still;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => switch (_spricht) {
        null => null,
        final p => switch (stand.personen[p]) {
            null => null,
            final o => switch (platz(o)) { (final x, final y) => Offset(x, y), null => null },
          },
      };

  @override
  void szenenSchritt(double sekunden) {}

  @override
  Future<void> dispose() async {
    if (entsorgt) return;
    _timer.cancel();
    stand.removeListener(_neu);
    await super.dispose();
  }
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
