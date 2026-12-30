import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart';

/// Malt die Figuren der Filmplakate, freigestellt: `build/plakate/<akte>.png` (1200 × 800).
/// Mit `AKTE=<id>` nur eines. Danach `tool/bild/plakate.sh` für `assets/plakate/`. Neu laufen lassen, wenn sich die Büsten ändern.
///
/// Auf dem Plakat stehen drei Leute der Besetzung. Die Auswahl sagt nichts über Täter.
const _besetzung = {
  'schlosskeller': ['emine', 'can', 'selin'],
  'gewoelbe': ['zofia', 'kamil', 'elif'],
  'ravensmoor': ['witwe', 'zofe', 'neffe'],
  'nachtexpress': ['countess', 'singer', 'conductor'],
  'blue_palm': ['viv', 'sol', 'gus'],
  'sendeschluss': ['vera', 'enzo', 'hedda'],
  'abendfrieden': ['hilde', 'tarek', 'ruediger'],
  'siegel': ['harriet', 'idris', 'nadia'],
  'zartbitter': ['finchen', 'balduin', 'philippa'],
  'maskenball': ['aurora', 'oreste', 'bettina'],
};

/// Leute aus der Altstadt: die Plakate der Beschattungen und des freien Spaziergangs.
const _stadtleute = {
  'strasse': ['loden', 'hedwig', 'rosa'],
  'altstadt': ['thea', 'emil', 'mila'],
};

/// Die hinteren Figuren stehen im Halbdunkel.
const _halbdunkel = ColorFilter.matrix([
  0.56, 0.03, 0.03, 0, 0, //
  0.03, 0.56, 0.03, 0, 0,
  0.03, 0.03, 0.62, 0, 0,
  0, 0, 0, 1, 0,
]);

void main() {
  test('Plakate', () async {
    Directory('build/plakate').createSync(recursive: true);
    // Die Leute der Altstadt stehen in den Aufträgen und in der Stadt, mit fertigem Aussehen.
    final strasse = <String, LookDef>{};
    void sammle(Object? o) {
      if (o is List) o.forEach(sammle);
      if (o is! Map) return;
      if (o case {'id': final String id, 'look': final Map<String, dynamic> look}) strasse[id] = LookDef.fromJson(look);
      o.values.forEach(sammle);
    }

    sammle(jsonDecode(File('content/beschattung/auftraege.json').readAsStringSync()));
    sammle((jsonDecode(File('content/altstadt/stadt.json').readAsStringSync()) as Map<String, dynamic>)['leute']);
    final nur = Platform.environment['AKTE'];
    for (final MapEntry(key: akte, value: leute) in {..._besetzung, ..._stadtleute}.entries) {
      if (nur != null && nur != akte) continue;
      final j = _stadtleute.containsKey(akte) ? const {'figuren': <Map<String, dynamic>>[]} : jsonDecode(File('content/party/$akte/figuren.json').readAsStringSync()) as Map<String, dynamic>;
      final figuren = {for (final f in (j['figuren'] as List).cast<Map<String, dynamic>>()) f['id']: f};
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      void bueste(String id, Rect r, {bool hinten = false}) {
        final look = _stadtleute.containsKey(akte) ? strasse[id]! : LookDef.fromJson(renderLook(figuren[id]!.cast<String, Object?>()));
        if (hinten) c.saveLayer(null, Paint()..colorFilter = _halbdunkel);
        c.save();
        c.translate(r.left, r.top);
        PortraitPainter(look: look, background: false).paint(c, r.size);
        c.restore();
        if (hinten) c.restore();
      }

      bueste(leute[1], const Rect.fromLTWH(0, 190, 610, 610), hinten: true);
      bueste(leute[2], const Rect.fromLTWH(590, 190, 610, 610), hinten: true);
      bueste(leute[0], const Rect.fromLTWH(210, 20, 780, 780));
      final b = await rec.endRecording().toImage(1200, 800);
      File('build/plakate/$akte.png').writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    }
  });
}
