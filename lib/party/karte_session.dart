import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../game/nebenbei.dart';
import '../game/scene/figur_rig.dart' show fnv32;
import '../game/scene/regie_zeichen.dart';
import '../game/szenen_erweiterung.dart';
import '../game/tiere.dart';
import '../game/welt_szene.dart';
import '../l10n/gen/app_localizations.dart';
import '../l10n/sprache.dart';
import 'karten_aktion.dart';
import 'karten_quelle.dart';
import 'rueckblende_regie.dart';
import 'sitzung.dart';

/// Speist den vorhandenen Renderer mit der Party-Karte (F4-ORCH-01, E-030).
///
/// Ermittlung: Detektiv als eigene Figur, alle Personen an ihren
/// Ermittlungsorten, offen sind nur die Ziele der laufenden Entscheidung.
/// `Interact` wählt nicht direkt, sondern macht einen Vorschlag; die Sitzung
/// fragt „Das ist endgültig“. Rückblende (erst nach dem Finale): Zeitraffer
/// der Tatmatrix mit dem Licht im Stromausfall (B-04). Was jede Szene auf der
/// Karte zeigt (Figuren, Hotspots, Licht, Sicht, Glanz, Kamera), kommt aus
/// [WeltSzene]; hier bleiben der geführte Weg, Vorschlag, Gespräch und
/// Rückblende.
L get _de => oberflaeche;

