import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../alibi/auftritt.dart' show Platz;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart';
import '../alibi/teile.dart' show Tischseite;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart' show FolgtRunde;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'ergebnis.dart';
import 'gross.dart';
import 'haus.dart';
import 'hausabend.dart';
import 'hausplan.dart';
import 'hausstimmen.dart';
import 'mannschaft.dart';
import 'schranktisch.dart';
import 'tisch.dart';
import 'uhr.dart';
import 'unruh_seite.dart' show Hausregeln, schranktitel;
import 'vorrat.dart';
import 'werk.dart' show Seite;

/// „Das Haus Unruh“ zu zweit bis acht, jede Person am eigenen Gerät (Route `/unruh/runde`).
class UnruhrundeSeite extends StatefulWidget {
  const UnruhrundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Unruhvorrat? vorrat;

  @override
  State<UnruhrundeSeite> createState() => _UnruhrundeSeiteState();
}

class _UnruhrundeSeiteState extends State<UnruhrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.unruh;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'unruh', child: UnruhrundeTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.unruhTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

/// Wählt den Schrank und die Mannschaften aus und zeigt das Ergebnis. Dazwischen sitzt jede Mannschaft am [Schranktisch].
class UnruhrundeTisch extends StatefulWidget {
  const UnruhrundeTisch({super.key, required this.runde, this.vorrat, this.neben});
  final Ermittlungsrunde runde;
  final Unruhvorrat? vorrat;

  /// Als Nummer im bunten Abend.
  final Nebentisch? neben;

  @override
  State<UnruhrundeTisch> createState() => UnruhrundeTischState();
}

