import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;

import 'geduld.dart';

/// Die Teile von flutter_soloud, die `Klang` braucht, auf der Web Audio API
/// (nur `dart:js_interop`, ohne Paket). Namen, Reihenfolge und Lautstärken wie
/// dort, damit `Klang` nicht wissen muss, worauf es spielt.
///
/// flutter_soloud entpackt im Browser jede Datei ganz und im Hauptfaden: Zwei
/// Minuten Musik halten die Seite an und belegen 40 MB, bis man sie schließt.
/// Hier entpackt der Browser nebenher, und [_aufraeumen] lässt los, was gerade
/// niemand hört.
class SoLoud {
  SoLoud._();

  static final SoLoud instance = SoLoud._();

  _Kontext? _k;
  late _Regler _summe;
  final Map<String, AudioSource> _dateien = {};
  final Set<AudioSource> _quellen = {};
  Timer? _raeumt;

  bool get isInitialized => _k != null;

  Future<void> init({int bufferSize = 0}) async {
    if (_k != null) return;
    final k = _Kontext(_KontextWahl(sampleRate: 44100, latencyHint: 'balanced'));
    _summe = k.createGain()
      ..gain.value = 0.95
      ..connect(k.destination);
    _k = k;
    // Browser halten den Ton an, bis jemand etwas tut, und iPhones auch nach
    // einem Anruf. Der nächste Tipp weckt ihn.
    final weckt = (() {
      if (k.state != 'running') k.resume();
    }).toJS;
    for (final ereignis in const ['pointerup', 'touchend', 'keydown']) {
      _hoertAuf(ereignis, weckt, true);
    }
    k.resume();
  }

  void setMaxActiveVoiceCount(int anzahl) {}

  // --- Zeit ------------------------------------------------------------------------

  double? _augenblick;

  /// Die Uhr der Tonausgabe. Steht still, solange derselbe Aufruf läuft: Was
  /// zusammen beginnt oder anhält, tut es an derselben Stelle.
  double get _jetzt {
    final da = _augenblick;
    if (da != null) return da;
    scheduleMicrotask(() => _augenblick = null);
    return _augenblick = _k!.currentTime;
  }

  // --- Laden -----------------------------------------------------------------------

  /// Dieselbe Datei gibt dieselbe Quelle; war sie losgelassen, kommt sie neu.
  Future<AudioSource> loadAsset(String datei, {LoadMode mode = LoadMode.memory}) async {
    final q = _dateien[datei] ??= AudioSource._(this, () => _hole(datei));
    _quellen.add(q);
    try {
      await q._bereit();
    } catch (_) {
      if (q._stimmen.isEmpty) await disposeSource(q);
      rethrow;
    }
    return q;
  }

  /// Nachgeladene Dateien liegen nur auf Handys.
  Future<AudioSource> loadFile(String datei, {LoadMode mode = LoadMode.memory}) => throw UnsupportedError(datei);

  Future<AudioSource> loadMem(String name, Uint8List daten, {LoadMode mode = LoadMode.memory}) async {
    final q = AudioSource._(this, () async {
      // Der Browser nimmt den Speicher an sich: immer eine Kopie.
      final kopie = Uint8List.fromList(daten);
      return kopie.buffer.toJS;
    });
    await q._bereit();
    _quellen.add(q);
    return q;
  }

  final _geduld = Geduld();

  Future<JSArrayBuffer> _hole(String datei) async {
    if (!_geduld.darf(datei)) throw NochNicht(datei);
    try {
      final antwort = await _abrufen(ui_web.assetManager.getAssetUrl(datei)).toDart;
      if (!antwort.ok) throw StateError('$datei: ${antwort.status}');
      final daten = await antwort.arrayBuffer().toDart;
      _geduld.klappt(datei);
      return daten;
    } catch (_) {
      _geduld.scheitert(datei);
      rethrow;
    }
  }

