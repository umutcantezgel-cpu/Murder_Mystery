import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'aufnahmen.dart';
import 'klang.dart';

/// Geräusche, die etwas erzählen und die niemand sieht. Für sie gibt es auf
/// Wunsch eine Zeile Text (ARB `klangtext`): Wer nicht hört oder ohne Ton
/// spielt, erfährt trotzdem, dass die Turmuhr schlägt. Was der Bildschirm
/// ohnehin zeigt (Knöpfe, Karten, Würfel), steht nicht dabei.
const klangtexte = {
  'donner', 'klopfen', 'telefon', 'turmglocke', 'streichholz', 'wecker',
  // Laute aus der Ferne (`fernNamen`).
  'fern_kauz', 'fern_hund', 'fern_knarz', 'fern_schritte', 'fern_tuer', 'fern_kette', 'fern_laden', 'fern_heizung', 'fern_auto', 'fern_bahn', 'fern_pfiff', 'fern_weiche',
  'fern_windspiel', 'fern_kamel', 'fern_gueterzug', 'fern_brandung', 'fern_palme', 'fern_seil', 'fern_eis', 'fern_turm', 'fern_pfau', 'fern_gondel',
  // Wen man hört, bevor man ihn sieht (`Klangquellen`), je Begegnung einmal.
  'quelle_geige', 'quelle_fegen', 'quelle_kasper', 'quelle_walzerschritte', 'quelle_kinder', 'quelle_tippen', 'quelle_gans', 'quelle_klavier', 'quelle_klaviertief', 'quelle_schnarchen',
  'quelle_bleche', 'quelle_viertakt', 'quelle_schluesselbein', 'quelle_radiokind', 'quelle_brummer', 'quelle_summen', 'quelle_hauskonzert', 'quelle_fahrstuhl',
  'quelle_foyer', 'quelle_huestuhr', 'quelle_naehmaschine', 'quelle_rohrklopfen', 'quelle_hoererpendelt',
  'quelle_einzeltoene', 'quelle_marcyszimmer', 'quelle_rohrwand',
  'quelle_vermittlung', 'quelle_notstrom', 'quelle_schlafradio', 'quelle_rositippt',
  'quelle_gemurmel_paar', 'quelle_gemurmel_frauen', 'quelle_gemurmel_maenner',
  // Womit sich jemand im Verhör verrät.
  'regung_stuhl', 'regung_stoff', 'regung_finger', 'regung_ring', 'regung_fuss', 'regung_glas', 'regung_uhr', 'regung_geschirr', 'regung_seide', 'regung_taste', 'regung_schere', 'regung_gans', 'regung_summen', 'regung_stoppuhr',
};

/// Liegt über der ganzen App und zeigt die letzte Zeile aus [Klang.zuLesen]
/// für ein paar Sekunden am unteren Rand. Nimmt keine Berührung an.
class KlangUntertitel extends StatefulWidget {
  const KlangUntertitel({super.key, required this.child});

  final Widget child;

  @override
  State<KlangUntertitel> createState() => _KlangUntertitelState();
}

class _KlangUntertitelState extends State<KlangUntertitel> {
  Timer? _uhr;
  String? _name;

  @override
  void initState() {
    super.initState();
    Klang.instanz.zuLesen.addListener(_folge);
  }

  @override
  void dispose() {
    Klang.instanz.zuLesen.removeListener(_folge);
    _uhr?.cancel();
    super.dispose();
  }

  void _folge() {
    final neu = Klang.instanz.zuLesen.value?.name;
    if (neu == null) return;
    _uhr?.cancel();
    _uhr = Timer(const Duration(milliseconds: 3600), () => setState(() => _name = null));
    if (neu != _name) setState(() => _name = neu);
  }

  @override
  Widget build(BuildContext context) {
    final name = _name;
    // Über der App gibt es noch keine Übersetzung: Sie spricht wie die Stimmen.
    final text = name == null ? '' : lookupL(Locale(Aufnahmen.instanz.sprache)).klangtext(name);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          Positioned(
            left: MMass.s16,
            right: MMass.s16,
            bottom: MediaQuery.paddingOf(context).bottom + 92,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Center(
                  child: AnimatedSwitcher(
                    layoutBuilder: mBlendstapel,
                    duration: const Duration(milliseconds: 260),
                    child: text.isEmpty
                        ? const SizedBox.shrink()
                        : DecoratedBox(
                            key: ValueKey(name),
                            decoration: BoxDecoration(
                              color: const Color(0xD9100D12),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: MRoh.karteikarte.withValues(alpha: 0.25)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              child: Text(
                                '[ $text ]',
                                textAlign: TextAlign.center,
                                style: MPapierSchrift.maschine.copyWith(color: MRoh.karteikarte, decoration: TextDecoration.none),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Zeile in den Toneinstellungen: Geräusche als Text zeigen.
class KlangtextSchalter extends StatelessWidget {
  const KlangtextSchalter({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final k = Klang.instanz;
    return ValueListenableBuilder(
      valueListenable: k.alsText,
      builder: (context, an, _) => MSchalterZeile(
        text: l.ton_als_text,
        wert: an,
        onChanged: (w) => unawaited(k.setzeAlsText(w)),
        semantik: l.ton_als_text,
        symbolAn: Icons.closed_caption_rounded,
        symbolAus: Icons.closed_caption_disabled_rounded,
      ),
    );
  }
}
