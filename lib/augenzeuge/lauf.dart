import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import '../alibi/teile.dart' show Tischseite;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'baukasten.dart';
import 'fahrt.dart';
import 'gesicht.dart';
import 'vorrat.dart';
import 'zugbild.dart';

String zugname(L l, Zugart z) => switch (z) { Zugart.bummel => l.zeuge_bummel, Zugart.eil => l.zeuge_eil, Zugart.nacht => l.zeuge_nacht };

/// Der Bahnübergang so groß, wie Platz ist, aber nie breiter als ein Breitbild.
class Zugszene extends StatelessWidget {
  const Zugszene({super.key, required this.zug, required this.fenster, required this.faehrt, required this.onVorbei});
  final Zugart zug;
  final List<Gesicht> fenster;
  final bool faehrt;
  final VoidCallback onVorbei;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final hoehe = math.min(box.maxHeight, box.maxWidth * 1.3);
      return Center(
        child: Bahnuebergang(zug: zug, fenster: fenster, faehrt: faehrt, onVorbei: onVorbei, breite: math.min(box.maxWidth, hoehe * 1.7), hoehe: hoehe),
      );
    },
  );
}

/// Eine Reihe Leute, jemand davon ist gemeint.
class Gegenueberstellung extends StatelessWidget {
  const Gegenueberstellung({super.key, required this.leute, required this.vorrat, required this.falsch, this.richtig, required this.onWahl});
  final List<Gesicht> leute;
  final Zeugenvorrat vorrat;

  /// Worauf schon vergeblich getippt wurde.
  final Set<int> falsch;

