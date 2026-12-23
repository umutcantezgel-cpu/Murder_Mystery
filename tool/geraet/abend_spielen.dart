// Spielt in der echten App einen ganzen Abend, so wie jemand, der sie zum ersten Mal öffnet: Name eintragen,
// Schlosskeller wählen, „Sofort ermitteln“, Befragungen, Würfel, Karte, Anklage, Auflösung und zurück in die Detektei.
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

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/befragen.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/main.dart' as app;
import 'package:mordakte/party/bildschirme/befragung.dart';
import 'package:mordakte/party/datei_knopf.dart';
import 'package:mordakte/party/gespraechsbuehne.dart' show Antwortbalken;
import 'package:mordakte/party/personenkachel.dart';
import 'package:mordakte/stil/stil.dart';

const _akte = 'content/party/schlosskeller';
const _port = 8777;

Future<void> main() async {
  final spieler = _Spieler();
  await spieler.oeffnen();
  await app.main();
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
      await _abend();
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
      ('plakate', () => gewaehlt ? _nichts : find.byKey(const ValueKey('plakat-schlosskeller')), () async => gewaehlt = true),
      ('rollen', () => _knopf(_text('ui.rollen.weiter')), null),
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
      ('befragung-antwort', () => find.byType(VerhoerSzene).evaluate().isEmpty ? _nichts : _knopf(_text('ui.allgemein.zurueck')), null),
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
      ('karte-frage', () => _knopf(_text('ui.karte.ja')), null),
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
      ('anklage', () => _knopf(_text('ui.anklage.anklagen')), null),
      ('weiter', () => _knopf(_text('ui.allgemein.weiter')), null),
      ('verdaechtige', () => find.text(_text('ui.anklage.hinweis')).evaluate().isEmpty ? _nichts : _kachel('anklage-', (k) => !k.gewaehlt), null),
    ];
    var ruhe = Stopwatch()..start();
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
    await _datei();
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
