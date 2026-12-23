import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../stil/stil.dart';
import 'daten.dart';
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

/// Ein Kapitelbild: Ort der Kamera, Zoom, Fahrt, Personen. [frueher] tönt es
/// wie eine Erinnerung.
typedef _Bild = ({String ort, double zoom, DiaFahrt fahrt, List<String> wer, bool frueher});

_Bild _b(String ort, double zoom, DiaFahrt fahrt, [List<String> wer = const [], bool frueher = false]) =>
    (ort: ort, zoom: zoom, fahrt: fahrt, wer: wer, frueher: frueher);

const _heran = DiaFahrt.heran, _zurueck = DiaFahrt.zurueck, _schwenk = DiaFahrt.schwenk;

/// Je Akte: der Ort der Vorstellungsrunde und die Bilder der Vorgeschichte.
final Map<String, ({String runde, double zoom, Map<String, _Bild> kapitel})> _akten = {
  'schlosskeller': (
    runde: 'saalmitte',
    zoom: 1.6,
    kapitel: {
      'schloss': _b('west_tafel_sued', 1.2, _heran),
      'schneider': _b('im_windfang', 1.8, _heran, ['schneider']),
      'clique': _b('ost_tafel_west', 1.8, _heran, ['ahmet', 'fatma', 'olli', 'can'], true),
      'eigenarten': _b('ost_tafel_kopf', 1.35, _schwenk),
      'einladung': _b('am_rechten_buffet', 1.9, _heran, ['fatma'], true),
      'keller': _b('durchgang_mitte', 1.35, _zurueck, ['ahmet']),
      'heute': _b('ost_eingang', 1.65, _heran, ['olli', 'can']),
    },
  ),
  'gewoelbe': (
    runde: 'geburtstagsplatz',
    zoom: 1.6,
    kapitel: {
      'berg': _b('vor_torhaus', 1.2, _heran),
      'wart': _b('am_brunnen', 1.8, _heran, ['burgwart']),
      'spuk': _b('am_kellerhals', 1.5, _schwenk, ['burgwart']),
      'freunde': _b('platz_merle', 1.65, _heran, ['adnan', 'rojda', 'merle', 'jonas'], true),
      'plan': _b('an_der_bank', 1.8, _zurueck, ['adnan', 'jonas'], true),
      'liste': _b('platz_adnan', 1.5, _schwenk, ['adnan', 'rojda', 'merle', 'jonas'], true),
      'heute': _b('an_der_hoftuer', 1.5, _heran, ['jonas', 'adnan', 'merle', 'rojda']),
    },
  ),
  'ravensmoor': (
    runde: 'treffpunkt_salon',
    zoom: 1.6,
    kapitel: {
      'moor': _b('an_der_statue', 1.2, _heran),
      'haus': _b('am_treppenaufgang', 1.5, _schwenk, ['butler']),
      'lord': _b('am_lesesessel', 1.9, _heran, ['edmund']),
      'tafel': _b('an_der_anrichte', 1.5, _heran, ['witwe', 'neffe', 'aerztin']),
      'tage': _b('bei_witwe', 1.65, _schwenk, ['witwe', 'neffe', 'butler', 'aerztin']),
      'dorf': _b('vor_dem_portal', 1.5, _zurueck, ['butler', 'neffe', 'aerztin']),
      'heute': _b('treffpunkt_salon', 1.5, _heran, ['witwe', 'neffe', 'butler', 'aerztin']),
    },
  ),
  'nachtexpress': (
    runde: 'am_speisetisch',
    zoom: 1.6,
    kapitel: {
      'gleis': _b('am_schrankkoffer', 1.35, _heran),
      'zug': _b('im_gang', 1.35, _schwenk),
      'leute': _b('beim_sessel', 1.65, _heran, ['countess', 'watchmaker', 'singer', 'secretary']),
      'stahl': _b('am_speisetisch', 1.8, _heran, ['lindqvist', 'secretary']),
      'reise': _b('am_salonende', 1.65, _schwenk, ['singer', 'watchmaker', 'countess']),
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
      'lucky': _b('an_der_sonnenliege', 1.8, _heran, ['lucky', 'sol']),
      'theke': _b('hinter_der_theke', 1.65, _heran, ['sol', 'viv', 'dale', 'frank']),
      'hitze': _b('am_beckenrand_sued', 1.5, _schwenk, ['viv', 'dale', 'lucky']),
      'delia': _b('an_der_vermittlung', 1.65, _heran, ['sol', 'frank']),
      'heute': _b('an_der_buehne', 1.5, _heran, ['viv', 'dale', 'sol', 'frank']),
    },
  ),
  'sendeschluss': (
    runde: 'in_der_kantine',
    zoom: 1.6,
    kapitel: {
      'haus': _b('an_der_tanne', 1.2, _heran),
      'serie': _b('am_lichtpult', 1.5, _heran, ['vera']),
      'quast': _b('am_schreibtisch_quast', 1.8, _heran, ['quast', 'voss']),
      'truppe': _b('an_kamera_2', 1.5, _schwenk, ['bruno', 'thea', 'voss']),
      'land': _b('an_der_pforte', 1.5, _zurueck, ['vera', 'thea', 'bruno']),
      'mittwoch': _b('am_beraterstuhl', 1.5, _schwenk, ['bruno', 'thea', 'vera', 'voss']),
      'heute': _b('am_kuehlschrank', 1.65, _heran, ['voss', 'thea']),
    },
  ),
  'abendfrieden': (
    runde: 'an_der_festtafel',
    zoom: 1.6,
    kapitel: {
      'anlage': _b('an_den_briefkaesten', 1.2, _heran),
      'ordnung': _b('am_schaukasten', 1.65, _heran, ['jutta', 'ruediger']),
      'halm': _b('auf_der_wegbank', 1.8, _heran, ['halm', 'hannes', 'gisela']),
      'nachbarn': _b('am_birnbaum', 1.5, _schwenk, ['gisela', 'hannes', 'jutta', 'ruediger']),
      'stille': _b('auf_der_festwiese', 1.35, _zurueck, ['jutta', 'gisela', 'hannes', 'ruediger']),
      'zucchini': _b('am_teichbeet', 1.5, _schwenk, ['ruediger', 'gisela']),
      'heute': _b('an_der_festtafel', 1.5, _heran, ['hannes', 'gisela', 'ruediger', 'jutta']),
    },
  ),
  'siegel': (
    runde: 'an_der_langen_tafel',
    zoom: 1.6,
    kapitel: {
      'tal': _b('am_wegweiser', 1.2, _heran),
      'suche': _b('am_sieb', 1.65, _heran, ['idris'], true),
      'morgenroth': _b('vor_dem_grab', 1.8, _heran, ['morgenroth']),
      'lager': _b('auf_der_zeltgasse', 1.5, _schwenk, ['clara', 'konrad', 'adelheid']),
      'tag': _b('auf_dem_lagerplatz', 1.5, _schwenk, ['idris', 'clara', 'konrad']),
      'welt': _b('an_der_schreibmaschine', 1.8, _heran, ['clara', 'adelheid']),
      'heute': _b('an_der_langen_tafel', 1.5, _heran, ['konrad', 'adelheid', 'idris']),
    },
  ),
};

