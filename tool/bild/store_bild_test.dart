// ignore_for_file: invalid_use_of_visible_for_testing_member
// Bildwerkstatt für Stores und Webseite: die Szenen der Store-Bilder in voller Auflösung, wie sie
// auf Handy und Tablet aussehen. `tool/store/bilder.mjs` ruft das hier auf und setzt sie ins Bild.
//   SPRACHE=en GERAET=handy NUR=verhoer,karte flutter test tool/bild/store_bild_test.dart
//   →  build/store-bilder/roh/<gerät>-<motiv>-<sprache>.png
// Nie den Täter zeigen: keine Auflösung, kein Finale, kein letztes Kapitel.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/ablaeufe.dart';
import 'package:mordakte/butler/buehne.dart';
import 'package:mordakte/butler/dienst.dart';
import 'package:mordakte/butler/spielwerk.dart' as butler show Akt, Spielwerk;
import 'package:mordakte/butler/vorrat.dart' show Butlervorrat;
import 'package:mordakte/alibi/alibi_seite.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/augenzeuge/augenzeuge_seite.dart';
import 'package:mordakte/ermittlung/gemeinsam/reihum.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/geruecht/seite.dart';
import 'package:mordakte/geruecht/teile.dart' show Geruechtekueche;
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/geruecht/vorrat.dart';
import 'package:mordakte/gesucht/gesucht_seite.dart';
import 'package:mordakte/gesucht/vorrat.dart';
import 'package:mordakte/maulwurf/seite.dart';
import 'package:mordakte/maulwurf/tisch.dart' show Maulwurfphase;
import 'package:mordakte/maulwurf/vorrat.dart';
import 'package:mordakte/stammrunde/melden.dart';
import 'package:mordakte/stammrunde/seite.dart';
import 'package:mordakte/stammrunde/vorrat.dart';
import 'package:mordakte/elstern/elstern_seite.dart';
import 'package:mordakte/elstern/jagd.dart' show Fall, Sache;
import 'package:mordakte/elstern/stand.dart' show Auftrag;
import 'package:mordakte/elstern/vorrat.dart';
import 'package:mordakte/rueckwaerts/aufgabe.dart' as einbruch show Art;
import 'package:mordakte/rueckwaerts/nachtspiel.dart' show Nachtspiel, NachtspielState;
import 'package:mordakte/rueckwaerts/rueckwaerts_seite.dart';
import 'package:mordakte/rueckwaerts/vorrat.dart' show Nachtvorrat;
import 'package:mordakte/vogelfrei/stand.dart' show Partie;
import 'package:mordakte/vogelfrei/vogelfrei_seite.dart';
import 'package:mordakte/vogelfrei/vorrat.dart' show Fluchtvorrat;
import 'package:mordakte/passagiere/passagiere_seite.dart';
import 'package:mordakte/passagiere/reise.dart' show Zeichen;
import 'package:mordakte/passagiere/vorrat.dart';
import 'package:mordakte/handschuh/duell.dart';
import 'package:mordakte/handschuh/handschuh_seite.dart';
import 'package:mordakte/handschuh/stand.dart';
import 'package:mordakte/handschuh/vorrat.dart';
import 'package:mordakte/handschuh/waffe.dart';
import 'package:mordakte/kabinett/werkstatt.dart' show Werkstatt;
import 'package:mordakte/meta/meta_store.dart' as ich show Gesicht, Loadout;
import 'package:mordakte/hotel/hotel_seite.dart';
import 'package:mordakte/hotel/nachtpult.dart';
import 'package:mordakte/hotel/vorrat.dart';
import 'package:mordakte/augenzeuge/gesicht.dart';
import 'package:mordakte/augenzeuge/tischrunde.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/sendung_seite.dart';
import 'package:mordakte/auf_sendung/stueck.dart';
import 'package:mordakte/buero/seite.dart';
import 'package:mordakte/bunterabend/seite.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/detektei/programm.dart' as detektei show Programm;
import 'package:mordakte/ermittlung/gemeinsam/runde.dart' show RundenKapitel;
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/game/input/erste_schritte.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/altstadt/stadt.dart' as altstadt show Stadt;
import 'package:mordakte/kalender/kalender_seite.dart';
import 'package:mordakte/kalender/tagewerk.dart';
import 'package:mordakte/kalender/vorrat.dart';
import 'package:mordakte/kasse/kasse_seite.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart' show lookupL;
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/party/skript.dart';
import 'package:mordakte/peilwagen/fahrt.dart' show Fahrt;
import 'package:mordakte/peilwagen/karte.dart' show Karte;
import 'package:mordakte/peilwagen/lose.dart' show Loesung;
import 'package:mordakte/peilwagen/nacht.dart' show Peilbuch;
import 'package:mordakte/peilwagen/nacht_seite.dart' show NachtSeite;
import 'package:mordakte/puppenhaus/haeuser.dart';
import 'package:mordakte/puppenhaus/nacht.dart' hide Satz;
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/stil.dart' show AkteThema, RollFlaeche;
import 'package:mordakte/tagesfall/tagesfall.dart';
import 'package:mordakte/unruh/hausspiel.dart';
import 'package:mordakte/unruh/tisch.dart';
import 'package:mordakte/unruh/uhr.dart';
import 'package:mordakte/unruh/vorrat.dart';
import 'package:mordakte/unruh/werk.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/altstadt/hilfe.dart';
import '../../test/altstadt/seiten.dart';
import 'package:mordakte/stummfilm/abend.dart';
import 'package:mordakte/stummfilm/film_seite.dart';
import 'package:mordakte/stummfilm/noten.dart' show Stufe, leseBlaetter;
import 'package:mordakte/stummfilm/saal.dart';
import 'package:mordakte/stummfilm/vorstellung.dart' show Vorstellung;
import '../../test/auf_sendung/spieler.dart';
import '../../test/bunterabend/mitspieler.dart';
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/kalender/kalender_hilfe.dart';
import '../../test/stammrunde/stamm_hilfe.dart' show fuelleBuch;
import '../../test/rueckwaerts/mitspieler.dart' show Mitdenker;
import '../../test/vogelfrei/vogel_hilfe.dart' show Vogelspiel;
import 'alibi_schnecke.dart';
import 'store_werkbank.dart';

