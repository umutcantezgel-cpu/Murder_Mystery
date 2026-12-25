import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/runden.dart' show KartenKatalog;
import 'package:provider/provider.dart';

import '../abend/abend_rueckkehr.dart';
import '../abend/online/rueckkehr.dart';
import '../altstadt/stand.dart';
import '../app/rechner.dart';
import '../app/router.dart';
import '../app/vollbild_knopf.dart';
import '../beschattung/auftrag.dart';
import '../buero/seite.dart' show BueroSeite;
import '../einsatz/einsatz.dart';
import '../geschichte/geschichte.dart';
import '../karten/katalog_laden.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import '../tagesfall/tagesfall_zettel.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'akte_bausteine.dart';
import 'akten.dart';
import 'dienstausweis.dart';
import 'erster_fall.dart';
import 'filmplakat.dart';
import 'name_dialog.dart';
import 'schreibtisch.dart';

/// Der Start des Spiels (Route `/`): Jede Akte ist ein Film. Groß im Bild stehen Raum, Leute und
/// Schriftzug der gewählten Akte, darunter die Plakate aller Akten.
///
/// Breite Bildschirme zeigen alles auf einem Blick, mit den übrigen Seiten in der Leiste oben. Am
/// Handy wischt man durch die Filme; Fall des Tages, Sammlung, Profil und PDFs folgen darunter.
class DetekteiSeite extends StatefulWidget {
  const DetekteiSeite({super.key});

  /// Zuletzt gewählter Film; wer aus einer Akte zurückkommt, steht wieder bei ihr.
  static String? zuletzt;

  /// Das gelesene Programm je Sprache: Wer zurückkommt, sieht sofort alle Plakate.
  static final Map<String, _Programm> _gelesen = {};

  /// Liest das Programm und holt die Bilder der Plakate, bevor die Seite steht. Schlägt es fehl, liest die Seite selbst
  /// und zeigt den Fehler.
  static Future<void> vorladen() async {
    try {
      final (akten, _, _, _) = await _DetekteiSeiteState._laden();
      final ids = ['haelfte', for (final a in akten) a.id, 'nacht', 'strasse', 'altstadt', 'buero', 'zeitung', 'peilwagen', 'auf_sendung', 'ohrenzeuge', 'puppenhaus', 'kabinett', 'unruh', 'bunterabend', 'geruecht', 'alibi', 'augenzeuge'];
      void hole(String pfad) => AssetImage(pfad)
          .resolve(ImageConfiguration.empty)
          .addListener(ImageStreamListener((bild, _) => bild.dispose(), onError: (_, _) {}));
      hole(Kulissenbild.pfad(ids.first, 1));
      for (final id in ids) {
        hole(Plakatkunst.pfad(id));
      }
      // Die großen Bilder der übrigen Filme holt der Browser in Ruhe hinterher, damit das Umschalten nicht wartet.
      if (kIsWeb) unawaited(_grosseBilder(ids));
    } catch (e) {
      debugPrint('DETEKTEI vorladen fehler $e');
    }
  }

  static Future<void> _grosseBilder(List<String> ids) async {
    await Future<void>.delayed(const Duration(seconds: 3));
    for (final id in ids) {
      for (final pfad in [Kulissenbild.pfad(id, 1), if (id != 'haelfte' && id != 'nacht') 'assets/plakate/$id.webp']) {
        try {
          await rootBundle.load(pfad);
        } catch (_) {
          return;
        }
      }
    }
  }

  @override
  State<DetekteiSeite> createState() => _DetekteiSeiteState();
}

/// Akten, lange Geschichte, Nachteinsätze, Beschattungen.
typedef _Programm = (List<AkteInfo>, Geschichte?, List<String>, List<String>);

class _DetekteiSeiteState extends State<DetekteiSeite> {
  late Future<_Programm> _programm = _laden();

  /// Alle Akten, die lange Geschichte, die Nachteinsätze und die Beschattungen. Was davon nicht zu lesen ist, fehlt im
  /// Programm; nur ohne die Akten geht es nicht.
  static Future<_Programm> _laden() async {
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
    return DetekteiSeite._gelesen[kuerzel] = (await AktenKatalog.laden(), await geschichte, await naechte, await auftraege);
  }

