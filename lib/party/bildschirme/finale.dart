import 'package:flutter/material.dart';

import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart';
import '../aufloesungsblatt.dart';
import '../erzaehler_ausgabe.dart';
import '../party_stil.dart';
import '../rueckblende_ansicht.dart';
import '../rueckblendebilder.dart';
import '../sitzung.dart';

/// Finale mit Rückblende (Master 7.6, Schritt 7), ein Bild je Baustein des
/// Erzählers: zuerst das Urteil mit dem Namen des Endes, das erst nach der
/// Anklage feststeht, groß neben der angeklagten Person. Dann füllt die
/// Rückblende die ganze Seite: der Zeitraffer der Tat, bei einer Akte ohne
/// Simulation Bilder aus der Spielwelt ([RueckblendeBilder]).
class FinaleBildschirm extends StatefulWidget {
  const FinaleBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<FinaleBildschirm> createState() => _FinaleBildschirmState();
}

class _FinaleBildschirmState extends State<FinaleBildschirm> {
  int _nr = 0;

  /// Dasselbe Feld in jedem Bild, damit die Stimme beim Wechsel nicht neu ansetzt.
  final _feld = GlobalKey();

  PartySitzung get s => widget.sitzung;

  late final _bilder = rueckblendebilder(s.daten, s.pfad);

  /// Das Bild der Rückblende, das gerade läuft: Sein Absatz steht hell im Text.
  final _bild = ValueNotifier(0);

  @override
  void dispose() {
    _bild.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kennungen = [for (final k in s.erzaehler) if (s.hatText(k)) k];
    final nr = _nr.clamp(0, kennungen.isEmpty ? 0 : kennungen.length - 1);
    final letzter = nr >= kennungen.length - 1;
    void weiter() => setState(() => _nr = nr + 1);
    final knopf = letzter
        ? MKnopf(text: s.ui('ui.allgemein.weiter'), onPressed: s.kannWeiter ? s.weiter : null)
        : PartyKnopf(key: const ValueKey('erzaehler-weiter'), text: oberflaeche.einstimmung_weiter, icon: Icons.arrow_forward_rounded, onPressed: weiter);
    final film = kennungen.isNotEmpty && kennungen[nr] == 'rueckblende.${s.pfad}';
    final absaetze = film && _bilder != null ? rueckblendeAbsaetze(s.daten, s.pfad, s.text(kennungen[nr])) : null;
    // Ein Feld für alle Bausteine: Die Stimme liest durch und schaltet die Bilder weiter.
    final text = ErzaehlerFeld(
      key: _feld,
      sitzung: s,
      kennungen: kennungen,
      film: true,
      spalte: film && (_bilder != null || s.hatRueckblende),
      absaetze: absaetze,
      absatz: _bild,
      nur: nr,
      onBaustein: (i) => setState(() => _nr = i),
    );
    if (film) {
      // Am PC läuft der Film groß neben dem Text, seine Bedienung liegt unten darauf.
      final daneben = MRahmen.doppelseite(context);
      Widget rahmen(BuildContext context, Widget? bild, Widget? bedienung) => PartySzene(
            bild: bild,
            kulisse: 4,
            marke: s.ui('ui.finale.marke'),
            titel: s.ui('ui.finale.rueckblende'),
            figurenTippbar: true,
            bildDaneben: true,
            figuren: bedienung == null
                ? null
                : Align(alignment: Alignment.bottomCenter, child: Padding(padding: EdgeInsets.only(bottom: daneben ? 0 : MFilmszene.ueberlappung - 24), child: bedienung)),
            textBreite: 980,
            aktionen: [knopf],
            text: text,
          );
      if (_bilder case final show?) return RueckblendeBilder(daten: s.daten, show: show, absaetze: absaetze, onBild: (i) => _bild.value = i, rahmen: rahmen);
      if (s.hatRueckblende) return RueckblendeAnsicht(sitzung: s, rahmen: rahmen);
      return rahmen(context, null, null);
    }
    return PartySzene(
      kulisse: 4,
      marke: s.ui('ui.finale.marke'),
      figuren: _Urteil(sitzung: s),
      onTippen: letzter ? null : weiter,
      textBreite: 980,
      aktionen: [knopf],
      text: text,
    );
  }
}

/// Die angeklagte Person im Licht, daneben der Name des Endes und das Urteil.
class _Urteil extends StatelessWidget {
  const _Urteil({required this.sitzung});

  final PartySitzung sitzung;

  @override
  Widget build(BuildContext context) {
    final s = sitzung, ende = s.ende;
    final breit = MRahmen.doppelseite(context);
    final wer = s.angeklagt ?? s.pfad;
    final titel = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: breit ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Urteilsbalken(text: ende.richtig ? oberflaeche.verdict_stamp_solid : oberflaeche.verdict_stamp_wrong, gut: ende.richtig, groesse: breit ? 34 : 22),
        SizedBox(height: breit ? MMass.s16 : MMass.s8),
        MGanzeWorte(
          ende.name,
          textAlign: breit ? TextAlign.start : TextAlign.center,
          minimum: 24,
          stil: context.schrift.titel.copyWith(fontSize: breit ? 92 : 44, height: 0.98, shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 22)]),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        Widget bueste(double g) => ExcludeSemantics(
              child: LebendesPortrait(
                look: s.figurAussehen(wer),
                size: g,
                stimmung: ende.richtig ? PortraitStimmung.erschrocken : PortraitStimmung.traurig,
                kante: s.figurFarbe(wer),
                accent: s.figurFarbe(wer),
              ),
            );
        if (breit) {
          final g = box.maxHeight.clamp(80.0, 640.0);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(width: (g * 0.86).clamp(0.0, box.maxWidth * 0.42), height: g, child: OverflowBox(minWidth: 0, minHeight: 0, maxWidth: g, maxHeight: g, alignment: Alignment.bottomCenter, child: bueste(g))),
              const SizedBox(width: MMass.s32),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: MMass.s16, bottom: MFilmszene.ueberlappung),
                  child: Align(alignment: Alignment.centerLeft, child: LayoutBuilder(builder: (context, frei) => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: SizedBox(width: frei.maxWidth, child: titel)))),
                ),
              ),
            ],
          );
        }
        // Handy: oben der Titel, darunter die Büste, die hinter den Text reicht.
        return Column(
          children: [
            const SizedBox(height: MMass.s8),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.45),
              child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: box.maxWidth, child: titel)),
            ),
            Expanded(child: LayoutBuilder(builder: (context, rest) => Align(alignment: Alignment.bottomCenter, child: bueste(rest.maxHeight.clamp(40.0, box.maxWidth))))),
          ],
        );
      },
    );
  }
}
