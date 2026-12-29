import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/kanal.dart';
import 'package:mordakte/altstadt/leben.dart';
import 'package:mordakte/altstadt/notizbuch.dart';
import 'package:mordakte/altstadt/seite.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'hilfe.dart';
import 'seiten.dart';

/// Hört bis zum Ende zu und nimmt immer die erste Antwort.
void _hoereZu(Gespraech? g) {
  for (var n = 0; g != null && n < 20; n++) {
    g = g.antworten.isEmpty ? null : g.antworten.first.wahl();
  }
}

void main() {
  setUpAll(echteSchriften);
  final stadt = stadtInhalt();

  test('Von der ersten Leine bis zum eisernen Kasten', () {
    final b = neuesLeben(stadt), k = b.kanal!, s = b.stand.kanal;
    final briefe = <String>[], stufen = <String>[];
    var wuerfe = 0;
    expect(b.laternenstufe, -1);
    for (; !b.kanalLeer && b.stand.tag < 12; b.bleibSitzen()) {
      for (var stelle = 0; stelle < k.stellen.length && !b.kanalLeer; stelle++) {
        expect(b.ruhtStelle(stelle), isFalse);
        final w = b.wirf(stelle, titel: '', auftrag: ''), szene = (w.szene['funde']! as List).cast<Map>();
        expect(szene, hasLength(5));
        for (final (i, f) in szene.indexed) {
          expect(f['text'], isNotEmpty);
          expect(f['x'], inInclusiveRange(4, 96));
          if (i > 0) expect((f['x'] as num) - (szene[i - 1]['x'] as num), greaterThan(4), reason: 'nichts liegt übereinander');
        }
        expect(jsonEncode(b.wirf(stelle, titel: '', auftrag: '').szene), jsonEncode(w.szene), reason: 'Wer hinausgeht und wiederkommt, sieht dasselbe');
        final f = b.verbuche(w, const [0, 1, 2, 3, 4]);
        expect(f.funde.length + f.schrott.length, 5);
        briefe.addAll([?f.post]);
        stufen.addAll([?f.stufe]);
        wuerfe++;
        expect(b.ruhtStelle(stelle), isTrue);
        expect(Stadtstand.ausJson((jsonDecode(jsonEncode(b.stand.toJson())) as Map).cast()).kanal.toJson(), s.toJson());
      }
      // Was jemandem fehlt, geht zurück, sobald er da ist.
      for (final id in [...b.stand.tasche.where(k.funde.containsKey)]) {
        final x = k.funde[id]!.sache!;
        if (b.planVon(x.besitzer) == null) continue;
        final zeigen = b.sprich(x.besitzer)!.antworten.singleWhere((a) => a.text == 'zeigen').wahl()!;
        _hoereZu(zeigen.antworten.firstWhere((a) => a.text == x.name).wahl());
        expect(b.stand.zurueck, contains(id));
        if (id == Kanal.platte) stufen.add(k.laterne[b.laternenstufe].text);
      }
    }
    expect(b.kanalLeer, isTrue, reason: 'nach $wuerfe Würfen an ${b.stand.tag} Tagen');
    expect(s.gefunden.length, 51);
    expect(s.gefunden.last, Kanal.kasten);
    expect(briefe, [for (final p in k.verein) p.text], reason: 'Jeder Brief kommt genau einmal, der Reihe nach');
    expect(stufen.last, k.laterne.last.text, reason: 'Aus dem Schrott ist die Laterne geworden (${s.schrott} Stück)');
    expect(b.stand.tasche, contains(k.protokoll.id));
    expect(b.stand.kleider, contains(k.kleid.id));
    expect(b.kassettenblatt.zeilen.length, k.blatt.length + 1);
  });

  test('Jeder Fund mit Besitzer findet nach Hause, Deutsch und Englisch passen zusammen', () {
    final b = neuesLeben(stadt), k = b.kanal!;
    final meins = [for (final f in k.funde.values) if (f.sache != null) f];
    b.stand.tasche.addAll([for (final f in meins) f.id]);
    for (; b.stand.tasche.any(k.funde.containsKey) && b.stand.tag < 20; b.bleibSitzen()) {
      for (final id in [...b.stand.tasche.where(k.funde.containsKey)]) {
        final x = k.funde[id]!.sache!;
        if (b.planVon(x.besitzer) == null) continue;
        final zeigen = b.sprich(x.besitzer)!.antworten.singleWhere((a) => a.text == 'zeigen').wahl()!;
        _hoereZu(zeigen.antworten.firstWhere((a) => a.text == x.name).wahl());
      }
    }
    expect(b.stand.zurueck, containsAll([for (final f in meins) f.id]));
    final en = Kanal((jsonDecode(File('content/altstadt/en/kanal.json').readAsStringSync()) as Map).cast());
    expect(en.funde.keys, k.funde.keys);
    expect([for (final s in en.schrott) (s.was, s.texte.length)], [for (final s in k.schrott) (s.was, s.texte.length)]);
    expect([for (final p in en.verein) p.ab], [for (final p in k.verein) p.ab]);
    for (final f in k.funde.values) {
      expect(en.funde[f.id]!.text, isNot(f.text));
    }
  });

  test('Alte Stände kennen den Kanal noch nicht und laden trotzdem', () {
    final alt = Stadtstand().toJson()..remove('kanal');
    expect(Stadtstand.ausJson((jsonDecode(jsonEncode(alt)) as Map).cast()).kanal.gefunden, isEmpty);
  });

  testWidgets('An der Leine: nur mit Tasten angeln, einholen, und das Wasser braucht Ruhe', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final p = await Altstadtprobe.oeffne(t, tastatur: true);
    await p.hinaus();
    final stand = p.seite.leben!.stand;
    p.seite.angle(0);
    await p.warte();
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await p.warteAuf(find.byType(HandgriffSzene));
    await p.warte(10);
    Future<void> halte(LogicalKeyboardKey k, int bilder) async {
      await t.sendKeyDownEvent(k);
      for (var i = 0; i < bilder; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.sendKeyUpEvent(k);
      await t.pump(const Duration(milliseconds: 16));
    }

    // Hinunter, einmal über den ganzen Grund und wieder hinauf: Unterwegs bleibt etwas hängen.
    await halte(LogicalKeyboardKey.arrowLeft, 70);
    await halte(LogicalKeyboardKey.arrowDown, 110);
    await halte(LogicalKeyboardKey.arrowRight, 130);
    await halte(LogicalKeyboardKey.arrowUp, 420);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await p.warte();
    expect(p.seite.auflage, Auflagenart.fang, reason: 'Wer früher geht, behält, was oben ist');
    expect(stand.kanal.gefunden.length + stand.kanal.schrott, greaterThan(0));
    var briefe = find.byType(Vereinspost).evaluate().length;
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await p.warte();
    expect(p.seite.auflage, Auflagenart.keine);

    // Dieselbe Stelle ruht jetzt, die nächste nicht.
    p.seite.angle(0);
    await p.warte();
    expect(find.byKey(const ValueKey('ansehen-mehr')), findsNothing);
    p.seite.angle(1);
    await p.tippe('ansehen-mehr');
    p.seite.fange({0, 1, 2, 3, 4});
    await p.warte();
    briefe += find.byType(Vereinspost).evaluate().length;
    expect(briefe, 1, reason: 'Zum ersten Fund schreibt der Angelverein, danach erst wieder zum achten');
    await p.tippe('fang-weiter');
    expect(p.meta.altstadt!['kanal'], stand.kanal.toJson());
    await p.schliesse();
  });
}
