import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../app/router.dart';
import '../ermittlung/gemeinsam/partyspiel.dart';
import '../geraet/fernseher.dart';

/// Wie lange der Abend werden darf.
enum Zeit { kurz, stunde, abend }

/// Worauf alle Lust haben. Bei [egal] sucht die Kasse aus.
enum Lust { egal, knobeln, erzaehlen, lachen, schleichen, lauschen }

/// Was man dafür braucht: nur sich selbst, ein Gerät für alle oder jeder sein eigenes.
enum Womit { allein, einGeraet, jeder }

/// Was die Runde an der Kasse gesagt hat.
@immutable
class Wunsch {
  const Wunsch({this.leute = 1, this.zeit = Zeit.kurz, this.lust = Lust.egal, this.jeder = false});

  /// 1 bis 8, [viele] steht für neun und mehr.
  final int leute;
  final Zeit zeit;
  final Lust lust;

  /// Hat jeder ein eigenes Gerät dabei?
  final bool jeder;

  static const viele = 9;

  Wunsch mit({int? leute, Zeit? zeit, Lust? lust, bool? jeder}) => Wunsch(leute: leute ?? this.leute, zeit: zeit ?? this.zeit, lust: lust ?? this.lust, jeder: jeder ?? this.jeder);

  /// So steht er im Spielstand, damit die Kasse beim nächsten Mal nicht von vorn fragt.
  String get alsText => '$leute.${zeit.name}.${lust.name}.${jeder ? 1 : 0}';

  static Wunsch ausText(String? text) {
    final t = text?.split('.') ?? const [];
    if (t.length != 4) return const Wunsch();
    return Wunsch(
      leute: (int.tryParse(t[0]) ?? 1).clamp(1, viele),
      zeit: Zeit.values.asNameMap()[t[1]] ?? Zeit.kurz,
      lust: Lust.values.asNameMap()[t[2]] ?? Lust.egal,
      jeder: t[3] == '1',
    );
  }

  @override
  bool operator ==(Object other) => other is Wunsch && other.alsText == alsText;
  @override
  int get hashCode => alsText.hashCode;
}

/// Ein Spiel, für das die Kasse eine Karte hat, für eine bestimmte Zahl von Leuten.
@immutable
class Angebot {
  const Angebot(this.film, {required this.von, required this.bis, required this.zeiten, required this.lust, required this.womit, this.spiel, this.turnier = false, this.weg, this.zaehlt = false, this.zusammen = false, this.grosseRunde = false, this.wert = 0});

  /// Kennung des Films auf der Startseite: Von dort kommen Plakat, Titel und der eine Satz.
  final String film;

  /// Heißt es zu mehreren anders als sein Film („Die Fuchsjagd“, „Um die Wette“), dann steht es hier.
  final Partyspiel? spiel;

  /// Das Rätselturnier an einem Gerät ist kein [Partyspiel], hat aber auch einen eigenen Namen.
  final bool turnier;
  final int von, bis;

  /// Die passenden Zeiten, die gewöhnliche zuerst.
  final List<Zeit> zeiten;
  final Set<Lust> lust;
  final Womit womit;

  /// Wohin die Karte führt. Ohne Angabe dorthin, wo auch „Spielen“ auf der Startseite hinführt.
  final String? weg;

  /// Dort muss niemand mehr sagen, wie viele es sind: Die Seite nimmt `?leute=` entgegen.
  final bool zaehlt;

  /// Ein Krimiabend für zu wenige Leute: Alle ermitteln vor einem Bildschirm zusammen, und das Spiel spielt die Gäste.
  final bool zusammen;

  /// Ein Gerät genügt für jede Menge Leute. Ab neun liegt die Karte darum auch da, wenn jeder ein eigenes dabeihat.
  final bool grosseRunde;

  /// [weg] für so viele Leute.
  String? zu(int leute) => switch (weg) {
    // Den Fernseher reicht niemand herum: Er wird zur Bühne, gespielt wird auf den Handys.
    _? when Fernseher.ist && womit != Womit.allein && (spiel ?? Partyspiel.von(film))?.aufBuehne == true => Routes.grosseBuehne,
    final w? when zaehlt => '$w${w.contains('?') ? '&' : '?'}leute=$leute',
    final w => w,
  };

