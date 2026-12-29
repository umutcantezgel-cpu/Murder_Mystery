import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../geraet/wach_bleiben.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'empfang.dart' show Antwortschild;
import 'nachtpult.dart' show Aufloesung;
import 'schluessel.dart';
import 'stand.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Ein Zimmer, das heute Nacht erzählt wurde.
typedef Rundenzimmer = ({int nr, int fragen, bool geloest});

/// Das Pult für die Runde: Wer das Gerät hält, ist Herr Leise, liest vor, antwortet und tippt mit.
class Portierpult extends StatefulWidget {
  const Portierpult({super.key, required this.vorrat, required this.stand, required this.heute, required this.onZu, required this.onErzaehlt, required this.onNaechster, required this.onSchluss, this.saat});
  final Hotelvorrat vorrat;
  final Hotelstand stand;
  final List<Rundenzimmer> heute;
  final VoidCallback onZu, onNaechster, onSchluss;
  final ValueChanged<Rundenzimmer> onErzaehlt;

  /// Nur für Tests und Bilder: welche drei Schlüssel angeboten werden.
  final int? saat;

  @override
  State<Portierpult> createState() => PortierpultState();
}

class PortierpultState extends State<Portierpult> with WachBleiben {
  late final math.Random _z;
  late List<int> auswahl;
  Zimmer? _zimmer;
  final Set<int> _funde = {};
  int _fragen = 0, _winke = 0;
  bool _verdeckt = true;
  Rundenzimmer? _ergebnis;
  Antwort? _zuletzt;

  @override
  void initState() {
    super.initState();
    _z = math.Random(widget.saat);
    _mische();
  }

  /// Drei Schlüssel, zuerst solche, die hier noch niemand kennt.
  void _mische() {
    final s = widget.stand, heute = {for (final h in widget.heute) h.nr}, alle = [for (var i = 1; i <= Hotelstand.letzter; i++) if (s.offen(i) && !heute.contains(i)) i]..shuffle(_z);
    auswahl = [...alle.where((i) => !s.bekannt(i)), ...alle.where(s.bekannt)].take(3).toList();
  }

  void nimm(int nr) {
    Klang.instanz.spiele('eigen_schluessel', varianten: 2);
    setState(() => _zimmer = widget.vorrat.zimmer[nr - 1]);
  }

  void antworte(Antwort a) {
    switch (a) {
      case Antwort.ja:
        Klang.instanz.spiele('tisch_glocke', varianten: 2);
      case Antwort.nein:
        Klang.instanz.spiele('klopfen', varianten: 2);
      case Antwort.egal:
        Klang.instanz.spiele('blatt', varianten: 4);
    }
    Haptics.light();
    setState(() {
      _fragen++;
      _zuletzt = a;
    });
  }

  void hake(int i) {
    Klang.instanz.spiele('stift', laut: 0.6);
    setState(() => _funde.contains(i) ? _funde.remove(i) : _funde.add(i));
  }

  void ende({required bool geloest}) {
    Klang.instanz.spiele(geloest ? 'erfolg' : 'pech', laut: 0.8);
    final e = (nr: _zimmer!.nummer, fragen: _fragen, geloest: geloest);
    widget.onErzaehlt(e);
    setState(() => _ergebnis = e);
  }

  @override
  Widget build(BuildContext context) => switch ((_zimmer, _ergebnis)) {
    (null, _) => _wahl(context),
    (final z?, null) => _pult(context, z),
    (final z?, final e?) => _danach(context, z, e),
  };

