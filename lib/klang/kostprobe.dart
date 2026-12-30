import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

import '../geraet/stimmlager.dart' show WartetAufStimmen;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'aufnahmen.dart';
import 'klang.dart';
import 'klang_knopf.dart';
import 'regie.dart';

/// Je Akte ein kurzes Hörspiel aus dem, was für den Abend ohnehin da ist: ein
/// Geräusch (`donner`), eine Pause in Sekunden (`0.8`) oder die Aufnahme eines
/// Bausteins (`intro.start`). Erzählt wird nur der Anfang des Abends, keine
/// Spur und kein Verdacht.
const Map<String, List<String>> kostproben = {
  'schlosskeller': ['intro.start', '0.6', 'tuer', 'intro.ausfall', '1', 'gespraech.enes.damir_erstes.a', 'gespraech.enes.damir_erstes.vertraut', '0.6', 'gespraech.meryem.hana_erstes.vertraut'],
  'gewoelbe': ['intro.start', '1', 'gespraech.dino.dino_erstes.a', 'gespraech.zofia.zofia_erstes.vertraut'],
  'ravensmoor': ['donner', 'intro.start', '1', 'gespraech.gaertner.silas_erstes.a', '0.4', 'gespraech.zofe.tilly_erstes.a', 'gespraech.zofe.tilly_erstes.vertraut', '0.5', 'gespraech.anwalt.crane_erstes.vertraut'],
  'nachtexpress': ['intro.start', '1', 'gespraech.conductor.huber_erstes.a', 'gespraech.conductor.huber_erstes.vertraut'],
  'blue_palm': ['donner', 'intro.start', '1', 'telefon', '1.2', 'gespraech.toby.toby_erstes.a', 'gespraech.toby.toby_erstes.vertraut', '0.5', 'gespraech.gus.gus_erstes.a'],
  'sendeschluss': ['intro.start', '0.5', 'intro.leiche', '1', 'klopfen', '0.5', 'gespraech.poldi.poldi_erstes.a', 'gespraech.hedda.hedda_erstes.a', 'gespraech.hedda.hedda_erstes.vertraut'],
  'abendfrieden': ['intro.start', '0.4', 'glocke', 'intro.glocke', '1', 'gespraech.hilde.hilde_erstes.a', 'gespraech.tarek.tarek_erstes.a', 'gespraech.walter.walter_erstes.vertraut'],
  'siegel': ['intro.start', '0.4', 'intro.tuer', '1', 'gespraech.nadia.nadia_erstes.a', 'gespraech.pip.pip_erstes.a', 'gespraech.pip.pip_erstes.vertraut'],
  'zartbitter': ['intro.start', '0.5', 'intro.boden', '1', 'gespraech.balduin.balduin_erstes.a', '0.4', 'gespraech.finchen.finchen_erstes.a', 'gespraech.florentin.florentin_erstes.vertraut'],
  'maskenball': ['intro.start', '1', 'gespraech.eusebio.eusebio_erstes.a', '0.3', 'gespraech.eusebio.eusebio_erstes.warm', '0.6', 'gespraech.bettina.bettina_erstes.a', '0.4', 'gespraech.aurora.aurora_erstes.a'],
};

/// Knopf auf dem Deckblatt einer Akte: spielt ihre Kostprobe über der Musik der
/// Akte ([AktenMusik]), mit ihrer Atmosphäre. Ein zweiter Tipp oder das
/// Verlassen der Seite hält an. Fehlt eine Aufnahme (andere Sprache) oder ist
/// der Ton aus, gibt es den Knopf nicht.
class KostprobeKnopf extends StatefulWidget {
  const KostprobeKnopf({super.key, required this.akte});

  final String akte;

  /// Gibt es zu [akte] eine vollständige Kostprobe in der Sprache der App?
  static bool gibtEs(String akte) =>
      kostproben[akte]?.every((w) => double.tryParse(w) != null || geraeuschNamen.containsKey(w) || Aufnahmen.instanz.vorhanden(akte, w) != null) ?? false;

  @override
  State<KostprobeKnopf> createState() => _KostprobeKnopfState();
}

class _KostprobeKnopfState extends State<KostprobeKnopf> with WartetAufStimmen {
  @override
  bool get stimmenDa => KostprobeKnopf.gibtEs(widget.akte);

  bool _laeuft = false;

  @override
  void initState() {
    super.initState();
    Aufnahmen.instanz.zuerst(widget.akte, kostproben[widget.akte] ?? const []);
  }

  /// Zählt die Vorstellungen; eine neue Nummer beendet die alte.
  int _nummer = 0;

  Future<void> _spiele() async {
    final nummer = ++_nummer;
    final k = Klang.instanz;
    setState(() => _laeuft = true);
    k.trotzStumm(this, true);
    if (await k.wirdBereit() && nummer == _nummer) {
      k.atmosphaereSpielen(akteKlang[widget.akte]?.atmosphaere);
      await _warte(0.8);
      for (final wort in kostproben[widget.akte]!) {
        if (nummer != _nummer) return;
        final pause = double.tryParse(wort);
        if (pause != null) {
          await _warte(pause);
        } else if (geraeuschNamen.containsKey(wort)) {
          k.spiele(wort, laut: 0.8);
          await _warte(0.7);
        } else {
          k.stimmeSpricht(true);
          final ganz = await k.sprichAufnahme(Aufnahmen.instanz.vorhanden(widget.akte, wort)!);
          if (nummer != _nummer) return;
          k.stimmeSpricht(false);
          // Etwas anderes hat das Wort ergriffen.
          if (!ganz) break;
          await _warte(0.4);
        }
      }
    }
    if (nummer == _nummer) _halt(still: false);
  }

  Future<void> _warte(double sekunden) => Future<void>.delayed(Duration(milliseconds: (sekunden * 1000).round()));

  void _halt({bool still = true}) {
    _nummer++;
    if (still) Klang.instanz.aufnahmeStopp();
    Klang.instanz
      ..trotzStumm(this, false)
      ..stimmeSpricht(false)
      ..atmosphaereSpielen(null);
    if (mounted) setState(() => _laeuft = false);
  }

  @override
  void didUpdateWidget(KostprobeKnopf alt) {
    super.didUpdateWidget(alt);
    if (alt.akte != widget.akte && _laeuft) scheduleMicrotask(_halt);
  }

  @override
  void dispose() {
    if (_laeuft) {
      _nummer++;
      Klang.instanz
        ..trotzStumm(this, false)
        ..aufnahmeStopp()
        ..stimmeSpricht(false)
        ..atmosphaereSpielen(null);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: Klang.instanz.an,
        builder: (context, an, _) {
          if (!an || !KostprobeKnopf.gibtEs(widget.akte)) return const SizedBox.shrink();
          final l = L.of(context);
          return Padding(
            padding: const EdgeInsets.only(top: MMass.s12),
            child: KlangKnopf(
              bild: _laeuft ? Icons.stop_rounded : Icons.headphones_rounded,
              text: _laeuft ? l.aussage_halt : l.kostprobe_hoeren,
              onPressed: _laeuft ? _halt : () => unawaited(_spiele()),
            ),
          );
        },
      );
}
