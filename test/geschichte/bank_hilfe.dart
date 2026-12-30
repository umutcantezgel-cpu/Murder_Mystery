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
  Bankrunde._(this._relais, this.ben, this.gaeste, [this.wand]);
  final PhoenixAttrappe _relais;
  final Ermittlungsrunde ben;
  final List<Bankgast> gaeste;

  /// Der große Bildschirm, wenn einer mit in der Runde hängt.
  final Ermittlungsrunde? wand;

  /// Bei [alsBuehne] ist Bens Gerät der große Bildschirm, bei [mitBuehne] hängt einer dabei, und Ben spielt mit.
  static Future<Bankrunde> starten({LookDef ben = const LookDef(), List<(String, LookDef)> gaeste = const [('Mira', LookDef())], bool alsBuehne = false, bool mitBuehne = false}) async {
    HttpOverrides.global = null;
    final relais = await PhoenixAttrappe.starten();
    final relay = RelayParameter(url: relais.url, schluessel: relais.schluessel);
    RundenAblage.relayZumPruefen = relay;
    final chef = await (await RundenAblage.laden()).oeffnen('Ben', ben, buehne: alsBuehne);
    if (gaeste.length > 3 || mitBuehne) chef.gruppe.maxLeute = gaeste.length + 2;
    final alle = <Bankgast>[];
    for (final (name, look) in gaeste) {
      alle.add(Bankgast(Ermittlungsrunde(await Gruppe.beitreten(chef.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(name, look)), name: name, look: look)));
      // Eine Bühne lässt alle von selbst herein.
      if (!alsBuehne) {
        await bis(() => chef.gruppe.klopfendeJetzt.isNotEmpty);
        chef.gruppe.aufnehmen(chef.gruppe.klopfendeJetzt.first.id);
      }
      await bis(() => chef.anwesend.length == alle.length && alle.last.runde.anwesend.length == alle.length - (alsBuehne ? 1 : 0));
    }
    if (mitBuehne) {
      final wand = Ermittlungsrunde(await Gruppe.beitreten(chef.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil('Bühne', const LookDef(), buehne: true)), name: 'Bühne', look: const LookDef(), buehne: true);
      await bis(() => chef.gruppe.klopfendeJetzt.isNotEmpty);
      chef.gruppe.aufnehmen(chef.gruppe.klopfendeJetzt.first.id);
      await bis(() => chef.hatBuehne && wand.anwesend.length == alle.length + 1);
      return Bankrunde._(relais, chef, alle, wand);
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
    for (final r in [ben, for (final g in gaeste) g.runde, ?wand]) {
      await r.verlassen().timeout(const Duration(seconds: 1), onTimeout: () {});
    }
    await _relais.schliessen().timeout(const Duration(seconds: 1), onTimeout: () {});
  }
}
