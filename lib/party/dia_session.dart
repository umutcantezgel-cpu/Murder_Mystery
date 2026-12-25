import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import 'daten.dart';
import 'dia_spiel.dart';
import 'karten_quelle.dart';

/// Die Szene der Diashow zur Einleitung (Langer Abend M4): eine Kamerafahrt
/// über den Keller in der Engine, ohne Steuerung und ohne Ermittlung. Jedes
/// Bild ([Dia], `content/welt/<akte>/diashow.json`) stellt seine Figuren an
/// den Ort, auf den die Kamera schaut, setzt das Licht seiner Stimmung und
/// fährt langsam (heran und zurück übernimmt die Ansicht, der Schwenk liegt
/// hier). Zwischen zwei Bildern fährt die Kamera weich zum neuen Ort.
///
/// Die Szene braucht nur die Akte ([PartyDaten]), nie eine Sitzung: Jeder Gast
/// rendert dieselben Bilder selbst, der Raum schickt nur die Nummer. Keine
/// Hotspots, kein Glanz, kein Nebel; im Bild stehen nur die Figuren des Bildes
/// (der Detektiv kommt als Fotoabzug dazu, `diashow_ansicht.dart`).
///
/// Der unsichtbare Detektiv steht immer am Ziel der Kamera (M7b): Der Renderer
/// schneidet die Wände vor dem Raum des Detektivs auf, also vor dem Raum, auf
/// den das Bild schaut. Sonst verdeckt etwa die Wand vor dem Vorratsraum Herrn
/// Schneider in Bild 2.
///
/// Ein [SpielDia] ist eine kleine Szene: Die Figuren kommen gegangen, sehen sich an und tun etwas.
class DiaSession extends WeltSzene implements GefuehrteSzene, SzenenSpiel {
  DiaSession(PartyDaten daten, this.diashow, {int nr = 0, this.testUhr}) : super(daten, _Einleitung()) {
    _start = Offset(detektivX, detektivY);
    _zeige(nr);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => zeigeWelt());
  }

  final Diashow diashow;

  /// Die Welt der Bilder: ohne Regen, wenn die Diashow vor dem Unwetter spielt
  /// ([Diashow.trocken]).
  late final ScenarioDef _welt = diashow.trocken ? daten.szenario.ohneWetter() : daten.szenario;

  @override
  Map<String, ScenarioDef> get scenarios => {_welt.id: _welt};

  @override
  ScenarioDef? get scenario => _welt;

  /// Ersatz für die Wanduhr der Fahrt (Sekunden seit Beginn des Bildes), für Tests
  /// und den Kontaktbogen.
  final double Function()? testUhr;

  late final Timer _timer;

  /// Wo der Detektiv anfangs steht (sein Ermittlungsort).
  late final Offset _start;
  final Stopwatch _seit = Stopwatch()..start();
  int _nr = 0;
  List<({String npc, double x, double y, bool liegt})> _stand = const [];

  /// Die Rollen des laufenden Bildes je Figur, leer bei Bildern ohne Regie.
  final Map<String, _Auftritt> _spiel = {};
  double _spielzeit = 0;

  /// Dauer einer langsamen Fahrt (Schwenk, heran, zurück).
  static const fahrtSekunden = 16.0;

  /// Dunkelheit bei Notlicht ([DiaStimmung.notlicht]); der Stromausfall hat 0,8.
  static const notlichtDunkel = 0.6;

  /// Laufendes Bild (ab 0).
  int get nr => _nr;

  Dia get dia => diashow.dias[_nr];

  /// Der Ort des Bildes entsteht noch (Browser): Die Fahrt steht, bis er zu sehen ist.
  bool get wartet => _wartet;
  bool _wartet = false;
  set wartet(bool wert) {
    _wartet = wert;
    wert ? _seit.stop() : _seit.start();
  }

  /// Zeigt Bild [nr]; die Fahrt beginnt von vorn.
  void zeige(int nr) {
    if (entsorgt) return;
    final neu = nr.clamp(0, diashow.dias.length - 1);
    if (neu == _nr && _stand.isNotEmpty) return;
    _zeige(neu);
  }

  void _zeige(int nr) {
    _nr = nr.clamp(0, diashow.dias.length - 1);
    _seit.reset();
    if (!_wartet) _seit.start();
    _stand = _stellen(dia);
    final z = ziel;
    stelleDetektiv(z.dx, z.dy);
    _besetzen();
    zeigeFall();
  }

  /// Fortschritt der langsamen Fahrt dieses Bildes (0 bis 1); mit „Bewegung
  /// reduzieren“ immer 0.
  double get fahrt {
    if (bewegungReduziert) return 0;
    final s = testUhr?.call() ?? _seit.elapsedMicroseconds / 1e6;
    return (s / fahrtSekunden).clamp(0.0, 1.0);
  }

  /// Ziel der Kamera in Kachelkoordinaten: der Ort oder die Mitte des Raums;
  /// ohne beides der Ermittlungsort des Detektivs.
  Offset get ziel {
    final k = dia.kamera;
    final g = daten.kanon.graph;
    if (k.ort case final ort?) {
      if (g.orte[ort] case final o?) return Offset(o.x, o.y);
    }
    if (k.raum case final raum?) {
      if (g.raeume[raum] case final r?) return Offset(r.x + r.b / 2, r.y + r.l / 2);
    }
    return _start;
  }

  /// Stellt die Figuren eines Bildes: die erste genau aufs Ziel (oder den
  /// nächsten freien Fleck), die übrigen im Kreis darum, nur auf freien Boden
  /// und nie auf eine andere. Der Detektiv steht nicht im Bild (er hat keine
  /// Figur im Szenario); die Ansicht zeigt ihn als Fotoabzug.
  List<({String npc, double x, double y, bool liegt})> _stellen(Dia d) {
    final z = ziel;
    final aus = <({String npc, double x, double y, bool liegt})>[];
    bool frei(double x, double y) =>
        raster.canStand(x, y, Tuning.playerRadius) && aus.every((a) => (Offset(a.x, a.y) - Offset(x, y)).distance > 0.75);
    var winkel = 0;
    for (final f in d.figuren) {
      final npc = daten.npcKennung[f];
      if (npc == null) continue;
      var stelle = frei(z.dx, z.dy) ? z : (d is SpielDia ? _daneben(z, aus, frei) : null);
      for (var r = 1; stelle == null && r <= 4; r++) {
        for (var i = 0; i < 8 && stelle == null; i++) {
          final a = (winkel + i) * math.pi / 4 + 0.4;
          final p = z + Offset(math.cos(a), math.sin(a)) * (r * 0.9);
          if (frei(p.dx, p.dy)) stelle = p;
        }
      }
      winkel += 3;
      final s = stelle ?? z;
      aus.add((npc: npc, x: s.dx, y: s.dy, liegt: d.liegt.contains(f)));
    }
    return aus;
  }

  /// In einer Spielszene stehen die Leute quer im Bild nebeneinander: Dann verdeckt keiner den anderen.
  /// Der nächste freie Fleck bei [z], links und rechts zuerst; `null`, wenn es eng ist.
  Offset? _daneben(Offset z, List<({String npc, double x, double y, bool liegt})> andere, bool Function(double, double) frei) {
    // Wie weit zwei Punkte im Bild nebeneinander liegen, in Kacheln.
    double quer(Offset a, Offset b) => ((a.dx - b.dx) - (a.dy - b.dy)).abs() / math.sqrt2;
    Offset? beste;
    var wert = double.infinity;
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      for (final r in const [1.1, 1.5, 1.9, 2.4]) {
        final p = z + Offset(math.cos(a), math.sin(a)) * r;
        if (!frei(p.dx, p.dy) || andere.any((o) => quer(p, Offset(o.x, o.y)) < (o.liegt ? 0.35 : 0.75))) continue;
        // Nah beieinander, eher etwas hinter als vor der Hauptperson.
        final tief = ((p.dx - z.dx) + (p.dy - z.dy)) / math.sqrt2, w = r + tief.abs() * 0.8 + (tief > 0 ? tief * 0.6 : 0);
        if (w < wert - 0.001) (beste, wert) = (p, w);
      }
    }
    return beste;
  }

  @override
  Map<String, Ruhestatt> get ruhende => {for (final s in _stand) if (s.liegt) s.npc: ruhestattBei(s.npc, s.x, s.y)};

  @override
  bool get zeigtErmittlung => false;

  @override
  String get detektivName => '';

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
        npcs: [for (final s in _stand) if (_wo(s.npc) ?? Offset(s.x, s.y) case final o) NpcView(id: s.npc, x: o.dx, y: o.dy, alive: !s.liegt)],
        gehend: {for (final a in _spiel.entries) if (a.value.geht) a.key},
      );

  // ---------------------------------------------------------------------------
  // SzenenSpiel: die Rollen eines Bildes mit Regie

  /// So lange dauert eine Tätigkeit, bevor die nächste an die Reihe kommt.
  static const _takt = 2.8;

  void _besetzen() {
    _spiel.clear();
    _spielzeit = 0;
    final d = dia;
    if (d is! SpielDia) return;
    final personen = {for (final f in d.figuren) ?daten.npcKennung[f]: f};
    for (final s in _stand) {
      if (s.liegt) continue;
      final platz = Offset(s.x, s.y), rolle = d.rolle(personen[s.npc]!);
      final a = _spiel[s.npc] = _Auftritt(rolle, platz, zu: daten.npcKennung[rolle.zu] ?? rolle.zu);
      if (!rolle.herein) continue;
      final weg = _abseits(s.npc, platz);
      if (weg.isEmpty) continue;
      a
        ..ort = weg.last
        ..weg = [...weg.reversed.skip(1), platz];
    }
  }

  /// Ein Weg von [platz] zu einem freien Fleck ein paar Schritte weiter im selben Raum, am liebsten
  /// quer durchs Bild und nicht an der anderen Person vorbei. Leer, wenn es keinen gibt.
  List<Offset> _abseits(String npc, Offset platz) {
    final karte = scenario!.map, start = Pt(platz.dx.floor(), platz.dy.floor());
    final raum = karte.roomAt(start.x, start.y)?.id;
    final besetzt = {for (final s in _stand) if (s.npc != npc) Pt(s.x.floor(), s.y.floor())};
    final andere = [for (final s in _stand) if (s.npc != npc) Offset(s.x, s.y)];
    var beste = const <Offset>[], wert = 0.0;
    for (var dy = -5; dy <= 5; dy++) {
      for (var dx = -5; dx <= 5; dx++) {
        final p = Pt(start.x + dx, start.y + dy), m = Offset(p.x + 0.5, p.y + 0.5), weit = (m - platz).distance;
        if (weit < 2 || weit > 5 || besetzt.contains(p) || karte.roomAt(p.x, p.y)?.id != raum || !raster.canStand(m.dx, m.dy, Tuning.playerRadius)) continue;
        // Quer durchs Bild (x gegen y) sieht man einen Gang am besten.
        final w = math.min(weit, 4) + 2 * (dx - dy).abs() / weit - 0.5 * andere.fold(0.0, (n, o) => math.max(n, 4.5 - (m - o).distance));
        if (w <= wert) continue;
        final kacheln = raster.findPath(start, p, extraBlockiert: besetzt);
        if (kacheln == null || kacheln.length > weit * 1.6 + 1) continue;
        beste = [for (final k in kacheln) if (k != start) Offset(k.x + 0.5, k.y + 0.5)];
        wert = w;
      }
    }
    return beste;
  }

  /// Wo die Figur gerade steht; `null` ohne Regie.
  Offset? _wo(String npc) => switch (_spiel[npc]) { final a? => bewegungReduziert ? a.platz : a.ort, _ => null };

  @override
  double? blickVon(String npcId) {
    final a = _spiel[npcId];
    if (a == null) return null;
    if (a.fort && !a.geht) return a.richtung;
    final o = _wo(npcId)!;
    final Offset? ziel;
    if (a.zu case final zu?) {
      ziel = zu == DiaRolle.moebel ? _moebelBei(a.platz) : _wo(zu);
    } else {
      final andere = _stand.where((s) => s.npc != npcId).firstOrNull;
      ziel = andere == null ? _moebelBei(a.platz) : _wo(andere.npc) ?? Offset(andere.x, andere.y);
    }
    if (ziel == null || (ziel - o).distance < 0.05) return _kamera;
    // Nie ganz mit dem Rücken zum Bild.
    final w = (ziel - o).direction - _kamera, zur = math.atan2(math.sin(w), math.cos(w)).clamp(-1.9, 1.9);
    // Wer sich umsieht, wendet sich dabei dem Bild zu.
    return _kamera + (_tut(npcId) == 'umsehen' ? zur * 0.3 : zur);
  }

  static const _kamera = math.pi / 4;

  /// Das Möbelstück gleich neben [o], zuerst eines, das man von der Seite sieht.
  Offset? _moebelBei(Offset o) {
    final x = o.dx.floor(), y = o.dy.floor();
    for (final (dx, dy) in const [(1, 0), (0, 1), (-1, 0), (0, -1), (1, -1), (-1, 1), (-1, -1)]) {
      if (scenario!.map.props.any((p) => p.x == x + dx && p.y == y + dy)) return Offset(x + dx + 0.5, y + dy + 0.5);
    }
    return null;
  }

  String? _tut(String npc) {
    final a = _spiel[npc];
    if (a == null) return null;
    final seit = _spielzeit - a.da;
    if (a.geht || a.fort || a.rolle.tut.isEmpty || seit < 0.3) return '';
    return a.rolle.tut[(seit / _takt).floor() % a.rolle.tut.length];
  }

  @override
  String? spieltGerade(String npcId) => switch (_tut(npcId)) { DiaRolle.bueckt => '', final t => t };

  @override
  bool buecktSich(String npcId) => _tut(npcId) == DiaRolle.bueckt;

  @override
  ({String auf, double blick})? sitzt(String npcId) => null;

  @override
  String? haelt(String npcId) => _spiel[npcId]?.rolle.traegt;

  /// Fester Kamerapunkt (die eigene Figur bleibt unsichtbar). Der Schwenk
  /// gleitet quer durchs Bild; die Engine folgt dem Punkt weich.
  @override
  Offset? get kamera {
    final z = ziel;
    if (dia.kamera.fahrt != DiaFahrt.schwenk) return z;
    final v = (fahrt - 0.5) * 2.4;
    return z + Offset(v * 0.7, -v * 0.7);
  }

  static const _warm = Color(0xFFFFC27A);
  static const _deckenlampe = Color(0xFFD69A5C);
  static const _erinnerung = Color(0xFFE8CFA8);
  static const _kalt = Color(0xFFB8C6E0);
  static const _notlicht = Color(0xFFD6E2F5);

  /// Licht der Stimmung: warm und hell am Abend und im Rückblick, nach dem
  /// Knall dunkel mit dem grünen Notausgangsschild und einem schwachen Schein
  /// am Ort des Bildes (sonst wäre nichts zu sehen). Mit Notlicht ist es
  /// heller, und ein kalter Kegel von oben leuchtet den Ort des Bildes aus,
  /// dazu ein schwacher Schein von vorn auf die Figuren.
  @override
  SzenenLicht? get licht {
    final g = daten.kanon.graph;
    final z = ziel;
    final notausgang = [
      if (g.lichtquellen['licht_notausgang'] case final l?)
        if (g.orte[l.ort] case final o?) SzenenLichtpunkt(o.x, o.y, z: 1.8, radius: l.radius, farbe: WeltSzene.lichtFarbe(l.farbe ?? '#3CFF8A')),
    ];
    return switch (dia.stimmung) {
      // Feier: Kerzen und eine warme Deckenlampe je Raum, dazwischen Dämmer.
      DiaStimmung.feier => SzenenLicht(
          dunkel: 0.44,
          taschenlampe: false,
          punkte: [
            ...dekoKerzen,
            for (final r in g.raeume.values) SzenenLichtpunkt(r.x + r.b / 2, r.y + r.l / 2, z: 2.2, radius: math.max(r.b, r.l) * 0.62, farbe: _deckenlampe),
            SzenenLichtpunkt(z.dx, z.dy, z: 1.6, radius: 3.2, farbe: _warm),
          ],
        ),
      // Rückblick: Nur der Ort der Erinnerung ist hell, ringsum verblasst sie.
      DiaStimmung.rueckblick => SzenenLicht(
          wandlampen: false,
          dunkel: 0.52,
          taschenlampe: false,
          punkte: [
            ...dekoKerzen,
            SzenenLichtpunkt(z.dx, z.dy, z: 2.4, radius: 6.5, farbe: _erinnerung),
            SzenenLichtpunkt(z.dx, z.dy, z: 1.6, radius: 3.2, farbe: _warm),
          ],
        ),
      DiaStimmung.stromausfall => SzenenLicht(
          wandlampen: false,
          dunkel: 0.8,
          taschenlampe: false,
          punkte: [
            ...notausgang,
            SzenenLichtpunkt(z.dx, z.dy, z: 1.4, radius: 2.6, farbe: _kalt, flackern: bewegungReduziert ? 0 : 0.15),
          ],
        ),
      DiaStimmung.notlicht => SzenenLicht(
          wandlampen: false,
          dunkel: notlichtDunkel,
          taschenlampe: false,
          punkte: [
            ...notausgang,
            SzenenLichtpunkt(z.dx, z.dy, z: 2.2, radius: 4.2, farbe: _notlicht, flackern: bewegungReduziert ? 0 : 0.06),
            SzenenLichtpunkt(z.dx + 1.2, z.dy + 1.2, z: 1.2, radius: 2.4, farbe: _kalt),
          ],
        ),
    };
  }

  // ---------------------------------------------------------------------------
  // GameSession: keine Eingabe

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

  // ---------------------------------------------------------------------------
  // GefuehrteSzene: Ohne Eingabe; mit „Bewegung reduzieren“ springt die Kamera.

  @override
  bool get eingabeGesperrt => true;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;

  @override
  void szenenSchritt(double sekunden) {
    if (_wartet || bewegungReduziert || _spiel.isEmpty) return;
    _spielzeit += sekunden;
    var bewegt = false;
    for (final MapEntry(key: npc, value: a) in _spiel.entries) {
      if (a.rolle.geht case final g? when !a.fort && a.weg.isEmpty && _spielzeit >= g) {
        a
          ..fort = true
          ..weg = _abseits(npc, a.ort);
      }
      if (!a.geht || !a.fort && _spielzeit < a.rolle.ab) continue;
      a.gehe(sekunden);
      if (!a.geht && !a.fort) a.da = _spielzeit;
      bewegt = true;
    }
    if (bewegt) zeigeWelt();
  }

  @override
  Future<void> dispose() async {
    if (entsorgt) return;
    _timer.cancel();
    await super.dispose();
  }
}

/// Die Einleitung als Quelle der Karte: keine Runde, keine Entscheidung, kein Zug.
class _Einleitung implements KartenQuelle {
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

/// Eine Figur in einem Bild mit Regie: wo sie steht, wohin sie geht und seit wann sie da ist.
class _Auftritt {
  _Auftritt(this.rolle, this.platz, {this.zu}) : ort = platz;

  final DiaRolle rolle;
  final Offset platz;

  /// Wen sie ansieht (Kennung im Renderer), [DiaRolle.moebel] oder leer für die Kamera.
  final String? zu;

  Offset ort;
  List<Offset> weg = const [];
  double da = 0, richtung = math.pi / 4;

  /// Sie verlässt den Ort des Bildes.
  bool fort = false;

  bool get geht => weg.isNotEmpty;

  void gehe(double sekunden) {
    var rest = rolle.tempo * sekunden;
    while (rest > 0 && weg.isNotEmpty) {
      final d = weg.first - ort;
      if (d.distance > 0.01) richtung = d.direction;
      if (d.distance <= rest) {
        rest -= d.distance;
        ort = weg.first;
        weg = weg.sublist(1);
      } else {
        ort += d / d.distance * rest;
        rest = 0;
      }
    }
  }
}
