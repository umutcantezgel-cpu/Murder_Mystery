import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../netz/relay_einstellung.dart';
import '../kapitel.dart';
import 'runde.dart';

/// Was dieses Gerät sich über seine Runde merkt, damit dieselben Leute am nächsten
/// Tag mit demselben Code weiterspielen.
class RundenAblage {
  RundenAblage._(this._p, Json j)
      : geheim = j['geheim'] as String? ?? neuesGruppenGeheimnis(),
        schluessel = j['schluessel'] is String ? unB64(j['schluessel']) : null,
        bekannt = {...?(j['bekannt'] as List?)?.cast<String>()},
        code = j['code'] as String?,
        leute = [for (final e in (j['leute'] as List?) ?? const []) (e as Map).cast<String, Object?>()],
        zuletzt = j['zuletzt'] is Map ? RundenKapitel.aus((j['zuletzt'] as Map).cast<String, Object?>()) : null;

  static const _key = 'mordakte.gemeinsam';

  /// Ein anderes Relais für Tests.
  @visibleForTesting
  static RelayParameter? relayZumPruefen;

  static Future<RundenAblage> laden() async {
    final p = await SharedPreferences.getInstance();
    try {
      return RundenAblage._(p, (jsonDecode(p.getString(_key) ?? '{}') as Map).cast<String, Object?>());
    } catch (e) {
      debugPrint('GEMEINSAM ablage nicht lesbar ($e)');
      return RundenAblage._(p, const {});
    }
  }

  final SharedPreferences _p;

  /// Daran erkennt der Gastgeber die Person wieder; verlässt nur verschlüsselt das Gerät.
  final String geheim;

  /// Nur wenn man selbst eröffnet hat: Aus ihm folgt der Raumcode.
  List<int>? schluessel;
  final Set<String> bekannt;

  /// Code der Runde, bei der man zu Gast war.
  String? code;

  /// Profile der letzten Mitspieler, für das Bild auf der Seite.
  List<Json> leute;
  RundenKapitel? zuletzt;

  void sichern() => _p.setString(
        _key,
        jsonEncode({
          'geheim': geheim,
          if (schluessel case final s?) 'schluessel': b64(s),
          'bekannt': bekannt.toList(),
          'code': ?code,
          'leute': leute,
          'zuletzt': ?zuletzt?.alsJson(),
        }),
      );

  /// Eröffnet die Runde dieses Geräts; war sie schon einmal offen, gilt derselbe Code.
  Future<Ermittlungsrunde> oeffnen(String name, LookDef look, {bool buehne = false}) async {
    final g = await Gruppe.oeffnen(relay: relayZumPruefen ?? relayFuerSeite(), geheim: geheim, profil: Ermittlungsrunde.profil(name, look, buehne: buehne), schluessel: schluessel, bekannt: bekannt);
    schluessel = g.schluessel;
    code = null;
    return _halte(g, name, look, buehne);
  }

  Future<Ermittlungsrunde> anklopfen(String raum, String name, LookDef look, {bool buehne = false}) async {
    final g = await Gruppe.beitreten(raum, relay: relayZumPruefen ?? relayFuerSeite(), geheim: geheim, profil: Ermittlungsrunde.profil(name, look, buehne: buehne));
    code = raum;
    return _halte(g, name, look, buehne);
  }

  Ermittlungsrunde _halte(Gruppe g, String name, LookDef look, bool buehne) {
    final r = Ermittlungsrunde(g, name: name, look: look, buehne: buehne);
    var stand = '';
    void merke() {
      if (r.kapitel case final k? when r.gastgeber) zuletzt = k;
      if (r.gastgeber) bekannt.addAll(g.bekannt);
      if (g.leuteJetzt.isNotEmpty) leute = [for (final m in g.leuteJetzt) if (m.profil['b'] != 1) m.profil];
      final neu = '${zuletzt?.lauf} ${bekannt.length} ${leute.length} $code';
      if (neu == stand) return;
      stand = neu;
      sichern();
    }

    r.addListener(merke);
    merke();
    return Ermittlungsrunde.laufend.value = r;
  }
}
