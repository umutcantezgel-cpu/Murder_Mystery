import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wie etwas auf den Stoff gekommen ist: ein paar Mal getippt, hin und her gewischt oder fest aufgedrückt.
enum Fleckart { getropft, gerieben, gedrueckt }

/// Womit man Flecken machen kann.
class Fleckzeug {
  Fleckzeug(this.nr, Map<String, Object?> j)
    : id = j.text('id'),
      name = j.text('name'),
      bild = j.text('bild'),
      farbe = j.text('farbe', '#7A4A2A'),
      sorte = j.text('sorte', 'creme'),
      text = j.text('text');

  final int nr;

  /// [sorte]: `wachs`, `creme`, `saft` oder `klebrig`, so sieht der Fleck aus.
  final String id, name, bild, farbe, sorte, text;
}

/// Ein Fleck oder ein Teil davon: womit, wie, und wo überall. Orte von 0 bis 1 in beide Richtungen.
class Fleckteil {
  Fleckteil(this.zeug, this.art);

  final int zeug;
  final Fleckart art;

  /// Tropfen und Abdrücke sind je ein Ort, Gewischtes ist eine Linie.
  final punkte = <(Offset, double)>[];
  final striche = <List<Offset>>[];
  double weg = 0;

  /// Genug, um etwas zu sehen.
  bool get genug => switch (art) {
    Fleckart.getropft => punkte.length >= FleckenSpiel.tropfen,
    Fleckart.gerieben => weg >= FleckenSpiel.wischweg,
    Fleckart.gedrueckt => punkte.isNotEmpty,
  };

  bool wie(Fleckteil b) => zeug == b.zeug && art == b.art;
}

/// Ein Fleck, der etwas erzählen könnte: am Handschuh, am Boden, auf dem Notenblatt.
class Fleckfund {
  Fleckfund(this.nr, Map<String, Object?> j, List<Fleckzeug> zeug) : id = j.text('id'), name = j.text('name'), grund = j.text('grund', 'leinen'), text = j.text('text') {
    final w = math.Random(id.codeUnits.fold<int>(91 + nr, (a, b) => (a * 31 + b) & 0xFFFFFF));
    for (final s in j.worte('teile')) {
      final paar = s.split(':'), t = Fleckteil(zeug.indexWhere((z) => z.id == paar.first), Fleckart.values.byName(paar.last));
      final mitte = Offset(0.42 + 0.16 * w.nextDouble(), 0.42 + 0.16 * w.nextDouble());
      switch (t.art) {
        case Fleckart.getropft:
          final n = 6 + w.nextInt(3), dreh = w.nextDouble() * 6;
          for (var i = 0; i < n; i++) {
            final a = dreh + i * 2.4, r = 0.08 + 0.29 * math.sqrt(i / n);
            t.punkte.add((mitte + Offset(math.cos(a) * r * 1.1, math.sin(a) * r), 0.7 + 0.6 * w.nextDouble()));
          }
        case Fleckart.gerieben:
          // Hin und her, wie man eben reibt.
          final a = -0.5 + w.nextDouble(), q = Offset(math.cos(a), math.sin(a)), n = Offset(-q.dy, q.dx);
          t.striche.add([
            for (var i = 0; i <= 90; i++)
              mitte + q * (math.sin(i * 0.42) * (0.27 + 0.04 * math.sin(i * 0.9))) + n * ((i / 90 - 0.5) * 0.36 + 0.015 * math.sin(i * 1.7)),
          ]);
          t.weg = FleckenSpiel.wischweg * 1.6;
        case Fleckart.gedrueckt:
          t.punkte.addAll([(mitte + Offset(-0.1, -0.06 + 0.1 * w.nextDouble()), 1), (mitte + Offset(0.15, 0.08 * w.nextDouble()), 0.6)]);
      }
      teile.add(t);
    }
  }

  final int nr;
  final String id, name, text;

  /// Worauf er ist: `leinen`, `leder`, `holz`, `papier`, `wolle`, `kariert`.
  final String grund;
  final teile = <Fleckteil>[];
  bool geklaert = false;
  double seit = 0;
}

enum Fleckding {
  /// In die Hand genommen. Getropft, gewischt, gedrückt. Noch zu wenig, um etwas zu sehen.
  zeug,
  tropfen,
  wischen,
  druck,
  mehr,

  /// Verglichen: falsches Zeug, falsche Art, beides. Oder richtig, aber es fehlt noch etwas.
  stoff,
  art,
  beides,
  noch,

  /// Genau so, und zwar der letzte. Ein frisches Tuch.
  passt,
  alle,
  frisch,
  geschafft,
}

typedef Fleckmelder = void Function(Fleckding was, {Fleckfund? fund, Fleckzeug? zeug});

