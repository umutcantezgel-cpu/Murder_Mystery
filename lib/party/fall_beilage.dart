import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;

import '../detektei/filmplakat.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'sitzung.dart';

/// Beilage der linken Spalte am breiten Bildschirm: der Schriftzug der Akte und das Programm der
/// Nacht. Was vorbei ist, trägt einen Haken; die aktuelle Station steht groß auf dem Signalton.
///
/// Zeigt nur, was am Tisch ohnehin alle wissen: nie Funde, Rollen oder den Täter.
class FallBeilage extends StatelessWidget {
  const FallBeilage({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => ListenableBuilder(
      listenable: sitzung,
      builder: (context, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: box.maxWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Bei wenig Höhe bleibt nur das Programm.
              if (box.maxHeight >= 380) ...[
                ExcludeSemantics(
                  child: MAktentitel(akte: sitzung.daten.fall, titel: sitzung.kanon.fall['titel'] as String? ?? '', groesse: 34, fugen: false),
                ),
                const SizedBox(height: MMass.s16),
              ],
              _Verlauf(phase: sitzung.phase, runde: sitzung.runde),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Verlauf extends StatelessWidget {
  const _Verlauf({required this.phase, required this.runde});

  final PartyPhase phase;
  final int runde;

  /// Platz der aktuellen Station in der Liste.
  int get _jetzt => switch (phase) {
    PartyPhase.titel || PartyPhase.einrichtung || PartyPhase.rollen => 0,
    PartyPhase.intro => 1,
    PartyPhase.gespraeche || PartyPhase.entscheidungen || PartyPhase.gruppenwahl || PartyPhase.bonus || PartyPhase.resuemee => 1 + runde.clamp(1, 3),
    PartyPhase.anklage || PartyPhase.finale => 5,
    PartyPhase.aufloesung => 6,
    // Alles abgehakt.
    PartyPhase.ende => 7,
  };

  List<String> stationen(L l) => [l.verlauf_rollen, l.verlauf_auftakt, for (var r = 1; r <= 3; r++) l.verlauf_runde(r), l.verlauf_anklage, l.verlauf_aufloesung];

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final stationen = this.stationen(l);
    final jetzt = _jetzt;
    return Semantics(
      container: true,
      label: l.verlauf_titel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, name) in stationen.indexed)
            if (i == jetzt)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: DecoratedBox(
                  decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 12)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 5, 28, 6),
                    child: Text(name.toUpperCase(), style: MRohSchrift.knopf.copyWith(fontSize: 24, color: f.signalAuf)),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 30,
                      child: i < jetzt
                          ? Icon(Icons.check_rounded, size: 19, color: f.akzent)
                          : Center(child: Container(width: 6, height: 6, color: Colors.white.withValues(alpha: 0.4))),
                    ),
                    Text(name.toUpperCase(), style: MRohSchrift.knopf.copyWith(fontSize: 18, color: i < jetzt ? f.papierLeise : f.papier.withValues(alpha: 0.72))),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// Der Verlauf der Nacht als schmaler Filmstreifen, für Szenen ohne linke Spalte und fürs Handy:
/// je Station ein schräges Feld, die aktuelle breit mit ihrem Namen.
class VerlaufStreifen extends StatelessWidget {
  const VerlaufStreifen({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: sitzung,
        builder: (context, _) {
          final l = oberflaeche;
          final f = MFarben.von(context);
          final breit = MRahmen.doppelseite(context);
          final verlauf = _Verlauf(phase: sitzung.phase, runde: sitzung.runde);
          final namen = verlauf.stationen(l), jetzt = verlauf._jetzt;
          Widget feld(int i) => DecoratedBox(
                decoration: ShapeDecoration(color: i < jetzt ? f.akzent : Colors.white.withValues(alpha: 0.26), shape: const MSchraege(schraege: 5, links: true)),
                child: SizedBox(height: 7, width: breit ? 34 : null),
              );
          final felder = [
            for (var i = 0; i < namen.length; i++)
              if (i == jetzt)
                DecoratedBox(
                  decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 9, links: true)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 3),
                    child: Text(namen[i].toUpperCase(), maxLines: 1, style: MRohSchrift.knopf.copyWith(fontSize: breit ? 18 : 14, color: f.signalAuf)),
                  ),
                )
              else
                breit ? feld(i) : Expanded(child: feld(i)),
          ];
          return Semantics(
            container: true,
            label: '${l.verlauf_titel}: ${jetzt < namen.length ? namen[jetzt] : namen.last}',
            excludeSemantics: true,
            child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: Row(mainAxisSize: breit ? MainAxisSize.min : MainAxisSize.max, spacing: 4, children: felder)),
          );
        },
      );
}
