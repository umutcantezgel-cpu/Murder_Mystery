import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../altstadt/stand.dart';
import '../app/router.dart';
import '../beschattung/auftrag.dart';
import '../buero/seite.dart' show BueroSeite;
import '../einsatz/einsatz.dart';
import '../geraet/fernseher.dart';
import '../geschichte/geschichte.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import 'akte_bausteine.dart';
import 'akten.dart';
import 'filmplakat.dart';

/// Alles, was man spielen kann, als Filme mit Plakat, Satz und Knöpfen: für die Startseite und für die Abendkasse.
@immutable
class Programm {
  const Programm({required this.akten, required this.geschichte, required this.naechte, required this.auftraege});

  static const leer = Programm(akten: [], geschichte: null, naechte: [], auftraege: []);

  final List<AkteInfo> akten;
  final Geschichte? geschichte;

  /// Kennungen der Nachteinsätze und der Beschattungen.
  final List<String> naechte, auftraege;

  /// Das gelesene Programm je Sprache: Wer zurückkommt, sieht sofort alle Plakate.
  static final Map<String, Programm> _gelesen = {};
  static Programm? get da => _gelesen[sprache.value];

  /// Alle Akten, die lange Geschichte, die Nachteinsätze und die Beschattungen. Was davon nicht zu lesen ist, fehlt im
  /// Programm; nur ohne die Akten geht es nicht.
  static Future<Programm> laden() async {
    final kuerzel = sprache.value;
    final geschichte = Geschichte.laden().then<Geschichte?>((g) => g).catchError((Object e) {
      debugPrint('DETEKTEI geschichte fehler $e');
      return null;
    });
    final naechte = Einsaetze.kennungen().catchError((Object e) {
      debugPrint('DETEKTEI einsaetze fehler $e');
      return const <String>[];
    });
    final auftraege = Beschattungen.kennungen().catchError((Object e) {
      debugPrint('DETEKTEI beschattungen fehler $e');
      return const <String>[];
    });
    return _gelesen[kuerzel] = Programm(akten: await AktenKatalog.laden(), geschichte: await geschichte, naechte: await naechte, auftraege: await auftraege);
  }

  /// Eine lange Geschichte als Film: weiter im nächsten Kapitel, alle Kapitel auf ihrer Seite. Die große zeigt ihre ganze
  /// Reihe, ein Teil, der für sich steht, nur sich selbst.
  Filmtitel _geschichte(BuildContext context, L l, MetaStore meta, List<GeschichteTeil> teile, {required String id, required String titel, required String zeile}) {
    final zahl = teile.fold(0, (n, t) => n + t.kapitel.length), fertig = teile.fold(0, (n, t) => n + t.geschafft(meta));
    final dran = teile.where((t) => t.naechstes(meta) != null).firstOrNull, weiter = dran?.naechstes(meta);
    final alle = '${Routes.geschichte}?teil=${(dran ?? teile.last).id}';
    return Filmtitel(
      id: id,
      titel: titel,
      zeile: fertig == 0 || weiter == null ? zeile : l.geschichte_plakat_weiter(weiter.titel),
      marke: l.geschichte_umfang(zahl, (teile.fold(0, (n, t) => n + t.minuten) / 60).round()),
      spielen: () => context.go(weiter == null ? alle : Routes.ermittlungVon(weiter.id)),
      spielenText: fertig == 0 ? l.geschichte_beginnen : l.geschichte_weiter,
      ansehen: () => context.go(alle),
      ansehenText: l.geschichte_alle_kapitel,
      vermerk: fertig == 0 ? null : l.geschichte_fortschritt(fertig, zahl),
      geloest: weiter == null,
    );
  }

  /// Teile der langen Geschichte, die für sich stehen und ein eigenes Plakat haben.
  static const _freieFilme = {'zartbitter': 'pralinen'};

