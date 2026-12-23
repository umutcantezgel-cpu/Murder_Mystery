// Spielt einen Nachteinsatz ganz durch, geduckt und ohne gesehen zu werden. Er
// kennt die Runden der Wächter im Voraus und sucht einen Weg durch Raum und
// Zeit. Findet er keinen, kann ihn auch sonst niemand finden.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:mordakte/einsatz/einsatz.dart';
import 'package:mordakte/einsatz/karte.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../party_widgets/klasse_hilfe.dart';

List<String> get hausAkten => ((jsonDecode(File('content/einsaetze/index.json').readAsStringSync()) as Map)['akten'] as List).cast();

List<Einsatz> einsaetzeVon(String akte, {String sprache = 'de'}) =>
    Einsaetze.ausJson(akte, jsonDecode(File('content/einsaetze/${sprache == 'de' ? '' : '$sprache/'}$akte.json').readAsStringSync()) as Map<String, Object?>);

class Roboter {
  Roboter(this.einsatz, {this.merker = const {}, this.mitFunden = false}) {
    karte = EinsatzKarte(
      klassenDaten(einsatz.akte),
      einsatz,
      merker: merker,
      onHandgriff: ({aufgabe, schloss}) => aufgabe != null ? karte.erledige(aufgabe) : karte.schliesseAuf(schloss!),
      onEnde: (e) => ergebnis = e,
      onErwischt: (_) => protokoll.add('erwischt'),
    );
    x = karte.detektivOrt.$1;
    y = karte.detektivOrt.$2;
    karte.ducken();
  }

  final Einsatz einsatz;
  final Set<String> merker;
  final bool mitFunden;
  late final EinsatzKarte karte;
  late double x, y;
  EinsatzErgebnis? ergebnis;
  final List<String> protokoll = [];

  static const _dt = 1 / 30, _bilder = 14;

  /// Ort und Blick aller Wächter je Bild, ungestört.
  late final List<List<(double, double, double)>> _film = () {
    final n = EinsatzKarte(klassenDaten(einsatz.akte), einsatz, merker: merker);
    final aus = <List<(double, double, double)>>[];
    for (var i = 0; i < 30 * 900; i++) {
      n.wache.schritt(_dt, -50, -50);
      aus.add([for (final w in n.wache.waechter) (w.x, w.y, w.blick)]);
    }
    n.dispose();
    return aus;
  }();
  late final EinsatzKarte _probe = EinsatzKarte(klassenDaten(einsatz.akte), einsatz, merker: merker);
  int _bild = 0;
  final Map<(int, int, int), bool> _gesehen = {};

  bool _sieht(int bild, double x, double y) => _gesehen.putIfAbsent((bild, (x * 2).round(), (y * 2).round()), () {
        if (bild >= _film.length) return true;
        final n = _probe.wache;
        for (final (i, (wx, wy, b)) in _film[bild].indexed) {
          n.waechter[i]
            ..x = wx
            ..y = wy
            ..blick = b;
        }
        return n.waechter.any((w) => dist(w.x, w.y, x, y) < (w.wach ? 1.05 : 0.8) || n.siehtBei(w, x, y) > 0);
      });

  // Im Versteck: dieselbe Kachel, um ein Vielfaches von [_innen] verschoben.
  static const _innen = 1000;
  late final List<(int, int)> _verstecke = [for (final id in karte.verstecke) ?karte.kachelVon(id)];
  bool _drin(Pt p) => p.x >= _innen;

