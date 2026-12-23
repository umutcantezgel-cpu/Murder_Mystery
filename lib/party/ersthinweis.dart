import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../l10n/sprache.dart' show oberflaeche;
import '../meta/meta_store.dart';
import '../stil/stil.dart';

/// Die Stellen eines Abends, die beim ersten Mal ein Wort dazu brauchen. Der Name ist die Kennung
/// im gespeicherten Stand ([MetaStore.hinweisOffen]).
enum Ersthinweis {
  zuhoeren,
  fragen,
  gespraech,
  karte,
  wuerfel,
  wahl,
  resuemee,
  anklage,
  // Auf dem eigenen Handy eines Gastes (`lib/abend/online/`).
  gastRolle,
  gastVorlesen,
  gastGespraech,
  gastFragen,
  gastErmittlung,
  gastKarte,
  gastWahl,
  gastAnklage,
}

/// Schaltet die Hinweise für den Abend darunter ein. Ohne diesen Bereich (Entwicklerwege, Filme,
/// Bilder) bleibt jeder [ErstHinweis] leer.
class ErsthinweisBereich extends InheritedWidget {
  const ErsthinweisBereich({super.key, required this.stand, required super.child});

  final MetaStore stand;

  static MetaStore? von(BuildContext context) => context.getInheritedWidgetOfExactType<ErsthinweisBereich>()?.stand;

  @override
  bool updateShouldNotify(ErsthinweisBereich alt) => false;
}

/// Ein Notizzettel, der genau dort liegt, wo etwas zum ersten Mal vorkommt. Er hält nichts auf:
/// „Verstanden“ räumt ihn weg, und mit dem Abschnitt verschwindet er von selbst. Danach kommt er
/// nicht wieder, bis jemand die Hinweise für einen neuen Abend einschaltet.
class ErstHinweis extends StatefulWidget {
  const ErstHinweis(this.hinweis, {super.key, required this.solo, this.rand = EdgeInsets.zero, this.onVerstanden});

  final Ersthinweis hinweis;

  /// Solo spricht der Zettel eine Person an, sonst den Tisch.
  final bool solo;

  /// Abstand um den Zettel, nur solange er daliegt.
  final EdgeInsets rand;

  /// Nach „Verstanden“, falls der Bildschirm dem Zettel Platz gemacht hat.
  final VoidCallback? onVerstanden;

  @override
  State<ErstHinweis> createState() => _ErstHinweisState();
}

class _ErstHinweisState extends State<ErstHinweis> {
  late final MetaStore? _stand = ErsthinweisBereich.von(context);
  late bool _da = _stand?.hinweisOffen(widget.hinweis.name) ?? false;

  @override
  void initState() {
    super.initState();
    // Jetzt lesen: Beim Wegräumen ist der Weg nach oben schon gekappt.
    _da;
  }

  @override
  void dispose() {
    if (_da) _stand?.hinweisGelesen(widget.hinweis.name);
    super.dispose();
  }

  void _verstanden() {
    _stand?.hinweisGelesen(widget.hinweis.name);
    setState(() => _da = false);
    widget.onVerstanden?.call();
  }

  static (String, String) _text(L l, Ersthinweis h, String solo) => switch (h) {
        Ersthinweis.zuhoeren => (l.tipp_zuhoeren_titel, l.tipp_zuhoeren),
        Ersthinweis.fragen => (l.tipp_fragen_titel, l.tipp_fragen),
        Ersthinweis.gespraech => (l.tipp_gespraech_titel, l.tipp_gespraech),
        Ersthinweis.karte => (l.tipp_karte_titel, l.tipp_karte(solo)),
        Ersthinweis.wuerfel => (l.tipp_wuerfel_titel, l.tipp_wuerfel(solo)),
        Ersthinweis.wahl => (l.tipp_wahl_titel, l.tipp_wahl(solo)),
        Ersthinweis.resuemee => (l.tipp_resuemee_titel, l.tipp_resuemee(solo)),
        Ersthinweis.anklage => (l.tipp_anklage_titel, l.tipp_anklage(solo)),
        Ersthinweis.gastRolle => (l.tipp_gast_rolle_titel, l.tipp_gast_rolle),
        Ersthinweis.gastVorlesen => (l.tipp_gast_vorlesen_titel, l.tipp_gast_vorlesen),
        Ersthinweis.gastGespraech => (l.tipp_gast_gespraech_titel, l.tipp_gast_gespraech),
        Ersthinweis.gastFragen => (l.tipp_gast_fragen_titel, l.tipp_gast_fragen),
        Ersthinweis.gastErmittlung => (l.tipp_gast_ermittlung_titel, l.tipp_gast_ermittlung),
        Ersthinweis.gastKarte => (l.tipp_gast_karte_titel, l.tipp_gast_karte),
        Ersthinweis.gastWahl => (l.tipp_gast_wahl_titel, l.tipp_gast_wahl),
        Ersthinweis.gastAnklage => (l.tipp_gast_anklage_titel, l.tipp_gast_anklage),
      };

  @override
  Widget build(BuildContext context) {
    if (!_da) return const SizedBox.shrink();
    final l = Localizations.of<L>(context, L) ?? oberflaeche;
    final (titel, text) = _text(l, widget.hinweis, widget.solo ? 'ja' : 'nein');
    return Padding(
      padding: widget.rand,
      child: MBlatt(
        key: ValueKey('ersthinweis-${widget.hinweis.name}'),
        art: PapierArt.notiz,
        linien: false,
        klebestreifen: true,
        neigung: -0.004,
        samen: 200 + widget.hinweis.index,
        padding: const EdgeInsets.fromLTRB(18, 18, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            MGanzeWorte(titel, stil: MPapierSchrift.hand.copyWith(fontSize: 23, height: 1.15)),
            const SizedBox(height: MMass.s4),
            Text(text, style: MPapierSchrift.text.copyWith(fontSize: 15, height: 1.4)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _verstanden,
                style: TextButton.styleFrom(
                  foregroundColor: MRoh.stempelRot,
                  minimumSize: const Size(MMass.tippflaeche, MMass.tippflaeche),
                  textStyle: MPapierSchrift.maschine.copyWith(fontSize: 15),
                ),
                child: Text(l.tipp_verstanden),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
