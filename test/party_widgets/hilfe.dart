// Testhilfe für die Party-Bildschirme (F4): Sitzung aus den Repo-Dateien,
// Rahmen mit MaterialApp. Tests laufen im Repo-Wurzelordner.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show FrameTiming;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' show Finder, WidgetTester, expect, find, findsOneWidget, isTrue;
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';
import 'package:mordakte/game/mordakte_game.dart' show MordakteGame;
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/detektei/akten.dart' show AkteInfo;
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/ebenen_vorschau.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/skript.dart';

import '../schriften.dart';

PartyDaten? _daten;

/// Einmal geladene Daten des Schlosskellers.
PartyDaten get partyDaten => _daten ??= PartyDaten.aus(
      (p) => jsonDecode(File('content/party/schlosskeller/$p').readAsStringSync()) as Map<String, Object?>,
      jsonDecode(File('content/scenarios/ravensmoor.json').readAsStringSync()) as Map<String, dynamic>,
    );

PartyDaten? _langDaten;

/// Der Schlosskeller mit seinem Eintrag in `content/party/akten.json` (Zusätze
/// samt `langfassung`, M7b): Nur damit lässt sich ein langer Abend einrichten.
/// [partyDaten] hat keinen Eintrag und bleibt beim Grundabend.
PartyDaten get langDaten => _langDaten ??= () {
      final akten = jsonDecode(File('content/party/akten.json').readAsStringSync()) as Map<String, Object?>;
      final e = (akten['akten'] as List).cast<Map<String, Object?>>().firstWhere((a) => a['id'] == 'schlosskeller');
      return PartyDaten.aus(
        (p) => jsonDecode(File('content/party/schlosskeller/$p').readAsStringSync()) as Map<String, Object?>,
        jsonDecode(File('content/scenarios/ravensmoor.json').readAsStringSync()) as Map<String, dynamic>,
        akte: AkteInfo(
          id: 'schlosskeller',
          titel: e['titel'] as String,
          untertitel: e['untertitel'] as String,
          ton: e['ton'] as String,
          faehigkeiten: {for (final f in e['faehigkeiten'] as List) f as String},
        ),
      );
    }();

WeltEbenen? _welt;
Map<String, ScenarioDef>? _ebenenSzenarien;

/// Einmal geladene Welt-Ebenen des Schlosskellers (Langfassung, M7a).
WeltEbenen get weltEbenen => _welt ??= WeltEbenen.ausJson(
      jsonDecode(File('content/welt/schlosskeller/langfassung.json').readAsStringSync()) as Map<String, Object?>,
      partyDaten.kanon,
    );

/// Renderer-Szenarien je Ebene, mit welt.json wie in der App.
Map<String, ScenarioDef> get ebenenSzenarien => _ebenenSzenarien ??= partyEbenenSzenarien(
      partyDaten.kanon,
      jsonDecode(File('content/scenarios/ravensmoor.json').readAsStringSync()) as Map<String, dynamic>,
      weltEbenen,
      welt: jsonDecode(File('content/welt/schlosskeller/welt.json').readAsStringSync()) as Map<String, Object?>,
    );

/// Neue Ebenen-Vorschau auf [ebene] (Vorgabe: Morgen im langen Abend, alles offen).
EbenenVorschau ebenenVorschau({String ebene = kellerEbene, WeltLage? lage, (double, double)? at}) =>
    EbenenVorschau(weltEbenen, ebenenSzenarien, ebene: ebene, lage: lage, at: at);
PartyDaten? _mitDiashow;

/// Der Schlosskeller mit seiner Diashow zur Einleitung
/// (`content/welt/schlosskeller/diashow.json`, M4); [partyDaten] hat keine.
PartyDaten get diashowDaten => _mitDiashow ??= PartyDaten.aus(
      (p) => jsonDecode(File('content/party/schlosskeller/$p').readAsStringSync()) as Map<String, Object?>,
      jsonDecode(File('content/scenarios/ravensmoor.json').readAsStringSync()) as Map<String, dynamic>,
      diashow: jsonDecode(File('content/welt/schlosskeller/diashow.json').readAsStringSync()) as Map<String, Object?>,
    );

/// Die Abendzeit der Sitzung folgt der Uhr des Tests: `pump(dauer)` rückt sie
/// vor (Rundenuhr, M4). Ohne sie stünde die Wanduhr still, während der Test pumpt.
void testAbendzeit(WidgetTester t, PartySitzung s) => s.abendzeit = () => t.binding.clock.now().millisecondsSinceEpoch;

