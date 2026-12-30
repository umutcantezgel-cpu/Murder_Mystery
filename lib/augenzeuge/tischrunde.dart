import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Bedenkzeit;
import '../alibi/teile.dart' show Tischseite;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stammrunde/melden.dart' show Pokalzeile;
import '../stil/stil.dart';
import 'baukasten.dart';
import 'fahrt.dart';
import 'gesicht.dart';
import 'lauf.dart';
import 'vorrat.dart';

const zeugenRunden = [3, 5, 8], zeugenZeiten = [60, 90, 120];

/// Vorgaben, die noch nicht dran waren. Sind alle durch, geht es von vorn los.
class Vorgabenstapel {
  Vorgabenstapel(int anzahl, Iterable<int> gehabt, math.Random w) {
    final alle = [for (var i = 0; i < anzahl; i++) i], alt = gehabt.toSet();
    final frisch = [for (final i in alle) if (!alt.contains(i)) i]..shuffle(w);
    _rest = [...frisch, ...alle.where(alt.contains).toList()..shuffle(w)];
    _gehabt = frisch.length < 3 ? [] : [...alt];
  }

  late final List<int> _rest;
  late final List<int> _gehabt;

  /// Was ab jetzt als gespielt gilt.
  List<int> get gehabt => _gehabt;

  int zieh() {
    final i = _rest.removeAt(0);
    _rest.add(i);
    _gehabt.add(i);
    return i;
  }
}

/// Drei kurze Sätze mit Nummern: So geht es.
class Schritte extends StatelessWidget {
  const Schritte(this.saetze, {super.key});
  final List<String> saetze;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.3);
    return Column(
      children: [
        for (final (i, s) in saetze.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: f.akzent, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: text.copyWith(fontSize: 19, height: 1, fontWeight: FontWeight.w700, color: f.akzentAuf)),
                ),
                const SizedBox(width: 14),
                Expanded(child: Padding(padding: const EdgeInsets.only(top: 4), child: Text(s, style: text))),
              ],
            ),
          ),
      ],
    );
  }
}

enum _Stelle { fenster, zug, regel, bauen, vergleich }

/// Alle an einem Gerät: Eine Person sieht den Zug allein und beschreibt, die anderen bauen.
class Tischrunde extends StatefulWidget {
  const Tischrunde({super.key, required this.vorrat, required this.runden, required this.sekunden, required this.gehabt, required this.onGehabt, required this.onFertig, required this.onZu, required this.onNochmal, this.saat});
  final Zeugenvorrat vorrat;
  final int runden, sekunden;
  final List<int> gehabt;
  final ValueChanged<List<int>> onGehabt;
  final VoidCallback onZu, onNochmal;

  /// Am Ende, mit den Sternen für alle zusammen.
  final ValueChanged<int> onFertig;

  /// Nur für Tests und Bilder.
  final int? saat;

  @override
  State<Tischrunde> createState() => TischrundeState();
}

class TischrundeState extends State<Tischrunde> {
  late final math.Random _w = math.Random(widget.saat);
  late final Vorgabenstapel _stapel = Vorgabenstapel(widget.vorrat.vorgaben.length, widget.gehabt, _w);
  late final List<int> _gruende = [for (var i = 0; i < widget.vorrat.gesucht.length; i++) i]..shuffle(_w);
  final List<Albumseite> album = [];
  _Stelle _stelle = _Stelle.fenster;
  late Gesicht ziel;
  late Gesicht _bild;
  late int _vorgabe;
  bool _gezeigt = false;

  int get _nr => album.length;
  int get summe => album.fold(0, (n, s) => n + s.punkte);
  int get _hoechstens => widget.runden * Gesicht.hoechstens;
  int get _sterne => tischsterne(summe, _hoechstens);

  @override
  void initState() {
    super.initState();
    _neu();
  }

  void _neu() {
    ziel = Gesicht.zufall(_w);
    _bild = Gesicht.anfang(ziel);
    _vorgabe = _stapel.zieh();
    _stelle = _Stelle.fenster;
  }

  void _geh(_Stelle wohin) => setState(() => _stelle = wohin);

  void _fertig() {
    if (_stelle != _Stelle.bauen) return;
    _gezeigt = false;
    widget.onGehabt(_stapel.gehabt);
    _geh(_Stelle.vergleich);
  }

