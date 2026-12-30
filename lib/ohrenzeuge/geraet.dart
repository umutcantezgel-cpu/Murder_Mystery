import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../klang/klang.dart';
import 'band.dart';

/// Welchen Kopfhörer man am Ohr hat.
enum Ohr { beide, links, rechts }

/// Das Tonbandgerät: spielt ein [Tonband] Klang für Klang, vor und zurück, langsam oder schnell,
/// auf einem Ohr oder auf beiden.
class Bandgeraet extends ChangeNotifier {
  Bandgeraet(this.band, this.ton) {
    unawaited(_lade());
    Klang.instanz.an.addListener(_geschaltet);
  }

  final Band band;
  Tonband ton;

  /// Wickelt ein falsch aufgewickeltes Band richtig auf: Ab jetzt läuft es vorwärts.
  void wickleUm() {
    if (ton.richtig case final r?) {
      halt();
      ton = r;
      _ab = gehoert = 0;
      notifyListeners();
    }
  }

  bool _bereit = false, _laeuft = false, _weg = false;

  /// Die Klänge kamen, als es schon eine Tonausgabe gab.
  bool _geladen = false;
  bool get laeuft => _laeuft;

  /// Alle Klänge sind da (oder es gibt keinen Ton).
  bool get bereit => _bereit;

  double _regler = 1;
  Ohr _ohr = Ohr.beide;

  /// Wie schnell das Band wirklich läuft: sein Fehler mal der Regler.
  double get tempo => band.tempo * _regler;
  double get regler => _regler;
  Ohr get ohr => _ohr;

  final Stopwatch _uhr = Stopwatch();
  double _ab = 0;
  int _naechster = 0;
  Timer? _takt;

  /// Wo der Tonkopf steht, in Millisekunden des Bandes.
  double get stelle => _laeuft ? math.min(ton.dauer.toDouble(), _ab + _uhr.elapsedMicroseconds / 1000 * tempo) : _ab;
  bool get amEnde => stelle >= ton.dauer - 1;

  /// Wie weit das Band schon gehört wurde.
  double gehoert = 0;

  /// Es kommt kein Ton: ausgeschaltet, oder die Tonausgabe blieb aus.
  bool get stumm => !Klang.instanz.an.value || (_bereit && !Klang.instanz.bereit);

  void _geschaltet() {
    if (Klang.instanz.an.value) unawaited(_lade());
    notifyListeners();
  }

  Future<void> _lade() async {
    try {
      // Im Browser startet die Tonausgabe erst mit dem Tipp, der dieses Band eingelegt hat.
      if (Klang.instanz.an.value) await Klang.instanz.wirdBereit();
      await Klang.instanz.bandLaden([ton.kiste.atmo, for (final s in [...ton.schall, ...?ton.richtig?.schall]) s.datei, for (final p in ton.kiste.leute.values) ...probe(p).map((s) => s.datei)]).timeout(const Duration(seconds: 12));
    } catch (_) {}
    if (_weg) return;
    _bereit = true;
    _geladen = Klang.instanz.bereit;
    notifyListeners();
  }

  /// Lautstärke und Lage eines Klangs für das gewählte Ohr.
  (double laut, double lage) _hoer(double x, double y, double laut) {
    final fern = laut / (1 + 0.75 * math.max(0, y - 0.1)), seite = (x * 0.92).clamp(-1.0, 1.0);
    return switch (_ohr) {
      Ohr.beide => (fern, seite),
      Ohr.links => (fern * math.sqrt((1 - seite) / 2) * 1.25, -0.85),
      Ohr.rechts => (fern * math.sqrt((1 + seite) / 2) * 1.25, 0.85),
    };
  }

  void _spiele(Schall s, {double ab = 0}) {
    final (laut, lage) = _hoer(s.x, s.y, s.laut);
    Klang.instanz.bandKlang(s.datei, laut: laut, lage: lage, tempo: s.hoehe * tempo, ab: Duration(microseconds: (ab * s.hoehe * 1000).round()));
  }

  /// Wird gerufen, bevor etwas zu hören ist: Dann schweigt, wer gerade redet.
  VoidCallback? ruhe;

  void los() {
    if (_laeuft) return;
    ruhe?.call();
    if (!_geladen && Klang.instanz.an.value && Klang.instanz.bereit) {
      _bereit = false;
      notifyListeners();
      unawaited(_lade().then((_) => _weg ? null : los()));
      return;
    }
    if (amEnde) _ab = 0;
    _laeuft = true;
    Klang.instanz.stimmeSpricht(true, allein: true);
    _beginne();
    _takt = Timer.periodic(const Duration(milliseconds: 12), (_) => _weiter());
    notifyListeners();
  }

  /// Ab der Stelle [_ab]: Was dort schon klingt, klingt mittendrin weiter.
  void _beginne() {
    _uhr
      ..reset()
      ..start();
    _naechster = ton.schall.indexWhere((s) => s.ms >= _ab);
    if (_naechster < 0) _naechster = ton.schall.length;
    // Nach einem Schnitt rauscht der Raum anders weiter.
    final schnitte = ton.schnitte.where((s) => s <= _ab).length;
    Klang.instanz.bandKlang(ton.kiste.atmo, laut: ton.kiste.atmoLaut, tempo: tempo, ab: Duration(milliseconds: 1500 + _ab.round() + 9000 * schnitte), schleife: true);
    for (var i = 0; i < _naechster; i++) {
      final s = ton.schall[i];
      if (s.ms + s.dauer > _ab + 30) _spiele(s, ab: _ab - s.ms);
    }
  }