final _akten = <String, PartyDaten>{};

/// Einmal geladene Daten einer anderen Akte (fehlende Oberflächentexte aus dem
/// Schlosskeller, Gespräche mit Wahl aus `content/erzaehlung`, wenn vorhanden).
PartyDaten akteDaten(String fall) => _akten[fall] ??= () {
      Map<String, Object?> lies(String ordner, String p) => jsonDecode(File('$ordner/$p').readAsStringSync()) as Map<String, Object?>;
      final erzaehlung = File('content/erzaehlung/$fall/gespraeche.json');
      return PartyDaten.aus(
        (p) => lies('content/party/$fall', p),
        jsonDecode(File('content/scenarios/ravensmoor.json').readAsStringSync()) as Map<String, dynamic>,
        fall: fall,
        basis: (p) => lies('content/party/basis-ui', p),
        erzaehlung: erzaehlung.existsSync() ? jsonDecode(erzaehlung.readAsStringSync()) as Map<String, Object?> : null,
      );
    }();

/// Neue Sitzung, auf Wunsch schon eingerichtet ([rollen] Personen, Pfad [pfad]).
PartySitzung neueSitzung({int? rollen, String pfad = 'ahmet', String detektiv = 'w', bool solo = false,
    String? salz, WuerfelQuelle wuerfel = const FesterWuerfel.neutral(), PartyDaten? daten}) {
  final d = daten ?? partyDaten;
  final s = PartySitzung(d, wuerfel: wuerfel, salz: salz);
  if (rollen != null) s.einrichten(rollen: rollen, detektiv: detektiv, solo: solo, code: FallCode.fuerPfad(pfad, d.kanon.pfade).code);
  return s;
}

/// Spielt bis zur Phase [ziel] vor (Entscheidungen: beste Wahl, Gruppe: alle A).
void spieleBis(PartySitzung s, PartyPhase ziel, {int? runde}) {
  while (s.phase != ziel || (runde != null && s.runde != runde) || (ziel == PartyPhase.entscheidungen && s.zug?.istAuftakt == true)) {
    switch (s.phase) {
      case PartyPhase.titel:
        s.zurEinrichtung();
      case PartyPhase.einrichtung:
        s.einrichten(rollen: 7, detektiv: 'w', code: FallCode.fuerPfad('ahmet', s.kanon.pfade).code);
      case PartyPhase.gespraeche:
        for (final g in s.soloGespraeche) { s.soloGespraechGelesen(g.id); }
        PartySkript.befragungenErledigen(s);
        s.weiter();
      case PartyPhase.entscheidungen:
        if (s.zug != null) {
          spieleZug(s);
          continue;
        }
        final e = s.laufendeEntscheidung;
        if (e == null) {
          s.weiter();
        } else {
          s.schlageVor(e.richtig[s.spiel.pfad]!);
          s.bestaetigen();
          spieleZug(s);
        }
      case PartyPhase.gruppenwahl:
        if (s.offeneWaehler.isEmpty) {
          s.weiter();
        } else {
          final r = s.offeneWaehler.first;
          s.zeigeVerdeckt(r);
          s.stimme(r, kooperativ: true);
        }
      case PartyPhase.anklage:
        if (s.angeklagt == null) s.anklagen(s.spiel.pfad);
        s.weiter();
      // Einstimmung (A-063): Vorgeschichte und Vorstellung vor allem anderen; der Test überspringt sie.
      case PartyPhase.intro when s.einstimmung != null:
        s.einstimmungUeberspringen();
      // Langer Abend (M7b): Das Vorspiel läuft vor der Einleitung; der Test überspringt es.
      case PartyPhase.intro when s.rundgang != null:
        s.rundgangUeberspringen();
      case PartyPhase.ende:
        throw StateError('Phase $ziel nicht erreicht');
      default:
        s.weiter();
    }
  }
}

/// Treiber für Sitzungs-/Widgettests: alle Zugphasen, niemals Würfel abschalten.
/// Der Renderer selbst und seine tatsächlichen Wege werden gesondert geprüft.
void spieleZug(PartySitzung s, {bool lesen = true}) {
  for (var i = 0; i < 12; i++) {
    final z = s.zug;
    if (z == null) { if (s.letzterFund != null && lesen) s.fundGelesen(); return; }
    switch (z.phase) {
      case RundenZugPhase.aktion: s.aktionFertig(z.aktion);
      case RundenZugPhase.wurf: s.wuerfeln();
      case RundenZugPhase.tischruf: s.tischruf(Tischruf.umweg);
      case RundenZugPhase.fund:
        if (lesen) s.fundGelesen();
        return;
    }
  }
  throw StateError('Zug nicht beendet');
}