/// Die Bilder zur Einstimmung der Akte, je Kapitel und Vorstellung eines;
/// `null` bei Akten ohne Einstimmung oder ohne Regie.
///
/// In der Vorstellungsrunde kommen die Personen nacheinander dazu: vorn die
/// neue, bei ihr die drei vor ihr.
Diashow? einstimmungsbilder(PartyDaten daten) => _fertig[daten] ??= _bauen(daten);

final _fertig = Expando<Diashow>();

Diashow? _bauen(PartyDaten daten) {
  final regie = _akten[daten.fall], einstimmung = daten.einstimmung;
  if (regie == null || einstimmung == null) return null;
  if (einstimmung.teile.any((t) => !regie.kapitel.containsKey(t))) return null;
  final figuren = einstimmung.besetzung.reihenfolge;
  Dia runde(String baustein, List<String> wer, DiaFahrt fahrt, [double? zoom]) =>
      Dia(baustein: baustein, kamera: DiaKamera(ort: regie.runde, zoom: zoom ?? regie.zoom, fahrt: fahrt), figuren: wer);
  return Diashow.ausBildern(daten.fall, [
    for (final teil in einstimmung.teile)
      if (regie.kapitel[teil] case final b?)
        Dia(
          baustein: Einstimmung.teilKennung(teil),
          kamera: DiaKamera(ort: b.ort, zoom: b.zoom, fahrt: b.fahrt),
          figuren: b.wer,
          stimmung: b.frueher ? DiaStimmung.rueckblick : DiaStimmung.feier,
        ),
    if (einstimmung.vorstellung) ...[
      runde(Einstimmung.start, const [], DiaFahrt.schwenk, 1.3),
      for (final (i, f) in figuren.indexed)
        runde(Einstimmung.figurKennung(f), [for (var k = i; k >= 0 && k > i - diaFigurenMax; k--) figuren[k]], DiaFahrt.heran),
      runde(Einstimmung.npc, figuren.take(diaFigurenMax).toList(), DiaFahrt.zurueck, 1.3),
      runde('vorstellung.detektiv', figuren.take(diaFigurenMax).toList(), DiaFahrt.schwenk, 1.3),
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
