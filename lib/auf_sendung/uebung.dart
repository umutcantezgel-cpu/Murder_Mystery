import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../klang/klang.dart';
import '../ohrenzeuge/band.dart' show Satz;
import 'regie.dart' show Sprecher;
import 'stueck.dart';
import 'tisch.dart';

/// Ein alter Zettel, den Ferdl vorliest, und was dazu klingen muss.
typedef Ruf = ({String ding, int mal, Rede rede});

/// Die Zettel und was die anderen dazu sagen, aus `content/auf_sendung/uebung.txt`.
class Zettel {
  const Zettel(this.rufe, this.lob, this.daneben, this.aus);
  final List<Ruf> rufe;
  final Map<int, Rede> lob;
  final List<Rede> daneben, aus;

  static Future<Zettel> laden([AssetBundle? bundle]) async => lies(await (bundle ?? rootBundle).loadString('content/auf_sendung/uebung.txt'));

  static Zettel lies(String text) {
    final rufe = <Ruf>[], lob = <int, Rede>{}, daneben = <Rede>[], aus = <Rede>[];
    Rede rede(String z) => Rede(z.substring(0, z.indexOf(':')).trim(), Satz.lies(z.substring(z.indexOf(':') + 1)));
    for (final z in const LineSplitter().convert(text)) {
      if (z.trim().isEmpty || z.startsWith('//')) continue;
      final w = z.split(' '), rest = z.substring(w.first.length + 1);
      switch (w.first) {
        case 'ruf':
          final i = z.indexOf(' | '), kopf = z.substring(4, i).split(' ');
          rufe.add((ding: kopf.first, mal: kopf.length > 1 ? int.parse(kopf[1]) : 1, rede: Rede('ferdl', Satz.lies(z.substring(i + 3)))));
        case 'lob':
          lob[int.parse(w[1])] = rede(rest.substring(w[1].length + 1));
        case 'daneben':
          daneben.add(rede(rest));
        case 'aus':
          aus.add(rede(rest));
        default:
          throw FormatException('Was ist das für ein Zettel?', z);
      }
    }
    return Zettel(rufe, lob, daneben, aus);
  }

  Iterable<Rede> get reden => [...rufe.map((r) => r.rede), ...lob.values, ...daneben, ...aus];
}

enum Lage { bereit, ruf, richtig, falsch, umraeumen, vorbei }

/// Die Fingerübung: Ferdl liest, am Tisch muss es sofort klingen, und es wird immer schneller. Drei Tassen Kaffee
/// stehen auf dem Mischpult; bei jedem Fehler fällt eine um.
class Uebung extends ChangeNotifier {
  Uebung(this.zettel, this.sprecher, {int Function()? uhr, math.Random? zufall}) : _zufall = zufall ?? math.Random() {
    final s = Stopwatch()..start();
    _jetzt = uhr ?? () => s.elapsedMilliseconds;
    final alle = {for (final r in zettel.rufe) r.ding}.toList()..shuffle(_zufall);
    // Womit alle anfangen: das, was man sofort erkennt.
    _stapel = [for (final d in const ['kokos', 'blech', 'knoechel', 'erbsen']) if (alle.remove(d)) d, ...alle];
    tisch = _decke([for (var i = 0; i < 4; i++) _stapel.removeAt(0)]);
  }

  final Zettel zettel;
  final Sprecher sprecher;
  final math.Random _zufall;
  late final int Function() _jetzt;
  late final List<String> _stapel;
  late Tisch tisch;

  Lage lage = Lage.bereit;
  int punkte = 0, tassen = 3, zahl = 0;
  Ruf? ruf;

  /// Was zuletzt stattdessen klang; leer, wenn gar nichts kam.
  String? statt;

  /// Was jemand dazu sagt.
  Rede? sagt;

  static const jeTisch = 5, plaetze = 9;

  int _lauf = 0, _ab = 0, _ende = 0, _letzter = 0;
  bool _weg = false;
  Completer<bool>? _griff;
  Timer? _takt;
  final List<Ruf> _gerade = [];

  Tisch _decke(List<String> dinge) => Tisch(dinge, jetzt: () => _jetzt())..melde = _gegriffen;

  /// So lange darf man nach dem letzten Wort noch zögern.
  int get geduldMs => math.max(1300, 4200 - 70 * punkte);

  /// Wie viel Zeit noch ist (1 voll, 0 vorbei).
  double get frist => lage != Lage.ruf || _ende <= _ab ? 0 : ((_ende - _jetzt()) / (_ende - _ab)).clamp(0.0, 1.0);

  Future<void> laden() async {
    await tisch.laden();
    if (_weg) return;
    // Was später auf den Tisch kommt, liegt schon bereit.
    unawaited(Klang.instanz.bandLaden([for (final d in _stapel) ...Dinge.dateien(d)]));
  }