class PartyKartenSession extends WeltSzene with NebenbeiSzene, MoebelgriffeSzene, TiereSzene implements GefuehrteSzene, SzenenGespraech, SzenenRegie {
  PartyKartenSession(this.sitzung, {this.rueckblendeModus = false, this.zeitraffer = 25, bool mitRegie = false, this.zuschauer = false, super.klasse})
      : super(sitzung.daten, SitzungsKartenQuelle(sitzung)) {
    // Akten ohne Simulation erzählen ihre Rückblende nur (Text); es gibt keine Szene.
    if (rueckblendeModus && sitzung.hatRueckblende) {
      final rb = _rb = sitzung.rueckblende;
      if (mitRegie) regie = RueckblendeRegie(rb, zeitraffer: zeitraffer);
      zeit.value = _rb!.schritte.first;
    }
    if (!rueckblendeModus) besiedle(daten.szenario, samen: fnv32(daten.szenario.id), nachts: true);
    sitzung.addListener(zeigeFall);
    zeigeFall();
    zeigeWelt();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => zeigeWelt());
  }

  final PartySitzung sitzung;

  @override
  String get detektivGeschlecht => sitzung.detektivGeschlecht;

  /// Rückblende statt Ermittlung.
  final bool rueckblendeModus;

  /// Spielsekunden je echter Sekunde in der Rückblende.
  final double zeitraffer;

  /// Zuschauerkarte (Langer Abend M3, Erzähler-Gastgeber): Die Karte zeigt, was
  /// der Detektiv tut, nimmt aber keine Eingabe an und meldet das Ende eines
  /// Wegs nicht selbst; das tut das Gerät des Detektivs (ersatzweise der
  /// Gastgeber nach einer festen Frist).
  final bool zuschauer;

  /// Aktuelle Uhrzeit der Rückblende (für die Anzeige).
  final ValueNotifier<Uhrzeit?> zeit = ValueNotifier(null);

  /// Rückblende zu Ende?
  final ValueNotifier<bool> fertig = ValueNotifier(false);

  late final Timer _timer;
  Rueckblende? _rb;
  RueckblendeBild? _bild;
  double _rbSekunden = 0;

  /// Zeitlupe, Kamera und Wendepunkte der Rückblende; `null`: gleichmäßiger Zeitraffer.
  RueckblendeRegie? regie;

  /// Stand der Vorführung (0 bis 1) für die Zeitleiste.
  final ValueNotifier<double> fortschritt = ValueNotifier(0);

  /// Echte Sekunden, bei denen die Vorführung nach dem letzten Sprung steht.
  double _rbAb = 0;

  /// Echte Zeit seit dem Start der Rückblende: Unter Last fallen Ticks aus,
  /// der Zeitraffer folgt trotzdem der Uhr.
  final Stopwatch _uhr = Stopwatch();

  /// Ersatz für die Wanduhr der Rückblende (Sekunden seit dem Start), damit
  /// Tests Bild für Bild prüfen können.
  @visibleForTesting
  double Function()? testUhr;
  KartenAktion? _aktion;
  int? _aktionsNummer;

  /// Ein Abstecher, zu dem es keinen begehbaren Weg gibt: die Erkundung läuft
  /// dann ohne Laufweg weiter (nie eine blockierte Würfelbühne).
  bool _abstecherOhneWeg = false;

  /// Ziel des laufenden Wegs in Kachelkoordinaten (für die Kamera).
  Offset? _aktionsZiel;

  final ValueNotifier<double> aktionsFortschritt = ValueNotifier(0);
  final ValueNotifier<bool> aktionsFehler = ValueNotifier(false);

  /// Lesbarer Laufplan für Kartenansicht und Geometrie-/Pfadgleichheitsbelege.
  KartenAktion? get kartenAktion => _aktion;

  @override
  bool get eingabeGesperrt => zuschauer || rueckblendeModus || sitzung.phase != PartyPhase.entscheidungen ||
      sitzung.zug != null || sitzung.vorschlag != null || sitzung.letzterFund != null || sitzung.gespraech != null || sitzung.folgenOffen;

  @override
  bool get haendeFrei => !eingabeGesperrt && !entsorgt;

  @override
  bool besetzt(int x, int y) => sitzung.karte.figuren.any((f) => f.x.floor() == x && f.y.floor() == y);

  @override
  String? get vorgemerkteOption => sitzung.zug == null ? sitzung.vorschlag?.option : null;

  /// Vor dem Losgehen zeigt die Kamera schon, wohin es geht, auch wenn man die
  /// Möglichkeit aus der Liste gewählt hat.
  @override
  Offset? get kameraBlick {
    final ziel = rueckblendeModus ? null : sitzung.karte.ziele[vorgemerkteOption];
    if (ziel == null) return null;
    if (ziel.person case final person?) {
      for (final f in sitzung.karte.figuren) {
        if (f.id == person) return Offset(f.x, f.y);
      }
      return null;
    }
    return Offset(ziel.x! + 0.5, ziel.y! + 0.5);
  }

  /// Position der Figur im laufenden Randgespräch (Kachelkoordinaten).
  Offset? get _gespraechsOrt {
    final g = sitzung.gespraech;
    if (g == null) return null;
    for (final f in sitzung.karte.figuren) {
      if (f.id == g.gespraech.figur) return Offset(f.x, f.y);
    }
    return null;
  }

  @override
  ({String npc, SzenenGeste geste})? get gespraechsGeste {
    final g = sitzung.gespraech;
    final npc = g == null ? null : sitzung.daten.npcKennung[g.gespraech.figur];
    if (g == null || npc == null) return null;
    final geste = switch (g.verlauf.last.geste) {
      'abwehr' => SzenenGeste.abwehr,
      'nachdenken' => SzenenGeste.nachdenken,
      _ => SzenenGeste.zuhoeren,
    };
    return (npc: npc, geste: geste);
  }

  /// Ruhiges Sprechtempo, aber nie länger, als man auf die Antwort wartet.
  @override
  ({int zeile, double dauer})? get gespraechsRede {
    final verlauf = sitzung.gespraech?.verlauf;
    if (verlauf == null || verlauf.isEmpty) return null;
    return (zeile: verlauf.length, dauer: (verlauf.last.figur.length * 0.045).clamp(1.2, 6.0));
  }

  @override
  SzenenPose? get figurenPose {
    if (sitzung.gespraech != null) return SzenenPose.befragen;
    final a = _aktion;
    if (a == null) return null;
    return a.geht ? SzenenPose.gehen : a.suchen ? SzenenPose.suchen : SzenenPose.befragen;
  }

  @override
  double get posenFortschritt => _aktion?.posenFortschritt ?? 0;

  @override
  Offset? get handlungsZiel {
    final ort = _gespraechsOrt;
    if (ort != null) return ort;
    final a = _aktion;
    if (a == null || a.geht) return null;
    return Offset(a.zielX, a.zielY);
  }

  void _synchronisiereAktion() {
    final z = sitzung.zug;
    if (rueckblendeModus || z == null || z.phase != RundenZugPhase.aktion) {
      _aktion = null;
      _aktionsNummer = null;
      _abstecherOhneWeg = false;
      return;
    }
    if (_aktionsNummer == z.aktion) return;
    _aktionsNummer = z.aktion;
    stehAuf();
    final ziel = sitzung.karte.ziele[z.option];
    double zx = detektivX, zy = detektivY;
    String? raum = raster.roomAtPos(detektivX, detektivY)?.id;
    final ort = z.istAbstecher ? sitzung.abstecherLaufend : null;
    final stelle = ort == null ? null : sitzung.kanon.graph.orte[ort.ort];
    if (stelle != null) {
      // Erkundung: der sichtbare Weg führt zum Ort des Abstechers.
      zx = stelle.x;
      zy = stelle.y;
      raum = stelle.raum;
    } else if (ziel != null) {
      raum = ziel.raum;
      if (ziel.person case final person?) {
        final f = sitzung.karte.figuren.firstWhere((f) => f.id == person);
        zx = f.x;
        zy = f.y;
      } else {
        zx = ziel.x! + 0.5;
        zy = ziel.y! + 0.5;
      }
    }
    _aktion = raum == null ? null : KartenAktion.planen(
      raster: raster, startX: detektivX, startY: detektivY, facing: detektivBlick,
      zielX: zx, zielY: zy, raum: raum, suchen: z.suche, umweg: z.ruf == Tischruf.umweg,
      personen: [for (final f in sitzung.karte.figuren) (f.x, f.y)],
      tempo: tempoFaktor,
    );
    _aktionsZiel = Offset(zx, zy);
    _abstecherOhneWeg = z.istAbstecher && _aktion == null;
    aktionsFehler.value = _aktion == null && !z.istAbstecher;
    aktionsFortschritt.value = 0;
    if (bewegungReduziert) _aktion?.abkuerzen();
  }

  @override
  void szenenSchritt(double sekunden) {
    if (entsorgt) return;
    // Rückblende: jedes Frame ein Bild, damit die Figuren auf ihren Linien
    // bleiben (der 100-ms-Takt allein ist bei Zeitraffer 25 zu grob).
    if (_rb != null) {
      zeigeWelt();
      return;
    }
    tiereSchritt(sekunden);
    _synchronisiereAktion();
    final a = _aktion;
    final nr = _aktionsNummer;
    if (a == null && nr != null && _abstecherOhneWeg) {
      if (!zuschauer) sitzung.aktionFertig(nr);
      return;
    }
    if (a == null || nr == null) return;
    a.schritt(sekunden);
    detektivX = a.x;
    detektivY = a.y;
    detektivBlick = a.facing;
    aktionsFortschritt.value = a.fortschritt;
    zeigeWelt();
    if (a.fertig && !zuschauer) sitzung.aktionFertig(nr);
  }

  /// Bewusste Abkürzung, nie ein versteckter E2E-/Zeitgeber-Automatismus.
  ///
  /// Solange der Ort noch entsteht ([ohneBild]), ruht die Szene. Dann endet sie sofort, statt den Tipp liegen zu lassen.
  void aktionAbkuerzen({bool ohneBild = false}) {
    if (ohneBild) _synchronisiereAktion();
    _aktion?.abkuerzen();
    if (ohneBild) szenenSchritt(0.25);
  }

  /// Rückblende von vorn.
  void neuStarten() => springe(0);

  /// Springt zum Anteil [anteil] (0 bis 1) der Vorführung; mit [halten] bleibt
  /// das Bild stehen, bis der nächste Sprung ohne [halten] kommt.
  void springe(double anteil, {bool halten = false}) {
    final rb = _rb;
    if (rb == null || entsorgt) return;
    final gesamt = regie?.gesamt ?? rb.schritte.last.minus(rb.schritte.first) / zeitraffer;
    _rbAb = anteil.clamp(0.0, 1.0) * gesamt - (testUhr?.call() ?? 0);
    _uhr.reset();
    _haelt = halten;
    halten || _wartet ? _uhr.stop() : _uhr.start();
    if (anteil < 1) fertig.value = false;
    zeigeWelt();
  }

  bool _haelt = false;

  /// Solange der Ort noch hinter dem Vorhang entsteht, steht die Vorführung.
  bool get wartet => _wartet;
  bool _wartet = false;
  set wartet(bool wert) {
    if (wert == _wartet || entsorgt) return;
    _wartet = wert;
    wert || _haelt ? _uhr.stop() : _uhr.start();
  }

  // ---------------------------------------------------------------------------
  // WeltSzene: was diese Szene zeigt

  @override
  bool get zeigtErmittlung => !rueckblendeModus;

  @override
  Offset? get laufZiel => _aktionsZiel;

  @override
  String get detektivName => sitzung.personAmTisch('detective');

  @override
  bool get detektivGeht => _aktion?.geht ?? false;

  @override
  List<Offset> get laufWeg => [for (final (x, y) in _aktion?.restWeg ?? const <(double, double)>[]) Offset(x, y)];

  @override
  ChannelView? get detektivKanal {
    final a = _aktion;
    if (a == null || a.geht) return null;
    return ChannelView(kind: a.suchen ? 'search' : 'talk', target: sitzung.zug?.option ?? sitzung.zug?.id ?? 'auftakt', progress: posenFortschritt);
  }

  @override
  bool sprichtMit(String figur) =>
      figurenPose == SzenenPose.befragen &&
      (sitzung.karte.ziele[sitzung.zug?.option]?.person == figur || sitzung.gespraech?.gespraech.figur == figur);

  @override
  void vorDemZeigen() {
    _synchronisiereAktion();
    // Im Gespräch sieht der Detektiv die Person an.
    final ort = _aktion == null ? _gespraechsOrt : null;
    if (ort != null && (ort.dx - detektivX).abs() + (ort.dy - detektivY).abs() > 0.01) {
      detektivBlick = math.atan2(ort.dy - detektivY, ort.dx - detektivX);
    }
  }

  /// Rückblende: die Personen der Tatmatrix zur Uhr des Zeitraffers, sonst
  /// alle an ihren Ermittlungsorten.
  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() {
    final rb = _rb;
    if (rb == null) return super.figurenAnsicht();
    final dauer = rb.schritte.last.minus(rb.schritte.first).toDouble();
    if (!_uhr.isRunning && !_haelt && !_wartet) _uhr.start();
    final echt = _rbAb + (testUhr?.call() ?? _uhr.elapsedMicroseconds / 1e6);
    final r = regie;
    _rbSekunden = math.min(dauer, r == null ? echt * zeitraffer : r.zeitZu(echt));
    fortschritt.value = (echt / (r?.gesamt ?? dauer / zeitraffer)).clamp(0.0, 1.0);
    if (_rbSekunden >= dauer) fertig.value = true;
    // Die Uhr zeigt ganze Sekunden; die Figuren stehen auf dem Bruchteil.
    final ganz = _rbSekunden.floor();
    final t = rb.schritte.first.plus(ganz);
    if (zeit.value != t) zeit.value = t;
    sitzung.rueckblendeZeit = t;
    final b = _bild = rb.bild(t, bruch: _rbSekunden - ganz);
    final gehend = <String>{};
    for (final e in b.personen.entries) {
      if (e.value.bewegtSich) {
        if (sitzung.daten.npcKennung[e.key] case final id?) gehend.add(id);
      }
    }
    return (
      npcs: [
        for (final e in b.personen.entries)
          if (sitzung.daten.npcKennung[e.key] case final id?) NpcView(id: id, x: e.value.x, y: e.value.y, alive: true),
      ],
      gehend: gehend,
    );
  }

  // ---------------------------------------------------------------------------
  // GameSession

  @override
  void move(double x, double y, double facing) {
    if (eingabeGesperrt || entsorgt || !x.isFinite || !y.isFinite || !facing.isFinite) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
  }

  @override
  void send(Command command) {
    if (eingabeGesperrt || command is! Interact) return;
    final kennung = sitzung.daten.kanonKennung[command.target] ?? command.target;
    if (sitzung.laufendeEntscheidung != null && kartenZustand.ansprechbar[kennung] != null) {
      sitzung.schlageVorAn(kennung);
    } else if (!sitzung.randgespraechBeginnen(kennung)) {
      sitzung.schlageVorAn(kennung);
    }
  }

  @override
  Future<void> dispose() async {
    if (entsorgt) return;
    sitzung.removeListener(zeigeFall);
    _timer.cancel();
    aktionsFortschritt.dispose();
    aktionsFehler.dispose();
    zeit.dispose();
    fertig.dispose();
    fortschritt.dispose();
    await super.dispose();
  }

  // ---------------------------------------------------------------------------
  // SzenenErweiterung

  @override
  String? npcAktion(String npcId) {
    if (eingabeGesperrt) return null;
    final kanon = sitzung.daten.kanonKennung[npcId];
    if (sitzung.laufendeEntscheidung != null) {
      final art = kartenZustand.ansprechbar[kanon];
      if (art != null) return sitzung.ui('ui.karte.aktion.${art.name}');
    }
    // Unbesetzte Zeugen lassen sich am Rande ansprechen (Gespräche mit Wahl).
    if (kanon != null && sitzung.randgespraechMoeglich(kanon)) return _de.gespraech_ansprechen;
    return null;
  }

  @override
  bool npcUntersuchen(String npcId) => !eingabeGesperrt && kartenZustand.ansprechbar[sitzung.daten.kanonKennung[npcId]] == ZielArt.gegenstand;

  @override
  String? hotspotAktion(String hotspotId) {
    if (eingabeGesperrt) return null;
    final art = kartenZustand.offen[hotspotId];
    return art == null ? null : sitzung.ui('ui.karte.aktion.${art.name}');
  }

  /// Rückblende: Licht im Stromausfall (B-04), sonst das Licht der Ermittlung.
  @override
  SzenenLicht? get licht {
    final b = _bild;
    if (!rueckblendeModus || b == null) return super.licht;
    final strom = b.helleRaeume.contains('thekensaal');
    return SzenenLicht(
      dunkel: strom ? 0.66 : 0.85,
      wandlampen: strom,
      taschenlampe: false,
      helleRaeume: const {},
      punkte: [
        if (strom) ...dekoKerzen,
        for (final l in b.lichter)
          SzenenLichtpunkt(l.x, l.y, radius: math.max(0.8, l.radius), farbe: WeltSzene.lichtFarbe(l.farbe), flackern: l.flackern),
      ],
    );
  }

  @override
  double? hervorhebung(String npcId) {
    final rb = _rb;
    if (rb == null) return null;
    return rb.hervorgehoben.contains(sitzung.daten.kanonKennung[npcId]) ? 1 : 0;
  }

  @override
  bool get exakteFiguren => _rb != null;

  @override
  Offset? get kamera {
    final b = _bild;
    if (!rueckblendeModus || b == null) return null;
    final p = b.personen[_rb!.pfad];
    if (p == null) return null;
    final ort = Offset(p.x, p.y);
    // In der Zeitlupe stehen beide Hauptfiguren im Bild, wenn sie nah beieinander sind.
    final o = naehe <= 0 ? null : b.personen[_opfer];
    if (o == null) return ort;
    final paar = Offset(o.x, o.y), weg = (paar - ort).distance;
    return Offset.lerp(ort, paar, 0.5 * naehe * (1 - ((weg - 5) / 4).clamp(0.0, 1.0)))!;
  }

  // ---------------------------------------------------------------------------
  // SzenenRegie: Haltung, Sprechblasen und Wucht der Rückblende

  late final String? _opfer = _rb?.hervorgehoben.where((p) => p != _rb!.pfad).firstOrNull;

  @override
  double get naehe => regie?.naehe(_rbSekunden) ?? 0;

  @override
  Koerperhaltung haltungVon(String npcId) {
    if (regie == null) return Koerperhaltung.steht;
    final z = _bild?.personen[sitzung.daten.kanonKennung[npcId]];
    return switch (z?.haltung) {
      _ when z?.tempo == 'faellt' => Koerperhaltung.liegt,
      'liegt' => Koerperhaltung.liegt,
      'kauert' || 'sitzt' => Koerperhaltung.geduckt,
      _ => Koerperhaltung.steht,
    };
  }

  @override
  Set<String> get sprechende => {for (final p in regie?.sprechende(_rbSekunden) ?? const <String>{}) ?sitzung.daten.npcKennung[p]};

  @override
  ({Offset ort, double alter, bool funken})? get wucht {
    final r = regie, rb = _rb;
    if (r == null || rb == null) return null;
    final schlag = r.seit(RueckblendeMoment.schlag, _rbSekunden);
    if (schlag != null && schlag < RegieZeichen.wuchtDauer) {
      final p = _bild?.personen[_opfer];
      return p == null ? null : (ort: Offset(p.x, p.y), alter: schlag, funken: false);
    }
    final knall = r.seit(RueckblendeMoment.stromAus, _rbSekunden);
    final o = rb.kanon.graph.orte['hinter_theke_ost'];
    if (knall != null && knall < RegieZeichen.wuchtDauer && o != null) return (ort: Offset(o.x, o.y), alter: knall, funken: true);
    return null;
  }
}