  Widget _seite(BuildContext context, {String? marke, required String titel, String? text, Widget? rechts, required List<Widget> kinder, required Widget unten}) {
    final f = MFarben.von(context), s = MSchrift.von(context), rand = MediaQuery.paddingOf(context), breit = MRahmen.doppelseite(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            children: [
              SizedBox(height: rand.top + 8),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 10, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (marke != null) Text(marke, style: s.text.copyWith(fontSize: breit ? 18 : 15, height: 1.15, color: f.akzentHell)),
                          Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 34 : 24, height: 1.12)),
                        ],
                      ),
                    ),
                    ?rechts,
                    const SizedBox(width: 6),
                    ZuKnopf(onZu: widget.onZu),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  children: [
                    if (text != null) Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(text, style: s.text.copyWith(fontSize: breit ? 21 : 18, height: 1.3))),
                    ...kinder,
                  ],
                ),
              ),
              Padding(padding: EdgeInsets.fromLTRB(16, 6, 16, 14 + rand.bottom), child: unten),
            ],
          ),
        ),
      ),
    );
  }

  Widget _wahl(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text;
    return _seite(
      context,
      titel: l.hotel_drei,
      text: l.hotel_drei_text,
      kinder: [
        for (final nr in auswahl)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Semantics(
              button: true,
              label: '${zimmername(l, nr)}: ${widget.vorrat.zimmer[nr - 1].titel}',
              excludeSemantics: true,
              onTap: () => nimm(nr),
              child: MTipp(
                key: ValueKey('hotel-wahl-$nr'),
                onTap: () => nimm(nr),
                child: Container(
                  height: breit ? 124 : 104,
                  padding: const EdgeInsets.fromLTRB(16, 8, 14, 8),
                  decoration: BoxDecoration(color: f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.2)),
                  child: Row(
                    children: [
                      AspectRatio(aspectRatio: 0.72, child: CustomPaint(painter: Schluesselbild(widget.stand.bekannt(nr) ? Schluesselart.silber : Schluesselart.eisen, fahne: nr))),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(zimmername(l, nr), style: text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.2, color: f.akzentHell)),
                            Text(widget.vorrat.zimmer[nr - 1].titel, maxLines: 2, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
      unten: MKnopf(
        key: const ValueKey('hotel-andere'),
        text: l.hotel_andere,
        art: MKnopfArt.zweit,
        icon: Icons.shuffle_rounded,
        onPressed: () {
          Klang.instanz.spiele('schublade', laut: 0.6);
          setState(_mische);
        },
      ),
    );
  }

  Widget _pult(BuildContext context, Zimmer z) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.2), marke = text.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700);
    return _seite(
      context,
      marke: zimmername(l, z.nummer),
      titel: z.titel,
      rechts: Semantics(
        label: _fragen == 1 ? l.hotel_gefragt_1 : l.hotel_gefragt(_fragen),
        excludeSemantics: true,
        child: Container(
          key: const ValueKey('hotel-zaehler'),
          constraints: const BoxConstraints(minWidth: 52),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: _zuletzt == null ? f.flaeche : Antwortschild.farbe(_zuletzt!), borderRadius: BorderRadius.circular(8), border: Border.all(color: f.linieStark)),
          child: Text('$_fragen', textAlign: TextAlign.center, style: MRohSchrift.titel.copyWith(fontSize: 26, height: 1.1)),
        ),
      ),
      kinder: [
        Text(l.hotel_vorlesen, style: marke),
        const SizedBox(height: 4),
        Sprechzettel(text: z.raetsel, gross: true),
        const SizedBox(height: 14),
        _geheim(context, z, text),
        const SizedBox(height: 14),
        Text(l.hotel_abhaken, style: marke),
        const SizedBox(height: 4),
        Gaestebuch(zimmer: z, funde: _funde, alles: true, onTipp: hake),
        const SizedBox(height: 14),
        for (final w in z.winke.take(_winke)) Padding(padding: const EdgeInsets.only(bottom: 8), child: Sprechzettel(text: w)),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            if (_winke < z.winke.length) MKnopf(key: const ValueKey('hotel-wink-vor'), text: l.hotel_wink_vor, art: MKnopfArt.zweit, icon: Icons.lightbulb_outline_rounded, onPressed: () => setState(() => _winke++)),
            MKnopf(key: const ValueKey('hotel-aufgeben'), text: l.hotel_aufgeben, art: MKnopfArt.leise, icon: Icons.flag_rounded, onPressed: () => ende(geloest: false)),
          ],
        ),
      ],
      unten: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (final a in Antwort.values) ...[if (a != Antwort.ja) const SizedBox(width: 8), Expanded(child: _antwort(context, a, breit))],
            ],
          ),
          const SizedBox(height: 8),
          MKnopf(key: const ValueKey('hotel-geloest'), text: l.hotel_geloest_knopf, breit: true, icon: Icons.key_rounded, onPressed: () => ende(geloest: true)),
        ],
      ),
    );
  }

  /// Die Auflösung liegt umgedreht da, bis der Portier sie aufdeckt.
  Widget _geheim(BuildContext context, Zimmer z, TextStyle text) {
    final l = L.of(context), f = MFarben.von(context);
    void dreh() {
      Klang.instanz.spiele('blatt', varianten: 4);
      setState(() => _verdeckt = !_verdeckt);
    }

    return Semantics(
      button: true,
      label: _verdeckt ? l.hotel_aufloesung : z.loesung,
      excludeSemantics: true,
      onTap: dreh,
      child: MTipp(
        key: const ValueKey('hotel-aufloesung'),
        onTap: dreh,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(color: _verdeckt ? f.signal.withValues(alpha: 0.85) : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.2)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_verdeckt ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 24, color: const Color(0xFFFFF3DC)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l.hotel_aufloesung, style: text.copyWith(fontSize: text.fontSize! + 2, fontWeight: FontWeight.w700, color: const Color(0xFFFFF3DC)))),
                ],
              ),
              if (!_verdeckt) Padding(padding: const EdgeInsets.only(top: 8), child: Text(z.loesung, style: text.copyWith(fontSize: text.fontSize! + 1.5, height: 1.32))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _antwort(BuildContext context, Antwort a, bool breit) {
    final wort = Antwortschild.wort(L.of(context), a);
    return Semantics(
      button: true,
      label: wort,
      excludeSemantics: true,
      onTap: () => antworte(a),
      child: MTipp(
        key: ValueKey('hotel-antwort-${a.name}'),
        onTap: () => antworte(a),
        child: Container(
          height: breit ? 92 : 76,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: Antwortschild.farbe(a), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFFF6E0), width: 2.5)),
          child: FittedBox(child: Text(wort.toUpperCase(), style: MRohSchrift.titel.copyWith(fontSize: breit ? 42 : 32, height: 1.1, color: const Color(0xFFFFF6E0)))),
        ),
      ),
    );
  }

  Widget _danach(BuildContext context, Zimmer z, Rundenzimmer e) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 18, height: 1.3);
    return _seite(
      context,
      marke: '${zimmername(l, z.nummer)}: ${z.titel}',
      titel: e.geloest ? l.hotel_runde_geschafft(e.fragen) : l.hotel_runde_verraten(e.fragen),
      text: !e.geloest ? l.hotel_urteil_4 : (e.fragen <= 12 ? l.hotel_urteil_1 : (e.fragen <= 25 ? l.hotel_urteil_2 : l.hotel_urteil_3)),
      kinder: [
        Text(l.hotel_vorlesen_loesung, style: text.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Aufloesung(zimmer: z, sterne: 0),
        const SizedBox(height: 18),
        if (widget.heute.length > 1) Nachtliste(vorrat: widget.vorrat, heute: widget.heute),
      ],
      unten: Wrap(
        spacing: 10,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          MKnopf(key: const ValueKey('hotel-naechster-portier'), text: l.hotel_naechster_portier, icon: Icons.key_rounded, onPressed: widget.onNaechster),
          MKnopf(key: const ValueKey('hotel-runde-schluss'), text: l.hotel_tee_ende, art: MKnopfArt.zweit, icon: Icons.nightlight_round, onPressed: widget.onSchluss),
        ],
      ),
    );
  }
}

/// Alle Zimmer von heute Nacht mit der Zahl der Fragen.
class Nachtliste extends StatelessWidget {
  const Nachtliste({super.key, required this.vorrat, required this.heute});
  final Hotelvorrat vorrat;
  final List<Rundenzimmer> heute;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.25);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.hotel_heute, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15)),
        const SizedBox(height: 6),
        for (final h in heute)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: f.linie))),
            child: Row(
              children: [
                Icon(h.geloest ? Icons.key_rounded : Icons.key_off_rounded, size: 24, color: h.geloest ? f.akzent : f.papier.withValues(alpha: 0.5)),
                const SizedBox(width: 12),
                Expanded(child: Text(vorrat.zimmer[h.nr - 1].titel, style: text)),
                const SizedBox(width: 8),
                Text(h.fragen == 1 ? l.hotel_gefragt_1 : l.hotel_gefragt(h.fragen), style: text.copyWith(color: f.akzentHell)),
              ],
            ),
          ),
      ],
    );
  }
}
