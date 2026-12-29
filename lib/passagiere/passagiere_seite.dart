import 'dart:math' as math;

import 'package:flutter/material.dart' hide Route;
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../app/wartebild.dart';
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/klang.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart' show MetaStore;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import 'abend.dart';
import 'abendseite.dart';
import 'beruf.dart';
import 'fahrkarte.dart';
import 'hafen.dart';
import 'reise.dart';
import 'schiff.dart';
import 'seekarte.dart';
import 'stand.dart';
import 'station.dart';
import 'stimme.dart';
import 'tafel.dart';
import 'teile.dart';
import 'tisch.dart';
import 'vorrat.dart';
import 'zeichen.dart';

/// „Blinde Passagiere“ (Route `/passagiere`): Überfahrten mit jeden Abend neu ausgelosten Tischen, dazu der Tisch des
/// Tages und einzelne Tische.
class PassagiereSeite extends StatefulWidget {
  const PassagiereSeite({super.key, required this.zurueck, this.tag, this.vorrat});
  final String zurueck;

  /// Öffnet gleich den Tisch dieses Tages.
  final DateTime? tag;

  /// Nur für Tests und Bilder.
  final Passagiervorrat? vorrat;

  @override
  State<PassagiereSeite> createState() => PassagiereSeiteState();
}

enum _Wo { hafen, routen, karte, station, kaffee, tisch, geschafft, ende, kartei, person, logbuch, seite, tische, einzeln, danach }

enum Tischgroesse { klein, mittel, gross, dinner }

class PassagiereSeiteState extends State<PassagiereSeite> with Inhaltholer<PassagiereSeite> {
  Passagiervorrat? _v;
  _Wo _wo = _Wo.hafen;
  Reise? reise;
  Abend? abend;
  int? _stelle;
  Route _route = Route.donau;
  int _wind = 0;
  Person? _person;
  int _seite = 0;

  /// Bei einem einzelnen Tisch: der Tag, oder die Größe und das Los.
  DateTime? _tag;
  Tischgroesse _groesse = Tischgroesse.klein;
  bool _verloren = false;

  /// Was die letzte Überfahrt neu gebracht hat.
  List<Beruf> _neueBerufe = const [];
  bool _neueSeite = false;

