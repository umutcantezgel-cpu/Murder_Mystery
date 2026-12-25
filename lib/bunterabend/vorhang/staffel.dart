import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../l10n/lookup.dart';
import '../tisch.dart' show Fallregel;

/// Wo man sich im Theater Nadelöhr umsehen kann, von oben nach unten.
enum Theaterort {
  schnuerboden(Icons.settings_input_component_rounded),
  licht(Icons.highlight_rounded),
  loge(Icons.star_rounded),
  garderobe(Icons.checkroom_rounded),
  maske(Icons.brush_rounded),
  souffleur(Icons.record_voice_over_rounded),
  graben(Icons.music_note_rounded),
  requisite(Icons.handyman_rounded),
  unterbuehne(Icons.stairs_rounded),
  kasse(Icons.confirmation_number_rounded);

  const Theaterort(this.zeichen);
  final IconData zeichen;

  String titel(L l) => switch (this) {
    schnuerboden => l.vorhang_ort_schnuerboden,
    licht => l.vorhang_ort_licht,
    loge => l.vorhang_ort_loge,
    garderobe => l.vorhang_ort_garderobe,
    maske => l.vorhang_ort_maske,
    souffleur => l.vorhang_ort_souffleur,
    graben => l.vorhang_ort_graben,
    requisite => l.vorhang_ort_requisite,
    unterbuehne => l.vorhang_ort_unterbuehne,
    kasse => l.vorhang_ort_kasse,
  };
}

/// Wie jemand geht: mit Absätzen, auf Gummi oder auf Filz.
enum Schritt { laut, quietscht, leise }

/// Jemand aus dem Ensemble. Was hier steht, weiß die Runde den ganzen Abend.
class Hausmensch {
  const Hausmensch(this.id, {required this.name, required this.rolle, required this.gross, required this.links, required this.schritt});
  final String id, name, rolle;
  final bool gross, links;
  final Schritt schritt;

  LookDef get look => lookAusDemTheater(id);

  String merkmale(L l) => [
    gross ? l.vorhang_gross : l.vorhang_klein,
    links ? l.vorhang_links : l.vorhang_rechts,
    switch (schritt) { Schritt.laut => l.vorhang_laut, Schritt.quietscht => l.vorhang_quietscht, Schritt.leise => l.vorhang_leise },
  ].join(' · ');
}

/// Wie jemand aus dem Theater Nadelöhr aussieht, auch außerhalb der Staffel: Kassandra sitzt an der Abendkasse.
LookDef lookAusDemTheater(String id) => _looks[id]!;