  Future<void> los() async {
    final l = ++_lauf;
    _takt ??= Timer.periodic(const Duration(milliseconds: 60), (_) => _tick());
    while (tassen > 0 && l == _lauf && !_weg) {
      if (punkte > 0 && punkte % jeTisch == 0 && lage == Lage.richtig) {
        await _raeume(l);
        if (l != _lauf || _weg) return;
      }
      final r = ruf = _naechster();
      zahl = 0;
      statt = null;
      sagt = r.rede;
      lage = Lage.ruf;
      _ab = _jetzt();
      _ende = _ab + sprecher.dauer(r.rede.rolle, r.rede.text.text).inMilliseconds + geduldMs + 350 * (r.mal - 1);
      final griff = _griff = Completer<bool>();
      _neu();
      unawaited(sprecher.sag(r.rede.rolle, r.rede.text.text));
      final gut = await griff.future;
      _griff = null;
      if (l != _lauf || _weg) return;
      if (gut) {
        punkte++;
        lage = Lage.richtig;
        sagt = null;
        _neu();
        await _pause(Dinge.art(r.ding) == Dingart.tipp ? 420 : 900, l);
        _stille();
        if (zettel.lob[punkte] case final w?) await _sag(w, l);
      } else {
        tassen--;
        lage = Lage.falsch;
        sprecher.stopp();
        sagt = null;
        Klang.instanz.spiele('ding_tasse');
        _neu();
        await _pause(900, l);
        _stille();
        if (tassen > 0) await _sag(zettel.daneben[_zufall.nextInt(zettel.daneben.length)], l);
        await _pause(300, l);
      }
    }
    if (l != _lauf || _weg) return;
    _takt?.cancel();
    _takt = null;
    lage = Lage.vorbei;
    ruf = null;
    _neu();
    await _sag(zettel.aus[_zufall.nextInt(zettel.aus.length)], l);
  }

  void _stille() {
    for (final d in tisch.dinge) {
      if (Dinge.art(d) != Dingart.tipp && tisch.laeuft(d)) tisch.still(d);
    }
  }

  Future<void> _sag(Rede r, int l) async {
    if (l != _lauf || _weg) return;
    sagt = r;
    _neu();
    await sprecher.sag(r.rolle, r.text.text);
    if (l != _lauf || _weg) return;
    await _pause(250, l);
  }

  Future<void> _pause(int ms, int l) async {
    for (var um = 0; um < ms && l == _lauf && !_weg; um += 50) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Erst kommt etwas dazu; ist der Tisch voll, wird getauscht.
  Future<void> _raeume(int l) async {
    if (_stapel.isEmpty) return;
    lage = Lage.umraeumen;
    final dinge = [...tisch.dinge], neu = _stapel.removeAt(0);
    if (dinge.length < plaetze) {
      dinge.insert(_zufall.nextInt(dinge.length + 1), neu);
    } else {
      final i = _zufall.nextInt(dinge.length);
      _stapel.add(dinge[i]);
      dinge[i] = neu;
    }
    final alt = tisch;
    tisch = _decke(dinge);
    neues = neu;
    _neu();
    unawaited(tisch.laden());
    await _pause(1100, l);
    alt.dispose(klang: false);
  }

  /// Was gerade dazugekommen ist.
  String? neues;

  Ruf _naechster() {
    final passt = [for (final r in zettel.rufe) if (tisch.dinge.contains(r.ding) && r.ding != ruf?.ding && !_gerade.contains(r)) r];
    // Neues kommt gleich dran, damit man weiß, wie es klingt.
    final frisch = [for (final r in passt) if (r.ding == neues) r];
    neues = null;
    final wahl = frisch.isNotEmpty ? frisch : passt, r = wahl[_zufall.nextInt(wahl.length)];
    _gerade.add(r);
    if (_gerade.length > 6) _gerade.removeAt(0);
    return r;
  }

  void _gegriffen(Griff g) {
    final c = _griff, r = ruf;
    if (c == null || c.isCompleted || r == null || g.art == Griffart.los || g.art == Griffart.still) return;
    if (g.ding != r.ding) {
      statt = g.ding;
      return c.complete(false);
    }
    zahl++;
    _letzter = _jetzt();
    if (zahl >= r.mal) return c.complete(true);
    _neu();
  }

  void _tick() {
    final c = _griff;
    if (c == null || c.isCompleted) return;
    // Wer schon angefangen hat, darf zu Ende kommen, aber nicht einschlafen.
    if (_jetzt() >= _ende && (zahl == 0 || _jetzt() - _letzter > 1200)) c.complete(false);
  }

  void halt() {
    _lauf++;
    sprecher.stopp();
    tisch.allesStill();
    if (_griff case final c? when !c.isCompleted) c.complete(false);
  }

  void _neu() {
    if (!_weg) notifyListeners();
  }

  @override
  void dispose() {
    _weg = true;
    halt();
    _takt?.cancel();
    tisch.dispose();
    super.dispose();
  }
}
