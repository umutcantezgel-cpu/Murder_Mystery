import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/lighting.dart';
import 'package:mordakte/game/scene/palette.dart';

/// Das ruhige Licht im Browser: Was sich bewegt, liegt in einem kleinen Bild, und das gilt, solange nichts geschieht.
void main() {
  const view = Rect.fromLTWH(-400, -100, 800, 500);
  const taschenlampe = SceneLight(3.3, 4.1, 4.5, cone: 0.7), schein = SceneLight(3.3, 4.1, 1.2, strength: 0.75);
  const fest = SceneLight(6, 2, 3, fest: true), lampe = GlowLight(1, 5, 0.5, 2, Color(0xFFFFC060), 1);

  void zeichne(LightingRenderer licht, Canvas c, List<SceneLight> lichter, {Rect view = view, List<SceneLight> feste = const [fest], double flash = 0}) {
    licht
      ..bereite(
        mode: LightMode.night,
        darkness: 0.7,
        raeume: const [],
        feld: view.inflate(200),
        festes: () => (lights: feste, litRooms: const [], glows: const [lampe], fenster: const [], fensterFarbe: const Color(0xFF9DB8F2)),
      )
      ..legeBewegtes(c, view, lichter, const [], flash: flash)
      ..hoefe(c, LightMode.night, const [lampe]);
  }

  Future<ByteData> male(List<SceneLight> lichter, {List<SceneLight> feste = const [fest], double flash = 0, bool ruhig = true}) async {
    final licht = LightingRenderer(ScenePalette.fallback);
    final aufnahme = PictureRecorder();
    final c = Canvas(aufnahme)..translate(-view.left, -view.top);
    c.drawRect(view, Paint()..shader = Gradient.linear(view.topLeft, view.bottomRight, const [Color(0xFFE8C070), Color(0xFF3060A0)]));
    if (ruhig) {
      zeichne(licht, c, lichter, feste: feste, flash: flash);
    } else {
      licht.render(c, view, mode: LightMode.night, darkness: 0.7, lights: [...lichter, ...feste], litRooms: const [], glows: const [lampe], raeume: const []);
    }
    final bild = aufnahme.endRecording().toImageSync(view.width.round(), view.height.round());
    final daten = (await bild.toByteData())!;
    bild.dispose();
    licht.dispose();
    return daten;
  }

  double hell(ByteData d) {
    var s = 0;
    for (var i = 0; i < d.lengthInBytes; i += 4) {
      s += d.getUint8(i) + d.getUint8(i + 1) + d.getUint8(i + 2);
    }
    return s / d.lengthInBytes;
  }

  test('Ein bewegtes Licht leuchtet genauso wie dasselbe als festes', () async {
    // Feste Lampen zieht die Karte einmal ein, bewegte legt sie obenauf: Am Ende ist es dasselbe Licht.
    final bewegt = await male(const [schein]), ruhend = await male(const [], feste: const [fest, SceneLight(3.3, 4.1, 1.2, strength: 0.75, fest: true)]);
    var weit = 0;
    for (var i = 0; i < bewegt.lengthInBytes; i++) {
      weit = math.max(weit, (bewegt.getUint8(i) - ruhend.getUint8(i)).abs());
    }
    expect(weit, lessThan(12), reason: 'nur Rundung');
    final ohne = hell(await male(const []));
    expect(hell(bewegt), greaterThan(ohne + 0.2));
    expect(hell(await male(const [taschenlampe, schein])), greaterThan(hell(bewegt) + 2));
    expect(hell(await male(const [], flash: 0.5)), greaterThan(ohne + 10), reason: 'der Blitz erhellt alles');
  });

  test('Die Taschenlampe aus dem fertigen Bild leuchtet wie die gemalte', () async {
    for (final wohin in const [0.7, 2.4, -1.9]) {
      final lampen = [SceneLight(5, 5, 4.5, cone: wohin), const SceneLight(5, 5, 1.2, strength: 0.75)];
      final browser = await male(lampen), sonst = await male(lampen, ruhig: false);
      var summe = 0, weit = 0;
      for (var i = 0; i < browser.lengthInBytes; i++) {
        final d = (browser.getUint8(i) - sonst.getUint8(i)).abs();
        summe += d;
        weit = math.max(weit, d);
      }
      expect(summe / browser.lengthInBytes, lessThan(1.5), reason: 'im Mittel gleich hell');
      expect(weit, lessThan(40), reason: 'auch an den Kanten des Kegels');
    }
  });

  test('Steht die eigene Figur still, bleibt das Bild des Lichts, wie es ist', () {
    final licht = LightingRenderer(ScenePalette.fallback), c = Canvas(PictureRecorder());
    for (var i = 0; i < 5; i++) {
      zeichne(licht, c, const [taschenlampe, schein]);
    }
    expect(licht.karten, 1);
    zeichne(licht, c, const [SceneLight(3.4, 4.1, 4.5, cone: 0.7), schein]);
    expect(licht.karten, 2, reason: 'ein Schritt');
    zeichne(licht, c, const []);
    expect(licht.karten, 2, reason: 'ohne bewegtes Licht reicht das feste');
    licht.dispose();
  });

  test('Eine Lampe leuchtet nur, so weit ihre Reichweite sagt', () async {
    for (final wohin in const [0.3, 1.9, -2.2]) {
      final lampen = [SceneLight(3.3, 4.1, 4.5, cone: wohin), schein];
      final mit = await male(lampen), ohne = await male(const []);
      final feld = lampen.map(LightingRenderer.reichweite).reduce((a, b) => a.expandToInclude(b)).shift(-view.topLeft);
      var draussen = 0;
      for (var y = 0; y < view.height; y++) {
        for (var x = 0; x < view.width; x++) {
          final i = (y * view.width.round() + x) * 4;
          if (!feld.contains(Offset(x + 0.5, y + 0.5))) draussen = math.max(draussen, (mit.getUint8(i) - ohne.getUint8(i)).abs());
        }
      }
      expect(draussen, lessThan(3), reason: 'Blick nach $wohin');
      expect(feld.width * feld.height, lessThan(view.width * view.height * 0.5));
    }
  });

  test('Das feste Licht gilt weiter, wenn nur der Ausschnitt weiterzieht', () {
    final licht = LightingRenderer(ScenePalette.fallback), c = Canvas(PictureRecorder());
    zeichne(licht, c, const []);
    final stand = licht.festStand;
    zeichne(licht, c, const [], view: view.shift(const Offset(300, 40)));
    expect(licht.festStand, stand);
    zeichne(licht, c, const [], feste: const []);
    expect(licht.festStand, stand + 1, reason: 'eine Lampe ging aus');
    licht.dispose();
  });
}