  /// Die Nachteinsätze als zweiter Film: gleich in die nächste offene Nacht, alle auf ihrer Seite.
  Filmtitel _einsaetze(BuildContext context, L l, MetaStore meta) {
    final offen = naechte.where((n) => meta.einsatz(n) == null).firstOrNull;
    final sterne = naechte.fold(0, (n, e) => n + (meta.einsatz(e)?.anzahl ?? 0));
    return Filmtitel(
      id: 'nacht',
      titel: l.einsatz_titel,
      zeile: l.einsatz_plakat,
      marke: l.einsatz_umfang(naechte.length),
      spielen: () => context.go(offen == null ? Routes.einsaetze : Routes.einsatzVon(offen)),
      spielenText: offen == null ? l.einsatz_nochmal : l.einsatz_beginnen,
      ansehen: () => context.go(Routes.einsaetze),
      ansehenText: l.einsatz_alle,
      vermerk: sterne == 0 ? null : l.einsatz_sterne(naechte.length * 3, sterne),
      geloest: offen == null,
    );
  }

  /// Die Beschattungen: gleich in den nächsten offenen Auftrag, alle auf ihrer Seite.
  Filmtitel _beschattungen(BuildContext context, L l, MetaStore meta) {
    final offen = auftraege.where((a) => !meta.beschattungErledigt(a)).firstOrNull;
    final sterne = auftraege.fold(0, (n, a) => n + [1, 2, 4].where((s) => meta.beschattung(a) & s != 0).length);
    return Filmtitel(
      id: 'strasse',
      titel: l.beschattung_titel,
      zeile: l.beschattung_plakat,
      marke: l.beschattung_umfang(auftraege.length),
      spielen: () => context.go(offen == null ? Routes.beschattungen : Routes.beschattungVon(offen)),
      spielenText: offen == null ? l.beschattung_nochmal : l.beschattung_annehmen,
      ansehen: () => context.go(Routes.beschattungen),
      ansehenText: l.beschattung_alle,
      vermerk: auftraege.length == 1 || !auftraege.any(meta.beschattungErledigt) ? null : l.beschattung_sterne(auftraege.length * 3, sterne),
      geloest: offen == null,
    );
  }

  /// Die freie Altstadt: ohne Auftrag durch die Stadt, von hier aus und wieder hierher zurück.
  Filmtitel _altstadt(BuildContext context, L l, MetaStore meta) {
    final gefallen = Stadtstand.ausJson(meta.altstadt ?? const {}).erledigt.length;
    return Filmtitel(
      id: 'altstadt',
      titel: l.altstadt_plakat_titel,
      zeile: l.altstadt_plakat,
      marke: l.altstadt_plakat_marke,
      spielen: () => context.push(Routes.altstadt),
      spielenText: l.altstadt_hinaus,
      vermerk: gefallen == 0 ? null : l.altstadt_plakat_stand(gefallen),
    );
  }

  /// Was man an einem Gerät reihum spielt, geht am Fernseher nicht: Dort wird es auf der Großen Bühne gespielt.
  static String _imSaal(String weg) => Fernseher.ist ? Routes.grosseBuehne : weg;

  /// Das eigene Büro, sobald das erste Kapitel gelöst ist.
  Filmtitel _buero(BuildContext context, L l, MetaStore meta) => Filmtitel(
    id: 'buero',
    titel: l.buero_titel,
    zeile: l.buero_unter,
    marke: l.buero_marke,
    spielen: () => context.go(Routes.buero),
    spielenText: l.buero_eintreten,
    vermerk: meta.ermittlungFertig(BueroSeite.ab) == null ? l.buero_ab : null,
  );

  /// Das Puppenhaus: gleich in die nächste offene Nacht, alle Häuser auf ihrer Seite.
  Filmtitel _puppenhaus(BuildContext context, L l, MetaStore meta) {
    final geloest = meta.naechte.length;
    return Filmtitel(
      id: 'puppenhaus',
      titel: l.phaus_titel,
      zeile: l.phaus_unter,
      marke: l.phaus_marke,
      spielen: () => context.go('${Routes.puppenhaus}?los=1'),
      spielenText: l.phaus_beginnen,
      ansehen: () => context.go(Routes.puppenhaus),
      ansehenText: l.phaus_alle,
      vermerk: geloest == 0 ? null : l.phaus_stand(geloest),
    );
  }

