import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart';
import '../alibi/gemeinsam/seite.dart' show AlibirundeTisch;
import '../alibi/teile.dart' show Tischseite;
import '../alibi/zeichen.dart' show stiftfarben;
import '../app/router.dart';
import '../augenzeuge/gemeinsam/seite.dart' show ZeugenrundeTisch;
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../ermittlung/gemeinsam/zugfolge.dart';
import '../kabinett/gemeinsam/seite.dart' show WettrundeTisch;
import '../kabinett/siegerehrung.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'ansagerin.dart';
import 'buehne.dart';
import 'nummer.dart';
import 'nummern/ergebnis.dart';
import 'nummern/glas.dart';
import 'nummern/tat.dart';
import 'nummern/vonuns.dart';
import 'nummern/zwoelf.dart';
import 'programm.dart';
import 'tisch.dart';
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
  const BunterabendTisch({super.key, required this.runde, this.vorrat, this.sekunden});
  final Ermittlungsrunde runde;
  final Bunterabendvorrat? vorrat;
  final Stream<void>? sekunden;

  @override
  State<BunterabendTisch> createState() => BunterabendTischState();
}

/// Reicht die Züge einer großen Nummer an deren eigene Seite weiter und verpackt, was von dort kommt.
class _Nummernfolge extends ChangeNotifier implements Tischfolge {
  _Nummernfolge(this._wir);
  final BunterabendTischState _wir;

  @override
  List<Zug> get zuege => _wir.tisch.nummernzuege;
  @override
  int get laenge => zuege.length;
  @override
  int get fassung => _wir.folge.fassung;
  @override
  bool Function() get leitet => _wir.folge.leitet;
  @override
  void bestehe(List<Object?> was) => _wir.folge.bestehe(['n', _wir.tisch.nummernlauf, ...was]);

  void melde() => notifyListeners();
}

class BunterabendTischState extends State<BunterabendTisch> with AmTisch<BunterabendTisch, Buntertisch> {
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

  /// Die Seite der laufenden Nummer hängt an der Folge, solange sie läuft.
  late final _nummernfolge = _Nummernfolge(this);

  /// Die eigene Antwort in der kurzen Nummer, schon bevor sie bei allen angekommen ist.
  int? _antwort;

  /// Sagt nur auf dem Gerät an, aus dem auch die Kapelle kommt.
  Ansagerin? _philomena;