  /// Holt im Browser schon das Bild hinter dem Titel des nächsten Kapitels, damit es dort gleich steht.
  Future<void> _naechsterOrt(Geschichte? g) async {
    if (!mounted) return;
    final weiter = g?.naechstes(context.read<MetaStore>());
    if (weiter == null || !weiter.id.startsWith('geschichte_')) return;
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) await precacheImage(AssetImage(Kulissenbild.pfad(weiter.id, 1)), context, onError: (_, _) {});
  }

  /// Katalog der Sammelkarten für den Fortschritt der Sammlung.
  KartenKatalog? _katalog;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) unawaited(_programm.then((p) => _naechsterOrt(p.$2), onError: (_) {}));
    kartenBereit(context.read<MetaStore>())
        .then((k) {
          if (mounted) setState(() => _katalog = k);
        })
        .catchError((Object e) {
          debugPrint('DETEKTEI karten fehler $e');
        });
    // Beim ersten Start fragt das Spiel nach dem Namen. Ist es zugleich das erste Bild überhaupt, zeigt es gleich die
    // Frage, statt die Startseite zu zeichnen und sofort zu verdecken.
    if (!context.read<MetaStore>().hasName) {
      final bindung = WidgetsBinding.instance..deferFirstFrame();
      bindung.addPostFrameCallback((_) {
        if (mounted) showNameDialog(context, first: true);
        bindung.addPostFrameCallback((_) => bindung.allowFirstFrame());
        bindung.scheduleFrame();
      });
    }
  }

  /// Am Rechner: das Programm schließen, nach einer Rückfrage.
  Future<void> _beenden() async {
    final l = L.of(context);
    final ja = await frageKarteikarte(context, titel: l.rechner_beenden_titel, text: l.rechner_beenden_text, ja: l.rechner_beenden, nein: l.rechner_beenden_nein);
    if (ja) await Rechner.instanz.beenden();
  }

  /// Die lange Geschichte als erster Film: weiter im nächsten Kapitel, alle Kapitel auf ihrer Seite.
  Filmtitel _geschichte(L l, Geschichte g, MetaStore meta) {
    final fertig = g.kapitel.where((k) => meta.ermittlungFertig(k.id) != null).length;
    final weiter = g.naechstes(meta);
    return Filmtitel(
      id: 'haelfte',
      titel: g.titel,
      zeile: fertig == 0 || weiter == null ? l.geschichte_plakat : l.geschichte_plakat_weiter(weiter.titel),
      marke: l.geschichte_umfang(g.kapitel.length, (g.minuten / 60).round()),
      spielen: () => context.go(weiter == null ? Routes.geschichte : Routes.ermittlungVon(weiter.id)),
      spielenText: fertig == 0 ? l.geschichte_beginnen : l.geschichte_weiter,
      ansehen: () => context.go(Routes.geschichte),
      ansehenText: l.geschichte_alle_kapitel,
      vermerk: fertig == 0 ? null : l.geschichte_fortschritt(fertig, g.kapitel.length),
    );
  }

  /// Die Nachteinsätze als zweiter Film: gleich in die nächste offene Nacht, alle auf ihrer Seite.
  Filmtitel _einsaetze(L l, List<String> naechte, MetaStore meta) {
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
  Filmtitel _beschattungen(L l, List<String> auftraege, MetaStore meta) {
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
  Filmtitel _altstadt(L l, MetaStore meta) {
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

  /// Das eigene Büro, sobald das erste Kapitel gelöst ist.
  Filmtitel _buero(L l, MetaStore meta) => Filmtitel(
    id: 'buero',
    titel: l.buero_titel,
    zeile: l.buero_unter,
    marke: l.buero_marke,
    spielen: () => context.go(Routes.buero),
    spielenText: l.buero_eintreten,
    vermerk: meta.ermittlungFertig(BueroSeite.ab) == null ? l.buero_ab : null,
  );

  /// Das Puppenhaus: gleich in die nächste offene Nacht, alle Häuser auf ihrer Seite.
  Filmtitel _puppenhaus(L l, MetaStore meta) {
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
  Filmtitel _zeitung(L l, MetaStore meta) {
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

  Filmtitel _peilwagen(L l, MetaStore meta) {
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

  Filmtitel _aufSendung(L l, MetaStore meta) {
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

  Filmtitel _ohrenzeuge(L l, MetaStore meta) {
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
  Filmtitel _kabinett(L l, MetaStore meta) {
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
  Filmtitel _unruh(L l, MetaStore meta) {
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
  Filmtitel _bunterabend(L l, MetaStore meta) {
    final abende = meta.bunterabend.abende;
    return Filmtitel(
      id: 'bunterabend',
      titel: l.bunt_titel,
      zeile: l.bunt_plakat_zeile,
      marke: l.bunt_marke,
      spielen: () => context.go(Routes.bunterabendTreffen),
      spielenText: l.bunt_hin,
      vermerk: abende == 0 ? null : l.bunt_plakat_stand(abende),
    );
  }

  /// „Das Gerücht“: stille Post mit Buntstiften, an einem Gerät oder jeder am eigenen.
  Filmtitel _geruecht(L l, MetaStore meta) {
    final spiele = meta.geruecht.spiele;
    return Filmtitel(
      id: 'geruecht',
      titel: l.geruecht_titel,
      zeile: l.geruecht_zeile,
      marke: l.geruecht_marke,
      spielen: () => context.go(Routes.geruecht),
      spielenText: l.geruecht_hin,
      vermerk: spiele == 0 ? null : l.geruecht_plakat_stand(spiele),
    );
  }

  /// „Das falsche Alibi“: das schnelle Spiel für den Tisch, daneben das Turnier im Rätselkabinett für dieselbe Runde.
  Filmtitel _alibi(L l, MetaStore meta) {
    final spiele = meta.alibi.spiele;
    return Filmtitel(
      id: 'alibi',
      titel: l.alibi_titel,
      zeile: l.alibi_unter,
      marke: l.alibi_marke,
      spielen: () => context.go(Routes.alibi),
      spielenText: l.alibi_spielen,
      ansehen: () => context.go('${Routes.kabinett}?turnier=1'),
      ansehenText: l.kab_turnier,
      vermerk: spiele == 0 ? null : l.alibi_plakat_stand(spiele),
    );
  }

  /// „Der Augenzeuge“: der Zug des Tages, daneben der ganze Fahrplan.
  Filmtitel _augenzeuge(L l, MetaStore meta) {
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
  List<(String, List<Filmtitel>)> _gruppen(L l, List<AkteInfo> akten, Geschichte? g, List<String> naechte, List<String> auftraege, MetaStore meta) => [
    for (final gruppe in [
      (l.detektei_reihe_geschichte, [if (g != null && g.kapitel.isNotEmpty) _geschichte(l, g, meta)]),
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
          if (naechte.isNotEmpty) _einsaetze(l, naechte, meta),
          if (auftraege.isNotEmpty) _beschattungen(l, auftraege, meta),
          if (auftraege.isNotEmpty) _altstadt(l, meta),
          if (g != null && g.kapitel.isNotEmpty) _buero(l, meta),
          _zeitung(l, meta),
          _peilwagen(l, meta),
          _aufSendung(l, meta),
          _ohrenzeuge(l, meta),
          _puppenhaus(l, meta),
          _kabinett(l, meta),
        ],
      ),
      (l.detektei_reihe_party, [_unruh(l, meta), _bunterabend(l, meta), _geruecht(l, meta), _alibi(l, meta), _augenzeuge(l, meta)]),
    ])
      if (gruppe.$2.isNotEmpty) gruppe,
  ];

  @override
  Widget build(BuildContext context) => FutureBuilder<_Programm>(
    initialData: DetekteiSeite._gelesen[sprache.value],
    future: _programm,
    builder: (context, snap) {
      final l = L.of(context);
      final meta = context.watch<MetaStore>();
      final (akten, geschichte, naechte, auftraege) = snap.data ?? (const <AkteInfo>[], null, const <String>[], const <String>[]);
      final gruppen = _gruppen(l, akten, geschichte, naechte, auftraege, meta);
      final filme = [for (final (_, titel) in gruppen) ...titel];
      final abschnitte = <int, String>{};
      var erstes = 0;
      for (final (schild, titel) in gruppen) {
        abschnitte[erstes] = schild;
        erstes += titel.length;
      }
      final stelle = filme.indexWhere((f) => f.id == DetekteiSeite.zuletzt);
      final wahl = stelle < 0 ? 0 : stelle;
      final film = filme.isEmpty ? null : filme[wahl];
      final katalog = _katalog;
      final sicht = _Sicht(
        filme: filme,
        abschnitte: abschnitte,
        wahl: wahl,
        onWahl: (i) => setState(() => DetekteiSeite.zuletzt = filme[i].id),
        druck: switch (akten.where((a) => a.druckbar).firstOrNull) {
          final a? => () => context.go(Routes.druckmappeVon(a.id, ausDetektei: true)),
          _ => null,
        },
        karten: katalog == null ? null : (katalog.alle.where((k) => meta.besitztKarte(k.id)).length, katalog.alle.length),
        neueste: katalog == null || meta.neuesteKarte == null ? null : katalog[meta.neuesteKarte!]?.titel,
        beenden: Rechner.aktiv ? _beenden : null,
        fehler: snap.hasError ? () => setState(() => _programm = _laden()) : null,
      );
      final g = MediaQuery.sizeOf(context);
      final breit = g.width >= 900 && g.height >= 560 && g.width > g.height;
      return AkteThema(
        akte: film?.id ?? '',
        child: Builder(
          builder: (context) => Scaffold(
            backgroundColor: MFarben.von(context).grund,
            body: MKulisse(akte: film?.id, offen: 0.92, child: breit ? _Leinwand(sicht) : _Handzettel(sicht)),
          ),
        ),
      );
    },
  );
}

/// Was beide Fassungen der Startseite zeigen.
class _Sicht {
  const _Sicht({required this.filme, required this.abschnitte, required this.wahl, required this.onWahl, this.druck, this.karten, this.neueste, this.beenden, this.fehler});

  final List<Filmtitel> filme;
  final Map<int, String> abschnitte;
  final int wahl;
  final ValueChanged<int> onWahl;

  /// Öffnet die Druckmappe der ersten Akte mit Druckfassung.
  final VoidCallback? druck;

  /// Karten im Besitz und Karten insgesamt.
  final (int, int)? karten;
  final String? neueste;
  final VoidCallback? beenden;

  /// Nochmal laden, wenn die Akten nicht zu lesen waren.
  final VoidCallback? fehler;

  Filmtitel? get film => filme.isEmpty ? null : filme[wahl];

  void blaettern(int um) {
    if (filme.isEmpty) return;
    onWahl((wahl + um) % filme.length);
  }
}

/// PC, Steam Deck und Tablet quer.
class _Leinwand extends StatelessWidget {
  const _Leinwand(this.s);

  final _Sicht s;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = MediaQuery.sizeOf(context);
    final f = MFarben.von(context);
    final rand = (g.width * 0.035).clamp(28.0, 72.0);
    final zahl = math.max(s.filme.length, 1);
    final plakat = math.min((g.width - 2 * rand - Plakatreihe.zwischenraum(zahl, s.abschnitte)) / zahl, g.height * 0.17).clamp(88.0, 200.0);
    final streifen = Plakatreihe.hoehe(plakat);
    final titel = math.min(g.width * 0.082, g.height * (g.height < 860 ? 0.12 : 0.145)).clamp(54.0, 170.0);
    // Text und Knöpfe links, das Bild rechts daneben und unter der Leiste: Helle Schrift auf dem hellen Blatt wäre nicht zu lesen.
    final textbreite = (g.width * 0.52).clamp(580.0, 860.0);
    final bildhoehe = math.min(g.height * 0.8, g.height - streifen * 0.62 - MediaQuery.paddingOf(context).top - 74);
    final bildbreite = math.min(math.min(g.width * 0.66, g.height * 1.2), (g.width * 1.02 - rand - textbreite) / 0.79);
    final film = s.film;
    final leiste = Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: MordakteWortmarke(groesse: (g.height * 0.038).clamp(28.0, 44.0)),
          ),
        ),
        // Mit sehr großer Schrift brechen die Knöpfe in eine zweite Zeile um.
        Expanded(
          flex: 5,
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (s.druck != null) MKnopf(text: l.detektei_druck_pdfs, art: MKnopfArt.leise, onPressed: s.druck),
              MKnopf(text: l.tagesfall_titel, art: MKnopfArt.leise, onPressed: () => context.go(Routes.tagesfall)),
              MKnopf(text: l.detektei_sammlung, art: MKnopfArt.leise, onPressed: () => context.go(Routes.sammlung)),
              MKnopf(text: l.detektei_profil, art: MKnopfArt.leise, onPressed: () => context.go(Routes.profile)),
            ],
          ),
        ),
        const VollbildKnopf(),
        MTonSchalter(an: l.ton_an, aus: l.ton_aus),
        if (s.beenden != null) IconButton(tooltip: l.rechner_beenden, color: f.papier, icon: const Icon(Icons.power_settings_new_rounded), onPressed: s.beenden),
      ],
    );
    return MHintergrund(
      child: Stack(
        children: [
          Positioned(
            right: -g.width * 0.02,
            bottom: streifen * 0.62,
            width: bildbreite,
            height: bildhoehe,
            child: IgnorePointer(
              child: _Auftritt(film?.id ?? '', child: Plakatfiguren(akte: film?.id ?? '')),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: streifen * 1.7,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.9), f.grund],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: EdgeInsets.fromLTRB(rand, 14, rand - 12, 0), child: leiste),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final inhalt = ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: textbreite),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (s.fehler != null) _Fehler(s.fehler!),
                            if (film != null) ...[
                              _Auftritt(film.id, frei: true, child: _Titelblock(film, groesse: titel)),
                              const SizedBox(height: MMass.s20),
                              const _Rueckkehr(),
                              ErsterFall(gewaehlt: film.id, sonst: _Knoepfe(film)),
                            ],
                          ],
                        ),
                      );
                      // Steht noch „Abend fortsetzen“ dabei, wird es in kleinen Fenstern eng: Dann rückt alles ein wenig zusammen,
                      // statt an die Plakate zu stoßen. Wer große Schrift braucht, rollt lieber.
                      if (MediaQuery.textScalerOf(context).scale(10) <= 11.5) {
                        return Padding(
                          padding: EdgeInsets.only(left: rand, top: 6, bottom: 14),
                          child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: inhalt),
                        );
                      }
                      return SingleChildScrollView(
                        padding: EdgeInsets.only(left: rand, bottom: 14),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 14)), child: inhalt),
                        ),
                      );
                    },
                  ),
                ),
                if (s.filme.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: Plakatreihe(titel: s.filme, abschnitte: s.abschnitte, gewaehlt: s.wahl, onWahl: s.onWahl, breite: plakat, rand: rand),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Handy und Tablet hochkant: das Plakat bildschirmgroß, darunter alles Weitere.
class _Handzettel extends StatelessWidget {
  const _Handzettel(this.s);

  final _Sicht s;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = MediaQuery.sizeOf(context);
    final f = MFarben.von(context);
    final oben = MediaQuery.paddingOf(context).top;
    final film = s.film;
    final quer = g.width > g.height;
    final buehne = quer ? g.height * 0.9 : math.min(g.height * 0.64, g.width * 1.42);
    final rand = g.width >= 600 ? 36.0 : 20.0;
    final titel = math.min(g.width * 0.165, buehne * 0.17).clamp(44.0, 120.0);
    final karten = s.karten;
    final wort = Padding(
      padding: EdgeInsets.fromLTRB(rand, oben + 8, rand - 10, 0),
      child: Row(
        children: [
          const Expanded(
            child: Align(alignment: Alignment.centerLeft, child: MordakteWortmarke(groesse: 27)),
          ),
          if (s.druck != null)
            IconButton(
              tooltip: l.detektei_druck_pdfs,
              color: f.papier,
              icon: const Icon(Icons.print_rounded),
              constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
              onPressed: s.druck,
            ),
          MTonSchalter(an: l.ton_an, aus: l.ton_aus),
        ],
      ),
    );
    final held = SizedBox(
      height: buehne,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: Kulissenbild(akte: film?.id ?? '')),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [f.grund.withValues(alpha: 0.72), f.nachtOben.withValues(alpha: 0.2), f.grund.withValues(alpha: 0.1), f.grund],
                  stops: const [0, 0.24, 0.5, 1],
                ),
              ),
            ),
          ),
          Positioned(
            left: quer ? g.width * 0.36 : -g.width * 0.14,
            right: quer ? 0 : -g.width * 0.14,
            bottom: quer ? 0 : buehne * 0.2,
            top: oben + 44,
            child: _Auftritt(film?.id ?? '', child: Plakatfiguren(akte: film?.id ?? '')),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -1,
            height: buehne * 0.6,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.8), f.grund],
                  stops: const [0, 0.55, 0.72],
                ),
              ),
            ),
          ),
          if (film != null)
            Positioned(
              left: rand,
              right: rand,
              bottom: 0,
              child: _Auftritt(film.id, frei: true, child: _Titelblock(film, groesse: titel, zeile: false)),
            ),
          Positioned(left: 0, right: 0, top: 0, child: wort),
        ],
      ),
    );
    return ColoredBox(
      color: f.grund,
      child: RollFlaeche(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (film == null)
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s24),
                child: wort,
              )
            else
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: film.ansehen,
                excludeFromSemantics: true,
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v.abs() > 120) s.blaettern(v < 0 ? 1 : -1);
                },
                child: held,
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 760 + 2 * rand),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(rand, MMass.s12, rand, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (s.fehler != null) _Fehler(s.fehler!),
                      if (film != null) ...[
                        Text(film.zeile, style: MPapierSchrift.erzaehler),
                        if (film.vermerk != null) _Vermerk(film),
                        const SizedBox(height: MMass.s16),
                        const _Rueckkehr(),
                        ErsterFall(gewaehlt: film.id, sonst: _Knoepfe(film, breit: true)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (s.filme.isNotEmpty) ...[
              const SizedBox(height: MMass.s24),
              Plakatreihe(titel: s.filme, abschnitte: s.abschnitte, gewaehlt: s.wahl, onWahl: s.onWahl, breite: g.width >= 600 ? 150 : 112, rand: rand),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 760 + 2 * rand),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(rand, 0, rand, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TagesfallZettel(),
                      const SizedBox(height: MMass.s16),
                      _Eintrag(
                        bild: const Icon(Icons.style_outlined, size: 30),
                        titel: l.detektei_sammlung,
                        hinweis: karten == null ? l.detektei_sammlung_hinweis : l.karten_sammlung_fortschritt(karten.$1, karten.$2),
                        zusatz: s.neueste == null ? null : l.karten_detektei_neueste(s.neueste!),
                        onTap: () => context.go(Routes.sammlung),
                      ),
                      const _ProfilEintrag(),
                      if (s.druck != null) _Eintrag(bild: const Icon(Icons.print_rounded, size: 30), titel: l.detektei_druck_pdfs, onTap: s.druck!),
                      if (s.beenden != null) _Eintrag(bild: const Icon(Icons.power_settings_new_rounded, size: 30), titel: l.rechner_beenden, onTap: s.beenden!),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Blendet beim Wechsel des Films weich über.
class _Auftritt extends StatelessWidget {
  const _Auftritt(this.id, {required this.child, this.frei = false});

  final String id;
  final Widget child;

  /// Der scheidende Titel darf höher sein als der neue. Figuren füllen dagegen ihren Platz und brauchen seine Höhe.
  final bool frei;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MBewegung.normal(context),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: const Interval(0.5, 1, curve: Curves.easeIn),
    layoutBuilder: (jetzt, frueher) => Stack(
      alignment: Alignment.bottomLeft,
      children: [
        for (final k in mVorher(jetzt, frueher))
          Positioned.fill(
            child: OverflowBox(
              alignment: Alignment.bottomLeft,
              maxHeight: frei ? double.infinity : null,
              child: ExcludeSemantics(child: k),
            ),
          ),
        ?jetzt,
      ],
    ),
    transitionBuilder: (kind, a) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0.03, 0), end: Offset.zero).animate(a),
        child: kind,
      ),
    ),
    child: KeyedSubtree(key: ValueKey(id), child: child),
  );
}