  /// Der Laternenbote: die Zeitung von heute und, solange es offen ist, gleich das Kreuzworträtsel.
  Filmtitel _zeitung(BuildContext context, L l, MetaStore meta) {
    final heute = Nachtkalender.schreibe(Nachtkalender.heute), offen = meta.zeitung.kreuzwort(heute) == 0;
    return Filmtitel(
      id: 'zeitung',
      titel: l.zeitung_titel,
      zeile: l.zeitung_unter,
      marke: l.zeitung_marke,
      spielen: () => context.go(Routes.zeitung),
      spielenText: l.zeitung_lesen,
      ansehen: () => context.go(offen ? '${Routes.zeitung}?raetsel=kreuzwort' : Routes.zeitung),
      ansehenText: l.zeitung_kw_titel,
      vermerk: meta.zeitung.gelesen(heute) ? l.zeitung_gelesen : null,
    );
  }

  Filmtitel _peilwagen(BuildContext context, L l, MetaStore meta) {
    final gefunden = [for (final k in meta.peilungen.keys) if (k.startsWith('nacht.')) k].length;
    return Filmtitel(
      id: 'peilwagen',
      titel: l.peil_titel,
      zeile: l.peil_unter,
      marke: l.peil_marke,
      spielen: () => context.go('${Routes.peilwagen}?los=1'),
      spielenText: l.peil_beginnen,
      ansehen: () => context.go(Routes.peilwagen),
      ansehenText: l.peil_alle,
      vermerk: gefunden == 0 ? null : l.peil_stand(gefunden),
    );
  }

  Filmtitel _aufSendung(BuildContext context, L l, MetaStore meta) {
    final gesendet = meta.sendungen.length;
    return Filmtitel(
      id: 'auf_sendung',
      titel: l.send_titel,
      zeile: l.send_unter,
      marke: l.send_marke,
      spielen: () => context.go('${Routes.aufSendung}?los=1'),
      spielenText: l.send_beginnen,
      ansehen: () => context.go(Routes.aufSendung),
      ansehenText: l.send_alle,
      vermerk: gesendet == 0 ? null : l.send_stand(gesendet),
    );
  }

  Filmtitel _stummfilm(BuildContext context, L l, MetaStore meta) {
    final gespielt = meta.kino.fertig;
    return Filmtitel(
      id: 'stummfilm',
      titel: l.kino_titel,
      zeile: l.kino_unter,
      marke: l.kino_marke,
      spielen: () => context.go('${Routes.stummfilm}?los=1'),
      spielenText: l.kino_beginnen,
      ansehen: () => context.go(Routes.stummfilm),
      ansehenText: l.kino_alle,
      vermerk: gespielt == 0 ? null : l.kino_stand(gespielt),
    );
  }

  Filmtitel _ohrenzeuge(BuildContext context, L l, MetaStore meta) {
    final beschriftet = meta.baender.length;
    return Filmtitel(
      id: 'ohrenzeuge',
      titel: l.ohr_titel,
      zeile: l.ohr_unter,
      marke: l.ohr_marke,
      spielen: () => context.go('${Routes.ohrenzeuge}?los=1'),
      spielenText: l.ohr_beginnen,
      ansehen: () => context.go(Routes.ohrenzeuge),
      ansehenText: l.ohr_alle,
      vermerk: beschriftet == 0 ? null : l.ohr_stand(beschriftet),
    );
  }

