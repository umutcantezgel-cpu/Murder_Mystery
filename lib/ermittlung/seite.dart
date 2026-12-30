import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' hide Fakt, Ziel;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../game/game_view.dart';
import '../game/schleich_plan.dart';
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../geschichte/abzeichen.dart';
import '../geschichte/ankunft/ankunft.dart';
import '../geschichte/ankunft/stand.dart' show Ankunftsbild;
import '../geschichte/auftakt/auftakt.dart';
import '../geschichte/kartei.dart';
import '../geschichte/wege.dart';
import '../geschichte/nachtradio.dart';
import '../geraet/stimmen_anzeige.dart';
import '../geraet/stimmlager.dart';
import '../handgriffe/handgriff_szene.dart';
import '../handgriffe/lausch_tafel.dart';
import '../handgriffe/raetsel_szene.dart';
import '../handgriffe/rahmen.dart' show HandgriffAuflage;
import '../klang/geschichte.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../party/erzaehler_szene.dart' show Titelkarte;
import '../party/szenen_tasten.dart';
import '../rueckwaerts/nacht.dart' show Nachttisch;
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import '../vierhaendig/fenster.dart';
import '../vierhaendig/haende.dart';
import 'bausteine.dart';
import 'block.dart';
import 'entscheidung.dart';
import 'fenster.dart';
import 'fundstelle.dart';
import 'gemeinsam/abgleich.dart' show Nachricht;
import 'gemeinsam/runde.dart';
import 'gemeinsam/szenen.dart';
import 'gemeinsam/teile.dart';
import 'gespraech.dart';
import 'kapitel.dart';
import 'kapitelende.dart';
import 'karte.dart';
import 'laden.dart';
import 'lampe.dart';
import 'rueckblick.dart';
import 'siegel.dart';
import 'stand.dart';
import 'taten.dart' show schlaeftFest;
import 'verhoer.dart';
import 'weiter.dart';
import 'wohin.dart';
import 'wand.dart';

/// Ein langes Ermittlungskapitel (Route `/ermittlung/<akte>/<nr>`).
class ErmittlungSeite extends StatefulWidget {
  const ErmittlungSeite({super.key, required this.kapitel});

  /// Kennung, etwa `ravensmoor_01`.
  final String kapitel;

  @override
  State<ErmittlungSeite> createState() => _ErmittlungSeiteState();
}

class _ErmittlungSeiteState extends State<ErmittlungSeite> with FolgtRunde {
  @override
  String get rundenId => widget.kapitel;

  @override
  Widget build(BuildContext context) => _Laden(key: ValueKey(lauf), kapitel: widget.kapitel, runde: runde);
}

class _Laden extends StatefulWidget {
  const _Laden({super.key, required this.kapitel, required this.runde});
  final String kapitel;
  final Ermittlungsrunde? runde;

  @override
  State<_Laden> createState() => _LadenState();
}

class _LadenState extends State<_Laden> {
  late Future<GeladenesKapitel> _geladen = _lade();

  Future<GeladenesKapitel> _lade() async {
    final mitgenommen = widget.runde?.kapitel?.mitgenommen ?? context.read<MetaStore>().mitgenommen;
    return (await Ermittlungen.verzeichnis()).lade(widget.kapitel, mitgenommen: mitgenommen);
  }

  void _raus() => context.go(Routes.detektei);

  /// Vor dem allerersten Kapitel läuft der Auftakt zum Selberspielen, vor dem ersten Kapitel eines Falls die Ankunft. Beide
  /// haben den Vorspann dann schon erzählt.
  late bool _auftakt = widget.runde == null && context.read<MetaStore>().ermittlungsStand(widget.kapitel) == null;
  bool _erzaehlt = false;

  Ankunftsbild? _bild;

  void _angekommen() => setState(() {
    _auftakt = false;
    _erzaehlt = true;
  });

  Widget _inhalt(GeladenesKapitel g) {
    if (!_auftakt) return _Spiel(g, runde: widget.runde, erzaehlt: _erzaehlt);
    final k = g.kapitel, look = detektivAussehen(context.read<MetaStore>());
    if (Auftakt.passt(context, k)) return Auftakt(kapitel: k, look: look, onRaus: _raus, onFertig: _angekommen);
    if (_bild ??= Ankunft.zu(context, k, look) case final bild?) {
      return Ankunft(kapitel: k, bild: bild, name: (wer) => sprecherIn(k, g.daten, wer)?.name, onRaus: _raus, onFertig: _angekommen);
    }
    return _Spiel(g, runde: widget.runde, erzaehlt: _erzaehlt);
  }

  static Widget _kulisse(Kapitel k, Widget child) {
    final (:akte, :bild) = titelkulisse(k);
    return MKulisse(akte: akte, bild: bild, child: child);
  }

  /// Bilder, Farben und Titelschrift: Ein Kapitel auf einer eigenen Karte (Paris, Tauwetter) gehört weiter zu seiner Akte.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: FutureBuilder(
        future: _geladen,
        builder: (context, snap) => switch (snap.data) {
          final g? => AkteThema(akte: kulisseZu(g.kapitel), child: _kulisse(g.kapitel, _inhalt(g))),
          null => MZurueck(
            onZurueck: _raus,
            child: Wartebild(onZurueck: _raus, nochmal: snap.hasError && snap.connectionState == ConnectionState.done ? () => setState(() { _geladen = _lade(); }) : null),
          ),
        },
      ),
    );
  }
}

/// Was gerade zu lesen ist und was danach geschieht.
typedef _Szene = ({String? titel, String? marke, List<Zeile> zeilen, List<Fakt> neu, VoidCallback? danach, Mitspieler? von, VoidCallback? weg, Zeile? davor, bool lampe});

/// Eine Szene, die jemand anderes gerade erlebt, zum Mithören.
typedef _Mitgehoert = ({Mitspieler von, GelesenSzene szene, String titel, List<Fakt> neu});

class _Spiel extends StatefulWidget {
  const _Spiel(this.geladen, {this.runde, this.erzaehlt = false});
  final GeladenesKapitel geladen;

  /// Den Vorspann hat schon der [Auftakt] oder die [Ankunft] erzählt.
  final bool erzaehlt;

  /// Wer das Kapitel mitspielt; `null`, wenn man allein ermittelt.
  final Ermittlungsrunde? runde;

  @override
  State<_Spiel> createState() => _SpielState();
}

class _SpielState extends State<_Spiel> with WidgetsBindingObserver {
  late final MetaStore _meta = context.read<MetaStore>();
  late final Kapitel _k = widget.geladen.kapitel;
  PartyDaten get _daten => widget.geladen.daten;
  late final Ermittlungsrunde? _runde = widget.runde;
  late final RundenKapitel? _lauf = _runde?.kapitel;

  /// Der Stand der Runde liegt neben dem eigenen, damit keiner den anderen überschreibt.
  late final String _platz = _runde == null ? _k.id : rundenPlatz(_k.id);
  late final Json? _gespeichert = () {
    final j = _meta.ermittlungsStand(_platz);
    return _runde == null || (j?['runde'] as Map?)?['lauf'] == _lauf!.lauf ? j : null;
  }();

  /// Beim zweiten Mal zählt nicht mehr, wie man sich in diesem Kapitel damals entschieden hat.
  Set<String> get _merker => _meta.ermittlungFertig(_k.id) == null ? _meta.merker : _meta.merker.difference(_k.wahlMerker);
  late final ErmittlungsStand _stand = ErmittlungsStand(_k, gemeinsam: _lauf?.merker ?? _merker, mitgebracht: widget.geladen.mitgebracht, stand: _gespeichert);

  /// Die Stelle, an der es zwei braucht: allein mit jemandem aus dem Kapitel, in der Runde miteinander.
  late final Vierhaendig? _haende = switch (widget.geladen.haende) {
    null => null,
    (final stelle, final vorrat) => Vierhaendig(
      stelle: stelle,
      vorrat: vorrat,
      saat: Rng.hashString('${_k.id}:${_lauf?.lauf ?? ''}'),
      runde: _runde,
      helfer: () => _sprecher(stelle.hilft)?.name ?? '',
      lookVon: (id) => id == Nachttisch.oma ? _sprecher(stelle.hilft)?.look ?? const LookDef() : (id == _runde?.ich ? null : _runde?.wer(id)?.look) ?? _ich.look,
      onFertig: _haendeFertig,
    )..addListener(_haendeNeu),
  };
  late final ErmittlungsKarte _karte = ErmittlungsKarte(_daten, _stand, runde: _runde, haende: _haende?.stelle, onHaende: _packeAn, onZiel: _ziel, onDing: (e) {
    if (_fenster == null && _szene == null) _zeige(e);
  })..eigenesAussehen = detektivAussehen(_meta);
  final _fokus = FocusNode(debugLabel: 'Ermittlung');