  Future<void> disposeSource(AudioSource q) async {
    for (final h in [...q._stimmen]) {
      h._ende();
    }
    q._puffer = null;
    _quellen.remove(q);
    _dateien.removeWhere((_, v) => v == q);
  }

  /// So viel darf entpackt liegen bleiben, ohne zu klingen (kurze Geräusche).
  static const _vorrat = 32 << 20;

  /// Ab hier ist es Musik oder Atmosphäre und geht gleich.
  static const _gross = 6 << 20;
  static const _frist = Duration(seconds: 15);

  void _bald([Duration nach = _frist]) => _raeumt ??= Timer(nach, () {
        _raeumt = null;
        _aufraeumen();
      });

  void _aufraeumen() {
    final alt = DateTime.now().subtract(_frist);
    final still = [
      for (final q in _quellen)
        if (q._puffer != null && q._stimmen.isEmpty) q,
    ]..sort((a, b) => b._zuletzt.compareTo(a._zuletzt));
    var liegt = 0, wartet = false;
    for (final q in still) {
      final bytes = q._bytes;
      if (q._zuletzt.isAfter(alt)) {
        wartet |= bytes > _gross;
        liegt += bytes;
      } else if (bytes > _gross || liegt + bytes > _vorrat) {
        q._puffer = null;
      } else {
        liegt += bytes;
      }
    }
    if (wartet) _bald(const Duration(seconds: 4));
  }

  // --- Spielen --------------------------------------------------------------------

  SoundHandle play(AudioSource q, {double volume = 1, double pan = 0, bool paused = false, bool looping = false}) {
    final h = SoundHandle._(this, q, volume, pan, looping);
    q._stimmen.add(h);
    q._zuletzt = DateTime.now();
    if (q._puffer == null) {
      h._ruht = paused;
      q._bereit().then((_) => h._ruht || h._aus ? null : h._los(0), onError: (Object _) => h._ende());
    } else if (paused) {
      h._ruht = true;
    } else {
      h._los(0);
    }
    return h;
  }

  void setPause(SoundHandle h, bool ja) {
    for (final s in h._gruppe ?? [h]) {
      s._halte(ja);
    }
  }

  void setVolume(SoundHandle h, double laut) => h._laut(laut, 0.015);
  void fadeVolume(SoundHandle h, double laut, Duration dauer) => h._laut(laut, dauer.inMicroseconds / 1e6);
  void fadePan(SoundHandle h, double lage, Duration dauer) => h._lage(lage, dauer.inMicroseconds / 1e6);
  void setRelativePlaySpeed(SoundHandle h, double tempo) => h._schnell(tempo);
  void seek(SoundHandle h, Duration stelle) => h._springe(stelle.inMicroseconds / 1e6);
  Duration getPosition(SoundHandle h) => _dauer(h._stelle);
  Duration getLength(AudioSource q) => _dauer(q._laenge);

  void scheduleStop(SoundHandle h, Duration nach) {
    h._schluss?.cancel();
    h._schluss = Timer(nach, h._ende);
  }

  void setProtectVoice(SoundHandle h, bool ja) {}
  void setInaudibleBehavior(SoundHandle h, bool weiter, bool beenden) {}

  SoundHandle createVoiceGroup() => SoundHandle._gruppe(this);
  void addVoicesToGroup(SoundHandle g, List<SoundHandle> stimmen) => g._gruppe!.addAll(stimmen);
  void destroyVoiceGroup(SoundHandle g) => g._gruppe!.clear();

  static Duration _dauer(double sekunden) => Duration(microseconds: (sekunden * 1e6).round());
}

enum LoadMode { memory, disk }

/// Eine Datei, entpackt oder gerade losgelassen.
class AudioSource {
  AudioSource._(this._werk, this._daten);

  final SoLoud _werk;
  final Future<JSArrayBuffer> Function() _daten;
  final Set<SoundHandle> _stimmen = {};
  final StreamController<void> _still = StreamController.broadcast();
  DateTime _zuletzt = DateTime.now();
  _Puffer? _puffer;
  Future<void>? _kommt;
  double _laenge = 0;
  int _bytes = 0;
  bool _mono = false;

