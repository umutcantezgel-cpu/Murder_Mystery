import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/scene/ding_oeffnung.dart';
import '../game/scene/sitze.dart';
import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import '../l10n/sprache.dart';
import '../party/daten.dart';
import '../party/karten_quelle.dart';
import 'besuch.dart';
import 'leben.dart';
import 'stand.dart';
import 'taten.dart';

/// Die Detektei, so wie sie eingerichtet ist.
ScenarioDef bueroWelt(PartyDaten daten, Buero b, {String wetter = 'none'}) {
  final w = daten.szenario, farbe = b.wandfarbe;
  // Teppiche zuerst: Was auf ihnen steht, soll zählen, wenn man nach dieser Kachel fragt.
  final steht = [...b.steht.where((s) => s.moebel.teppich), ...b.steht.where((s) => !s.moebel.teppich)];
  return w.eingerichtet(
    id: 'buero/${Object.hash(farbe.id, wetter, Object.hashAll([for (final s in steht) (s.moebel.id, s.x, s.y, s.farbe)]), Object.hashAll([for (final r in w.map.rooms) b.bodenIn(r)]))}',
    props: [for (final s in steht) s.moebel.alsProp(s.x, s.y, s.farbe)],
    rooms: [
      for (final r in w.map.rooms) RoomDef(id: r.id, name: r.name, x: r.x, y: r.y, w: r.w, h: r.h, floor: b.bodenIn(r), lit: r.lit, outdoor: r.outdoor),
    ],
    palette: {'wall': ?farbe.wand, 'wallTop': ?farbe.oben, 'trim': ?farbe.leiste},
    weather: wetter,
  );
}

