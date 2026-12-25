import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../geraet/stimmlager.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import 'stueck.dart';
import 'tisch.dart';

/// Wer eine Zeile spricht. Ohne Aufnahme und ohne Ton steht sie so lange da, wie man zum Lesen braucht.
class Sprecher extends ChangeNotifier {
  Sprecher(this._baender) {
    if (_baender.isEmpty) return;
    Stimmlager.instanz.addListener(_holen);
    _baender.forEach(Stimmlager.instanz.holen);
    unawaited(_holen());
  }

  /// Für Proben: niemand spricht, alles steht seine Zeit.
  Sprecher.stumm() : _baender = const [];

  final List<String> _baender;
  final Map<String, Kapitelstimme> _da = {};
  bool _holt = false, _weg = false;
  int _auftrag = 0;
  Completer<void>? _warten;
  Timer? _uhr;

  Future<void> _holen() async {
    if (_holt || _weg) return;
    _holt = true;
    for (final b in _baender) {
      if (_da.containsKey(b)) continue;
      final k = await Kapitelstimme.laden(b);
      _weg || !k.gibtEs ? k.dispose() : _da[b] = k;
    }
    _holt = false;
    if (!_weg) notifyListeners();
  }

  Kapitelstimme? _wer(String rolle, String text) => _da.values.where((k) => k.hat(rolle, text)).firstOrNull;

  Duration dauer(String rolle, String text) => _wer(rolle, text)?.dauer(rolle, text) ?? Kapitelstimme.lesezeit(text);

  /// Sagt die Zeile; `true`, wenn sie zu Ende kam.
  Future<bool> sag(String rolle, String text) async {
    stopp();
    final meiner = _auftrag, uhr = Stopwatch()..start(), k = _wer(rolle, text);
    if (k != null && Klang.instanz.an.value && await k.sprich(rolle, text)) return meiner == _auftrag;
    if (meiner != _auftrag || _weg) return false;
    final c = _warten = Completer<void>(), rest = dauer(rolle, text) - uhr.elapsed;
    _uhr = Timer(rest.isNegative ? Duration.zero : rest, () => c.isCompleted ? null : c.complete());
    await c.future;
    return meiner == _auftrag && !_weg;
  }

  void stopp() {
    _auftrag++;
    _uhr?.cancel();
    if (_warten case final c? when !c.isCompleted) c.complete();
    _warten = null;
    for (final k in _da.values) {
      k.stopp();
    }
  }

  @override
  void dispose() {
    _weg = true;
    stopp();
    if (_baender.isNotEmpty) Stimmlager.instanz.removeListener(_holen);
    for (final k in _da.values) {
      k.dispose();
    }
    super.dispose();
  }
}

enum Akt { vor, sendung, frage, schluss, nach, fertig }

/// Wie ein Einsatz gelungen ist: 2 auf den Punkt, 1 knapp, 0 gar nicht.
class Wertung {
  Wertung(this.zeile);
  final Einsatzzeile zeile;
  int guete = 0, zahl = 0;
  bool daneben = false, fehlt = false, zuviel = false, abgebrochen = false;

  /// Der Takt war ein anderer.
  bool verschlagen = false;

  /// Was stattdessen zu hören war.
  String? statt;
}

/// Eine Stelle im Mitschnitt.
typedef Tonstelle = ({int ms, Rede? rede, Ton? klang});

enum _Aus { gut, falsch, fehlt, zuviel, takt }

/// Der offene Einsatz.
class _Fenster {
  _Fenster(this.zeile, this.wertung, this.ab);
  final Einsatzzeile zeile;
  final Wertung wertung;
  int ab;
  int? erster, letzter, seit;

  /// Wann geschlagen wurde, wenn es auf den Takt ankommt.
  final List<int> schlaege = [];
  final Completer<(_Aus, String?)> aus = Completer();
}

/// Eine Sendung, so wie die Seite sie zeigt: hier geführt ([Regie]) oder auf dem Gerät, an dem jemand
/// anderer Regie führt, gespiegelt (`runde.dart`).
abstract class Vorgang extends ChangeNotifier {
  Vorgang(this.folge, this.ensemble, this.sprecher);
  final Folge folge;
  final Ensemble ensemble;
  final Sprecher sprecher;
  Tisch get tisch;

