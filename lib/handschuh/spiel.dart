import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../bunterabend/nummer.dart';
import '../bunterabend/nummern/butler.dart';
import '../bunterabend/nummern/loesung.dart';
import '../butler/ablaeufe.dart' show Dienstlauf;
import '../butler/buehne.dart';
import '../butler/dienst.dart';
import '../butler/klaenge.dart' show Dienstton;
import '../butler/spielwerk.dart';
import '../butler/vorrat.dart';
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../handgriffe/handgriff_szene.dart';
import '../kabinett/werkstatt.dart';
import '../klang/durchsage.dart' show Sprechbaender;
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'waffe.dart';

/// Einmal zuschlagen: Die Aufgabe hinter einer Waffe, vom ersten Griff bis zum Ergebnis.
class Waffengang extends StatefulWidget {
  const Waffengang({super.key, required this.waffe, required this.saat, required this.butler, required this.werkstatt, required this.marke, required this.onFertig, required this.onRaus});
  final Waffe waffe;
  final int saat;
  final Butlervorrat butler;
  final Werkstatt werkstatt;
  final String marke;
  final ValueChanged<int> onFertig;
  final VoidCallback onRaus;

  /// So lange bleibt das Ergebnis stehen, ehe es weitergeht.
  static const pause = Duration(milliseconds: 1500);

  @override
  State<Waffengang> createState() => WaffengangState();
}

class WaffengangState extends State<Waffengang> {
  late final MetaStore _meta = context.read<MetaStore>();
  final _uhr = Stopwatch();
  int? _antwort;
  bool _glasWeg = false;
  Timer? _weiter;
  Dienst? _dienst;
  Spielwerk? _werk;

  @override
  void initState() {
    super.initState();
    _uhr.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.waffe != Waffe.sanduhr || _dienst != null) return;
    final d = _dienst = Dienst(Dienstplan.ohneEnde(widget.saat)), st = _meta.butler;
    _werk = Spielwerk(Dienstlauf(d, widget.butler, L.of(context), kennt: (id) => st.konnte(id) > 0), gemaechlich: st.gemaechlich);
  }

  @override
  void dispose() {
    _weiter?.cancel();
    super.dispose();
  }

  void gib(int x) {
    if (_antwort != null) return;
    setState(() => _antwort = x);
    _weiter = Timer(Waffengang.pause, () => widget.onFertig(x));
  }

  @override
  Widget build(BuildContext context) => switch (widget.waffe) {
    Waffe.glocke => Butlernummer(
      vorrat: widget.butler,
      saat: widget.saat,
      stufe: Waffe.stufe,
      kennt: (id) => _meta.butler.konnte(id) > 0,
      gemaechlich: _meta.butler.gemaechlich,
      laut: true,
      onRaus: widget.onRaus,
      onFertig: (lauf) {
        _meta.butler.merkeRunde(lauf.ergebnis);
        widget.onFertig(lauf.antwort);
      },
    ),
    Waffe.sanduhr => Sprechbaender(
      namen: const ['butler'],
      child: Dienstton(
        werk: _werk!,
        child: Butlerbuehne(
          werk: _werk!,
          onRaus: widget.onRaus,
          onEnde: () {
            _meta.butler.merkeRunde(_dienst!.ergebnis);
            widget.onFertig(_dienst!.geschafft);
          },
        ),
      ),
    ),
    Waffe.buch => _raetsel(context),
    final w => _nummer(context, w.nummer!),
  };

  Widget _nummer(BuildContext context, Nummernart art) {
    final l = L.of(context), fertig = _antwort != null;
    final (titel, text) = spielfrage(l, art, saat: widget.saat, glasWeg: _glasWeg);
    return Tischseite(
      marke: widget.marke,
      titel: fertig ? widget.waffe.wort(l, _antwort!) : titel,
      text: fertig ? null : text,
      onZu: widget.onRaus,
      knoepfe: const [],
      rollt: false,
      child: spielfeld(art, saat: widget.saat, stufe: Waffe.stufe, look: detektivAussehen(_meta), fertig: fertig, onAntwort: gib, onWeg: () => setState(() => _glasWeg = true)),
    );
  }

  Widget _raetsel(BuildContext context) {
    final a = Waffe.aufgabe(widget.saat), w = widget.werkstatt;
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: HandgriffSzene(
        szene: w.baue(a.art, a.saat, a.stufe),
        leute: (id) => switch (w.leute[id]) { null => null, final p => (name: p.name, rolle: p.text, look: p.look) },
        onZurueck: widget.onRaus,
        onFertig: (e) => widget.onFertig(Waffe.geloest(_uhr.elapsed.inSeconds, e.guete)),
      ),
    );
  }
}
