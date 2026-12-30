import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../stil/stil.dart';
import 'daten.dart';
import 'dia_spiel.dart';
import 'diashow_ansicht.dart';

/// Die Einstimmung als Bilderbuch (PC und Fernseher): Zu jedem Kapitel der
/// Vorgeschichte und jeder Vorstellung gehört ein Bild aus der Spielwelt,
/// gerendert wie die Diashow zur Einleitung ([DiashowAnsicht]).
///
/// Die Regie steht hier und nicht bei den Inhalten der Akte: Sie trägt keinen
/// Text und gehört nicht in deren Prüfsumme. Kein Bild gibt einen Hinweis (R15):
/// Die Kamera schaut nie an einen Ort, an dem etwas zu finden ist
/// ([diaSperren]), und im Kapitel stehen nur Personen, die sein Text nennt.
/// Wächter: `test/party_widgets/einstimmungsbilder_test.dart`.

/// Ein Kapitelbild: Ort der Kamera, Zoom, Fahrt, Personen mit dem, was sie tun (die erste steht
/// am Ort des Bildes). [frueher] tönt es wie eine Erinnerung.
typedef _Bild = ({String ort, double zoom, DiaFahrt fahrt, Map<String, DiaRolle> wer, bool frueher});

_Bild _b(String ort, double zoom, DiaFahrt fahrt, [Map<String, DiaRolle> wer = const {}, bool frueher = false]) =>
    (ort: ort, zoom: zoom, fahrt: fahrt, wer: wer, frueher: frueher);

const _heran = DiaFahrt.heran, _zurueck = DiaFahrt.zurueck, _schwenk = DiaFahrt.schwenk;

