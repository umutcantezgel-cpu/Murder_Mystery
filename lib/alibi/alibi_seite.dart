import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../geraet/wach_bleiben.dart';
import '../kabinett/siegerehrung.dart';
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import 'auftritt.dart';
import 'karte.dart';
import 'skizzenbuch.dart';
import 'skizzenkarte.dart';
import 'spiel.dart';
import 'stand.dart';
import 'vorrat.dart';
import 'zeichen.dart';
import 'zeichenblatt.dart';

/// „Das falsche Alibi“ (Route `/alibi`): drei bis acht Leute, ein Gerät. Die Regeln stehen in [Alibispiel].
class AlibiSeite extends StatefulWidget {
  const AlibiSeite({super.key, required this.zurueck, this.saat, this.vorrat});
  final String zurueck;

  /// Nur für Tests und Bilder: immer dasselbe Spiel.
  final int? saat;
  final Alibivorrat? vorrat;

  @override
  State<AlibiSeite> createState() => AlibiSeiteState();
}

/// Ein Platz in der Aufstellung.
class _Stuhl {
  _Stuhl(this.gast, String name) : name = TextEditingController(text: name);
  String gast;
  final TextEditingController name;
}

class AlibiSeiteState extends State<AlibiSeite> with WachBleiben {
  static const _rundenWahl = [3, 6, 9];

  Alibivorrat? _vorrat;
  final List<_Stuhl> _stuehle = [];
  int _runden = 3;
  Set<Rundenart> _arten = {...Rundenart.values};
  Alibispiel? spiel;
  List<Skizzenblattstand> _buch = const [];
  bool _imBuch = false;

  // Was auf der gerade offenen Seite schon geschehen ist. Jeder Schritt räumt es ab ([_schritt]).

  /// Die Karte lag offen, die Zählung läuft, sie ist durch, jemand hat sich zum Abstimmen gemeldet, der Stempel sitzt.
  bool _gelesen = false, _zaehlt = false, _gezaehlt = false, _bereit = false, _gestempelt = false;
  List<Offset>? _strich;
  int? _wahl, _hervor;

