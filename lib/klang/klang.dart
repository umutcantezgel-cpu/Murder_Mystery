import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show HardwareKeyboard, KeyEvent, MethodChannel, rootBundle;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschDateien, geraeuschNamen, kinotastenMitte, liederMitWorten, musikDatei, musikSchichten, summtastenMitte, tastenMitte, weitereSpuren;
import 'package:shared_preferences/shared_preferences.dart';

import 'aufnahmen.dart';
import 'fuehlbar.dart';
import 'ferne.dart';
import 'geduld.dart';
import 'klang_umgebung.dart';
import 'klangtext.dart';
import 'quellen.dart';
import 'tonwerk.dart';
import 'vorrat.dart';

/// Ton der App (M7): kurze Klänge der Bedienung und der Welt, eine Atmosphäre
/// je Akte und Musik in zwei Spuren. Alles ist per Code erzeugt
/// (`packages/mordakte_klang`, gebacken nach `assets/klang/`).
///
/// - Startet nur über [starten] (aus `main`), nie in Tests.
/// - Im Web erst nach der ersten Berührung (Regel der Browser).
/// - Schweigt, solange er nicht bereit ist, und bei jedem Fehler.
/// - Geräusche liegen entpackt im Speicher; Musik und Atmosphären lädt er bei
///   Bedarf und entpackt sie beim Spielen.
class Klang {
  Klang._();

  static final Klang instanz = Klang._();

  static const _schluesselAn = 'mordakte.ton';
  static const _schluesselEffekte = 'mordakte.ton.effekte';
  static const _schluesselAtmo = 'mordakte.ton.atmosphaere';
  static const _schluesselMusik = 'mordakte.ton.musik';
  static const _schluesselStimme = 'mordakte.ton.stimme';
  static const _schluesselText = 'mordakte.ton.text';

  /// Meldet Wechsel der Musik und Atmosphäre auf der Konsole (Browserproben).
  static bool protokoll = false;

  /// Ton an oder aus (gespeichert).
  final ValueNotifier<bool> an = ValueNotifier(true);
  double effekte = 0.8;
  double atmosphaere = 0.5;
  double musik = 0.7;
  double stimme = 0.9;

  /// Klänge und Atmosphäre als Paar, für Regler in der Oberfläche.
  final ValueNotifier<(double, double)> lautstaerke = ValueNotifier((0.8, 0.5));

  /// Lautstärke der Musik, für den Regler in der Oberfläche.
  final ValueNotifier<double> musikLautstaerke = ValueNotifier(0.7);

  /// Lautstärke der Erzählerstimme, für den Regler in der Oberfläche.
  final ValueNotifier<double> stimmeLautstaerke = ValueNotifier(0.9);

  /// Geräusche auch als Text zeigen (gespeichert); siehe `KlangUntertitel`.
  final ValueNotifier<bool> alsText = ValueNotifier(false);

  /// Das letzte Geräusch aus [klangtexte]; die Nummer trennt Wiederholungen.
  final ValueNotifier<({String name, int nr})?> zuLesen = ValueNotifier(null);

  bool _gestartet = false;
  bool _bereit = false;
  bool _verborgen = false;
  final Map<String, List<AudioSource>> _geraeusche = {};
  final Map<String, Future<AudioSource?>> _laedt = {};
  final math.Random _zufall = math.Random();

  bool get bereit => _bereit;

  /// Einmal beim App-Start. Lädt die Einstellungen und wartet im Web auf die
  /// erste Berührung, bevor die Tonausgabe startet.
  Future<void> starten() async {
    if (_gestartet || laeuftImTest) return;
    _gestartet = true;
    try {
      final p = await SharedPreferences.getInstance();
      an.value = p.getBool(_schluesselAn) ?? true;
      effekte = p.getDouble(_schluesselEffekte) ?? effekte;
      atmosphaere = p.getDouble(_schluesselAtmo) ?? atmosphaere;
      musik = p.getDouble(_schluesselMusik) ?? musik;
      stimme = p.getDouble(_schluesselStimme) ?? stimme;
      lautstaerke.value = (effekte, atmosphaere);
      musikLautstaerke.value = musik;
      stimmeLautstaerke.value = stimme;
      alsText.value = p.getBool(_schluesselText) ?? false;
    } catch (_) {}
    unawaited(Aufnahmen.instanz.laden());
    // Liegt die App im Hintergrund, schweigt sie; danach geht es weiter, wo sie war.
    AppLifecycleListener(onHide: () => _ruhen(true), onShow: () => _ruhen(false));
    if (kIsWeb) {
      // Wer nur mit Tasten spielt oder sich die Seite vorlesen lässt, berührt nie etwas.
      late final void Function() los;
      void beiBeruehrung(PointerEvent e) => e is PointerDownEvent ? los() : null;
      void beiVorgelesenem(SemanticsActionEvent e) => los();
      bool beiTaste(KeyEvent e) {
        los();
        return false;
      }

      los = () {
        GestureBinding.instance.pointerRouter.removeGlobalRoute(beiBeruehrung);
        SemanticsBinding.instance.removeSemanticsActionListener(beiVorgelesenem);
        HardwareKeyboard.instance.removeHandler(beiTaste);
        unawaited(_hochfahren());
      };
      GestureBinding.instance.pointerRouter.addGlobalRoute(beiBeruehrung);
      SemanticsBinding.instance.addSemanticsActionListener(beiVorgelesenem);
      HardwareKeyboard.instance.addHandler(beiTaste);
    } else {
      unawaited(_hochfahren());
    }
  }

