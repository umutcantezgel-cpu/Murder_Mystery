import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/klang/geschichte.dart';
import 'package:mordakte/klang/klang.dart';
import 'package:mordakte/klang/klangtext.dart';
import 'package:mordakte/klang/quellen.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte_core/mordakte_core.dart' show TileGrid;
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschDateien, geraeuschNamen, musikDatei, musikNurGross;

import '../party_widgets/hilfe.dart';

/// Liest die Inhalte aus dem Ordner statt aus dem Bündel.
class _Dateien extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(File(key).readAsBytesSync());
}

void main() {
  test('Jeder Fall und die große Geschichte haben ein eigenes „geschafft“ und „daneben“', () {
    final k = Klang.instanz;
    addTearDown(() => k.farbe = null);
    for (final akte in [...akteKlang.keys, 'geschichte']) {
      k.farbe = akte;
      expect(k.farbe, akte);
      for (final was in ['erfolg', 'pech']) {
        expect(geraeuschNamen, contains('${was}_$akte'));
      }
    }
    k.farbe = 'gibt_es_nicht';
    expect(k.farbe, isNull);
  });

  test('Zu jeder Szene eines Kapitels gibt es Musik und Atmosphäre, in jeder Akte und ohne', () {
    // Am PC sind auch die vierten Stücke dabei.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    bool da(String name) => File('assets/klang/${musikDatei(name)}').existsSync();
    for (final akte in [...akteKlang.keys, null, 'noch_ohne_musik']) {
      for (final s in Kapitelszene.values) {
        final b = kapitelKlang(akte, s, druck: 1);
        expect(da('musik_${b.musik}'), isTrue, reason: '$akte $s');
        if (b.zweispurig) expect(da('musik_${b.musik}_spannung'), isTrue, reason: '$akte $s');
        for (final w in b.wechsel) {
          expect(da('musik_$w'), isTrue, reason: '$akte $s');
        }
        if (b.atmosphaere != null) expect(da(b.atmosphaere!), isTrue, reason: '$akte $s');
      }
    }
    expect(kapitelKlang('siegel', Kapitelszene.erkunden).wechsel, contains('siegel_nacht'));
    // Bei Tag klingt die Grabung anders, und der Nachtexpress steht.
    expect(kapitelKlang('siegel', Kapitelszene.erkunden, tag: true).atmosphaere, 'atmo_grabung');
    expect(kapitelKlang('siegel', Kapitelszene.erkunden).atmosphaere, 'atmo_wueste');
    expect(kapitelKlang('nachtexpress', Kapitelszene.erkunden, kapitel: 'nachtexpress_04').atmosphaere, 'atmo_schneezug');
    for (final MapEntry(key: kapitel, value: musik) in kapitelVerhoer.entries) {
      expect(kapitelKlang('detektei', Kapitelszene.verhoer, kapitel: kapitel).musik, musik);
      expect(da('musik_$musik') && da('musik_${musik}_spannung'), isTrue, reason: kapitel);
    }
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(kapitelKlang('siegel', Kapitelszene.erkunden).wechsel, isNot(contains('siegel_nacht')));
    expect(kapitelKlang('detektei', Kapitelszene.verhoer, kapitel: 'geschichte_04').musik, 'verhoer');
    for (final nr in ['', for (var i = 1; i <= 8; i++) '$i']) {
      expect(da('stich_radio$nr'), isTrue);
    }
  });

  testWidgets('Der Druck im Verhör blendet die zweite Spur ein, ein Rätsel darüber gibt die Musik zurück', (t) async {
    final r = Musikregie.instanz..beginnen();
    Widget bild({double druck = 0, bool raetsel = false}) => Column(
          children: [
            KapitelMusik(akte: 'ravensmoor', szene: Kapitelszene.verhoer, druck: druck, child: const SizedBox()),
            if (raetsel) const KapitelMusik(akte: 'ravensmoor', szene: Kapitelszene.raetsel, child: SizedBox()),
          ],
        );
    await t.pumpWidget(bild());
    expect((r.bild.musik, r.bild.spannung), ('verhoer_schloss', 0));
    await t.pumpWidget(bild(druck: 0.8));
    expect((r.bild.musik, r.bild.spannung), ('verhoer_schloss', 0.8));
    await t.pumpWidget(bild(druck: 0.8, raetsel: true));
    expect(r.bild.musik, 'raetsel');
    await t.pumpWidget(bild(druck: 0.9));
    expect((r.bild.musik, r.bild.spannung), ('verhoer_schloss', 0.9));
    await t.pumpWidget(const SizedBox());
    expect(r.bild.musik, 'detektei');
  });

  test('Orte je Kapitel gibt es als Datei, und im Sturm klingt es nach Sturm', () {
    for (final ort in {...kapitelOrt.values, ...kapitelGrund.values, ...tagOrt.values, ...schauplatz.values, for (final w in kapitelWende.values) ...w.map((x) => x.$2).nonNulls}) {
      expect(File('assets/klang/${musikDatei(ort)}').existsSync(), isTrue, reason: ort);
    }
    final erreicht = <String>{};
    String? ort() => kapitelKlang('siegel', Kapitelszene.erkunden, kapitel: 'siegel_06', wende: wendeOrt('siegel_06', erreicht.contains)).atmosphaere;
    expect(ort(), 'atmo_wueste');
    erreicht.add('ereignis:e_wind');
    expect(ort(), 'atmo_sandsturm');
    erreicht.add('ereignis:e_ruhe');
    expect(ort(), 'atmo_wueste');
  });

  test('Musik, die der Handlung folgt: Stücke sind gebacken, Merkmale gibt es, und im Dunkeln ist es still', () {
    for (final MapEntry(key: kapitel, value: wahl) in kapitelMusik.entries) {
      final schnitt = kapitel.lastIndexOf('_');
      final datei = File('content/ermittlung/${kapitel.substring(0, schnitt)}/${kapitel.substring(schnitt + 1)}.json');
      // Die lange Ermittlung bei „Letzter Tanz 1764“ wird noch geschrieben, ihre Musik ist schon da.
      final text = kapitel.startsWith('maskenball') && !datei.existsSync() ? null : datei.readAsStringSync();
      for (final (merkmal, stuecke) in wahl) {
        if (merkmal != null && text != null) expect(text, contains('"${merkmal.split(':').last}"'), reason: '$kapitel $merkmal');
        for (final s in stuecke) {
          expect(File('assets/klang/${musikNurGross.contains(s) ? 'nacht' : 'musik'}/musik_$s.ogg').existsSync(), isTrue, reason: s);
        }
      }
    }
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    Klangbild bei(Set<String> weiss) => kapitelKlang('silvester', Kapitelszene.erkunden, kapitel: 'geschichte_10', wende: wendeOrt('geschichte_10', weiss.contains), stuecke: wendeMusik('geschichte_10', weiss.contains));
    expect(bei({}).musik, 'hundert_stuehle');
    expect(bei({'ereignis:dunkel10'}).musik, isNull);
    expect(bei({'ereignis:dunkel10', 'ereignis:licht10'}).atmosphaere, 'atmo_tannenhoehe');
    // Das Handy hat die großen Stücke nicht. Dann klingt es wie sonst, aber still bleibt still.
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(bei({}).musik, 'detektei_spur');
    expect(bei({'ereignis:dunkel10'}).musik, isNull);
    debugDefaultTargetPlatformOverride = null;
  });

  test('ein eigener Schauplatz behält die Musik seiner Akte', () {
    final k = kapitelKlang('gefaengnis', Kapitelszene.erkunden, kapitel: 'ravensmoor_09');
    expect((k.musik, k.atmosphaere, k.ortGilt), ('ravensmoor', 'atmo_gefaengnis', true));
    // Ohne Kapitel, etwa im Finale: das Büro der großen Geschichte, aber derselbe Ort.
    final f = kapitelKlang('gefaengnis', Kapitelszene.erkunden, kapitel: 'geschichte_09');
    expect((f.musik, f.atmosphaere), ('detektei', 'atmo_gefaengnis'));
    // Das Museum hat eigene Musik und ein eigenes Verhör. Handys (so zählt der Test) nehmen die der Detektei.
    final m = kapitelKlang('museum', Kapitelszene.erkunden, kapitel: 'geschichte_05');
    expect((m.musik, m.atmosphaere, m.ortGilt), ('detektei', 'atmo_museum', true));
    // Paris gehört zum Nachtexpress. Um sechs hört es auf zu schneien.
    Klangbild paris(Set<String> weiss) => kapitelKlang('paris', Kapitelszene.erkunden, kapitel: 'nachtexpress_09', tag: true, wende: wendeOrt('nachtexpress_09', weiss.contains));
    expect((paris({}).musik, paris({}).atmosphaere), ('nachtexpress', 'atmo_paris'));
    expect(paris({'ereignis:e_abend'}).atmosphaere, 'atmo_parisabend');
  });

  test('Jede Figur verrät sich mit ihrem eigenen Geräusch, und das Herz schlägt erst, wenn es eng wird', () {
    for (final r in {...regungen.values, for (final p in ['jemand', 'noch_jemand', 'wer_auch_immer']) regungVon(p)}) {
      expect(geraeuschNamen, contains(r));
      expect(klangtexte, contains(r));
      for (final d in geraeuschDateien(r)) {
        expect(File('assets/klang/$d.ogg').existsSync(), isTrue, reason: d);
      }
    }
    expect(regungVon('jemand'), regungVon('jemand'));
    expect(pulsBei(0.3), isNull);
    expect(pulsBei(1)!.tonhoehe, greaterThan(pulsBei(0.5)!.tonhoehe));
  });

  test('Auf dem Rechner hat Paris eigene Musik, und jedes Verhör am Ende der Reise auch', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final p = kapitelKlang('paris', Kapitelszene.erkunden, kapitel: 'nachtexpress_09', tag: true);
    expect((p.musik, p.zweispurig), ('paris', false));
    for (final MapEntry(key: kapitel, value: musik) in kapitelVerhoer.entries) {
      final [k, ...v0] = kapitel.split('/');
      final v = kapitelKlang(k.split('_').first, Kapitelszene.verhoer, kapitel: k, verhoer: v0.firstOrNull);
      expect((v.musik, v.zweispurig), (musik, true));
      for (final spur in [musik, '${musik}_spannung']) {
        expect(File('assets/klang/nacht/musik_$spur.ogg').existsSync(), isTrue, reason: spur);
      }
    }
    debugDefaultTargetPlatformOverride = null;
  });

  test('Auf dem Bergbahnhof summt es durch die Wand, und im Kasten sitzt jemand, bis er aufgeht', () async {
    final b = _Dateien(), v = await Ermittlungen.verzeichnis(b);
    final karte = TileGrid((await v.lade('geschichte_06', mitgenommen: const {}, bundle: b)).daten.szenario.map);
    Set<String> laeuft(Set<String> weiss) => {for (final (name, _, _) in Klangquellen.orte(karte, geraeteStand('geschichte_06', weiss.contains))) name};
    expect(laeuft({}), containsAll(['quelle_seilrad', 'quelle_gans', 'quelle_bahnhofsuhr', 'quelle_kamin']));
    expect(laeuft({'verhoer:v_zirngibl'}), isNot(contains('quelle_gans')));
    // Am Ofen im Wartesaal kommt das Summen noch an, aber leise.
    final hier = Klangquellen.anStelle(karte, Klangquellen.orte(karte, geraeteStand('geschichte_06', (_) => false)), 20.5, 11.5);
    expect(hier['quelle_seilrad']!.laut, inExclusiveRange(0.02, 0.5));
  });

  test('Im Fernsehstudio wird erst genagelt, dann wartet das ganze Haus auf vier Töne', () async {
    String? ort(String kapitel, Set<String> weiss) => kapitelKlang('sendeschluss', Kapitelszene.erkunden, kapitel: kapitel, wende: wendeOrt(kapitel, weiss.contains)).atmosphaere;
    expect(ort('sendeschluss_01', {}), 'atmo_probe');
    expect(ort('sendeschluss_01', {'ereignis:e_umschlag'}), 'atmo_studio');
    expect(ort('sendeschluss_02', {}), 'atmo_studio');
    expect(ort('sendeschluss_02', {'ereignis:e_tot'}), 'atmo_sendepause');
    expect(ort('sendeschluss_02', {'ereignis:e_tot', 'ereignis:e_film'}), 'atmo_studio');

    final b = _Dateien(), v = await Ermittlungen.verzeichnis(b);
    final karte = TileGrid((await v.lade('sendeschluss_01', mitgenommen: const {}, bundle: b)).daten.szenario.map);
    Set<String> laeuft(Set<String> weiss) => {for (final (name, _, _) in Klangquellen.orte(karte, geraeteStand('sendeschluss_01', weiss.contains))) name};
    // Die Dame in der Eingangshalle tippt, bis sie geht. Die Seilbahn fährt, bis sie vereist.
    expect(laeuft({}), containsAll(['quelle_tippen', 'quelle_seilrad']));
    expect(laeuft({'ereignis:e_dame_geht'}), isNot(contains('quelle_tippen')));
    expect(laeuft({'ereignis:e_dame_geht', 'ereignis:e_umschlag'}), isNot(contains('quelle_seilrad')));
  });

  test('Vor der Kamera wird es ganz still, und im März tropft es', () async {
    Klangbild bild(String akte, String kapitel, [Set<String> weiss = const {}, Kapitelszene s = Kapitelszene.erkunden, String? verhoer]) =>
        kapitelKlang(akte, s, kapitel: kapitel, verhoer: verhoer, tag: kapitel.endsWith('09'), wende: wendeOrt(kapitel, weiss.contains));
    expect(bild('sendeschluss', 'sendeschluss_07').atmosphaere, 'atmo_spiegel');
    // Kein Licht, keine Musik. Danach redet das ganze Haus wieder, bis das Rotlicht angeht.
    final dunkel = {'griff:spiegel.lampe4'};
    expect((bild('sendeschluss', 'sendeschluss_07', dunkel).atmosphaere, bild('sendeschluss', 'sendeschluss_07', dunkel).musik), ('atmo_dunkelmaske', null));
    expect(bild('sendeschluss', 'sendeschluss_07', {...dunkel, 'ereignis:e_alle'}).musik, isNotNull);
    expect(bild('sendeschluss', 'sendeschluss_07', {...dunkel, 'ereignis:e_alle', 'ereignis:e_sendung'}).musik, isNull);
    expect(bild('sendeschluss', 'sendeschluss_07', {'ereignis:e_alle', 'ereignis:e_sendung', 'thema:karl_gegruesst'}).musik, isNotNull);
    expect(bild('tauwetter', 'sendeschluss_09').atmosphaere, 'atmo_tauwetter');
    expect(bild('tauwetter', 'sendeschluss_09', {'ereignis:e_dunkel9'}).atmosphaere, 'atmo_blech');
    expect(bild('tauwetter', 'sendeschluss_09', {'ereignis:e_dunkel9', 'thema:vera_bild9'}).atmosphaere, 'atmo_tauwetter');

    final b = _Dateien(), v = await Ermittlungen.verzeichnis(b);
    final karte = TileGrid((await v.lade('sendeschluss_09', mitgenommen: const {}, bundle: b)).daten.szenario.map);
    Set<String> laeuft(Set<String> weiss) => {for (final (name, _, _) in Klangquellen.orte(karte, geraeteStand('sendeschluss_09', weiss.contains))) name};
    expect(laeuft({}), containsAll(['quelle_neon', 'quelle_kamin', 'quelle_regentonne']));
    expect(laeuft({'m_lampe9'}), isNot(contains('quelle_neon')));
  });

  test('Über dem Motel kommt der Sturm, hält um vier den Atem an und geht um sieben', () async {
    Klangbild bild(String kapitel, [Set<String> weiss = const {}, Kapitelszene s = Kapitelszene.erkunden, String? verhoer]) =>
        kapitelKlang('blue_palm', s, kapitel: kapitel, verhoer: verhoer, tag: kapitel.endsWith('01') || kapitel.endsWith('09'), wende: wendeOrt(kapitel, weiss.contains));
    expect(bild('blue_palm_01').atmosphaere, 'atmo_pool');
    expect(bild('blue_palm_01', {'ereignis:e_bruecke'}).atmosphaere, 'atmo_neon');
    expect(bild('blue_palm_01', {'ereignis:e_bruecke', 'ereignis:e_beifall'}).atmosphaere, 'atmo_hurrikan');
    expect(bild('blue_palm_06').atmosphaere, 'atmo_auge');
    expect(bild('blue_palm_07', {'ereignis:e_zurueck'}).atmosphaere, 'atmo_wagen');
    expect(bild('blue_palm_07', {'ereignis:e_zurueck', 'ereignis:e_hinein'}).atmosphaere, 'atmo_hurrikan');
    expect(bild('blue_palm_08', {'ereignis:e_sieben'}).atmosphaere, 'atmo_nachsturm');
    expect(bild('blue_palm_09').atmosphaere, 'atmo_nachsturm');

    final b = _Dateien(), v = await Ermittlungen.verzeichnis(b);
    final karte = TileGrid((await v.lade('blue_palm_03', mitgenommen: const {}, bundle: b)).daten.szenario.map);
    Set<String> laeuft(String kapitel, [Set<String> weiss = const {}]) => {for (final (name, _, _) in Klangquellen.orte(karte, geraeteStand(kapitel, weiss.contains))) name};
    // Dreimal dasselbe Lied, dann ist der Stecker draußen. Im Dunkeln springt Helena an und läuft bis sieben.
    expect(laeuft('blue_palm_01'), contains('quelle_jukebox'));
    expect(laeuft('blue_palm_01', {'ereignis:e_dreimal'}), isNot(contains('quelle_jukebox')));
    expect(laeuft('blue_palm_03'), allOf(contains('quelle_neon'), isNot(contains('quelle_generator'))));
    expect(laeuft('blue_palm_03', {'ereignis:e_dunkel', 'ereignis:e_container'}), allOf(contains('quelle_generator'), isNot(contains('quelle_neon'))));
    expect(laeuft('blue_palm_08'), contains('quelle_generator'));
    expect(laeuft('blue_palm_08', {'ereignis:e_sieben'}), isNot(contains('quelle_generator')));
    expect(laeuft('blue_palm_09'), containsAll(['quelle_neon', 'quelle_jukebox']));
  });

  test('In der Passage hört man Greta hinten tippen, bis man laut vorliest', () async {
    final b = _Dateien(), v = await Ermittlungen.verzeichnis(b);
    final karte = TileGrid((await v.lade('nachtexpress_09', mitgenommen: const {}, bundle: b)).daten.szenario.map);
    double tippt(double x, double y, [Set<String> weiss = const {}]) =>
        Klangquellen.anStelle(karte, Klangquellen.orte(karte, geraeteStand('nachtexpress_09', weiss.contains)), x, y)['quelle_tippen']?.laut ?? 0;
    // Mitten in der Passage leise, vor den Kästen laut, gegenüber im Café gar nicht.
    expect(tippt(20.5, 8.5), inExclusiveRange(0.05, 0.6));
    expect(tippt(24.5, 3.5), greaterThan(0.7));
    expect(tippt(24.5, 8.5), greaterThan(tippt(12.5, 8.5)));
    expect(tippt(6.5, 18.5), lessThan(0.03));
    expect(tippt(24.5, 3.5, {'ereignis:e_tuer'}), 0);
    // Jeder Raum der Karte klingt nach sich, die Straße nach dem Ort des Kapitels.
    expect(karte.map.rooms.map((r) => r.id).toSet().difference(Klangquellen.raumklang.keys.toSet()), {'strasse_paris'});
  });

  test('Im dunklen Zug hört man nur Rubys Klavier, und zwar überall', () {
    final erreicht = {'ereignis:e_ruck'};
    Klangbild bild(Kapitelszene s) => kapitelKlang('nachtexpress', s, kapitel: 'nachtexpress_06', wende: wendeOrt('nachtexpress_06', erreicht.contains));
    String? klavier() => geraeteStand('nachtexpress_06', erreicht.contains)['salon'];
    expect((bild(Kapitelszene.erkunden).musik, bild(Kapitelszene.gespraech).musik, klavier()), (null, null, 'quelle_klavierdunkel'));

    final karte = TileGrid(akteDaten('nachtexpress').szenario.map);
    final orte = Klangquellen.orte(karte, geraeteStand('nachtexpress_06', erreicht.contains));
    double laut(String raum) {
      final r = karte.map.rooms.firstWhere((r) => r.id == raum);
      return Klangquellen.anStelle(karte, orte, r.x + r.w / 2, r.y + r.h / 2)['quelle_klavierdunkel']?.laut ?? 0;
    }

    expect(laut('salon'), greaterThan(0.8));
    expect(laut('cabin8'), inInclusiveRange(0.2, laut('salon')));
    expect(laut('baggage'), greaterThan(0.15));

    erreicht.add('ereignis:e_licht');
    expect((bild(Kapitelszene.erkunden).musik, klavier()), ('nachtexpress', null));
  });
}
