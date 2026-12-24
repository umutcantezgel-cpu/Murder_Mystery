import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/frage_teile.dart';

void main() {
  test('Die Frage steht für sich, die Vorgeschichte davor, der Nachsatz danach', () {
    expect(frageTeile('Wo suchst du weiter?'), (davor: '', frage: 'Wo suchst du weiter?', danach: ''));
    expect(
      frageTeile('Im Turm fallen dir drei Stellen auf. Es ist kalt. Welche untersuchst du zuerst?'),
      (davor: 'Im Turm fallen dir drei Stellen auf. Es ist kalt.', frage: 'Welche untersuchst du zuerst?', danach: ''),
    );
    expect(
      frageTeile('Wann wurde der Burgwart überfallen? Das entscheidet, wessen Alibi zählt.'),
      (davor: '', frage: 'Wann wurde der Burgwart überfallen?', danach: 'Das entscheidet, wessen Alibi zählt.'),
    );
    expect(frageTeile('Such dir etwas aus.'), (davor: '', frage: 'Such dir etwas aus.', danach: ''));
  });
}
