// Die Rückblende im Finale als Bilder: Jede Akte ohne Simulation hat sie zu jedem Täter, Orte und
// Personen gibt es, und der Täter ist darauf zu sehen.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/rueckblendebilder.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('jede Akte ohne Simulation zeigt zu jedem Täter eine Rückblende', () async {
    final befunde = <String>[];
    for (final a in await AktenKatalog.laden()) {
      final d = await PartyDaten.laden(rootBundle, fall: a.id);
      if (d.kanon.hatSimulation) continue;
      final opfer = (d.kanon.figurenJson['opfer'] as Map)['id'];
      for (final pfad in d.kanon.pfade) {
        final wo = '${d.fall}, $pfad', show = rueckblendebilder(d, pfad);
        if (show == null) {
          befunde.add('$wo: keine Bilder');
          continue;
        }
        if (show.dias.length < diaMin || show.dias.length > diaMax) befunde.add('$wo: ${show.dias.length} Bilder');
        if (!show.dias.any((b) => b.liegt.contains(opfer))) befunde.add('$wo: kein Bild nach der Tat');
        if (!show.dias.last.figuren.contains(pfad)) befunde.add('$wo: das letzte Bild zeigt nicht $pfad');
        for (final b in show.dias) {
          if (!d.kanon.graph.orte.containsKey(b.kamera.ort)) befunde.add('$wo: unbekannter Ort ${b.kamera.ort}');
          for (final f in b.figuren) {
            if (!d.npcKennung.containsKey(f)) befunde.add('$wo: unbekannte Figur $f');
          }
        }
      }
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
  });
}
