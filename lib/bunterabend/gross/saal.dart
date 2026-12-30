import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../butler/bilder.dart' show Butlerbild, maleEmpfang;
import '../../grosse_buehne/aufstellung.dart';
import '../../grosse_buehne/finale.dart';
import '../../grosse_buehne/leinwand.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../grosse_buehne/tafel.dart';
import '../../kabinett/siegerehrung.dart' show Brustbild;
import '../../klang/spielmusik.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../buehne.dart';
import '../nummer.dart';
import '../nummern/ergebnis.dart' show Auftauchend;
import '../nummern/fehlt.dart' show Fehltbild;
import '../nummern/loesung.dart';
import '../nummern/tat.dart' show Tatortbild;
import '../nummern/teilen.dart' show Schnittbild;
import '../nummern/zwoelf.dart' show Zeigerblatt;
import '../programm.dart';
import '../seite.dart' show BunterabendTischState;
import '../vorrat.dart' show philomena;
import '../tisch.dart';
import '../torte.dart';
import '../vorhang/notizbuch.dart' show Fundkarte;
import '../vorhang/teile.dart' show Wortwechsel;
import '../vorhang/theaterhaus.dart';
import '../zwischen.dart';
import 'bilder.dart';

/// Der bunte Abend auf dem großen Bildschirm: was alle zusammen sehen, während die Handys die Hände sind.
/// Nichts darauf verrät, was nur eine Person wissen darf.
class Buntsaal extends StatelessWidget {
  const Buntsaal(this.a, {super.key});
  final BunterabendTischState a;

  Buntertisch get t => a.tisch;
  String _namen(Iterable<int> plaetze) => [for (final i in plaetze) t.leute[i].name].join(', ');

  @override
  Widget build(BuildContext context) => switch (t.phase) {
    _ when t.leute.isEmpty => aufstellung(context),
    _ when t.andereFassung => a.saalhinweis(context, titel: L.of(context).bunt_titel, text: L.of(context).alibi_fassung),
    _ when t.ruht => a.saalhinweis(context, titel: L.of(context).alibi_ruht, text: L.of(context).bunt_ruht_text),
    Buntphase.vorspiel => SpielMusik(ort: bunteAnsage, child: _vorspiel(context)),
    Buntphase.kulisse => SpielMusik(ort: bunteKulisse, child: _kulisse(context)),
    Buntphase.fund => SpielMusik(ort: bunteKulisse, child: _fund(context)),
    Buntphase.verdacht => SpielMusik(ort: bunteKulisse, child: _anklage(context)),
    Buntphase.gestaendnis => SpielMusik(ort: bunteKulisse, child: _gestaendnis(context)),
    Buntphase.ansage || Buntphase.nummer => SpielMusik(ort: bunteAnsage, child: _ansage(context)),
    Buntphase.zwischen => _zwischen(context),
    Buntphase.aufloesung => _aufloesung(context),
    Buntphase.tafel => _tafel(context),
    Buntphase.ende => _ende(context),
  };

  Widget _seite(BuildContext context, {required String key, String? marke, required String titel, String? text, bool code = false, Widget? ecke, required Widget child}) {
    final l = L.of(context), fehlen = t.fehlen;
    return a.saal(
      context,
      key: ValueKey('saal-$key'),
      marke: marke ?? l.bunt_nummer(t.nr + 1, t.programm.length),
      titel: titel,
      text: text,
      ecke: ecke ?? (code ? Eckcode(a.runde) : null),
      reihe: a.saalreihe(
        [for (final p in t.leute) (p.id, p.name)],
        dran: t.phase == Buntphase.kulisse ? {?t.platz(t.hinten!)} : const {},
        fertig: t.phase == Buntphase.kulisse || !t.laeuft ? const {} : {for (var i = 0; i < t.leute.length; i++) if (t.sitzt(t.leute[i].id) && !fehlen.contains(i)) i},
        dazu: (i) => '${t.leute[i].punkte}',
      ),
      child: child,
    );
  }

