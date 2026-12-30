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
    _gezeigt = {?_stand.keys.firstOrNull};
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
    // Der längste Weg gibt das Tempo vor: Kein Gang dauert viel länger als zweieinhalb Sekunden.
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
    // Wer schon lag, liegt weiter. Wer erst jetzt fällt oder sich duckt, wartet, bis alle angekommen sind.
    _setzeHaltung({for (final e in haltung.entries) if (_haltung.containsKey(e.key) && !_weg.containsKey(e.key)) e.key: e.value});
    _danach = haltung;
    // Bleiben alle, wo sie sind, bleibt auch die Kamera.
    if (_weg.isNotEmpty) _gezeigt = {..._weg.keys};
    if (_weg.isEmpty) _angekommen();
  }

  Map<String, String> _danach = const {};

  void _angekommen() {
    final neu = {..._danach.keys.where((f) => !_haltung.containsKey(f))};
    if (neu.isNotEmpty) _gezeigt = {..._gezeigt, ...neu};
    _setzeHaltung(_danach);
  }

  /// Alle sind sofort da, wo sie hinwollen.
  void eile() {
    if (_weg.isEmpty) return;
    for (final e in _weg.entries) {
      _stand[e.key] = e.value.last;
      if (_geht.contains(e.key)) _stand.remove(e.key);
    }
    _weg.clear();
    _angekommen();
    zeigeWelt();
  }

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
    final feld = _sollFeld;
    _feld = _feld == null || bewegungReduziert ? feld : Rect.lerp(_feld, feld, 1 - math.exp(-sekunden * (spielt ? 2.2 : 6)))!;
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
      }
    }
    if (_weg.isEmpty) _angekommen();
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

  // Die Kamera: Passt der ganze Schauplatz groß genug ins Bild, steht sie still. Sonst bleibt sie nah dran
  // und gleitet dorthin, wohin man schaut.

  /// Der freie Bildteil in Bildpunkten, und wie nah die Kamera heran soll. 0: immer alles zeigen.
  Size sicht = Size.zero;
  double nah = 0;

  /// Wohin man schaut, quer und hoch je von 0 bis 1 über den Schauplatz.
  Offset blick = const Offset(0.5, 0.5);

  /// Beim Abspielen folgt die Kamera denen, die sich gerade regen ([_gezeigt]).
  bool spielt = false;
  Set<String> _gezeigt = {};
  Rect? _feld;

  static Rect _um(Offset p) => switch (Iso.toScreen(p.dx, p.dy)) {
    final o => Rect.fromLTRB(o.dx - 52, o.dy - 84, o.dx + 52, o.dy + 34),
  };

  /// Alle Plätze samt Tür.
  late final Rect alles = [...plaetze.values, tuer].map(_um).reduce((a, b) => a.expandToInclude(b));

  /// Blickt auf den Platz [id], so mittig es geht.
  void schauAuf(String id) {
    final k = _um(plaetze[id]!).center, s = _fenster;
    double t(double wo, double von, double ganz, double teil) => ganz - teil < 1 ? 0.5 : ((wo - von - teil / 2) / (ganz - teil)).clamp(0.0, 1.0);
    blick = Offset(t(k.dx, alles.left, alles.width, s.width), t(k.dy, alles.top, alles.height, s.height));
  }

  /// Passt nicht alles auf einmal ins Bild?
  bool get wandert => _fenster.height < alles.height - 1 || _fenster.width < alles.width - 1;

  Size get _fenster => nah <= 0 || sicht.isEmpty || bewegungReduziert ? alles.size : Size(math.min(alles.width, sicht.width / nah), math.min(alles.height, sicht.height / nah));

  Rect get _sollFeld {
    var f = _fenster;
    final b = blick;
    final wen = [for (final id in _gezeigt) if (_stand.containsKey(id)) id];
    if (spielt && wen.isNotEmpty) {
      Rect rund(Iterable<Offset> orte) => orte.map(_um).reduce((a, b) => a.expandToInclude(b));
      // Wer geht, und wohin, wenn beides ins Bild passt. Sonst geht die Kamera mit.
      var r = rund([for (final id in wen) _stand[id]!]);
      final mitZiel = rund([for (final id in wen) ...[_stand[id]!, ?_weg[id]?.lastOrNull]]);
      if (mitZiel.width <= f.width && mitZiel.height <= f.height) r = mitZiel;
      f = Size(math.min(alles.width, math.max(f.width, r.width)), math.min(alles.height, math.max(f.height, r.height)));
      return Rect.fromLTWH(
        (r.center.dx - f.width / 2).clamp(alles.left, math.max(alles.left, alles.right - f.width)),
        (r.center.dy - f.height / 2).clamp(alles.top, math.max(alles.top, alles.bottom - f.height)),
        f.width,
        f.height,
      );
    }
    return Rect.fromLTWH(alles.left + (alles.width - f.width) * b.dx, alles.top + (alles.height - f.height) * b.dy, f.width, f.height);
  }

  @override
  Rect? get weitblick => _feld ?? _sollFeld;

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