class UnruhrundeTischState extends State<UnruhrundeTisch> with Inhaltholer<UnruhrundeTisch>, AmTisch<UnruhrundeTisch, Hausabend> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  String get spielId => RundenKapitel.unruh;
  @override
  Nebentisch? get neben => widget.neben;
  @override
  Hausabend neuerTisch() => Hausabend(imProgramm: widget.neben != null);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'ja', text: l.unruh_ruf_ja),
    (id: 'nein', text: l.unruh_ruf_nein),
    (id: 'hoppla', text: l.unruh_ruf_hoppla),
  ];

  Unruhvorrat? _v;

  /// Wer aussucht, ist gerade wieder im Haus.
  bool _sucht = false;

  /// Zu viert darf man wählen; ab fünf passen nicht mehr alle an einen Schrank.
  bool _umDieWette = true;

  /// Die ausgesuchten Mannschaften, und wessen Kopf gerade zum Tauschen angetippt ist.
  List<List<String>>? _teams;
  String? _tausch;

  /// Die Züge am eigenen Schrank.
  Innenfolge? _schrankfolge;
  (int, int)? _schrankfolgeVon;

  @override
  void initState() {
    super.initState();
    Hausstimmen.instanz.bereite();
    if (widget.vorrat case final v?) {
      _v = v;
      setzDich();
    } else {
      hole(() async {
        final v = await Unruhvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        setzDich();
      });
    }
  }

  @override
  void dispose() {
    _schrankfolge?.dispose();
    for (final uhr in _saaluhren.values) {
      uhr.halt();
      uhr.rest.dispose();
    }
    Hausstimmen.instanz.still();
    super.dispose();
  }

  // --- Für die große Bühne (`gross.dart`) ----------------------------------------------

  /// Je Mannschaft läuft dort die Uhr ihres Schranks mit.
  final Map<int, Schrankuhr> _saaluhren = {};
  final Map<int, ((int, int), int?, int)> _uhrstand = {};
  Schrankuhr saaluhr(int m) => _saaluhren[m] ??= Schrankuhr();
  Unruhvorrat get vorrat => _v!;
  Kartenplatz karte(String id) => _karte(id);

  void _stelleSaaluhren() {
    for (final (m, t) in tisch.tische.indexed) {
      final uhr = saaluhr(m), wo = (tisch.lauf, t.schritt), nr = t.letzte?.nr;
      final (vorher, altNr, offen) = _uhrstand[m] ?? ((-1, -1), null, 0);
      _uhrstand[m] = (wo, nr, t.faecherOffen);
      if (t.phase != Hausphase.spielt) {
        uhr.halt();
        continue;
      }
      if (vorher != wo) {
        uhr.starte(t.rest);
        Klang.instanz.spiele('glocke', laut: 0.7);
      } else {
        t.ruht ? uhr.halt() : uhr.weiter();
        if (nr != altNr && t.letzte!.von == t.amSchrank && (uhr.genau - t.rest * 1000).abs() > 1500) uhr.stelle(t.rest * 1000);
        if (t.faecherOffen > offen) Klang.instanz.spiele('riegel', laut: 0.8);
      }
      uhr.tempo = t.schrank!.tempo;
    }
  }

  @override
  void wink(String von, List<Object?> was) {
    if (was case ['uhr', final int schritt, final int ms] when runde.buehne) {
      for (final (m, t) in tisch.tische.indexed) {
        if (t.amSchrank == von && t.schritt == schritt && t.phase == Hausphase.spielt) saaluhr(m).stelle(ms);
      }
    }
  }

  @override
  Object? stelle() => (tisch.phase, tisch.lauf);

  @override
  void geaendert(Object? vorher) {
    _schrankfolge?.melde();
    if (runde.buehne) _stelleSaaluhren();
    if (vorher == stelle()) return;
    final klang = Klang.instanz, t = tisch;
    switch (t.phase) {
      case Abendstand.laeuft:
        _sucht = false;
        _tausch = null;
        klang.spiele('tuer', laut: 0.8);
      case Abendstand.danach:
        final m = t.mannschaft(meineId), sieger = t.sieger, gewonnen = sieger != null && (m == sieger || m == null);
        klang.spiele(sieger == null ? 'riegel' : gewonnen ? 'tresorauf' : 'unruh_drueben_jubel');
        klang.spiele(gewonnen ? 'erfolg' : 'pech', laut: 0.7, nach: const Duration(milliseconds: 500));
        _insBuch(t, sieger);
        if (sieger == null || m == null) return;
        // Offen ist offen: Auch die langsamere Mannschaft kommt im Haus weiter und liest den Brief.
        final plan = t.tische[sieger].schrank!.plan;
        meta.unruh.merke(plan.kennung, gewonnen ? t.tische[sieger].sterne : 1);
        if (plan.nummer case final n?) meta.unruh.lies(n, [_seite(m)]);
      case Abendstand.leer:
    }
  }

  @override
  void neuerSchritt() {}

  /// Mit einem Schrank schaffen es alle zusammen, mit zweien gewinnt eine Mannschaft.
  void _insBuch(Hausabend t, int? sieger) {
    final wett = t.wettlauf, reihe = [for (final (i, h) in t.tische.indexed) if (!wett || i == sieger) ...h.sitze, if (wett) for (final (i, h) in t.tische.indexed) if (i != sieger) ...h.sitze];
    insBuch(reihe, sieger: wett && sieger != null ? [for (var i = 0; i < t.tische[sieger].sitze.length; i++) i] : const [], geschafft: wett && sieger != null ? null : sieger != null);
  }

  /// In welchem Zimmer man selbst war.
  Seite _seite(int m) => tisch.tische[m].amSchrank == meineId ? Seite.schrank : Seite.buch;

  Innenfolge _folge(int m) {
    final von = (tisch.lauf, m);
    if (_schrankfolgeVon != von) {
      _schrankfolge?.dispose();
      _schrankfolgeVon = von;
      _schrankfolge = Innenfolge(aussen: () => folge, lies: () => tisch.lauf == von.$1 ? tisch.zuege[m] : const [], huelle: () => ['h', von.$1, m]);
    }
    return _schrankfolge!;
  }

  // --- Mannschaften ------------------------------------------------------------------

  bool get _zwei => tisch.sitze.length > Haustisch.hoechstens || tisch.sitze.length == Haustisch.hoechstens && _umDieWette;

  /// Wer mit wem spielt, solange noch dieselben Leute da sind; sonst wird gemischt.
  List<List<String>> get _aufstellung {
    final alle = {for (final (id, _) in tisch.sitze) id};
    if (_teams case final t? when t.length == (_zwei ? 2 : 1) && t.expand((x) => x).toSet().containsAll(alle) && t.expand((x) => x).length == alle.length) return _teams = tisch.stelleAuf(t);
    return _teams = tisch.mische(zwei: _zwei, saat: math.Random().nextInt(1 << 30));
  }

  void _tippKopf(String id) {
    final erst = _tausch, t = _aufstellung;
    if (erst == null || erst == id || t.any((x) => x.contains(id) && x.contains(erst))) return setState(() => _tausch = erst == id ? null : id);
    Klang.instanz.spiele('tippen', laut: 0.7);
    String um(String x) => x == id ? erst : (x == erst ? id : x);
    setState(() {
      _teams = [for (final x in t) [for (final y in x) um(y)]];
      _tausch = null;
    });
  }

  void waehle(Bauplan plan) => ziehFrei(['plan', tisch.schritt, plan.kennung, plan.saat ?? math.Random().nextInt(1 << 30), sprache.value, Haustisch.fassung, _aufstellung]);

  Platz _platz(String id) => (look: lookVon(id), name: id == meineId ? runde.ichName : (tisch.sitze.where((s) => s.$1 == id).firstOrNull?.$2 ?? runde.nameVon(id)));
  List<Kartenplatz> _leute(Haustisch t) => [for (final (id, _) in t.sitze) _karte(id)];
  Kartenplatz _karte(String id) => (id: id, platz: _platz(id), farbe: abendstift(tisch, id));

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_v == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Unruhsaal(this));
    final t = tisch, m = t.mannschaft(meineId);
    if (t.phase == Abendstand.laeuft && m != null && !t.andereFassung) {
      return Schranktisch(
        key: ValueKey(('schrank', t.lauf, m)),
        runde: runde,
        vorrat: _v!,
        abend: t,
        neben: Nebentisch(folge: _folge(m), marke: neben?.marke ?? schranktitel(L.of(context), _v!, t.tische[m].schrank!.plan), raus: raus),
      );
    }
    return MZurueck(onZurueck: raus, child: mitZuruf(context, _inhalt(context, _v!)));
  }

  Widget _inhalt(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), t = tisch;
    if (t.andereFassung) return meldung(context, titel: l.unruh_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht) return meldung(context, titel: l.unruh_ruht, text: l.unruh_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (t.phase) {
      Abendstand.laeuft => _zusehen(context, v),
      Abendstand.danach when !_sucht => _danach(context, v),
      _ => _aussuchen(context, v),
    };
  }

  Widget _leiste(BuildContext context) => Tischleiste(
    leute: [for (final (id, _) in tisch.sitze) _platz(id)],
    da: [for (final _ in tisch.sitze) true],
    dran: const {},
    fertig: tisch.phase == Abendstand.danach && neben != null ? {for (var i = 0; i < tisch.sitze.length; i++) if (!tisch.fehlen.contains(i)) i} : const {},
    blase: leistenruf(context),
    rufe: zurufe(L.of(context)),
    onRuf: rufe,
  );

  Widget _aussuchen(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), viele = tisch.sitze.length >= Haustisch.hoechstens;
    return Tischseite(
      key: const ValueKey('unruh-aussuchen'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.unruh_titel,
      text: fuehrt ? l.unruh_aussuchen : l.unruh_sucht(wirt),
      onZu: raus,
      kopf: tischkopf(context, _leiste(context)),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('unruh-weiter'), text: meta.unruh.geschafft == 0 ? l.unruh_erster : l.unruh_weiter(meta.unruh.naechster + 1), icon: Icons.key_rounded, gross: true, onPressed: () => waehle(Bauplan.haus[meta.unruh.naechster]))],
      child: fuehrt
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [if (viele) ..._mannschaften(context), Hausplan(vorrat: v, stand: meta.unruh, onWahl: waehle)],
            )
          : Hausregeln(schritte: [l.unruh_so_1, l.unruh_so_2, l.unruh_so_3, if (viele) l.unruh_mannschaften_text]),
    );
  }

  List<Widget> _mannschaften(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), text = s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3), teams = _aufstellung, tausch = _tausch;
    return [
      if (tisch.sitze.length == Haustisch.hoechstens) ...[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final wette in [true, false])
              Semantics(
                selected: _umDieWette == wette,
                child: MKnopf(
                  key: ValueKey(wette ? 'unruh-wette' : 'unruh-zusammen'),
                  text: wette ? l.unruh_zwei_mannschaften : l.unruh_zusammen,
                  icon: wette ? Icons.flag_rounded : Icons.groups_rounded,
                  art: _umDieWette == wette ? MKnopfArt.haupt : MKnopfArt.zweit,
                  onPressed: () => setState(() {
                    _umDieWette = wette;
                    _tausch = null;
                  }),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
      if (teams.length > 1) ...[
        Text(l.unruh_mannschaften_text, style: text),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (m, wer) in teams.indexed) ...[
              if (m > 0) SizedBox(width: breit ? 16 : 8),
              Expanded(child: Mannschaftskarte(m, leute: [for (final id in wer) _karte(id)], vorn: wer.first, gewaehlt: tausch, onTipp: _tippKopf)),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MKnopf(
              key: const ValueKey('unruh-mischen'),
              text: l.unruh_mischen,
              art: MKnopfArt.zweit,
              icon: Icons.shuffle_rounded,
              onPressed: () {
                Klang.instanz.spiele('blatt');
                setState(() {
                  _teams = tisch.mische(zwei: true, saat: math.Random().nextInt(1 << 30));
                  _tausch = null;
                });
              },
            ),
            Text(tausch == null ? l.unruh_tauschen_so : l.unruh_tausche(_platz(tausch).name), style: text),
          ],
        ),
      ],
      const SizedBox(height: 24),
    ];
  }

  /// Wer keinen Platz mehr bekommen hat, sieht beiden Mannschaften zu.
  Widget _zusehen(BuildContext context, Unruhvorrat v) => Tischseite(
    key: const ValueKey('unruh-zusehen'),
    marke: schranktitel(L.of(context), v, tisch.tische.first.schrank!.plan),
    titel: L.of(context).unruh_titel,
    text: L.of(context).unruh_zusehen,
    onZu: raus,
    kopf: tischkopf(context, _leiste(context)),
    knoepfe: const [],
    child: Mannschaftsstand(tisch, leute: _leute),
  );

  Widget _danach(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), t = tisch, sieger = t.sieger, m = t.mannschaft(meineId), schau = t.tische[sieger ?? m ?? 0], plan = schau.schrank!.plan, nr = plan.nummer, saat = schau.schrank!.saat;
    final (titel, text) = !t.wettlauf
        ? (Hausergebnis.titel(l, schau), Hausergebnis.text(schau, v))
        : switch (sieger) {
            null => (l.unruh_beide_zu, v.stimme('zu', saat)),
            _ when sieger == m => (l.unruh_schneller, v.stimme('schneller', saat)),
            _ => (l.unruh_langsamer, v.stimme('langsamer', saat)),
          };
    final eigene = m == null ? null : t.tische[m], fertig = t.bereit(meineId);
    return Tischseite(
      key: const ValueKey('unruh-danach'),
      marke: neben?.marke ?? schranktitel(l, v, plan),
      titel: titel,
      text: neben != null && fertig ? l.gemeinsam_fehlt([for (final i in t.fehlen) t.sitze[i].$2].join(', ')) : text,
      onZu: raus,
      kopf: tischkopf(context, _leiste(context)),
      knoepfe: [
        if (neben != null) ...[
          if (ungeduldig && fertig) MKnopf(key: const ValueKey('unruh-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
          if (!fertig) MKnopf(key: const ValueKey('unruh-fertig'), text: l.abend_weiter, icon: Icons.arrow_forward_rounded, onPressed: () => zieh('bereit')),
        ] else if (fuehrt) ...[
          if (sieger != null && nr != null && nr + 1 < Bauplan.haus.length) MKnopf(key: const ValueKey('unruh-naechster'), text: l.unruh_naechster, icon: Icons.arrow_forward_rounded, onPressed: () => waehle(Bauplan.haus[nr + 1])),
          if (plan.tag == null || sieger == null)
            MKnopf(key: const ValueKey('unruh-nochmal'), text: t.wettlauf ? l.unruh_revanche : l.unruh_nochmal, art: sieger != null && nr != null ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.replay_rounded, onPressed: () => waehle(plan)),
          MKnopf(key: const ValueKey('unruh-zumhaus'), text: l.unruh_zum_haus, art: MKnopfArt.zweit, icon: Icons.house_rounded, onPressed: () => setState(() => _sucht = true)),
        ],
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (t.wettlauf && !schautHoch) ...[Mannschaftsstand(t, leute: _leute), const SizedBox(height: 22)],
          if (!t.wettlauf || sieger != null && nr != null)
            Hausergebnis(
              key: ValueKey('ergebnis-${t.schritt}'),
              tisch: schau,
              vorrat: v,
              seiten: {if (m != null) _seite(m)},
              andere: eigene == null ? '' : [for (final (id, _) in eigene.sitze) if ((id == eigene.amSchrank) != (meineId == eigene.amSchrank)) _platz(id).name].join(', '),
              nurBrief: t.wettlauf || schautHoch,
            ),
          pokalzeile,
          if (!fuehrt && neben == null) Padding(padding: const EdgeInsets.only(top: 18), child: Text(l.unruh_sucht(wirt), style: MSchrift.von(context).text.copyWith(fontSize: 18))),
        ],
      ),
    );
  }
}