  /// Das Rätselkabinett: die Runde von heute, daneben der ganze Schrank.
  Filmtitel _kabinett(BuildContext context, L l, MetaStore meta) {
    final stand = meta.kabinett, runden = stand.tageFertig;
    return Filmtitel(
      id: 'kabinett',
      titel: l.kab_titel,
      zeile: l.kab_unter,
      marke: l.kab_marke,
      spielen: () => context.go(stand.tagFertig(Nachtkalender.schreibe(Nachtkalender.heute)) ? Routes.kabinett : '${Routes.kabinett}?tag=heute'),
      spielenText: l.kab_tag_titel,
      ansehen: () => context.go(Routes.kabinett),
      ansehenText: l.kab_alle,
      vermerk: runden == 0 ? null : l.kab_plakat_stand(runden),
    );
  }

  /// „Das Haus Unruh“: der nächste Schrank für zwei Leute in zwei Zimmern, daneben das Handbuch für das zweite Gerät.
  Filmtitel _unruh(BuildContext context, L l, MetaStore meta) {
    final offen = meta.unruh.geschafft;
    return Filmtitel(
      id: 'unruh',
      titel: l.unruh_titel,
      zeile: l.unruh_plakat_zeile,
      marke: l.unruh_marke,
      spielen: () => context.go(Routes.unruh),
      spielenText: l.unruh_hin,
      ansehen: () => context.go(Routes.unruhBuch),
      ansehenText: l.unruh_handbuch,
      vermerk: offen == 0 ? null : l.unruh_plakat_stand(offen),
    );
  }

  /// „Der bunte Abend“: alle Partyspiele in einem Programm, darum gleich dorthin, wo man sich trifft.
  Filmtitel _bunterabend(BuildContext context, L l, MetaStore meta) {
    final abende = meta.bunterabend.abende;
    return Filmtitel(
      id: 'bunterabend',
      titel: l.bunt_titel,
      zeile: l.bunt_plakat_zeile,
      marke: l.bunt_marke,
      spielen: () => context.go(_imSaal(Routes.bunterabendTreffen)),
      spielenText: l.bunt_hin,
      ansehen: () => context.go(Routes.generalprobe),
      ansehenText: l.probe_hin,
      vermerk: abende == 0 ? null : l.bunt_plakat_stand(abende),
    );
  }

  /// „Hotel Sonderbar“: das nächste Zimmer beim Nachtportier, daneben das Pult für die ganze Runde.
  Filmtitel _hotel(BuildContext context, L l, MetaStore meta) {
    final zimmer = meta.hotel.bekannte;
    return Filmtitel(
      id: 'hotel',
      titel: l.hotel_titel,
      zeile: l.hotel_zeile,
      marke: l.hotel_marke,
      spielen: () => context.go(Routes.hotel),
      spielenText: l.hotel_hin,
      ansehen: () => context.go(Routes.hotelRunde),
      ansehenText: l.hotel_in_runde,
      vermerk: zimmer == 0 ? null : l.hotel_plakat_stand(zimmer),
    );
  }

  /// „Gesucht!“: Handy an die Stirn, beliebig viele Leute.
  Filmtitel _gesucht(BuildContext context, L l, MetaStore meta) {
    final spiele = meta.gesucht.spiele;
    return Filmtitel(
      id: 'gesucht',
      titel: l.gesucht_titel,
      zeile: l.gesucht_zeile,
      marke: l.gesucht_marke,
      spielen: () => context.go(_imSaal(Routes.gesucht)),
      spielenText: l.gesucht_los,
      vermerk: spiele == 0 ? null : l.gesucht_plakat_stand(spiele),
    );
  }

  /// „Blinde Passagiere“: allein auf See, jeden Abend ein neu ausgeloster Tisch.
  Filmtitel _passagiere(BuildContext context, L l, MetaStore meta) {
    final stand = meta.passagiere, r = stand.reise;
    return Filmtitel(
      id: 'passagiere',
      titel: l.pass_titel,
      zeile: l.pass_zeile,
      marke: l.pass_marke,
      spielen: () => context.go(Routes.passagiere),
      spielenText: r == null ? l.pass_an_bord : l.pass_zurueck_an_bord,
      ansehen: (stand.tag(Nachtkalender.schreibe(Nachtkalender.heute)) ?? 0) == 0 ? () => context.go('${Routes.passagiere}?tag=heute') : null,
      ansehenText: l.pass_tagestisch,
      vermerk: r != null ? l.pass_tag(r.tag + 1, r.route.abende) : (stand.kartei.isEmpty ? null : l.pass_plakat_stand(stand.kartei.length)),
    );
  }