  /// Alle müssen einmal tippen. Wer es schon getan hat, sieht man unten.
  String _weiter(L l) => [?_schweigen(l), _tippt(l)].join(' ');

  /// Wer zuletzt hinter dem Vorhang war und nichts davon erzählt.
  String? _schweigen(L l) => switch (t.funde.lastOrNull) { final x? when t.phase == Buntphase.ansage && t.funde.length == t.nr && !x.gezeigt => l.vorhang_schweigt(t.leute[t.platz(x.wer)!].name), _ => null };
  String _tippt(L l) => t.fehlen.length == t.leute.length ? l.saal_weiter : l.gemeinsam_fehlt(_namen(t.fehlen));

  Widget aufstellung(BuildContext context) {
    final l = L.of(context);
    return a.saalaufstellung(
      context,
      titel: l.bunt_titel,
      unter: l.saal_unter,
      mindestens: Buntertisch.mindestens,
      bild: LayoutBuilder(builder: (context, box) => SizedBox(width: math.min(box.maxWidth, 820), child: Buehne(hoehe: math.min(330, box.maxHeight)))),
    );
  }

  Widget _ansage(BuildContext context) {
    final l = L.of(context);
    return _seite(
      context,
      key: 'ansage-${t.nr}',
      titel: t.art.titel(l),
      text: _weiter(l),
      code: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 7,
            child: LayoutBuilder(
              builder: (context, box) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Buehne(hoehe: math.min(390, box.maxHeight * 0.66), ansagerin: a.ansagerin),
                  Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: box.maxWidth, child: Ansagekarte(a.ansagetext.join(' '), groesse: 30)))),
                ],
              ),
            ),
          ),
          const SizedBox(width: 40),
          Expanded(flex: 4, child: _zettel()),
        ],
      ),
    );
  }

  Widget _zettel() => FittedBox(
    child: SizedBox(
      width: 420,
      child: Programmzettel(programm: t.programm, jetzt: t.nr, vorn: {for (final e in t.vorn.entries) e.key: [for (final id in e.value) t.leute[t.platz(id)!].name]}),
    ),
  );

  // --- Die kleinen Nummern ---

  Widget _zwischen(BuildContext context) {
    final l = L.of(context), vonuns = t.art == Nummernart.vonuns;
    final (titel, text) = vonuns ? (l.bunt_vonuns, l.saal_vonuns_text) : spielfrage(l, t.art, saat: t.saat, glasWeg: true);
    return _seite(
      context,
      key: 'zwischen-${t.nr}',
      titel: titel,
      text: text,
      child: vonuns
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1150), child: Ansagekarte(a.vorrat.fragen[t.frage], groesse: 46)),
                const SizedBox(height: 30),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [for (final p in t.leute) Padding(padding: const EdgeInsets.symmetric(horizontal: 9), child: Brustbild(a.lookVon(p.id), breite: 210, hoehe: 230))],
                    ),
                  ),
                ),
              ],
            )
          : LayoutBuilder(builder: (context, box) => Center(child: _probebild(l, box.biggest))),
    );
  }

  /// Worum es in der Nummer geht, ohne dass jemand etwas davon ablesen kann.
  Widget _probebild(L l, Size platz) => switch (t.art) {
    Nummernart.glas => SizedBox(width: platz.height * 0.86, height: platz.height, child: const VerhuelltesGlas()),
    Nummernart.zwoelf => SizedBox.square(dimension: platz.height, child: FittedBox(child: SizedBox.square(dimension: 300, child: Zeigerblatt(umlauf: Umlauf(t.saat), zeiger: const [])))),
    Nummernart.butler => FittedBox(child: SizedBox(width: 620, child: Butlerbild(malt: maleEmpfang, beschreibung: l.but_titel))),
    Nummernart.teilen => SizedBox.square(dimension: platz.height, child: Schnittbild(torte: Torte(t.saat), schnitte: const [])),
    Nummernart.fehlt => FittedBox(child: Fehltbild(tisch: null, breite: math.min(platz.width, platz.height / 0.42))),
    Nummernart.monokel => SizedBox.square(dimension: platz.height, child: const Monokelauge()),
    Nummernart.applaus => SizedBox(width: platz.height * 1.5, height: platz.height, child: Klatschbuehne(hoehe: platz.height)),
    _ => FittedBox(child: Tatortbild(breite: 330)),
  };

  Widget _aufloesung(BuildContext context) {
    final l = L.of(context);
    if (t.art == Nummernart.vonuns) return _vonunsLoesung(context);
    final reihe = [for (final p in t.leute) if (t.antworten.containsKey(p.id)) p]..sort((x, y) => t.abstand(t.antworten[x.id]!) - t.abstand(t.antworten[y.id]!));
    final beste = reihe.isEmpty ? 0 : t.abstand(t.antworten[reihe.first.id]!);
    final (:titel, :text, :bild) = loesung(l, t.art, [for (final p in reihe) (look: a.lookVon(p.id), farbe: a.stiftVon(p.id), saat: t.saat, antwort: t.antworten[p.id]!)], saat: t.saat, stufe: t.stufe, einGeraet: false, breit: true);
    return _seite(
      context,
      key: 'loesung-${t.nr}',
      titel: titel,
      text: text,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 5, child: Center(child: FittedBox(child: t.art == Nummernart.monokel ? SizedBox(width: 620, child: bild) : bild))),
          const SizedBox(width: 44),
          Expanded(
            flex: 6,
            child: Aufdeckung([for (final p in reihe) (platz: (look: a.lookVon(p.id), name: p.name), farbe: a.stiftVon(p.id), wert: abgabewort(l, t.art, t.antworten[p.id]!), dazu: p.dazu ?? 0, vorn: t.abstand(t.antworten[p.id]!) == beste)]),
          ),
        ],
      ),
    );
  }

  /// Wer gemeint war, groß, und darunter alle, die auf diese Person gezeigt haben.
  Widget _vonunsLoesung(BuildContext context) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), gewaehlt = einig(t.antworten, (p) => t.leute[p].id).gewaehlt, wer = _namen(gewaehlt);
    final gemeint = <int, List<int>>{};
    for (final e in t.antworten.entries) {
      (gemeint[e.value] ??= []).add(t.platz(e.key)!);
    }
    final reihe = gemeint.keys.toList()..sort((x, y) => gemeint[x]!.length - gemeint[y]!.length);
    return _seite(
      context,
      key: 'loesung-${t.nr}',
      titel: gewaehlt.isEmpty ? l.bunt_vonuns_uneinig : l.bunt_vonuns_einig(wer),
      text: gewaehlt.isEmpty ? l.bunt_vonuns_niemand : l.bunt_vonuns_urkunde(wer),
      child: Column(
        children: [
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1150), child: Ansagekarte(a.vorrat.fragen[t.frage], zipfel: false, groesse: 34)),
          const SizedBox(height: 22),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Die wenigsten Stimmen zuerst, damit es spannend bleibt.
                  for (final (nr, i) in reihe.indexed)
                    Auftauchend(
                      nach: nr * 3,
                      child: Container(
                        width: gewaehlt.contains(i) ? 270 : 220,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: gewaehlt.contains(i) ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: gewaehlt.contains(i) ? f.akzent : f.linie, width: gewaehlt.contains(i) ? 4 : 2)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Brustbild(a.lookVon(t.leute[i].id), breite: gewaehlt.contains(i) ? 238 : 188, hoehe: gewaehlt.contains(i) ? 230 : 180),
                            const SizedBox(height: 8),
                            FittedBox(fit: BoxFit.scaleDown, child: Text(t.leute[i].name, style: s.ueber)),
                            const SizedBox(height: 8),
                            Wrap(spacing: 5, runSpacing: 5, alignment: WrapAlignment.center, children: [for (final p in gemeint[i]!) a.kopf(p, 54)]),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tafel(BuildContext context) {
    final l = L.of(context), rang = t.rangfolge;
    return _seite(
      context,
      key: 'tafel-${t.nr}',
      titel: l.kab_turnier_stand,
      ecke: SizedBox(
        width: 700,
        child: Row(
          children: [
            const ExcludeSemantics(child: Brustbild(philomena, breite: 120, hoehe: 120)),
            const SizedBox(width: 14),
            Expanded(child: Ansagekarte(a.vorrat.tafel(t.lage, t.saat, rang.first.name), zipfel: false, groesse: 27)),
          ],
        ),
      ),
      child: Rangtafel([for (final p in rang) (platz: (look: a.lookVon(p.id), name: p.name), farbe: a.stiftVon(p.id), punkte: p.punkte, dazu: p.dazu ?? 0, zusatz: null)], key: ValueKey('tafel-${t.nr}'), hoechstens: t.hoechstpunkte),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), rang = t.rangfolge;
    return Leinwand(
      onZu: a.raus,
      child: KeyedSubtree(
        key: const ValueKey('saal-ende'),
        child: Finale(
          marke: l.bunt_titel,
          titel: l.kab_turnier_sieg(rang.first.name),
          spruch: Ansagekarte(a.vorrat.tafel('schluss', t.saat, rang.first.name), zipfel: false, groesse: 28),
          rang: [for (final p in rang) (platz: (look: a.lookVon(p.id), name: p.name), farbe: a.stiftVon(p.id), punkte: p.punkte, ehren: a.ehren(l, p))],
        ),
      ),
    );
  }

  // --- Hinter dem Vorhang ---

  Widget _vorspiel(BuildContext context) {
    final l = L.of(context), folge = a.folgeJetzt!;
    return _seite(
      context,
      key: 'vorspiel',
      marke: l.vorhang_titel,
      titel: l.vorhang_abend(folge.nr + 1, folge.titel),
      text: _weiter(l),
      code: true,
      child: Row(
        children: [
          Expanded(flex: 5, child: LayoutBuilder(builder: (context, box) => Center(child: Buehne(hoehe: math.min(500, box.maxHeight), ansagerin: a.ansagerin)))),
          const SizedBox(width: 40),
          Expanded(
            flex: 6,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(width: 720, child: Column(children: [for (final (i, satz) in folge.vorspiel.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 14), child: Ansagekarte(satz, zipfel: false, groesse: 29))])),
            ),
          ),
        ],
      ),
    );
  }

  /// Alle Verdächtigen nebeneinander, mit dem Satz, den jede Person gesagt hat.
  Widget _verdaechtige(BuildContext context, {double breite = 270}) {
    final l = L.of(context), s = Saalschrift.von(context), f = MFarben.von(context), folge = a.folgeJetzt!, leute = a.vorrat.staffel.leute;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in folge.leute)
          Container(
            width: breite,
            margin: const EdgeInsets.symmetric(horizontal: 9),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.5)),
            child: Column(
              children: [
                Redebild(ansagerin: a.ansagerin, wer: p.wer, child: Brustbild(leute[p.wer]!.look, breite: breite - 24, hoehe: breite * 0.78)),
                const SizedBox(height: 8),
                Text(leute[p.wer]!.name, textAlign: TextAlign.center, maxLines: 1, style: s.fett),
                Text('${leute[p.wer]!.rolle} · ${leute[p.wer]!.merkmale(l)}', textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 20, height: 1.2, color: f.akzentHell)),
                const SizedBox(height: 8),
                Text(p.sagt, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 23, height: 1.25)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _funde(BuildContext context, {double breite = 430}) {
    final gezeigt = [for (final x in t.funde) if (x.gezeigt) x], folge = a.folgeJetzt!;
    return Wrap(
      spacing: 14,
      runSpacing: 12,
      children: [for (final x in gezeigt) SizedBox(width: breite, child: Fundkarte((ort: folge.orte[x.ort].ort, text: folge.orte[x.ort].text, von: t.leute[t.platz(x.wer)!].name, geheim: false)))],
    );
  }

  Widget _kulisse(BuildContext context) {
    final l = L.of(context), folge = a.folgeJetzt!, wer = t.leute[t.platz(t.hinten!)!].name;
    return _seite(
      context,
      key: 'kulisse-${t.nr}',
      titel: l.vorhang_dort(wer),
      text: l.vorhang_dort_text,
      child: Row(
        children: [
          Expanded(flex: 6, child: FittedBox(child: SizedBox(width: 760, child: Theaterhaus(offen: {for (final o in t.offeneOrte) folge.orte[o].ort}, gesehen: {for (final x in t.funde) folge.orte[x.ort].ort})))),
          const SizedBox(width: 30),
          Expanded(flex: 5, child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: 520, child: _funde(context, breite: 520)))),
        ],
      ),
    );
  }

  Widget _fund(BuildContext context) {
    final l = L.of(context), folge = a.folgeJetzt!, x = t.funde.last;
    return _seite(
      context,
      key: 'fund-${t.nr}',
      titel: l.vorhang_fund_von(t.leute[t.platz(x.wer)!].name),
      text: _weiter(l),
      child: Row(
        children: [
          Expanded(flex: 5, child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: 560, child: Fundkarte((ort: folge.orte[x.ort].ort, text: folge.orte[x.ort].text, von: '', geheim: false), gross: true)))),
          const SizedBox(width: 30),
          Expanded(flex: 7, child: FittedBox(fit: BoxFit.scaleDown, child: _verdaechtige(context))),
        ],
      ),
    );
  }

  Widget _anklage(BuildContext context) {
    final l = L.of(context), folge = a.folgeJetzt!;
    return _seite(
      context,
      key: 'anklage',
      marke: l.vorhang_abend(folge.nr + 1, folge.titel),
      titel: l.vorhang_verdacht,
      text: l.vorhang_verdacht_text(Buntertisch.richtigPunkte),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _verdaechtige(context, breite: 320),
              if (t.funde.any((x) => x.gezeigt)) ...[const SizedBox(height: 18), SizedBox(width: 1360, child: _funde(context))],
            ],
          ),
        ),
      ),
    );
  }

  Widget _gestaendnis(BuildContext context) {
    final l = L.of(context), folge = a.folgeJetzt!, leute = a.vorrat.staffel.leute, taeter = folge.leute[folge.tat].wer, s = Saalschrift.von(context);
    final richtig = [for (final (i, p) in t.leute.indexed) if (t.verdacht.containsKey(p.id) && t.lagRichtig(p.id)) i], behalten = [for (final x in t.funde) if (!x.gezeigt) x];
    return _seite(
      context,
      key: 'gestaendnis',
      marke: l.vorhang_abend(folge.nr + 1, folge.titel),
      titel: l.vorhang_loesung(leute[taeter]!.name),
      text: richtig.isEmpty ? l.vorhang_niemand : l.vorhang_richtig(_namen(richtig)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: LayoutBuilder(
              builder: (context, box) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Buehne(hoehe: behalten.isEmpty ? math.min(430, box.maxHeight) : math.min(330, box.maxHeight * 0.6), look: leute[taeter]!.look, wer: taeter, ansagerin: a.ansagerin),
                  if (behalten.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: 640,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final x in behalten) ...[
                                Text(l.vorhang_behielt(t.leute[t.platz(x.wer)!].name), style: s.text.copyWith(fontSize: 25)),
                                const SizedBox(height: 4),
                                Fundkarte((ort: folge.orte[x.ort].ort, text: folge.orte[x.ort].text, von: '', geheim: false)),
                                const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 36),
          Expanded(flex: 6, child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: 740, child: Wortwechsel(zeilen: folge.loesung, leute: leute, ansagerin: a.ansagerin)))),
        ],
      ),
    );
  }
}