  /// Wartet kurz auf die Tonausgabe: Im Web startet sie erst mit der ersten
  /// Berührung, und die kann schon der Tipp auf einen Hörknopf sein.
  Future<bool> wirdBereit() async {
    for (var i = 0; _gestartet && !_bereit && i < 30; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return _bereit;
  }

  /// Startet die Tonausgabe, aber nur mit eingeschaltetem Ton: Sonst nähme das
  /// Spiel der Musik einer anderen App still das Gerät weg.
  Future<void> _hochfahren() async => await (_start ??= an.value ? _tonStarten() : null);
  Future<void>? _start;

  Future<void> _tonStarten() async {
    try {
      final s = SoLoud.instance;
      if (!s.isInitialized) await s.init(bufferSize: 1024);
      // Zwei Musikstücke im Übergang, Atmosphäre und viele Schritte zugleich.
      s.setMaxActiveVoiceCount(32);
      _bereit = true;
      _atmoStellen();
      _musikStellen();
      // Musik und Atmosphäre zuerst; die Geräusche kommen nach und nach dazu.
      // Im Browser muss jedes erst durchs Netz: Dort kommen nur die Töne der
      // Bedienung vorab, mit Luft dazwischen, der Rest beim ersten Gebrauch.
      for (final name in kIsWeb ? _bedienung : geraeuschNamen.keys) {
        await _geraeusch(name);
        if (kIsWeb) await Future<void>.delayed(const Duration(milliseconds: 120));
      }
      unawaited(_holeVorrat());
    } catch (e) {
      debugPrint('Ton bleibt aus: $e');
      _bereit = false;
      _start = null;
    }
  }

  final Set<String> _gewuenscht = {};
  bool _holt = false;

  /// Im Browser kommt jedes Geräusch erst durchs Netz, und beim ersten Mal wäre sein Augenblick
  /// vorbei. Wer einen Spielteil oder eine Handarbeit aufmacht, holt darum gleich, was dort
  /// erklingen kann ([geraeuschVorrat]); überall sonst ist es längst geladen.
  void halteBereit(String wo) {
    if (!kIsWeb || !_gestartet || !an.value) return;
    // Zuletzt Gewünschtes zuerst: Dort ist man gerade.
    final neu = {if (hatFarbe(wo)) ...['erfolg_$wo', 'pech_$wo'], ...?geraeuschVorrat[wo]}..removeAll(_geraeusche.keys);
    if (neu.isEmpty) return;
    final alt = {..._gewuenscht};
    _gewuenscht
      ..clear()
      ..addAll(neu)
      ..addAll(alt);
    if (_bereit) unawaited(_holeVorrat());
  }

  Future<void> _holeVorrat() async {
    if (_holt) return;
    _holt = true;
    while (_gewuenscht.isNotEmpty) {
      final name = _gewuenscht.first;
      _gewuenscht.remove(name);
      await _geraeusch(name);
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    _holt = false;
  }

  static const _bedienung = ['knopf', 'blatt', 'karte', 'tippen', 'glocke', 'stempel', 'siegel', 'feder', 'tuer'];
  final Map<String, Future<List<AudioSource>>> _geraeuschLaedt = {};

  /// Lädt alle Fassungen des Geräuschs [name] einmal. Bei Fehlern bleibt die
  /// Liste leer, und der nächste Wunsch versucht es neu.
  Future<List<AudioSource>> _geraeusch(String name) => _geraeuschLaedt[name] ??= () async {
        try {
          return _geraeusche[name] = await Future.wait([for (final d in geraeuschDateien(name)) SoLoud.instance.loadAsset('assets/klang/$d.ogg')]);
        } catch (e) {
          debugPrint('Geräusch $name fehlt: $e');
          unawaited(_geraeuschLaedt.remove(name));
          return const <AudioSource>[];
        }
      }();

  /// Holt [name] nach und spielt es, wenn es noch zum Augenblick passt.
  void _geraeuschNach(String name, void Function() los) {
    if (!geraeuschNamen.containsKey(name)) return;
    // Wer eine Taste anschlägt, schlägt gleich die nächste an.
    if (name.startsWith('taste_')) {
      final art = name.substring(0, name.lastIndexOf('_') + 1);
      for (final m in _mitten(art.substring(6, art.length - 1))) {
        if (geraeuschNamen.containsKey('$art$m')) unawaited(_geraeusch('$art$m'));
      }
    }
    final uhr = Stopwatch()..start();
    unawaited(_geraeusch(name).then((da) {
      if (da.isNotEmpty && uhr.elapsedMilliseconds < 450) los();
    }));
  }

  /// Ein Lied mit Worten singt in der Sprache des Spiels.
  static String _gesungen(String name) => liederMitWorten.contains(name.replaceFirst('musik_', '')) ? '${name}_${Aufnahmen.instanz.sprache}' : name;

  /// Ein einzelnes Geräusch, das so lange braucht, gehört nicht mehr zu seinem Augenblick.
  static const _zuSpaet = Duration(milliseconds: 1500);

  /// Lädt Musik, Einsatz oder Atmosphäre [name] einmal; `null` bei Fehlern.
  Future<AudioSource?> _hole(String name) => _lade(_gesungen(name));

  /// Im Browser fragt jeder Wunsch neu an: Dort lässt das Tonwerk Musik wieder
  /// los, wenn sie niemand mehr hört.
  Future<AudioSource?> _lade(String name) => kIsWeb ? _ladeNeu(name) : _laedt[name] ??= _ladeNeu(name);

  Future<AudioSource?> _ladeNeu(String name) async {
    final datei = 'assets/klang/${musikDatei(name)}';
    try {
      // Handys holen manches erst jetzt. Eine Schleife beginnt dann eben etwas später.
      if (!(await Aufnahmen.instanz.kommt?.call(datei) ?? true)) throw StateError('nicht geholt');
      final ort = Aufnahmen.instanz.ort?.call(datei);
      return await (ort == null ? SoLoud.instance.loadAsset(datei, mode: LoadMode.disk) : SoLoud.instance.loadFile(ort, mode: LoadMode.disk));
    } catch (e) {
      if (e is! NochNicht) debugPrint('Klang $name fehlt: $e');
      unawaited(_laedt.remove(name));
      return null;
    }
  }

  /// Schaltet den Ton an oder aus und merkt sich die Wahl.
  Future<void> schalten(bool wert) async {
    an.value = wert;
    if (wert && _gestartet) unawaited(_hochfahren());
    _atmoStellen();
    _musikStellen();
    dauertoene(_dauer);
    if (!wert) {
      _stichStoppen();
      aufnahmeStopp();
    }
    try {
      (await SharedPreferences.getInstance()).setBool(_schluesselAn, wert);
    } catch (_) {}
  }

  /// Lautstärke der Klänge, der Atmosphäre, der Musik und der Stimme (je 0..1). Was gerade
  /// läuft, folgt sofort; [speichern] merkt sich die Werte (am Ende des
  /// Ziehens, nicht bei jedem Schritt).
  void setzeLautstaerke({double? effekte, double? atmosphaere, double? musik, double? stimme, bool speichern = false}) {
    if (effekte != null) this.effekte = effekte.clamp(0.0, 1.0);
    if (atmosphaere != null) {
      this.atmosphaere = atmosphaere.clamp(0.0, 1.0);
      final h = _atmoGriff;
      if (h != null && _bereit) _versuche((s) => s.setVolume(h, _atmoLaut));
      _orteStellen(const Duration(milliseconds: 60));
    }
    if (musik != null) {
      this.musik = musik.clamp(0.0, 1.0);
      musikLautstaerke.value = this.musik;
      _musikPegeln(const Duration(milliseconds: 60));
    }
    if (stimme != null) {
      this.stimme = stimme.clamp(0.0, 1.0);
      stimmeLautstaerke.value = this.stimme;
      final h = _aufnahmeGriff;
      if (h != null && _bereit) _versuche((s) => s.setVolume(h, this.stimme));
    }
    lautstaerke.value = (this.effekte, this.atmosphaere);
    if (speichern) unawaited(_lautstaerkeSpeichern());
  }

  Future<void> _lautstaerkeSpeichern() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setDouble(_schluesselEffekte, effekte);
      await p.setDouble(_schluesselAtmo, atmosphaere);
      await p.setDouble(_schluesselMusik, musik);
      await p.setDouble(_schluesselStimme, stimme);
    } catch (_) {}
  }