/// Dein Büro zum Herumlaufen: Jedes Möbel, das irgendwohin führt, lässt sich benutzen, und die Leute
/// des Hauses gehen ihrer Wege. Nach dem Einrichten baut die Seite eine neue Karte.
class BueroKarte extends WeltSzene implements GefuehrteSzene, SzenenMoebelorte {
  BueroKarte(PartyDaten daten, this.leben, {required this.onStueck, required this.onPerson, (double, double)? bei}) : super(daten, const _KeinAbend()) {
    _welt = _baue();
    final (x, y) = bei != null && raster.canStand(bei.$1, bei.$2, Tuning.playerRadius) ? bei : _amStart();
    stelleDetektiv(x, y);
    for (final p in leben.hausleute) {
      _kommt(p.id, p.plaetze);
    }
    zeigeFall();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => zeigeWelt());
  }

  final Bueroleben leben;
  final void Function(Stueck s) onStueck;
  final void Function(String wer) onPerson;

  Buero get buero => leben.buero;

  late final Timer _timer;
  late final ScenarioDef _welt;
  bool _still = false;
  String? _spricht;
  Stueck? _nah;

  /// Solange etwas über der Karte liegt, steht alles still.
  void halte({required bool still, String? spricht, Stueck? stueck}) {
    _still = still;
    _spricht = spricht;
    _nah = stueck;
    if (spricht != null && _leute[spricht] != null) {
      final m = _leute[spricht]!;
      m.weg = const [];
    }
    zeigeWelt();
  }

  (double, double) get wo => (detektivX, detektivY);

  (double, double) _amStart() {
    final o = daten.kanon.graph.orte['vorzimmer_mitte'];
    final p = raster.nearestWalkable(o?.x.floor() ?? 14, o?.y.floor() ?? 4) ?? const Pt(14, 4);
    return (p.x + 0.5, p.y + 0.5);
  }

  // --- Welt --------------------------------------------------------------------------

  static LText _fest(String s) => LText.fromJson({'de': s, 'en': s});
  static const _wartet = 'wartet:';

  /// Wo etwas wartet (Anruf, Post, Radio), steht ein goldenes Zeichen.
  late final Map<String, Stueck> _warten = {
    for (final s in buero.steht)
      if (leben.offen.contains(s.moebel.tut)) '$_wartet${s.moebel.id}': s,
  };

  ScenarioDef _baue() => bueroWelt(daten, buero, wetter: leben.wetter).mit(
    hotspots: [
      for (final MapEntry(:key, value: s) in _warten.entries)
        HotspotDef(id: key, name: _fest(s.moebel.name), x: s.x, y: s.y, kind: HotspotKind.search, searchMs: null, requires: Requirement.fromJson(null), fromChapter: 1, ghost: false),
    ],
    suspects: [
      for (final p in leben.buch.leute.values)
        SuspectDef(id: p.id, name: _fest(p.name), role: _fest(''), bio: _fest(''), look: p.look, x: 0, y: 0, traits: const {}, candidate: false, motives: const [], witness: false, lines: const {}),
    ],
  );

  @override
  MapDef get laufkarte => _welt.map;

  @override
  Map<String, ScenarioDef> get scenarios => {_welt.id: _welt};

  @override
  ScenarioDef? get scenario => _welt;

  @override
  String get fallSzenarioId => _welt.id;

  @override
  bool get mitKellerFall => false;

  @override
  Map<String, String> get zusatzHotspots => {for (final id in _warten.keys) id: HotspotState.open};

  @override
  Map<String, ZielArt> get wahl => _still
      ? const {}
      : {
          for (final id in _warten.keys) id: ZielArt.gegenstand,
          for (final m in _leute.values)
            if (m.klopft || leben.wuensche.any((w) => w.wer == m.id)) m.id: ZielArt.person,
        };

  @override
  WahlZiele get wahlZiele => (gold: {..._warten.keys, for (final m in _leute.values) if (m.klopft) m.id}, genannt: false);

  @override
  String get detektivName => '';

  @override
  List<Offset> get kameraZiele => const [];

  static const _lampe = Color(0xFFB98A4E), _stube = Color(0xFF3E3226);

  @override
  SzenenLicht? get licht => switch (leben.zeit) {
    'tag' => const SzenenLicht(dunkel: 0, tag: true, taschenlampe: false),
    final z => SzenenLicht(
      dunkel: z == 'abend' ? 0.5 : 0.66,
      taschenlampe: false,
      punkte: [
        for (final r in _welt.map.rooms)
          if (!r.outdoor) SzenenLichtpunkt(r.cx, r.cy, z: 2.2, radius: math.max(r.w, r.h) * 0.62, farbe: _stube),
        for (final s in buero.steht)
          if (s.moebel.leuchtet && buero.brennt(s)) SzenenLichtpunkt(s.x + 0.5, s.y + 0.5, z: 1.3, radius: 3.1, farbe: _lampe, flackern: s.moebel.art == 'candles' && !bewegungReduziert ? 0.25 : 0),
      ],
    ),
  };

  // --- Leute ---------------------------------------------------------------------------

  final Map<String, _Mensch> _leute = {};
  Iterable<String> get anwesend => _leute.keys;

  /// Freie Kachel neben einem Möbel, am liebsten davor (Süden, Osten).
  (double, double)? neben(Stueck s) {
    (double, double)? best;
    var wert = double.infinity;
    for (final (dx, dy) in const [(0, 1), (1, 0), (-1, 0), (0, -1), (1, 1), (-1, 1), (1, -1)]) {
      final x = s.x + dx + 0.5, y = s.y + dy + 0.5;
      if (!raster.canStand(x, y, Tuning.playerRadius) || daten.szenario.map.roomAt(s.x, s.y)?.id != daten.szenario.map.roomAt(x.floor(), y.floor())?.id) continue;
      final w = dist(x, y, s.x + 0.5, s.y + 0.5) - (dx + dy) * 0.05 +
          (_leute.values.any((m) => dist(m.x, m.y, x, y) < 0.7) ? 3 : 0) +
          // Nicht auf den Zehen von dem, der gerade spielt.
          (dist(detektivX, detektivY, x, y) < 0.9 ? 2 : 0);
      if (w < wert) (best, wert) = ((x, y), w);
    }
    return best;
  }

  /// Auf [s] kann man sitzen, und es ist noch frei.
  bool _sitzbar(Stueck s) =>
      Sitzplatz.auf(s.moebel.alsProp(s.x, s.y), east: false, rueck: false) != null && !_auf(detektivX, detektivY, s) && !_leute.values.any((m) => identical(m.sitzt, s));

  static bool _auf(double x, double y, Stueck s) => x.floor() == s.x && y.floor() == s.y;

  /// Du sitzt auf diesem Möbel.
  bool sitztAuf(Stueck s) => _auf(detektivX, detektivY, s);

  /// Hinsetzen, und wer schon sitzt, steht wieder auf. `false`: Der Platz ist besetzt.
  bool setzeDich(Stueck s) {
    if (entsorgt) return false;
    if (sitztAuf(s)) {
      final o = neben(s);
      if (o != null) stelleDetektiv(o.$1, o.$2, facing: detektivBlick);
      return true;
    }
    if (!_sitzbar(s)) return false;
    stelleDetektiv(s.x + 0.5, s.y + 0.5, facing: detektivBlick);
    return true;
  }

  void _kommt(String id, List<String> plaetze, {bool klopft = false}) {
    final da = [for (final p in plaetze) ...buero.steht.where((s) => s.moebel.id == p)];
    // Fehlt sein Lieblingsplatz, stellt man sich irgendwohin, wo es etwas zu sehen gibt.
    final ziele = da.isEmpty ? [...buero.steht.where((s) => s.moebel.tut != null && !(buero.plan.raum(s.x, s.y)?.outdoor ?? false))] : da;
    if (ziele.isEmpty) return;
    final w = math.Random(id.hashCode ^ leben.jetzt.minute), s = klopft ? ziele.first : ziele[w.nextInt(ziele.length)];
    final o = klopft ? _tuer() : neben(s);
    if (o == null) return;
    _leute[id] = _Mensch(id, o.$1, o.$2, ziele, w)
      ..blick = math.atan2(s.y + 0.5 - o.$2, s.x + 0.5 - o.$1)
      ..bei = s
      ..klopft = klopft
      ..pause = 6 + w.nextDouble() * 30;
    if (!klopft && _sitzbar(s)) _leute[id]!.setzt(s);
  }

  (double, double)? _tuer() {
    final t = daten.kanon.graph.tueren['wohnungstuer']?.kacheln.first;
    return t == null ? null : (t.x + 0.5, t.y - 0.5);
  }

  /// Besuch kommt zur Tür herein und wartet, bis man mit ihm spricht. Wer schon im Haus ist, geht von da hin, wo er gerade steht.
  void klopfe(Besuch b) {
    final platz = [b.platz ?? 'wartebank', 'garderobe', 'farn'];
    for (final (i, id) in b.wer.indexed) {
      if (_leute[id] case final m?) {
        m
          ..klopft = true
          ..bei = platz.expand((p) => buero.steht.where((s) => s.moebel.id == p)).firstOrNull ?? m.bei
          ..pause = 0.2;
        continue;
      }
      _kommt(id, platz, klopft: true);
      _leute[id]
        ?..x += i * 0.6 - (b.wer.length - 1) * 0.3
        ..pause = 0.2 + i * 0.5;
    }
    zeigeFall();
  }

  /// Der Besuch geht wieder. Wer im Haus zu tun hat, bleibt.
  void verabschiede(Besuch b) {
    final t = _tuer();
    for (final id in b.wer) {
      final m = _leute[id];
      if (m == null) continue;
      m.klopft = false;
      if (leben.hausleute.any((p) => p.id == id)) continue;
      m
        ..geht = true
        ..pause = 0
        ..weg = t == null ? const [] : _wegNach(m, t);
      if (m.weg.isEmpty) _leute.remove(id);
    }
  }

  List<(double, double)> _wegNach(_Mensch m, (double, double) ziel) {
    // Wer sitzt, steht erst auf.
    final auf = m.sitzt == null ? null : neben(m.sitzt!);
    m.sitzt = null;
    final (x, y) = auf ?? (m.x, m.y);
    return [?auf, for (final p in raster.findPath(Pt(x.floor(), y.floor()), Pt(ziel.$1.floor(), ziel.$2.floor())) ?? const <Pt>[]) (p.x + 0.5, p.y + 0.5)];
  }

  double _seitBild = 0;

  /// So lange ist man schon da, in Sekunden. Zählt erst, wenn der Ort zu sehen ist.
  double seit = 0;

  @override
  void szenenSchritt(double sekunden) {
    if (entsorgt || _still) return;
    final dt = math.min(sekunden, 0.1);
    seit += dt;
    var bewegt = false;
    for (final m in [..._leute.values]) {
      if (m.weg.isNotEmpty) {
        final (zx, zy) = m.weg.first;
        final d = dist(m.x, m.y, zx, zy), v = 1.5 * dt;
        bewegt = true;
        if (d <= v) {
          m
            ..x = zx
            ..y = zy
            ..weg = m.weg.sublist(1);
          if (m.weg.isEmpty) {
            if (m.geht) {
              _leute.remove(m.id);
              continue;
            }
            m.pause = 14 + m.zufall.nextDouble() * 40;
            if (m.bei case final s? when _sitzbar(s)) {
              m.setzt(s);
            } else if (m.bei case final s?) {
              m.blick = math.atan2(s.y + 0.5 - m.y, s.x + 0.5 - m.x);
            }
          }
        } else {
          m
            ..blick = math.atan2(zy - m.y, zx - m.x)
            ..x += (zx - m.x) * v / d
            ..y += (zy - m.y) * v / d;
        }
        continue;
      }
      // Wer gerade angesprochen werden könnte, läuft nicht weg.
      if (dist(m.x, m.y, detektivX, detektivY) < 1.6 && !m.geht) continue;
      if ((m.pause -= dt) > 0 || m.ziele.length < 2 && !m.klopft) continue;
      final s = m.klopft ? m.bei! : m.ziele[m.zufall.nextInt(m.ziele.length)];
      final o = neben(s);
      if (o == null || m.klopft && (identical(m.sitzt, s) || dist(m.x, m.y, o.$1, o.$2) < 0.8)) {
        m.pause = 20;
        continue;
      }
      final weg = _wegNach(m, o);
      m
        ..bei = s
        ..weg = weg
        ..pause = 5;
    }
    _seitBild += dt;
    if (bewegt && _seitBild >= 0.05) {
      _seitBild = 0;
      zeigeWelt();
    }
  }

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [for (final m in _leute.values) NpcView(id: m.id, x: m.x, y: m.y, alive: true, talkingTo: _spricht == m.id ? 'me' : null)],
    gehend: {for (final m in _leute.values) if (m.weg.isNotEmpty) m.id},
  );

  // --- Möbel -----------------------------------------------------------------------------

  /// Man steht vor einem Möbel und meint die oberste Sache auf der Kachel.
  Stueck? _bei(int x, int y) => buero.an(x, y);

  @override
  Map<(int, int), DingStand> get dinge => {
    for (final s in buero.steht)
      if (s.moebel.leuchtet && !buero.brennt(s)) (s.x, s.y): DingStand.aus else if (identical(s, _nah) && DingOeffnung.kann(s.moebel.alsProp(s.x, s.y))) (s.x, s.y): DingStand.offen,
  };

  @override
  ({String name, String aktion})? dingAktion(int x, int y) {
    final s = _still ? null : _bei(x, y);
    return s == null ? null : (name: s.moebel.name, aktion: s.moebel.tut == 'sitzen' && sitztAuf(s) ? oberflaeche.buero_aufstehen : tatwort(oberflaeche, s.moebel, brennt: buero.brennt(s)));
  }

  @override
  void benutzeDing(int x, int y) {
    final s = _still || entsorgt ? null : _bei(x, y);
    if (s != null) onStueck(s);
  }

  @override
  String? ortAmMoebel(int x, int y) => _still ? null : _warten.entries.where((e) => e.value.x == x && e.value.y == y).firstOrNull?.key;

  // --- Eingabe -----------------------------------------------------------------------------

  @override
  void move(double x, double y, double facing) {
    if (_still || entsorgt || !x.isFinite || !y.isFinite || !facing.isFinite) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
  }

  @override
  void send(Command command) {
    if (_still || entsorgt || command is! Interact) return;
    if (_warten[command.target] case final s?) return onStueck(s);
    if (_leute.containsKey(command.target)) onPerson(command.target);
  }

  @override
  String? npcAktion(String npcId) => _leute[npcId]?.geht ?? true ? null : oberflaeche.ermittlung_sprechen;

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => switch (_warten[hotspotId]) { null => null, final s => tatwort(oberflaeche, s.moebel) };

  @override
  bool get eingabeGesperrt => _still;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => switch ((_leute[_spricht], _nah)) {
    (final m?, _) => Offset(m.x, m.y),
    (_, final s?) => Offset(s.x + 0.5, s.y + 0.5),
    _ => null,
  };

  @override
  Future<void> dispose() async {
    if (entsorgt) return;
    _timer.cancel();
    await super.dispose();
  }
}

class _Mensch {
  _Mensch(this.id, this.x, this.y, this.ziele, this.zufall);
  final String id;
  final List<Stueck> ziele;
  final math.Random zufall;
  double x, y, blick = 0, pause = 0;
  List<(double, double)> weg = const [];
  Stueck? bei;

  /// Darauf sitzt man gerade.
  Stueck? sitzt;
  void setzt(Stueck s) {
    sitzt = s;
    x = s.x + 0.5;
    y = s.y + 0.5;
  }

  /// Wartet als Besuch darauf, dass man ihn anspricht; geht wieder.
  bool klopft = false, geht = false;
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
