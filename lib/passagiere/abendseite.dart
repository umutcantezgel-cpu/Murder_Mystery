import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'abend.dart';
import 'aussage.dart';
import 'fahrkarte.dart';
import 'reise.dart';
import 'tafel.dart';
import 'teile.dart';
import 'zeichen.dart';

/// Ein Abend am Kapitänstisch, auf der Überfahrt, zur Kaffeetafel oder einfach so.
class Abendseite extends StatefulWidget {
  const Abendseite({
    super.key,
    required this.abend,
    required this.wetter,
    required this.marke,
    required this.titel,
    this.helfer = const [],
    this.knoepfe,
    this.geduldVon = 0,
    this.ratKostet = 0,
    this.onRat,
    this.erklaeren = false,
    required this.onZu,
    required this.onFertig,
    required this.onAus,
    this.nachGestaendnis,
  });

  final Abend abend;
  final Wetter wetter;
  final String marke, titel;
  final List<Helfer> helfer;

  /// Das Trinkgeld in der Tasche, null, wenn es hier keins gibt.
  final int? knoepfe;
  final int geduldVon;

  /// Was ein Rat kostet. [onRat] zieht es ab.
  final int ratKostet;
  final VoidCallback? onRat;

  /// Zeigt zuerst, wer heute Abend am Tisch sitzt.
  final bool erklaeren;
  final VoidCallback onZu;

  /// Alle sind gefunden, und das letzte Geständnis ist gehört.
  final VoidCallback onFertig;

  /// Die Kapitänin hat genug.
  final VoidCallback onAus;

  /// Die Knöpfe unter dem Geständnis, sonst geht es einfach weiter.
  final List<Widget> Function(BuildContext context, int person, VoidCallback weiter)? nachGestaendnis;

  @override
  State<Abendseite> createState() => AbendseiteState();
}

enum _Drauf { nichts, vorspann, saetze, karte }

class AbendseiteState extends State<Abendseite> {
  late _Drauf _drauf;
  int _platz = 0;
  Frage _wie = Frage.mitKarte;

  /// Was die Kapitänin gerade sagt, statt jemandem am Tisch.
  String? _wort;

  /// Wer gerade helfen will, aber noch auf das Zeichen wartet. Danach ist die Sache weg oder die Person müde.
  Helfer? _vor;
  static bool _regeln = true;

  Abend get a => widget.abend;

