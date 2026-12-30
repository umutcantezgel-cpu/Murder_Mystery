import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../stil/schonung.dart';
import '../stil/stil.dart';
import 'daten.dart';
import 'dia_spiel.dart';
import 'diashow_ansicht.dart';
import 'runden_texte.dart';

/// Die Rückblende im Finale als Bilder, für Akten ohne Simulation (der
/// Schlosskeller zeigt den Zeitraffer der Tat): je Täter drei bis sechs Bilder
/// aus der Spielwelt, in der Reihenfolge des Textes `rueckblende.<pfad>`.
///
/// Die Regie steht hier und nicht bei den Inhalten der Akte: Sie trägt keinen
/// Text und gehört nicht in deren Prüfsumme. Sie verrät den Täter, also erst
/// nach der Anklage zeigen. Die Tat selbst ist nie im Bild, nur davor und danach.
/// Wächter: `test/party_widgets/rueckblendebilder_test.dart`.

/// Was früher geschah, sepiagetönt wie eine Erinnerung.
Dia _frueher(String ort, List<String> wer, {double zoom = 1.9, Map<String, DiaRolle> spiel = const {}}) => _dia(ort, wer, zoom, DiaStimmung.rueckblick, spiel);

/// Mit Licht: am selben Abend, vor oder nach der Tat.
Dia _hell(String ort, List<String> wer, {double zoom = 1.9, Map<String, DiaRolle> spiel = const {}}) => _dia(ort, wer, zoom, DiaStimmung.feier, spiel);

/// Draußen in der Nacht oder in einem dunklen Raum, die Figuren gut zu sehen.
Dia _nacht(String ort, List<String> wer, {double zoom = 1.9, Map<String, DiaRolle> spiel = const {}}) => _dia(ort, wer, zoom, DiaStimmung.notlicht, spiel);

/// Unterwegs im Dunkeln.
Dia _dunkel(String ort, List<String> wer, {double zoom = 1.9, Map<String, DiaRolle> spiel = const {}}) => _dia(ort, wer, zoom, DiaStimmung.stromausfall, spiel);

/// Danach: [opfer] liegt still, [wer] steht daneben und geht.
Dia _still(String ort, String opfer, String wer, {Map<String, DiaRolle> spiel = const {}}) => SpielDia(
      baustein: 'rueckblende',
      kamera: DiaKamera(ort: ort, zoom: 1.75, fahrt: DiaFahrt.zurueck),
      figuren: [opfer, wer],
      liegt: [opfer],
      stimmung: DiaStimmung.notlicht,
      spiel: spiel,
    );

Dia _dia(String ort, List<String> wer, double zoom, DiaStimmung stimmung, Map<String, DiaRolle> spiel) =>
    SpielDia(baustein: 'rueckblende', kamera: DiaKamera(ort: ort, zoom: zoom, fahrt: DiaFahrt.heran), figuren: wer, stimmung: stimmung, spiel: spiel);

