import 'dart:math' as math;

import 'package:mordakte_klang/mordakte_klang.dart' show fernNamen;

/// Laute aus der Ferne, die zu einer Atmosphäre passen: ein Käuzchen über dem
/// Schloss, eine Tür irgendwo im Gewölbe, die Lokomotive vor dem Übergang. Sie
/// fallen in großen, unregelmäßigen Abständen, gehören zu niemandem und
/// verraten nichts.
class FerneLaute {
  FerneLaute({math.Random? zufall}) : _zufall = zufall ?? math.Random();

  final math.Random _zufall;
  String? _zuletzt;

  /// Atmosphäre → Laute (`fern_<name>1.ogg` …).
  static const passend = <String, List<String>>{
    'atmo_buero': ['heizung', 'auto', 'bahn', 'schritte'],
    'atmo_keller': ['knarz', 'tuer', 'kette'],
    'atmo_wind': ['kauz', 'laden', 'hund'],
    'atmo_regen': ['laden', 'knarz'],
    'atmo_salon': ['knarz', 'schritte', 'tuer'],
    'atmo_zug': ['pfiff', 'weiche', 'knarz'],
    // Der Hurrikan dreht auf die Küste zu, die Dünung ist schon da.
    'atmo_neon': ['auto', 'hund', 'brandung', 'palme'],
    'atmo_studio': ['heizung', 'schritte', 'tuer', 'seil', 'eis'],
    'atmo_probe': ['schritte', 'tuer', 'seil'],
    'atmo_sendepause': ['heizung', 'schritte', 'eis'],
    'atmo_garten': ['windspiel', 'hund', 'gueterzug'],
    'atmo_wueste': ['kamel'],
    'atmo_schokolade': ['heizung', 'schritte', 'tuer'],
    'atmo_schokotag': ['schritte', 'tuer'],
    'atmo_schokonacht': ['heizung', 'knarz', 'tuer'],
    // Im Nebel bleibt jeder, wo er ist.
    'atmo_schokonebel': [],
    'atmo_schokofrueh': ['hund'],
    'atmo_schokokalt': ['knarz', 'laden'],
    'atmo_palazzo': ['pfau', 'gondel', 'knarz', 'schritte'],
    'atmo_kanal': ['gondel', 'pfau'],
    // Der Pfau ist umgezogen und beschwert sich darüber.
    'atmo_hochwasser': ['gondel', 'pfau', 'laden'],
    'atmo_kanaltag': ['gondel', 'pfau'],
    'atmo_palazzotag': ['pfau', 'schritte', 'tuer'],
    'atmo_morgen': ['hund'],
    'atmo_moor': ['laden', 'knarz'],
    'atmo_schnee': ['kauz', 'kette', 'laden'],
    'atmo_gefaengnis': ['tuer', 'schritte', 'kette'],
    'atmo_grabung': ['kamel'],
    'atmo_grab': ['knarz', 'schritte'],
    'atmo_bahnsteig': ['pfiff', 'weiche'],
    'atmo_schneezug': ['knarz', 'tuer', 'schritte'],
    'atmo_regie': ['schritte', 'tuer', 'heizung'],
    'atmo_pool': ['auto', 'brandung', 'palme'],
    'atmo_hurrikan': ['palme', 'laden', 'knarz'],
    // Im Auge ist es so still, dass man das Meer hört.
    'atmo_auge': ['brandung'],
    'atmo_wagen': ['palme'],
    'atmo_nachsturm': ['brandung', 'palme', 'auto'],
    'atmo_sonntag': ['gueterzug', 'hund', 'windspiel'],
    'atmo_sandsturm': ['kamel', 'knarz'],
    'atmo_kairo': ['tuer', 'schritte', 'kette'],
    'atmo_gartenfest': ['windspiel', 'hund', 'gueterzug'],
    'atmo_gartennacht': ['windspiel', 'kauz', 'hund'],
    'atmo_gartenfrueh': ['gueterzug', 'windspiel'],
    'atmo_fest': ['tuer', 'schritte'],
    'atmo_tafel': ['knarz', 'schritte', 'tuer'],
    'atmo_museum': ['heizung', 'knarz', 'schritte'],
    'atmo_depot': ['heizung', 'knarz'],
    'atmo_zugdunkel': ['knarz'],
    'atmo_paris': ['hund', 'bahn'],
    'atmo_parisabend': ['hund'],
    'atmo_passage': ['tuer', 'schritte'],
    'atmo_cafe': ['tuer'],
    'atmo_tauwetter': ['hund', 'bahn', 'auto'],
    'atmo_blech': ['schritte', 'kette'],
    'atmo_spiegel': ['heizung', 'tuer', 'eis'],
    'atmo_dunkelmaske': ['heizung', 'eis'],
    // Vor vierzehn Millionen darf höchstens die Heizung etwas sagen.
    'atmo_lautlos': ['heizung'],
    'atmo_bahnhof': ['laden', 'knarz', 'kauz'],
    'atmo_altstadt': ['turm', 'hund', 'bahn', 'laden'],
    'atmo_altstadt_abend': ['turm', 'hund', 'bahn', 'tuer', 'kauz'],
    'atmo_altstadt_regen': ['turm', 'laden', 'bahn'],
    'atmo_altstadt_schnee': ['turm', 'hund'],
    'atmo_lichterfest': ['turm', 'bahn'],
    'atmo_buchladen': ['bahn', 'schritte'],
    'atmo_haus': ['turm', 'tuer', 'schritte', 'heizung', 'knarz'],
    'atmo_hanghaus': ['schritte', 'tuer', 'heizung', 'kauz'],
    'atmo_saal': ['tuer', 'knarz'],
    'atmo_saalstill': [],
    'atmo_russfenster': [],
    'atmo_leerbuehne': ['knarz', 'heizung', 'turm'],
    // Die Tannenhöhe: ein sehr altes Haus auf einem sehr windigen Berg.
    'atmo_tannenhoehe': ['seil', 'heizung', 'schritte', 'tuer', 'eis'],
    'atmo_brueckenstrasse': ['hund', 'bahn', 'auto'],
    'atmo_taustube': ['heizung', 'knarz', 'schritte'],
    'atmo_hafen': ['gueterzug', 'seil'],
    'atmo_hafenebbe': ['gueterzug', 'seil'],
    'atmo_hafenabend': ['bahn', 'turm', 'seil'],
    'atmo_unterdeck': ['kette', 'seil'],
    'atmo_hafenwinter': ['gueterzug', 'turm', 'seil'],
    'atmo_hafennacht': ['gueterzug', 'turm', 'kette'],
    'atmo_speichernacht': ['knarz', 'seil'],
    'atmo_laengsseits': ['kette', 'seil'],
    'atmo_burgjuni': ['turm', 'knarz'],
    'atmo_burgnacht': ['kauz', 'turm', 'knarz'],
    'atmo_stollen': ['kette', 'knarz'],
    'atmo_freibad': ['turm', 'bahn', 'hund'],
    // Dreihundert Leute halten still. Dann hält auch die Kirche still.
    'atmo_freibadstill': [],
    'atmo_freibadabend': ['turm', 'bahn', 'kauz'],
    // Auf dem Wasser kommt alles von weit her: eine Kirche, ein Hund, ein Käuzchen.
    'atmo_see': ['turm', 'hund'],
    'atmo_seestill': ['turm', 'kauz', 'seil'],
    'atmo_seefrueh': ['turm', 'hund'],
    'atmo_pensionsgarten': ['turm', 'hund', 'laden'],
    'atmo_schiffsbauch': ['kette', 'seil'],
    'atmo_dampfer': ['seil', 'kette'],
    'atmo_dampfersaal': ['tuer', 'schritte', 'knarz'],
    'atmo_dampfersturm': ['kette', 'tuer', 'knarz'],
    'atmo_dampfernebel': ['seil', 'schritte'],
    'atmo_omakueche': ['turm', 'bahn'],
    'atmo_schlafhaus': ['turm', 'kauz', 'hund'],
    'atmo_pension': ['schritte', 'knarz'],
    // Eine Schule hört man durch die Wände. Und nachts nur noch von außen.
    'atmo_schule': ['tuer', 'schritte', 'heizung'],
    'atmo_schulhof': ['turm', 'bahn', 'hund'],
    'atmo_klasse': ['tuer', 'schritte'],
    'atmo_turnhalle': ['tuer', 'heizung'],
    'atmo_sternwarte': ['knarz', 'eis'],
    'atmo_sternnacht': ['kauz', 'turm', 'bahn'],
    // Bei Tag kommt Besuch, und durch das Loch im Dach kommt der Rest der Stadt.
    'atmo_museumtag': ['schritte', 'knarz', 'tuer', 'turm'],
    'atmo_saalvier': ['turm', 'bahn', 'knarz'],
    'atmo_herbsthof': ['turm', 'hund', 'bahn'],
    // Der Schnee schluckt den Berg. Was übrig bleibt, ist das Haus.
    'atmo_martinshaus': ['schritte', 'tuer', 'heizung'],
    'atmo_rohrgang': ['heizung', 'knarz'],
    'atmo_schneemorgen': ['turm', 'hund'],
    'atmo_hundert': ['tuer', 'seil'],
    'atmo_rotlicht': ['heizung'],
    'atmo_mast': ['seil', 'eis', 'turm'],
    'atmo_neujahr': [],
    'atmo_hundertschlafen': ['heizung', 'knarz', 'seil'],
    'atmo_neujahrsmorgen': ['turm', 'eis'],
  };

