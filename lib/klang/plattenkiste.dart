import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show liederMitWorten, musikNurGross;

import '../detektei/schreibtisch.dart' show GanzeWorte;
import '../l10n/lookup.dart';
import '../meta/meta_store.dart' show AkteStand, MetaStore;
import '../stil/stil.dart';
import 'klang.dart';
import 'regie.dart';

/// Eine Schallplatte: Stück, Titel und die Akte, die sie mitbringt.
class Platte {
  const Platte(this.musik, this.titel, this.farbe, {this.akte, this.ende, this.kapitel, this.rueckseite, this.zugabe, this.rueck = 'ruhig', this.rueckstueck, this.zugabestueck});

  final String musik;
  final String titel;
  final Color farbe;

  /// Muss gespielt sein, damit die Platte in der Kiste liegt; `null`: von Anfang an da.
  final String? akte;

  /// Ein Ende, das in irgendeiner Akte erreicht sein muss.
  final String? ende;

  /// Kapitel der langen Geschichte, das zu Ende gespielt sein muss, oder etwas
  /// anderes, das man geschafft hat; siehe [geschafft].
  final String? kapitel;

  /// Titel der B-Seite: die ruhige Fassung aus den Gesprächsrunden.
  final String? rueckseite;

  /// Titel der Zugabe auf der B-Seite: das Stück zum Suchen aus den langen Kapiteln.
  final String? zugabe;

  /// Welche Fassung auf der B-Seite liegt.
  final String rueck;

  /// Eigene Stücke für B-Seite und Zugabe, wenn sie anders heißen als die A-Seite.
  final String? rueckstueck, zugabestueck;

  /// Musik der B-Seite.
  String get rueckmusik => rueckstueck ?? '${musik}_$rueck';
  String get zugabemusik => zugabestueck ?? '${musik}_spur';

  /// Handys haben die großen Stücke nicht dabei, dort fehlt die Platte ganz.
  bool get dabei => _aufDemGeraet(musik) && (_gross || !liederMitWorten.contains(musik));

  static bool get _gross => kIsWeb || defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS;
  static bool _aufDemGeraet(String stueck) => _gross || !musikNurGross.contains(stueck);

  /// Titel dessen, was von dieser Platte gerade läuft; sonst der der A-Seite.
  String titelZu(String auf) => (auf == rueckmusik ? rueckseite : auf == zugabemusik ? zugabe : null) ?? titel;

  bool liegtAuf(String auf) => auf == musik || auf == rueckmusik || auf == zugabemusik;

  /// Was der nächste Tipp auflegt, wenn gerade [auf] läuft: erst die A-Seite,
  /// dann die B-Seite und ihre Zugabe, dann wieder die Titelmusik (`null`).
  String? naechste(String auf) => switch (auf) {
        _ when auf == musik => rueckseite == null ? null : rueckmusik,
        _ when auf == rueckmusik => zugabe == null || !_aufDemGeraet(zugabemusik) ? null : zugabemusik,
        _ when auf == zugabemusik => null,
        _ => musik == 'detektei' ? null : musik,
      };

  bool frei(Map<String, AkteStand> akten, [bool Function(String kapitel)? fertig]) => switch ((akte, ende, kapitel)) {
        (final a?, _, _) => (akten[a]?.gespielt ?? 0) > 0,
        (_, final e?, _) => akten.values.any((s) => s.enden.contains(e)),
        (_, _, final k?) => fertig?.call(k) ?? false,
        _ => true,
      };
}