  /// Die Knöpfe über der Karte: Zettel oder Bericht, Notizbuch, Wohin.
  final _kopfFokus = FocusNode(debugLabel: 'Ermittlung, Kopf', canRequestFocus: false, skipTraversal: true);
  late final Timer _uhr;
  Timer? _speichern;
  bool _wach = true;

  /// Offenes Fenster (über der Welt) und die laufende Szene (über dem Fenster).
  Widget Function()? _fenster;
  Kapitelszene _klang = Kapitelszene.erkunden;
  double _druck = 0;

  /// Die Stimmen des Kapitels; auf dem Handy kommen sie vielleicht erst nach.
  Kapitelstimme? _stimme;
  _Szene? _szene;
  int _szenenNr = 0;
  String? _spricht;

  /// Mit wem man zuletzt gesprochen hat; wartet bei einer Entscheidung auf die Antwort.
  String? _zuletzt;
  bool _fertig = false;

  /// Was man gerade tut (siehe [Mitspieler.tut]).
  String? _tut;

  /// Gespräche der anderen in Hörweite, der Reihe nach.
  final List<_Mitgehoert> _mitgehoert = [];

  /// Kurze Nachricht aus der Runde.
  ({String text, LookDef? look, int farbe, IconData? icon})? _zettel;
  Timer? _zettelZeit;
  bool _nochImBild = true;

  /// Die Folge des Nachtradios, die nach diesem Kapitel läuft.
  Radiofolge? _radio;

