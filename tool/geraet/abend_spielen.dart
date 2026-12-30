// Spielt in der echten App einen ganzen Abend, so wie jemand, der sie zum ersten Mal öffnet: Name eintragen,
// Schlosskeller wählen, „Sofort ermitteln“, Befragungen, Würfel, Karte, Anklage, Auflösung und zurück in die Detektei.
// Danach ein Kapitel der langen Geschichte, einmal durch alle Seiten und eine Datei aus der Druckmappe.
//
// Eigener Einstieg statt `lib/main.dart`, nur zum Ausprobieren im Emulator, im Simulator oder am Rechner:
//   flutter build apk --release --target-platform android-x64 -t tool/geraet/abend_spielen.dart
//
// Bilder macht der Rechner daneben (`tool/ci/geraet_bilder.sh`), weil nur er auch Statusleiste, Tastatur und
// Teilen-Fenster sieht. Dafür öffnet die App Port 8777: `GET /bild` antwortet mit dem Namen des nächsten Bildes,
// sobald die Ansicht steht. Die nächste Anfrage heißt, dass das Bild gemacht ist und es weitergeht. Dauert es bis
// zum nächsten Bild länger, kommt zwischendurch `WARTE`, damit der Rechner sieht, dass die App noch lebt. Am Ende
// kommt `ENDE gut` oder `ENDE fehler`, unter `/bericht` steht der Verlauf.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/app/wartebild.dart';
import 'package:mordakte/detektei/filmplakat.dart' show Filmplakat;
import 'package:mordakte/ermittlung/bausteine.dart' show ZuKnopf;
import 'package:mordakte/ermittlung/beweishand.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/kapitelende.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/geraet/fernseher.dart';
import 'package:mordakte/geschichte/ankunft/ankunft.dart' show Ankunft;
import 'package:mordakte/geschichte/auftakt/auftakt.dart' show Auftakt;
import 'package:mordakte/handgriffe/befragen.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/main.dart' as app;
import 'package:mordakte/party/bildschirme/befragung.dart';
import 'package:mordakte/party/datei_knopf.dart';
import 'package:mordakte/party/gespraechsbuehne.dart' show Antwortbalken;
import 'package:mordakte/party/personenkachel.dart';
import 'package:mordakte/party/umhoeren/anklagen.dart' show AnklageKarte;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/vierhaendig/fenster.dart' show Haendefenster;
import 'package:mordakte_core/mordakte_core.dart' show Interact;

import '../../test/ermittlung/kapitel_test.dart' show spiele;
import '../ermittlung/wege.dart';

const _akte = 'content/party/schlosskeller';
const _port = 8777;

/// Mit `--dart-define=KAPITEL=ravensmoor/02,siegel/01` ohne Abend gleich in diese Kapitel, mit `KAPITEL=rundgang` nur
/// einmal durch alle Seiten.
const _nurKapitel = String.fromEnvironment('KAPITEL');

Future<void> main() async {
  final spieler = _Spieler();
  await spieler.oeffnen();
  await app.main();
  // Am Fernseher drückt der Rechner daneben die Tasten der Fernbedienung (`tool/ci/android_fernseher.sh`).
  if (Fernseher.ist) return;
  spieler.lies(sprache.value);
  unawaited(spieler.spielen());
}

class _Spieler {
  /// Die Texte in der Sprache, in der die App auf diesem Gerät startet.
  late final L _l;
  void lies(String kuerzel) => _l = lookupL(Locale(kuerzel));

  final _ui = <String, String>{};
  final _antworten = <String>{};
  final _bericht = <String>[];
  final _uhr = Stopwatch()..start();
  final _fotografiert = <String>{};
  final _bilder = StreamController<String>();
  late final _bilderDerReihe = StreamIterator(_bilder.stream);
  late final LiveWidgetController _hand = LiveWidgetController(WidgetsBinding.instance);
  Completer<void>? _fotoFertig;
  Future<bool>? _naechstesBild;
  var _bildNr = 0;
  var _fehler = 0;
  var _benannt = false;

  // ---- Verbindung zum Rechner -------------------------------------------------------------

  Future<void> oeffnen() async {
    final server = await HttpServer.bind(InternetAddress.anyIPv4, _port);
    unawaited(() async {
      await for (final anfrage in server) {
        if (anfrage.uri.path == '/bild') {
          anfrage.response.write(await _naechste());
        } else {
          anfrage.response.headers.contentType = ContentType('text', 'plain', charset: 'utf-8');
          anfrage.response.write(_bericht.join('\n'));
        }
        await anfrage.response.close();
      }
    }());
  }