  /// „Die Elstern“: allein mit dem Nachtzug einer Bande hinterher, auch als Jagd des Tages.
  Filmtitel _elstern(BuildContext context, L l, MetaStore meta) {
    final stand = meta.elstern;
    return Filmtitel(
      id: 'elstern',
      titel: l.els_titel,
      zeile: l.els_zeile,
      marke: l.els_marke,
      spielen: () => context.go(Routes.elstern),
      spielenText: stand.jagd != null ? l.els_hinterher : l.els_antreten,
      ansehen: (stand.tag(Nachtkalender.schreibe(Nachtkalender.heute)) ?? 0) == 0 ? () => context.go('${Routes.elstern}?tag=heute') : null,
      ansehenText: l.els_tagesjagd,
      vermerk: stand.gefasst == 0 ? null : l.els_plakat_stand(stand.gefasst),
    );
  }

  /// „Der Butler war’s!“: winzige Aufgaben, die immer schneller klingeln. Allein, reihum oder im Duell.
  Filmtitel _butler(BuildContext context, L l, MetaStore meta) {
    final stand = meta.butler, gespielt = stand.dienste + stand.runden;
    return Filmtitel(
      id: 'butler',
      titel: l.but_titel,
      zeile: l.but_zeile,
      marke: l.but_marke,
      spielen: () => context.go(Routes.butler),
      spielenText: l.but_hin,
      ansehen: (stand.tag(Nachtkalender.schreibe(Nachtkalender.heute)) ?? 0) == 0 ? () => context.go('${Routes.butler}?tag=heute') : null,
      ansehenText: l.but_tag,
      vermerk: gespielt == 0 ? null : l.but_plakat_stand(gespielt),
    );
  }

  /// „Der Fehdehandschuh“: ein Duell, das als Nachricht hin und her fliegt, und ein Fechtclub für alle, die allein sind.
  Filmtitel _handschuh(BuildContext context, L l, MetaStore meta) {
    final stand = meta.handschuh, wartet = stand.wartend;
    return Filmtitel(
      id: 'handschuh',
      titel: l.hand_titel,
      zeile: l.hand_zeile,
      marke: l.hand_marke,
      spielen: () => context.go(Routes.handschuh),
      spielenText: l.hand_hin,
      ansehen: () => context.go('${Routes.handschuh}?club=1'),
      ansehenText: l.hand_zum_club,
      vermerk: wartet > 0 ? l.hand_plakat_wartet(wartet) : (stand.fertig == 0 ? null : l.hand_plakat_stand(stand.fertig)),
    );
  }

  /// „Einbruch rückwärts“: nachts zurückbringen, was Oma einmal genommen hat. Zu zweit, jeder sieht nur die eine Hälfte, oder allein mit ihr am Funkgerät.
  Filmtitel _rueckwaerts(BuildContext context, L l, MetaStore meta) {
    final stand = meta.rueckwaerts;
    return Filmtitel(
      id: 'rueckwaerts',
      titel: l.ein_titel,
      zeile: l.ein_zeile,
      marke: l.ein_marke,
      spielen: () => context.go(Routes.rueckwaerts),
      spielenText: l.ein_hin,
      ansehen: stand.tag(Nachtkalender.schreibe(Nachtkalender.heute)) == null ? () => context.go('${Routes.rueckwaerts}?tag=heute') : null,
      ansehenText: l.ein_tag,
      vermerk: stand.geschafft == 0 ? null : l.ein_plakat_stand(stand.geschafft),
    );
  }