  Future<void> setzeAlsText(bool ja) async {
    alsText.value = ja;
    if (ja) _schreibe('streichholz');
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_schluesselText, ja);
    } catch (_) {}
  }

  void _schreibe(String name) {
    if (alsText.value && klangtexte.contains(name)) zuLesen.value = (name: name, nr: (zuLesen.value?.nr ?? 0) + 1);
  }

  /// Wer in Hörweite kommt, steht einmal da und dann eine Weile nicht wieder,
  /// auch wenn man am Rand der Hörweite hin und her geht.
  final Map<String, DateTime> _gelesen = {};
  void _schreibeOrt(String name) {
    final jetzt = DateTime.now(), zuletzt = _gelesen[name];
    if (zuletzt != null && jetzt.difference(zuletzt) < const Duration(minutes: 2)) return;
    _gelesen[name] = jetzt;
    _schreibe(name);
  }

  static const _geraet = MethodChannel('mordakte/geraet');
  final Set<Object> _trotzStumm = {};

  /// Auf dem iPhone schweigen Spiele, wenn der Stummschalter an ist. Wer
  /// ausdrücklich vorlesen lässt ([wer], etwa der Abend am Tisch oder eine
  /// Kostprobe), will es trotzdem hören. Alles andere folgt dem Schalter.
  void trotzStumm(Object wer, bool ja) {
    final vorher = _trotzStumm.isNotEmpty;
    ja ? _trotzStumm.add(wer) : _trotzStumm.remove(wer);
    final jetzt = _trotzStumm.isNotEmpty;
    if (jetzt == vorher || !_gestartet || kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    unawaited(_geraet.invokeMethod<void>('laut', jetzt).catchError((Object _) {}));
  }

  void _versuche(void Function(SoLoud s) f) {
    try {
      f(SoLoud.instance);
    } catch (_) {}
  }

  void _ruhen(bool ja) {
    if (_verborgen == ja) return;
    _verborgen = ja;
    if (!_bereit) return;
    for (final h in [_atmoGriff, ..._ortGriffe.values, ..._dauerGriffe.values, _lauf?.basis, ...?_lauf?.weitere, _stichGriff, _aufnahmeGriff]) {
      if (h != null) _versuche((s) => s.setPause(h, ja || h == _aufnahmeGriff && _angehalten));
    }
  }

  /// Hält die Erzählerstimme in der Pause des Abends an und lässt sie danach weiterlesen.
  /// Musik und Atmosphäre laufen weiter, damit man an ihren Reglern hört, was man tut.
  void stimmeAnhalten(bool ja) {
    angehalten = ja;
    final h = _aufnahmeGriff;
    if (h != null && _bereit && !_verborgen) _versuche((s) => s.setPause(h, ja));
  }

  // --- Geräusche -------------------------------------------------------------------

  /// Halbtöne von D bis zum Grundton der laufenden Musik. Einsätze und
  /// Würfelproben stehen in D und werden darauf umgestimmt.
  int tonart = 0;

  static const _musikalisch = {'erfolg', 'pech', 'aufhorchen'};

  /// Der Fall, in dem gerade gespielt wird (`ravensmoor`, bei der großen Geschichte `geschichte`). „Geschafft“ und
  /// „daneben“ klingen dann nach seiner Musik, sonst nach Harfe und Klarinette.
  static bool hatFarbe(String? akte) => geraeuschNamen.containsKey('erfolg_$akte');
  String? get farbe => _farbe;
  String? _farbe;
  set farbe(String? akte) {
    final neu = hatFarbe(akte) ? akte : null;
    if (neu == _farbe) return;
    _farbe = neu;
    if (neu != null) halteBereit(neu);
  }

  final Map<String, int> _zuletzt = {};

  /// Spielt einen kurzen Klang. Gibt es mehrere Fassungen, wechselt er
  /// zwischen ihnen und nimmt nie zweimal dieselbe; [streuung] verändert die
  /// Tonhöhe leicht, damit Wiederholungen lebendig klingen. [nach] wartet.
  /// Ohne [spuerbar] tippt das Telefon nicht mit.
  /// [lage] schiebt ihn nach links (-1) oder rechts (1).
  void spiele(String name, {double laut = 1, int varianten = 0, double streuung = 0.04, double tonhoehe = 1, double lage = 0, Duration nach = Duration.zero, bool spuerbar = true}) {
    if (!_gestartet || _verborgen) return;
    if (nach > Duration.zero) {
      Timer(nach, () => spiele(name, laut: laut, streuung: streuung, tonhoehe: tonhoehe, lage: lage, spuerbar: spuerbar));
      return;
    }
    // Zu spüren und zu lesen ist der Augenblick auch bei ausgeschaltetem Ton.
    if (spuerbar) fuehle(name);
    _schreibe(name);
    if (!_bereit || !an.value) return;
    // Wo jemand spricht, tippt niemand mit, und der Rest tritt zurück.
    final spricht = _unterStimme < 1;
    if (spricht && name == 'tippen') return;
    final klingt = _farbe != null && (name == 'erfolg' || name == 'pech') ? '${name}_$_farbe' : name;
    if (_geraeusche[klingt] == null) return _geraeuschNach(klingt, () => _spiele(klingt, laut, streuung, tonhoehe, lage));
    _spiele(klingt, laut, streuung, tonhoehe, lage);
  }

  void _spiele(String name, double laut, double streuung, double tonhoehe, double lage) {
    final fassungen = _geraeusche[name], spricht = _unterStimme < 1;
    if (fassungen == null || fassungen.isEmpty || !an.value) return;
    var n = _zufall.nextInt(fassungen.length);
    if (n == _zuletzt[name]) n = (n + 1) % fassungen.length;
    _zuletzt[name] = n;
    _versuche((s) {
      final h = s.play(fassungen[n], volume: (laut * effekte * (spricht ? 0.6 : 1)).clamp(0.0, 1.0), pan: lage.clamp(-1.0, 1.0));
      final hoehe = _musikalisch.contains(name) ? tonhoehe * math.pow(2, tonart / 12) : tonhoehe * (1 + (_zufall.nextDouble() * 2 - 1) * streuung);
      if ((hoehe - 1).abs() > 0.001) s.setRelativePlaySpeed(h, hoehe.toDouble());
    });
  }

  static List<int> _mitten(String art) => switch (art) {
    'kino' => kinotastenMitte,
    'summen' => summtastenMitte,
    _ => tastenMitte,
  };

  /// Eine Taste anschlagen: [midi] ist der Ton (69 ist A4), [art] `klavier`,
  /// `spieluhr`, `faden` oder `summen` (fünf Herren, 34 bis 64). Gut zwischen 54 und 90; das Kinoklavier (`kino`) geht von
  /// 30 bis 98. [nach] wartet.
  void taste(int midi, {String art = 'klavier', double laut = 1, double lage = 0, Duration nach = Duration.zero}) {
    final mitte = _mitten(art).reduce((a, b) => (midi - a).abs() <= (midi - b).abs() ? a : b);
    spiele('taste_${art}_$mitte', laut: laut, streuung: 0, tonhoehe: math.pow(2, (midi - mitte) / 12).toDouble(), lage: lage, nach: nach, spuerbar: false);
  }

  SoundHandle? _einmalGriff;
  int _einmalNr = 0;

  /// Spielt genau diese Datei (`donner2`, `szene_hufe`, `fern_bahn1`), jedes Mal
  /// gleich: für Rätsel, in denen man Geräusche vergleicht. Was vorher so klang,
  /// hört auf.
  void einmal(String datei, {double laut = 1, double tonhoehe = 1, double lage = 0, Duration nach = Duration.zero}) {
    assert(!datei.contains('.'), '$datei: ohne Endung, sonst ist die Datei nicht zu finden.');
    if (nach > Duration.zero) {
      if (!_bereit || !an.value) return;
      final nr = _einmalNr;
      Timer(nach, () {
        if (nr == _einmalNr) einmal(datei, laut: laut, tonhoehe: tonhoehe, lage: lage);
      });
      return;
    }
    einmalStopp();
    if (!_bereit || !an.value) return;
    final nr = _einmalNr, uhr = Stopwatch()..start();
    void los(AudioSource? q) {
      if (q == null || nr != _einmalNr || !an.value || uhr.elapsed > _zuSpaet) return;
      _versuche((s) {
        final h = _einmalGriff = s.play(q, volume: (laut * effekte * (datei.startsWith('fern_') ? 2.2 : 1)).clamp(0.0, 1.6), pan: lage.clamp(-1.0, 1.0));
        if (tonhoehe != 1) s.setRelativePlaySpeed(h, tonhoehe);
      });
    }

    if (datei.startsWith('fern_') || datei.startsWith('szene_')) return unawaited(_hole(datei).then(los));
    // `taste_spieluhr_81` heißt selbst so, `donner2` ist die zweite Fassung von `donner`.
    final m = RegExp(r'^(.*?)(\d*)$').firstMatch(datei)!;
    final (name, fassung) = geraeuschNamen.containsKey(datei) ? (datei, 1) : (m[1]!, int.tryParse(m[2]!) ?? 1);
    if (!geraeuschNamen.containsKey(name)) return;
    unawaited(_geraeusch(name).then((fassungen) {
      if (fassungen.isNotEmpty) los(fassungen[(fassung - 1).clamp(0, fassungen.length - 1)]);
    }));
  }

  void einmalStopp() {
    _einmalNr++;
    if (_einmalGriff case final h?) _ausblenden(h, const Duration(milliseconds: 90));
    _einmalGriff = null;
  }

  // --- Bänder aus einzelnen Klängen ---------------------------------------------------------------

  final Map<String, AudioSource> _band = {};
  final List<SoundHandle> _bandGriffe = [];

  /// Holt alle [dateien] eines Bandes (`gang_absatz2`, `szene_husten`, `atmo_regen`), damit
  /// danach jeder Klang auf die Hundertstel kommt. Was fehlt, bleibt stumm.
  Future<void> bandLaden(Iterable<String> dateien) async {
    if (!_bereit) return;
    await Future.wait([
      for (final d in dateien.toSet())
        if (!_band.containsKey(d))
          () async {
            if (RegExp('^(szene|fern|atmo|quelle)_').hasMatch(d)) {
              if (await _hole(d) case final q?) _band[d] = q;
              return;
            }
            final (name, nr) = geraeuschNamen.containsKey(d) ? (d, 1) : (d.replaceFirst(RegExp(r'\d+$'), ''), int.parse(RegExp(r'\d+$').stringMatch(d) ?? '1'));
            if (!geraeuschNamen.containsKey(name)) return;
            final fassungen = await _geraeusch(name);
            if (nr <= fassungen.length) _band[d] = fassungen[nr - 1];
          }(),
    ]);
  }

  /// Spielt einen geladenen Klang des Bandes: [lage] links bis rechts, [tempo] wie schnell die
  /// Spulen laufen, [ab] mittendrin. Mit [schleife] läuft er, bis [bandHalt] kommt.
  void bandKlang(String datei, {double laut = 1, double lage = 0, double tempo = 1, Duration ab = Duration.zero, bool schleife = false}) {
    final q = _band[datei];
    if (q == null || !_bereit || !an.value || _verborgen) return;
    _versuche((s) {
      final h = s.play(q, volume: (laut * (schleife ? math.max(atmosphaere, 0.2) : effekte)).clamp(0.0, 1.4), pan: lage.clamp(-1.0, 1.0), looping: schleife);
      if ((tempo - 1).abs() > 0.001) s.setRelativePlaySpeed(h, tempo);
      if (ab > Duration.zero) s.seek(h, ab);
      _bandGriffe.add(h);
      if (_bandGriffe.length > 48) _bandGriffe.removeRange(schleife ? 0 : 1, 16);
    });
  }

  /// Hält das Band an: Alles darauf hört auf.
  void bandHalt() {
    for (final h in _bandGriffe) {
      _ausblenden(h, const Duration(milliseconds: 60));
    }
    _bandGriffe.clear();
  }

  /// Vergisst die Klänge des letzten Bandes.
  void bandWeg() {
    bandHalt();
    _band.clear();
  }

  // --- Atmosphäre --------------------------------------------------------------------

  SoundHandle? _atmoGriff;
  String? _atmoName;
  String? _atmoKarte;
  String? _atmoGrund;
  String? _atmoRaum;
  bool _grundGilt = false;

  /// Atmosphäre der Karte (`atmo_regen` …), solange sie zu sehen ist; `null`
  /// gibt an [grundAtmosphaere] zurück. Blendet in 1,5 s über.
  void atmosphaereSpielen(String? name) {
    _atmoKarte = name;
    if (name == null) {
      _atmoRaum = null;
      _orte = const {};
      _imHaus = 1;
      _orteStellen(const Duration(milliseconds: 600));
    }
    _atmoStellen();
  }

  /// Atmosphäre des Raums, in dem die eigene Figur gerade steht (Grabkammer,
  /// Regie). Geht allem anderen vor; `null`: Hier klingt es wie überall.
  void raumAtmosphaere(String? name) {
    if (name == _atmoRaum) return;
    _atmoRaum = name;
    _atmoStellen();
  }

  /// Atmosphäre des Abends oder der Detektei, wenn keine Karte eine eigene hat.
  /// Mit [gilt] behält sie auch auf der Karte recht.
  void grundAtmosphaere(String? name, {bool gilt = false}) {
    _atmoGrund = name;
    _grundGilt = gilt && name != null;
    _atmoStellen();
  }

  /// Welten, die ihren Klang auch auf der Karte behalten: Die Karte kennt nur
  /// Kulisse und Wetter und ließe es im Fernsehstudio regnen.
  static const _eigeneWelt = {'atmo_studio', 'atmo_garten', 'atmo_wueste', 'atmo_morgen', 'atmo_schneezug', 'atmo_hurrikan', 'atmo_schokolade', 'atmo_schokotag', 'atmo_schokonacht', 'atmo_schokonebel', 'atmo_schokofrueh', 'atmo_schokokalt', 'atmo_palazzo', 'atmo_kanal', 'atmo_hochwasser', 'atmo_kanaltag', 'atmo_palazzotag'};

  /// Was von draußen kommt und im Haus leiser wird.
  static const _vonDraussen = {'atmo_regen', 'atmo_dampfer', 'atmo_wind', 'atmo_neon', 'atmo_garten', 'atmo_wueste', 'atmo_morgen', 'atmo_moor', 'atmo_schnee', 'atmo_grabung', 'atmo_pool', 'atmo_nachsturm', 'atmo_sonntag', 'atmo_sandsturm', 'atmo_gartenfest', 'atmo_gartennacht', 'atmo_gartenfrueh', 'atmo_tauwetter', 'atmo_hafen', 'atmo_hafenebbe', 'atmo_hafenabend', 'atmo_burgjuni', 'atmo_burgnacht', 'atmo_freibad', 'atmo_freibadstill', 'atmo_freibadabend', 'atmo_see', 'atmo_seestill', 'atmo_seefrueh', 'atmo_pensionsgarten', 'atmo_schulhof', 'atmo_sternnacht', 'atmo_herbsthof', 'atmo_schneemorgen', 'atmo_schokofrueh'};

  double _imHaus = 1;
  double get _atmoLaut => atmosphaere * _unterStimme * (_vonDraussen.contains(_atmoName) ? _imHaus : 1);

  void _atmoStellen() {
    if (!_bereit) return;
    final wunsch = !an.value ? null : _atmoRaum ?? (_grundGilt || _eigeneWelt.contains(_atmoGrund) ? _atmoGrund : _atmoKarte ?? _atmoGrund);
    if (!an.value) _orteStellen(const Duration(milliseconds: 300));
    if (wunsch == _atmoName) return;
    final alt = _atmoGriff;
    _atmoGriff = null;
    _atmoName = wunsch;
    if (alt != null) _ausblenden(alt, const Duration(milliseconds: 1500));
    if (protokoll) debugPrint('KLANG atmosphaere=$wunsch');
    _fernerWarten();
    if (wunsch == null) return;
    unawaited(_hole(wunsch).then((q) {
      // Inzwischen kann etwas anderes gewünscht sein.
      if (q == null || _atmoName != wunsch || _atmoGriff != null) return;
      _versuche((s) {
        final h = s.play(q, volume: 0, looping: true, paused: _verborgen);
        s.setProtectVoice(h, true);
        s.fadeVolume(h, _atmoLaut, const Duration(milliseconds: 1500));
        _atmoGriff = h;
      });
    }));
  }

  void _ausblenden(SoundHandle h, Duration dauer) => _versuche((s) {
        s.setProtectVoice(h, false);
        s.fadeVolume(h, 0, dauer);
        s.scheduleStop(h, dauer + const Duration(milliseconds: 100));
      });

  final _ferne = FerneLaute();
  Timer? _fernUhr;

  /// Der nächste Laut aus der Ferne; ohne Atmosphäre keiner.
  void _fernerWarten([Duration? frist]) {
    _fernUhr?.cancel();
    _fernUhr = _atmoName == null ? null : Timer(frist ?? _ferne.pause(), _fernerLaut);
  }

  /// Spielt ihn, wenn niemand spricht. Sonst wartet er, bis Ruhe ist.
  void _fernerLaut() {
    if (_verborgen || _unterStimme < 1 || atmosphaere <= 0) return _fernerWarten(const Duration(seconds: 9));
    final f = _ferne.naechster(_atmoName);
    _fernerWarten();
    if (f == null) return;
    if (protokoll) debugPrint('KLANG fern=${f.datei}');
    unawaited(_hole(f.datei).then((q) {
      if (q == null || !an.value || _unterStimme < 1) return;
      final haus = FerneLaute.vonDraussen.contains(f.name) ? _imHaus : 1.0;
      _versuche((s) => s.play(q, volume: (f.laut * atmosphaere * haus).clamp(0.0, 1.0), pan: f.lage));
      _schreibe('fern_${f.name}');
    }));
  }

  /// Spielt einen fernen Laut [name] sofort und aus der Mitte (Klangpult),
  /// angehoben auf die Lautheit der anderen Geräusche: Hier ist er kein
  /// Hintergrund, jemand hat ihn gerufen.
  void spieleFern(String name) {
    _schreibe('fern_$name');
    if (!_bereit || !an.value) return;
    unawaited(_hole(_ferne.fassung(name)).then((q) {
      if (q != null) _versuche((s) => s.play(q, volume: 2.2 * effekte));
    }));
  }

  // --- Klänge mit Ort ----------------------------------------------------------------------

  Map<String, Ortsklang> _orte = const {};
  final Map<String, SoundHandle> _ortGriffe = {};

  /// Was die eigene Figur um sich hört (`quelle_kamin` … mit Nähe und
  /// Richtung). Was fehlt, verklingt. [draussen] öffnet Wetter und Nacht.
  void ortsklaenge(Map<String, Ortsklang> neu, {required bool draussen}) {
    const weich = Duration(milliseconds: 260);
    for (final name in neu.keys) {
      if (!_orte.containsKey(name) && klangtexte.contains(name)) _schreibeOrt(name);
    }
    _orte = neu;
    _orteStellen(weich);
    // Vor der Jukebox tritt die Filmmusik zurück, sonst spielten zwei Kapellen.
    var kapelle = 0.0;
    for (final name in Klangquellen.musik) {
      kapelle = math.max(kapelle, neu[name]?.laut ?? 0);
    }
    if ((kapelle - _kapelle).abs() > 0.02 || kapelle == 0 && _kapelle > 0) {
      _kapelle = kapelle;
      _musikPegeln(const Duration(milliseconds: 500));
    }
    final haus = draussen ? 1.0 : Klangquellen.imHaus;
    if (haus == _imHaus) return;
    _imHaus = haus;
    final h = _atmoGriff;
    if (h != null && _bereit) _versuche((s) => s.fadeVolume(h, _atmoLaut, const Duration(milliseconds: 900)));
  }

  void _orteStellen(Duration dauer) {
    if (!_bereit) return;
    final soll = an.value ? _orte : const <String, Ortsklang>{};
    for (final name in [..._ortGriffe.keys]) {
      if (!soll.containsKey(name)) _ausblenden(_ortGriffe.remove(name)!, dauer + const Duration(milliseconds: 300));
    }
    for (final MapEntry(key: name, value: (:laut, :lage)) in soll.entries) {
      final h = _ortGriffe[name];
      if (h != null) {
        _versuche((s) {
          s.fadeVolume(h, laut * atmosphaere * _unterStimme, dauer);
          s.fadePan(h, lage, dauer);
        });
        continue;
      }
      unawaited(_hole(name).then((q) {
        final jetzt = _orte[name];
        if (q == null || jetzt == null || !an.value || _ortGriffe.containsKey(name)) return;
        _versuche((s) {
          final h = _ortGriffe[name] = s.play(q, volume: 0, pan: jetzt.lage, looping: true, paused: _verborgen);
          s.setProtectVoice(h, true);
          s.fadeVolume(h, jetzt.laut * atmosphaere * _unterStimme, const Duration(milliseconds: 700));
          if (protokoll) debugPrint('KLANG ort=$name');
        });
      }));
    }
  }

  // --- Dauertöne einer Szene ------------------------------------------------------------------

  Map<String, ({double laut, double tonhoehe})> _dauer = const {};
  final Map<String, SoundHandle> _dauerGriffe = {};

  /// Schleifen, die eine Szene selbst steuert (`quelle_band`, `quelle_brummen`
  /// …), jede mit Lautstärke und Tonhöhe. Was fehlt, verklingt; ohne Angabe
  /// verklingt alles.
  void dauertoene([Map<String, ({double laut, double tonhoehe})> neu = const {}]) {
    _dauer = neu;
    if (!_bereit) return;
    const weich = Duration(milliseconds: 90);
    final soll = an.value ? neu : const <String, ({double laut, double tonhoehe})>{};
    for (final name in [..._dauerGriffe.keys]) {
      if (!soll.containsKey(name)) _ausblenden(_dauerGriffe.remove(name)!, const Duration(milliseconds: 220));
    }
    for (final MapEntry(key: name, value: (:laut, :tonhoehe)) in soll.entries) {
      final h = _dauerGriffe[name];
      if (h != null) {
        _versuche((s) {
          s.fadeVolume(h, laut * effekte, weich);
          s.setRelativePlaySpeed(h, tonhoehe);
        });
        continue;
      }
      // Was für ein Band schon geladen ist, klingt sofort.
      final da = _band[name];
      unawaited((da == null ? _hole(name) : Future<AudioSource?>.value(da)).then((q) {
        final jetzt = _dauer[name];
        if (q == null || jetzt == null || !an.value || _dauerGriffe.containsKey(name)) return;
        _versuche((s) {
          final h = _dauerGriffe[name] = s.play(q, volume: 0, looping: true, paused: _verborgen);
          s.setProtectVoice(h, true);
          s.setRelativePlaySpeed(h, jetzt.tonhoehe);
          s.fadeVolume(h, jetzt.laut * effekte, const Duration(milliseconds: 160));
        });
      }));
    }
  }

  // --- Musik -------------------------------------------------------------------------------

  _Lauf? _lauf;
  String? _musikName;
  bool _musikMitSpannung = false;
  double _musikPegel = 1;
  double _spannung = 0;

  /// Solange ein Einsatz klingt, tritt die Musik zurück.
  double _musikWeicht = 1;

  /// Musik [name] (`detektei`, `schlosskeller` …) oder `null` für Stille. Mit
  /// [zweispurig] läuft die Spannungsspur im Gleichschritt mit und ist nach
  /// [spannung] (0..1) zu hören. Ein Stück aus Schichten ([musikSchichten]) bringt
  /// alle mit; je mehr Spannung, desto mehr davon klingen. [pegel] senkt beide Spuren, etwa unter
  /// Gesprächen. Dasselbe Stück läuft weiter und wird nur neu gepegelt.
  void musikSpielen(String? name, {bool zweispurig = false, double pegel = 1, double spannung = 0, Duration blende = const Duration(milliseconds: 2500)}) {
    final gleich = name == _musikName;
    if (!gleich) _musikDreht = 1;
    _musikName = name;
    _musikMitSpannung = zweispurig;
    _musikPegel = pegel.clamp(0.0, 1.0);
    _spannung = spannung.clamp(0.0, 1.0);
    if (gleich) {
      _musikPegeln(blende);
    } else {
      _musikStellen(blende);
    }
  }

  String? get musikStueck => _musikName;

  double _musikDreht = 1;

  /// Dreht die Platte schneller (über 1) oder langsamer. Gilt, bis ein anderes Stück kommt.
  void musikDrehen(double tempo) {
    if ((tempo - _musikDreht).abs() < 0.002) return;
    _musikDreht = tempo;
    final l = _lauf;
    if (l == null || !_bereit) return;
    _versuche((s) {
      for (final h in [l.basis, ...l.weitere]) {
        s.setRelativePlaySpeed(h, tempo);
      }
    });
  }

  /// Holt das Stück [name] schon, damit es gleich ohne Lücke übernehmen kann.
  void musikVorlegen(String name) {
    if (_bereit && an.value) unawaited(_hole('musik_$name'));
  }

  /// Unter der Vorlesestimme ist alles leiser.
  double _unterStimme = 1;

  /// Wie nah die eigene Figur an einer Musik auf der Karte steht, 0 bis 1.
  double _kapelle = 0;

  double get _laut => musik * _musikPegel * _musikWeicht * _unterStimme * (1 - 0.92 * math.min(1, 1.6 * _kapelle));

  Timer? _stimmePause;

  /// Die Vorlesestimme beginnt oder endet: Musik und Atmosphäre machen Platz.
  /// Zwischen zwei Texten bleiben sie leise, damit sie nicht aufwogen. [allein]:
  /// Die Aufnahme bringt ihre eigene Musik mit, alles andere schweigt.
  void stimmeSpricht(bool ja, {bool allein = false}) {
    _stimmePause?.cancel();
    _stimmePause = null;
    if (ja) {
      _unterStimmePegeln(true, allein: allein);
    } else if (_unterStimme < 1) {
      _stimmePause = Timer(const Duration(milliseconds: 700), () => _unterStimmePegeln(false));
    }
  }

  void _unterStimmePegeln(bool ja, {bool allein = false}) {
    final neu = !ja ? 1.0 : allein ? 0.0 : 0.35;
    if (neu == _unterStimme) return;
    _unterStimme = neu;
    final dauer = Duration(milliseconds: ja ? 350 : 1400);
    _musikPegeln(dauer);
    final h = _atmoGriff;
    if (h != null && _bereit) _versuche((s) => s.fadeVolume(h, _atmoLaut, dauer));
    _orteStellen(dauer);
  }

  void _musikPegeln(Duration dauer) {
    final l = _lauf;
    if (l == null || !_bereit) return;
    _versuche((s) {
      s.fadeVolume(l.basis, _laut, dauer);
      for (final (i, h) in l.weitere.indexed) {
        s.fadeVolume(h, _laut * (_spannung * l.weitere.length - i).clamp(0.0, 1.0), dauer);
      }
    });
  }

  void _musikStellen([Duration blende = const Duration(milliseconds: 2500)]) {
    if (!_bereit) return;
    final name = an.value ? _musikName : null;
    if (_lauf?.name == name) return;
    final alt = _lauf;
    _lauf = null;
    if (alt != null) {
      _ausblenden(alt.basis, blende);
      for (final h in alt.weitere) {
        _ausblenden(h, blende);
      }
    }
    if (protokoll) debugPrint('KLANG musik=$name');
    if (name == null) return;
    final zwei = _musikMitSpannung;
    unawaited(() async {
      final basis = await _hole('musik_$name');
      final spuren = (await Future.wait([for (final d in weitereSpuren(name, zweispurig: zwei)) _hole(d)])).nonNulls.toList();
      if (_musikName != name || !an.value || _lauf != null) return;
      // Ein Handy ohne Netz hat die Musik der Spielteile vielleicht noch nicht.
      if (basis == null) return name.startsWith('spiel_') ? musikSpielen('detektei', pegel: _musikPegel, blende: blende) : null;
      _versuche((s) {
        final b = s.play(basis, volume: 0, looping: true, paused: true);
        final weitere = [for (final q in spuren) s.play(q, volume: 0, looping: true, paused: true)];
        for (final h in [b, ...weitere]) {
          s.setProtectVoice(h, true);
          // Auch die stumme Spannungsspur zählt mit, sonst liefen beide auseinander.
          s.setInaudibleBehavior(h, true, false);
          if (_musikDreht != 1) s.setRelativePlaySpeed(h, _musikDreht);
        }
        _lauf = _Lauf(name, b, weitere);
        if (_verborgen) return;
        if (weitere.isEmpty) {
          s.setPause(b, false);
        } else {
          // Als Gruppe im selben Augenblick los.
          final g = s.createVoiceGroup();
          s.addVoicesToGroup(g, [b, ...weitere]);
          s.setPause(g, false);
          s.destroyVoiceGroup(g);
        }
      });
      _musikPegeln(blende);
    }());
  }

  // --- Erzählerstimme -------------------------------------------------------------------

  SoundHandle? _aufnahmeGriff;
  bool _angehalten = false;
  int _aufnahmeNummer = 0;

  /// Spielt die Aufnahme [datei] der Erzählerstimme. `true`, wenn sie bis zum
  /// Ende lief; `false` nach [aufnahmeStopp], ohne Ton und bei Fehlern.
  Future<bool> sprichAufnahme(String datei) {
    final ort = Aufnahmen.instanz.ort?.call(datei);
    return _sprich(datei, Aufnahmen.instanz.einsaetze(datei), (s) => ort == null ? s.loadAsset(datei, mode: LoadMode.disk) : s.loadFile(ort, mode: LoadMode.disk));
  }

  /// Dasselbe für eine Aufnahme aus dem Speicher (Zeile eines Kapitelbands).
  /// [name] unterscheidet sie von anderen.
  /// [ab] beginnt mittendrin.
  Future<bool> sprichDaten(String name, Uint8List daten, {List<Einsatz> einsaetze = const [], Duration ab = Duration.zero}) => _sprich(name, einsaetze, (s) => s.loadMem(name, daten, mode: LoadMode.disk), ab: ab);

  /// Inhalt einer Datei aus der App oder, wenn sie nachgeladen wurde, vom Gerät.
  Future<Uint8List> rohdaten(String datei) async {
    final ort = Aufnahmen.instanz.ort?.call(datei);
    return ort == null ? Uint8List.sublistView(await rootBundle.load(datei)) : dateiLesen(ort);
  }

  Future<bool> _sprich(String datei, List<Einsatz> einsaetze, Future<AudioSource> Function(SoLoud s) laden, {Duration ab = Duration.zero}) async {
    if (!_bereit || !an.value) return false;
    aufnahmeStopp();
    _angehalten = false;
    final nummer = _aufnahmeNummer;
    if (protokoll) debugPrint('KLANG stimme=$datei');
    AudioSource? quelle;
    try {
      final s = SoLoud.instance;
      quelle = await laden(s);
      if (nummer != _aufnahmeNummer) return false;
      final ende = quelle.allInstancesFinished.first;
      final h = _aufnahmeGriff = s.play(quelle, volume: stimme * _aufnahmePegel, paused: _verborgen || _angehalten);
      s.setProtectVoice(h, true);
      if (_tempo != 1) s.setRelativePlaySpeed(h, _tempo);
      if (ab > Duration.zero) s.seek(h, ab);
      _szeneBeginnen(h, einsaetze);
      await ende;
      if (nummer != _aufnahmeNummer) return false;
      _aufnahmeGriff = null;
      _szeneEnden();
      return true;
    } catch (e) {
      debugPrint('Aufnahme $datei fehlt: $e');
      return false;
    } finally {
      final q = quelle;
      if (q != null) unawaited(SoLoud.instance.disposeSource(q).catchError((_) {}));
    }
  }

  // --- Zurufe -----------------------------------------------------------------------------

  SoundHandle? _rufGriff;
  int _rufNummer = 0;

  /// Eine Stimme aus dem Raum, neben allem anderen: Musik und Vorleser weichen
  /// ihr nicht. [laut] und [lage] sagen, wie nah und auf welcher Seite; mit
  /// [rufStellen] wandert sie mit. Ein neuer Ruf fällt dem alten ins Wort.
  Future<void> ruf(String name, Uint8List daten, {double laut = 1, double lage = 0}) async {
    rufStopp();
    if (!_bereit || !an.value || _verborgen) return;
    final nummer = _rufNummer;
    AudioSource? quelle;
    try {
      final s = SoLoud.instance;
      quelle = await s.loadMem(name, daten);
      if (nummer != _rufNummer) return;
      final ende = quelle.allInstancesFinished.first;
      _rufGriff = s.play(quelle, volume: (laut * stimme).clamp(0.0, 1.0), pan: lage);
      await ende;
      if (nummer == _rufNummer) _rufGriff = null;
    } catch (e) {
      debugPrint('Ruf $name fehlt: $e');
    } finally {
      final q = quelle;
      if (q != null) unawaited(SoLoud.instance.disposeSource(q).catchError((_) {}));
    }
  }

  void rufStellen(double laut, double lage) {
    final h = _rufGriff;
    if (h == null || !_bereit) return;
    const weich = Duration(milliseconds: 120);
    _versuche((s) {
      s.fadeVolume(h, (laut * stimme).clamp(0.0, 1.0), weich);
      s.fadePan(h, lage, weich);
    });
  }

  void rufStopp() {
    _rufNummer++;
    final h = _rufGriff;
    _rufGriff = null;
    if (h != null && _bereit) _ausblenden(h, const Duration(milliseconds: 90));
  }

  double _tempo = 1, _aufnahmePegel = 1;

  /// Wie schnell diese und jede weitere Aufnahme läuft: 1 ist richtig, 0.5 halb
  /// so schnell und eine Oktave tiefer, wie bei einem Tonband. [pegel] nimmt sie
  /// zurück. Wer das verstellt, stellt es wieder auf 1.
  void aufnahmeTempo(double tempo, {double pegel = 1}) {
    _tempo = tempo.clamp(0.25, 4);
    _aufnahmePegel = pegel;
    final h = _aufnahmeGriff;
    if (h == null) return;
    _versuche((s) {
      s.setRelativePlaySpeed(h, _tempo);
      s.setVolume(h, stimme * pegel);
    });
  }

  /// Hält die laufende Aufnahme an oder lässt sie weiterlaufen.
  void aufnahmeRuht(bool ja) {
    _angehalten = ja;
    final h = _aufnahmeGriff;
    if (h != null) _versuche((s) => s.setPause(h, ja || _verborgen));
  }

  /// Wo die laufende Aufnahme gerade ist, oder `null`, wenn keine läuft.
  Duration? get aufnahmeStelle {
    final h = _aufnahmeGriff;
    if (h == null) return null;
    Duration? stelle;
    _versuche((s) => stelle = s.getPosition(h));
    return stelle;
  }

  /// Springt in der laufenden Aufnahme, etwa im Mitlesetext einer Sendung.
  void aufnahmeSpringt(Duration stelle) {
    final h = _aufnahmeGriff;
    if (h != null) _versuche((s) => s.seek(h, stelle));
  }

  /// Kurzer Satz des Erzählers zwischendurch ([Aufnahmen.ansage]). Liest
  /// gerade jemand vor, entfällt er.
  Future<void> ansage(String name, {Duration nach = Duration.zero}) async {
    final datei = Aufnahmen.instanz.ansage(name);
    if (!_bereit || !an.value || datei == null) return;
    await Future<void>.delayed(nach);
    if (_aufnahmeGriff != null) return;
    stimmeSpricht(true);
    await sprichAufnahme(datei);
    if (_aufnahmeGriff == null) stimmeSpricht(false);
  }

  /// Bricht die laufende Aufnahme ab, weich in einem Atemzug.
  void aufnahmeStopp() {
    _aufnahmeNummer++;
    _szeneEnden();
    final h = _aufnahmeGriff;
    _aufnahmeGriff = null;
    if (h != null) _ausblenden(h, const Duration(milliseconds: 160));
  }

  // --- Geräusche in vorgelesenen Szenen --------------------------------------------------------

  Timer? _szene, _szeneHalt;
  bool _szeneDunkel = false;

  /// Der Abend macht Pause: Der Erzähler bleibt still, auch wenn er gerade nur
  /// für ein Geräusch innehält.
  bool angehalten = false;

  /// Lässt zur laufenden Aufnahme [h] ihre Geräusche fallen: „Dann klopft
  /// jemand am Gewächshaus“, und es klopft. Es zählt die Stelle in der
  /// Aufnahme, nicht die Uhr; steht sie still, warten auch die Geräusche.
  void _szeneBeginnen(SoundHandle h, List<Einsatz> folge) {
    if (folge.isEmpty || effekte <= 0) return;
    for (final e in folge) {
      if (szenenDatei(e.klang) case final datei?) {
        unawaited(_hole(datei));
      } else if (geraeuschNamen.containsKey(e.klang)) {
        unawaited(_geraeusch(e.klang));
      }
    }
    var n = 0;
    _szene = Timer.periodic(const Duration(milliseconds: 40), (uhr) {
      if (_verborgen || angehalten || _szeneHalt != null) return;
      _versuche((s) {
        final e = folge[n];
        if (s.getPosition(h).inMilliseconds < e.ms) return;
        if (++n == folge.length) uhr.cancel();
        _einsatz(e);
        // Ein Geräusch, das noch nicht auf dem Handy liegt, lässt den Erzähler nicht warten.
        if (e.halt == 0 || !_liegtVor(e.klang)) return;
        s.setPause(h, true);
        _szeneHalt = Timer(Duration(milliseconds: e.halt), () {
          _szeneHalt = null;
          if (_aufnahmeGriff == h && !_verborgen && !angehalten) _versuche((s) => s.setPause(h, false));
        });
      });
    });
  }

  void _szeneEnden() {
    _szene?.cancel();
    _szeneHalt?.cancel();
    _szene = _szeneHalt = null;
    if (_szeneDunkel) musikWeichen(1, const Duration(milliseconds: 2500));
    _szeneDunkel = false;
  }

  static bool _liegtVor(String klang) => switch (szenenDatei(klang)) {
    final d? => Aufnahmen.instanz.da?.call('assets/klang/${musikDatei(d)}') ?? true,
    null => true,
  };

  /// Die Datei eines Szenengeräuschs; `null` für die kurzen aus dem Katalog.
  static String? szenenDatei(String klang) => klang.startsWith('fern_') ? '${klang}1' : (klang.startsWith('szene_') ? klang : null);

  void _einsatz(Einsatz e) {
    if (protokoll) debugPrint('KLANG einsatz=${e.klang}');
    // Das Licht geht aus: Die Musik verstummt fast, bis der Text zu Ende ist.
    if (e.klang == 'dunkel') {
      _szeneDunkel = true;
      return musikWeichen(0.12, const Duration(milliseconds: 150));
    }
    fuehle(e.klang);
    if (szenenDatei(e.klang) case final datei?) {
      final pegel = e.laut * effekte * (e.klang.startsWith('fern_') ? 2.2 : 1), uhr = Stopwatch()..start();
      unawaited(_hole(datei).then((q) {
        // Ein Donner, der erst nach dem nächsten Satz kommt, ist keiner.
        if (q != null && an.value && uhr.elapsed < _zuSpaet) _versuche((s) => s.play(q, volume: pegel));
      }));
      return;
    }
    if (!geraeuschNamen.containsKey(e.klang)) return;
    unawaited(_geraeusch(e.klang).then((fassungen) {
      if (fassungen.isEmpty || !an.value) return;
      for (var i = 0; i < e.mal; i++) {
        Timer(Duration(milliseconds: 430 * i), () => _versuche((s) => s.play(fassungen[i % fassungen.length], volume: (e.laut * effekte).clamp(0.0, 1.0))));
      }
    }));
  }

  // --- Einsätze --------------------------------------------------------------------------------

  SoundHandle? _stichGriff;
  Timer? _stichEnde;

  /// Kurzer musikalischer Einsatz (`stich_fund`, `ende_meister` …) in der
  /// [tonart] der Musik, die zurückweicht und danach wiederkommt. [nach] wartet.
  void stich(String name, {double laut = 1, double weichen = 0.25, Duration nach = Duration.zero}) {
    if (!_gestartet || _verborgen) return;
    if (nach > Duration.zero) {
      Timer(nach, () => stich(name, laut: laut, weichen: weichen));
      return;
    }
    fuehle(name);
    if (!_bereit || !an.value || musik <= 0) return;
    if (protokoll) debugPrint('KLANG stich=$name');
    unawaited(_hole(name).then((q) {
      if (q == null || !an.value) return;
      _stichStoppen();
      _versuche((s) {
        final tempo = math.pow(2, tonart / 12).toDouble();
        final h = s.play(q, volume: (musik * 1.35 * laut * _unterStimme).clamp(0.0, 1.0));
        s.setProtectVoice(h, true);
        if (tonart != 0) s.setRelativePlaySpeed(h, tempo);
        _stichGriff = h;
        final dauer = s.getLength(q) * (0.72 / tempo);
        _musikWeicht = weichen;
        _musikPegeln(const Duration(milliseconds: 180));
        _stichEnde = Timer(dauer, () {
          _stichGriff = null;
          _musikWeicht = 1;
          _musikPegeln(const Duration(milliseconds: 1800));
        });
      });
    }));
  }

  /// Die Musik weicht auf [anteil] zurück und bleibt dort, bis er wieder 1 ist.
  void musikWeichen(double anteil, Duration dauer) {
    _musikWeicht = anteil;
    _musikPegeln(dauer);
  }

  /// Holt den Einsatz [name] schon jetzt, damit er gleich auf den Punkt kommt.
  void stichBereit(String name) {
    if (_bereit && an.value) unawaited(_hole(name));
  }

  void _stichStoppen() {
    _stichEnde?.cancel();
    _stichEnde = null;
    _musikWeicht = 1;
    final h = _stichGriff;
    _stichGriff = null;
    if (h != null) _ausblenden(h, const Duration(milliseconds: 300));
  }
}

/// Ein laufendes Musikstück mit allem, was im Gleichschritt mitläuft.
class _Lauf {
  const _Lauf(this.name, this.basis, this.weitere);
  final String name;
  final SoundHandle basis;
  final List<SoundHandle> weitere;
}