  Akt akt = Akt.vor;
  List<Zeile> zeilen = const [];
  int stelle = -1;

  /// Was gerade jemand aus dem Stegreif sagt.
  Rede? stegreif;

  /// Wer gerade spricht.
  Rede? spricht;

  bool rot = false, haelt = false, bereit = false;
  String? gewaehlt;
  final List<Wertung> wertungen = [];
  int lacher = 0;
  final List<Tonstelle> mitschnitt = [];

  /// Führt dieses Gerät Regie?
  bool get leitet;

  /// Nimmt der Tisch Hände an? Beim Abspielen eines Bandes nicht.
  bool get spielbar => true;

  /// Das Stück wartet auf jeden Einsatz, so lange es sein muss.
  bool get geduld;

  /// Der rote Einsatz, der gerade offen ist, wie oft er schon klang und wie viel Zeit noch ist.
  Einsatzzeile? get einsatz;
  int get zahl;
  double get frist;

  /// Der Takt, um den es geht, wird gerade vorgemacht: so viele Schläge waren schon zu hören. Sonst `null`.
  int? get vorgemacht;

  int _geduldMs(Einsatzzeile z) => switch (z.art) {
        Einsatzart.aus || Einsatzart.frei => 6500,
        _ => folge.zweite ? 7000 : (folge.nr == 1 ? 6000 : 4000),
      };

  /// So schnell muss man sein, damit es auf den Punkt ist. Wo alles anders klingt, darf man fertig lesen.
  int get _puenktlichMs => folge.zweite ? 2200 : 1300;

  /// Wie viel Geduld die Schauspieler noch haben (1 voll, 0 leer), wenn [z] seit [um] Millisekunden offen ist;
  /// bei Stille und beim Drücken, wie viel geschafft ist.
  double fristVon(Einsatzzeile z, int um, {int? seit, bool erster = false}) => switch (z.art) {
        Einsatzart.still => (um / z.dauer.inMilliseconds).clamp(0.0, 1.0),
        Einsatzart.halten when seit != null => (seit / z.dauer.inMilliseconds).clamp(0.0, 1.0),
        _ => geduld || erster ? 1 : (1 - um / _geduldMs(z)).clamp(0.0, 1.0),
      };

  bool get richtig => gewaehlt == folge.richtig;

  /// Anteil der gelungenen Einsätze.
  double get gelungen => wertungen.isEmpty ? 0 : wertungen.fold(0, (s, w) => s + w.guete) / (2 * wertungen.length);

  int get sterne {
    final g = gelungen;
    if (richtig && g >= 0.85) return 3;
    return (richtig && g >= 0.55) || g >= 0.85 ? 2 : 1;
  }

  /// Alles auf den Punkt, live, und der Täter dazu.
  bool get gold => !geduld && richtig && wertungen.every((w) => w.guete == 2 && !w.daneben);

  /// Musik und Handtasche; gelacht wird in [Regie._lache].
  void einspiel(Einspiel e) => e.musik || e.name == 'handtasche' ? Einspielton(e.name).spiel(tisch) : null;

  void aufSendung();
  void waehle(String id);
  void ueberspringe();
  void halte(bool ja);
}

/// Führt durch eine Sendung: Die Schauspieler sprechen, die roten Stellen warten auf den Tisch,
/// und was von dort kommt, nehmen sie, wie es kommt.
class Regie extends Vorgang {
  /// [dinge] legt dieselben Sachen in anderer Reihenfolge auf den Tisch.
  Regie(super.folge, super.ensemble, super.sprecher, {this.geduld = false, List<String>? dinge, int Function()? uhr, math.Random? zufall}) : _zufall = zufall ?? math.Random() {
    final s = Stopwatch()..start();
    _jetzt = uhr ?? () => s.elapsedMilliseconds;
    tisch = Tisch(dinge ?? folge.tisch, jetzt: () => _jetzt())..melde = _griff..schreibe = (ton) => _schreib(klang: ton);
  }

  @override
  final bool geduld;
  final math.Random _zufall;
  late final int Function() _jetzt;
  @override
  late final Tisch tisch;

  @override
  bool get leitet => true;