  /// Wer es war, sobald man es wissen darf.
  final int? richtig;
  final ValueChanged<int>? onWahl;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final f = MFarben.von(context), l = L.of(context);
      final spalten = leute.length == 4 ? 2 : 3, b = math.min((box.maxWidth - (spalten - 1) * 12) / spalten, math.max(108.0, (MediaQuery.sizeOf(context).height - 300) / (leute.length / spalten).ceil()));
      return Center(
        child: SizedBox(
          width: b * spalten + (spalten - 1) * 12 + 1,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 14,
            children: [
              for (final (i, g) in leute.indexed)
                Semantics(
                  button: true,
                  label: '${vorrat.beschreibe(g)}${falsch.contains(i) ? '. ${l.zeuge_falsch}' : (richtig == i ? '. ${l.zeuge_stimmt}' : '')}',
                  excludeSemantics: true,
                  onTap: onWahl == null || falsch.contains(i) ? null : () => onWahl!(i),
                  child: MTipp(
                    key: ValueKey('zeuge-person-$i'),
                    onTap: onWahl == null || falsch.contains(i) ? null : () => onWahl!(i),
                    child: Stack(
                      children: [
                        // Wer es nicht war, tritt zurück ins Dunkel.
                        ColorFiltered(
                          colorFilter: falsch.contains(i) || (richtig != null && richtig != i) ? const ColorFilter.mode(Color(0xFF5E5650), BlendMode.modulate) : const ColorFilter.mode(Color(0xFFFFFFFF), BlendMode.modulate),
                          child: Abzug(g, breite: b, dreh: const [-0.02, 0.012, 0.022, 0.015, -0.014, 0.018][i % 6], akzent: richtig == i ? f.erfolg : null),
                        ),
                        if (falsch.contains(i) || richtig == i)
                          Positioned(
                            right: b * 0.07,
                            top: b * 0.07,
                            child: DecoratedBox(
                              decoration: const BoxDecoration(color: Color(0xFF140806), shape: BoxShape.circle),
                              child: Icon(richtig == i ? Icons.check_circle_rounded : Icons.cancel_rounded, size: b * 0.24, color: richtig == i ? f.erfolg : f.signal),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

enum _Stelle { schranke, zug, frage, antwort }

/// Fünf Vorbeifahrten allein, eine nach der anderen, danach der Schluss.
class Lauf extends StatefulWidget {
  const Lauf({super.key, required this.fahrt, required this.vorrat, required this.name, required this.onFertig, required this.onZu, required this.schlussknoepfe});
  final Fahrt fahrt;
  final Zeugenvorrat vorrat;

  /// Welcher Zug es ist, steht über jeder Seite.
  final String name;
  final VoidCallback onFertig, onZu;
  final List<Widget> Function(BuildContext context) schlussknoepfe;

  @override
  State<Lauf> createState() => LaufState();
}

class LaufState extends State<Lauf> {
  int _nr = 0;
  _Stelle _stelle = _Stelle.schranke;
  Gesicht? _bild;

  /// Das echte Bild ist entwickelt.
  bool _gezeigt = false;
  final Set<int> _falsch = {};

  /// Was in jeder Vorbeifahrt gebaut oder angetippt wurde; bleibt fürs Album am Schluss stehen.
  final List<Gesicht> album = [];

  Fahrt get _f => widget.fahrt;
  Vorbeifahrt get frage => _f.fahrten[_nr];
  late final List<int> _gruende = [for (var i = 0; i < widget.vorrat.gesucht.length; i++) i]..shuffle(RngRandom(Rng(_f.saat)));

  void _geh(_Stelle wohin) => setState(() => _stelle = wohin);

  void _werte(int punkte, Gesicht was) {
    _f.punkte.add(punkte);
    album.add(was);
    _gezeigt = false;
    if (frage.art != Frageart.bauen) _urteile();
    _geh(_Stelle.antwort);
  }

  void _urteile() {
    final punkte = _f.punkte.last, gut = punkte * 4 >= frage.hoechstens * 3;
    if (gut || punkte < 3) Klang.instanz.spiele(gut ? 'erfolg' : 'pech', laut: 0.7);
    if (gut) Haptics.medium();
  }

  void _tippe(int i) {
    final v = frage;
    if (i == v.richtig) return _werte(_falsch.isEmpty ? 4 : 2, v.auswahl[i]);
    _falsch.add(i);
    if (_falsch.length > 1) return _werte(0, v.auswahl[i]);
    Klang.instanz.spiele('pech', laut: 0.5);
    setState(() {});
  }

  void _weiter() {
    if (_f.fertig) {
      widget.onFertig();
      Klang.instanz.spiele('szene_anfahrt', laut: 0.6);
    }
    setState(() {
      _nr++;
      _bild = null;
      _falsch.clear();
      _stelle = _Stelle.schranke;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_nr >= Fahrt.jeFahrt) return _ende(context);
    return switch (_stelle) {
      _Stelle.schranke || _Stelle.zug => _zug(context),
      _Stelle.frage => frage.art == Frageart.bauen ? _bauen(context) : _reihe(context),
      _Stelle.antwort => frage.art == Frageart.bauen ? _vergleich(context) : _reihe(context),
    };
  }

  String _marke(L l) => '${widget.name} · ${l.zeuge_fahrt_nr(_nr + 1, Fahrt.jeFahrt)}';

  Widget _zug(BuildContext context) {
    final l = L.of(context), wartet = _stelle == _Stelle.schranke;
    return Tischseite(
      key: ValueKey('zeuge-zug-$_nr'),
      marke: _marke(l),
      titel: wartet ? l.zeuge_warte : l.zeuge_schau,
      text: l.zeuge_warte_text(frage.fenster.length),
      rollt: false,
      buehne: true,
      onZu: widget.onZu,
      knoepfe: [MKnopf(key: const ValueKey('zeuge-ab'), text: wartet ? l.zeuge_los : l.zeuge_kommt, icon: Icons.train_rounded, gross: true, onPressed: wartet ? () => _geh(_Stelle.zug) : null)],
      child: Zugszene(zug: _f.zug, fenster: frage.fenster, faehrt: !wartet, onVorbei: () => _geh(_Stelle.frage)),
    );
  }

  Widget _bauen(BuildContext context) {
    final l = L.of(context), ziel = frage.ziel, bild = _bild ??= Gesicht.anfang(ziel);
    return Tischseite(
      key: ValueKey('zeuge-bau-$_nr'),
      marke: _marke(l),
      titel: l.zeuge_bau,
      text: frage.fenster.length == 1 ? l.zeuge_bau_text : l.zeuge_bau_fenster('${frage.gefragt}'),
      onZu: widget.onZu,
      knoepfe: [MKnopf(key: const ValueKey('zeuge-fertig'), text: l.zeuge_so, icon: Icons.check_rounded, onPressed: () => _werte(bild.treffer(ziel), bild))],
      child: Baukasten(gesicht: bild, vorrat: widget.vorrat, onGesicht: (g) => setState(() => _bild = g)),
    );
  }

  Widget _weiterKnopf(L l) => MKnopf(key: const ValueKey('zeuge-weiter'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: _weiter);

  Widget _vergleich(BuildContext context) {
    final l = L.of(context), n = _f.punkte.last, urteile = widget.vorrat.urteil(n);
    return Tischseite(
      key: ValueKey('zeuge-vergleich-$_nr'),
      marke: _marke(l),
      titel: _gezeigt ? l.zeuge_treffer(n, Gesicht.hoechstens) : l.zeuge_entwickelt,
      onZu: widget.onZu,
      knoepfe: [_weiterKnopf(l)],
      child: Vergleich(
        onGezeigt: () {
          setState(() => _gezeigt = true);
          _urteile();
        },
        ziel: frage.ziel, gebaut: album.last, vorrat: widget.vorrat, grund: widget.vorrat.gesucht[_gruende[_nr]], urteil: urteile[(_f.saat + _nr) % urteile.length]),
    );
  }

  Widget _reihe(BuildContext context) {
    final l = L.of(context), v = frage, fremd = v.art == Frageart.fremd, fertig = _stelle == _Stelle.antwort, daneben = fertig && _f.punkte.last == 0;
    // Bei „Wer saß nicht im Zug?“ sieht die fremde Person jemandem aus dem Zug zum Verwechseln ähnlich.
    final unterschied = fremd ? widget.vorrat.unterschied(v.auswahl[v.richtig], v.ziel) : widget.vorrat.unterschied(album.lastOrNull ?? v.ziel, v.ziel);
    return Tischseite(
      key: ValueKey('zeuge-reihe-$_nr'),
      marke: _marke(l),
      titel: fertig ? (daneben ? l.zeuge_verwechselt : l.zeuge_erkannt) : (fremd ? l.zeuge_fremd : l.zeuge_erkennen),
      text: !fertig
          ? (_falsch.isEmpty ? (fremd ? l.zeuge_fremd_text : l.zeuge_erkennen_text) : l.zeuge_noch_einer)
          : '${l.zeuge_punkte(_f.punkte.last, v.hoechstens)}${unterschied.isEmpty ? '' : '. ${l.zeuge_unterschied(unterschied)}'}',
      onZu: widget.onZu,
      knoepfe: [if (fertig) _weiterKnopf(l)],
      child: Gegenueberstellung(leute: v.auswahl, vorrat: widget.vorrat, falsch: _falsch, richtig: fertig ? v.richtig : null, onWahl: fertig ? null : _tippe),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), n = _f.summe, sterne = _f.sterne;
    return Tischseite(
      key: const ValueKey('zeuge-ende'),
      marke: widget.name,
      titel: l.zeuge_ende,
      text: switch (sterne) { 0 => l.zeuge_ende_0, 1 => l.zeuge_ende_1, 2 => l.zeuge_ende_2, _ => l.zeuge_ende_3 },
      onZu: widget.onZu,
      knoepfe: widget.schlussknoepfe(context),
      child: Column(
        children: [
          Sterne(sterne, groesse: breit ? 84 : 62),
          const SizedBox(height: 4),
          Text(l.zeuge_punkte(n, Fahrt.hoechstens), style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 26, color: f.akzentHell)),
          const SizedBox(height: MMass.s24),
          Album([for (final (i, v) in _f.fahrten.indexed) (ziel: v.art == Frageart.fremd ? v.auswahl[v.richtig] : v.ziel, gebaut: v.art == Frageart.bauen ? album[i] : null, punkte: _f.punkte[i], von: v.hoechstens)]),
        ],
      ),
    );
  }
}

typedef Albumseite = ({Gesicht ziel, Gesicht? gebaut, int punkte, int von});

/// Alle Gesichter des Abends auf einen Blick, das echte über dem gebauten.
class Album extends StatelessWidget {
  const Album(this.seiten, {super.key});
  final List<Albumseite> seiten;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final spalten = box.maxWidth > 620 ? math.min(seiten.length, 5) : (seiten.length < 5 ? 2 : 3), b = math.min((box.maxWidth - (spalten - 1) * 14) / spalten, 190.0), l = L.of(context);
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 14,
        runSpacing: 18,
        children: [
          for (final (i, s) in seiten.indexed)
            Semantics(
              label: l.zeuge_punkte(s.punkte, s.von),
              excludeSemantics: true,
              child: SizedBox(
                width: b,
                child: Stack(
                  children: [
                    Abzug(s.ziel, breite: b * (s.gebaut == null ? 1 : 0.78), zeile: s.gebaut == null ? '${s.punkte} / ${s.von}' : null, dreh: i.isEven ? -0.02 : 0.02),
                    if (s.gebaut case final g?) Padding(padding: EdgeInsets.only(left: b * 0.36, top: b * 0.5), child: Abzug(g, breite: b * 0.64, zeile: '${s.punkte} / ${s.von}', dreh: i.isEven ? 0.03 : -0.015)),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
