import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'app/app.dart';
import 'app/app_state.dart';
import 'app/bildtakt.dart';
import 'app/protokoll.dart' if (dart.library.js_interop) 'app/protokoll_web.dart';
import 'app/rechner.dart';
import 'app/router.dart';
import 'app/sprachwahl.dart';
import 'klang/klangtext.dart';
import 'app/spaetschriften.dart';
import 'app/spielstand_sicherung.dart' if (dart.library.js_interop) 'app/spielstand_sicherung_web.dart';
import 'klang/aufnahmen.dart';
import 'klang/klang.dart';
import 'klang/regie.dart';
import 'detektei/detektei_seite.dart';
import 'detektei/name_dialog.dart';
import 'karten/katalog_laden.dart';
import 'geraet/fernseher.dart';
import 'geraet/steuerung.dart';
import 'geraet/stimmlager.dart';
import 'geschichte/ankunft/ankunft.dart';
import 'geschichte/auftakt/auftakt.dart';
import 'grosse_buehne/wach.dart';
import 'meta/meta_store.dart';
import 'party/umhoeren/seite.dart';
import 'session/scenario_repository.dart';
import 'stil/kino.dart' show Kulissenbild;
import 'stil/schonung.dart';
import 'stil/schriften.dart';
import 'ui/haptics.dart';
import 'ui/widgets/fehlerblatt.dart';

