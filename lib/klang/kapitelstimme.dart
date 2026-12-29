import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:mordakte_klang/mordakte_klang.dart' show musikDatei;

import '../app/einmal.dart';
import 'aufnahmen.dart';
import 'klang.dart';

/// Die Stimmen eines Ermittlungskapitels, Zeile für Zeile. Alle Aufnahmen eines
/// Kapitels liegen in einer einzigen Datei, dem Band
/// (`assets/klang/stimme/<kapitel>/zeilen.band`, gepackt von
/// `werkstatt/stimme.py baender`): vier Byte Länge des Verzeichnisses, das
/// Verzeichnis `{Prüfsumme: [Anfang, Länge, ms, Geräusche]}`, dahinter die
/// Aufnahmen. Geräusche fallen wie in den Szenen der Akten ([Einsatz]).
///
/// Eine Aufnahme gilt nur für ihre Person und ihren Wortlaut. Fehlt sie, bleibt
/// die Zeile stumm, und wer spielt, liest selbst ([lesezeit]).
class Kapitelstimme extends ChangeNotifier {
  Kapitelstimme._(this.kapitel, this._band, this._zeilen, this._ab);

  /// Kapitel ohne Band: Alle Zeilen bleiben stumm.
  Kapitelstimme.stumm(this.kapitel) : _band = Uint8List(0), _zeilen = const {}, _ab = 0;

  final String kapitel;
  final Uint8List _band;
  final Map<int, (int ab, int laenge, int ms, List<Einsatz> klaenge)> _zeilen;
  final int _ab;

  int _auftrag = 0;
  int? _spricht;
  bool _weg = false;

  /// Datei des Bands in der Sprache der App.
  static String datei(String kapitel) {
    final sprache = Aufnahmen.instanz.sprache;
    return 'assets/klang/stimme/${sprache == 'de' ? '' : '$sprache/'}$kapitel/zeilen.band';
  }

