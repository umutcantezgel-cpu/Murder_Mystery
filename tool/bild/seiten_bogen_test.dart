// Bildwerkstatt: Beitreten, Lobby, die Seite eines Gastes durch den Abend, Profil und Sammlung auf Handy, Tablet und PC.
// Keine Behauptungen; nur zum Ansehen. Aufruf:
//   flutter test tool/bild/seiten_bogen_test.dart  →  build/bild/seiten/<gerät>_<seite>.png
//   NUR=lobby,profil GERAET=handy flutter test …     nur diese Seiten, nur dieses Gerät
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/abend_halter.dart';
import 'package:mordakte/abend/belohnung_seite.dart';
import 'package:mordakte/abend/nachspiel_blatt.dart';
import 'package:mordakte/abend/online/beitreten_seite.dart';
import 'package:mordakte/abend/online/gast_seite.dart';
import 'package:mordakte/abend/online/gastgeber_lobby.dart';
import 'package:mordakte/abend/online/gastgeber_sitzung.dart';
import 'package:mordakte/abend/online/gastgeber_wartet.dart';
import 'package:mordakte/abend/online/online_halter.dart';
import 'package:mordakte/abend/online/qr_bild.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/druckmappe_seite.dart';
import 'package:mordakte/detektei/sammlung_seite.dart';
import 'package:mordakte/karten/deck_seite.dart';
import 'package:mordakte/karten/katalog_laden.dart';
import 'package:mordakte/karten/widgets/karten_ansicht.dart';
import 'package:mordakte/karten/widgets/karten_schau.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/tagesfall/tagesfall.dart';
import 'package:mordakte/tagesfall/tagesfall_seite.dart';
import 'package:mordakte/tagesfall/tagesfall_zettel.dart';
import 'package:mordakte/abend/online/online_teile.dart' show CodeKacheln;
import 'package:mordakte/abend/pause.dart' show PauseBild;
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/geraet/umzug_bild.dart';
import 'package:mordakte/geraet/umzug_seite.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/klang/klangpult.dart';
import 'package:mordakte/party/bildschirme/ermittlungsbogen.dart' show zeigeErmittlungsbogen;
import 'package:mordakte/party/bildschirme/notizbuch.dart';
import 'package:mordakte/party/kammer_laden.dart' show kammerInhaltLaden;
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;
import 'package:mordakte/recht/recht_seite.dart';
import 'package:mordakte/ui/screens/profile_screen.dart';
import 'package:mordakte_netz/io.dart' show PhoenixAttrappe;
import 'package:mordakte_netz/mordakte_netz.dart' show RelayParameter;
import 'package:mordakte_core/runden.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/abend/online_hilfe.dart';
import '../../test/party_widgets/hilfe.dart' show akteDaten, neueSitzung, spieleBis;
import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'tablet': Size(820, 1180), 'pc': Size(1600, 900), 'pc_klein': Size(1280, 720)};

