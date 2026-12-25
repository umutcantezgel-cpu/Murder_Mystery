import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart';
import '../alibi/teile.dart' show Tischseite;
import '../app/router.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'ergebnis.dart';
import 'haus.dart';
import 'hausplan.dart';
import 'hausspiel.dart';
import 'tisch.dart';
import 'uhr.dart';
import 'unruh_seite.dart' show Hausregeln, schranktitel, schrankzeile;
import 'vorrat.dart';
import 'werk.dart' show Seite;

/// „Das Haus Unruh“ zu zweit bis viert, jede Person am eigenen Gerät (Route `/unruh/runde`).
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

class UnruhrundeTisch extends StatefulWidget {
  const UnruhrundeTisch({super.key, required this.runde, this.vorrat});
  final Ermittlungsrunde runde;
  final Unruhvorrat? vorrat;

  @override
  State<UnruhrundeTisch> createState() => UnruhrundeTischState();
}

class UnruhrundeTischState extends State<UnruhrundeTisch> with AmTisch<UnruhrundeTisch, Haustisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  String get spielId => RundenKapitel.unruh;
  @override
  Haustisch neuerTisch() => Haustisch();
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

  Unruhvorrat? _v;
  final uhr = Schrankuhr();
  Timer? _gleichlauf;

  /// Wer aussucht, ist gerade wieder im Haus.
  bool _sucht = false;

  /// Die Nummer des nächsten Handgriffs, auch wenn der letzte noch unterwegs ist.
  int _nummer = 0;

  bool get _amSchrank => tisch.amSchrank == meineId;

  @override
  void initState() {
    super.initState();
    uhr.beiNull = () {
      if (mounted && _amSchrank && tisch.phase == Hausphase.spielt) zieh('aus');
    };
    if (widget.vorrat case final v?) {
      _v = v;
      setzDich();
    } else {
      unawaited(Unruhvorrat.laden(sprache.value).then((v) {
        if (mounted) setState(() => _v = v);
        if (mounted) setzDich();
      }));
    }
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
    if (tisch.letzte case final t? when t.nr != nr && tisch.phase == Hausphase.spielt) {
      uhr.tempo = tisch.schrank!.tempo;
      // Die Uhr am Schrank geht vor.
      if (!_amSchrank && t.von == tisch.amSchrank && (uhr.genau - tisch.rest * 1000).abs() > 1500) uhr.stelle(tisch.rest * 1000);
    }
    if (tisch.phase == phase) return;
    switch (tisch.phase) {
      case Hausphase.vorher:
        _sucht = false;
        Klang.instanz.spiele('tuer', laut: 0.8);
      case Hausphase.spielt:
        Klang.instanz.spiele('glocke', laut: 0.7);
      case Hausphase.danach:
        Klang.instanz.spiele(tisch.geschafft ? 'tresorauf' : 'riegel');
        Klang.instanz.spiele(tisch.geschafft ? 'erfolg' : 'pech', laut: 0.7, nach: const Duration(milliseconds: 500));
        if (!tisch.geschafft) return;
        final plan = tisch.schrank!.plan;
        meta.unruh.merke(plan.kennung, tisch.sterne);
        if (plan.nummer case final n?) meta.unruh.lies(n, [_amSchrank ? Seite.schrank : Seite.buch]);
      case Hausphase.leer:
    }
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

  void waehle(Bauplan plan) {
    // Reihum steht jemand anderes vor dem Schrank.
    final leute = [for (final (id, _) in tisch.sitze) id], wer = leute[(leute.indexOf(tisch.amSchrank) + 1) % leute.length];
    ziehFrei(['plan', tisch.schritt, plan.kennung, plan.saat ?? math.Random().nextInt(1 << 30), sprache.value, Haustisch.fassung, wer]);
  }

  Map<String, String> get _namen => {for (final (id, name) in tisch.sitze) id: id == meineId ? runde.ichName : name};
  Platz _platz(String id) => (look: lookVon(id), name: _namen[id] ?? '');

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_v == null) return Scaffold(backgroundColor: MFarben.von(context).grund);
    return MZurueck(onZurueck: () => unawaited(_zurueck()), child: mitZuruf(context, _inhalt(context, _v!)));
  }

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
    if (t.andereFassung) return meldung(context, titel: l.unruh_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht || t.sitze.length < t.mindestens) return meldung(context, titel: l.unruh_ruht, text: l.unruh_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (t.phase) {
      Hausphase.leer => _aussuchen(context, v),
      Hausphase.danach when _sucht => _aussuchen(context, v),
      Hausphase.vorher => _vorher(context, v),
      Hausphase.spielt => Hausspiel(key: ValueKey('spiel-${t.schritt}'), tisch: t, vorrat: v, uhr: uhr, ich: meineId, onTu: _tu, onZu: () => unawaited(_zurueck()), namen: _namen, kopf: _leiste(context), rufe: zurufe(l), onRuf: rufe),
      Hausphase.danach => _danach(context, v),
    };
  }

  Widget _leiste(BuildContext context, {Set<int> fertig = const {}}) => Tischleiste(
    leute: [for (final (id, _) in tisch.sitze) _platz(id)],
    da: [for (final _ in tisch.sitze) true],
    dran: {?tisch.platz(tisch.amSchrank)},
    fertig: fertig,
    blase: leistenruf(context),
    rufe: zurufe(L.of(context)),
    onRuf: rufe,
  );

  Widget _aussuchen(BuildContext context, Unruhvorrat v) {
    final l = L.of(context);
    return Tischseite(
      key: const ValueKey('unruh-aussuchen'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.unruh_titel,
      text: fuehrt ? l.unruh_aussuchen : l.unruh_sucht(wirt),
      onZu: () => unawaited(_zurueck()),
      kopf: tischkopf(context, _leiste(context)),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('unruh-weiter'), text: meta.unruh.geschafft == 0 ? l.unruh_erster : l.unruh_weiter(meta.unruh.naechster + 1), icon: Icons.key_rounded, gross: true, onPressed: () => waehle(Bauplan.haus[meta.unruh.naechster]))],
      child: fuehrt ? Hausplan(vorrat: v, stand: meta.unruh, onWahl: waehle) : Hausregeln(schritte: [l.unruh_so_1, l.unruh_so_2, l.unruh_so_3]),
    );
  }

  Widget _vorher(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), t = tisch, schrank = t.schrank!, s = MSchrift.von(context), breit = MRahmen.doppelseite(context), f = MFarben.von(context), fehlen = t.fehlen, bereit = t.bereit(meineId);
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
      marke: schranktitel(l, v, schrank.plan),
      titel: _amSchrank ? l.unruh_du_schrank : l.unruh_du_buch,
      text: schrankzeile(l, schrank.faecher.length, schrank.sekunden, schrank.plan.fehler),
      onZu: () => unawaited(_zurueck()),
      kopf: tischkopf(context, _leiste(context, fertig: {for (var i = 0; i < t.sitze.length; i++) if (!fehlen.contains(i)) i})),
      knoepfe: [
        MKnopf(key: const ValueKey('unruh-bereit'), text: bereit ? l.unruh_warte : l.unruh_bereit, icon: Icons.check_rounded, gross: true, onPressed: bereit ? null : () => zieh('bereit')),
        if (!_amSchrank) MKnopf(key: const ValueKey('unruh-tausch'), text: l.unruh_ich_schrank, art: MKnopfArt.zweit, icon: Icons.swap_horiz_rounded, onPressed: () => zieh('tausch', meineId)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          zimmer(l.unruh_am_schrank, l.unruh_am_schrank_text, [t.amSchrank], Icons.door_sliding_rounded),
          const SizedBox(height: 10),
          zimmer(l.unruh_handbuch, t.leser.length > 1 ? l.unruh_am_buch_viele : l.unruh_am_buch_text, t.leser, Icons.menu_book_rounded),
          const SizedBox(height: 22),
          Hausregeln(schritte: [_amSchrank ? l.unruh_schrank_1 : l.unruh_buch_1, l.unruh_so_2, l.unruh_so_3]),
        ],
      ),
    );
  }

  Widget _danach(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), t = tisch, plan = t.schrank!.plan, nr = plan.nummer;
    return Tischseite(
      key: const ValueKey('unruh-danach'),
      marke: schranktitel(l, v, plan),
      titel: Hausergebnis.titel(l, t),
      text: Hausergebnis.text(t, v),
      onZu: () => unawaited(_zurueck()),
      kopf: tischkopf(context, _leiste(context)),
      knoepfe: [
        if (fuehrt) ...[
          if (t.geschafft && nr != null && nr + 1 < Bauplan.haus.length) MKnopf(key: const ValueKey('unruh-naechster'), text: l.unruh_naechster, icon: Icons.arrow_forward_rounded, onPressed: () => waehle(Bauplan.haus[nr + 1])),
          if (plan.tag == null || !t.geschafft) MKnopf(key: const ValueKey('unruh-nochmal'), text: l.unruh_nochmal, art: t.geschafft && nr != null ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.replay_rounded, onPressed: () => waehle(plan)),
          MKnopf(key: const ValueKey('unruh-zumhaus'), text: l.unruh_zum_haus, art: MKnopfArt.zweit, icon: Icons.house_rounded, onPressed: () => setState(() => _sucht = true)),
        ],
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hausergebnis(
            key: ValueKey('ergebnis-${t.schritt}'),
            tisch: t,
            vorrat: v,
            seiten: {_amSchrank ? Seite.schrank : Seite.buch},
            andere: _amSchrank ? [for (final id in t.leser) _namen[id]].join(', ') : _namen[t.amSchrank],
          ),
          if (!fuehrt) Padding(padding: const EdgeInsets.only(top: 18), child: Text(l.unruh_sucht(wirt), style: MSchrift.von(context).text.copyWith(fontSize: 18))),
        ],
      ),
    );
  }
}
