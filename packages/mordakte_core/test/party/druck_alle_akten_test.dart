// Jede Akte mit Druckfassung (Fähigkeit `druckspiel`) lässt sich ganz ausdrucken: Der Satz
// wirft, wenn ein Text fehlt oder nicht auf seine Seite passt. Geprüft wird jeder Tätersatz
// mit der kleinsten und der größten Besetzung; DRUCK_VOLL=1 nimmt jede Rollenzahl. Dazu kommt
// das Heft der Spielleitung für einen Abend am Bildschirm.
import 'dart:convert';
import 'dart:io';

import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/party_druck.dart';
import 'package:test/test.dart';

void main() {
  final wurzel = Directory('../..').absolute.path;
  Map<String, Object?> json(String p) => jsonDecode(File('$wurzel/$p').readAsStringSync()) as Map<String, Object?>;
  final stil = DruckStil(
    regular: File('$wurzel/assets/fonts/Inter-Regular.ttf').readAsBytesSync(),
    fett: File('$wurzel/assets/fonts/Inter-Bold.ttf').readAsBytesSync(),
    schreibmaschine: File('$wurzel/assets/fonts/SpecialElite-Regular.ttf').readAsBytesSync(),
  );
  final voll = Platform.environment['DRUCK_VOLL'] == '1';
  final akten = [
    for (final a in (json('content/party/akten.json')['akten'] as List).cast<Map<String, Object?>>())
      if ((a['faehigkeiten'] as List).contains('druckspiel') && a['id'] != 'schlosskeller') a['id'] as String,
  ];

  test('Alle Akten außer dem Schlosskeller haben hier ihre Druckfassung', () => expect(akten, hasLength(7)));

  for (final akte in akten) {
    test('$akte: jede Mappe passt auf ihre Seiten, jede Fassung hat vier Blätter', () async {
      final kanon = Kanon.lade((p) => json('content/party/$akte/$p'));
      final sammlung = Textsammlung.lade((p) => json('content/party/$akte/$p'))..ergaenzeUi(Textsammlung.lade((p) => json('content/party/basis-ui/$p')));
      final texte = Texte(kanon, sammlung);
      final dia = File('$wurzel/content/welt/$akte/diashow.json').existsSync() ? Diashow.ausJson(json('content/welt/$akte/diashow.json')) : null;
      final von = kanon.besetzungJson['minRollen'] as int, bis = kanon.besetzungJson['maxRollen'] as int;
      for (final rollen in voll ? [for (var n = von; n <= bis; n++) n] : [von, bis]) {
        for (final pfad in kanon.pfade) {
          final satz = DruckSatz.aus(kanon, texte, FallCode.fuerPfad(pfad, kanon.pfade), rollen: rollen, detektiv: rollen.isEven ? 'w' : 'm');
          final dateien = await druckDateien(DruckKontext(kanon, texte, satz, stil, diashow: dia));
          expect(dateien, hasLength(druckTeile.length), reason: '$pfad mit $rollen Rollen');
          final f = latin1.decode(dateien.firstWhere((d) => d.name.startsWith('11-')).bytes);
          expect(RegExp(r'/Type\s*/Page\b').allMatches(f).length, satz.fassungen.length * 4, reason: 'Fassungen, $pfad mit $rollen Rollen');
        }
      }
      // Dasselbe Heft allein, für einen Abend am Bildschirm.
      final satz = DruckSatz.aus(kanon, texte, FallCode.fuerPfad(kanon.pfade.first, kanon.pfade), rollen: bis, detektiv: 'w');
      expect((await erzaehlerheftDatei(DruckKontext(kanon, texte, satz, stil, diashow: dia), druckspiel: false)).bytes, isNotEmpty);
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
