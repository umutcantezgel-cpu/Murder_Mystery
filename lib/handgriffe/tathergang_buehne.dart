import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/iso_math.dart';
import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import '../party/daten.dart';
import '../party/karten_quelle.dart';

/// Der echte Raum der Akte als Bühne: Hier stehen nur die Figuren des
/// Tathergangs, und sie gehen von Platz zu Platz.
class TathergangBuehne extends WeltSzene implements GefuehrteSzene, SzenenBuehne, SzenenRegie {
  TathergangBuehne(PartyDaten daten, {required this.plaetze, required this.tuer, this.tag = false, Set<String> ohne = const {}}) : _welt = daten.szenario.ohneRaeume(ohne, moebel: daten.kanon.graph.kacheln(ohne)), super(daten, _Ruhe()) {
    stelleDetektiv(plaetze.values.first.dx, plaetze.values.first.dy);
    zeigeFall();
  }

  /// Plätze in Kachelkoordinaten.
  final Map<String, Offset> plaetze;

  /// Wo Figuren den Raum betreten und verlassen.
  final Offset tuer;

  /// Räume, die es gerade nicht gibt (`ohne`), etwa ein Steg, solange das Schiff mitten auf dem See liegt.
  final ScenarioDef _welt;

  @override
  Map<String, ScenarioDef> get scenarios => {_welt.id: _welt};

  @override
  ScenarioDef? get scenario => _welt;

  @override
  String get fallSzenarioId => _welt.id;

  /// Es geschah bei Tageslicht und trockenem Wetter.
  final bool tag;

  final Map<String, Offset> _stand = {};
  final Map<String, List<Offset>> _weg = {};
  final Map<String, Koerperhaltung> _haltung = {};
  final Set<String> _geht = {};

  /// Wer gerade widerspricht (Sprechblase).
  String? widerspricht;

  /// Schritte je Sekunde in Kacheln. Wer durchs halbe Haus muss, beeilt sich: Man soll nicht bei jedem Versuch zusehen müssen, wie jemand läuft.
  static const tempo = 2.6;
  double _tempo = tempo;

  late final Offset mitte = plaetze.values.fold(Offset.zero, (a, b) => a + b) / plaetze.length.toDouble();

  bool get inBewegung => _weg.isNotEmpty;
  Offset? stand(String figur) => _stand[figur];

  /// Stellt alle sofort auf ihre Plätze.
  void stelle(Map<String, String> stellung, Map<String, String> haltung) {
    _weg.clear();
    _stand
      ..clear()
      ..addAll({for (final e in stellung.entries) e.key: ?plaetze[e.value]});
    _setzeHaltung(haltung);
    zeigeWelt();
  }

  /// Lässt alle zu ihren neuen Plätzen gehen.
  void geheZu(Map<String, String> stellung, Map<String, String> haltung) {
    _weg.clear();
    _geht.clear();
    for (final f in {..._stand.keys, ...stellung.keys}) {
      final ziel = plaetze[stellung[f]] ?? tuer, von = _stand[f] ??= tuer;
      if (!stellung.containsKey(f)) _geht.add(f);
      if ((ziel - von).distance > 0.05) {
        _weg[f] = _pfad(von, ziel);
      } else if (_geht.contains(f)) {
        _stand.remove(f);
      }
    }
    var weit = 0.0;
    for (final MapEntry(key: f, value: w) in _weg.entries) {
      var l = 0.0, o = _stand[f]!;
      for (final p in w) {
        l += (p - o).distance;
        o = p;
      }
      weit = math.max(weit, l);
    }
    _tempo = (weit / 2.6).clamp(tempo, 7.0);
    _setzeHaltung({for (final e in haltung.entries) if (!_weg.containsKey(e.key)) e.key: e.value});
    _danach = haltung;
  }

  Map<String, String> _danach = const {};

  void _setzeHaltung(Map<String, String> h) {
    _haltung
      ..clear()
      ..addAll({for (final e in h.entries) e.key: e.value == 'liegt' ? Koerperhaltung.liegt : Koerperhaltung.geduckt});
  }

