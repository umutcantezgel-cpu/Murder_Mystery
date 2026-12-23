import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:mordakte/beschattung/auftrag.dart';
import 'package:mordakte/beschattung/karte.dart';
import 'package:mordakte/game/schleichen.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte_core/mordakte_core.dart' hide Abschnitt;

Felder _json(String pfad) => jsonDecode(File(pfad).readAsStringSync()) as Felder;

List<Beschattungsauftrag> auftraege([String sprache = 'de']) => Beschattungen.ausJson(_json('content/beschattung/${sprache == 'de' ? '' : '$sprache/'}auftraege.json'));

/// Der erste Auftrag bei anderem Wetter und zu anderer Zeit (Bildwerkstatt).
Beschattungsauftrag auftragBei({required String wetter, required String zeit}) {
  final j = _json('content/beschattung/auftraege.json'), a = ((j['auftraege'] as List).first as Map).cast<String, Object?>();
  return Beschattungen.ausJson({...j, 'auftraege': [{...a, 'wetter': wetter, 'zeit': zeit}]}).first;
}

final _stadt = <String, PartyDaten>{};
PartyDaten stadtDaten({String wetter = 'clear', String zeit = 'tag'}) => _stadt['$wetter $zeit'] ??= () {
  const b = 'content/beschattung/altstadt';
  final setting = _json('$b/setting.json');
  return Beschattungen.ausDateien(
    raeume: _json('$b/raeume.json'),
    figuren: _json('$b/figuren.json'),
    setting: setting,
    welt: _json('$b/welt.json'),
    wahrnehmung: _json('content/party/ravensmoor/wahrnehmung.json'),
    vorlage: _json((setting['darstellung'] as Map)['vorlage'] as String),
    wetter: wetter,
    zeit: zeit,
  );
}();

/// Spielt einen Abschnitt wie jemand mit Geduld: Er geht der Person mit Abstand
/// nach und drückt im richtigen Augenblick ab.
class Probespieler {
  Probespieler(Beschattungsauftrag a, {int abschnitt = 0, this.abstand = 7.4, this.fotografiert = true}) {
    final s = a.abschnitte[abschnitt];
    karte = StrassenKarte(stadtDaten(wetter: s.wetter ?? a.wetter, zeit: s.zeit ?? a.zeit), a, abschnittNr: abschnitt, onEnde: (_) {});
    final start = karte.platz(s.start)!;
    x = start.$1;
    y = start.$2;
  }

  /// Übernimmt eine laufende Karte dort, wo sie gerade steht.
  Probespieler.auf(this.karte, {this.abstand = 6.4, this.fotografiert = false}) {
    final start = karte.platz(karte.abschnitt.start)!;
    x = start.$1;
    y = start.$2;
  }

  late final StrassenKarte karte;
  final double abstand;
  final bool fotografiert;
  double blick = 0.8;
  late double x, y;

  /// Beste Güte je Augenblick.
  final Map<String, int> bilder = {};
  final List<String> protokoll = [];
  List<(double, double)> _weg = const [];
  double _neu = 0;

  Beschattung get gang => karte.gang;

  SchleichEnde? spiele({double hoechstens = 900, void Function(double t)? jeden, bool Function()? halt}) {
    const dt = 1 / 20;
    var ort = '';
    for (var t = 0.0; t < hoechstens && gang.ende == null; t += dt) {
      _schritt(dt);
      final stutzer = karte.stutzer;
      gang.schritt(dt, x, y);
      if (karte.stutzer > stutzer) protokoll.add('${t.toStringAsFixed(1)} stutzt bei ${gang.ziel.x.toStringAsFixed(1)},${gang.ziel.y.toStringAsFixed(1)}, ich ${x.toStringAsFixed(1)},${y.toStringAsFixed(1)}');
      final hier = karte.gegend((gang.ziel.x, gang.ziel.y));
      if (hier != ort) protokoll.add('${t.toStringAsFixed(1)} ${ort = hier}');
      if (fotografiert) {
        for (final l in gang.alle) {
          final m = l.moment;
          if (m == null) continue;
          final g = gang.guete(l, x, y);
          if (g > (bilder[m] ?? 0)) bilder[m] = g;
        }
      }
      jeden?.call(t);
      if (halt?.call() ?? false) return null;
    }
    return gang.ende;
  }

