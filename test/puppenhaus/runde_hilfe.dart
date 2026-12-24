import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart';
import 'package:mordakte/puppenhaus/gemeinsam/lage.dart';
import 'package:mordakte/puppenhaus/haeuser.dart';

/// Jemand am Puppenhaus, ohne Oberfläche: spielt nach den Regeln mit und kennt immer den neuesten Stand.
class Tischgast {
  Tischgast(this.runde, this.welt);
  final Ermittlungsrunde runde;
  final Puppenwelt welt;
  late Diebesrunde lage;
  late Zugfolge folge;
  int _da = 0;

  String get id => runde.ich;

  void setzDich() {
    lage = Diebesrunde(lies: welt.nacht);
    _da = 0;
    folge = runde.verhandle(darf: (z) {
      _hole();
      return lage.darf(z);
    })
      ..addListener(_hole);
    runde.tut('puppen');
  }

  void _hole() {
    folge.zuege.skip(_da).forEach(lage.wende);
    _da = folge.laenge;
  }

  void ziehe(List<Object?> was) => folge.bestehe(was);
}

/// Plant auf der offenen Planerseite eine Nacht in [haus]: probiert Wege, bis einer aufgeht, und nimmt die erste Ausrede,
/// die passt.
Future<void> planeNacht(WidgetTester t, String haus) async {
  Finder key(String k) => find.byKey(ValueKey(k));
  Future<void> tippe(String k) async {
    await t.ensureVisible(key(k));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(key(k), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 400));
  }

  String? frage() => (find.textContaining(RegExp('Wohin gehst du|where do you go')).evaluate().firstOrNull?.widget as Text?)?.data;
  Future<bool> geh(int schritt) async {
    if (schritt == 4) return find.textContaining(RegExp('Wo willst du gewesen sein|Where do you claim')).evaluate().isNotEmpty;
    for (var r = 0; r < 6; r++) {
      final vorher = frage();
      await tippe('zimmer-$r');
      if (vorher == frage()) continue;
      if (await geh(schritt + 1)) return true;
      await tippe('plan-zurueck');
    }
    return false;
  }

  await tippe('haus-$haus');
  expect(await geh(1), isTrue, reason: 'ein Weg führt ans Ziel');
  for (var r = 0; r < 6 && key('plan-fertig').evaluate().isEmpty; r++) {
    await tippe('zimmer-$r');
  }
  expect(key('plan-fertig'), findsOneWidget);
}