  void _weiter() {
    setState(() {
      album.add((ziel: ziel, gebaut: _bild, punkte: _bild.treffer(ziel), von: Gesicht.hoechstens));
      if (_nr < widget.runden) _neu();
    });
    if (_nr >= widget.runden) widget.onFertig(_sterne);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, breit = MRahmen.doppelseite(context);
    if (_nr >= widget.runden) return _ende(context);
    final marke = l.kab_turnier_runde(_nr + 1, widget.runden);
    return switch (_stelle) {
      _Stelle.fenster => Tischseite(
        key: ValueKey('zeuge-fenster-$_nr'),
        marke: marke,
        titel: l.zeuge_t_fenster,
        text: '${l.zeuge_t_fenster_text} ${l.zeuge_reihum}',
        rollt: false,
        buehne: true,
        onZu: widget.onZu,
        knoepfe: [MKnopf(key: const ValueKey('zeuge-allein'), text: l.zeuge_t_allein, icon: Icons.visibility_off_rounded, gross: true, onPressed: () => _geh(_Stelle.zug))],
        child: Zugszene(zug: Zugart.bummel, fenster: const [], faehrt: false, onVorbei: () {}),
      ),
      _Stelle.zug => Tischseite(
        key: ValueKey('zeuge-zug-$_nr'),
        marke: marke,
        titel: l.zeuge_schau,
        text: l.zeuge_warte_text(1),
        rollt: false,
        buehne: true,
        onZu: widget.onZu,
        knoepfe: const [],
        child: Zugszene(zug: Zugart.bummel, fenster: [ziel], faehrt: true, onVorbei: () => _geh(_Stelle.regel)),
      ),
      _Stelle.regel => Tischseite(
        key: ValueKey('zeuge-regel-$_nr'),
        marke: marke,
        titel: l.zeuge_t_regel,
        text: l.zeuge_t_regel_text,
        onZu: widget.onZu,
        knoepfe: [
          MKnopf(key: const ValueKey('zeuge-andere'), text: l.zeuge_t_andere, art: MKnopfArt.zweit, icon: Icons.cached_rounded, onPressed: () => setState(() => _vorgabe = _stapel.zieh())),
          MKnopf(key: const ValueKey('zeuge-weitergegeben'), text: l.zeuge_t_weiter, icon: Icons.timer_rounded, onPressed: () => _geh(_Stelle.bauen)),
        ],
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: breit ? 60 : 28, horizontal: 4),
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: Durchsage(zeilen: [('schaffner', v.vorgaben[_vorgabe])], child: Vorgabezettel(v.vorgaben[_vorgabe], gross: true)))),
        ),
      ),
      _Stelle.bauen => Tischseite(
        key: ValueKey('zeuge-bauen-$_nr'),
        marke: marke,
        titel: l.zeuge_t_bau,
        onZu: widget.onZu,
        knoepfe: [MKnopf(key: const ValueKey('zeuge-fertig'), text: l.zeuge_t_fertig, icon: Icons.check_rounded, onPressed: _fertig)],
        child: Baukasten(
          gesicht: _bild,
          vorrat: v,
          onGesicht: (g) => setState(() => _bild = g),
          kopf: Row(
            children: [
              Expanded(child: Vorgabezettel(v.vorgaben[_vorgabe])),
              const SizedBox(width: 12),
              Bedenkzeit(key: ValueKey('zeuge-uhr-$_nr'), sekunden: widget.sekunden, groesse: breit ? 110 : 84, onUm: _fertig),
            ],
          ),
        ),
      ),
      _Stelle.vergleich => Tischseite(
        key: ValueKey('zeuge-vergleich-$_nr'),
        marke: marke,
        titel: _gezeigt ? l.zeuge_treffer(_bild.treffer(ziel), Gesicht.hoechstens) : l.zeuge_entwickelt,
        onZu: widget.onZu,
        knoepfe: [MKnopf(key: const ValueKey('zeuge-weiter'), text: _nr + 1 < widget.runden ? l.zeuge_t_naechste : l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: _weiter)],
        child: Vergleich(
          onGezeigt: () {
            setState(() => _gezeigt = true);
            if (_bild.treffer(ziel) >= 6) Klang.instanz.spiele('erfolg', laut: 0.7);
          },
          ziel: ziel, gebaut: _bild, vorrat: v, meins: l.zeuge_t_euer, grund: v.gesucht[_gruende[_nr]], urteil: switch (v.urteil(_bild.treffer(ziel))) { final u => u[_gruende[_nr] % u.length] }),
      ),
    };
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), sterne = _sterne;
    return Tischseite(
      key: const ValueKey('zeuge-ende'),
      marke: l.zeuge_titel,
      titel: l.zeuge_t_ende,
      text: switch (sterne) { 0 => l.zeuge_t_ende_0, 1 => l.zeuge_t_ende_1, 2 => l.zeuge_t_ende_2, _ => l.zeuge_t_ende_3 },
      onZu: widget.onZu,
      knoepfe: [
        MKnopf(key: const ValueKey('zeuge-nochmal'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: widget.onNochmal),
        MKnopf(text: l.zeuge_fahrplan, art: MKnopfArt.zweit, icon: Icons.departure_board_rounded, onPressed: widget.onZu),
      ],
      child: Column(
        children: [
          Sterne(sterne, groesse: breit ? 84 : 62),
          const SizedBox(height: 4),
          Text(l.zeuge_punkte(summe, _hoechstens), style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 26, color: f.akzentHell)),
          const SizedBox(height: MMass.s24),
          Album(album),
          const Pokalzeile(spiel: 'augenzeuge'),
        ],
      ),
    );
  }
}

/// Zusammen ist es schwerer als allein: Ein Stern für jedes dritte Teil, drei für vier von fünf.
int tischsterne(int punkte, int hoechstens) => [0.38, 0.6, 0.8].where((ab) => punkte >= hoechstens * ab).length;
