// Bildwerkstatt: das Foto zu jedem Kapitel der langen Geschichte für die Übersicht (`assets/kapitel/`).
// Zeichnet je Kapitel eine Stelle seiner Karte mit dem Renderer des Spiels, so wie sie am Anfang des Kapitels
// aussieht: Tag oder Nacht, die Leute an ihren Plätzen. Funde sind keine zu sehen.
// Aufruf: flutter test tool/bild/kapitelbilder_test.dart  →  build/kapitel/<kapitel>.png
// BREIT=1: die Kapitel der langen Geschichte groß, als Raum hinter ihrem Titel  →  build/titelkulissen/<kapitel>.png,
// danach tool/bild/titelkulissen.sh. AKTE=<id>,… nur diese Akten oder Kapitel (geschichte_19). Danach: tool/bild/kapitelbilder.sh verkleinert und legt ab.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';

/// Wo das Foto entsteht: eine Person oder ein Ort der Karte. Was hier fehlt, nimmt die Person, um die es im
/// Kapitel geht, in einem Raum, den die Akte noch nicht gezeigt hat.
const _motiv = <String, String>{'geschichte_15': 'jette', 'geschichte_16': 'tjark', 'geschichte_17': 'am_flieder', 'geschichte_18': 'thekla', 'geschichte_19': 'hinter_dem_turm', 'geschichte_20': 'hedwig', 'geschichte_21': 'kessler', 'geschichte_22': 'vor_dem_bild', 'geschichte_23': 'an_den_laternen', 'geschichte_24': 'am_kaibriefkasten',
  'zartbitter_01': 'am_schneemann', 'zartbitter_02': 'bei_ferdinand', 'zartbitter_03': 'rosalie', 'zartbitter_04': 'am_marmortisch', 'zartbitter_05': 'philippa', 'zartbitter_06': 'kaspar', 'zartbitter_07': 'an_den_nikolaeusen', 'zartbitter_08': 'florentin', 'zartbitter_09': 'an_der_langen_tafel'};

final _breit = Platform.environment['BREIT'] == '1';
final _breite = _breit ? 1600.0 : 960.0, _hoehe = _breit ? 1000.0 : 640.0;

/// Hinter dem Titel steht niemand, der ermittelt: Jeder sieht dort anders aus.
class _Karte extends ErmittlungsKarte {
  _Karte(super.daten, super.stand) : super(onZiel: _nichts);
  static void _nichts({Stelle? stelle, String? person}) {}

  @override
  ui.Offset? kamera;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final nur = Platform.environment['AKTE']?.split(',');
  final gezeigt = <String>{};

  test('Kapitelbilder', () async {
    final alle = await Ermittlungen.verzeichnis();
    final ziel = Directory(_breit ? 'build/titelkulissen' : 'build/kapitel')..createSync(recursive: true);
    for (final id in alle.kapitel) {
      final akte = id.substring(0, id.lastIndexOf('_'));
      if (_breit && akte != 'geschichte' && nur == null) continue;
      if (nur != null && !nur.contains(akte) && !nur.contains(id)) continue;
      final g = await alle.lade(id, mitgenommen: const {});
      final k = g.kapitel;
      final stand = ErmittlungsStand(k, mitgebracht: g.mitgebracht);
      final karte = _Karte(g.daten, stand);
      final leute = {for (final v in k.verhoere) v.person, for (final s in k.gespraeche) s.person, ...stand.personen.keys}.where(stand.personen.containsKey);
      final orte = [
        if (_motiv[id] case final m?) stand.personen[m] ?? Platz.ort(m),
        for (final p in leute) stand.personen[p]!,
        for (final s in stand.stellen) s.platz,
      ];
      final ort = _motiv.containsKey(id) ? orte.first : orte.firstWhere((o) => gezeigt.add('$akte:${karte.raumVon(o)}'), orElse: () => orte.first);
      karte
        ..versetze(ort)
        ..halte(still: true);
      if (_breit) karte.kamera = switch (karte.platz(ort)) { (final x, final y) => ui.Offset(x, y), null => null };
      final game = MordakteGame(session: karte)
        ..kameraPassend = false
        ..umgebung = SzenenUmgebung.nacht
        ..userZoom = 1.75
        ..onGameResize(Vector2(_breite / 1.5, _hoehe / 1.5));
      for (var i = 0; i < 210; i++) {
        game.update(1 / 30);
        if (i % 30 == 0) await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      final rec = ui.PictureRecorder();
      final c = ui.Canvas(rec)..scale(1.5);
      c.drawRect(ui.Rect.fromLTWH(0, 0, _breite, _hoehe), ui.Paint()..color = SzenenUmgebung.nacht.rand);
      game.render(c);
      final bild = await rec.endRecording().toImage(_breite.round(), _hoehe.round());
      final png = await bild.toByteData(format: ui.ImageByteFormat.png);
      File('${ziel.path}/$id.png').writeAsBytesSync(png!.buffer.asUint8List());
      debugPrint('$id  ${ort.ort ?? (ort.x, ort.y)}  ${karte.raumVon(ort)}  ${stand.personen.keys.join(' ')}');
      bild.dispose();
      game.dispose();
      await karte.dispose();
      stand.dispose();
    }
  }, timeout: const Timeout(Duration(minutes: 8)));
}
