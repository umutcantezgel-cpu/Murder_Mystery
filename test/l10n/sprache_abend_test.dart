// Ein ganzer Abend je Akte auf Englisch, Bildschirm für Bildschirm: Kein sichtbarer Text ist noch
// deutsch. Das findet auch Texte, die fest im Code stehen und in keiner Tafel fehlen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/ersthinweis.dart';
import 'package:mordakte/party/party_seite.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/skript.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';
import 'package:provider/provider.dart';

/// Häufige deutsche Wörter, die es im Englischen nicht gibt, Umlaute und deutsche Anführungszeichen.
final _deutsch = RegExp(
  r'\b(der|das|und|ist|nicht|eine?[nmrs]?|mit|von|du|ihr|auf|wird|sich|dem|den|des|im|zu[mr]?|bei|aus|nach|noch|wer|wo|wie|keine?|oder'
  r'|deine?|meine?|sie|er|ich|wir|haben|sind|als|auch|nur|schon|mehr|hier|dann|Runde|Uhr|Karte|Weiter|Zeit|Spur|Frage)\b|[äöüßÄÖÜ]|„',
);

final List<String> _eigennamen =
    ((jsonDecode(File('content/sprachen/felder.json').readAsStringSync()) as Map<String, Object?>)['eigennamen']! as List).cast<String>();

Iterable<String> _sichtbar(WidgetTester t) sync* {
  for (final w in t.allWidgets) {
    if (w is RichText) yield w.text.toPlainText(includeSemanticsLabels: false);
    if (w is Tooltip) yield w.message ?? '';
    if (w is Semantics) yield* [w.properties.label, w.properties.hint, w.properties.value, w.properties.tooltip].nonNulls;
  }
}

/// Ein Schritt weiter; `false` am Ende des Abends.
bool _schritt(PartySitzung s) {
  switch (s.phase) {
    case PartyPhase.intro when s.einstimmung != null:
      s.einstimmungWeiter();
    case PartyPhase.intro || PartyPhase.ende when s.rundgang != null:
      s.rundgangWeiter();
    case PartyPhase.ende:
      return false;
    case PartyPhase.gespraeche:
      for (final g in s.soloGespraeche) {
        s.soloGespraechGelesen(g.id);
      }
      PartySkript.befragungenErledigen(s);
      s.weiter();
    case PartyPhase.entscheidungen when s.zug != null:
      final z = s.zug!;
      switch (z.phase) {
        case RundenZugPhase.aktion:
          s.aktionFertig(z.aktion);
        case RundenZugPhase.wurf:
          s.wuerfeln();
        case RundenZugPhase.tischruf:
          s.tischruf(Tischruf.umweg);
        case RundenZugPhase.fund:
          s.fundGelesen();
      }
    case PartyPhase.entscheidungen when s.laufendeEntscheidung != null:
      s.schlageVor(s.laufendeEntscheidung!.richtig[s.spiel.pfad]!);
      s.bestaetigen();
    case PartyPhase.gruppenwahl when s.offeneWaehler.isNotEmpty:
      final wer = s.offeneWaehler.first;
      s.zeigeVerdeckt(wer);
      s.stimme(wer, kooperativ: true);
    case PartyPhase.anklage when s.angeklagt == null:
      s.anklagen(s.spiel.pfad);
    default:
      s.weiter();
  }
  return true;
}

void main() {
  for (final (akte, solo) in [
    for (final a in ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball']) (a, true),
    ('schlosskeller', false),
    ('siegel', false),
  ]) {
    testWidgets('$akte, ${solo ? 'allein' : 'am Tisch'}: kein deutsches Wort', (t) async {
      sprache.value = 'en';
      addTearDown(() => sprache.value = 'de');
      // Hoch genug, damit auch lange Listen ganz gebaut werden.
      t.view.physicalSize = const Size(500, 7000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final daten = (await t.runAsync(() => PartyDaten.laden(rootBundle, fall: akte)))!;
      final stand = MetaStore.memory()..setzeHinweise(true);
      final s = PartySitzung(daten, wuerfel: const FesterWuerfel.neutral())
        ..zurEinrichtung()
        ..einrichten(
          rollen: 6,
          detektiv: 'w',
          solo: solo,
          code: FallCode.fuerPfad(daten.kanon.pfade.first, daten.kanon.pfade).code,
          fassung: daten.hat('langfassung') ? Abendfassung.lang : Abendfassung.kurz,
          einstimmung: daten.einstimmung != null,
          einfluss: solo && daten.einfluss != null,
        );
      await t.pumpWidget(ChangeNotifierProvider<MetaStore>.value(
        value: stand,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: const [
            L.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, kind) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: kind!),
          home: ErsthinweisBereich(stand: stand, child: Scaffold(body: ListenableBuilder(listenable: s, builder: (_, _) => bildschirm(s)))),
        ),
      ));
      final deutsch = <String>{};
      for (var i = 0; i < 300; i++) {
        await t.pump(const Duration(milliseconds: 900));
        for (final text in _sichtbar(t)) {
          final rest = _eigennamen.fold(text, (r, name) => r.replaceAll(name, ''));
          if (_deutsch.hasMatch(rest)) deutsch.add('${s.phase.name}: $text');
        }
        if (!_schritt(s)) break;
      }
      expect(s.phase, PartyPhase.ende);
      expect(deutsch, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
