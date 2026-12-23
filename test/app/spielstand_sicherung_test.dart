import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/spielstand_sicherung.dart';

void main() {
  late Directory ordner;
  File datei(String endung) => File('${ordner.path}${Platform.pathSeparator}shared_preferences$endung.json');
  setUp(() => ordner = Directory.systemTemp.createTempSync('spielstand'));
  tearDown(() => ordner.deleteSync(recursive: true));

  const stand = '{"flutter.mordakte.xp":120}';

  test('Eine lesbare Datei wird zur Sicherung, eine neuere ersetzt sie', () {
    datei('').writeAsStringSync(stand);
    SpielstandSicherung.abgleichen(ordner);
    expect(datei('.sicher').readAsStringSync(), stand);
    datei('').writeAsStringSync('{"flutter.mordakte.xp":140}');
    SpielstandSicherung.abgleichen(ordner, holen: false);
    expect(datei('.sicher').readAsStringSync(), contains('140'));
    expect(datei('.neu').existsSync(), isFalse);
  });

  for (final (art, rest) in [('leere', ''), ('halbe', '{"flutter.mordakte.xp":1')]) {
    test('Eine $art Datei wird durch die Sicherung ersetzt', () {
      datei('.sicher').writeAsStringSync(stand);
      datei('').writeAsStringSync(rest);
      SpielstandSicherung.abgleichen(ordner);
      expect(datei('').readAsStringSync(), stand);
      expect(datei('.defekt').readAsStringSync(), rest);
    });
  }

  test('Ohne Sicherung wird eine kaputte Datei beiseitegelegt, damit das Spiel wieder speichern kann', () {
    datei('').writeAsStringSync('{"halb');
    SpielstandSicherung.abgleichen(ordner);
    expect(datei('').existsSync(), isFalse);
    expect(datei('.defekt').existsSync(), isTrue);
  });
}
