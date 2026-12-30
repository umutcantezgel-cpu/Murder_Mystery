import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart' show Routes;
import '../app/wartebild.dart';
import '../ermittlung/laden.dart';
import '../geschichte/geschichte.dart';
import '../geschichte/kartei.dart' show Kartei, Kastenreiter;
import '../klang/geschichte.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'randseite.dart';
import 'vorrat.dart';

/// Alles, was am Rand der alten Dienstbücher steht und man schon gefunden hat (Route `/geschichte/randnotizen`).
class RandnotizenSeite extends StatefulWidget {
  const RandnotizenSeite({super.key, this.reihe});
  final String? reihe;

  @override
  State<RandnotizenSeite> createState() => _RandnotizenSeiteState();
}

class _RandnotizenSeiteState extends State<RandnotizenSeite> with Inhaltholer<RandnotizenSeite> {
  late final _meta = context.read<MetaStore>();
  Haendevorrat? _vorrat;
  late Ermittlungen _alle;
  late Map<String, String> _namen;
  String? _reihe;

  void _raus() => context.go(Routes.geschichte);

  @override
  void initState() {
    super.initState();
    hole(() async {
      final (v, e, g) = await (Haendevorrat.laden(), Ermittlungen.verzeichnis(), Geschichte.laden()).wait;
      if (!mounted) return;
      setState(() {
        _alle = e;
        _namen = {for (final t in g.teile) ?t.akte: t.titel};
        _vorrat = v;
        final reihen = _reihen;
        _reihe = reihen.contains(widget.reihe) ? widget.reihe : reihen.lastOrNull;
      });
    });
  }

  /// Fälle, in denen schon etwas gefunden ist.
  List<String> get _reihen => [...{for (final k in _vorrat!.stellen.keys) if (_meta.haende.gefunden(k)) Kartei.reiheVon(k)}];

  @override
  Widget build(BuildContext context) {
    final v = _vorrat;
    if (v == null) return wartebild(_raus);
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), h = _meta.haende, reihen = _reihen, reihe = _reihe, gestanden = _meta.geloesteKapitel.contains(Handstelle.gestaendnis);
    final hier = [for (final st in v.stellen.values) if (Kartei.reiheVon(st.kapitel) == reihe) st];
    return KapitelMusik(
      akte: null,
      szene: Kapitelszene.titel,
      child: Scaffold(
        backgroundColor: f.grund,
        body: MKulisse(
          akte: reihe == 'geschichte' ? '' : reihe ?? '',
          offen: 0.42,
          child: MRahmen(
            weit: true,
            marke: l.haende_zahl(h.zahl, v.stellen.length),
            titel: l.haende_sammlung,
            untertitel: h.zahl == 0 ? l.haende_leer : l.haende_sammlung_text,
            aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: _raus)],
            linkeSpalte: reihen.length < 2
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s20),
                    child: Wrap(
                      spacing: MMass.s8,
                      runSpacing: MMass.s8,
                      children: [for (final r in reihen) Kastenreiter(key: ValueKey('reihe-$r'), text: _namen[r] ?? l.kartei_detektei, an: r == reihe, onTap: () => setState(() => _reihe = r))],
                    ),
                  ),
            child: LayoutBuilder(
              key: ValueKey(reihe),
              builder: (context, box) {
                final spalten = (box.maxWidth / 380).floor().clamp(1, 3);
                const luft = 24.0;
                final breite = math.min(560.0, (box.maxWidth - (spalten - 1) * luft) / spalten - 0.01);
                Widget blatt(Handstelle st) => SizedBox(
                  width: breite,
                  child: h.gefunden(st.kapitel)
                      ? AlsBild(rand: 8, child: Randblatt(stelle: st, titel: _alle.titel(st.kapitel), antwort: h.antwort(st.kapitel), gestanden: gestanden))
                      : DecoratedBox(
                          decoration: BoxDecoration(border: Border.all(color: f.linieStark, width: 1.4), color: f.flaeche.withValues(alpha: 0.55)),
                          child: Padding(
                            padding: const EdgeInsets.all(MMass.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [Text(_alle.titel(st.kapitel), style: s.ueberschrift.copyWith(fontSize: 19)), Text(l.haende_fehlt, style: s.leise.copyWith(fontSize: 16))],
                            ),
                          ),
                        ),
                );
                // Blätter sind verschieden lang: Jedes kommt in die Spalte, die gerade am kürzesten ist.
                final reihenfolge = [for (var i = 0; i < spalten; i++) <Handstelle>[]], hoehe = List<int>.filled(spalten, 0);
                for (final st in hier) {
                  final i = hoehe.indexOf(hoehe.reduce(math.min));
                  reihenfolge[i].add(st);
                  final rand = st.rand(gestanden: gestanden);
                  hoehe[i] += h.gefunden(st.kapitel) ? 160 + rand.fold<int>(0, (n, z) => n + 34 + z.text.length ~/ 30 * 26) + (h.antwort(st.kapitel) == null ? 0 : 130) : 90;
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, spalte) in reihenfolge.indexed) ...[
                      if (i > 0) const SizedBox(width: luft),
                      Column(children: [for (final st in spalte) Padding(padding: const EdgeInsets.only(bottom: luft), child: blatt(st))]),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
