import 'dart:async';

import 'package:flutter/material.dart';

import '../../game/game_view.dart';
import '../../game/szenen_erweiterung.dart' show SzenenRand;
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/schonung.dart';
import '../../stil/stil.dart';
import '../bildschirme/notizbuch.dart';
import '../bildschirme/solo_gespraeche.dart';
import '../ersthinweis.dart';
import '../karten_teile.dart';
import '../klasse_wirkung.dart';
import '../ort_des_abends.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import '../szenen_tasten.dart';
import 'karte.dart';
import 'plan.dart';

/// Eine Gesprächsrunde allein, zu Fuß: Man geht durchs Haus, stellt sich zu zweien dazu und hört zu. Sind die Gespräche
/// über die Nacht gehört, geht es zur Ermittlung. Wer lieber liest, bekommt alles nacheinander ([onNacheinander]).
class Umhoeren extends StatefulWidget {
  const Umhoeren({super.key, required this.sitzung, required this.onNacheinander});

  final PartySitzung sitzung;
  final VoidCallback onNacheinander;

  /// Schaltet `main` ein. Ohne läuft jede Runde Seite für Seite, wie in den meisten Tests.
  static bool an = false;

  /// Möchte jemand lieber lesen? Gilt, bis das Spiel zu ist, auch für die nächsten Runden.
  static bool lieberLesen = false;

  /// Mit Bildschirmleser gibt es die Seiten: Dort ist alles gleich zu erreichen.
  static bool moeglich(BuildContext context, PartySitzung s) => an && !MediaQuery.accessibleNavigationOf(context) && UmhoerKarte.passt(s);

  @override
  State<Umhoeren> createState() => _UmhoerenState();
}

class _UmhoerenState extends State<Umhoeren> {
  late final UmhoerKarte _karte = UmhoerKarte(s, onHoeren: _hoere, klasse: KlasseWirkung.diesesGeraets(context, s));
  final _szene = FocusNode(debugLabel: 'Umhören');
  double _kopfHoehe = 150;

  /// Alles Wichtige ist gehört, und das steht gerade groß da.
  bool _genug = false;

  PartySitzung get s => widget.sitzung;

  Set<String> get _gehoert => {for (final n in s.soloNotizen) n.id};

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

  void _hoere(Getuschel g) {
    if (mounted) setState(() => _karte.offen = g);
  }

  /// Fertig zugehört: Die beiden gehen auseinander.
  void _gehoertHaben(Getuschel g) {
    final vorher = s.kannWeiter;
    s.soloGespraechGelesen(g.id);
    setState(() {
      _karte.offen = null;
      _genug = !vorher && s.kannWeiter;
      _karte.verdeckt = _genug;
    });
    _karte.ordne();
  }

