import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geraet/wach_bleiben.dart';

class _Seite extends StatefulWidget {
  const _Seite({this.ruhe = Wachhalter.ruhe});
  final Duration ruhe;
  @override
  State<_Seite> createState() => _SeiteState();
}

class _SeiteState extends State<_Seite> with WachBleiben {
  @override
  Duration get wachRuhe => widget.ruhe;

  @override
  Widget build(BuildContext context) => const SizedBox.expand(child: ColoredBox(color: Color(0xFF000000)));
}

void main() {
  testWidgets('Der Bildschirm bleibt im Abend an, schläft nach langer Ruhe und wacht bei Berührung auf', (tester) async {
    final rufe = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(Wachhalter.kanal, (MethodCall c) async {
      rufe.add(c.arguments);
      return null;
    });
    await tester.pumpWidget(const _Seite());
    expect(rufe, [true]);
    await tester.pump(Wachhalter.ruhe - const Duration(minutes: 1));
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(minutes: 2));
    expect(rufe, [true], reason: 'Eine Berührung verlängert');
    await tester.pump(Wachhalter.ruhe);
    expect(rufe, [true, false]);
    await tester.tapAt(const Offset(20, 20));
    expect(rufe, [true, false, true]);
    await tester.pumpWidget(const SizedBox());
    expect(rufe, [true, false, true, false]);
  });

  testWidgets('Eine Seite neben dem Papierspiel darf länger ohne Berührung anbleiben', (tester) async {
    final rufe = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(Wachhalter.kanal, (MethodCall c) async {
      rufe.add(c.arguments);
      return null;
    });
    await tester.pumpWidget(const _Seite(ruhe: Duration(hours: 2)));
    await tester.pump(const Duration(minutes: 119));
    expect(rufe, [true]);
    await tester.pump(const Duration(minutes: 2));
    expect(rufe, [true, false]);
    await tester.pumpWidget(const SizedBox());

    // Danach gilt für eine gewöhnliche Seite wieder die kurze Zeit.
    rufe.clear();
    await tester.pumpWidget(const _Seite());
    await tester.pump(Wachhalter.ruhe + const Duration(minutes: 1));
    expect(rufe, [true, false]);
    await tester.pumpWidget(const SizedBox());
  });
}
