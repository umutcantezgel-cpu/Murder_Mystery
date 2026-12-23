import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../party_widgets/hilfe.dart';
import 'durchspielen.dart';
import 'hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final nur = Platform.environment['AUFTRAG'];
  for (final a in auftraege()) {
    if (nur != null && nur != a.id) continue;
    // Jeder Auftrag einmal ganz, abwechselnd auf dem Handy und am PC, mit jeder Entscheidung.
    testWidgets('${a.id} lässt sich ganz durchspielen', (t) async {
      final hoch = a.nr.isEven;
      t.view.physicalSize = hoch ? const Size(390, 844) : const Size(1280, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final meta = await spieleDurch(t, a, wahl: a.wahl.isEmpty ? 0 : a.nr % a.wahl.length, falschAntworten: a.nr % 3 == 0);
      expect(meta.beschattung(a.id), a.nr % 3 == 0 ? 3 : 7);
      expect(meta.beschattungsbildVon(a.id), isNotNull);
      if (a.wahl.isNotEmpty) expect(meta.beschattungMerker, contains(a.wahl[a.nr % a.wahl.length].id));
    });
  }
}
