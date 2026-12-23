import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'aufnahmen.dart';
import 'kapitelstimme.dart';
import 'klang.dart';

/// Eine Folge des Nachtradios: eine fertig gemischte Sendung mit eigener Musik
/// (`assets/klang/stimme/nachtradio_<nr>/sendung.ogg`, gebaut von
/// `werkstatt/sendung.py`) und dazu, wann jede Zeile beginnt. So läuft der Text
/// mit, und wer eine Zeile antippt, hört sie noch einmal.
///
/// Ohne Ton oder ohne Aufnahme läuft der Text in Lesezeit weiter.
///
///     final s = await Nachtradio.laden(1, zeilen: texte);
///     s.addListener(() => markiere(s.zeile));
///     s.abspielen();
class Nachtradio extends ChangeNotifier {
  Nachtradio._(this.folge, this.zeiten, this.dauer, this._datei);

  /// Nummer der Folge, ab 1.
  final int folge;

  /// Beginn jeder Zeile.
  final List<Duration> zeiten;
  final Duration dauer;
  final String? _datei;

  Duration _stelle = Duration.zero;
  bool _laeuft = false, _spielt = false, _zuEnde = false, _weg = false;
  int _auftrag = 0;
  Timer? _uhr;

  /// Der Takt, in dem die Stelle nachgesehen wird.
  static const _takt = Duration(milliseconds: 120);

  static String datei(int folge) {
    final sprache = Aufnahmen.instanz.sprache;
    return 'assets/klang/stimme/${sprache == 'de' ? '' : '$sprache/'}nachtradio_${'$folge'.padLeft(2, '0')}/sendung.ogg';
  }

  /// Holt die Zeiten zu [folge]. Passt die Zahl der [zeilen] nicht dazu, ist
  /// der Text neuer als die Aufnahme: Dann läuft er stumm, statt daneben.
  static Future<Nachtradio> laden(int folge, {required List<String> zeilen}) async {
    final pfad = datei(folge);
    if (Aufnahmen.instanz.da?.call(pfad) ?? true) {
      try {
        final alle = jsonDecode(await rootBundle.loadString('assets/klang/stimme/nachtradio.json')) as Map<String, dynamic>;
        if (alle['$folge'.padLeft(2, '0')]?[Aufnahmen.instanz.sprache] case {'dauer': final num dauer, 'zeiten': final List<dynamic> zeiten} when zeiten.length == zeilen.length) {
          return Nachtradio.aus(folge, zeiten.cast<num>(), dauer, datei: pfad);
        }
      } catch (_) {
        // Ohne Verzeichnis gibt es nur den Text.
      }
    }
    var ab = Duration.zero;
    final zeiten = [
      for (final z in zeilen) (ab, ab += Kapitelstimme.lesezeit(z)).$1.inMilliseconds / 1000,
    ];
    return Nachtradio.aus(folge, zeiten, ab.inMilliseconds / 1000);
  }

  @visibleForTesting
  factory Nachtradio.aus(int folge, List<num> zeiten, num dauer, {String? datei}) {
    Duration s(num x) => Duration(milliseconds: (x * 1000).round());
    return Nachtradio._(folge, [for (final z in zeiten) s(z)], s(dauer), datei);
  }

  /// Gibt es die Sendung zum Hören, oder nur zum Lesen?
  bool get hoerbar => _datei != null;
  bool get laeuft => _laeuft;

  /// Ist die Folge ganz durchgelaufen? Dann kommt die Frage.
  bool get zuEnde => _zuEnde;
  Duration get stelle => _stelle;

  /// Welche Zeile gerade dran ist; -1 während der Kennmelodie am Anfang.
  int get zeile => zeiten.lastIndexWhere((z) => z <= _stelle);

  /// Beginnt von vorn oder macht dort weiter, wo die Folge angehalten wurde.
  void abspielen() {
    if (_laeuft || _weg) return;
    if (_zuEnde || _stelle >= dauer) _stelle = Duration.zero;
    _laeuft = true;
    _zuEnde = false;
    if (_spielt) {
      Klang.instanz.aufnahmeRuht(false);
    } else if (_datei case final datei?) {
      unawaited(_hoeren(datei));
    }
    if (hoerbar) Klang.instanz.stimmeSpricht(true, allein: true);
    _uhr = Timer.periodic(_takt, (_) => _nachsehen());
    notifyListeners();
  }

  void anhalten() {
    if (!_laeuft) return;
    _laeuft = false;
    _uhr?.cancel();
    if (_spielt) Klang.instanz.aufnahmeRuht(true);
    if (hoerbar) Klang.instanz.stimmeSpricht(false);
    if (!_weg) notifyListeners();
  }

  /// Springt an den Anfang der Zeile [nr] und spielt von dort.
  void abZeile(int nr) => springe(zeiten[nr.clamp(0, zeiten.length - 1)]);

  void springe(Duration stelle) {
    _stelle = stelle < Duration.zero ? Duration.zero : (stelle > dauer ? dauer : stelle);
    if (_spielt) Klang.instanz.aufnahmeSpringt(_stelle);
    if (_laeuft) {
      notifyListeners();
    } else {
      abspielen();
    }
  }

  Future<void> _hoeren(String datei) async {
    final auftrag = ++_auftrag;
    _spielt = true;
    final fertig = await Klang.instanz.sprichAufnahme(datei);
    if (auftrag != _auftrag || _weg) return;
    _spielt = false;
    // Ohne Ton übernimmt die Uhr, sonst ist die Sendung hier zu Ende.
    if (fertig) _schluss();
  }

  void _nachsehen() {
    final vorher = zeile;
    if (Klang.instanz.aufnahmeStelle case final wo? when _spielt) {
      // Nach einem Sprung, bevor die Aufnahme lief: dorthin, wo jemand hinwollte.
      if ((_stelle - wo).inSeconds > 1) {
        Klang.instanz.aufnahmeSpringt(_stelle);
      } else {
        _stelle = wo;
      }
    } else if (!_spielt) {
      _stelle += _takt;
      if (_stelle >= dauer) return _schluss();
    }
    if (zeile != vorher) notifyListeners();
  }

  void _schluss() {
    _uhr?.cancel();
    _laeuft = false;
    _zuEnde = true;
    _stelle = dauer;
    if (hoerbar) Klang.instanz.stimmeSpricht(false);
    if (!_weg) notifyListeners();
  }

  @override
  void dispose() {
    _weg = true;
    _auftrag++;
    _uhr?.cancel();
    if (_spielt) Klang.instanz.aufnahmeStopp();
    if (_laeuft && hoerbar) Klang.instanz.stimmeSpricht(false);
    super.dispose();
  }
}
