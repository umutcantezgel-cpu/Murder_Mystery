import 'package:flutter/material.dart';

import '../../detektei/filmplakat.dart' show MAktentitel;
import '../../stil/stil.dart';
import '../diashow_ansicht.dart';
import '../einleitungsbilder.dart';
import '../erzaehler_ausgabe.dart';
import '../erzaehler_szene.dart';
import '../party_stil.dart';
import '../sitzung.dart';

/// Intro (Phase intro, Master 7.6 Schritt 4) als Vorspann: Ein Bild füllt die
/// Seite, darunter läuft die Erzählung Baustein für Baustein als Untertitel,
/// mit den drei Lacher-Rückblicken. Der letzte Knopf führt in die erste Runde.
///
/// Zu jedem Abschnitt gehört ein Bild aus der Spielwelt ([DiashowAnsicht]): aus
/// der Diashow der Akte (`diashow.json`, Langer Abend M4) oder, wo der Text dafür
/// zu lang ist, aus [einleitungsbilder]. Ohne beides wechselt die Kulisse der Akte. „Weiter“, ein Tipp auf das Bild oder die Stimme schalten
/// Bild und Text zusammen weiter.
///
/// Liest ein anderes Gerät vor (der Erzähler am eigenen Handy, online ein
/// anderer Sitz), steht unter dem Bild nur, wer vorliest. Weiterschalten darf
/// nur, wer leitet ([PartySitzung.diaSteuerbar]); online sehen alle Geräte
/// dasselbe Bild.
class IntroBildschirm extends StatelessWidget {
  const IntroBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: sitzung, builder: (context, _) => sitzung.diashow == null ? _vorspann() : _mitDiashow(context));

  Widget _beginnen({required bool haupt}) => PartyKnopf(text: sitzung.ui('ui.intro.weiter'), haupt: haupt, onPressed: sitzung.kannWeiter ? sitzung.weiter : null);

  Widget _vorspann() => ErzaehlerSzene(
        sitzung: sitzung,
        kennungen: sitzung.erzaehler,
        bild: (context, k) => einleitungsbild(sitzung.daten, k, detektiv: sitzung.einstellungen.detektiv),
        // Über dem ersten Bild steht der Schriftzug der Akte.
        figuren: (context, nr) => nr > 0
            ? null
            : Titelkarte(
                titel: MAktentitel(akte: sitzung.daten.fall, titel: sitzung.kanon.fall['titel'] as String? ?? '', groesse: MRahmen.doppelseite(context) ? 120 : 62, zentriert: true),
                unten: sitzung.ui('ui.intro.titel'),
              ),
        danach: [_beginnen(haupt: true)],
        immer: [_beginnen(haupt: false)],
      );

  Widget _mitDiashow(BuildContext context) {
    final s = sitzung;
    final show = s.diashow!;
    final n = show.dias.length;
    final nr = s.dia.clamp(0, n - 1);
    final kennungen = s.erzaehler;
    // Der Baustein zum Bild: Die Diashow hat je Abschnitt des Intros genau ein Bild.
    final zumBild = kennungen.indexWhere((k) => show.nrFuer(k) == nr);
    final letztes = nr >= n - 1;
    final beschriftung = s.ui('ui.intro.bild', {'nr': '${nr + 1}', 'anzahl': '$n'});
    final naechstes = !letztes && s.diaSteuerbar ? () => s.diaSetzen(nr + 1) : null;
    return PartySzene(
      bild: DiashowAnsicht(key: const ValueKey('intro-diashow'), daten: s.daten, nr: nr, abzug: false, detektiv: s.einstellungen.detektiv, beschriftung: beschriftung),
      marke: beschriftung,
      titel: s.ui('ui.intro.titel'),
      onTippen: naechstes,
      aktionen: [
        if (!letztes) PartyKnopf(key: const ValueKey('dia-naechstes'), text: s.ui('ui.intro.naechstes'), icon: Icons.arrow_forward_rounded, onPressed: naechstes),
        _beginnen(haupt: letztes),
      ],
      // Liest ein anderes Gerät vor, zeigt das Feld nur, wer liest; sonst den Baustein zum Bild.
      text: s.istVorleser
          ? ErzaehlerFeld(
              sitzung: s,
              kennungen: kennungen,
              film: true,
              nur: zumBild < 0 ? null : zumBild,
              onBaustein: (i) {
                final d = show.nrFuer(kennungen[i]);
                if (d != null) s.diaSetzen(d);
              },
            )
          : ErzaehlerFeld(sitzung: s, kennungen: kennungen, film: true),
    );
  }
}