void main() {
  final nur = Platform.environment['NUR']?.split(',');
  final geraet = Platform.environment['GERAET']?.split(',');
  bool will(String name) => nur == null || nur.any(name.startsWith);

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (geraet != null && !geraet.contains(name)) continue;
    testWidgets(name, (t) async {
      final rahmen = GlobalKey();
      late final MetaStore meta;
      await t.runAsync(() async {
        await AktenKatalog.laden();
        final katalog = await ladeKartenKatalog();
        // Eine angefangene Sammlung: von jeder Figur keine, eine, zwei oder alle Karten.
        final besitz = <String, Object?>{};
        final zahl = <String, int>{};
        for (final (i, k) in katalog.alle.indexed) {
          final nr = zahl.update('${k.akte}/${k.figur}', (n) => n + 1, ifAbsent: () => 0);
          if (nr < (zahl.length * 7 + 2) % 4) besitz[k.id] = {'n': i % 9 == 0 ? 2 : 1, 'neu': i % 11 == 0};
        }
        final deck = <String>[];
        final arten = <Object>{};
        for (final k in katalog.alle) {
          if (deck.length < 2 && besitz.containsKey(k.id) && k.art.spielbar && k.ladungen == 1 && arten.add(k.art)) deck.add(k.id);
        }
        SharedPreferences.setMockInitialValues({'mordakte.karten': jsonEncode({'v': 1, 'besitz': besitz, 'deck': deck})});
        meta = await MetaStore.load();
        await kartenBereit(meta);
      });
      meta
        ..name = 'Ben'
        ..debugSetXp(2300);
      final online = OnlineHalter(), abend = AbendHalter();

      Future<void> bild(String seite, WidgetBuilder bauer, {double rollen = 0, Future<void> Function()? vorher}) async {
        if (!will(seite)) return;
        await zeigeImThema(
          t,
          bauer,
          groesse: groesse,
          huelle: (kind) => RepaintBoundary(
            key: rahmen,
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<MetaStore>.value(value: meta),
                ChangeNotifierProvider<OnlineHalter>.value(value: online),
                ChangeNotifierProvider<AbendHalter>.value(value: abend),
              ],
              child: kind,
            ),
          ),
        );
        for (var i = 0; i < 6; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 250));
        }
        await vorher?.call();
        if (rollen > 0) {
          await t.drag(find.byType(RollFlaeche).last, Offset(0, -rollen), warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 400));
        }
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/seiten/${name}_$seite.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
        final fehler = t.takeException();
        if (fehler != null) debugPrint('$name $seite: $fehler');
      }

      Future<void> gast(String seite, AbendRaum raum, {double rollen = 0, String id = 'g1', Future<void> Function(LiveGast)? tun}) async {
        if (!will(seite)) return;
        final g = LiveGast(raum, spielerId: id);
        online.uebernehmeGast(g);
        await bild(seite, (_) => const GastSeite(), rollen: rollen, vorher: tun == null ? null : () => tun(g));
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
      }

      await bild('beitreten', (_) => const BeitretenSeite(raum: 'abcdef'));
      // Der Gastgeber: Lobby, Warten auf die Rollen, Gruppenwahl.
      final offen = lobbyRaum(langerName: false)
        ..nachricht('gastgeber', {'typ': 'besetzung', 'rollen': 7})
        ..nachricht('gastgeber', {'typ': 'zuteilen', 'spieler': 'g2', 'rolle': 'fatma'})
        ..nachricht('g2', {'typ': 'bereit', 'wert': true});
      online.uebernehmeDienst(TestLobbyDienst(offen));
      await bild('g-lobby', (_) => const GastgeberLobbySeite());
      await bild('g-lobby-unten', (_) => const GastgeberLobbySeite(), rollen: 620);
      await bild('g-lobby-qr', (_) => const GastgeberLobbySeite(), vorher: () async {
        await t.ensureVisible(find.byType(QrBild));
        await t.tap(find.byType(QrBild));
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
      });
      if (find.byKey(const ValueKey('qr-gross')).evaluate().isNotEmpty) {
        await t.tap(find.byKey(const ValueKey('qr-gross')));
        await t.pump(const Duration(seconds: 1));
      }
      final wartet = sitzRaum()..nachricht('g1', {'typ': 'rollenGelesen'});
      final rollen = GastgeberSitzung(TestAbendDienst(wartet));
      await bild('g-rollen', (_) => AkteThema(akte: 'schlosskeller', child: Scaffold(body: GastgeberRollenWarten(sitzung: rollen))));
      final waehlt = sitzRaum();
      spieleBisSitz(waehlt, 'gruppenwahl', detektiv: 'gastgeber', leiter: 'gastgeber');
      waehlt.nachricht('g1', {'typ': 'stimme', 'kooperativ': true});
      final wahl = GastgeberSitzung(TestAbendDienst(waehlt));
      await bild('g-wahl', (_) => AkteThema(akte: 'schlosskeller', child: Scaffold(body: GastgeberGruppenwahl(sitzung: wahl))));
      await gast('lobby', lobbyRaum(langerName: false));
      await gast('lobby-unten', lobbyRaum(langerName: false), rollen: 700);
      final raum = sitzRaum(einfluss: akteDaten('schlosskeller').einfluss);
      await gast('rolle', raum);
      for (final phase in ['intro', 'gespraeche', 'entscheidungen', 'resuemee', 'anklage', 'finale', 'aufloesung', 'ende']) {
        spieleBisSitz(raum, phase, detektiv: 'gastgeber', leiter: 'gastgeber', ersteEntscheidung: phase == 'entscheidungen');
        await gast(phase, raum);
      }
      await gast('ende-unten', raum, rollen: 800);
      // Der Gast auf dem Detektiv-Sitz und der Gast, der vorliest.
      final d = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber', einfluss: akteDaten('schlosskeller').einfluss);
      for (final phase in ['rollen', 'gespraeche', 'entscheidungen', 'resuemee', 'anklage']) {
        if (phase != 'rollen') spieleBisSitz(d, phase, detektiv: 'g1', leiter: 'gastgeber', ersteEntscheidung: phase == 'entscheidungen');
        await gast('d-$phase', d);
      }
      await gast('d-anklage-wahl', d, tun: (g) async {
        final v = find.byKey(const ValueKey('verdaechtig-ahmet'));
        await t.ensureVisible(v);
        await t.tap(v);
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
      });
      // Zettel unter dem Tisch und Zwischenrufe.
      final z = sitzRaum(zettel: true);
      spieleBisSitz(z, 'gespraeche', detektiv: 'gastgeber', leiter: 'gastgeber');
      await gast('zettel-rufe', z, tun: (g) async {
        z.nachricht('g2', {'typ': 'zettel', 'an': 'g1', 'satz': 'traueNicht', 'figur': 'ahmet'});
        z.nachricht('g3', mitAbendzeit({'typ': 'ruf', 'art': 'verdacht'}, 1));
        g.geaendert();
        await t.pump();
        z.nachricht('gastgeber', mitAbendzeit({'typ': 'ruf', 'art': 'oh'}, 1));
        g.geaendert();
        await t.pump();
        await t.pump(const Duration(milliseconds: 700));
      });
      await gast('zettel-fenster', z, tun: (_) async {
        await t.tap(find.byKey(const ValueKey('zettel-ecke')));
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
      });
      await gast('zettel-schreiben', z, tun: (_) async {
        Future<void> tippe(String key) async {
          await t.ensureVisible(find.byKey(ValueKey(key)));
          await t.pump();
          await t.tap(find.byKey(ValueKey(key)));
          await t.pump();
          await t.pump(const Duration(milliseconds: 500));
        }

        for (final k in ['zettel-ecke', 'zettel-1', 'zettel-an-g3', 'satz-warDort', 'zettel-figur-fatma', 'ort-turmgang']) {
          await tippe(k);
        }
      });
      z.nachricht('g1', {'typ': 'zettel', 'an': 'g3', 'satz': 'treffen', 'ort': 'turmgang', 'unterschrieben': true});
      spieleBisSitz(z, 'aufloesung', detektiv: 'gastgeber', leiter: 'gastgeber');
      await gast('zettel-alle', z, tun: (_) async {
        await t.tap(find.byKey(const ValueKey('zettel-ecke')));
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
      });
      await bild('profil', (_) => const ProfileScreen());
      await bild('profil-unten', (_) => const ProfileScreen(), rollen: 600);
      for (final (seite, fach) in [('profil-gesicht', 1), ('profil-haare', 2), ('profil-klasse', 3)]) {
        meta.loadout = meta.loadout.mit(hat: 'none', coat: fach, gesicht: Gesicht(weich: fach == 2, haut: fach * 2, haar: fach * 2, frisur: 'locken', bart: 1, brille: fach == 1));
        await bild(seite, (_) => const ProfileScreen(), vorher: () async {
          await t.ensureVisible(find.byKey(ValueKey('fach-$fach')));
          await t.pump();
          await t.tap(find.byKey(ValueKey('fach-$fach')));
          await t.pump();
          await t.pump(const Duration(milliseconds: 500));
        });
      }
      for (final (seite, reiter) in [('profil-erfolge', 'Erfolge'), ('profil-musik', 'Musik'), ('profil-wahl', 'Einstellungen')]) {
        await bild(seite, (_) => const ProfileScreen(), vorher: () async {
          final r = find.descendant(of: find.byKey(const ValueKey('profil-reiter')), matching: find.text(reiter));
          await t.ensureVisible(r);
          await t.pump();
          await t.tap(r);
          await t.pump();
          await t.pump(const Duration(milliseconds: 500));
        });
      }
      Future<void> warteAuf(Finder f) async {
        for (var i = 0; i < 80 && f.evaluate().isEmpty; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await t.pump(const Duration(milliseconds: 50));
        }
        await t.pump(const Duration(milliseconds: 600));
      }

      // „Spielstand übertragen“ gegen ein Relais auf diesem Rechner.
      if (will('umzug')) {
        HttpOverrides.global = null;
        final attrappe = (await t.runAsync(PhoenixAttrappe.starten))!;
        final relay = RelayParameter(url: attrappe.url, schluessel: attrappe.schluessel);
        Future<void> tippe(String text) async {
          await t.ensureVisible(find.text(text));
          await t.runAsync(() => t.tap(find.text(text)));
          await t.pump();
        }

        await bild('umzug', (_) => UmzugSeite(relay: relay));
        await bild('umzug-code', (_) => UmzugSeite(relay: relay), vorher: () async {
          await tippe('Code zeigen');
          await warteAuf(find.byType(CodeKacheln));
        });
        await bild('umzug-tippen', (_) => UmzugSeite(key: UniqueKey(), relay: relay), vorher: () async {
          await tippe('Code eingeben');
          await t.enterText(find.byKey(const ValueKey('umzug-code')), 'k7r');
          await t.pump(const Duration(milliseconds: 400));
        });
        Widget geraete(double anteil) => Builder(builder: (context) => Scaffold(body: UmzugBild(alt: detektivAussehen(meta), neu: detektivAussehen(meta), anteil: anteil, unterwegs: true)));
        await bild('umzug-bild', (_) => geraete(0.55));
        await t.pumpWidget(const SizedBox());
        await t.runAsync(attrappe.schliessen);
        await t.pump(const Duration(seconds: 30));
      }
      await bild('recht', (_) => const RechtSeite());
      Widget ueber(Widget oben) => AkteThema(
        akte: 'schlosskeller',
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [const Kulissenbild(akte: 'schlosskeller', bild: 2), oben],
          ),
        ),
      );
      await bild('pause', (_) => ueber(const PauseBild(solo: true)));
      await bild('pause-unten', (_) => ueber(const PauseBild(solo: true)), rollen: 700);
      await bild('dialog', (_) => ueber(ColoredBox(
        color: const Color(0xC7000000),
        child: MKarteikartenDialog(
          titel: 'Abend abbrechen?',
          text: 'Der Abend endet hier, es gibt keine Belohnung. Er lässt sich danach nicht fortsetzen.',
          aktionen: [MKnopf(text: 'Weiterspielen', art: MKnopfArt.zweit, onPressed: () {}), MKnopf(text: 'Abend abbrechen', art: MKnopfArt.gefahr, onPressed: () {})],
        ),
      )));

      if (will('druckmappe')) {
        await bild('druckmappe', (_) => DruckmappeSeite(key: UniqueKey(), akteId: 'schlosskeller'));
        await bild('druckmappe-unten', (_) => DruckmappeSeite(key: UniqueKey(), akteId: 'schlosskeller'), rollen: 620);
        await bild('druckmappe-dateien', (_) => DruckmappeSeite(key: UniqueKey(), akteId: 'schlosskeller'), vorher: () async {
          await t.tap(find.text('Druckmappe vorbereiten'));
          for (var i = 0; i < 6; i++) {
            await t.pump(const Duration(milliseconds: 200));
          }
        });
        await bild('druckmappe-fall', (_) => DruckmappeSeite(key: UniqueKey(), akteId: 'blue_palm'), rollen: groesse.width < 1100 ? 620 : 0);
        await t.pumpWidget(const SizedBox());
      }
      if (will('nachspiel')) {
        AbendErgebnis abend(String pfad, bool richtig) =>
            AbendErgebnis(akte: 'schlosskeller', salz: pfad, spielerId: 'me', rolle: 'klasse:forensic', pfad: pfad, anklageRichtig: richtig, ende: richtig ? 'ende_meister' : 'ende_falsch');
        await t.runAsync(() async {
          final katalog = await kartenBereit(meta);
          for (final (pfad, richtig) in [('fatma', true), ('olli', true), ('ahmet', false)]) {
            meta.verbucheAbend(abendId: 'n$pfad', ergebnis: abend(pfad, richtig), katalog: katalog);
          }
        });
        Widget seite(Widget w) => Scaffold(body: MRahmen(child: w));
        await bild('nachspiel', (_) => seite(WahrheitenBlatt(key: UniqueKey(), akte: 'schlosskeller')));
        await bild('nachspiel-offen', (_) => seite(WahrheitenBlatt(key: UniqueKey(), akte: 'schlosskeller')), vorher: () async {
          await t.tap(find.byKey(const ValueKey('wahrheit-fatma')));
          for (var i = 0; i < 8; i++) {
            await t.pump(const Duration(milliseconds: 200));
          }
        });
        await bild('nachspiel-ende', (_) => seite(AbendNachspiel(key: UniqueKey(), ergebnis: abend('olli', true))));
        await bild('nachspiel-zu', (_) => seite(AbendNachspiel(key: UniqueKey(), ergebnis: abend('ahmet', false))));
        await t.pumpWidget(const SizedBox());
      }
      if (will('tagesfall')) {
        Tagesfall.jetzt = () => DateTime(2027, 1, 10);
        Future<void> waehle(int i) async {
          final z = find.byKey(ValueKey('zeuge-$i'));
          await t.ensureVisible(z);
          await t.pump();
          await t.tap(z);
          await t.pump();
          await t.pump(const Duration(milliseconds: 600));
        }

        final alle = (await t.runAsync(Tagesfall.laden))!;
        final heute = Tagesfall.fuer(alle, Tagesfall.heute);
        void woche() {
          for (final (i, e) in [2, 1, 0, 2].indexed) {
            meta.setzeTagesfall(Tagesfall.kennung(Tagesfall.vor(i + 1)), Tagesfall.fuer(alle, Tagesfall.vor(i + 1)).id, e);
          }
        }

        woche();
        await bild('tagesfall-zettel', (_) => const Scaffold(body: Center(child: SizedBox(width: 390, child: SingleChildScrollView(child: TagesfallZettel())))));
        await bild('tagesfall', (_) => TagesfallSeite(key: UniqueKey()));
        await bild('tagesfall-wahl', (_) => TagesfallSeite(key: UniqueKey()), vorher: () => waehle((heute.loesung + 1) % 3));
        await bild('tagesfall-hinweis', (_) => TagesfallSeite(key: UniqueKey()), vorher: () async {
          final falsch = (heute.loesung + 1) % 3;
          await waehle(falsch);
          await t.tap(find.text('${heute.personen[falsch].name} beschuldigen'));
          await t.pump();
          await waehle(heute.loesung);
        });
        await t.pumpWidget(const SizedBox());
        meta.setzeTagesfall(Tagesfall.kennung(Tagesfall.heute), heute.id, 1);
        await bild('tagesfall-geloest', (_) => TagesfallSeite(key: UniqueKey()), vorher: () async {
          await t.ensureVisible(find.byKey(const ValueKey('tagesfall-aufloesung')));
          await t.pump();
        });
        await t.pumpWidget(const SizedBox());
      }
      if (will('notizbuch') || will('bogen')) {
        final s = neueSitzung(rollen: 6, solo: true);
        spieleBis(s, PartyPhase.anklage);
        Widget seite(Widget w) => AkteThema(akte: 'schlosskeller', child: w);
        Future<void> tippe(Finder f) async {
          await t.ensureVisible(f);
          await t.pump();
          await t.tap(f);
          await t.pump();
          await t.pump(const Duration(milliseconds: 600));
        }

        await bild('notizbuch', (_) => seite(NotizbuchSeite(key: UniqueKey(), sitzung: s)));
        await bild('notizbuch-person', (_) => seite(NotizbuchSeite(key: UniqueKey(), sitzung: s)), vorher: () => tippe(find.byKey(ValueKey('notiz-person-${s.kernverdaechtige[1]}'))));
        if (groesse.width < 1100) {
          await bild('notizbuch-funde', (_) => seite(NotizbuchSeite(key: UniqueKey(), sitzung: s)), vorher: () => tippe(find.text('Funde')));
          await bild('notizbuch-wuerfe', (_) => seite(NotizbuchSeite(key: UniqueKey(), sitzung: s)), vorher: () => tippe(find.text('Würfe')));
        }
        await bild('bogen', (_) => seite(Builder(builder: (c) => Center(child: MKnopf(text: 'auf', onPressed: () => zeigeErmittlungsbogen(c, s))))), vorher: () async {
          await tippe(find.text('auf'));
          if (s.bogenGestrichen.isEmpty) await tippe(find.byKey(ValueKey('bogen-name-${s.kernverdaechtige[2]}')));
        });
        await t.pumpWidget(const SizedBox());
      }
      if (will('klangpult')) {
        final heft = (await t.runAsync(kammerInhaltLaden))!.erzaehlerheft;
        await t.runAsync(Aufnahmen.instanz.laden);
        Widget pult(BuildContext _) => AkteThema(akte: 'schlosskeller', child: KlangpultSeite(key: UniqueKey(), akte: 'schlosskeller', heft: heft, detektiv: 'w'));
        Future<void> tippe(Finder f) async {
          await t.ensureVisible(f);
          await t.pump();
          await t.tap(f);
          await t.pump();
          await t.pump(const Duration(milliseconds: 500));
        }

        await bild('klangpult', pult);
        await bild('klangpult-tat', pult, vorher: () => tippe(find.byKey(const ValueKey('pult-schritt-2'))));
        await bild('klangpult-runde', pult, vorher: () => tippe(find.byKey(const ValueKey('pult-schritt-6'))));
        await bild('klangpult-tasten', pult, vorher: () async {
          await tippe(find.byKey(const ValueKey('pult-schritt-4')));
          final r = find.text('Geräusche');
          if (r.evaluate().length == 1) await tippe(r);
          await tippe(find.text('Donner'));
        });
        await t.pumpWidget(const SizedBox());
      }

      final karte = find.byType(KartenBlick);
      await bild('sammlung', (_) => const SammlungSeite(), vorher: () => warteAuf(karte));
      await bild('sammlung-unten', (_) => const SammlungSeite(), rollen: 700, vorher: () => warteAuf(karte));
      await bild('sammlung-klassen', (_) => const SammlungSeite(), vorher: () async {
        await warteAuf(karte);
        await t.ensureVisible(find.text('Detektivklassen'));
        await t.tap(find.text('Detektivklassen'));
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
      });
      for (final (name, typ) in [('karte', KartenKarte), ('unbekannt', UnbekannteKarte)]) {
        await bild('sammlung-$name', (_) => const SammlungSeite(), vorher: () async {
          await warteAuf(karte);
          final k = find.descendant(of: karte, matching: find.byType(typ)).at(typ == KartenKarte ? 1 : 0);
          await t.ensureVisible(k);
          await t.tap(k);
          await t.pump();
          await t.pump(const Duration(seconds: 1));
        });
        await t.pumpWidget(const SizedBox());
      }
      await bild('deck', (_) => const DeckSeite(), vorher: () => warteAuf(karte));
      for (final (name, auf) in [('zu', false), ('auf', true)]) {
        abend.beende(AbendAbschluss(
          abendId: 'bogen-$name',
          endeName: 'Das Meister-Ende',
          punkte: 4,
          ergebnis: AbendErgebnis(akte: 'schlosskeller', salz: 'salz-$name', spielerId: 'gastgeber', rolle: 'fatma', pfad: 'A', anklageRichtig: true, ende: 'meister', tischFiguren: const {'fatma', 'ahmet', 'olli'}),
        ));
        await bild('belohnung-$name', (_) => const BelohnungSeite(), rollen: auf ? 260 : 0, vorher: () async {
          final alle = find.text('Alle umdrehen');
          await warteAuf(alle);
          for (var i = 0; i < 8; i++) {
            await t.pump(const Duration(milliseconds: 400));
          }
          if (!auf) return;
          await t.ensureVisible(alle);
          await t.tap(alle);
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          await t.pump(const Duration(seconds: 1));
        });
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