  /// Das volle Glas ist wieder fort.
  bool _glasWeg = false;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      setzDich();
    } else {
      unawaited(Bunterabendvorrat.laden(sprache.value).then((v) {
        if (mounted) setState(() => _v = v);
        if (mounted) setzDich();
      }));
    }
  }

  @override
  void dispose() {
    _nummernfolge.dispose();
    _philomena?.dispose();
    super.dispose();
  }

  @override
  Object? stelle() => (tisch.phase, tisch.nr);

  @override
  void geaendert(Object? vorher) {
    _nummernfolge.melde();
    if (vorher == stelle()) return;
    // Kapelle und Ansagerin sitzen in dem Gerät, das eingeladen hat, damit sie in einem Zimmer
    // nicht aus allen Handys zugleich kommen. Wer weit weg ist, schaltet sie bei sich ein.
    final klang = Klang.instanz, t = tisch, saal = runde.gastgeber || Musikregie.instanz.gastHoert.value;
    _philomena?.still();
    switch (t.phase) {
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
        if (saal) klang.spiele('bunt_schlag', laut: 0.7);
        klang.spiele((t.leute.elementAtOrNull(t.platz(meineId) ?? -1)?.dazu ?? 0) > 1 ? 'erfolg' : 'stempel', laut: 0.7, nach: Duration(milliseconds: saal ? 700 : 0));
        if (t.art == Nummernart.vonuns) meta.bunterabend.merkeGehabt(t.bekannt.fragen);
      case Buntphase.tafel:
        if (!saal) return klang.einmal('szene_klatschen', laut: 0.5);
        klang.spiele('bunt_applaus', laut: 0.8);
        _sagt([_v!.tafel(t.lage, t.saat, t.rangfolge.first.name)], warte: const Duration(milliseconds: 1800));
      case Buntphase.ende:
        meta.bunterabend.merkeEnde(gewonnen: t.rangfolge.first.id == meineId);
        if (!saal) return klang.einmal('szene_klatschen');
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
    _antwort = null;
    _glasWeg = false;
  }

  void los() => ziehFrei(['los', math.Random().nextInt(1 << 30), _laenge.index, _stufe, [...meta.alibi.gehabt], [...meta.augenzeuge.gehabt], [...meta.bunterabend.gehabt], tisch.vorrat.fassung]);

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
    if (_v == null) return Scaffold(backgroundColor: MFarben.von(context).grund);
    final t = tisch, aufstellen = t.leute.isEmpty || _stelltAuf;
    // Der Vorhang fällt nur vor etwas, das man spielt, und vor dem Schlussapplaus.
    final Object? akt = aufstellen || t.ruht || t.andereFassung
        ? null
        : switch (t.phase) { Buntphase.nummer => ('n', t.nummernlauf), Buntphase.zwischen => ('z', t.nr), Buntphase.ende => 'ende', _ => null };
    return Vorhangwechsel(
      akt: akt,
      child: !aufstellen && !t.ruht && !t.andereFassung && t.phase == Buntphase.nummer
          ? _nummer(context)
          : MZurueck(onZurueck: raus, child: mitZuruf(context, aufstellen ? _aufstellung(context) : _inhalt(context))),
    );
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), t = tisch;
    if (t.andereFassung) return meldung(context, titel: l.bunt_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht) return meldung(context, titel: l.alibi_ruht, text: l.bunt_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (t.phase) {
      Buntphase.ansage || Buntphase.nummer => SpielMusik(ort: bunteAnsage, child: _ansage(context)),
      Buntphase.zwischen => _zwischen(context),
      Buntphase.aufloesung => _aufloesung(context),
      Buntphase.tafel => _tafel(context),
      Buntphase.ende => _ende(context),
    };
  }

  /// Ein ganzes Spiel läuft als Nummer mit: dieselben Seiten wie sonst, nur mit unserer Zugfolge.
  Widget _nummer(BuildContext context) {
    final l = L.of(context), t = tisch, schluessel = ValueKey('bunt-nummer-${t.nummernlauf}');
    final neben = Nebentisch(folge: _nummernfolge, marke: '${l.bunt_nummer(t.nr + 1, t.programm.length)} · ${t.art.titel(l)}', raus: raus);
    // Zu jedem Spiel läuft seine eigene Musik.
    final musik = switch (t.art) { Nummernart.zug => Routes.zeugenrunde, Nummernart.wette => Routes.wettrunde, _ => Routes.alibirunde };
    return AkteThema(
      akte: t.art.akte,
      child: SpielMusik(ort: musik, child: switch (t.art) {
        Nummernart.zug => ZeugenrundeTisch(key: schluessel, runde: runde, vorrat: _v!.zeugen, neben: neben),
        Nummernart.wette => WettrundeTisch(key: schluessel, runde: runde, werkstatt: _v!.werkstatt, sekunden: widget.sekunden, neben: neben),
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
          fertig: t.laeuft ? {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i)) i} : const {},
          blase: leistenruf(context),
          rufe: zurufe(l),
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
      [if (_ich != null && !tisch.bereit(meineId)) MKnopf(key: const ValueKey('bunt-weiter'), text: wort, icon: zeichen, gross: gross, onPressed: () => zieh('bereit'))];
  String? _fehltNoch(L l) => _ich != null && tisch.bereit(meineId) ? l.gemeinsam_fehlt(_namen(tisch.fehlen)) : null;

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), fehlt = tisch.sitze.length < Buntertisch.mindestens;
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
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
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
            ...wahl(l.bunt_laenge, 'laenge', [for (final x in Abendlaenge.values) (x, l.bunt_nummern(x.muster.length))], _laenge, (x) => _laenge = x),
            Text(l.kab_turnier_dauer(_laenge.minuten(tisch.sitze.length)), style: text),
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
          Buehne(hoehe: breit ? 290 : 210, ansagerin: _philomena),
          Ansagekarte(_ansagetext(t).join(' ')),
          const SizedBox(height: MMass.s24),
          Programmzettel(programm: t.programm, jetzt: t.nr, vorn: {for (final e in t.vorn.entries) e.key: [for (final id in e.value) t.leute[t.platz(id)!].name]}),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _zwischen(BuildContext context) {
    final l = L.of(context), t = tisch, meins = t.antworten[meineId] ?? _antwort, fertig = meins != null || _ich == null, key = ValueKey('bunt-${t.art.name}-${t.nr}');
    final (titel, text) = switch (t.art) {
      Nummernart.vonuns => (l.bunt_vonuns, l.bunt_vonuns_text),
      Nummernart.glas => _glasWeg ? (l.bunt_glas, l.bunt_glas_frage(glasinhalt(l, Glas(t.saat).inhalt))) : (l.bunt_glas_schau, l.bunt_glas_schau_text),
      Nummernart.zwoelf => (l.bunt_zwoelf, l.bunt_zwoelf_text),
      _ => (l.bunt_tat, l.bunt_tat_text),
    };
    return _seite(
      context,
      titel: fertig ? l.bunt_abgegeben : titel,
      text: fertig ? l.gemeinsam_fehlt(_namen(t.fehlen)) : text,
      knoepfe: const [],
      rollt: t.art == Nummernart.vonuns,
      child: switch (t.art) {
        Nummernart.vonuns => VonunsWahl(key: key, frage: _v!.fragen[t.frage], leute: [for (final p in t.leute) _platz(p)], gewaehlt: meins, onWahl: fertig ? null : _gib),
        Nummernart.glas => Glasfrage(key: key, glas: Glas(t.saat), fertig: fertig, onWeg: () => setState(() => _glasWeg = true), onAntwort: _gib),
        Nummernart.zwoelf => Zwoelfuhr(key: key, umlauf: Umlauf(t.saat), fertig: fertig, onAntwort: _gib),
        _ => Tatorthaus(key: key, tatort: Tatort(t.saat), fertig: fertig, onAntwort: _gib),
      },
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
        child: VonunsErgebnis(
          frage: _v!.fragen[t.frage],
          leute: [for (final p in t.leute) _platz(p)],
          farben: [for (final p in t.leute) stiftVon(p.id)],
          stimmen: {for (final e in t.antworten.entries) t.platz(e.key)!: e.value},
          gewaehlt: gewaehlt,
        ),
      );
    }
    final reihe = [for (final p in t.leute) if (t.antworten.containsKey(p.id)) p]..sort((a, b) => t.abstand(t.antworten[a.id]!) - t.abstand(t.antworten[b.id]!));
    final beste = reihe.isEmpty ? 0 : t.abstand(t.antworten[reihe.first.id]!), glas = Glas(t.saat);
    final (titel, text, bild, String Function(int) wert) = switch (t.art) {
      Nummernart.glas => (l.bunt_glas_loesung(glas.zahl, glasinhalt(l, glas.inhalt)), l.bunt_glas_loesung_text, SizedBox(height: breit ? 330 : 230, width: breit ? 290 : 200, child: Glasbild(glas, schild: '${glas.zahl}')), (int x) => '$x'),
      Nummernart.zwoelf => (
        l.bunt_zwoelf_loesung,
        l.bunt_naechste_text,
        SizedBox(height: breit ? 300 : 220, child: Zeigerblatt(umlauf: Umlauf(t.saat), zeiger: [for (final p in reihe.reversed) (stiftVon(p.id), t.antworten[p.id]!)])),
        (int x) => abweichung(l, x),
      ),
      _ => (l.bunt_tat_loesung, l.bunt_naechste_text, Tatortbild(breite: breit ? 290 : 200), (int x) => l.bunt_sekunden(sekundenwort(l, x))),
    };
    return _seite(
      context,
      key: key,
      titel: titel,
      text: _fehltNoch(l) ?? text,
      knoepfe: weiter,
      child: Column(
        children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Center(child: bild)),
          const SizedBox(height: MMass.s8),
          Ergebniszeilen([for (final p in reihe) (platz: _platz(p), farbe: stiftVon(p.id), wert: wert(t.antworten[p.id]!), dazu: p.dazu ?? 0, vorn: t.abstand(t.antworten[p.id]!) == beste)]),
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
      child: Column(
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

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, rang = t.rangfolge, f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25);
    Buntgast? spitze(int Function(Buntgast) wert) => rang.where((p) => wert(p) > 0).fold<Buntgast?>(null, (a, p) => a == null || wert(p) > wert(a) ? p : a);
    final ehren = [(spitze((p) => p.siege), l.bunt_ehre_zugnummer), (spitze((p) => p.klein), l.bunt_ehre_klein), (spitze((p) => p.stimmen), l.bunt_ehre_munde), (rang.length > 2 ? rang.last : null, l.bunt_ehre_treu)];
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
        MKnopf(text: l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: Column(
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
                        for (final (wer, ehre) in ehren) if (p == wer) Text(ehre, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l.kab_turnier_punkte(p.punkte), style: text),
                ],
              ),
            ),
          const SizedBox(height: MMass.s16),
          Programmzettel(programm: t.programm, jetzt: t.programm.length, vorn: {for (final e in t.vorn.entries) e.key: [for (final id in e.value) t.leute[t.platz(id)!].name]}),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}