  /// Was für diese Runde besonders gut passt, kommt eher dran.
  final int wert;

  /// Unterscheidet die Karten eines Abends.
  String get id => '$film:${spiel?.id ?? (turnier ? 'turnier' : zusammen ? 'zusammen' : '')}:${womit.name}';

  bool fuer(Wunsch w) => w.leute >= von && w.leute <= bis && (womit == Womit.allein || (womit == Womit.jeder) == (w.jeder || Fernseher.ist) || (grosseRunde && w.leute >= Wunsch.viele));

  /// 0 passt ganz, 1 passt in die Zeit, 2 passt zur Laune, 3 weder noch.
  int stufe(Wunsch w) {
    final zeit = zeiten.contains(w.zeit), laune = w.lust == Lust.egal || lust.contains(w.lust);
    return zeit ? (laune ? 0 : 1) : (laune ? 2 : 3);
  }

  /// Die Zeit, die auf der Karte steht.
  Zeit dauer(Wunsch w) => zeiten.contains(w.zeit) ? w.zeit : zeiten.first;
}

/// Womit die Kasse handelt.
abstract final class Kassenbuch {
  static const _allein = [
    Angebot('haelfte', von: 1, bis: 1, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.erzaehlen, Lust.knobeln, Lust.schleichen}, womit: Womit.allein, wert: 4),
    Angebot('pralinen', von: 1, bis: 1, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.erzaehlen, Lust.knobeln, Lust.lachen}, womit: Womit.allein, wert: 2),
    Angebot('nacht', von: 1, bis: 1, zeiten: [Zeit.kurz], lust: {Lust.schleichen}, womit: Womit.allein),
    Angebot('strasse', von: 1, bis: 1, zeiten: [Zeit.kurz], lust: {Lust.schleichen}, womit: Womit.allein),
    Angebot('altstadt', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.schleichen, Lust.erzaehlen}, womit: Womit.allein),
    Angebot('zeitung', von: 1, bis: 1, zeiten: [Zeit.kurz], lust: {Lust.knobeln}, womit: Womit.allein),
    Angebot('peilwagen', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lauschen, Lust.schleichen, Lust.erzaehlen}, womit: Womit.allein),
    Angebot('peilwagen', spiel: Partyspiel.fuchsjagd, von: 1, bis: 1, zeiten: [Zeit.kurz], lust: {Lust.schleichen}, womit: Womit.allein, weg: Routes.fuchsjagd),
    Angebot('stummfilm', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lauschen, Lust.lachen, Lust.erzaehlen}, womit: Womit.allein, wert: 1),
    Angebot('auf_sendung', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lauschen, Lust.lachen, Lust.erzaehlen}, womit: Womit.allein, wert: 1),
    Angebot('ohrenzeuge', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lauschen, Lust.knobeln}, womit: Womit.allein),
    Angebot('puppenhaus', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln}, womit: Womit.allein),
    Angebot('kabinett', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln}, womit: Womit.allein),
    Angebot('unruh', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln}, womit: Womit.allein),
    Angebot('augenzeuge', von: 1, bis: 1, zeiten: [Zeit.kurz], lust: {Lust.knobeln, Lust.lachen}, womit: Womit.allein),
    Angebot('elstern', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde, Zeit.abend], lust: {Lust.knobeln, Lust.erzaehlen, Lust.lachen}, womit: Womit.allein, wert: 2),
    Angebot('vogelfrei', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln, Lust.schleichen, Lust.erzaehlen}, womit: Womit.allein, weg: Routes.vogelfrei, wert: 1),
    Angebot('rueckwaerts', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.schleichen, Lust.lachen, Lust.erzaehlen}, womit: Womit.allein, weg: Routes.rueckwaerts, wert: 2),
    Angebot('butler', von: 1, bis: 1, zeiten: [Zeit.kurz], lust: {Lust.lachen}, womit: Womit.allein, weg: Routes.butler, wert: 2),
    Angebot('handschuh', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lachen, Lust.knobeln, Lust.erzaehlen}, womit: Womit.allein, weg: '${Routes.handschuh}?club=1', wert: 2),
    Angebot('bunterabend', von: 1, bis: 1, zeiten: [Zeit.kurz], lust: {Lust.lachen}, womit: Womit.allein, weg: Routes.generalprobe, wert: 1),
    Angebot('passagiere', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln, Lust.erzaehlen, Lust.lachen}, womit: Womit.allein, wert: 2),
    Angebot('hotel', von: 1, bis: 1, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln, Lust.erzaehlen, Lust.lachen}, womit: Womit.allein, wert: 1),
  ];

  static const _einGeraet = [
    Angebot('haelfte', von: 2, bis: 4, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.erzaehlen, Lust.knobeln, Lust.schleichen}, womit: Womit.einGeraet, wert: 1),
    Angebot('pralinen', von: 2, bis: 4, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.erzaehlen, Lust.knobeln, Lust.lachen}, womit: Womit.einGeraet, wert: 1),
    Angebot('auf_sendung', von: 2, bis: 4, zeiten: [Zeit.stunde, Zeit.kurz], lust: {Lust.lachen, Lust.lauschen, Lust.erzaehlen}, womit: Womit.einGeraet, weg: Routes.aufSendung, wert: 2),
    Angebot('ohrenzeuge', von: 2, bis: 4, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lauschen, Lust.knobeln}, womit: Womit.einGeraet),
    Angebot('zeitung', von: 2, bis: 2, zeiten: [Zeit.kurz], lust: {Lust.knobeln}, womit: Womit.einGeraet),
    Angebot('nacht', von: 2, bis: 3, zeiten: [Zeit.kurz], lust: {Lust.schleichen}, womit: Womit.einGeraet),
    Angebot('alibi', von: 3, bis: 8, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lachen, Lust.erzaehlen}, womit: Womit.einGeraet, weg: Routes.alibi, zaehlt: true, wert: 2),
    Angebot('geruecht', von: 3, bis: 8, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lachen, Lust.erzaehlen}, womit: Womit.einGeraet, weg: Routes.geruecht, zaehlt: true, wert: 2),
    Angebot('augenzeuge', von: 2, bis: 8, zeiten: [Zeit.kurz], lust: {Lust.lachen, Lust.knobeln}, womit: Womit.einGeraet, weg: Routes.augenzeuge),
    Angebot('gesucht', von: 2, bis: Wunsch.viele, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lachen}, womit: Womit.einGeraet, weg: Routes.gesucht, zaehlt: true, grosseRunde: true, wert: 3),
    Angebot('vogelfrei', von: 2, bis: 6, zeiten: [Zeit.stunde, Zeit.kurz], lust: {Lust.knobeln, Lust.schleichen, Lust.lachen}, womit: Womit.einGeraet, weg: Routes.vogelfrei, zaehlt: true, wert: 3),
    Angebot('butler', von: 2, bis: 8, zeiten: [Zeit.kurz], lust: {Lust.lachen}, womit: Womit.einGeraet, weg: Routes.butler, zaehlt: true, wert: 3),
    Angebot('maulwurf', von: 5, bis: Wunsch.viele, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.lachen, Lust.erzaehlen, Lust.knobeln, Lust.schleichen}, womit: Womit.einGeraet, weg: Routes.maulwurf, zaehlt: true, grosseRunde: true, wert: 3),
    Angebot('stummfilm', von: 2, bis: 2, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lauschen, Lust.lachen, Lust.erzaehlen}, womit: Womit.einGeraet, weg: '${Routes.stummfilm}?zuzweit=1', wert: 3),
    Angebot('hotel', von: 2, bis: Wunsch.viele, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln, Lust.erzaehlen, Lust.lachen}, womit: Womit.einGeraet, weg: Routes.hotelRunde, grosseRunde: true, wert: 1),
    Angebot('kabinett', turnier: true, von: 2, bis: 6, zeiten: [Zeit.stunde, Zeit.kurz], lust: {Lust.knobeln, Lust.lachen}, womit: Womit.einGeraet, weg: '${Routes.kabinett}?turnier=1', zaehlt: true),
    Angebot('bunterabend', von: 3, bis: 8, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.lachen, Lust.knobeln}, womit: Womit.einGeraet, weg: Routes.bunterabendReihum, zaehlt: true, wert: 3),
  ];

  static const _jeder = [
    Angebot('haelfte', von: 2, bis: 4, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.erzaehlen, Lust.knobeln, Lust.schleichen}, womit: Womit.jeder, weg: Routes.gemeinsam, wert: 3),
    Angebot('auf_sendung', von: 2, bis: 4, zeiten: [Zeit.stunde, Zeit.kurz], lust: {Lust.lachen, Lust.lauschen, Lust.erzaehlen}, womit: Womit.jeder, weg: Routes.aufSendung, wert: 1),
    Angebot('puppenhaus', spiel: Partyspiel.puppenhaus, von: 2, bis: 4, zeiten: [Zeit.kurz], lust: {Lust.knobeln}, womit: Womit.jeder, weg: Routes.puppenrundeTreffen),
    Angebot('peilwagen', spiel: Partyspiel.fuchsjagd, von: 2, bis: 5, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.schleichen, Lust.lachen}, womit: Womit.jeder, weg: Routes.jagdrundeTreffen, wert: 2),
    Angebot('handschuh', von: 2, bis: 2, zeiten: [Zeit.kurz], lust: {Lust.lachen, Lust.knobeln}, womit: Womit.jeder, weg: Routes.handschuh, wert: 3),
    Angebot('unruh', spiel: Partyspiel.unruh, von: 2, bis: 8, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln, Lust.lachen}, womit: Womit.jeder, weg: Routes.unruhTreffen, wert: 3),
    Angebot('kabinett', spiel: Partyspiel.kabinett, von: 2, bis: 8, zeiten: [Zeit.kurz], lust: {Lust.knobeln, Lust.lachen}, womit: Womit.jeder, weg: Routes.wettrundeTreffen),
    Angebot('alibi', von: 3, bis: 8, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lachen, Lust.erzaehlen}, womit: Womit.jeder, weg: Routes.alibirundeTreffen, wert: 1),
    Angebot('geruecht', von: 2, bis: 8, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lachen, Lust.erzaehlen}, womit: Womit.jeder, weg: Routes.geruechtTreffen, wert: 2),
    Angebot('hotel', spiel: Partyspiel.hotel, von: 2, bis: Wunsch.viele, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.knobeln, Lust.erzaehlen}, womit: Womit.jeder, weg: Routes.hotelTreffen, wert: 2),
    Angebot('butler', spiel: Partyspiel.butler, von: 2, bis: 8, zeiten: [Zeit.kurz], lust: {Lust.lachen}, womit: Womit.jeder, weg: Routes.butlerTreffen, wert: 4),
    Angebot('gesucht', spiel: Partyspiel.gesucht, von: 2, bis: Wunsch.viele, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.lachen}, womit: Womit.jeder, weg: Routes.gesuchtTreffen, wert: 3),
    Angebot('rueckwaerts', spiel: Partyspiel.rueckwaerts, von: 2, bis: 4, zeiten: [Zeit.kurz, Zeit.stunde], lust: {Lust.schleichen, Lust.lachen, Lust.knobeln, Lust.erzaehlen}, womit: Womit.jeder, weg: Routes.rueckwaertsTreffen, wert: 4),
    Angebot('vogelfrei', spiel: Partyspiel.vogelfrei, von: 2, bis: 6, zeiten: [Zeit.stunde, Zeit.kurz], lust: {Lust.knobeln, Lust.schleichen, Lust.lachen}, womit: Womit.jeder, weg: Routes.vogelfreiTreffen, wert: 3),
    Angebot('maulwurf', von: 5, bis: Wunsch.viele, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.lachen, Lust.erzaehlen, Lust.knobeln, Lust.schleichen}, womit: Womit.jeder, weg: Routes.maulwurfTreffen, wert: 3),
    Angebot('augenzeuge', von: 2, bis: 8, zeiten: [Zeit.kurz], lust: {Lust.lachen, Lust.knobeln}, womit: Womit.jeder, weg: Routes.zeugenrundeTreffen),
    Angebot('bunterabend', von: 2, bis: 8, zeiten: [Zeit.stunde, Zeit.abend], lust: {Lust.lachen, Lust.knobeln}, womit: Womit.jeder, weg: Routes.bunterabendTreffen, wert: 4),
    Angebot('grosse_buehne', von: 2, bis: Wunsch.viele, zeiten: [Zeit.abend, Zeit.stunde, Zeit.kurz], lust: {Lust.lachen, Lust.knobeln, Lust.erzaehlen}, womit: Womit.jeder, weg: Routes.grosseBuehne, wert: 3),
  ];

  /// Der große Krimiabend mit verteilten Rollen, je Akte und Spielweise eine Karte. Bis zu [hoechstens] Rollen hat die
  /// Akte. Geht das Gerät reihum, braucht es eine ermittelnde Person und mindestens vier Rollen. Sind es weniger, ermitteln
  /// alle zusammen, und das Spiel spielt die Gäste; hat jeder ein eigenes Gerät, füllt es nur die freien Plätze.
  static List<Angebot> akte(String id, int hoechstens) {
    final bis = hoechstens > 8 ? Wunsch.viele : 8;
    Angebot abend(int von, int bis, Womit womit, String weise, {bool zaehlt = false, bool zusammen = false}) =>
        Angebot(id, von: von, bis: bis, zeiten: const [Zeit.abend], lust: const {Lust.erzaehlen, Lust.lachen}, womit: womit, weg: Routes.abendNeuMit(id, weise: weise), zaehlt: zaehlt, zusammen: zusammen);
    return [
      abend(1, 1, Womit.allein, 'solo'),
      abend(2, 4, Womit.einGeraet, 'solo', zusammen: true),
      abend(5, bis, Womit.einGeraet, 'reihum', zaehlt: true),
      abend(2, bis, Womit.jeder, 'eigene'),
    ];
  }

  static List<Angebot> alle(Map<String, int> akten) => [..._allein, ..._einGeraet, ..._jeder, for (final e in akten.entries) ...akte(e.key, e.value)];

  /// Legt bis zu drei Karten hin: erst was ganz passt, dann was in die Zeit passt, dann was zur Laune passt. Von jedem
  /// Film kommt höchstens eine, von den Krimiabenden höchstens zwei, außer es gibt sonst nichts. [gesehen] sind Karten,
  /// die schon dalagen; was [neu] ist (noch nie gespielt), kommt eher.
  static List<Angebot> lege(Wunsch w, List<Angebot> alle, {required int saat, Set<String> gesehen = const {}, bool Function(String film)? neu, Set<String> akten = const {}}) {
    final wuerfel = math.Random(saat);
    final reihe = [for (final a in alle) if (a.fuer(w)) (a, a.wert + (neu?.call(a.film) ?? false ? 2 : 0) + wuerfel.nextDouble() * 5)]
      ..sort((x, y) {
        final s = x.$1.stufe(w).compareTo(y.$1.stufe(w));
        return s != 0 ? s : y.$2.compareTo(x.$2);
      });
    final karten = <Angebot>[];
    void nimm(bool Function(Angebot) darf) {
      for (final (a, _) in reihe) {
        if (karten.length == 3) return;
        if (!karten.contains(a) && !gesehen.contains(a.id) && !karten.any((k) => k.film == a.film) && darf(a)) karten.add(a);
      }
    }

    // Was weder in die Zeit noch zur Laune passt, legt sie nur hin, wenn sonst höchstens eine Karte daläge.
    nimm((a) => a.stufe(w) < 3 && (!akten.contains(a.film) || karten.where((k) => akten.contains(k.film)).length < 2));
    nimm((a) => a.stufe(w) < 3);
    if (karten.length < 2) nimm((a) => true);
    return karten;
  }
}
