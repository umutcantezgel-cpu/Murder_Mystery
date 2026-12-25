import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/lighting.dart';
import 'package:mordakte/game/scene/palette.dart';

/// Das ruhige Licht im Browser: Eine Ebene liegt nur dort, wo sich ein Licht bewegt. Zu sehen sein darf das nicht.
void main() {
  const view = Rect.fromLTWH(-400, -100, 800, 500);
  const taschenlampe = SceneLight(3.3, 4.1, 4.5, cone: 0.7), schein = SceneLight(3.3, 4.1, 1.2, strength: 0.75);

  Future<ByteData> male(List<SceneLight> lichter) async {
    final licht = LightingRenderer(ScenePalette.fallback);
    final aufnahme = PictureRecorder();
    final c = Canvas(aufnahme)..translate(-view.left, -view.top);
    c.drawRect(view, Paint()..shader = Gradient.linear(view.topLeft, view.bottomRight, const [Color(0xFFE8C070), Color(0xFF3060A0)]));
    licht.renderRuhig(
      c,
      view,
      mode: LightMode.night,
      darkness: 0.7,
      lights: lichter,
      glows: const [],
      raeume: const [],
      feld: view.inflate(40),
      festes: () => (
        lights: const [SceneLight(6, 2, 3, fest: true)],
        litRooms: const [],
        glows: const [GlowLight(1, 5, 0.5, 2, Color(0xFFFFC060), 1)],
        fenster: const [],
        fensterFarbe: const Color(0xFF9DB8F2),
      ),
    );
    final bild = aufnahme.endRecording().toImageSync(view.width.round(), view.height.round());
    final daten = (await bild.toByteData())!;
    bild.dispose();
    licht.dispose();
    return daten;
  }

  test('Mit kleiner Ebene sieht das Licht genauso aus wie mit einer über dem ganzen Bild', () async {
    for (final lichter in const [<SceneLight>[], [schein], [taschenlampe, schein]]) {
      final klein = await male(lichter);
      // Ein riesiges Licht ohne Kraft zieht die Ebene über das ganze Bild.
      final ganz = await male([...lichter, const SceneLight(0, 0, 60, strength: 0)]);
      var weit = 0;
      for (var i = 0; i < klein.lengthInBytes; i++) {
        weit = math.max(weit, (klein.getUint8(i) - ganz.getUint8(i)).abs());
      }
      expect(weit, lessThanOrEqualTo(4), reason: '${lichter.length} bewegte Lichter (Rundung ausgenommen)');
    }
  });

  test('Die Taschenlampe braucht nicht den ganzen Schirm', () {
    final f = LightingRenderer.reichweite(taschenlampe);
    expect(f.width * f.height, lessThan(1280 * 720 / 2.2));
    expect(f.contains(const Offset(-26, 118)), isTrue, reason: 'wo sie gehalten wird');
  });
}
