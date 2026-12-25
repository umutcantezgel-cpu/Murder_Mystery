import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/standfelder.dart';

/// Stellen, an denen jemand nur dasteht, werden im Browser im Ganzen aufgehoben.
void main() {
  Rect feld(int i) => Rect.fromLTWH(i * 100.0 + 3.3, 20.7, 72, 94);

  /// Ein Bild mit [felder]; gibt zurück, welche dabei neu gemalt wurden.
  Set<int> bild(Standfelder s, Iterable<int> felder, {double zeichnet = 5, Object stand = 0}) {
    final neu = <int>{}, c = Canvas(PictureRecorder());
    s.beginne(zeichnet);
    for (final i in felder) {
      if (!s.zeige(c, feld(i), [stand], 1.5, (c) => neu.add(i))) neu.add(i);
    }
    return neu;
  }

  test('Der Reihe nach erneuert, höchstens zwei je Bild', () {
    final s = Standfelder(), alle = [0, 1, 2, 3, 4];
    expect(bild(s, alle), alle.toSet(), reason: 'noch unbekannt');
    expect(bild(s, alle), alle.toSet(), reason: 'jetzt entstehen die Bilder');
    final runde = [for (var i = 0; i < 5; i++) bild(s, alle)];
    expect(runde.every((r) => r.length == 2), isTrue);
    expect(runde.expand((r) => r).toSet(), alle.toSet());
    expect(bild(s, alle, zeichnet: 40), hasLength(1));
    expect([for (var i = 0; i < 4; i++) bild(s, alle, zeichnet: 90).length], unorderedEquals([0, 0, 1, 1]));
    expect(bild(s, alle, stand: 'Tür auf'), alle.toSet(), reason: 'das muss man sofort sehen');
    s.vergiss();
  });

  test('Ein Feld, das weg war, beginnt von vorn', () {
    final s = Standfelder();
    bild(s, [0]);
    bild(s, [0]);
    bild(s, [1]);
    bild(s, [1]);
    final vorher = s.gemalt;
    expect(bild(s, [0]), {0});
    expect(s.gemalt, vorher, reason: 'im ersten Bild malt der Aufrufer');
    s.vergiss();
  });

  test('Das aufgehobene Feld sieht aus wie das gemalte', () async {
    final s = Standfelder(), f = feld(0);
    void male(Canvas c) => c
      ..drawRect(f.inflate(3), Paint()..color = const Color(0xFF406080))
      ..drawCircle(f.center, 20, Paint()..color = const Color(0xFFE0C060));
    Future<List<int>> zeige(void Function(Canvas c) wie) async {
      final r = PictureRecorder(), c = Canvas(r)..scale(1.5);
      wie(c);
      final b = r.endRecording().toImageSync(150, 190), d = (await b.toByteData())!;
      b.dispose();
      return d.buffer.asUint8List();
    }

    s.beginne(5);
    s.zeige(Canvas(PictureRecorder()), f, const [], 1.5, male);
    s.beginne(5);
    final gehoben = await zeige((c) => expect(s.zeige(c, f, const [], 1.5, male), isTrue));
    final direkt = await zeige((c) => male(c..clipRect(f, doAntiAlias: false)));
    var anders = 0;
    for (var i = 0; i < direkt.length; i++) {
      // Am Rand reicht das Bild bis zum nächsten ganzen Bildpunkt.
      if ((direkt[i] - gehoben[i]).abs() > 3 && direkt[i ~/ 4 * 4 + 3] != 0) anders++;
    }
    expect(anders, lessThan(40));
    s.vergiss();
  });
}