/// Je Akte und Täter die Bilder.
final Map<String, Map<String, List<Dia>>> _akten = {
  'gewoelbe': {
    'merle': [
      _frueher('an_der_vitrine', ['merle', 'burgwart'], spiel: {'merle': DiaRolle.steht(['geben', 'umsehen', 'verschraenkt'], zu: DiaRolle.moebel), 'burgwart': DiaRolle.steht(['reden'], zu: '')}),
      _dunkel('am_sicherungskasten', ['rojda', 'merle'], spiel: {'rojda': DiaRolle.kommt(['geben'], zu: DiaRolle.moebel), 'merle': DiaRolle.steht(['umsehen'])}),
      _nacht('an_der_dose', ['merle', 'burgwart'], spiel: {'merle': DiaRolle.kommt(['geben'], tempo: 1.3), 'burgwart': DiaRolle.kommt(['geben', 'reden'], ab: 4.5, tempo: 2.8)}),
      _still('am_kerzenstaender', 'burgwart', 'merle'),
      _dunkel('an_kunibert', ['merle'], spiel: {'merle': DiaRolle.kommt(['geben', 'bueckt'])}),
      _dunkel('am_kamin', ['merle', 'adnan'], spiel: {'merle': DiaRolle.kommt(['reden', 'umsehen'], tempo: 1.2), 'adnan': DiaRolle.steht(['bueckt'])}),
    ],
  },
  'ravensmoor': {
    'aerztin': [
      _hell('am_schreibtisch', ['aerztin', 'edmund'], spiel: {'aerztin': DiaRolle.kommt(['reden']), 'edmund': DiaRolle.steht(['zuhoeren', 'verschraenkt'])}),
      _still('bei_edmund', 'edmund', 'aerztin'),
      _nacht('an_der_geraetekiste', ['aerztin'], spiel: {'aerztin': DiaRolle.kommt(['bueckt', 'umsehen'], tempo: 2.6)}),
      _dunkel('am_lesesessel', ['aerztin'], spiel: {'aerztin': DiaRolle.kommt(['umsehen', ''])}),
    ],
    'butler': [
      _frueher('am_sekretaer', ['butler'], spiel: {'butler': DiaRolle.steht(['geben', 'notiz', 'notiz'])}),
      _still('bei_edmund', 'edmund', 'butler', spiel: {'butler': DiaRolle.steht(['bueckt', 'geben'], geht: 7)}),
      _dunkel('am_geschirrschrank', ['butler'], spiel: {'butler': DiaRolle.kommt(['geben', 'bueckt'], tempo: 1.3)}),
      _dunkel('am_treppenaufgang', ['butler'], spiel: {'butler': DiaRolle.kommt(['winken', 'reden'], tempo: 2.4)}),
    ],
    'neffe': [
      _frueher('an_der_anrichte', ['edmund', 'neffe'], spiel: {'edmund': DiaRolle.steht(['reden', 'verschraenkt']), 'neffe': DiaRolle.steht(['zuhoeren', 'reden'])}),
      _hell('am_kartentisch', ['neffe'], spiel: {'neffe': DiaRolle.steht(['geben', ''])}),
      _dunkel('an_den_leuchtern', ['neffe'], spiel: {'neffe': DiaRolle.kommt(['geben'], tempo: 1.1, geht: 8)}),
      _still('bei_edmund', 'edmund', 'neffe'),
      _nacht('an_der_hecke', ['neffe'], spiel: {'neffe': DiaRolle.kommt(['bueckt', 'umsehen'], tempo: 2.6)}),
    ],
    'witwe': [
      _hell('am_treppenaufgang', ['witwe'], spiel: {'witwe': DiaRolle.steht([''], geht: 2, tempo: 1)}),
      _hell('am_arbeitskamin', ['edmund', 'witwe'], spiel: {'edmund': DiaRolle.steht(['zuhoeren', 'tasse']), 'witwe': DiaRolle.kommt(['geben', 'umsehen'], tempo: 1.3)}),
      _still('bei_edmund', 'edmund', 'witwe'),
      _dunkel('an_der_standuhr', ['witwe'], spiel: {'witwe': DiaRolle.kommt(['geben', 'umsehen'], tempo: 1.1, geht: 11)}),
    ],
  },
  'nachtexpress': {
    'countess': [
      _hell('am_salonofen', ['countess']),
      _hell('vor_abteil_8', ['countess', 'singer'], spiel: {'countess': DiaRolle.steht(['zuhoeren', 'geben']), 'singer': DiaRolle.kommt(['winken', 'reden'])}),
      _dunkel('vor_abteil_7', ['countess'], spiel: {'countess': DiaRolle.kommt(['umsehen'], tempo: 1)}),
      _still('beim_toten', 'lindqvist', 'countess', spiel: {'countess': DiaRolle.steht(['geben', 'umsehen'], geht: 8)}),
      _dunkel('am_kleiderschrank_8', ['countess']),
    ],
    'secretary': [
      _hell('an_der_schreibmaschine', ['secretary'], spiel: {'secretary': DiaRolle.steht(['geben', 'notiz'])}),
      _hell('bordkueche', ['secretary']),
      _dunkel('vor_abteil_7', ['secretary'], spiel: {'secretary': DiaRolle.kommt(['umsehen'], tempo: 1.1)}),
      _still('beim_toten', 'lindqvist', 'secretary'),
      _dunkel('neben_der_schreibmaschine', ['secretary']),
    ],
    'singer': [
      _hell('am_klavier', ['singer'], spiel: {'singer': DiaRolle.steht(['geben'])}),
      _hell('vor_abteil_8', ['singer', 'countess']),
      _dunkel('im_gang', ['singer'], spiel: {'singer': DiaRolle.kommt(['umsehen'], tempo: 1.1)}),
      _still('beim_toten', 'lindqvist', 'singer', spiel: {'singer': DiaRolle.steht(['umsehen', 'geben'], geht: 7)}),
      _hell('neben_dem_klavier', ['singer'], spiel: {'singer': DiaRolle.kommt(['geben'])}),
    ],
    'watchmaker': [
      _hell('am_klapptisch_brandli', ['watchmaker'], spiel: {'watchmaker': DiaRolle.steht(['geben', 'uhr'])}),
      _hell('bordkueche', ['watchmaker'], spiel: {'watchmaker': DiaRolle.kommt(['geben', 'umsehen'], tempo: 1)}),
      _dunkel('im_uebergang', ['watchmaker'], spiel: {'watchmaker': DiaRolle.kommt(['umsehen'], tempo: 1.2)}),
      _still('beim_toten', 'lindqvist', 'watchmaker'),
      _dunkel('am_kuechenherd', ['watchmaker'], spiel: {'watchmaker': DiaRolle.kommt(['bueckt', 'umsehen'])}),
    ],
  },
  'blue_palm': {
    'dale': [
      _nacht('unter_fenster_7', ['dale'], spiel: {'dale': DiaRolle.kommt(['umsehen', 'uhr'], tempo: 2.2)}),
      _hell('am_fenster_7', ['lucky', 'dale'], spiel: {'lucky': DiaRolle.steht(['lachen', 'reden']), 'dale': DiaRolle.kommt(['reden', 'bueckt'])}),
      _still('am_toten', 'lucky', 'dale', spiel: {'dale': DiaRolle.steht(['geben', 'umsehen'], geht: 7)}),
      _nacht('an_der_telefonzelle', ['dale'], spiel: {'dale': DiaRolle.kommt(['geben', 'reden'])}),
    ],
    'frank': [
      _nacht('am_franks_wagen', ['frank'], spiel: {'frank': DiaRolle.steht(['umsehen'], geht: 3)}),
      _hell('am_fenster_7', ['lucky', 'frank'], spiel: {'lucky': DiaRolle.steht(['reden', 'verschraenkt']), 'frank': DiaRolle.kommt(['reden', 'geben'])}),
      _still('am_toten', 'lucky', 'frank'),
      _nacht('am_beckenrand', ['frank'], spiel: {'frank': DiaRolle.kommt(['bueckt', 'umsehen'], tempo: 2.2)}),
      _dunkel('am_kleiderschrank_6', ['frank']),
    ],
    'sol': [
      _hell('am_lounge_tisch', ['sol', 'gus'], spiel: {'sol': DiaRolle.steht(['geben', 'geben', 'reden'], geht: 8), 'gus': DiaRolle.steht(['geben'], zu: DiaRolle.moebel)}),
      _hell('hinter_der_theke', ['sol'], spiel: {'sol': DiaRolle.steht(['geben'])}),
      _hell('am_fenster_7', ['lucky', 'sol'], spiel: {'lucky': DiaRolle.steht(['zuhoeren', 'tasse']), 'sol': DiaRolle.kommt(['geben', 'reden'])}),
      _still('am_toten', 'lucky', 'sol'),
      _dunkel('am_waescheschrank', ['sol']),
    ],
    'viv': [
      _hell('an_der_buehne', ['viv'], spiel: {'viv': DiaRolle.steht([''], zu: '', geht: 2)}),
      _nacht('unter_fenster_7', ['viv'], spiel: {'viv': DiaRolle.kommt(['umsehen', 'verschraenkt'])}),
      _hell('am_fenster_7', ['lucky', 'viv'], spiel: {'lucky': DiaRolle.steht(['reden', 'lachen']), 'viv': DiaRolle.kommt(['verschraenkt', 'bueckt'])}),
      _still('am_toten', 'lucky', 'viv'),
      _nacht('am_muellcontainer', ['viv'], spiel: {'viv': DiaRolle.kommt(['geben', 'umsehen'], traegt: 'paket')}),
      _hell('an_der_buehne', ['viv'], zoom: 1.35, spiel: {'viv': DiaRolle.steht(['reden'], zu: '')}),
    ],
  },
  'sendeschluss': {
    'bruno': [
      _frueher('am_schreibtisch_quast', ['bruno'], spiel: {'bruno': DiaRolle.kommt(['geben', 'notiz'])}),
      _dunkel('an_kamera_2', ['bruno'], spiel: {'bruno': DiaRolle.steht(['geben', 'umsehen'], geht: 9)}),
      _still('am_ohrensessel', 'quast', 'bruno'),
      _hell('an_kamera_2', ['bruno'], spiel: {'bruno': DiaRolle.steht(['geben'])}),
      _hell('im_archiv_mitte', ['bruno'], spiel: {'bruno': DiaRolle.kommt(['umsehen', 'geben'], traegt: 'umschlag')}),
    ],
    'thea': [
      _frueher('am_schreibtisch_quast', ['thea'], spiel: {'thea': DiaRolle.kommt(['geben', 'notiz'])}),
      _dunkel('am_schminktisch', ['thea'], spiel: {'thea': DiaRolle.kommt(['geben', 'umsehen', 'reden'], geht: 12)}),
      _still('am_ohrensessel', 'quast', 'thea'),
      _hell('am_frisierstuhl', ['thea'], spiel: {'thea': DiaRolle.steht(['geben'])}),
      _hell('am_perueckenregal', ['thea'], spiel: {'thea': DiaRolle.kommt(['geben'])}),
    ],
    'vera': [
      _frueher('am_schreibtisch_quast', ['quast', 'vera'], spiel: {'quast': DiaRolle.steht(['zuhoeren', 'verschraenkt']), 'vera': DiaRolle.kommt(['reden'])}),
      _hell('am_sesseltischchen', ['vera'], spiel: {'vera': DiaRolle.kommt(['geben', 'umsehen'], tempo: 1.3)}),
      _still('am_ohrensessel', 'quast', 'vera', spiel: {'vera': DiaRolle.steht(['bueckt', 'umsehen'], traegt: 'umschlag', geht: 7)}),
      _hell('am_geraeuschetisch', ['vera'], spiel: {'vera': DiaRolle.kommt(['umsehen', 'reden'])}),
    ],
    'voss': [
      _frueher('am_schreibtisch_quast', ['voss'], spiel: {'voss': DiaRolle.kommt(['geben', 'notiz'])}),
      _dunkel('am_regiepult', ['voss'], spiel: {'voss': DiaRolle.kommt(['geben', 'reden'])}),
      _dunkel('studio_mitte', ['voss'], spiel: {'voss': DiaRolle.kommt(['uhr'], tempo: 1, geht: 6)}),
      _still('am_ohrensessel', 'quast', 'voss'),
      _hell('am_regiepult', ['voss'], spiel: {'voss': DiaRolle.steht(['reden', 'winken'])}),
      _hell('im_archiv_mitte', ['voss'], spiel: {'voss': DiaRolle.kommt(['geben', 'umsehen'], traegt: 'buecher')}),
    ],
  },
  'abendfrieden': {
    'gisela': [
      _frueher('am_birnbaum', ['gisela'], spiel: {'gisela': DiaRolle.kommt(['bueckt', 'notiz'])}),
      _hell('am_pokalschrank', ['gisela']),
      _hell('auf_der_rosenbank', ['gisela'], spiel: {'gisela': DiaRolle.steht(['geben'], geht: 7)}),
      _still('bei_halm', 'halm', 'gisela'),
      _nacht('vor_dem_gewaechshaus', ['gisela'], spiel: {'gisela': DiaRolle.kommt(['geben', 'reden'])}),
    ],
    'hannes': [
      _frueher('am_lehmofen', ['hannes'], spiel: {'hannes': DiaRolle.steht(['notiz', 'umsehen'])}),
      _hell('am_pokalschrank', ['hannes'], spiel: {'hannes': DiaRolle.kommt(['geben', 'reden'], geht: 10)}),
      _still('bei_halm', 'halm', 'hannes', spiel: {'hannes': DiaRolle.steht(['geben', 'bueckt'], geht: 8)}),
      _hell('am_suppentopf', ['hannes'], spiel: {'hannes': DiaRolle.kommt(['geben'])}),
      _nacht('am_lehmofen', ['hannes'], spiel: {'hannes': DiaRolle.kommt(['bueckt', 'geben'], tempo: 2.4)}),
    ],
    'jutta': [
      _frueher('am_zaehltisch', ['jutta'], spiel: {'jutta': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _hell('am_zaehltisch', ['jutta', 'swantje'], spiel: {'jutta': DiaRolle.steht(['geben'], zu: '', geht: 10), 'swantje': DiaRolle.steht(['notiz'], zu: '')}),
      _still('bei_halm', 'halm', 'jutta'),
      _nacht('auf_der_festwiese', ['jutta'], spiel: {'jutta': DiaRolle.kommt(['bueckt', 'umsehen'], tempo: 2.4)}),
      _dunkel('an_der_belegkiste', ['jutta'], spiel: {'jutta': DiaRolle.kommt(['bueckt', 'umsehen'])}),
    ],
    'ruediger': [
      _hell('am_pokalschrank', ['ruediger']),
      _hell('an_den_bienenkaesten', ['ruediger'], spiel: {'ruediger': DiaRolle.steht(['umsehen', ''], geht: 6, tempo: 1.1)}),
      _still('bei_halm', 'halm', 'ruediger'),
      _nacht('an_der_haengematte', ['ruediger'], spiel: {'ruediger': DiaRolle.kommt(['bueckt', 'umsehen'], tempo: 1.3)}),
      _dunkel('am_zwergenregal', ['ruediger']),
    ],
  },
  'siegel': {
    'adelheid': [
      _frueher('am_teetisch', ['adelheid'], spiel: {'adelheid': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _dunkel('auf_der_zeltgasse', ['adelheid'], spiel: {'adelheid': DiaRolle.kommt(['umsehen'], tempo: 1.2, geht: 6)}),
      _frueher('am_siegel', ['morgenroth'], spiel: {'morgenroth': DiaRolle.steht(['geben', 'verschraenkt', 'umsehen'])}),
      _still('bei_morgenroth', 'morgenroth', 'adelheid'),
      _nacht('am_siegel', ['adelheid'], spiel: {'adelheid': DiaRolle.steht(['geben', 'umsehen'])}),
      _hell('an_den_koffern', ['adelheid'], spiel: {'adelheid': DiaRolle.kommt(['geben', ''])}),
    ],
    'clara': [
      _frueher('an_claras_heften', ['clara'], spiel: {'clara': DiaRolle.kommt(['geben', 'notiz'])}),
      _dunkel('auf_der_zeltgasse', ['clara'], spiel: {'clara': DiaRolle.kommt(['umsehen'], tempo: 1.2, geht: 5)}),
      _frueher('am_siegel', ['morgenroth'], spiel: {'morgenroth': DiaRolle.steht(['geben', 'verschraenkt', 'umsehen'])}),
      _still('bei_morgenroth', 'morgenroth', 'clara'),
      _nacht('am_siegel', ['clara'], spiel: {'clara': DiaRolle.steht(['geben'])}),
      _hell('am_grammophon', ['clara'], spiel: {'clara': DiaRolle.kommt(['geben', ''])}),
    ],
    'idris': [
      _frueher('am_sieb', ['idris'], spiel: {'idris': DiaRolle.kommt(['geben', 'notiz'])}),
      _dunkel('vor_dem_grab', ['idris'], spiel: {'idris': DiaRolle.kommt([''], tempo: 1.6, geht: 4)}),
      _frueher('am_siegel', ['morgenroth'], spiel: {'morgenroth': DiaRolle.steht(['geben', 'verschraenkt', 'umsehen'])}),
      _still('bei_morgenroth', 'morgenroth', 'idris'),
      _nacht('am_siegel', ['idris'], spiel: {'idris': DiaRolle.steht(['geben', 'umsehen'])}),
      _hell('am_schachbrett', ['idris'], spiel: {'idris': DiaRolle.kommt(['umsehen', ''])}),
    ],
    'konrad': [
      _frueher('am_werkzeugkorb', ['konrad'], spiel: {'konrad': DiaRolle.kommt(['notiz', 'geben'])}),
      _dunkel('an_der_kurbel', ['konrad'], spiel: {'konrad': DiaRolle.steht(['geben'], geht: 6)}),
      _frueher('am_siegel', ['morgenroth'], spiel: {'morgenroth': DiaRolle.steht(['geben', 'verschraenkt', 'umsehen'])}),
      _still('bei_morgenroth', 'morgenroth', 'konrad'),
      _nacht('am_siegel', ['konrad'], spiel: {'konrad': DiaRolle.steht(['geben', 'umsehen'])}),
      _hell('am_grauen_kasten', ['konrad'], spiel: {'konrad': DiaRolle.kommt(['geben', ''])}),
    ],
  },
  'zartbitter': {
    'eugenie': [
      _frueher('am_schreibtisch', ['eugenie'], spiel: {'eugenie': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _dunkel('an_der_rechenmaschine', ['eugenie'], spiel: {'eugenie': DiaRolle.steht(['uhr'], geht: 5, tempo: 1.2)}),
      _frueher('bei_ferdinand', ['ferdinand'], spiel: {'ferdinand': DiaRolle.steht(['tasse', 'zuhoeren'], zu: '')}),
      _nacht('am_grossen_kessel', ['eugenie'], spiel: {'eugenie': DiaRolle.steht(['geben', 'umsehen'])}),
      _still('bei_ferdinand', 'ferdinand', 'eugenie'),
      _hell('an_der_rechenmaschine', ['eugenie'], spiel: {'eugenie': DiaRolle.kommt(['notiz', ''])}),
    ],
    'kaspar': [
      _frueher('an_der_bretterwand', ['kaspar'], spiel: {'kaspar': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _dunkel('am_grossen_rad', ['kaspar'], spiel: {'kaspar': DiaRolle.steht(['geben'], geht: 5, tempo: 1.2)}),
      _frueher('bei_ferdinand', ['ferdinand'], spiel: {'ferdinand': DiaRolle.steht(['tasse', 'zuhoeren'], zu: '')}),
      _nacht('am_grossen_kessel', ['kaspar'], spiel: {'kaspar': DiaRolle.steht(['bueckt', 'geben', 'umsehen'])}),
      _still('bei_ferdinand', 'ferdinand', 'kaspar'),
      _hell('am_grossen_rad', ['kaspar'], spiel: {'kaspar': DiaRolle.kommt(['geben', ''])}),
    ],
    'rosalie': [
      _frueher('am_maltisch', ['rosalie'], spiel: {'rosalie': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _dunkel('am_sprachrohr', ['rosalie'], spiel: {'rosalie': DiaRolle.steht(['geben'], geht: 5, tempo: 1.2)}),
      _frueher('bei_ferdinand', ['ferdinand'], spiel: {'ferdinand': DiaRolle.steht(['tasse', 'zuhoeren'], zu: '')}),
      _nacht('am_grossen_kessel', ['rosalie'], spiel: {'rosalie': DiaRolle.steht(['geben', 'umsehen'])}),
      _still('bei_ferdinand', 'ferdinand', 'rosalie'),
      _hell('am_sprachrohr', ['rosalie'], spiel: {'rosalie': DiaRolle.kommt(['geben', 'zuhoeren'])}),
    ],
    'valentin': [
      _frueher('am_putzbord', ['valentin'], spiel: {'valentin': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _dunkel('am_marmortisch', ['valentin'], spiel: {'valentin': DiaRolle.steht(['geben'], geht: 5, tempo: 1.2)}),
      _frueher('bei_ferdinand', ['ferdinand'], spiel: {'ferdinand': DiaRolle.steht(['tasse', 'zuhoeren'], zu: '')}),
      _nacht('am_grossen_kessel', ['valentin'], spiel: {'valentin': DiaRolle.steht(['geben', 'bueckt', 'umsehen'])}),
      _still('bei_ferdinand', 'ferdinand', 'valentin'),
      _hell('am_marmortisch', ['valentin'], spiel: {'valentin': DiaRolle.kommt(['geben', 'umsehen'])}),
    ],
  },
  'maskenball': {
    'fiammetta': [
      _frueher('am_werktisch', ['fiammetta'], spiel: {'fiammetta': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _frueher('am_lesesessel', ['leone'], spiel: {'leone': DiaRolle.steht(['reden', 'notiz'], zu: '')}),
      _still('am_lesesessel', 'leone', 'fiammetta'),
      _dunkel('an_den_gipskoepfen', []),
      _hell('im_ballsaal', ['fiammetta'], zoom: 1.7, spiel: {'fiammetta': DiaRolle.kommt(['jubel', 'winken', 'hurra'], zu: '')}),
      _nacht('im_dienergang', ['fiammetta'], spiel: {'fiammetta': DiaRolle.kommt(['geben', 'umsehen'], tempo: 2.2)}),
    ],
    'ginevra': [
      _frueher('am_schreibtisch', ['ginevra'], spiel: {'ginevra': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _frueher('am_lesesessel', ['leone'], spiel: {'leone': DiaRolle.steht(['reden', 'notiz'], zu: '')}),
      _still('am_lesesessel', 'leone', 'ginevra'),
      _dunkel('im_spiegelgang', []),
      _hell('im_ballsaal', ['ginevra'], zoom: 1.7, spiel: {'ginevra': DiaRolle.kommt(['jubel', 'winken', 'hurra'], zu: '')}),
      _nacht('im_dienergang', ['ginevra'], spiel: {'ginevra': DiaRolle.kommt(['geben', 'umsehen'], tempo: 2.2)}),
    ],
    'nico': [
      _frueher('an_der_seekiste', ['nico'], spiel: {'nico': DiaRolle.steht(['notiz', 'umsehen'])}),
      _frueher('am_lesesessel', ['leone'], spiel: {'leone': DiaRolle.steht(['reden', 'notiz'], zu: '')}),
      _still('am_lesesessel', 'leone', 'nico'),
      _dunkel('am_wassertor', []),
      _hell('im_ballsaal', ['nico'], zoom: 1.7, spiel: {'nico': DiaRolle.kommt(['jubel', 'winken', 'hurra'], zu: '')}),
      _nacht('im_dienergang', ['nico'], spiel: {'nico': DiaRolle.kommt(['zuhoeren', 'umsehen'], tempo: 2.2)}),
    ],
    'tazio': [
      _frueher('in_der_ankleide', ['tazio'], spiel: {'tazio': DiaRolle.steht(['notiz', 'verschraenkt'])}),
      _frueher('am_lesesessel', ['leone'], spiel: {'leone': DiaRolle.steht(['reden', 'notiz'], zu: '')}),
      _still('am_lesesessel', 'leone', 'tazio'),
      _dunkel('an_der_hutschachtel', []),
      _hell('im_ballsaal', ['tazio'], zoom: 1.7, spiel: {'tazio': DiaRolle.kommt(['jubel', 'winken', 'hurra'], zu: '')}),
      _nacht('im_dienergang', ['tazio'], spiel: {'tazio': DiaRolle.kommt(['geben', 'bueckt'], tempo: 2.2)}),
    ],
  },
};

/// Je Akte und Täter der Satz, mit dem jedes Bild beginnt (ab 0 gezählt). Deutsch und Englisch
/// haben gleich viele Sätze.
const Map<String, Map<String, List<int>>> _saetze = {
  'gewoelbe': {
    'merle': [0, 3, 5, 9, 12, 14],
  },
  'ravensmoor': {
    'aerztin': [0, 5, 9, 10],
    'butler': [0, 4, 6, 9],
    'neffe': [0, 1, 2, 5, 8],
    'witwe': [0, 3, 5, 7],
  },
  'nachtexpress': {
    'countess': [0, 3, 4, 6, 9],
    'secretary': [0, 2, 4, 6, 8],
    'singer': [0, 1, 2, 5, 7],
    'watchmaker': [0, 1, 3, 6, 7],
  },
  'blue_palm': {
    'dale': [0, 2, 5, 7],
    'frank': [0, 2, 5, 6, 7],
    'sol': [0, 2, 3, 4, 5],
    'viv': [0, 2, 3, 7, 8, 9],
  },
  'sendeschluss': {
    'bruno': [0, 1, 5, 7, 9],
    'thea': [0, 1, 6, 8, 9],
    'vera': [0, 2, 7, 9],
    'voss': [0, 1, 4, 6, 8, 9],
  },
  'abendfrieden': {
    'gisela': [0, 2, 4, 7, 11],
    'hannes': [0, 3, 6, 9, 11],
    'jutta': [0, 2, 6, 10, 11],
    'ruediger': [0, 3, 6, 9, 10],
  },
  'siegel': {
    'adelheid': [0, 3, 5, 8, 9, 11],
    'clara': [0, 3, 5, 8, 9, 10],
    'idris': [0, 4, 6, 9, 10, 12],
    'konrad': [0, 4, 6, 9, 10, 12],
  },
  'zartbitter': {
    'eugenie': [0, 3, 6, 9, 11, 12],
    'kaspar': [0, 4, 7, 10, 11, 13],
    'rosalie': [0, 4, 6, 9, 11, 13],
    'valentin': [0, 4, 7, 10, 13, 14],
  },
  'maskenball': {
    'fiammetta': [0, 4, 7, 8, 10, 13],
    'ginevra': [0, 4, 7, 8, 10, 13],
    'nico': [0, 4, 7, 8, 10, 13],
    'tazio': [0, 4, 7, 8, 10, 13],
  },
};

/// Der Text der Rückblende, geteilt nach den Bildern: Absatz n erzählt, was Bild n zeigt.
/// `null` ohne Regie.
List<String>? rueckblendeAbsaetze(PartyDaten daten, String pfad, String text) {
  final ab = _saetze[daten.fall]?[pfad];
  if (ab == null) return null;
  final beginn = [0, for (final m in RegExp('[.!?][“”"’]?\\s+(?=[A-ZÄÖÜ„“"])').allMatches(text)) m.end];
  if (ab.last >= beginn.length) return null;
  return [for (var i = 0; i < ab.length; i++) text.substring(beginn[ab[i]], i + 1 < ab.length ? beginn[ab[i + 1]] : null).trim()];
}

/// Die Bilder der Rückblende, wenn [pfad] es war; `null` bei Akten mit
/// Simulation und ohne Regie.
Diashow? rueckblendebilder(PartyDaten daten, String pfad) {
  if (daten.kanon.hatSimulation) return null;
  final dias = _akten[daten.fall]?[pfad];
  return dias == null ? null : Diashow.ausBildern(daten.fall, dias);
}

/// Die Rückblende als ablaufende Bilder: Sie wechseln von selbst, das letzte
/// bleibt stehen. Antippen oder der Knopf oben zeigt das nächste, am Ende
/// beginnt es von vorn. Mit „Bewegung reduzieren“ wechselt nichts von selbst.
/// So setzt ein Bildschirm die Rückblende selbst zusammen: das laufende Bild und seine Bedienung.
typedef RueckblendeRahmen = Widget Function(BuildContext context, Widget bild, Widget bedienung);

class RueckblendeBilder extends StatefulWidget {
  const RueckblendeBilder({super.key, required this.daten, required this.show, this.absaetze, this.onBild, this.rahmen});

  final PartyDaten daten;
  final Diashow show;

  /// Der Text zu jedem Bild ([rueckblendeAbsaetze]): Ein Bild steht so lange, wie man zum Lesen oder Vorlesen braucht.
  final List<String>? absaetze;

  /// Dieses Bild ist jetzt zu sehen.
  final ValueChanged<int>? onBild;

  /// Ohne Angabe steht die Bedienung über dem Bild.
  final RueckblendeRahmen? rahmen;

  /// So lange steht ein Bild, zu dem kein Text gehört.
  static const dauer = Duration(seconds: 9);

  /// So lange liest die Stimme an einem Absatz: gut sechzehn Zeichen je Sekunde.
  static Duration lesezeit(String absatz) => Duration(milliseconds: (absatz.length * 61).clamp(4500, 26000));

  @override
  State<RueckblendeBilder> createState() => _RueckblendeBilderState();
}

class _RueckblendeBilderState extends State<RueckblendeBilder> {
  int _nr = 0;
  Timer? _uhr;
  bool _ruhig = true;

  /// Im Browser entsteht jeder Ort erst nach und nach: Die Zeit eines Bildes zählt, wenn es zu sehen ist.
  bool _da = !Schonung.an;

  bool get _letztes => _nr >= widget.show.dias.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ruhig = MBewegung.ruhig(context);
    if (ruhig == _ruhig && _uhr != null) return;
    _ruhig = ruhig;
    _stellen();
  }

  void _stellen() {
    _uhr?.cancel();
    _uhr = _ruhig || _letztes || !_da ? null : Timer(widget.absaetze == null ? RueckblendeBilder.dauer : RueckblendeBilder.lesezeit(widget.absaetze![_nr]), _weiter);
  }

  void _bereit(bool da) {
    _da = da;
    if (mounted) _stellen();
  }

  void _weiter() {
    if (!mounted) return;
    setState(() => _nr = _letztes ? 0 : _nr + 1);
    widget.onBild?.call(_nr);
    _stellen();
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dias = widget.show.dias;
    String ui(String kennung) => rundenTexte[kennung] ?? widget.daten.texte.baustein(kennung);
    final graph = widget.daten.kanon.graph;
    final raum = graph.raeume[graph.orte[dias[_nr].kamera.ort]?.raum]?.anzeigename ?? '';
    final zaehler = ui('ui.intro.bild').replaceAll('{nr}', '${_nr + 1}').replaceAll('{anzahl}', '${dias.length}');
    final bedienung = Row(
      children: [
        Expanded(
          // Die Zeile liegt im festen Bildkasten und wächst mit der Schrift nur begrenzt.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.4,
            child: Text(
              raum.isEmpty ? zaehler : '$raum · $zaehler',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MRohSchrift.knopf.copyWith(fontSize: 18, color: MRoh.papier, shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)]),
            ),
          ),
        ),
        FilmTaste(
          key: const ValueKey('rueckblende-naechstes'),
          text: ui(_letztes ? 'ui.rueckblende.nochmal' : 'ui.intro.naechstes'),
          icon: _letztes ? Icons.replay_rounded : Icons.skip_next_rounded,
          onTap: _weiter,
        ),
      ],
    );
    final bild = GestureDetector(
      excludeFromSemantics: true,
      onTap: _weiter,
      child: DiashowAnsicht(daten: widget.daten, show: widget.show, nr: _nr, abzug: false, beschriftung: zaehler, onBereit: _bereit),
    );
    if (widget.rahmen case final r?) return r(context, bild, bedienung);
    return ColoredBox(
      color: const Color(0xFF0B0A0E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Padding(padding: const EdgeInsets.fromLTRB(12, 2, 6, 2), child: bedienung), Expanded(child: bild)],
      ),
    );
  }
}

/// Runde Taste über einem Film: nächstes Bild, noch einmal.
class FilmTaste extends StatelessWidget {
  const FilmTaste({super.key, required this.text, required this.icon, required this.onTap});

  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: text,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: MFarben.von(context).grund.withValues(alpha: 0.7),
          foregroundColor: MFarben.von(context).akzent,
          side: BorderSide(color: MFarben.von(context).akzent, width: 1.5),
          minimumSize: const Size.square(MMass.tippflaeche),
        ),
        icon: Icon(icon),
      );
}

/// Die Rückblende als Pressefoto: schmaler schwarzer Rand, darunter die
/// Bildunterschrift. Fester Kasten, mindestens 240 px, sonst ein Teil der
/// Höhe; so beginnt der Text darunter noch über der Fußleiste (B7).
class RueckblendeFoto extends StatelessWidget {
  const RueckblendeFoto({super.key, required this.unterschrift, required this.child});

  final String unterschrift;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF15120F),
              border: Border.all(color: MRoh.tinte.withValues(alpha: 0.6), width: 1.2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: SizedBox(
                height: math.max(MediaQuery.textScalerOf(context).scale(170).clamp(240.0, 340.0), MediaQuery.sizeOf(context).height * (MRahmen.doppelseite(context) ? 0.45 : 0.38)),
                // Eigene Ebene: Die Szene malt in jedem Bild neu, das Papier nicht.
                child: RepaintBoundary(child: child),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(unterschrift, style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.tinteLeise)),
        ],
      );
}
