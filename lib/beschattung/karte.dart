import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' hide Abschnitt;
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/beschattung_plan.dart';
import '../game/scene/figure_painter.dart' show fnv32;
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import '../klang/klang.dart';
import '../l10n/sprache.dart';
import '../party/daten.dart';
import '../party/karten_quelle.dart';
import 'auftrag.dart';
import 'passanten.dart';

/// Ein Foto, das der Spieler gemacht hat.
class Aufnahme {
  Aufnahme({required this.nr, required this.ort, required this.leute, required this.augenblicke, required this.sekunde, required this.abschnitt});
  final int nr, abschnitt;

  /// Name der Gegend, in der es entstand.
  final String ort;

  /// Wer darauf ist und wie gut (1 bis 3).
  final Map<String, int> leute;

  /// Augenblicke darauf und wie gut.
  final Map<String, int> augenblicke;
  final double sekunde;

  /// Das Bild selbst, sobald es entwickelt ist.
  ui.Image? bild;

  int get guete => [0, ...leute.values, ...augenblicke.values].reduce(math.max);
}

/// Die Altstadt während eines Auftrags: Jemand geht seiner Wege, andere auch,
/// und der Detektiv bleibt dran. Die Regeln stehen in [Beschattung], Laufen,
/// Antippen, Tasten und Controller erledigt der Renderer.
class StrassenKarte extends WeltSzene implements GefuehrteSzene, SzenenStrasse, SzenenHausblick {
  StrassenKarte(PartyDaten daten, this.auftrag, {this.abschnittNr = 0, this._film = 12, this._umgezogen = false, List<Aufnahme>? aufnahmen, this.onEnde, this.onHinweis})
    : aufnahmen = aufnahmen ?? [],
      super(daten, const _KeinAbend()) {
    _welt = _baue();
    _beginne();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => zeigeWelt());
  }

  final Beschattungsauftrag auftrag;

  /// Das Stück der Straße, das gerade läuft.
  final int abschnittNr;
  Abschnitt get abschnitt => auftrag.abschnitte[abschnittNr];

  final void Function(SchleichEnde ende)? onEnde;

  /// Etwas, das kurz im Bild stehen soll.
  final void Function(String text)? onHinweis;

  /// Ändert sich mit allem, was die Seite anzeigt.
  final ValueNotifier<int> anzeige = ValueNotifier(0);

  /// Was gerade in der Nähe gesagt wird.
  final ValueNotifier<({String wer, String text})?> rede = ValueNotifier(null);

  late final Timer _timer;
  late final ScenarioDef _welt;
  late Beschattung gang;

  /// Alle Bilder des Auftrags, auch die aus früheren Abschnitten.
  final List<Aufnahme> aufnahmen;

  /// Wie oft die Person stutzte, und wie oft es ganz schiefging.
  int stutzer = 0, fehler = 0;
  double _vorher = 0;
  double get sekunden => _vorher + gang.zeit;

  late final (double, double)? _hin = platz(abschnitt.hin);
  bool _still = false, _sucher = false, _nurBild = false, _spult = false;

  // --- Ablauf --------------------------------------------------------------------

  Map<String, Laeufer> _leute = const {};

  void _beginne({double ab = 0, (double, double)? bei, (double, double)? zielBei}) {
    _leute = {
      abschnitt.ziel.id: _laeufer(abschnitt.ziel, bei: zielBei),
      for (final p in abschnitt.personen) p.id: _laeufer(p),
      for (final p in _passanten) p.id: _laeufer(p),
    };
    final ziel = _leute[abschnitt.ziel.id]!;
    gang = Beschattung(
      raster,
      ziel: ziel,
      andere: [for (final l in _leute.values) if (!identical(l, ziel)) l],
      glas: _glas,
      verlustweite: abschnitt.verlustweite,
      nachsicht: abschnitt.nachsicht,
      film: _film,
      art: abschnitt.art,
      onEnde: _ende,
      onStutzt: () {
        if (_spult) return;
        stutzer++;
        Klang.instanz.spiele('blatt', laut: 0.5, tonhoehe: 1.25);
        _melde();
      },
    );
    gang.umgezogen = _umgezogen;
    _tarnung = null;
    final (x, y) = bei ?? platz(abschnitt.start) ?? (detektivX, detektivY);
    if (ab > 0) {
      _spult = true;
      gang.spuleVor(ab);
      _spult = false;
    }
    final hin = math.atan2(ziel.y - y, ziel.x - x);
    stelleDetektiv(x, y, facing: abschnitt.art == AbschnittArt.folgen ? hin : hin + math.pi);
    gang.blickDetektiv = detektivBlick;
    schleiche(gang);
    zeigeFall();
  }

  int _film;
  int get film => gang.film;

  /// Mantel und Hut sind schon getauscht (gilt für den ganzen Auftrag).
  bool _umgezogen;
  bool get umgezogen => _umgezogen;

  Laeufer _laeufer(Strassenperson p, {(double, double)? bei}) {
    final start = bei ?? platz(p.start) ?? platz(p.weg.firstOrNull?.ort) ?? (detektivX, detektivY);
    return Laeufer(p.id, start, [for (final s in p.weg) _station(s, p.id)], kreis: p.kreis, tempo: p.tempo, erst: p.erst, folgtBis: p.folgtBis)..traegt = p.traegt;
  }

  Station _station(StationsPlan s, String wer) {
    final ort = platz(s.ort), raus = platz(s.raus);
    if (s.ort != null && ort == null || s.raus != null && raus == null) throw FormatException('${auftrag.id}/$wer: unbekannter Ort ${s.ort ?? s.raus}');
    return Station(
      ort: ort,
      pause: s.pause,
      umdrehen: s.umdrehen,
      blick: _blick(s.blick, ort),
      tut: s.tut,
      traegt: s.traegt,
      moment: s.moment,
      drin: s.drin,
      raus: raus ?? (s.drin > 0 ? ort : null),
      ruft: s.ruft,
      wartet: s.wartet,
      tempo: s.tempo,
      merke: s.merke,
      sagt: s.sagt,
    );
  }

  static const _himmel = {'ost': 0.0, 'sued': math.pi / 2, 'west': math.pi, 'nord': -math.pi / 2, 'kamera': math.pi / 4};

  double? _blick(Object? b, (double, double)? von) {
    if (b == null) return null;
    if (b is num) return b.toDouble();
    if (_himmel[b] case final w?) return w;
    final z = _punkt(b);
    return z == null || von == null ? null : math.atan2(z.$2 - von.$2, z.$1 - von.$1);
  }

  void _ende(SchleichEnde e) {
    _still = true;
    _sucher = false;
    if (e != SchleichEnde.gelungen) fehler++;
    _melde();
    Timer(Duration(milliseconds: e == SchleichEnde.gelungen ? 900 : 1300), () {
      if (!entsorgt) onEnde?.call(e);
    });
  }

  /// Nach einem Fehler: weiter ab der letzten Ecke, die sicher war.
  void nochmal() {
    _film = math.max(gang.film, 5);
    if (abschnitt.art == AbschnittArt.folgen) {
      final ab = gang.merkZeit, bei = gang.merkOrt;
      _vorher += math.max(0, gang.zeit - ab);
      gang.dispose();
      _still = false;
      _beginne(ab: ab, bei: ab > 0 ? bei : null);
    } else {
      // Wer einem folgt, taucht einfach wieder auf, wo man eben noch war.
      final bei = (detektivX, detektivY), hinten = gang.hinterIhm;
      _vorher += gang.zeit;
      gang.dispose();
      _still = false;
      _beginne(bei: bei, zielBei: hinten);
    }
    _melde();
  }

  /// Solange etwas über der Karte liegt, steht alles still.
  void halte(bool still) {
    if (_still == still) return;
    _still = still;
    gang.angehalten = still;
    _melde();
  }

  void _melde() {
    if (!entsorgt) anzeige.value++;
  }

  // --- Kamera --------------------------------------------------------------------

  Offset Function(double x, double y, [double z])? _zumBild;

  @override
  set zumBild(Offset Function(double x, double y, [double z])? umrechnung) => _zumBild = umrechnung;

  bool get sucher => _sucher;

  /// Hebt oder senkt die Kamera. Durch den Sucher vergeht die Zeit langsamer.
  void hebeKamera(bool an) {
    if (an == _sucher || an && (_still || gang.ende != null)) return;
    _sucher = an;
    gang.zeitlupe = an ? 0.3 : 1;
    if (an) Klang.instanz.spiele('schalter', laut: 0.4, tonhoehe: 1.3);
    _melde();
  }

  /// Stelle im Bild, an der die beschattete Person gerade steht; `null`: nicht zu sehen.
  Offset? get zielImBild => gang.ziel.zuSehen && gang.imBlick ? imBild(gang.ziel) : null;
  Offset? imBild(Laeufer l) => _zumBild?.call(l.x, l.y, 0.8);

  /// Beim Entdecken: in welchen Gegenden die Person schon gut zu sehen war.
  static const belegeNoetig = 3;
  Set<String> get belegt => {
    for (final a in aufnahmen)
      if (a.abschnitt == abschnittNr && (a.leute[abschnitt.ziel.id] ?? 0) >= 2) a.ort,
  };

  /// Wie gut ein Bild mit diesem Ausschnitt gerade würde (0 bis 3).
  int vorschau(ui.Rect rahmen) => _imRahmen(rahmen).values.fold(0, math.max);

  Map<String, int> _imRahmen(ui.Rect rahmen) {
    final bild = _zumBild;
    if (bild == null) return const {};
    return {
      for (final l in gang.alle)
        if (l.zuSehen && _namen.containsKey(l.id))
          if (rahmen.contains(bild(l.x, l.y, 0.8)) && rahmen.inflate(6).contains(bild(l.x, l.y, 1.4)))
            if (gang.guete(l, detektivX, detektivY) case final g when g > 0) l.id: g,
    };
  }

  /// Drückt ab. `null`: Der Film ist voll.
  Aufnahme? loeseAus(ui.Rect rahmen) {
    if (!_sucher || !gang.belichte()) return null;
    final leute = _imRahmen(rahmen);
    final a = Aufnahme(
      nr: aufnahmen.length + 1,
      ort: gegend(gang.ziel.zuSehen && leute.containsKey(gang.ziel.id) ? (gang.ziel.x, gang.ziel.y) : (detektivX, detektivY)),
      leute: leute,
      augenblicke: {
        for (final MapEntry(key: id, value: g) in leute.entries) ?_leute[id]?.moment: g,
      },
      sekunde: sekunden,
      abschnitt: abschnittNr,
    );
    aufnahmen.add(a);
    _film = gang.film;
    if (abschnitt.art == AbschnittArt.entdecken && belegt.length >= belegeNoetig) gang.rufe(abschnitt.ziel.folgtBis ?? '');
    _melde();
    return a;
  }

  @override
  bool get nurBild => _nurBild;
  set nurBild(bool an) => _nurBild = an;

  String gegend((double, double) p) {
    final r = daten.kanon.graph.raumAn(p.$1, p.$2);
    return auftrag.gegenden[r?.id] ?? r?.name ?? '';
  }

  // --- Untertauchen, umziehen, fragen --------------------------------------------------

  String? _tarnung;
  String? get tarnung => _tarnung;
  (double, double) _tarnOrt = (0, 0);

  void _tarne(String art) {
    _tarnung = art;
    _tarnOrt = (detektivX, detektivY);
    gang.tarnung = art;
    Klang.instanz.spiele('blatt', laut: 0.5);
    _melde();
  }

  void enttarne() {
    if (_tarnung == null) return;
    _tarnung = gang.tarnung = null;
    _melde();
  }

  bool get kannUmziehen => !_still && gang.kannUmziehen;

  void ziehDichUm() {
    if (!kannUmziehen) return;
    gang.ziehDichUm();
    _umgezogen = true;
    Klang.instanz.spiele('schublade', laut: 0.5, tonhoehe: 0.9);
    _melde();
  }

  static const _andererMantel = LookDef(coat: '#3c4a5c', skin: '#d9a983', hair: '#4a3222', hat: 'cap', clothing: 'Dunkelblaue Regenjacke, graue Hose', feature: 'Brille');

  @override
  LookDef? get detektivAussehen => _umgezogen ? _andererMantel : super.detektivAussehen;

  /// Darf man gerade jemanden nach dem Weg fragen?
  bool get darfFragen => !_still && gang.kalt > 0.12 && gang.gefragt < Beschattung.hoechstensGefragt && gang.ziel.da;

  void _frage(String id) {
    if (!darfFragen || !gang.frage()) return;
    final (x, y) = gang.zuletzt ?? (gang.ziel.x, gang.ziel.y);
    final l = oberflaeche, n = fnv32(id) % 3;
    final text = switch (n) {
      0 => l.beschattung_antwort_1(gegend((gang.ziel.x, gang.ziel.y))),
      1 => l.beschattung_antwort_2(gegend((x, y))),
      _ => l.beschattung_antwort_3(gegend((gang.ziel.x, gang.ziel.y))),
    };
    onHinweis?.call(text);
    _melde();
  }

  // --- Plätze --------------------------------------------------------------------

  (double, double)? _punkt(Object? p) {
    if (p is List) return ((p[0] as num).toDouble(), (p[1] as num).toDouble());
    final g = daten.kanon.graph;
    if (g.orte[p] case final o?) return (o.x, o.y);
    return switch (g.einrichtung[p]) { null => null, final e => (e.x + 0.5, e.y + 0.5) };
  }

  /// Freie Stelle an einem Ort; `null`, wenn es ihn nicht gibt.
  (double, double)? platz(Object? ort) {
    final z = _punkt(ort);
    if (z == null || raster.canStand(z.$1, z.$2, Tuning.playerRadius)) return z;
    (double, double)? best;
    var weit = double.infinity;
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        final x = z.$1.floor() + dx + 0.5, y = z.$2.floor() + dy + 0.5;
        final w = dist(x, y, z.$1, z.$2) - (dx + dy) * 0.05;
        if (w < weit && raster.canStand(x, y, Tuning.playerRadius)) {
          weit = w;
          best = (x, y);
        }
      }
    }
    return best;
  }

  /// Mauern der beiden Läden: Durch ihre Schaufenster sieht man hinein.
  late final Set<Pt> _glas = {
    for (final r in daten.szenario.map.rooms)
      if (!r.outdoor)
        for (var x = r.x - 1; x <= r.x + r.w; x++)
          for (var y = r.y - 1; y <= r.y + r.h; y++)
            if ((x < r.x || x >= r.x + r.w || y < r.y || y >= r.y + r.h) && raster.blocksSight(x, y)) Pt(x, y),
  };

  // --- Leute ----------------------------------------------------------------------

  late final List<Strassenperson> _passanten = Passanten.erzeuge(
    '${auftrag.id}/$abschnittNr',
    anzahl: abschnitt.passanten ?? 9,
    regen: (abschnitt.wetter ?? auftrag.wetter) == 'rain',
    orte: daten.kanon.graph.orte.keys,
  );

  late final Map<String, String> _namen = {for (final p in [abschnitt.ziel, ...abschnitt.personen]) p.id: p.name};
  String? nameVon(String id) => _namen[id];

  static LText _fest(String s) => LText.fromJson({'de': s, 'en': s});

  ScenarioDef _baue() => daten.szenario.mit(
    hotspots: const [],
    suspects: [
      for (final p in [abschnitt.ziel, ...abschnitt.personen, ..._passanten])
        SuspectDef(id: p.id, name: _fest(p.name), role: _fest(''), bio: _fest(''), look: p.look, x: 0, y: 0, traits: const {}, candidate: false, motives: const [], witness: false, lines: const {}),
    ],
  );

  @override
  Map<String, ScenarioDef> get scenarios => {_welt.id: _welt};

  @override
  ScenarioDef? get scenario => _welt;

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [for (final l in _leute.values) if (l.zuSehen) NpcView(id: l.id, x: l.x, y: l.y, alive: true)],
    gehend: _leute.keys.toSet(),
  );

  @override
  String? tutGerade(String npcId) => _leute[npcId]?.tut;

  @override
  String? traegt(String npcId) => _leute[npcId]?.traegt;

  @override
  double sichtbarkeit(String npcId) {
    final l = _leute[npcId];
    if (l == null || !l.zuSehen) return 0;
    return identical(l, gang.ziel) ? gang.sicht : 1;
  }

  @override
  String? get detektivTut => _sucher ? 'foto' : _tarnung;

  @override
  List<Offset> get hinterHaeusern => [if (gang.ziel.zuSehen && gang.imBlick) Offset(gang.ziel.x, gang.ziel.y)];

  @override
  bool get mitKellerFall => false;

  @override
  Map<String, ZielArt> get wahl => const {};

  @override
  List<Wegzeichen> get wegzeichen => const [];

  /// Tarnplätze in der Nähe funkeln, solange man noch keinen nutzt.
  @override
  List<SzenenGlanzPunkt> get glanzpunkte => _still || _sucher || _tarnung != null
      ? const []
      : [
          for (final MapEntry(key: (x, y), value: d) in _dinge.entries)
            if (dist(x + 0.5, y + 0.5, detektivX, detektivY) < 2.6) SzenenGlanzPunkt('tarnung:${d.id}', x + 0.5, y + 0.5),
        ];

  @override
  String get detektivName => '';

  @override
  List<Offset> get kameraZiele => const [];

  @override
  SzenenLicht? get licht => switch (abschnitt.zeit ?? auftrag.zeit) {
    'abend' => const SzenenLicht(dunkel: 0.76, taschenlampe: false, helleRaeume: {'buchladen', 'cafe'}),
    'daemmerung' => const SzenenLicht(dunkel: 0.5, taschenlampe: false, helleRaeume: {'buchladen', 'cafe'}),
    _ => const SzenenLicht(dunkel: 0, tag: true),
  };

  /// Auf der Straße gibt es keinen Nebel des Krieges.
  @override
  Set<String>? sichtbareRaeume(double x, double y) => null;

  // --- Tarnplätze -------------------------------------------------------------------

  /// Kachel → Tarnplatz. Welche Möbel taugen, sagt ihre Gestalt.
  late final Map<(int, int), ({String id, String art, String name})> _dinge = {
    for (final p in daten.szenario.map.props)
      if (_tarnArt[p.gestalt] case final art?) (p.x, p.y): (id: '${p.x}_${p.y}', art: art, name: _tarnName(p.gestalt!)),
  };

  static const _tarnArt = {'stadt_bank': 'zeitung', 'stadt_litfass': 'umsehen', 'stadt_halt': 'uhr', 'stadt_kiosk': 'zeitung', 'stadt_stand': 'verschraenkt', 'stadt_brunnen': 'umsehen'};

  static String _tarnName(String gestalt) {
    final l = oberflaeche;
    return switch (gestalt) {
      'stadt_bank' => l.beschattung_bank,
      'stadt_litfass' => l.beschattung_litfass,
      'stadt_halt' => l.beschattung_halt,
      'stadt_kiosk' => l.beschattung_kiosk,
      'stadt_brunnen' => l.beschattung_brunnen,
      _ => l.beschattung_stand,
    };
  }

  @override
  Map<(int, int), DingStand> get dinge => const {};

  @override
  ({String name, String aktion})? dingAktion(int x, int y) {
    final d = _still || _sucher || _tarnung != null ? null : _dinge[(x, y)];
    if (d == null) return null;
    final l = oberflaeche;
    return (name: d.name, aktion: d.art == 'zeitung' ? l.beschattung_zeitung : (d.art == 'uhr' ? l.beschattung_warten : l.beschattung_umsehen));
  }

  @override
  void benutzeDing(int x, int y) {
    if (_still || entsorgt || _sucher) return;
    if (_dinge[(x, y)] case final d?) _tarne(d.art);
  }

  // --- Eingabe -------------------------------------------------------------------

  @override
  void move(double x, double y, double facing) {
    if (_still || entsorgt || !x.isFinite || !y.isFinite || !facing.isFinite) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
    if (_tarnung != null && dist(x, y, _tarnOrt.$1, _tarnOrt.$2) > 0.35) enttarne();
  }

  @override
  void send(Command command) {
    if (_still || entsorgt || command is! Interact) return;
    if (_leute.containsKey(command.target)) _frage(command.target);
  }

  @override
  String? npcAktion(String npcId) => darfFragen && npcId != gang.ziel.id ? oberflaeche.beschattung_fragen : null;

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => null;

  @override
  bool get eingabeGesperrt => _still || _sucher;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;

  @override
  void szenenSchritt(double sekunden) {
    if (entsorgt || _still) return;
    gang.blickDetektiv = detektivBlick;
    if (abschnitt.art == AbschnittArt.fuehren && gang.ziel.folgt) {
      if (_hin case final h? when gang.imBlick && dist(h.$1, h.$2, detektivX, detektivY) < 1.7 && dist(h.$1, h.$2, gang.ziel.x, gang.ziel.y) < 9) gang.rufe(abschnitt.ziel.folgtBis ?? '');
    }
    ({String wer, String text})? neu;
    for (final p in [abschnitt.ziel, ...abschnitt.personen]) {
      final l = _leute[p.id];
      if (l?.sagt case final s? when l!.zuSehen && dist(l.x, l.y, detektivX, detektivY) < 9 && (!identical(l, gang.ziel) || gang.imBlick)) neu = (wer: p.name, text: s);
    }
    if (neu != rede.value) rede.value = neu;
  }

  @override
  Future<void> dispose() async {
    _timer.cancel();
    gang.dispose();
    await super.dispose();
    anzeige.dispose();
    rede.dispose();
  }
}

/// Es läuft kein Abend: nur die Straße.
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
