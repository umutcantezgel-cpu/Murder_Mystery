import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/stil.dart';
import '../bildschirme/einstimmung.dart';
import '../erzaehler_ausgabe.dart';
import '../karten_teile.dart';
import '../klasse_wirkung.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import 'begruessen.dart';
import 'haus_seite.dart';
import 'seite.dart';

/// Die Vorstellung allein, zu Fuß ([BegruessKarte]): Man sucht sich aus, wem man zuerst Hallo sagt, und hört, wer das
/// ist. Haben sich alle vorgestellt, geht der Abend weiter. Wer lieber liest, bekommt alle nacheinander
/// ([onNacheinander]).
class Begruessung extends StatefulWidget {
  const Begruessung({super.key, required this.sitzung, required this.onNacheinander});

  final PartySitzung sitzung;
  final VoidCallback onNacheinander;

  /// Nur allein und nur, solange die Gäste an der Reihe sind. Sonst gilt dasselbe wie beim [Umhoeren].
  static bool moeglich(BuildContext context, PartySitzung s) =>
      Umhoeren.an && s.solo && s.einstimmungSteuerbar && !MediaQuery.accessibleNavigationOf(context) && BegruessKarte.gaeste(s).contains(s.einstimmung?.figur) && BegruessKarte.passt(s);

  @override
  State<Begruessung> createState() => _BegruessungState();
}

class _BegruessungState extends State<Begruessung> {
  late final BegruessKarte _karte = BegruessKarte(s, onBegruessen: _hallo, klasse: KlasseWirkung.diesesGeraets(context, s));
  final _szene = FocusNode(debugLabel: 'Begrüßen');

  PartySitzung get s => widget.sitzung;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _karte.bewegungReduziert = MBewegung.ruhig(context);
  }

  @override
  void dispose() {
    _szene.dispose();
    unawaited(_karte.dispose());
    super.dispose();
  }

  void _hallo(String figur) {
    if (mounted) setState(() => _karte.dran = figur);
  }

  /// Jetzt kennt man sich.
  void _angenehm(String figur) {
    if (_karte.dran != figur) return;
    setState(() => _karte.dran = null);
    s.begruesse(figur);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: s,
    builder: (context, _) {
      final dran = _karte.dran;
      return HausSeite(
        laedt: oberflaeche.haus_laedt_begruessen,
        karte: _karte,
        szene: _szene,
        frei: dran == null,
        regung: (dran, s.begruesst.length),
        liste: widget.onNacheinander,
        kopf: _kopf,
        darueber: [
          if (dran != null) SzeneUeberKarte(key: ValueKey('begruessen-$dran'), dunkel: 0.3, onZurueck: () => setState(() => _karte.dran = null), child: _vorstellung(dran)),
        ],
      );
    },
  );

  Widget _kopf(BuildContext context, bool breit) {
    final t = context.schrift, l = oberflaeche, alle = _karte.leute.length, n = alle - _karte.offene.length;
    const schatten = [Shadow(color: Color(0xB3000000), blurRadius: 12)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const MSignalstrich(),
            const SizedBox(width: MMass.s12),
            Expanded(child: Text(l.einstimmung_vorstellung, style: t.marke)),
            if (!breit) KartenSymbol(text: l.begruessen_nacheinander, icon: Icons.format_list_numbered_rounded, onPressed: widget.onNacheinander),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: MMass.s4, right: 8),
          child: MGanzwortText(l.begruessen_titel, style: t.titel.copyWith(fontSize: breit ? 38 : 25, height: 1.06, shadows: schatten)),
        ),
        const SizedBox(height: MMass.s8),
        Text(n == 0 ? l.begruessen_anfang : l.begruessen_stand(n, alle), style: t.text.copyWith(fontSize: breit ? 18 : 15, height: 1.32, shadows: schatten)),
        const SizedBox(height: MMass.s12),
        RepaintBoundary(child: Wegstrich(fortschritt: n / alle, gestoert: false)),
        if (breit) ...[
          const SizedBox(height: MMass.s16),
          Align(alignment: Alignment.centerLeft, child: KartenKnopf(text: l.begruessen_nacheinander, taste: 'L', pad: 'X', icon: Icons.format_list_numbered_rounded, onPressed: widget.onNacheinander)),
        ],
      ],
    );
  }

  Widget _vorstellung(String figur) {
    final schritt = s.einstimmungSchritte.firstWhere((x) => x.figur == figur);
    return PartySzene(
      durchsichtig: true,
      marke: oberflaeche.einstimmung_vorstellung,
      figuren: VorstellungsKarte.fuer(s, figur, key: ValueKey('vorstellung-$figur'), mitSpieler: false),
      onTippen: () => _angenehm(figur),
      aktionen: [PartyKnopf(key: const ValueKey('begruessen-weiter'), text: oberflaeche.begruessen_freut_mich, onPressed: () => _angenehm(figur))],
      text: ErzaehlerFeld(key: ValueKey('begruessen-text-$figur'), sitzung: s, kennungen: [schritt.kennung], film: true),
    );
  }
}