  /// Der Name des nächsten Bildes, oder `WARTE`, wenn noch keins ansteht.
  Future<String> _naechste() async {
    var warten = _naechstesBild;
    if (warten == null) {
      // Das vorige Bild ist gemacht. Nach einem `WARTE` stand noch keins an, dann ist auch keins fertig.
      _fotoFertig?.complete();
      _fotoFertig = null;
      warten = _naechstesBild = _bilderDerReihe.moveNext();
    }
    if (!await warten.timeout(const Duration(seconds: 20), onTimeout: () => false)) return 'WARTE';
    _naechstesBild = null;
    return _bilderDerReihe.current;
  }

  void _notiz(String text) {
    final zeile = '${(_uhr.elapsedMilliseconds / 1000).toStringAsFixed(1).padLeft(6)} s  $text';
    _bericht.add(zeile);
    debugPrint('SPIELER $zeile');
  }

  /// Wartet, bis der Rechner das Bild gemacht hat. Ohne Rechner geht es nach einer Minute weiter.
  Future<void> _bild(String name) async {
    final nr = (++_bildNr).toString().padLeft(2, '0');
    final fertig = _fotoFertig = Completer<void>();
    _bilder.add('$nr-$name');
    _notiz('Bild $nr-$name');
    await fertig.future.timeout(const Duration(seconds: 90), onTimeout: () => _notiz('Kein Foto abgeholt'));
  }

  // ---- Sehen und tippen -------------------------------------------------------------------

  String _text(String schluessel) => _ui[schluessel] ?? (throw StateError('Unbekannter Text $schluessel'));

  /// Am schmalen Handy steht statt der Beschriftung nur das Symbol da.
  Finder _pauseKnopf() => _knopf(_l.abend_pause).evaluate().isEmpty ? find.byTooltip(_l.abend_pause) : _knopf(_l.abend_pause);

  Finder _knopf(String text) => find.byWidgetPredicate((w) => w is MKnopf && w.text == text && w.onPressed != null, description: 'Knopf $text');

