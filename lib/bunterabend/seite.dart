import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart';
import '../alibi/gemeinsam/seite.dart' show AlibirundeTisch;
import '../alibi/gemeinsam/tisch.dart' show Alibitisch;
import '../alibi/spiel.dart' show Teilnehmer;
import '../alibi/teile.dart' show Tischseite;
import '../alibi/weiterreichen.dart';
import '../alibi/zeichen.dart' show stiftfarben;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/gemeinsam/seite.dart' show ZeugenrundeTisch;
import '../augenzeuge/gemeinsam/tisch.dart' show Zeugentisch;
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../butler/bilder.dart' show Butlerbild, maleEmpfang;
import '../ermittlung/gemeinsam/reihum.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../grosse_buehne/handblick.dart';
import '../grosse_buehne/tafel.dart' show Aufdeckung;
import '../kabinett/gemeinsam/seite.dart' show WettrundeTisch;
import '../kabinett/siegerehrung.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stammrunde/melden.dart';
import '../stammrunde/stand.dart' show Glanz;
import '../stil/stil.dart';
import '../geruecht/seite.dart' show GeruechtrundeTisch;
import '../gesucht/gemeinsam/seite.dart' show FahndungsrundeTisch;
import '../gesucht/gemeinsam/tisch.dart' show Fahndungstisch;
import '../hotel/gemeinsam/seite.dart' show HotelrundeTisch;
import '../hotel/stand.dart' show Hotelstand;
import '../unruh/runde.dart' show UnruhrundeTisch;
import 'ansagerin.dart';
import 'buehne.dart';
import 'gross/saal.dart';
import 'nummer.dart';
import 'nummern/butler.dart';
import 'nummern/ergebnis.dart';
import 'nummern/loesung.dart';
import 'nummern/vonuns.dart';
import 'programm.dart';
import 'reihum.dart';
import 'tisch.dart';
import 'vorhang/notizbuch.dart';
import 'vorhang/staffel.dart';
import 'vorhang/teile.dart';
import 'vorhang/theaterhaus.dart';
import 'vorrat.dart';
import 'zwischen.dart';

/// „Der bunte Abend“ (Route `/bunterabend`): alle Partyspiele in einem Programm. Ohne Runde geht es dorthin, wo man sich trifft.
class BunterabendSeite extends StatefulWidget {
  const BunterabendSeite({super.key, this.vorrat, this.sekunden});

  /// Nur für Tests und Bilder: die Texte, und eine Uhr für „Um die Wette“, die nur tickt, wenn man es ihr sagt.
  final Bunterabendvorrat? vorrat;
  final Stream<void>? sekunden;

  @override
  State<BunterabendSeite> createState() => _BunterabendSeiteState();
}

class _BunterabendSeiteState extends State<BunterabendSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.bunterabend;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'bunterabend', child: BunterabendTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat, sekunden: widget.sekunden));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.bunterabendTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class BunterabendTisch extends StatefulWidget {
  const BunterabendTisch({super.key, required this.runde, this.vorrat, this.sekunden, this.onRaus});
  final Ermittlungsrunde runde;
  final Bunterabendvorrat? vorrat;
  final Stream<void>? sekunden;

  /// Wohin es hinausgeht, wenn nicht zur Runde.
  final VoidCallback? onRaus;

  @override
  State<BunterabendTisch> createState() => BunterabendTischState();
}