/// Selbst einen Fleck machen, bis er aussieht wie der gefundene. Tippen tropft, wischen reibt ein, festhalten drückt auf.
class FleckenSpiel extends ChangeNotifier {
  FleckenSpiel(this.szene) {
    for (final (i, j) in szene.liste('zeug').indexed) {
      zeug.add(Fleckzeug(i, j));
    }
    for (final (i, j) in szene.liste('flecken').indexed) {
      flecken.add(Fleckfund(i, j, zeug));
    }
  }

  /// So viele Tropfen, so ein langer Weg (in Breiten des Tuchs) und so lange Festhalten braucht es, damit man etwas erkennt.
  static const tropfen = 3, wischweg = 1.3, halten = 0.55;

  final Map<String, Object?> szene;
  final zeug = <Fleckzeug>[];
  final flecken = <Fleckfund>[];

  int an = 0;
  int? hand;

  /// Was schon auf dem eigenen Tuch ist.
  final tuch = <Fleckteil>[];

  /// Wie lange niemand mehr etwas getan hat. Wie weit die Lupe beim Vergleichen ist, sonst null.
  double ruhe = 0;
  double? lupe;
  double seitTuch = 9, seitEnde = 0;
  int irrtum = 0, tipps = 0, frische = 0;
  bool _gesagt = false, _gleich = false;
  double _warte = 0;

  Fleckfund get fund => flecken[an];
  int get geklaert => flecken.where((f) => f.geklaert).length;
  bool get geschafft => flecken.isNotEmpty && flecken.every((f) => f.geklaert);
  bool get fertig => geschafft && seitEnde > 1.5;
  bool get hilft => _plan.isNotEmpty;

  /// Darf gerade jemand etwas auf das Tuch machen?
  bool get frei => !geschafft && _warte <= 0 && _plan.isEmpty;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  // -------------------------------------------------------------------- Regal

  bool nimm(int i) {
    if (!frei || hand == i) return false;
    hand = i;
    notifyListeners();
    return true;
  }

  /// Einen anderen gefundenen Fleck ansehen.
  bool zeige(int i) {
    if (!frei || i == an) return false;
    an = i;
    if (tuch.isNotEmpty) _frisch();
    notifyListeners();
    return true;
  }

  /// Das Tuch gegen ein frisches tauschen.
  bool wechsle() {
    if (!frei || tuch.isEmpty) return false;
    _frisch();
    notifyListeners();
    return true;
  }

  void _frisch() {
    tuch.clear();
    lupe = null;
    seitTuch = 0;
    ruhe = 0;
    frische++;
    _gesagt = false;
  }

  // --------------------------------------------------------------------- Tuch

  Fleckteil _teil(Fleckart art) {
    final da = tuch.where((t) => t.zeug == hand && t.art == art).firstOrNull;
    if (da != null) return da;
    final neu = Fleckteil(hand!, art);
    tuch.add(neu);
    return neu;
  }

  void _getan() {
    ruhe = 0;
    // Wer weiterkleckert, während die Lupe fährt, ist noch nicht fertig.
    lupe = null;
    _gesagt = false;
    notifyListeners();
  }

  /// Ein Tropfen fällt.
  bool tropfe(Offset o, [double dick = 1]) {
    if (hand == null || _warte > 0 || geschafft) return false;
    _teil(Fleckart.getropft).punkte.add((o, dick));
    _getan();
    return true;
  }

  /// Aufgedrückt.
  bool druecke(Offset o) {
    if (hand == null || _warte > 0 || geschafft) return false;
    _teil(Fleckart.gedrueckt).punkte.add((o, 1));
    _getan();
    return true;
  }

  /// Gewischt von einem Ort zum nächsten, [neu] beginnt eine frische Linie.
  bool wische(Offset von, Offset nach, {bool neu = false}) {
    if (hand == null || _warte > 0 || geschafft) return false;
    final t = _teil(Fleckart.gerieben);
    if (neu || t.striche.isEmpty) t.striche.add([von]);
    t.striche.last.add(nach);
    t.weg += (nach - von).distance;
    _getan();
    return true;
  }

  /// Vergleicht das Tuch mit dem Fund.
  Fleckding _urteil() {
    final da = tuch.where((t) => t.genug).toList(), soll = fund.teile;
    final fremd = da.where((t) => !soll.any(t.wie)).toList();
    if (fremd.isEmpty) return soll.every((s) => da.any(s.wie)) ? Fleckding.passt : Fleckding.noch;
    final offen = soll.where((s) => !da.any(s.wie)).toList(), f = fremd.last;
    if (offen.any((s) => s.zeug == f.zeug)) return Fleckding.art;
    if (offen.any((s) => s.art == f.art)) return Fleckding.stoff;
    return Fleckding.beides;
  }