Future<void> main() async {
  Bildtakt.starten();
  Protokoll.starten();
  if (kReleaseMode) ErrorWidget.builder = (_) => const Fehlerblatt();
  Haptics.install();
  _schriftLizenzen();
  // Vor allem, was den Speicher liest: Ton, Bildschirm, Profil.
  SpielstandSicherung.starten();
  // Ton: nativ sofort, im Web nach der ersten Berührung; nie in Tests.
  unawaited(Klang.instanz.starten());
  Musikregie.instanz.beginnen();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  await Fernseher.starten();
  Steuerung.starten();
  BuehneWach.starten();
  // Der Chip im Fernseher ist schwächer als der im Handy.
  if (Fernseher.ist) Schonung.an = true;
  final anzeige = Rechner.instanz.starten();
  // Telefone hochkant (alle Bildschirme sind dafür gestaltet), Tablets frei.
  if (!kIsWeb && !Rechner.aktiv && !Fernseher.ist) {
    final ansicht = WidgetsBinding.instance.platformDispatcher.views.first;
    final kurz = ansicht.physicalSize.shortestSide / ansicht.devicePixelRatio;
    if (kurz < 600) unawaited(SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
  }

  await Sprachwahl.starten();
  // Was nicht aufeinander wartet, kommt zugleich: Im Browser kostet jede Datei einen Weg übers Netz.
  final stimmen = Stimmlager.instanz.laden();
  final programm = DetekteiSeite.vorladen();
  final meta = await MetaStore.load();
  try {
    // Das Kartenkonto (Startset) entsteht beim ersten Start, bevor die Oberfläche es braucht.
    await kartenBereit(meta);
  } catch (e) {
    debugPrint('Karten konnten nicht geladen werden: $e');
  }
  // Welche Stimmen auf dem Handy liegen, muss vor dem ersten Vorlesen feststehen.
  await stimmen;
  Aufnahmen.instanz
    ..da = Stimmlager.instanz.da
    ..ort = Stimmlager.instanz.ort
    ..kommt = Stimmlager.instanz.kommt
    ..bald = Stimmlager.instanz.einzeln;

  void eigeneStimme() => Aufnahmen.instanz.eigene = switch (meta.eigeneStimme) { 'stumm' => null, final s => s };
  eigeneStimme();
  meta.addListener(eigeneStimme);

  // Fälle und Schriften, die nur die klassischen Bildschirme und die Papiere brauchen, kommen nach dem ersten Bild,
  // außer der Einstieg führt gleich zu ihnen.
  final gleichStart = _query.isEmpty && const {'', '/'}.contains(_unterseite);
  if (gleichStart && !meta.hasName) ErsterAusweis.vorladen();
  final app = AppState(meta: meta, scenarios: gleichStart ? {} : await _szenarien());
  var initial = _devEntry(app);
  final autoplay = _query['autoplay'];
  final speed = double.tryParse(_query['speed'] ?? '') ?? 1;
  if (autoplay != null && await app.startAutoplay(autoplay, speed: speed)) initial = Routes.game;
  // Am Rechner beginnt das Spiel mit dem Titelbild, am Handy und im Browser gleich in der Detektei.
  if (initial == Routes.start && Rechner.aktiv) initial = Routes.titel;
  // Am Fernseher sind alle da: Er beginnt als Bühne, und die Handys spielen mit.
  if (initial == Routes.start && Fernseher.ist) initial = Routes.grosseBuehne;
  // Im Browser steht das Bild: Die Fahrt zeichnete dort ohne Pause die ganze Seite neu.
  Kulissenbild.fahrt = !Schonung.an;
  Auftakt.an = true;
  Umhoeren.an = true;
  Ankunft.an = true;
  if (kIsWeb) await anzeige;
  if (gleichStart) {
    await programm;
    if (MKlareSchrift.an) await Spaetschriften.laden();
  } else {
    await Spaetschriften.laden();
  }
  runApp(KlangUntertitel(child: MordakteApp(app: app, initialLocation: initial)));
  if (gleichStart) {
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    unawaited(Spaetschriften.laden());
    app.szenarienDa(await _szenarien());
  }
}

/// Die Fälle der klassischen Bildschirme.
Future<Map<String, ScenarioDef>> _szenarien() async {
  try {
    return (await ScenarioRepository.load()).scenarios;
  } catch (e) {
    debugPrint('Szenarien konnten nicht geladen werden: $e');
    final sample = ScenarioDef.fromJson(jsonDecode(sampleScenarioJson) as Map<String, dynamic>);
    return {sample.id: sample};
  }
}

/// Die Lizenzen der Schriften und die Quelle der Erzählerstimme
/// erscheinen in der Lizenzübersicht der App.
void _schriftLizenzen() {
  const schriften = {
    'Big Shoulders Display': 'OFL-BigShoulders.txt',
    'Alegreya': 'OFL-Alegreya.txt',
    'Alegreya Sans': 'OFL-AlegreyaSans.txt',
    'Grenze Gotisch': 'OFL-GrenzeGotisch.txt',
    'New Rocker': 'OFL-NewRocker.txt',
    'UnifrakturCook': 'OFL-UnifrakturCook.txt',
    'Limelight': 'OFL-Limelight.txt',
    'Yellowtail': 'Apache-Yellowtail.txt',
    'Righteous': 'OFL-Righteous.txt',
    'Chango': 'OFL-Chango.txt',
    'Cinzel Decorative': 'OFL-CinzelDecorative.txt',
    'Berkshire Swash': 'OFL-BerkshireSwash.txt',
    'Elsie Swash Caps': 'OFL-ElsieSwashCaps.txt',
    'Lora': 'OFL-Lora.txt',
    'Courier Prime': 'OFL-CourierPrime.txt',
    'Caveat': 'OFL-Caveat.txt',
    'Inter': 'OFL-Inter.txt',
    'Special Elite': 'Apache-SpecialElite.txt',
  };
  LicenseRegistry.addLicense(() async* {
    for (final e in schriften.entries) {
      final text = await rootBundle.loadString('assets/fonts/lizenzen/${e.value}');
      yield LicenseEntryWithLineBreaks([e.key], text);
    }
    // Namensnennung nach CC BY 4.0 (packages/mordakte_klang/HERKUNFT.md).
    yield const LicenseEntryWithLineBreaks(
      ['Erzählerstimme (Pocket TTS)'],
      'Die Erzählerstimme wurde mit dem Sprachmodell „Pocket TTS“ von Kyutai erzeugt.\n'
      'Modell: https://huggingface.co/kyutai/pocket-tts, Creative Commons Namensnennung 4.0 International '
      '(https://creativecommons.org/licenses/by/4.0/deed.de).\n'
      'Die Aufnahmen wurden geschnitten, im Klang bearbeitet und in der Lautstärke angeglichen.\n\n'
      'Stimmen: gespendet im Unmute Voice Donation Project, CC0 1.0.',
    );
    yield const LicenseEntryWithLineBreaks(
      ['Stimmen der Figuren (Pocket TTS)'],
      'Die Aussagen der Figuren wurden mit „Pocket TTS“ von Kyutai erzeugt. Vorlage der Stimmen (dazu eine Aufnahme von Kyutai, CC0):\n\n'
      'CSTR VCTK Corpus, Junichi Yamagishi, Christophe Veaux, Kirsten MacDonald, University of Edinburgh, '
      'https://datashare.ed.ac.uk/handle/10283/3443, Creative Commons Namensnennung 4.0 International.\n\n'
      'Die Stimmen wurden in Tonhöhe und Klang verändert.',
    );
  });
}

/// Seite hinter dem `#` der Adresse, zum Beispiel aus einer Einladung; sonst leer.
String get _unterseite {
  try {
    return Uri.base.fragment;
  } catch (_) {
    return '';
  }
}

Map<String, String> get _query {
  try {
    return Uri.base.queryParameters;
  } catch (_) {
    return const {};
  }
}

/// Einstieg ohne Parameter ist die Detektei (`/`), der Start des einen Spiels.
///
/// Entwickler-Einstieg (Web): `?fake=<phase>` öffnet eine Fake-Session in dieser Phase,
/// `?screen=detektei|titel|neu|akte|sammlung|deck|profile|beitreten` springt zu einem Bildschirm des Spiels
/// (`neu` und `akte` mit `&akte=<id>`, `beitreten` mit `&raum=<CODE>`), `?screen=hub|cases|collection|online` zu den
/// klassischen Bildschirmen (nicht im Menü).
/// Online-Abende: `?relay=ws://127.0.0.1:<port>` nimmt die lokale Relais-Attrappe (nur auf
/// `127.0.0.1`/`localhost`, siehe `lib/netz/relay_einstellung.dart`); der QR-Link eines Gastgebers
/// ist `<Seite>#/beitreten?raum=<CODE>`.
/// Zusätzlich: `open=notebook|board|dialog|signals|map`, `life=downed|ghost`,
/// `name=<Spielername>`, `xp=<Zahl>`. `?autoplay=<scenarioId>` startet ein echtes Solo-Spiel,
/// in dem die KI den eigenen Detektiv steuert. `?party=<fall>` öffnet den Partymodus.
/// `?screen=gewoelbe` öffnet den Begleiter „Spuk im Gewölbe“ (optional `&teil=…&n=…`).
/// Beide gehören nicht mehr zur Navigation des Spiels.
String _devEntry(AppState app) {
  final q = _query;
  final name = q['name'];
  if (name != null && name.trim().isNotEmpty) app.meta.name = name;
  final xp = int.tryParse(q['xp'] ?? '');
  if (xp != null) app.meta.debugSetXp(xp);

  // `&klang=1` meldet Musik, Atmosphäre und Einsätze auf der Konsole.
  if (q['klang'] == '1') Klang.protokoll = true;
  // Partymodus: `?party=schlosskeller` (Parameter siehe lib/party/skript.dart),
  // `&semantik=1` schaltet die Bedienhilfen ein (Klicks in E2E-Läufen).
  if (q['semantik'] == '1') WidgetsBinding.instance.ensureSemantics();
  // Welt-Ebenen des langen Abends (M7a): `?ebene=turm` (Parameter siehe lib/party/ebenen_vorschau.dart).
  if (q['ebene'] != null) return Routes.ebenen;
  if (q['party'] != null) return Routes.party;

  final fake = q['fake'];
  if (fake != null) {
    final phase = Phase.values.where((p) => p.name == fake).firstOrNull ?? Phase.investigation;
    if (!app.meta.hasName) app.meta.name = 'Detektiv';
    app.openFake(
      phase,
      dev: DevOptions(open: q['open'], life: q['life']),
    );
    return phase == Phase.lobby ? Routes.lobby : Routes.game;
  }
  return switch (q['screen']) {
    'detektei' => Routes.detektei,
    'titel' => Routes.titel,
    'neu' => q['akte'] == null ? Routes.abendNeu : Routes.abendNeuMit(q['akte']!),
    'beitreten' => q['raum'] == null ? Routes.beitreten : Routes.beitretenMit(q['raum']!),
    'akte' => Routes.akteVon(q['akte'] ?? 'schlosskeller'),
    'sammlung' => Routes.sammlung,
    'deck' => Routes.sammlungDeck,
    'hub' => Routes.klassik,
    'cases' => Routes.cases,
    'collection' => Routes.collection,
    'profile' => Routes.profile,
    'online' => Routes.online,
    'gewoelbe' => Routes.gewoelbe,
    _ => Routes.start,
  };
}