  List<Offset> _pfad(Offset von, Offset nach) {
    final kacheln = raster.findPath(Pt(von.dx.floor(), von.dy.floor()), Pt(nach.dx.floor(), nach.dy.floor()));
    return [
      if (kacheln != null)
        for (final k in kacheln.take(math.max(0, kacheln.length - 1))) Offset(k.x + 0.5, k.y + 0.5),
      nach,
    ];
  }

  @override
  void szenenSchritt(double sekunden) {
    if (_weg.isEmpty) return;
    for (final f in _weg.keys.toList()) {
      var rest = _tempo * sekunden, o = _stand[f]!;
      final weg = _weg[f]!;
      while (rest > 0 && weg.isNotEmpty) {
        final d = (weg.first - o).distance;
        if (d <= rest) {
          rest -= d;
          o = weg.removeAt(0);
        } else {
          o += (weg.first - o) / d * rest;
          rest = 0;
        }
      }
      _stand[f] = o;
      if (weg.isEmpty) {
        _weg.remove(f);
        if (_geht.contains(f)) _stand.remove(f);
        if (_danach[f] case final h?) _haltung[f] = h == 'liegt' ? Koerperhaltung.liegt : Koerperhaltung.geduckt;
      }
    }
    zeigeWelt();
  }

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [
      for (final e in _stand.entries)
        if (daten.npcKennung[e.key] case final id?) NpcView(id: id, x: e.value.dx, y: e.value.dy, alive: true),
    ],
    gehend: {for (final f in _weg.keys) ?daten.npcKennung[f]},
  );

  @override
  bool get zeigtErmittlung => false;

  @override
  String get detektivName => '';

  // Der Ausschnitt fasst alle Plätze.

  @override
  Rect? get weitblick {
    Rect? r;
    for (final p in [...plaetze.values, tuer]) {
      final o = Iso.toScreen(p.dx, p.dy), k = Rect.fromLTRB(o.dx - 52, o.dy - 84, o.dx + 52, o.dy + 34);
      r = r?.expandToInclude(k) ?? k;
    }
    return r;
  }

  /// Gedämpftes Haus, ein ruhiger heller Schein über dem Schauplatz.
  @override
  SzenenLicht? get licht => tag
      ? const SzenenLicht(dunkel: 0, tag: true, taschenlampe: false, windstill: true)
      : SzenenLicht(
          dunkel: 0.5,
          taschenlampe: false,
          punkte: [
            ...dekoKerzen,
            SzenenLichtpunkt(mitte.dx, mitte.dy, z: 2.4, radius: 7.5, farbe: const Color(0xFFE9D3AC)),
            for (final p in plaetze.values) SzenenLichtpunkt(p.dx, p.dy, z: 1.6, radius: 2.2, farbe: const Color(0xFF8A7350)),
          ],
        );

  // SzenenRegie

  @override
  double get naehe => 0;

  String? _figur(String npcId) {
    for (final e in daten.npcKennung.entries) {
      if (e.value == npcId) return e.key;
    }
    return null;
  }

  @override
  Koerperhaltung haltungVon(String npcId) => _haltung[_figur(npcId)] ?? Koerperhaltung.steht;

  @override
  Set<String> get sprechende => {?daten.npcKennung[widerspricht]};

  @override
  ({Offset ort, double alter, bool funken})? get wucht => null;

  // Ohne Eingabe.

  @override
  void move(double x, double y, double facing) {}

  @override
  void send(Command command) {}

  @override
  String? npcAktion(String npcId) => null;

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => null;

  @override
  bool get eingabeGesperrt => true;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;
}

/// Keine Runde, keine Entscheidung, kein Zug.
class _Ruhe implements KartenQuelle {
  @override
  PartyPhase get phase => PartyPhase.intro;

  @override
  int get runde => 0;

  @override
  Entscheidung? get laufendeEntscheidung => null;

  @override
  Map<String, String> get gewaehlt => const {};

  @override
  RundenZug? get zug => null;

  @override
  List<AbstecherOrt> get abstecherOffen => const [];
}