  @override
  void initState() {
    super.initState();
    _drauf = widget.erklaeren ? _Drauf.vorspann : _Drauf.nichts;
    a.addListener(_draengt);
    _draengt();
    if (widget.wetter == Wetter.sturm) Klang.instanz.spiele('pass_sturm', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    a.removeListener(_draengt);
    super.dispose();
  }

  double _druck = -1;

  /// Je weniger Anker die Kapitänin noch hat, desto unruhiger wird die Musik.
  void _draengt() {
    final druck = switch (a.geduld) { <= 1 => 0.8, 2 => 0.45, _ => 0.15 };
    if (druck != _druck) Musikregie.instanz.spieldruck(_druck = druck);
  }

  void tippe(int platz) {
    _vor = null;
    final k = Klang.instanz, suchte = a.sucht, notizen = a.stand.notizen.length;
    if (!a.darf(platz)) return k.spiele('pech', laut: 0.5);
    if (suchte == null && !a.gehoert(platz) && a.dunkel) {
      k.spiele('pech', laut: 0.5);
      setState(() => _wort = L.of(context).pass_zu_dunkel);
      return a.waehle(platz);
    }
    final neu = a.tippe(platz);
    k.spiele(neu ? 'regung_geschirr' : 'blatt', varianten: neu ? 1 : 4, laut: neu ? 0.7 : 0.45);
    // Das war das letzte Gespräch bei Licht.
    if (neu && a.dunkel) k.spiele('pass_licht_aus', nach: const Duration(milliseconds: 600));
    _nachHilfe(notizen, suchte != null && a.sucht == null);
    if (suchte == null) setState(() => _wort = null);
  }

  void _nachHilfe(int vorher, bool fertig) {
    if (a.stand.notizen.length > vorher) {
      Klang.instanz.spiele('aufhorchen', varianten: 2);
      Haptics.medium();
      setState(() => _wort = notiztext(L.of(context), a, a.stand.notizen.last));
    } else if (fertig) {
      setState(() => _wort = null);
    }
  }

  void frage(int platz) {
    final wie = a.frage(platz);
    Klang.instanz
      ..spiele('glocke', laut: 0.7)
      ..spiele(wie == Frage.ohneKarte ? 'pass_schreck' : 'pass_knips', varianten: 2, nach: const Duration(milliseconds: 420));
    if (wie == Frage.mitKarte) Klang.instanz.spiele('pass_anker', laut: 0.8, nach: const Duration(milliseconds: 1150));
    if (wie == Frage.ohneKarte && a.fertig) Klang.instanz.spiele('erfolg', laut: 0.8, nach: const Duration(milliseconds: 1900));
    wie == Frage.ohneKarte ? Haptics.heavy() : Haptics.medium();
    setState(() {
      _platz = platz;
      _wie = wie;
      _wort = null;
      _drauf = _Drauf.karte;
    });
  }

  void nachKarte() {
    Klang.instanz.spiele('blatt', varianten: 4, laut: 0.6);
    if (a.fertig && a.dunkel) Klang.instanz.spiele('pass_licht_an');
    if (a.fertig) return widget.onFertig();
    if (a.geduld <= 0) return widget.onAus();
    setState(() => _drauf = _Drauf.nichts);
  }

  void hilfe(Helfer h) {
    final l = L.of(context), wort = a.vorrat.hilfen[h.kann]!;
    if (!h.bereit || !a.geht(h.kann)) {
      Klang.instanz.spiele('pech', laut: 0.5);
      return setState(() {
        a.waehle(null);
        _vor = null;
        _wort = h.bereit ? wort.regel : '${wort.regel} ${l.pass_ruht}';
      });
    }
    Klang.instanz.spiele('knopf', laut: 0.7);
    final vorher = a.stand.notizen.length, erst = h.kann.zeigt == 0 && _vor != h;
    setState(() {
      _wort = null;
      _vor = erst ? h : null;
    });
    if (erst) return a.brichAb();
    a.hilfe(h.kann, h.person);
    if (h.kann.zeigt == 0) {
      a.waehle(a.stand.notizen.length > vorher && h.kann == Hilfe.ehrlicher ? a.gewaehlt : null);
      _nachHilfe(vorher, true);
      if (h.kann == Hilfe.schutz || h.kann == Hilfe.geduld) setState(() => _wort = wort.regel);
    }
  }

  void rat() {
    _vor = null;
    final l = L.of(context);
    if ((widget.knoepfe ?? 99) < widget.ratKostet) {
      Klang.instanz.spiele('pech', laut: 0.5);
      return setState(() {
        a.waehle(null);
        _wort = l.pass_rat_zu_teuer(widget.ratKostet);
      });
    }
    final da = a.frageKapitaenin(), r = a.rat;
    Klang.instanz.spiele(da ? 'aufhorchen' : 'pech', varianten: da ? 2 : 1, laut: 0.8);
    if (da) widget.onRat?.call();
    setState(() {
      a.waehle(da ? r!.platz : null);
      if (r == null) {
        _wort = a.stand.gehoert.length < a.n && !a.dunkel ? l.pass_rat_mehr : l.pass_rat_nichts;
      } else {
        final wer = [for (final p in r.aus) a.name(p)], namen = wer.length > 3 ? l.pass_rat_allen : '${wer.take(wer.length - 1).join(', ')}${wer.length > 1 ? ' ${l.pass_und} ' : ''}${wer.last}';
        _wort = '${l.pass_rat_aus(namen, wer.length)} ${r.blind ? l.pass_rat_ohne(a.name(r.platz)) : l.pass_rat_mit(a.name(r.platz))}';
      }
    });
  }

  void _zu() {
    if (_drauf == _Drauf.saetze || _drauf == _Drauf.vorspann) return setState(() => _drauf = _Drauf.nichts);
    if (a.sucht != null) return a.brichAb();
    widget.onZu();
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: _zu,
    child: Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: ListenableBuilder(
        listenable: a,
        builder: (context, _) => Stack(
          children: [
            Positioned.fill(
              child: ExcludeFocus(
                excluding: _drauf != _Drauf.nichts,
                child: ExcludeSemantics(excluding: _drauf != _Drauf.nichts, child: LayoutBuilder(builder: (context, box) => MRahmen.doppelseite(context) ? _quer(context, box) : _hoch(context, box))),
              ),
            ),
            if (_drauf != _Drauf.nichts) Positioned.fill(child: _darueber(context)),
          ],
        ),
      ),
    ),
  );