  @override
  String toString() => 'Quelle(${_puffer == null ? 'losgelassen' : '${_bytes >> 10} KB'}, ${_stimmen.length} Stimmen)';

  /// Meldet sich, wenn die letzte Stimme dieser Quelle verklungen ist.
  Stream<void> get allInstancesFinished => _still.stream;

  Future<void> _bereit() {
    _zuletzt = DateTime.now();
    if (_puffer != null) return Future.value();
    return _kommt ??= () async {
      try {
        final p = await _werk._k!.decodeAudioData(await _daten()).toDart;
        _laenge = p.duration;
        _mono = p.numberOfChannels == 1;
        _bytes = p.length * p.numberOfChannels * 4;
        _zuletzt = DateTime.now();
        _puffer = p;
        _werk._bald();
      } finally {
        _kommt = null;
      }
    }();
  }
}

/// Eine klingende Stimme oder eine Gruppe davon.
class SoundHandle {
  SoundHandle._(this._werk, AudioSource quelle, this._pegel, this._pan, this._schleife)
      : _quelle = quelle,
        _gruppe = null;

  SoundHandle._gruppe(this._werk)
      : _quelle = null,
        _gruppe = [],
        _pegel = 1,
        _pan = 0,
        _schleife = false;

  final SoLoud _werk;
  final AudioSource? _quelle;
  final List<SoundHandle>? _gruppe;
  final bool _schleife;

  _Spule? _spule;
  _Regler? _regler;
  _Schwenk? _schwenk;
  Timer? _schluss;
  bool _ruht = false, _aus = false;

  /// Stelle in der Aufnahme zur Zeit [_seit]; dazwischen läuft sie mit [_tempo].
  double _ab = 0, _seit = 0, _tempo = 1;

  /// Lautstärke: von [_von] ab [_blendeAb] in [_blende] Sekunden nach [_pegel].
  double _pegel, _von = 0, _blendeAb = 0, _blende = 0;
  double _pan;

  /// Wer mitten im Raum steht, klingt links und rechts mit halber Leistung. Bei
  /// einer Spur macht das der Schwenk, bei zweien wir.
  double get _mitte => _quelle!._mono ? 1 : math.sqrt1_2;

  double get _stelle {
    if (_spule == null) return _ab;
    final s = _ab + math.max(0, _werk._jetzt - _seit) * _tempo, l = _quelle!._laenge;
    return l <= 0 ? s : (_schleife ? s % l : math.min(s, l));
  }

  double get _pegelJetzt {
    if (_blende <= 0) return _pegel;
    final t = ((_werk._jetzt - _blendeAb) / _blende).clamp(0.0, 1.0);
    return _von + (_pegel - _von) * t;
  }

  /// Beginnt an der Stelle [_ab], frühestens in [warten] Sekunden.
  void _los(double warten) {
    final k = _werk._k!, puffer = _quelle!._puffer;
    if (puffer == null || _aus) return;
    if (_regler == null) {
      final schwenk = _schwenk = k.createStereoPanner()
        ..pan.value = _pan
        ..connect(_werk._summe);
      _regler = k.createGain()..connect(schwenk);
      _regler!.gain.value = _pegelJetzt * _mitte;
      if (_blende > 0) _blenden();
    }
    final spule = _spule = k.createBufferSource()
      ..buffer = puffer
      ..loop = _schleife
      ..playbackRate.value = _tempo
      ..connect(_regler!);
    spule.onended = (() {
      if (_spule == spule) _ende();
    }).toJS;
    _seit = _werk._jetzt + warten;
    spule.start(warten > 0 ? _seit : 0, _ab);
  }

  /// Nimmt die Spule herunter und merkt sich die Stelle.
  void _ab_() {
    final spule = _spule;
    if (spule == null) return;
    _ab = _stelle;
    _spule = null;
    spule
      ..onended = null
      ..stop()
      ..disconnect();
  }

