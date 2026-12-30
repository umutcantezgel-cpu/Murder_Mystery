import 'package:flutter/material.dart';

import '../../grosse_buehne/finale.dart';
import '../../grosse_buehne/leinwand.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../grosse_buehne/tafel.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../ladenwahl.dart';
import '../schrank.dart';
import '../verschicken.dart' show uhrzeit;
import 'seite.dart' show WettrundeTischState;
import 'tisch.dart';

/// „Um die Wette“ auf dem großen Bildschirm: welche Schublade es wird, wer noch knobelt und wie die Zeit läuft.
/// Die Aufgabe selbst liegt auf den Handys.
class Wettsaal extends StatelessWidget {
  const Wettsaal(this.a, {super.key});
  final WettrundeTischState a;
  Wetttisch get t => a.tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.leute.isEmpty) return a.saalaufstellung(context, titel: l.wette_titel, unter: l.saal_unter, mindestens: Wetttisch.mindestens, schritte: [l.wette_1, l.wette_2, l.wette_3]);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.wette_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.wette_ruht_text);
    return switch (t.phase) {
      Wettphase.aussuchen => _aussuchen(context),
      Wettphase.loesen => _rennen(context),
      Wettphase.stand => _stand(context),
      Wettphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {required String key, required String titel, String? text, Set<int> dran = const {}, required Widget child}) {
    final fehlen = t.fehlen;
    return a.saal(
      context,
      key: ValueKey('saal-$key-${t.runde}'),
      marke: a.neben?.marke ?? L.of(context).kab_turnier_runde(t.runde + 1, t.runden),
      titel: titel,
      text: text,
      reihe: a.saalreihe(
        [for (final p in t.leute) (p.id, p.name)],
        dran: dran,
        fertig: t.phase == Wettphase.aussuchen ? const {} : {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i)) i},
        dazu: (i) => '${t.leute[i].punkte}',
      ),
      child: child,
    );
  }

  Widget _aussuchen(BuildContext context) {
    final l = L.of(context), i = t.platz(t.waehlt), wer = i == null ? '' : t.leute[i].name;
    return _seite(
      context,
      key: 'aussuchen',
      titel: l.kab_turnier_sucht(wer),
      text: l.saal_wette_wunsch(wer),
      dran: {?i},
      child: Center(child: IgnorePointer(child: ExcludeFocus(child: Lupe(faktor: 1.25, alignment: Alignment.center, child: Ladenwahl(werkstatt: a.werkstatt, auswahl: t.auswahl, kennung: 'saal-lade', onWahl: (_) {}, marken: a.wunschkoepfe, worte: false))))),
    );
  }

  Widget _rennen(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), fach = a.werkstatt.fach(t.aufgabe.art), gleich = a.gleich, frist = a.frist, eilt = frist != null && frist > 0;
    final reihe = [for (final p in t.leute) if (t.sitzt(p.id) || p.zug != null) p]..sort((x, y) => WettrundeTischState.reihung(x).compareTo(WettrundeTischState.reihung(y)));
    return _seite(
      context,
      key: 'rennen',
      titel: fach.name,
      text: a.aufruf ?? (gleich > 0 ? l.wette_gleich : fach.text),
      child: Row(
        children: [
          SizedBox(
            width: 380,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(child: FittedBox(child: Lade(name: fach.name, stand: '', dinge: [(fach.was, hexFarbe(fach.farbe))], rang: 3, breite: 300, samen: 9))),
                const SizedBox(height: 20),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.fromLTRB(26, 8, 32, 8),
                  decoration: BoxDecoration(color: gleich > 0 || eilt ? f.signal : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.papier.withValues(alpha: 0.5), width: 2)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(eilt ? Icons.hourglass_bottom_rounded : Icons.timer_rounded, size: 54, color: f.papier),
                      const SizedBox(width: 14),
                      Text(gleich > 0 ? '$gleich' : uhrzeit(eilt ? frist : a.seit), key: const ValueKey('saal-uhr'), style: s.titel.copyWith(fontSize: 84, color: f.papier, fontFeatures: const [FontFeature.tabularFigures()])),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 60),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = (box.maxHeight / reihe.length).clamp(40.0, 98.0), oben = (box.maxHeight - h * reihe.length) / 2;
                return Stack(
                  children: [
                    // Wer fertig ist, rutscht nach oben zu den anderen Fertigen.
                    for (final (i, p) in reihe.indexed)
                      AnimatedPositioned(
                        key: ValueKey('rennt-${p.id}'),
                        duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 650),
                        curve: Curves.easeInOutBack,
                        left: 0,
                        right: 0,
                        top: oben + i * h,
                        height: h - 8,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(12, 0, 22, 0),
                          decoration: BoxDecoration(color: (p.zug?.guete ?? 0) > 0 ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: (p.zug?.guete ?? 0) > 0 ? f.akzent : f.linie, width: (p.zug?.guete ?? 0) > 0 ? 3 : 1.5)),
                          child: Row(
                            children: [
                              a.kopf(t.platz(p.id)!, h * 0.74),
                              const SizedBox(width: 20),
                              Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.fett.copyWith(fontSize: 34))),
                              switch (p.zug) {
                                null when gleich > 0 => const SizedBox.shrink(),
                                null => Text(l.wette_knobelt, style: s.text.copyWith(color: f.akzentHell)),
                                final z when z.guete == 0 => Text(l.kab_turnier_auf_wort, style: s.text),
                                final z => Text(uhrzeit(z.sekunden), style: s.titel.copyWith(fontSize: h * 0.52, color: f.akzent)),
                              },
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _stand(BuildContext context) {
    final l = L.of(context);
    return _seite(
      context,
      key: 'stand',
      titel: l.kab_turnier_stand,
      text: l.wette_regel,
      child: Rangtafel(
        [
          for (final p in t.rangfolge)
            (platz: (look: a.lookVon(p.id), name: p.name), farbe: a.stiftVon(p.id), punkte: p.punkte, dazu: p.dazu ?? 0, zusatz: switch (p.zug) { null => null, final z when z.guete == 0 => l.kab_turnier_auf_wort, final z => uhrzeit(z.sekunden) }),
        ],
        key: ValueKey('stand-${t.runde}'),
        hoechstens: t.hoechstpunkte,
      ),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), rang = t.rangfolge;
    final (:hand, :sauber) = a.ehren;
    return Leinwand(
      onZu: a.raus,
      child: Finale(
        key: const ValueKey('saal-ende'),
        marke: l.wette_titel,
        titel: l.kab_turnier_sieg(rang.first.name),
        rang: [
          for (final p in rang)
            (platz: (look: a.lookVon(p.id), name: p.name), farbe: a.stiftVon(p.id), punkte: p.punkte, ehren: [if (p == hand) l.wette_ehre_hand, if (p == sauber) l.wette_ehre_sauber]),
        ],
      ),
    );
  }
}