/// Marke, Schriftzug und der eine Satz.
class _Titelblock extends StatelessWidget {
  const _Titelblock(this.film, {required this.groesse, this.zeile = true});

  final Filmtitel film;
  final double groesse;
  final bool zeile;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(film.marke, style: MPapierSchrift.marke.copyWith(color: MFarben.von(context).akzentHell)),
      SizedBox(height: groesse * 0.1),
      MAktentitel(akte: film.id, titel: film.titel, groesse: groesse),
      if (zeile) ...[
        SizedBox(height: groesse * 0.14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(film.zeile, style: MPapierSchrift.erzaehler.copyWith(fontSize: 23)),
        ),
        if (film.vermerk != null) _Vermerk(film),
      ],
    ],
  );
}

/// Bisheriges Ergebnis einer Akte.
class _Vermerk extends StatelessWidget {
  const _Vermerk(this.film);

  final Filmtitel film;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final l = L.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8),
      child: Row(
        children: [
          if (film.geloest) ...[Icon(Icons.check_circle_rounded, size: 20, color: f.akzentHell), const SizedBox(width: 7)],
          Flexible(
            child: Text([if (film.geloest) l.verdict_stamp_solid, film.vermerk!].join(', '), style: MPapierSchrift.leise.copyWith(color: f.akzentHell, fontSize: 17)),
          ),
        ],
      ),
    );
  }
}