  /// „Vogelfrei“: eine Person flieht über die große Europakarte, die anderen jagen sie. Geht auch allein, auf beiden Seiten.
  Filmtitel _vogelfrei(BuildContext context, L l, MetaStore meta) {
    final stand = meta.vogelfrei, gespielt = stand.partien + stand.runden;
    return Filmtitel(
      id: 'vogelfrei',
      titel: l.vog_titel,
      zeile: l.vog_zeile,
      marke: l.vog_marke,
      spielen: () => context.go(Routes.vogelfrei),
      spielenText: l.vog_hin,
      ansehen: (stand.tag(Nachtkalender.schreibe(Nachtkalender.heute)) ?? 0) == 0 ? () => context.go('${Routes.vogelfrei}?tag=heute') : null,
      ansehenText: l.vog_tag,
      vermerk: gespielt == 0 ? null : l.vog_plakat_stand(gespielt),
    );
  }

  /// „Die Stammrunde“: das Hinterzimmer, in dem alle Partyspiele zusammenlaufen.
  Filmtitel _stammrunde(BuildContext context, L l, MetaStore meta) {
    final stand = meta.stammrunde, halter = stand.lauf.halter;
    return Filmtitel(
      id: 'stammrunde',
      titel: l.stamm_titel,
      zeile: l.stamm_zeile,
      marke: l.stamm_marke,
      spielen: () => context.go(Routes.stammrunde),
      spielenText: l.stamm_rein,
      vermerk: stand.runden.isEmpty ? null : (halter == null ? l.stamm_plakat_stand(stand.runden.length) : l.stamm_pokal_bei(stand.nameVon(halter))),
    );
  }

  /// „Große Bühne“: Fernseher oder PC zeigt das Spiel, alle spielen am Handy.
  Filmtitel _grosseBuehne(BuildContext context, L l) => Filmtitel(
    id: 'grosse_buehne',
    titel: l.saal_titel,
    zeile: l.saal_zeile,
    marke: l.saal_marke,
    spielen: () => context.go(Routes.grosseBuehne),
    spielenText: l.saal_aufbauen,
    ansehen: () => context.go(Routes.gemeinsam),
    ansehenText: l.gemeinsam_titel,
  );

  /// „Maulwurf im Haus“: die große Runde, wer von euch gräbt?
  Filmtitel _maulwurf(BuildContext context, L l, MetaStore meta) {
    final spiele = meta.maulwurf.spiele;
    return Filmtitel(
      id: 'maulwurf',
      titel: l.maul_titel,
      zeile: l.maul_zeile,
      marke: l.maul_marke,
      spielen: () => context.go(_imSaal(Routes.maulwurf)),
      spielenText: l.maul_hin,
      vermerk: spiele == 0 ? null : l.maul_plakat_stand(spiele),
    );
  }

  /// „Das Gerücht“: stille Post mit Buntstiften, an einem Gerät oder jeder am eigenen.
  Filmtitel _geruecht(BuildContext context, L l, MetaStore meta) {
    final spiele = meta.geruecht.spiele;
    return Filmtitel(
      id: 'geruecht',
      titel: l.geruecht_titel,
      zeile: l.geruecht_zeile,
      marke: l.geruecht_marke,
      spielen: () => context.go(_imSaal(Routes.geruecht)),
      spielenText: l.geruecht_hin,
      vermerk: spiele == 0 ? null : l.geruecht_plakat_stand(spiele),
    );
  }

  /// „Das falsche Alibi“: das schnelle Spiel für den Tisch, daneben das Turnier im Rätselkabinett für dieselbe Runde.
  Filmtitel _alibi(BuildContext context, L l, MetaStore meta) {
    final spiele = meta.alibi.spiele;
    return Filmtitel(
      id: 'alibi',
      titel: l.alibi_titel,
      zeile: l.alibi_unter,
      marke: l.alibi_marke,
      spielen: () => context.go(_imSaal(Routes.alibi)),
      spielenText: l.alibi_spielen,
      ansehen: () => context.go('${Routes.kabinett}?turnier=1'),
      ansehenText: l.kab_turnier,
      vermerk: spiele == 0 ? null : l.alibi_plakat_stand(spiele),
    );
  }