  /// Was von draußen kommt und im Haus leiser ist.
  static const vonDraussen = {'kauz', 'hund', 'auto', 'bahn', 'windspiel', 'kamel', 'laden', 'gueterzug', 'brandung', 'palme', 'seil', 'eis', 'turm'};

  /// Bis zum nächsten Laut: eine halbe bis anderthalb Minuten.
  Duration pause() => Duration(milliseconds: 32000 + _zufall.nextInt(58000));

  /// Datei einer zufälligen Fassung von [name].
  String fassung(String name) => 'fern_$name${1 + _zufall.nextInt(fernNamen[name]!)}';

  /// Der nächste Laut zu [atmosphaere]: Name, Datei, Stärke und Richtung.
  /// Nicht zweimal derselbe, wenn es eine Wahl gibt.
  ({String name, String datei, double laut, double lage})? naechster(String? atmosphaere) {
    var wahl = passend[atmosphaere] ?? const <String>[];
    if (wahl.isEmpty) return null;
    if (wahl.length > 1) wahl = [...wahl]..remove(_zuletzt);
    final name = _zuletzt = wahl[_zufall.nextInt(wahl.length)];
    return (
      name: name,
      datei: fassung(name),
      laut: 0.55 + 0.4 * _zufall.nextDouble(),
      lage: (_zufall.nextBool() ? 1 : -1) * (0.25 + 0.55 * _zufall.nextDouble()),
    );
  }
}
