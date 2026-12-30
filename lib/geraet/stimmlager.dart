import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show State, StatefulWidget;
import 'package:shared_preferences/shared_preferences.dart';

import '../netz/web_adresse.dart';
import 'lagerplatz_io.dart' if (dart.library.js_interop) 'lagerplatz_web.dart';

/// Was das Laden gerade aufhält. Ohne Netz versucht es das Lager von selbst wieder.
enum StimmHindernis { netz, speicher }

/// Wie weit die Stimmen eines Kapitels geladen sind, in Bytes.
typedef StimmStand = ({int da, int gesamt, bool laeuft, StimmHindernis? hindernis});

/// Holt sich eine Datei der Web-Fassung; `null`, wenn es sie dort nicht gibt.
/// Wirft, wenn kein Netz da ist.
typedef StimmHolen = Future<Uint8List?> Function(Uri adresse);

/// Stimmen, die Handys und Tablets erst beim Spielen laden.
///
/// Die Kapitel der langen Geschichte, vier der Akten, die Tagesfälle und alles
/// Englische sind zu groß für die App. In `pubspec.yaml` stehen ihre Ordner deshalb mit
/// `platforms: [web, windows, linux, macos]`: PC und Web bringen sie mit, Handys
/// holen dieselben Dateien einzeln von der Web-Fassung und behalten sie. Welche
/// Dateien das sind, mit Größe und Prüfsumme, schreibt `tool/stimmen/liste.py`
/// nach `assets/klang/stimme/nachladen.json`. Was dort nicht steht, liegt in der App.
///
/// Im Ordner `schauplatz` liegen Orte und Geräusche, die in vielen Kapiteln
/// vorkommen. Davon kommt nur, was gebraucht wird ([einzeln]). Bei den Tagesfällen
/// kommt nur der Fall, der gerade aufliegt.
///
/// Gibt es eine eigene Ablage ([stimmenAdresse]), kommen sie von dort, dazu auch
/// die englischen Kapitelstimmen, die der Web-Fassung fehlen (`ablage.json`). Dort
/// trägt jede Datei ihre Prüfsumme im Namen (`tool/stimmen/ablage.py`): Neue
/// Aufnahmen legen sich daneben, und eine ältere App findet ihre weiterhin.
///
/// Fehlt eine Datei oder das Netz, liest wie bei jedem Text ohne Aufnahme die
/// Stimme des Geräts. Nichts hier hält das Spiel auf.
class Stimmlager extends ChangeNotifier {
  Stimmlager({this._platz, StimmHolen? holen, bool? aktiv, this.ablage = stimmenAdresse})
      : _holen = holen ?? ausDemNetz,
        _aktiv = aktiv ?? (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS));

  static final Stimmlager instanz = Stimmlager();

  static const _wurzel = 'assets/klang/stimme/';
  static const _merker = 'stimmen_nachladen';
  static const _zugleich = 6;

  /// Klänge ohne Sprache. Hier kommt jede Datei für sich.
  static const _klaenge = 'schauplatz';

  /// Die eigene Stimme (`ich_hell`, `en/ich_hell`): je Kapitel eine Datei, auch die kommt für sich.
  static bool _fuerSich(String ordner) => ordner == _klaenge || ordner.startsWith('ich_') || ordner.startsWith('en/ich_');

  /// Hier gehören nur die Dateien eines Falls zusammen: `mantel.ogg`, `mantel-0.ogg`, `mantel-tipp.ogg`.
  static const _faelle = {'tagesfall', 'en/tagesfall'};
  static final _teil = RegExp(r'(-(\d|tipp|loesung))?\.ogg$');

  final StimmHolen _holen;

  /// Adresse der eigenen Ablage, leer ohne.
  final String ablage;
  final bool _aktiv;
  Lagerplatz? _platz;

  /// Ordner → Datei → Größe und Prüfsumme.
  Map<String, Map<String, ({int bytes, int summe})>> _liste = const {};

  /// Ordner, die es nur in der Ablage gibt.
  final _nurAblage = <String>{};

  /// Was auf dem Gerät liegt, als `ordner/datei`.
  final _da = <String>{};

  /// Was noch zu holen ist, das Dringendste vorn.
  final _schlange = <String>[];
  final _unterwegs = <String>{};
  final _gibtEsNicht = <String>{};

  /// Ordner, die eine Nachfrage nach einer fehlenden Aufnahme schon bestellt hat.
  final _angestossen = <String>{};
  StimmHindernis? _hindernis;

  /// Wartet nach einem Netzfehler auf den nächsten Versuch, jedes Mal doppelt so lang.
  Timer? _pause;
  var _geduld = _kurzWarten;
  static const _kurzWarten = Duration(seconds: 15);
  static const _langWarten = Duration(minutes: 4);

  /// Zählt [leeren]: Was davor bestellt war, wird nicht mehr abgelegt.
  var _runde = 0;

  /// Sprache der Aufnahmen (`de`, `en`), wie bei den Erzähltexten.
  String get sprache => _sprache;
  String _sprache = 'de';
  set sprache(String wert) {
    if (wert == _sprache) return;
    _sprache = wert;
    notifyListeners();
  }

  /// Darf die App Stimmen von selbst laden? Schaltet die Person im Profil.
  bool get erlaubt => _erlaubt;
  bool _erlaubt = true;

  Future<void> erlauben(bool wert) async {
    _erlaubt = wert;
    if (!wert) _anhalten();
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_merker, wert);
  }

  /// Liest beim Start die Liste und was schon auf dem Gerät liegt.
  Future<void> laden({String? liste, String? nurAblage}) async {
    if (!_aktiv) return;
    try {
      final roh = jsonDecode(liste ?? await rootBundle.loadString('${_wurzel}nachladen.json')) as Map<String, dynamic>;
      if (ablage.isNotEmpty) {
        final dazu = jsonDecode(nurAblage ?? (liste == null ? await rootBundle.loadString('${_wurzel}ablage.json') : '{}')) as Map<String, dynamic>;
        _nurAblage.addAll(dazu.keys);
        roh.addAll(dazu);
      }
      _liste = {
        for (final MapEntry(key: ordner, value: dateien) in roh.entries)
          ordner: {
            for (final MapEntry(key: datei, value: [int bytes, int summe]) in (dateien as Map<String, dynamic>).entries) datei: (bytes: bytes, summe: summe),
          },
      };
    } catch (_) {
      // Ohne Liste liegen alle Stimmen in der App.
      return;
    }
    if (_liste.isEmpty) return;
    try {
      _erlaubt = (await SharedPreferences.getInstance()).getBool(_merker) ?? true;
      final platz = _platz ??= await Lagerplatz.oeffnen();
      final vorhanden = await platz.dateien();
      final gueltig = <String>{};
      for (final MapEntry(key: ordner, value: dateien) in _liste.entries) {
        for (final datei in dateien.keys) {
          final name = _ablage('$ordner/$datei');
          gueltig.add(name);
          if (vorhanden.contains(name)) _da.add('$ordner/$datei');
        }
      }
      // Alte Fassungen neu eingesprochener Texte und halbe Dateien.
      await platz.entfernen(vorhanden.difference(gueltig));
    } catch (e) {
      debugPrint('STIMMEN lager fehler $e');
    }
    notifyListeners();
  }

  /// Ist die Aufnahme [datei] (Pfad im Bündel) abspielbar? Was nicht nachgeladen
  /// wird, liegt in der App.
  ///
  /// Fehlt sie, kommt ihr ganzer Ordner: Wer einen Text hört, hört gleich den nächsten.
  bool da(String datei) {
    final kurz = _kurz(datei);
    if (kurz == null || _da.contains(kurz)) return true;
    final ordner = kurz.substring(0, kurz.lastIndexOf('/'));
    if (_fuerSich(ordner)) {
      einzeln([datei]);
      return false;
    }
    if (_faelle.contains(ordner)) {
      final fall = kurz.replaceFirst(_teil, '');
      einzeln([for (final d in _liste[ordner]!.keys) if ('$ordner/$d'.replaceFirst(_teil, '') == fall) '$_wurzel$ordner/$d']);
      return false;
    }
    // Gefragt wird auch mitten im Aufbau einer Seite, darum erst danach.
    if (_erlaubt && _angestossen.add(ordner)) scheduleMicrotask(() => _einreihen([ordner], vorn: true));
    return false;
  }

  /// Wo die nachgeladene Aufnahme liegt, `null` für Dateien im Bündel.
  String? ort(String datei) {
    final kurz = _kurz(datei);
    return kurz == null || !_da.contains(kurz) ? null : _platz?.pfad(_ablage(kurz));
  }

  /// Holt genau diese Dateien (Pfade im Bündel), etwa die Geräusche eines
  /// Kapitels, bevor man sie zum ersten Mal hört.
  void einzeln(Iterable<String> dateien) {
    if (!_erlaubt) return;
    final neu = [for (final d in dateien) if (_kurz(d) case final kurz? when !_da.contains(kurz) && _angestossen.add(kurz)) kurz];
    if (neu.isNotEmpty) scheduleMicrotask(() => _dateienEinreihen(neu, vorn: true));
  }

  /// Wartet, bis [datei] da ist, höchstens [geduld]. `false`, wenn sie nicht kommt.
  Future<bool> kommt(String datei, {Duration geduld = const Duration(seconds: 40)}) {
    if (da(datei)) return Future.value(true);
    if (!_erlaubt) return Future.value(false);
    final fertig = Completer<bool>();
    late final Timer uhr;
    void sehen() {
      final kurz = _kurz(datei);
      if (kurz != null && !_da.contains(kurz) && !_gibtEsNicht.contains(kurz) && uhr.isActive) return;
      uhr.cancel();
      removeListener(sehen);
      if (!fertig.isCompleted) fertig.complete(kurz == null || _da.contains(kurz));
    }

    uhr = Timer(geduld, sehen);
    addListener(sehen);
    return fertig.future;
  }

  /// Beim Öffnen von [kapitel]: lädt dessen Stimmen und dahinter die von
  /// [danach], damit das nächste Kapitel schon klingt. Wartet auf nichts.
  void vorbereiten(String kapitel, {String? danach}) {
    if (_erlaubt) _einreihen([ordner(kapitel), if (danach != null) ordner(danach)], vorn: true);
  }

  /// Lädt [kapitel] auf Wunsch der Person, auch wenn das Laden von selbst aus ist.
  void holen(String kapitel) => _einreihen([ordner(kapitel)], vorn: true);

  /// Lädt alles, was in der eingestellten Sprache noch fehlt (vor einer Reise).
  void allesLaden() => _einreihen(alleOrdner);

  /// Hält an; was da ist, bleibt.
  void anhalten() {
    _anhalten();
    notifyListeners();
  }

  void _anhalten() {
    _schlange.clear();
    _pause?.cancel();
    _pause = null;
    _hindernis = null;
  }

  /// Entfernt die geladenen Stimmen vom Gerät.
  Future<void> leeren() async {
    _anhalten();
    _runde++;
    final weg = {for (final kurz in _da) _ablage(kurz)};
    _da.clear();
    _angestossen.removeWhere((k) => k.startsWith('$_klaenge/'));
    notifyListeners();
    try {
      await _platz?.entfernen(weg);
    } catch (e) {
      debugPrint('STIMMEN leeren fehler $e');
    }
  }

  /// Ordner der Stimmen von [kapitel] in der eingestellten Sprache.
  String ordner(String kapitel) => sprache == 'de' ? kapitel : '$sprache/$kapitel';

  /// Alle nachladbaren Ordner der eingestellten Sprache.
  Iterable<String> get alleOrdner => _liste.keys.where((o) => o == _klaenge || (sprache == 'de' ? !o.contains('/') : o.startsWith('$sprache/')));

  /// Stand eines Kapitels, `null`, wenn seine Stimmen in der App liegen.
  StimmStand? stand(String kapitel) => _liste.containsKey(ordner(kapitel)) ? _summe([ordner(kapitel)]) : null;

  /// Stand über alle Kapitel der eingestellten Sprache, `null`, wenn die App alles mitbringt.
  StimmStand? get gesamt => alleOrdner.isEmpty ? null : _summe(alleOrdner);

  StimmStand _summe(Iterable<String> ordner) {
    var da = 0, gesamt = 0;
    var laeuft = false;
    for (final o in ordner) {
      for (final MapEntry(key: datei, value: v) in _liste[o]!.entries) {
        gesamt += v.bytes;
        if (_da.contains('$o/$datei')) da += v.bytes;
      }
      laeuft = laeuft || _unterwegs.followedBy(_schlange).any((k) => k.startsWith('$o/'));
    }
    return (da: da, gesamt: gesamt, laeuft: laeuft, hindernis: da < gesamt ? _hindernis : null);
  }

  String? _kurz(String datei) {
    if (!_aktiv || !datei.startsWith(_wurzel)) return null;
    final kurz = datei.substring(_wurzel.length);
    final schnitt = kurz.lastIndexOf('/');
    return schnitt > 0 && (_liste[kurz.substring(0, schnitt)]?.containsKey(kurz.substring(schnitt + 1)) ?? false) ? kurz : null;
  }

  ({int bytes, int summe}) _angabe(String kurz) {
    final schnitt = kurz.lastIndexOf('/');
    return _liste[kurz.substring(0, schnitt)]![kurz.substring(schnitt + 1)]!;
  }

  /// Name auf dem Gerät. Die Prüfsumme steht darin, darum gilt eine alte
  /// Aufnahme nach einem Update der App nicht mehr.
  String _ablage(String kurz) {
    final punkt = kurz.lastIndexOf('.');
    return '${kurz.substring(0, punkt)}.${_angabe(kurz).summe.toRadixString(16)}${kurz.substring(punkt)}';
  }

  void _einreihen(Iterable<String> ordner, {bool vorn = false}) => _dateienEinreihen([
        for (final o in ordner)
          for (final datei in _liste[o]?.keys ?? const <String>[]) '$o/$datei',
      ], vorn: vorn);

  void _dateienEinreihen(Iterable<String> dateien, {bool vorn = false}) {
    if (_platz == null) return;
    _pause?.cancel();
    _pause = null;
    _hindernis = null;
    final neu = [for (final kurz in dateien) if (!_da.contains(kurz) && !_unterwegs.contains(kurz) && !_gibtEsNicht.contains(kurz)) kurz];
    if (neu.isEmpty) return _weiter();
    final menge = neu.toSet();
    _schlange.removeWhere(menge.contains);
    vorn ? _schlange.insertAll(0, neu) : _schlange.addAll(neu);
    notifyListeners();
    _weiter();
  }

  void _weiter() {
    if (_pause != null) return;
    while (_unterwegs.length < _zugleich && _schlange.isNotEmpty) {
      final kurz = _schlange.removeAt(0);
      _unterwegs.add(kurz);
      unawaited(_hole(kurz));
    }
  }

  Future<void> _hole(String kurz) async {
    final runde = _runde;
    final angabe = _angabe(kurz);
    Uint8List? bytes;
    var netz = true;
    // Erst die eigene Ablage. Hat sie die Aufnahme nicht oder ist sie gestört, die Web-Fassung.
    for (final adresse in [
      if (ablage.isNotEmpty) '$ablage/${_ablage(kurz)}',
      if (!_nurAblage.contains(kurz.substring(0, kurz.lastIndexOf('/')))) '$webAdresse/assets/$_wurzel$kurz',
    ]) {
      try {
        final roh = await _holen(Uri.parse(adresse));
        if (roh == null || roh.length != angabe.bytes || pruefsumme(roh) != angabe.summe) continue;
        bytes = roh;
        break;
      } catch (e) {
        debugPrint('STIMMEN $kurz: $e');
        netz = false;
      }
    }
    _unterwegs.remove(kurz);
    if (runde != _runde) return;
    if (bytes == null && !netz) {
      _spaeter(kurz);
    } else if (bytes == null) {
      // Die Web-Fassung ist neuer oder älter als diese App: Aufnahme und Text passen nicht zusammen.
      _gibtEsNicht.add(kurz);
    } else {
      _geduld = _kurzWarten;
      try {
        await _platz!.schreiben(_ablage(kurz), bytes);
        if (runde == _runde) {
          _da.add(kurz);
        } else {
          await _platz!.entfernen({_ablage(kurz)});
        }
      } catch (e) {
        debugPrint('STIMMEN $kurz nicht gespeichert: $e');
        _anhalten();
        _hindernis = StimmHindernis.speicher;
      }
    }
    notifyListeners();
    _weiter();
  }

  /// Kein Netz: [kurz] bleibt vorn, der nächste Versuch kommt von selbst.
  void _spaeter(String kurz) {
    _schlange.insert(0, kurz);
    _hindernis = StimmHindernis.netz;
    _pause ??= Timer(_geduld, () {
      _pause = null;
      _hindernis = null;
      _weiter();
      notifyListeners();
    });
    if (_geduld < _langWarten) _geduld *= 2;
  }

  /// CRC-32 wie `zlib.crc32` in tool/stimmen/liste.py.
  static int pruefsumme(Uint8List bytes) {
    var c = 0xffffffff;
    for (final b in bytes) {
      c = _tafel[(c ^ b) & 0xff] ^ (c >>> 8);
    }
    return c ^ 0xffffffff;
  }

  static final _tafel = [
    for (var n = 0; n < 256; n++)
      () {
        var c = n;
        for (var k = 0; k < 8; k++) {
          c = c.isOdd ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
        }
        return c;
      }(),
  ];
}

/// Baut ein Feld neu, sobald seine Stimmen vom Netz gekommen sind (oder gelöscht wurden).
mixin WartetAufStimmen<T extends StatefulWidget> on State<T> {
  /// Sind alle Aufnahmen da, die das Feld braucht?
  bool get stimmenDa;

  late bool _warDa;

  @override
  void initState() {
    super.initState();
    _warDa = stimmenDa;
    Stimmlager.instanz.addListener(_horche);
  }

  void _horche() {
    final jetzt = stimmenDa;
    if (jetzt == _warDa || !mounted) return;
    setState(() => _warDa = jetzt);
  }

  @override
  void dispose() {
    Stimmlager.instanz.removeListener(_horche);
    super.dispose();
  }
}