  void _halte(bool ja) {
    if (_aus || _ruht == ja) return;
    _ruht = ja;
    // Ein Hauch Vorlauf, damit zwei Spuren auf den Ton genau zusammen beginnen.
    ja ? _ab_() : _los(0.03);
  }

  void _springe(double stelle) {
    if (_aus) return;
    final lief = _spule != null;
    _ab_();
    _ab = stelle;
    if (lief) _los(0);
  }

  void _schnell(double tempo) {
    if (_aus) return;
    if (_spule case final spule?) {
      _ab = _stelle;
      _seit = math.max(_seit, _werk._jetzt);
      spule.playbackRate.value = tempo;
    }
    _tempo = tempo;
  }

  void _laut(double ziel, double dauer) {
    if (_aus) return;
    _von = _pegelJetzt;
    _pegel = ziel;
    _blendeAb = _werk._jetzt;
    _blende = math.max(dauer, 0.005);
    if (_regler != null) _blenden();
  }

  void _blenden() => _regler!.gain
    ..cancelScheduledValues(0)
    ..setValueAtTime(_pegelJetzt * _mitte, _werk._jetzt)
    ..linearRampToValueAtTime(_pegel * _mitte, _blendeAb + _blende);

  void _lage(double ziel, double dauer) {
    if (_aus) return;
    final vorher = _pan;
    _pan = ziel.clamp(-1.0, 1.0);
    _schwenk?.pan
      ?..cancelScheduledValues(0)
      ..setValueAtTime(vorher, _werk._jetzt)
      ..linearRampToValueAtTime(_pan, _werk._jetzt + math.max(dauer, 0.005));
  }

  void _ende() {
    if (_aus) return;
    _ab_();
    _aus = true;
    _schluss?.cancel();
    _regler?.disconnect();
    _schwenk?.disconnect();
    _regler = null;
    _schwenk = null;
    final q = _quelle!;
    q._stimmen.remove(this);
    q._zuletzt = DateTime.now();
    if (q._stimmen.isEmpty) q._still.add(null);
    _werk._bald();
  }
}

// --- Browser ------------------------------------------------------------------------

@JS('fetch')
external JSPromise<_Antwort> _abrufen(String adresse);

@JS('window.addEventListener')
external void _hoertAuf(String ereignis, JSFunction<void Function()> tut, bool zuerst);

extension type _Antwort._(JSObject _) implements JSObject {
  external bool get ok;
  external int get status;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

extension type _KontextWahl._(JSObject _) implements JSObject {
  external factory _KontextWahl({num sampleRate, String latencyHint});
}

@JS('AudioContext')
extension type _Kontext._(JSObject _) implements JSObject {
  external factory _Kontext(_KontextWahl wahl);
  external double get currentTime;
  external String get state;
  external _Knoten get destination;
  external JSPromise<JSAny?> resume();
  external JSPromise<_Puffer> decodeAudioData(JSArrayBuffer daten);
  external _Regler createGain();
  external _Schwenk createStereoPanner();
  external _Spule createBufferSource();
}

extension type _Puffer._(JSObject _) implements JSObject {
  external double get duration;
  external int get length;
  external int get numberOfChannels;
}

extension type _Wert._(JSObject _) implements JSObject {
  external set value(double wert);
  external void setValueAtTime(double wert, double zeit);
  external void linearRampToValueAtTime(double wert, double zeit);
  external void cancelScheduledValues(double ab);
}

extension type _Knoten._(JSObject _) implements JSObject {
  external void connect(_Knoten ziel);
  external void disconnect();
}

extension type _Regler._(JSObject _) implements _Knoten {
  external _Wert get gain;
}

extension type _Schwenk._(JSObject _) implements _Knoten {
  external _Wert get pan;
}

extension type _Spule._(JSObject _) implements _Knoten {
  external set buffer(_Puffer? puffer);
  external set loop(bool ja);
  external _Wert get playbackRate;
  external set onended(JSFunction<void Function()>? tut);
  external void start(double zeit, double stelle);
  external void stop();
}
