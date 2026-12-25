import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart';
import '../alibi/teile.dart' show Tischseite;
import '../ermittlung/gemeinsam/runde.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'ergebnis.dart';
import 'hausabend.dart';
import 'hausspiel.dart';
import 'mannschaft.dart';
import 'tisch.dart';
import 'uhr.dart';
import 'unruh_seite.dart' show Hausregeln, schrankzeile;
import 'vorrat.dart';
import 'werk.dart' show Seite;

/// Eine Mannschaft an ihrem Schrank, vom Platznehmen bis er offen ist oder klemmt.
class Schranktisch extends StatefulWidget {
  const Schranktisch({super.key, required this.runde, required this.vorrat, required this.neben, required this.abend});
  final Ermittlungsrunde runde;
  final Unruhvorrat vorrat;

  /// Bringt nur die Züge dieses einen Tischs.
  final Nebentisch neben;

  /// Der ganze Abend, um zu sehen, wie weit die anderen sind.
  final Hausabend abend;

  @override
  State<Schranktisch> createState() => SchranktischState();
}

class SchranktischState extends State<Schranktisch> with AmTisch<Schranktisch, Haustisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  String get spielId => RundenKapitel.unruh;
  @override
  Nebentisch get neben => widget.neben;
  @override
  Haustisch neuerTisch() => Haustisch(haelt: true);
  @override
  bool hoert(String von) => tisch.sitzt(von);
  @override
  Color stiftVon(String id) => abendstift(widget.abend, id);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'moment', text: l.unruh_ruf_moment),
    (id: 'langsam', text: l.unruh_ruf_langsam),
    (id: 'nochmal', text: l.unruh_ruf_nochmal),
    (id: 'habs', text: l.unruh_ruf_habs),
    (id: 'ja', text: l.unruh_ruf_ja),
    (id: 'nein', text: l.unruh_ruf_nein),
    (id: 'hoppla', text: l.unruh_ruf_hoppla),
  ];

  final uhr = Schrankuhr();
  Timer? _gleichlauf;

  /// Die Nummer des nächsten Handgriffs, auch wenn der letzte noch unterwegs ist.
  int _nummer = 0;

  bool get _amSchrank => tisch.amSchrank == meineId;

  @override
  void initState() {
    super.initState();
    uhr.beiNull = () {
      if (mounted && _amSchrank && tisch.phase == Hausphase.spielt) zieh('aus');
    };
    setzDich();
  }

  @override
  void dispose() {
    _gleichlauf?.cancel();
    uhr.dispose();
    super.dispose();
  }

  @override
  Object? stelle() => (tisch.phase, tisch.letzte?.nr);

  @override
  void geaendert(Object? vorher) {
    final (phase, nr) = vorher! as (Hausphase, int?);
    if (tisch.phase == Hausphase.spielt) {
      // Fehlt jemand, steht auch die Uhr.
      tisch.ruht ? uhr.halt() : uhr.weiter();
      if (tisch.letzte case final t? when t.nr != nr) {
        uhr.tempo = tisch.schrank!.tempo;
        // Die Uhr am Schrank geht vor.
        if (!_amSchrank && t.von == tisch.amSchrank && (uhr.genau - tisch.rest * 1000).abs() > 1500) uhr.stelle(tisch.rest * 1000);
      }
    }
    if (tisch.phase == phase) return;
    if (tisch.phase == Hausphase.spielt) Klang.instanz.spiele('glocke', laut: 0.7);
    if (tisch.phase == Hausphase.danach && !tisch.geschafft) Klang.instanz.spiele('riegel');
  }

  @override
  void neuerSchritt() {
    _nummer = 0;
    _gleichlauf?.cancel();
    if (tisch.phase != Hausphase.spielt) return uhr.halt();
    uhr
      ..starte(tisch.rest)
      ..tempo = tisch.schrank!.tempo;
    // Damit beide Hebel zugleich fallen können, gehen die Uhren in beiden Zimmern gleich.
    if (_amSchrank) _gleichlauf = Timer.periodic(const Duration(seconds: 3), (_) => runde.winke(['uhr', tisch.schritt, uhr.genau]));
  }

  @override
  void wink(String von, List<Object?> was) {
    if (was case ['uhr', final int schritt, final int ms] when schritt == tisch.schritt && von == tisch.amSchrank && !_amSchrank && tisch.phase == Hausphase.spielt) uhr.stelle(ms);
  }

  void _tu(int fach, Seite seite, List<int> was) {
    final n = math.max(_nummer, tisch.taten(meineId));
    _nummer = n + 1;
    ziehFrei(['tu', tisch.schritt, n, fach, seite.index, uhr.rest.value, was]);
  }

  /// Die andere Mannschaft, wenn es eine gibt.
  (int, Haustisch)? get _gegner => switch (widget.abend.mannschaft(meineId)) { final m? when widget.abend.wettlauf => (1 - m, widget.abend.tische[1 - m]), _ => null };

  Map<String, String> get _namen => {for (final (id, name) in tisch.sitze) id: id == meineId ? runde.ichName : name};
  Platz _platz(String id) => (look: lookVon(id), name: _namen[id] ?? runde.nameVon(id));
  List<Kartenplatz> _leute(Haustisch t) => [for (final (id, _) in t.sitze) (id: id, platz: _platz(id), farbe: abendstift(widget.abend, id))];

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => MZurueck(onZurueck: () => unawaited(_zurueck()), child: mitZuruf(context, _inhalt(context, widget.vorrat)));

  Future<void> _zurueck() async {
    if (tisch.phase == Hausphase.spielt && !tisch.ruht) {
      final l = L.of(context);
      final ja = await frageKarteikarte(context, titel: l.unruh_weg, text: l.unruh_weg_text_runde, ja: l.unruh_weg_ja, nein: l.unruh_weg_nein, gefaehrlich: true);
      if (!ja || !mounted) return;
    }
    raus();
  }

  Widget _inhalt(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), t = tisch;
    if (t.ruht) return meldung(context, titel: l.unruh_ruht, text: l.unruh_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (t.phase) {
      Hausphase.vorher => _vorher(context, v),
      Hausphase.spielt => Hausspiel(
        key: ValueKey('spiel-${t.schritt}'),
        tisch: t,
        vorrat: v,
        uhr: uhr,
        ich: meineId,
        onTu: _tu,
        onZu: () => unawaited(_zurueck()),
        namen: _namen,
        kopf: _leiste(context),
        rufe: zurufe(l),
        onRuf: rufe,
        gegner: _gegner,
      ),
      _ => _wartet(context),
    };
  }

  Widget _leiste(BuildContext context, {Set<int> fertig = const {}}) => Tischleiste(
    leute: [for (final (id, _) in tisch.sitze) _platz(id)],
    farben: [for (final (id, _) in tisch.sitze) stiftVon(id)],
    da: [for (final _ in tisch.sitze) true],
    dran: {?tisch.platz(tisch.amSchrank)},
    fertig: fertig,
    blase: leistenruf(context),
    rufe: zurufe(L.of(context)),
    onRuf: rufe,
  );

  Widget _vorher(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), t = tisch, schrank = t.schrank!, s = MSchrift.von(context), breit = MRahmen.doppelseite(context), f = MFarben.von(context), fehlen = t.fehlen, bereit = t.bereit(meineId), gegner = _gegner;
    Widget zimmer(String titel, String text, List<String> wer, IconData zeichen) {
      // Am Handy stehen mehrere Köpfe unter dem Text, sonst bleibt für ihn kein Platz.
      final unten = !breit && wer.length > 1;
      final koepfe = [for (final id in wer) Padding(padding: EdgeInsets.only(left: unten ? 0 : 8, right: unten ? 10 : 0, top: unten ? 10 : 0), child: Kopf(_platz(id), stiftVon(id), groesse: breit ? 76 : 54))];
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.2)),
        child: Row(
          children: [
            Icon(zeichen, size: breit ? 54 : 40, color: f.akzent),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.15)), Text(text, style: s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3)), if (unten) Row(children: koepfe)],
              ),
            ),
            if (!unten) ...koepfe,
          ],
        ),
      );
    }

    return Tischseite(
      key: const ValueKey('unruh-vorher'),
      marke: widget.neben.marke,
      titel: _amSchrank ? l.unruh_du_schrank : l.unruh_du_buch,
      text: schrankzeile(l, schrank.faecher.length, schrank.sekunden, schrank.plan.fehler),
      onZu: () => unawaited(_zurueck()),
      kopf: tischkopf(context, _leiste(context, fertig: {for (var i = 0; i < t.sitze.length; i++) if (!fehlen.contains(i)) i})),
      knoepfe: [
        MKnopf(key: const ValueKey('unruh-bereit'), text: bereit ? l.unruh_warte : l.unruh_bereit, icon: Icons.check_rounded, gross: true, onPressed: bereit ? null : () => zieh('bereit')),
        if (ungeduldig && bereit && fehlen.isNotEmpty) MKnopf(key: const ValueKey('unruh-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        if (!_amSchrank) MKnopf(key: const ValueKey('unruh-tausch'), text: l.unruh_ich_schrank, art: MKnopfArt.zweit, icon: Icons.swap_horiz_rounded, onPressed: () => zieh('tausch', meineId)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          zimmer(l.unruh_am_schrank, l.unruh_am_schrank_text, [t.amSchrank], Icons.door_sliding_rounded),
          const SizedBox(height: 10),
          zimmer(l.unruh_handbuch, t.leser.length > 1 ? l.unruh_am_buch_viele : l.unruh_am_buch_text, t.leser, Icons.menu_book_rounded),
          SizedBox(height: gegner == null ? 22 : 10),
          if (gegner case final g?) ...[
            Mannschaftskarte(g.$1, titel: l.unruh_gegen(Mannschaft.name(l, g.$1)), leute: _leute(g.$2), vorn: g.$2.amSchrank),
            const SizedBox(height: 22),
          ],
          Hausregeln(schritte: [_amSchrank ? l.unruh_schrank_1 : l.unruh_buch_1, l.unruh_so_2, l.unruh_so_3, if (gegner != null) l.unruh_wette_regel]),
        ],
      ),
    );
  }

  /// Der eigene Schrank klemmt, nebenan wird noch gespielt.
  Widget _wartet(BuildContext context) {
    final l = L.of(context);
    return Tischseite(
      key: const ValueKey('unruh-wartet'),
      marke: widget.neben.marke,
      titel: Hausergebnis.titel(l, tisch),
      text: l.unruh_warten_andere,
      onZu: raus,
      kopf: tischkopf(context, _leiste(context)),
      knoepfe: const [],
      child: Mannschaftsstand(widget.abend, leute: _leute),
    );
  }
}
