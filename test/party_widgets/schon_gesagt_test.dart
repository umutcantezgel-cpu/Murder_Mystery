// Eine Behauptung steht im Gespräch nur einmal, auch wenn sie als Preisgabe noch einmal in der Akte liegt.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/schon_gesagt.dart';

import 'hilfe.dart';

void main() {
  test('Gleiche Worte gelten als gesagt, neue Angaben und Verneinungen nicht', () {
    const brief = 'Ich habe die ganze Nacht in meinem Abteil Briefe geschrieben.';
    expect(schonGesagt('$brief Und wo waren Sie, als das Licht ausging?', brief), isTrue);
    expect(schonGesagt('Pell, falls jemand fragt: Meine Taschenuhr? Die hab ich nur zum Uhrmacher gebracht.', 'Die Taschenuhr? Die hab ich nur zum Uhrmacher gebracht.'), isTrue);
    expect(schonGesagt('Man hat hier zu viel Zeit zum Zuhören.', brief), isFalse);
    expect(schonGesagt('Ich habe die Post der Lady jeden Abend gern angerührt und gelesen.', 'Ich habe die Post der Lady nie angerührt.'), isFalse);
    expect(schonGesagt('I never touched the letters in the study last night.', 'I touched the letters in the study last night.'), isFalse);
    expect(schonGesagt('Egal was', ''), isTrue);
  });

  test('In jeder Akte bleiben Beobachtungen stehen, wiederholte Behauptungen fallen weg', () {
    for (final fall in ['ravensmoor', 'nachtexpress', 'blue_palm']) {
      final texte = akteDaten(fall).texte;
      var weg = 0, da = 0;
      for (final g in texte.sammlung.gespraeche) {
        for (final q in g.preisgabe) {
          if (q.startsWith('luege:') && schonGesagt(g.text, texte.luege(q.substring(6))!['behauptung'] as String)) weg++;
          if (q.startsWith('beobachtung:') && !schonGesagt(g.text, texte.beobachtung(q.substring(12))!['text'] as String)) da++;
        }
      }
      expect(weg, greaterThan(5), reason: fall);
      expect(da, greaterThan(0), reason: fall);
    }
  });
}
