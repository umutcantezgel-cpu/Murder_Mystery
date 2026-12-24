import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/gespraechsbuehne.dart';
import 'package:mordakte/ui/widgets/portrait.dart';

void main() {
  test('Steht die Miene im Satz, gilt sie vor dem Gesprochenen', () {
    expect(stimmungZu('Marlies lächelt genau drei Sekunden lang. „Guten Abend. Leider haben wir eine kleine Störung.“'), PortraitStimmung.freundlich);
    expect(stimmungZu('Er antwortet ohne Lächeln. „Natürlich gern.“'), PortraitStimmung.ruhig);
    expect(stimmungZu('Sie verschränkt die Arme. „Und das glauben Sie?“'), PortraitStimmung.aergerlich);
    expect(stimmungZu('She smiles. “Sadly, we have a small fault.”'), PortraitStimmung.freundlich);
  });

  test('Ohne Miene im Satz zählt, was gesprochen wird', () {
    expect(stimmungZu('Leider weiß ich nichts.'), PortraitStimmung.traurig);
    expect(stimmungZu('Thea nickt. „Wer will das wissen?“'), PortraitStimmung.misstrauisch);
    expect(stimmungZu('Thea nickt. „Lassen Sie das!“'), PortraitStimmung.aergerlich);
    expect(stimmungZu('Danke, das hilft mir.'), PortraitStimmung.freundlich);
  });

  test('Wörter, die nur so anfangen oder enden, ändern die Miene nicht', () {
    for (final satz in ['Er schreibt etwas auf.', 'Der Brief lag auf dem Schreibtisch.', 'Das Wasser war ganz flach.', 'Ein Gedanke kam mir erst später.']) {
      expect(stimmungZu(satz), PortraitStimmung.ruhig, reason: satz);
    }
  });
}
