// Bricht das Netz beim Laden einer Datei kurz weg, holt der Bote sie von selbst noch einmal.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/nachholbote.dart';

/// Beantwortet Anfragen nach Dateien; die ersten [aus] gehen verloren.
class _Netz implements BinaryMessenger {
  _Netz(this.aus);
  int aus;
  final gefragt = <String>[];

  @override
  Future<ByteData?>? send(String channel, ByteData? message) async {
    gefragt.add('$channel ${message == null ? '' : utf8.decode(Uint8List.sublistView(message))}'.trim());
    return aus-- > 0 ? null : ByteData.sublistView(utf8.encode('da'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ByteData _nach(String datei) => ByteData.sublistView(utf8.encode(Uri(path: Uri.encodeFull(datei)).path));

void main() {
  Future<(String?, List<String>, List<String>)> hole(WidgetTester t, int aus, String datei, {Duration wartet = const Duration(minutes: 3)}) async {
    final netz = _Netz(aus), vergessen = <String>[];
    String? antwort = 'wartet noch';
    final bote = Nachholbote(netz, bestand: () async => {'content/a b.json'}, vergiss: vergessen.add);
    unawaited(bote.send(Nachholbote.kanal, _nach(datei))!.then((d) => antwort = d == null ? null : utf8.decode(Uint8List.sublistView(d))));
    await t.pump(wartet);
    await t.pump();
    return (antwort, netz.gefragt, vergessen);
  }

  testWidgets('Klappt es gleich, fragt der Bote nur einmal', (t) async {
    final (antwort, gefragt, vergessen) = await hole(t, 0, 'content/a b.json', wartet: Duration.zero);
    expect(antwort, 'da');
    expect(gefragt, hasLength(1));
    expect(vergessen, isEmpty);
  });

  testWidgets('Ist das Netz kurz weg, kommt die Datei beim dritten Mal', (t) async {
    final (antwort, gefragt, vergessen) = await hole(t, 2, 'content/a b.json', wartet: const Duration(seconds: 2));
    expect(antwort, 'da');
    expect(gefragt, hasLength(3));
    expect(vergessen, isEmpty);
  });

  testWidgets('Bleibt es weg, gibt der Bote nach einer Minute auf, und der Nächste darf es wieder versuchen', (t) async {
    final (antwort, gefragt, vergessen) = await hole(t, 99, 'content/a b.json');
    expect(antwort, isNull);
    expect(gefragt, hasLength(8));
    expect(vergessen, ['content/a b.json']);
  });

  testWidgets('Was nicht zum Spiel gehört, scheitert sofort; andere Kanäle bleiben, wie sie sind', (t) async {
    final (antwort, gefragt, _) = await hole(t, 99, 'content/fehlt.json', wartet: Duration.zero);
    expect(antwort, isNull);
    expect(gefragt, hasLength(1));
    final netz = _Netz(0);
    unawaited(Nachholbote(netz).send('flutter/platform', null));
    expect(netz.gefragt, ['flutter/platform']);
  });
}
