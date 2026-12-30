import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/geschichte/ankunft/ankunft.dart';
import 'package:mordakte/geschichte/ankunft/stand.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';

import '../../bild/store_werkbank.dart';
import 'einblendung.dart';
import 'szenen.dart';

/// Ein Takt des Liedes: vier Schläge bei 96 je Minute.
const liedtakt = 2.5, _s = liedtakt / 4;

/// Spielt Augenblick [i] im Anfang von [kapitel], ohne Text und Knöpfe. [vor] Sekunden sind schon vergangen, wenn der Film
/// dazukommt. Gedrückt wird zu den Zeiten in [druck]; gehalten und gewischt wird von selbst, [flink] mal so schnell, und
/// dann ist [schon] davon schon getan.
Future<Ablauf> _anfang(Werkbank w, String kapitel, int i, {double vor = 1.2, List<double> druck = const [], double flink = 1, double schon = 0}) async {
  final k = await w.kapitel(kapitel), bild = Ankunft.neu(kapitel, detektivAussehen(MetaStore.memory())), stand = Ankunftsstand();
  addTearDown(stand.dispose);
  bild
    ..l = lookupL(Locale(w.sprache))
    ..saetze = [for (final z in k.kapitel.vorspann) z.text];
  final tat = bild.ablauf[i].tat;
  for (var j = 1; j <= i; j++) {
    stand
      ..istFertig()
      ..vor(3, laeuft: false)
      ..beginne(j);
  }
  final offen = [...druck];
  var her = -vor;

  void schritt(double s) {
    her += s;
    var laeuft = false;
    if (tat != null && stand.getan < 1) {
      switch (tat.griff) {
        case Griff.tippen:
          if (offen.isNotEmpty && her >= offen.first && stand.mal < tat.mal) {
            offen.removeAt(0);
            stand
              ..mal += 1
              ..seit = 0
              ..getan = stand.mal / tat.mal;
          }
        case Griff.treffen:
          stand.pendel = -math.cos((stand.her(i) - tat.ab) / tat.takt * math.pi);
          if (offen.isNotEmpty && her >= offen.first && stand.mal < tat.mal) {
            offen.removeAt(0);
            stand
              ..mal += 1
              ..seit = 0
              ..getan = stand.mal / tat.mal;
          }
        case Griff.halten || Griff.ziehen:
          laeuft = her >= -vor + 0.2;
          if (laeuft) stand.getan = math.min(1, math.max(stand.getan, schon) + s / tat.dauer * stand.tempo * flink);
        case Griff.wischen:
          if (her >= 0) {
            final r = tat.hin!, q = stand.getan * tat.mal, wo = Offset(r.left + r.width * (0.5 - 0.5 * math.cos(q * math.pi)), r.top + r.height * stand.getan);
            stand
              ..hand = wo
              ..getan = math.min(1, math.max(stand.getan, schon) + s / 0.7 / tat.mal * flink);
            if (stand.spuren.isEmpty || (stand.spuren.last - wo).distance > 0.02) stand.spuren.add(wo);
          }
      }
    }
    stand.vor(s, laeuft: laeuft);
    if (stand.getan >= 1 && tat != null && (tat.griff != Griff.tippen && tat.griff != Griff.treffen || stand.seit > tat.pause)) stand.istFertig();
  }

  for (var s = 0.0; s < vor; s += 1 / 30) {
    schritt(1 / 30);
  }
  await w.zeige(ColoredBox(color: Colors.black, child: CustomPaint(size: Size.infinite, painter: Ankunftsmaler(bild, stand))));
  return (_) async => schritt(1 / 30);
}

/// Was auf dem Knopf steht, steht hier über dem Bild.
Szene _szene(String name, String akte, double takte, String de, String en, Future<Ablauf> Function(Werkbank w) tun, {double von = 0.15, bool oben = false}) =>
    Szene(name, akte: akte, dauer: takte * liedtakt, zeilen: [Zeile(de, en, von: von, oben: oben)], tun: tun);