  /// Die Bänder, die in dieser Fassung stecken.
  static final _dabei = Einmal<Set<String>>();
  static Future<Set<String>> _bestand() async => {
        for (final d in (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets())
          if (d.endsWith('.band')) d,
      };

  /// Holt das Band zu [kapitel] (`ravensmoor_01`).
  static Future<Kapitelstimme> laden(String kapitel) async {
    final pfad = datei(kapitel);
    if (!(Aufnahmen.instanz.da?.call(pfad) ?? true)) return Kapitelstimme.stumm(kapitel);
    // Der Web-Fassung fehlen manche Stimmen (tool/stimmen/einordnen.py): gar nicht erst danach fragen.
    if (kIsWeb && !(await _dabei.hole(_bestand)).contains(pfad)) return Kapitelstimme.stumm(kapitel);
    try {
      final stimme = Kapitelstimme.aus(kapitel, await Klang.instanz.rohdaten(pfad));
      // Handys holen die Geräusche des Kapitels, bevor die erste Zeile sie braucht.
      Aufnahmen.instanz.bald?.call({
        for (final (_, _, _, klaenge) in stimme._zeilen.values)
          for (final e in klaenge)
            if (Klang.szenenDatei(e.klang) case final d?) 'assets/klang/${musikDatei(d)}',
      });
      return stimme;
    } catch (_) {
      return Kapitelstimme.stumm(kapitel);
    }
  }

  @visibleForTesting
  factory Kapitelstimme.aus(String kapitel, Uint8List band) {
    final kopf = ByteData.sublistView(band).getUint32(0, Endian.little);
    final roh = jsonDecode(utf8.decode(Uint8List.sublistView(band, 4, 4 + kopf))) as Map<String, dynamic>;
    return Kapitelstimme._(kapitel, band, {
      for (final MapEntry(:key, value: [int ab, int laenge, int ms, ...rest]) in roh.entries)
        int.parse(key): (ab, laenge, ms, [if (rest case [final List<Object?> klaenge]) ...klaenge.map(einsatzAus)]),
    }, 4 + kopf);
  }

  static int _summe(String? wer, String text) => Aufnahmen.pruefsumme('${wer ?? ''}: $text');

  /// Gibt es überhaupt Stimmen zu diesem Kapitel?
  bool get gibtEs => _zeilen.isNotEmpty;

  /// Ist diese Zeile eingesprochen?
  bool hat(String? wer, String text) => _zeilen.containsKey(_summe(wer, text));

  /// Die Aufnahme dieser Zeile, für Stimmen, die nicht der Reihe nach reden
  /// ([Klang.ruf]).
  Uint8List? daten(String? wer, String text) => switch (_zeilen[_summe(wer, text)]) {
        (final stelle, final laenge, _, _) => Uint8List.sublistView(_band, _ab + stelle, _ab + stelle + laenge),
        null => null,
      };

  /// Klingt gerade diese Zeile? Für die Lautwellen am Bild der Person.
  bool klingt(String? wer, String text) => _spricht != null && _spricht == _summe(wer, text);

  bool get spricht => _spricht != null;

  /// So lange dauert die Zeile: die Aufnahme, sonst die Zeit zum Lesen.
  Duration dauer(String? wer, String text) => switch (_zeilen[_summe(wer, text)]) {
        (_, _, final ms, final klaenge) => Duration(milliseconds: klaenge.fold(ms, (summe, e) => summe + e.halt)),
        null => lesezeit(text),
      };

  /// Rund 200 Wörter in der Minute, nie kürzer als anderthalb Sekunden.
  static Duration lesezeit(String text) => Duration(milliseconds: 900 + 300 * RegExp(r'\S+').allMatches(text).length.clamp(2, 200));

  /// Spricht die Zeile. Was vorher klang, hört auf. `true`, wenn sie zu Ende
  /// kam; `false` ohne Aufnahme, bei abgeschaltetem Ton oder wenn jemand
  /// weiterblättert. [ab] beginnt mitten in der Zeile, etwa auf einem Tonband.
  Future<bool> sprich(String? wer, String text, {Duration ab = Duration.zero}) async {
    final summe = _summe(wer, text);
    final zeile = _zeilen[summe];
    final auftrag = ++_auftrag;
    if (zeile == null || _weg) {
      _still();
      return false;
    }
    final (stelle, laenge, _, klaenge) = zeile;
    _spricht = summe;
    notifyListeners();
    Klang.instanz.stimmeSpricht(true);
    final fertig = await Klang.instanz.sprichDaten('$kapitel/$summe', Uint8List.sublistView(_band, _ab + stelle, _ab + stelle + laenge), einsaetze: [for (final e in klaenge) if (e.ms >= ab.inMilliseconds) e], ab: ab);
    if (auftrag != _auftrag) return false;
    _spricht = null;
    Klang.instanz.stimmeSpricht(false);
    if (!_weg) notifyListeners();
    return fertig;
  }

  /// Spricht mehrere Zeilen nacheinander. [vor] meldet, welche gerade dran ist.
  /// Zeilen ohne Aufnahme bleiben ihre [lesezeit] lang stehen, ebenso alle bei
  /// abgeschaltetem Ton. `true`, wenn die letzte zu Ende kam.
  Future<bool> sprichAlle(Iterable<(String? wer, String text)> zeilen, {ValueChanged<int>? vor}) async {
    for (final (i, (wer, text)) in zeilen.indexed) {
      vor?.call(i);
      final meiner = _auftrag + 1;
      final gesprochen = await sprich(wer, text);
      if (meiner != _auftrag || _weg) return false;
      await _warte(gesprochen ? const Duration(milliseconds: 220) : lesezeit(text));
      if (meiner != _auftrag || _weg) return false;
    }
    return true;
  }

  /// Die Luft zwischen zwei Zeilen. Wer abbricht, wartet sie nicht mehr ab.
  (Timer, Completer<void>)? _luft;

  Future<void> _warte(Duration dauer) {
    final c = Completer<void>();
    _luft = (Timer(dauer, c.complete), c);
    return c.future;
  }

  /// Bricht ab, etwa wenn jemand weiterblättert.
  void stopp() {
    _auftrag++;
    if (_luft case (final uhr, final c)? when !c.isCompleted) {
      uhr.cancel();
      c.complete();
    }
    _luft = null;
    _still();
  }

  void _still() {
    if (_spricht == null) return;
    _spricht = null;
    Klang.instanz
      ..aufnahmeStopp()
      ..stimmeSpricht(false);
    if (!_weg) notifyListeners();
  }

  @override
  void dispose() {
    _weg = true;
    stopp();
    super.dispose();
  }
}
