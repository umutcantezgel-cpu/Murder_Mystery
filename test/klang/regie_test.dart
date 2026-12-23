import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase, RundgangTeil;
import 'package:mordakte_klang/mordakte_klang.dart' show musikMitSpannung;

void main() {
  test('Zu jeder Lage gibt es die Dateien: Musik, Spannungsspur, Atmosphäre, Einsatz', () {
    bool da(String name) => File('assets/klang/musik/$name.ogg').existsSync();
    expect(akteKlang.keys.toSet(), musikMitSpannung);
    for (final akte in [...akteKlang.keys, 'noch_ohne_musik']) {
      AbendLage? vorher;
      for (final ende in ['ende_meister', 'ende_teilerfolg', 'ende_justizirrtum', 'ende_eskalation']) {
        for (final phase in PartyPhase.values) {
          final lage = AbendLage(akte: akte, phase: phase, runde: 2, ende: phase.index >= PartyPhase.aufloesung.index ? ende : null);
          final b = klangbildFuer(lage);
          expect(da('musik_${b.musik}'), isTrue, reason: '$akte $phase');
          if (b.zweispurig) expect(da('musik_${b.musik}_spannung'), isTrue, reason: akte);
          expect(da(b.atmosphaere!), isTrue, reason: '$akte $phase');
          final s = stichFuer(vorher, lage);
          if (s != null) expect(da(s), isTrue, reason: s);
          vorher = lage;
        }
      }
    }
  });

  test('Die Spannung steigt mit den Runden, unter Gesprächen bleibt es leise', () {
    double spannung(int runde) => klangbildFuer(AbendLage(akte: 'ravensmoor', phase: PartyPhase.entscheidungen, runde: runde)).spannung;
    expect(spannung(1), lessThan(spannung(2)));
    expect(spannung(2), lessThan(spannung(3)));
    final reden = klangbildFuer(const AbendLage(akte: 'ravensmoor', phase: PartyPhase.gespraeche, runde: 3));
    final waehlen = klangbildFuer(const AbendLage(akte: 'ravensmoor', phase: PartyPhase.entscheidungen, runde: 3));
    expect(reden.pegel, lessThan(waehlen.pegel));
    expect(reden.musik, 'ravensmoor_ruhig');
  });

  test('Der Schlussakkord folgt dem Ende, vorher verrät die Musik nichts', () {
    AbendLage bei(PartyPhase p, [String? ende]) => AbendLage(akte: 'gewoelbe', phase: p, runde: 3, ende: ende);
    expect(klangbildFuer(bei(PartyPhase.aufloesung, 'ende_meister')).musik, 'aufloesung');
    expect(klangbildFuer(bei(PartyPhase.aufloesung, 'ende_justizirrtum')).musik, 'aufloesung_dunkel');
    expect(stichFuer(bei(PartyPhase.finale), bei(PartyPhase.aufloesung, 'ende_eskalation')), 'ende_eskalation');
    expect(stichFuer(bei(PartyPhase.anklage), bei(PartyPhase.finale)), 'stich_enthuellung');
  });

  test('Langer Abend: Der Auftakt wartet auf die Einleitung, am Morgen singen Vögel', () {
    AbendLage bei(PartyPhase p, {RundgangTeil? teil, String? ende}) => AbendLage(akte: 'schlosskeller', phase: p, runde: 3, teil: teil, ende: ende);
    final vorspiel = bei(PartyPhase.intro, teil: RundgangTeil.vorspiel);
    expect(stichFuer(bei(PartyPhase.rollen), vorspiel), isNull);
    expect(stichFuer(vorspiel, bei(PartyPhase.intro)), 'stich_auftakt');
    final morgen = klangbildFuer(bei(PartyPhase.ende, teil: RundgangTeil.morgen, ende: 'ende_eskalation'));
    expect(morgen.musik, 'aufloesung_dunkel');
    expect(File('assets/klang/musik/${morgen.atmosphaere}.ogg').existsSync(), isTrue);
    expect(klangbildFuer(bei(PartyPhase.ende, ende: 'ende_eskalation')).atmosphaere, isNot(morgen.atmosphaere));
  });

  testWidgets('Wer eine Akte aufschlägt, hört ihre Musik; danach wieder die Titelmusik', (tester) async {
    final r = Musikregie.instanz;
    await tester.pumpWidget(const AktenMusik(akte: 'ravensmoor', child: SizedBox()));
    expect(r.bild.musik, isNot('ravensmoor'), reason: 'erst nach einem Augenblick');
    await tester.pump(const Duration(milliseconds: 600));
    expect(r.bild.musik, 'ravensmoor');
    expect(r.bild.spannung, 0);
    await tester.pumpWidget(const AktenMusik(akte: 'siegel', child: SizedBox()));
    await tester.pump(const Duration(milliseconds: 600));
    expect(r.bild.musik, 'siegel');
    await tester.pumpWidget(const SizedBox());
    expect(r.bild.musik, 'detektei');

    // Eine aufgelegte Platte bleibt liegen.
    r.auflegen('nachtexpress');
    await tester.pumpWidget(const AktenMusik(akte: 'siegel', child: SizedBox()));
    await tester.pump(const Duration(milliseconds: 600));
    expect(r.bild.musik, 'nachtexpress');
    await tester.pumpWidget(const SizedBox());
    r.auflegen(null);

    // Ein Gastgerät schweigt auch danach.
    final gast = Object();
    r.gast(gast);
    r.verlassen(gast);
    await tester.pumpWidget(const AktenMusik(akte: 'siegel', child: SizedBox()));
    await tester.pump(const Duration(milliseconds: 600));
    expect(r.bild.musik, isNull);

    // Wer nicht mit am Tisch sitzt, lässt die Musik des Abends hier laufen.
    addTearDown(() => r.gastHoert.value = false);
    const anklage = AbendLage(akte: 'siegel', phase: PartyPhase.anklage);
    r.gast(gast, anklage);
    expect(r.bild.musik, isNull);
    r.gastHoert.value = true;
    r.gast(gast, anklage);
    expect(r.bild.musik, 'anklage');
    r.gastHoert.value = false;
    r.gast(gast, anklage);
    expect(r.bild.musik, isNull);
  });

  test('Der Fall des Tages klingt nach seinem Ort, danach wieder nach der Detektei', () {
    final r = Musikregie.instanz, seite = Object();
    expect({for (final a in kurzfallOrt.values) 'assets/klang/musik/$a.ogg'}.every((f) => File(f).existsSync()), isTrue);
    r
      ..beginnen()
      ..kurzfall(seite, 'trockener-mantel');
    expect((r.bild.musik, r.bild.atmosphaere), (klangDetektei.musik, 'atmo_regen'));
    r.kurzfall(seite, 'neuer-fall');
    expect(r.bild.atmosphaere, klangDetektei.atmosphaere);
    r.verlassen(seite);
    expect(r.bild, same(klangDetektei));
  });

  test('Der Erzähler sagt fünf Minuten, eine Minute und das Ende an, sonst nichts', () {
    final gesagt = [for (var s = 1200; s > 0; s--) ?zeitansageFuer(s, s - 1)];
    expect(gesagt, ['fuenf', 'eine', 'um']);
    // Eine verschluckte Sekunde macht nichts, eine neu gestellte Uhr schweigt.
    expect(zeitansageFuer(302, 299), 'fuenf');
    expect(zeitansageFuer(1200, 300), isNull);
    expect(zeitansageFuer(0, 1200), isNull);
    expect(zeitansageFuer(59, 359), isNull);
    for (final sprache in Aufnahmen.ansageSprachen) {
      Aufnahmen.instanz.sprache = sprache;
      for (final name in ['tonprobe', for (final a in gesagt) ...['${a}1', '${a}2']]) {
        expect(File(Aufnahmen.instanz.ansage(name)!).existsSync(), isTrue, reason: '$name $sprache');
      }
    }
    Aufnahmen.instanz.sprache = 'de';
  });
}
