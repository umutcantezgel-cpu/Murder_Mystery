import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show Offset;

import 'package:mordakte_core/mordakte_core.dart' hide Abschnitt;

import '../game/scene/figure_painter.dart' show fnv32;
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart';
import '../klang/klang.dart';
import '../klang/quellen.dart';
import '../klang/stadtklang.dart';
import '../klang/szenenstimmen.dart';
import '../l10n/sprache.dart';
import 'auftrag.dart';
import 'passanten.dart';
import 'strassenszene.dart';

export 'strassenszene.dart' show Aufnahme;

/// Die Altstadt während eines Auftrags: Jemand geht seiner Wege, andere auch,
/// und der Detektiv bleibt dran. Die Regeln stehen in [Beschattung].
class StrassenKarte extends Strassenszene implements SzenenVerfolgung {
  StrassenKarte(super.daten, this.auftrag, {this.abschnittNr = 0, this._film = 12, this._umgezogen = false, List<Aufnahme>? aufnahmen, this.onEnde, this.onHinweis, this.stimmen})
    : aufnahmen = aufnahmen ?? [] {
    welt = bevoelkere([abschnitt.ziel, ...abschnitt.personen, ..._passanten]);
    Klangquellen.instanz.lebendes = _laute;
    _beginne();
  }

  final Beschattungsauftrag auftrag;

  /// Das Stück der Straße, das gerade läuft.
  final int abschnittNr;
  Abschnitt get abschnitt => auftrag.abschnitte[abschnittNr];

  final void Function(SchleichEnde ende)? onEnde;

  /// Etwas, das kurz im Bild stehen soll.
  final void Function(String text)? onHinweis;

  /// Was Leute vor sich hin sagen, ist zu hören: leiser von fern, von der Seite, auf der sie stehen.
  final Szenenstimmen? stimmen;

  @override
  late final ScenarioDef welt;
  @override
  late Beschattung gang;

  /// Alle Bilder des Auftrags, auch die aus früheren Abschnitten.
  final List<Aufnahme> aufnahmen;

  /// Wie oft die Person stutzte, und wie oft es ganz schiefging.
  int stutzer = 0, fehler = 0;
  double _vorher = 0;
  double get sekunden => _vorher + gang.zeit;

  late final (double, double)? _hin = platz(abschnitt.hin);
  bool _spult = false;

  @override
  Map<String, String> get gegenden => auftrag.gegenden;

  @override
  String get zeit => abschnitt.zeit ?? auftrag.zeit;
  String get wetter => abschnitt.wetter ?? auftrag.wetter;

  /// Wie die Straße gerade klingt.
  late final String lage = Stadtklang.lage(zeit: zeit, wetter: wetter);
  Iterable<(String, double, double)> _laute() => Stadtklang.laute(const [], x: detektivX, lage: lage);

  @override
  Future<void> dispose() {
    if (Klangquellen.instanz.lebendes == _laute) Klangquellen.instanz.lebendes = null;
    if (_redner != null) Klang.instanz.rufStopp();
    return super.dispose();
  }

  // --- Ablauf --------------------------------------------------------------------

  @override
  Map<String, Laeufer> leute = const {};

  void _beginne({double ab = 0, (double, double)? bei, (double, double)? zielBei}) {
    leute = {
      abschnitt.ziel.id: laeufer(abschnitt.ziel, bei: zielBei),
      for (final p in abschnitt.personen) p.id: laeufer(p),
      for (final p in _passanten) p.id: laeufer(p),
    };
    final ziel = leute[abschnitt.ziel.id]!;
    gang = Beschattung(
      raster,
      ziel: ziel,
      andere: [for (final l in leute.values) if (!identical(l, ziel)) l],
      glas: glas,
      // Nach jedem Fehler ein wenig leichter: Hängen bleiben soll niemand.
      verlustweite: abschnitt.verlustweite + math.min(fehler, 4),
      nachsicht: abschnitt.nachsicht * (1 + 0.35 * math.min(fehler, 4)),
      film: _film,
      art: abschnitt.art,
      onEnde: _ende,
      onStutzt: () {
        if (_spult) return;
        stutzer++;
        Klang.instanz.spiele('blatt', laut: 0.5, tonhoehe: 1.25);
        melde();
      },
    );
    gang.umgezogen = _umgezogen;
    enttarne();
    var (x, y) = bei ?? platz(abschnitt.start) ?? (detektivX, detektivY);
    if (ab > 0) {
      _spult = true;
      gang.spuleVor(ab);
      _spult = false;
      // Wer die Person verloren hat, war oft schon an der letzten Ecke zu weit weg. Dann fängt
      // man gleich hinter ihr an, sonst wäre sie sofort wieder fort.
      if (gang.hinterIhr case final h? when gang.guete(ziel, x, y) < 2) (x, y) = h;
    }
    _abZeit = gang.zeit;
    final hin = math.atan2(ziel.y - y, ziel.x - x);
    stelleDetektiv(x, y, facing: abschnitt.art == AbschnittArt.folgen ? hin : hin + math.pi);
    gang.blickDetektiv = detektivBlick;
    schleiche(gang);
    zeigeFall();
  }

