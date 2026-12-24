// Die Einleitung als Bilder für Akten ohne eigene Diashow: Zu jedem Text gibt es eines, und keines
// gibt einen Hinweis (R15).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/einleitungsbilder.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('jede Akte zeigt zur Einleitung Bilder, und keines zeigt eine Spur', () async {
    final befunde = <String>[];
    for (final a in await AktenKatalog.laden()) {
      final d = await PartyDaten.laden(rootBundle, fall: a.id);
      final show = einleitungsbilder(a.id);
      if (d.diashow != null) {
        expect(show, isNull, reason: '${a.id} hat schon eine Diashow');
        continue;
      }
      if (show == null) {
        befunde.add('${a.id}: keine Bilder');
        continue;
      }
      final g = d.kanon.graph, sperren = diaSperren(d.kanon);
      final lacher = {
        for (final l in d.kanon.json['setting.json']!['lacher'] as List? ?? const []) 'intro.lacher.${(l as Map)['id']}': (wer: l['wer'], ort: l['ort']),
      };
      for (final abschnitt in Erzaehler(d.kanon).introAbschnitte) {
        final eigen = lacher[abschnitt.basis];
        for (final k in abschnitt.fassungen) {
          final nr = show.nrFuer(k);
          if (nr == null) {
            befunde.add('${a.id}: $k ohne Bild');
            continue;
          }
          final dia = show.dias[nr], ort = dia.kamera.ort, text = d.texte.baustein(k);
          if (!g.orte.containsKey(ort)) befunde.add('${a.id}: $k schaut auf den unbekannten Ort $ort');
          if (ort != eigen?.ort && (sperren.orte.contains(ort) || sperren.spurOrte.contains(ort))) befunde.add('${a.id}: $k schaut auf den Fundort $ort');
          for (final f in dia.figuren) {
            if (!d.npcKennung.containsKey(f)) befunde.add('${a.id}: $k zeigt die unbekannte Figur $f');
            if (f == eigen?.wer) continue;
            final figur = d.kanon.figur(f), name = figur?['name'] as String? ?? f;
            final worte = {for (final m in RegExp(r'\p{L}{3,}', unicode: true).allMatches(text)) m[0]!.toLowerCase()};
            // Huber und den Burgwart nennt der Text bei ihrer Arbeit: der Schaffner.
            final arbeit = '$f ${figur?['roleTitle'] ?? ''}'.toLowerCase();
            if (!name.toLowerCase().split(' ').any(worte.contains) && !worte.any((w) => w.length > 5 && arbeit.contains(w))) befunde.add('${a.id}: $k zeigt $name, der Text nennt niemanden so');
          }
        }
      }
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
  });
}