/// Spielen, Akte ansehen, Beitreten. Ein Film ohne eigene Seite hat keinen Knopf dafür.
class _Knoepfe extends StatelessWidget {
  const _Knoepfe(this.film, {this.breit = false});

  final Filmtitel film;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final spielen = MKnopf(text: film.spielenText ?? l.start_spielen, icon: Icons.play_arrow_rounded, gross: true, breit: breit, ganzeWorte: true, onPressed: film.spielen);
    final ansehen = film.ansehen == null ? null : MKnopf(text: film.ansehenText ?? l.start_ansehen, art: MKnopfArt.zweit, breit: breit, ganzeWorte: true, onPressed: film.ansehen);
    final beitreten = MKnopf(
      text: l.detektei_beitreten,
      art: breit ? MKnopfArt.zweit : MKnopfArt.leise,
      breit: breit,
      ganzeWorte: true,
      semantik: '${l.detektei_beitreten}. ${l.detektei_beitreten_hinweis}',
      onPressed: () => context.go(Routes.beitreten),
    );
    if (!breit) return Wrap(spacing: MMass.s12, runSpacing: MMass.s12, crossAxisAlignment: WrapCrossAlignment.center, children: [spielen, ?ansehen, beitreten]);
    return LayoutBuilder(
      builder: (context, box) {
        final neben = box.maxWidth > 250 * MediaQuery.textScalerOf(context).scale(1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            spielen,
            const SizedBox(height: MMass.s12),
            if (ansehen == null)
              beitreten
            else if (neben)
              Row(
                children: [
                  Expanded(child: ansehen),
                  const SizedBox(width: MMass.s12),
                  Expanded(child: beitreten),
                ],
              )
            else ...[
              ansehen,
              const SizedBox(height: MMass.s12),
              beitreten,
            ],
          ],
        );
      },
    );
  }
}

