import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geruecht/seite.dart' show GeruechtrundeTisch, GeruechtrundeTischState;
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/gesucht/gemeinsam/seite.dart' show FahndungsrundeTisch, FahndungsrundeTischState;
import 'package:mordakte/gesucht/gemeinsam/tisch.dart';
import 'package:mordakte/hotel/gemeinsam/seite.dart' show HotelrundeTisch, HotelrundeTischState;
import 'package:mordakte/hotel/gemeinsam/tisch.dart';
import 'package:mordakte/alibi/gemeinsam/seite.dart' show AlibirundeTisch, AlibirundeTischState;
import 'package:mordakte/augenzeuge/gemeinsam/seite.dart' show ZeugenrundeTisch, ZeugenrundeTischState;
import 'package:mordakte/augenzeuge/gemeinsam/tisch.dart' show Zeugentisch;
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/nummern/butler.dart';
import 'package:mordakte/bunterabend/nummern/tat.dart';
import 'package:mordakte/bunterabend/seite.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/bunterabend/vorrat.dart';
import 'package:mordakte/bunterabend/zwischen.dart';

import 'kleine_hilfe.dart';
import 'mitspieler.dart';
import '../butler/koenner.dart' as koenner;

/// Spielt einen Abend an einem einzigen Gerät, mit echten Tippern überall dort, wo das Gerät weitergegeben wird.
class Reihumspiel {
  Reihumspiel(this.t, this.vorrat, this.w, {this.zeige, this.pruefe});
  final WidgetTester t;
  final Bunterabendvorrat vorrat;
  final math.Random w;

  /// Bekommt jede neue Seite unter einem Namen, für Bilder.
  final Future<void> Function(String was)? zeige;

  /// Läuft, solange das Gerät zwischen zwei Leuten liegt.
  final void Function(String wer)? pruefe;

  final List<Nummernart> gespielt = [];

  /// Wie oft das Gerät jemandem in die Hand gegeben wurde.
  final Map<String, int> uebergaben = {};