/// Je Akte: der Ort der Vorstellungsrunde und die Bilder der Vorgeschichte.
final Map<String, ({String runde, double zoom, Map<String, _Bild> kapitel})> _akten = {
  'schlosskeller': (
    runde: 'saalmitte',
    zoom: 1.6,
    kapitel: {
      'schloss': _b('west_tafel_sued', 1.2, _heran),
      'schneider': _b('im_windfang', 1.8, _heran, {'schneider': DiaRolle.kommt(['bueckt', 'verschraenkt', 'umsehen'])}),
      'clique': _b('ost_tafel_west', 1.8, _heran, {'ahmet': DiaRolle.steht(['reden', 'lachen']), 'fatma': DiaRolle.steht(['lachen', 'zuhoeren']), 'olli': DiaRolle.kommt(['lachen', 'reden']), 'can': DiaRolle.steht(['foto', 'lachen'])}, true),
      'eigenarten': _b('ost_tafel_kopf', 1.35, _schwenk),
      'einladung': _b('am_rechten_buffet', 1.9, _heran, {'fatma': DiaRolle.kommt(['notiz', 'geben'])}, true),
      'keller': _b('durchgang_mitte', 1.35, _zurueck, {'ahmet': DiaRolle.kommt(['umsehen', 'winken'])}),
      'heute': _b('ost_eingang', 1.65, _heran, {'olli': DiaRolle.kommt(['winken', 'reden']), 'can': DiaRolle.steht(['foto', 'lachen'])}),
    },
  ),
  'gewoelbe': (
    runde: 'geburtstagsplatz',
    zoom: 1.6,
    kapitel: {
      'berg': _b('vor_torhaus', 1.2, _heran),
      'wart': _b('am_brunnen', 1.8, _heran, {'burgwart': DiaRolle.kommt(['geben', 'umsehen'], zu: DiaRolle.moebel)}),
      'spuk': _b('am_kellerhals', 1.5, _schwenk, {'burgwart': DiaRolle.steht(['umsehen', 'verschraenkt', 'winken'])}),
      'freunde': _b('platz_merle', 1.65, _heran, {'adnan': DiaRolle.steht(['geben', 'zuhoeren']), 'rojda': DiaRolle.steht(['lachen', 'zuhoeren']), 'merle': DiaRolle.steht(['reden', 'zuhoeren']), 'jonas': DiaRolle.kommt(['notiz', 'uhr'])}, true),
      'plan': _b('an_der_bank', 1.8, _zurueck, {'adnan': DiaRolle.steht(['reden', 'verschraenkt']), 'jonas': DiaRolle.kommt(['hurra', 'reden'])}, true),
      'liste': _b('platz_adnan', 1.5, _schwenk, {'adnan': DiaRolle.kommt(['lachen', 'zuhoeren']), 'rojda': DiaRolle.steht(['reden', 'lachen']), 'merle': DiaRolle.steht(['zuhoeren', 'reden']), 'jonas': DiaRolle.steht(['notiz', 'uhr'])}, true),
      'heute': _b('an_der_hoftuer', 1.5, _heran, {'jonas': DiaRolle.steht(['uhr', 'winken'], zu: ''), 'adnan': DiaRolle.kommt(['bueckt', 'umsehen']), 'merle': DiaRolle.steht(['umsehen', 'reden']), 'rojda': DiaRolle.steht(['zuhoeren', 'lachen'])}),
    },
  ),
  'ravensmoor': (
    runde: 'treffpunkt_salon',
    zoom: 1.6,
    kapitel: {
      'moor': _b('an_der_statue', 1.2, _heran),
      'haus': _b('am_treppenaufgang', 1.5, _schwenk, {'butler': DiaRolle.kommt(['umsehen', 'zuhoeren'], tempo: 1.2)}),
      'lord': _b('am_lesesessel', 1.9, _heran, {'edmund': DiaRolle.steht(['zeitung', 'zuhoeren'])}),
      'tafel': _b('an_der_anrichte', 1.5, _heran, {'witwe': DiaRolle.steht(['lachen', 'zuhoeren']), 'neffe': DiaRolle.kommt(['winken', 'reden']), 'aerztin': DiaRolle.steht(['tasse', 'zuhoeren'])}),
      'tage': _b('bei_witwe', 1.65, _schwenk, {'witwe': DiaRolle.steht(['notiz', 'umsehen']), 'neffe': DiaRolle.steht(['umsehen', 'lachen']), 'butler': DiaRolle.kommt(['geben', 'zuhoeren']), 'aerztin': DiaRolle.steht(['uhr', 'reden'])}),
      'dorf': _b('vor_dem_portal', 1.5, _zurueck, {'butler': DiaRolle.steht(['verschraenkt', 'umsehen']), 'neffe': DiaRolle.kommt(['lachen', 'reden']), 'aerztin': DiaRolle.steht(['lachen', 'zuhoeren'])}),
      'heute': _b('treffpunkt_salon', 1.5, _heran, {'witwe': DiaRolle.steht(['winken', 'lachen']), 'neffe': DiaRolle.steht(['reden', 'lachen']), 'butler': DiaRolle.kommt(['geben', 'zuhoeren']), 'aerztin': DiaRolle.steht(['zuhoeren', 'reden'])}),
    },
  ),
  'nachtexpress': (
    runde: 'am_speisetisch',
    zoom: 1.6,
    kapitel: {
      'gleis': _b('am_schrankkoffer', 1.35, _heran),
      'zug': _b('im_gang', 1.35, _schwenk),
      'leute': _b('beim_sessel', 1.65, _heran, {'countess': DiaRolle.steht(['zuhoeren', 'reden']), 'watchmaker': DiaRolle.steht(['uhr', 'uhr', 'zuhoeren']), 'singer': DiaRolle.kommt(['reden', 'lachen']), 'secretary': DiaRolle.steht(['notiz'])}),
      'stahl': _b('am_speisetisch', 1.8, _heran, {'lindqvist': DiaRolle.steht(['reden', 'zeitung']), 'secretary': DiaRolle.kommt(['notiz'])}),
      'reise': _b('am_salonende', 1.65, _schwenk, {'singer': DiaRolle.steht(['hurra', 'lachen']), 'watchmaker': DiaRolle.steht(['uhr', 'zuhoeren']), 'countess': DiaRolle.steht(['reden', 'geben'])}),
      'berge': _b('am_gelaender', 1.2, _zurueck),
      'heute': _b('im_uebergang', 1.35, _schwenk),
    },
  ),
  'blue_palm': (
    runde: 'an_der_buehne',
    zoom: 1.6,
    kapitel: {
      'kueste': _b('beim_wagen', 1.2, _heran),
      'motel': _b('am_pool_west', 1.2, _schwenk),
      'lucky': _b('an_der_sonnenliege', 1.8, _heran, {'lucky': DiaRolle.steht(['reden', 'winken']), 'sol': DiaRolle.kommt(['verschraenkt', 'zuhoeren'])}),
      'theke': _b('hinter_der_theke', 1.65, _heran, {'sol': DiaRolle.steht(['geben', 'reden']), 'viv': DiaRolle.steht(['reden', 'lachen']), 'dale': DiaRolle.kommt(['geben', 'reden']), 'frank': DiaRolle.steht(['umsehen', 'tasse'])}),
      'hitze': _b('am_beckenrand_sued', 1.5, _schwenk, {'viv': DiaRolle.steht(['reden', '']), 'dale': DiaRolle.kommt(['geben', 'lachen']), 'lucky': DiaRolle.steht(['zuhoeren', 'lachen'])}),
      'delia': _b('an_der_vermittlung', 1.65, _heran, {'sol': DiaRolle.steht(['geben', 'reden']), 'frank': DiaRolle.steht(['umsehen', 'verschraenkt'])}),
      'heute': _b('an_der_buehne', 1.5, _heran, {'viv': DiaRolle.steht(['reden', 'winken'], zu: ''), 'dale': DiaRolle.kommt(['geben', 'reden']), 'sol': DiaRolle.steht(['geben', 'lachen']), 'frank': DiaRolle.steht(['tasse', 'umsehen'])}),
    },
  ),
  'sendeschluss': (
    runde: 'in_der_kantine',
    zoom: 1.6,
    kapitel: {
      'haus': _b('an_der_tanne', 1.2, _heran),
      'serie': _b('am_lichtpult', 1.5, _heran, {'vera': DiaRolle.kommt(['reden', 'winken'], zu: '')}),
      'quast': _b('am_schreibtisch_quast', 1.8, _heran, {'quast': DiaRolle.steht(['notiz', 'umsehen', 'bueckt']), 'voss': DiaRolle.kommt(['reden', 'verschraenkt'])}),
      'truppe': _b('an_kamera_2', 1.5, _schwenk, {'bruno': DiaRolle.steht(['geben', 'zuhoeren'], zu: DiaRolle.moebel), 'thea': DiaRolle.kommt(['geben', 'lachen']), 'voss': DiaRolle.steht(['uhr', 'reden'])}),
      'land': _b('an_der_pforte', 1.5, _zurueck, {'vera': DiaRolle.steht(['winken', 'lachen'], zu: ''), 'thea': DiaRolle.steht(['lachen', 'reden']), 'bruno': DiaRolle.kommt(['zuhoeren', ''])}),
      'mittwoch': _b('am_beraterstuhl', 1.5, _schwenk, {'bruno': DiaRolle.steht(['bueckt', 'umsehen']), 'thea': DiaRolle.steht(['geben', 'lachen']), 'vera': DiaRolle.steht(['reden']), 'voss': DiaRolle.kommt(['uhr', 'reden'])}),
      'heute': _b('am_kuehlschrank', 1.65, _heran, {'voss': DiaRolle.kommt(['uhr', 'umsehen']), 'thea': DiaRolle.steht(['geben', 'reden'])}),
    },
  ),
  'abendfrieden': (
    runde: 'an_der_festtafel',
    zoom: 1.6,
    kapitel: {
      'anlage': _b('an_den_briefkaesten', 1.2, _heran),
      'ordnung': _b('am_schaukasten', 1.65, _heran, {'jutta': DiaRolle.steht(['reden', 'notiz']), 'ruediger': DiaRolle.kommt(['verschraenkt', 'tasse'])}),
      'halm': _b('auf_der_wegbank', 1.8, _heran, {'halm': DiaRolle.kommt(['bueckt', 'notiz']), 'hannes': DiaRolle.steht(['verschraenkt', 'lachen']), 'gisela': DiaRolle.steht(['lachen', 'reden'])}),
      'nachbarn': _b('am_birnbaum', 1.5, _schwenk, {'gisela': DiaRolle.steht(['geben', 'lachen']), 'hannes': DiaRolle.kommt(['winken', 'reden']), 'jutta': DiaRolle.steht(['notiz', 'reden']), 'ruediger': DiaRolle.steht(['umsehen', 'verschraenkt'])}),
      'stille': _b('auf_der_festwiese', 1.35, _zurueck, {'jutta': DiaRolle.steht(['uhr', '']), 'gisela': DiaRolle.steht(['']), 'hannes': DiaRolle.steht(['umsehen', '']), 'ruediger': DiaRolle.steht(['', 'umsehen'])}),
      'zucchini': _b('am_teichbeet', 1.5, _schwenk, {'ruediger': DiaRolle.kommt(['bueckt', 'umsehen'], tempo: 1.1, traegt: 'korb'), 'gisela': DiaRolle.steht(['lachen', 'reden'])}),
      'heute': _b('an_der_festtafel', 1.5, _heran, {'hannes': DiaRolle.steht(['geben', 'winken']), 'gisela': DiaRolle.steht(['lachen', 'reden']), 'ruediger': DiaRolle.kommt(['winken', 'lachen']), 'jutta': DiaRolle.steht(['notiz', 'lachen'])}),
    },
  ),
  'siegel': (
    runde: 'an_der_langen_tafel',
    zoom: 1.6,
    kapitel: {
      'tal': _b('am_wegweiser', 1.2, _heran),
      'suche': _b('am_sieb', 1.65, _heran, {'idris': DiaRolle.steht(['geben', 'umsehen'])}, true),
      'morgenroth': _b('vor_dem_grab', 1.8, _heran, {'morgenroth': DiaRolle.kommt(['bueckt', 'umsehen', 'reden'])}),
      'lager': _b('auf_der_zeltgasse', 1.5, _schwenk, {'clara': DiaRolle.steht(['notiz', 'zuhoeren']), 'konrad': DiaRolle.steht(['reden', 'geben']), 'adelheid': DiaRolle.kommt(['winken', 'verschraenkt'])}),
      'tag': _b('auf_dem_lagerplatz', 1.5, _schwenk, {'idris': DiaRolle.steht(['geben', 'umsehen']), 'clara': DiaRolle.steht(['notiz']), 'konrad': DiaRolle.kommt(['bueckt', 'geben'])}),
      'welt': _b('an_der_schreibmaschine', 1.8, _heran, {'clara': DiaRolle.steht(['geben', 'lachen']), 'adelheid': DiaRolle.kommt(['notiz', 'reden'])}),
      'heute': _b('an_der_langen_tafel', 1.5, _heran, {'konrad': DiaRolle.steht(['reden', 'geben']), 'adelheid': DiaRolle.kommt(['lachen', 'reden']), 'idris': DiaRolle.steht(['tasse', 'verschraenkt'])}),
    },
  ),
  'zartbitter': (
    runde: 'an_der_langen_tafel',
    zoom: 1.6,
    kapitel: {
      'staedtchen': _b('am_schneemann', 1.2, _heran),
      'fabrik': _b('im_flur', 1.35, _schwenk),
      'ferdinand': _b('im_hof', 1.8, _heran, {'ferdinand': DiaRolle.kommt(['winken', 'lachen', 'tasse'], zu: '')}),
      'leute': _b('an_der_giesstuer', 1.5, _schwenk, {'valentin': DiaRolle.steht(['geben', 'verschraenkt']), 'rosalie': DiaRolle.steht(['notiz', 'lachen']), 'kaspar': DiaRolle.kommt(['bueckt', 'umsehen']), 'eugenie': DiaRolle.steht(['uhr', 'verschraenkt'])}),
      'tag': _b('an_den_nikolaeusen', 1.5, _zurueck, {'kaspar': DiaRolle.steht(['geben', 'umsehen']), 'rosalie': DiaRolle.kommt(['geben', 'lachen'])}),
      'preis': _b('im_salon', 1.65, _heran, {'ferdinand': DiaRolle.steht(['zeitung', 'jubel']), 'eugenie': DiaRolle.kommt(['notiz', 'verschraenkt'])}, true),
      'heute': _b('an_der_langen_tafel', 1.35, _heran),
    },
  ),
  'maskenball': (
    runde: 'im_ballsaal',
    zoom: 1.5,
    kapitel: {
      'stadt': _b('auf_dem_steg', 1.2, _heran),
      'palazzo': _b('im_spiegelgang', 1.35, _schwenk),
      'leone': _b('am_eingang', 1.8, _heran, {'leone': DiaRolle.kommt(['winken', 'lachen', 'geben'], zu: '')}),
      'leute': _b('im_speisesaal', 1.5, _schwenk, {'tazio': DiaRolle.kommt(['winken', 'reden']), 'fiammetta': DiaRolle.steht(['notiz', 'lachen']), 'nico': DiaRolle.kommt(['lachen', 'reden']), 'ginevra': DiaRolle.steht(['notiz', 'umsehen'])}),
      'karneval': _b('an_der_spieluhr', 1.5, _zurueck, {'bettina': DiaRolle.kommt(['lachen', 'winken']), 'oreste': DiaRolle.steht(['reden', 'verschraenkt'])}),
      'brauch': _b('im_ballsaal', 1.65, _heran, {'leone': DiaRolle.steht(['jubel', 'winken', 'lachen'], zu: '')}, true),
      'heute': _b('am_wassertor', 1.35, _heran, {'nico': DiaRolle.steht(['geben', 'umsehen'])}),
    },
  ),
};

