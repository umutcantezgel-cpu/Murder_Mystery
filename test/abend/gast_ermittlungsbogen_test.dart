// Der Ermittlungsbogen online: Die Kreuze schickt der Raum nur dem Gerät, das ermittelt.
// Zieht der Tisch die Schlüsse selbst, kommt weder ein Kreuz noch der Satz über die
// Restverdächtigen an, und was von Hand auf dem Bogen steht, bleibt auf dem Handy.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/online/gast_lese_sitzung.dart';
import 'package:mordakte/abend/online/gast_ansicht.dart' show GastKontext;
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/party/bildschirme/ermittlungsbogen.dart';

import 'online_hilfe.dart';

final _de = LDe();

Map<String, Object?> _privat(Map<String, Object?> v) => (v['privat'] as Map).cast<String, Object?>();

void main() {
  test('Nur das Gerät des Detektivs bekommt Kreuze, und nur, wenn das Resümee hilft', () {
    final raum = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber');
    spieleBisSitz(raum, 'resuemee', detektiv: 'g1', leiter: 'gastgeber');
    final spiel = raum.partieFuerGastgeber!.spiel;
    final soll = {for (final e in spiel.ermittlung.stand(spiel.sichtbareFakten()).entries) e.key: [...e.value]};
    expect(_privat(raum.zustandFuer('g1'))['bogen'], soll);
    for (final id in ['gastgeber', 'g2', 'g3']) {
      expect(_privat(raum.zustandFuer(id)).containsKey('bogen'), isFalse, reason: id);
    }
    expect(raum.zustandFuer('g1').containsKey('kombinieren'), isFalse);
    final texte = _privat(raum.zustandFuer('gastgeber'))['erzaehler'] as List;

    final selbst = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber', kombinieren: true);
    spieleBisSitz(selbst, 'resuemee', detektiv: 'g1', leiter: 'gastgeber');
    final v = selbst.zustandFuer('gastgeber');
    expect(v['kombinieren'], isTrue);
    expect(_privat(selbst.zustandFuer('g1')).containsKey('bogen'), isFalse);
    expect(_privat(v)['erzaehler'], hasLength(texte.length - 2), reason: 'Restverdächtige und Lage fehlen');
    expect(v['bausteinZahl'], texte.length - 2);
  });

  testWidgets('Am Handy des Detektivs: im Resümee zum Bogen, ankreuzen und durchstreichen', (t) async {
    final raum = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber', kombinieren: true);
    spieleBisSitz(raum, 'resuemee', detektiv: 'g1', leiter: 'gastgeber');
    final ben = LiveGast(raum, spielerId: 'g1');
    late GastLeseSitzung s;
    await zeigeImThema(t, (c) {
      s = GastLeseSitzung.fuer(GastKontext(context: c, dienst: ben, befehl: (m) async => ben.befehl(m), belohnung: null)) ?? s;
      return gastSeiteLive(ben);
    }, groesse: const Size(390, 1600), ruhig: true);
    expect(find.text(_de.resuemee_selbst('nein')), findsOneWidget);
    await t.tap(find.byType(ErmittlungsbogenKnopf));
    await t.pumpAndSettle();
    final p = s.kernverdaechtige.first;
    await t.tap(find.bySemanticsLabel(_de.bogen_feld(s.figurName(p), s.ui('ui.druck.bogen.typ.motiv'))));
    await t.tap(find.byKey(ValueKey('bogen-name-$p')));
    await t.pumpAndSettle();
    expect(s.bogenKreuze[p], {'motiv'});
    expect(s.bogenGestrichen, {p});
    expect(s.bogenStand, {'kreuze': [[p, 'motiv']], 'striche': [p]});
    expect(t.takeException(), isNull);
  });

  testWidgets('Für alle ohne Detektiv-Sitz bleibt das Resümee, wie es war', (t) async {
    final raum = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber');
    spieleBisSitz(raum, 'resuemee', detektiv: 'g1', leiter: 'gastgeber');
    await zeigeImThema(t, (c) => gastSeiteLive(LiveGast(raum, spielerId: 'g2')), groesse: const Size(390, 1600), ruhig: true);
    expect(find.byType(ErmittlungsbogenKnopf), findsNothing);
  });
}
