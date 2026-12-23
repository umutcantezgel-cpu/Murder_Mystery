import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../l10n/sprache.dart';
import '../../stil/mappe/abend1_bausteine.dart';
import '../../stil/stil.dart';
import '../ersthinweis.dart';
import '../erzaehler_ausgabe.dart';
import '../party_stil.dart';
import '../pinnwand.dart';
import '../sitzung.dart';
import 'einfluss_teile.dart' show EinflussResuemee;
import 'ermittlungsbogen.dart';
import 'erzaehlerpult.dart' show ErzaehlerpultZudecken;

/// Bonus-Hinweis (Phase bonus) und Zwischenresümee (Phase resuemee), Master 7.6
/// Schritt 5 und 7.12. Der Hinweis zeigt nie, ob er stimmt (E-024), und das
/// Resümee nennt keine Stimmen.
///
/// Beide liegen in der aufgeschlagenen Fallakte. Das Resümee ist ein getippter
/// Bericht mit drei Abschnitten; jeder Abschnittskopf ist ein Stempelabdruck,
/// der nur das Fach nennt, nie eine Wertung.
class ResuemeeBildschirm extends StatelessWidget {
  const ResuemeeBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  Widget build(BuildContext context) => sitzung.phase == PartyPhase.bonus ? _bonus(context) : _resuemee(context);