  /// Es wird offen gezeigt statt geheim abgestimmt.
  bool _offen = false;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _setzeAn(v);
    } else {
      unawaited(Alibivorrat.laden(sprache.value).then((v) {
        if (mounted) setState(() => _setzeAn(v));
      }));
    }
    unawaited(_liesBuch());
  }

  void _setzeAn(Alibivorrat v) {
    _vorrat = v;
    final stand = context.read<MetaStore>().alibi, gaeste = v.leute.keys.toList();
    for (final (gast, name) in stand.leute.take(Alibispiel.hoechstens)) {
      if (v.leute.containsKey(gast)) _stuehle.add(_Stuhl(gast, name));
    }
    for (final g in gaeste.take(4)) {
      if (_stuehle.length < Alibispiel.mindestens || stand.leute.isEmpty) _stuehle.add(_Stuhl(g, v.leute[g]!.name));
    }
    if (_rundenWahl.contains(stand.runden)) _runden = stand.runden;
    if (stand.arten.isNotEmpty) _arten = stand.arten;
  }

  Future<void> _liesBuch() async {
    final b = await Skizzenbuch.lies();
    if (mounted) setState(() => _buch = b);
  }

  @override
  void dispose() {
    for (final p in _stuehle) {
      p.name.dispose();
    }
    super.dispose();
  }

  String _name(String gast) => _vorrat!.leute[gast]!.name;
  Platz _platz(Teilnehmer t) => (look: _vorrat!.leute[t.gast]!.look, name: t.name);
  List<Platz> get _plaetze => [for (final t in spiel!.leute) _platz(t)];

  /// Tut etwas im Spiel und räumt auf, was zur alten Seite gehörte.
  void _schritt(VoidCallback tue) => setState(() {
    tue();
    _gelesen = _zaehlt = _gezaehlt = _bereit = _gestempelt = false;
    _strich = null;
    _wahl = _hervor = null;
  });

  // --- Aufstellen ---

  String? _frei([String? nach]) {
    final gaeste = _vorrat!.leute.keys.toList(), besetzt = {for (final p in _stuehle) p.gast}, i = nach == null ? 0 : gaeste.indexOf(nach) + 1;
    return [...gaeste.skip(i), ...gaeste.take(i)].where((g) => !besetzt.contains(g)).firstOrNull;
  }

  void _tausche(_Stuhl p) {
    final neu = _frei(p.gast);
    if (neu == null) return;
    setState(() {
      if (p.name.text.trim() == _name(p.gast)) p.name.text = _name(neu);
      p.gast = neu;
    });
  }

  void _dazu() {
    final g = _frei();
    if (g != null) setState(() => _stuehle.add(_Stuhl(g, _name(g))));
  }

  void los() {
    FocusManager.instance.primaryFocus?.unfocus();
    final leute = [for (final p in _stuehle) (p.gast, p.name.text.trim().isEmpty ? _name(p.gast) : p.name.text.trim())], stand = context.read<MetaStore>().alibi;
    stand.merkeTisch(leute, _runden, _arten);
    Klang.instanz.spiele('vorhang', laut: 0.6);
    _schritt(() {
      _offen = false;
      spiel = Alibispiel(
        leute: [for (final (g, n) in leute) Teilnehmer(g, n)],
        runden: _runden,
        arten: _arten,
        vorrat: _vorrat!,
        saat: widget.saat ?? math.Random().nextInt(1 << 30),
        gehabt: stand.gehabt,
      );
    });
  }

  // --- Der Weg hinaus ---

  Future<void> _zurueck() async {
    final s = spiel;
    if (_imBuch) return setState(() => _imBuch = false);
    if (s == null) return context.go(widget.zurueck);
    if (s.phase == Alibiphase.ende) return _schritt(() => spiel = null);
    final l = L.of(context);
    final ja = await frageKarteikarte(context, titel: l.alibi_abbruch, text: l.alibi_abbruch_text, ja: l.alibi_abbruch_ja, nein: l.alibi_abbruch_nein, gefaehrlich: true);
    if (ja && mounted) _schritt(() => spiel = null);
  }

  /// Die Runde ist gewertet: merken, was dran war, und die Skizze ins Buch kleben.
  void _rundeVorbei(Alibispiel s) {
    context.read<MetaStore>().alibi.merkeGehabt(s.gehabt);
    if (s.r.motiv != null) unawaited(Skizzenbuch.klebeEin(_blatt(s)).then((_) => _liesBuch()));
  }

  Skizzenblattstand _blatt(Alibispiel s) {
    final (t, m) = s.r.motiv!;
    return Skizzenblattstand(motiv: s.vorrat.motive[t].motive[m], leute: [for (final p in s.leute) (p.gast, p.name)], falsch: s.r.falsch, striche: [...s.r.striche]);
  }

  void _weiterNachStand(Alibispiel s) {
    _schritt(s.weiter);
    if (s.phase != Alibiphase.ende) return;
    Klang.instanz.spiele('erfolg', laut: 0.8);
    context.read<MetaStore>().alibi.merkeEnde(Nachtkalender.schreibe(Nachtkalender.heute));
  }

  // --- Seiten ---

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => unawaited(_zurueck()),
    child: AkteThema(akte: 'alibi', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final s = spiel;
    if (_vorrat == null) return Scaffold(backgroundColor: MFarben.von(context).grund, body: const SizedBox.expand());
    if (_imBuch) return SkizzenbuchSeite(blaetter: _buch, vorrat: _vorrat!, onZu: () => setState(() => _imBuch = false));
    if (s == null) return _aufstellung(context);
    return switch (s.phase) {
      Alibiphase.ansage => _ansage(context, s),
      Alibiphase.karten => _karte(context, s),
      Alibiphase.fragen => _frage(context, s),
      Alibiphase.zeichnen => _zeichnen(context, s),
      Alibiphase.beraten => _beraten(context, s),
      Alibiphase.stimmen => _stimmen(context, s),
      Alibiphase.auftritt => _auftritt(context, s),
      Alibiphase.raten => _raten(context, s),
      Alibiphase.stand => _stand(context, s),
      Alibiphase.ende => _ende(context, s),
    };
  }

  Widget _seite({Key? key, String? marke, required String titel, String? text, required List<Widget> knoepfe, bool rollt = true, required Widget child}) => Scaffold(
    key: key,
    backgroundColor: MFarben.von(context).grund,
    body: Stack(
      children: [
        MRahmen(marke: marke, titel: titel, untertitel: text, aktionen: knoepfe, scroll: rollt, child: rollt && MRahmen.doppelseite(context) ? _Mittig(child) : child),
        Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 12, child: ZuKnopf(onZu: () => unawaited(_zurueck()))),
      ],
    ),
  );

  String _rundenmarke(L l, Alibispiel s) => '${l.kab_turnier_runde(s.runde + 1, s.runden)} · ${_artname(l, s.r.art)}';
  static String _artname(L l, Rundenart a) => switch (a) { Rundenart.verhoer => l.alibi_verhoer, Rundenart.geschichten => l.alibi_geschichten, Rundenart.skizze => l.alibi_skizze };
  static IconData _artbild(Rundenart a) => switch (a) { Rundenart.verhoer => Icons.record_voice_over_rounded, Rundenart.geschichten => Icons.call_split_rounded, Rundenart.skizze => Icons.draw_rounded };

  /// So viele Minuten dauert eine Runde ungefähr.
  int _minuten() {
    final n = _stuehle.length;
    final je = _arten.fold(0.0, (a, art) => a + (art == Rundenart.skizze ? 3 + n * 0.45 : 3 + n * 0.9)) / math.max(1, _arten.length);
    return (je * _runden).round();
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    final ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15), text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3);
    return _seite(
      titel: l.alibi_titel,
      text: l.alibi_unter,
      knoepfe: [
        if (_buch.isNotEmpty) MKnopf(key: const ValueKey('alibi-buch'), text: l.alibi_buch, art: MKnopfArt.zweit, icon: Icons.menu_book_rounded, onPressed: () => setState(() => _imBuch = true)),
        MKnopf(key: const ValueKey('alibi-los'), text: l.alibi_los, icon: Icons.how_to_reg_rounded, onPressed: _arten.isEmpty ? null : los),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.alibi_wer, style: ueber),
          const SizedBox(height: MMass.s12),
          LayoutBuilder(
            builder: (context, box) {
              final spalten = box.maxWidth > 700 ? 4 : 3, b = (box.maxWidth - (spalten - 1) * 10) / spalten;
              return Wrap(
                spacing: 10,
                runSpacing: 12,
                children: [
                  for (final p in _stuehle) SizedBox(key: ObjectKey(p), width: b, child: _stuhl(context, p, b)),
                  if (_stuehle.length < Alibispiel.hoechstens)
                    SizedBox(
                      width: b,
                      child: Semantics(
                        button: true,
                        label: l.kab_turnier_dazu,
                        excludeSemantics: true,
                        onTap: _dazu,
                        child: MTipp(
                          key: const ValueKey('alibi-dazu'),
                          onTap: _dazu,
                          child: Container(
                            height: b * 0.86 + 54,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(border: Border.all(color: f.linieStark, width: 2), borderRadius: BorderRadius.circular(MMass.r6)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [Icon(Icons.person_add_alt_1_rounded, size: 34, color: f.akzent), const SizedBox(height: 6), Text(l.kab_turnier_dazu, textAlign: TextAlign.center, style: text.copyWith(height: 1.1))],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: MMass.s24),
          Text(l.alibi_was, style: ueber),
          const SizedBox(height: MMass.s8),
          for (final a in Rundenart.values) Padding(padding: const EdgeInsets.only(bottom: 8), child: _artwahl(context, a, text)),
          const SizedBox(height: MMass.s12),
          Text(l.kab_turnier_runden, style: ueber),
          const SizedBox(height: MMass.s8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in _rundenWahl)
                Semantics(
                  selected: n == _runden,
                  child: MKnopf(key: ValueKey('alibi-runden-$n'), text: '$n', art: n == _runden ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => setState(() => _runden = n)),
                ),
            ],
          ),
          const SizedBox(height: MMass.s12),
          Text(l.kab_turnier_dauer(_minuten()), style: text.copyWith(color: f.akzentHell)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _artwahl(BuildContext context, Rundenart a, TextStyle text) {
    final l = L.of(context), f = MFarben.von(context), an = _arten.contains(a), wort = switch (a) { Rundenart.verhoer => l.alibi_verhoer_text, Rundenart.geschichten => l.alibi_geschichten_text, Rundenart.skizze => l.alibi_skizze_text };
    void schalte() => setState(() => _arten = an ? ({..._arten}..remove(a)) : {..._arten, a});
    return Semantics(
      checked: an,
      label: '${_artname(l, a)}. $wort',
      excludeSemantics: true,
      onTap: schalte,
      child: MTipp(
        key: ValueKey('alibi-art-${a.name}'),
        onTap: schalte,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
          decoration: BoxDecoration(color: an ? f.flaecheHoch : f.flaeche.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: an ? f.akzent : f.linieStark, width: an ? 2 : 1.2)),
          child: Row(
            children: [
              Icon(_artbild(a), size: 32, color: an ? f.akzent : f.papier.withValues(alpha: 0.6)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(_artname(l, a), style: text.copyWith(fontWeight: FontWeight.w700, fontSize: text.fontSize! + 2)), Text(wort, style: text)],
                ),
              ),
              const SizedBox(width: 10),
              Icon(an ? Icons.check_circle_rounded : Icons.circle_outlined, size: 26, color: an ? f.akzent : f.linieStark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stuhl(BuildContext context, _Stuhl p, double b) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), i = _stuehle.indexOf(p);
    OutlineInputBorder linie(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(3), borderSide: BorderSide(color: c, width: w));
    return Column(
      children: [
        Stack(
          children: [
            Semantics(
              button: true,
              label: l.kab_turnier_gesicht(p.name.text),
              excludeSemantics: true,
              onTap: () => _tausche(p),
              child: MTipp(onTap: () => _tausche(p), child: Brustbild(_vorrat!.leute[p.gast]!.look, breite: b, hoehe: b * 0.86)),
            ),
            // Die Farbe des Stifts, mit dem jemand gleich zeichnet.
            Positioned(left: 0, right: 0, bottom: 0, child: IgnorePointer(child: Container(height: 5, decoration: BoxDecoration(color: stiftfarben[i], borderRadius: const BorderRadius.vertical(bottom: Radius.circular(MMass.r6)))))),
            if (_stuehle.length > Alibispiel.mindestens)
              Positioned(
                right: 0,
                top: 0,
                child: IconButton(
                  tooltip: l.kab_turnier_weg(p.name.text),
                  style: IconButton.styleFrom(backgroundColor: f.grund.withValues(alpha: 0.75), minimumSize: const Size.square(34), padding: EdgeInsets.zero),
                  icon: Icon(Icons.close_rounded, size: 20, color: f.papier),
                  onPressed: () => setState(() => _stuehle.remove(p)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: p.name,
          maxLength: 12,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          style: s.text.copyWith(fontSize: 18, height: 1.2),
          cursorColor: f.akzent,
          onTap: () => p.name.selection = TextSelection(baseOffset: 0, extentOffset: p.name.text.length),
          decoration: InputDecoration(
            counterText: '',
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
            hintText: l.kab_turnier_name,
            filled: true,
            fillColor: f.flaeche,
            enabledBorder: linie(f.linieStark, 1.5),
            focusedBorder: linie(f.akzent, 2.5),
          ),
        ),
      ],
    );
  }

  Widget _ansage(BuildContext context, Alibispiel s) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 23 : 18.5, height: 1.35);
    final schritte = switch (s.r.art) {
      Rundenart.verhoer => [l.alibi_verhoer_1, l.alibi_verhoer_2, l.alibi_verhoer_3],
      Rundenart.geschichten => [l.alibi_geschichten_1, l.alibi_geschichten_2, l.alibi_geschichten_3],
      Rundenart.skizze => [l.alibi_skizze_1, l.alibi_skizze_2, l.alibi_skizze_3],
    };
    return _seite(
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: _artname(l, s.r.art),
      knoepfe: [MKnopf(key: const ValueKey('alibi-austeilen'), text: l.alibi_austeilen, icon: Icons.style_rounded, gross: true, onPressed: () => _schritt(s.beginne))],
      child: Column(
        children: [
          Padding(padding: EdgeInsets.symmetric(vertical: breit ? 30 : 14), child: Icon(_artbild(s.r.art), size: breit ? 150 : 96, color: f.akzent)),
          for (final (i, t) in schritte.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: f.akzent),
                    child: Text('${i + 1}', style: MRohSchrift.titel.copyWith(fontSize: 22, height: 1, color: f.akzentAuf)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Text(t, style: text)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _karte(BuildContext context, Alibispiel s) {
    final l = L.of(context), wer = s.leute[s.dran], letzte = s.dran + 1 >= s.leute.length;
    final maus = defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS;
    return _seite(
      key: ValueKey('alibi-karte-${s.dran}'),
      marke: _rundenmarke(l, s),
      titel: wer.name,
      text: l.alibi_weg(wer.name),
      rollt: false,
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-gemerkt'),
          text: !_gelesen ? l.alibi_erst_ansehen : (letzte ? l.alibi_gemerkt_letzte : l.alibi_gemerkt(s.leute[s.dran + 1].name)),
          icon: _gelesen ? Icons.arrow_forward_rounded : Icons.touch_app_rounded,
          onPressed: _gelesen ? () => _schritt(s.gemerkt) : null,
        ),
      ],
      child: LayoutBuilder(
        builder: (context, box) {
          final text = MSchrift.von(context).text.copyWith(fontSize: 17, height: 1.25), platz = box.maxHeight - 74;
          final b = math.min(math.min(box.maxWidth * 0.86, 380.0), platz * Geheimkarte.seiten);
          return Column(
            children: [
              Expanded(
                child: Center(
                  child: Geheimkarte(
                    name: wer.name,
                    vorn: Kartentext.fuer(l, s, s.dran),
                    breite: b,
                    onGesehen: () {
                      if (mounted && !_gelesen) setState(() => _gelesen = true);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(height: 62, child: Text(maus ? l.alibi_druecken : l.alibi_finger, textAlign: TextAlign.center, style: text)),
            ],
          );
        },
      ),
    );
  }

  Widget _frage(BuildContext context, Alibispiel s) {
    final (:wen, :karte) = s.jetzt;
    final l = L.of(context), breit = MRahmen.doppelseite(context), alle = wen == null;
    final weiter = MKnopf(key: const ValueKey('alibi-weiter'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: () => _schritt(s.naechsteFrage));
    return _seite(
      key: ValueKey('alibi-frage-${s.runde}-${s.frage}'),
      marke: _rundenmarke(l, s),
      titel: alle ? l.alibi_alle : (karte.art == Kartenart.mach ? l.alibi_mach_an(s.leute[wen].name) : l.alibi_frage_an(s.leute[wen].name)),
      text: alle ? l.alibi_alle_text : (karte.art == Kartenart.mach ? l.alibi_laut_mach : l.alibi_laut),
      knoepfe: [
        if (s.genug && !_zaehlt) MKnopf(key: const ValueKey('alibi-genug'), text: l.alibi_genug, art: MKnopfArt.zweit, icon: Icons.how_to_vote_rounded, onPressed: () => _schritt(s.genugGefragt)),
        if (!_zaehlt) MKnopf(key: const ValueKey('alibi-andere'), text: l.alibi_andere, art: MKnopfArt.zweit, icon: Icons.cached_rounded, onPressed: () => setState(s.andereFrage)),
        if (alle && !_zaehlt)
          MKnopf(key: const ValueKey('alibi-drei'), text: l.alibi_auf_drei, icon: Icons.back_hand_rounded, onPressed: () => setState(() => _zaehlt = true))
        else if (!alle || _gezaehlt)
          weiter
        else
          MKnopf(text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: null),
      ],
      child: Column(
        children: [
          SizedBox(height: breit ? 40 : 8),
          if (_zaehlt)
            Padding(padding: const EdgeInsets.only(bottom: MMass.s20), child: AufDrei(groesse: breit ? 260 : 176, onJetzt: () => setState(() => _gezaehlt = true)))
          else if (alle)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s20),
              child: Wrap(spacing: 10, runSpacing: 6, alignment: WrapAlignment.center, children: [for (final (i, p) in _plaetze.indexed) Kopf(p, stiftfarben[i], groesse: breit ? 104 : (_plaetze.length > 6 ? 62 : 72))]),
            )
          else
            Padding(padding: const EdgeInsets.only(bottom: MMass.s20), child: Kopf(_plaetze[wen], stiftfarben[wen], groesse: breit ? 260 : 168, name: false)),
          _Fragezettel(karte, breit: breit),
        ],
      ),
    );
  }

  Widget _zeichnen(BuildContext context, Alibispiel s) {
    final l = L.of(context), wer = s.zeichnet, p = _strich, naechste = s.zug + 1 >= s.zuege ? null : s.leute[s.r.reihe[(s.zug + 1) % s.leute.length]];
    return _seite(
      key: const ValueKey('alibi-zeichnen'),
      marke: '${_artname(l, s.r.art)} · ${l.alibi_strich_nr(s.zug + 1, s.zuege)}',
      titel: l.alibi_zeichnet(s.leute[wer].name),
      text: l.alibi_ein_strich,
      rollt: false,
      knoepfe: [
        MKnopf(key: const ValueKey('alibi-radieren'), text: l.alibi_radieren, art: MKnopfArt.zweit, icon: Icons.undo_rounded, onPressed: p == null ? null : () => setState(() => _strich = null)),
        MKnopf(
          key: const ValueKey('alibi-strich'),
          text: naechste == null ? l.alibi_bild_fertig : l.alibi_strich_weiter(naechste.name),
          icon: Icons.arrow_forward_rounded,
          onPressed: p == null ? null : () => _schritt(() => s.zeichne(p)),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, box) => Center(
          child: Zeichenblatt(
            breite: math.min(box.maxWidth, (box.maxHeight - 12) / Skizze.hoch),
            striche: [...s.r.striche, if (p != null) (wer: wer, punkte: p)],
            farben: stiftfarben,
            stift: stiftfarben[wer],
            onStrich: p != null ? null : (punkte) => setState(() => _strich = punkte),
          ),
        ),
      ),
    );
  }

  /// Das Bild mit den Namen darunter. Wer einen Namen antippt, sieht nur dessen Striche.
  Widget _bild(BuildContext context, Alibispiel s, double breite, {Widget? uhr}) {
    final f = MFarben.von(context), text = MSchrift.von(context).text;
    final namen = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final (i, t) in s.leute.indexed)
          Semantics(
            button: true,
            selected: _hervor == i,
            label: t.name,
            excludeSemantics: true,
            onTap: () => setState(() => _hervor = _hervor == i ? null : i),
            child: MTipp(
              onTap: () => setState(() => _hervor = _hervor == i ? null : i),
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.fromLTRB(8, 7, 14, 7),
                decoration: BoxDecoration(color: _hervor == i ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(20), border: Border.all(color: _hervor == i ? f.akzent : f.linieStark, width: 1.5)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 24, height: 24, decoration: BoxDecoration(color: stiftfarben[i], shape: BoxShape.circle, border: Border.all(color: const Color(0x99FFFFFF), width: 1.5))),
                    const SizedBox(width: 8),
                    Text(t.name, style: text.copyWith(fontSize: 17, height: 1.2, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
    return Column(
      children: [
        Zeichenblatt(breite: breite, striche: s.r.striche, farben: stiftfarben, hervor: _hervor),
        const SizedBox(height: 14),
        if (uhr == null) namen else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: namen), const SizedBox(width: 12), uhr]),
      ],
    );
  }

  Widget _beraten(BuildContext context, Alibispiel s) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), skizze = s.r.art == Rundenart.skizze;
    if (_zaehlt) {
      return _seite(
        key: const ValueKey('alibi-zeigen'),
        marke: _rundenmarke(l, s),
        titel: l.alibi_beraten,
        text: l.alibi_zeigen_text,
        knoepfe: [
          MKnopf(
            key: const ValueKey('alibi-gezeigt'),
            text: l.alibi_weiter,
            icon: Icons.arrow_forward_rounded,
            onPressed: !_gezaehlt
                ? null
                : () => _schritt(() {
                    _offen = true;
                    s.stimmtAb();
                  }),
          ),
        ],
        child: Tafelrunde(leute: _plaetze, mitte: AufDrei(groesse: breit ? 230 : 124, onJetzt: () => setState(() => _gezaehlt = true))),
      );
    }
    final uhr = Bedenkzeit(sekunden: skizze ? 90 : 120, groesse: skizze ? (breit ? 120 : 92) : (breit ? 210 : 124));
    return _seite(
      key: const ValueKey('alibi-beraten'),
      marke: _rundenmarke(l, s),
      titel: l.alibi_beraten,
      text: skizze ? l.alibi_beraten_skizze : l.alibi_beraten_text,
      knoepfe: [
        MKnopf(key: const ValueKey('alibi-zeigt'), text: l.alibi_zeigen, art: MKnopfArt.zweit, icon: Icons.back_hand_rounded, onPressed: () => setState(() => _zaehlt = true)),
        MKnopf(
          key: const ValueKey('alibi-abstimmen'),
          text: l.alibi_abstimmen,
          icon: Icons.how_to_vote_rounded,
          onPressed: () => _schritt(() {
            _offen = false;
            s.stimmtAb();
          }),
        ),
      ],
      child: skizze
          ? LayoutBuilder(
              builder: (context, box) => box.maxWidth > 620
                  ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: _bild(context, s, box.maxWidth - 150)), const SizedBox(width: 24), uhr])
                  : _bild(context, s, math.min(box.maxWidth, 420), uhr: uhr),
            )
          : Tafelrunde(leute: _plaetze, mitte: uhr),
    );
  }

  Widget _stimmen(BuildContext context, Alibispiel s) {
    final l = L.of(context), wer = s.leute[s.dran], breit = MRahmen.doppelseite(context), w = _wahl, f = MFarben.von(context);
    if (!_offen && !_bereit) {
      return _seite(
        key: ValueKey('alibi-stimme-${s.dran}'),
        marke: _rundenmarke(l, s),
        titel: l.alibi_stimmt_ab(wer.name),
        text: l.alibi_weg(wer.name),
        knoepfe: [MKnopf(key: const ValueKey('alibi-ich'), text: l.alibi_bin_ich(wer.name), icon: Icons.person_rounded, gross: true, onPressed: () => setState(() => _bereit = true))],
        child: Padding(padding: EdgeInsets.only(top: breit ? 40 : 12), child: Center(child: Kopf(_plaetze[s.dran], stiftfarben[s.dran], groesse: breit ? 320 : 220, name: false))),
      );
    }
    return _seite(
      key: ValueKey('alibi-wahl-${s.dran}'),
      marke: _rundenmarke(l, s),
      titel: _offen ? l.alibi_zeigt_auf(wer.name) : wer.name,
      text: _offen ? null : l.alibi_stimme_text,
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-einwerfen'),
          text: _offen ? l.alibi_weiter : l.alibi_einwerfen,
          icon: _offen ? Icons.arrow_forward_rounded : Icons.how_to_vote_rounded,
          onPressed: w == null
              ? null
              : () {
                  Klang.instanz.spiele('zettel', laut: 0.7);
                  _schritt(() => s.stimme(w));
                },
        ),
      ],
      child: LayoutBuilder(
        builder: (context, box) {
          final spalten = box.maxWidth > 620 ? 4 : (s.leute.length > 5 ? 3 : 2), b = (box.maxWidth - (spalten - 1) * 12) / spalten, g = math.min(b * 0.82, 170.0);
          return Column(
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  for (final (i, p) in _plaetze.indexed)
                    if (i != s.dran)
                      Semantics(
                        button: true,
                        selected: w == i,
                        label: p.name,
                        excludeSemantics: true,
                        onTap: () => setState(() => _wahl = i),
                        child: MTipp(
                          key: ValueKey('alibi-verdacht-$i'),
                          onTap: () {
                            Klang.instanz.spiele('tippen', varianten: 3, laut: 0.4);
                            setState(() => _wahl = i);
                          },
                          child: Container(
                            width: b,
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                            decoration: BoxDecoration(color: w == i ? f.flaecheHoch : f.flaeche.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: w == i ? f.akzent : f.linieStark, width: w == i ? 3 : 1.2)),
                            child: Column(children: [Kopf(p, stiftfarben[i], groesse: g), const SizedBox(height: 4)]),
                          ),
                        ),
                      ),
                ],
              ),
              if (s.r.art == Rundenart.skizze) ...[const SizedBox(height: MMass.s24), Zeichenblatt(breite: math.min(box.maxWidth * 0.7, 360), striche: s.r.striche, farben: stiftfarben, hervor: w)],
            ],
          );
        },
      ),
    );
  }

  Widget _auftritt(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name;
    return _seite(
      key: const ValueKey('alibi-auftritt'),
      marke: _rundenmarke(l, s),
      titel: !_gestempelt ? l.alibi_zaehlen : (r.enttarnt ? l.alibi_erwischt(name) : l.alibi_entkommen(name)),
      text: _gestempelt ? s.protokoll : null,
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-nach-auftritt'),
          text: _gestempelt && r.enttarnt ? l.alibi_raet(name) : l.alibi_weiter,
          icon: Icons.arrow_forward_rounded,
          onPressed: !_gestempelt
              ? null
              : () => _schritt(() {
                  s.nachDemAuftritt();
                  if (s.phase == Alibiphase.stand) _rundeVorbei(s);
                }),
        ),
      ],
      child: Auszaehlung(
        leute: _plaetze,
        stimmen: [for (final x in r.stimmen) x!],
        beschuldigt: r.beschuldigt,
        falsch: r.falsch,
        onFertig: () {
          if (mounted && !_gestempelt) setState(() => _gestempelt = true);
        },
      ),
    );
  }

  Widget _raten(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name, g = r.geraten;
    return _seite(
      key: const ValueKey('alibi-raten'),
      marke: _rundenmarke(l, s),
      titel: l.alibi_raet(name),
      text: g != null ? s.schlusssatz : (r.motiv == null ? l.alibi_raet_ort : l.alibi_raet_motiv),
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-geraten'),
          text: l.alibi_weiter,
          icon: Icons.arrow_forward_rounded,
          onPressed: g == null
              ? null
              : () => _schritt(() {
                  s.nachDemRaten();
                  _rundeVorbei(s);
                }),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, box) {
          final spalten = box.maxWidth > 620 ? 4 : 2, b = (box.maxWidth - (spalten - 1) * 10) / spalten;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final i in r.auswahl)
                SizedBox(
                  width: b,
                  child: Kartenschild(
                    key: ValueKey('alibi-tipp-$i'),
                    gross: spalten > 2,
                    ort: r.motiv == null ? s.vorrat.orte[i] : null,
                    text: switch (r.motiv) { null => s.vorrat.orte[i].name, (final t, _) => s.vorrat.motive[t].motive[i] },
                    richtig: g == null ? null : i == r.richtig,
                    gewaehlt: g == i,
                    onTap: g != null
                        ? null
                        : () {
                            Klang.instanz.spiele(i == r.richtig ? 'erfolg' : 'pech', laut: 0.6);
                            setState(() => s.rate(i));
                          },
                  ),
                ),
              if (r.motiv != null) Center(child: Padding(padding: const EdgeInsets.only(top: 12), child: Zeichenblatt(breite: math.min(box.maxWidth, 380), striche: r.striche, farben: stiftfarben))),
            ],
          );
        },
      ),
    );
  }

  Widget _stand(BuildContext context, Alibispiel s) {
    final l = L.of(context), schrift = MSchrift.von(context), breit = MRahmen.doppelseite(context), r = s.r, letzte = s.runde + 1 >= s.runden, f = MFarben.von(context);
    final text = schrift.text.copyWith(fontSize: breit ? 21 : 17, height: 1.25);
    final war = switch (r.motiv) {
      (final t, final m) => l.alibi_motiv_war(s.vorrat.motive[t].motive[m]),
      null when r.anderer != null => l.alibi_ihr_und(s.vorrat.orte[r.ort!].wo, s.leute[r.falsch].name, s.vorrat.orte[r.anderer!].wo),
      null => l.alibi_ihr_wart(s.vorrat.orte[r.ort!].wo),
    };
    return _seite(
      key: const ValueKey('alibi-stand'),
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: l.kab_turnier_stand,
      text: s.schlusssatz,
      knoepfe: [
        MKnopf(key: const ValueKey('alibi-naechste'), text: letzte ? l.kab_turnier_zum_ende : l.kab_turnier_naechste, icon: letzte ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded, onPressed: () => _weiterNachStand(s)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(war, style: text.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700)),
          const SizedBox(height: MMass.s12),
          Punkteschienen(
            leute: [
              for (final (i, t) in s.leute.indexed)
                (
                  look: _vorrat!.leute[t.gast]!.look,
                  name: t.name,
                  punkte: t.punkte,
                  dazu: t.dazu.last,
                  zusatz: i != r.falsch
                      ? null
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                          decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(2)),
                          child: Text(l.alibi_schild, style: MDruckSchrift.text.copyWith(fontSize: 15, height: 1.25, color: MDruck.rot, fontWeight: FontWeight.w700)),
                        ),
                ),
            ],
            hoechstens: math.max(6, s.runden * Alibispiel.fuersEntkommen),
            schrift: text.copyWith(height: 1.2),
          ),
          const SizedBox(height: MMass.s12),
          Text(l.alibi_regel(Alibispiel.fuerTreffer, Alibispiel.fuersEntkommen), style: text.copyWith(fontSize: breit ? 18 : 15.5)),
          if (r.motiv != null)
            Padding(
              padding: const EdgeInsets.only(top: MMass.s20),
              child: Column(
                children: [
                  LayoutBuilder(builder: (context, box) => Zeichenblatt(breite: math.min(box.maxWidth, 380), striche: r.striche, farben: stiftfarben)),
                  const SizedBox(height: MMass.s16),
                  MKnopf(key: const ValueKey('alibi-verschicken'), text: l.alibi_karte_teilen, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(zeigeSkizze(context, _blatt(s)))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _ende(BuildContext context, Alibispiel s) {
    final l = L.of(context), schrift = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rang = s.rangfolge, titel = s.titel;
    final text = schrift.text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.25);
    return _seite(
      key: const ValueKey('alibi-ende'),
      marke: l.alibi_titel,
      titel: l.kab_turnier_sieg(rang.first.name),
      text: l.alibi_ende_text,
      knoepfe: [
        MKnopf(key: const ValueKey('alibi-revanche'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: los),
        Builder(
          builder: (knopf) => MKnopf(
            text: l.alibi_teilen,
            art: MKnopfArt.zweit,
            icon: Icons.ios_share_rounded,
            onPressed: () => unawaited(gibWeiter(knopf, '${l.alibi_teilen_text([for (final t in rang) '${t.name} ${t.punkte}'].join(', '))}\n${spielAdresse('/alibi')}')),
          ),
        ),
        MKnopf(key: const ValueKey('alibi-tisch'), text: l.alibi_neuer_tisch, art: MKnopfArt.leise, onPressed: () => _schritt(() => spiel = null)),
      ],
      child: Column(
        children: [
          LayoutBuilder(builder: (context, box) => Treppchen(rang: [for (final t in rang.take(3)) (_vorrat!.leute[t.gast]!.look, t.name)], breite: math.min(box.maxWidth, 720))),
          const SizedBox(height: MMass.s20),
          for (final (i, t) in rang.indexed)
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
                        Text(t.name, style: text.copyWith(fontWeight: FontWeight.w700)),
                        if (s.vorrat.titel[titel[t]] case final e?) Text('${e.name}: ${e.fuer}', style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l.kab_turnier_punkte(t.punkte), style: text),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Die Frage auf ihrem Zettel, groß genug, dass sie über den Tisch zu lesen ist.
class _Fragezettel extends StatelessWidget {
  const _Fragezettel(this.karte, {required this.breit});
  final Fragekarte karte;
  final bool breit;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
    child: Transform.rotate(
      key: ValueKey(karte.text),
      angle: -0.008,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: MDruck.karteikarte,
          borderRadius: BorderRadius.all(Radius.circular(3)),
          boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(22, breit ? 34 : 22, 22, breit ? 34 : 22),
          child: Row(
            children: [
              Icon(switch (karte.art) { Kartenart.frage => Icons.help_rounded, Kartenart.mach => Icons.sign_language_rounded, Kartenart.drei => Icons.groups_rounded }, size: breit ? 46 : 34, color: MDruck.rot),
              SizedBox(width: breit ? 22 : 14),
              Expanded(child: Text(karte.text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 32 : 23, height: 1.28, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Auf der breiten Doppelseite steht ein kurzer Inhalt in der Mitte der Höhe statt oben am Rand.
class _Mittig extends StatelessWidget {
  const _Mittig(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: math.max(0, MediaQuery.sizeOf(context).height - 110)),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [child]),
  );
}
