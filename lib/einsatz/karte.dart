import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/scene/ding_oeffnung.dart';
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import '../klang/klang.dart';
import '../klang/quellen.dart';
import '../klang/wachrufe.dart';
import '../l10n/sprache.dart';
import '../party/daten.dart';
import '../party/karten_quelle.dart';
import 'einsatz.dart';

/// Etwas, das man gelesen haben sollte, bevor es weitergeht.
class EinsatzMeldung {
  const EinsatzMeldung({required this.titel, required this.text, this.was, this.farbe, this.fund = false, this.aufgabe});
  final String titel, text;

  /// Gezeichneter Gegenstand (`fundstuecke`), wenn es einen gibt.
  final String? was, farbe;

  /// Eine der drei Kleinigkeiten.
  final bool fund;

  /// Der erledigte Auftrag, wenn danach noch etwas zu entscheiden ist.
  final Aufgabe? aufgabe;
}

/// Das Haus eines Nachteinsatzes und alles, was man darin tut: schleichen, sich
/// verstecken, Lampen löschen, Lärm machen, Schlösser öffnen, etwas mitnehmen.
/// Die Wächter führt [Nachtwache]. Laufen, Antippen, Tasten und Controller
/// erledigt der Renderer.
class EinsatzKarte extends WeltSzene implements GefuehrteSzene {
  EinsatzKarte(PartyDaten daten, this.einsatz, {this.merker = const {}, this.onHandgriff, this.onMeldung, this.onErwischt, this.onEnde}) : super(daten, const _KeinAbend()) {
    _welt = _baue();
    raster.setOpenDoors([for (final s in einsatz.schloesser) ...?_tueren[s.id]?.kacheln]);
    for (final d in _dinge.values) {
      if (einsatz.aus.contains(d.id)) _grundAus.add(d.id);
    }
    _aus.addAll(_grundAus);
    _beginne();
    unawaited(rufe.laden());
    Klangquellen.instanz.lebendes = rufe.schlaefer;
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => zeigeWelt());
  }

  final Einsatz einsatz;

  /// Was frühere Einsätze in diesem Haus hinterlassen haben (`gewarnt` und
  /// gewählte Antworten).
  final Set<String> merker;

  /// Ein Auftrag oder ein Schloss verlangt Handarbeit; danach [erledige] oder
  /// [schliesseAuf] rufen.
  final void Function({Aufgabe? aufgabe, Schloss? schloss})? onHandgriff;
  final void Function(EinsatzMeldung m)? onMeldung;

  /// Man wurde gefasst und vor die Tür gesetzt. Hinein darf man wieder, so oft man will.
  final VoidCallback? onErwischt;

  /// Der Einsatz ist geschafft.
  final void Function(EinsatzErgebnis ergebnis)? onEnde;

  /// Ändert sich mit allem, was die Seite anzeigt.
  final ValueNotifier<int> anzeige = ValueNotifier(0);

  /// Was die Wächter sagen, und wie sie schnarchen.
  late final Wachrufe rufe = Wachrufe(einsatz.akte);

  late final Timer _timer;
  late final ScenarioDef _welt;
  late Nachtwache wache;

  final Set<String> erledigt = {}, gefunden = {}, schluessel = {}, _offen = {}, _aus = {}, _grundAus = {}, _aufgeschlossen = {};
  int erwischt = 0;
  late int muenzen = einsatz.muenzen;
  double _vorher = 0;
  int _alarmeVorher = 0;
  bool _still = false, _stromAus = false;
  String? _versteck;

  /// Laufende Geräte: Kennung → Sekunden, die es schon läuft; und gestellte
  /// Uhren: Kennung → Sekunden bis zum Lärm.
  final Map<String, double> _laeuft = {}, _gestellt = {};

  double get sekunden => _vorher + wache.zeit;
  int get alarme => _alarmeVorher + wache.alarme;

  bool gilt(String? wenn) => wenn == null || (wenn.startsWith('!') ? !merker.contains(wenn.substring(1)) : merker.contains(wenn));

  // --- Aufträge ------------------------------------------------------------------

  late final List<Aufgabe> aufgaben = [
    for (final a in einsatz.aufgaben)
      if (gilt(a.wenn)) a,
  ];

  /// Was gerade zu tun ist. Danach nur noch hinaus.
  List<Aufgabe> get offeneAufgaben => [
    for (final a in aufgaben)
      if (!erledigt.contains(a.id) && a.nach.every((n) => erledigt.contains(n) || !aufgaben.any((x) => x.id == n))) a,
  ];

  bool get fertig => erledigt.length == aufgaben.length;

  void erledige(Aufgabe a) {
    if (!erledigt.add(a.id) || entsorgt) return;
    if (a.gibt case final g?) schluessel.add(g);
    Klang.instanz.spiele('erfolg', laut: 0.6);
    _neu();
    onMeldung?.call(EinsatzMeldung(titel: a.name, text: a.text, aufgabe: a, was: a.was, farbe: a.farbe));
  }

  Schloss? _schloss(String id) {
    if (_aufgeschlossen.contains(id)) return null;
    final s = einsatz.schloesser.where((s) => s.id == id).firstOrNull;
    return s != null && gilt(s.wenn) ? s : null;
  }

  void schliesseAuf(Schloss s) {
    if (!_aufgeschlossen.add(s.id) || entsorgt) return;
    Klang.instanz.spiele('schlossauf', laut: 0.8);
    _setzeSperren();
    _neu();
  }

  void _setzeSperren() => wache.abgeschlossen = {
    for (final s in einsatz.schloesser)
      if (_schloss(s.id) != null)
        for (final k in _tueren[s.id]?.kacheln ?? const []) Pt(k.x, k.y),
  };

  // --- Ablauf --------------------------------------------------------------------

  /// Alles auf Anfang vor der Tür. Was erledigt ist, bleibt erledigt.
  void _beginne() {
    for (final id in _aus.difference(_grundAus)) {
      _aus.remove(id);
    }
    _aus.addAll(_grundAus);
    _laeuft.clear();
    _gestellt.clear();
    _stromAus = false;
    _versteck = null;
    wache = Nachtwache(
      raster,
      waechter: [
        for (final w in einsatz.wachen)
          if (gilt(w.wenn))
            if (platz(w.start) case (final x, final y))
              Waechter(
                w.id,
                x,
                y,
                w.blick,
                halte: [
                  for (final h in w.weg)
                    if (platz(h['ort']) case (final x, final y)) SchleichHalt(x, y, pause: (h['pause'] as num? ?? 0).toDouble(), umdrehen: h['umdrehen'] == true),
                ],
                tempo: w.tempo,
                kreis: w.kreis,
                schlaeft: w.schlaeft,
              ),
      ],
      offeneTueren: {
        for (final t in _tueren.values)
          if (t.zustand.startsWith('offen'))
            for (final k in t.kacheln) Pt(k.x, k.y),
      },
      // Nach jedem Rauswurf werden die Wachen müder: Hängen bleiben soll niemand.
      nachsicht: einsatz.nachsicht * (1 + 0.6 * math.min(erwischt, 4)),
      sichtweite: 5 * (1 - 0.1 * math.min(erwischt, 4)),
      onEntdeckt: () {
        Einsatzton.entdeckt();
        _melde();
      },
      onEntkommen: () {
        Einsatzton.entkommen();
        _melde();
      },
      onErledigt: _inOrdnung,
      onGehoert: (_) => Einsatzton.aufhorchen(),
      onSchritt: (w, nah) => Klang.instanz.spiele(_schrittklang(w.x, w.y), laut: 0.16 + 0.5 * nah * nah, tonhoehe: 0.86, lage: _seite(w.x, w.y), spuerbar: false),
      onEnde: (e) => e == SchleichEnde.gelungen ? _geschafft() : _gefasst(),
    )..onMuenze = (x, y) => Klang.instanz.spiele('muenze', laut: 0.9, lage: _seite(x, y));
    _setzeSperren();
    final (x, y) = platz(einsatz.start) ?? (detektivX, detektivY);
    stelleDetektiv(x, y);
    schleiche(wache);
    zeigeFall();
  }

  /// Auf welcher Seite man etwas hört.
  double _seite(double x, double y) => (((x - detektivX) - (y - detektivY)) / 9).clamp(-0.8, 0.8);

  void _gefasst() {
    erwischt++;
    _still = true;
    Einsatzton.gefasst();
    rufe.gefasst();
    _melde();
    // Einen Augenblick stehen beide da, dann geht es weiter.
    Timer(const Duration(milliseconds: 1400), () {
      if (entsorgt) return;
      onErwischt?.call();
    });
  }

  /// Nach dem Rauswurf noch einmal hinein.
  void nochmal() {
    _vorher += wache.zeit;
    _alarmeVorher += wache.alarme;
    _still = false;
    rufe.neu();
    _beginne();
    _melde();
  }

  void _geschafft() {
    _still = true;
    rufe.still();
    Einsatzton.hinaus();
    onEnde?.call(ergebnis);
  }

  EinsatzErgebnis get ergebnis => EinsatzErgebnis(
    sekunden: sekunden.round(),
    alarme: alarme,
    ungesehen: alarme == 0 && erwischt == 0,
    schnell: sekunden <= einsatz.zeit,
    gruendlich: gefunden.length >= einsatz.funde.length,
  );

  /// Solange ein Fenster offen ist, steht alles still.
  void halte(bool still) {
    if (_still == still) return;
    _still = still;
    if (still) rufe.still();
    _melde();
  }

  bool get steht => _still;

  void _melde() {
    if (!entsorgt) anzeige.value++;
  }

  void _neu() {
    if (entsorgt) return;
    zeigeFall();
    _melde();
  }

  String _schrittklang(double x, double y) => switch (daten.szenario.map.roomAt(x.floor(), y.floor())?.floor) {
    'carpet' => 'schritt_teppich',
    'grass' => 'schritt_gras',
    'planks' || 'parquet' => 'schritt_holz',
    'gravel' => 'schritt_kies',
    'snow' => 'schritt_schnee',
    _ => 'schritt_stein',
  };

  // --- Ducken, Verstecken, Münzen --------------------------------------------------

  bool get geduckt => wache.geduckt;
  bool get versteckt => _versteck != null;

  void ducken() {
    if (_still || versteckt) return;
    wache.geduckt = !wache.geduckt;
    _melde();
  }

  /// Kennungen der Möbel, in oder hinter denen man verschwinden kann.
  Iterable<String> get verstecke => _verstecke.keys;
  void verlasseVersteck() => _geheIns(null);

  void _geheIns(String? id) {
    _versteck = id;
    wache.versteckt = id != null;
    Klang.instanz.spiele('schublade', laut: 0.5, tonhoehe: 0.8);
    _neu();
  }

  /// Wirft eine Münze nach [ziel] oder dorthin, wohin man schaut.
  bool wirf([Offset? ziel]) {
    if (_still || versteckt || muenzen <= 0 || wache.ende != null) return false;
    final w = ziel == null ? detektivBlick : math.atan2(ziel.dy - detektivY, ziel.dx - detektivX);
    final weit = ziel == null ? 5.5 : math.min(7.5, dist(detektivX, detektivY, ziel.dx, ziel.dy));
    // Bis zur Wand, nicht hindurch; über Möbel fliegt sie hinweg.
    var (x, y) = (detektivX, detektivY);
    for (var s = 0.2; s <= weit; s += 0.2) {
      final nx = detektivX + math.cos(w) * s, ny = detektivY + math.sin(w) * s;
      if (raster.blocksSight(nx.floor(), ny.floor()) || wache.abgeschlossen.contains(Pt(nx.floor(), ny.floor()))) break;
      (x, y) = (nx, ny);
    }
    if (dist(x, y, detektivX, detektivY) < 0.8) return false;
    muenzen--;
    Klang.instanz.spiele('feder', laut: 0.6);
    wache.wirf(detektivX, detektivY, x, y);
    _neu();
    return true;
  }

  // --- Plätze --------------------------------------------------------------------

  Map<String, Tuer> get _tueren => daten.kanon.graph.tueren;

  (double, double)? _punkt(Object? p) {
    if (p is List) return ((p[0] as num).toDouble(), (p[1] as num).toDouble());
    final g = daten.kanon.graph;
    if (g.orte[p] case final o?) return (o.x, o.y);
    if (_tueren[p] case final t?) return (t.kacheln.first.x + 0.5, t.kacheln.first.y + 0.5);
    return switch (g.einrichtung[p]) { null => null, final e => (e.x + 0.5, e.y + 0.5) };
  }

  /// Freie Stelle an einem Ort oder vor einem Möbel; `null`, wenn es den Ort
  /// nicht gibt.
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

  /// Name des Raums, in dem ein Ort liegt.
  String? raumVon(Object? ort) {
    final g = daten.kanon.graph;
    String? bei((double, double)? p) => p == null ? null : g.raumAn(p.$1, p.$2)?.name;
    // „Thekensaal (Zentrum)“: Der Zusatz hilft beim Laufen nicht.
    return (bei(_punkt(ort)) ?? bei(platz(ort)))?.replaceAll(RegExp(r'\s*\(.*\)'), '');
  }

  // --- Welt ----------------------------------------------------------------------

  static LText _fest(String s) => LText.fromJson({'de': s, 'en': s});
  static const _ausgang = 'ausgang', _imVersteck = 'versteck:';

  HotspotDef _stelle(String id, String name, Object? ort, String art) {
    final (x, y) = _punkt(ort) ?? (throw FormatException('${einsatz.id}: unbekannter Ort $ort'));
    return HotspotDef(id: id, name: _fest(name), x: x.floor(), y: y.floor(), kind: art, searchMs: null, requires: Requirement.fromJson(null), fromChapter: 1, ghost: false);
  }

  ScenarioDef _baue() => daten.szenario.mit(
    hotspots: [
      for (final a in aufgaben) _stelle(a.id, a.name, a.ort, HotspotKind.search),
      _stelle(_ausgang, oberflaeche.einsatz_ausgang, einsatz.ausgang, HotspotKind.search),
      for (final id in _verstecke.keys) _stelle('$_imVersteck$id', _verstecke[id]!, id, HotspotKind.hide),
    ],
    suspects: [
      ...daten.szenario.suspects,
      for (final w in einsatz.wachen)
        SuspectDef(id: w.id, name: _fest(w.name), role: _fest(''), bio: _fest(''), look: w.look, x: 0, y: 0, traits: const {}, candidate: false, motives: const [], witness: false, lines: const {}),
    ],
  );

  @override
  Map<String, ScenarioDef> get scenarios => {_welt.id: _welt};

  @override
  ScenarioDef? get scenario => _welt;

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (npcs: [for (final w in wache.waechter) NpcView(id: w.id, x: w.x, y: w.y, alive: true)], gehend: {for (final w in wache.waechter) w.id});

  @override
  bool get mitKellerFall => false;

  @override
  bool get detektivVersteckt => versteckt;

  @override
  int get zeigenUebrig => muenzen;

  @override
  Map<String, String> get zusatzHotspots => {
    for (final a in offeneAufgaben) a.id: HotspotState.open,
    if (fertig) _ausgang: HotspotState.open,
    if (_versteck case final v?) '$_imVersteck$v': HotspotState.open,
  };

  @override
  Map<String, ZielArt> get wahl => const {};

  /// Goldene Zeichen über dem, was zu tun ist, mit Wegweiser am Bildrand.
  @override
  List<Wegzeichen> get wegzeichen => _still || entsorgt
      ? const []
      : [
          for (final a in offeneAufgaben)
            if (_punkt(a.ort) case (final x, final y)) Wegzeichen(a.id, x, y, Handlungsbild.suchen, laufen: true),
          if (fertig)
            if (_punkt(einsatz.ausgang) case (final x, final y)) Wegzeichen(_ausgang, x, y, Handlungsbild.treppe, laufen: true),
        ];

  /// Kleinigkeiten funkeln, wenn man in der Nähe ist.
  @override
  List<SzenenGlanzPunkt> get glanzpunkte => [
    for (final f in einsatz.funde)
      if (!gefunden.contains(f.id))
        if (_punkt(f.ort) case (final x, final y) when dist(x, y, detektivX, detektivY) < 3.2) SzenenGlanzPunkt('fund:${f.id}', x, y),
  ];

  @override
  String get detektivName => '';

  @override
  List<Offset> get kameraZiele => const [];

  /// Nacht: Nur die Lampen des Hauses leuchten, und was man löscht, ist dunkel.
  @override
  SzenenLicht? get licht => SzenenLicht(dunkel: 0.6, helleRaeume: _stromAus ? const {} : einsatz.helleRaeume, wandlampen: !_stromAus);

  /// An der Tür späht man in den nächsten Raum.
  @override
  Set<String>? sichtbareRaeume(double x, double y) {
    final hier = super.sichtbareRaeume(x, y);
    if (hier == null) return null;
    return {
      ...hier,
      for (final t in _tueren.values)
        if (t.kacheln.any((k) => dist(x, y, k.x + 0.5, k.y + 0.5) < 1.45 && !wache.abgeschlossen.contains(Pt(k.x, k.y)))) ...[t.von, t.nach],
    };
  }

  // --- Möbel, Lampen, Geräte, Türen --------------------------------------------------

  static const _lampen = {'lamp', 'candles'};
  static const _weich = {'sofa', 'armchair', 'seat', 'bed', 'bookshelf'};

  /// Verstecke: Kennung des Möbels → Name.
  late final Map<String, String> _verstecke = {
    for (final e in daten.kanon.graph.einrichtung.values)
      if (e.typ == 'wardrobe') e.id: e.name,
    ...einsatz.verstecke,
  };

  late final Map<String, Geraet> _geraete = {
    for (final e in daten.kanon.graph.einrichtung.values)
      if (!_verstecke.containsKey(e.id))
        e.id: ?switch (e.typ) {
          'radio' => Geraet(tun: oberflaeche.einsatz_radio, laeuft: true, klang: 'schalter'),
          'tv' => Geraet(tun: oberflaeche.einsatz_fernseher, laeuft: true, klang: 'schalter'),
          'piano' => Geraet(tun: oberflaeche.einsatz_klavier, weite: 9, klang: 'klavier'),
          'clock' => Geraet(tun: oberflaeche.einsatz_uhr, weite: 10, verzug: 8, klang: 'glocke'),
          _ => null,
        },
    ...einsatz.geraete,
  };

  late final Map<(int, int), ({String id, String name, PropDef? moebel})> _dinge = () {
    final moebel = {for (final p in daten.szenario.map.props) (p.x, p.y): p};
    final belegt = {for (final a in aufgaben) a.ort};
    return {
      for (final e in daten.kanon.graph.einrichtung.values)
        if (moebel[(e.x, e.y)] case final p?
            when DingOeffnung.kann(p) || _lampen.contains(p.type) || _verstecke.containsKey(e.id) || _geraete.containsKey(e.id) || einsatz.funde.any((f) => f.ort == e.id) || belegt.contains(e.id))
          (e.x, e.y): (id: e.id, name: _verstecke[e.id] ?? e.name, moebel: p),
      for (final s in einsatz.schloesser)
        if (_tueren[s.id] case final t? when gilt(s.wenn))
          for (final k in t.kacheln) (k.x, k.y): (id: t.id, name: t.name, moebel: null),
    };
  }();

  /// Wo der Detektiv gerade steht.
  (double, double) get detektivOrt => (detektivX, detektivY);

  /// Kachel eines Möbels oder einer Tür, mit der man etwas machen kann.
  (int, int)? kachelVon(String id) => _dinge.entries.where((e) => e.value.id == id).firstOrNull?.key;

  bool _istLampe(PropDef? p) => p != null && _lampen.contains(p.type);
  bool _an(String id) => _laeuft.containsKey(id) || _gestellt.containsKey(id);

  DingStand? _dingStand(({String id, String name, PropDef? moebel}) d) {
    if (_schloss(d.id) != null) return DingStand.verschlossen;
    final p = d.moebel;
    if (p == null) return DingStand.offen;
    if (_istLampe(p)) return _aus.contains(d.id) || _stromAus ? DingStand.aus : null;
    // Radio und Fernseher sind aus, bis man sie anschaltet.
    if (p.type == 'radio' || p.type == 'tv') return _an(d.id) ? null : DingStand.aus;
    return _offen.contains(d.id) || _versteck == d.id ? DingStand.offen : null;
  }

  @override
  Map<(int, int), DingStand> get dinge => entsorgt ? const {} : {for (final MapEntry(:key, :value) in _dinge.entries) key: ?_dingStand(value)};

  @override
  ({String name, String aktion})? dingAktion(int x, int y) {
    final d = _still || versteckt || wache.ende != null ? null : _dinge[(x, y)];
    if (d == null) return null;
    final l = oberflaeche, p = d.moebel;
    String? aktion;
    if (_schloss(d.id) case final s?) {
      aktion = s.schluessel != null && schluessel.contains(s.schluessel) ? l.einsatz_aufschliessen : (s.szene != null ? l.einsatz_schloss : l.einsatz_ruetteln);
    } else if (_verstecke.containsKey(d.id)) {
      aktion = l.ziel_verstecken;
    } else if (_geraete[d.id] case final g?) {
      aktion = _laeuft.containsKey(d.id) ? l.einsatz_abstellen : (_gestellt.containsKey(d.id) ? null : g.tun);
    } else if (_istLampe(p)) {
      aktion = _stromAus ? null : (_aus.contains(d.id) ? l.einsatz_licht_an : l.einsatz_licht_aus);
    } else if (p != null && DingOeffnung.kann(p)) {
      aktion = _offen.contains(d.id) ? l.einsatz_schliessen : (_weich.contains(p.type) ? l.einsatz_nachsehen : l.einsatz_oeffnen);
    } else if (einsatz.funde.any((f) => f.ort == d.id && !gefunden.contains(f.id))) {
      aktion = l.einsatz_nachsehen;
    }
    return aktion == null ? null : (name: d.name, aktion: aktion);
  }

  @override
  void benutzeDing(int x, int y) {
    final d = _still || entsorgt || versteckt || wache.ende != null ? null : _dinge[(x, y)];
    if (d == null) return;
    final mx = x + 0.5, my = y + 0.5, leise = geduckt;
    if (_schloss(d.id) case final s?) {
      if (s.schluessel != null && schluessel.contains(s.schluessel)) return schliesseAuf(s);
      if (s.szene != null) return onHandgriff?.call(schloss: s);
      wache.laerm(mx, my, leise ? 1.5 : 3);
      return onMeldung?.call(EinsatzMeldung(titel: d.name, text: s.text ?? oberflaeche.einsatz_verschlossen));
    }
    if (_verstecke.containsKey(d.id)) return _geheIns(d.id);
    if (_geraete[d.id] case final g?) return _bediene(d.id, g, (x, y));
    if (_istLampe(d.moebel)) {
      if (_stromAus) return;
      _aus.contains(d.id) ? _aus.remove(d.id) : _aus.add(d.id);
      wache.offen.removeWhere((s) => s.dran == (x, y));
      if (_aus.contains(d.id) != _grundAus.contains(d.id)) wache.offen.add(Stoerung(mx, my, dran: (x, y)));
      return _neu();
    }
    final auf = _offen.contains(d.id) ? !_offen.remove(d.id) : _offen.add(d.id);
    if (d.moebel != null && !_weich.contains(d.moebel!.type)) wache.laerm(mx, my, leise ? 1.1 : 2.6, eigen: true);
    if (auf) {
      final fund = einsatz.funde.where((f) => f.ort == d.id && !gefunden.contains(f.id)).firstOrNull;
      if (fund != null) {
        gefunden.add(fund.id);
        Klang.instanz.spiele('karte', laut: 0.7);
        onMeldung?.call(EinsatzMeldung(titel: fund.name, text: fund.text, was: fund.was, farbe: fund.farbe, fund: true));
      }
    }
    _neu();
  }

  void _bediene(String id, Geraet g, (int, int) kachel) {
    if (_laeuft.remove(id) != null) {
      wache.offen.removeWhere((s) => s.dran == kachel);
      Klang.instanz.spiele('schalter', laut: 0.6);
      return _neu();
    }
    if (g.verzug > 0) {
      _gestellt[id] = g.verzug;
      Klang.instanz.spiele('rad', laut: 0.6);
    } else {
      _laerme(id, g, kachel);
    }
    _neu();
  }

  void _laerme(String id, Geraet g, (int, int) k) {
    final d = dist(detektivX, detektivY, k.$1 + 0.5, k.$2 + 0.5);
    final laut = (1.1 - d / 16).clamp(0.12, 1.0);
    g.klang == 'klavier' ? Klang.instanz.taste(55 + math.Random().nextInt(20), laut: laut) : Klang.instanz.spiele(g.klang, laut: laut);
    if (g.laeuft || g.strom) _laeuft[id] = 0;
    if (g.strom) {
      _stromAus = true;
      Klang.instanz.spiele('riegel', laut: laut);
    }
    wache.laerm(k.$1 + 0.5, k.$2 + 0.5, g.weite, dran: g.laeuft || g.strom ? k : null);
  }

  /// Ein Wächter hat die Lampe wieder angemacht oder das Gerät abgestellt.
  void _inOrdnung(Stoerung s, Waechter w) {
    final d = _dinge[s.dran];
    if (d == null) return;
    if (_istLampe(d.moebel)) {
      _grundAus.contains(d.id) ? _aus.add(d.id) : _aus.remove(d.id);
    } else {
      _laeuft.remove(d.id);
      if (_geraete[d.id]?.strom ?? false) _stromAus = false;
    }
    _neu();
  }

  // --- Eingabe -------------------------------------------------------------------

  @override
  void move(double x, double y, double facing) {
    if (_still || entsorgt || !x.isFinite || !y.isFinite || !facing.isFinite) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
  }

  @override
  void send(Command command) {
    if (_still || entsorgt || wache.ende != null) return;
    if (command case Signal(kind: 'ping', :final x?, :final y?)) {
      wirf(Offset(x, y));
      return;
    }
    if (command is! Interact) return;
    if (command.target.startsWith(_imVersteck)) return _geheIns(null);
    if (command.target == _ausgang) {
      if (fertig) wache.geschafft();
      return;
    }
    final a = offeneAufgaben.where((a) => a.id == command.target).firstOrNull;
    if (a == null) return;
    a.szenen.isNotEmpty ? onHandgriff?.call(aufgabe: a) : erledige(a);
  }

  @override
  String? npcAktion(String npcId) => null;

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) {
    final l = oberflaeche;
    if (hotspotId.startsWith(_imVersteck)) return l.ziel_rauskommen;
    if (hotspotId == _ausgang) return l.einsatz_hinaus;
    return switch (aufgaben.where((a) => a.id == hotspotId).firstOrNull?.art) {
      AufgabenArt.nehmen => l.einsatz_nehmen,
      AufgabenArt.legen => l.einsatz_legen,
      AufgabenArt.ansehen => l.einsatz_ansehen,
      _ => l.ziel_untersuchen,
    };
  }

  @override
  bool get eingabeGesperrt => _still;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;

  @override
  void szenenSchritt(double sekunden) {
    if (_still || entsorgt || wache.ende != null) return;
    rufe.schritt(sekunden, detektivX, detektivY, [
      for (final w in wache.waechter) (id: w.id, x: w.x, y: w.y, lage: Wachlage.values.byName(w.tun.name), frei: raster.lineOfSight(w.x, w.y, detektivX, detektivY)),
    ]);
    for (final MapEntry(key: id, value: rest) in {..._gestellt}.entries) {
      if (rest > sekunden) {
        _gestellt[id] = rest - sekunden;
        continue;
      }
      _gestellt.remove(id);
      if (kachelVon(id) case final k?) _laerme(id, _geraete[id]!, k);
      _neu();
    }
    for (final MapEntry(key: id, value: t) in {..._laeuft}.entries) {
      final neu = t + sekunden, g = _geraete[id]!;
      final k = kachelVon(id);
      if (k == null) continue;
      if (neu > 40) {
        _laeuft.remove(id);
        if (g.strom) _stromAus = false;
        _neu();
        continue;
      }
      _laeuft[id] = neu;
      // Alle drei Sekunden ist es wieder zu hören, bis jemand kommt.
      if (!g.strom && (neu / 3).floor() != (t / 3).floor()) wache.laerm(k.$1 + 0.5, k.$2 + 0.5, g.weite, dran: k);
      if (g.strom && (neu / 6).floor() != (t / 6).floor()) wache.laerm(k.$1 + 0.5, k.$2 + 0.5, g.weite * 0.6, dran: k);
    }
  }

  @override
  String? satzVon(String id) => rufe.textVon(id);

  @override
  Future<void> dispose() async {
    _timer.cancel();
    Klangquellen.instanz.lebendes = null;
    rufe.dispose();
    wache.dispose();
    await super.dispose();
    anzeige.dispose();
  }
}

/// Es läuft kein Abend: nur das Haus.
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
