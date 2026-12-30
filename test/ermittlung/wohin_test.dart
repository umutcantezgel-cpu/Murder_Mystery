// ignore_for_file: invalid_use_of_protected_member
// Zeichen in der Welt eines Kapitels: Golden und mit Pfeil ist nur, was das Ziel oben beim
// Namen nennt. Alles andere bleibt klein, und verraten wird nichts.
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/weiter.dart';
import 'package:mordakte/ermittlung/wohin.dart';
import 'package:mordakte/ermittlung/zuege.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/mordakte_game.dart';

void main() {
  test('„Zeig die Quittungen herum“: Zeichen an allen, die sie noch nicht kennen, und die Quittungen liegen vorn', () {
    ErmittlungsStand stand(String ziel) {
      final s = ErmittlungsStand(
        Kapitel({
          'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
          'start': 'a',
          'personen': {'hannes': [1, 1], 'jutta': [2, 2]},
          'fakten': [{'id': 'q', 'titel': 'Acht Quittungen', 'text': 'Q', 'art': 'ding'}, {'id': 's', 'titel': 'Ein Schuh', 'text': 'S', 'art': 'ding'}],
          'gespraeche': [
            {'person': 'hannes', 'gruss': ['Na?'], 'reaktionen': [{'fakt': 'q', 'zeilen': ['Oh.'], 'gibt': ['m_hannes']}], 'nichts': ['Hm.']},
            {'person': 'jutta', 'gruss': ['Ja?'], 'nichts': ['Nein.']},
          ],
          'ziele': [{'id': 'z', 'text': ziel, 'hilfen': ['H'], 'fertig': ['m_hannes']}],
        }),
        gemeinsam: const {'q', 's'},
        mitgebracht: const {},
      )
        ..merke('q')
        ..merke('s');
      return s;
    }

    final s = stand('Zeig die Quittungen herum.');
    expect([for (final p in ['hannes', 'jutta']) sollSehen(s, p)?.id], ['q', 'q'], reason: 'wer etwas weiß, zeigt sich erst beim Hinlegen');
    expect(wohin(s, (p) => p).personen, {'hannes', 'jutta'});
    s.zeige('jutta', 'q');
    expect(sollSehen(s, 'jutta'), isNull);
    expect(wohin(s, (p) => p).personen, {'hannes'});
    // Zwei Dinge im Ziel: Herumgezeigt wird das, was nach „zeig“ kommt.
    expect(zuZeigen(stand('Der Schuh. Sieh ihn dir an, und zeig die Quittungen den anderen.')).was.map((f) => f.id), ['q']);
    expect(zuZeigen(stand('Hier sind die Quittungen. Zeig sie herum.')).was.map((f) => f.id), ['q']);
    expect(sollSehen(stand('Swantje will dir etwas zeigen.'), 'hannes'), isNull);
    expect(sollSehen(stand('Sprich über die Quittungen.'), 'hannes'), isNull);
  });

  testWidgets('Am Anfang der Geschichte weist nur ein Zeichen den Weg: der eigene Schreibtisch', (t) async {
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
    expect(karte.wahlZiele.genannt, isTrue);
    expect(karte.wahlZiele.gold, {'dein_schreibtisch'});
    expect(karte.wahl.length, greaterThan(4), reason: 'Der Rest bleibt zu sehen, nur kleiner');

    final game = MordakteGame(session: karte);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    Future<void> warte() async {
      for (var i = 0; i < 500; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    // Aus dem Treppenhaus ist der Schreibtisch nicht zu sehen: Ein Pfeil weist hin, sonst keiner.
    final bueste = karte.platz(s.stellen.firstWhere((x) => x.id == 'bueste').platz)!;
    karte.stelleDetektiv(bueste.$1, bueste.$2);
    await warte();
    expect(game.wegweiser.map((w) => w.id), ['dein_schreibtisch']);

    await t.pumpWidget(const SizedBox());
    await karte.dispose();
    s.dispose();
  });

  testWidgets('Ist nichts in Reichweite, führt dieselbe Taste zum goldenen Ziel und tut dort, was zu tun ist', (t) async {
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: {'m_vorspann'}, mitgebracht: g.mitgebracht);
    final erreicht = <String?>[];
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) => erreicht.add(stelle?.id));
    final game = MordakteGame(session: karte);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    Future<void> warte(int bilder) async {
      for (var i = 0; i < bilder; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    await warte(120);
    // Ist an einem Ort alles getan, macht er dem Ziel Platz, bis man einen Schritt tut.
    final bueste = s.stellen.firstWhere((x) => x.id == 'bueste');
    final (bx, by) = karte.platz(bueste.platz)!;
    karte.stelleDetektiv(bx, by);
    await warte(80);
    expect(game.target.value?.id, 'bueste');
    game.triggerAction();
    s.untersuche(bueste);
    for (final h in s.handgriffe(bueste)) {
      s.greife(bueste, h);
    }
    await warte(100);
    expect((game.target.value, game.zumZiel.value), (null, 'dein_schreibtisch'));
    expect(erreicht, ['bueste']);
    erreicht.clear();

    // Irgendwo im Haus, wo gerade nichts zu tun ist.
    final feld = karte.scenario!.map;
    suche:
    for (var y = 0; y < feld.height; y++) {
      for (var x = 0; x < feld.width; x++) {
        if (feld.roomAt(x, y) == null) continue;
        karte.stelleDetektiv(x + 0.5, y + 0.5);
        await warte(80);
        if (game.zumZiel.value != null) break suche;
      }
    }
    expect(game.target.value, isNull);
    expect(game.zumZiel.value, 'dein_schreibtisch');
    game.triggerAction();
    await warte(2);
    expect(game.zumZiel.value, isNull, reason: 'Unterwegs steht das Angebot nicht mehr da');
    for (var i = 0; i < 60 && erreicht.isEmpty; i++) {
      await warte(30);
    }
    expect(erreicht, ['dein_schreibtisch']);
    await t.pumpWidget(const SizedBox());
    await karte.dispose();
    s.dispose();
  });

  testWidgets('Lampen, die das Ziel braucht, tragen ein Zeichen, und wer es antippt, geht hin und löscht sie', (t) async {
    for (final (kapitel, anzahl) in [('ravensmoor_06', 4), ('sendeschluss_09', 1)]) {
      final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {})))!;
      final stand = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
      while (stand.ziele.where((z) => !stand.erreicht(z)).firstOrNull?.id != 'z_dunkel') {
        (weiter(stand) ?? zuege(stand, {}).first).tu();
      }
      final karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {}, onDing: (_) {});
      expect(karte.wegzeichen.length, anzahl, reason: kapitel);
      expect(karte.wahlZiele.genannt, isTrue);
      final game = MordakteGame(session: karte);
      await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
      Future<void> warte(int bilder) async {
        for (var i = 0; i < bilder; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
      }

      await warte(400);
      for (var n = anzahl; n > 0; n--) {
        final z = karte.wegzeichen.first;
        // Ist es nicht im Bild, weist ein Pfeil am Rand hin; beides lässt sich antippen.
        final mitte = game.wegweiser.where((w) => w.id == z.id).firstOrNull?.mitte ?? game.wahlZeichen.firstWhere((w) => w.id == z.id).mitte;
        expect(game.tippen(mitte), isTrue, reason: '$kapitel ${z.id}');
        for (var i = 0; i < 40 && karte.wegzeichen.length == n; i++) {
          await warte(50);
        }
        expect(karte.wegzeichen.length, n - 1, reason: '$kapitel ${z.id}');
      }
      await t.pumpWidget(const SizedBox());
      await karte.dispose();
      stand.dispose();
    }
  });

  testWidgets('Kein Zeichen eines Möbels liegt auf dem Gesicht von jemandem, der davorsteht', (t) async {
    for (final kapitel in ['geschichte_01', 'geschichte_02', 'ravensmoor_01', 'nachtexpress_03']) {
      final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {})))!;
      final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
      final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
      final game = MordakteGame(session: karte);
      await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
      for (var i = 0; i < 90; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      final leute = {for (final n in karte.figurenAnsicht().npcs) n.id: game.figurPosition(n.id)};
      final eine = game.worldToScreen(0, 0), pixel = (game.worldToScreen(1, 0) - eine).dx / (Iso.toScreen(1, 0) - Iso.toScreen(0, 0)).dx;
      for (final z in game.wahlZeichen.where((z) => !leute.containsKey(z.id))) {
        for (final p in leute.entries) {
          if (p.value case final wo?) {
            final kopf = game.worldToScreen(wo.dx, wo.dy).translate(0, -50 * pixel);
            expect((z.mitte - kopf).distance, greaterThan(16 * pixel), reason: '$kapitel: ${z.id} auf ${p.key}');
          }
        }
      }
      await t.pumpWidget(const SizedBox());
      await karte.dispose();
      s.dispose();
    }
  });

  testWidgets('Nennt das Ziel nichts, weisen höchstens drei Pfeile auf das Nächste, und Namen fallen erst mit der Hilfe', (t) async {
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {})))!;
    final verhoer = g.kapitel.verhoere.first;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: {'m_vorspann', 'f_ausweis', 'ereignis:streit', ...verhoer.wenn}, mitgebracht: g.mitgebracht);
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
    final game = MordakteGame(session: karte);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    for (var i = 0; i < 500; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(s.verhoerMit(verhoer.person), isNotNull);
    expect(karte.wahlZiele.genannt, isFalse, reason: 'Wen man verdächtigen soll, sagt kein Zeichen von selbst');
    // Golden ist, was im selben Raum steht, nicht das ganze Haus.
    expect(karte.wahlZiele.gold, {'tuerschild', 'wartebank', 'garderobe', 'schluesselbrett'});
    expect(karte.wahl.length, greaterThan(4));
    expect(game.wegweiser.length, lessThanOrEqualTo(3));

    final ziel = s.ziele.firstWhere((z) => !s.erreicht(z));
    while (s.mehrHilfe(ziel)) {
      s.hilf(ziel);
    }
    // Die Hilfen nennen das Schlüsselbuch am Empfang, dann Milo und zuletzt Frau Sommerfeld.
    expect(karte.wahlZiele.gold, containsAll({'schluesselbrett', 'milo', 'sommerfeld'}));
    expect(karte.wahlZiele.gold.length, lessThanOrEqualTo(4), reason: '${karte.wahlZiele}');
    await t.pumpWidget(const SizedBox());
    await karte.dispose();
    s.dispose();
  });

  testWidgets('Nennt das Ziel keinen Ort, führt die Taste trotzdem zur nächsten Spur und nicht im Kreis', (t) async {
    // Kapitel 6 im Haus Abendfrieden: „Mach einen Versuch.“ Am Messgerät legte dieselbe Taste immer wieder den Schalter um.
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('abendfrieden_06', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: {'m_vorspann', 'raetsel:r_fehlt', 'stelle:tisch6', 'stelle:platz6', 'raetsel:r_hut', 'af_hut'}, mitgebracht: g.mitgebracht);
    for (final x in s.stellen.where((x) => x.id == 'platz6' || x.id == 'tisch6')) {
      for (final h in s.handgriffe(x)) {
        s.merke('griff:${x.id}.${h.id}');
      }
    }
    final erreicht = <String?>[];
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) => erreicht.add(stelle?.id ?? person));
    final game = MordakteGame(session: karte);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    Future<void> warte(int bilder) async {
      for (var i = 0; i < bilder; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    final (x, y) = karte.platz(s.stellen.firstWhere((x) => x.id == 'platz6').platz)!;
    karte.stelleDetektiv(x, y);
    await warte(100);
    expect(karte.wahlZiele.genannt, isFalse);
    expect(game.target.value?.kind, 'ding', reason: 'Das Messgerät steht vor einem');
    game.triggerAction();
    await warte(100);
    expect(game.target.value, isNull);
    expect(game.zumZiel.value, isNotNull);
    expect(game.freieWahl, isTrue, reason: 'Es heißt „Zur nächsten Spur“ und verspricht kein Ziel');
    game.triggerAction();
    for (var i = 0; i < 60 && erreicht.isEmpty; i++) {
      await warte(30);
    }
    expect(erreicht, hasLength(1));

    // Ist in Sicht alles getan, zeigen sich die Spuren hinter den Türen.
    for (var i = 0; i < 12; i++) {
      for (final p in [...s.personen.keys]) {
        s.themen(p).where((x) => !s.gefragt(x)).forEach(s.frage);
      }
    }
    final alle = {for (final x in s.stellen) if (s.offen(x)) x.id};
    final sichtbar = karte.wahl.keys.toSet();
    expect(sichtbar, isNotEmpty);
    for (final x in s.stellen.where((x) => sichtbar.contains(x.id))) {
      s.merke('stelle:${x.id}');
      for (final h in s.handgriffe(x)) {
        s.merke('griff:${x.id}.${h.id}');
      }
    }
    expect(alle.difference(sichtbar), isNotEmpty, reason: 'Woanders ist noch etwas zu tun');
    expect(karte.wahl, isNotEmpty);
    await t.pumpWidget(const SizedBox());
    await karte.dispose();
    s.dispose();
  });
}
