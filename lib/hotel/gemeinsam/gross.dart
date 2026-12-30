import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../bunterabend/nummern/ergebnis.dart' show Auftauchend;
import '../../ermittlung/zitat.dart';
import '../../grosse_buehne/finale.dart';
import '../../grosse_buehne/leinwand.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../l10n/lookup.dart';
import '../../stammrunde/melden.dart' show spitze;
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart';
import '../empfang.dart';
import '../gespraech.dart';
import '../teile.dart';
import '../vorrat.dart';
import 'seite.dart' show HotelrundeTischState;
import 'tisch.dart';

/// „Hotel Sonderbar“ auf dem großen Bildschirm: Herr Leise am Empfang, die Geschichte, und alles, was schon gefragt wurde.
/// Welche Erklärung jemand gewählt hat, steht erst in der Auflösung da.
class Hotelsaal extends StatelessWidget {
  const Hotelsaal(this.a, {super.key});
  final HotelrundeTischState a;
  Gaestetisch get t => a.tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.leute.isEmpty) return a.saalaufstellung(context, titel: l.hotel_titel, unter: l.spaet_unter, mindestens: Gaestetisch.mindestens, bild: Column(children: [Expanded(child: _halle()), const SizedBox(height: 14), SizedBox(height: 170, child: Saalschritte([l.spaet_1, l.spaet_2, l.spaet_3]))]));
    if (t.andereFassung) return a.saalhinweis(context, titel: l.hotel_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.spaet_ruht);
    return switch (t.phase) {
      Spaetphase.fragen || Spaetphase.letzte => _amPult(context),
      Spaetphase.aufloesung => _aufloesung(context),
      Spaetphase.ende => _ende(context),
    };
  }

  Widget _halle({Regung? regung, PortraitStimmung stimmung = PortraitStimmung.freundlich}) => ClipRRect(
    borderRadius: BorderRadius.circular(MMass.r6),
    child: SizedBox.expand(child: ListenableBuilder(listenable: a.stimme, builder: (context, _) => Empfang(regung: regung, stimmung: stimmung, spricht: a.stimme.redet))),
  );

  Widget _seite(BuildContext context, {required String key, required String titel, String? text, Widget? ecke, Set<int> dran = const {}, Set<int> fertig = const {}, required Widget child}) => a.saal(
    context,
    key: ValueKey('saal-$key-${t.runde}'),
    marke: a.marke,
    titel: titel,
    text: text,
    ecke: ecke,
    reihe: a.saalreihe([for (final m in t.leute) (m.id, m.name)], dran: dran, fertig: fertig, dazu: (i) => '${t.leute[i].punkte}'),
    child: child,
  );

  Widget _amPult(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), z = a.zimmer, frage = t.gefragt.lastOrNull, q = frage == null ? null : z.fragen[frage.frage], neu = frage == null ? null : a.neuImBuch, letzte = t.phase == Spaetphase.letzte;
    return _seite(
      context,
      key: 'zimmer',
      titel: z.titel,
      text: letzte ? l.saal_hotel_letzte : l.spaet_fragt(t.leute[t.dran].name),
      dran: letzte ? const {} : {t.dran},
      fertig: {...t.klingeln.keys, ...t.tipps.keys},
      ecke: Container(
        padding: const EdgeInsets.fromLTRB(18, 10, 24, 10),
        decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.akzent, width: 2)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_active_rounded, size: 46, color: f.akzent),
            const SizedBox(width: 14),
            Text('+${letzte ? 1 : t.wert}', key: const ValueKey('saal-wert'), style: s.titel.copyWith(fontSize: 60, color: f.akzent)),
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: _halle(regung: q == null ? null : (zahl: t.runde * 100 + t.gefragt.length, antwort: q.antwort), stimmung: neu != null ? PortraitStimmung.erschrocken : (q?.antwort == Antwort.nein ? PortraitStimmung.ruhig : PortraitStimmung.freundlich)),
                ),
                const SizedBox(height: 6),
                Expanded(
                  flex: 5,
                  child: q == null
                      ? Passlupe(faktor: 1.55, child: Sprechzettel(text: z.raetsel, spitze: 0.41, gross: true))
                      : Passlupe(
                          faktor: 1.45,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  a.kopf(frage!.wer, 48),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(zitat(l, q.text), style: s.fett.copyWith(fontSize: 23, height: 1.2))),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Sprechzettel(kopf: '${a.antwortwort(l, q.antwort)}.', text: q.dazu ?? '', notiz: neu == null ? null : l.hotel_notiert(z.funde[neu]), spitze: 0.41),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 36),
          Expanded(
            flex: 5,
            child: q == null
                ? Center(child: Saalschritte([l.spaet_1, l.spaet_2, l.spaet_3]))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(z.raetsel, maxLines: 6, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: 25, height: 1.28)),
                      const SizedBox(height: 14),
                      Flexible(flex: 3, child: Lupe(faktor: 1.12, child: Gaestebuch(zimmer: z, funde: t.funde))),
                      const SizedBox(height: 12),
                      Expanded(
                        flex: 2,
                        child: LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            physics: const NeverScrollableScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final g in t.gefragt.reversed.skip(1).take(math.min(5, box.maxHeight ~/ 44)))
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 84,
                                          alignment: Alignment.center,
                                          padding: const EdgeInsets.symmetric(vertical: 5),
                                          decoration: BoxDecoration(color: Antwortschild.farbe(z.fragen[g.frage].antwort), borderRadius: BorderRadius.circular(6)),
                                          child: Text(Antwortschild.wort(l, z.fragen[g.frage].antwort), style: s.fett.copyWith(fontSize: 21, height: 1.1, color: const Color(0xFFFFF6E0))),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(child: Text(z.fragen[g.frage].text, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: 23))),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _aufloesung(BuildContext context) {
    final l = L.of(context), z = a.zimmer, g = Gespraech(z), s = Saalschrift.von(context), f = MFarben.von(context);
    final gruppen = [for (var i = z.falsch.length; i > 0; i--) if (t.tipps.containsValue(i)) i, 0], stumme = [for (final i in t.anwesend) if (!t.tipps.containsKey(i)) i];
    return _seite(
      context,
      key: 'loesung',
      titel: l.hotel_so_wars,
      fertig: {for (final i in t.anwesend) if (t.bereit(i)) i},
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: _halle()),
                const SizedBox(height: 6),
                Expanded(flex: 5, child: Passlupe(faktor: 1.5, child: Sprechzettel(text: z.loesung, spitze: 0.41, gross: true))),
              ],
            ),
          ),
          const SizedBox(width: 36),
          Expanded(
            flex: 6,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 660,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Die falschen Erklärungen zuerst, die richtige zum Schluss.
                    for (final (nr, i) in gruppen.indexed)
                      Auftauchend(
                        nach: nr * 3,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                          decoration: BoxDecoration(color: i == 0 ? const Color(0xFF1C4A34) : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: i == 0 ? const Color(0xFF9FE08A) : f.linieStark, width: i == 0 ? 3 : 1.5)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(i == 0 ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 38, color: i == 0 ? const Color(0xFF9FE08A) : const Color(0xFFE08A7A)),
                                  const SizedBox(width: 14),
                                  Expanded(child: Text(g.erklaerung(i), style: (i == 0 ? s.fett : s.text).copyWith(fontSize: 26, height: 1.25))),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (!t.tipps.containsValue(i)) Text(l.spaet_niemand, style: s.text) else _koepfe(context, [for (final e in t.tipps.entries) if (e.value == i) e.key]),
                            ],
                          ),
                        ),
                      ),
                    if (stumme.isNotEmpty) ...[const SizedBox(height: 8), Text(l.spaet_ohne, style: s.text), const SizedBox(height: 8), _koepfe(context, stumme)],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _koepfe(BuildContext context, List<int> wer) {
    final s = Saalschrift.von(context);
    return Wrap(
      spacing: 22,
      runSpacing: 10,
      children: [
        for (final i in wer)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              a.kopf(i, 66),
              const SizedBox(width: 10),
              Text('${t.leute[i].name}  +${math.max(0, t.leute[i].dazu ?? 0)}', style: s.fett.copyWith(fontSize: 27)),
            ],
          ),
      ],
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), rang = t.rangfolge, wissen = spitze(rang, (m) => m.richtige), fragen = spitze(rang, (m) => m.funde), gleichauf = rang.length > 1 && rang[0].punkte == rang[1].punkte;
    return Leinwand(
      onZu: a.raus,
      child: Finale(
        key: const ValueKey('saal-ende'),
        marke: l.hotel_titel,
        titel: gleichauf ? l.hotel_tee_ende : l.kab_turnier_sieg(rang.first.name),
        rang: [
          for (final (i, m) in rang.indexed)
            (platz: (look: a.lookVon(m.id), name: m.name), farbe: a.stiftVon(m.id), punkte: m.punkte, ehren: [if (wissen.contains(i)) l.spaet_ehre_wissen, if (fragen.contains(i)) l.spaet_ehre_fragen]),
        ],
      ),
    );
  }
}
