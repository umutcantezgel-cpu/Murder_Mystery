import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart' show GameWidget;
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show Command;

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

class _Haus extends ProbeSzene {
  _Haus(super.daten);

  (double, double) get hier => (detektivX, detektivY);

  int gemeldet = 0;

  @override
  String? npcAktion(String npcId) => 'Ansprechen';

  @override
  void send(Command command) => gemeldet++;
}

void main() {
  testWidgets('Die Maus zeigt, was antwortet: Hand und Schild über Leuten und Dingen, nichts über dem Boden', (t) async {
    final daten = klassenDaten('ravensmoor');
    final s = _Haus(daten);
    final (ix, iy) = s.hier;
    // Ein Möbel, das nicht in Reichweite ist, aber im Bild, und eine Person auf freiem Boden daneben.
    final ding = daten.szenario.map.props.firstWhere((p) {
      final d = (Offset(p.x + 0.5, p.y + 0.5) - Offset(ix, iy)).distance;
      return p.spec.blocks && d > 2.2 && d < 4.5 && daten.szenario.map.roomAt(p.x, p.y)?.id == daten.szenario.map.roomAt(ix.floor(), iy.floor())?.id;
    });
    s.benutzbar[(ding.x, ding.y)] = 'Öffnen';
    final wer = daten.npcKennung.values.first;
    final (wx, wy) = [for (final (dx, dy) in const [(0.0, 1.0), (1.0, 0.0), (0.0, -1.0), (-1.0, 0.0)]) (ix + dx * 1.6, iy + dy * 1.6)]
        .firstWhere((o) => s.raster.canStand(o.$1, o.$2, 0.3) && (Offset(o.$1, o.$2) - Offset(ding.x + 0.5, ding.y + 0.5)).distance > 1.8);
    s.leute = {wer: (wx, wy)};
    s.zeigeWelt();
    await t.pumpWidget(MaterialApp(theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')), home: GameView(session: s)));
    Future<void> warte() async {
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 25));
      }
    }

    await warte();
    final spiel = t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
    final maus = await t.createGesture(kind: PointerDeviceKind.mouse, pointer: 1);
    addTearDown(maus.removePointer);
    await maus.addPointer(location: Offset.zero);

    await maus.moveTo(spiel.worldToScreen(wx, wy, 0.6));
    await t.pump();
    expect((spiel.gezeigt?.id, spiel.gezeigt?.label, spiel.greifbar.value), (wer, 'Ansprechen', true));
    expect(RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1), SystemMouseCursors.click);

    await maus.moveTo(spiel.worldToScreen(ding.x + 0.5, ding.y + 0.5, 0.3));
    await t.pump();
    expect((spiel.gezeigt?.name, spiel.gezeigt?.label), ('Ding', 'Öffnen'), reason: 'auch von fern');
    await warte();

    // Wer mit den Tasten läuft, den stört die liegengebliebene Maus nicht.
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyD);
    await t.pump(const Duration(milliseconds: 50));
    expect((spiel.gezeigt, spiel.greifbar.value), (null, false));
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyD);
    await warte();
    expect(spiel.gezeigt, isNull);

    await maus.moveTo(const Offset(3, 3));
    await t.pump();
    expect(spiel.greifbar.value, isFalse);
    await t.pumpWidget(const SizedBox());
    await s.dispose();
    expect(t.takeException(), isNull);
  });

  testWidgets('Wer mitten im Umbau der Oberfläche ankommt, meldet sich erst im nächsten Bild', (t) async {
    final daten = klassenDaten('ravensmoor');
    final s = _Haus(daten);
    final (ix, iy) = s.hier;
    final wer = daten.npcKennung.values.first;
    final (wx, wy) = [for (final (dx, dy) in const [(0.0, 1.0), (1.0, 0.0), (0.0, -1.0), (-1.0, 0.0)]) (ix + dx * 1.6, iy + dy * 1.6)].firstWhere((o) => s.raster.canStand(o.$1, o.$2, 0.3));
    s.leute = {wer: (wx, wy)};
    s.zeigeWelt();
    await t.pumpWidget(MaterialApp(theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')), home: GameView(session: s)));
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 25));
    }
    final spiel = t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
    expect(spiel.tippen(spiel.worldToScreen(wx, wy, 0.6)), isTrue);
    for (var i = 0; i < 200 && s.gemeldet == 0; i++) {
      // So ruft die Engine, wenn sich die Größe ändert: mitten im Aufbau, da darf niemand etwas neu zeichnen lassen.
      spiel.update(0);
      expect(s.gemeldet, 0);
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(s.gemeldet, 1);
    await t.pumpWidget(const SizedBox());
    await s.dispose();
  });
}
