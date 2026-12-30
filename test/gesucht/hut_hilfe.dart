import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/gesucht/hut_seite.dart';
import 'package:mordakte/gesucht/runde.dart';

/// Spielt „Der Hut“ über die echten Knöpfe: Zettel schreiben, weitergeben, raten, eintragen.
class Hutspieler {
  Hutspieler(this.t, {int saat = 3, this.zeige}) : z = math.Random(saat);
  final WidgetTester t;
  final math.Random z;
  final Future<void> Function(String was)? zeige;

  bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;
  HutabendState get abend => t.state<HutabendState>(find.byType(Hutabend));

  Future<void> warte([int mal = 3, int ms = 100]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(Duration(milliseconds: ms));
    }
    expect(t.takeException(), isNull);
  }

  Future<void> tippe(String key) async {
    final wo = find.byKey(ValueKey(key));
    expect(wo, findsOneWidget, reason: 'Knopf $key ist nicht da');
    if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
    await warte(1);
    await t.tap(wo);
    await warte(2);
  }

  Future<void> schreibe(String text) async {
    await t.enterText(find.byKey(const ValueKey('hut-feld')), text);
    await t.pump();
    await tippe('hut-rein');
  }

  /// Eine Runde an der Stirn. [trifft] sagt, ob der Zettel erraten wird.
  Future<void> rate(bool Function(int nr) trifft) async {
    await tippe('hut-bereit-los');
    for (var i = 0; i < 80 && !zeigt('gesucht-richtig'); i++) {
      await warte(1);
    }
    var erste = true;
    while (find.byType(Stirnrunde).evaluate().isNotEmpty) {
      if (zeigt('gesucht-richtig')) {
        final nr = t.state<StirnrundeState>(find.byType(Stirnrunde)).begriff;
        await warte(8 + z.nextInt(40));
        if (erste) await zeige?.call('stirn');
        erste = false;
        if (!zeigt('gesucht-richtig')) continue;
        await t.tap(find.byKey(ValueKey(trifft(nr) ? 'gesucht-richtig' : 'gesucht-weiter')));
        await warte(4, 130);
      } else {
        await warte(2);
      }
    }
    expect(zeigt('hut-pruefen'), isTrue, reason: 'Nach der Runde wird nachgesehen.');
  }

  /// Vom geschüttelten Hut bis zum Ende.
  Future<void> spiele() async {
    var runde = -1;
    for (var i = 0; i < 200 && !zeigt('hut-ende'); i++) {
      final s = abend.spiel!;
      if (s.runde != runde) await zeige?.call('bereit_${runde = s.runde}');
      await rate((_) => z.nextDouble() < 0.78);
      if (i == 0) await zeige?.call('pruefen');
      await tippe('hut-eintragen');
    }
    await warte(6);
  }
}