/// Die Bilder zur Einstimmung der Akte, je Kapitel und Vorstellung eines;
/// `null` bei Akten ohne Einstimmung oder ohne Regie.
///
/// In der Vorstellungsrunde kommen die Personen nacheinander dazu: vorn die
/// neue, die ins Bild kommt und winkt, bei ihr die drei vor ihr.
Diashow? einstimmungsbilder(PartyDaten daten) => _fertig[daten] ??= _bauen(daten);

final _fertig = Expando<Diashow>();

Diashow? _bauen(PartyDaten daten) {
  final regie = _akten[daten.fall], einstimmung = daten.einstimmung;
  if (regie == null || einstimmung == null) return null;
  if (einstimmung.teile.any((t) => !regie.kapitel.containsKey(t))) return null;
  final figuren = einstimmung.besetzung.reihenfolge;
  Dia runde(String baustein, List<String> wer, DiaFahrt fahrt, {double? zoom, DiaRolle? vorn}) => SpielDia(
    baustein: baustein,
    kamera: DiaKamera(ort: regie.runde, zoom: zoom ?? regie.zoom, fahrt: fahrt),
    figuren: wer,
    spiel: {for (final (i, f) in wer.indexed) f: i == 0 && vorn != null ? vorn : SpielDia.plausch(i)},
  );
  return Diashow.ausBildern(daten.fall, [
    for (final teil in einstimmung.teile)
      if (regie.kapitel[teil] case final b?)
        SpielDia(
          baustein: Einstimmung.teilKennung(teil),
          kamera: DiaKamera(ort: b.ort, zoom: b.zoom, fahrt: b.fahrt),
          figuren: [...b.wer.keys],
          spiel: b.wer,
          stimmung: b.frueher ? DiaStimmung.rueckblick : DiaStimmung.feier,
        ),
    if (einstimmung.vorstellung) ...[
      runde(Einstimmung.start, const [], DiaFahrt.schwenk, zoom: 1.3),
      for (final (i, f) in figuren.indexed)
        runde(Einstimmung.figurKennung(f), [for (var k = i; k >= 0 && k > i - diaFigurenMax; k--) figuren[k]], DiaFahrt.heran, vorn: const DiaRolle.kommt(['winken', 'reden'], zu: '')),
      runde(Einstimmung.npc, figuren.take(diaFigurenMax).toList(), DiaFahrt.zurueck, zoom: 1.3),
      runde('vorstellung.detektiv', figuren.take(diaFigurenMax).toList(), DiaFahrt.schwenk, zoom: 1.3),
    ],
  ], trocken: true);
}

