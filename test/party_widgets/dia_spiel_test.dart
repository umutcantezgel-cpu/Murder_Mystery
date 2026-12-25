// Die Bilder mit Regie (Vorgeschichte, Einleitung, Rückblende): Jede Rolle meint eine Person im Bild
// und nennt nur, was es gibt. Wer hereinkommt, kommt auch an, alle stehen auf freiem Boden und
// nebeneinander, und mit „Bewegung reduzieren“ steht jeder gleich an seinem Platz.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/game/scene/figur_rig.dart' show Taetigkeit;
import 'package:mordakte/game/scene/zier.dart' show Last;
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/dia_session.dart';
import 'package:mordakte/party/dia_spiel.dart';
import 'package:mordakte/party/diashow_regie.dart';
import 'package:mordakte/party/einleitungsbilder.dart';
import 'package:mordakte/party/einstimmungsbilder.dart';
import 'package:mordakte/party/rueckblendebilder.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<List<(PartyDaten, String, Diashow)>> alle() async => [
    for (final a in await AktenKatalog.laden())
      if (await PartyDaten.laden(rootBundle, fall: a.id) case final d) ...[
        if (einstimmungsbilder(d) case final show?) (d, '${a.id}, Vorgeschichte', show),
        if (einleitungsbilder(a.id) case final show?) (d, '${a.id}, Einleitung', show),
        if (d.diashow case final show?) (d, '${a.id}, Diashow', mitRegie(show)),
        for (final pfad in d.kanon.pfade)
          if (rueckblendebilder(d, pfad) case final show?) (d, '${a.id}, Rückblende $pfad', show),
      ],
  ];

  test('jede Rolle meint eine Person im Bild und nennt nur, was es gibt', () async {
    final befunde = <String>[];
    for (final (_, wo, show) in await alle()) {
      for (final (i, d) in show.dias.indexed) {
        if (d is! SpielDia) {
          befunde.add('$wo, Bild ${i + 1}: ohne Regie');
          continue;
        }
        for (final MapEntry(key: person, value: r) in d.spiel.entries) {
          final hier = '$wo, Bild ${i + 1}, $person';
          if (!d.figuren.contains(person) || d.liegt.contains(person)) befunde.add('$hier: steht nicht im Bild');
          for (final t in r.tut) {
            if (t.isNotEmpty && t != DiaRolle.bueckt && !Taetigkeit.values.asNameMap().containsKey(t)) befunde.add('$hier: unbekannte Tätigkeit $t');
          }
          if (r.traegt case final t? when !Last.values.asNameMap().containsKey(t)) befunde.add('$hier: unbekanntes Ding $t');
          if (r.zu case final zu? when zu.isNotEmpty && zu != DiaRolle.moebel && !d.figuren.contains(zu)) befunde.add('$hier: sieht $zu an');
        }
      }
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
  });

  test('wer kommt, kommt an, und alle stehen frei nebeneinander', () async {
    final befunde = <String>[];
    var gaenge = 0, ohneWeg = 0;
    for (final (daten, wo, show) in await alle()) {
      final s = DiaSession(daten, show), still = DiaSession(daten, show)..bewegungReduziert = true;
      for (final (i, d) in show.dias.indexed) {
        s.zeige(i);
        still.zeige(i);
        final hier = '$wo, Bild ${i + 1}', rollen = {for (final f in d.figuren) ?daten.npcKennung[f]: (d as SpielDia).rolle(f)};
        Map<String, Offset> wer(DiaSession s) => {for (final n in s.figurenAnsicht().npcs) if (n.alive) n.id: Offset(n.x, n.y)};
        final platz = wer(still), anfang = wer(s);
        for (final e in rollen.entries) {
          if (!e.value.herein) continue;
          (anfang[e.key]! - platz[e.key]!).distance > 1.5 ? gaenge++ : ohneWeg++;
        }
        final da = <String>{};
        for (var k = 0; k < 240; k++) {
          s.szenenSchritt(0.05);
          for (final e in wer(s).entries) {
            if ((e.value - platz[e.key]!).distance < 0.02) da.add(e.key);
            if (!s.raster.canStand(e.value.dx, e.value.dy, 0.1)) befunde.add('$hier: ${e.key} geht durch ein Möbelstück bei ${e.value}');
          }
          still.szenenSchritt(0.05);
        }
        if (da.length != platz.length) befunde.add('$hier: nicht angekommen: ${platz.keys.toSet().difference(da)}');
        expect(wer(still), platz, reason: '$hier: Mit „Bewegung reduzieren“ geht niemand');
        final leute = platz.values.toList();
        for (var a = 0; a < leute.length; a++) {
          for (var b = a + 1; b < leute.length; b++) {
            if ((leute[a] - leute[b]).distance < 0.7) befunde.add('$hier: Zwei stehen ineinander');
          }
        }
      }
      await s.dispose();
      await still.dispose();
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
    // In engen Räumen darf jemand schon dastehen, sonst kommt man gegangen.
    expect(ohneWeg, lessThan(gaenge ~/ 8), reason: '$gaenge kommen gegangen, $ohneWeg stehen schon da');
  });
}