  void _weiterUmhoeren() => setState(() => _genug = _karte.verdeckt = false);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: s,
    builder: (context, _) {
      final rand = MediaQuery.paddingOf(context), breit = MRahmen.doppelseite(context), offen = _karte.offen, frei = offen == null && !_genug;
      return SzenenTasten(
        szene: _szene,
        frei: frei,
        liste: widget.onNacheinander,
        notizbuch: _notizbuch,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Positioned.fill(
                child: GameView(
                  session: _karte,
                  fokus: _szene,
                  steuerung: frei,
                  verdeckt: !frei && Schonung.an,
                  regung: (offen?.id, _genug),
                  kameraPassend: true,
                  ersteSchritte: true,
                  sichtRand: !frei
                      ? SzenenRand(oben: rand.top + (breit ? 40 : 20), unten: rand.bottom + box.maxHeight * 0.45)
                      : breit
                      ? SzenenRand(links: KartenAusschnitt.dock + rand.left, oben: rand.top + 24, unten: rand.bottom + 40)
                      : SzenenRand(oben: rand.top + _kopfHoehe, unten: rand.bottom + 56),
                  umgebung: KartenAusschnitt.umgebung(context),
                ),
              ),
              if (frei) ...[
                breit
                    ? Positioned(left: 0, top: 0, bottom: 0, width: KartenAusschnitt.dock + rand.left + 160, child: const KartenNacht(von: Alignment.centerLeft, bis: Alignment.centerRight))
                    : Positioned(left: 0, right: 0, top: 0, height: rand.top + _kopfHoehe + 48, child: const KartenNacht(von: Alignment.topCenter, bis: Alignment.bottomCenter)),
                Positioned(
                  left: breit ? 20 : 0,
                  right: breit ? null : 0,
                  top: breit ? 8 : 0,
                  width: breit ? KartenAusschnitt.dock : null,
                  child: SafeArea(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: box.maxHeight * (breit ? 0.8 : 0.5)),
                      child: Misst(
                        onSize: (g) {
                          if (mounted && (g.height - _kopfHoehe).abs() > 0.5) setState(() => _kopfHoehe = g.height);
                        },
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(breit ? 12 : 20, breit ? 24 : 12, 12, 8),
                            child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: _kopf(context, breit)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (offen != null) SzeneUeberKarte(key: ValueKey('zuhoeren-${offen.id}'), dunkel: 0.3, onZurueck: () => setState(() => _karte.offen = null), child: _gespraech(offen)),
              if (_genug) SzeneUeberKarte(key: const ValueKey('umhoeren-genug'), dunkel: 0.4, onZurueck: _weiterUmhoeren, child: _schluss(context, breit)),
            ],
          ),
        ),
      );
    },
  );

  Future<void> _notizbuch() => zeigeNotizbuch(context, s);

  Widget _kopf(BuildContext context, bool breit) {
    final t = context.schrift, l = oberflaeche, gehoert = _gehoert, wichtig = s.soloPflicht, n = wichtig.where((g) => gehoert.contains(g.id)).length;
    const schatten = [Shadow(color: Color(0xB3000000), blurRadius: 12)];
    final titel = MGanzwortText(l.umhoeren_titel, style: t.titel.copyWith(fontSize: breit ? 38 : 25, height: 1.06, shadows: schatten));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const MSignalstrich(),
            const SizedBox(width: MMass.s12),
            Expanded(child: Text(s.ui('ui.allgemein.runde', {'nr': '${s.runde}'}), style: t.marke)),
            if (!breit) ...[
              KartenSymbol(text: l.umhoeren_nacheinander, icon: Icons.format_list_numbered_rounded, onPressed: widget.onNacheinander),
              KartenSymbol(text: s.ui('ui.karte.notizbuch'), icon: Icons.menu_book_rounded, onPressed: _notizbuch),
            ],
          ],
        ),
        Padding(padding: const EdgeInsets.only(top: MMass.s4, right: 8), child: titel),
        const SizedBox(height: MMass.s8),
        Text(s.kannWeiter ? l.solo_genug_gehoert : l.umhoeren_stand(n, wichtig.length), style: t.text.copyWith(fontSize: breit ? 18 : 15, height: 1.32, shadows: schatten)),
        const SizedBox(height: MMass.s4),
        KartenStand(icon: Icons.schedule_rounded, text: s.ui('ui.allgemein.uhrzeit', {'uhrzeit': s.rundenUhrzeit})),
        const SizedBox(height: MMass.s8),
        if (!s.kannWeiter) RepaintBoundary(child: Wegstrich(fortschritt: n / wichtig.length, gestoert: false)),
        if (s.kannWeiter) Align(alignment: Alignment.centerLeft, child: _zurKarte()),
        if (breit) ...[
          const SizedBox(height: MMass.s16),
          Wrap(
            spacing: MMass.s8,
            runSpacing: MMass.s8,
            children: [
              KartenKnopf(text: l.umhoeren_nacheinander, taste: 'L', pad: 'X', icon: Icons.format_list_numbered_rounded, onPressed: widget.onNacheinander),
              KartenKnopf(text: s.ui('ui.karte.notizbuch'), taste: 'N', pad: 'Y', icon: Icons.menu_book_rounded, onPressed: _notizbuch),
            ],
          ),
        ],
        ErstHinweis(Ersthinweis.umhoeren, solo: true, rand: const EdgeInsets.only(top: 14), onVerstanden: () => setState(() {})),
      ],
    );
  }

  Widget _zurKarte() => MKnopf(key: const ValueKey('umhoeren-ermitteln'), text: s.ui('ui.runde.weiter'), onPressed: _ermittle);

  /// Die Ermittlung beginnt dort, wo man gerade steht.
  void _ermittle() {
    s.detektivAn.value = _karte.wo;
    s.weiter();
  }

  Widget _gespraech(Getuschel offen) {
    final g = offen.gespraech, liste = s.soloPflicht, runde = s.ui('ui.allgemein.runde', {'nr': '${s.runde}'});
    final nr = liste.where((x) => _gehoert.contains(x.id)).length + 1;
    return GespraechsAnsicht(
      sitzung: s,
      gespraech: g,
      ueberKarte: true,
      marke: '$runde  ·  ${offen.pflicht ? s.ui('ui.solo.fortschritt', {'nr': '$nr', 'gesamt': '${liste.length}'}) : oberflaeche.solo_am_rande}',
      onTippen: () => _gehoertHaben(offen),
      aktionen: [
        if (s.zweifelhaft(g)) ZweifelKnopf(sitzung: s, gespraech: g),
        PartyKnopf(key: const ValueKey('umhoeren-gehoert'), text: s.ui('ui.allgemein.weiter'), onPressed: () => _gehoertHaben(offen)),
      ],
    );
  }

  Widget _schluss(BuildContext context, bool breit) {
    final t = context.schrift, l = oberflaeche, rest = s.soloAmRande.where((g) => !_gehoert.contains(g.id)).length;
    return MFilmszene(
      durchsichtig: true,
      aktionen: [
        if (rest > 0) MKnopf(key: const ValueKey('umhoeren-weiter'), text: l.umhoeren_weiter, art: MKnopfArt.zweit, onPressed: _weiterUmhoeren),
        _zurKarte(),
      ],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MGanzwortText(l.umhoeren_genug, style: t.titel.copyWith(fontSize: breit ? 42 : 28, height: 1.08)),
          const SizedBox(height: MMass.s12),
          Text(l.solo_genug_gehoert, style: t.text),
          if (rest > 0) Text(l.solo_am_rande_hinweis(rest), style: t.leise),
        ],
      ),
    );
  }
}
