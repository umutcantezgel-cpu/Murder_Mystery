import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/rechner.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Zeigt Stile, die nicht über das Theme kommen: Sie müssen trotzdem sofort umschalten.
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text('Maschine', style: MPapierSchrift.maschine),
          Text('Hand', style: MPapierSchrift.hand),
          Text('Lesen', style: MPapierSchrift.kursiv),
          Text('Titel', style: MPapierSchrift.titel),
        ],
      );
}

void main() {
  tearDown(() => MKlareSchrift.setze(false));

  testWidgets('„Klare Schrift“ wechselt sofort alle Rollen außer den Titeln und wird gemerkt', (t) async {
    SharedPreferences.setMockInitialValues({});
    TextStyle stil(String text) => t.widget<Text>(find.text(text)).style!;
    await t.pumpWidget(const MaterialApp(home: Material(child: _Probe())));
    expect(stil('Maschine').fontFamily, 'SpecialElite');
    expect(stil('Hand').fontFamily, 'Caveat');
    expect(stil('Lesen').fontStyle, FontStyle.italic);

    await Rechner.instanz.setzeKlareSchrift(true);
    await t.pump();
    expect(stil('Maschine').fontFamily, 'Inter');
    expect(stil('Hand').fontFamily, 'KlarHand');
    expect((stil('Lesen').fontFamily, stil('Lesen').fontStyle), ('Inter', FontStyle.normal));
    expect(stil('Titel').fontFamily, 'Playfair');

    MKlareSchrift.setze(false);
    await Rechner.instanz.starten();
    expect(MKlareSchrift.an, isTrue, reason: 'Beim nächsten Start gilt die Einstellung weiter.');
  });
}