/// Das Bild zum Baustein [kennung], ohne Rand für eine ganze Seite; `null` ohne Regie.
Widget? einstimmungsbild(PartyDaten daten, String kennung, {String? detektiv, String? beschriftung}) {
  final show = einstimmungsbilder(daten);
  final nr = show?.nrFuer(kennung);
  if (show == null || nr == null) return null;
  return DiashowAnsicht(key: const ValueKey('einstimmung-bild'), daten: daten, show: show, nr: nr, abzug: false, detektiv: detektiv, beschriftung: beschriftung);
}

/// Bild und Text der Einstimmung auf einer breiten Seite: oben das Bild zum
/// Baustein [kennung], das [blatt] liegt auf seinem unteren Rand. Das Bild
/// bekommt die Höhe, die [textHoehe] übrig lässt. Ohne Bild steht das Blatt allein.
class EinstimmungsSeite extends StatelessWidget {
  const EinstimmungsSeite({super.key, required this.daten, required this.kennung, required this.blatt, required this.textHoehe, this.detektiv, this.beschriftung});

  final PartyDaten? daten;
  final String kennung;
  final Widget blatt;

  /// So viel Höhe braucht das Blatt ungefähr.
  final double textHoehe;

  /// Detektivin (`w`) oder Detektiv (`m`) an diesem Abend.
  final String? detektiv;