  Passagierstand get _stand => context.read<MetaStore>().passagiere;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      _anfang();
    } else {
      hole(() async {
        final v = await Passagiervorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() {
          _v = v;
          _anfang();
        });
      });
    }
  }

  void _anfang() {
    reise = _stand.reise;
    if (widget.tag case final t?) _tagestisch(t);
  }

  @override
  void dispose() {
    abend?.dispose();
    super.dispose();
  }

  void _hin(_Wo wo) => setState(() => _wo = wo);

  void _sichere() => _stand.merkeReise(reise);

  // --- Überfahrt ---

  void legAb([int? saat]) {
    Klang.instanz
      ..spiele('tau')
      ..spiele('pass_ablegen', laut: 0.7, nach: const Duration(milliseconds: 500));
    setState(() {
      reise = Reise(saat: saat ?? math.Random().nextInt(1 << 30), route: _route, wind: _wind, berufe: _stand.berufe);
      _stelle = null;
      _wo = _Wo.karte;
    });
    _sichere();
  }

  void fahrWeiter() {
    final r = reise!;
    setState(() {
      _stelle = null;
      switch (r.phase) {
        case Phase.karte:
          _wo = _Wo.karte;
        case Phase.station:
          _wo = _Wo.station;
        case Phase.tisch:
          _decke();
          _wo = _Wo.tisch;
      }
    });
  }

  void steuere(int stelle) {
    Klang.instanz.spiele('pass_ruder', varianten: 2);
    setState(() {
      reise!.waehle(stelle);
      _wo = _Wo.station;
    });
    _sichere();
  }

  Iterable<Hilfe> get _kann => [for (final p in reise!.mannschaft) _v!.leute[p].kann];

  void zuTisch() {
    final r = reise!..zuTisch();
    // Wer ein dickes Fell hat, steht von Anfang an daneben.
    for (final p in r.mannschaft) {
      if (_v!.leute[p].kann == Hilfe.schutz && r.bereit(p, Hilfe.schutz) && r.tisch!.schutz == 0) {
        r.tisch!.schutz = 1;
        r.zuletzt[p] = r.tag;
      }
    }
    setState(() {
      _decke();
      _wo = _Wo.tisch;
    });
    _sichere();
  }

  Tisch _lose(Vorgabe v, int saat, Iterable<int> nicht) => loseTisch(v, RngRandom(Rng(saat)), kartei: _v!.leute.length, nicht: nicht, merkmale: (p) => _v!.leute[p].merkmale);

  /// Lost den Tisch dieses Abends aus, immer denselben, auch wenn man später weiterspielt.
  void _decke() {
    final r = reise!, t = r.tisch!;
    abend?.dispose();
    abend = Abend(
      vorrat: _v!,
      tisch: _lose(r.vorgabe, r.tischsaat, t.nichtAmTisch),
      stand: t,
      saat: r.tischsaat,
      geduld: r.geduld,
      gespraeche: r.gespraeche,
      onStand: () {
        r.geduld = abend!.geduld;
        _sichere();
      },
    )..onHilfe = (h, person) {
        person == null ? r.sachen.remove(h) : r.zuletzt[person] = r.tag;
      };
  }

  List<Helfer> _helfer() {
    final r = reise!;
    return [
      for (final p in r.mannschaft) (kann: _v!.leute[p].kann, person: p, bereit: r.bereit(p, _v!.leute[p].kann)),
      for (final h in r.sachen) (kann: h, person: null, bereit: true),
    ];
  }

  void kaffee() {
    final r = reise!, saat = r.kaffeesaat;
    setState(() {
      abend?.dispose();
      abend = Abend(vorrat: _v!, tisch: _lose(Vorgabe(plaetze: 5, tricks: const [Trick.schwindler], berufe: Beruf.values.take(r.berufe).toList()), saat, r.mannschaft), stand: Tischstand(), saat: saat, geduld: 1);
      _wo = _Wo.kaffee;
    });
  }

  void _nachKaffee(bool gut) {
    final r = reise!;
    setState(() {
      r.getan = gut ? 1 : 0;
      if (gut) r.knoepfe += 5;
      _wo = _Wo.station;
    });
    _sichere();
  }

  void _heuere(int person, {int? statt, required VoidCallback weiter}) {
    final r = reise!;
    if (statt != null) r.mannschaft.remove(statt);
    r.mannschaft.add(person);
    _gefunden(person);
    weiter();
  }

  void _gefunden(int person) {
    final r = reise!;
    if (!r.gefunden.contains(person)) r.gefunden.add(person);
    _stand.merkeGefunden(person);
    _sichere();
  }

  List<Widget> _nachGestaendnis(BuildContext context, int person, VoidCallback weiter) {
    final l = L.of(context), r = reise!, v = _v!, kann = v.hilfen[v.leute[person].kann]!, platz = r.mannschaft.length < r.kojen;
    return [
      Bildzeile(bild: Kopf(v.leute[person]), titel: kann.name, text: kann.regel),
      if (platz)
        MKnopf(key: const ValueKey('pass-heuer'), text: l.pass_heuern, icon: Icons.group_add_rounded, onPressed: () => _heuere(person, weiter: weiter))
      else
        for (final alt in r.mannschaft)
          MKnopf(key: ValueKey('pass-heuer-$alt'), text: l.pass_heuern_statt(v.leute[alt].vorname, v.hilfen[v.leute[alt].kann]!.name), art: MKnopfArt.zweit, icon: Icons.swap_horiz_rounded, onPressed: () => _heuere(person, statt: alt, weiter: weiter)),
      MKnopf(
        key: const ValueKey('pass-kombuese'),
        text: l.pass_in_kombuese,
        art: platz ? MKnopfArt.zweit : MKnopfArt.haupt,
        icon: Icons.soup_kitchen_rounded,
        onPressed: () {
          r.knoepfe += 3;
          _gefunden(person);
          weiter();
        },
      ),
    ];
  }

  void _abendGeschafft() {
    Klang.instanz.spiele('bunt_applaus', laut: 0.6);
    _hin(_Wo.geschafft);
  }

  int get _verdient {
    final x = reise!.abrechnung(abend!.n, _kann);
    return x.grund + x.ungehoert + x.wetter + x.sauber + x.mannschaft;
  }

  void morgen() {
    final r = reise!;
    Klang.instanz.spiele('eigen_kleingeld', laut: 0.7);
    r.naechsterTag(_verdient, _kann);
    if (r.angekommen) return _ende(true);
    setState(() {
      _stelle = null;
      _wo = _Wo.karte;
    });
    _sichere();
  }

  void _ende(bool geschafft) {
    final r = reise!, vorher = _stand.berufe, seiten = _stand.logbuch;
    Klang.instanz.spiele(geschafft ? 'pass_ankommen' : 'pech', laut: 0.8);
    if (geschafft) Klang.instanz.spiele('bunt_tusch', nach: const Duration(milliseconds: 1900));
    _stand.merkeEnde(r, geschafft: geschafft);
    final danach = _stand;
    setState(() {
      _verloren = !geschafft;
      _neueBerufe = [for (final b in Beruf.values) if (b.index >= vorher && b.index < danach.berufe) b];
      _neueSeite = danach.logbuch > seiten;
      _wo = _Wo.ende;
    });
  }

  // --- Einzelne Tische ---

  static Vorgabe vorgabeFuer(Tischgroesse g, int berufe, math.Random w) {
    List<Beruf> liste(int n) => ([...Beruf.values.take(math.max(berufe, n + 2))]..shuffle(w)).take(n + 2).toList();
    return switch (g) {
      Tischgroesse.klein => Vorgabe(plaetze: 6, tricks: const [Trick.schwindler], berufe: liste(6)),
      Tischgroesse.mittel => Vorgabe(plaetze: 8, tricks: const [Trick.schwindler, Trick.nachahmer], berufe: liste(8)),
      Tischgroesse.gross => Vorgabe(plaetze: 10, tricks: [Trick.schwindler, Trick.schwindler, w.nextBool() ? Trick.fluesterer : Trick.nachahmer], seekrank: w.nextBool() ? 1 : 0, berufe: liste(10)),
      Tischgroesse.dinner => Vorgabe(plaetze: 12, tricks: [Trick.schwindler, ...const [[Trick.zwilling, Trick.zwilling, Trick.nachahmer], [Trick.baron, Trick.nachahmer, Trick.treuherz], [Trick.diva, Trick.fluesterer, Trick.schwindler]][w.nextInt(3)]], berufe: liste(12)),
    };
  }

  static Vorgabe vorgabeAm(DateTime tag, math.Random w) => vorgabeFuer(const [Tischgroesse.klein, Tischgroesse.mittel, Tischgroesse.mittel, Tischgroesse.gross, Tischgroesse.gross, Tischgroesse.dinner, Tischgroesse.mittel][tag.weekday - 1], 18, w);

  void _tagestisch(DateTime tag) {
    _tag = tag;
    final saat = Rng.hashString('kapitaenstisch ${Nachtkalender.schreibe(tag)}');
    _einzeltisch(vorgabeAm(tag, RngRandom(Rng(saat))), saat);
  }

  void spieleEinzeln(Tischgroesse g, [int? los]) {
    final saat = los ?? math.Random().nextInt(1 << 30);
    setState(() {
      _tag = null;
      _groesse = g;
      _einzeltisch(vorgabeFuer(g, _stand.berufe, RngRandom(Rng(saat))), saat);
    });
  }

  void _einzeltisch(Vorgabe v, int saat) {
    abend?.dispose();
    abend = Abend(vorrat: _v!, tisch: _lose(v, saat, const []), stand: Tischstand(), saat: saat, geduld: 3);
    _verloren = false;
    _wo = _Wo.einzeln;
  }

  /// Drei Sterne ohne Fehler und ohne Rat.
  int get sterne => _verloren ? 0 : math.max(1, 3 - abend!.stand.falsch - (abend!.stand.tipps > 0 ? 1 : 0));

  void _einzelnVorbei(bool gut) {
    Klang.instanz.spiele(gut ? 'bunt_applaus' : 'pech', laut: 0.7);
    for (final p in abend!.stand.ohneKarte) {
      _stand.merkeGefunden(abend!.tisch.leute[p]);
    }
    setState(() {
      _verloren = !gut;
      _wo = _Wo.danach;
    });
    if (gut) _stand.merkeEinzeln();
    if (_tag case final t?) _stand.merkeTag(Nachtkalender.schreibe(t), sterne);
  }

  void _zurueck() {
    switch (_wo) {
      case _Wo.hafen:
        context.go(widget.zurueck);
      case _Wo.person:
        _hin(_Wo.kartei);
      case _Wo.seite:
        _hin(_Wo.logbuch);
      case _Wo.kaffee:
        _hin(_Wo.station);
      case _Wo.ende:
        reise = null;
        _hin(_Wo.hafen);
      case _Wo.einzeln || _Wo.danach when _tag == null:
        _hin(_Wo.tische);
      default:
        _hin(_Wo.hafen);
    }
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: _zurueck,
    child: AkteThema(akte: 'passagiere', child: Kapitaensstimme(child: Builder(builder: _inhalt))),
  );

  Wetter get _einzelwetter => abend!.tisch.vorgabe.seekrank > 0 ? Wetter.sturm : Wetter.klar;

  static String _saal(Wetter w) => switch (w) { Wetter.sturm => passagiereImSturm, Wetter.nebel => passagiereImNebel, _ => passagiereAmTisch };

  Widget _inhalt(BuildContext context) {
    final v = _v;
    if (v == null) return wartebild(() => context.go(widget.zurueck));
    final l = L.of(context);
    return switch (_wo) {
      _Wo.hafen => _hafen(context, v),
      _Wo.routen => _routen(context, v),
      _Wo.karte => _karte(context, v),
      _Wo.station => Stationsseite(key: ValueKey('station-${reise!.tag}-${reise!.getan == null}'), reise: reise!, vorrat: v, kartei: _stand.kartei, onStand: _sichere, onKaffee: kaffee, onTisch: zuTisch, onZu: _zurueck),
      _Wo.kaffee => Abendseite(key: ObjectKey(abend), abend: abend!, wetter: Wetter.klar, marke: l.pass_tag(reise!.tag + 1, reise!.route.abende), titel: v.stationen[Stationsart.kaffee]!.name, geduldVon: 1, onZu: _zurueck, onFertig: () {
        for (final p in abend!.stand.ohneKarte) {
          _stand.merkeGefunden(abend!.tisch.leute[p]);
        }
        _nachKaffee(true);
      }, onAus: () => _nachKaffee(false)),
      _Wo.tisch => SpielMusik(ort: _saal(reise!.halt.wetter), child: Abendseite(
        key: ObjectKey(abend),
        abend: abend!,
        wetter: reise!.halt.wetter,
        marke: l.pass_tag(reise!.tag + 1, reise!.route.abende),
        titel: v.haefen[reise!.route]![reise!.tag + 1],
        helfer: _helfer(),
        knoepfe: reise!.knoepfe,
        ratKostet: 2,
        onRat: () {
          setState(() => reise!.knoepfe -= 2);
          _sichere();
        },
        erklaeren: abend!.stand.gehoert.isEmpty,
        onZu: _zurueck,
        onFertig: _abendGeschafft,
        onAus: () => _ende(false),
        nachGestaendnis: _nachGestaendnis,
      )),
      _Wo.geschafft => _geschafft(context, v),
      _Wo.ende => _amEnde(context, v),
      _Wo.kartei => Tischseite(key: const ValueKey('pass-kartei-seite'), titel: l.pass_kartei, text: l.pass_kartei_stand(_stand.kartei.length, v.leute.length), onZu: _zurueck, knoepfe: [_zumHafen(context)], child: Kartei(vorrat: v, gefunden: _stand.kartei, onWahl: (p) {
        Klang.instanz.spiele('karte');
        setState(() {
          _person = p;
          _wo = _Wo.person;
        });
      })),
      _Wo.person => Tischseite(key: ValueKey('pass-person-seite-${_person!.nr}'), marke: l.pass_kartei, titel: _person!.name, onZu: _zurueck, knoepfe: [MKnopf(key: const ValueKey('pass-zur-kartei'), text: l.pass_kartei, icon: Icons.arrow_back_rounded, onPressed: _zurueck)], child: Personenblatt(person: _person!, vorrat: v)),
      _Wo.logbuch => _logbuch(context, v),
      _Wo.seite => _logseite(context, v),
      _Wo.tische => _tische(context, v),
      _Wo.einzeln => SpielMusik(ort: _saal(_einzelwetter), child: Abendseite(
        key: ObjectKey(abend),
        abend: abend!,
        wetter: _einzelwetter,
        marke: _tag == null ? l.pass_einzeln : l.pass_tagestisch,
        titel: _tag == null ? groessenname(l, _groesse) : DateFormat.MMMMd(sprache.value).format(_tag!),
        geduldVon: 3,
        erklaeren: abend!.stand.gehoert.isEmpty,
        onZu: _zurueck,
        onFertig: () => _einzelnVorbei(true),
        onAus: () => _einzelnVorbei(false),
      )),
      _Wo.danach => _danach(context, v),
    };
  }

  Widget _zumHafen(BuildContext context, {MKnopfArt art = MKnopfArt.haupt}) => MKnopf(
    key: const ValueKey('pass-zum-hafen'),
    text: L.of(context).pass_zum_hafen,
    art: art,
    icon: Icons.home_work_rounded,
    onPressed: () => setState(() {
      if (_wo == _Wo.ende) reise = null;
      _wo = _Wo.hafen;
    }),
  );

  Widget _bild(BuildContext context, {Wetter wetter = Wetter.klar, bool hafen = false}) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(height: MRahmen.doppelseite(context) ? 290 : 190, child: CustomPaint(painter: Schiffbild(wetter: wetter, hafen: hafen))),
  );

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.32);

  // --- Seiten ---

  Widget _hafen(BuildContext context, Passagiervorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().passagiere, r = reise, heute = DateTime.now(), sterne = stand.tag(Nachtkalender.schreibe(heute)) ?? 0;
    return Tischseite(
      key: const ValueKey('pass-hafen'),
      titel: l.pass_titel,
      text: l.pass_unter,
      onZu: _zurueck,
      knoepfe: [
        if (r != null) MKnopf(key: const ValueKey('pass-weiterfahren'), text: l.pass_weiterfahren(r.tag + 1, v.routen[r.route]!.name), gross: true, icon: Icons.directions_boat_filled_rounded, onPressed: fahrWeiter),
        MKnopf(key: const ValueKey('pass-ablegen'), text: stand.fahrten == 0 && r == null ? l.pass_erste : l.pass_neue, gross: r == null, art: r == null ? MKnopfArt.haupt : MKnopfArt.zweit, icon: Icons.sailing_rounded, onPressed: () {
          if (stand.fahrten == 0 && r == null) return legAb();
          _hin(_Wo.routen);
        }),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _bild(context, hafen: true),
          const SizedBox(height: 14),
          Kapitaenswort(stand.fahrten == 0 ? l.pass_willkommen : (stand.logbuch > stand.gelesen ? l.pass_neue_seite : l.pass_wieder_da)),
          const SizedBox(height: 16),
          Bildzeile.icon(Icons.today_rounded, l.pass_tagestisch, sterne == 0 ? l.pass_tagestisch_text : l.pass_tagestisch_fertig, key: const ValueKey('pass-heute'), onTap: () {
            Klang.instanz.spiele('tisch_glocke', varianten: 2, laut: 0.7);
            setState(() => _tagestisch(DateTime(heute.year, heute.month, heute.day)));
          }, hinten: sterne == 0 ? null : Sterne(sterne, groesse: 22)),
          const SizedBox(height: 9),
          Bildzeile.icon(Icons.table_restaurant_rounded, l.pass_einzeln, l.pass_einzeln_text, key: const ValueKey('pass-einzeln'), onTap: () => _hin(_Wo.tische)),
          const SizedBox(height: 9),
          Bildzeile.icon(Icons.contact_page_rounded, l.pass_kartei, l.pass_kartei_stand(stand.kartei.length, v.leute.length), key: const ValueKey('pass-kartei'), onTap: () => _hin(_Wo.kartei)),
          const SizedBox(height: 9),
          Bildzeile.icon(Icons.auto_stories_rounded, l.pass_logbuch, l.pass_logbuch_stand(stand.logbuch, Passagierstand.seiten), key: const ValueKey('pass-logbuch'), farbe: stand.logbuch > stand.gelesen ? Saal.ohne : null, onTap: () => _hin(_Wo.logbuch)),
        ],
      ),
    );
  }

  Widget _routen(BuildContext context, Passagiervorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().passagiere;
    return Tischseite(
      key: const ValueKey('pass-routen'),
      titel: l.pass_wohin,
      text: reise == null ? null : l.pass_alte_endet,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('pass-los'), text: l.pass_ablegen, gross: true, icon: Icons.sailing_rounded, onPressed: legAb), _zumHafen(context, art: MKnopfArt.zweit)],
      child: Routenwahl(
        vorrat: v,
        stand: stand,
        route: _route,
        wind: math.min(_wind, stand.hoechsterWind(_route)),
        onRoute: (r) {
          Klang.instanz.spiele('blatt', varianten: 4, laut: 0.6);
          setState(() {
            _route = r;
            _wind = math.min(_wind, stand.hoechsterWind(r));
          });
        },
        onWind: (w) {
          Klang.instanz.spiele('rasten', laut: 0.6);
          setState(() => _wind = w);
        },
      ),
    );
  }

  Widget _karte(BuildContext context, Passagiervorrat v) {
    final l = L.of(context), r = reise!, i = _stelle, halt = i == null ? null : r.karte[r.tag][i];
    return Tischseite(
      key: ValueKey('pass-karte-${r.tag}'),
      marke: r.wind == 0 ? l.pass_tag(r.tag + 1, r.route.abende) : '${l.pass_tag(r.tag + 1, r.route.abende)} · ${l.pass_wind(r.wind)}',
      titel: v.routen[r.route]!.name,
      text: halt == null ? l.pass_karte_text : null,
      onZu: _zurueck,
      kopf: halt == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                children: [
                  Bildzeile.icon(stationsbild(halt.art), v.stationen[halt.art]!.name, v.stationen[halt.art]!.regel),
                  const SizedBox(height: 7),
                  Bildzeile.icon(wetterbild(halt.wetter), l.pass_wetter_abends(v.wetter[halt.wetter]!.name), v.wetter[halt.wetter]!.regel, farbe: const Color(0xFF6FB3BF)),
                ],
              ),
            ),
      knoepfe: [MKnopf(key: const ValueKey('pass-kurs'), text: l.pass_kurs, gross: true, icon: Icons.explore_rounded, onPressed: i == null ? null : () => steuere(i))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [Knopfgeld(r.knoepfe, groesse: 24), const SizedBox(width: 18), Geduldsanker(r.geduld, groesse: 24)]),
          const SizedBox(height: 12),
          Seekarte(reise: r, vorrat: v, wahl: i, onWahl: (x) {
            Klang.instanz.spiele('rasten', laut: 0.6);
            setState(() => _stelle = x);
          }),
          const SizedBox(height: 18),
          Seesack(reise: r, vorrat: v),
        ],
      ),
    );
  }

  Widget _geschafft(BuildContext context, Passagiervorrat v) {
    final l = L.of(context), r = reise!, a = abend!, x = r.abrechnung(a.n, _kann), gut = v.kapitaeninSagt['gut']!, text = _text(context);
    Widget posten(String was, int zahl) => zahl == 0 ? const SizedBox.shrink() : Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [Expanded(child: Text(was, style: papierschrift(context))), Knopfgeld(zahl, groesse: 20, farbe: Saal.tinte)]));
    return Tischseite(
      key: ValueKey('pass-geschafft-${r.tag}'),
      marke: l.pass_tag(r.tag + 1, r.route.abende),
      titel: l.pass_alle_gefunden,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('pass-morgen'), text: r.letzterAbend ? l.pass_anlegen : l.pass_morgen, gross: true, icon: r.letzterAbend ? Icons.anchor_rounded : Icons.wb_sunny_rounded, onPressed: morgen)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Kapitaenswort(gut[(a.saat.abs() + r.tag) % gut.length]),
          const SizedBox(height: 14),
          Blatt(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.pass_trinkgeld, style: papierschrift(context, plus: 3).copyWith(fontWeight: FontWeight.w800)),
                posten(l.pass_posten_grund, x.grund),
                posten(l.pass_posten_ungehoert, x.ungehoert),
                posten(l.pass_posten_wetter, x.wetter),
                posten(l.pass_posten_sauber, x.sauber),
                posten(l.pass_posten_mannschaft, x.mannschaft),
                const Divider(color: Color(0x66806A3E), height: 14),
                posten(l.pass_posten_summe, _verdient),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(l.pass_so_war_es, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: text.fontSize! + 6, height: 1.15)),
          const SizedBox(height: 8),
          Aufklaerung(abend: a),
        ],
      ),
    );
  }

  Widget _amEnde(BuildContext context, Passagiervorrat v) {
    final l = L.of(context), r = reise!, stand = context.watch<MetaStore>().passagiere, text = _text(context), s = MSchrift.von(context);
    return Tischseite(
      key: const ValueKey('pass-ende'),
      marke: v.routen[r.route]!.name,
      titel: _verloren ? l.pass_ende_kombuese : l.pass_ende_da(v.haefen[r.route]!.last),
      onZu: _zurueck,
      knoepfe: [
        if (_neueSeite) MKnopf(key: const ValueKey('pass-ende-logbuch'), text: l.pass_logbuch_lesen, gross: true, icon: Icons.auto_stories_rounded, onPressed: () => _schlagAuf(stand.logbuch - 1)),
        MKnopf(key: const ValueKey('pass-nochmal'), text: l.pass_neue, gross: !_neueSeite, art: _neueSeite ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.sailing_rounded, onPressed: () => setState(() {
          reise = null;
          _route = r.route;
          _wind = r.wind;
          _wo = _Wo.routen;
        })),
        if (!_verloren) Builder(builder: (knopf) => MKnopf(key: const ValueKey('pass-verschicken'), text: l.pass_verschicken, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => gibWeiter(knopf, '${l.pass_verschicken_text(v.routen[r.route]!.name, r.wind, r.gefunden.length)}\n${spielAdresse('/passagiere')}', betreff: l.pass_titel))),
        _zumHafen(context, art: MKnopfArt.leise),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _bild(context, hafen: !_verloren, wetter: _verloren ? Wetter.nebel : Wetter.klar),
          const SizedBox(height: 14),
          Kapitaenswort(_verloren ? v.kapitaeninSagt['aus']!.first : l.pass_ende_gut),
          const SizedBox(height: 16),
          if (r.gefunden.isNotEmpty) ...[
            Text(l.pass_ende_gefunden(r.gefunden.length), style: s.ueberschrift.copyWith(fontSize: text.fontSize! + 5, height: 1.15)),
            const SizedBox(height: 8),
            Wrap(spacing: 10, runSpacing: 10, children: [for (final p in r.gefunden) Tooltip(message: v.leute[p].name, child: Kopf(v.leute[p], groesse: 58))]),
            const SizedBox(height: 16),
          ],
          if (_neueBerufe.isNotEmpty) ...[
            Text(l.pass_neue_berufe, style: s.ueberschrift.copyWith(fontSize: text.fontSize! + 5, height: 1.15)),
            const SizedBox(height: 8),
            for (final b in _neueBerufe) Padding(padding: const EdgeInsets.only(bottom: 8), child: Bildzeile.icon(berufsbild(b), v.beruf(b, weiblich: b.index.isEven), v.regel(b), farbe: const Color(0xFF6FB3BF))),
            const SizedBox(height: 8),
          ],
          if (_verloren && abend != null) ...[Text(l.pass_so_war_es, style: s.ueberschrift.copyWith(fontSize: text.fontSize! + 5, height: 1.15)), const SizedBox(height: 8), Aufklaerung(abend: abend!)],
        ],
      ),
    );
  }

  void _schlagAuf(int seite) {
    Klang.instanz.spiele('blatt', varianten: 4);
    _stand.merkeGelesen(seite + 1);
    setState(() {
      if (_wo == _Wo.ende) reise = null;
      _seite = seite;
      _wo = _Wo.seite;
    });
  }

  Widget _logbuch(BuildContext context, Passagiervorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().passagiere;
    return Tischseite(
      key: const ValueKey('pass-logbuch-seite'),
      titel: l.pass_logbuch,
      text: l.pass_logbuch_text,
      onZu: _zurueck,
      knoepfe: [_zumHafen(context)],
      child: Column(
        children: [
          for (final (i, s) in v.logbuch.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: i < stand.logbuch
                  ? Bildzeile.icon(Icons.auto_stories_rounded, s.titel, i >= stand.gelesen ? l.pass_ungelesen : '', key: ValueKey('pass-log-$i'), farbe: i >= stand.gelesen ? Saal.ohne : null, onTap: () => _schlagAuf(i))
                  : Bildzeile.icon(Icons.lock_rounded, l.pass_seite_zu(i + 1), i == stand.logbuch ? l.pass_seite_zu_text : '', leise: true),
            ),
        ],
      ),
    );
  }

  Widget _logseite(BuildContext context, Passagiervorrat v) {
    final l = L.of(context), s = v.logbuch[_seite], stand = context.watch<MetaStore>().passagiere, mehr = _seite + 1 < stand.logbuch;
    return Tischseite(
      key: ValueKey('pass-logseite-$_seite'),
      marke: l.pass_seite(_seite + 1, v.logbuch.length),
      titel: s.titel,
      onZu: _zurueck,
      knoepfe: [
        if (mehr) MKnopf(key: const ValueKey('pass-naechste-seite'), text: l.pass_umblaettern, icon: Icons.arrow_forward_rounded, onPressed: () => _schlagAuf(_seite + 1)),
        MKnopf(key: const ValueKey('pass-zum-logbuch'), text: l.pass_logbuch, art: mehr ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.auto_stories_rounded, onPressed: () => _hin(_Wo.logbuch)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, a) in s.absaetze.indexed) Padding(padding: const EdgeInsets.only(bottom: 12), child: i == 0 ? Kapitaenswort(a, danach: s.absaetze.sublist(1)) : Blatt(rand: const Color(0xFF1F2E4A), child: Text(a, style: papierschrift(context, plus: 1)))),
        ],
      ),
    );
  }

  Widget _tische(BuildContext context, Passagiervorrat v) {
    final l = L.of(context);
    return Tischseite(
      key: const ValueKey('pass-tische'),
      titel: l.pass_einzeln,
      text: l.pass_einzeln_unter,
      onZu: _zurueck,
      knoepfe: [_zumHafen(context, art: MKnopfArt.zweit)],
      child: Column(
        children: [
          for (final g in Tischgroesse.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Bildzeile.icon(const [Icons.looks_6_rounded, Icons.groups_2_rounded, Icons.groups_rounded, Icons.stars_rounded][g.index], groessenname(l, g), [l.pass_groesse_klein, l.pass_groesse_mittel, l.pass_groesse_gross, l.pass_groesse_dinner][g.index], key: ValueKey('pass-groesse-${g.name}'), onTap: () {
                Klang.instanz.spiele('tisch_glocke', varianten: 2, laut: 0.7);
                spieleEinzeln(g);
              }),
            ),
        ],
      ),
    );
  }

  static String groessenname(L l, Tischgroesse g) => [l.pass_tisch_klein, l.pass_tisch_mittel, l.pass_tisch_gross, l.pass_tisch_dinner][g.index];

  Widget _danach(BuildContext context, Passagiervorrat v) {
    final l = L.of(context), a = abend!, tag = _tag;
    return Tischseite(
      key: const ValueKey('pass-danach'),
      marke: tag == null ? groessenname(l, _groesse) : l.pass_tagestisch,
      titel: _verloren ? l.pass_ende_kombuese : l.pass_alle_gefunden,
      onZu: _zurueck,
      knoepfe: [
        if (tag == null) MKnopf(key: const ValueKey('pass-noch-einer'), text: l.pass_noch_ein_tisch, gross: true, icon: Icons.table_restaurant_rounded, onPressed: () => spieleEinzeln(_groesse)),
        if (tag != null && !_verloren) Builder(builder: (knopf) => MKnopf(key: const ValueKey('pass-verschicken'), text: l.pass_verschicken, gross: true, icon: Icons.ios_share_rounded, onPressed: () => gibWeiter(knopf, '${l.pass_tag_teilen(DateFormat.MMMMd(sprache.value).format(tag), '★' * sterne + '☆' * (3 - sterne), a.stand.gehoert.length)}\n${spielAdresse('/passagiere?tag=${Nachtkalender.schreibe(tag)}')}', betreff: l.pass_titel))),
        if (tag != null && _verloren) MKnopf(key: const ValueKey('pass-tag-nochmal'), text: l.pass_nochmal, gross: true, icon: Icons.replay_rounded, onPressed: () => setState(() => _tagestisch(tag))),
        _zumHafen(context, art: MKnopfArt.zweit),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Sterne(sterne, groesse: 54)),
          const SizedBox(height: 10),
          Kapitaenswort(_verloren ? v.kapitaeninSagt['aus']!.first : v.kapitaeninSagt['gut']![a.saat.abs() % v.kapitaeninSagt['gut']!.length]),
          const SizedBox(height: 16),
          Aufklaerung(abend: a),
        ],
      ),
    );
  }
}