/// Ob [was] geschafft ist, was eine Platte aus der langen Geschichte verlangt: ein
/// Kapitel, `altstadt` (jemandem einen Gefallen getan), `lichterfest` (gefeiert),
/// `beschattung:<id>` (ein Auftrag erledigt) oder `spiel:<teil>` (in einem Spielteil
/// außerhalb der Akten einmal bis zum Ende gekommen).
bool geschafft(MetaStore meta, String was) => switch (was) {
      'altstadt' => (meta.altstadt?['erledigt'] as List?)?.isNotEmpty ?? false,
      'lichterfest' => (meta.altstadt?['merker'] as List?)?.contains('lichterfest') ?? false,
      _ when was.startsWith('beschattung:') => meta.beschattungErledigt(was.substring(12)),
      'spiel:knobeln' => meta.naechte.isNotEmpty || meta.kabinett.sterne > 0 || meta.zeitung.sterne > 0,
      'spiel:tisch' => meta.alibi.spiele + meta.augenzeuge.spiele + meta.geruecht.spiele + meta.maulwurf.spiele + meta.vogelfrei.runden + meta.bunterabend.abende + meta.stammrunde.runden.length > 0 || meta.augenzeuge.sterne > 0,
      'spiel:hoeren' => meta.baender.isNotEmpty || meta.sendungen.isNotEmpty || meta.kurzkrimis.isNotEmpty,
      'spiel:peilen' => meta.peilungen.isNotEmpty,
      'spiel:vorhang' => meta.bunterabend.warHinten,
      'spiel:kasse' => meta.kasse?.isNotEmpty ?? false,
      'spiel:kino' => meta.kino.fertig > 0,
      'spiel:hotel' => meta.hotel.alleSterne > 0,
      'spiel:gesucht' => meta.gesucht.spiele > 0,
      'spiel:passagiere' => meta.passagiere.reise != null || meta.passagiere.kartei.isNotEmpty,
      'spiel:passagiere_tisch' => meta.passagiere.kartei.isNotEmpty,
      'spiel:maulwurf' => meta.maulwurf.spiele > 0,
      'spiel:stammrunde' => meta.stammrunde.runden.isNotEmpty,
      'spiel:vogelfrei' => meta.vogelfrei.partien + meta.vogelfrei.runden > 0,
      'spiel:elstern' => meta.elstern.gefasst + meta.elstern.entwischt > 0,
      'spiel:kalender' => meta.kalender.blaetter > 0,
      'spiel:butler' => meta.butler.dienste > 0,
      'spiel:rueckwaerts' => meta.rueckwaerts.geschafft > 0,
      'spiel:boule' => ((meta.altstadt?['boule'] as Map?)?['bilanz'] as Map?)?.isNotEmpty ?? false,
      'spiel:gericht' => meta.verhandelt,
      'spiel:buero' => (meta.buero['besucht'] as Map?)?.isNotEmpty ?? false,
      _ => meta.ermittlungFertig(was) != null,
    };

