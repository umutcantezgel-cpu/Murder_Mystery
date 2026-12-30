// Umgebung und Böden im Browser: Sie bestehen dort aus kleinen Bildern, von denen jedes nur seine eigenen Striche bekommt
// (lib/game/scene/verteiler.dart). Aussehen muss alles wie in der App.
//   KULISSE_ORDNER=/tmp/kulissen flutter test test/game/kulisse_stuecke_test.dart   legt beide Bilder ab
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/static_scene.dart';
import 'package:mordakte/game/scene/vorrat.dart';
import 'package:mordakte/stil/schonung.dart';

import '../party_widgets/klasse_hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    Schonung.an = false;
    probeKulisse = null;
  });

  for (final (fall, kulisse) in const [
    ('schlosskeller', 'schloss'),
    ('blue_palm', null),
    ('siegel', null),
    ('siegel', 'hafen'),
    ('ravensmoor', 'see'),
    ('nachtexpress', 'bergbahnhof'),
    ('zartbitter', null),
  ]) {
    test('$fall ${kulisse ?? ''}', () async {
      probeKulisse = kulisse;
      final szenario = klassenDaten(fall).szenario;
      Rect? welt;
      Future<List<int>> bild(bool browser) async {
        Schonung.an = browser;
        final scene = StaticScene.build(szenario, resolution: 1.6, bogenAufloesung: browser ? 1.6 : 0);
        final w = welt ??= [for (final s in scene.kulisse?.stuecke ?? const []) s.dst as Rect].fold<Rect>(scene.worldBounds, (a, b) => a.expandToInclude(b));
        const mass = 0.5;
        final rec = PictureRecorder();
        final c = Canvas(rec)
          ..scale(mass)
          ..translate(-w.left, -w.top)
          ..drawRect(w, Paint()..color = const Color(0xFF203040));
        if (browser) {
          final kosten = [for (final s in scene.kulisse?.stuecke ?? const []) for (final Ausschnitt t in s.fehlende(w)) t.kosten, for (final f in scene.floors) f.kosten];
          expect(kosten.reduce(math.max), lessThan(Vorrat.happen * 9), reason: 'So lange steht das Bild, wenn dieses Stück entsteht.');
          expect(kosten.fold(0, (a, b) => a + b), lessThan(16e6), reason: 'So viel Speicher belegen die Striche.');
        }
        final p = Paint()
          ..isAntiAlias = false
          ..filterQuality = browser ? FilterQuality.low : FilterQuality.medium;
        scene.kulisse?.zeichne(c, w);
        for (final f in scene.floors) {
          f.zeichne(c, p);
        }
        final pic = rec.endRecording(), img = await pic.toImage((w.width * mass).round(), (w.height * mass).round());
        final roh = (await img.toByteData())!.buffer.asUint8List();
        if (Platform.environment['KULISSE_ORDNER'] case final ordner?) {
          Directory(ordner).createSync(recursive: true);
          File('$ordner/${fall}_${kulisse ?? ''}_${browser ? 'browser' : 'app'}.png').writeAsBytesSync((await img.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List());
        }
        pic.dispose();
        img.dispose();
        scene.dispose();
        return roh;
      }

      final app = await bild(false), browser = await bild(true);
      expect(browser.length, app.length);
      var summe = 0, grob = 0;
      for (var i = 0; i < app.length; i++) {
        final d = (app[i] - browser[i]).abs();
        summe += d;
        if (d > 60) grob++;
      }
      expect(summe / app.length, lessThan(0.6));
      expect(grob, lessThan(app.length * 0.0005));
    });
  }
}