/// Vierter Film: die große Geschichte. Gezeigt werden nur Anfänge, und davon nie, wonach das Kapitel fragt.
final kapitelanfaenge = {
  for (final s in [
    _szene('k01_schnee', 'schlosskeller', 2, 'Der Fall ist gelöst.|Etwas fehlt.', 'The case is solved.|Something is missing.', (w) => _anfang(w, 'geschichte_05', 0, vor: 1.6), von: 0.8),
    _szene('k02_scheibe', 'nachtexpress', 2, 'Jeder Fall fängt|mit dir an.', 'Every case begins|with you.', (w) => _anfang(w, 'geschichte_06', 3, flink: 0.5), von: 0.6),
    _szene('k03_schild', 'ravensmoor', 1, 'Schild|annageln.', 'Nail up|the sign.', (w) => _anfang(w, 'geschichte_02', 0, druck: const [0, _s, 2 * _s])),
    _szene('k04_radio', 'sendeschluss', 1, 'Sender|suchen.', 'Find|the station.', (w) => _anfang(w, 'geschichte_03', 2, vor: 1.4, flink: 0.9)),
    _szene('k05_kaffee', 'abendfrieden', 1, 'Kaffee|einschenken.', 'Pour|the coffee.', (w) => _anfang(w, 'geschichte_04', 5, druck: const [0, _s, 2 * _s, 3 * _s])),
    _szene('k06_leute', 'ravensmoor', 1, 'Mehr|Leute!', 'More|people!', (w) => _anfang(w, 'geschichte_07', 3, vor: 2.2, druck: const [-_s, _s, 2 * _s])),
    _szene('k07_schneiden', 'siegel', 1, 'Das Band|schneiden.', 'Cut|the tape.', (w) => _anfang(w, 'geschichte_09', 1, vor: 1.4, druck: const [0, _s, 2 * _s])),
    _szene('k08_schlange', 'gewoelbe', 1, 'Nach vorn|gehen.', 'Go|to the front.', (w) => _anfang(w, 'geschichte_10', 0, vor: 1.6, flink: 1.6, schon: 0.2)),
    _szene('k09_atem', 'sendeschluss', 1, 'Den Atem|anhalten.', 'Hold|your breath.', (w) => _anfang(w, 'geschichte_11', 3, vor: 2.6, flink: 1.6)),
    _szene('k10_tal', 'nachtexpress', 1, 'Ins Tal|horchen.', 'Listen|to the valley.', (w) => _anfang(w, 'geschichte_12', 1, vor: 1.6, flink: 1.8)),
    _szene('k11_krapfen', 'blue_palm', 1, 'Kräftig|hineinbeißen.', 'Take|a big bite.', (w) => _anfang(w, 'geschichte_14', 0, vor: 1.5, druck: const [0, _s, 3 * _s])),
    _szene('k12_klopfen', 'gewoelbe', 1, 'Laut|klopfen.', 'Knock|loudly.', (w) => _anfang(w, 'geschichte_15', 2, vor: 1.8, druck: const [0, _s, 2 * _s])),
    _szene('k13_lochen', 'nachtexpress', 1, 'Ganz langsam|lochen.', 'Punch it|very slowly.', (w) => _anfang(w, 'geschichte_16', 2, druck: const [-_s, _s, 2 * _s])),
    _szene('k14_sitzen', 'abendfrieden', 1, 'Neun Monate|sitzen.', 'Sit|for nine months.', (w) => _anfang(w, 'geschichte_17', 1, vor: 0.8, flink: 3)),
    _szene('k15_fahren', 'siegel', 1, 'Nach Silberhau|fahren.', 'Drive|to Silberhau.', (w) => _anfang(w, 'geschichte_18', 2, vor: 1.4, flink: 1.6)),
    _szene('k16_eis', 'blue_palm', 1, 'Eiswürfel|hineinwerfen.', 'Throw in|an ice cube.', (w) => _anfang(w, 'geschichte_19', 0, druck: const [0, _s, 2 * _s])),
    _szene('k17_nichts', 'blue_palm', 1, 'Nicht|arbeiten.', 'Do not|work.', (w) => _anfang(w, 'geschichte_20', 1, vor: 1.6, flink: 1.8)),
    _szene('k18_fallen', 'siegel', 1, 'Fallen|lassen.', 'Let it|drop.', (w) => _anfang(w, 'geschichte_22', 0, vor: 1.4, druck: const [-_s, _s / 2, 2 * _s])),
    _szene('k19_zaehlen', 'ravensmoor', 1, 'Alle|abzählen.', 'Count|everyone.', (w) => _anfang(w, 'geschichte_24', 2, vor: 1.2, flink: 1.8)),
    _szene('k20_oben', 'schlosskeller', 1, 'Nach oben|sehen.', 'Look|up.', (w) => _anfang(w, 'geschichte_23', 0, vor: 1.4, flink: 2.6)),
    const Szene('k21_schluss', akte: 'ravensmoor', dauer: 4 * liedtakt, zeilen: [Zeile('Die andere Hälfte. Eine Geschichte in 96 Kapiteln', 'The Other Half. One story in 96 chapters')]),
  ])
    s.name: s,
};