  Finder _kennung(String anfang, [String ende = '']) => find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.identifier?.startsWith(anfang) ?? false) && w.properties.identifier!.endsWith(ende),
        description: 'Kennung $anfang…$ende',
      );

  final _nichts = find.byWidgetPredicate((_) => false, description: 'nichts');

  Future<void> _warten(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

  /// Tippt auf die Mitte des ersten Treffers, rollt ihn vorher ins Bild. `false`, wenn nichts zu treffen ist.
  Future<bool> _tippen(Finder finder, String was) async {
    if (finder.evaluate().isEmpty) return false;
    if (finder.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(finder.evaluate().first, alignment: 0.5, duration: const Duration(milliseconds: 250));
      await _warten(400);
    }
    final treffer = finder.hitTestable();
    if (treffer.evaluate().isEmpty) return false;
    _notiz('Tippt: $was');
    await _hand.tap(treffer.first);
    await _warten(700);
    return true;
  }

  Future<void> _nameEintragen() async {
    final feld = find.byType(EditableText);
    if (_benannt || feld.evaluate().isEmpty) return;
    _benannt = true;
    await _bild('name-tastatur');
    // Während der Aufnahme kann der Ausweis schon zugegangen sein.
    if (feld.evaluate().isEmpty) return;
    final eingabe = (feld.evaluate().first as StatefulElement).state as EditableTextState;
    eingabe.userUpdateTextEditingValue(const TextEditingValue(text: 'Kim', selection: TextSelection.collapsed(offset: 3)), SelectionChangedCause.keyboard);
    await _warten(500);
  }

  // ---- Der Abend --------------------------------------------------------------------------

  Future<void> _texteLaden() async {
    final index = jsonDecode(await inhalte(rootBundle).loadString('$_akte/texte/index.json')) as Map;
    for (final d in (index['dateien'] as List).cast<Map>().where((d) => d['bereich'] == 'ui')) {
      final datei = jsonDecode(await inhalte(rootBundle).loadString('$_akte/texte/${d['datei']}')) as Map;
      for (final e in (datei['eintraege'] as List).cast<Map>()) {
        _ui[e['id'] as String] = e['text'] as String;
      }
    }
    final entscheidungen = jsonDecode(await inhalte(rootBundle).loadString('$_akte/entscheidungen.json')) as Map;
    for (final e in (entscheidungen['entscheidungen'] as List).cast<Map>()) {
      _antworten.addAll([for (final o in (e['optionen'] as List).cast<Map>()) o['text'] as String]);
    }
  }

  Future<void> spielen() async {
    final vorher = FlutterError.onError;
    FlutterError.onError = (d) {
      _fehler++;
      _notiz('FEHLER ${d.exceptionAsString().split('\n').take(3).join(' ')}');
      vorher?.call(d);
    };
    WidgetsBinding.instance.platformDispatcher.onError = (e, st) {
      _fehler++;
      _notiz('FEHLER $e\n${st.toString().split('\n').take(6).join('\n')}');
      return true;
    };
    var langsam = 0, bilder = 0;
    SchedulerBinding.instance.addTimingsCallback((zeiten) {
      bilder += zeiten.length;
      langsam += zeiten.where((z) => z.buildDuration.inMilliseconds > 16).length;
    });
    try {
      await _texteLaden();
      if (_nurKapitel == 'rundgang') {
        await _bis(find.byType(MKnopf), 'Die App');
        await _nameEintragen();
        await _tippen(_knopf(_l.name_prompt_confirm), 'Name');
        await _rundgang();
      } else if (_nurKapitel.isEmpty) {
        await _abend();
      } else {
        await _bis(find.byType(MKnopf), 'Die App');
        for (final k in _nurKapitel.split(',')) {
          await _kapitel(k.split('/').first, k.split('/').last);
        }
      }
      _notiz('$bilder Bilder gezeichnet, bei $langsam dauerte der Aufbau länger als 16 ms');
      _bilder.add(_fehler == 0 ? 'ENDE gut' : 'ENDE fehler');
    } catch (e, st) {
      _notiz('ABBRUCH $e\n${st.toString().split('\n').take(8).join('\n')}');
      _notiz('Im Bild: ${find.byType(Text).hitTestable().evaluate().map((x) => (x.widget as Text).data).whereType<String>().join(' | ')}');
      await _bild('abbruch');
      _bilder.add('ENDE fehler');
    }
  }

  /// Antworten, die noch zur Wahl stehen, auch wenn man für sie erst rollen muss.
  final _antwort = find.byElementPredicate((e) {
    if (e.widget is! Antwortbalken) return false;
    var frei = true;
    e.visitAncestorElements((a) {
      if (a.widget case IgnorePointer(ignoring: true)) frei = false;
      return frei && a.widget is! Befragen;
    });
    return frei;
  });

  Future<void> _hingehen() async {
    final k = _hand.widget<GameView>(find.byType(GameView)).session as AnklageKarte;
    k.send(Interact(k.sitzung.daten.npcKennung[k.sitzung.kernverdaechtige.first]!));
    await _warten(1200);
  }

  /// Hält den Finger auf dem Knopf, bis die Person von selbst weiterredet.
  Future<void> _schweigen() async {
    final knopf = find.byKey(const Key('befragen-halten')).hitTestable();
    if (knopf.evaluate().isEmpty) return;
    final finger = await _hand.startGesture(_hand.getCenter(knopf.first));
    for (var i = 0; i < 60 && find.byKey(const Key('befragen-halten')).evaluate().isNotEmpty; i++) {
      await _warten(250);
    }
    await finger.up();
    await _warten(400);
  }

  /// Kacheln mit Personen, deren Schlüssel mit [praefix] beginnt.
  Finder _kachel(String praefix, bool Function(PersonenKachel k) wenn) => find.byWidgetPredicate((w) => w is PersonenKachel && w.key.toString().contains("'$praefix") && wenn(w));

  /// Das Plakat ganz rechts, das die Reihe auf der Startseite schon aufgebaut hat. Auf langsamen Geräten rollt
  /// die Reihe nach einem Tipp noch: Dann ist es das gewählte, und ein zweiter Tipp schlüge die falsche Akte auf.
  Finder _letztesPlakat() {
    final alle = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('plakat-')).evaluate().toList();
    if (alle.isEmpty) return _nichts;
    final letztes = find.byElementPredicate((e) => identical(e, alle.last));
    final gewaehlt = find.descendant(of: letztes, matching: find.byWidgetPredicate((w) => w is Filmplakat && w.gewaehlt));
    return gewaehlt.evaluate().isEmpty ? letztes : _nichts;
  }

  /// Schaut immer wieder, was gerade zu tun ist, und nimmt den ersten passenden Schritt, bis der Abend vorbei ist.
  Future<void> _abend() async {
    const nurEinmal = {'name', 'pause', 'pause-oeffnen', 'detektei', 'rollen', 'einleitung', 'zur-ermittlung', 'folgen', 'zur-gruppenwahl', 'wurf', 'karte-frage', 'naechste-runde', 'zur-anklage', 'anklage-sicher', 'weiter'};
    final erkundenAnfang = _l.karten_erkunden('').trimRight();
    var gewaehlt = false;
    var erkundet = false;
    var pausiert = false;
    var fertig = false;
    // Name fürs Bild, was zu sehen sein muss, was dann geschieht.
    final schritte = <(String, Finder Function(), Future<void> Function()?)>[
      ('name', () => _knopf(_l.name_prompt_confirm), _nameEintragen),
      ('ende-detektei', () => _knopf(_l.abend_belohnung_detektei), () async => fertig = true),
      ('belohnung', () => _knopf(_l.abend_belohnung_ansehen), null),
      ('detektei', () => _knopf(_l.erster_fall_los), null),
      // Groß im Bild steht anfangs die lange Geschichte. „Sofort ermitteln“ gehört zum Plakat des Schlosskellers.
      // Auf dem Handy liegt der Schlosskeller weiter rechts in der Reihe: das letzte Plakat im Bild antippen, dann rückt sie nach.
      ('plakate-weiter', () => gewaehlt || find.byKey(const ValueKey('plakat-schlosskeller')).evaluate().isNotEmpty ? _nichts : _letztesPlakat(), null),
      ('plakate', () => gewaehlt ? _nichts : find.byKey(const ValueKey('plakat-schlosskeller')), () async => gewaehlt = true),
      ('rollen', () => _knopf(_l.party_solo_rollen_weiter), null),
      ('vorgeschichte', () => _knopf(_l.einstimmung_ueberspringen_vorgeschichte), null),
      ('vorstellung', () => _knopf(_l.einstimmung_ueberspringen_vorstellung), null),
      ('diashow', () => _knopf(_l.party_intro_naechstes), null),
      ('einleitung', () => _knopf(_text('ui.intro.weiter')), null),
      ('erzaehler', () => _knopf(_l.einstimmung_weiter), null),
      ('zur-ermittlung', () => _knopf(_text('ui.runde.weiter')), null),
      // Erste Hinweise liegen über allem anderen.
      ('hinweis', () => find.text(_l.tipp_verstanden), null),
      // Einmal in die Pause und zurück, wie jemand, der kurz zur Tür muss. Sie steht über allem, darum zuerst suchen.
      ('pause', () => _knopf(_l.abend_abbrechen_nein), null),
      ('pause-oeffnen', () => pausiert || _knopf(_l.party_zug_werfen).evaluate().isEmpty ? _nichts : _pauseKnopf(), () async => pausiert = true),
      ('befragung', () => _kennung('befragung-frage-', '-0'), null),
      // Ist noch jemand zu wählen, heißt der Knopf nach der Antwort „Nächste Person wählen“, sonst „Zurück“.
      ('befragung-antwort', () => switch (find.byKey(const ValueKey('befragung-naechste'))) {
        _ when find.byType(VerhoerSzene).evaluate().isEmpty => _nichts,
        final f when f.evaluate().isNotEmpty => f,
        _ => _knopf(_text('ui.allgemein.zurueck')),
      }, null),
      // Im Gespräch: antworten, eine Lüge im Gesicht lesen, schweigen.
      ('gespraech-zuhoeren', () => find.byKey(const Key('befragen-zuhoeren')), null),
      ('gespraech-weiter', () => find.byKey(const Key('befragen-weiter')), null),
      ('gespraech-schweigen', () => find.byKey(const Key('befragen-halten')), _schweigen),
      ('gespraech-antwort', () => find.descendant(of: find.byType(Befragen), matching: _antwort), null),
      ('befragung-wahl', () => _kachel('wahl-', (k) => !k.erledigt), null),
      ('folgen', () => _knopf(_l.einfluss_folgen_weiter), null),
      ('wuerfel', () => _knopf(_l.party_zug_werfen), null),
      ('wurf', () => _knopf(_l.party_zug_auftakt_weiter), null),
      ('umweg', () => _knopf(_l.party_zug_umweg_knopf), null),
      ('fund', () => _knopf(_text('ui.karte.gelesen')), null),
      ('karte-frage', () => _knopf(_l.party_solo_karte_ja), null),
      ('karte-liste', () => find.byWidgetPredicate((w) => w is Text && _antworten.contains(w.data)), null),
      // Auf niedrigen Handys steht statt der Beschriftung nur das Symbol da.
      ('karte', () => find.text(_text('ui.karte.liste')).evaluate().isEmpty ? find.byTooltip(_text('ui.karte.liste')) : find.text(_text('ui.karte.liste')), null),
      ('erkunden-los', () => _knopf(_l.karten_erkunden_los), null),
      ('erkunden', () => erkundet ? _nichts : find.byWidgetPredicate((w) => w is MKnopf && w.onPressed != null && w.text.startsWith(erkundenAnfang)), () async => erkundet = true),
      ('zur-gruppenwahl', () => _knopf(_text('ui.karte.zur_gruppenwahl')), null),
      ('naechste-runde', () => _knopf(_text('ui.resuemee.naechste_runde')), null),
      ('zur-anklage', () => _knopf(_text('ui.resuemee.zur_anklage')), null),
      ('anklage-sicher', () => _knopf(_text('ui.anklage.ja')), null),
      ('vortreten', () => _knopf(_l.anklage_vortreten), null),
      // Allein geht man zu der Person hin. Ist die Frage offen, ob man sicher ist, wartet die Karte.
      ('anklage-zu-fuss', () => find.byWidgetPredicate((w) => w is GameView && switch (w.session) { final AnklageKarte k => !k.eingabeGesperrt, _ => false }), _hingehen),
      ('anklage', () => _knopf(_text('ui.anklage.anklagen')), null),
      ('weiter', () => _knopf(_text('ui.allgemein.weiter')), null),
      ('verdaechtige', () => find.text(_text('ui.anklage.hinweis')).evaluate().isEmpty ? _nichts : _kachel('anklage-', (k) => !k.gewaehlt), null),
    ];
    var ruhe = Stopwatch()..start();
    var zuletzt = '', gleiche = 0;
    while (!fertig || find.byType(MKnopf).evaluate().isEmpty) {
      var getan = false;
      for (final (name, finder, vorher) in schritte) {
        final f = finder();
        if (f.evaluate().isEmpty) continue;
        await _warten(900); // Übergänge auslaufen lassen, wie jemand, der erst liest
        if (f.evaluate().isEmpty) break;
        if (_fotografiert.add(name)) await _bild(name);
        await vorher?.call();
        getan = await _tippen(f, name);
        if (getan) {
          // Ein Tipp, der nichts bewirkt, soll nicht die ganze Stunde füllen.
          gleiche = name == zuletzt ? gleiche + 1 : 0;
          zuletzt = name;
          if (gleiche > 40) throw StateError('„$name“ führt nicht weiter');
          // Erst weiter, wenn der alte Knopf weg ist: Sonst träfe ein zweiter Tipp noch den ausblendenden Dialog.
          for (var i = 0; i < 60 && nurEinmal.contains(name) && f.evaluate().isNotEmpty; i++) {
            await _warten(250);
          }
          break;
        }
      }
      if (getan) {
        ruhe = Stopwatch()..start();
        continue;
      }
      if (fertig) break;
      if (ruhe.elapsed > const Duration(seconds: 60)) throw StateError('Seit einer Minute geht es nicht weiter');
      await _warten(300);
    }
    await _warten(2500);
    await _bild('detektei-danach');
    await _kapitel('ravensmoor', '01');
    await _rundgang();
    await _datei();
  }

  // ---- Einmal durch alle Seiten ------------------------------------------------------------------

  /// Wo es ohne Verbindung sofort losgehen kann: Hier wird der große Knopf gedrückt und nachgesehen, was dann kommt.
  static const _losgehen = {
    Routes.gesucht, Routes.butler, Routes.hotel, Routes.maulwurf, Routes.passagiere, Routes.stammrunde, Routes.vogelfrei, Routes.rueckwaerts, Routes.elstern, Routes.stummfilm, Routes.alibi, Routes.geruecht, Routes.bunterabendReihum, Routes.unruh, //
    Routes.kabinett, Routes.puppenhaus, Routes.ohrenzeuge, Routes.aufSendung, Routes.peilwagen, Routes.augenzeuge, Routes.kasse, //
  };

  /// Öffnet jede Seite des Spiels, wartet, bis sie steht, und fotografiert sie. Im Test zeichnet niemand mit der Grafik
  /// des Geräts, und Bausteine wie Lagesensor, Ton und Karte gibt es dort nicht: Hier fällt auf, was nur am Gerät schiefgeht.
  Future<void> _rundgang() async {
    final wo = GoRouter.of(find.byType(MKnopf).evaluate().first);
    for (final weg in alleWege) {
      final vorher = _fehler;
      wo.go(weg);
      await _warten(700);
      for (var i = 0; i < 80 && find.byType(Wartebild).evaluate().isNotEmpty; i++) {
        await _warten(250);
      }
      if (find.byType(Wartebild).evaluate().isNotEmpty) {
        _fehler++;
        _notiz('FEHLER $weg lädt nach zwanzig Sekunden noch');
      }
      await _warten(1300);
      final name = 'seite${weg.replaceAll(RegExp('[^a-z0-9]+'), '-')}';
      await _bild(name);
      if (_losgehen.contains(weg)) {
        final haupt = find.byWidgetPredicate((w) => w is MKnopf && w.art == MKnopfArt.haupt && w.onPressed != null);
        if (await _tippen(haupt, 'los auf $weg')) {
          await _warten(2600);
          await _bild('$name-los');
        }
      }
      if (_fehler > vorher) _notiz('FEHLER kam auf $weg');
    }
    wo.go(Routes.start);
    await _warten(3000);
  }

  // ---- Ein Kapitel der langen Geschichte -----------------------------------------------------

  Future<void> _bis(Finder finder, String was, [int sekunden = 60]) async {
    for (var i = 0; i < sekunden * 4 && finder.evaluate().isEmpty; i++) {
      await _warten(250);
    }
    if (finder.evaluate().isEmpty) throw StateError('$was erscheint nicht');
    await _warten(900);
  }

  Finder _schluessel(String anfang) => find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith(anfang), description: 'Schlüssel $anfang…');

  /// Zurück aus einem Rätsel.
  Finder _zurueck() {
    final szene = find.byType(HandgriffSzene), da = szene.evaluate().firstOrNull;
    return da == null ? szene : find.descendant(of: szene, matching: find.byTooltip(MaterialLocalizations.of(da).backButtonTooltip));
  }

  /// Liest weiter, entscheidet und schließt Fenster, bis nur noch die Spielwelt da ist.
  Future<void> _liesAus({bool schliessen = true}) async {
    for (var i = 0; i < 80; i++) {
      final szene = find.byKey(const ValueKey('szene-tippen')), wahl = _schluessel('entscheidung-');
      if (szene.evaluate().isNotEmpty) {
        // Der Rand links ist frei, in der Mitte stehen manchmal Karten zum Antippen.
        await _hand.tapAt(_hand.getTopLeft(szene.last) + const Offset(12, 200));
        await _warten(450);
      } else if (wahl.evaluate().isNotEmpty) {
        if (_fotografiert.add('kapitel-wahl')) await _bild('kapitel-wahl');
        await _tippen(wahl, 'entscheidung');
      } else if (schliessen && find.byType(ZuKnopf).evaluate().isNotEmpty) {
        await _tippen(find.byType(ZuKnopf), 'schließen');
      } else if (schliessen && _zurueck().evaluate().isNotEmpty) {
        await _tippen(_zurueck(), 'zurück');
      } else {
        await _warten(500);
        if (szene.evaluate().isEmpty && wahl.evaluate().isEmpty) return;
      }
    }
    throw StateError('Die Szene hört nicht auf');
  }

  /// Der Auftakt vor dem allerersten Kapitel oder die Ankunft vor dem ersten eines Falls, beides zum Selberspielen.
  Finder _anfang() => find.byWidgetPredicate((w) => w is Ankunft || w is Auftakt);

  /// Tippt, was gerade zu tun ist, bis das Kapitel anfängt. Dauert es zu lange, hilft „Überspringen“.
  Future<void> _kommAn() async {
    const vorbei = {'ankunft-ueberspringen', 'auftakt-ueberspringen'};
    final tun = find.byWidgetPredicate((w) => w is MKnopf && switch (w.key) { ValueKey<String>(:final value) => (value.startsWith('ankunft-') || value.startsWith('auftakt-')) && !vorbei.contains(value), _ => false });
    final uhr = Stopwatch()..start();
    while (_anfang().evaluate().isNotEmpty) {
      if (uhr.elapsed.inSeconds > 150) throw StateError('Der gespielte Anfang hört nicht auf');
      final knopf = switch (tun.evaluate().firstOrNull?.widget.key) { ValueKey<String>(:final value) => value, _ => null };
      if (uhr.elapsed.inSeconds > 100) {
        await _tippen(find.byWidgetPredicate((w) => vorbei.any((v) => w.key == ValueKey(v))), 'überspringen');
      } else if (knopf != null) {
        if (_fotografiert.add('kapitel-$knopf')) await _bild('kapitel-$knopf');
        await _tippen(tun, knopf);
      }
      await _warten(600);
    }
    _notiz('Angekommen nach ${uhr.elapsed.inSeconds} s');
  }

  /// Sieht sich um, fragt, rätselt und verhört wie ein Mensch. Was dann noch fehlt, löst der Spieler im Kopf.
  Future<void> _kapitel(String akte, String nr) async {
    _notiz('Kapitel $akte/$nr');
    GoRouter.of(find.byType(MKnopf).evaluate().first).go('/ermittlung/$akte/$nr');
    await _bis(find.byWidgetPredicate((w) => w.key == const ValueKey('szene-tippen') || w is GameView || w is Ankunft || w is Auftakt), 'Der Anfang');
    await _bild('kapitel-anfang');
    await _kommAn();
    await _liesAus();
    await _bis(find.byType(GameView), 'Die Spielwelt');
    await _warten(3000);
    await _bild('kapitel-karte');
    final karte = _hand.widget<GameView>(find.byType(GameView)).session as ErmittlungsKarte;
    final stand = karte.stand, k = stand.kapitel;

    for (final s in stand.stellen.take(4).toList()) {
      _notiz('Stelle ${s.id}');
      karte.versetze(s.platz);
      karte.onZiel(stelle: s);
      await _warten(1500);
      await _liesAus(schliessen: false);
      if (_fotografiert.add('kapitel-stelle')) await _bild('kapitel-stelle');
      if (_schluessel('griff-').evaluate().isNotEmpty) await _tippen(_schluessel('griff-'), 'griff');
      await _liesAus();
    }
    for (final p in stand.personen.keys.take(3).toList()) {
      _notiz('Person $p');
      karte.versetze(stand.personen[p]!);
      karte.onZiel(person: p);
      await _warten(1500);
      await _liesAus(schliessen: false);
      if (_fotografiert.add('kapitel-gespraech')) await _bild('kapitel-gespraech');
      for (var i = 0; i < 2 && _schluessel('frage-').evaluate().isNotEmpty; i++) {
        await _tippen(_schluessel('frage-'), 'frage');
        await _liesAus(schliessen: false);
      }
      await _liesAus();
    }
    // Von jeder Art Rätsel eins aufschlagen.
    final arten = <RaetselArt>{RaetselArt.schleichen};
    for (final s in k.stellen) {
      for (final h in s.handgriffe) {
        final r = k.raetselVon[h.raetsel];
        final dafuer = [...s.wenn, ...h.wenn, ?h.braucht];
        // Was erst nach einem Verhör oder Ereignis offen steht, würde es überspringen.
        final spaeter = dafuer.any((w) => !stand.weiss(w) && const ['verhoer:', 'ereignis:', 'wahl:'].any(w.startsWith));
        if (r == null || stand.raetselGeloest(r.id) || spaeter || !arten.add(r.art)) continue;
        dafuer.where((w) => !w.startsWith('!')).forEach(stand.merke);
        await _liesAus();
        karte.versetze(s.platz);
        karte.onZiel(stelle: s);
        await _warten(1500);
        await _liesAus(schliessen: false);
        if (!await _tippen(find.byKey(ValueKey('griff-${h.id}')), 'griff ${h.id}')) continue;
        await _warten(1500);
        await _bild('kapitel-raetsel-${r.art.name}');
        await _liesAus();
      }
    }
    await _haende(karte);
    if (k.verhoere.firstOrNull case final v?) await _verhoer(karte, v);
    spiele(stand);
    await _warten(1000);
    // Am Ende ist manchmal niemand mehr da, dann genügt eine Stelle.
    final wer = stand.personen.keys.firstOrNull;
    karte.onZiel(person: wer, stelle: wer == null ? stand.stellen.first : null);
    await _warten(1500);
    await _liesAus();
    await _bis(find.byType(EndeFenster), 'Das Ende des Kapitels');
    await _warten(4000);
    await _bild('kapitel-ende');
    GoRouter.of(find.byType(EndeFenster).evaluate().first).go('/');
    await _bis(find.byType(MKnopf), 'Die Detektei');
    await _warten(2500);
  }

  /// Packt an der Stelle für zwei mit an, sieht sich die Aufgabe ein paar Sekunden lang an und geht wieder.
  Future<void> _haende(ErmittlungsKarte karte) async {
    for (var i = 0; karte.stand.fortschritt < ErmittlungsKarte.haendeAb; i++) {
      karte.stand.merke('m_probe_$i');
    }
    await _liesAus();
    final (x, y) = karte.haendeKachel!;
    karte.versetze(Platz.kachel(x + 0.5, y + 1.2));
    karte.onHaende!();
    await _bis(find.byType(Haendefenster), 'Die Stelle für vier Hände');
    await _warten(800);
    await _bild('kapitel-haende');
    if (!await _tippen(find.byKey(const ValueKey('haende-los')), 'jemand hilft')) throw StateError('Niemand hilft');
    if (!await _tippen(find.byKey(const ValueKey('haende-bereit')), 'anpacken')) throw StateError('Die Aufgabe beginnt nicht');
    await _warten(3500);
    await _bild('kapitel-haende-aufgabe');
    final fenster = _hand.widget<Haendefenster>(find.byType(Haendefenster));
    if (fenster.v.schicht == null) throw StateError('Die Aufgabe läuft nicht');
    fenster.v.gehe();
    fenster.onZu();
    await _warten(800);
  }

  /// Zieht in jeder Runde den passenden Beweis auf den falschen Satz.
  Future<void> _verhoer(ErmittlungsKarte karte, Verhoer v) async {
    final stand = karte.stand;
    [...v.wenn.where((w) => !w.startsWith('!')), for (final r in v.runden) for (final b in r.behauptungen) ...b.bricht].forEach(stand.merke);
    // Manche kommen erst durch ein Ereignis ins Haus.
    if (stand.personen[v.person] == null) {
      final auftritt = stand.kapitel.ereignisse.where((e) => e.personen[v.person] != null).firstOrNull;
      if (auftritt == null) return _notiz('${v.person} ist nie da, kein Verhör');
      stand.merke('ereignis:${auftritt.id}');
    }
    // Was dadurch geschieht, soll vorbei sein, bevor das Verhör beginnt.
    for (var i = 0; i < 6 && stand.anstehend != null; i++) {
      karte.versetze(stand.personen[v.person]!);
      karte.onZiel(person: v.person);
      await _warten(1500);
      await _liesAus();
    }
    await _liesAus();
    karte.versetze(stand.personen[v.person]!);
    karte.onZiel(person: v.person);
    await _warten(1500);
    await _liesAus(schliessen: false);
    if (!await _tippen(find.byIcon(Icons.gavel_rounded), 'zur Rede stellen')) throw StateError('Kein Verhör mit ${v.person}');
    bool weiter(int nr) => stand.weiss('verhoer:${v.id}') || stand.verhoerStand(v).runde > nr;
    for (var (nr, zug) = (0, 0); nr < v.runden.length; zug++) {
      if (zug > v.runden.length + 3) throw StateError('Der Beweis kommt nicht an');
      final r = v.runden[nr];
      await _liesAus(schliessen: false);
      final satz = r.behauptungen.indexWhere((b) => b.bricht.isNotEmpty), beweis = r.behauptungen[satz].bricht.firstWhere(stand.weiss);
      final hand = find.descendant(of: find.byType(Beweishand), matching: find.byType(Scrollable));
      // Auf langsamen Geräten kommt die Szene davor erst, wenn das Lesen schon vorbei schien.
      for (var i = 0; i < 40 && hand.evaluate().isEmpty && !weiter(nr); i++) {
        await _liesAus(schliessen: false);
      }
      if (!weiter(nr)) await _bis(hand, 'Die Hand im Verhör');
      // Zählt der letzte Beweis erst jetzt, liegt gleich die nächste Szene über dem Tisch.
      await _warten(400);
      if (weiter(nr) || hand.evaluate().isEmpty) {
        if (weiter(nr)) nr++;
        continue;
      }
      final blatt = _hand.state<ScrollableState>(hand.first).position;
      final ziel = find.byKey(ValueKey('karte-$beweis'));
      // Ein Bild kann auf dem Emulator eine halbe Sekunde brauchen; erst danach liegen die Karten da.
      for (var wo = 0.0; ; wo += 100) {
        blatt.jumpTo(math.min(wo, blatt.maxScrollExtent));
        await WidgetsBinding.instance.endOfFrame;
        await _warten(60);
        if (ziel.evaluate().isNotEmpty) break;
        if (wo >= blatt.maxScrollExtent) throw StateError('Der Beweis $beweis liegt nicht in der Hand');
      }
      await Scrollable.ensureVisible(ziel.evaluate().first, alignment: 0.5);
      await _warten(200);
      final von = _hand.getTopLeft(ziel) + const Offset(40, 24), nach = _hand.getCenter(find.byKey(ValueKey('satz-$satz')));
      final finger = await _hand.startGesture(von);
      for (var i = 1; i <= 16; i++) {
        final t = i / 16;
        await finger.moveTo(Offset(von.dx + (nach.dx - von.dx) * t * t, von.dy + (nach.dy - von.dy) * t));
        await _warten(24);
      }
      await _warten(300);
      if (nr == 0) await _bild('kapitel-verhoer');
      await finger.up();
      // Auf langsamen Geräten zählt der Beweis erst Sekunden später.
      for (var i = 0; i < 16 && !weiter(nr); i++) {
        await _warten(400);
      }
      await _warten(1200);
      _notiz('Verhör, Runde ${nr + 1}: ${stand.verhoerStand(v)}');
      if (weiter(nr)) nr++;
    }
    if (!stand.weiss('verhoer:${v.id}')) throw StateError('Das Verhör ist nicht zu Ende');
    await _liesAus();
  }

  /// Eine Datei bauen und dem System übergeben: Speichern-Dialog auf Android, Teilen-Fenster auf iOS.
  Future<void> _datei() async {
    if (!await _tippen(find.byTooltip(_l.detektei_druck_pdfs), 'PDFs') && !await _tippen(_knopf(_l.detektei_druck_pdfs), 'PDFs')) throw StateError('Keine PDFs in der Detektei');
    await _warten(3000);
    await _bild('pdfs');
    if (!await _tippen(_knopf(_l.detektei_druck_vorbereiten), 'Druckmappe vorbereiten')) throw StateError('Druckmappe lässt sich nicht vorbereiten');
    for (var i = 0; i < 60 && find.byType(DateiKnopf).evaluate().isEmpty; i++) {
      await _warten(500);
    }
    await _bild('druckmappe');
    if (!await _tippen(find.byType(DateiKnopf), 'erste Datei')) throw StateError('Keine Datei auf der Seite');
    final laden = find.byWidgetPredicate((w) => w is MKnopf && w.onPressed != null && w.text.startsWith(_l.druck_datei_laden_kurz));
    for (var i = 0; i < 120 && laden.evaluate().isEmpty && find.byIcon(Icons.hourglass_top_rounded).evaluate().isNotEmpty; i++) {
      await _warten(500);
    }
    await _tippen(laden, 'Herunterladen');
    await _warten(6000);
    await _bild('datei');
  }
}