/// Ein abgelegter Abend (Solo oder reihum) und ein Platz in einem Online-Abend.
class _Rueckkehr extends StatelessWidget {
  const _Rueckkehr();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 560),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [AbendRueckkehr(), OnlineRueckkehr()]),
  );
}

class _Fehler extends StatelessWidget {
  const _Fehler(this.nochmal);

  final VoidCallback nochmal;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MBlatt(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.detektei_akten_fehler, style: MPapierSchrift.text),
          const SizedBox(height: MMass.s12),
          MKnopf(text: l.detektei_nochmal, art: MKnopfArt.zweit, onPressed: nochmal),
        ],
      ),
    );
  }
}

/// Zeile unter den Plakaten: Bild, Titel, Hinweis.
class _Eintrag extends StatelessWidget {
  const _Eintrag({required this.bild, required this.titel, required this.onTap, this.hinweis, this.zusatz});

  final Widget bild;
  final String titel;
  final String? hinweis;
  final String? zusatz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s12),
      child: Semantics(
        button: true,
        child: MBlatt(
          onTap: onTap,
          padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
          child: Row(
            children: [
              IconTheme.merge(
                data: IconThemeData(color: f.akzent),
                child: SizedBox(width: 46, child: Center(child: bild)),
              ),
              const SizedBox(width: MMass.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MGanzeWorte(titel, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 23)),
                    if (hinweis != null) GanzeWorte(hinweis!, style: MPapierSchrift.leise),
                    if (zusatz != null) GanzeWorte(zusatz!, style: MPapierSchrift.leise.copyWith(color: f.akzentHell)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: f.papierLeise),
            ],
          ),
        ),
      ),
    );
  }
}

/// Das eigene Gesicht mit Rang; führt ins Profil.
class _ProfilEintrag extends StatelessWidget {
  const _ProfilEintrag();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    final name = meta.name ?? l.name_default;
    return MergeSemantics(
      child: _Eintrag(
        bild: MPortrait(look: detektivAussehen(meta), groesse: 46, stimmung: PortraitStimmung.freundlich),
        titel: l.detektei_profil,
        hinweis: '$name, ${l.rankName(meta.rank)}',
        onTap: () => context.go(Routes.profile),
      ),
    );
  }
}