  // --------------------------------------------------------------------- Hilfe

  /// Was die Hilfe gerade der Reihe nach vormacht.
  final _plan = <Fleckteil>[];
  double _takt = 0;

  /// Wo die Hilfe gerade tupft, für das Bild.
  Offset? get vor => _plan.isEmpty || _spur.isEmpty ? null : _spur[math.min(_spur.length - 1, _takt.floor())];
  Fleckart? get vorArt => _plan.firstOrNull?.art;
  final _spur = <Offset>[];

  void tipp() {
    if (geschafft || _plan.isNotEmpty || lupe != null || _warte > 0) return;
    final soll = fund.teile.where((s) => !tuch.any((t) => t.genug && s.wie(t))).toList();
    if (soll.isEmpty && tuch.every((t) => fund.teile.any(t.wie))) return;
    tipps++;
    // Was nicht dazugehört, muss erst weg, auch ein halber Fleck.
    if (tuch.any((t) => !fund.teile.any(t.wie))) {
      _frisch();
      _plan.add(fund.teile.first);
    } else {
      _plan.add(soll.first);
    }
    hand = _plan.first.zeug;
    _takt = 0;
    final t = _plan.first;
    _spur
      ..clear()
      ..addAll(t.art == Fleckart.gerieben ? [for (final (i, o) in t.striche.first.indexed) if (i < 60) o] : [for (final (o, _) in t.punkte.take(tropfen + 2)) o]);
    notifyListeners();
  }

  void _hilf(double dt, Fleckmelder melde) {
    final t = _plan.first, vor = _takt.floor(), schnell = t.art == Fleckart.gerieben ? 34.0 : (t.art == Fleckart.getropft ? 4.0 : 1.4);
    _takt += dt * schnell;
    for (var i = vor; i < math.min(_spur.length, _takt.floor()); i++) {
      switch (t.art) {
        case Fleckart.getropft:
          tropfe(_spur[i], t.punkte[i].$2);
          melde(Fleckding.tropfen);
        case Fleckart.gedrueckt:
          druecke(_spur[i]);
          melde(Fleckding.druck);
        case Fleckart.gerieben:
          if (i > 0) wische(_spur[i - 1], _spur[i], neu: i == 1);
          if (i % 9 == 1) melde(Fleckding.wischen);
      }
    }
    if (_takt >= _spur.length) {
      _plan.clear();
      ruhe = 0.5;
    }
  }

  // ----------------------------------------------------------------------- Uhr

  /// [haelt]: Gerade ist noch ein Finger auf dem Tuch.
  void schritt(double dt, Fleckmelder melde, {bool haelt = false}) {
    seitTuch += dt;
    for (final f in flecken) {
      if (f.geklaert) f.seit += dt;
    }
    if (geschafft) {
      final vor = seitEnde;
      seitEnde += dt;
      if (vor <= 1.5 && seitEnde > 1.5) melde(Fleckding.geschafft);
      notifyListeners();
      return;
    }
    if (_warte > 0) {
      _warte -= dt;
      if (_warte <= 0) {
        if (_gleich) {
          // Weiter zum nächsten, der noch offen ist.
          an = [for (var i = 1; i <= flecken.length; i++) (an + i) % flecken.length].firstWhere((i) => !flecken[i].geklaert);
        }
        _gleich = false;
        _frisch();
        melde(Fleckding.frisch);
      }
      notifyListeners();
      return;
    }
    if (_plan.isNotEmpty) {
      _hilf(dt, melde);
      notifyListeners();
      return;
    }
    if (lupe case final l?) {
      lupe = l + dt / 1.1;
      if (lupe! >= 1) {
        lupe = null;
        final u = _urteil();
        switch (u) {
          case Fleckding.passt:
            fund.geklaert = true;
            melde(geschafft ? Fleckding.alle : Fleckding.passt, fund: fund);
            if (!geschafft) {
              _gleich = true;
              _warte = 1.7;
            }
          case Fleckding.noch:
            _gesagt = true;
            melde(u);
          default:
            irrtum++;
            _warte = 1.3;
            melde(u, zeug: hand == null ? null : zeug[hand!]);
        }
      }
      notifyListeners();
      return;
    }
    if (!haelt && tuch.isNotEmpty) {
      final vor = ruhe;
      ruhe += dt;
      if (!_gesagt && ruhe > 0.75 && tuch.every((t) => t.genug)) {
        lupe = 0;
        _gesagt = true;
      } else if (vor <= 2.4 && ruhe > 2.4 && !tuch.every((t) => t.genug)) {
        melde(Fleckding.mehr);
      }
    }
    notifyListeners();
  }
}
