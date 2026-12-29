import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/faelle.dart';
import 'package:mordakte/altstadt/fallblatt.dart';
import 'package:mordakte/altstadt/karte.dart';
import 'package:mordakte/altstadt/seite.dart';
import 'package:mordakte/altstadt/stand.dart';

import '../party_widgets/hilfe.dart';
import 'hilfe.dart';
import 'seiten.dart';

void main() {
  setUpAll(echteSchriften);

  void groesse(WidgetTester t, Size s) {
    t.view.physicalSize = s;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('Am PC geht man von einem Schild einfach weiter, ohne einen Knopf zu suchen', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t);
    await p.hinaus();
    p.seite.karte!.onTat(Ansehen(p.seite.leben!.stadt.sehenswertes.firstWhere((s) => !s.sitz)));
    await p.warte();
    expect(p.seite.auflage, Auflagenart.ansehen);
    await t.sendKeyEvent(LogicalKeyboardKey.keyD);
    await p.warte(1);
    expect(p.seite.auflage, Auflagenart.ansehen, reason: 'eben erst aufgegangen');
    await p.warte(30);
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyD);
    final vorher = p.seite.karte!.standort;
    await p.warte(8);
    expect(p.seite.auflage, Auflagenart.keine);
    expect(p.seite.karte!.standort, isNot(vorher), reason: 'die gedrückte Taste führt gleich weiter');
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyD);
    await p.schliesse();
  });

  testWidgets('Ein Tag in der Altstadt: reden, helfen, fotografieren, sitzen, schlafen', (t) async {
    groesse(t, const Size(390, 844));
    final p = await Altstadtprobe.oeffne(t);
    await p.hinaus();
    final leben = p.seite.leben!;

    // Wer um etwas bittet, fragt am Ende des Gesprächs.
    final g = leben.stadt.gefallen.firstWhere((g) => leben.bitteVon(g.von) == g && leben.planVon(g.von) != null);
    p.seite.karte!.onTat(Anreden(g.von));
    await p.warte();
    for (var i = 0; i < 12 && p.seite.auflage == Auflagenart.gespraech && !leben.stand.offen.containsKey(g.id); i++) {
      await p.hoereZu();
      if (find.byKey(const ValueKey('antwort-0')).evaluate().isNotEmpty) await p.tippe('antwort-0');
    }
    expect(leben.stand.offen, contains(g.id));
    await p.hoereZu();
    expect(p.seite.auflage, Auflagenart.keine);
    expect(find.byKey(const ValueKey('auftragszeile')), findsOneWidget);

    // Der Brunnen gehört ins Album.
    final (bx, by) = p.seite.karte!.platz('brunnen')!;
    p.seite.karte!.setzeDetektiv(bx, by, facing: -2);
    await p.warte(12);
    await p.tippe('kamera');
    final fertig = p.seite.ausloesen();
    await p.warte(20);
    await t.runAsync(() => fertig);
    await p.warte(20);
    expect(leben.stand.motive, contains('brunnen'));
    expect(p.meta.altstadtbildVon('brunnen'), isNotNull);
    await p.warte(80);
    if (find.byKey(const ValueKey('kamera-weg')).evaluate().isNotEmpty) await p.tippe('kamera-weg');

    // Alle Blätter des Notizbuchs.
    p.seite.auf(Auflagenart.notizbuch);
    await p.warte();
    for (var i = 0; i < 5; i++) {
      await p.tippe('blatt-$i');
    }
    await p.tippe('notizbuch-zu');

    // Sitzen, bis es dämmert, und am Abend nach Hause.
    p.seite.karte!.onTat(Ansehen(leben.stadt.sehenswertes.firstWhere((s) => s.sitz)));
    await p.warte();
    await p.tippe('sitzen');
    await p.hinaus();
    expect((leben.stand.tag, leben.stand.zeit), (0, 1));
    p.seite.karte!.onTat(const Heimgehen());
    await p.warte();
    await p.tippe('schlafen');
    await p.hinaus();
    expect((leben.stand.tag, leben.stand.zeit), (1, 0));

    // Beim nächsten Besuch ist alles noch da.
    final neu = Stadtstand.ausJson(p.meta.altstadt!);
    expect(neu.toJson(), leben.stand.toJson());
    await p.schliesse();
  });

  testWidgets('Jeder Handgriff der Gefallen öffnet sich und führt weiter', (t) async {
    groesse(t, const Size(844, 390));
    final stadt = stadtInhalt('en');
    final p = await Altstadtprobe.oeffne(t, sprache: 'en');
    await p.hinaus();
    for (final g in stadt.gefallen) {
      for (final (i, s) in g.schritte.indexed) {
        if (s.szene == null) continue;
        final leben = p.seite.leben!..stand.offen[g.id] = i;
        final da = leben.gefallen(g.id)!;
        p.seite.karte!.onTat(Erledigen(da, da.schritte[i]));
        await p.warte(4);
        expect(p.seite.auflage, Auflagenart.handgriff, reason: g.id);
        expect(t.takeException(), isNull, reason: '${g.id} $i');
        p.seite.auf(Auflagenart.keine);
        leben.stand.offen.remove(g.id);
        await p.warte(1);
      }
    }
    await p.schliesse();
  });

  for (final (sprache, groesse_) in const [('de', Size(390, 844)), ('en', Size(844, 390)), ('de', Size(1280, 720))]) {
    testWidgets('Ein kleiner Fall von der Detektei bis zum Ausgang ($sprache, ${groesse_.width.round()})', (t) async {
      groesse(t, groesse_);
      final stadt = stadtInhalt(sprache);
      // Der zehnte Fall: Da kommt schon alles vor, was es gibt.
      final p = await Altstadtprobe.oeffne(t, sprache: sprache, stand: bekannterStand(stadt, faelle: 9));
      await p.hinaus();
      p.seite.auf(Auflagenart.buero);
      await p.tippe('fall-anhoeren');
      await p.hoereZu();
      await p.tippe('antwort-0');
      await p.hoereZu();
      final leben = p.seite.leben!, buch = leben.faelle, f = buch.fall!;
      expect(p.seite.auflage, Auflagenart.keine);
      expect(find.byKey(const ValueKey('auftragszeile')), findsOneWidget);

      // Alle Leute sind nur zu bestimmten Zeiten da. Fragen kann der Test sie trotzdem.
      for (final (_, h) in [...buch.fehlende]) {
        if (h.quelle == Quelle.spur) {
          p.seite.karte!.onTat(const Spurensuche());
          await p.warte(4);
          expect(p.seite.auflage, Auflagenart.handgriff);
          buch.spurGefunden();
          p.seite.rede(null);
          continue;
        }
        p.seite.rede(buch.antworten(h.von!).first.wahl());
        await p.warte(2);
        if (h.quelle == Quelle.schatten) expect(find.byType(Schattenriss), findsOneWidget);
        await p.hoereZu();
        expect(t.takeException(), isNull);
      }
      expect(f.allesGehoert, isTrue);
      for (final w in f.verdaechtige) {
        p.seite.rede(buch.antworten(w).first.wahl());
        await p.warte(2);
      }
      p.seite.rede(null);

      // Im Notizbuch liegt der Fall gleich oben. Wer nicht passt, wird gestrichen.
      p.seite.notizbuch();
      await p.warte();
      expect(find.byType(Fallblatt), findsNWidgets(2), reason: 'links die Hinweise, rechts die Verdächtigen');
      final weg = f.verdaechtige.firstWhere((w) => w != f.taeter);
      await p.tippe('verdacht-$weg');
      expect(f.gestrichen, {weg});
      await p.tippe('fall-hilfe');
      expect(f.gestrichen.length, 3);
      expect(f.gestrichen, isNot(contains(f.taeter)));
      expect(t.takeException(), isNull);
      await p.tippe('notizbuch-zu');

      // Erst daneben, dann richtig.
      p.seite.rede(buch.antworten(weg).last.wahl());
      await p.tippe('antwort-0');
      await p.hoereZu();
      expect(buch.fall, same(f));
      expect(f.sterne, 1);
      p.seite.rede(buch.antworten(f.taeter).last.wahl());
      await p.tippe('antwort-0');
      await p.hoereZu();
      await p.tippe('antwort-1');
      await p.hoereZu();
      expect(buch.fall, isNull);
      expect(leben.stand.geloest.length, 10);
      expect(p.seite.auflage, Auflagenart.keine);
      await p.warte(40);
      expect(t.takeException(), isNull);
      expect(Stadtstand.ausJson(p.meta.altstadt!).geloest.last.taeter, f.taeter);
      await p.schliesse();
    });
  }

  testWidgets('Von der Übersicht der Aufträge geht es hinaus', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t, ab: '/beschattungen', auftraege: false);
    await p.tippe('altstadt');
    await p.warteAuf(find.byType(AltstadtSeite));
    await p.hinaus();
    await p.schliesse();
  });

  testWidgets('Zurück führt vor dem ersten Schritt wieder weg und später hinaus auf die Straße', (t) async {
    groesse(t, const Size(1280, 720));
    final p = await Altstadtprobe.oeffne(t, ab: '/beschattungen', auftraege: false);
    await p.tippe('altstadt');
    await p.warteAuf(find.byKey(const ValueKey('los')));
    await t.binding.handlePopRoute();
    await p.warte(12);
    expect(find.byType(AltstadtSeite), findsNothing);

    await p.tippe('altstadt');
    await p.warteAuf(find.byType(AltstadtSeite));
    await p.hinaus();
    p.seite.bleibSitzen();
    await t.pump();
    await p.warteAuf(find.byKey(const ValueKey('los')));
    await t.binding.handlePopRoute();
    await p.warte();
    expect(p.seite.auflage, Auflagenart.keine);
    await p.schliesse();
  });
}
