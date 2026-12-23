import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LText;
import 'package:mordakte_core/sprache.dart';

import 'gen/app_localizations.dart';

/// Sprache der App: Oberfläche (`L`) und Inhalte (`content/sprachen/`).
///
/// Beim Start setzt `Sprachwahl.starten` die gewählte Sprache oder die des Geräts; ohne diesen
/// Aufruf (Tests, Werkzeuge) gilt Deutsch. Zum Ausprobieren: `flutter run --dart-define=SPRACHE=en`.
final ValueNotifier<String> sprache = _sprache();

/// Die klassischen Fälle tragen ihre Sprachen in [LText]; sie folgen der Sprache der App.
ValueNotifier<String> _sprache() {
  final s = ValueNotifier(const String.fromEnvironment('SPRACHE', defaultValue: 'de'));
  void folge() => LText.sprache = s.value;
  folge();
  return s..addListener(folge);
}

/// Oberflächentexte in der Sprache der App, für Stellen ohne `BuildContext` und für Bildschirme,
/// die auch ohne Lokalisierung im Baum laufen.
L get oberflaeche => _oberflaeche[sprache.value] ??= lookupL(Locale(sprache.value));
final Map<String, L> _oberflaeche = {};

/// [bundle] in der Sprache der App. Jeder Leser von Inhalten, die jemand zu sehen bekommt, liest
/// darüber; auf Deutsch ist es das Bündel selbst.
AssetBundle inhalte(AssetBundle bundle) {
  if (sprache.value == 'de' || bundle is SprachBuendel) return bundle;
  final je = _buendel[bundle] ??= {};
  return je[sprache.value] ??= SprachBuendel(bundle, sprache.value);
}

final Expando<Map<String, SprachBuendel>> _buendel = Expando();

/// Der klassische Fall [fall] (`content/scenarios/`) mit allen Sprachen, in die er übersetzt ist.
/// Anders als die Akten wird er einmal beim Start geladen und kennt darum alle zugleich.
Future<Map<String, Object?>> mitUebersetzungen(Map<String, Object?> fall, AssetBundle bundle) async {
  final felder = Sprachfelder.ausJson(jsonDecode(await bundle.loadString('${SprachBuendel.ordner}/felder.json')) as Map<String, Object?>);
  final akte = Sprachtafel.klassik(fall['id'] as String);
  var ergebnis = fall;
  for (final MapEntry(key: kuerzel, value: tafeln) in felder.tafeln.entries) {
    if (!tafeln.contains(akte)) continue;
    final tafel = await SprachBuendel(bundle, kuerzel)._tafel(akte);
    ergebnis = tafel!.ergaenze(ergebnis, kuerzel) as Map<String, Object?>;
  }
  return ergebnis;
}

/// Ein Bündel, das die Texte unter `content/` beim Lesen übersetzt.
class SprachBuendel extends AssetBundle {
  SprachBuendel(this._basis, this.kennung);

  final AssetBundle _basis;

  /// Kürzel der Sprache, zugleich Ordner unter `content/sprachen/`.
  final String kennung;

  static const ordner = 'content/sprachen';

  late final Future<Sprachfelder> _felder =
      _basis.loadString('$ordner/felder.json').then((t) => Sprachfelder.ausJson(jsonDecode(t) as Map<String, Object?>));
  final Map<String, Future<Sprachtafel?>> _tafeln = {};

  @override
  Future<ByteData> load(String key) => _basis.load(key);

  @override
  Future<T> loadStructuredData<T>(String key, Future<T> Function(String value) parser) => _basis.loadStructuredData(key, parser);

  @override
  Future<T> loadStructuredBinaryData<T>(String key, FutureOr<T> Function(ByteData data) parser) =>
      _basis.loadStructuredBinaryData(key, parser);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final text = await _basis.loadString(key, cache: cache);
    final akte = Sprachtafel.akteVon(key);
    if (akte == null) return text;
    final tafel = await (_tafeln[akte] ??= _tafel(akte));
    if (tafel == null) return text;
    return jsonEncode(tafel.uebersetze(jsonDecode(text), (await _felder).fuer(key)));
  }

  /// Die Tafel einer Akte samt den Texten aller Akten; `null`, solange es sie nicht gibt.
  Future<Sprachtafel?> _tafel(String akte) async {
    final eigen = await _lies(akte);
    if (akte == Sprachtafel.gemeinsam) return eigen;
    final alle = await (_tafeln[Sprachtafel.gemeinsam] ??= _lies(Sprachtafel.gemeinsam));
    return alle == null ? eigen : eigen?.mit(alle) ?? alle;
  }

  Future<Sprachtafel?> _lies(String akte) async {
    if (!((await _felder).tafeln[kennung]?.contains(akte) ?? false)) return null;
    return Sprachtafel.ausJson(jsonDecode(await _basis.loadString('$ordner/$kennung/$akte.json')) as Map<String, Object?>);
  }
}