class BunterabendTischState extends State<BunterabendTisch> with Inhaltholer<BunterabendTisch>, AmTisch<BunterabendTisch, Buntertisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  String get spielId => RundenKapitel.bunterabend;
  @override
  Buntertisch neuerTisch() => Buntertisch(_v!.regeln);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'applaus', text: l.bunt_ruf_applaus),
    (id: 'bravo', text: l.bunt_ruf_bravo),
    (id: 'buh', text: l.bunt_ruf_buh),
    (id: 'glueck', text: l.bunt_ruf_glueck),
    (id: 'spannend', text: l.bunt_ruf_spannend),
    (id: 'schnell', text: l.alibi_ruf_schnell),
  ];

  static const _stufen = [1, 3, 4];

  Bunterabendvorrat? _v;
  bool _stelltAuf = false;
  Abendlaenge _laenge = Abendlaenge.normal;
  int _stufe = 1;

  /// Für den nächsten Start: ein Abend der Staffel statt eines freien Programms, und welcher.
  bool _staffel = false;
  int? _folge;

  /// Wen man selbst ausgeschlossen hat, je Person vor diesem Gerät, und wen man gleich anklagt.
  final Map<String, Set<int>> _striche = {};
  Set<int> get _gestrichen => _striche[meineId] ??= {};
  int? _verdacht;

  /// Die Seite der laufenden Nummer hängt an der Folge, solange sie läuft.
  late final _nummernfolge = Innenfolge(aussen: () => folge, lies: () => tisch.nummernzuege, huelle: () => ['n', tisch.nummernlauf]);

  /// Die eigene Antwort in der kurzen Nummer, schon bevor sie bei allen angekommen ist.
  int? _antwort;

  /// Sagt nur auf dem Gerät an, aus dem auch die Kapelle kommt.
  Ansagerin? _philomena;

  /// Das volle Glas ist wieder fort.
  bool _glasWeg = false;

  // --- Für die große Bühne (`gross/saal.dart`) ---
  Ansagerin? get ansagerin => _philomena;
  Bunterabendvorrat get vorrat => _v!;
  List<String> get ansagetext => _ansagetext(tisch);
  Folge? get folgeJetzt => _folgeJetzt;
  Widget kopf(int platz, double groesse) => Kopf(_platz(tisch.leute[platz]), stiftVon(tisch.leute[platz].id), groesse: groesse, name: false);

  /// Solange die Bühne noch aufdeckt, verrät das Handy nichts und geht auch nicht weiter.
  Timer? _spannung;
  bool get _gespannt => _spannung?.isActive ?? false;
  void _warteAufBuehne(Duration dauer) => _spannung = Timer(dauer, () {
    if (mounted) setState(() {});
  });

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      _setz();
    } else {
      hole(() async {
        final v = await Bunterabendvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        _setz();
      });
    }
  }

  void _setz() {
    setzDich();
    if (folge case final Reihumfolge f) f.fuerAlle = (was) => fuerAlle(tisch, was);
    _reiche();
  }

  @override
  void dispose() {
    _nummernfolge.dispose();
    _philomena?.dispose();
    _spannung?.cancel();
    super.dispose();
  }

  @override
  Object? stelle() => (tisch.phase, tisch.nr, tisch.ort);

  /// Bis es achtmal geklingelt hat, vergeht eine Weile. Vorher geht niemand über andere hinweg.
  @override
  Duration get geduldsfaden => tisch.phase == Buntphase.zwischen && const {Nummernart.butler, Nummernart.applaus, Nummernart.fehlt}.contains(tisch.art) ? const Duration(seconds: 90) : super.geduldsfaden;

  @override
  void geaendert(Object? vorher) {
    _nummernfolge.melde();
    _reiche();
    if (vorher == stelle()) return;
    _spannung?.cancel();
    // Kapelle und Ansagerin sitzen in dem Gerät, das eingeladen hat, damit sie in einem Zimmer
    // nicht aus allen Handys zugleich kommen. Wer weit weg ist, schaltet sie bei sich ein.
    final klang = Klang.instanz, t = tisch, saal = runde.fuehrtKlang || Musikregie.instanz.gastHoert.value;
    _philomena?.still();
    switch (t.phase) {
      case Buntphase.vorspiel:
        _stelltAuf = false;
        _striche.clear();
        if (!saal) return klang.spiele('tisch_glocke', laut: 0.7);
        klang.spiele('bunt_tusch', laut: 0.8);
        _sagt(_folgeJetzt!.vorspiel, warte: const Duration(milliseconds: 2500));
      case Buntphase.kulisse:
        if (t.ort == null) {
          klang.spiele('tuer', laut: 0.6);
        } else if (t.hinten == meineId) {
          klang.spiele('blatt');
        }
      case Buntphase.fund:
        klang.spiele('stempel', laut: 0.7);
      case Buntphase.verdacht:
        klang.spiele(saal ? 'bunt_wirbel' : 'aufhorchen', laut: 0.7);
        // Bevor jemand angeklagt wird, sagt jede verdächtige Person noch einmal ihren Satz.
        if (saal) (_philomena ??= Ansagerin()).sprecht([for (final p in _folgeJetzt!.leute) (wer: p.wer, text: p.sagt)], warte: const Duration(milliseconds: 3600));
      case Buntphase.gestaendnis:
        final richtig = t.einGeraet ? t.leute.any((p) => t.lagRichtig(p.id)) : t.lagRichtig(meineId);
        if (saal) klang.spiele('bunt_schlag', laut: 0.8);
        klang.spiele(richtig ? 'erfolg' : 'pech', laut: 0.7, nach: const Duration(milliseconds: 900));
        if (saal) (_philomena ??= Ansagerin()).sprecht(_folgeJetzt!.loesung, warte: const Duration(milliseconds: 2800));
        if (runde.buehne) return;
        meta.bunterabend.merkeFolge(t.folge!, richtig: richtig);
      case Buntphase.ansage:
        _stelltAuf = false;
        if (!saal) return klang.spiele('tisch_glocke', laut: 0.7);
        final schluss = t.letzte && t.nr > 0;
        klang.spiele(schluss ? 'bunt_wirbel' : 'bunt_tusch', laut: 0.8);
        _sagt(_ansagetext(t), warte: Duration(milliseconds: schluss ? 4200 : 2500));
      case Buntphase.zwischen:
        // Erst geht der Vorhang auf.
        if (saal && t.art == Nummernart.vonuns) _sagt([_v!.fragen[t.frage]], warte: Vorhangwechsel.dauer);
      case Buntphase.aufloesung:
        final spannung = Aufdeckung.dauer(t.art == Nummernart.vonuns ? 3 : t.antworten.length);
        if (runde.buehne) {
          // Erst der Wirbel, und wenn die Besten aufgedeckt sind, der Schlag.
          klang
            ..spiele('bunt_wirbel', laut: 0.7)
            ..spiele('bunt_schlag', laut: 0.8, nach: spannung)
            ..spiele('bunt_applaus', laut: 0.7, nach: spannung + const Duration(milliseconds: 500));
          return;
        }
        if (t.art == Nummernart.vonuns) meta.bunterabend.merkeGehabt(t.bekannt.fragen);
        if (schautHoch) return _warteAufBuehne(spannung);
        if (saal) klang.spiele('bunt_schlag', laut: 0.7);
        klang.spiele(t.einGeraet || (t.leute.elementAtOrNull(t.platz(meineId) ?? -1)?.dazu ?? 0) > 1 ? 'erfolg' : 'stempel', laut: 0.7, nach: Duration(milliseconds: saal ? 700 : 0));
      case Buntphase.tafel:
        if (schautHoch) _warteAufBuehne(const Duration(milliseconds: 2600));
        if (!saal) return runde.hatBuehne ? null : klang.einmal('szene_klatschen', laut: 0.5);
        klang.spiele('bunt_applaus', laut: 0.8);
        _sagt([_v!.tafel(t.lage, t.saat, t.rangfolge.first.name)], warte: const Duration(milliseconds: 1800));
      case Buntphase.ende:
        if (!runde.buehne) meta.bunterabend.merkeEnde(gewonnen: !t.einGeraet && t.rangfolge.first.id == meineId);
        final rang = t.rangfolge;
        insBuch([for (final p in rang) (p.id, p.name)], sieger: spitze(rang, (p) => p.punkte).take(1), glanz: {Glanz.buehne: spitze(rang, (p) => p.siege), Glanz.beliebt: spitze(rang, (p) => p.stimmen)});
        if (!saal) return runde.hatBuehne ? null : klang.einmal('szene_klatschen');
        klang
          ..spiele('bunt_tusch', laut: 0.8)
          ..spiele('bunt_jubel', laut: 0.9, nach: const Duration(milliseconds: 1300));
        _sagt([_v!.tafel('schluss', t.saat, t.rangfolge.first.name)], warte: const Duration(milliseconds: 4200));
      case Buntphase.nummer:
    }
  }

  void _sagt(List<String> was, {required Duration warte}) => (_philomena ??= Ansagerin()).sag(was, warte: warte);

  /// Was auf der Karte unter der Bühne steht: ein Satz zum Abend, wenn einer passt, und dann die Nummer.
  List<String> _ansagetext(Buntertisch t) => [
    if (t.umgestellt) _v!.umgestellt(t.saat) else if (t.nr == 0) _v!.eroeffnung(t.saat) else if (t.letzte) _v!.letzte(t.saat),
    _v!.ansage(t.art, t.saat),
  ];

  @override
  void neuerSchritt() {
    _antwort = _verdacht = null;
    _glasWeg = false;
  }

  void los() => ziehFrei(['los', math.Random().nextInt(1 << 30), _laenge.index, _stufe, [...meta.alibi.gehabt], [...meta.augenzeuge.gehabt], [...meta.bunterabend.gehabt], Fahndungstisch.packe([for (final f in _v!.gesucht.faecher) meta.gesucht.gesehen(f.id)]), [for (var nr = 1; nr <= Hotelstand.zimmer; nr++) if (meta.hotel.bekannt(nr)) nr - 1], tisch.vorrat.fassung, sprache.value, _staffel ? _gewaehlt : -1, runde.einGeraet ? 1 : 0]);

  int get _gewaehlt => _folge ?? meta.bunterabend.naechsteFolge(_v!.staffel.folgen.length);
  Folge? get _folgeJetzt => switch (tisch.folge) { final f? => _v!.staffel.folgen[f], null => null };

  // --- Ein Gerät für alle ----------------------------------------------------------

  Reihumrunde? get _reihum => switch (runde) { final Reihumrunde r => r, _ => null };

  /// Wer das Gerät gerade für etwas Geheimes übernommen hat, und welche Seite für alle schon gelesen ist.
  Object? _uebernommen, _gelesen;
  Dran? get _dran => _reihum == null || !tisch.laeuft || tisch.andereFassung ? null : dran(tisch, meineId);
  (int, int, Dran) _stand(Dran d) => (tisch.schritt, tisch.nummer?.schritt ?? 0, d);

  Vorseite? get _vorseite => switch (_reihum == null ? null : vorseite(tisch)) { final v? when _gelesen != (tisch.nummernlauf, v) => v, _ => null };

  /// Wem das Gerät erst noch in die Hand gegeben werden muss.
  Dran? get _verdeckt => switch (_dran) { final d? when d.art != Dranart.offen && _uebernommen != _stand(d) => d, _ => null };

  /// Sieht gerade nur eine Person auf das Gerät?
  bool get _unterVierAugen => _reihum == null || switch (_dran) { final d? => d.art != Dranart.offen && _verdeckt == null, null => false };

  /// Wer vor aller Augen dran ist, bekommt das Gerät ohne Zwischenseite.
  void _reiche() {
    if (_dran case final d? when d.art == Dranart.offen) _reihum!.gibWeiter(d.wer);
  }

  void _uebernimm(Dran d) {
    Klang.instanz.spiele('blatt', laut: 0.5);
    _reihum!.gibWeiter(d.wer);
    setState(() => _uebernommen = _stand(d));
  }

  /// Seiten, an denen sonst niemand etwas täte: gemeinsam lesen, reden und das Gerät weitergeben.
  Widget _amTisch(BuildContext context) {
    final l = L.of(context), t = tisch;
    if (_vorseite case final v?) {
      final spiel = switch (t.nummer) { Alibitisch(:final spiel?) => spiel, _ => null };
      for (final p in spiel?.leute ?? const <Teilnehmer>[]) {
        p.look = lookVon(p.gast);
      }
      final beraten = v == Vorseite.beraten, skizze = t.art == Nummernart.skizze;
      return _seite(
        context,
        key: ValueKey('reihum-${v.name}-${t.nummernlauf}'),
        titel: beraten ? l.alibi_beraten : t.art.titel(l),
        text: beraten ? (skizze ? l.alibi_beraten_skizze : l.alibi_beraten_text) : null,
        knoepfe: [MKnopf(key: const ValueKey('reihum-weiter'), text: beraten ? l.alibi_abstimmen : l.reihum_bereit, icon: beraten ? Icons.how_to_vote_rounded : Icons.arrow_forward_rounded, gross: true, onPressed: () => setState(() => _gelesen = (t.nummernlauf, v)))],
        child: VorseiteBild(v, t),
      );
    }
    final d = _verdeckt!, bauen = d.art == Dranart.bauen, zeuge = switch (t.nummer) { final Zeugentisch z when bauen => t.platz(z.zeuge), _ => null }, name = t.leute[zeuge ?? t.platz(d.wer)!].name;
    return _seite(
      context,
      key: ValueKey('reihum-${_stand(d)}'),
      titel: bauen ? l.reihum_bauen : l.reihum_dran(name),
      text: uebergabetext(l, t, d, name),
      knoepfe: [MKnopf(key: const ValueKey('reihum-ich'), text: bauen ? l.reihum_bereit : l.alibi_bin_ich(name), icon: bauen ? Icons.groups_rounded : Icons.person_rounded, gross: true, onPressed: () => _uebernimm(d))],
      child: Weiterreichen(leute: [for (final p in t.leute) _platz(p)], zu: t.platz(d.wer)!, ausser: zeuge),
    );
  }

  /// Am gemeinsamen Gerät kann, wer zufällig zuletzt dran war, Muster in Uhr und Haus nicht mitlernen.
  int get _saatFuerMich => _saatVon(_ich ?? 0);
  int _saatVon(int platz) => tisch.einGeraet ? tisch.saat + 104729 * platz : tisch.saat;

  @override
  void raus() => widget.onRaus == null ? super.raus() : widget.onRaus!();

  /// Die Nummer mit den acht Klingeln braucht die ganze Bühne.
  bool get _dient => !tisch.ruht && !tisch.andereFassung && tisch.phase == Buntphase.zwischen && tisch.art == Nummernart.butler && _verdeckt == null && _ich != null && _antwort == null && !tisch.antworten.containsKey(meineId);

  Widget _klingelt(BuildContext context) => Butlernummer(
    key: ValueKey('bunt-butler-${tisch.nr}-$meineId'),
    vorrat: _v!.butler,
    saat: _saatFuerMich,
    stufe: tisch.stufe,
    // Am gemeinsamen Gerät weiß niemand, wer was schon kennt.
    kennt: (id) => !tisch.einGeraet && meta.butler.konnte(id) > 0,
    gemaechlich: meta.butler.gemaechlich,
    laut: tisch.einGeraet,
    onRaus: raus,
    onFertig: (lauf) {
      if (!tisch.einGeraet) meta.butler.merkeRunde(lauf.ergebnis);
      _gib(lauf.antwort);
    },
  );

  void _gib(int zahl) {
    if (_antwort != null || tisch.phase != Buntphase.zwischen) return;
    setState(() => _antwort = zahl);
    zieh('antwort', zahl);
  }

  Platz _platz(Buntgast t) => (look: lookVon(t.id), name: t.name);
  String _namen(Iterable<int> plaetze) => [for (final i in plaetze) tisch.leute[i].name].join(', ');
  int? get _ich => tisch.platz(meineId);

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_v == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    final t = tisch, aufstellen = t.leute.isEmpty || _stelltAuf;
    // Der Vorhang fällt nur vor etwas, das man spielt, und vor dem Schlussapplaus.
    final Object? akt = aufstellen || t.ruht || t.andereFassung
        ? null
        : switch (t.phase) { Buntphase.nummer => ('n', t.nummernlauf), Buntphase.zwischen => ('z', t.nr), Buntphase.ende => 'ende', _ => null };
    return Vorhangwechsel(
      akt: akt,
      child: !aufstellen && !t.ruht && !t.andereFassung && t.phase == Buntphase.nummer
          ? (_reihum == null ? _nummer(context) : _nummerReihum(context))
          : !aufstellen && _dient
          ? AkteThema(akte: 'butler', child: mitZuruf(context, _klingelt(context)))
          : runde.buehne
          ? MZurueck(onZurueck: raus, child: Buntsaal(this))
          : MZurueck(onZurueck: raus, child: mitZuruf(context, aufstellen ? _aufstellung(context) : (_verdeckt != null ? _amTisch(context) : _inhalt(context)))),
    );
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), t = tisch;
    if (t.andereFassung) return meldung(context, titel: l.bunt_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht) return meldung(context, titel: l.alibi_ruht, text: l.bunt_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (t.phase) {
      Buntphase.vorspiel => SpielMusik(ort: bunteAnsage, child: _vorspiel(context)),
      Buntphase.kulisse => SpielMusik(ort: bunteKulisse, child: _kulisse(context)),
      Buntphase.fund => SpielMusik(ort: bunteKulisse, child: _fund(context)),
      Buntphase.verdacht => SpielMusik(ort: bunteKulisse, child: _anklage(context)),
      Buntphase.gestaendnis => SpielMusik(ort: bunteKulisse, child: _gestaendnis(context)),
      Buntphase.ansage || Buntphase.nummer => SpielMusik(ort: bunteAnsage, child: _ansage(context)),
      Buntphase.zwischen => _zwischen(context),
      Buntphase.aufloesung => _aufloesung(context),
      Buntphase.tafel => _tafel(context),
      Buntphase.ende => _ende(context),
    };
  }

  /// Während das Gerät wandert, bleibt das Spiel darunter stehen und behält, wie weit es war.
  Widget _nummerReihum(BuildContext context) {
    final weg = _vorseite != null || _verdeckt != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(offstage: weg, child: TickerMode(enabled: !weg, child: ExcludeFocus(excluding: weg, child: _nummer(context)))),
        if (weg) AkteThema(akte: tisch.art.akte, child: Builder(builder: (context) => MZurueck(onZurueck: raus, child: _amTisch(context)))),
      ],
    );
  }

  /// Ein ganzes Spiel läuft als Nummer mit: dieselben Seiten wie sonst, nur mit unserer Zugfolge.
  Widget _nummer(BuildContext context) {
    final l = L.of(context), t = tisch, schluessel = ValueKey('bunt-nummer-${t.nummernlauf}');
    // Beim falschen Alibi heißt schon die Seite darunter wie die Runde.
    final name = t.art.alibi == null ? t.art.titel(l) : l.alibi_titel;
    final neben = Nebentisch(folge: _nummernfolge, marke: '${l.bunt_nummer(t.nr + 1, t.programm.length)} · $name', raus: raus);
    // Zu jedem Spiel läuft seine eigene Musik.
    final musik = switch (t.art) { Nummernart.zug => Routes.zeugenrunde, Nummernart.wette => Routes.wettrunde, Nummernart.unruh => Routes.unruhRunde, Nummernart.geruecht => Routes.geruechtrunde, Nummernart.gesucht => Routes.gesuchtrunde, Nummernart.hotel => Routes.hotelrunde, _ => Routes.alibirunde };
    return AkteThema(
      akte: t.art.akte,
      child: SpielMusik(ort: musik, child: switch (t.art) {
        Nummernart.zug => ZeugenrundeTisch(key: schluessel, runde: runde, vorrat: _v!.zeugen, neben: neben),
        Nummernart.wette => WettrundeTisch(key: schluessel, runde: runde, werkstatt: _v!.werkstatt, sekunden: widget.sekunden, neben: neben),
        Nummernart.unruh => UnruhrundeTisch(key: schluessel, runde: runde, vorrat: _v!.unruh, neben: neben),
        Nummernart.geruecht => GeruechtrundeTisch(key: schluessel, runde: runde, vorrat: _v!.geruecht, neben: neben),
        Nummernart.hotel => HotelrundeTisch(key: schluessel, runde: runde, vorrat: _v!.hotel, neben: neben),
        Nummernart.gesucht => FahndungsrundeTisch(key: schluessel, runde: runde, vorrat: _v!.gesucht, neben: neben),
        _ => AlibirundeTisch(key: schluessel, runde: runde, vorrat: _v!.alibi, neben: neben),
      }),
    );
  }

  Widget _seite(BuildContext context, {Key? key, String? marke, required String titel, String? text, required List<Widget> knoepfe, bool rollt = true, required Widget child}) {
    final l = L.of(context), t = tisch, fehlen = t.fehlen, ich = _ich;
    return Tischseite(
      key: key,
      marke: marke ?? l.bunt_nummer(t.nr + 1, t.programm.length),
      titel: titel,
      text: text,
      rollt: rollt,
      onZu: raus,
      kopf: tischkopf(
        context,
        Tischleiste(
          leute: [for (final p in t.leute) _platz(p)],
          da: [for (final p in t.leute) t.sitzt(p.id)],
          dran: const {},
          // An einem Gerät gehen in großen Nummern und hinter den Vorhang immer nur Einzelne, da gibt es nichts abzuhaken.
          fertig: t.laeuft && !(runde.einGeraet && (t.phase == Buntphase.nummer || t.phase == Buntphase.kulisse)) ? {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i)) i} : const {},
          blase: leistenruf(context),
          rufe: runde.einGeraet ? const [] : zurufe(l),
          onRuf: rufe,
        ),
      ),
      knoepfe: [
        if (ungeduldig && fehlen.isNotEmpty && ich != null && !fehlen.contains(ich))
          MKnopf(key: const ValueKey('bunt-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  /// Der Knopf, mit dem alle zusammen weitergehen, und was dasteht, wenn man selbst schon so weit ist.
  List<Widget> _weiter(String wort, IconData zeichen, {bool gross = false}) =>
      [if (_ich != null && !_gespannt && !tisch.bereit(meineId)) MKnopf(key: const ValueKey('bunt-weiter'), text: wort, icon: zeichen, gross: gross, onPressed: () => zieh('bereit'))];
  String? _fehltNoch(L l) => _ich != null && tisch.bereit(meineId) ? l.gemeinsam_fehlt(_namen(tisch.fehlen)) : null;

  /// Neben einer großen Bühne steht auf dem Handy nur, was einen selbst angeht.
  Widget _handblick({int? dazu, String? zeile, List<String> ehren = const [], bool blick = true}) {
    final t = tisch, ich = _ich;
    if (ich == null) return const SizedBox.shrink();
    final p = t.leute[ich], gespannt = _gespannt;
    return Handblick(
      ich: _platz(p),
      farbe: stiftVon(p.id),
      punkte: gespannt || t.nr == 0 && t.phase != Buntphase.aufloesung && t.phase != Buntphase.tafel && t.phase != Buntphase.ende ? null : p.punkte,
      platz: gespannt || t.phase != Buntphase.tafel && t.phase != Buntphase.ende ? null : 1 + t.leute.where((x) => x.punkte > p.punkte).length,
      dazu: gespannt ? null : dazu,
      zeile: gespannt ? L.of(context).saal_gleich : zeile,
      ehren: gespannt ? const [] : ehren,
      blick: blick,
    );
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), eins = runde.einGeraet, fehlt = tisch.sitze.length < (eins ? Buntertisch.mindestensReihum : Buntertisch.mindestens);
    final ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15), text = s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3);
    List<Widget> wahl<T>(String titel, String kennung, List<(T, String)> was, T jetzt, ValueChanged<T> setze) => [
      Text(titel, style: ueber),
      const SizedBox(height: MMass.s8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, (wert, wort)) in was.indexed)
            Semantics(
              selected: wert == jetzt,
              child: MKnopf(key: ValueKey('bunt-$kennung-$i'), text: wort, art: wert == jetzt ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => setState(() => setze(wert))),
            ),
        ],
      ),
      const SizedBox(height: MMass.s12),
    ];
    return Tischseite(
      key: const ValueKey('bunt-tisch'),
      marke: eins ? l.reihum_titel : '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.bunt_titel,
      text: fuehrt ? null : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('bunt-los'), text: l.bunt_los, icon: Icons.theater_comedy_rounded, gross: true, onPressed: fehlt ? null : los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Buehne(hoehe: breit ? 270 : 190),
          const SizedBox(height: MMass.s20),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 118 : 74)],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlt) Text(l.gemeinsam_ab_zwei, style: text.copyWith(fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s20),
          if (fuehrt) ...[
            ...wahl(l.vorhang_was, 'was', [(false, l.vorhang_frei), (true, l.vorhang_titel)], _staffel, (x) => _staffel = x),
            if (_staffel)
              Staffelwahl(staffel: _v!.staffel, stand: meta.bunterabend, gewaehlt: _gewaehlt, onWahl: (n) => setState(() => _folge = n))
            else
              ...wahl(l.bunt_laenge, 'laenge', [for (final x in Abendlaenge.frei) (x, l.bunt_nummern(x.muster.length))], _laenge, (x) => _laenge = x),
            Text(l.kab_turnier_dauer((_staffel ? Abendlaenge.staffel : _laenge).minuten(tisch.sitze.length, einGeraet: eins)), style: text),
            const SizedBox(height: MMass.s20),
            ...wahl(l.kab_turnier_schwer, 'stufe', [(_stufen[0], l.kab_turnier_leicht), (_stufen[1], l.kab_turnier_mittel), (_stufen[2], l.kab_turnier_hart)], _stufe, (n) => _stufe = n),
            const SizedBox(height: MMass.s12),
          ],
          Schritte([l.bunt_1, l.bunt_2, l.bunt_3]),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _ansage(BuildContext context) {
    final l = L.of(context), t = tisch, breit = MRahmen.doppelseite(context);
    return _seite(
      context,
      key: ValueKey('bunt-ansage-${t.nr}'),
      titel: t.art.titel(l),
      text: _fehltNoch(l),
      knoepfe: _weiter(l.bunt_los, Icons.theater_comedy_rounded, gross: true),
      child: Column(
        children: [
          if (schautHoch) _handblick() else ...[Buehne(hoehe: breit ? 290 : 210, ansagerin: _philomena), Ansagekarte(_ansagetext(t).join(' '))],
          if (t.funde.length == t.nr) ?_schweigen(context),
          const SizedBox(height: MMass.s24),
          if (!schautHoch) ...[
            Programmzettel(programm: t.programm, jetzt: t.nr, vorn: {for (final e in t.vorn.entries) e.key: [for (final id in e.value) t.leute[t.platz(id)!].name]}),
            const SizedBox(height: MMass.s24),
          ],
          if (t.folge != null) ...[_notizbuch(streichen: true), const SizedBox(height: MMass.s24)],
        ],
      ),
    );
  }

  // --- Hinter dem Vorhang ---

  /// Alle gezeigten Funde und die eigenen.
  Widget _notizbuch({bool streichen = false, int? gewaehlt, ValueChanged<int>? onWahl}) {
    // Schauen alle auf dasselbe Gerät, bleibt weg, was nur eine Person weiß.
    final t = tisch, folge = _folgeJetzt!, privat = _unterVierAugen;
    return Notizbuch(
      folge: folge,
      leute: _v!.staffel.leute,
      funde: [for (final f in t.funde) if (f.gezeigt || (privat && f.wer == meineId)) _notiz(f)],
      gestrichen: privat ? _gestrichen : const {},
      onStrich: streichen && privat ? (i) => setState(() => _gestrichen.contains(i) ? _gestrichen.remove(i) : _gestrichen.add(i)) : null,
      gewaehlt: gewaehlt,
      onWahl: onWahl,
      ansagerin: onWahl != null || tisch.phase == Buntphase.verdacht ? _philomena : null,
    );
  }

  /// Wer zuletzt hinter dem Vorhang war und nichts davon erzählt.
  Widget? _schweigen(BuildContext context) => switch (tisch.funde.lastOrNull) {
    final f? when !f.gezeigt => Padding(
      padding: const EdgeInsets.symmetric(vertical: MMass.s12),
      child: Text(
        f.wer == meineId && _unterVierAugen ? L.of(context).vorhang_du_schweigst : L.of(context).vorhang_schweigt(tisch.leute[tisch.platz(f.wer)!].name),
        textAlign: TextAlign.center,
        style: MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 21 : 18, fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell),
      ),
    ),
    _ => null,
  };

  Notiz _notiz(Fund f) {
    final o = _folgeJetzt!.orte[f.ort];
    return (ort: o.ort, text: o.text, von: tisch.leute[tisch.platz(f.wer)!].name, geheim: !f.gezeigt);
  }

  Widget _vorspiel(BuildContext context) {
    final l = L.of(context), folge = _folgeJetzt!, breit = MRahmen.doppelseite(context);
    return _seite(
      context,
      key: const ValueKey('vorhang-vorspiel'),
      marke: l.vorhang_titel,
      titel: l.vorhang_abend(folge.nr + 1, folge.titel),
      text: _fehltNoch(l),
      knoepfe: _weiter(l.vorhang_helfen, Icons.search_rounded, gross: true),
      child: Column(
        children: [
          if (schautHoch) _handblick() else Buehne(hoehe: breit ? 290 : 210, ansagerin: _philomena),
          if (!schautHoch) for (final (i, satz) in folge.vorspiel.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 10), child: Ansagekarte(satz, zipfel: i == 0)),
          const SizedBox(height: MMass.s24),
          _notizbuch(),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _kulisse(BuildContext context) {
    final l = L.of(context), t = tisch, folge = _folgeJetzt!, wer = t.leute[t.platz(t.hinten!)!].name;
    if (t.hinten != meineId) return _seite(context, key: ValueKey('vorhang-warten-${t.nr}'), titel: l.vorhang_dort(wer), text: l.vorhang_dort_text, knoepfe: const [], child: _notizbuch(streichen: true));
    if (t.ort case final o?) {
      return _seite(
        context,
        key: ValueKey('vorhang-gefunden-${t.nr}'),
        titel: l.vorhang_gefunden,
        text: l.vorhang_gefunden_text,
        knoepfe: [
          MKnopf(key: const ValueKey('vorhang-zeigen'), text: l.vorhang_zeigen, icon: Icons.visibility_rounded, onPressed: () => zieh('zeig', 1)),
          MKnopf(key: const ValueKey('vorhang-behalten'), text: l.vorhang_behalten, art: MKnopfArt.zweit, icon: Icons.visibility_off_rounded, onPressed: () => zieh('zeig', 0)),
        ],
        child: Fundkarte((ort: folge.orte[o].ort, text: folge.orte[o].text, von: '', geheim: true), gross: true),
      );
    }
    return _seite(
      context,
      key: ValueKey('vorhang-haus-${t.nr}'),
      titel: l.vorhang_du_darfst,
      text: l.vorhang_du_darfst_text,
      knoepfe: const [],
      child: Theaterhaus(
        offen: {for (final o in t.offeneOrte) folge.orte[o].ort},
        gesehen: {for (final f in t.funde) folge.orte[f.ort].ort},
        onOrt: (o) => zieh('schau', folge.orte.indexWhere((x) => x.ort == o)),
      ),
    );
  }

  Widget _fund(BuildContext context) {
    final l = L.of(context), n = _notiz(tisch.funde.last);
    return _seite(
      context,
      key: ValueKey('vorhang-fund-${tisch.nr}'),
      titel: tisch.funde.last.wer == meineId && !runde.einGeraet ? l.vorhang_gefunden : l.vorhang_fund_von(n.von),
      text: _fehltNoch(l),
      knoepfe: _weiter(l.abend_weiter, Icons.arrow_forward_rounded),
      child: Column(children: [if (schautHoch) _handblick() else Fundkarte((ort: n.ort, text: n.text, von: '', geheim: false), gross: true), const SizedBox(height: MMass.s24), _notizbuch(streichen: true), const SizedBox(height: MMass.s24)]),
    );
  }

  Widget _anklage(BuildContext context) {
    final l = L.of(context), t = tisch, folge = _folgeJetzt!, meiner = t.verdacht[meineId], fertig = meiner != null || _ich == null;
    return _seite(
      context,
      key: const ValueKey('vorhang-anklage'),
      marke: l.vorhang_abend(folge.nr + 1, folge.titel),
      titel: fertig ? l.vorhang_steht : l.vorhang_verdacht,
      text: fertig ? l.gemeinsam_fehlt(_namen(t.fehlen)) : l.vorhang_verdacht_text(Buntertisch.richtigPunkte),
      knoepfe: [
        if (!fertig)
          if (_verdacht case final x?) MKnopf(key: const ValueKey('vorhang-klage'), text: l.vorhang_war_es(_v!.staffel.leute[folge.leute[x].wer]!.name), icon: Icons.gavel_rounded, gross: true, onPressed: () => zieh('verdacht', x)),
      ],
      child: Column(children: [?_schweigen(context), _notizbuch(gewaehlt: meiner ?? _verdacht, onWahl: fertig ? null : (i) => setState(() => _verdacht = i))]),
    );
  }

  Widget _gestaendnis(BuildContext context) {
    final l = L.of(context), t = tisch, folge = _folgeJetzt!, leute = _v!.staffel.leute, breit = MRahmen.doppelseite(context), s = MSchrift.von(context), text = s.text.copyWith(fontSize: breit ? 21 : 18, height: 1.3);
    final wer = leute[folge.leute[folge.tat].wer]!, richtig = [for (final (i, p) in t.leute.indexed) if (t.verdacht.containsKey(p.id) && t.lagRichtig(p.id)) i];
    return _seite(
      context,
      key: const ValueKey('vorhang-gestaendnis'),
      marke: l.vorhang_abend(folge.nr + 1, folge.titel),
      titel: l.vorhang_loesung(wer.name),
      text: _fehltNoch(l) ?? (richtig.isEmpty ? l.vorhang_niemand : l.vorhang_richtig(_namen(richtig))),
      knoepfe: _weiter(l.kab_turnier_zum_ende, Icons.emoji_events_rounded),
      child: schautHoch ? _handblick(dazu: t.lagRichtig(meineId) ? Buntertisch.richtigPunkte : 0) : Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Buehne(hoehe: breit ? 290 : 210, look: wer.look, wer: folge.leute[folge.tat].wer, ansagerin: _philomena),
          const SizedBox(height: MMass.s16),
          Wortwechsel(zeilen: folge.loesung, leute: leute, ansagerin: _philomena),
          const SizedBox(height: MMass.s12),
          Text(l.vorhang_zettel, style: text),
          const SizedBox(height: MMass.s8),
          Zettel(folge.zettel),
          const SizedBox(height: MMass.s16),
          for (final f in t.funde)
            if (!f.gezeigt) ...[
              Text(l.vorhang_behielt(t.leute[t.platz(f.wer)!].name), style: text),
              const SizedBox(height: 6),
              Fundkarte((ort: folge.orte[f.ort].ort, text: folge.orte[f.ort].text, von: '', geheim: false)),
              const SizedBox(height: MMass.s12),
            ],
          const SizedBox(height: MMass.s12),
        ],
      ),
    );
  }

  Widget _zwischen(BuildContext context) {
    final l = L.of(context), t = tisch, meins = t.antworten[meineId] ?? _antwort, fertig = meins != null || _ich == null, key = ValueKey('bunt-${t.art.name}-${t.nr}-$meineId'), saat = _saatFuerMich;
    final (titel, text) = t.art == Nummernart.vonuns ? (l.bunt_vonuns, l.bunt_vonuns_text) : spielfrage(l, t.art, saat: saat, glasWeg: _glasWeg);
    return _seite(
      context,
      titel: fertig ? l.bunt_abgegeben : titel,
      text: fertig ? l.gemeinsam_fehlt(_namen(t.fehlen)) : text,
      knoepfe: const [],
      rollt: t.art == Nummernart.vonuns,
      child: switch (t.art) {
        Nummernart.vonuns => VonunsWahl(key: key, frage: _v!.fragen[t.frage], leute: [for (final p in t.leute) _platz(p)], gewaehlt: meins, onWahl: fertig ? null : _gib),
        Nummernart.butler => _gedient(context, meins),
        _ => spielfeld(t.art, key: key, saat: saat, stufe: t.stufe, look: lookVon(meineId), fertig: fertig, onAntwort: _gib, onWeg: () => setState(() => _glasWeg = true)),
      },
    );
  }

  /// Der eigene Dienst ist zu Ende, andere rennen noch.
  Widget _gedient(BuildContext context, int? meins) {
    final l = L.of(context), breit = MRahmen.doppelseite(context);
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Butlerbild(malt: maleEmpfang, beschreibung: l.but_titel),
              if (meins != null) ...[
                const SizedBox(height: MMass.s16),
                FittedBox(child: Text(sturmwort(l, meins), key: const ValueKey('butler-ergebnis'), style: MSchrift.von(context).titel.copyWith(fontSize: breit ? 44 : 34, height: 1.1, color: MFarben.von(context).akzent))),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _aufloesung(BuildContext context) {
    final l = L.of(context), t = tisch, breit = MRahmen.doppelseite(context), weiter = _weiter(l.abend_weiter, Icons.arrow_forward_rounded), key = ValueKey('bunt-loesung-${t.nr}');
    if (t.art == Nummernart.vonuns) {
      final gewaehlt = einig(t.antworten, (p) => t.leute[p].id).gewaehlt, wer = _namen(gewaehlt);
      return _seite(
        context,
        key: key,
        titel: gewaehlt.isEmpty ? l.bunt_vonuns_uneinig : l.bunt_vonuns_einig(wer),
        text: _fehltNoch(l) ?? (gewaehlt.isEmpty ? l.bunt_vonuns_niemand : l.bunt_vonuns_urkunde(wer)),
        knoepfe: weiter,
        child: schautHoch ? _handblick(dazu: t.leute.elementAtOrNull(_ich ?? -1)?.dazu ?? 0) : VonunsErgebnis(
          frage: _v!.fragen[t.frage],
          leute: [for (final p in t.leute) _platz(p)],
          farben: [for (final p in t.leute) stiftVon(p.id)],
          stimmen: {for (final e in t.antworten.entries) t.platz(e.key)!: e.value},
          gewaehlt: gewaehlt,
        ),
      );
    }
    final reihe = [for (final p in t.leute) if (t.antworten.containsKey(p.id)) p]..sort((a, b) => t.abstand(t.antworten[a.id]!) - t.abstand(t.antworten[b.id]!));
    final beste = reihe.isEmpty ? 0 : t.abstand(t.antworten[reihe.first.id]!);
    final (:titel, :text, :bild) = loesung(
      l,
      t.art,
      [for (final p in reihe) (look: lookVon(p.id), farbe: stiftVon(p.id), saat: _saatVon(t.platz(p.id)!), antwort: t.antworten[p.id]!)],
      saat: t.saat,
      stufe: t.stufe,
      einGeraet: t.einGeraet,
      breit: breit,
    );
    return _seite(
      context,
      key: key,
      titel: titel,
      text: _fehltNoch(l) ?? (schautHoch ? null : text),
      knoepfe: weiter,
      child: schautHoch ? _handblick(dazu: t.leute.elementAtOrNull(_ich ?? -1)?.dazu ?? 0, zeile: switch (t.antworten[meineId]) { final a? => abgabewort(l, t.art, a), null => null }) : Column(
        children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Center(child: bild)),
          const SizedBox(height: MMass.s8),
          Ergebniszeilen([for (final p in reihe) (platz: _platz(p), farbe: stiftVon(p.id), wert: abgabewort(l, t.art, t.antworten[p.id]!), dazu: p.dazu ?? 0, vorn: t.abstand(t.antworten[p.id]!) == beste)]),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  Widget _tafel(BuildContext context) {
    final l = L.of(context), t = tisch, breit = MRahmen.doppelseite(context);
    return _seite(
      context,
      key: ValueKey('bunt-tafel-${t.nr}'),
      titel: l.kab_turnier_stand,
      text: _fehltNoch(l),
      knoepfe: _weiter(t.letzte ? l.kab_turnier_zum_ende : l.abend_weiter, t.letzte ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded),
      child: schautHoch ? _handblick() : Column(
        children: [
          Row(
            children: [
              ExcludeSemantics(child: Brustbild(philomena, breite: breit ? 120 : 84, hoehe: breit ? 120 : 84)),
              const SizedBox(width: 12),
              Expanded(child: Ansagekarte(_v!.tafel(t.lage, t.saat, t.rangfolge.first.name), zipfel: false)),
            ],
          ),
          const SizedBox(height: MMass.s16),
          Punkteschienen(
            leute: [for (final p in t.leute) (look: lookVon(p.id), name: p.name, punkte: p.punkte, dazu: p.dazu ?? 0, zusatz: null)],
            hoechstens: t.hoechstpunkte,
            schrift: MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17, height: 1.2),
          ),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  /// Wofür es am Ende noch einen Satz gibt.
  List<String> ehren(L l, Buntgast wer) {
    final rang = tisch.rangfolge;
    Buntgast? spitze(int Function(Buntgast) wert) => rang.where((p) => wert(p) > 0).fold<Buntgast?>(null, (a, p) => a == null || wert(p) > wert(a) ? p : a);
    return [
      for (final (p, ehre) in [(spitze((p) => p.siege), l.bunt_ehre_zugnummer), (spitze((p) => p.klein), l.bunt_ehre_klein), (spitze((p) => p.stimmen), l.bunt_ehre_munde), (rang.length > 2 ? rang.last : null, l.bunt_ehre_treu)])
        if (p == wer) ehre,
    ];
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, rang = t.rangfolge, f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25);
    return _seite(
      context,
      key: const ValueKey('bunt-ende'),
      marke: l.bunt_titel,
      titel: l.kab_turnier_sieg(rang.first.name),
      knoepfe: [
        if (fuehrt) ...[
          MKnopf(key: const ValueKey('bunt-nochmal'), text: l.bunt_zugabe, icon: Icons.replay_rounded, onPressed: t.sitze.length < Buntertisch.mindestens ? null : los),
          MKnopf(text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        MKnopf(text: runde.einGeraet ? l.reihum_andere_leute : l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: schautHoch
          ? Column(children: [_handblick(ehren: [if (_ich case final i?) ...ehren(l, t.leute[i])]), pokalzeile, const SizedBox(height: MMass.s24)])
          : Column(
        children: [
          LayoutBuilder(builder: (context, box) => Treppchen(rang: [for (final p in rang.take(3)) (lookVon(p.id), p.name)], breite: math.min(box.maxWidth, 720))),
          const SizedBox(height: MMass.s16),
          Ansagekarte(_v!.tafel('schluss', t.saat, rang.first.name), zipfel: false),
          const SizedBox(height: MMass.s16),
          for (final (i, p) in rang.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 34, child: Text('${i + 1}.', style: text)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: text.copyWith(fontWeight: FontWeight.w700)),
                        for (final ehre in ehren(l, p)) Text(ehre, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l.kab_turnier_punkte(p.punkte), style: text),
                ],
              ),
            ),
          const SizedBox(height: MMass.s16),
          pokalzeile,
          const SizedBox(height: MMass.s16),
          Programmzettel(programm: t.programm, jetzt: t.programm.length, vorn: {for (final e in t.vorn.entries) e.key: [for (final id in e.value) t.leute[t.platz(id)!].name]}),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}
