import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' hide Abschnitt;
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/beschattung_plan.dart';
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import '../klang/klang.dart';
import '../party/daten.dart';
import '../party/karten_quelle.dart';
import 'auftrag.dart';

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

/// Die Altstadt mit ihren Leuten: gemeinsame Grundlage der Aufträge
/// ([StrassenKarte]) und des freien Bummels. Leute gehen ihrer Wege ([gang]),
/// der Detektiv läuft, taucht unter und fotografiert. Laufen, Antippen, Tasten
/// und Controller erledigt der Renderer.
abstract class Strassenszene extends WeltSzene implements GefuehrteSzene, SzenenStrasse, SzenenHausblick {
  Strassenszene(PartyDaten daten) : super(daten, const _KeinAbend()) {
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => zeigeWelt());
  }

  /// Ändert sich mit allem, was die Seite anzeigt.
  final ValueNotifier<int> anzeige = ValueNotifier(0);

  /// Was gerade in der Nähe gesagt wird.
  final ValueNotifier<({String wer, String text})?> rede = ValueNotifier(null);

  late final Timer _timer;

  /// Alle, die gerade unterwegs sind.
  Beschattung get gang;

  /// Alle Leute nach Kennung.
  Map<String, Laeufer> get leute;

  /// Kennung des Raums → Name der Gegend.
  Map<String, String> get gegenden;

  /// Name einer Person, wenn man sie auf einem Bild erkennen soll.
  String? nameVon(String id);

  /// `tag`, `daemmerung` oder `abend`.
  String get zeit;

  @protected
  bool still = false;
  bool _sucher = false, _nurBild = false;

  void melde() {
    if (!entsorgt) anzeige.value++;
  }

  /// Solange etwas über der Karte liegt, steht alles still.
  void halte(bool an) {
    if (still == an) return;
    still = an;
    gang.angehalten = an;
    melde();
  }

  // --- Leute und ihre Wege --------------------------------------------------------

  @protected
  Laeufer laeufer(Strassenperson p, {(double, double)? bei}) {
    final start = bei ?? platz(p.start) ?? platz(p.weg.firstOrNull?.ort) ?? (detektivX, detektivY);
    return Laeufer(p.id, start, [for (final s in p.weg) _station(s, p.id)], kreis: p.kreis, tempo: p.tempo, erst: p.erst, folgtBis: p.folgtBis)..traegt = p.traegt;
  }

  Station _station(StationsPlan s, String wer) {
    final ort = platz(s.ort), raus = platz(s.raus);
    if (s.ort != null && ort == null || s.raus != null && raus == null) throw FormatException('$wer: unbekannter Ort ${s.ort ?? s.raus}');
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

  // --- Kamera --------------------------------------------------------------------

  Offset Function(double x, double y, [double z])? _zumBild;

  @override
  set zumBild(Offset Function(double x, double y, [double z])? umrechnung) => _zumBild = umrechnung;

  /// Stelle der Karte im Bild, `null`, solange noch nichts gemalt ist.
  Offset? stelleImBild(double x, double y, [double z = 0]) => _zumBild?.call(x, y, z);

  bool get sucher => _sucher;

  /// Hebt oder senkt die Kamera. Durch den Sucher vergeht die Zeit langsamer.
  void hebeKamera(bool an) {
    if (an == _sucher || an && (still || gang.ende != null)) return;
    _sucher = an;
    gang.zeitlupe = an ? 0.3 : 1;
    if (an) Klang.instanz.spiele('schalter', laut: 0.4, tonhoehe: 1.3);
    melde();
  }

  Offset? imBild(Laeufer l) => stelleImBild(l.x, l.y, 0.8);

  /// Worauf der Sucher zuerst zeigt; `null`: in die Mitte.
  Offset? get zielImBild;

  /// Wie viele Bilder noch gehen; `null`: so viele man will.
  int? get film;

  /// Wie gut ein Bild mit diesem Ausschnitt gerade würde (0 bis 3).
  int vorschau(ui.Rect rahmen) => imRahmen(rahmen).values.fold(0, math.max);

  /// Woran es liegt, wenn das Bild gerade nur mäßig würde. Zählt, wer dem
  /// Detektiv am nächsten steht.
  Bildmangel? mangel(ui.Rect rahmen) {
    final wer = [for (final id in imRahmen(rahmen).keys) ?leute[id]];
    if (wer.isEmpty) return null;
    wer.sort((a, b) => dist(a.x, a.y, detektivX, detektivY).compareTo(dist(b.x, b.y, detektivX, detektivY)));
    return gang.mangel(wer.first, detektivX, detektivY);
  }

  /// Rückt einen Ausschnitt um [mitte] so, dass auch die Bekannten daneben ganz
  /// hineinpassen: Wer jemandem Blumen gibt, soll nicht allein im Bild stehen.
  Offset mitNachbarn(Offset mitte, ui.Size rahmen) {
    final nah = [
      for (final l in gang.alle)
        if (l.zuSehen && nameVon(l.id) != null && gang.guete(l, detektivX, detektivY) > 0)
          if (imBild(l) case final o? when (o - mitte).dx.abs() < rahmen.width * 0.72 && (o - mitte).dy.abs() < rahmen.height * 0.45) o,
    ]..sort((a, b) => (a - mitte).distance.compareTo((b - mitte).distance));
    var kasten = ui.Rect.fromCircle(center: mitte, radius: 0);
    for (final o in nah) {
      final k = kasten.expandToInclude(ui.Rect.fromCircle(center: o, radius: 0));
      if (k.width <= rahmen.width * 0.72 && k.height <= rahmen.height * 0.45) kasten = k;
    }
    return kasten.center;
  }

  /// Wer mit Namen ganz im Ausschnitt ist, und wie gut man ihn sieht.
  @protected
  Map<String, int> imRahmen(ui.Rect rahmen) {
    final bild = _zumBild;
    if (bild == null) return const {};
    return {
      for (final l in gang.alle)
        if (l.zuSehen && nameVon(l.id) != null)
          if (rahmen.contains(bild(l.x, l.y, 0.8)) && rahmen.inflate(6).contains(bild(l.x, l.y, 1.4)))
            if (gang.guete(l, detektivX, detektivY) case final g when g > 0) l.id: g,
    };
  }

  /// Drückt ab. `null`: Der Film ist voll.
  Aufnahme? loeseAus(ui.Rect rahmen);

  @override
  bool get nurBild => _nurBild;
  set nurBild(bool an) => _nurBild = an;

  String gegend((double, double) p) {
    final r = daten.kanon.graph.raumAn(p.$1, p.$2);
    return gegenden[r?.id] ?? r?.name ?? '';
  }

  // --- Untertauchen ----------------------------------------------------------------

  String? _tarnung;
  String? get tarnung => _tarnung;
  (double, double) _tarnOrt = (0, 0);

  @protected
  void tarne(String? art) {
    _tarnung = art;
    _tarnOrt = (detektivX, detektivY);
    gang.tarnung = art;
    if (art != null) Klang.instanz.spiele('blatt', laut: 0.5);
    melde();
  }

  void enttarne() {
    if (_tarnung != null) tarne(null);
  }

  // --- Plätze --------------------------------------------------------------------

  (double, double)? _punkt(Object? p) {
    if (p is List) return ((p[0] as num).toDouble(), (p[1] as num).toDouble());
    final g = daten.kanon.graph;
    if (g.orte[p] case final o?) return (o.x, o.y);
    return switch (g.einrichtung[p]) {
      null => null,
      final e => (e.x + 0.5, e.y + 0.5),
    };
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
  late final Set<Pt> glas = {
    for (final r in daten.szenario.map.rooms)
      if (!r.outdoor)
        for (var x = r.x - 1; x <= r.x + r.w; x++)
          for (var y = r.y - 1; y <= r.y + r.h; y++)
            if ((x < r.x || x >= r.x + r.w || y < r.y || y >= r.y + r.h) && raster.blocksSight(x, y)) Pt(x, y),
  };

  static LText _fest(String s) => LText.fromJson({'de': s, 'en': s});

  /// Die Karte mit diesen Leuten.
  @protected
  ScenarioDef bevoelkere(Iterable<Strassenperson> leute) => daten.szenario.mit(
    hotspots: const [],
    suspects: [
      for (final p in leute)
        SuspectDef(id: p.id, name: _fest(p.name), role: _fest(''), bio: _fest(''), look: p.look, x: 0, y: 0, traits: const {}, candidate: false, motives: const [], witness: false, lines: const {}),
    ],
  );

  @protected
  ScenarioDef get welt;

  @override
  Map<String, ScenarioDef> get scenarios => {welt.id: welt};

  @override
  ScenarioDef? get scenario => welt;

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [
      for (final l in leute.values)
        if (l.zuSehen) NpcView(id: l.id, x: l.x, y: l.y, alive: true),
    ],
    gehend: leute.keys.toSet(),
  );

  @override
  String? tutGerade(String npcId) => leute[npcId]?.tut;

  @override
  String? traegt(String npcId) => leute[npcId]?.traegt;

  @override
  double sichtbarkeit(String npcId) => leute[npcId]?.zuSehen ?? false ? 1 : 0;

  @override
  String? get detektivTut => _sucher ? 'foto' : _tarnung;

  @override
  List<Offset> get hinterHaeusern => const [];

  @override
  bool get mitKellerFall => false;

  @override
  Map<String, ZielArt> get wahl => const {};

  @override
  List<Wegzeichen> get wegzeichen => const [];

  @override
  String get detektivName => '';

  @override
  List<Offset> get kameraZiele => const [];

  @override
  SzenenLicht? get licht => switch (zeit) {
    'abend' => const SzenenLicht(dunkel: 0.76, taschenlampe: false, helleRaeume: {'buchladen', 'cafe'}),
    'daemmerung' => const SzenenLicht(dunkel: 0.5, taschenlampe: false, helleRaeume: {'buchladen', 'cafe'}),
    _ => const SzenenLicht(dunkel: 0, tag: true),
  };

  /// Auf der Straße gibt es keinen Nebel des Krieges.
  @override
  Set<String>? sichtbareRaeume(double x, double y) => null;

  @override
  Map<(int, int), DingStand> get dinge => const {};

  // --- Eingabe -------------------------------------------------------------------

  @override
  void move(double x, double y, double facing) {
    if (still || entsorgt || !x.isFinite || !y.isFinite || !facing.isFinite) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
    if (_tarnung != null && dist(x, y, _tarnOrt.$1, _tarnOrt.$2) > 0.35) enttarne();
  }

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => null;

  @override
  bool get eingabeGesperrt => still || _sucher;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;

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
