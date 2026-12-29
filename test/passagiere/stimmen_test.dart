// Thora Mewes und ihre Gäste sprechen selbst. Wer an ihren Sätzen in `content/passagiere/vorrat.json` oder in den ARB-Dateien etwas ändert,
// muss sie neu aufnehmen (`werkstatt/stimme.py passagiere`), sonst bleibt sie da still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

import 'passagier_hilfe.dart';

void main() {
  for (final s in ['de', 'en']) {
    test('Die Kapitänin und ihre Gäste sagen alles, was von ihnen auf der Seite steht ($s)', () {
      final band = Kapitelstimme.aus('passagiere', File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}passagiere/zeilen.band').readAsBytesSync());
      final v = passagiervorrat(s), knoepfe = jsonDecode(File('lib/l10n/app_$s.arb').readAsStringSync()) as Map<String, Object?>;
      final alle = {
        for (final x in v.kapitaeninSagt.values) ...x,
        for (final x in v.logbuch) ...x.absaetze,
        for (final k in ['willkommen', 'wieder_da', 'neue_seite', 'kombuese_text', 'schaelen_danach', 'schlafen_danach', 'suppe_danach', 'anfang', 'weiter_tippen', 'zu_dunkel', 'rat_mehr', 'rat_nichts', 'geschuetzt', 'ende_gut']) knoepfe['pass_$k']! as String,
      };
      expect(alle.length, greaterThan(60));
      expect([for (final t in alle) if (!band.hat('kapitaenin', t)) t], isEmpty, reason: s);
      // Ihre Gäste reden für sich selbst: Ausrede, Geständnis, Postkarte.
      expect([for (final p in v.leute) for (final t in [...v.empoert, ...v.ertappt, p.grund, p.karte]) if (!band.hat(p.stimme, t)) '${p.name}: $t'], isEmpty, reason: s);
      band.dispose();
    });
  }
}