  _Fenster? _offen;
  Timer? _takt;
  bool _weg = false;
  int _lauf = 0;
  Completer<void>? _weiter;
  Completer<String>? _antwort;
  final Set<Rede> _gesagt = {};
  final Map<String, Wertung> _laufend = {};
  String? _ausrutscher, _abbruch;
  int _seitStegreif = 9, _redeEnde = 0, _bandAb = 0, _gelacht = -9999, _haeltAb = 0;
  List<Griff> _vorab = const [];

  @override
  Einsatzzeile? get einsatz => _offen?.zeile;

  /// Wie oft schon, bei Einsätzen mit einer Zahl.
  @override
  int get zahl => _offen?.wertung.zahl ?? 0;

  @override
  int? vorgemacht;

  @override
  double get frist {
    final o = _offen;
    if (o == null) return 0;
    return fristVon(o.zeile, _jetzt() - o.ab, seit: o.seit == null ? null : _jetzt() - o.seit!, erster: o.erster != null);
  }

  /// Wie lange der offene Einsatz schon wartet, und wie lange schon gedrückt wird. Für die Geräte der anderen.
  ({int um, int? seit, bool erster})? get offenSeit => switch (_offen) { null => null, final o => (um: _jetzt() - o.ab, seit: o.seit == null ? null : _jetzt() - o.seit!, erster: o.erster != null) };

  // --- Ablauf ---------------------------------------------------------------------------------

  /// Vor der Sendung: Alle reden durcheinander, und man probiert die Dinge aus.
  Future<void> beginne() async {
    final l = ++_lauf;
    _uhrwerk();
    await _pause(700, l);
    if (await _spiele(folge.teil('vor'), l)) {
      bereit = true;
      _neu();
    }
  }

  void _uhrwerk() => _takt ??= Timer.periodic(const Duration(milliseconds: 60), (_) => _tick());

  /// Das rote Licht geht an.
  @override
  void aufSendung() => unawaited(_senden());

  Future<void> _senden() async {
    if (akt != Akt.vor) return;
    _uhrwerk();
    final l = ++_lauf;
    sprecher.stopp();
    tisch.allesStill();
    spricht = null;
    akt = Akt.sendung;
    zeilen = folge.teil('sendung');
    stelle = -1;
    rot = true;
    _bandAb = _jetzt();
    mitschnitt.clear();
    _lampe();
    _neu();
    await _pause(1500, l);
    if (!await _spiele(folge.teil('sendung'), l)) return;
    tisch.allesStill();
    _laufend.clear();
    akt = Akt.frage;
    _neu();
    final wahl = _antwort = Completer<String>();
    unawaited(_spiele(folge.teil('frage'), l));
    gewaehlt = await wahl.future;
    if (l != _lauf || _weg) return;
    sprecher.stopp();
    final m = ++_lauf;
    akt = Akt.schluss;
    await _pause(500, m);
    if (!await _spiele(folge.schluesse[gewaehlt]!, m)) return;
    if (!richtig && !await _spiele(folge.teil('falsch'), m)) return;
    // Wind und Züge dürfen unter dem Abspann ausklingen.
    _laufend.clear();
    if (!await _spiele(folge.teil('abspann'), m)) return;
    await _pause(folge.nr == 10 ? 9000 : 6500, m);
    if (m != _lauf || _weg) return;
    rot = false;
    tisch.allesStill();
    _lampe();
    akt = Akt.nach;
    _neu();
    await _pause(1200, m);
    if (!await _spiele(folge.teil('nach'), m)) return;
    _fertig();
  }

  @override
  void waehle(String id) {
    if (akt == Akt.frage && _antwort != null && !_antwort!.isCompleted) _antwort!.complete(id);
  }

  /// Überspringt, was vor und nach der Sendung geredet wird.
  @override
  void ueberspringe() {
    if (akt == Akt.vor) {
      _lauf++;
      sprecher.stopp();
      spricht = null;
      bereit = true;
      _neu();
    } else if (akt == Akt.nach) {
      _lauf++;
      sprecher.stopp();
      _fertig();
    }
  }

  void _fertig() {
    spricht = null;
    akt = Akt.fertig;
    _takt?.cancel();
    _takt = null;
    _neu();
  }

  @override
  void halte(bool ja) {
    if (haelt == ja || akt == Akt.fertig) return;
    haelt = ja;
    if (ja) {
      _haeltAb = _jetzt();
      sprecher.stopp();
      tisch.allesStill();
      _weiter = Completer<void>();
    } else {
      _offen?.ab += _jetzt() - _haeltAb;
      _weiter?.complete();
      _weiter = null;
    }
    _neu();
  }

