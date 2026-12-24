import 'package:flutter/material.dart';

import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'erzaehler_ausgabe.dart';
import 'gespraechsbuehne.dart';
import 'party_stil.dart';
import 'sitzung.dart';

/// Der Erzähler spricht über einem Bild, ein Baustein nach dem anderen: „Weiter“, ein Tipp auf das
/// Bild oder die Stimme schalten weiter. Nach dem letzten stehen die Knöpfe aus [danach] da.
///
/// Liegt der Text zugedeckt am Pult oder liest ein anderes Gerät vor, stehen sie sofort da.
class ErzaehlerSzene extends StatefulWidget {
  const ErzaehlerSzene({
    super.key,
    required this.sitzung,
    required this.kennungen,
    this.marke,
    this.titel,
    this.figuren,
    this.bild,
    this.kulisse = 1,
    this.hinweis,
    this.kopf,
    required this.danach,
    this.immer = const [],
    this.onEnde,
    this.dazu,
    this.durchsichtig = false,
  });

  final PartySitzung sitzung;
  final List<String> kennungen;
  final String? marke;
  final String? titel;

  /// Was über dem Text steht, je Baustein (ab 0).
  final Widget? Function(BuildContext context, int nr)? figuren;

  /// Das Bild zum Baustein mit dieser Kennung; `null`: die Kulisse.
  final Widget? Function(BuildContext context, String kennung)? bild;

  /// Erste Kulisse; jeder Baustein zeigt die nächste.
  final int kulisse;

  /// Steht über dem ersten Baustein ([ErstHinweis]).
  final Widget? hinweis;

  /// Steht direkt über dem Text eines Bausteins, etwa von wem er erzählt.
  final Widget? Function(BuildContext context, int nr)? kopf;

  /// Knöpfe nach dem letzten Baustein.
  final List<Widget> danach;

  /// Knöpfe, die vorher schon neben „Weiter“ stehen.
  final List<Widget> immer;

  /// Ein Tipp auf das letzte Bild, sofern er nichts beendet.
  final VoidCallback? onEnde;

  /// Steht unter dem letzten Text.
  final Widget? dazu;

  /// Über einer Karte statt vor einer Kulisse.
  final bool durchsichtig;

  @override
  State<ErzaehlerSzene> createState() => _ErzaehlerSzeneState();
}

class _ErzaehlerSzeneState extends State<ErzaehlerSzene> {
  int _nr = 0;

  PartySitzung get s => widget.sitzung;

  /// Erzählt ein Baustein von einer Person („npc.emine.1“), steht sie dazu im Bild.
  Widget? _person(String kennung) {
    final wer = kennung.split('.').where((t) => s.kanon.figur(t) != null).firstOrNull;
    return wer == null ? null : Gespraechsbuehne(sprecher: s.figurAussehen(wer), farbe: s.figurFarbe(wer), stimmung: stimmungZu(s.text(kennung)));
  }

  @override
  Widget build(BuildContext context) {
    final kennungen = [
      for (final k in widget.kennungen)
        if (s.hatText(k)) k,
    ];
    final offen = erzaehltextOffen(s) && kennungen.isNotEmpty;
    final nr = _nr.clamp(0, kennungen.isEmpty ? 0 : kennungen.length - 1);
    final letzter = !offen || nr >= kennungen.length - 1;
    void weiter() => setState(() => _nr = nr + 1);
    final figuren = widget.figuren?.call(context, nr) ?? (offen ? _person(kennungen[nr]) : null);
    return PartySzene(
      bild: kennungen.isEmpty ? null : widget.bild?.call(context, kennungen[nr]),
      kulisse: (widget.kulisse - 1 + nr) % 4 + 1,
      durchsichtig: widget.durchsichtig,
      marke: widget.marke,
      titel: widget.titel,
      figuren: figuren,
      onTippen: letzter ? widget.onEnde : weiter,
      aktionen: letzter
          ? widget.danach
          : [PartyKnopf(key: const ValueKey('erzaehler-weiter'), text: oberflaeche.einstimmung_weiter, icon: Icons.arrow_forward_rounded, onPressed: weiter), ...widget.immer],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (nr == 0) ?widget.hinweis,
          if (offen) ?widget.kopf?.call(context, nr),
          ErzaehlerFeld(sitzung: s, kennungen: offen ? kennungen : widget.kennungen, film: true, nur: offen ? nr : null, onBaustein: (i) => setState(() => _nr = i)),
          if (widget.dazu case final d? when letzter) ...[const SizedBox(height: MMass.s16), d],
        ],
      ),
    );
  }
}

/// Großer Schriftzug in der Mitte des Bilds, wie eine Titelkarte zwischen zwei Akten:
/// „Runde 1 von 3 / Das Alibi-Geflecht / 6:45 Uhr“.
class Titelkarte extends StatelessWidget {
  const Titelkarte({super.key, this.oben, required this.titel, this.unten});

  final String? oben;

  /// Der Titel als Text oder fertiger Schriftzug.
  final Widget titel;
  final String? unten;

  /// Titel in der Plakatschrift.
  static Widget schrift(BuildContext context, String text) => MGanzeWorte(
    text,
    textAlign: TextAlign.center,
    minimum: 24,
    stil: context.schrift.titel.copyWith(
      fontSize: MRahmen.doppelseite(context) ? 104 : 54,
      height: 0.98,
      shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 22)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    final klein = MRohSchrift.knopf.copyWith(
      fontSize: breit ? 26 : 18,
      letterSpacing: 2.4,
      color: context.farben.akzent,
      shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 14)],
    );
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s16, bottom: MFilmszene.ueberlappung),
      child: Center(
        child: LayoutBuilder(
          builder: (context, box) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: box.maxWidth,
              child: TweenAnimationBuilder<double>(
                duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                tween: Tween(begin: 0, end: 1),
                builder: (context, t, kind) => Opacity(
                  opacity: t,
                  child: Transform.scale(scale: 1.08 - 0.08 * t, child: kind),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (oben case final o?) ...[Text(o.toUpperCase(), textAlign: TextAlign.center, style: klein), const SizedBox(height: MMass.s8)],
                    titel,
                    if (unten case final u?) ...[const SizedBox(height: MMass.s12), Text(u.toUpperCase(), textAlign: TextAlign.center, style: klein)],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Titelkarte der laufenden Runde.
Widget rundenTitel(BuildContext context, PartySitzung s) => Titelkarte(
  oben: s.ui('ui.allgemein.runde', {'nr': '${s.runde}'}),
  titel: Titelkarte.schrift(context, s.rundenName),
  unten: s.ui('ui.allgemein.uhrzeit', {'uhrzeit': s.rundenUhrzeit}),
);
