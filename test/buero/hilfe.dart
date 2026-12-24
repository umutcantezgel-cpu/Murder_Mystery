import 'package:flutter/services.dart';
import 'package:mordakte/buero/besuch.dart';
import 'package:mordakte/buero/leben.dart';
import 'package:mordakte/buero/moebel.dart';
import 'package:mordakte/buero/stand.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/daten.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ein Büro ohne Oberfläche, mit allem, was in `content/buero/` steht.
class Bueroprobe {
  Bueroprobe._(this.daten, this.katalog, this.buch, this.meta);
  final PartyDaten daten;
  final Moebelkatalog katalog;
  final Besuchsbuch buch;
  final MetaStore meta;

  static Future<Bueroprobe> laden() async {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    final daten = await Ermittlungen.ort('detektei');
    return Bueroprobe._(daten, await Moebelkatalog.laden(daten), await Besuchsbuch.laden(), await MetaStore.load());
  }

  Buero buero({Map<String, Object?> stand = const {}, int sterne = 999, bool Function(String)? geloest, void Function(Map<String, Object?>)? sichern}) =>
      Buero(katalog, Grundriss.von(daten), stand, sterne: () => sterne, geloest: geloest ?? (_) => true, sichern: sichern);

  Bueroleben leben(Buero b, {DateTime? jetzt, Set<String> offen = const {}}) => Bueroleben(b, buch, meta, jetzt: jetzt ?? DateTime(2026, 5, 4, 11), offen: offen);
}