/// Größe in Punkten, Pixel je Punkt, Rand oben und unten (Kamera und Wischbalken).
const _geraete = {
  'handy': (Size(440, 956), 2.5, 44.0, 22.0),
  'tablet': (Size(834, 1112), 2.1, 24.0, 20.0),
};

/// Das eingerichtete Büro: Möbel, Kachel, Farbe.
const _buero = <(String, int, int, int)>[
  ('laeufer', 5, 4, 2), ('laeufer', 6, 4, 2), ('laeufer', 5, 5, 2), ('laeufer', 6, 5, 2), //
  ('klavier', 9, 1, 0), ('christbaum', 10, 6, 0), ('aquarium', 1, 5, 0), ('kamin', 1, 3, 0), ('sofa', 5, 4, 1), ('ohrensessel', 7, 5, 3), ('ruestung', 10, 3, 0),
  ('stehlampe', 3, 6, 3), ('hundekorb', 8, 5, 0), ('fernrohr', 10, 5, 0), ('palme', 1, 6, 0), //
];

void main() {
  final nur = Platform.environment['NUR']?.split(',');
  final geraete = Platform.environment['GERAET']?.split(',');
  final sprache = Platform.environment['SPRACHE'] ?? 'de';

  setUpAll(() async {
    await werkbankEinrichten(sprache);
    // Zahlen für die Überschriften, damit sie mit jedem neuen Kapitel stimmen.
    final g = await Geschichte.laden();
    File('build/store-bilder/roh/zahlen.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({'kapitel': g.reihe.fold(0, (n, t) => n + t.kapitel.length), 'stunden': g.reihe.fold(0, (n, t) => n + t.minuten) ~/ 60, 'akten': (await AktenKatalog.laden()).length}));
  });

  for (final MapEntry(key: geraet, value: (groesse, faktor, oben, unten)) in _geraete.entries) {
    if (geraete != null && !geraete.contains(geraet)) continue;
    final zoom = geraet == 'handy' ? 1.25 : 1.0;

    /// Ein Motiv: [tun] baut die Seite auf, danach wird sie abgelichtet. Mit [bogen] hat es seine eigene Größe.
    void motiv(String name, Future<void> Function(Werkbank w) tun, {Size? bogen}) {
      if (nur != null && !nur.contains(name)) return;
      testWidgets('$geraet $name', (t) async {
        final w = bogen == null ? Werkbank(t, sprache, groesse: groesse, faktor: faktor, oben: oben, unten: unten) : Werkbank(t, sprache, groesse: bogen, faktor: 1);
        await tun(w);
        await t.runAsync(() async {
          final b = await w.foto();
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/store-bilder/roh/$geraet-$name-$sprache.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
        await w.fertig('$geraet $name');
      });
    }

    motiv('start', (w) async {
      DetekteiSeite.zuletzt = 'blue_palm';
      await w.seite(Routes.start);
    });
    motiv('geschichte', (w) async {
      await w.geschichte('gewoelbe', bis: 'gewoelbe_05');
      // Bis zu den Fotos hinunter.
      await w.t.drag(find.byType(RollFlaeche).first, Offset(0, geraet == 'handy' ? -720 : -640), warnIfMissed: false);
      await w.laufe(const Duration(milliseconds: 600));
    });
    motiv('kartei', (w) => w.kartei('ravensmoor', 'koechin', bis: 'ravensmoor_04'));
    motiv('verhoer', (w) async {
      await w.verhoer('ravensmoor_01', hand: verhoerHand);
      for (var i = 0; i <= 12; i++) {
        await w.zieheBeweis('f_stiefel', i / 12);
        await w.laufe(const Duration(milliseconds: 25));
      }
      await w.laufe(const Duration(milliseconds: 300));
    });
    motiv('wand', (w) => w.wand('nachtexpress_02', 'f_bett', 'f_holz', mitte: 'ne_schluessel', blick: geraet == 'handy' ? 0.74 : 1.05, ohne: const {'ne_leuchter', 'f_laterne', 'f_gong', 'f_gewicht', 'f_passt_nicht', 'f_mappe', 'f_strom'}));
    motiv('scheibe', (w) => w.raetsel('ravensmoor_04', RaetselArt.scheibe));
    // Die Grabung, das Herrenhaus und die Burg.
    motiv('karte', (w) => w.karte('siegel_01', zoom: zoom));
    motiv('haus', (w) => w.karte('ravensmoor_01', zoom: zoom));
    motiv('burg', (w) => w.karte('gewoelbe_01', zoom: zoom));
    motiv('gemeinsam', (w) {
      MordakteGame.debugInitialZoom = zoom;
      return zuDritt(w, 'geschichte_03');
    });
    motiv('tagesfall', (w) async {
      Tagesfall.jetzt = () => DateTime(2027, 1, 10);
      await w.seite(Routes.tagesfall);
    });
    // Eine Nacht mittendrin: Um neun stehen alle, um zehn hält man die nächste Puppe in der Hand.
    motiv('puppenhaus', (w) async {
      late Nacht n;
      await w.seite('${Routes.puppenhaus}?los=1', vorher: (meta) async {
        final welt = await Puppenwelt.laden(), haus = welt.haeuser[3];
        n = welt.nacht(haus.naechte[4])!;
        for (final h in welt.haeuser.take(4)) {
          for (var i = 0; i < (h == haus ? 4 : h.naechte.length); i++) {
            meta.merkeNacht(h.kennung(i), 1 + (i * 7 + h.nr) % 3);
          }
        }
        rootBundle.clear();
      });
      await w.bis(find.byKey(const ValueKey('uhr-0')));
      Future<void> tippe(Finder f) async {
        await w.t.tap(f, warnIfMissed: false);
        await w.warte(1);
      }

      // Eine Stunde, in der noch nichts geschehen ist.
      final zeit = [for (var t = 0; t < Haus.zeiten; t++) if (!n.wann.contains(t)) t].first;
      await tippe(find.byKey(ValueKey('uhr-$zeit')));
      for (var p = 0; p < n.puppen - 1; p++) {
        await tippe(find.byKey(ValueKey('puppe-$p')));
        await tippe(find.byKey(ValueKey('zimmer-${n.wege[p][zeit]}')));
      }
      await tippe(find.byKey(ValueKey('puppe-${n.puppen - 1}')));
      await w.laufe(const Duration(milliseconds: 600));
    });
    // Abends am Brunnen, mitten in der freien Altstadt.
    motiv('altstadt', (w) async {
      final p = await Altstadtprobe.oeffne(w.t, stand: bekannterStand(stadtInhalt(), faelle: 3, zeit: 2), rahmen: w.rahmen, sprache: sprache);
      for (final h in const [ErsteSchritte.laufen, ErsteSchritte.tun]) {
        p.meta.hinweisGelesen(h);
      }
      await p.warteAuf(find.byKey(const ValueKey('los')));
      await p.hinaus();
      final k = p.seite.karte!;
      final (x, y) = k.platz('brunnen')!;
      for (var i = 0; i < 150; i++) {
        k.szenenSchritt(0.1);
      }
      k.setzeDetektiv(x, y, facing: 1.2);
      await w.laufe(const Duration(milliseconds: 800));
    });
    // Dein Büro am Abend: selbst eingerichtet, und es ist Besuch da.
    motiv('buero', (w) async {
      final kapitel = (await w.t.runAsync(Geschichte.laden))!.kapitel;
      for (final k in kapitel) {
        w.meta.schliesseErmittlung(k.id, sterne: 3, minuten: 60);
      }
      Future<BueroSeiteState> oeffne() async {
        await w.t.pumpWidget(const SizedBox());
        rootBundle.clear();
        MordakteGame.debugInitialZoom = zoom * 1.3;
        await w.zeige(BueroSeite(jetzt: DateTime(2027, 1, 14, 19)), dauer: 30);
        return w.t.state(find.byType(BueroSeite));
      }

      final b = (await oeffne()).leben!.buero;
      for (final id in const ['teppich_1', 'sofa_buero', 'dein_stuhl', 'dein_schreibtisch', 'sessel_buero', 'gummibaum']) {
        final s = b.steht.where((s) => s.moebel.id == id).firstOrNull;
        if (s != null) b.raeumeWeg(s);
      }
      for (final (id, x, y, farbe) in _buero) {
        if (!b.stelle(b.katalog[id]!, x, y, farbe: farbe)) debugPrint('$id passt nicht auf $x/$y: ${b.einwand(b.katalog[id]!, x, y)}');
      }
      final seite = await oeffne();
      seite.karte!.setzeDich(seite.leben!.buero.steht.firstWhere((s) => s.moebel.id == 'sofa'));
      await w.laufe(const Duration(milliseconds: 1500));
    });
    // Fünf Leute haben zusammen eine Schnecke gezeichnet, und jemand davon weiß nicht, dass es eine ist.
    motiv('alibi', (w) async {
      final vorrat = (await w.t.runAsync(() => Alibivorrat.laden(sprache)))!;
      w.meta.alibi.merkeTisch([for (final MapEntry(:key, :value) in vorrat.leute.entries.take(5)) (key, value.name)], 3, {Rundenart.skizze});
      w.meta.alibi.merkeGehabt([for (final (i, m) in vorrat.motive.indexed) for (var j = 0; j < m.motive.length; j++) if (i + j > 0) 'm$i.$j']);
      await w.zeige(AlibiSeite(zurueck: '/', saat: 7, vorrat: vorrat));
      final AlibiSeiteState seite = w.t.state(find.byType(AlibiSeite))..los();
      final s = seite.spiel!..beginne();
      while (s.phase == Alibiphase.karten) {
        s.gemerkt();
      }
      while (s.phase == Alibiphase.zeichnen) {
        s.zeichne(schneckenstrich(s.zug));
      }
      (seite.context as Element).markNeedsBuild();
      await w.warte(12);
    });
    // Der Vorhang ist noch zu, Philomena sagt die zweite Nummer an.
    motiv('kasse', (w) async {
      await w.t.runAsync(detektei.Programm.laden);
      w.meta.merkeKasse('5.stunde.lachen.0');
      await w.zeige(const KasseSeite(zurueck: Routes.start, saat: 3));
      await w.laufe(const Duration(milliseconds: 900));
    });
    // Ein Samstag im Januar, die erste Aufgabe ist erledigt: Das Blatt ist reif.
    motiv('kalender', (w) async {
      Nachtkalender.uhr = () => DateTime(2027, 1, 9);
      addTearDown(() => Nachtkalender.uhr = DateTime.now);
      final (vorrat, _) = (await w.t.runAsync(() async => (await Kalenderblaetter.laden(), await altstadt.Stadt.laden())))!;
      for (var i = 0; i < 6; i++) {
        w.meta.kalender.merkeAbgerissen('2027-01-0${i + 1}');
        w.meta.kalender.merkeAntwort(i, vorrat.funde[i].richtig, stimmt: true);
      }
      w.meta.kalender.merkeGesehen('2027-01-09');
      erledige(w.meta, Tagewerk.zettel(lookupL(Locale(sprache)), w.meta).first.id);
      await w.zeige(const KalenderSeite(zurueck: Routes.start));
      await w.laufe(const Duration(seconds: 1));
    });
    // Ein paar Wochen nach dem ersten Abend: Das Zimmer füllt sich.
    motiv('stammrunde', (w) async {
      rundenuhr = () => DateTime(2027, 1, 9, 21);
      addTearDown(() => rundenuhr = DateTime.now);
      final (stamm, vorrat, alibi) = (await w.t.runAsync(() async => (await Stammrundenvorrat.laden(sprache), await Maulwurfvorrat.laden(sprache), await Alibivorrat.laden(sprache))))!;
      final tafel = Grossetafel(alibi, vorrat);
      w.meta.stammrunde.nenne(stamm.namen.first);
      fuelleBuch(w.meta, tafel, 34, leute: 5);
      w.meta.stammrunde.merkeGefeiert(w.meta.stammrunde.runden.length);
      await w.zeige(StammrundeSeite(zurueck: Routes.start, tafel: tafel, vorrat: stamm, saat: 5));
      await w.laufe(const Duration(milliseconds: 900));
    });
    motiv('bunterabend', (w) async {
      final vorrat = vorratVonPlatte(sprache);
      final b = (await w.t.runAsync(
        () => Bankrunde.starten(
          ben: detektivAussehen(w.meta),
          gaeste: const [
            ('Mira', LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'w', hat: 'bun')),
            ('Ole', LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'm')),
            ('Yusuf', LookDef(coat: '#8A5A2B', skin: '#B98055', hair: '#1D1410', gender: 'm')),
          ],
        ),
      ))!;
      addTearDown(b.schliessen);
      b.ben.beginne(RundenKapitel.spiel(RundenKapitel.bunterabend));
      await w.warte();
      final gaeste = [for (final g in b.gaeste) Buntgegner(g.runde, vorrat.regeln)];
      await w.zeige(BunterabendSeite(vorrat: vorrat));
      for (final g in gaeste) {
        g.setzDich();
      }
      final seite = w.t.state<BunterabendTischState>(find.byType(BunterabendTisch)), zufall = math.Random(5);
      for (var i = 0; i < 200 && seite.tisch.sitze.length < 4; i++) {
        await w.warte(1);
      }
      seite.ziehFrei(['los', 21, 1, 1, <String>[], <int>[], <int>[], vorrat.regeln.fassung, sprache, -1]);
      for (var i = 0; i < 200 && seite.tisch.nr < 1; i++) {
        await w.warte(1);
        for (final g in gaeste) {
          g.spiele(zufall);
        }
        if (zugFuer(seite.tisch, seite.meineId, zufall) case final was? when seite.tisch.nr < 1) seite.ziehFrei(was);
      }
      // Bis nichts mehr unterwegs ist.
      await w.warte(16);
    });
    // Mitten am Schrank: Der Papagei sagt etwas, das sich leicht verhören lässt. Das Handbuch hat Mira.
    motiv('unruh', (w) async {
      final vorrat = (await w.t.runAsync(() => Unruhvorrat.laden(sprache)))!, uhr = Schrankuhr();
      final h = Haustisch()..wende((von: 'ich', was: ['sitz', ['ich', 'Ben'], ['b', 'Mira']]));
      h.wende((von: 'ich', was: ['plan', h.schritt, 'h24', 11, sprache, Haustisch.fassung, 'ich']));
      for (final id in const ['ich', 'b']) {
        h.wende((von: id, was: ['bereit', h.schritt]));
      }
      final papagei = h.schrank!.faecher.indexWhere((f) => f.werk == Werk.papagei);
      while (h.schrank!.naechster(200)!.$1 < papagei) {
        final (fach, seite, was) = h.schrank!.naechster(200)!;
        final von = seite == Seite.schrank ? 'ich' : 'b';
        h.wende((von: von, was: ['tu', h.schritt, h.taten(von), fach, seite.index, 200, was]));
      }
      uhr.rest.value = 222;
      await w.zeige(AkteThema(akte: 'unruh', child: Hausspiel(tisch: h, vorrat: vorrat, uhr: uhr, ich: 'ich', namen: const {'ich': 'Ben', 'b': 'Mira'}, onZu: () {}, onTu: (_, _, _) {})));
      await w.warte(16);
    });
    // Jemand preist ein Gesicht an wie ein Haus, die anderen bauen es nach.
    motiv('augenzeuge', (w) async {
      final vorrat = (await w.t.runAsync(() => Zeugenvorrat.laden(sprache)))!, haus = vorrat.vorgaben.indexWhere((v) => v.contains(RegExp('Haus|house')));
      w.meta.augenzeuge.merkeGehabt([for (var i = 0; i < vorrat.vorgaben.length; i++) if (i != haus) i]);
      await w.zeige(AugenzeugeSeite(zurueck: '/', saat: 7, vorrat: vorrat));
      Future<void> auf(String knopf) async {
        final ziel = find.byKey(ValueKey(knopf));
        await w.t.ensureVisible(ziel);
        await w.t.pump();
        await w.t.tap(ziel, warnIfMissed: false);
        await w.laufe(const Duration(milliseconds: 300));
      }

      for (final k in const ['zeuge-zeile-tisch', 'zeuge-tisch-los', 'zeuge-allein']) {
        await auf(k);
      }
      await w.laufe(const Duration(seconds: 12));
      await auf('zeuge-weitergegeben');
      final gesucht = Gesicht.lies('w251100630')!;
      for (final g in const [Griff.haare, Griff.haarfarbe, Griff.brille, Griff.kleidung, Griff.farbe, Griff.hut]) {
        await auf('griff-${g.name}');
        await auf('teil-${gesucht[g]}');
      }
      expect(find.byType(Tischrunde), findsOneWidget);
      await w.laufe(const Duration(milliseconds: 600));
    });
    // Die drei Kissen, nach zwei Fragen: Mehr als ein Schrank ist noch nicht verraten.
    motiv('hotel', (w) async {
      final vorrat = (await w.t.runAsync(() => Hotelvorrat.laden(sprache)))!;
      await w.zeige(HotelSeite(zurueck: '/', vorrat: vorrat));
      w.t.state<HotelSeiteState>(find.byType(HotelSeite)).nimm(1);
      await w.laufe(const Duration(milliseconds: 600));
      for (final i in const [0, 1]) {
        w.t.state<NachtpultState>(find.byType(Nachtpult)).frage(i);
        await w.laufe(const Duration(seconds: 1));
      }
    });
    // Mitten am Abend: Die Hälfte hat schon geredet, und zwei passen nicht zusammen.
    motiv('passagiere', (w) async {
      final vorrat = (await w.t.runAsync(() => Passagiervorrat.laden(sprache)))!;
      await w.zeige(PassagiereSeite(zurueck: '/', vorrat: vorrat));
      w.t.state<PassagiereSeiteState>(find.byType(PassagiereSeite)).spieleEinzeln(Tischgroesse.mittel, 8);
      await w.laufe(const Duration(milliseconds: 400));
      await w.t.tap(find.byKey(const ValueKey('pass-vorspann-zu')));
      await w.laufe(const Duration(milliseconds: 400));
      final a = w.t.state<PassagiereSeiteState>(find.byType(PassagiereSeite)).abend!;
      for (final p in const [0, 2, 3, 5]) {
        a.tippe(p);
      }
      a
        ..schreibe(6, Zeichen.karte)
        ..schreibe(4, Zeichen.fraglich)
        ..waehle(2);
      await w.laufe(const Duration(seconds: 1));
    });
    // Paris am späten Nachmittag, zwei Zeugen sind schon gefragt.
    motiv('elstern', (w) async {
      final vorrat = (await w.t.runAsync(() => Elsternvorrat.laden(sprache)))!;
      await w.zeige(ElsternSeite(zurueck: '/', vorrat: vorrat));
      final seite = w.t.state<ElsternSeiteState>(find.byType(ElsternSeite))..stelleAuf(Auftrag.kapitel(0, 0));
      final j = seite.jagd!
        ..zeit = Fall.anfang + 9 * 60 + 20
        ..sachen.addAll([Sache.brot, Sache.pfeife]);
      j
        ..betritt(0, j.netz.orte[j.stadt]![0])
        ..frage(0, wohin: true)
        ..frage(0, wohin: false);
      seite.zurStadt();
      await w.laufe(const Duration(seconds: 2));
    });
    // Der dritte Tag der Jagd: Zwei Städte haben schon geantwortet, das Netz steht noch offen.
    motiv('vogelfrei', (w) async {
      final (vorrat, leute) = (await w.t.runAsync(() async => (await Fluchtvorrat.laden(sprache), await Alibivorrat.laden(sprache))))!;
      await w.zeige(VogelfreiSeite(zurueck: '/', vorrat: vorrat, leute: leute, saat: 7));
      w.t.state<VogelfreiSeiteState>(find.byType(VogelfreiSeite)).zeige(Partie.frei(saat: 23, elster: false, figuren: 3, schlau: 1));
      await w.laufe(const Duration(milliseconds: 600));
      final spiel = Vogelspiel(w.t);
      while (spiel.amBrett && (spiel.tisch.t.nacht < 3 || spiel.tisch.t.gefahren.length < 2)) {
        if (!await spiel.schritt()) await spiel.warte(4);
      }
      await w.laufe(const Duration(seconds: 2));
    });
    // Zu zweit mit der Truhe durchs Zimmer, die Vase obendrauf, und vor den Füßen wird es eng.
    motiv('rueckwaerts', (w) async {
      final vorrat = (await w.t.runAsync(() => Nachtvorrat.laden(sprache)))!;
      await w.zeige(RueckwaertsSeite(zurueck: '/', vorrat: vorrat, saat: 8));
      w.t.state<RueckwaertsSeiteState>(find.byType(RueckwaertsSeite)).spiele(Nachtvorrat.uebung(einbruch.Art.tragen, 1, 3));
      await w.laufe(const Duration(milliseconds: 600));
      await w.t.tap(find.byKey(const ValueKey('nacht-bereit-karte')));
      await w.laufe(const Duration(milliseconds: 600));
      final schicht = w.t.state<NachtspielState>(find.byType(Nachtspiel)).schicht!, denker = Mitdenker(schicht);
      for (var i = 0; i < 60 * 9.6; i++) {
        denker.vergeht(1 / 60);
        schicht.vergeht(1 / 60);
      }
      await w.laufe(const Duration(milliseconds: 400));
    });
    // Die Katze schleicht sich an die Torte, und die Kerze brennt.
    motiv('butler', (w) async {
      final vorrat = (await w.t.runAsync(() => Butlervorrat.laden(sprache)))!;
      final werk = butler.Spielwerk(Dienstlauf(Dienst(Dienstplan.uebung('katze', 5)), vorrat, lookupL(Locale(sprache)), kennt: (_) => true));
      await w.zeige(AkteThema(akte: 'butler', child: Butlerbuehne(werk: werk, onEnde: () {}, onRaus: () {})));
      while (werk.akt != butler.Akt.spiel || werk.t < 1.5) {
        await w.laufe(const Duration(milliseconds: 60));
      }
    });
    // Drei von fünf Fingern sind gefärbt, und die Klinge sitzt.
    motiv('handschuh', (w) async {
      final v = (await w.t.runAsync(() async => (await Handschuhvorrat.laden(sprache), await Butlervorrat.laden(sprache), await Werkstatt.laden(sprache))))!;
      await w.zeige(HandschuhSeite(zurueck: '/', vorrat: v.$1, butler: v.$2, werkstatt: v.$3, saat: 4));
      final z = math.Random(8), seite = w.t.state<HandschuhSeiteState>(find.byType(HandschuhSeite));
      const kim = Fechter('Kim', ich.Loadout()), mira = Fechter('Mira', ich.Loadout(coat: 2, hat: 'beret', gesicht: ich.Gesicht(weich: true, haar: 4, frisur: 'zopf', brille: true)));
      var d = const Duell(nummer: 77000, a: kim, b: mira);
      for (final (waffe, sieger) in const [(Waffe.lampe, 1), (Waffe.monokel, 0), (Waffe.torte, 0)]) {
        final saat = 100 + d.runden.length;
        d = d.waehle(waffe, saat);
        for (var i = 0; i < 2; i++) {
          d = d.schlage(d.dran!, waffe.ausgedacht(saat, d.dran == sieger ? 88 : 40, z));
          if (d.offen == null) break;
        }
      }
      seite.geh(HandschuhWo.nach, duell: Hausduell(duell: d, ich: 0), runde: 2);
      await w.laufe(const Duration(milliseconds: 2600));
    });
    // Der frische Steckbrief der Klinkenputzer.
    motiv('gesucht', (w) async {
      final (vorrat, leute) = (await w.t.runAsync(() async => (await Gesuchtvorrat.laden(sprache), await Alibivorrat.laden(sprache))))!;
      await w.zeige(GesuchtSeite(zurueck: '/', vorrat: vorrat, leute: leute, heute: 6, saat: 1));
      Future<void> tippe(String key, [int danach = 300]) async {
        final f = find.byKey(ValueKey(key));
        await w.t.ensureVisible(f);
        await w.laufe(const Duration(milliseconds: 100));
        await w.t.tap(f);
        await w.laufe(Duration(milliseconds: danach));
      }

      await tippe('gesucht-runden-1');
      await tippe('gesucht-los');
      for (final treffer in const [14, 9]) {
        await tippe('gesucht-bereit-los', 3900);
        for (var i = 0; i < treffer; i++) {
          await tippe('gesucht-richtig', 600);
        }
        await tippe('gesucht-pause');
        await tippe('gesucht-abbruch');
        await tippe('gesucht-eintragen', 800);
      }
    });
    // Zwei saubere Karten und eine, bei der es rumpelt: Jemand am Tisch gräbt.
    motiv('maulwurf', (w) async {
      final (vorrat, alibi) = (await w.t.runAsync(() async => (await Maulwurfvorrat.laden(sprache), await Alibivorrat.laden(sprache))))!;
      final wer = Grossetafel(alibi, vorrat).leute.entries.skip(2).take(7).toList(), runde = Reihumrunde([for (final (i, g) in wer.indexed) (id: 'platz$i', name: g.value.name, look: g.value.look)], spiel: RundenKapitel.spiel(RundenKapitel.maulwurf));
      await w.zeige(AkteThema(akte: 'maulwurf', child: MaulwurfTisch(runde: runde, vorrat: vorrat)));
      final seite = w.t.state<MaulwurfTischState>(find.byType(MaulwurfTisch)), t = seite.tisch;
      Future<void> tut(String was, [List<Object?> mit = const []]) async {
        if (t.laeuft && t.fehlen.isNotEmpty) runde.gibWeiter(t.leute[t.fehlen.first].id);
        seite.ziehFrei([was, t.schritt, ...mit]);
        await w.laufe(const Duration(milliseconds: 60));
      }

      int ort(String id) => vorrat.orte.indexWhere((o) => o.id == id);
      seite.ziehFrei(['los', 6, 0, 1, [ort('rummel'), ort('uhrturm'), ort('schokolade'), ort('oper'), ort('hausboot')], vorrat.fassung]);
      await w.laufe(const Duration(milliseconds: 60));
      while (t.phase == Maulwurfphase.rollen) {
        await tut('fertig');
      }
      final graebt = t.graeber.toList(), sauber = [for (var i = 0; i < 7; i++) if (!t.graeber.contains(i)) i];
      for (final (nacht, team) in [sauber.take(2).toList(), [graebt.first, ...sauber.take(2)]].indexed) {
        await tut('team', team..sort());
        await tut('haende');
        while (t.phase == Maulwurfphase.einsatz) {
          await tut('tat', [t.rollen[t.fehlen.first].graebt ? 1 : 0]);
        }
        if (nacht == 1) break;
        while (t.phase == Maulwurfphase.ergebnis) {
          await tut('fertig');
        }
        await tut('leser', [Iterable<int>.generate(7).firstWhere(t.darfLesen)]);
        await tut('fertig');
      }
      await w.laufe(const Duration(seconds: 8));
    });
    // Was aus der Gräfin in der Badewanne geworden ist, steht morgen in der Zeitung.
    motiv('geruecht', (w) async {
      final (vorrat, leute) = (await w.t.runAsync(() async => (await Geruechtvorrat.laden(sprache), await Alibivorrat.laden(sprache))))!;
      int teil(int walze, String de, String en) => Iterable<int>.generate(vorrat.fassung[walze]).firstWhere((i) => vorrat.teil(walze, i) == (sprache == 'de' ? de : en));
      final arie = teil(1, 'singt eine Arie', 'is singing an aria'), anfang = Satz(teil(0, 'die Gräfin', 'the countess'), arie, teil(2, 'in der Badewanne', 'in the bathtub')), ende = Satz(teil(0, 'der Pinguin', 'the penguin'), arie, teil(2, 'auf dem Mond', 'on the moon'));
      final saat = Iterable<int>.generate(1 << 30).firstWhere((s) => Geruechtvorrat.geber(vorrat.fassung, math.Random(s))() == anfang);
      final wer = leute.leute.entries.skip(3).take(3).toList(), runde = Reihumrunde([for (final (i, g) in wer.indexed) (id: 'platz$i', name: g.value.name, look: g.value.look)], spiel: RundenKapitel.spiel(RundenKapitel.geruecht));
      await w.zeige(AkteThema(akte: 'geruecht', child: GeruechtrundeTisch(runde: runde, vorrat: vorrat)));
      final seite = w.t.state<GeruechtrundeTischState>(find.byType(GeruechtrundeTisch)), t = seite.tisch;
      Future<void> tut(List<Object?> was) async {
        if (t.laeuft && t.fehlen.isNotEmpty) runde.gibWeiter(t.leute[t.fehlen.first].id);
        seite.ziehFrei(was);
        await w.laufe(const Duration(milliseconds: 500));
      }

      await tut(['los', saat, 1, 60, 1, vorrat.fassung]);
      for (final (bild, satz) in [(Geruechtekueche.wanne, Satz(anfang.wer, arie, ende.wo)), (Geruechtekueche.mond, ende)]) {
        await tut(['bild', t.schritt, 0, bild.alsJson()]);
        await tut(['satz', t.schritt, 0, ...satz.teile]);
      }
      while (t.phase == Geruechtphase.lesen) {
        await tut(['weiter', t.schritt]);
      }
      await w.laufe(const Duration(seconds: 2));
    });
    // Mitten in der Sendung: Im Manuskript steht gleich ein Geräusch, die Dinge dafür liegen auf dem Tisch.
    motiv('auf_sendung', (w) async {
      final p = (await w.t.runAsync(Programm.laden))!, f = p.folgen.first;
      final r = Regie(f, p.ensemble, Sprecher.stumm(), uhr: () => w.t.binding.clock.now().millisecondsSinceEpoch, zufall: math.Random(3)), hand = Spieler(r);
      await w.zeige(AkteThema(akte: 'auf_sendung', child: SendungSeite(programm: p, folge: f, regie: r, onWeiter: () {}, onZu: () {})));
      unawaited(r.beginne());
      for (var i = 0; i < 20000 && !(r.einsatz != null && r.zahl > 0 && r.wertungen.length > 2); i++) {
        await w.t.pump(const Duration(milliseconds: 60));
        if (r.bereit && r.akt == Akt.vor) r.aufSendung();
        hand.schritt();
      }
    });
    // Die Oper auf der Leinwand, die Noten auf der Walze.
    motiv('stummfilm', (w) async {
      String lies(String name) => File('content/stummfilm/$name.txt').readAsStringSync();
      final v = Vorstellung(szenen: Abend.lies(1, lies('01')).film, blaetter: leseBlaetter(lies('noten')), stufe: Stufe.alle[1], selbst: true, stumm: true)..nr = 0;
      await w.zeige(AkteThema(akte: 'stummfilm', child: FilmSeite(v: v, worte: Kinoworte.lies(lies('saal')), titel: Abend.lies(1, lies('01')).folge.text, onZu: () {}, ende: (_, _) => const SizedBox())));
      v.waehle(0);
      for (var i = 0; i < 14 * 30; i++) {
        await w.t.pump(const Duration(milliseconds: 33));
      }
    });
    // Das Rätselkabinett nach vielen Abenden: Manche Knäufe glänzen schon.
    motiv('kabinett', (w) async {
      Nachtkalender.uhr = () => DateTime(2027, 1, 14, 8);
      addTearDown(() => Nachtkalender.uhr = DateTime.now);
      await w.seite(Routes.kabinett, vorher: (meta) async {
        final alle = (jsonDecode(File('content/ermittlung/raetsel.json').readAsStringSync()) as Map).cast<String, List<dynamic>>();
        final stand = meta.kabinett;
        var i = 0;
        for (final MapEntry(key: kapitel, value: liste) in alle.entries) {
          meta.schliesseErmittlung(kapitel, sterne: 3, minuten: 60);
          for (final r in liste) {
            if (i++ % 5 < 3) stand.merkeStempel('$kapitel.${(r as List).first}', 1 + i % 3);
          }
        }
      });
      await w.laufe(const Duration(milliseconds: 1500));
    });
    // Die erste Nacht im Peilwagen: Ein Strich ist gezogen, an der nächsten Ecke fehlt noch der zweite.
    motiv('peilwagen', (w) async {
      final buch = (await w.t.runAsync(Peilbuch.laden))!, n = buch.naechte.first;
      await w.zeige(AkteThema(akte: 'peilwagen', child: NachtSeite(buch: buch, nacht: n, stimme: Kapitelstimme.stumm('peilwagen'), kennung: 'bild', onWeiter: () {}, onZu: () {})));
      Future<void> druecke(String k) async {
        await w.t.tap(find.byKey(ValueKey(k)), warnIfMissed: false);
        await w.laufe(const Duration(milliseconds: 300));
      }

      await druecke('peil-skip');
      Fahrt f() => w.t.widget<Karte>(find.byType(Karte)).fahrt;
      final (a, b) = Loesung.alle(buch.stadt, n, n.gesucht.first).first.ecken;
      f()
        ..fahre(a)
        ..stelle(f().richtungVon(n.gesucht.first));
      await w.laufe(const Duration(milliseconds: 1500));
      await druecke('peil-strich');
      await w.laufe(const Duration(seconds: 3));
      f()
        ..fahre(b)
        ..stelle(f().richtungVon(n.gesucht.first) + 14);
      await w.laufe(const Duration(seconds: 6));
    });
    // Die Zeitung von morgens, noch ungelesen.
    Future<void> zeitung(Werkbank w) async {
      Nachtkalender.uhr = () => DateTime(2027, 1, 14, 8);
      addTearDown(() => Nachtkalender.uhr = DateTime.now);
      await w.seite(Routes.zeitung);
      await w.laufe(const Duration(milliseconds: 1500));
    }

    motiv('zeitung', zeitung);
    // Die ganze Titelseite für die Webseite.
    if (geraet == 'handy') motiv('blatt', zeitung, bogen: const Size(1440, 1640));
    motiv('rollen', (w) => w.abend(const PartyDev(fall: 'schlosskeller', rollen: 6, bis: PartyPhase.rollen, salz: 'store')));
    motiv('anklage', (w) => w.abend(const PartyDev(fall: 'nachtexpress', rollen: 6, bis: PartyPhase.anklage, salz: 'store')));
  }
}
