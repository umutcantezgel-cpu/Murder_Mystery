import 'package:flutter/material.dart';

import '../app/router.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../unruh/haus.dart';

/// Etwas, das es jeden Tag neu gibt.
@immutable
class Tagewerk {
  const Tagewerk({required this.id, required this.titel, required this.text, required this.zeichen, required this.bild, required this.minuten, required this.fertig, required this.ziel});

  final String id, titel, text;
  final IconData zeichen;

  /// Name aus `fundstuecke`.
  final String bild;

  /// So lange dauert es etwa.
  final int minuten;

  /// Für heute erledigt.
  final bool fertig;
  final String ziel;

  String zielAus(String woher) => '$ziel${ziel.contains('?') ? '&' : '?'}aus=$woher';

  /// Was es heute gibt. Kurzkrimi, „Vogelfrei“, der Butler und die Generalprobe kommen erst dazu, wenn man die Spiele kennt.
  static List<Tagewerk> heute(L l, MetaStore m) {
    final h = Nachtkalender.heute, tag = Nachtkalender.schreibe(h), kennung = Nachtkalender.kennung(h);
    return [
      Tagewerk(id: 'fall', titel: l.tagesfall_titel, text: l.zeitung_schein_fall, zeichen: Icons.gavel_rounded, bild: 'notizbuch', minuten: 3, fertig: m.tagesfall(tag) != null, ziel: Routes.tagesfall),
      Tagewerk(id: 'nacht', titel: l.phaus_tag_titel, text: l.zeitung_schein_nacht, zeichen: Icons.cottage_rounded, bild: 'uhr', minuten: 8, fertig: m.naechte.containsKey(kennung), ziel: '${Routes.puppenhaus}?tag=heute'),
      Tagewerk(id: 'runde', titel: l.kab_tag_titel, text: l.zeitung_schein_runde, zeichen: Icons.extension_rounded, bild: 'zahnrad', minuten: 10, fertig: m.kabinett.tagFertig(tag), ziel: '${Routes.kabinett}?tag=heute'),
      Tagewerk(id: 'band', titel: l.ohr_tag, text: l.zeitung_schein_band, zeichen: Icons.hearing_rounded, bild: 'tonband', minuten: 5, fertig: m.baender.containsKey(kennung), ziel: '${Routes.ohrenzeuge}?tag=heute'),
      Tagewerk(id: 'zug', titel: l.zeuge_tag, text: l.zeitung_schein_zug, zeichen: Icons.train_rounded, bild: 'fahrkarte', minuten: 4, fertig: m.augenzeuge.tag(tag) != null, ziel: '${Routes.augenzeuge}?tag=heute'),
      Tagewerk(id: 'schrank', titel: l.unruh_tag, text: l.zeitung_schein_schrank, zeichen: Icons.key_rounded, bild: 'schluesselbund', minuten: 8, fertig: m.unruh.sterne(Bauplan.des(tag).kennung) > 0, ziel: '${Routes.unruh}?tag=heute'),
      Tagewerk(id: 'sender', titel: l.peil_tag, text: l.zeitung_schein_sender, zeichen: Icons.settings_input_antenna_rounded, bild: 'mikrofon', minuten: 12, fertig: m.peilungen.containsKey(kennung), ziel: '${Routes.peilwagen}?tag=heute'),
      Tagewerk(id: 'tisch', titel: l.pass_tagestisch, text: l.zeitung_schein_tisch, zeichen: Icons.directions_boat_rounded, bild: 'teller', minuten: 6, fertig: (m.passagiere.tag(tag) ?? 0) > 0, ziel: '${Routes.passagiere}?tag=heute'),
      Tagewerk(id: 'jagd', titel: l.els_tagesjagd, text: l.els_tagesjagd_text, zeichen: Icons.public_rounded, bild: 'kartenrolle', minuten: 12, fertig: (m.elstern.tag(tag) ?? 0) > 0, ziel: '${Routes.elstern}?tag=heute'),
      if (m.vogelfrei.partien > 0) Tagewerk(id: 'brett', titel: l.vog_tag, text: l.vog_tag_text, zeichen: Icons.map_rounded, bild: 'kartenrolle', minuten: 15, fertig: (m.vogelfrei.tag(tag) ?? 0) > 0, ziel: '${Routes.vogelfrei}?tag=heute'),
      if (m.butler.abend > 0) Tagewerk(id: 'dienst', titel: l.but_tag, text: l.but_tag_schein, zeichen: Icons.notifications_active_rounded, bild: 'teller', minuten: 3, fertig: (m.butler.tag(tag) ?? 0) > 0, ziel: '${Routes.butler}?tag=heute'),
      if (m.rueckwaerts.gespielt > 0) Tagewerk(id: 'einbruch', titel: l.ein_tag, text: l.ein_tag_schein, zeichen: Icons.nights_stay_rounded, bild: 'handschuh', minuten: 6, fertig: m.rueckwaerts.tag(tag) != null, ziel: '${Routes.rueckwaerts}?tag=heute'),
      if (m.bunterabend.proben > 0) Tagewerk(id: 'probe', titel: l.probe_titel, text: l.probe_schein, zeichen: Icons.theater_comedy_rounded, bild: 'donnerblech', minuten: 5, fertig: m.bunterabend.probentag(tag) != null, ziel: '${Routes.generalprobe}?tag=heute'),
      if (m.sendungen.isNotEmpty) Tagewerk(id: 'kurz', titel: l.send_kurz, text: l.zeitung_schein_kurz, zeichen: Icons.mic_rounded, bild: 'donnerblech', minuten: 6, fertig: m.kurzkrimis.containsKey(kennung), ziel: '${Routes.aufSendung}?tag=heute'),
    ];
  }

  /// Das Kreuzworträtsel steht in der Zeitung selbst, darum nur im Kalender.
  static Tagewerk kreuzwort(L l, MetaStore m) {
    final tag = Nachtkalender.schreibe(Nachtkalender.heute);
    return Tagewerk(id: 'wort', titel: l.kal_wort, text: l.kal_wort_text, zeichen: Icons.newspaper_rounded, bild: 'zeitung', minuten: 8, fertig: m.zeitung.kreuzwort(tag) > 0, ziel: Routes.zeitung);
  }

  /// Die drei auf dem Kalenderblatt: etwas zum Lesen oder Schauen, etwas zum Knobeln, etwas für die Ohren. Jeden Tag
  /// andere, und an einem Tag für alle dieselben, soweit sie die Spiele kennen.
  static List<Tagewerk> zettel(L l, MetaStore m) {
    final alle = {for (final t in [...heute(l, m), kreuzwort(l, m)]) t.id: t};
    final h = Nachtkalender.heute, n = DateTime.utc(h.year, h.month, h.day).difference(DateTime.utc(2026)).inDays;
    // Schrank, Sender und Jagd brauchen eine Einführung: Sie kommen erst auf den Zettel, wenn man sie kennt.
    if (m.unruh.geschafft == 0) alle.remove('schrank');
    if (m.peilungen.isEmpty) alle.remove('sender');
    if (m.elstern.gefasst == 0) alle.remove('jagd');
    Tagewerk aus(List<String> ids, int schritt) {
      final da = [for (final id in ids) ?alle[id]];
      return da[(n ~/ schritt + n) % da.length];
    }

    return [aus(const ['zug', 'fall', 'wort', 'jagd', 'brett'], 5), aus(const ['nacht', 'tisch', 'runde', 'einbruch'], 7), aus(const ['band', 'kurz', 'schrank', 'sender', 'dienst', 'probe'], 11)];
  }
}