  /// „Der Augenzeuge“: der Zug des Tages, daneben der ganze Fahrplan.
  Filmtitel _augenzeuge(BuildContext context, L l, MetaStore meta) {
    final stand = meta.augenzeuge, gefahren = stand.tag(Nachtkalender.schreibe(Nachtkalender.heute)) != null;
    return Filmtitel(
      id: 'augenzeuge',
      titel: l.zeuge_titel,
      zeile: l.zeuge_zeile,
      marke: l.zeuge_marke,
      spielen: () => context.go(gefahren ? Routes.augenzeuge : '${Routes.augenzeuge}?tag=heute'),
      spielenText: gefahren ? l.zeuge_nochmal : l.zeuge_tag,
      ansehen: () => context.go(Routes.augenzeuge),
      ansehenText: l.zeuge_alle,
      vermerk: stand.tage == 0 ? null : l.zeuge_plakat_stand(stand.tage),
    );
  }

  /// Alles, was auf dem Programm steht, nach Abschnitten. Leere Abschnitte fallen weg.
  List<(String, List<Filmtitel>)> gruppen(BuildContext context, L l, MetaStore meta) => [
    for (final gruppe in [
      (
        l.detektei_reihe_geschichte,
        [
          if (geschichte case final g? when g.reihe.any((t) => t.kapitel.isNotEmpty))
            _geschichte(context, l, meta, [for (final t in g.reihe) if (t.kapitel.isNotEmpty) t], id: 'haelfte', titel: g.titel, zeile: l.geschichte_plakat),
          for (final t in geschichte?.teile ?? const <GeschichteTeil>[])
            if (_freieFilme[t.id] case final film? when t.kapitel.isNotEmpty) _geschichte(context, l, meta, [t], id: film, titel: t.titel, zeile: l.pralinen_plakat),
        ],
      ),
      (
        l.detektei_reihe_abende,
        [
          for (final (i, a) in akten.indexed)
            Filmtitel(
              id: a.id,
              titel: a.titel,
              zeile: a.untertitel,
              marke: aktenmarke(l, a, i),
              spielen: () => context.go(Routes.abendNeuMit(a.id)),
              ansehen: () => context.go(Routes.akteVon(a.id)),
              vermerk: switch (meta.akten[a.id]) {
                final s? when s.gespielt > 0 => l.detektei_akte_stand(s.gespielt, s.bestPunkte),
                _ => null,
              },
              geloest: akteGeloest(meta.akten[a.id]),
            ),
        ],
      ),
      (
        l.detektei_reihe_zwischendurch,
        [
          if (naechte.isNotEmpty) _einsaetze(context, l, meta),
          if (auftraege.isNotEmpty) _beschattungen(context, l, meta),
          if (auftraege.isNotEmpty) _altstadt(context, l, meta),
          if (geschichte?.kapitel.isNotEmpty ?? false) _buero(context, l, meta),
          _zeitung(context, l, meta),
          _peilwagen(context, l, meta),
          _stummfilm(context, l, meta),
          _aufSendung(context, l, meta),
          _ohrenzeuge(context, l, meta),
          _elstern(context, l, meta),
          _passagiere(context, l, meta),
          _puppenhaus(context, l, meta),
          _kabinett(context, l, meta),
        ],
      ),
      (l.detektei_reihe_party, [_stammrunde(context, l, meta), _grosseBuehne(context, l), _handschuh(context, l, meta), _rueckwaerts(context, l, meta), _butler(context, l, meta), _vogelfrei(context, l, meta), _gesucht(context, l, meta), _maulwurf(context, l, meta), _unruh(context, l, meta), _bunterabend(context, l, meta), _hotel(context, l, meta), _geruecht(context, l, meta), _alibi(context, l, meta), _augenzeuge(context, l, meta)]),
    ])
      if (gruppe.$2.isNotEmpty) gruppe,
  ];
}
