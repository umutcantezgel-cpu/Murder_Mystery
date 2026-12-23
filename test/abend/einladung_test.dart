import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/online/einladung.dart';
import 'package:mordakte/abend/online/gastgeber_lobby.dart' show OnlineCodeTafel;
import 'package:mordakte/abend/online/qr_bild.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/netz/relay_einstellung.dart';
import 'package:mordakte/netz/web_adresse.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  testWidgets('Einladung aus der App: QR-Code und Nachricht führen Gäste in den Raum der Web-Fassung', (tester) async {
    final geteilt = <ShareParams>[];
    final vorher = einladungUeber;
    einladungUeber = (p) async {
      geteilt.add(p);
      return const ShareResult('', ShareResultStatus.success);
    };
    addTearDown(() => einladungUeber = vorher);
    final link = beitrittsLink('ABCDEF')!;
    expect(link, '$webAdresse/#/beitreten?raum=ABCDEF');
    expect(Uri.parse(link).isScheme('https'), isTrue);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: OnlineCodeTafel(code: 'ABCDEF', link: link))),
    ));
    expect(tester.widget<QrBild>(find.byType(QrBild)).daten, link);
    await tester.tap(find.text('Einladung teilen'));
    await tester.pump();
    expect(geteilt.single.text, allOf(contains(link), contains('ABC-DEF')));
    expect(geteilt.single.sharePositionOrigin, isNotNull);

    // Auf dem Handy steht der Knopf neben dem QR-Code, vor den Knöpfen zum Kopieren.
    tester.view.physicalSize = const Size(360, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pump();
    expect(tester.takeException(), isNull);
    final knopf = tester.getRect(find.byType(EinladungKnopf));
    expect(knopf.left, greaterThan(tester.getRect(find.byType(QrBild)).right));
    expect(knopf.bottom, lessThan(tester.getRect(find.text('Code kopieren')).top));
  });
}
