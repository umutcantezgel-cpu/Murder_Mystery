import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' show Wurf;

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart' show MGanzwortText;
import '../../stil/stil.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import 'einfluss_teile.dart' show EinflussFundZusatz;
import 'moment.dart' show EinflussDarstellung;
import 'zug_tafel.dart' show NachDemWurf, Wuerfelbuehne, Wurfwort;

L get _de => oberflaeche;

/// Der Fund nach einer Entscheidung (F4-BAUMEISTER-09, Master 7.7 und 7.10) als Filmszene über
/// der Karte. Was die Handlung zeigt, steht wortgleich im Kanon. Eine Person steht groß im Bild,
/// mit Name, Farbe und Rolle; dazu, ob ein Gast sie spielt. So erreicht das Wissen unbesetzter
/// Rollen den Detektiv über die Karte. Bei einer Stelle bleibt der Ort selbst zu sehen.
///
/// Oben links die Nummer des Beweisstücks (die Nummer der Entscheidung, in allen Pfaden gleich).
/// Kam der Fund durch einen [wurf], fallen zuerst die Würfel.
class FundKarte extends StatelessWidget {
  const FundKarte({super.key, required this.sitzung, required this.ziel, required this.funde, required this.onGelesen, this.wurf});

  final PartySitzung sitzung;
  final KartenZiel ziel;
  final List<Aufdeckung> funde;
  final VoidCallback onGelesen;
  final Wurf? wurf;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final person = ziel.person;
    final e = s.spiel.ermittlung.entscheidung(ziel.entscheidung);
    final nr = ((e.runde - 1) * 3 + e.nr).toString().padLeft(2, '0');
    final raum = s.kanon.graph.raeume[ziel.raum]!.anzeigename;
    final t = context.schrift;
    return FundSzene(
      marke: _de.abend2_beweisstueck(nr),
      sitzung: s,
      wurf: wurf,
      onGelesen: onGelesen,
      figur: person == null ? null : Gespraechsbuehne(sprecher: s.figurAussehen(person), farbe: s.figurFarbe(person)),
      kopf: person == null
          ? OrtZeile(name: ziel.name, unter: raum != ziel.name ? raum : null)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Bauchbinde(name: s.figurName(person), farbe: s.figurFarbe(person), dazu: s.figurTitel(person)),
                if (ziel.art == ZielArt.gegenstand) ...[const SizedBox(height: MMass.s8), Text(ziel.name, style: t.ueberschrift)],
                const SizedBox(height: MMass.s8),
                Text(
                  s.solo
                      ? s.ui('ui.solo.gast')
                      : s.besetzt.contains(person)
                          ? s.ui('ui.npc.besetzt', {'name': s.spielerName(person)})
                          : s.ui('ui.npc.unbesetzt'),
                  style: t.leise,
                ),
              ],
            ),
      saetze: [for (final f in funde) f.text],
      // „Dein Moment“ (Finale §3.4): Randnotizen, Ertappt, Lage der Befragung.
      dazu: s.zug?.id == ziel.entscheidung && s.zug?.einfluss != null
          ? EinflussFundZusatz(fund: s.zug!.einfluss!, ermittlung: s.spiel.ermittlung, darstellung: EinflussDarstellung.sitzung(s))
          : null,
    );
  }
}

/// Gerüst eines Funds: wer oder wo, dann groß, was sich gezeigt hat.
class FundSzene extends StatelessWidget {
  const FundSzene({super.key, required this.sitzung, required this.marke, required this.kopf, required this.saetze, required this.onGelesen, this.figur, this.dazu, this.wurf});

  final PartySitzung sitzung;
  final String marke;

  /// Name der Person oder des Orts.
  final Widget kopf;
  final List<String> saetze;
  final VoidCallback onGelesen;

  /// Wer im Bild steht; ohne sie ist der Ort das Bild und die Würfel fallen in seine Mitte.
  final Widget? figur;
  final Widget? dazu;
  final Wurf? wurf;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    final f = context.farben;
    final laenge = saetze.fold(0, (n, t) => n + t.length);
    // Ein kurzer Fund steht groß da, ein langer bleibt lesbar.
    final gross = laenge < 180 ? (breit ? 27.0 : 20.0) : laenge < 420 ? (breit ? 23.0 : 18.0) : (breit ? 20.0 : 17.0);
    final wuerfel = wurf == null ? null : Wuerfelbuehne(wurf: wurf, fund: sitzung.handfund, klein: figur != null);
    return MFilmszene(
      durchsichtig: true,
      marke: marke,
      textBreite: 940,
      figuren: figur == null && wuerfel == null ? null : Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [?figur, ?wuerfel]),
      aktionen: [MKnopf(text: sitzung.ui('ui.karte.gelesen'), onPressed: onGelesen)],
      text: NachDemWurf(
        wurf: wurf,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (wurf case final w?) ...[Wurfwort(sitzung: sitzung, wurf: w), const SizedBox(height: MMass.s16)],
            kopf,
            if (saetze.isNotEmpty) ...[
              const SizedBox(height: MMass.s16),
              Text(sitzung.ui('ui.karte.fund'), style: context.schrift.marke.copyWith(color: f.akzent)),
              const SizedBox(height: MMass.s8),
              for (final satz in saetze)
                Padding(
                  padding: const EdgeInsets.only(bottom: MMass.s12),
                  child: DecoratedBox(
                    decoration: BoxDecoration(border: Border(left: BorderSide(color: f.signal, width: 5))),
                    child: Padding(
                      padding: const EdgeInsets.only(left: MMass.s16),
                      child: Text(satz, style: context.schrift.erzaehler.copyWith(fontSize: gross, height: 1.36)),
                    ),
                  ),
                ),
            ],
            if (dazu case final d?) ...[const SizedBox(height: MMass.s8), d],
          ],
        ),
      ),
    );
  }
}

/// Name einer Stelle auf der Karte, darunter der Raum (auch für den Fund eines Abstechers).
class OrtZeile extends StatelessWidget {
  const OrtZeile({super.key, required this.name, this.unter});

  final String name;
  final String? unter;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          MGanzwortText(name, style: context.schrift.titel.copyWith(fontSize: MRahmen.doppelseite(context) ? 40 : 28)),
          if (unter != null) Text(unter!, style: context.schrift.leise),
        ],
      );
}