  void _weiter() {
    final jetzt = stelle;
    while (_naechster < ton.schall.length && ton.schall[_naechster].ms <= jetzt) {
      final s = ton.schall[_naechster++];
      if (s.datei.startsWith('ding_schnitt')) {
        _ab = jetzt;
        Klang.instanz.bandHalt();
        _beginneNachSchnitt(s);
      }
      _spiele(s);
    }
    gehoert = math.max(gehoert, jetzt);
    if (jetzt >= ton.dauer) halt();
  }

  /// Am Schnitt springt der Raum: Sein Rauschen setzt an anderer Stelle neu ein.
  void _beginneNachSchnitt(Schall schnitt) {
    _uhr
      ..reset()
      ..start();
    final n = ton.schnitte.where((s) => s <= schnitt.ms).length;
    Klang.instanz.bandKlang(ton.kiste.atmo, laut: ton.kiste.atmoLaut, tempo: tempo, ab: Duration(milliseconds: 1500 + _ab.round() + 9000 * n), schleife: true);
  }

  void halt() {
    if (!_laeuft) return;
    _ab = stelle;
    _laeuft = false;
    _uhr.stop();
    _takt?.cancel();
    Klang.instanz
      ..bandHalt()
      ..stimmeSpricht(false);
    notifyListeners();
  }

  void springe(double ms) {
    final lief = _laeuft;
    if (lief) {
      Klang.instanz.bandHalt();
    }
    _ab = ms.clamp(0.0, ton.dauer.toDouble());
    if (lief) _beginne();
    notifyListeners();
  }

  void setzeRegler(double wert) {
    _ab = stelle;
    _regler = wert;
    _neu();
  }

  void setzeOhr(Ohr wert) {
    _ab = stelle;
    _ohr = wert;
    _neu();
  }

  void _neu() {
    if (_laeuft) {
      Klang.instanz.bandHalt();
      _beginne();
    }
    notifyListeners();
  }

  // --- Das Schuhregal ---------------------------------------------------------------------------

  /// Ein paar Schritte zur Probe, von links nach rechts vor dem Mikrofon, und die Eigenheit dazu.
  static List<Schall> probe(Person p) {
    final aus = <Schall>[];
    var t = 0.0;
    for (var i = 0; i < 6; i++) {
      final x = -0.6 + 0.24 * i, zweiter = i.isOdd ? p.schuh.zweiter : null;
      final name = zweiter == null || istStock(zweiter) ? p.schuh.klang : zweiter;
      aus.add(Schall(ms: t.round(), datei: '$name${i % math.max(1, Tonband.fassungen(name)) + 1}', art: Schallart.schritt, x: x, y: 0.12, laut: p.laut, hoehe: p.hoehe, dauer: 500));
      if (p.schuh.zweiter == 'taststock') aus.add(Schall(ms: (t + p.takt * 0.5).round(), datei: 'taststock${i % 3 + 1}', art: Schallart.schritt, x: x + (i.isOdd ? -0.09 : 0.09), y: 0.12, laut: 0.8 * p.laut, dauer: 300));
      if (zweiter == 'stock') aus.add(Schall(ms: (t + p.takt * 0.34).round(), datei: 'stock${i ~/ 2 + 1}', art: Schallart.schritt, x: x, y: 0.12, laut: 0.9 * p.laut, dauer: 500));
      t += p.takt * (i.isEven ? 1 + p.hinkt : 1 - p.hinkt);
    }
    if (p.eigen case final e?) aus.add(Schall(ms: (t + 250).round(), datei: '${e}1', art: Schallart.eigen, x: 0.7, y: 0.12, laut: p.laut, hoehe: p.hoehe, dauer: 900));
    return aus;
  }

  final List<Timer> _probe = [];
  String? _probiert;

  /// Wessen Schuhe gerade vorgeführt werden.
  String? get probiert => _probiert;

  void probiere(Person p) {
    ruhe?.call();
    halt();
    probeAus();
    _probiert = p.id;
    Klang.instanz.stimmeSpricht(true, allein: true);
    final folge = probe(p);
    for (final s in folge) {
      _probe.add(Timer(Duration(milliseconds: s.ms), () => Klang.instanz.bandKlang(s.datei, laut: s.laut, lage: s.x, tempo: s.hoehe)));
    }
    _probe.add(Timer(Duration(milliseconds: folge.last.ms + 1000), probeAus));
    notifyListeners();
  }

  void probeAus() {
    for (final t in _probe) {
      t.cancel();
    }
    _probe.clear();
    if (_probiert == null) return;
    _probiert = null;
    Klang.instanz.bandHalt();
    if (!_laeuft) Klang.instanz.stimmeSpricht(false);
    if (!_weg) notifyListeners();
  }

  @override
  void dispose() {
    _weg = true;
    Klang.instanz.an.removeListener(_geschaltet);
    _takt?.cancel();
    probeAus();
    if (_laeuft) Klang.instanz.stimmeSpricht(false);
    Klang.instanz.bandWeg();
    super.dispose();
  }
}