const _looks = {
  'pankraz': LookDef(coat: '#4A5A6B', skin: '#D9A884', hair: '#5A3E2B', hat: 'cap', build: 'broad', gender: 'm', clothing: 'Blaue Latzhose, kariertes Hemd', feature: 'Buschiger Schnurrbart, kräftiges Kinn'),
  'melusine': LookDef(coat: '#B8576A', skin: '#F0CDB0', hair: '#C9743A', hat: 'bun', build: 'small', gender: 'w', clothing: 'Rosa Kittel, Halstuch', feature: 'Lachfalten, Sommersprossen'),
  'hyazinth': LookDef(coat: '#3E4658', skin: '#C98F68', hair: '#1F1A22', build: 'slim', gender: 'm', clothing: 'Dunkelblaue Arbeitsjacke, Rollkragenpullover', feature: 'Runde Brille, glatt rasiert'),
  'ludmilla': LookDef(coat: '#6A8071', skin: '#E9C4A6', hair: '#A59A90', hat: 'bun', build: 'small', gender: 'w', clothing: 'Grüne Strickjacke mit Brosche', feature: 'Brille an einer Kette, Perlenkette'),
  'zinnober': LookDef(coat: '#A33A2A', skin: '#E2B290', hair: '#241A1E', hat: 'top', build: 'tall', gender: 'm', clothing: 'Roter Frack mit Weste und Fliege', feature: 'Spitzbart, Schnurrbart'),
  'mirabelle': LookDef(coat: '#2F8F8C', skin: '#8A5A3C', hair: '#1D1414', hat: 'bun', build: 'slim', gender: 'w', clothing: 'Türkises Kleid mit Pailletten', feature: 'Lachfalten'),
  'kassandra': LookDef(coat: '#6A4C86', skin: '#E7BE9E', hair: '#3A2C34', hat: 'kopftuch', build: 'small', gender: 'w', clothing: 'Violette Bluse, Halstuch', feature: 'Dunkler Lippenstift, Perlenohrringe'),
  'purzel': LookDef(coat: '#E09A2C', skin: '#F2D3BC', hair: '#C8382E', hat: 'bowler', build: 'small', gender: 'm', clothing: 'Orangefarbene Weste, kariertes Hemd, Halstuch', feature: 'Rote Nase, Sommersprossen'),
  'halbton': LookDef(coat: '#2A2C38', skin: '#E6BB9C', hair: '#D9D4CC', build: 'tall', gender: 'm', clothing: 'Schwarzer Frack mit weißer Fliege', feature: 'Koteletten, randlose Brille'),
  'adelgunde': LookDef(coat: '#7A2F3A', skin: '#EFCDB2', hair: '#E6E1DA', hat: 'cloche', build: 'tall', gender: 'w', clothing: 'Weinrotes Kleid, Strickjacke', feature: 'Brille, Perlenkette'),
  'philomena': LookDef(coat: '#2F6F73', skin: '#F0C9A4', hair: '#A4472E', gender: 'w', hat: 'top', clothing: 'Frack mit Weste und Fliege'),
  'lambert': LookDef(coat: '#2B2A33', skin: '#E3B794', hair: '#8D8780', build: 'tall', gender: 'm', clothing: 'Schwarzer Frack mit weißer Fliege', feature: 'Schnurrbart, Lachfalten, müde Augen'),
};

/// Ein Abend der Staffel.
class Folge {
  Folge(this.nr, Map<String, dynamic> j, String s)
    : titel = _t(j['titel'], s),
      vorspiel = [for (final t in j['vorspiel'] as List) _t(t, s)],
      leute = [for (final p in (j['leute'] as List).cast<Map<String, dynamic>>()) (wer: p['wer'] as String, sagt: _t(p['sagt'], s))],
      orte = [for (final o in (j['orte'] as List).cast<Map<String, dynamic>>()) (ort: Theaterort.values.byName(o['ort'] as String), text: _t(o['text'], s))],
      loesung = [for (final z in (j['loesung'] as List).cast<Map<String, dynamic>>()) (wer: z['wer'] as String, text: _t(z['text'], s))],
      zettel = _t(j['zettel'], s),
      tat = j['tat'] as int;

  static String _t(Object? j, String s) => (j! as Map)[s == 'de' ? 'de' : 'en'] as String;

  final int nr;
  final String titel, zettel;
  final List<String> vorspiel;
  final List<({String wer, String sagt})> leute;
  final List<({Theaterort ort, String text})> orte;
  final List<({String wer, String text})> loesung;

  /// Wer es war, als Platz in [leute].
  final int tat;

  Fallregel get regel => (leute: leute.length, orte: orte.length, tat: tat);
}

/// „Hinter dem Vorhang“: das Ensemble und seine zwölf Abende, aus `content/bunterabend/staffel.json`.
class Staffel {
  Staffel(Map<String, dynamic> j, String sprache)
    : leute = {
        for (final MapEntry(key: id, value: p) in (j['leute'] as Map<String, dynamic>).entries)
          id: Hausmensch(id, name: p['name'] as String, rolle: Folge._t(p['rolle'], sprache), gross: p['groesse'] == 'gross', links: p['hand'] == 'links', schritt: Schritt.values.byName(p['schritt'] as String)),
      },
      folgen = [for (final (i, f) in (j['folgen'] as List).indexed) Folge(i, f as Map<String, dynamic>, sprache)];

  final Map<String, Hausmensch> leute;
  final List<Folge> folgen;
}
