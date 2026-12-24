import 'dart:io';

import 'package:mordakte/ermittlung/gemeinsam/ablage.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/geschichte/gericht_lage.dart';
import 'package:mordakte/geschichte/verhandlung.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';

/// Jemand auf der Bank, ohne Oberfläche: spielt nach den Regeln mit und kennt immer den neuesten Stand.
class Bankgast {
  Bankgast(this.runde);
  final Ermittlungsrunde runde;
  late Gerichtslage lage;
  late Zugfolge folge;
  int _da = 0;

  String get id => runde.ich;

  void setzDich(Verhandlung v) {
    lage = Gerichtslage(v, lauf: runde.kapitel!.lauf);
    folge = runde.verhandle(darf: (z) {
      _hole();
      return lage.darf(z);
    })
      ..addListener(_hole);
    runde.tut('gericht');
  }

  void _hole() {
    folge.zuege.skip(_da).forEach(lage.wende);
    _da = folge.laenge;
  }

  List<Fakt> get hand => lage.handVon(id);
  List<Ergaenzung> get passende => [for (final a in lage.p.satz.antworten) if (hand.any((f) => f.id == a.fakt)) a];
}

/// Eine Runde über ein Relais auf diesem Rechner: Die Oberfläche gehört Ben, die anderen spielen ohne mit.
class Bankrunde {
  Bankrunde._(this._relais, this.ben, this.gaeste);
  final PhoenixAttrappe _relais;
  final Ermittlungsrunde ben;
  final List<Bankgast> gaeste;

  static Future<Bankrunde> starten({LookDef ben = const LookDef(), List<(String, LookDef)> gaeste = const [('Mira', LookDef())]}) async {
    HttpOverrides.global = null;
    final relais = await PhoenixAttrappe.starten();
    final relay = RelayParameter(url: relais.url, schluessel: relais.schluessel);
    RundenAblage.relayZumPruefen = relay;
    final chef = await (await RundenAblage.laden()).oeffnen('Ben', ben);
    if (gaeste.length > 3) chef.gruppe.maxLeute = gaeste.length + 1;
    final alle = <Bankgast>[];
    for (final (name, look) in gaeste) {
      alle.add(Bankgast(Ermittlungsrunde(await Gruppe.beitreten(chef.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(name, look)), name: name, look: look)));
      await bis(() => chef.gruppe.klopfendeJetzt.isNotEmpty);
      chef.gruppe.aufnehmen(chef.gruppe.klopfendeJetzt.first.id);
      await bis(() => chef.anwesend.length == alle.length && alle.last.runde.anwesend.length == alle.length);
    }
    return Bankrunde._(relais, chef, alle);
  }

  static Future<void> bis(bool Function() da) async {
    for (var i = 0; i < 150 && !da(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    if (!da()) throw StateError('Die Runde kommt nicht zusammen.');
  }

  Future<void> schliessen() async {
    for (final r in [ben, for (final g in gaeste) g.runde]) {
      await r.verlassen().timeout(const Duration(seconds: 1), onTimeout: () {});
    }
    await _relais.schliessen().timeout(const Duration(seconds: 1), onTimeout: () {});
  }
}
