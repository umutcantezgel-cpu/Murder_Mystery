import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../sitzung.dart';

/// Randgespräch mit einem Zeugen (M6) als Filmszene über der Karte: Die Figur
/// steht groß im Bild, dahinter bleibt der Ort zu sehen. Darunter der letzte
/// eigene Satz, die Antwort der Figur und die Haltungen als Antwortbalken; am
/// Ende „Gespräch beenden“. Alle Texte kommen aus `content/erzaehlung`.
class GespraechsSzene extends StatefulWidget {
  const GespraechsSzene({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<GespraechsSzene> createState() => _GespraechsSzeneState();
}

class _GespraechsSzeneState extends State<GespraechsSzene> {
  bool _spricht = false;

  PartySitzung get s => widget.sitzung;

  static IconData _icon(Haltung h) => switch (h) {
        Haltung.freundlich => Icons.waving_hand_rounded,
        Haltung.draengen => Icons.priority_high_rounded,
        Haltung.bluffen => Icons.theater_comedy_rounded,
        Haltung.vorlegen => Icons.description_rounded,
      };

  static String _name(L l, Haltung h) => switch (h) {
        Haltung.freundlich => l.gespraech_haltung_freundlich,
        Haltung.draengen => l.gespraech_haltung_draengen,
        Haltung.bluffen => l.gespraech_haltung_bluffen,
        Haltung.vorlegen => l.gespraech_haltung_vorlegen,
      };

  @override
  Widget build(BuildContext context) {
    final lauf = s.gespraech;
    if (lauf == null) return const SizedBox.shrink();
    final l = oberflaeche;
    final id = lauf.gespraech.figur;
    final figur = s.kanon.figur(id) ?? const <String, Object?>{};
    final schritt = lauf.verlauf.length;
    final vorher = schritt >= 2 ? lauf.verlauf[schritt - 2] : null;
    final jetzt = lauf.verlauf.last;
    final breit = MRahmen.doppelseite(context);
    return MFilmszene(
      key: const ValueKey('randgespraech'),
      durchsichtig: true,
      marke: l.gespraech_marke,
      textBreite: 940,
      figuren: Gespraechsbuehne(sprecher: s.figurAussehen(id), farbe: s.figurFarbe(id), stimmung: stimmungZu(jetzt.figur), spricht: _spricht),
      aktionen: [if (lauf.fertig) MKnopf(text: l.gespraech_beenden, icon: Icons.check_rounded, onPressed: s.randgespraechBeenden)],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Bauchbinde(name: figur['name'] as String? ?? id, farbe: s.figurFarbe(id), dazu: figur['roleTitle'] as String?),
          const SizedBox(height: MMass.s12),
          if (vorher?.detektiv case final satz?) ...[
            Text('${l.gespraech_ich}: $satz', style: context.schrift.text.copyWith(color: context.farben.akzentHell)),
            const SizedBox(height: MMass.s8),
          ],
          // Erzähler und Figur sprechen den Text; mit jeder Antwort den nächsten. Antippen zeigt alles.
          Gesprochenes(
            key: ValueKey('zeile-$schritt'),
            sitzung: s,
            kennung: lauf.kennung,
            text: jetzt.figur,
            groesse: breit ? 24 : 18,
            onSpricht: (an) {
              if (mounted && an != _spricht) setState(() => _spricht = an);
            },
          ),
          if (!lauf.fertig) ...[
            const SizedBox(height: MMass.s16),
            for (final (i, w) in lauf.wahlen.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s8),
                child: Antwortbalken(
                  nummer: i + 1,
                  haltung: _name(l, w.haltung),
                  icon: _icon(w.haltung),
                  text: w.text,
                  onTap: () {
                    Klang.instanz.spiele('blatt', laut: 0.6);
                    s.randgespraechWaehlen(w);
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }
}