  /// Orte, die er der Reihe nach aufsucht, wenn ihm jemand folgt.
  late final List<(double, double)> _runde = [
    if (karte.abschnitt.art == AbschnittArt.fuehren) karte.platz(karte.abschnitt.hin)! else for (final o in const ['brunnen', 'halt', 'teich', 'kai_mitte', 'dom_oben', 'faerber_mitte']) karte.platz(o)!,
  ];
  int _stelle = 0;
  double _warten = 0;

  void _voraus(double dt) {
    final z = gang.ziel;
    gang.blickDetektiv = blick;
    if (gang.tarnung != null) {
      // Er wartet hinter der Zeitung, bis der andere nah und ohne Deckung ist.
      _warten += dt;
      if (z.folgt && gang.guete(z, x, y) >= 2 && _warten > 1.5) {
        belegt.add(karte.gegend((x, y)));
        if (belegt.length >= StrassenKarte.belegeNoetig) gang.rufe(karte.abschnitt.ziel.folgtBis!);
        _warten = 99;
      }
      if (_warten > 14) {
        gang.tarnung = null;
        _stelle++;
      }
      return;
    }
    final (hx, hy) = _runde[_stelle % _runde.length];
    if (dist(x, y, hx, hy) < 0.4) {
      if (karte.abschnitt.art == AbschnittArt.fuehren) {
        if (gang.imBlick && dist(z.x, z.y, x, y) < 9) gang.rufe(karte.abschnitt.ziel.folgtBis!);
        return;
      }
      _warten = 0;
      gang.tarnung = 'zeitung';
      return;
    }
    // Nicht davonlaufen: Ist der andere weit, wartet er kurz, ohne sich umzudrehen.
    if (dist(x, y, z.x, z.y) > 7.6) return;
    _geh([for (final p in karte.raster.findPath(Pt(x.floor(), y.floor()), Pt(hx.floor(), hy.floor())) ?? const <Pt>[]) (p.x + 0.5, p.y + 0.5), (hx, hy)], 1.7 * dt);
  }

  final Set<String> belegt = {};

  void _schritt(double dt) {
    final z = gang.ziel;
    if (z.folgt) return _voraus(dt);
    if (gang.tarnung != null) gang.tarnung = null;
    if (!z.zuSehen) return;
    final d = dist(x, y, z.x, z.y);
    _neu -= dt;
    final sieht = gang.imBlick;
    if (sieht && d < abstand) {
      _weg = const [];
      // Kommt sie auf ihn zu, weicht er zurück.
      if (d < abstand - 1.6) {
        (double, double)? best;
        var gut = d;
        for (var i = 0; i < 12; i++) {
          final w = i * math.pi / 6, nx = x + math.cos(w) * 0.6, ny = y + math.sin(w) * 0.6;
          if (!karte.raster.canStand(nx, ny, Tuning.playerRadius)) continue;
          final nd = dist(nx, ny, z.x, z.y);
          if (nd > gut) {
            gut = nd;
            best = (nx, ny);
          }
        }
        if (best != null) _geh([best], 2.0 * dt);
      }
      return;
    }
    if (_neu <= 0 || _weg.isEmpty) {
      _neu = 0.5;
      _weg = [
        for (final p in karte.raster.findPath(Pt(x.floor(), y.floor()), Pt(z.x.floor(), z.y.floor())) ?? const <Pt>[]) (p.x + 0.5, p.y + 0.5),
      ];
    }
    _geh(_weg, 2.2 * dt);
  }

  void _geh(List<(double, double)> weg, double rest) {
    for (final (wx, wy) in weg) {
      final d = dist(x, y, wx, wy);
      if (d < 0.05) continue;
      final k = math.min(d, rest);
      blick = math.atan2(wy - y, wx - x);
      x += (wx - x) * k / d;
      y += (wy - y) * k / d;
      rest -= k;
      if (rest <= 0) return;
    }
  }
}