  /// Was ab [bild] in einem Takt von [p] aus geht, ungesehen: stehen bleiben,
  /// einen Schritt tun, in ein Versteck neben sich steigen oder wieder heraus.
  Iterable<Pt> _zuege(Pt p, int bild, {bool blind = false}) sync* {
    if (_drin(p)) {
      yield p;
      final q = Pt(p.x % _innen, p.y);
      if (blind || !_sieht(bild + _bilder ~/ 2, q.x + 0.5, q.y + 0.5) && !_sieht(bild + _bilder, q.x + 0.5, q.y + 0.5)) yield q;
      return;
    }
    for (final (dx, dy) in const [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final q = Pt(p.x + dx, p.y + dy);
      if (!_frei(q)) continue;
      if (!blind && (_sieht(bild + _bilder ~/ 2, p.x + 0.5 + dx / 2, p.y + 0.5 + dy / 2) || _sieht(bild + _bilder, q.x + 0.5, q.y + 0.5))) continue;
      yield q;
    }
    if (blind) return;
    for (final (i, v) in _verstecke.indexed) {
      if ((v.$1 - p.x).abs() + (v.$2 - p.y).abs() == 1) yield Pt(p.x + (i + 1) * _innen, p.y);
    }
  }

  bool _frei(Pt p) => karte.raster.canStand(p.x + 0.5, p.y + 0.5, 0.28) && !karte.wache.abgeschlossen.contains(p);

  /// Geht dorthin, wo man [ziel] erreicht. Falsch, wenn es nicht geht.
  bool geheZu((double, double) ziel, {double nah = Tuning.interactRange * 0.85, bool nurWeg = false}) {
    final start = Pt(x.floor(), y.floor());
    bool da(Pt p) => dist(p.x + 0.5, p.y + 0.5, ziel.$1, ziel.$2) <= nah;
    var front = {start};
    final von = <(Pt, int), Pt>{};
    const hoechstens = 380;
    for (var s = 0; s < hoechstens; s++) {
      for (final p in front) {
        if (_drin(p) || !da(p) || !nurWeg && !_entkommt(p, _bild + s * _bilder)) continue;
        final weg = <Pt>[p];
        for (var k = s; k > 0; k--) {
          weg.add(von[(weg.last, k)]!);
        }
        if (nurWeg) return true;
        for (final q in weg.reversed.skip(1)) {
          _schritt(q);
        }
        return true;
      }
      final neu = <Pt>{};
      for (final p in front) {
        for (final q in _zuege(p, _bild + s * _bilder, blind: nurWeg)) {
          if (neu.add(q)) von[(q, s + 1)] = p;
        }
      }
      if (neu.isEmpty) return false;
      front = neu;
    }
    return false;
  }

  /// Kommt man von hier auch wieder weg? Sonst säße man in der Falle.
  bool _entkommt(Pt p, int bild) {
    var front = {p};
    for (var s = 0; s < 60 && front.isNotEmpty; s++) {
      front = {for (final q in front) ..._zuege(q, bild + s * _bilder)};
      if (front.length > 60) return true;
    }
    return front.isNotEmpty;
  }

  void _schritt(Pt q) {
    if (_drin(q) != karte.versteckt) {
      if (_drin(q)) {
        final (vx, vy) = _verstecke[q.x ~/ _innen - 1];
        karte.benutzeDing(vx, vy);
      } else {
        karte.verlasseVersteck();
        if (!karte.geduckt) karte.ducken();
      }
    }
    final (vx, vy) = (x, y);
    final zx = q.x % _innen + 0.5, zy = q.y + 0.5;
    for (var i = 1; i <= _bilder; i++) {
      x = vx + (zx - vx) * i / _bilder;
      y = vy + (zy - vy) * i / _bilder;
      if (zx != vx || zy != vy) karte.move(x, y, math.atan2(zy - vy, zx - vx));
      karte.szenenSchritt(_dt);
      karte.wache.schritt(_dt, x, y);
      _bild++;
    }
  }

  (double, double) _ortVon(String id) {
    final h = karte.scenario!.hotspotById[id]!;
    return (h.x + 0.5, h.y + 0.5);
  }

  /// Öffnet Schlösser, die sich öffnen lassen, bis man [ziel] erreicht.
  bool _hin((double, double) ziel, String was) {
    for (var i = 0; i < 6; i++) {
      if (geheZu(ziel, nurWeg: true)) {
        if (geheZu(ziel)) return true;
        protokoll.add('$was: kein ungesehener Weg');
        return false;
      }
      final offen = [
        for (final s in einsatz.schloesser)
          if (karte.kachelVon(s.id) case final k? when karte.dinge[k] == DingStand.verschlossen && (s.szene != null || karte.schluessel.contains(s.schluessel))) (s, (k.$1 + 0.5, k.$2 + 0.5)),
      ];
      final tuer = offen.where((s) => geheZu(s.$2, nurWeg: true)).firstOrNull;
      if (tuer == null || !geheZu(tuer.$2)) {
        protokoll.add('$was: nicht erreichbar');
        return false;
      }
      karte.benutzeDing(tuer.$2.$1.floor(), tuer.$2.$2.floor());
    }
    return false;
  }

  /// Spielt alles durch. Wahr, wenn der Einsatz gelungen ist.
  bool spiele() {
    if (mitFunden) {
      for (final f in einsatz.funde) {
        final k = karte.kachelVon(f.ort);
        if (k == null) {
          protokoll.add('${f.id}: ${f.ort} gibt es nicht');
          return false;
        }
        // Was hinter einer Tür liegt, für die der Schlüssel noch fehlt, kommt später.
        if (geheZu((k.$1 + 0.5, k.$2 + 0.5), nurWeg: true)) _hole(f, k);
      }
    }
    while (!karte.fertig) {
      final offen = karte.offeneAufgaben;
      if (offen.isEmpty) {
        protokoll.add('nichts mehr offen');
        return false;
      }
      final a = offen.first;
      if (!_hin(_ortVon(a.id), a.id)) return false;
      karte.send(Interact(a.id));
      protokoll.add('${a.id} nach ${karte.sekunden.round()} s');
      if (mitFunden) {
        for (final f in einsatz.funde) {
          final k = karte.kachelVon(f.ort)!;
          if (!karte.gefunden.contains(f.id) && geheZu((k.$1 + 0.5, k.$2 + 0.5), nurWeg: true)) _hole(f, k);
        }
      }
    }
    if (mitFunden) {
      for (final f in einsatz.funde) {
        if (!karte.gefunden.contains(f.id)) _hole(f, karte.kachelVon(f.ort)!);
      }
    }
    if (!_hin(_ortVon('ausgang'), 'ausgang')) return false;
    karte.send(const Interact('ausgang'));
    protokoll.add('hinaus nach ${karte.sekunden.round()} s, Alarme ${karte.alarme}, Funde ${karte.gefunden.length}');
    return ergebnis != null;
  }

  void _hole(EinsatzFund f, (int, int) k) {
    if (!_hin((k.$1 + 0.5, k.$2 + 0.5), f.id)) return;
    karte.benutzeDing(k.$1, k.$2);
    if (!karte.gefunden.contains(f.id)) protokoll.add('${f.id}: nichts gefunden in ${f.ort}');
  }

  void dispose() {
    karte.dispose();
    _probe.dispose();
  }
}