Finder _taste(Set<String> namen) => find.byWidgetPredicate((w) => w.key is ValueKey<String> && namen.contains((w.key! as ValueKey<String>).value));

/// Lässt Übergänge ablaufen. Die Leute im Bild atmen und blinzeln immer weiter, deshalb kein `pumpAndSettle`.
Future<void> ruhe(WidgetTester t, {int mal = 8}) async {
  for (var i = 0; i < mal; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

/// Tippt [f] an und zeichnet neu; vorher in den Blick geholt.
Future<void> antippen(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await t.pump();
}

/// Lässt den Erzähler, der eine Runde eröffnet, zu Ende sprechen: Danach steht die Seite selbst da.
Future<void> erzaehlerVorbei(WidgetTester t) async {
  for (var i = 0; i < 60; i++) {
    final ende = _taste(const {'tisch-gleich', 'tisch-beginnen', 'solo-beginnen'});
    final f = ende.evaluate().isNotEmpty ? ende : _taste(const {'erzaehler-weiter'});
    if (f.evaluate().isEmpty) return;
    await antippen(t, f);
  }
}

/// Tippt weiter, solange der Erzähler noch Sätze hat; die Seite selbst beginnt dadurch nicht.
Future<void> erzaehlerZuEnde(WidgetTester t) async {
  for (var i = 0; i < 40 && _taste(const {'erzaehler-weiter'}).evaluate().isNotEmpty; i++) {
    await antippen(t, _taste(const {'erzaehler-weiter'}));
  }
}

/// Vor der Anklage spricht der Erzähler; danach stehen die Verdächtigen nebeneinander.
Future<void> zurAnklage(WidgetTester t) async {
  await erzaehlerZuEnde(t);
  final vor = _taste(const {'anklage-vortreten'});
  if (vor.evaluate().isNotEmpty) await antippen(t, vor);
}

/// Die Auflösung geht die Leute einzeln durch; dieser Weg führt gleich zur Übersicht aller.
Future<void> alleAufloesen(WidgetTester t) async {
  final alle = _taste(const {'aufloesung-alle'});
  for (var i = 0; i < 60 && alle.evaluate().isEmpty; i++) {
    await antippen(t, _taste(const {'erzaehler-weiter'}));
  }
  await antippen(t, alle);
}

/// Der Erzähler spricht [texte] nacheinander, je Bild einen, wortgleich.
Future<void> erzaehlerSpricht(WidgetTester t, Iterable<String> texte) async {
  final alle = texte.toList();
  for (final (i, text) in alle.indexed) {
    expect(find.text(text), findsOneWidget, reason: text);
    if (i < alle.length - 1) await antippen(t, _taste(const {'erzaehler-weiter'}));
  }
}

/// Bildschirm in einer MaterialApp mit festem Format (Querformat 1280 × 800).
Widget rahmen(Widget kind) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      locale: const Locale('de'),
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      home: Scaffold(body: kind),
    );

/// Die Symbole aus dem Flutter-Paket; ohne sie stehen in Bildern leere Kästchen.
Future<void> echteSymbole() async {
  final datei = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!datei.existsSync()) return;
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(datei.readAsBytesSync())))).load();
}

/// Lädt die echten Schriften der App (statt der Testschrift Ahem), damit Breiten
/// und Bilder wie auf dem Gerät ausfallen. Einmal je Testdatei in `setUpAll`.
Future<void> echteSchriften() => ladeSchriften();

/// Im Browser ([Schonung.an]) entsteht ein Ort in Schritten, der nächste kommt erst, wenn ein fertiges
/// Bild gemeldet ist. Meldet so lange welche, bis der Ort steht.
Future<void> bisDerOrtSteht(WidgetTester t, MordakteGame Function() spiel) async {
  for (var i = 0; i < 400 && !spiel().bereit.value; i++) {
    final jetzt = t.binding.currentSystemFrameTimeStamp.inMicroseconds;
    t.binding.platformDispatcher.onReportTimings!([
      FrameTiming(vsyncStart: jetzt, buildStart: jetzt, buildFinish: jetzt, rasterStart: jetzt, rasterFinish: jetzt + 50000, rasterFinishWallTime: jetzt + 50000),
    ]);
    await t.pump(const Duration(milliseconds: 17));
  }
  expect(spiel().bereit.value, isTrue);
}