  Future<void> _pause(int ms, int l) async {
    for (var um = 0; um < ms && l == _lauf && !_weg; um += 100) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      while (haelt && !_weg) {
        await _weiter!.future;
      }
    }
  }

  /// Spielt die Zeilen; `false`, wenn inzwischen etwas anderes läuft.
  Future<bool> _spiele(List<Zeile> was, int l) async {
    zeilen = was;
    stelle = -1;
    for (final (i, z) in was.indexed) {
      if (l != _lauf || _weg) return false;
      stelle = i;
      _neu();
      switch (z) {
        case Rede():
          await _rede(z, l);
          if (l == _lauf && rot) await _dazwischen(l);
        case Einspiel():
          await _einspiel(z, l);
        case Einsatzzeile():
          z.vonAlleine ? await _poldiSelbst(z, l) : await _einsatz(z, l);
      }
    }
    return l == _lauf && !_weg;
  }

  Future<void> _rede(Rede r, int l) async {
    while (l == _lauf && !_weg) {
      spricht = r;
      _vorab = const [];
      _redeEnde = _jetzt() + sprecher.dauer(r.rolle, r.text.text).inMilliseconds;
      _schreib(rede: r);
      _neu();
      final fertig = await sprecher.sag(r.rolle, r.text.text);
      if (l != _lauf || _weg) return;
      if (haelt) {
        await _weiter!.future;
        continue; // Nach der Pause beginnt die Zeile von vorn.
      }
      if (!fertig) return;
      break;
    }
    spricht = null;
    _seitStegreif++;
    _neu();
    await _pause(rot ? 200 : 300, l);
  }

  Future<void> _einspiel(Einspiel e, int l) async {
    if (e.musik) {
      einspiel(e);
      _schreib(klang: Einspielton(e.name));
      return _pause(switch (e.name) { 'nebelauf' || 'fipsauf' => 10400, 'nebelbruecke' => 3600, _ => 2500 }, l);
    }
    switch (e.name) {
      case 'handtasche':
        einspiel(e);
        _schreib(klang: Einspielton(e.name));
        return _pause(1700, l);
      case 'lachen':
        _lache(immer: true);
        return _pause(700, l);
    }
  }

  /// Hört jedes Lachen mit, für die Geräte der anderen.
  void Function(int n, bool laut)? beiLachen;

  void _lampe() => Klang.instanz.bandKlang('tisch_licht', lage: 0.5);

  /// Leni lacht, solange sie neben der Tür sitzt.
  void _lache({bool immer = false}) {
    if (!folge.mitLeni || !immer && _jetzt() - _gelacht < 5000) return;
    _gelacht = _jetzt();
    if (!immer) lacher++;
    final n = 1 + _zufall.nextInt(2);
    final ton = Lachton(n, laut: immer)..spiel(tisch);
    beiLachen?.call(n, immer);
    _schreib(klang: ton);
  }

  Future<void> _poldiSelbst(Einsatzzeile z, int l) async {
    for (var i = 0; i < z.mal && l == _lauf; i++) {
      tisch.klopf(z.ding);
      await _pause(z.mal > 1 ? 800 : 1500, l);
    }
  }

  // --- Einsätze --------------------------------------------------------------------------------

  Future<void> _einsatz(Einsatzzeile z, int l) async {
    final w = Wertung(z);
    wertungen.add(w);
    // Was schon klang, bevor die Zeile zu Ende war, gilt.
    var schon = _vorab;
    _vorab = const [];
    if (z.art == Einsatzart.still) {
      for (final d in folge.tisch) {
        if (!_laufend.containsKey(d)) tisch.still(d);
      }
    }
    for (var versuch = 0; versuch < 3; versuch++) {
      w.zahl = 0;
      if (z.takt.isNotEmpty) {
        await _vormachen(z, l);
        if (l != _lauf || _weg) return;
      }
      final o = _offen = _Fenster(z, w, _jetzt());
      for (final g in schon) {
        if (!o.aus.isCompleted) _griff(g);
      }
      schon = const [];
      _neu();
      final (aus, ding) = await o.aus.future;
      _offen = null;
      if (l != _lauf || _weg) return;
      _neu();
      switch (aus) {
        case _Aus.gut:
          if (w.daneben || w.verschlagen) w.guete = math.min(1, w.guete);
          if (z.art == Einsatzart.frei && ding != null) {
            await _pause(Dinge.nachMs(ding), l);
            if (z.antworten[ding] case final r?) {
              await _stegreif(r, l);
            } else {
              await _ausDemBecken(ensemble.falsch, ding, l);
            }
            return;
          }
          return _pause(z.art == Einsatzart.mal ? math.max(0, Dinge.nachMs(z.ding) - 400) : 250, l);
        case _Aus.falsch:
          w
            ..daneben = true
            ..statt ??= ding;
          _lache();
          await _pause(Dinge.nachMs(ding!), l);
          await _ausDemBecken(ensemble.falsch, ding, l);
          if (z.art == Einsatzart.still) return;
        case _Aus.fehlt:
          w.fehlt = true;
          if (z.art == Einsatzart.aus) {
            tisch.still(z.ding);
            _laufend.remove(z.ding);
            return;
          }
          return _ausDemBecken(ensemble.fehlt, z.ding, l);
        case _Aus.zuviel:
          w
            ..zuviel = true
            ..guete = 1;
          _lache();
          await _pause(400, l);
          return _ausDemBecken(ensemble.zuviel, z.ding, l);
        case _Aus.takt:
          w
            ..verschlagen = true
            ..guete = 0;
          await _pause(300, l);
          // Sie bitten darum, und dann hört man ihn noch einmal. Beim dritten Mal lassen sie es gelten.
          if (versuch < 2) await _ausDemBecken(ensemble.takt, z.ding, l);
      }
    }
  }

  /// Ferdl spielt den Takt im Kopfhörer vor; auf dem Band ist davon nichts. Wer schon mitklopft, stört niemanden.
  Future<void> _vormachen(Einsatzzeile z, int l) async {
    vorgemacht = 0;
    _neu();
    await _pause(600, l);
    for (var i = 0; i < z.mal && l == _lauf && !_weg; i++) {
      tisch.klopf(z.ding, vor: true);
      vorgemacht = i + 1;
      _neu();
      await Future<void>.delayed(Duration(milliseconds: i < z.takt.length ? z.takt[i] * 100 : 700));
      if (haelt && !_weg) {
        await _weiter!.future;
        i = -1; // Nach der Pause von vorn.
      }
    }
    vorgemacht = null;
  }

  /// Wie weit die Schläge vom Takt weg sind, unabhängig davon, wie schnell jemand klopft: 0 genau, ab 0,2 ein anderer.
  static double abweichung(List<int> schlaege, List<int> takt) {
    if (schlaege.length != takt.length + 1) return 1;
    final von = schlaege.last - schlaege.first, soll = takt.fold(0, (s, x) => s + x);
    if (von <= 0) return 1;
    return [for (final (i, t) in takt.indexed) ((schlaege[i + 1] - schlaege[i]) / von - t / soll).abs()].reduce(math.max);
  }

  void _griff(Griff g) {
    if (!rot || haelt) return;
    final o = _offen;
    if (o == null) return _dazwischengefunkt(g);
    final z = o.zeile, w = o.wertung, meins = g.ding == z.ding, ab = g.art == Griffart.griff || g.art == Griffart.an;
    void gut(int ms) {
      w.guete = geduld || ms - o.ab <= _puenktlichMs ? 2 : 1;
      o.aus.complete((_Aus.gut, g.ding));
    }

    if (o.aus.isCompleted) return;
    // Was gerade laufen soll, darf man in Gang halten.
    if (!meins && _laufend.containsKey(g.ding)) return;
    if (!meins && !ab) return;
    switch (z.art) {
      case Einsatzart.frei:
        if (ab) gut(o.ab);
      case Einsatzart.still:
        if (ab) o.aus.complete((_Aus.falsch, g.ding));
      case _ when !meins:
        o.aus.complete((_Aus.falsch, g.ding));
      case Einsatzart.mal:
        if (!ab) return;
        w.zahl++;
        o
          ..erster ??= g.ms
          ..letzter = g.ms
          ..schlaege.add(g.ms);
        _neu();
      case Einsatzart.an:
        if (!ab) return;
        _laufend[z.ding] = w;
        gut(g.ms);
      case Einsatzart.aus:
        if (g.art == Griffart.still) {
          _laufend.remove(z.ding);
          gut(math.max(o.ab, g.ms - 700));
        }
      case Einsatzart.halten:
        if (ab) {
          o
            ..erster ??= g.ms
            ..seit = g.ms;
          _neu();
        } else if (o.seit case final seit?) {
          final anteil = (g.ms - seit) / z.dauer.inMilliseconds;
          w.guete = anteil < 0.55 ? 1 : (geduld || o.erster! - o.ab <= _puenktlichMs ? 2 : 1);
          o.aus.complete((_Aus.gut, null));
        }
    }
  }

  /// Etwas klingt, während jemand spricht.
  void _dazwischengefunkt(Griff g) {
    if (vorgemacht != null) return;
    if (g.art == Griffart.los || g.art == Griffart.still) {
      if (_vorab.isNotEmpty) _vorab = [..._vorab, g];
      return;
    }
    if (_laufend.containsKey(g.ding)) return;
    final naechste = stelle + 1 < zeilen.length ? zeilen[stelle + 1] : null;
    if (spricht != null && _redeEnde - _jetzt() < 1100 && naechste is Einsatzzeile && naechste.ding == g.ding) {
      _vorab = [..._vorab, g];
      return;
    }
    if (akt != Akt.sendung && akt != Akt.schluss) return;
    _ausrutscher ??= g.ding;
    _lache();
  }

  void _tick() {
    if (haelt || _weg) return;
    for (final MapEntry(key: d, value: w) in _laufend.entries) {
      if (!tisch.laeuft(d) && !w.abgebrochen && _abbruch == null) {
        _abbruch = d;
        w
          ..abgebrochen = true
          ..guete = math.min(1, w.guete);
      }
    }
    final o = _offen;
    if (o == null || o.aus.isCompleted) return;
    final z = o.zeile, w = o.wertung, um = _jetzt() - o.ab;
    void aus(_Aus a) => o.aus.complete((a, z.ding.isEmpty ? null : z.ding));
    switch (z.art) {
      case Einsatzart.mal when w.zahl > 0:
        final still = _jetzt() - o.letzter!;
        if (still < (w.zahl < z.mal ? 1500 : 480)) return;
        final puenktlich = geduld || o.erster! - o.ab <= _puenktlichMs;
        if (z.takt.isNotEmpty) {
          final weit = abweichung(o.schlaege, z.takt);
          w.guete = weit <= 0.12 && puenktlich ? 2 : 1;
          return aus(weit < 0.2 ? _Aus.gut : _Aus.takt);
        }
        w.guete = w.zahl == z.mal ? (puenktlich ? 2 : 1) : (w.zahl * 2 >= z.mal ? 1 : 0);
        aus(w.zahl > z.mal + (z.mal > 3 ? 1 : 0) ? _Aus.zuviel : _Aus.gut);
      case Einsatzart.still:
        if (um < z.dauer.inMilliseconds) return;
        w.guete = 2;
        aus(_Aus.gut);
      case Einsatzart.aus:
        if (tisch.laeuft(z.ding)) {
          if (um >= _geduldMs(z)) aus(_Aus.fehlt);
          return;
        }
        // Ausgelaufen oder rechtzeitig festgehalten.
        _laufend.remove(z.ding);
        w.guete = 2;
        aus(_Aus.gut);
      case Einsatzart.halten when o.seit != null && tisch.laeuft(z.ding):
        if (_jetzt() - o.seit! > 2.4 * z.dauer.inMilliseconds + 800) aus(_Aus.zuviel);
      case _:
        if (!geduld && um >= _geduldMs(z)) aus(_Aus.fehlt);
    }
  }

  // --- Stegreif ----------------------------------------------------------------------------------

  Future<void> _dazwischen(int l) async {
    if (_seitStegreif < 2) return;
    final d = _ausrutscher, a = _abbruch;
    _ausrutscher = _abbruch = null;
    if (d != null) {
      await _ausDemBecken(ensemble.falsch, d, l);
    } else if (a != null) {
      await _ausDemBecken(ensemble.abbruch, a, l);
    }
  }

  /// Sucht einen Satz, der noch nicht gefallen ist; erst zum Ding, dann einen für alles.
  Future<void> _ausDemBecken(List<Stegreif> becken, String ding, int l) async {
    for (final passt in [ding, '*']) {
      final frei = [for (final s in becken) if (s.ding == passt && !_gesagt.contains(s.rede)) s.rede];
      if (frei.isNotEmpty) return _stegreif(frei[_zufall.nextInt(frei.length)], l);
    }
  }

  Future<void> _stegreif(Rede r, int l) async {
    _gesagt.add(r);
    stegreif = r;
    await _rede(r, l);
    stegreif = null;
    _seitStegreif = 0;
    _ausrutscher = null;
    if (!_weg) _neu();
  }

  void _schreib({Rede? rede, Ton? klang}) {
    if (rot && !haelt) mitschnitt.add((ms: _jetzt() - _bandAb, rede: rede, klang: klang));
  }

  /// Etwas neben dem Ablauf hat sich geändert, etwa eine Stimme zur Täterfrage.
  void melde() => _neu();

  void _neu() {
    if (!_weg) notifyListeners();
  }

  @override
  void dispose() {
    _weg = true;
    _lauf++;
    _takt?.cancel();
    _weiter?.complete();
    if (_antwort case final a? when !a.isCompleted) a.complete('');
    if (_offen case final o? when !o.aus.isCompleted) o.aus.complete((_Aus.gut, null));
    sprecher.stopp();
    tisch.dispose();
    super.dispose();
  }
}