  Widget _tafel() => Tafel(abend: a, wetter: widget.wetter, onTipp: tippe, mitte: _tablett());

  /// Das silberne Tablett in der Mitte: wie viele noch fehlen.
  Widget _tablett() => FittedBox(
    child: Container(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 9),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(60), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF4F6F7), Color(0xFFB9C3C8), Color(0xFFE4E9EB)]), border: Border.all(color: const Color(0xFF8E9BA1), width: 1.4), boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 5, offset: Offset(0, 3))]),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(a.tisch.vorgabe.vielleicht ? '${a.tisch.vorgabe.tricks.length - a.stand.ohneKarte.length}?' : '${a.fehlen}', style: MRohSchrift.titel.copyWith(fontSize: 40, height: 1, color: Saal.tinte)),
          Text(L.of(context).pass_noch_ohne, style: MDruckSchrift.leise.copyWith(fontSize: 15, height: 1.1, fontWeight: FontWeight.w700, color: Saal.tinte)),
        ],
      ),
    ),
  );

  Widget _hoch(BuildContext context, BoxConstraints box) {
    final oben = MediaQuery.paddingOf(context).top, unten = MediaQuery.paddingOf(context).bottom, h = box.maxHeight - oben - unten, knapp = h < 730, mitHelfern = widget.helfer.isNotEmpty;
    return Column(
      children: [
        SizedBox(height: oben + 4),
        _kopf(context, 16, 6),
        SizedBox(height: (h * (knapp && mitHelfern ? 0.37 : (knapp ? 0.42 : 0.46))).clamp(230.0, 460.0), width: double.infinity, child: _tafel()),
        if (mitHelfern) _helferreihe(EdgeInsets.fromLTRB(10, knapp ? 5 : 8, 10, 0), knapp: knapp),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(14, 10, 14, 6), child: _feld(context))),
        _leiste(context, EdgeInsets.fromLTRB(14, 6, 14, 10 + unten), knapp: knapp),
      ],
    );
  }

  Widget _quer(BuildContext context, BoxConstraints box) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(flex: 13, child: _tafel()),
      Expanded(
        flex: 10,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 14),
            _kopf(context, 28, 16),
            if (widget.helfer.isNotEmpty) _helferreihe(const EdgeInsets.fromLTRB(22, 12, 22, 0)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(28, 16, 28, 10),
                children: [
                  _feld(context),
                  const SizedBox(height: 20),
                  ..._satzliste(context),
                ],
              ),
            ),
            _leiste(context, const EdgeInsets.fromLTRB(28, 10, 28, 22)),
          ],
        ),
      ),
    ],
  );

  Widget _kopf(BuildContext context, double links, double rechts) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), v = a.vorrat, klein = s.text.copyWith(fontSize: breit ? 17 : 14.5, height: 1.15);
    return Padding(
      padding: EdgeInsets.only(left: links, right: rechts),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.marke, maxLines: 1, overflow: TextOverflow.ellipsis, style: klein.copyWith(color: f.akzentHell)),
                    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(widget.titel, maxLines: 1, style: s.ueberschrift.copyWith(fontSize: breit ? 34 : 22, height: 1.1))),
                  ],
                ),
              ),
              if (widget.knoepfe case final k?) Padding(padding: const EdgeInsets.only(right: 12), child: Knopfgeld(k, groesse: breit ? 25 : 20)),
              Geduldsanker(a.geduld, groesse: breit ? 28 : 22, von: widget.geduldVon),
              const SizedBox(width: 6),
              ZuKnopf(onZu: widget.onZu),
            ],
          ),
          Semantics(
            button: true,
            label: '${l.pass_ohne_am_tisch} ${[for (final t in gezaehlt(a.tisch.vorgabe)) trickzahl(l, v, t)].join(', ')}',
            excludeSemantics: true,
            onTap: () => setState(() => _drauf = _Drauf.vorspann),
            child: MTipp(
              key: const ValueKey('pass-tricks'),
              onTap: () => setState(() => _drauf = _Drauf.vorspann),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 10, 6),
                child: Wrap(
                  spacing: 7,
                  runSpacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (widget.wetter != Wetter.klar) _marke(context, wetterbild(widget.wetter), a.gespraeche == null ? v.wetter[widget.wetter]!.name : l.pass_licht(math.max(0, a.gespraeche! - a.stand.gehoert.length)), const Color(0xFF35606B)),
                    for (final t in gezaehlt(a.tisch.vorgabe)) _marke(context, trickbild(t.trick), trickzahl(l, v, t), const Color(0xFF8C3322)),
                    Icon(Icons.info_outline_rounded, size: breit ? 24 : 20, color: f.akzentHell),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marke(BuildContext context, IconData bild, String text, Color farbe) {
    final breit = MRahmen.doppelseite(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 3, 9, 3),
      decoration: BoxDecoration(color: farbe, borderRadius: BorderRadius.circular(14)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(bild, size: breit ? 20 : 17, color: const Color(0xFFFFF3DC)),
          const SizedBox(width: 5),
          Text(text, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 17 : 14.5, height: 1.15, fontWeight: FontWeight.w700, color: const Color(0xFFFFF3DC))),
        ],
      ),
    );
  }

  Widget _helferreihe(EdgeInsets rand, {bool knapp = false}) => Padding(
    padding: rand,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, h) in widget.helfer.indexed)
            if (!h.kann.still || h.person == null) Padding(padding: const EdgeInsets.only(right: 6), child: Helferknopf(key: ValueKey('pass-helfer-$i'), helfer: h, vorrat: a.vorrat, ohneNamen: knapp, geht: a.geht(h.kann), onTap: () => hilfe(h))),
        ],
      ),
    ),
  );

  // --- Um wen es geht ---

  Widget _feld(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.28);
    if (a.sucht case final x?) {
      final wer = x.platz == null ? a.vorrat.hilfen[x.hilfe]!.regel : a.vorrat.regel(a.tisch.berufe[x.platz!]);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.pass_zeige(x.wieviele - a.ausgesucht.length), style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.15)),
          const SizedBox(height: 6),
          Text(wer, style: text),
          const SizedBox(height: 12),
          MKnopf(key: const ValueKey('pass-abbruch'), text: l.pass_doch_nicht, art: MKnopfArt.zweit, icon: Icons.undo_rounded, onPressed: a.brichAb),
        ],
      );
    }
    if (_vor case final h?) {
      final wort = a.vorrat.hilfen[h.kann]!, wer = h.person == null ? null : a.vorrat.leute[h.person!];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(wer == null ? a.vorrat.sachen[h.kann]! : '${wer.vorname}: ${wort.name}', style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.15)),
          const SizedBox(height: 6),
          Text(wort.regel, style: text),
          const SizedBox(height: 12),
          MKnopf(key: const ValueKey('pass-einsetzen'), text: l.pass_einsetzen, icon: hilfebild(h.kann), onPressed: () => hilfe(h)),
        ],
      );
    }
    final p = a.gewaehlt;
    if (p == null) return Kapitaenswort(_wort ?? (a.stand.gehoert.isEmpty ? l.pass_anfang : l.pass_weiter_tippen), einmal: true);
    final saetze = a.saetzeVon(p), passt = a.passt(), wer = a.person(p), gehoert = a.gehoert(p);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_wort case final w?) Padding(padding: const EdgeInsets.only(bottom: 10), child: Kapitaenswort(w, einmal: true)),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gehoert ? '${a.name(p)}, ${a.berufsname(p)}' : a.name(p), style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.12)),
                  if (wer.merkmale.isNotEmpty) Text([for (final m in wer.merkmale) merkmalname(l, m)].join(' · '), style: text.copyWith(fontSize: text.fontSize! - 1.5, color: MFarben.von(context).akzentHell)),
                ],
              ),
            ),
            if (gehoert)
              IconButton(
                key: const ValueKey('pass-regel'),
                tooltip: l.pass_regel_zeigen,
                onPressed: () => setState(() => _regeln = !_regeln),
                icon: Icon(_regeln ? Icons.info_rounded : Icons.info_outline_rounded, size: 26),
                style: IconButton.styleFrom(foregroundColor: MFarben.von(context).akzentHell, minimumSize: const Size.square(MMass.tippflaeche)),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (!gehoert) Text(l.pass_noch_nicht_gehoert, style: text) else if (a.heiser(p)) Blatt(child: Text(l.pass_heiser(a.name(p)), style: papierschrift(context))),
        for (final z in saetze)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Blatt(rand: _randfarbe(passt[z]), child: Semantics(liveRegion: z == saetze.last, child: Text(a.text(z), style: papierschrift(context, plus: 0.5)))),
          ),
        if (saetze.any((z) => passt[z] == false)) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(l.pass_streit, style: text.copyWith(color: const Color(0xFFFFA48C)))),
        if (a.willFragen(p))
          MKnopf(key: const ValueKey('pass-zeigen'), text: l.pass_leute_zeigen(a.tisch.berufe[p].fragt), icon: Icons.touch_app_rounded, onPressed: () => a.sucheFuerPlatz(p)),
        if (gehoert && _regeln) Padding(padding: const EdgeInsets.only(top: 4), child: Text(a.vorrat.regel(a.tisch.berufe[p]), style: text.copyWith(fontSize: text.fontSize! - 1, color: MFarben.von(context).papier.withValues(alpha: 0.82)))),
      ],
    );
  }

  static Color _randfarbe(bool? passt) => switch (passt) { true => Saal.mit, false => Saal.ohne, null => Saal.gold };

  /// Alle Sätze untereinander, am Rechner immer zu sehen.
  List<Widget> _satzliste(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = s.text.copyWith(fontSize: breit ? 17.5 : 16, height: 1.27), passt = a.passt(), alle = a.alleSaetze;
    return [
      if (alle.isNotEmpty || a.stand.notizen.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.pass_notizblock, style: s.ueberschrift.copyWith(fontSize: breit ? 24 : 21, height: 1.1))),
      for (final x in a.stand.notizen)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Icon(hilfebild(x.hilfe), size: 24, color: const Color(0xFF9EDDBE)), const SizedBox(width: 10), Expanded(child: Text(notiztext(l, a, x), style: text.copyWith(color: const Color(0xFFC9F0DC), fontWeight: FontWeight.w600)))],
          ),
        ),
      for (final (i, z) in alle.indexed)
        Semantics(
          button: true,
          child: MTipp(
            key: ValueKey('pass-satz-$i'),
            onTap: () {
              setState(() {
                _wort = null;
                _vor = null;
                _drauf = _Drauf.nichts;
              });
              a.waehle(z.satz.wer);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
              decoration: BoxDecoration(color: a.gewaehlt == z.satz.wer ? f.flaecheHoch : null, border: Border(left: BorderSide(color: _randfarbe(passt[z]), width: 4), bottom: BorderSide(color: f.linie))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(berufsbild(z.als), size: 23, color: f.akzentHell),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(TextSpan(children: [TextSpan(text: '${a.name(z.satz.wer)}: ', style: const TextStyle(fontWeight: FontWeight.w800)), TextSpan(text: a.text(z))]), style: text.copyWith(color: z.satz.art == Satzart.stumm ? f.papier.withValues(alpha: 0.6) : f.papier)),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  Widget _leiste(BuildContext context, EdgeInsets rand, {bool knapp = false}) {
    final l = L.of(context), p = a.gewaehlt, breit = MRahmen.doppelseite(context), kennt = p != null && (a.stand.mitKarte.contains(p) || a.stand.ohneKarte.contains(p)), zeigen = p != null && !kennt && a.sucht == null;
    return Padding(
      padding: rand,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (final (z, icon, wort, kurz, farbe) in [(Zeichen.karte, Icons.confirmation_number_rounded, l.pass_zeichen_mit, l.pass_kurz_mit, Saal.mit), (Zeichen.fraglich, Icons.question_mark_rounded, l.pass_zeichen_fraglich, l.pass_zeichen_fraglich, const Color(0xFF8A7748)), (Zeichen.ohne, Icons.no_accounts_rounded, l.pass_zeichen_ohne, l.pass_kurz_ohne, Saal.ohne)])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _zeichenknopf(context, z, icon, wort, kurz, farbe, zeigen ? () {
                      Klang.instanz.spiele('stift', laut: 0.6);
                      a.schreibe(p, z);
                    } : null, zeigen && a.stand.zeichen[p] == z),
                  ),
                ),
              if (!breit) _rund(context, const ValueKey('pass-saetze'), Icons.menu_book_rounded, l.pass_notizblock, () => setState(() => _drauf = _Drauf.saetze)),
              const SizedBox(width: 4),
              _rund(context, const ValueKey('pass-rat'), Icons.lightbulb_rounded, widget.ratKostet == 0 ? l.pass_rat : l.pass_rat_preis(widget.ratKostet), rat, zahl: widget.ratKostet),
            ],
          ),
          const SizedBox(height: 8),
          MKnopf(
            key: const ValueKey('pass-karte'),
            text: p == null ? l.pass_karte_bitte : l.pass_karte_von(a.name(p)),
            gross: !knapp,
            icon: Icons.confirmation_number_rounded,
            onPressed: zeigen ? () => frage(p) : null,
          ),
        ],
      ),
    );
  }

  Widget _zeichenknopf(BuildContext context, Zeichen z, IconData icon, String wort, String kurz, Color farbe, VoidCallback? tun, bool an) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return Opacity(
      opacity: tun == null ? 0.4 : 1,
      child: Semantics(
        button: true,
        enabled: tun != null,
        selected: an,
        label: wort,
        excludeSemantics: true,
        onTap: tun,
        child: MTipp(
          key: ValueKey('pass-zeichen-${z.name}'),
          onTap: tun,
          child: Container(
            height: MMass.tippflaeche,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(color: an ? farbe : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: farbe, width: 1.8)),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Icon(icon, size: 21, color: an ? const Color(0xFFFFFFFF) : Color.lerp(farbe, const Color(0xFFFFFFFF), 0.45)),
                  const SizedBox(width: 5),
                  Text(kurz, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 17, height: 1.1, fontWeight: FontWeight.w700, color: an ? const Color(0xFFFFFFFF) : f.papier)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rund(BuildContext context, Key key, IconData icon, String wort, VoidCallback tun, {int zahl = 0}) => Stack(
    clipBehavior: Clip.none,
    children: [
      IconButton(
        key: key,
        onPressed: tun,
        tooltip: wort,
        icon: Icon(icon, size: 25),
        style: IconButton.styleFrom(foregroundColor: MFarben.von(context).akzentHell, backgroundColor: MFarben.von(context).flaecheHoch, minimumSize: const Size.square(MMass.tippflaeche)),
      ),
      if (zahl > 0) Positioned(right: -2, top: -4, child: IgnorePointer(child: Container(padding: const EdgeInsets.fromLTRB(4, 1, 5, 1), decoration: BoxDecoration(color: Saal.tinte, borderRadius: BorderRadius.circular(9)), child: Knopfgeld(zahl, groesse: 13)))),
    ],
  );

  // --- Darüber ---

  Widget _darueber(BuildContext context) => switch (_drauf) {
    _Drauf.karte => Kartenszene(
      key: ValueKey('karte-$_platz'),
      abend: a,
      platz: _platz,
      wie: _wie,
      knoepfe: _wie == Frage.ohneKarte && widget.nachGestaendnis != null ? (context) => widget.nachGestaendnis!(context, a.tisch.leute[_platz], nachKarte) : null,
      onWeiter: nachKarte,
    ),
    _Drauf.vorspann => Vorspann(abend: a, wetter: widget.wetter, titel: widget.titel, onZu: () {
      Klang.instanz.spiele('tisch_glocke', varianten: 2, laut: 0.7);
      setState(() => _drauf = _Drauf.nichts);
    }),
    _ => Ueberblatt(
      titel: L.of(context).pass_notizblock,
      onZu: () => setState(() => _drauf = _Drauf.nichts),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: a.alleSaetze.isEmpty && a.stand.notizen.isEmpty ? [Text(L.of(context).pass_notizblock_leer, style: MSchrift.von(context).text.copyWith(fontSize: 17))] : _satzliste(context).skip(1).toList()),
    ),
  };
}

String merkmalname(L l, Merkmal m) => switch (m) { Merkmal.hut => l.pass_merkmal_hut, Merkmal.brille => l.pass_merkmal_brille, Merkmal.bart => l.pass_merkmal_bart, Merkmal.rot => l.pass_merkmal_rot, Merkmal.grau => l.pass_merkmal_grau };