  BunterabendTischState get seite => t.state(find.byType(BunterabendTisch));
  Buntertisch get tisch => seite.tisch;
  bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  Future<void> warte([int mal = 4, int ms = 90]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(Duration(milliseconds: ms));
    }
    expect(t.takeException(), isNull);
  }

  Future<void> tippe(String key) async {
    for (var i = 0; i < 40 && !zeigt(key); i++) {
      await warte(1);
    }
    var wo = find.byKey(ValueKey(key));
    expect(wo, findsWidgets, reason: 'Knopf $key ${find.byType(BunterabendTisch).evaluate().isEmpty ? '' : '${tisch.phase} ${tisch.programm.elementAtOrNull(tisch.nr)}'}');
    // Beim Wechsel der Seiten steht die alte noch kurz daneben.
    await warte(5);
    wo = find.byKey(ValueKey(key)).hitTestable();
    if (wo.evaluate().isEmpty) {
      wo = find.byKey(ValueKey(key));
      await Scrollable.ensureVisible(t.element(wo.first), alignment: 0.5);
    }
    await warte(1);
    await t.tap(wo.first);
    await warte(2);
  }

  Future<void> spiele() async {
    var stand = '', gleich = 0;
    while (tisch.laeuft) {
      final jetzt = '${tisch.schritt} ${tisch.nummernzuege.length} ${tisch.nummernlauf} ${tisch.antworten.length} ${tisch.verdacht.length} ${tisch.ort} ${seite.meineId}';
      gleich = jetzt == stand ? gleich + 1 : 0;
      stand = jetzt;
      if (gleich > 40) fail('Der Abend hängt: ${tisch.phase} ${tisch.art} $jetzt');
      await _schritt();
    }
    await warte(20);
  }

  Future<void> _schritt() async {
    final art = tisch.art;
    if (zeigt('reihum-weiter')) {
      await warte(12);
      await zeige?.call('${art.name}_vorher');
      return tippe('reihum-weiter');
    }
    if (zeigt('reihum-ich')) {
      pruefe?.call(seite.meineId);
      await warte(14);
      await zeige?.call('uebergabe_${tisch.phase.name}_${art.name}');
      await tippe('reihum-ich');
      uebergaben[seite.meineId] = (uebergaben[seite.meineId] ?? 0) + 1;
      return;
    }
    final ich = seite.meineId;
    switch (tisch.phase) {
      case Buntphase.zwischen:
        if (!gespielt.contains(art)) gespielt.add(art);
        await zeige?.call('${art.name}_spiel');
        switch (art) {
          case Nummernart.vonuns:
            await tippe('vonuns-${w.nextInt(tisch.leute.length)}');
          case Nummernart.glas:
            await warte(90, 100);
            await tippe('glas-gib');
          case Nummernart.zwoelf:
            await tippe('zwoelf-los');
            await warte(70, 100);
            await tippe('zwoelf-jetzt');
          case Nummernart.butler:
            await warte(10);
            await koenner.dieneMit(t, t.state<ButlernummerState>(find.byType(Butlernummer)).werk!);
            expect(tisch.antworten[ich] ?? 0, lessThan(1000), reason: 'der Könner patzt nicht');
          case Nummernart.teilen:
            await teileTorte(t, schief: 12);
          case Nummernart.fehlt:
            await findeWasFehlt(t);
          case Nummernart.monokel:
            await maleMonokel(t, ei: 0.02 * tisch.antworten.length);
          case Nummernart.applaus:
            await klatscheNach(t, daneben: 20 * tisch.antworten.length);
          default:
            await tippe('tat-los');
            final haus = t.state<TatorthausState>(find.byType(Tatorthaus)), nr = tisch.nr;
            for (var i = 0; i < 2000 && tisch.phase == Buntphase.zwischen && tisch.nr == nr && !tisch.antworten.containsKey(ich); i++) {
              await t.pump(const Duration(milliseconds: 40));
              if (haus.mounted && haus.siehtDieb != null) await t.tap(find.byKey(ValueKey('tat-fenster-${haus.siehtDieb}')));
            }
            expect(tisch.antworten[ich] ?? 0, lessThan(Tatort.diebe * 400));
        }
        await warte(3);
      case Buntphase.nummer:
        if (!gespielt.contains(art)) gespielt.add(art);
        final innen = tisch.nummer!, phase = switch (innen) { final Zeugentisch z => z.phase.name, final Geruechttisch g => g.phase.name, final Fahndungstisch f => f.phase.name, final Gaestetisch g => g.phase.name, _ => '' };
        await warte(3);
        await zeige?.call('${art.name}_$phase${tisch.nummernzuege.lastOrNull?.was.firstOrNull}');
        final void Function(List<Object?>) zieh = switch (innen) {
          Zeugentisch() => t.state<ZeugenrundeTischState>(find.byType(ZeugenrundeTisch, skipOffstage: false)).ziehFrei,
          Geruechttisch() => t.state<GeruechtrundeTischState>(find.byType(GeruechtrundeTisch, skipOffstage: false)).ziehFrei,
          Fahndungstisch() => t.state<FahndungsrundeTischState>(find.byType(FahndungsrundeTisch, skipOffstage: false)).ziehFrei,
          Gaestetisch() => t.state<HotelrundeTischState>(find.byType(HotelrundeTisch, skipOffstage: false)).ziehFrei,
          _ => t.state<AlibirundeTischState>(find.byType(AlibirundeTisch, skipOffstage: false)).ziehFrei,
        };
        if (zugFuer(innen, ich, w) case final was?) zieh(was);
        await warte(3);
      case Buntphase.kulisse:
        if (tisch.ort == null) {
          await tippe('ort-${vorrat.staffel.folgen[tisch.folge!].orte[tisch.offeneOrte.first].ort.name}');
          await zeige?.call('gefunden');
        } else {
          await tippe(tisch.funde.length.isEven ? 'vorhang-zeigen' : 'vorhang-behalten');
        }
      case Buntphase.verdacht:
        await tippe('verdaechtig-${tisch.fall!.tat}');
        await zeige?.call('anklage');
        await tippe('vorhang-klage');
      case Buntphase.ende:
      default:
        await warte(12);
        await zeige?.call('${tisch.phase.name}_${art.name}');
        await tippe('bunt-weiter');
    }
  }
}