  /// Belauschen oder Folgen, solange es läuft.
  Schleichen? _gang;
  Timer? _gangEnde;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stand.addListener(_geaendert);
    if (_runde case final r?) {
      r
        ..addListener(_rundeNeu)
        ..verbinde(_stand, gespeichert: (_gespeichert?['runde'] as Map?)?.cast<String, Object?>())
        ..beiNachricht = _nachricht
        ..beiStand = _vonAnderen
        ..beiEntscheidung = _entschieden
        ..beiKommen = ((m) => _melde(L.of(context).gemeinsam_da(m.name), von: m))
        ..beiGehen = ((m) => _melde(L.of(context).gemeinsam_gegangen(m.name), von: m))
        ..beiZuruf = ((m, z) => _melde('${m.name}: ${zurufText(L.of(context), z)}', von: m));
      // Der eigene Platz soll sofort zu sehen sein, nicht erst beim ersten Schritt.
      _karte.meldePlatz();
    }
    _uhr = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_wach && !_fertig && ++_stand.sekunden % 20 == 0) _sichere();
      if (_wach) _zaehleStillstand();
      _zeigeHaende();
    });
    Stimmlager.instanz
      ..vorbereiten(_k.id, danach: widget.geladen.danach?.id)
      ..addListener(_holeStimme);
    unawaited(Radiofolge.laden().then((alle) => _radio = alle.where((f) => f.ab == _k.id).firstOrNull));
    final neu = _titelbild;
    if (neu) Kapitelton.kapitel();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _kurzAufStimme;
      if (!neu && mounted && !_rueckblick(danach: () => _erzaehleZuEnde(zu: true))) _erzaehleZuEnde();
    });
  }

  /// Das Kapitel beginnt mit seinem Titel, groß wie im Kino; danach der Vorspann.
  late bool _titelbild = !_stand.weiss('m_vorspann');

  /// Will man das Kapitel unter Siegel lösen? Das gibt es nur allein.
  late bool _siegel = _stand.mitSiegel;

  /// Der Vorspann wartet kurz auf seine Stimme, falls sie noch lädt. Über ein langsames Netz sind das
  /// mehrere Sekunden: Dann beginnt er ohne sie, und sie setzt mit der nächsten Zeile ein.
  late final Future<void> _ersteStimme = _holeStimme();
  Future<void> get _kurzAufStimme => _ersteStimme.timeout(const Duration(seconds: 1), onTimeout: () {});

  /// Der Vorspann ist bestellt; der Knopf zeigt es sofort.
  bool _beginnt = false;
  Future<void> _beginne() async {
    if (_beginnt) return;
    setState(() => _beginnt = true);
    await _kurzAufStimme;
    if (!mounted || !_titelbild) return;
    if (_siegel) _stand.merke(ErmittlungsStand.siegelMerkmal);
    setState(() => _titelbild = false);
    void vorspann() {
      _karte.trittEin();
      _zeige((zeilen: widget.erzaehlt ? const [] : _k.vorspann, neu: const []), danach: () => _stand.merke('m_vorspann'));
    }
    final lief = _rueckblick(danach: () {
      _schliesse();
      vorspann();
    });
    if (!lief) vorspann();
  }

  /// „Was bisher geschah“. Von selbst nur, wenn man allein spielt und lange weg war; ohne
  /// genug zu erzählen gar nicht.
  bool _rueckblick({required VoidCallback danach, bool vonSelbst = true}) {
    if (vonSelbst) {
      final zeit = _stand.weiss('m_vorspann') ? (_gespeichert?['zeit'] as num?)?.toInt() : _meta.ermittlungZuletzt?.millisecondsSinceEpoch;
      if (_runde != null || zeit == null || DateTime.now().millisecondsSinceEpoch - zeit < rueckblickNach.inMilliseconds) return false;
    }
    final bilder = rueckblickAus(_stand.notizbuch, kapitel: _k, sprecher: _sprecher);
    if (bilder.length < 3) return false;
    _oeffne(() => RueckblickFenster(
          titel: _k.titel,
          bilder: bilder,
          kulisse: kulisseZu(_k),
          ziel: _zielJetzt?.text,
          ich: _ich,
          onFertig: danach,
        ));
    return true;
  }

  bool _holt = false;

  /// Wie viele Sekunden man schon durch die Welt läuft, ohne dass etwas Neues dazukam. Dann schaut unter dem Zettel ein
  /// Umschlag mit Hilfe hervor.
  int _stillstand = 0, _bisher = 0;
  static const _stocktNach = 75;

  void _zaehleStillstand() {
    if (_stand.fortschritt != _bisher) {
      _bisher = _stand.fortschritt;
      if (_stillstand >= _stocktNach) setState(() {});
      _stillstand = 0;
    } else if (_fenster == null && _szene == null && _gang == null && !_titelbild && ++_stillstand == _stocktNach) {
      setState(() {});
      if (_hilfeLiegtBereit) Klang.instanz.spiele('zettel', laut: 0.5);
    }
  }

  /// Unter Siegel bleibt man mit seinem Rätsel allein, und wo der nächste Schritt schon dasteht, hilft kein Umschlag mehr.
  bool get _hilfeLiegtBereit {
    if (_stillstand < _stocktNach || _stand.siegelHeil) return false;
    final z = _stand.ziele.where((z) => !_stand.erreicht(z)).firstOrNull;
    return z != null && (_stand.mehrHilfe(z) || !_stand.gefuehrt(z));
  }

  /// Lädt die Stimmen, sobald sie da sind.
  Future<void> _holeStimme() async {
    if (_holt || (_stimme?.gibtEs ?? false)) return;
    _holt = true;
    final neu = await Kapitelstimme.laden(_k.id);
    _holt = false;
    if (!mounted) return neu.dispose();
    if (_stimme != null && !neu.gibtEs) return neu.dispose();
    final alt = _stimme;
    setState(() => _stimme = neu);
    alt?.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _karte.bewegungReduziert = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _wach = state == AppLifecycleState.resumed;
    if (!_wach) _sichere();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _uhr.cancel();
    _speichern?.cancel();
    _gangEnde?.cancel();
    _zettelZeit?.cancel();
    _nochImBild = false;
    if (_runde case final r?) {
      // Schlägt der Gastgeber schon das nächste Kapitel auf, gilt dieses hier als gelöst.
      if (_stand.geschafft) _abschliessen();
      r.removeListener(_rundeNeu);
      _sichere();
      r.trenne(_stand);
    }
    _sichere();
    _stand.removeListener(_geaendert);
    _haende?.dispose();
    _karte.dispose();
    _fokus.dispose();
    _kopfFokus.dispose();
    _stand.dispose();
    Stimmlager.instanz.removeListener(_holeStimme);
    _stimme?.dispose();
    super.dispose();
  }

  void _geaendert() {
    if (mounted) setState(() {});
    // Wer dabei war, als zwei die Seite fanden, hat sie danach auch.
    if (_stand.weiss(ErmittlungsStand.haendeMerkmal) && !_meta.haende.gefunden(_k.id)) _meta.haende.finde(_k.id, _haende?.tisch.antwort);
    _speichern?.cancel();
    _speichern = Timer(const Duration(milliseconds: 400), _sichere);
  }

  void _sichere() {
    if (_fertig) return;
    final r = _runde;
    if (r == null) return _meta.merkeErmittlung(_platz, {..._stand.alsJson(), 'zeit': DateTime.now().millisecondsSinceEpoch});
    if (r.abgleichStand case final a? when r.verbundenMit(_stand)) _meta.merkeErmittlung(_platz, {..._stand.alsJson(), 'runde': {...a, 'lauf': _lauf!.lauf}});
  }

  // --- Ablauf ------------------------------------------------------------------

  /// Die Stelle, die man gerade untersucht: So lange bleibt die Kamera nah dran.
  Stelle? _nah;

  void _halte() {
    if (_fenster == null && _szene == null) _nah = null;
    if (_szene == null) _rede(null);
    _karte.halte(still: _fenster != null || _szene != null || _titelbild, spricht: _spricht, stelle: _nah);
    _runde?.tut(_fenster != null ? _tut : (_szene != null ? 'liest' : null));
    // Erst nachsehen, ob es wirklich zurück auf die Karte geht: Oft folgt gleich die nächste Szene.
    if (_gefunden.isNotEmpty && _fenster == null && _szene == null) WidgetsBinding.instance.addPostFrameCallback((_) => _feiere());
  }

  /// Wer in der laufenden Szene gerade spricht: Reden andere miteinander, sieht man sie dabei.
  String? _redner;
  void _rede(Zeile? z) {
    final zeilen = _szene?.zeilen ?? const <Zeile>[];
    if (z != null && _hin != null && zeilen.indexWhere((s) => identical(s, z)) >= _hin!.ab) _gehHin();
    var leute = {for (final s in zeilen) if (s.wer case final w? when w != 'ich') w};
    // Wird nur erzählt, sieht man die, von denen erzählt wird.
    if (leute.isEmpty) leute = {for (final s in zeilen) ?_handeltVon(s.text)};
    _karte.rede(z?.wer, unter: _spricht == null && _nah == null ? leute : const {}, von: z == null || z.wer != null || leute.isEmpty ? null : _handeltVon(z.text));
    if (z?.wer != _redner && mounted) setState(() => _redner = z?.wer);
  }

  /// „Marlies legt den Stift hin.“ Wer am Anfang der Zeile steht, tut gerade etwas.
  String? _handeltVon(String text) => _stand.personen.keys.where((p) => switch (_sprecher(p)?.name) {
        null || '' => false,
        final name => text.startsWith(name) && !RegExp(r'^[\wäöüß]').hasMatch(text.substring(name.length)),
      }).firstOrNull;

  void _zeige(Ertrag e, {String? titel, String? marke, VoidCallback? danach, Mitspieler? von, VoidCallback? weg, Zeile? davor, bool lampe = false, Platz? hin, int ab = 0}) {
    _gehHin();
    _hin = hin == null ? null : (platz: hin, ab: ab);
    _karte.neueSzene();
    if (e.zeilen.isEmpty && e.neu.isEmpty) {
      _gehHin();
      danach?.call();
      return _weiter();
    }
    setState(() {
      _szenenNr++;
      _szene = (titel: titel, marke: marke, zeilen: e.zeilen, neu: e.neu, danach: danach, von: von, weg: weg, davor: davor, lampe: lampe);
    });
    _halte();
    if (e.neu.isNotEmpty) _gefunden.add((e.neu, _karte.handlungsZiel ?? _karte.wo));
  }

  /// Wo die laufende Szene spielt und ab welcher Zeile, solange man noch nicht dort ist.
  ({Platz platz, int ab})? _hin;

  void _gehHin() {
    if (_hin case final h?) {
      _hin = null;
      _karte.versetze(h.platz);
    }
  }

  /// Was seit dem letzten Blick auf die Karte dazukam, und wo.
  final List<(List<Fakt>, Offset)> _gefunden = [];

  void _feiere() {
    if (_gefunden.isEmpty || _fenster != null || _szene != null || _titelbild || !mounted) return;
    // Hat eine Szene inzwischen woandershin geführt, steigt es dort auf, wo man jetzt steht.
    final ort = _gefunden.last.$2;
    _karte.feiere([for (final (neu, _) in _gefunden.reversed) ...neu], (ort - _karte.wo).distance < 4 ? ort : _karte.wo);
    _gefunden.clear();
  }

  /// Wer das Spiel mitten in einer Szene verlassen hat, hört sie noch einmal. Sonst fehlte ihm ein Stück
  /// Geschichte, und wohin sie ihn bringt, käme er nicht.
  void _erzaehleZuEnde({bool zu = false}) {
    if (zu) _schliesse();
    final x = _runde == null ? abgebrochen(_stand) : null;
    if (x == null) return _weiter();
    _zeige((zeilen: x.szene.zeilen, neu: x.neu), titel: x.szene.titel, hin: x.zu, ab: x.ab);
  }

  void _szeneFertig() {
    final danach = _szene?.danach;
    _gehHin();
    if (_stand.offeneSzene != null) {
      _stand.offeneSzene = null;
      _geaendert();
    }
    setState(() => _szene = null);
    danach?.call();
    if (_szene == null) _weiter();
  }

  /// Nach jedem Schritt: Geschieht etwas, steht eine Wahl an, ist das Kapitel zu Ende?
  void _weiter() {
    // Zwei, die gerade etwas halten, können nicht loslassen. Was inzwischen geschieht, kommt danach.
    if (_tut == 'haende') return;
    if (_mitgehoert.isNotEmpty && (_fenster == null || _passt(_mitgehoert.first))) return _hoere();
    if (_stand.entschieden case (final e, final o)?) {
      _schliesse();
      return _zeige(_stand.waehle(e, o), marke: _runde == null ? null : L.of(context).gemeinsam_entschieden(o.text), hin: o.zu);
    }
    if (_stand.offeneWahl case final e?) return _waehle(e);
    if (_stand.anstehend case final e?) {
      final umzug = e.personen.isNotEmpty || e.zu != null || e.zeit != null || e.wahl != null;
      if (umzug) {
        _nah = null;
        _schliesse();
      }
      if (e.zeit != null) Kapitelton.zeit();
      return _zeige(
        _stand.geschieht(e),
        titel: e.titel,
        hin: e.zu,
        ab: e.ab,
      );
    }
    if (_stand.zuEnde && !_fertig) {
      _schliesse();
      return _beende();
    }
    _halte();
    if (_fenster == null) _fokus.requestFocus();
  }

  /// Eine Entscheidung im Kapitel. Allein zählt der erste Tipp, in der Runde stimmen alle ab.
  void _waehle(Ereignis e) {
    final wartet = [e.gefragtVon, _zuletzt].nonNulls.where((w) => _sprecher(w) != null).firstOrNull;
    final look = wartet == null ? null : _sprecher(wartet)?.look;
    final nurStimme = wartet == 'nachtradio';
    final r = _runde;
    r?.frage(e);
    Kapitelton.wahl(e.id);
    _oeffne(tut: 'wahl', () {
      if (r == null) {
        return WahlFenster(
          wahl: e.wahl!,
          look: look,
          nurStimme: nurStimme,
          onWahl: (o) {
            _schliesse();
            _zeige(_stand.waehle(e, o), marke: Wege.spaeter(o, widget.geladen.folgen).isEmpty ? null : L.of(context).wege_wirkt, hin: o.zu);
          },
        );
      }
      final l = L.of(context), s = MSchrift.von(context);
      final meine = r.stimmeZu(e), fehlen = r.fehlen(e), einig = r.stimmen(e).values.toSet().length < 2;
      final wurf = r.wurf?.ereignis == e.id;
      Widget satz(String t) => Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(t, style: s.text.copyWith(fontSize: 18)));
      return WahlFenster(
        wahl: e.wahl!,
        look: look,
        nurStimme: nurStimme,
        marke: l.gemeinsam_wahl,
        gewaehlt: meine,
        onWahl: wurf ? (_) {} : (o) => r.stimme(e, o),
        hinten: (o) => StimmenBilder(runde: r, ereignis: e, option: o),
        unten: [
          if (wurf)
            satz(l.gemeinsam_wurf)
          else if (meine != null && fehlen.isNotEmpty)
            satz(l.gemeinsam_fehlt([for (final m in fehlen) m.name].join(', ')))
          else if (meine != null && !einig)
            satz(l.gemeinsam_uneinig),
        ],
        aktionen: [
          if (!wurf && meine != null && fehlen.isNotEmpty) MKnopf(text: l.gemeinsam_ohne, art: MKnopfArt.zweit, onPressed: () => r.wuerfle(e)),
          if (!wurf && meine != null && fehlen.isEmpty && !einig) MKnopf(text: l.gemeinsam_wuerfeln, icon: Icons.casino_rounded, onPressed: () => r.wuerfle(e)),
        ],
      );
    });
  }

  /// Trägt das Kapitel als gelöst ein. Am Ende einer Runde kann das auch geschehen,
  /// während die Seite schon wechselt.
  void _abschliessen() {
    if (_fertig) return;
    // Was sich nach der Lösung noch ereignet hätte, bringt trotzdem seine Merker mit.
    if (!_nochImBild) {
      for (var i = 0; i < 20; i++) {
        if (_stand.folgendes case final e?) _stand.geschieht(e);
      }
    }
    final schonGeloest = _meta.ermittlungFertig(_k.id) != null;
    final vorher = verlieheneAbzeichen(_meta, widget.geladen.alle);
    final (da, alle) = _stand.amRand;
    _fertig = true;
    // Wer als Gast mitspielt und das Kapitel schon allein gelöst hat, behält die eigenen Entscheidungen.
    final gast = _runde != null && !_runde.gastgeber && schonGeloest;
    final genommen = {for (final m in _stand.merkmale) if (m.startsWith('wahl:')) m.substring(5)};
    final frueher = Wege.gegangen(_k, _meta);
    _meta.schliesseErmittlung(
      _k.id,
      sterne: _stand.sterne,
      minuten: (_stand.sekunden / 60).round(),
      merker: gast ? const {} : _stand.neueMerker,
      verworfen: gast ? const {} : _k.wahlMerker.difference(_stand.neueMerker),
      verlauf: gast ? null : _stand.verlauf,
      wege: {...frueher, ...genommen},
      mitgenommen: [for (final f in _stand.bleibende) f.id],
      protokoll: Kartei.mitschrift(_k, _stand.weiss),
    );
    if (_runde != null) _meta.merkeErmittlung(_platz, null);
    for (final (tat, getan) in [
      (Abzeichen.rand, alle > 0 && da == alle),
      (Abzeichen.hilfe, _stand.hilfenGesamt == 0),
      (Abzeichen.zusammen, _runde != null),
      (Abzeichen.verhoer, _k.verhoere.any((v) => _stand.weiss('verhoer:${v.id}') && !_stand.weiss('daneben:${v.id}'))),
      (Abzeichen.schleichen, _k.raetsel.any((r) => r.art == RaetselArt.schleichen && _stand.raetselGeloest(r.id) && !_stand.weiss('entdeckt:${r.id}'))),
    ]) {
      if (getan) _meta.setzeGeschichte(tat.tat);
    }
    if (_stand.siegelHeil) _meta.setzeGeschichte(siegelTat(_k.id));
    _verliehen = verlieheneAbzeichen(_meta, widget.geladen.alle).difference(vorher);
    _meta.merkeGemeldet(_verliehen.map((a) => a.name));
  }

  /// Was dieses Kapitel an Abzeichen gebracht hat.
  Set<Abzeichen> _verliehen = const {};

  void _beende() {
    _abschliessen();
    void ende() {
      final folgt = widget.geladen.danach, danach = folgt?.id;
      final radio = _radio;
      final r = _runde;
      final leute = <String>{for (final g in _k.gespraeche) g.person, for (final v in _k.verhoere) v.person};
      _oeffne(() => EndeFenster(
            stand: _stand,
            leute: [for (final p in leute) ?_sprecher(p)],
            kulisse: kulisseZu(_k),
            bild: 1 + _k.nr % 4,
            folgt: folgt,
            abzeichen: _verliehen.toList(),
            onZurueck: _raus,
            hinweis: r == null || r.gastgeber || danach == null ? null : L.of(context).gemeinsam_naechstes(r.gastgeberName),
            onWeiter: danach == null || (r != null && !r.gastgeber) ? null : () => r == null ? context.go(Routes.ermittlungVon(danach)) : _naechstes(danach),
            onRadio: r != null || radio == null || _meta.geschichteGetan(radio.gehoert) ? null : () => context.go(Routes.geschichteRadio(radio.nr)),
          ), klang: Kapitelszene.abspann);
    }

    if (_k.abspann.isEmpty) return ende();
    setState(() {
      _szenenNr++;
      _szene = (titel: null, marke: null, zeilen: _k.abspann, neu: const [], danach: ende, von: null, weg: null, davor: null, lampe: false);
    });
    _halte();
  }

  /// Der Gastgeber schlägt für alle das nächste Kapitel auf. Was die Runde bis hier
  /// gemeinsam gefunden und entschieden hat, kommt mit.
  void _naechstes(String kapitel) => _runde!.beginne(RundenKapitel(
        id: kapitel,
        lauf: Ermittlungsrunde.neuerLauf(),
        mitgenommen: {..._lauf!.mitgenommen, for (final f in _stand.bleibende) f.id},
        merker: {..._lauf.merker, ..._stand.neueMerker},
      ));

  void _oeffne(Widget Function() f, {Kapitelszene klang = Kapitelszene.erkunden, double druck = 0, String? tut}) {
    setState(() {
      _fenster = f;
      _tut = tut;
      _klang = klang;
      _druck = druck;
    });
    _halte();
  }

  void _schliesse() {
    if (_fenster == null) return;
    setState(() {
      _fenster = null;
      _tut = null;
      _spricht = null;
      _klang = Kapitelszene.erkunden;
      _druck = 0;
    });
    _halte();
  }

  void _zu() {
    _schliesse();
    _weiter();
  }

  /// Zurück auf der Karte: Beim Lauschen kommt man aus dem Versteck, über Szenen und Fenstern ohne Ausgang geschieht nichts.
  bool _zurueck() {
    if (_fenster != null || _szene != null) return true;
    if (_gang == null) return false;
    _gangAus();
    return true;
  }

  /// L oder X am Controller: von der Karte hinauf zu den Knöpfen. Auf der Karte gehören die Pfeile den Füßen; ohne
  /// diesen Weg käme am Controller niemand an die Ziele oder zum Bericht.
  void _zumKopf() {
    FokusRahmen.zeigen();
    MFokus.hauptknopf(_kopfFokus, szene: false)?.requestFocus();
  }

  void _raus() => _runde != null ? context.go(Routes.gemeinsam) : (context.canPop() ? context.pop() : context.go(Routes.geschichte));

  // --- Vier Hände ----------------------------------------------------------------

  /// Welcher Ruf schon abgelehnt ist, und ob man das Zeichen schon einmal gesehen hat.
  int _ohneMich = -1;
  bool _haendeGesehen = false;

  void _zeigeHaende() {
    if (_haendeGesehen || _fertig || _fenster != null || _szene != null || _gang != null || _titelbild || !_karte.haendeZuSehen) return;
    _haendeGesehen = true;
    Klang.instanz.spiele('zettel', laut: 0.5);
    _melde(L.of(context).haende_neu(_haende!.stelle.name), icon: Icons.back_hand_rounded);
  }

  void _packeAn() {
    final v = _haende;
    if (v == null || _fenster != null || _szene != null || _gang != null) return;
    // Wer davorsteht, braucht den Hinweis nicht mehr.
    _haendeGesehen = true;
    _zettelZeit?.cancel();
    _zettel = null;
    _oeffne(tut: 'haende', () => Haendefenster(v: v, titel: _k.titel, hilft: _sprecher(v.stelle.hilft)?.name ?? '', onZu: _zu));
  }

  void _haendeNeu() {
    if (mounted && _fenster == null) setState(() {});
  }

  void _haendeFertig(int? antwort) {
    if (!mounted) return;
    _meta.haende.finde(_k.id, antwort);
    if (!_stand.weiss(ErmittlungsStand.haendeMerkmal)) _stand.merke(ErmittlungsStand.haendeMerkmal);
    if (_haende!.tisch.leute case [final a, final b] when !_haende.dabei) _melde(L.of(context).haende_geschafft(a.$2, b.$2), icon: Icons.menu_book_rounded);
  }

  /// Jemand hat gerufen, und noch ist niemand gekommen.
  Widget? _rufzettel(L l) {
    final v = _haende, name = v?.ruf;
    if (v == null || name == null || v.tisch.anlauf == _ohneMich) return null;
    final m = _runde!.wer(v.tisch.rufer!);
    return RundenZettel(
      key: ValueKey('ruf-${v.tisch.anlauf}'),
      text: l.haende_ruft(name, v.stelle.name),
      look: m?.look,
      farbe: m?.farbe ?? 0,
      knoepfe: [
        MKnopf(
          key: const ValueKey('ruf-komme'),
          text: l.haende_komme,
          icon: Icons.back_hand_rounded,
          onPressed: () {
            v.komme();
            _packeAn();
          },
        ),
        MKnopf(text: l.haende_nicht, art: MKnopfArt.leise, onPressed: () => setState(() => _ohneMich = v.tisch.anlauf)),
      ],
    );
  }

  // --- Runde -------------------------------------------------------------------

  void _rundeNeu() {
    if (mounted) setState(() {});
  }

  void _melde(String text, {Mitspieler? von, IconData? icon}) {
    if (!mounted) return;
    setState(() => _zettel = (text: text, look: von?.look, farbe: von?.farbe ?? 0, icon: icon));
    _zettelZeit?.cancel();
    _zettelZeit = Timer(Duration(milliseconds: 3200 + text.length * 45), () => setState(() => _zettel = null));
  }

  /// Was jemand anderes gerade erlebt hat. Gespräche im selben Raum hört man mit,
  /// alles andere steht im Notizbuch und unter „Was du verpasst hast“.
  void _nachricht(Nachricht n) {
    final von = _runde!.wer(n.von);
    if (von == null || !mounted) return;
    final l = L.of(context);
    final hoere = <_Mitgehoert>[];
    for (final k in n.szenen) {
      final s = szeneZu(_stand, k);
      if (s == null) continue;
      final hier = von.raum != null && von.raum == _karte.raumHier;
      final knobelt = _tut?.startsWith('raetsel:') ?? false;
      final geloest = knobelt && k.startsWith('griff:') && _stand.raetselGeloest(_tut!.substring(8));
      if (!geloest && (s.person == null || !(hier || _tut == 'gespraech:${s.person}' || (_tut?.startsWith('verhoer:') ?? false)))) continue;
      final titel = switch (k.split(':').first) {
        'thema' => l.gemeinsam_fragt(von.name, s.titel ?? ''),
        'reaktion' || 'nichts' => l.gemeinsam_zeigt(von.name, s.titel ?? ''),
        'mehr' => l.gemeinsam_hakt_nach(von.name),
        'bruch' || 'falsch' || 'abbruch' => l.gemeinsam_widerspricht(von.name),
        'griff' => l.gemeinsam_geloest(von.name),
        _ => von.name,
      };
      hoere.add((von: von, szene: s, titel: titel, neu: const []));
    }
    if (hoere.isNotEmpty) {
      // Was dabei herauskam, steht am Ende der Szene.
      final letzte = hoere.removeLast();
      _mitgehoert.addAll([...hoere, (von: von, szene: letzte.szene, titel: letzte.titel, neu: n.fakten)]);
      if (_mitgehoert.length > 3) _mitgehoert.removeRange(0, _mitgehoert.length - 3);
    } else if (n.fakten.isNotEmpty) {
      _melde(n.fakten.length > 3 ? l.gemeinsam_neu_mehr(von.name, n.fakten.length) : l.gemeinsam_neu_fakt(von.name, [for (final f in n.fakten) f.titel].join(', ')), von: von);
    }
  }

  /// Steht das offene Fenster dem Zuhören nicht im Weg?
  bool _passt(_Mitgehoert m) => _tut != null && (_tut == 'gespraech:${m.szene.person}' || _tut!.startsWith('verhoer:') || _tut!.startsWith('raetsel:'));

  void _hoere() {
    final m = _mitgehoert.removeAt(0);
    void gesehen() {
      if (m.szene.merkmal case final x?) _stand.gesehen(x);
    }

    if (_tut?.startsWith('raetsel:') ?? false) _schliesse();
    _zeige(
      (zeilen: m.szene.zeilen, neu: m.neu),
      titel: m.titel,
      von: m.von,
      lampe: _tut?.startsWith('verhoer:') ?? false,
      danach: gesehen,
      // Wer weghört, findet die Szene später zum Nachlesen.
      weg: () {
        _mitgehoert.clear();
        setState(() => _szene = null);
        _weiter();
      },
    );
  }

  /// Der Stand hat sich durch andere geändert: Fenster schließen, die sich erledigt
  /// haben, und weitermachen, wenn hier gerade nichts läuft.
  void _vonAnderen() {
    if (!mounted || _fertig || _titelbild || !_stand.weiss('m_vorspann')) return;
    if (_tut case final t? when _szene == null) {
      final teile = t.split(':');
      final fertig = switch (teile.first) {
        'verhoer' => _stand.weiss('verhoer:${teile.last}'),
        'raetsel' => _stand.raetselGeloest(teile.last),
        'bericht' => !_stand.berichtOffen,
        'wahl' => _stand.offeneWahl == null || _stand.entschieden != null,
        _ => false,
      };
      if (fertig && _mitgehoert.isEmpty) _schliesse();
      if (fertig || _mitgehoert.isNotEmpty) return _weiter();
    }
    if (_szene == null && _fenster == null && _gang == null) _weiter();
  }

  void _entschieden(Ereignis e, WahlOption o) {
    _stand.uebernimm(['wahl:${e.id}=${o.id}']);
    if (_szene == null) _weiter();
  }

  String? _satz(Mitspieler m) => m.kapitel != null && m.kapitel != _k.id
      ? null
      : tutSatz(L.of(context), m.tut, (p) => _sprecher(p)?.name ?? '', personVon: (v) => _k.verhoere.where((x) => x.id == v).firstOrNull?.person ?? '');

  String? _personBei(Mitspieler m) => switch (m.tut?.split(':')) {
        ['gespraech', final p] => p,
        ['verhoer', final v] => _k.verhoere.where((x) => x.id == v).firstOrNull?.person,
        _ => null,
      };

  /// Alles, was die anderen erlebt haben und hier noch niemand gelesen hat.
  Map<String, GelesenSzene> get _nachzulesen => {
        for (final n in _runde!.verlauf)
          for (final k in n.szenen)
            if (szeneZu(_stand, k) case final s? when s.merkmal != null && _stand.verpasst(s.merkmal!)) s.merkmal!: s,
        for (final k in _stand.verpasste)
          k: ?szeneZu(_stand, k),
      };

  void _rundenFenster() => _oeffne(() {
        final r = _runde!;
        final alles = _nachzulesen;
        final von = {
          for (final n in r.verlauf)
            for (final k in n.szenen)
              ?szeneZu(_stand, k)?.merkmal: n.von,
        };
        void lies(List<String> liste) {
          if (liste.isEmpty) return _rundenFenster();
          final k = liste.first, s = alles[k];
          if (s == null) return lies(liste.sublist(1));
          _zeige(
            (zeilen: s.zeilen, neu: const []),
            titel: s.titel ?? _sprecher(s.person ?? '')?.name,
            marke: L.of(context).gemeinsam_mitlesen,
            von: r.wer(von[k] ?? ''),
            danach: () {
              _stand.gesehen(k);
              lies(liste.sublist(1));
            },
            weg: () {
              setState(() => _szene = null);
              _rundenFenster();
            },
          );
        }

        return RundenFenster(
          runde: r,
          satz: _satz,
          raum: (m) => m.raum == null ? null : _daten.kanon.graph.raeume[m.raum]?.anzeigename,
          onHin: (m) {
            _karte.geheZu(m);
            _zu();
          },
          dazu: (m) => switch (_personBei(m)) { null => false, final p => _stand.gespraechMit(p) != null || _stand.verhoerMit(p) != null },
          onDazu: (m) {
            final p = _personBei(m)!;
            _karte.geheZu(m);
            _schliesse();
            final v = _stand.verhoerMit(p);
            m.tut!.startsWith('verhoer:') && v != null ? _verhoer(v) : _person(p);
          },
          nachlesen: [
            for (final e in alles.entries)
              (
                kennung: e.key,
                titel: e.value.titel ?? _sprecher(e.value.person ?? '')?.name ?? '',
                unter: [r.nameVon(von[e.key] ?? ''), if (e.value.titel != null) _sprecher(e.value.person ?? '')?.name ?? ''].where((t) => t.isNotEmpty).join(' · '),
                icon: e.value.person != null ? Icons.chat_bubble_outline_rounded : Icons.search_rounded,
              ),
          ],
          onLies: (k) => lies([k]),
          onAlles: () => lies(alles.keys.toList()),
          onVerlassen: _verlasseRunde,
          onZu: _zu,
        );
      });

  /// Allein weiter: Der gemeinsame Stand wird zum eigenen, wenn er weiter ist.
  Future<void> _verlasseRunde() async {
    final r = _runde!;
    final eigen = (_meta.ermittlungsStand(_k.id)?['merkmale'] as List?)?.length ?? 0;
    if (!_fertig && _stand.merkmale.length >= eigen) _meta.merkeErmittlung(_k.id, _stand.alsJson());
    if (!_fertig) _meta.merkeErmittlung(_platz, null);
    _fertig = true;
    await r.verlassen();
  }

  // --- Handlungen --------------------------------------------------------------

  void _ziel({Stelle? stelle, String? person}) {
    if (_fenster != null || _szene != null || _gang != null) return;
    if (stelle != null) return _stelle(stelle);
    if (person != null) _person(person);
  }

  void _stelle(Stelle s) {
    _nah = s;
    void fenster() {
      if (_stand.handgriffe(s).isEmpty) return;
      _oeffne(() => StellenFenster(stand: _stand, stelle: s, onZu: _zu, onGriff: (h) => _griff(s, h), punkt: (g) => _karte.imBild(s, g, _rand(context))));
    }

    if (_stand.weiss('stelle:${s.id}')) {
      return _stand.handgriffe(s).isEmpty ? _zeige((zeilen: s.text, neu: const []), titel: s.titel) : fenster();
    }
    _zeige(_stand.untersuche(s), titel: s.titel, danach: fenster);
  }

  void _griff(Stelle s, Handgriff h) {
    final r = h.raetsel;
    final frei = h.braucht == null || _stand.weiss(h.braucht!);
    if (r == null || !frei || _stand.raetselGeloest(r)) return _zeige(_stand.greife(s, h));
    final raetsel = _k.raetselVon[r]!;
    final zurueck = _fenster;
    // Hat inzwischen jemand anderes das Rätsel gelöst, gibt es kein Zurück ins alte Fenster.
    void zu() => zurueck == null ? _schliesse() : _oeffne(zurueck);
    void geloest([Set<String> gefunden = const {}]) {
      final a = _stand.loese(raetsel, gefunden: gefunden);
      final b = _stand.greife(s, h);
      if (raetsel.art != RaetselArt.schleichen) zu();
      _zeige((zeilen: [...a.zeilen, ...b.zeilen], neu: [...a.neu, ...b.neu]));
    }

    if (raetsel.art == RaetselArt.schleichen) return _schleiche(raetsel, geloest);
    final szene = {...raetselSzene(raetsel.art.name, raetsel.daten) ?? raetsel.daten['szene'] as Json, if (_stand.verborgen.isNotEmpty) 'ohne': [..._stand.verborgen]};
    _oeffne(
      klang: Kapitelszene.raetsel,
      tut: 'raetsel:$r',
      () => ColoredBox(
        key: ValueKey('handgriff-$r'),
        color: MFarben.von(context).grund,
        child: HandgriffSzene(
          szene: szene,
          daten: _daten,
          wer: switch (szene['person']) { final String p => _sprecher(p), _ => null },
          leute: (id) => id == 'du' ? _ich : _sprecher(id),
          stimme: _stimme,
          stand: _stand.raetselStand(r),
          onStand: (w) => _stand.merkeRaetsel(r, w),
          onZurueck: zu,
          onAbgeben: () {
            _stand.fehler++;
            geloest({...raetsel.funde.keys});
          },
          onFertig: (e) {
            if (e.guete < 2) _stand.fehler++;
            // Der Stempel zählt auch im Rätselkabinett.
            _meta.kabinett.merkeStempel('${_k.id}.$r', e.guete.clamp(1, 3));
            geloest(e.gefunden);
          },
        ),
      ),
    );
  }

  /// Der Gang läuft in der Spielwelt selbst. Wer entdeckt wird, darf es noch
  /// einmal versuchen, aber die Leute wissen es dann. Nach dem dritten Mal darf jemand anders gehen.
  void _schleiche(Raetsel r, VoidCallback geloest, {bool selbst = false}) {
    final plan = r.daten['gang'] as Json, vergeblich = switch (_stand.raetselStand(r.id)) { final int n => n, _ => 0 };
    void alles() => _zeige((zeilen: [...r.text, ...Zeile.liste(plan['saetze'])], neu: const []), titel: r.titel, danach: geloest);
    if (vergeblich >= 3 && !selbst) {
      final l = L.of(context);
      return _oeffne(
        () => HandgriffAuflage(
          key: ValueKey('abgeben-${r.id}'),
          titel: l.handgriff_abgeben_titel,
          text: l.handgriff_abgeben_leise,
          knopf: l.handgriff_abgeben_ja,
          onKnopf: () {
            _schliesse();
            alles();
          },
          lieber: l.handgriff_abgeben_nein,
          onLieber: () => _schleiche(r, geloest, selbst: true),
        ),
      );
    }
    _schliesse();
    // Wer die Karte nicht sieht, hört gleich alles.
    if (MediaQuery.accessibleNavigationOf(context)) return alles();
    _zeige(
      (zeilen: r.text, neu: const []),
      titel: r.titel,
      danach: () {
        if (plan['ich'] case final ich?) _karte.versetze(Platz.aus(ich));
        final gang = SchleichPlan.fromJson(plan).baue(
          _karte,
          onEnde: (e) => _gangEnde = Timer(const Duration(milliseconds: 1600), () {
            _gangAus();
            if (e == SchleichEnde.gelungen) return geloest();
            if (e == SchleichEnde.entdeckt) _stand.entdeckt(r.id);
            _stand.merkeRaetsel(r.id, vergeblich + 1);
            _zeige((zeilen: Zeile.liste(r.daten[e.name]), neu: const []));
          }),
        );
        _karte.schleiche(gang);
        setState(() => _gang = gang);
      },
    );
  }

  void _gangAus() {
    _gangEnde?.cancel();
    _karte.schleiche(null);
    if (mounted) setState(() => _gang = null);
  }

  void _person(String p) {
    _spricht = _zuletzt = p;
    void fenster() => _oeffne(
      klang: Kapitelszene.gespraech,
      tut: 'gespraech:$p',
      () => GespraechsFenster(stand: _stand, person: p, sprecher: _sprecher(p)!, onZu: _zu, onThema: (t) => _zeige(_stand.frage(t), davor: t.zeilen.firstOrNull?.wer == 'ich' ? null : Zeile(t.frage, wer: 'ich')), onZeigen: () => _vorlegen(p), onVerhoer: (v) => _verhoer(v), onFrueher: !_ohneKarte.contains(p) && Kartei.kennt(_meta, widget.geladen.alle, _k.id, p) ? () => _frueher(p) : null, ich: _ich.look),
    );
    if (_stand.gegruesst(p)) return fenster();
    _zeige(_stand.gruesse(p), danach: fenster);
  }

  /// Ältere Spielstände wissen nicht, wer wo stand: Diese Leute kamen vorher doch nicht vor.
  final Set<String> _ohneKarte = {};

  /// Die Karte aus der Kartei: was die Person in früheren Kapiteln gesagt hat.
  Future<void> _frueher(String p) async {
    final karte = (await Kartei.laden(_meta, Kartei.reiheVon(_k.id), person: p, vor: _k.id)).firstOrNull;
    if (!mounted) return;
    if (karte == null) return setState(() => _ohneKarte.add(p));
    await zeigeKartei(context, karte);
  }

  /// Etwas aus dem Notizbuch wählen; danach geht es zurück ins vorige Fenster.
  void _waehleFakt(String frage, void Function(String fakt) dann, {required String wer, PortraitStimmung stimmung = PortraitStimmung.ruhig, bool Function(String fakt)? gezeigt, String? zuerst}) {
    final zurueck = _fenster!;
    final (klang, druck, tut) = (_klang, _druck, _tut);
    void wieder() => _oeffne(zurueck, klang: klang, druck: druck, tut: tut);
    _oeffne(
      klang: klang,
      druck: druck,
      tut: tut,
      () => NotizbuchFenster(
        key: const ValueKey('vorlegen'),
        stand: _stand,
        frage: frage,
        look: _sprecher(wer)?.look,
        stimmung: stimmung,
        sprecher: _sprecher,
        gezeigt: gezeigt,
        zuerst: zuerst,
        onErtrag: (_) {},
        onZu: wieder,
        onWahl: (f) {
          wieder();
          dann(f);
        },
      ),
    );
  }

  void _vorlegen(String p) => _waehleFakt(L.of(context).ermittlung_vorlegen(_sprecher(p)!.name), (f) => _zeige(_stand.zeige(p, f)), wer: p, stimmung: schlaeftFest(_stand, p) ? PortraitStimmung.schlafend : PortraitStimmung.ruhig, gezeigt: (f) => _stand.gezeigt(p, f), zuerst: sollSehen(_stand, p)?.id);

  void _verhoer(Verhoer v) {
    // Je weiter das Verhör und je dünner die Geduld, desto enger wird die Musik.
    double druck() {
      final st = _stand.verhoerStand(v);
      return (0.15 + 0.5 * st.runde / v.runden.length + 0.4 * (1 - st.geduld / v.geduld)).clamp(0, 1);
    }

    late final VoidCallback fenster;
    String satz(int i) => v.runden[_stand.verhoerStand(v).runde].behauptungen[i].text;
    void belege(int i, String f) {
      _runde?.halte(null);
      final gesagt = satz(i);
      final e = _stand.widersprich(v, i, f);
      void dann() {
        if (!e.fertig) setState(() => _druck = druck());
        // Hat die Person jetzt etwas Neues zur Begrüßung zu sagen, gehört das ins nächste Gespräch: Erst geschieht, was nach dem Geständnis geschieht.
        if (e.fertig) _stand.gegruesst(v.person) ? _person(v.person) : _schliesse();
        _zeige(
          e.ertrag,
          lampe: true,
          danach: () {
            if (e.gebrochen && !e.fertig) _auftakt(v, fenster);
          },
        );
      }

      if (!e.gebrochen) {
        e.abbruch ? Kapitelton.abbruch() : Kapitelton.daneben();
        return dann();
      }
      Kapitelton.treffer();
      _oeffne(
        klang: Kapitelszene.verhoer,
        druck: _druck,
        tut: 'verhoer:${v.id}',
        () => WiderlegtMoment(key: ValueKey('widerlegt-$i'), satz: gesagt, beleg: _stand.fakt(f)!, sprecher: _sprecher(v.person)!, onFertig: dann),
      );
    }

    fenster = () => _oeffne(
      klang: Kapitelszene.verhoer,
      druck: druck(),
      tut: 'verhoer:${v.id}',
      () => VerhoerFenster(
        key: ValueKey('verhoer-${v.id}-${_stand.verhoerStand(v).runde}'),
        stand: _stand,
        verhoer: v,
        sprecher: _sprecher(v.person)!,
        leute: _sprecher,
        stimme: _stimme,
        onZu: () => _person(v.person),
        onNachhaken: (i) => _zeige(_stand.nachhaken(v, i), lampe: true),
        onWidersprechen: (i) => _waehleFakt(satz(i), (f) => belege(i, f), wer: v.person, stimmung: verhoerStimmung(_stand, v)),
        onBeleg: belege,
        mit: [for (final m in _runde?.imKapitel ?? const <Mitspieler>[]) if (m.tut == 'verhoer:${v.id}') m],
        onHalten: _runde?.halte,
      ),
    );
    _auftakt(v, fenster);
  }

  void _auftakt(Verhoer v, VoidCallback fenster) => _zeige((zeilen: v.runden[_stand.verhoerStand(v).runde].auftakt, neu: const []), titel: v.titel, lampe: true, danach: fenster);

  void _notizbuch() => _oeffne(tut: 'notizbuch', () => NotizbuchFenster(key: const ValueKey('notizbuch'), stand: _stand, sprecher: _sprecher, merk: _wandMerk, onZu: _zu, onErtrag: _gedanke));

  /// Zwei Notizen haben einen Gedanken ergeben. Gibt es sonst nichts zu verbinden, geht danach das Notizbuch zu, und man sieht das neue Ziel.
  void _gedanke(Ertrag e) => _zeige(e, danach: _stand.offeneSchluesse > 0 ? null : _schliesse);

  final _wandMerk = WandMerk();
  final _zielMerk = ZielMerk();
  /// Das Ziel oben; steht gerade keines im Drehbuch, der nächste Schritt.
  Ziel? get _zielJetzt {
    if (_stand.berichtOffen || _stand.zuEnde || _stand.offeneWahl != null) return null;
    final offen = _stand.ziele.where((z) => !_stand.erreicht(z)).firstOrNull;
    // Solange noch erzählt wird, kommt das nächste Ziel vielleicht von selbst.
    return offen ?? (_stand.anstehend != null ? null : schrittZiel(L.of(context), _stand, _wieHeisst));
  }

  /// Name einer Person oder, unter `ding:…`, eines Möbels mit seinem Zimmer.
  String _wieHeisst(String id) => id.startsWith('ding:') ? _karte.dingName(id.substring(5)) : _sprecher(id)?.name ?? '';

  void _ziele() => _oeffne(() => ZieleFenster(stand: _stand, name: _wieHeisst, merk: _zielMerk, onZu: _zu, onNotizbuch: _notizbuch, onRueckblick: _stand.notizbuch.length < 3 ? null : () => _rueckblick(danach: _ziele, vonSelbst: false)));
  /// Z: was zu tun ist. Ist nur noch der Bericht zu schreiben, dann gleich den. Am Controller führt X in die Kopfzeile, und
  /// dort liegt die Wahl als Erstes auf demselben Knopf.
  void _zumZiel() => _stand.berichtOffen ? _bericht() : _ziele();
  void _bericht() => _oeffne(tut: 'bericht', () => BerichtFenster(stand: _stand, onZu: _zu, onRichtig: _zu));

  void _orte() => _oeffne(() {
    final hier = _karte.raumHier;
    final leute = <String, List<Sprecher>>{};
    final offen = <String>{};
    final orte = <({Sprecher wer, Offset ort})>[];
    _stand.personen.forEach((p, o) {
      final r = _karte.raumVon(o);
      if (r == null) return;
      if (_sprecher(p) case final wer? when !_k.tot.contains(p)) {
        (leute[r] ??= []).add(wer);
        if (_karte.platz(o) case (final x, final y)?) orte.add((wer: wer, ort: Offset(x, y)));
      }
      if (_stand.hatNeues(p)) offen.add(r);
    });
    // Wer nicht auf die Karte tippen kann, erreicht hier alles; sonst führt ein
    // kurzer Weg zu allen, die man schon kennt.
    final alles = MediaQuery.accessibleNavigationOf(context);
    final wege = <String, List<({String name, VoidCallback los})>>{};
    void weg(Platz o, String name, VoidCallback los) {
      if (_karte.raumVon(o) case final r?) {
        (wege[r] ??= []).add((
          name: name,
          los: () {
            _schliesse();
            _karte.versetze(o);
            los();
          },
        ));
      }
    }

    _stand.personen.forEach((p, o) {
      if (_stand.gespraechMit(p) != null && (alles || _stand.gegruesst(p))) weg(o, _sprecher(p)?.name ?? p, () => _person(p));
    });
    for (final s in _stand.stellen) {
      if (_stand.offen(s)) if (_karte.raumVon(s.platz) case final r?) offen.add(r);
      if (alles || (_stand.weiss('stelle:${s.id}') && _stand.offen(s))) weg(s.platz, s.titel, () => _stelle(s));
    }
    return OrteFenster(
      onZu: _zu,
      onGeh: (r) {
        _karte.geheIn(r);
        _zu();
      },
      plan: (
        graph: _karte.plan,
        ich: (look: _karte.detektivAussehen ?? const LookDef(), ort: _karte.wo),
        leute: orte,
        freunde: [
          for (final m in _runde?.anwesend ?? const <Mitspieler>[])
            if (m.wo case (final x, final y, _)?) (name: m.name, look: m.look, farbe: rundenFarbe(m.farbe), ort: Offset(x, y)),
        ],
      ),
      raeume: [
        // Der Raum, in dem man steht, kommt zuerst.
        for (final r in [..._daten.kanon.graph.raeume.values.where((r) => r.id == hier), ..._daten.kanon.graph.raeume.values.where((r) => r.id != hier)])
          if (_daten.kanon.graph.orte.values.any((o) => o.raum == r.id) && _karte.betretbar(r.id))
            (id: r.id, name: r.anzeigename, hier: r.id == hier, leute: leute[r.id] ?? const [], wege: wege[r.id] ?? const [], offen: offen.contains(r.id)),
      ],
    );
  });

  // --- Personen ----------------------------------------------------------------

  late final Map<String, Sprecher> _neue = {for (final n in _k.neue) n.id: sprecherAus(n)};
  late final Sprecher _ich = (name: L.of(context).ermittlung_du, rolle: '', look: _runde?.ichLook ?? detektivAussehen(_meta));

  /// Woher jeder Fund dieses Kapitels kommt.
  late final Map<String, Herkunft> _herkunft = herkunftVon(_k);

  Sprecher? _sprecher(String wer) {
    if (_neue[wer] case final n?) return n;
    final s = _daten.szenario.suspectById[_daten.npcKennung[wer] ?? wer];
    return s == null ? null : (name: s.name.resolve(), rolle: s.role.resolve(), look: s.look);
  }

  // --- Bild --------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => KapitelMusik(akte: _k.akte, kapitel: _k.id, tag: _stand.zeit == Tageszeit.tag, weiss: _stand.weiss, szene: _stand.weiss('m_vorspann') ? _klang : Kapitelszene.titel, druck: _druck, tut: _tut, child: MZweimalZurueck(vorher: _zurueck, onRaus: _raus, hinweis: L.of(context).ermittlung_zurueck_nochmal, child: _bild(context)));

  /// Was von der Karte neben Fenster und Szene frei bleibt.
  SzenenRand _rand(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final frei = _fenster == null && _szene == null && !_titelbild;
    return SzenenRand(
      oben: rand.top + 72,
      unten: rand.bottom + (frei ? 40 : MediaQuery.sizeOf(context).height * (breit ? 0.1 : 0.45)),
      rechts: breit && _fenster != null && _szene == null ? StellenFenster.tafelBreit : 0,
    );
  }

  Widget _bild(BuildContext context) {
    final f = MFarben.von(context);
    final l = L.of(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final szene = _szene;
    final frei = _fenster == null && szene == null && !_titelbild, ruhig = frei && _gang == null;
    // Über einer Szene oder am Handy über einem Fenster stünde die Nachricht auf dem Titel.
    final zettel = frei || (breit && szene == null && !_titelbild) ? _zettel : null;
    final gast = _runde?.gastgeber ?? false ? _runde!.gruppe.klopfendeJetzt.firstOrNull : null;
    final ruf = ruhig ? _rufzettel(l) : null;
    final tasten = CallbackShortcuts(
      bindings: ruhig
          ? {
              const SingleActivator(LogicalKeyboardKey.keyN): _notizbuch,
              const SingleActivator(LogicalKeyboardKey.keyO): _orte,
              const SingleActivator(LogicalKeyboardKey.keyZ): _zumZiel,
              if (_runde != null) const SingleActivator(LogicalKeyboardKey.keyR): _rundenFenster,
            }
          : const {},
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Solange die Wahl oben auf den Knöpfen steht, gehen die Pfeile von Knopf zu Knopf und nicht zurück auf die Karte.
          ListenableBuilder(
            listenable: _kopfFokus,
            builder: (context, welt) => ExcludeFocusTraversal(excluding: _kopfFokus.hasFocus, child: welt!),
            child: GameView(
              session: _karte,
              fokus: _fokus,
              steuerung: frei,
              verdeckt: !frei,
              regung: (_fenster, _szenenNr, _nah, _spricht, _redner),
              kameraPassend: true,
              sichtRand: _rand(context),
              umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
              ersteSchritte: true,
              vorhang: MLadevorhang(akte: titelkulisse(_k).akte, bild: titelkulisse(_k).bild, text: frei ? l.abend_laedt : null),
            ),
          ),
          if (_gang case final g? when frei) LauschTafel(g, nameVon: (id) => _sprecher(_daten.kanonKennung[id] ?? id)?.name ?? id),
          if (frei) Focus(focusNode: _kopfFokus, child: _kopf(context, breit: breit, ruhig: ruhig)),
          if (_fenster case final w? when szene == null) w(),
          if (_titelbild) _titelseite(context),
          if (szene != null) ...[
            if (szene.lampe) ...[ColoredBox(color: Color.lerp(MFarben.von(context).grund, Colors.black, 0.3)!.withValues(alpha: 0.72)), const Verhoerlampe.dahinter()],
            Lesung(
              key: ValueKey('szene-$_szenenNr'),
              titel: szene.titel,
              marke: szene.marke,
              zeilen: szene.zeilen,
              neu: szene.neu,
              davor: szene.davor,
              stimme: _stimme,
              kopf: _stand.weiss('m_vorspann') ? null : StimmenZeile(kapitel: _k.id),
              sprecher: _sprecher,
              quelle: (f) => (wer: switch (_herkunft[f.id]?.person) { null => null, final p => _sprecher(p) }, wo: _herkunft[f.id]?.stelle),
              ich: switch (szene.von) { null => _ich, final m => (name: m.name, rolle: '', look: m.look) },
              onZeile: _rede,
              schlaeft: (wer) => schlaeftFest(_stand, wer),
              onFertig: _szeneFertig,
            ),
            if (szene.weg case final weg?)
              Positioned(top: rand.top + (breit ? MMass.s20 : MMass.s8), right: breit ? MMass.s20 : MMass.s8, child: ZuKnopf(onZu: weg, text: l.gemeinsam_weghoeren)),
          ],
          if (_stand.mitSiegel) SiegelWacht(stand: _stand),
          if (gast != null || zettel != null || ruf != null)
            Positioned(
              left: breit ? 28 : MMass.s12,
              right: breit ? null : 64,
              top: rand.top + (frei ? (breit ? 152 : 136) : MMass.s12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (gast != null) KlopfZettel(runde: _runde!, gast: gast),
                    if (ruf != null) Padding(padding: EdgeInsets.only(top: gast == null ? 0 : MMass.s8), child: ruf),
                    if (zettel case final z?)
                      Padding(
                        padding: EdgeInsets.only(top: gast == null && ruf == null ? 0 : MMass.s8),
                        child: IgnorePointer(child: RundenZettel(key: ValueKey(z), text: z.text, look: z.look, farbe: z.farbe, icon: z.icon)),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    return SzenenTasten(
      szene: _fokus,
      frei: ruhig,
      liste: _zumKopf,
      // Mitten im Gang führt Zurück aus dem Gang, nicht aus dem Kapitel.
      child: Actions(actions: {if (_gang != null) MZurueckIntent: CallbackAction<MZurueckIntent>(onInvoke: (_) => _gangAus())}, child: tasten),
    );
  }

  Widget _titelseite(BuildContext context) {
    final l = L.of(context);
    return MFokusFang(
      onZurueck: _raus,
      child: MLaufstart(
        onLos: _beginnt ? null : _beginne,
        child: MFilmszene(
          onTippen: _beginne,
          figuren: Titelkarte(oben: l.geschichte_kapitel_zu(_k.nr), titel: Titelkarte.schrift(context, _k.titel), unten: _k.untertitel),
          text: _runde != null
              ? StimmenZeile(kapitel: _k.id)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Wer noch kein Kapitel gelöst hat, soll erst einmal hineinfinden.
                    if (_meta.kapitelGeloest > 0) SiegelWahl(an: _siegel, onWahl: (an) => setState(() => _siegel = an)),
                    StimmenZeile(kapitel: _k.id),
                  ],
                ),
          aktionen: [
            MKnopf(text: l.common_back, art: MKnopfArt.leise, onPressed: _raus),
            MKnopf(text: l.ermittlung_weiter, taste: 'E', icon: _beginnt ? Icons.hourglass_top_rounded : Icons.chevron_right_rounded, onPressed: _beginnt ? null : _beginne),
          ],
        ),
      ),
    );
  }

  /// Oben über der Karte: hinaus, was zu tun ist, Notizbuch und Orte; darunter die Runde.
  Widget _kopf(BuildContext context, {required bool breit, required bool ruhig}) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final ziel = _zielJetzt;
    final r = _runde;
    return Align(
      alignment: Alignment.topCenter,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund.withValues(alpha: 0.72), f.grund.withValues(alpha: 0)])),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(breit ? 28 : MMass.s8, breit ? MMass.s20 : MMass.s8, breit ? 28 : MMass.s8, MMass.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MNebensache(child: _KopfKnopf(icon: Icons.arrow_back_rounded, text: l.common_back, onTap: _gang == null ? _raus : _gangAus)),
                    const SizedBox(width: MMass.s8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: _gang != null
                            ? const SizedBox.shrink()
                            : ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 560),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: ZielZettel(
                                        ziel: ziel,
                                        stand: _stand,
                                        merk: _zielMerk,
                                        onTap: _ziele,
                                        hilfe: _hilfeLiegtBereit,
                                        sonst: _stand.berichtOffen ? MKnopf(text: l.ermittlung_bericht_schreiben, icon: Icons.edit_note_rounded, taste: 'Z', pad: 'X', onPressed: _bericht) : null,
                                      ),
                                    ),
                                    if (breit)
                                      ValueListenableBuilder(
                                        valueListenable: Eingabe.pad,
                                        builder: (context, amPad, _) => amPad && !_stand.berichtOffen ? const Padding(padding: EdgeInsets.only(left: 10), child: MTaste('L', pad: 'X', hell: true)) : const SizedBox.shrink(),
                                      ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: MMass.s8),
                    _KopfKnopf(icon: Icons.menu_book_rounded, text: l.ermittlung_notizbuch, taste: breit ? 'N' : null, pad: 'Y', zahl: _stand.ungelesen, onTap: ruhig ? _notizbuch : null),
                    const SizedBox(width: MMass.s8),
                    _KopfKnopf(icon: Icons.map_outlined, text: l.ermittlung_wohin, taste: breit ? 'O' : null, onTap: ruhig ? _orte : null),
                  ],
                ),
                if (_stand.mitSiegel && _gang == null) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: SiegelMarke(stand: _stand)),
                if (r != null && _gang == null)
                  Padding(
                    padding: const EdgeInsets.only(top: MMass.s8),
                    child: RundenLeiste(runde: r, satz: _satz, verpasst: _nachzulesen.length, onTap: _rundenFenster),
                  ),
                if (r != null && !r.verbunden)
                  Padding(padding: const EdgeInsets.only(top: MMass.s8), child: RundenZettel(text: l.gemeinsam_getrennt, icon: Icons.cloud_off_rounded)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Schräger Knopf im Kopf der Spielwelt; am PC mit Wort und Taste.
class _KopfKnopf extends StatelessWidget {
  const _KopfKnopf({required this.icon, required this.text, required this.onTap, this.zahl = 0, this.taste, this.pad});
  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  final int zahl;

  /// Die Taste mit derselben Wirkung, und der Knopf am Controller, wenn es einen eigenen gibt.
  final String? taste, pad;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Badge(
        isLabelVisible: zahl > 0,
        label: Text('$zahl'),
        backgroundColor: f.akzent,
        textColor: f.akzentAuf,
        child: Tooltip(
          message: text,
          child: Semantics(
            button: true,
            label: text,
            enabled: onTap != null,
            excludeSemantics: true,
            onTap: onTap,
            child: Material(
              color: f.grund.withValues(alpha: 0.78),
              shape: MSchraege(schraege: 10, side: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
                  child: taste == null
                      ? Icon(icon, color: f.papier, size: 26)
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 22, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, color: f.papier, size: 24),
                              const SizedBox(width: 10),
                              Text(text, style: s.marke.copyWith(color: f.papier, fontSize: 18)),
                              ValueListenableBuilder(
                                valueListenable: Eingabe.pad,
                                builder: (context, amPad, _) => amPad && pad == null ? const SizedBox.shrink() : Padding(padding: const EdgeInsets.only(left: 10), child: MTaste(taste!, pad: pad, hell: true)),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
