import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geraet/bewertung.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Das Fenster für eine Bewertung kommt selten und nur kurz nach einem Kapitel', (t) async {
    final gerufen = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(Bewertung.kanal, (ruf) async {
      gerufen.add(ruf.method);
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(Bewertung.kanal, null));
    SharedPreferences.setMockInitialValues({});
    final meta = await MetaStore.load();
    Future<void> besuche() async {
      Bewertung.vielleicht(meta);
      await t.pump(const Duration(seconds: 2));
    }

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    for (final (i, kapitel) in ['ravensmoor_01', 'ravensmoor_02', 'ravensmoor_03'].indexed) {
      expect(Bewertung.faellig(meta, DateTime.now()), isFalse, reason: 'nach $i Kapiteln');
      await besuche();
      meta.schliesseErmittlung(kapitel, sterne: 3, minuten: 60);
    }
    final jetzt = DateTime.now();
    expect(Bewertung.faellig(meta, jetzt), isTrue);
    expect(Bewertung.faellig(meta, jetzt.add(const Duration(hours: 1))), isFalse, reason: 'nicht beim Blättern');
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await besuche();
    expect(gerufen, isEmpty, reason: 'auf Android nur auf eigenen Wunsch');
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await besuche();
    await besuche();
    debugDefaultTargetPlatformOverride = null;
    expect(gerufen, ['bewertung']);
    expect(Bewertung.faellig(await MetaStore.load(), jetzt), isFalse, reason: 'gemerkt über den Neustart hinaus');
  });
}