  /// Für den Bildschirmleser.
  final String? beschriftung;

  /// So weit liegt das Blatt auf dem Bild.
  static const _ueberBild = 34.0;

  /// Papierrand und Luft des Abzugs über und unter dem Bild ([DiashowAnsicht]).
  static const _rahmen = 52.0;

  /// Oberer und unterer Rand der Seite.
  static const _raender = 2 * MMass.s32;

  @override
  Widget build(BuildContext context) {
    final daten = this.daten;
    final show = daten == null ? null : einstimmungsbilder(daten);
    final nr = show?.nrFuer(kennung);
    if (daten == null || show == null || nr == null) return blatt;
    final hoehe = MediaQuery.sizeOf(context).height;
    return LayoutBuilder(
      builder: (context, box) {
        // Höchstens 3:2, mindestens ein breites Panorama.
        final frei = (hoehe - _raender - _rahmen - textHoehe + _ueberBild).clamp(200.0, 720.0);
        final seiten = ((box.maxWidth - 32) / frei).clamp(1.5, 3.0);
        final breite = (frei * seiten + 32).clamp(0.0, box.maxWidth);
        final abzug = (breite - 32) / seiten + _rahmen;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Das Bild ragt unter das Blatt, die Seite wird davon nicht länger.
            SizedBox(
              height: abzug - _ueberBild,
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minWidth: 0,
                maxWidth: breite,
                minHeight: 0,
                maxHeight: abzug,
                child: DiashowAnsicht(
                  key: const ValueKey('einstimmung-bild'),
                  daten: daten,
                  show: show,
                  nr: nr,
                  seiten: seiten,
                  detektiv: detektiv,
                  beschriftung: beschriftung,
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.symmetric(horizontal: MMass.s16), child: blatt),
          ],
        );
      },
    );
  }
}