/// Alle Platten in der Reihenfolge der Kiste. Titel wie in
/// `packages/mordakte_klang/HERKUNFT.md`.
const platten = [
  Platte('detektei', 'Nach Mitternacht', Color(0xFFE8A33D), rueckseite: 'Licht im zweiten Stock', rueck: 'abend', zugabe: 'Siebenunddreißig Stufen'),
  Platte('schlosskeller', 'Geisterwalzer', Color(0xFFFF9329), akte: 'schlosskeller', rueckseite: 'Spieluhr im Dunkeln', zugabe: 'Auf Zehenspitzen'),
  Platte('gewoelbe', 'Passacaglia auf Schartenfels', Color(0xFF7FA7D9), akte: 'gewoelbe', rueckseite: 'Am erloschenen Kamin', zugabe: 'Wendeltreppe'),
  Platte('ravensmoor', 'Die Standuhr', Color(0xFF6FC3C8), akte: 'ravensmoor', rueckseite: 'Das Haus schläft', zugabe: 'Neun kalte Zimmer'),
  Platte('nachtexpress', 'Schlafwagen-Swing', Color(0xFFC9A66B), akte: 'nachtexpress', rueckseite: 'Barwagen, drei Uhr', zugabe: 'Von Wagen zu Wagen'),
  Platte('blue_palm', 'Zimmer 7', Color(0xFF3FD1C9), akte: 'blue_palm', rueckseite: 'Stromausfall', zugabe: 'Eismaschine'),
  Platte('sendeschluss', 'Bitte warten', Color(0xFFE0574A), akte: 'sendeschluss', rueckseite: 'Leeres Studio', zugabe: 'Hinter den Kulissen'),
  Platte('abendfrieden', 'Ruheprobe', Color(0xFF8FBF5A), akte: 'abendfrieden', rueckseite: 'Letzte Lampions', zugabe: 'Heckenhöhe'),
  Platte('siegel', 'Tal des Mondes', Color(0xFFD9583B), akte: 'siegel', rueckseite: 'Glut', zugabe: 'Quadrat C, Fund vier'),
  Platte('zartbitter', 'Vierhundert Nikoläuse', Color(0xFFD6336C), akte: 'zartbitter', rueckseite: 'Zwei Löffel Zucker', zugabe: 'Krümel auf Marmor'),
  Platte('maskenball', 'Zwanzig Minuten Sonne', Color(0xFFF7CE68), akte: 'maskenball', rueckseite: 'Wer tanzt da?', zugabe: 'Auf Strümpfen über Marmor'),
  Platte('aufloesung', 'Der Regen lässt nach', Color(0xFFF6C77E), ende: 'ende_meister'),
  Platte('aufloesung_dunkel', 'Zu spät', Color(0xFF9AA0A8), ende: 'ende_justizirrtum'),
  // Aus der langen Geschichte.
  // Die langen Kapitel der Fälle: je Haus drei Stücke, auf einer Platte, wenn die Nacht vorbei ist.
  Platte('neunzehn_loeffel', 'Neunzehn Löffel', Color(0xFFE9A35C), kapitel: 'schlosskeller_09', rueckseite: 'Das zwölfte Brot', rueckstueck: 'zwoelftes_brot', zugabe: 'Rosa wie Zuckerguss', zugabestueck: 'zuckerguss'),
  Platte('zwanzig_decken', 'Zwanzig Decken', Color(0xFF9C8A6E), kapitel: 'gewoelbe_09', rueckseite: 'Spiegelverkehrt', rueckstueck: 'spiegelverkehrt', zugabe: 'Sieben Spuren', zugabestueck: 'sieben_spuren'),
  Platte('vier_minuten_ei', 'Ein Ei, vier Minuten', Color(0xFFE8C66A), kapitel: 'ravensmoor_09', rueckseite: 'Der Tellertrockner', rueckstueck: 'gassenhauer', zugabe: 'Silas rudert', zugabestueck: 'silas_rudert'),
  Platte('bis_an_die_fenster', 'Bis an die Fenster', Color(0xFFB9C9DC), kapitel: 'nachtexpress_09', rueckseite: 'Veilchen', rueckstueck: 'veilchen', zugabe: 'Er rollt', zugabestueck: 'er_rollt'),
  Platte('vierzig_schwaene', 'Vierzig Schwäne', Color(0xFFE88FB4), kapitel: 'blue_palm_09', rueckseite: 'Frisch gewaschen', rueckstueck: 'frisch_gewaschen', zugabe: 'Der Pelikan bleibt', zugabestueck: 'pelikan'),
  Platte('klebeband_viereck', 'Ein Viereck aus Klebeband', Color(0xFFD9D3C2), kapitel: 'sendeschluss_09', rueckseite: 'Leere Bügel', rueckstueck: 'leere_buegel', zugabe: 'Suppe um eins', zugabestueck: 'suppe_um_eins'),
  Platte('keine_glocke', 'Keine Glocke', Color(0xFFC7B65A), kapitel: 'abendfrieden_09', rueckseite: 'Himmelblau', rueckstueck: 'himmelblau', zugabe: 'Sonntag am Lehmofen', zugabestueck: 'lehmofen'),
  Platte('vanille', 'Vanille', Color(0xFFE6D3A3), kapitel: 'siegel_09', rueckseite: 'Einmal in der Minute', rueckstueck: 'einmal_je_minute', zugabe: 'Zwei Dörfer weiter', zugabestueck: 'zwei_doerfer'),
  Platte('ball_vertretung', 'Exzellenz von Vertretung', Color(0xFFE9B44C), kapitel: 'maskenball_01', rueckseite: 'Vier Dutzend Kerzen', rueckstueck: 'ball_furlana', zugabe: 'Zwanzig Striche', zugabestueck: 'ball_striche'),
  Platte('ball_statuen', 'Wer sich rührt, ist raus', Color(0xFF7FB7BE), kapitel: 'maskenball_03'),
  Platte('ball_kork', 'Bis zum Komma', Color(0xFFD9A066), kapitel: 'maskenball_04', rueckseite: 'Der Onkel, der das Salz zählte', rueckstueck: 'ball_onkel'),
  Platte('ball_spiegel', 'Sieben Spiegel', Color(0xFFBFC7D9), kapitel: 'maskenball_05', rueckseite: 'Das hohe C', rueckstueck: 'ball_hohes_c'),
  Platte('ball_neunter', 'Der Neunte', Color(0xFF5B6C8F), kapitel: 'maskenball_06', rueckseite: 'Das Blaue Zimmer', rueckstueck: 'ball_blau'),
  Platte('ball_kind', 'Wie man ein Kind hält', Color(0xFFE3B7A0), kapitel: 'maskenball_07'),
  Platte('ball_briefe', 'Dreißig Briefe', Color(0xFFB5483A), kapitel: 'maskenball_08', rueckseite: 'Zur Blauen Auster', rueckstueck: 'ball_auster'),
  Platte('ball_letzter', 'Der letzte Tanz', Color(0xFFF2D38A), kapitel: 'maskenball_09', rueckseite: 'Aschermittwoch', rueckstueck: 'ball_asche'),
  Platte('geschichte', 'Die andere Hälfte', Color(0xFFB7A58C), kapitel: 'geschichte_01', rueckseite: 'Fünf Dienstbücher', rueckstueck: 'archiv', zugabe: 'Kopf über Papier', zugabestueck: 'raetsel'),
  Platte('geschichte_auftakt', 'Fünf Laternen', Color(0xFF7C8FA6), kapitel: 'geschichte_01'),
  Platte('kontor', 'Wir schneiden nur', Color(0xFF6B7F8C), kapitel: 'geschichte_03', rueckseite: 'Das ganze Blatt', rueckstueck: 'gestaendnis'),
  Platte('museum', 'Guten Abend, Stopfpilz', Color(0xFFD8B24A), kapitel: 'geschichte_05'),
  Platte('paris', 'Dreißig Schritte Schnee', Color(0xFF9FB6CF), kapitel: 'nachtexpress_09'),
  Platte('frag_mich_nicht', 'Frag mich nicht', Color(0xFFE77C8E), kapitel: 'blue_palm_09'),
  Platte('bahnhof', 'Zwanzig Uhr vier', Color(0xFF7E9B6A), kapitel: 'geschichte_06'),
  Platte('kammerspiele', 'Zwanzig Minuten Pause', Color(0xFF7FB2D6), kapitel: 'geschichte_07'),
  Platte('einer_mehr', 'Einer mehr', Color(0xFFC4574E), kapitel: 'geschichte_08'),
  Platte('donnerstag', 'Ist schon Donnerstag?', Color(0xFF9A86C2), kapitel: 'geschichte_09'),
  Platte('hundert_stuehle', 'Hundert Stühle', Color(0xFFC9A24B), kapitel: 'geschichte_10'),
  Platte('fuenf_leitungen', 'Fünf Leitungen', Color(0xFF5FA8A0), kapitel: 'geschichte_11', rueckseite: 'Nachdenken', rueckstueck: 'nachdenken'),
  Platte('ganz', 'Ganz', Color(0xFFF2DDB0), kapitel: 'geschichte_12', rueckseite: 'Danach', rueckstueck: 'danach'),
  // Das zweite Buch.
  Platte('zwei_stuehle', 'Zwei Stühle', Color(0xFFB5533C), kapitel: 'geschichte_13'),
  Platte('bis_mitternacht', 'Bis Mitternacht', Color(0xFFE2C35A), kapitel: 'geschichte_14'),
  Platte('tauwetter', 'Guten Morgen, Frau Zumbusch', Color(0xFF8FC3C9), kapitel: 'geschichte_15'),
  Platte('fruehstueck', 'Frühstück auf dem Wasser', Color(0xFF6FA3B8), kapitel: 'geschichte_16', rueckseite: 'Luft holen', rueckstueck: 'atempause', zugabe: 'Zwei Enden', zugabestueck: 'zwei_enden'),
  Platte('unterwegs', 'Unterwegs', Color(0xFF7FA05A), kapitel: 'geschichte_17', rueckseite: 'Siebenundzwanzig Haltestellen', rueckstueck: 'haltestellen'),
  Platte('glueck_auf', 'Glück auf', Color(0xFFD8B25E), kapitel: 'geschichte_18', rueckseite: 'Geleucht', rueckstueck: 'geleucht', zugabe: 'Dreimal heißt: Ich bin da', zugabestueck: 'dreimal'),
  Platte('freibad', 'Fünfundsiebzig Sommer', Color(0xFF3FA7D6), kapitel: 'geschichte_19', rueckseite: 'Waldmeister und Zitrone', rueckstueck: 'waldmeister', zugabe: 'Von hier', zugabestueck: 'von_hier'),
  Platte('windstille', 'Windstille', Color(0xFF5B7FA6), kapitel: 'geschichte_20', rueckseite: 'Nur eine Decke', rueckstueck: 'nur_eine_decke', zugabe: 'Letzter Halt', zugabestueck: 'letzter_halt'),
  Platte('sieben_b', 'Klasse sieben b', Color(0xFF5FA08C), kapitel: 'geschichte_21', rueckseite: 'Achtundzwanzig Sätze', rueckstueck: 'achtundzwanzig_saetze', zugabe: 'Da ist er', zugabestueck: 'da_ist_er'),
  Platte('alle_lachen', 'Alle lachen über', Color(0xFFC98A5B), kapitel: 'geschichte_22', rueckseite: 'Das freie Ende', rueckstueck: 'freies_ende', zugabe: 'Guten Abend, alle zehn', zugabestueck: 'alle_zehn'),
  Platte('mit_mir', 'Und meine Laterne mit', Color(0xFFE0A24A), kapitel: 'geschichte_23', rueckseite: 'Vierzehn Fuhren', rueckstueck: 'vierzehn_fuhren', zugabe: 'Angekommen', zugabestueck: 'angekommen'),
  Platte('ohne_absender', 'Ohne Absender', Color(0xFFE3B21C), kapitel: 'geschichte_24', rueckseite: 'Achtundzwanzig Lampen', rueckstueck: 'achtundzwanzig', zugabe: 'Ein Wort', zugabestueck: 'ein_wort'),
  Platte('zwoelf_karten', 'Zwölf Karten', Color(0xFFF4EAD5), kapitel: 'geschichte_24', rueckseite: 'Die längste Nacht', rueckstueck: 'laengste_nacht', zugabe: 'Längsseits', zugabestueck: 'laengsseits'),
  // „Zartbitter 1908“, die lange Ermittlung.
  Platte('zart_stunde', 'Für eine Stunde', Color(0xFFA6673F), kapitel: 'zartbitter_09', rueckseite: 'Filzschuhe', rueckstueck: 'zart_runde', zugabe: 'Klonk', zugabestueck: 'zart_klonk'),
  Platte('spiel_gericht', 'Die andere Hälfte des Satzes', Color(0xFF8A6A4A), kapitel: 'spiel:gericht'),
  // Aus der Altstadt.
  Platte('beschattung', 'Dreißig Schritte Abstand', Color(0xFF8C8FA8), kapitel: 'beschattung:mittwoch'),
  Platte('altstadt', 'Linie drei', Color(0xFFD9A441), kapitel: 'altstadt', rueckseite: 'Zweiundzwanzig Laternen', rueck: 'abend', zugabe: 'Ein Schirm zu viel', zugabestueck: 'altstadt_regen'),
  Platte('spiel_boule', 'Lauf, Gerda!', Color(0xFFB8C4CC), kapitel: 'spiel:boule'),
  Platte('lichterfest', 'Wer fängt an?', Color(0xFFF0B27A), kapitel: 'lichterfest'),
  // Aus den Spielteilen außerhalb der Akten.
  Platte('spiel_puppenhaus', 'Wer steht im Salon?', Color(0xFFE59BB0), kapitel: 'spiel:knobeln', rueckseite: 'Lauter kleine Schubladen', rueckstueck: 'spiel_kabinett', zugabe: 'Redaktionsschluss um sechs', zugabestueck: 'spiel_zeitung'),
  Platte('spiel_bunt', 'Dieser Vorhang klemmt nur manchmal', Color(0xFFC8423B), kapitel: 'spiel:tisch', rueckseite: 'Ganz woanders gewesen', rueckstueck: 'spiel_alibi', zugabe: 'Wer fertig ist, wird ungezogen', zugabestueck: 'spiel_wette'),
  Platte('spiel_sendung', 'Studio B, bitte Ruhe', Color(0xFF4F8A6B), kapitel: 'spiel:hoeren', rueckseite: 'Zwei verschiedene Schuhe', rueckstueck: 'spiel_ohr', zugabe: 'Einer fehlt noch', zugabestueck: 'spiel_runde'),
  Platte('foyer', 'Bitte Platz nehmen', Color(0xFFA8342F), kapitel: 'spiel:tisch'),
  Platte('spiel_bunt_hinten', 'Auf losen Brettern', Color(0xFFB88A3E), kapitel: 'spiel:vorhang'),
  Platte('spiel_kasse', 'Kassandra behält recht', Color(0xFFB3301F), kapitel: 'spiel:kasse'),
  Platte('spiel_kino', 'Einlass ab halb acht', Color(0xFFBFC9D9), kapitel: 'spiel:kino'),
  Platte('spiel_hotel', 'Zimmer frei', Color(0xFF7C6BA6), kapitel: 'spiel:hotel'),
  Platte('spiel_gesucht', 'Ich hab nur kurz geschaut', Color(0xFFE0A92E), kapitel: 'spiel:gesucht'),
  Platte('spiel_passagiere', 'Ohne Karte nach Süden', Color(0xFF3C8FA3), kapitel: 'spiel:passagiere'),
  Platte('spiel_passagiere_abend', 'Kapitänsdinner', Color(0xFFC9973F), kapitel: 'spiel:passagiere_tisch'),
  Platte('spiel_maulwurf', 'Alles sauber', Color(0xFF6E7F2E), kapitel: 'spiel:maulwurf'),
  Platte('spiel_stammrunde', 'Donnerstags um acht', Color(0xFFB4682E), kapitel: 'spiel:stammrunde'),
  Platte('spiel_kalender', 'Fünf vor acht', Color(0xFFD9B25A), kapitel: 'spiel:kalender'),
  Platte('spiel_elstern', 'Bitte zurücktreten', Color(0xFF3F5FA8), kapitel: 'spiel:elstern', rueckseite: 'Schlafwagen dritter Klasse', rueckstueck: 'spiel_elstern_abteil'),
  Platte('spiel_vogelfrei', 'Nachtflug', Color(0xFF4A4E8C), kapitel: 'spiel:vogelfrei', rueckseite: 'Kakao für alle', rueckstueck: 'spiel_wartesaal'),
  Platte('spiel_butler_2', 'Sehr wohl!', Color(0xFFB9507A), kapitel: 'spiel:butler', rueckseite: 'Nach dem letzten Gast', rueckstueck: 'spiel_butler', zugabe: 'Der ganze Flur läuft', zugabestueck: 'spiel_butler_4'),
  Platte('spiel_friedel', 'Zwölf Dinge im Keller', Color(0xFF7A4B8C), kapitel: 'spiel:rueckwaerts', rueckseite: 'Auf Socken', rueckstueck: 'spiel_rueckwaerts'),
  Platte('spiel_unruh', 'Die Uhr geht vor', Color(0xFF9B7A4A), kapitel: 'spiel:tisch', rueckseite: 'Ich sag es nur dir', rueckstueck: 'spiel_geruecht'),
  Platte('spiel_buero', 'Hier wird aufgemacht', Color(0xFFD98E4A), kapitel: 'spiel:buero'),
  Platte('spiel_peilwagen', 'Links ist es leiser', Color(0xFF6E86B8), kapitel: 'spiel:peilen', rueckseite: 'Zwei Wagen, ein Fuchs', rueckstueck: 'spiel_jagd', zugabe: 'Drei Sekunden Fenster', zugabestueck: 'spiel_augenzeuge'),
];

