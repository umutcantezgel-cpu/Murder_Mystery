// Bildwerkstatt: zeichnet die weiteren Ebenen des langen Abends im Schlosskeller
// (Erdgeschoss, Turm, vor dem Schloss) als PNG. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/ebenen_bogen_test.dart  →  build/bild/ebene_<id>_<nr>.png
// Dazu Vorspiel und Morgen Station für Station (build/bild/rundgang_<teil>_<nr>.png).
// TAG=1 zeigt die Ebenen im Morgenlicht.
// AUFTAKT=1 zeigt das erste Bild vor dem Flug zum Detektiv: die ganze Ebene samt Umgebung.
// EBENE=<id> für eine Ebene, ORT=x,y für eine Stelle, ZOOM und SKALA wie im Szenenbogen.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/ebenen_vorschau.dart';
import 'package:mordakte/party/rundgang_karte.dart';
import 'package:mordakte/session/game_session.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/rundgang_hilfe.dart';

String? _env(String n) => Platform.environment[n];
double _zahl(String n, double v) => double.tryParse(_env(n) ?? '') ?? v;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const stellen = {
    'erdgeschoss': [(8.5, 8.5), (25.5, 8.5), (23.5, 21.5), (34.5, 20.5)],
    'turm': [(9.5, 6.5), (9.5, 12.5)],
    'aussen': [(21.5, 4.0), (23.5, 12.5), (6.5, 12.5), (6.5, 22.5)],
  };
  for (final MapEntry(key: ebene, value: orte) in stellen.entries) {
    if (_env('EBENE') != null && _env('EBENE') != ebene) continue;
    test('Ebenenbogen $ebene', () async {
      await (FontLoader('Inter')..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))).load();
      final fest = _env('ORT')?.split(',').map(double.parse).toList();
      for (final (i, at) in (fest != null ? [(fest[0], fest[1])] : orte).indexed) {
        final v = _env('TAG') == null ? ebenenVorschau(ebene: ebene, at: at) : _Morgen(ebene, at);
        await _bild(v, 'ebene_${ebene}_$i');
      }
    });
  }

  // Vorspiel am Abend und Morgen danach, je Station ein Bild. TEIL=vorspiel|morgen.
  for (final teil in const ['vorspiel', 'morgen']) {
    if (_env('EBENE') != null || (_env('TEIL') != null && _env('TEIL') != teil)) continue;
    test('Rundgang $teil', () async {
      final v = rundgangDaten.vorspielMorgen!;
      final folge = teil == 'morgen' ? v.morgen : v.vorspiel;
      final k = RundgangKarte(rundgangDaten, weltEbenen, ebenenSzenarien, folge)..bewegungReduziert = true;
      addTearDown(k.dispose);
      for (var i = 0; i < folge.stationen.length; i++) {
        await k.geheZu(i);
        await _bild(k, 'rundgang_${teil}_$i');
      }
    });
  }
}

/// Ebene bei Tageslicht, wie am Morgen draußen.
class _Morgen extends EbenenVorschau {
  _Morgen(String ebene, (double, double) at) : super(weltEbenen, ebenenSzenarien, ebene: ebene, at: at);

  @override
  SzenenLicht? get licht => SzenenLicht(dunkel: super.licht?.dunkel ?? 0.5, tag: true);
}

Future<void> _bild(GameSession sitzung, String name) async {
  final breite = _zahl('BREITE', 844), hoehe = _zahl('HOEHE', 390), skala = _zahl('SKALA', 2);
  final game = MordakteGame(session: sitzung)
    ..kameraPassend = false
    ..umgebung = const SzenenUmgebung(mitte: ui.Color(0xFF1B1A2A), rand: ui.Color(0xFF0E0D16))
    ..onGameResize(Vector2(breite, hoehe));
  game.userZoom = _zahl('ZOOM', 1);
  final auftakt = _env('AUFTAKT') != null;
  for (var k = 0; k < (auftakt ? 3 : 60); k++) {
    game.update(1 / 30);
    if (k == 0) await Future<void>.delayed(const Duration(milliseconds: 1));
  }
  if (!auftakt) game.stick = const ui.Offset(0.001, 0.06);
  game.update(1 / 60);
  game.stick = ui.Offset.zero;
  for (var k = 0; k < 40; k++) {
    game.update(auftakt ? 1 / 200 : 1 / 30);
    // Überblendungen laufen beim Zeichnen weiter.
    final probe = ui.PictureRecorder();
    game.render(ui.Canvas(probe));
    probe.endRecording().dispose();
  }
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec)..scale(skala);
  c.drawRect(ui.Rect.fromLTWH(0, 0, breite, hoehe), ui.Paint()..color = const ui.Color(0xFF0B0910));
  game.render(c);
  final bild = await rec.endRecording().toImage((breite * skala).round(), (hoehe * skala).round());
  final png = await bild.toByteData(format: ui.ImageByteFormat.png);
  Directory('build/bild').createSync(recursive: true);
  File('build/bild/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  bild.dispose();
  game.dispose();
}