/// Spielt den Mitschnitt ab. Wo zu lange nichts war, schneidet Ferdl.
class Wiedergabe extends ChangeNotifier {
  Wiedergabe(this.stellen, this.sprecher, this.tisch, {this.zeigt = false});
  final List<Tonstelle> stellen;
  final Sprecher sprecher;
  final Tisch tisch;

  /// Rührt sich auch der Tisch?
  final bool zeigt;
  Timer? _naechste;
  int stelle = -1;
  bool _weg = false, haelt = false;

  bool get laeuft => stelle >= 0;
  Rede? rede;

  /// Hört mit, was als Nächstes kommt; am Ende `null`.
  ValueChanged<Tonstelle?>? beiTon;

  static const laengstePause = 1600;

  /// So lange nach [s] kommt die nächste Stelle, wenn es in der Sendung [warte] Millisekunden waren.
  static int pause(Tonstelle s, int warte, Sprecher sprecher) {
    final ende = s.rede == null ? 0 : sprecher.dauer(s.rede!.rolle, s.rede!.text.text).inMilliseconds;
    return warte.clamp(0, math.max(laengstePause, ende + 700));
  }

  void los() {
    halt();
    stelle = 0;
    notifyListeners();
    _dran();
  }

  void _dran() {
    if (_weg || !laeuft || haelt) return;
    if (stelle >= stellen.length) return halt();
    final s = stellen[stelle];
    if (s.rede case final r?) {
      rede = r;
      unawaited(sprecher.sag(r.rolle, r.text.text));
    }
    if (s.klang case final t?) {
      t.spiel(tisch);
      if (zeigt) tisch.zeige(t);
    }
    beiTon?.call(s);
    if (s.rede != null) notifyListeners();
    stelle++;
    _naechste = Timer(Duration(milliseconds: pause(s, stelle < stellen.length ? stellen[stelle].ms - s.ms : 1500, sprecher)), _dran);
  }

  /// Hält das Band an oder lässt es weiterlaufen; der letzte Satz kommt dann noch einmal.
  void halte(bool ja) {
    if (!laeuft || ja == haelt) return;
    haelt = ja;
    if (ja) {
      _naechste?.cancel();
      _still();
    } else {
      final ab = stellen.take(stelle).toList().lastIndexWhere((s) => s.rede != null);
      if (ab >= 0) stelle = ab;
      _dran();
    }
    notifyListeners();
  }

  void _still() {
    sprecher.stopp();
    Klang.instanz
      ..bandHalt()
      ..dauertoene();
    if (zeigt) tisch.zeige(const Laufton({}));
  }

  void halt() {
    _naechste?.cancel();
    if (!laeuft) return;
    stelle = -1;
    haelt = false;
    rede = null;
    _still();
    if (_weg) return;
    beiTon?.call(null);
    notifyListeners();
  }

  @override
  void dispose() {
    _weg = true;
    beiTon = null;
    halt();
    super.dispose();
  }
}