/// Plattenkiste im Profil: die Musik der gespielten Akten zum Auflegen. Was noch
/// fehlt, steht als eine einzige leere Hülle da, damit niemand vorab erfährt,
/// welche Akten und Enden es gibt.
class Plattenkiste extends StatelessWidget {
  const Plattenkiste({super.key, required this.akten, this.fertig});

  final Map<String, AkteStand> akten;

  /// Ob ein Kapitel der langen Geschichte zu Ende gespielt ist.
  final bool Function(String kapitel)? fertig;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final regie = Musikregie.instanz;
    final alle = [for (final p in platten) if (p.dabei) p];
    final da = [for (final p in alle) if (p.frei(akten, fertig)) p];
    return ListenableBuilder(
      listenable: Listenable.merge([regie.platte, Klang.instanz.an]),
      builder: (context, _) {
        final auf = regie.platte.value ?? 'detektei';
        return MBlatt(
          art: PapierArt.karteikarte,
          kopfLinie: 7,
          linien: false,
          neigung: 0.003,
          samen: 87,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GanzeWorte(l.platten_titel, style: MPapierSchrift.ueberschrift),
              const SizedBox(height: MMass.s8),
              Text(l.platten_hinweis, style: MPapierSchrift.leise),
              const SizedBox(height: MMass.s16),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final p in da)
                    _Huelle(
                      key: ValueKey('platte-${p.musik}'),
                      platte: p,
                      laeuft: p.liegtAuf(auf) && Klang.instanz.an.value,
                      titel: p.titelZu(auf),
                      onTap: () => regie.auflegen(p.naechste(auf)),
                    ),
                  if (da.length < alle.length) const _Huelle(key: ValueKey('platte-leer')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Plattenhülle mit herausschauender Scheibe; liegt die Platte auf, dreht sie sich.
class _Huelle extends StatefulWidget {
  const _Huelle({super.key, this.platte, this.titel, this.laeuft = false, this.onTap});

  final Platte? platte;

  /// Titel der Seite, die oben liegt.
  final String? titel;
  final bool laeuft;
  final VoidCallback? onTap;

  @override
  State<_Huelle> createState() => _HuelleState();
}

class _HuelleState extends State<_Huelle> with RuhigerTakt {
  /// 33⅓ Umdrehungen in der Minute.
  late final AnimationController _dreht = AnimationController(vsync: ruhig, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stelle();
  }

  @override
  void didUpdateWidget(_Huelle alt) {
    super.didUpdateWidget(alt);
    _stelle();
  }

  void _stelle() {
    final an = widget.laeuft && !MediaQuery.disableAnimationsOf(context);
    if (an == _dreht.isAnimating) return;
    an ? _dreht.repeat() : _dreht.stop();
  }

  @override
  void dispose() {
    _dreht.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final p = widget.platte;
    final titel = widget.titel ?? l.platten_leer;
    return Semantics(
      button: p != null,
      selected: widget.laeuft,
      label: widget.laeuft ? '$titel, ${l.platten_laeuft}' : titel,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: 128,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: widget.laeuft ? 1 : 0),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (context, heraus, _) => RepaintBoundary(
                  child: CustomPaint(size: const Size(128, 92), painter: _PlattenMaler(farbe: p?.farbe, heraus: heraus, dreht: _dreht)),
                ),
              ),
              const SizedBox(height: 6),
              GanzeWorte(titel, style: MPapierSchrift.text.copyWith(fontSize: 14, height: 1.25, color: p == null ? MRoh.tinteLeise : MRoh.tinte)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlattenMaler extends CustomPainter {
  _PlattenMaler({required this.farbe, required this.heraus, required this.dreht}) : super(repaint: dreht);

  /// `null`: leere, verschlossene Hülle.
  final Color? farbe;

  /// Wie weit die Scheibe aus der Hülle schaut (0..1).
  final double heraus;
  final Animation<double> dreht;

  @override
  void paint(Canvas canvas, Size size) {
    const kante = 92.0;
    final huelle = RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, kante, kante), const Radius.circular(2));
    final f = farbe;
    if (f != null) {
      final mitte = Offset(kante / 2 + 14 + 22 * heraus, kante / 2);
      canvas.drawCircle(mitte.translate(1.5, 2), 43, Paint()..color = const Color(0x33000000));
      canvas.drawCircle(mitte, 43, Paint()..color = const Color(0xFF17140F));
      final rille = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = const Color(0x22FFFFFF);
      for (var r = 19.0; r < 42; r += 3.2) {
        canvas.drawCircle(mitte, r, rille);
      }
      // Der Lichtreflex steht, das Etikett dreht sich.
      for (final w in const [-0.9, math.pi - 0.9]) {
        canvas.drawArc(Rect.fromCircle(center: mitte, radius: 30), w, 0.42, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 21..color = const Color(0x16FFFFFF));
      }
      canvas.drawCircle(mitte, 15, Paint()..color = f);
      final w = dreht.value * 2 * math.pi;
      final strich = Paint()..color = const Color(0x99201810)..strokeWidth = 1.4;
      for (final (a, von, bis) in const [(0.0, 6.0, 12.0), (0.5, 7.0, 12.0), (math.pi, 6.0, 12.0)]) {
        final r = Offset(math.cos(w + a), math.sin(w + a));
        canvas.drawLine(mitte + r * von, mitte + r * bis, strich);
      }
      canvas.drawCircle(mitte, 1.8, Paint()..color = const Color(0xFF17140F));
    }
    canvas.drawRRect(huelle.shift(const Offset(1.5, 2)), Paint()..color = const Color(0x2A000000));
    canvas.drawRRect(huelle, Paint()..color = f == null ? const Color(0xFFCDBF9F) : Color.lerp(const Color(0xFF2A211A), f, 0.18)!);
    if (f == null) {
      canvas.drawRRect(huelle.deflate(5), Paint()..style = PaintingStyle.stroke..color = const Color(0x55403020));
      canvas.drawCircle(const Offset(kante / 2, kante / 2), 15, Paint()..color = const Color(0x22403020));
      return;
    }
    // Umschlag: Ringe in der Farbe der Akte, wie auf Hüllen der Fünfziger.
    canvas.save();
    canvas.clipRRect(huelle);
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(const Offset(kante * 0.3, kante * 0.72), 58 - i * 14, Paint()..color = f.withValues(alpha: 0.16 + 0.17 * i));
    }
    canvas.drawRect(const Rect.fromLTWH(0, 10, kante, 3), Paint()..color = f);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlattenMaler alt) => alt.farbe != farbe || alt.heraus != heraus;
}