  int _film;
  @override
  int get film => gang.film;

  /// Mantel und Hut sind schon getauscht (gilt für den ganzen Auftrag).
  bool _umgezogen;
  bool get umgezogen => _umgezogen;

  void _ende(SchleichEnde e) {
    still = true;
    hebeKamera(false);
    if (e != SchleichEnde.gelungen) fehler++;
    melde();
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
      still = false;
      _beginne(ab: ab, bei: ab > 0 ? bei : null);
      if (gang.ziel.da) warteAufSpieler();
    } else {
      // Wer einem folgt, taucht einfach wieder auf, wo man eben noch war.
      final bei = (detektivX, detektivY), hinten = gang.hinterIhm;
      _vorher += gang.zeit;
      gang.dispose();
      still = false;
      _beginne(bei: bei, zielBei: hinten);
    }
    melde();
  }

  // --- Kamera --------------------------------------------------------------------

  /// Stelle im Bild, an der die beschattete Person gerade steht; `null`: nicht zu sehen.
  @override
  Offset? get zielImBild => gang.ziel.zuSehen && gang.imBlick ? imBild(gang.ziel) : null;

  /// Beim Entdecken: in welchen Gegenden die Person schon gut zu sehen war.
  static const belegeNoetig = 3;
  Set<String> get belegt => {
    for (final a in aufnahmen)
      if (a.abschnitt == abschnittNr && (a.leute[abschnitt.ziel.id] ?? 0) >= 2) a.ort,
  };

  /// Geschieht gerade etwas vor den Augen des Detektivs, von dem noch ein gutes Bild fehlt?
  bool get lohntBild => _lohnt;
  bool _lohnt = false;
  final Set<String> _angesagt = {};

  void _pruefeAugenblick() {
    String? was;
    if (gang.film > 0) {
      for (final l in leute.values) {
        final m = l.moment;
        if (m == null || gang.guete(l, detektivX, detektivY) < 1) continue;
        if (!aufnahmen.any((a) => (a.augenblicke[m] ?? 0) >= 2)) was = m;
      }
    }
    if ((was != null) == _lohnt) return;
    _lohnt = was != null;
    if (was != null && _angesagt.add(was)) {
      Klang.instanz.spiele('nadelstich', laut: 0.6, tonhoehe: 1.2);
      onHinweis?.call(oberflaeche.beschattung_jetzt_bild);
    }
    melde();
  }

  /// Drückt ab. `null`: Der Film ist voll.
  @override
  Aufnahme? loeseAus(ui.Rect rahmen) {
    if (!sucher || !gang.belichte()) return null;
    final leute = imRahmen(rahmen);
    final a = Aufnahme(
      nr: aufnahmen.length + 1,
      ort: gegend(gang.ziel.zuSehen && leute.containsKey(gang.ziel.id) ? (gang.ziel.x, gang.ziel.y) : (detektivX, detektivY)),
      leute: leute,
      augenblicke: {
        for (final MapEntry(key: id, value: g) in leute.entries) ?this.leute[id]?.moment: g,
      },
      sekunde: sekunden,
      abschnitt: abschnittNr,
    );
    aufnahmen.add(a);
    _film = gang.film;
    if (abschnitt.art == AbschnittArt.entdecken && belegt.length >= belegeNoetig) gang.rufe(abschnitt.ziel.folgtBis ?? '');
    melde();
    return a;
  }

  // --- Umziehen, fragen ------------------------------------------------------------

  bool get kannUmziehen => !still && gang.kannUmziehen;

  void ziehDichUm() {
    if (!kannUmziehen) return;
    gang.ziehDichUm();
    _umgezogen = true;
    Klang.instanz.spiele('schublade', laut: 0.5, tonhoehe: 0.9);
    melde();
  }

  static const _andererMantel = LookDef(coat: '#3c4a5c', skin: '#d9a983', hair: '#4a3222', hat: 'cap', clothing: 'Dunkelblaue Regenjacke, graue Hose', feature: 'Brille');

  @override
  LookDef? get detektivAussehen => _umgezogen ? _andererMantel : super.detektivAussehen;

  /// Darf man gerade jemanden nach dem Weg fragen?
  bool get darfFragen => !still && gang.kalt > 0.12 && gang.gefragt < Beschattung.hoechstensGefragt && gang.ziel.da;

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
    melde();
  }

  // --- Leute ----------------------------------------------------------------------

  late final List<Strassenperson> _passanten = Passanten.erzeuge(
    '${auftrag.id}/$abschnittNr',
    anzahl: abschnitt.passanten ?? 9,
    regen: wetter == 'rain',
    orte: daten.kanon.graph.orte.keys,
  );

  late final Map<String, String> _namen = {for (final p in [abschnitt.ziel, ...abschnitt.personen]) p.id: p.name};
  @override
  String? nameVon(String id) => _namen[id];

  @override
  double sichtbarkeit(String npcId) {
    final l = leute[npcId];
    if (l == null || !l.zuSehen) return 0;
    return identical(l, gang.ziel) ? gang.sicht : 1;
  }

  @override
  List<Offset> get hinterHaeusern => [if (gang.ziel.zuSehen && gang.imBlick) Offset(gang.ziel.x, gang.ziel.y)];

  /// Wer auf die Person klickt, bleibt mit gutem Abstand an ihr dran.
  @override
  Verfolgung? get verfolgung {
    final z = gang.ziel;
    if (still || abschnitt.art != AbschnittArt.folgen || !z.da || z.imHaus || z.fertig) return null;
    return (id: z.id, x: z.x, y: z.y, abstand: 7, tempo: z.tempo);
  }

  /// Beim allerersten Mal geht es erst los, wenn man sich rührt: Niemand soll die Person
  /// verlieren, während er noch liest, wie man ihr folgt.
  void warteAufSpieler() {
    _wartetBei = (detektivX, detektivY);
    gang.angehalten = true;
  }

  (double, double)? _wartetBei;

  @override
  void verfolge() {
    if (_wartetBei == null) return;
    _wartetBei = null;
    if (!still) gang.angehalten = false;
  }

  /// Zu Beginn zeigt ein Zeichen, um wen es geht, und später, wo sie steckt, sobald man
  /// sie aus den Augen verliert.
  @override
  List<Wegzeichen> get wegzeichen => switch (verfolgung) {
    final v? when gang.zeit - _abZeit < 7 || !gang.imBlick && gang.kalt > 0.06 => [Wegzeichen(v.id, v.x, v.y, Handlungsbild.folgen)],
    _ => const [],
  };
  double _abZeit = 0;

  /// Tarnplätze in der Nähe funkeln, solange man noch keinen nutzt.
  @override
  List<SzenenGlanzPunkt> get glanzpunkte => still || sucher || tarnung != null
      ? const []
      : [
          for (final MapEntry(key: (x, y), value: d) in _dinge.entries)
            if (dist(x + 0.5, y + 0.5, detektivX, detektivY) < 2.6) SzenenGlanzPunkt('tarnung:${d.id}', x + 0.5, y + 0.5),
        ];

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
  ({String name, String aktion})? dingAktion(int x, int y) {
    final d = still || sucher || tarnung != null ? null : _dinge[(x, y)];
    if (d == null) return null;
    final l = oberflaeche;
    return (name: d.name, aktion: d.art == 'zeitung' ? l.beschattung_zeitung : (d.art == 'uhr' ? l.beschattung_warten : l.beschattung_umsehen));
  }

  @override
  void benutzeDing(int x, int y) {
    if (still || entsorgt || sucher) return;
    if (_dinge[(x, y)] case final d?) tarne(d.art);
  }

  @override
  void send(Command command) {
    if (still || entsorgt || command is! Interact) return;
    if (leute.containsKey(command.target)) _frage(command.target);
  }

  @override
  String? npcAktion(String npcId) => darfFragen && npcId != gang.ziel.id ? oberflaeche.beschattung_fragen : null;

  @override
  void szenenSchritt(double sekunden) {
    if (entsorgt || still) return;
    gang.blickDetektiv = detektivBlick;
    if (_wartetBei case (final x, final y) when sucher || tarnung != null || dist(x, y, detektivX, detektivY) > 0.3) verfolge();
    _pruefeAugenblick();
    if (abschnitt.art == AbschnittArt.fuehren && gang.ziel.folgt) {
      if (_hin case final h? when gang.imBlick && dist(h.$1, h.$2, detektivX, detektivY) < 1.7 && dist(h.$1, h.$2, gang.ziel.x, gang.ziel.y) < 9) gang.rufe(abschnitt.ziel.folgtBis ?? '');
    }
    ({String wer, String text})? neu;
    Laeufer? redner;
    for (final p in [abschnitt.ziel, ...abschnitt.personen]) {
      final l = leute[p.id];
      if (l?.sagt case final s? when l!.zuSehen && dist(l.x, l.y, detektivX, detektivY) < 9 && (!identical(l, gang.ziel) || gang.imBlick)) (neu, redner) = ((wer: p.name, text: s), l);
    }
    if (redner != null) _hoere(redner);
    if (neu == rede.value) return;
    rede.value = neu;
    if (redner != null) _sage(redner, neu!.text);
  }

  // --- Stimmen -------------------------------------------------------------------

  Laeufer? _redner;

  double _laut(Laeufer l) => math.pow(math.max(0, 1 - dist(l.x, l.y, detektivX, detektivY) / 12), 0.7).toDouble();

  /// Rechts auf dem Schirm liegt, was nach x wächst und nach y fällt.
  double _lage(Laeufer l) => (((l.x - detektivX) - (l.y - detektivY)) / 9).clamp(-0.8, 0.8);

  void _sage(Laeufer l, String text) {
    final daten = stimmen?.daten(l.id, text);
    if (daten == null) return;
    _redner = l;
    unawaited(Klang.instanz.ruf('beschattung/${l.id}/${text.hashCode}', daten, laut: _laut(l), lage: _lage(l)));
  }

  /// Er geht weiter, während er spricht, und man selbst auch.
  void _hoere(Laeufer l) {
    if (identical(l, _redner)) Klang.instanz.rufStellen(_laut(l), _lage(l));
  }
}