  /// Rahmen und Hinweis aus dem Erzähler, ohne Angabe der Qualität.
  Widget _bonus(BuildContext context) => PartyRahmen(
        marke: _runde,
        titel: MRahmen.doppelseite(context) ? sitzung.ui('ui.resuemee.bonus_titel') : null,
        aktionen: [PartyKnopf(text: sitzung.ui('ui.allgemein.weiter'), onPressed: sitzung.kannWeiter ? sitzung.weiter : null)],
        child: _mappe(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Am PC steht der Titel schon links.
              if (!MRahmen.doppelseite(context)) Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 16),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final titel = sitzung.ui('ui.resuemee.bonus_titel');
                    final stil = MPapierSchrift.ueberschrift;
                    return Text(titel, style: stil.copyWith(fontSize: ganzeWorteGroesse(context, titel, stil, box.maxWidth, minimum: 13)));
                  },
                ),
              ),
              ErzaehlerFeld(sitzung: sitzung, kennungen: sitzung.erzaehler),
            ],
          ),
        ),
      );

  /// Drei Fächer in fester Reihenfolge: Gruppenergebnis, Stand, Lage. Ein
  /// Erzählerfeld liest alle drei nacheinander vor; der Bericht zeigt sie. Ein
  /// leeres Fach fehlt: Mit „Dein Moment“ gibt es kein Gruppenergebnis, wenn
  /// niemand flüsterte (Finale §3.8).
  Widget _resuemee(BuildContext context) {
    final faecher = [
      ('ui.resuemee.fach_gruppe', _bausteinVon('resuemee.gruppe.')),
      ('ui.resuemee.fach_rest', _bausteinVon('resuemee.rest.')),
      ('ui.resuemee.fach_lage', _bausteinVon('resuemee.lage.')),
    ].where((f) => f.$2.isNotEmpty).toList();
    // „Dein Moment“ (Finale „Änderungen“ 7): Kommen wartende Funde jetzt dazu, steht `einfluss.wieder` vorn.
    final wieder = [for (final k in sitzung.erzaehler) if (k == 'einfluss.wieder') k];
    final kennungen = [...wieder, for (final (_, k) in faecher) ...k];
    return PartyRahmen(
      marke: _runde,
      titel: sitzung.ui('ui.resuemee.titel'),
      aktionen: [PartyKnopf(text: _weiterText, onPressed: sitzung.kannWeiter ? sitzung.weiter : null)],
      child: _mappe(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Der Zettel erklärt die Liste der Verdächtigen; wer selbst kombiniert, bekommt keine.
            if (!sitzung.kombinieren) ErstHinweis(Ersthinweis.resuemee, solo: sitzung.solo, rand: const EdgeInsets.fromLTRB(6, 8, 6, 20)),
            // „Gelesen, zudecken“ gehört unter den Bericht, nicht über ihn.
            ErzaehlerFeld(sitzung: sitzung, kennungen: kennungen, verborgen: kennungen.toSet(), zudecken: false),
            // Der Bericht ist Erzähltext: Ihn sieht nur, wer vorliest (Vorleser-Sitz, M3).
            if (erzaehltextOffen(sitzung)) MBlatt(
              klammer: true,
              samen: 40 + sitzung.runde,
              neigung: -0.003,
              padding: EdgeInsets.fromLTRB(_blattRand(context), 30, _blattRand(context), 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MBlattKopf(zeile: sitzung.rundenName),
                  for (final k in wieder) Padding(padding: const EdgeInsets.only(bottom: 20), child: Text(sitzung.text(k), style: MPapierSchrift.erzaehler)),
                  for (var i = 0; i < faecher.length; i++) _fach(i, faecher[i].$1, faecher[i].$2),
                  if (sitzung.kombinieren)
                    _selbst()
                  else if (sitzung.detektivAmGeraet)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Align(alignment: Alignment.centerLeft, child: ErmittlungsbogenKnopf(sitzung: sitzung)),
                    ),
                ],
              ),
            ),
            if (sitzung.erzaehlerAmPult && erzaehltextOffen(sitzung)) ...[
              const SizedBox(height: 12),
              ErzaehlerpultZudecken(sitzung: sitzung),
            ],
            // „Dein Moment“ (Finale §3.8): Leisten, Ereignisse und nachgereichte Funde für alle.
            if (sitzung.einfluss) ...[const SizedBox(height: 12), EinflussResuemee(sitzung: sitzung)],
          ],
        ),
      ),
    );
  }

  /// Die aufgeschlagene Fallakte mit dem Kürzel der Akte als Siegel. Schmal
  /// (gemessen an der Schriftgröße) liegen die Blätter fast bis zum Rand.
  Widget _mappe(BuildContext context, Widget kind) {
    final mappe = _offen(context, kind);
    if (!Pinnwand.zeigt(context, PinnwandInhalt.ausSitzung(sitzung))) return mappe;
    // Am PC hängt darunter die Pinnwand mit allem, was bisher gefunden wurde.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [mappe, const SizedBox(height: MMass.s16), Pinnwand(inhalt: PinnwandInhalt.ausSitzung(sitzung)), const SizedBox(height: MMass.s16)],
    );
  }

  Widget _offen(BuildContext context, Widget kind) => LayoutBuilder(
        builder: (context, box) {
          final rand = schmalFuerSchrift(context, box.maxWidth) ? 4.0 : 10.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: MOffeneMappe(
              farbe: context.farben.akzent,
              siegel: AkteStil.fuer(sitzung.daten.fall).sigel,
              samen: 7 + sitzung.runde,
              padding: EdgeInsets.fromLTRB(rand, 18, rand, 26),
              child: kind,
            ),
          );
        },
      );

  /// Ein Fach des Berichts: Stempelabdruck mit dem Namen des Fachs, darunter
  /// genau ein Baustein mit dem Präfix.
  Widget _fach(int i, String ueberschrift, List<String> bausteine) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MStempelZeile(sitzung.ui(ueberschrift), winkel: i.isEven ? -0.025 : 0.018, aufschlagen: true),
            const SizedBox(height: 12),
            for (final k in bausteine)
              if (sitzung.hatText(k))
                LayoutBuilder(
                  builder: (context, box) {
                    final text = sitzung.text(k);
                    final stil = MPapierSchrift.erzaehler;
                    return Text(text, style: stil.copyWith(fontSize: ganzeWorteGroesse(context, text, stil, box.maxWidth, minimum: 15)));
                  },
                ),
          ],
        ),
      );

  /// Wer selbst kombiniert, findet hier statt der Restverdächtigen den Weg zum Bogen.
  Widget _selbst() => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          key: const ValueKey('resuemee-selbst'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MStempelZeile(sitzung.ui('ui.resuemee.fach_rest'), winkel: 0.018, aufschlagen: true),
            const SizedBox(height: 12),
            Text(oberflaeche.resuemee_selbst(sitzung.solo ? 'ja' : 'nein'), style: MPapierSchrift.erzaehler),
            if (sitzung.detektivAmGeraet) ...[
              const SizedBox(height: 12),
              ErmittlungsbogenKnopf(sitzung: sitzung, art: MKnopfArt.zweit),
            ],
          ],
        ),
      );

  /// Innenrand des Berichtsblatts: bei großer Schrift auf schmalem Gerät enger.
  double _blattRand(BuildContext context) => MediaQuery.textScalerOf(context).scale(1) > 1.5 && MediaQuery.sizeOf(context).width < 420 ? 14 : 22;

  /// Der Baustein mit diesem Präfix. Die Reihenfolge der Erzählerbausteine ist egal.
  List<String> _bausteinVon(String praefix) => [
        for (final k in sitzung.erzaehler)
          if (k.startsWith(praefix)) k,
      ].take(1).toList();

  String get _runde => sitzung.ui('ui.allgemein.runde', {'nr': '${sitzung.runde}'});

  /// Nach der letzten Runde folgt die Anklage.
  String get _weiterText => sitzung.runde == _letzteRunde ? sitzung.ui('ui.resuemee.zur_anklage') : sitzung.ui('ui.resuemee.naechste_runde');

  int get _letzteRunde => (sitzung.kanon.fall['runden'] as List).length;
}
